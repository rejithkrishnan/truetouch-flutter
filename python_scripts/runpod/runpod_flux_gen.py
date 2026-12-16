"""Batch generate 200 studio white-background WebP images on RunPod (RTX 4090).

Usage on RunPod pod:
    pip install -q diffusers transformers accelerate sentencepiece protobuf pillow
    python runpod_flux_gen.py
"""
import argparse
import json
import os
import zipfile
import torch
from PIL import Image
from diffusers import FluxPipeline


def border_white_ratio(im: Image.Image) -> float:
    w, h = im.size
    px = im.convert("RGB").load()
    x0, x1 = int(w * 0.03), int(w * 0.97)
    y0, y1 = int(h * 0.03), int(h * 0.97)
    rx, ry = max(4, int(w * 0.04)), max(4, int(h * 0.04))
    ring = []
    for x in range(x0, x1):
        for y in list(range(y0, y0 + ry)) + list(range(y1 - ry, y1)):
            ring.append(px[x, y])
    for y in range(y0 + ry, y1 - ry):
        for x in list(range(x0, x0 + rx)) + list(range(x1 - rx, x1)):
            ring.append(px[x, y])
    nw = sum(
        1
        for r, g, b in ring
        if r >= 215 and g >= 215 and b >= 215 and (max(r, g, b) - min(r, g, b)) <= 20
    )
    return nw / len(ring)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--catalog", default="runpod_catalog.json")
    parser.add_argument("--out", default="out")
    parser.add_argument("--zip", default="generated_board_book.zip")
    parser.add_argument(
        "--model",
        default="unsloth/FLUX.1-schnell",
        help="FLUX model ID (unsloth/FLUX.1-schnell is ungated; FLUX.1-dev requires HF_TOKEN)",
    )
    parser.add_argument("--steps", type=int, default=4, help="4 for schnell, 20-25 for dev")
    parser.add_argument("--guidance", type=float, default=0.0, help="0.0 for schnell, 3.5 for dev")
    args = parser.parse_args()

    with open(args.catalog, "r", encoding="utf-8") as f:
        catalog = json.load(f)
    print(f"Loaded {len(catalog)} items from {args.catalog}")

    vram_gb = torch.cuda.get_device_properties(0).total_memory / (1024**3)
    pipe = FluxPipeline.from_pretrained(args.model, torch_dtype=torch.bfloat16)
    if vram_gb >= 40:
        pipe = pipe.to("cuda")
        print(f"Loaded {args.model} directly on CUDA ({vram_gb:.1f} GB VRAM)!")
    else:
        pipe.enable_model_cpu_offload()
        print(f"Loaded {args.model} with CPU offload ({vram_gb:.1f} GB VRAM)!")
    pipe.vae.enable_slicing()
    pipe.set_progress_bar_config(disable=True)

    generated, skipped = 0, 0
    for idx, item in enumerate(catalog, 1):
        cid, iid, prompt = item["cid"], item["iid"], item["prompt"]
        cat_dir = os.path.join(args.out, cid)
        os.makedirs(cat_dir, exist_ok=True)
        out_path = os.path.join(cat_dir, f"{iid}.webp")
        if os.path.exists(out_path):
            skipped += 1
            continue

        best_im, best_ratio = None, -1.0
        for attempt in range(2):
            seed = 2000 + idx * 10 + attempt
            gen = torch.Generator("cuda").manual_seed(seed)
            im = pipe(
                prompt=prompt,
                num_inference_steps=args.steps,
                guidance_scale=args.guidance,
                width=1024,
                height=1024,
                max_sequence_length=256,
                generator=gen,
            ).images[0]
            ratio = border_white_ratio(im)
            if ratio > best_ratio:
                best_im, best_ratio = im, ratio
            if ratio >= 0.85:
                break

        best_im.save(out_path, "WEBP", quality=90)
        generated += 1
        if idx % 10 == 0 or idx == len(catalog):
            print(f"[{idx}/{len(catalog)}] {cid}/{iid} (white_border={best_ratio:.2f})", flush=True)

    with zipfile.ZipFile(args.zip, "w", zipfile.ZIP_DEFLATED) as zf:
        for root, _, fnames in os.walk(args.out):
            for fn in fnames:
                full = os.path.join(root, fn)
                arc = os.path.relpath(full, args.out)
                zf.write(full, arc)

    size_mb = os.path.getsize(args.zip) / (1024 * 1024)
    print(f"Done! Generated: {generated}, Skipped: {skipped}. Zip: {args.zip} ({size_mb:.1f} MB)")


if __name__ == "__main__":
    main()

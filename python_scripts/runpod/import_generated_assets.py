"""Import generated_board_book.zip (from Colab or RunPod) into Board Book assets.

Usage:
    python python_scripts/import_generated_assets.py path/to/generated_board_book.zip
"""
import json
import os
import sys
import zipfile
from io import BytesIO
from PIL import Image, ImageChops

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
CATALOG_PATH = os.path.join(os.path.dirname(__file__), "runpod_catalog.json")
IMAGES_DIR = os.path.join(REPO_ROOT, "assets", "modules", "board_book", "images")
CONTENT_JSON = os.path.join(REPO_ROOT, "assets", "modules", "board_book", "content.json")

CATEGORY_NAMES = {
    "farm_animals": "Farm Animals",
    "wild_animals": "Wild Animals",
    "vehicles": "Vehicles",
    "everyday_objects": "Everyday Objects",
    "nature": "Nature",
    "sea_creatures": "Sea & Ocean",
    "fruits": "Fruits & Berries",
    "vegetables": "Vegetables",
    "food_snacks": "Food & Treats",
    "musical_instruments": "Music & Instruments",
    "clothes_wearables": "Clothes & Shoes",
    "around_the_house": "Around the House",
    "toys_play": "Toys & Play",
    "bugs_insects": "Bugs & Insects",
}


def auto_frame_on_white(raw_bytes: bytes, target_size: int = 1024, fill_ratio: float = 0.84) -> bytes:
    """Crop excess white margin around the subject and center it seamlessly."""
    im = Image.open(BytesIO(raw_bytes)).convert("RGB")
    w, h = im.size
    px = im.load()
    # Sample the 4 corners so the padded canvas matches the exact studio backdrop
    corners = [px[2, 2], px[w - 3, 2], px[2, h - 3], px[w - 3, h - 3]]
    bg_color = tuple(sorted(c[i] for c in corners)[1] for i in range(3))

    bg = Image.new("RGB", im.size, bg_color)
    diff = ImageChops.difference(im, bg).convert("L")
    # Threshold at 18 so faint soft shadows don't inflate the bounding box
    mask = diff.point(lambda p: 255 if p > 18 else 0)
    bbox = mask.getbbox()
    if not bbox:
        return raw_bytes

    cropped = im.crop(bbox)
    cw, ch = cropped.size
    max_dim = max(cw, ch)
    if max_dim == 0:
        return raw_bytes

    target_obj_px = int(target_size * fill_ratio)
    scale = target_obj_px / max_dim
    new_w = max(1, int(round(cw * scale)))
    new_h = max(1, int(round(ch * scale)))
    resized = cropped.resize((new_w, new_h), Image.Resampling.LANCZOS)

    canvas = Image.new("RGB", (target_size, target_size), bg_color)
    ox = (target_size - new_w) // 2
    oy = (target_size - new_h) // 2
    canvas.paste(resized, (ox, oy))

    out = BytesIO()
    canvas.save(out, "WEBP", quality=90)
    return out.getvalue()


def main():
    if len(sys.argv) < 2:
        print("Usage: python python_scripts/import_generated_assets.py <zip_path>")
        sys.exit(1)

    zip_path = sys.argv[1]
    if not os.path.exists(zip_path):
        print(f"Error: Zip file not found: {zip_path}")
        sys.exit(1)

    with open(CATALOG_PATH, "r", encoding="utf-8") as f:
        catalog = {(x["cid"], x["iid"]): x for x in json.load(f)}

    extracted = 0
    partial_dir = os.path.join(os.path.dirname(__file__), "partial_out")
    if os.path.isdir(partial_dir):
        for root, _, fnames in os.walk(partial_dir):
            for fn in fnames:
                if fn.lower().endswith(".webp"):
                    cid = os.path.basename(root)
                    dst_dir = os.path.join(IMAGES_DIR, cid)
                    os.makedirs(dst_dir, exist_ok=True)
                    with open(os.path.join(root, fn), "rb") as src, open(os.path.join(dst_dir, fn), "wb") as dst:
                        dst.write(auto_frame_on_white(src.read()))
                    extracted += 1

    with zipfile.ZipFile(zip_path, "r") as zf:
        for member in zf.namelist():
            if not member.lower().endswith(".webp"):
                continue
            parts = member.replace("\\", "/").strip("/").split("/")
            if len(parts) < 2:
                continue
            cid, fname = parts[-2], parts[-1]
            dst_dir = os.path.join(IMAGES_DIR, cid)
            os.makedirs(dst_dir, exist_ok=True)
            dst_path = os.path.join(dst_dir, fname)
            with zf.open(member) as src, open(dst_path, "wb") as dst:
                dst.write(auto_frame_on_white(src.read()))
            extracted += 1

    with open(CONTENT_JSON, "r", encoding="utf-8") as f:
        data = json.load(f)

    cat_map = {c["id"]: c for c in data["categories"]}
    added = 0
    for (cid, iid), meta in catalog.items():
        img_rel = f"assets/modules/board_book/images/{cid}/{iid}.webp"
        img_abs = os.path.join(REPO_ROOT, img_rel)
        if not os.path.exists(img_abs):
            continue
        if cid not in cat_map:
            new_cat = {
                "id": cid,
                "name": CATEGORY_NAMES.get(cid, cid.replace("_", " ").title()),
                "items": [],
            }
            data["categories"].append(new_cat)
            cat_map[cid] = new_cat

        existing_ids = {it["id"] for it in cat_map[cid]["items"]}
        if iid not in existing_ids:
            cat_map[cid]["items"].append({
                "id": iid,
                "name": meta["name"],
                "image": img_rel,
                "min_age": meta["min_age"],
            })
            added += 1

    with open(CONTENT_JSON, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=4, ensure_ascii=False)

    total = sum(len(c["items"]) for c in data["categories"])
    print(f"Extracted {extracted} .webp files, added {added} items to content.json.")
    print(f"Total Board Book items: {total} across {len(data['categories'])} categories.")
    print("Note: If new categories were added, ensure their folders are listed in pubspec.yaml and run 'flutter pub get'.")


if __name__ == "__main__":
    main()

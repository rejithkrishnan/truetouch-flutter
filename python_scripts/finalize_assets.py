import os
import sys
import json
from PIL import Image

if sys.platform == 'win32':
    sys.stdout.reconfigure(encoding='utf-8')

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
STAGING_DIR = os.path.join(REPO_ROOT, "assets", "modules", "board_book", "images_staging")
OUTPUT_DIR = os.path.join(REPO_ROOT, "assets", "modules", "board_book", "images")
CONTENT_JSON_PATH = os.path.join(REPO_ROOT, "assets", "modules", "board_book", "content.json")

TARGET_SIZE = 640
WEBP_QUALITY = 85

REJECTED_KEYS = {
    "sea_creatures/dolphin",
    "sea_creatures/eel",
    "fruits/passion_fruit",
    "food_snacks/pasta",
    "clothes_wearables/pajamas",
    "clothes_wearables/bathrobe",
    "around_the_house/book",
    "bugs_insects/centipede",
}

def center_crop_and_resize(img, target_size=640):
    """Square center crops the image and scales it smoothly to target_size."""
    w, h = img.size
    min_dim = min(w, h)
    
    left = (w - min_dim) // 2
    top = (h - min_dim) // 2
    right = left + min_dim
    bottom = top + min_dim
    
    cropped = img.crop((left, top, right, bottom))
    resized = cropped.resize((target_size, target_size), Image.Resampling.LANCZOS)
    return resized

def main():
    print("=" * 60)
    print("🖼️  Finalizing TrueTouch Board Book Images (Square Crop -> 640x640 WebP)")
    print("=" * 60)

    # 1. Update content.json to remove rejected items
    with open(CONTENT_JSON_PATH, "r", encoding="utf-8") as f:
        content_data = json.load(f)

    total_processed = 0
    total_skipped = 0

    for cat in content_data.get("categories", []):
        cid = cat["id"]
        cat_staging_dir = os.path.join(STAGING_DIR, cid)
        cat_out_dir = os.path.join(OUTPUT_DIR, cid)
        os.makedirs(cat_out_dir, exist_ok=True)

        original_items = cat.get("items", [])
        filtered_items = []

        for item in original_items:
            iid = item["id"]
            key = f"{cid}/{iid}"

            if key in REJECTED_KEYS:
                print(f"  ❌ Skipping & Removing permanently rejected item: {key}")
                # Remove webp if it existed
                out_webp = os.path.join(cat_out_dir, f"{iid}.webp")
                if os.path.exists(out_webp):
                    os.remove(out_webp)
                total_skipped += 1
                continue

            filtered_items.append(item)

            # Process staging image to WebP
            staging_jpg = os.path.join(cat_staging_dir, f"{iid}.jpg")
            out_webp = os.path.join(cat_out_dir, f"{iid}.webp")

            if os.path.exists(staging_jpg):
                try:
                    with Image.open(staging_jpg) as img:
                        rgb_img = img.convert("RGB")
                        processed_img = center_crop_and_resize(rgb_img, TARGET_SIZE)
                        processed_img.save(out_webp, "WEBP", quality=WEBP_QUALITY, method=6)
                    total_processed += 1
                except Exception as e:
                    print(f"  ⚠️ Error processing {key}: {e}")
            elif os.path.exists(out_webp):
                # Already exists in output (e.g. baseline categories)
                pass
            else:
                print(f"  ⚠️ Staging file not found: {staging_jpg}")

        cat["items"] = filtered_items
        if cid in ["sea_creatures", "fruits", "vegetables", "food_snacks", "musical_instruments",
                    "clothes_wearables", "around_the_house", "toys_play", "nature_sky", "bugs_insects"]:
            print(f"📁 Category '{cid}': {len(filtered_items)} active items finalized.")

    # Save filtered content.json
    with open(CONTENT_JSON_PATH, "w", encoding="utf-8") as f:
        json.dump(content_data, f, ensure_ascii=False, indent=4)

    print("\n" + "=" * 60)
    print(f"✨ SUCCESS: Processed & Saved {total_processed} WebP images (640x640, quality={WEBP_QUALITY}).")
    print(f"🗑️ Excluded {total_skipped} permanently rejected items.")
    print(f"📄 Updated {CONTENT_JSON_PATH}")
    print("=" * 60)

if __name__ == "__main__":
    main()

import os
import sys
import urllib.request
import ssl
from PIL import Image

if sys.platform == 'win32':
    sys.stdout.reconfigure(encoding='utf-8')

ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE

HEADERS = {
    'User-Agent': 'TrueTouchKidsEducationalApp/1.0 (contact@truetouch.app; https://truetouch.app)'
}

CURATED_27 = [
    # Sea Creatures
    ("sea_creatures", "dolphin", "https://thumb.wikimedia.org/wikipedia/commons/thumb/1/10/Tursiops_truncatus_01.jpg/1280px-Tursiops_truncatus_01.jpg"),
    ("sea_creatures", "eel", "https://thumb.wikimedia.org/wikipedia/commons/thumb/6/6c/Moray_eel.jpg/1280px-Moray_eel.jpg"),

    # Fruits
    ("fruits", "blueberry", "https://upload.wikimedia.org/wikipedia/commons/1/15/Blueberries.jpg"),
    ("fruits", "passion_fruit", "https://thumb.wikimedia.org/wikipedia/commons/thumb/2/21/Passion_fruits_-_whole_and_halved.jpg/1280px-Passion_fruits_-_whole_and_halved.jpg"),
    ("fruits", "grapefruit", "https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8c/Grapefruits_-_whole-halved-segments.jpg/1280px-Grapefruits_-_whole-halved-segments.jpg"),

    # Vegetables
    ("vegetables", "carrot", "https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a2/Vegetable-Carrot-Bundle-wStalks.jpg/1280px-Vegetable-Carrot-Bundle-wStalks.jpg"),
    ("vegetables", "cucumber", "https://thumb.wikimedia.org/wikipedia/commons/thumb/9/96/ARS_cucumber.jpg/1280px-ARS_cucumber.jpg"),
    ("vegetables", "turnip", "https://upload.wikimedia.org/wikipedia/commons/d/d3/Turnip_2622027.jpg"),
    ("vegetables", "butternut_squash", "https://thumb.wikimedia.org/wikipedia/commons/thumb/7/77/Cucurbita_moschata_Butternut_2012_G2.jpg/1280px-Cucurbita_moschata_Butternut_2012_G2.jpg"),

    # Food & Snacks
    ("food_snacks", "bagel", "https://thumb.wikimedia.org/wikipedia/commons/thumb/8/85/Bagel_with_sesame_3.jpg/1280px-Bagel_with_sesame_3.jpg"),
    ("food_snacks", "pasta", "https://upload.wikimedia.org/wikipedia/commons/4/4d/Spaghetti_bolognese_%28hozinja%29_%28cropped%29.jpg"),
    ("food_snacks", "burger", "https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0b/RedDot_Burger.jpg/1280px-RedDot_Burger.jpg"),
    ("food_snacks", "honey", "https://thumb.wikimedia.org/wikipedia/commons/thumb/c/cc/Runny_hunny.jpg/1280px-Runny_hunny.jpg"),
    ("food_snacks", "toast", "https://thumb.wikimedia.org/wikipedia/commons/thumb/3/35/Toast-3.jpg/1280px-Toast-3.jpg"),

    # Clothes & Wearables
    ("clothes_wearables", "rain_boots", "https://thumb.wikimedia.org/wikipedia/commons/thumb/7/76/Sievi_Boots_%282%29.jpg/1280px-Sievi_Boots_%282%29.jpg"),
    ("clothes_wearables", "pajamas", "https://upload.wikimedia.org/wikipedia/commons/a/aa/Two_piece_pajamas.jpg"),
    ("clothes_wearables", "sunglasses", "https://upload.wikimedia.org/wikipedia/commons/1/1d/Sunglasses_%281473183529%29.jpg"),
    ("clothes_wearables", "overalls", "https://upload.wikimedia.org/wikipedia/commons/0/0b/Bib-brace.jpg"),
    ("clothes_wearables", "bathrobe", "https://upload.wikimedia.org/wikipedia/commons/b/b8/Bathrobe.jpg"),

    # Around the House
    ("around_the_house", "book", "https://thumb.wikimedia.org/wikipedia/commons/thumb/3/37/Theodor_Fontane_Der_Stechlin.jpg/1280px-Theodor_Fontane_Der_Stechlin.jpg"),

    # Toys & Play
    ("toys_play", "robot_toy", "https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8b/Toy_Robot%2C_large.jpg/1280px-Toy_Robot%2C_large.jpg"),
    ("toys_play", "yoyo", "https://thumb.wikimedia.org/wikipedia/commons/thumb/2/24/Yo-Yo-Plastic-Toy-Green.jpg/1280px-Yo-Yo-Plastic-Toy-Green.jpg"),
    ("toys_play", "water_gun", "https://upload.wikimedia.org/wikipedia/commons/d/d5/Cps2000front.jpg"),

    # Nature & Sky
    ("nature_sky", "moon", "https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e1/FullMoon2010.jpg/1280px-FullMoon2010.jpg"),
    ("nature_sky", "star", "https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f0/Night_Sky_Stars_Trees_02.jpg/1280px-Night_Sky_Stars_Trees_02.jpg"),

    # Bugs & Insects
    ("bugs_insects", "firefly", "https://thumb.wikimedia.org/wikipedia/commons/thumb/5/52/Photuris_lucicrescens.jpg/1280px-Photuris_lucicrescens.jpg"),
    ("bugs_insects", "centipede", "https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7a/Brown_Centipede%2C_Berlin%2C_Berlin%2C_Germany_imported_from_iNaturalist_photo_179402948.jpg/1280px-Brown_Centipede%2C_Berlin%2C_Berlin%2C_Germany_imported_from_iNaturalist_photo_179402948.jpg")
]

def fetch_and_save(cat, item_id, url):
    dest_dir = os.path.join("assets", "modules", "board_book", "images_staging", cat)
    os.makedirs(dest_dir, exist_ok=True)
    dest_file = os.path.join(dest_dir, f"{item_id}.jpg")
    temp_file = os.path.join(dest_dir, f"temp_{item_id}.bin")

    req = urllib.request.Request(url, headers=HEADERS)
    try:
        with urllib.request.urlopen(req, context=ctx, timeout=15) as resp:
            data = resp.read()
            with open(temp_file, "wb") as f:
                f.write(data)
        
        # Verify and normalize to JPG format
        with Image.open(temp_file) as im:
            rgb_im = im.convert("RGB")
            rgb_im.save(dest_file, "JPEG", quality=92)
        
        if os.path.exists(temp_file):
            os.remove(temp_file)
            
        print(f"✓ Saved {cat}/{item_id} ({os.path.getsize(dest_file)} bytes)")
        return True
    except Exception as e:
        print(f"✗ Failed {cat}/{item_id}: {e}")
        if os.path.exists(temp_file):
            os.remove(temp_file)
        return False

def main():
    success_count = 0
    for cat, item_id, url in CURATED_27:
        if fetch_and_save(cat, item_id, url):
            success_count += 1
    print(f"\nCompleted: {success_count}/{len(CURATED_27)} successfully fetched.")

if __name__ == "__main__":
    main()

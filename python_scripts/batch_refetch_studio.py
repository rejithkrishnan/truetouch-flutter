import os
import sys
import time
import json
import urllib.request
import urllib.parse

if sys.stdout.encoding != 'utf-8':
    try:
        sys.stdout.reconfigure(encoding='utf-8')
    except Exception:
        pass

API_KEY = "58507226-20b4ff0aebb06304269c72d62"
REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
STAGING_DIR = os.path.join(REPO_ROOT, "assets", "modules", "board_book", "images_staging")

REMAINING_REJECTED = [
    # sea_creatures (clam, nautilus, eel - others were already AI-generated)
    {"cid": "sea_creatures", "iid": "clam", "name": "Giant Clam", "q": "giant clam shell isolated white background"},
    {"cid": "sea_creatures", "iid": "nautilus", "name": "Nautilus", "q": "nautilus shell isolated white background"},
    {"cid": "sea_creatures", "iid": "eel", "name": "Moray Eel", "q": "moray eel fish isolated white"},

    # fruits
    {"cid": "fruits", "iid": "red_apple", "name": "Red Apple", "q": "red apple fruit isolated white background"},
    {"cid": "fruits", "iid": "grapes", "name": "Grapes", "q": "bunch of grapes isolated white background"},
    {"cid": "fruits", "iid": "watermelon", "name": "Watermelon", "q": "watermelon slice isolated white background"},
    {"cid": "fruits", "iid": "mango", "name": "Mango", "q": "ripe mango fruit isolated white background"},
    {"cid": "fruits", "iid": "pineapple", "name": "Pineapple", "q": "whole pineapple fruit isolated white background"},
    {"cid": "fruits", "iid": "blueberry", "name": "Blueberry", "q": "blueberries isolated white background"},
    {"cid": "fruits", "iid": "lemon", "name": "Lemon", "q": "yellow lemon fruit isolated white background"},
    {"cid": "fruits", "iid": "lime", "name": "Lime", "q": "green lime isolated white background"},
    {"cid": "fruits", "iid": "plum", "name": "Plum", "q": "purple plum fruit isolated white background"},
    {"cid": "fruits", "iid": "raspberry", "name": "Raspberry", "q": "fresh raspberry isolated white background"},
    {"cid": "fruits", "iid": "blackberry", "name": "Blackberry", "q": "blackberries fruit isolated white background"},
    {"cid": "fruits", "iid": "grapefruit", "name": "Grapefruit", "q": "grapefruit isolated white background"},
    {"cid": "fruits", "iid": "passion_fruit", "name": "Passion Fruit", "q": "passion fruit isolated white background"},

    # vegetables
    {"cid": "vegetables", "iid": "carrot", "name": "Carrot", "q": "fresh carrot vegetable isolated white background"},
    {"cid": "vegetables", "iid": "broccoli", "name": "Broccoli", "q": "fresh broccoli isolated white background"},
    {"cid": "vegetables", "iid": "cucumber", "name": "Cucumber", "q": "cucumber isolated white background"},
    {"cid": "vegetables", "iid": "bell_pepper", "name": "Bell Pepper", "q": "red bell pepper isolated white background"},
    {"cid": "vegetables", "iid": "garlic", "name": "Garlic", "q": "garlic bulb isolated white background"},
    {"cid": "vegetables", "iid": "lettuce", "name": "Lettuce", "q": "green lettuce isolated white background"},
    {"cid": "vegetables", "iid": "zucchini", "name": "Zucchini", "q": "zucchini courgette isolated white background"},
    {"cid": "vegetables", "iid": "turnip", "name": "Turnip", "q": "turnip root isolated white background"},
    {"cid": "vegetables", "iid": "butternut_squash", "name": "Squash", "q": "butternut squash isolated white background"},

    # food_snacks
    {"cid": "food_snacks", "iid": "cake", "name": "Cake", "q": "birthday cake isolated white background"},
    {"cid": "food_snacks", "iid": "waffle", "name": "Waffle", "q": "waffle breakfast isolated white background"},
    {"cid": "food_snacks", "iid": "rice", "name": "Rice", "q": "bowl of white rice isolated white background"},
    {"cid": "food_snacks", "iid": "yogurt", "name": "Yogurt", "q": "cup of yogurt isolated white background"},
    {"cid": "food_snacks", "iid": "pasta", "name": "Pasta", "q": "plate of spaghetti pasta isolated white background"},
    {"cid": "food_snacks", "iid": "burger", "name": "Burger", "q": "cheeseburger hamburger isolated white background"},
    {"cid": "food_snacks", "iid": "jam", "name": "Jam", "q": "jar of strawberry jam isolated white background"},

    # musical_instruments
    {"cid": "musical_instruments", "iid": "piano", "name": "Piano", "q": "grand piano musical instrument isolated white background"},
    {"cid": "musical_instruments", "iid": "tambourine", "name": "Tambourine", "q": "tambourine musical instrument isolated white background"},
    {"cid": "musical_instruments", "iid": "triangle", "name": "Triangle", "q": "triangle musical instrument isolated white background"},
    {"cid": "musical_instruments", "iid": "tuba", "name": "Tuba", "q": "brass tuba musical instrument isolated white background"},
    {"cid": "musical_instruments", "iid": "whistle", "name": "Whistle", "q": "metal referee whistle isolated white background"},

    # clothes_wearables
    {"cid": "clothes_wearables", "iid": "pants", "name": "Jeans", "q": "blue jeans trousers isolated white background"},
    {"cid": "clothes_wearables", "iid": "dress", "name": "Dress", "q": "summer dress clothing isolated white background"},
    {"cid": "clothes_wearables", "iid": "scarf", "name": "Scarf", "q": "knitted scarf isolated white background"},
    {"cid": "clothes_wearables", "iid": "gloves", "name": "Gloves", "q": "winter wool gloves isolated white background"},
    {"cid": "clothes_wearables", "iid": "rain_boots", "name": "Boots", "q": "yellow rubber rain boots isolated white background"},
    {"cid": "clothes_wearables", "iid": "jacket", "name": "Jacket", "q": "denim jacket clothing isolated white background"},
    {"cid": "clothes_wearables", "iid": "sunglasses", "name": "Sunglasses", "q": "sunglasses isolated white background"},
    {"cid": "clothes_wearables", "iid": "shorts", "name": "Shorts", "q": "cotton shorts clothing isolated white background"},
    {"cid": "clothes_wearables", "iid": "apron", "name": "Apron", "q": "kitchen cooking apron isolated white background"},
    {"cid": "clothes_wearables", "iid": "slippers", "name": "Slippers", "q": "cozy house slippers isolated white background"},
    {"cid": "clothes_wearables", "iid": "sandals", "name": "Sandals", "q": "summer beach sandals isolated white background"},
    {"cid": "clothes_wearables", "iid": "beanie", "name": "Beanie", "q": "warm knitted beanie hat isolated white background"},
    {"cid": "clothes_wearables", "iid": "overalls", "name": "Overalls", "q": "baby dungarees overalls isolated white background"},
    {"cid": "clothes_wearables", "iid": "diaper", "name": "Baby Diaper", "q": "clean baby diaper isolated white background"},
    {"cid": "clothes_wearables", "iid": "swimsuit", "name": "Swimsuit", "q": "swimsuit swimwear isolated white background"},
    {"cid": "clothes_wearables", "iid": "bathrobe", "name": "Bathrobe", "q": "white bathrobe isolated white background"},

    # around_the_house
    {"cid": "around_the_house", "iid": "table", "name": "Dining Table", "q": "wooden dining table isolated white background"},
    {"cid": "around_the_house", "iid": "sofa", "name": "Sofa", "q": "modern living room sofa isolated white background"},
    {"cid": "around_the_house", "iid": "lamp", "name": "Desk Lamp", "q": "desk table lamp isolated white background"},
    {"cid": "around_the_house", "iid": "door", "name": "Door", "q": "wooden house door isolated white background"},
    {"cid": "around_the_house", "iid": "window", "name": "Window", "q": "house window frame isolated white background"},
    {"cid": "around_the_house", "iid": "pillow", "name": "Pillow", "q": "soft bed pillow isolated white background"},
    {"cid": "around_the_house", "iid": "soap", "name": "Soap", "q": "bar of soap isolated white background"},
    {"cid": "around_the_house", "iid": "comb", "name": "Hair Comb", "q": "hair comb isolated white background"},
    {"cid": "around_the_house", "iid": "cup", "name": "Coffee Cup", "q": "ceramic coffee mug isolated white background"},
    {"cid": "around_the_house", "iid": "bowl", "name": "Ceramic Bowl", "q": "white ceramic bowl isolated white background"},
    {"cid": "around_the_house", "iid": "spoon", "name": "Spoon", "q": "silver metal spoon isolated white background"},
    {"cid": "around_the_house", "iid": "fork", "name": "Fork", "q": "silver metal fork isolated white background"},
    {"cid": "around_the_house", "iid": "plate", "name": "Dinner Plate", "q": "white ceramic plate isolated white background"},
    {"cid": "around_the_house", "iid": "pot", "name": "Cooking Pot", "q": "stainless steel cooking pot isolated white background"},
    {"cid": "around_the_house", "iid": "box", "name": "Box", "q": "cardboard box isolated white background"},
    {"cid": "around_the_house", "iid": "telephone", "name": "Telephone", "q": "vintage telephone isolated white background"},
    {"cid": "around_the_house", "iid": "fan", "name": "Electric Fan", "q": "electric desk fan isolated white background"},
    {"cid": "around_the_house", "iid": "rug", "name": "Carpet Rug", "q": "round floor rug isolated white background"},
    {"cid": "around_the_house", "iid": "desk", "name": "Study Desk", "q": "wooden study desk isolated white background"},
    {"cid": "around_the_house", "iid": "wardrobe", "name": "Wardrobe", "q": "wooden wardrobe closet isolated white background"},

    # toys_play
    {"cid": "toys_play", "iid": "robot_toy", "name": "Toy Robot", "q": "retro toy robot isolated white background"},
    {"cid": "toys_play", "iid": "kite", "name": "Kite", "q": "colorful flying kite isolated white background"},
    {"cid": "toys_play", "iid": "yoyo", "name": "Yo-Yo", "q": "wooden yoyo toy isolated white background"},
    {"cid": "toys_play", "iid": "slide", "name": "Playground Slide", "q": "plastic playground slide isolated white background"},
    {"cid": "toys_play", "iid": "swing", "name": "Playground Swing", "q": "playground swing seat isolated white background"},
    {"cid": "toys_play", "iid": "stuffed_bunny", "name": "Bunny", "q": "stuffed plush bunny rabbit isolated white background"},
    {"cid": "toys_play", "iid": "sand_bucket", "name": "Beach Bucket", "q": "beach bucket spade sand isolated white background"},
    {"cid": "toys_play", "iid": "kaleidoscope", "name": "Kaleidoscope", "q": "kaleidoscope toy isolated white background"},
    {"cid": "toys_play", "iid": "water_gun", "name": "Water Gun", "q": "plastic water gun toy isolated white background"},

    # nature_sky
    {"cid": "nature_sky", "iid": "sun", "name": "Sun", "q": "shining sun isolated white background"},
    {"cid": "nature_sky", "iid": "moon", "name": "Full Moon", "q": "full moon isolated white background"},
    {"cid": "nature_sky", "iid": "raindrops", "name": "Rain", "q": "water rain drops isolated white background"},
    {"cid": "nature_sky", "iid": "snowflake", "name": "Snowflake", "q": "single snowflake ice isolated white background"},
    {"cid": "nature_sky", "iid": "waterfall", "name": "Waterfall", "q": "waterfall cascade landscape nature"},
    {"cid": "nature_sky", "iid": "acorn", "name": "Acorn", "q": "oak tree acorn isolated white background"},
    {"cid": "nature_sky", "iid": "feather", "name": "Bird Feather", "q": "bird feather isolated white background"},

    # bugs_insects
    {"cid": "bugs_insects", "iid": "firefly", "name": "Firefly", "q": "firefly insect isolated white background"},
    {"cid": "bugs_insects", "iid": "centipede", "name": "Centipede", "q": "centipede insect isolated white background"},
    {"cid": "bugs_insects", "iid": "cicada", "name": "Cicada", "q": "cicada insect isolated white background"},
    {"cid": "bugs_insects", "iid": "weevil", "name": "Weevil", "q": "weevil beetle isolated white background"},
    {"cid": "bugs_insects", "iid": "shield_bug", "name": "Shield Bug", "q": "green shield bug isolated white background"}
]

def search_pixabay(query):
    params = {
        "key": API_KEY,
        "q": query,
        "image_type": "photo",
        "safesearch": "true",
        "per_page": 5
    }
    url = "https://pixabay.com/api/?" + urllib.parse.urlencode(params)
    req = urllib.request.Request(url, headers={"User-Agent": "TrueTouchKids/1.0"})
    try:
        with urllib.request.urlopen(req, timeout=12) as resp:
            data = json.loads(resp.read().decode('utf-8'))
            hits = data.get("hits", [])
            if hits:
                return hits[0].get("webformatURL"), hits[0].get("tags", "")
    except Exception as e:
        print(f"      [Pixabay API Error for '{query}']: {e}")
    return None, ""

def main():
    total = len(REMAINING_REJECTED)
    print(f"Refetching {total} rejected items using Pixabay Studio Isolated queries...\n")
    
    success_count = 0
    for idx, item in enumerate(REMAINING_REJECTED, 1):
        cid = item["cid"]
        iid = item["iid"]
        iname = item["name"]
        query = item["q"]
        out_file = os.path.join(STAGING_DIR, cid, f"{iid}.jpg")
        
        print(f"[{idx}/{total}] 🔍 Refetching {iname} ({cid}/{iid}) with q='{query}'...")
        img_url, tags = search_pixabay(query)
        
        if not img_url:
            # Fallback
            fallback_q = f"{iname} white background"
            print(f"   ↪ Trying fallback query: '{fallback_q}'")
            img_url, tags = search_pixabay(fallback_q)
            
        if img_url:
            try:
                req = urllib.request.Request(img_url, headers={"User-Agent": "TrueTouchKids/1.0"})
                with urllib.request.urlopen(req, timeout=15) as r, open(out_file, "wb") as f:
                    f.write(r.read())
                kb = os.path.getsize(out_file) / 1024
                print(f"   ✅ Saved: {iid}.jpg ({kb:.1f} KB) - {tags[:35]}...")
                success_count += 1
            except Exception as e:
                print(f"   ❌ Download error: {e}")
        else:
            print(f"   ❌ No hits found for '{iname}'")
            
        time.sleep(0.65)
        
    print(f"\n🎉 Successfully refetched {success_count}/{total} images with studio white-background quality!")

    # Rebuild gallery HTML
    sys.path.append(os.path.dirname(__file__))
    import review_server
    review_server.build_gallery_html()
    print("✨ Gallery HTML rebuilt. Refresh your browser to view the updated cards!")

if __name__ == "__main__":
    main()

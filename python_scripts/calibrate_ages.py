import json
import os
import sys

if sys.platform == 'win32':
    sys.stdout.reconfigure(encoding='utf-8')

CONTENT_JSON_PATH = os.path.join("assets", "modules", "board_book", "content.json")
SOUND_MATCH_JSON_PATH = os.path.join("assets", "modules", "sound_match", "content.json")

# Calibrated age map ensuring no confusing synonyms (e.g. bread/toast/bagel/sandwich/croissant) for age 1 & 2.
CALIBRATED_AGES = {
    # ── Farm Animals (4) ──
    "dog": 1, "cat": 1, "cow": 1, "chicken": 2,

    # ── Wild Animals (4) ──
    "bird": 1, "lion": 2, "elephant": 2, "bear": 2,

    # ── Vehicles (4) ──
    "car": 1, "bus": 1, "train": 2, "airplane": 2,

    # ── Everyday Objects (4) ──
    "ball": 1, "spoon": 1, "shoe": 1, "clock": 2,

    # ── Nature (4) ──
    "apple": 1, "banana": 1, "flower": 1, "tree": 1,

    # ── Sea Creatures (28) ──
    # Age 2: 5 distinct shapes
    "whale": 2, "turtle": 2, "clownfish": 2, "starfish": 2, "crab": 2,
    # Age 3: 7 recognizable creatures
    "octopus": 3, "seahorse": 3, "penguin": 3, "seal": 3, "jellyfish": 3, "lobster": 3, "otter": 3,
    # Age 4+: 16 advanced/exotic
    "stingray": 4, "walrus": 4, "squid": 4, "shrimp": 4, "swordfish": 4, "pufferfish": 4,
    "orca": 4, "coral": 4, "seagull": 4, "clam": 4, "flamingo": 4, "pelican": 4,
    "nautilus": 4, "manatee": 4, "hermit_crab": 4, "sea_lion": 4,

    # ── Fruits (29) ──
    # Age 1: 3 foundational
    "red_apple": 1, "banana": 1, "orange": 1,
    # Age 2: 3 distinct shapes & colors (No green_apple collision)
    "strawberry": 2, "grapes": 2, "watermelon": 2,
    # Age 3: 7 familiar fruits
    "mango": 3, "peach": 3, "cherry": 3, "lemon": 3, "pineapple": 3, "pear": 3, "blueberry": 3,
    # Age 4+: 16 varieties & exotic
    "green_apple": 4, "lime": 4, "kiwi": 4, "plum": 4, "coconut": 4, "papaya": 4,
    "raspberry": 4, "blackberry": 4, "pomegranate": 4, "fig": 4, "apricot": 4, "guava": 4,
    "grapefruit": 4, "cranberry": 4, "cantaloupe": 4, "dragonfruit": 4,

    # ── Vegetables (30) ──
    # Age 2: 4 distinct staples (orange cone, red sphere, brown potato, yellow cob)
    "carrot": 2, "tomato": 2, "potato": 2, "corn": 2,
    # Age 3: 6 familiar veggies
    "cucumber": 3, "broccoli": 3, "peas": 3, "pumpkin": 3, "onion": 3, "mushroom": 3,
    # Age 4+: 20 advanced veggies
    "eggplant": 4, "bell_pepper": 4, "avocado": 4, "radish": 4, "garlic": 4, "spinach": 4,
    "lettuce": 4, "cauliflower": 4, "zucchini": 4, "sweet_potato": 4, "celery": 4,
    "beetroot": 4, "asparagus": 4, "cabbage": 4, "ginger": 4, "artichoke": 4, "turnip": 4,
    "green_beans": 4, "leek": 4, "butternut_squash": 4,

    # ── Food & Snacks (29) ──
    # Age 1: 3 essentials
    "milk": 1, "bread": 1, "cookie": 1,
    # Age 2: 4 distinct foods (No toast/bagel/sandwich/croissant/waffle collision!)
    "cheese": 2, "egg": 2, "cake": 2, "ice_cream": 2,
    # Age 3: 7 meal items
    "sandwich": 3, "pancake": 3, "soup": 3, "toast": 3, "pizza": 3, "burger": 3, "french_fries": 3,
    # Age 4+: 15 bakery & breakfast variations
    "bagel": 4, "croissant": 4, "waffle": 4, "donut": 4, "rice": 4, "yogurt": 4,
    "butter": 4, "pretzel": 4, "popcorn": 4, "muffin": 4, "pie": 4, "jam": 4,
    "honey": 4, "cereal": 4, "boiled_egg": 4,

    # ── Musical Instruments (30) ──
    # Age 1: 2
    "drum": 1, "bell": 1,
    # Age 2: 3 distinct sounds & shapes
    "piano": 2, "guitar": 2, "whistle": 2,
    # Age 3: 7 common instruments
    "trumpet": 3, "violin": 3, "flute": 3, "xylophone": 3, "tambourine": 3, "maracas": 3, "triangle": 3,
    # Age 4+: 18 advanced instruments
    "harp": 4, "saxophone": 4, "accordion": 4, "clarinet": 4, "tuba": 4, "cello": 4,
    "banjo": 4, "harmonica": 4, "recorder": 4, "bongo_drums": 4, "gong": 4, "ukulele": 4,
    "french_horn": 4, "castanets": 4, "cymbals": 4, "keyboard": 4, "pan_flute": 4, "bass_drum": 4,

    # ── Clothes & Wearables (28) ──
    # Age 1: 2
    "shirt": 1, "hat": 1,
    # Age 2: 4 distinct clothing types
    "pants": 2, "dress": 2, "socks": 2, "rain_boots": 2,
    # Age 3: 7 items
    "coat": 3, "jacket": 3, "sweater": 3, "gloves": 3, "scarf": 3, "sunglasses": 3, "umbrella": 3,
    # Age 4+: 15 garment & accessory subtypes (No hat vs cap vs beanie overlap)
    "belt": 4, "cap": 4, "skirt": 4, "raincoat": 4, "mittens": 4, "tie": 4,
    "vest": 4, "shorts": 4, "apron": 4, "watch": 4, "slippers": 4, "sandals": 4,
    "beanie": 4, "overalls": 4, "diaper": 4, "swimsuit": 4,

    # ── Around the House (29) ──
    # Age 1: 3
    "bed": 1, "chair": 1, "cup": 1,
    # Age 2: 4 distinct fixtures & comfort
    "table": 2, "door": 2, "window": 2, "blanket": 2,
    # Age 3: 7 rooms & hygiene
    "sofa": 3, "lamp": 3, "pillow": 3, "wall_clock": 3, "towel": 3, "soap": 3, "toothbrush": 3,
    # Age 4+: 15 household items (No cup vs bowl vs plate vs pot vs pan collision)
    "comb": 4, "bowl": 4, "spoon_house": 4, "fork": 4, "plate": 4, "pot": 4, "pan": 4,
    "box": 4, "trash_can": 4, "key": 4, "telephone": 4, "fan": 4, "rug": 4, "desk": 4, "wardrobe": 4,

    # ── Toys & Play (30) ──
    # Age 1: 3
    "blocks": 1, "teddy_bear": 1, "balloon": 1,
    # Age 2: 5 distinct classic toys & playground
    "toy_car": 2, "train_toy": 2, "doll": 2, "slide": 2, "swing": 2,
    # Age 3: 7 fun activities
    "kite": 3, "puzzle": 3, "bubbles": 3, "crayons": 3, "toy_truck": 3, "stuffed_bunny": 3, "sand_bucket": 3,
    # Age 4+: 15 complex toys & games
    "robot_toy": 4, "yoyo": 4, "rocking_horse": 4, "pinwheel": 4, "scooter": 4, "wand": 4,
    "kaleidoscope": 4, "marbles": 4, "toy_plane": 4, "spinning_top": 4, "playdough": 4,
    "water_gun": 4, "tricycle": 4, "stacking_rings": 4, "windup_toy": 4,

    # ── Nature & Sky (30) ──
    # Age 1: 3
    "sun": 1, "star": 1, "flower_blossom": 1,
    # Age 2: 4 celestial & simple weather
    "moon": 2, "cloud": 2, "raindrops": 2, "rainbow": 2,
    # Age 3: 7 nature elements
    "snowflake": 3, "leaf": 3, "mountain": 3, "river": 3, "pine_tree": 3, "sunflower": 3, "palm_tree": 3,
    # Age 4+: 16 complex landscapes & phenomena
    "lightning": 4, "autumn_leaf": 4, "rock": 4, "seashell": 4, "volcano": 4, "waterfall": 4,
    "sand_dunes": 4, "island": 4, "earth": 4, "campfire": 4, "mushroom_nature": 4, "acorn": 4,
    "feather": 4, "icicle": 4, "cactus": 4, "pinecone": 4,

    # ── Bugs & Insects (29) ──
    # Age 1: 1
    "butterfly": 1,
    # Age 2: 4 distinct friendly bugs
    "ladybug": 2, "bee": 2, "ant": 2, "caterpillar": 2,
    # Age 3: 6 bugs & crawlers
    "snail": 3, "dragonfly": 3, "grasshopper": 3, "spider": 3, "worm": 3, "firefly": 3,
    # Age 4+: 18 insects & critters
    "beetle": 4, "cricket": 4, "fly": 4, "moth": 4, "praying_mantis": 4, "cicada": 4,
    "wasp": 4, "bumblebee": 4, "flea": 4, "stag_beetle": 4, "stick_insect": 4, "leaf_insect": 4,
    "millipede": 4, "june_bug": 4, "weevil": 4, "shield_bug": 4, "pill_bug": 4, "mayfly": 4
}

CATEGORY_SPECIFIC_AGES = {
    ("around_the_house", "spoon"): 4,  # Spoon is already introduced as an iconic everyday object in everyday_objects
}

def update_file(path):
    if not os.path.exists(path):
        return
    with open(path, "r", encoding="utf-8") as f:
        data = json.load(f)

    counts = {1: 0, 2: 0, 3: 0, 4: 0}
    total = 0

    for cat in data.get("categories", []):
        cid = cat.get("id")
        for it in cat.get("items", []):
            iid = it["id"]
            age = CATEGORY_SPECIFIC_AGES.get((cid, iid), CALIBRATED_AGES.get(iid, 4))
            it["min_age"] = age
            counts[age] += 1
            total += 1

    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=4)

    print(f"Calibrated {path} ({total} items):")
    print(f"  Age 1: {counts[1]} items")
    print(f"  Age 2: {counts[2]} items (Total for 2yo: {counts[1] + counts[2]})")
    print(f"  Age 3: {counts[3]} items (Total for 3yo: {counts[1] + counts[2] + counts[3]})")
    print(f"  Age 4+: {counts[4]} items (Total for 4+yo: {total})")

def print_report():
    with open(CONTENT_JSON_PATH, "r", encoding="utf-8") as f:
        data = json.load(f)
    print("\n--- Items visible to 2yo (min_age <= 2) ---")
    for cat in data.get("categories", []):
        items = [f"{it['name']} ({it['id']})" for it in cat.get("items", []) if it.get("min_age", 4) <= 2]
        print(f"\n[{cat['name']}] ({len(items)} items):")
        print("  " + ", ".join(items))

def main():
    update_file(CONTENT_JSON_PATH)
    update_file(SOUND_MATCH_JSON_PATH)
    print_report()

if __name__ == "__main__":
    main()


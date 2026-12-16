import json
import os
import sys

if sys.platform == 'win32':
    sys.stdout.reconfigure(encoding='utf-8')

CONTENT_JSON_PATH = os.path.join("assets", "modules", "board_book", "content.json")

# Mapping of specific item IDs to min_age (1, 2, 3, 4)
# Default is 3 if not explicitly classified.
AGE_MAPPINGS = {
    # ── Farm & Wild Animals (baseline) ──
    "dog": 1, "cat": 1, "cow": 1, "chicken": 2,
    "bird": 1, "lion": 2, "bear": 2, "elephant": 2,

    # ── Vehicles (baseline) ──
    "car": 1, "bus": 1, "train": 2, "airplane": 2,

    # ── Everyday & Nature (baseline) ──
    "ball": 1, "spoon": 1, "shoe": 1, "clock": 2,
    "apple": 1, "banana": 1, "flower": 1, "tree": 1,

    # ── Sea Creatures ──
    "whale": 2, "turtle": 2, "clownfish": 2, "starfish": 2, "crab": 2, "penguin": 2,
    "seal": 3, "jellyfish": 3, "lobster": 3, "seahorse": 3, "otter": 3, "shrimp": 3,
    "octopus": 4, "stingray": 4, "walrus": 4, "squid": 4, "swordfish": 4, "pufferfish": 4,
    "clam": 4, "orca": 4, "seagull": 4, "coral": 4, "flamingo": 4, "pelican": 4,

    # ── Fruits ──
    "apple_red": 1, "apple_green": 1, "banana_fruit": 1, "strawberry": 1, "orange": 1, "grapes": 1,
    "watermelon": 2, "mango": 2, "peach": 2, "cherry": 2, "lemon": 2, "pear": 2,
    "blueberry": 3, "pineapple": 3, "plum": 3, "coconut": 3, "kiwi": 3, "raspberry": 3,
    "grapefruit": 4, "pomegranate": 4, "fig": 4, "lime": 4, "apricot": 4, "papaya": 4,
    "guava": 4, "cranberry": 4, "dragonfruit": 4, "cantaloupe": 4,

    # ── Vegetables ──
    "carrot": 1, "tomato": 1, "potato": 1,
    "corn": 2, "peas": 2, "cucumber": 2,
    "broccoli": 3, "pumpkin": 3, "onion": 3, "bell_pepper": 3, "mushroom": 3, "sweet_potato": 3,
    "eggplant": 4, "radish": 4, "avocado": 4, "garlic": 4, "spinach": 4, "lettuce": 4,
    "cauliflower": 4, "zucchini": 4, "celery": 4, "beetroot": 4, "asparagus": 4, "cabbage": 4,
    "ginger": 4, "artichoke": 4, "turnip": 4, "green_beans": 4, "leek": 4, "butternut_squash": 4,

    # ── Food & Snacks ──
    "bread": 1, "milk": 1, "egg": 1, "cheese": 1, "cookie": 1,
    "cake": 2, "ice_cream": 2, "sandwich": 2, "soup": 2, "bagel": 2, "burger": 2, "toast": 2,
    "pancake": 3, "honey": 3, "waffle": 3, "rice": 3, "yogurt": 3, "pretzel": 3,
    "boiled_egg": 4, "donut": 4, "butter": 4,

    # ── Musical Instruments ──
    "drum": 1, "bell": 1,
    "piano": 2, "guitar": 2, "whistle": 2,
    "trumpet": 3, "flute": 3, "violin": 3, "xylophone": 3, "tambourine": 3, "maracas": 3, "triangle": 3, "harmonica": 3, "ukulele": 3,
    "harp": 4, "saxophone": 4, "cello": 4, "banjo": 4, "clarinet": 4, "trombone": 4, "cymbals": 4, "bongo": 4, "tuba": 4, "french_horn": 4, "recorder": 4, "gong": 4, "castanets": 4, "accordion": 4, "bagpipes": 4,

    # ── Clothes & Wearables ──
    "t_shirt": 1, "socks": 1, "hat": 1,
    "pants": 2, "dress": 2, "shoes": 2, "coat": 2, "sunglasses": 2,
    "sweater": 3, "jacket": 3, "scarf": 3, "gloves": 3, "umbrella": 3, "rain_boots": 3, "overalls": 3,
    "sneakers": 4, "sandals": 4, "slippers": 4, "mitten": 4, "cap": 4, "belt": 4, "tie": 4, "backpack": 4, "watch": 4, "necklace": 4, "diaper": 4, "apron": 4,

    # ── Around the House ──
    "bed": 1, "chair": 1, "cup": 1,
    "table": 2, "sofa": 2, "door": 2, "window": 2, "pillow": 2, "blanket": 2, "toothbrush": 2,
    "lamp": 3, "mirror": 3, "bathtub": 3, "sink": 3, "towel": 3, "soap": 3, "refrigerator": 3,
    "clock_house": 4, "scissors": 4, "telephone": 4, "vase": 4, "broom": 4, "television": 4, "computer": 4, "fan": 4, "hanger": 4, "iron": 4, "basket": 4, "trash_can": 4, "teapot": 4, "fork": 4, "knife": 4, "curtain": 4,

    # ── Toys & Play ──
    "ball_toy": 1, "teddy_bear": 1, "toy_blocks": 1,
    "toy_train": 2, "doll": 2, "kite": 2, "crayons": 2, "slide": 2, "swing": 2,
    "robot_toy": 3, "yoyo": 3, "water_gun": 3, "puzzle": 3, "ball_pit": 3, "bubbles": 3, "tricycle": 3, "playdough": 3,
    "drum_toy": 4, "guitar_toy": 4, "rocking_horse": 4, "skateboard": 4, "scooter": 4, "bicycle": 4, "pinwheel": 4, "jump_rope": 4, "sandbox": 4, "kaleidoscope": 4, "puppet": 4, "marble": 4, "blocks_wood": 4, "play_tent": 4, "dump_truck": 4,

    # ── Nature & Sky ──
    "sun": 1, "star": 1, "flower_nature": 1, "tree_nature": 1,
    "moon": 2, "cloud": 2, "rain": 2, "rainbow": 2, "snowflake": 2,
    "wind": 3, "river": 3, "beach": 3, "mountain": 3, "forest": 3, "desert": 3, "waterfall": 3, "island": 3, "lake": 3, "leaf": 3,
    "lightning": 4, "iceberg": 4, "volcano": 4, "sunset": 4, "sunrise": 4, "pond": 4, "cave": 4, "rock": 4, "sand_dune": 4, "starry_sky": 4,

    # ── Bugs & Insects ──
    "butterfly": 1, "honeybee": 1,
    "ladybug": 2, "ant": 2, "caterpillar": 2, "snail": 2,
    "dragonfly": 3, "grasshopper": 3, "beetle": 3, "firefly": 3, "worm": 3, "spider": 3, "moth": 3,
    "mosquito": 4, "fly": 4, "wasp": 4, "mantis": 4, "cicada": 4, "cricket": 4, "stag_beetle": 4, "leaf_insect": 4, "stick_insect": 4, "flea": 4, "millipede": 4, "june_bug": 4, "shield_bug": 4, "mayfly": 4, "pill_bug": 4, "weevil": 4
}

def main():
    with open(CONTENT_JSON_PATH, "r", encoding="utf-8") as f:
        data = json.load(f)

    age_counts = {1: 0, 2: 0, 3: 0, 4: 0}
    total_items = 0

    for cat in data.get("categories", []):
        cid = cat["id"]
        for item in cat.get("items", []):
            iid = item["id"]
            # Look up specific id, or cat_id variant
            age = AGE_MAPPINGS.get(iid)
            if age is None:
                # Fallback to category-based reasonable default
                if cid in ["fruits", "food_snacks", "everyday_objects"]:
                    age = 2
                elif cid in ["vegetables", "toys_play", "around_the_house", "nature_sky"]:
                    age = 3
                else:
                    age = 4
            
            item["min_age"] = age
            age_counts[age] = age_counts.get(age, 0) + 1
            total_items += 1

    with open(CONTENT_JSON_PATH, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=4)

    print(f"Tagged {total_items} items across all categories.")
    print("Age breakdown:")
    for age in sorted(age_counts.keys()):
        print(f"  Age {age}+: {age_counts[age]} items (Cumulative: {sum(age_counts[a] for a in range(1, age + 1))})")

if __name__ == "__main__":
    main()

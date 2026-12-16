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

# 10 Categories x 30 Items Catalog with optimized search queries and Pixabay category filters
CATALOG = [
    {
        "id": "sea_creatures",
        "name": "Sea & Ocean",
        "pixabay_category": "animals",
        "items": [
            {"id": "dolphin", "name": "Dolphin", "q": "dolphin ocean"},
            {"id": "whale", "name": "Whale", "q": "humpback whale"},
            {"id": "octopus", "name": "Octopus", "q": "octopus underwater"},
            {"id": "crab", "name": "Crab", "q": "crab animal"},
            {"id": "starfish", "name": "Starfish", "q": "starfish beach"},
            {"id": "turtle", "name": "Sea Turtle", "q": "sea turtle swimming"},
            {"id": "seahorse", "name": "Seahorse", "q": "seahorse underwater"},
            {"id": "clownfish", "name": "Clownfish", "q": "clownfish anemone"},
            {"id": "penguin", "name": "Penguin", "q": "penguin snow"},
            {"id": "seal", "name": "Seal", "q": "harbor seal"},
            {"id": "jellyfish", "name": "Jellyfish", "q": "jellyfish blue"},
            {"id": "lobster", "name": "Lobster", "q": "lobster crustacean"},
            {"id": "stingray", "name": "Stingray", "q": "stingray ocean"},
            {"id": "walrus", "name": "Walrus", "q": "walrus animal"},
            {"id": "squid", "name": "Squid", "q": "squid ocean"},
            {"id": "otter", "name": "Sea Otter", "q": "sea otter water"},
            {"id": "shrimp", "name": "Shrimp", "q": "shrimp underwater"},
            {"id": "swordfish", "name": "Swordfish", "q": "swordfish fish"},
            {"id": "pufferfish", "name": "Pufferfish", "q": "pufferfish underwater"},
            {"id": "orca", "name": "Orca", "q": "killer whale orca"},
            {"id": "coral", "name": "Coral Reef", "q": "coral reef underwater"},
            {"id": "seagull", "name": "Seagull", "q": "seagull bird flying"},
            {"id": "clam", "name": "Giant Clam", "q": "giant clam reef"},
            {"id": "flamingo", "name": "Flamingo", "q": "pink flamingo water"},
            {"id": "pelican", "name": "Pelican", "q": "pelican bird water"},
            {"id": "nautilus", "name": "Nautilus", "q": "nautilus shell"},
            {"id": "manatee", "name": "Manatee", "q": "manatee underwater"},
            {"id": "eel", "name": "Moray Eel", "q": "moray eel reef"},
            {"id": "hermit_crab", "name": "Hermit Crab", "q": "hermit crab shell"},
            {"id": "sea_lion", "name": "Sea Lion", "q": "sea lion ocean"}
        ]
    },
    {
        "id": "fruits",
        "name": "Fruits & Berries",
        "pixabay_category": "food",
        "items": [
            {"id": "strawberry", "name": "Strawberry", "q": "fresh strawberry"},
            {"id": "orange", "name": "Orange", "q": "orange fruit citrus"},
            {"id": "red_apple", "name": "Red Apple", "q": "red apple fruit"},
            {"id": "green_apple", "name": "Green Apple", "q": "green apple fruit"},
            {"id": "banana", "name": "Banana", "q": "banana ripe yellow"},
            {"id": "grapes", "name": "Grapes", "q": "grapes bunch vine"},
            {"id": "watermelon", "name": "Watermelon", "q": "watermelon slice fresh"},
            {"id": "mango", "name": "Mango", "q": "mango fruit ripe"},
            {"id": "pineapple", "name": "Pineapple", "q": "pineapple fruit"},
            {"id": "cherry", "name": "Cherry", "q": "red cherries fruit"},
            {"id": "peach", "name": "Peach", "q": "peach fruit ripe"},
            {"id": "pear", "name": "Pear", "q": "pear fruit fresh"},
            {"id": "blueberry", "name": "Blueberry", "q": "blueberries berries"},
            {"id": "lemon", "name": "Lemon", "q": "yellow lemon fruit"},
            {"id": "lime", "name": "Lime", "q": "green lime fruit"},
            {"id": "kiwi", "name": "Kiwi", "q": "kiwi fruit slice"},
            {"id": "plum", "name": "Plum", "q": "purple plum fruit"},
            {"id": "coconut", "name": "Coconut", "q": "coconut fruit palm"},
            {"id": "papaya", "name": "Papaya", "q": "papaya fruit tropical"},
            {"id": "raspberry", "name": "Raspberry", "q": "fresh raspberries"},
            {"id": "blackberry", "name": "Blackberry", "q": "blackberries fruit"},
            {"id": "pomegranate", "name": "Pomegranate", "q": "pomegranate seeds fruit"},
            {"id": "fig", "name": "Fig", "q": "fresh fig fruit"},
            {"id": "apricot", "name": "Apricot", "q": "apricot fruit ripe"},
            {"id": "guava", "name": "Guava", "q": "guava fruit fresh"},
            {"id": "grapefruit", "name": "Grapefruit", "q": "pink grapefruit citrus"},
            {"id": "cranberry", "name": "Cranberry", "q": "cranberries fruit"},
            {"id": "cantaloupe", "name": "Melon", "q": "cantaloupe melon fruit"},
            {"id": "dragonfruit", "name": "Dragon Fruit", "q": "dragon fruit pitaya"},
            {"id": "passion_fruit", "name": "Passion Fruit", "q": "passion fruit tropical"}
        ]
    },
    {
        "id": "vegetables",
        "name": "Vegetables",
        "pixabay_category": "food",
        "items": [
            {"id": "carrot", "name": "Carrot", "q": "fresh carrot vegetable"},
            {"id": "broccoli", "name": "Broccoli", "q": "fresh broccoli green"},
            {"id": "corn", "name": "Corn", "q": "corn on the cob maize"},
            {"id": "tomato", "name": "Tomato", "q": "red tomato fresh"},
            {"id": "potato", "name": "Potato", "q": "raw potato vegetable"},
            {"id": "cucumber", "name": "Cucumber", "q": "green cucumber fresh"},
            {"id": "peas", "name": "Peas", "q": "green peas pod"},
            {"id": "pumpkin", "name": "Pumpkin", "q": "orange pumpkin autumn"},
            {"id": "eggplant", "name": "Eggplant", "q": "aubergine eggplant vegetable"},
            {"id": "onion", "name": "Onion", "q": "yellow onion bulb"},
            {"id": "bell_pepper", "name": "Bell Pepper", "q": "red bell pepper vegetable"},
            {"id": "mushroom", "name": "Mushroom", "q": "champignon mushroom edible"},
            {"id": "avocado", "name": "Avocado", "q": "fresh avocado ripe"},
            {"id": "radish", "name": "Radish", "q": "red radish vegetables"},
            {"id": "garlic", "name": "Garlic", "q": "garlic bulb fresh"},
            {"id": "spinach", "name": "Spinach", "q": "fresh spinach leaves"},
            {"id": "lettuce", "name": "Lettuce", "q": "green lettuce salad"},
            {"id": "cauliflower", "name": "Cauliflower", "q": "white cauliflower fresh"},
            {"id": "zucchini", "name": "Zucchini", "q": "zucchini courgette green"},
            {"id": "sweet_potato", "name": "Sweet Potato", "q": "sweet potato raw"},
            {"id": "celery", "name": "Celery", "q": "celery stalks vegetable"},
            {"id": "beetroot", "name": "Beetroot", "q": "red beetroot vegetable"},
            {"id": "asparagus", "name": "Asparagus", "q": "green asparagus spears"},
            {"id": "cabbage", "name": "Cabbage", "q": "green cabbage vegetable"},
            {"id": "ginger", "name": "Ginger", "q": "ginger root fresh"},
            {"id": "artichoke", "name": "Artichoke", "q": "artichoke green vegetable"},
            {"id": "turnip", "name": "Turnip", "q": "turnip root vegetable"},
            {"id": "green_beans", "name": "Green Beans", "q": "green beans fresh"},
            {"id": "leek", "name": "Leek", "q": "fresh leek vegetable"},
            {"id": "butternut_squash", "name": "Squash", "q": "butternut squash vegetable"}
        ]
    },
    {
        "id": "food_snacks",
        "name": "Food & Treats",
        "pixabay_category": "food",
        "items": [
            {"id": "bread", "name": "Bread", "q": "loaf of bread bakery"},
            {"id": "cheese", "name": "Cheese", "q": "cheese slice wedge"},
            {"id": "milk", "name": "Milk", "q": "glass of milk fresh"},
            {"id": "egg", "name": "Fried Egg", "q": "fried egg breakfast"},
            {"id": "boiled_egg", "name": "Egg", "q": "boiled chicken egg"},
            {"id": "pancake", "name": "Pancakes", "q": "pancakes syrup breakfast"},
            {"id": "cookie", "name": "Cookie", "q": "chocolate chip cookie"},
            {"id": "cake", "name": "Cake", "q": "birthday cake sweet"},
            {"id": "ice_cream", "name": "Ice Cream", "q": "ice cream cone delicious"},
            {"id": "sandwich", "name": "Sandwich", "q": "club sandwich lunch"},
            {"id": "soup", "name": "Soup", "q": "bowl of soup hot"},
            {"id": "donut", "name": "Donut", "q": "glazed doughnut sweet"},
            {"id": "waffle", "name": "Waffle", "q": "belgian waffle breakfast"},
            {"id": "rice", "name": "Rice", "q": "bowl of cooked rice"},
            {"id": "yogurt", "name": "Yogurt", "q": "yogurt berries bowl"},
            {"id": "butter", "name": "Butter", "q": "butter dairy slice"},
            {"id": "pretzel", "name": "Pretzel", "q": "baked pretzel salt"},
            {"id": "bagel", "name": "Bagel", "q": "sesame bagel bakery"},
            {"id": "croissant", "name": "Croissant", "q": "butter croissant bakery"},
            {"id": "popcorn", "name": "Popcorn", "q": "popcorn bowl cinema"},
            {"id": "muffin", "name": "Muffin", "q": "blueberry muffin sweet"},
            {"id": "pie", "name": "Apple Pie", "q": "apple pie slice baked"},
            {"id": "pizza", "name": "Pizza", "q": "pizza slice cheese"},
            {"id": "pasta", "name": "Pasta", "q": "spaghetti pasta plate"},
            {"id": "burger", "name": "Burger", "q": "cheeseburger burger meal"},
            {"id": "french_fries", "name": "Fries", "q": "french fries golden"},
            {"id": "jam", "name": "Jam", "q": "strawberry jam jar"},
            {"id": "honey", "name": "Honey", "q": "honey jar sweet"},
            {"id": "cereal", "name": "Cereal", "q": "breakfast cereal bowl"},
            {"id": "toast", "name": "Toast", "q": "toasted bread butter"}
        ]
    },
    {
        "id": "musical_instruments",
        "name": "Music & Instruments",
        "pixabay_category": "music",
        "items": [
            {"id": "piano", "name": "Piano", "q": "grand piano keys"},
            {"id": "guitar", "name": "Guitar", "q": "acoustic guitar instrument"},
            {"id": "drum", "name": "Drum", "q": "drum set musical"},
            {"id": "trumpet", "name": "Trumpet", "q": "brass trumpet jazz"},
            {"id": "violin", "name": "Violin", "q": "wooden violin strings"},
            {"id": "flute", "name": "Flute", "q": "silver flute music"},
            {"id": "xylophone", "name": "Xylophone", "q": "colorful xylophone toy"},
            {"id": "tambourine", "name": "Tambourine", "q": "tambourine musical"},
            {"id": "harp", "name": "Harp", "q": "harp strings classical"},
            {"id": "saxophone", "name": "Saxophone", "q": "brass saxophone jazz"},
            {"id": "bell", "name": "Handbell", "q": "brass bell ring"},
            {"id": "triangle", "name": "Triangle", "q": "triangle instrument music"},
            {"id": "maracas", "name": "Maracas", "q": "maracas shaker percussion"},
            {"id": "accordion", "name": "Accordion", "q": "accordion folk music"},
            {"id": "clarinet", "name": "Clarinet", "q": "clarinet woodwind music"},
            {"id": "tuba", "name": "Tuba", "q": "brass tuba orchestra"},
            {"id": "cello", "name": "Cello", "q": "violoncello cello instrument"},
            {"id": "banjo", "name": "Banjo", "q": "banjo musical instrument"},
            {"id": "harmonica", "name": "Harmonica", "q": "mouth organ harmonica"},
            {"id": "recorder", "name": "Recorder", "q": "flute recorder music"},
            {"id": "bongo_drums", "name": "Bongos", "q": "bongo drums percussion"},
            {"id": "gong", "name": "Gong", "q": "brass gong musical"},
            {"id": "ukulele", "name": "Ukulele", "q": "wooden ukulele hawaiian"},
            {"id": "french_horn", "name": "Horn", "q": "french horn brass"},
            {"id": "castanets", "name": "Castanets", "q": "wooden castanets flamenco"},
            {"id": "whistle", "name": "Whistle", "q": "metal whistle sport"},
            {"id": "cymbals", "name": "Cymbals", "q": "drum cymbals brass"},
            {"id": "keyboard", "name": "Keyboard", "q": "music synthesizer keyboard"},
            {"id": "pan_flute", "name": "Pan Flute", "q": "pan flute pipes"},
            {"id": "bass_drum", "name": "Bass Drum", "q": "bass drum orchestra"}
        ]
    },
    {
        "id": "clothes_wearables",
        "name": "Clothes & Shoes",
        "pixabay_category": "fashion",
        "items": [
            {"id": "shirt", "name": "T-Shirt", "q": "cotton t-shirt clothing"},
            {"id": "pants", "name": "Jeans", "q": "blue jeans denim pants"},
            {"id": "dress", "name": "Dress", "q": "summer dress fashion"},
            {"id": "socks", "name": "Socks", "q": "pair of socks colorful"},
            {"id": "hat", "name": "Sun Hat", "q": "straw sun hat summer"},
            {"id": "coat", "name": "Winter Coat", "q": "warm winter coat jacket"},
            {"id": "scarf", "name": "Scarf", "q": "warm knitted scarf"},
            {"id": "gloves", "name": "Gloves", "q": "winter wool gloves"},
            {"id": "rain_boots", "name": "Boots", "q": "rubber rain boots yellow"},
            {"id": "jacket", "name": "Jacket", "q": "casual jacket fashion"},
            {"id": "pajamas", "name": "Pajamas", "q": "comfortable pyjamas sleepwear"},
            {"id": "belt", "name": "Belt", "q": "leather belt accessory"},
            {"id": "sunglasses", "name": "Sunglasses", "q": "sunglasses summer beach"},
            {"id": "cap", "name": "Baseball Cap", "q": "baseball cap hat"},
            {"id": "sweater", "name": "Sweater", "q": "knitted sweater warm"},
            {"id": "skirt", "name": "Skirt", "q": "women skirt fashion"},
            {"id": "raincoat", "name": "Raincoat", "q": "yellow raincoat weather"},
            {"id": "mittens", "name": "Mittens", "q": "winter wool mittens"},
            {"id": "tie", "name": "Necktie", "q": "silk necktie suit"},
            {"id": "vest", "name": "Vest", "q": "puffer vest clothing"},
            {"id": "shorts", "name": "Shorts", "q": "summer cotton shorts"},
            {"id": "apron", "name": "Apron", "q": "kitchen cooking apron"},
            {"id": "watch", "name": "Watch", "q": "wrist watch luxury"},
            {"id": "slippers", "name": "Slippers", "q": "cozy home slippers"},
            {"id": "sandals", "name": "Sandals", "q": "summer beach sandals"},
            {"id": "beanie", "name": "Beanie", "q": "warm beanie winter hat"},
            {"id": "overalls", "name": "Overalls", "q": "denim overalls dungarees"},
            {"id": "diaper", "name": "Baby Diaper", "q": "baby care diaper"},
            {"id": "swimsuit", "name": "Swimsuit", "q": "beach swimwear swimsuit"},
            {"id": "bathrobe", "name": "Bathrobe", "q": "fluffy bathrobe spa"}
        ]
    },
    {
        "id": "around_the_house",
        "name": "Around the House",
        "pixabay_category": "",
        "items": [
            {"id": "bed", "name": "Bed", "q": "cozy bedroom bed"},
            {"id": "chair", "name": "Chair", "q": "wooden chair furniture"},
            {"id": "table", "name": "Dining Table", "q": "wooden dining table"},
            {"id": "sofa", "name": "Sofa", "q": "comfortable living room sofa"},
            {"id": "lamp", "name": "Desk Lamp", "q": "desk table lamp light"},
            {"id": "door", "name": "Door", "q": "wooden entrance door"},
            {"id": "window", "name": "Window", "q": "clean house window glass"},
            {"id": "pillow", "name": "Pillow", "q": "soft bed pillow fluffy"},
            {"id": "blanket", "name": "Blanket", "q": "cozy warm blanket wool"},
            {"id": "wall_clock", "name": "Clock", "q": "round wall clock time"},
            {"id": "towel", "name": "Bath Towel", "q": "folded bath towel clean"},
            {"id": "soap", "name": "Soap", "q": "bar of soap bath"},
            {"id": "toothbrush", "name": "Toothbrush", "q": "toothbrush clean hygiene"},
            {"id": "comb", "name": "Hair Comb", "q": "hair comb brush"},
            {"id": "cup", "name": "Coffee Cup", "q": "ceramic coffee mug cup"},
            {"id": "bowl", "name": "Ceramic Bowl", "q": "ceramic bowl kitchen"},
            {"id": "spoon", "name": "Spoon", "q": "metal silver spoon"},
            {"id": "fork", "name": "Fork", "q": "metal silver fork"},
            {"id": "plate", "name": "Dinner Plate", "q": "white ceramic plate table"},
            {"id": "pot", "name": "Cooking Pot", "q": "cooking pot kitchen steel"},
            {"id": "pan", "name": "Frying Pan", "q": "frying pan skillet kitchen"},
            {"id": "box", "name": "Box", "q": "cardboard parcel box"},
            {"id": "trash_can", "name": "Trash Can", "q": "pedal waste bin kitchen"},
            {"id": "key", "name": "Key", "q": "metal house key lock"},
            {"id": "book", "name": "Book", "q": "hardcover open book reading"},
            {"id": "telephone", "name": "Telephone", "q": "telephone vintage phone"},
            {"id": "fan", "name": "Electric Fan", "q": "electric desk fan cool"},
            {"id": "rug", "name": "Carpet Rug", "q": "cozy floor carpet rug"},
            {"id": "desk", "name": "Study Desk", "q": "wooden study office desk"},
            {"id": "wardrobe", "name": "Wardrobe", "q": "bedroom wardrobe closet"}
        ]
    },
    {
        "id": "toys_play",
        "name": "Toys & Play",
        "pixabay_category": "",
        "items": [
            {"id": "teddy_bear", "name": "Teddy Bear", "q": "cute teddy bear plush"},
            {"id": "blocks", "name": "Toy Blocks", "q": "wooden toy building blocks"},
            {"id": "train_toy", "name": "Toy Train", "q": "wooden toy train railway"},
            {"id": "doll", "name": "Baby Doll", "q": "children baby doll toy"},
            {"id": "robot_toy", "name": "Toy Robot", "q": "retro toy robot metal"},
            {"id": "kite", "name": "Kite", "q": "colorful flying kite sky"},
            {"id": "yoyo", "name": "Yo-Yo", "q": "wooden yoyo toy string"},
            {"id": "puzzle", "name": "Jigsaw Puzzle", "q": "jigsaw puzzle pieces table"},
            {"id": "balloon", "name": "Balloon", "q": "red party balloon string"},
            {"id": "bubbles", "name": "Soap Bubbles", "q": "soap bubbles flying outdoor"},
            {"id": "crayons", "name": "Crayons", "q": "colorful wax crayons drawing"},
            {"id": "rocking_horse", "name": "Rocking Horse", "q": "wooden rocking horse toy"},
            {"id": "pinwheel", "name": "Pinwheel", "q": "colorful pinwheel toy windmill"},
            {"id": "scooter", "name": "Kick Scooter", "q": "kids kick scooter park"},
            {"id": "slide", "name": "Playground Slide", "q": "playground plastic slide outdoor"},
            {"id": "swing", "name": "Playground Swing", "q": "playground swing seat park"},
            {"id": "toy_truck", "name": "Toy Truck", "q": "toy dump truck sand"},
            {"id": "stuffed_bunny", "name": "Bunny", "q": "plush bunny rabbit stuffed"},
            {"id": "wand", "name": "Magic Wand", "q": "star magic wand glitter"},
            {"id": "sand_bucket", "name": "Beach Bucket", "q": "beach bucket and spade sand"},
            {"id": "kaleidoscope", "name": "Kaleidoscope", "q": "kaleidoscope toy pattern"},
            {"id": "marbles", "name": "Glass Marbles", "q": "colorful glass marbles toy"},
            {"id": "toy_plane", "name": "Toy Plane", "q": "toy airplane model flying"},
            {"id": "spinning_top", "name": "Spinning Top", "q": "wooden spinning top toy"},
            {"id": "playdough", "name": "Playdough", "q": "colorful modeling clay dough"},
            {"id": "water_gun", "name": "Water Gun", "q": "plastic water gun toy pool"},
            {"id": "toy_car", "name": "Toy Car", "q": "diecast model toy car miniature"},
            {"id": "tricycle", "name": "Tricycle", "q": "toddler tricycle bike garden"},
            {"id": "stacking_rings", "name": "Stacking Rings", "q": "rainbow baby stacking rings"},
            {"id": "windup_toy", "name": "Wind-up Toy", "q": "clockwork windup toy clock"}
        ]
    },
    {
        "id": "nature_sky",
        "name": "Nature & Sky",
        "pixabay_category": "nature",
        "items": [
            {"id": "sun", "name": "Sun", "q": "bright morning sun sky"},
            {"id": "moon", "name": "Full Moon", "q": "glowing full moon night"},
            {"id": "star", "name": "Starry Sky", "q": "night sky stars sparkling"},
            {"id": "cloud", "name": "White Cloud", "q": "fluffy white cloud blue sky"},
            {"id": "raindrops", "name": "Rain", "q": "water rain drops window"},
            {"id": "rainbow", "name": "Rainbow", "q": "rainbow in sky landscape"},
            {"id": "snowflake", "name": "Snowflake", "q": "macro snowflake ice winter"},
            {"id": "lightning", "name": "Lightning", "q": "lightning thunderstorm night"},
            {"id": "mountain", "name": "Mountain Peak", "q": "snow mountain peak alpine"},
            {"id": "river", "name": "River", "q": "flowing river mountain water"},
            {"id": "leaf", "name": "Green Leaf", "q": "green leaf fresh nature"},
            {"id": "autumn_leaf", "name": "Autumn Leaf", "q": "orange maple autumn leaf"},
            {"id": "rock", "name": "River Stone", "q": "smooth river stone pebble"},
            {"id": "seashell", "name": "Seashell", "q": "spiral seashell sandy beach"},
            {"id": "volcano", "name": "Volcano", "q": "volcano mountain landscape"},
            {"id": "waterfall", "name": "Waterfall", "q": "beautiful waterfall river forest"},
            {"id": "sand_dunes", "name": "Sand Dunes", "q": "desert sand dunes sunny"},
            {"id": "pine_tree", "name": "Pine Tree", "q": "tall pine tree forest"},
            {"id": "island", "name": "Tropical Island", "q": "tropical island ocean aerial"},
            {"id": "earth", "name": "Earth Globe", "q": "planet earth space globe"},
            {"id": "campfire", "name": "Campfire", "q": "bonfire campfire night flames"},
            {"id": "mushroom_nature", "name": "Forest Mushroom", "q": "red fly agaric mushroom forest"},
            {"id": "acorn", "name": "Acorn", "q": "oak tree acorn nut"},
            {"id": "feather", "name": "Bird Feather", "q": "beautiful bird feather soft"},
            {"id": "icicle", "name": "Icicles", "q": "winter icicles ice snow"},
            {"id": "flower_blossom", "name": "Flower Blossom", "q": "blooming flower blossom garden"},
            {"id": "cactus", "name": "Desert Cactus", "q": "desert cactus plant green"},
            {"id": "sunflower", "name": "Sunflower", "q": "yellow blooming sunflower field"},
            {"id": "palm_tree", "name": "Palm Tree", "q": "tropical palm tree blue sky"},
            {"id": "pinecone", "name": "Pinecone", "q": "brown pine cone autumn"}
        ]
    },
    {
        "id": "bugs_insects",
        "name": "Bugs & Insects",
        "pixabay_category": "animals",
        "items": [
            {"id": "butterfly", "name": "Butterfly", "q": "monarch butterfly flower"},
            {"id": "ladybug", "name": "Ladybug", "q": "red ladybug beetle leaf"},
            {"id": "bee", "name": "Honeybee", "q": "honey bee flower nectar"},
            {"id": "ant", "name": "Ant", "q": "worker ant macro insect"},
            {"id": "caterpillar", "name": "Caterpillar", "q": "green caterpillar leaf"},
            {"id": "dragonfly", "name": "Dragonfly", "q": "blue dragonfly water macro"},
            {"id": "snail", "name": "Garden Snail", "q": "garden snail shell garden"},
            {"id": "grasshopper", "name": "Grasshopper", "q": "green grasshopper grass"},
            {"id": "spider", "name": "Garden Spider", "q": "garden spider web nature"},
            {"id": "beetle", "name": "Beetle", "q": "shiny scarab beetle insect"},
            {"id": "firefly", "name": "Firefly", "q": "firefly insect night glowing"},
            {"id": "cricket", "name": "Cricket", "q": "field cricket insect macro"},
            {"id": "fly", "name": "Housefly", "q": "housefly insect close up"},
            {"id": "worm", "name": "Earthworm", "q": "earthworm soil garden"},
            {"id": "centipede", "name": "Centipede", "q": "centipede insect ground"},
            {"id": "moth", "name": "Moth", "q": "silkmoth moth wings nature"},
            {"id": "praying_mantis", "name": "Praying Mantis", "q": "praying mantis green plant"},
            {"id": "cicada", "name": "Cicada", "q": "cicada insect tree bark"},
            {"id": "wasp", "name": "Wasp", "q": "yellow wasp insect wood"},
            {"id": "bumblebee", "name": "Bumblebee", "q": "fluffy bumblebee flower garden"},
            {"id": "flea", "name": "Flea", "q": "insect bug macro nature"},
            {"id": "stag_beetle", "name": "Stag Beetle", "q": "stag beetle horns insect"},
            {"id": "stick_insect", "name": "Stick Insect", "q": "walking stick insect camouflage"},
            {"id": "leaf_insect", "name": "Leaf Insect", "q": "green leaf insect camouflage"},
            {"id": "millipede", "name": "Millipede", "q": "millipede spiral insect"},
            {"id": "june_bug", "name": "June Bug", "q": "cockchafer beetle insect"},
            {"id": "weevil", "name": "Weevil", "q": "acorn weevil snout beetle"},
            {"id": "shield_bug", "name": "Shield Bug", "q": "green shield stink bug"},
            {"id": "pill_bug", "name": "Pill Bug", "q": "woodlouse pill bug roly poly"},
            {"id": "mayfly", "name": "Mayfly", "q": "mayfly insect wings water"}
        ]
    }
]

def search_pixabay(query, category=None):
    """Search Pixabay API and return top hit metadata and image URL."""
    params = {
        "key": API_KEY,
        "q": query,
        "image_type": "photo",
        "safesearch": "true",
        "per_page": 5
    }
    if category:
        params["category"] = category

    url = "https://pixabay.com/api/?" + urllib.parse.urlencode(params)
    req = urllib.request.Request(url, headers={"User-Agent": "TrueTouchKids/1.0"})
    try:
        with urllib.request.urlopen(req, timeout=12) as resp:
            data = json.loads(resp.read().decode("utf-8"))
            hits = data.get("hits", [])
            if hits:
                top = hits[0]
                img_url = top.get("webformatURL") or top.get("largeImageURL")
                tags = top.get("tags", "")
                pid = top.get("id")
                return img_url, tags, pid
    except Exception as e:
        print(f"      [Pixabay API Error for '{query}']: {e}")
    return None, "", None

def download_file(url, out_path):
    """Download raw image file."""
    req = urllib.request.Request(url, headers={"User-Agent": "TrueTouchKids/1.0"})
    with urllib.request.urlopen(req, timeout=20) as resp:
        with open(out_path, "wb") as f:
            f.write(resp.read())

def generate_html_gallery(results_data):
    """Generate responsive visual verification gallery HTML file."""
    html_file = os.path.join(STAGING_DIR, "gallery.html")
    
    cards_html = []
    current_cat = None
    
    for item in results_data:
        cid = item["category_id"]
        cname = item["category_name"]
        
        if cid != current_cat:
            current_cat = cid
            cards_html.append(f"""
            <div class="category-header">
                <h2>{cname} <span class="badge">{cid}</span></h2>
            </div>
            <div class="grid">
            """)

        rel_img = f"{cid}/{item['file_name']}"
        cards_html.append(f"""
            <div class="card">
                <div class="img-wrap">
                    <img src="{rel_img}" alt="{item['name']}" loading="lazy" />
                </div>
                <div class="info">
                    <div class="name">{item['name']}</div>
                    <div class="meta-id">ID: {item['id']}</div>
                    <div class="tags">{item.get('tags', '')}</div>
                </div>
            </div>
        """)
        
        # Check if next item starts new category or is last
        # handled by closing grid
    
    full_html = f"""<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>🧸 TrueTouch - Pixabay Staging Verification Gallery</title>
    <style>
        * {{ box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }}
        body {{ background: #F8F9FA; color: #2C3E50; padding: 24px; }}
        header {{ text-align: center; margin-bottom: 32px; }}
        h1 {{ font-size: 28px; margin-bottom: 8px; color: #2C3E50; }}
        p.subtitle {{ color: #7F8C8D; font-size: 16px; }}
        .category-header {{ margin: 36px 0 16px 0; border-bottom: 2px solid #E2E8F0; padding-bottom: 8px; }}
        .category-header h2 {{ font-size: 22px; color: #34495E; display: flex; align-items: center; gap: 12px; }}
        .badge {{ background: #E0E7FF; color: #4338CA; font-size: 13px; font-weight: normal; padding: 4px 10px; border-radius: 12px; }}
        .grid {{ display: grid; grid-template-columns: repeat(auto-fill, minmax(200px, 1fr)); gap: 18px; margin-bottom: 24px; }}
        .card {{ background: #FFF; border-radius: 14px; overflow: hidden; box-shadow: 0 4px 12px rgba(0,0,0,0.06); border: 1px solid #E2E8F0; display: flex; flex-direction: column; transition: transform 0.15s; }}
        .card:hover {{ transform: translateY(-3px); box-shadow: 0 8px 20px rgba(0,0,0,0.1); }}
        .img-wrap {{ width: 100%; height: 180px; background: #F1F5F9; display: flex; align-items: center; justify-content: center; overflow: hidden; }}
        .img-wrap img {{ width: 100%; height: 100%; object-fit: cover; }}
        .info {{ padding: 12px; flex: 1; display: flex; flex-direction: column; justify-content: space-between; }}
        .name {{ font-size: 16px; font-weight: bold; color: #1E293B; margin-bottom: 4px; }}
        .meta-id {{ font-size: 12px; color: #64748B; font-family: monospace; }}
        .tags {{ font-size: 11px; color: #94A3B8; margin-top: 6px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }}
    </style>
</head>
<body>
    <header>
        <h1>🧸 TrueTouch - Image Verification Gallery</h1>
        <p class="subtitle">Review natural Pixabay photos before cropping & converting to WebP.</p>
    </header>
    {''.join(cards_html)}
</body>
</html>
"""
    with open(html_file, "w", encoding="utf-8") as f:
        f.write(full_html)
    print(f"\n🎉 Verification gallery created: {html_file}")

def main():
    os.makedirs(STAGING_DIR, exist_ok=True)
    all_results = []
    
    total_items = sum(len(c["items"]) for c in CATALOG)
    current_count = 0
    print(f"Starting Pixabay staging download: 10 categories, {total_items} items total...\n")

    for cat in CATALOG:
        cid = cat["id"]
        cname = cat["name"]
        cat_staging = os.path.join(STAGING_DIR, cid)
        os.makedirs(cat_staging, exist_ok=True)
        print(f"\n📂 [{cid}] {cname}:")

        for item in cat["items"]:
            current_count += 1
            iid = item["id"]
            iname = item["name"]
            out_file = os.path.join(cat_staging, f"{iid}.jpg")
            
            if os.path.exists(out_file) and os.path.getsize(out_file) > 2000:
                print(f"  [{current_count}/{total_items}] ⏩ {iname} already downloaded.")
                all_results.append({
                    "category_id": cid,
                    "category_name": cname,
                    "id": iid,
                    "name": iname,
                    "file_name": f"{iid}.jpg",
                    "tags": ""
                })
                continue

            query = item["q"]
            print(f"  [{current_count}/{total_items}] 🔍 Fetching {iname} (q='{query}')...")
            img_url, tags, pid = search_pixabay(query, cat.get("pixabay_category"))
            
            # Fallback without category filter if nothing found
            if not img_url:
                img_url, tags, pid = search_pixabay(item["name"])

            if img_url:
                try:
                    download_file(img_url, out_file)
                    kb = os.path.getsize(out_file) / 1024
                    print(f"  ✅ Saved: {iid}.jpg ({kb:.1f} KB) - Tags: {tags[:40]}...")
                    all_results.append({
                        "category_id": cid,
                        "category_name": cname,
                        "id": iid,
                        "name": iname,
                        "file_name": f"{iid}.jpg",
                        "tags": tags
                    })
                except Exception as e:
                    print(f"  ❌ Download failed for {iname}: {e}")
            else:
                print(f"  ❌ No image found on Pixabay for '{query}'")

            # Rate limit throttle: 0.65s ensures ~90 req/min (under Pixabay's 100/min limit)
            time.sleep(0.65)

    generate_html_gallery(all_results)

if __name__ == "__main__":
    main()

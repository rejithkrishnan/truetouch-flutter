import os
import io
import sys
import json
import argparse
import urllib.request
import urllib.parse
from PIL import Image
import rembg

if sys.stdout.encoding != 'utf-8':
    try:
        sys.stdout.reconfigure(encoding='utf-8')
    except Exception:
        pass


# ── Catalog of 10 Categories x 30 Items ──────────────────────────────────────────
CATEGORIES = [
    {
        "id": "sea_creatures",
        "name": "Sea & Ocean",
        "items": [
            {"id": "dolphin", "name": "Dolphin", "queries": ["dolphin white background filetype:bitmap", "dolphin isolated white"]},
            {"id": "whale", "name": "Whale", "queries": ["whale isolated white background", "blue whale white background"]},
            {"id": "octopus", "name": "Octopus", "queries": ["octopus isolated on white background", "octopus white background"]},
            {"id": "crab", "name": "Crab", "queries": ["crab isolated on white background", "crab white background filetype:bitmap"]},
            {"id": "starfish", "name": "Starfish", "queries": ["starfish isolated on white background", "starfish white background"]},
            {"id": "turtle", "name": "Sea Turtle", "queries": ["sea turtle white background", "turtle isolated white"]},
            {"id": "seahorse", "name": "Seahorse", "queries": ["seahorse white background", "seahorse isolated on white"]},
            {"id": "clownfish", "name": "Clownfish", "queries": ["clownfish white background", "anemonefish isolated white"]},
            {"id": "penguin", "name": "Penguin", "queries": ["penguin isolated on white background", "penguin white background"]},
            {"id": "seal", "name": "Seal", "queries": ["seal animal white background", "seal isolated on white"]},
            {"id": "jellyfish", "name": "Jellyfish", "queries": ["jellyfish white background", "jellyfish isolated white"]},
            {"id": "lobster", "name": "Lobster", "queries": ["lobster isolated on white background", "lobster white background"]},
            {"id": "stingray", "name": "Stingray", "queries": ["stingray white background", "stingray isolated on white"]},
            {"id": "walrus", "name": "Walrus", "queries": ["walrus white background", "walrus isolated on white"]},
            {"id": "squid", "name": "Squid", "queries": ["squid isolated on white background", "squid white background"]},
            {"id": "otter", "name": "Sea Otter", "queries": ["sea otter white background", "otter isolated on white"]},
            {"id": "shrimp", "name": "Shrimp", "queries": ["shrimp isolated on white background", "prawn white background"]},
            {"id": "swordfish", "name": "Swordfish", "queries": ["swordfish white background", "marlin isolated on white"]},
            {"id": "pufferfish", "name": "Pufferfish", "queries": ["pufferfish white background", "blowfish isolated on white"]},
            {"id": "orca", "name": "Orca", "queries": ["killer whale white background", "orca isolated on white"]},
            {"id": "coral", "name": "Coral", "queries": ["sea coral white background", "coral isolated on white"]},
            {"id": "seagull", "name": "Seagull", "queries": ["seagull isolated on white background", "seagull white background"]},
            {"id": "clam", "name": "Clam", "queries": ["clam shell white background", "seashell isolated on white"]},
            {"id": "flamingo", "name": "Flamingo", "queries": ["flamingo isolated on white background", "flamingo white background"]},
            {"id": "pelican", "name": "Pelican", "queries": ["pelican isolated on white background", "pelican white background"]},
            {"id": "nautilus", "name": "Nautilus", "queries": ["nautilus shell white background", "nautilus isolated on white"]},
            {"id": "manatee", "name": "Manatee", "queries": ["manatee white background", "sea cow isolated on white"]},
            {"id": "eel", "name": "Moray Eel", "queries": ["moray eel white background", "eel isolated on white"]},
            {"id": "hermit_crab", "name": "Hermit Crab", "queries": ["hermit crab white background", "hermit crab isolated on white"]},
            {"id": "sea_lion", "name": "Sea Lion", "queries": ["sea lion white background", "sea lion isolated on white"]}
        ]
    },
    {
        "id": "fruits",
        "name": "Fruits & Berries",
        "items": [
            {"id": "strawberry", "name": "Strawberry", "queries": ["strawberry isolated on white background", "strawberry white background"]},
            {"id": "orange", "name": "Orange", "queries": ["orange fruit isolated on white background", "orange fruit white background"]},
            {"id": "red_apple", "name": "Red Apple", "queries": ["red apple isolated on white background", "red apple white background"]},
            {"id": "green_apple", "name": "Green Apple", "queries": ["green apple isolated on white background", "granny smith white background"]},
            {"id": "banana", "name": "Banana", "queries": ["banana isolated on white background", "single banana white background"]},
            {"id": "grapes", "name": "Grapes", "queries": ["grapes bunch isolated on white background", "grapes white background"]},
            {"id": "watermelon", "name": "Watermelon", "queries": ["watermelon slice isolated on white background", "watermelon white background"]},
            {"id": "mango", "name": "Mango", "queries": ["mango fruit isolated on white background", "mango white background"]},
            {"id": "pineapple", "name": "Pineapple", "queries": ["pineapple isolated on white background", "pineapple white background"]},
            {"id": "cherry", "name": "Cherry", "queries": ["cherries isolated on white background", "cherry fruit white background"]},
            {"id": "peach", "name": "Peach", "queries": ["peach fruit isolated on white background", "peach white background"]},
            {"id": "pear", "name": "Pear", "queries": ["pear fruit isolated on white background", "pear white background"]},
            {"id": "blueberry", "name": "Blueberry", "queries": ["blueberries isolated on white background", "blueberry white background"]},
            {"id": "lemon", "name": "Lemon", "queries": ["lemon isolated on white background", "lemon fruit white background"]},
            {"id": "lime", "name": "Lime", "queries": ["lime fruit isolated on white background", "lime white background"]},
            {"id": "kiwi", "name": "Kiwi", "queries": ["kiwi fruit isolated on white background", "kiwifruit white background"]},
            {"id": "plum", "name": "Plum", "queries": ["plum fruit isolated on white background", "plum white background"]},
            {"id": "coconut", "name": "Coconut", "queries": ["coconut isolated on white background", "whole coconut white background"]},
            {"id": "papaya", "name": "Papaya", "queries": ["papaya fruit isolated on white background", "papaya white background"]},
            {"id": "raspberry", "name": "Raspberry", "queries": ["raspberry isolated on white background", "raspberries white background"]},
            {"id": "blackberry", "name": "Blackberry", "queries": ["blackberry fruit isolated on white background", "blackberries white background"]},
            {"id": "pomegranate", "name": "Pomegranate", "queries": ["pomegranate isolated on white background", "pomegranate white background"]},
            {"id": "fig", "name": "Fig", "queries": ["fig fruit isolated on white background", "fig white background"]},
            {"id": "apricot", "name": "Apricot", "queries": ["apricot fruit isolated on white background", "apricot white background"]},
            {"id": "guava", "name": "Guava", "queries": ["guava fruit isolated on white background", "guava white background"]},
            {"id": "grapefruit", "name": "Grapefruit", "queries": ["grapefruit isolated on white background", "grapefruit white background"]},
            {"id": "cranberry", "name": "Cranberry", "queries": ["cranberries isolated on white background", "cranberry white background"]},
            {"id": "cantaloupe", "name": "Melon", "queries": ["cantaloupe melon isolated on white background", "melon white background"]},
            {"id": "dragonfruit", "name": "Dragon Fruit", "queries": ["pitaya dragon fruit isolated on white background", "dragonfruit white background"]},
            {"id": "passion_fruit", "name": "Passion Fruit", "queries": ["passion fruit isolated on white background", "maracuja white background"]}
        ]
    },
    {
        "id": "vegetables",
        "name": "Vegetables",
        "items": [
            {"id": "carrot", "name": "Carrot", "queries": ["carrot isolated on white background", "fresh carrot white background"]},
            {"id": "broccoli", "name": "Broccoli", "queries": ["broccoli isolated on white background", "broccoli white background"]},
            {"id": "corn", "name": "Corn", "queries": ["corn on the cob isolated on white background", "maize white background"]},
            {"id": "tomato", "name": "Tomato", "queries": ["red tomato isolated on white background", "tomato white background"]},
            {"id": "potato", "name": "Potato", "queries": ["potato isolated on white background", "raw potato white background"]},
            {"id": "cucumber", "name": "Cucumber", "queries": ["cucumber isolated on white background", "cucumber white background"]},
            {"id": "peas", "name": "Peas", "queries": ["pea pod isolated on white background", "green peas white background"]},
            {"id": "pumpkin", "name": "Pumpkin", "queries": ["pumpkin isolated on white background", "orange pumpkin white background"]},
            {"id": "eggplant", "name": "Eggplant", "queries": ["aubergine eggplant isolated on white background", "eggplant white background"]},
            {"id": "onion", "name": "Onion", "queries": ["yellow onion isolated on white background", "onion bulb white background"]},
            {"id": "bell_pepper", "name": "Bell Pepper", "queries": ["red bell pepper isolated on white background", "paprika white background"]},
            {"id": "mushroom", "name": "Mushroom", "queries": ["champignon mushroom isolated on white background", "mushroom white background"]},
            {"id": "avocado", "name": "Avocado", "queries": ["avocado isolated on white background", "ripe avocado white background"]},
            {"id": "radish", "name": "Radish", "queries": ["red radish isolated on white background", "radishes white background"]},
            {"id": "garlic", "name": "Garlic", "queries": ["garlic bulb isolated on white background", "garlic white background"]},
            {"id": "spinach", "name": "Spinach", "queries": ["spinach leaves isolated on white background", "spinach white background"]},
            {"id": "lettuce", "name": "Lettuce", "queries": ["lettuce head isolated on white background", "salad lettuce white background"]},
            {"id": "cauliflower", "name": "Cauliflower", "queries": ["cauliflower isolated on white background", "cauliflower white background"]},
            {"id": "zucchini", "name": "Zucchini", "queries": ["courgette zucchini isolated on white background", "zucchini white background"]},
            {"id": "sweet_potato", "name": "Sweet Potato", "queries": ["sweet potato isolated on white background", "yam white background"]},
            {"id": "celery", "name": "Celery", "queries": ["celery stalk isolated on white background", "celery white background"]},
            {"id": "beetroot", "name": "Beetroot", "queries": ["beetroot isolated on white background", "red beet white background"]},
            {"id": "asparagus", "name": "Asparagus", "queries": ["asparagus spears isolated on white background", "asparagus white background"]},
            {"id": "cabbage", "name": "Cabbage", "queries": ["green cabbage isolated on white background", "cabbage head white background"]},
            {"id": "ginger", "name": "Ginger", "queries": ["ginger root isolated on white background", "ginger rhizome white background"]},
            {"id": "artichoke", "name": "Artichoke", "queries": ["globe artichoke isolated on white background", "artichoke white background"]},
            {"id": "turnip", "name": "Turnip", "queries": ["turnip root isolated on white background", "turnip white background"]},
            {"id": "green_beans", "name": "Green Beans", "queries": ["green beans isolated on white background", "french beans white background"]},
            {"id": "leek", "name": "Leek", "queries": ["leek vegetable isolated on white background", "leek white background"]},
            {"id": "butternut_squash", "name": "Squash", "queries": ["butternut squash isolated on white background", "squash white background"]}
        ]
    },
    {
        "id": "food_snacks",
        "name": "Food & Treats",
        "items": [
            {"id": "bread", "name": "Bread", "queries": ["loaf of bread isolated on white background", "bread white background"]},
            {"id": "cheese", "name": "Cheese", "queries": ["cheese wedge isolated on white background", "cheese white background"]},
            {"id": "milk", "name": "Milk", "queries": ["glass of milk isolated on white background", "milk glass white background"]},
            {"id": "egg", "name": "Fried Egg", "queries": ["fried egg isolated on white background", "sunny side up egg white background"]},
            {"id": "boiled_egg", "name": "Egg", "queries": ["boiled egg isolated on white background", "chicken egg white background"]},
            {"id": "pancake", "name": "Pancakes", "queries": ["pancakes stack isolated on white background", "pancake white background"]},
            {"id": "cookie", "name": "Cookie", "queries": ["chocolate chip cookie isolated on white background", "cookie white background"]},
            {"id": "cake", "name": "Cake", "queries": ["slice of cake isolated on white background", "birthday cake white background"]},
            {"id": "ice_cream", "name": "Ice Cream", "queries": ["ice cream cone isolated on white background", "ice cream white background"]},
            {"id": "sandwich", "name": "Sandwich", "queries": ["sandwich isolated on white background", "club sandwich white background"]},
            {"id": "soup", "name": "Soup", "queries": ["bowl of soup isolated on white background", "soup bowl white background"]},
            {"id": "donut", "name": "Donut", "queries": ["glazed donut isolated on white background", "doughnut white background"]},
            {"id": "waffle", "name": "Waffle", "queries": ["belgian waffle isolated on white background", "waffle white background"]},
            {"id": "rice", "name": "Rice", "queries": ["bowl of white rice isolated on white background", "rice bowl white background"]},
            {"id": "yogurt", "name": "Yogurt", "queries": ["cup of yogurt isolated on white background", "yogurt cup white background"]},
            {"id": "butter", "name": "Butter", "queries": ["stick of butter isolated on white background", "butter block white background"]},
            {"id": "pretzel", "name": "Pretzel", "queries": ["salted pretzel isolated on white background", "pretzel white background"]},
            {"id": "bagel", "name": "Bagel", "queries": ["plain bagel isolated on white background", "bagel white background"]},
            {"id": "croissant", "name": "Croissant", "queries": ["buttery croissant isolated on white background", "croissant white background"]},
            {"id": "popcorn", "name": "Popcorn", "queries": ["popcorn bowl isolated on white background", "popcorn white background"]},
            {"id": "muffin", "name": "Muffin", "queries": ["blueberry muffin isolated on white background", "muffin white background"]},
            {"id": "pie", "name": "Apple Pie", "queries": ["apple pie slice isolated on white background", "pie white background"]},
            {"id": "pizza", "name": "Pizza", "queries": ["slice of pizza isolated on white background", "pizza slice white background"]},
            {"id": "pasta", "name": "Pasta", "queries": ["plate of pasta isolated on white background", "spaghetti plate white background"]},
            {"id": "burger", "name": "Burger", "queries": ["cheeseburger isolated on white background", "hamburger white background"]},
            {"id": "french_fries", "name": "Fries", "queries": ["french fries isolated on white background", "chips fries white background"]},
            {"id": "jam", "name": "Jam", "queries": ["jar of jam isolated on white background", "jam jar white background"]},
            {"id": "honey", "name": "Honey", "queries": ["jar of honey isolated on white background", "honey jar white background"]},
            {"id": "cereal", "name": "Cereal", "queries": ["bowl of cereal with milk isolated on white background", "cereal bowl white background"]},
            {"id": "toast", "name": "Toast", "queries": ["slice of toast isolated on white background", "toasted bread white background"]}
        ]
    },
    {
        "id": "musical_instruments",
        "name": "Music & Instruments",
        "items": [
            {"id": "piano", "name": "Piano", "queries": ["grand piano isolated on white background", "piano white background"]},
            {"id": "guitar", "name": "Guitar", "queries": ["acoustic guitar isolated on white background", "guitar white background"]},
            {"id": "drum", "name": "Drum", "queries": ["snare drum isolated on white background", "drum white background"]},
            {"id": "trumpet", "name": "Trumpet", "queries": ["brass trumpet isolated on white background", "trumpet white background"]},
            {"id": "violin", "name": "Violin", "queries": ["wooden violin isolated on white background", "violin white background"]},
            {"id": "flute", "name": "Flute", "queries": ["silver flute isolated on white background", "flute white background"]},
            {"id": "xylophone", "name": "Xylophone", "queries": ["xylophone isolated on white background", "glockenspiel white background"]},
            {"id": "tambourine", "name": "Tambourine", "queries": ["tambourine isolated on white background", "tambourine white background"]},
            {"id": "harp", "name": "Harp", "queries": ["concert harp isolated on white background", "harp white background"]},
            {"id": "saxophone", "name": "Saxophone", "queries": ["alto saxophone isolated on white background", "saxophone white background"]},
            {"id": "bell", "name": "Bell", "queries": ["brass bell isolated on white background", "handbell white background"]},
            {"id": "triangle", "name": "Triangle", "queries": ["musical triangle isolated on white background", "triangle instrument white background"]},
            {"id": "maracas", "name": "Maracas", "queries": ["pair of maracas isolated on white background", "maracas white background"]},
            {"id": "accordion", "name": "Accordion", "queries": ["accordion instrument isolated on white background", "accordion white background"]},
            {"id": "clarinet", "name": "Clarinet", "queries": ["woodwind clarinet isolated on white background", "clarinet white background"]},
            {"id": "tuba", "name": "Tuba", "queries": ["brass tuba isolated on white background", "tuba white background"]},
            {"id": "cello", "name": "Cello", "queries": ["wooden cello isolated on white background", "violoncello white background"]},
            {"id": "banjo", "name": "Banjo", "queries": ["banjo instrument isolated on white background", "banjo white background"]},
            {"id": "harmonica", "name": "Harmonica", "queries": ["mouth organ harmonica isolated on white background", "harmonica white background"]},
            {"id": "recorder", "name": "Recorder", "queries": ["musical recorder flute isolated on white background", "recorder white background"]},
            {"id": "bongo_drums", "name": "Bongos", "queries": ["bongo drums isolated on white background", "bongos white background"]},
            {"id": "gong", "name": "Gong", "queries": ["brass gong isolated on white background", "gong white background"]},
            {"id": "ukulele", "name": "Ukulele", "queries": ["wooden ukulele isolated on white background", "ukulele white background"]},
            {"id": "french_horn", "name": "Horn", "queries": ["french horn isolated on white background", "french horn white background"]},
            {"id": "castanets", "name": "Castanets", "queries": ["wooden castanets isolated on white background", "castanets white background"]},
            {"id": "whistle", "name": "Whistle", "queries": ["metal whistle isolated on white background", "referee whistle white background"]},
            {"id": "cymbals", "name": "Cymbals", "queries": ["brass cymbals isolated on white background", "cymbal white background"]},
            {"id": "keyboard", "name": "Keyboard", "queries": ["electronic music keyboard isolated on white background", "synthesizer white background"]},
            {"id": "pan_flute", "name": "Pan Flute", "queries": ["pan flute pipes isolated on white background", "panpipes white background"]},
            {"id": "bass_drum", "name": "Bass Drum", "queries": ["bass drum isolated on white background", "marching drum white background"]}
        ]
    },
    {
        "id": "clothes_wearables",
        "name": "Clothes & Shoes",
        "items": [
            {"id": "shirt", "name": "T-Shirt", "queries": ["cotton t-shirt isolated on white background", "tshirt white background"]},
            {"id": "pants", "name": "Pants", "queries": ["blue trousers pants isolated on white background", "jeans white background"]},
            {"id": "dress", "name": "Dress", "queries": ["summer dress isolated on white background", "girl dress white background"]},
            {"id": "socks", "name": "Socks", "queries": ["pair of socks isolated on white background", "socks white background"]},
            {"id": "hat", "name": "Sun Hat", "queries": ["straw sun hat isolated on white background", "hat white background"]},
            {"id": "coat", "name": "Winter Coat", "queries": ["winter coat jacket isolated on white background", "coat white background"]},
            {"id": "scarf", "name": "Scarf", "queries": ["wool scarf isolated on white background", "winter scarf white background"]},
            {"id": "gloves", "name": "Gloves", "queries": ["pair of winter gloves isolated on white background", "gloves white background"]},
            {"id": "rain_boots", "name": "Boots", "queries": ["rubber rain boots isolated on white background", "wellington boots white background"]},
            {"id": "jacket", "name": "Jacket", "queries": ["denim jacket isolated on white background", "jacket white background"]},
            {"id": "pajamas", "name": "Pajamas", "queries": ["children pyjamas isolated on white background", "pajamas white background"]},
            {"id": "belt", "name": "Belt", "queries": ["leather belt isolated on white background", "belt white background"]},
            {"id": "sunglasses", "name": "Sunglasses", "queries": ["sunglasses isolated on white background", "sunglasses white background"]},
            {"id": "cap", "name": "Cap", "queries": ["baseball cap isolated on white background", "cap white background"]},
            {"id": "sweater", "name": "Sweater", "queries": ["knitted sweater jumper isolated on white background", "sweater white background"]},
            {"id": "skirt", "name": "Skirt", "queries": ["skirt clothing isolated on white background", "skirt white background"]},
            {"id": "raincoat", "name": "Raincoat", "queries": ["yellow raincoat isolated on white background", "raincoat white background"]},
            {"id": "mittens", "name": "Mittens", "queries": ["pair of mittens isolated on white background", "mittens white background"]},
            {"id": "tie", "name": "Necktie", "queries": ["necktie isolated on white background", "tie white background"]},
            {"id": "vest", "name": "Vest", "queries": ["puffer vest jacket isolated on white background", "vest white background"]},
            {"id": "shorts", "name": "Shorts", "queries": ["cotton shorts isolated on white background", "shorts white background"]},
            {"id": "apron", "name": "Apron", "queries": ["kitchen apron isolated on white background", "apron white background"]},
            {"id": "watch", "name": "Watch", "queries": ["wristwatch isolated on white background", "watch white background"]},
            {"id": "slippers", "name": "Slippers", "queries": ["house slippers isolated on white background", "slippers white background"]},
            {"id": "sandals", "name": "Sandals", "queries": ["summer sandals isolated on white background", "sandals white background"]},
            {"id": "beanie", "name": "Beanie", "queries": ["knitted beanie hat isolated on white background", "beanie white background"]},
            {"id": "overalls", "name": "Overalls", "queries": ["toddler overalls dungarees isolated on white background", "overalls white background"]},
            {"id": "diaper", "name": "Diaper", "queries": ["baby nappy diaper isolated on white background", "diaper white background"]},
            {"id": "swimsuit", "name": "Swimsuit", "queries": ["children swimwear swimsuit isolated on white background", "swimsuit white background"]},
            {"id": "bathrobe", "name": "Bathrobe", "queries": ["fluffy bathrobe isolated on white background", "robe white background"]}
        ]
    },
    {
        "id": "around_the_house",
        "name": "Around the House",
        "items": [
            {"id": "bed", "name": "Bed", "queries": ["bedroom bed isolated on white background", "bed white background"]},
            {"id": "chair", "name": "Chair", "queries": ["wooden chair isolated on white background", "chair white background"]},
            {"id": "table", "name": "Table", "queries": ["dining table isolated on white background", "table white background"]},
            {"id": "sofa", "name": "Sofa", "queries": ["couch sofa isolated on white background", "armchair white background"]},
            {"id": "lamp", "name": "Lamp", "queries": ["desk lamp isolated on white background", "table lamp white background"]},
            {"id": "door", "name": "Door", "queries": ["wooden house door isolated on white background", "door white background"]},
            {"id": "window", "name": "Window", "queries": ["house window frame isolated on white background", "window white background"]},
            {"id": "pillow", "name": "Pillow", "queries": ["fluffy bed pillow isolated on white background", "pillow white background"]},
            {"id": "blanket", "name": "Blanket", "queries": ["folded blanket isolated on white background", "blanket white background"]},
            {"id": "wall_clock", "name": "Clock", "queries": ["wall clock isolated on white background", "clock white background"]},
            {"id": "towel", "name": "Towel", "queries": ["folded bath towel isolated on white background", "towel white background"]},
            {"id": "soap", "name": "Soap", "queries": ["bar of soap isolated on white background", "soap bar white background"]},
            {"id": "toothbrush", "name": "Toothbrush", "queries": ["toothbrush isolated on white background", "toothbrush white background"]},
            {"id": "comb", "name": "Comb", "queries": ["hair comb isolated on white background", "comb white background"]},
            {"id": "cup", "name": "Cup", "queries": ["ceramic coffee mug cup isolated on white background", "cup white background"]},
            {"id": "bowl", "name": "Bowl", "queries": ["ceramic bowl isolated on white background", "bowl white background"]},
            {"id": "spoon", "name": "Spoon", "queries": ["metal spoon isolated on white background", "tablespoon white background"]},
            {"id": "fork", "name": "Fork", "queries": ["metal fork isolated on white background", "dinner fork white background"]},
            {"id": "plate", "name": "Plate", "queries": ["ceramic dinner plate isolated on white background", "plate white background"]},
            {"id": "pot", "name": "Cooking Pot", "queries": ["cooking pot with lid isolated on white background", "pot white background"]},
            {"id": "pan", "name": "Frying Pan", "queries": ["frying pan isolated on white background", "skillet white background"]},
            {"id": "box", "name": "Cardboard Box", "queries": ["cardboard box isolated on white background", "box white background"]},
            {"id": "trash_can", "name": "Trash Can", "queries": ["pedal trash bin isolated on white background", "rubbish bin white background"]},
            {"id": "key", "name": "Key", "queries": ["metal house key isolated on white background", "door key white background"]},
            {"id": "book", "name": "Book", "queries": ["closed hardcover book isolated on white background", "book white background"]},
            {"id": "telephone", "name": "Telephone", "queries": ["telephone isolated on white background", "vintage phone white background"]},
            {"id": "fan", "name": "Fan", "queries": ["electric desk fan isolated on white background", "fan white background"]},
            {"id": "rug", "name": "Rug", "queries": ["round floor rug carpet isolated on white background", "rug white background"]},
            {"id": "desk", "name": "Desk", "queries": ["wooden study desk isolated on white background", "desk white background"]},
            {"id": "wardrobe", "name": "Wardrobe", "queries": ["wooden wardrobe closet isolated on white background", "wardrobe white background"]}
        ]
    },
    {
        "id": "toys_play",
        "name": "Toys & Play",
        "items": [
            {"id": "teddy_bear", "name": "Teddy Bear", "queries": ["teddy bear toy isolated on white background", "teddy bear white background"]},
            {"id": "blocks", "name": "Toy Blocks", "queries": ["wooden toy building blocks isolated on white background", "toy blocks white background"]},
            {"id": "train_toy", "name": "Toy Train", "queries": ["wooden toy train engine isolated on white background", "toy train white background"]},
            {"id": "doll", "name": "Doll", "queries": ["baby doll toy isolated on white background", "doll white background"]},
            {"id": "robot_toy", "name": "Toy Robot", "queries": ["toy robot isolated on white background", "tin robot white background"]},
            {"id": "kite", "name": "Kite", "queries": ["colorful diamond kite isolated on white background", "kite white background"]},
            {"id": "yoyo", "name": "Yo-Yo", "queries": ["wooden yoyo toy isolated on white background", "yo-yo white background"]},
            {"id": "puzzle", "name": "Puzzle", "queries": ["jigsaw puzzle pieces isolated on white background", "puzzle white background"]},
            {"id": "balloon", "name": "Balloon", "queries": ["red rubber balloon with string isolated on white background", "balloon white background"]},
            {"id": "bubbles", "name": "Bubbles", "queries": ["soap bubbles isolated on white background", "bubble bottle toy white background"]},
            {"id": "crayons", "name": "Crayons", "queries": ["wax crayons isolated on white background", "crayons white background"]},
            {"id": "rocking_horse", "name": "Rocking Horse", "queries": ["wooden rocking horse isolated on white background", "rocking horse white background"]},
            {"id": "pinwheel", "name": "Pinwheel", "queries": ["colorful pinwheel toy isolated on white background", "windmill toy white background"]},
            {"id": "scooter", "name": "Scooter", "queries": ["kick scooter for kids isolated on white background", "scooter white background"]},
            {"id": "slide", "name": "Slide", "queries": ["playground plastic slide isolated on white background", "slide white background"]},
            {"id": "swing", "name": "Swing", "queries": ["playground swing seat isolated on white background", "swing white background"]},
            {"id": "toy_truck", "name": "Toy Truck", "queries": ["plastic dump truck toy isolated on white background", "toy truck white background"]},
            {"id": "stuffed_bunny", "name": "Bunny", "queries": ["plush bunny rabbit toy isolated on white background", "stuffed rabbit white background"]},
            {"id": "wand", "name": "Magic Wand", "queries": ["star magic wand toy isolated on white background", "magic wand white background"]},
            {"id": "sand_bucket", "name": "Bucket & Spade", "queries": ["beach toy bucket and spade isolated on white background", "sand bucket white background"]},
            {"id": "kaleidoscope", "name": "Kaleidoscope", "queries": ["kaleidoscope toy isolated on white background", "kaleidoscope white background"]},
            {"id": "marbles", "name": "Marbles", "queries": ["glass marbles isolated on white background", "marbles toy white background"]},
            {"id": "toy_plane", "name": "Toy Plane", "queries": ["wooden toy airplane isolated on white background", "toy airplane white background"]},
            {"id": "spinning_top", "name": "Spinning Top", "queries": ["spinning top toy isolated on white background", "whirligig white background"]},
            {"id": "playdough", "name": "Playdough", "queries": ["modeling clay playdough isolated on white background", "playdough white background"]},
            {"id": "water_gun", "name": "Water Gun", "queries": ["plastic water squirt gun toy isolated on white background", "water gun white background"]},
            {"id": "toy_car", "name": "Toy Car", "queries": ["diecast model toy car isolated on white background", "toy car white background"]},
            {"id": "tricycle", "name": "Tricycle", "queries": ["toddler tricycle isolated on white background", "tricycle white background"]},
            {"id": "stacking_rings", "name": "Stacking Rings", "queries": ["baby stacking rings toy isolated on white background", "pyramid toy white background"]},
            {"id": "windup_toy", "name": "Wind-up Toy", "queries": ["clockwork windup toy isolated on white background", "windup toy white background"]}
        ]
    },
    {
        "id": "nature_sky",
        "name": "Nature & Sky",
        "items": [
            {"id": "sun", "name": "Sun", "queries": ["sun illustration isolated on white background", "bright sun white background"]},
            {"id": "moon", "name": "Moon", "queries": ["full moon isolated on white background", "moon white background"]},
            {"id": "star", "name": "Star", "queries": ["golden star isolated on white background", "yellow star white background"]},
            {"id": "cloud", "name": "Cloud", "queries": ["fluffy white cloud isolated on white background", "cloud white background"]},
            {"id": "raindrops", "name": "Rain", "queries": ["water raindrops isolated on white background", "raindrops white background"]},
            {"id": "rainbow", "name": "Rainbow", "queries": ["rainbow arc isolated on white background", "rainbow white background"]},
            {"id": "snowflake", "name": "Snowflake", "queries": ["single ice snowflake isolated on white background", "snowflake white background"]},
            {"id": "lightning", "name": "Lightning", "queries": ["lightning bolt isolated on white background", "lightning white background"]},
            {"id": "mountain", "name": "Mountain", "queries": ["snowy mountain peak isolated on white background", "mountain white background"]},
            {"id": "river", "name": "River", "queries": ["flowing river water isolated on white background", "water stream white background"]},
            {"id": "leaf", "name": "Green Leaf", "queries": ["green tree leaf isolated on white background", "leaf white background"]},
            {"id": "autumn_leaf", "name": "Autumn Leaf", "queries": ["maple autumn leaf isolated on white background", "fall leaf white background"]},
            {"id": "rock", "name": "Stone", "queries": ["smooth river stone pebble isolated on white background", "rock white background"]},
            {"id": "seashell", "name": "Seashell", "queries": ["spiral seashell isolated on white background", "seashell white background"]},
            {"id": "volcano", "name": "Volcano", "queries": ["volcano mountain isolated on white background", "volcano white background"]},
            {"id": "waterfall", "name": "Waterfall", "queries": ["waterfall isolated on white background", "waterfall white background"]},
            {"id": "sand_dunes", "name": "Sand", "queries": ["sand dune pile isolated on white background", "sand white background"]},
            {"id": "pine_tree", "name": "Pine Tree", "queries": ["pine evergreen tree isolated on white background", "christmas tree white background"]},
            {"id": "island", "name": "Island", "queries": ["tropical island isolated on white background", "island white background"]},
            {"id": "earth", "name": "Earth", "queries": ["planet earth globe isolated on white background", "earth globe white background"]},
            {"id": "campfire", "name": "Campfire", "queries": ["bonfire campfire flames isolated on white background", "fire flame white background"]},
            {"id": "mushroom_nature", "name": "Forest Mushroom", "queries": ["fly agaric red mushroom isolated on white background", "toadstool white background"]},
            {"id": "acorn", "name": "Acorn", "queries": ["oak acorn isolated on white background", "acorn nut white background"]},
            {"id": "feather", "name": "Feather", "queries": ["bird feather isolated on white background", "feather white background"]},
            {"id": "icicle", "name": "Icicle", "queries": ["hanging icicles isolated on white background", "icicle ice white background"]},
            {"id": "flower_blossom", "name": "Flower", "queries": ["tulip flower blossom isolated on white background", "flower white background"]},
            {"id": "cactus", "name": "Cactus", "queries": ["potted desert cactus isolated on white background", "cactus white background"]},
            {"id": "sunflower", "name": "Sunflower", "queries": ["blooming sunflower isolated on white background", "sunflower white background"]},
            {"id": "palm_tree", "name": "Palm Tree", "queries": ["tropical palm tree isolated on white background", "palm tree white background"]},
            {"id": "pinecone", "name": "Pinecone", "queries": ["pine cone isolated on white background", "pinecone white background"]}
        ]
    },
    {
        "id": "bugs_insects",
        "name": "Bugs & Insects",
        "items": [
            {"id": "butterfly", "name": "Butterfly", "queries": ["monarch butterfly isolated on white background", "butterfly white background"]},
            {"id": "ladybug", "name": "Ladybug", "queries": ["ladybird ladybug isolated on white background", "ladybug white background"]},
            {"id": "bee", "name": "Honeybee", "queries": ["honey bee isolated on white background", "bee white background"]},
            {"id": "ant", "name": "Ant", "queries": ["worker ant insect isolated on white background", "ant white background"]},
            {"id": "caterpillar", "name": "Caterpillar", "queries": ["green caterpillar isolated on white background", "caterpillar white background"]},
            {"id": "dragonfly", "name": "Dragonfly", "queries": ["blue dragonfly isolated on white background", "dragonfly white background"]},
            {"id": "snail", "name": "Snail", "queries": ["garden snail shell isolated on white background", "snail white background"]},
            {"id": "grasshopper", "name": "Grasshopper", "queries": ["green grasshopper isolated on white background", "locust white background"]},
            {"id": "spider", "name": "Spider", "queries": ["garden spider isolated on white background", "spider white background"]},
            {"id": "beetle", "name": "Beetle", "queries": ["scarab beetle insect isolated on white background", "beetle white background"]},
            {"id": "firefly", "name": "Firefly", "queries": ["firefly lightning bug isolated on white background", "glowworm white background"]},
            {"id": "cricket", "name": "Cricket", "queries": ["field cricket insect isolated on white background", "cricket white background"]},
            {"id": "fly", "name": "Fly", "queries": ["housefly insect isolated on white background", "fly white background"]},
            {"id": "worm", "name": "Earthworm", "queries": ["earthworm isolated on white background", "worm white background"]},
            {"id": "centipede", "name": "Centipede", "queries": ["centipede isolated on white background", "centipede white background"]},
            {"id": "moth", "name": "Moth", "queries": ["silk moth isolated on white background", "moth insect white background"]},
            {"id": "praying_mantis", "name": "Praying Mantis", "queries": ["praying mantis isolated on white background", "mantis white background"]},
            {"id": "cicada", "name": "Cicada", "queries": ["cicada insect isolated on white background", "cicada white background"]},
            {"id": "wasp", "name": "Wasp", "queries": ["yellowjacket wasp isolated on white background", "wasp insect white background"]},
            {"id": "bumblebee", "name": "Bumblebee", "queries": ["fluffy bumblebee isolated on white background", "bumblebee white background"]},
            {"id": "flea", "name": "Flea", "queries": ["flea insect white background", "flea bug isolated on white"]},
            {"id": "stag_beetle", "name": "Stag Beetle", "queries": ["stag beetle isolated on white background", "stag beetle white background"]},
            {"id": "stick_insect", "name": "Stick Insect", "queries": ["walking stick insect isolated on white background", "stick insect white background"]},
            {"id": "leaf_insect", "name": "Leaf Insect", "queries": ["phyllium leaf insect isolated on white background", "leaf insect white background"]},
            {"id": "millipede", "name": "Millipede", "queries": ["millipede isolated on white background", "millipede white background"]},
            {"id": "june_bug", "name": "June Beetle", "queries": ["cockchafer june bug isolated on white background", "maybug white background"]},
            {"id": "weevil", "name": "Weevil", "queries": ["weevil beetle isolated on white background", "weevil white background"]},
            {"id": "shield_bug", "name": "Shield Bug", "queries": ["green shield bug isolated on white background", "stink bug white background"]},
            {"id": "pill_bug", "name": "Pill Bug", "queries": ["woodlouse pill bug isolated on white background", "roly poly bug white background"]},
            {"id": "mayfly", "name": "Mayfly", "queries": ["mayfly insect isolated on white background", "mayfly white background"]}
        ]
    }
]

USER_AGENT = "TrueTouchKidsApp/1.0 (Sensory early learning mobile application)"

def fetch_commons_thumb(query):
    """Search Wikimedia Commons and return the thumbnail URL."""
    params = {
        'action': 'query',
        'generator': 'search',
        'gsrsearch': query,
        'gsrnamespace': 6,
        'gsrlimit': 6,
        'prop': 'imageinfo',
        'iiprop': 'url|mime',
        'iiurlwidth': 900,
        'format': 'json'
    }
    url = 'https://commons.wikimedia.org/w/api.php?' + urllib.parse.urlencode(params)
    req = urllib.request.Request(url, headers={'User-Agent': USER_AGENT})
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            data = json.loads(resp.read().decode('utf-8'))
            pages = data.get('query', {}).get('pages', {})
            for p in pages.values():
                title = p.get('title', '').lower()
                # Skip PDFs, text documents, or maps
                if title.endswith(('.pdf', '.djvu', '.svg')):
                    continue
                for ii in p.get('imageinfo', []):
                    mime = ii.get('mime', '')
                    t = ii.get('thumburl') or ii.get('url')
                    if t:
                        clean_url = t.split('?')[0].lower()
                        if mime.startswith('image/') and not clean_url.endswith('.svg'):
                            return t
    except Exception as e:
        print(f"      [Query error for '{query}']: {e}")
    return None

def download_image_bytes(url):
    """Download image bytes with headers."""
    req = urllib.request.Request(url, headers={'User-Agent': USER_AGENT})
    with urllib.request.urlopen(req, timeout=15) as resp:
        return resp.read()

def process_and_isolate_image(raw_bytes, canvas_size=640, target_box=512):
    """
    1. Loads raw image.
    2. Runs rembg to isolate object.
    3. Resizes object to fit target_box (safe 10% breathing margin).
    4. Centers on pure white (#FFFFFF) canvas of canvas_size x canvas_size.
    """
    input_img = Image.open(io.BytesIO(raw_bytes)).convert('RGB')
    
    # AI segmentation background removal
    segmented = rembg.remove(input_img)
    
    # Crop to non-transparent bounding box
    bbox = segmented.getbbox()
    if bbox:
        segmented = segmented.crop(bbox)
        
    # Scale object to fit nicely inside target_box x target_box
    w, h = segmented.size
    ratio = min(target_box / w, target_box / h)
    new_w, new_h = max(1, int(w * ratio)), max(1, int(h * ratio))
    scaled = segmented.resize((new_w, new_h), Image.Resampling.LANCZOS)
    
    # Composite onto solid white 640x640 canvas
    canvas = Image.new('RGB', (canvas_size, canvas_size), (255, 255, 255))
    offset = ((canvas_size - new_w) // 2, (canvas_size - new_h) // 2)
    canvas.paste(scaled, offset, scaled)
    return canvas

def update_board_book_content_json(repo_root):
    """Update assets/modules/board_book/content.json with the 10 categories and items."""
    content_file = os.path.join(repo_root, "assets", "modules", "board_book", "content.json")
    with open(content_file, "r", encoding="utf-8") as f:
        data = json.load(f)
        
    existing_cats = {c["id"]: c for c in data.get("categories", [])}
    
    for cat in CATEGORIES:
        cid = cat["id"]
        cat_items = []
        for it in cat["items"]:
            iid = it["id"]
            img_rel = f"assets/modules/board_book/images/{cid}/{iid}.webp"
            cat_items.append({
                "id": iid,
                "name": it["name"],
                "image": img_rel
            })
            
        existing_cats[cid] = {
            "id": cid,
            "name": cat["name"],
            "items": cat_items
        }
        
    data["categories"] = list(existing_cats.values())
    
    with open(content_file, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=4)
        
    print(f"✨ Successfully updated {content_file} with {len(data['categories'])} total categories!")

def main():
    parser = argparse.ArgumentParser(description="Fetch and process kids-friendly realistic photos.")
    parser.add_argument("--category", type=str, help="Process specific category ID only")
    parser.add_argument("--limit", type=int, default=30, help="Max items per category to process")
    parser.add_argument("--force", action="store_true", help="Overwrite existing webp files")
    parser.add_argument("--update-json", action="store_true", help="Update content.json file")
    args = parser.parse_args()

    repo_root = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    base_img_dir = os.path.join(repo_root, "assets", "modules", "board_book", "images")

    selected_categories = [c for c in CATEGORIES if not args.category or c["id"] == args.category]

    if not selected_categories:
        print(f"Error: Category '{args.category}' not found!")
        return

    print(f"Starting fetch and isolation for {len(selected_categories)} categories (limit: {args.limit} items each)...")

    for cat in selected_categories:
        cid = cat["id"]
        cname = cat["name"]
        cat_dir = os.path.join(base_img_dir, cid)
        os.makedirs(cat_dir, exist_ok=True)
        print(f"\n📂 Category: {cname} ({cid})")

        items = cat["items"][:args.limit]
        for idx, item in enumerate(items, 1):
            iid = item["id"]
            iname = item["name"]
            out_file = os.path.join(cat_dir, f"{iid}.webp")

            if os.path.exists(out_file) and not args.force and os.path.getsize(out_file) > 1000:
                print(f"  [{idx}/{len(items)}] ⏩ {iname} already exists, skipping.")
                continue

            print(f"  [{idx}/{len(items)}] 🔍 Searching for {iname} ({iid})...")
            thumb_url = None
            for q in item["queries"]:
                thumb_url = fetch_commons_thumb(q)
                if thumb_url:
                    break

            if not thumb_url:
                print(f"  ❌ Could not find open image for '{iname}'.")
                continue

            try:
                raw_bytes = download_image_bytes(thumb_url)
                final_img = process_and_isolate_image(raw_bytes)
                final_img.save(out_file, "WEBP", quality=85, method=6)
                size_kb = os.path.getsize(out_file) / 1024
                print(f"  ✅ Saved: {iid}.webp ({size_kb:.1f} KB)")
            except Exception as e:
                print(f"  ❌ Error processing '{iname}': {e}")

    if args.update_json:
        update_board_book_content_json(repo_root)

if __name__ == "__main__":
    main()

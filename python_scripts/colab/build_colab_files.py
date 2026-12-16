import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
RUNPOD_DIR = os.path.abspath(os.path.join(HERE, "..", "runpod"))

BASE_STYLE = (
    "A single friendly, realistic studio photograph of {subject}, centered in frame, "
    "isolated on a pure seamless solid white (#FFFFFF) background with a soft subtle contact shadow underneath, "
    "bright even studio lighting, sharp focus, clean edges, toddler-friendly, no text, no watermarks, "
    "no props, no background scenery"
)

CATALOG = [
    # farm_animals (+7 -> 15)
    ("farm_animals", "rabbit", "Rabbit", 1, "a soft fluffy white-and-tan bunny rabbit sitting upright"),
    ("farm_animals", "goat", "Goat", 2, "a friendly white-and-brown farm goat standing in full side-three-quarter view"),
    ("farm_animals", "donkey", "Donkey", 2, "a gentle gray farm donkey standing in full side-three-quarter view"),
    ("farm_animals", "turkey", "Turkey", 2, "a colorful farm turkey standing with fanned tail feathers"),
    ("farm_animals", "rooster", "Rooster", 2, "a colorful farm rooster with red comb standing in side view"),
    ("farm_animals", "goose", "Goose", 2, "a clean white farm goose standing in full side view"),
    ("farm_animals", "calf", "Calf", 1, "a cute spotted baby cow calf standing facing slightly forward"),

    # wild_animals (+13 -> 20)
    ("wild_animals", "monkey", "Monkey", 1, "a cute brown monkey sitting upright with a friendly face"),
    ("wild_animals", "panda", "Panda", 1, "a cute giant panda bear sitting upright facing forward"),
    ("wild_animals", "kangaroo", "Kangaroo", 2, "a friendly brown kangaroo standing upright in three-quarter view"),
    ("wild_animals", "hippo", "Hippo", 2, "a friendly hippopotamus standing in full side-three-quarter view"),
    ("wild_animals", "rhino", "Rhino", 2, "a gray rhinoceros standing in full side-three-quarter view"),
    ("wild_animals", "fox", "Fox", 2, "a cute orange red fox sitting upright with a fluffy tail"),
    ("wild_animals", "wolf", "Wolf", 2, "a friendly gray wolf standing in full side-three-quarter view"),
    ("wild_animals", "deer", "Deer", 2, "a gentle brown deer fawn standing in full view"),
    ("wild_animals", "koala", "Koala", 2, "a cute fluffy gray koala bear sitting facing forward"),
    ("wild_animals", "cheetah", "Cheetah", 2, "a spotted cheetah sitting upright in three-quarter view"),
    ("wild_animals", "camel", "Camel", 2, "a brown camel standing in full side view"),
    ("wild_animals", "gorilla", "Gorilla", 2, "a friendly black-and-silver gorilla sitting upright"),
    ("wild_animals", "owl", "Owl", 2, "a cute brown-and-white barn owl perched upright facing forward"),

    # vehicles (+13 -> 20)
    ("vehicles", "helicopter", "Helicopter", 2, "a bright red-and-white rescue helicopter in three-quarter side view"),
    ("vehicles", "tractor", "Tractor", 1, "a bright green farm tractor with big wheels in three-quarter side view"),
    ("vehicles", "ambulance", "Ambulance", 2, "a clean white-and-red ambulance van in three-quarter front-side view"),
    ("vehicles", "police_car", "Police Car", 2, "a clean black-and-white police car in three-quarter front-side view"),
    ("vehicles", "motorcycle", "Motorcycle", 2, "a bright blue sport motorcycle in clean side view"),
    ("vehicles", "scooter", "Scooter", 2, "a bright red kids kick scooter in clean three-quarter view"),
    ("vehicles", "submarine", "Submarine", 2, "a bright yellow toy-clean realistic submarine in clean side view"),
    ("vehicles", "rocket", "Rocket", 2, "a bright red-and-white space rocket standing upright"),
    ("vehicles", "dump_truck", "Dump Truck", 1, "a bright yellow dump truck in three-quarter front-side view"),
    ("vehicles", "excavator", "Excavator", 2, "a bright yellow construction excavator in three-quarter side view"),
    ("vehicles", "taxi", "Taxi", 2, "a bright yellow city taxi cab in three-quarter front-side view"),
    ("vehicles", "canoe", "Canoe", 2, "a smooth wooden canoe in clean three-quarter side view"),
    ("vehicles", "hot_air_balloon", "Hot Air Balloon", 2, "a colorful striped hot air balloon floating upright"),

    # everyday_objects (+16 -> 20)
    ("everyday_objects", "book", "Book", 1, "a colorful hardcover children picture book slightly angled"),
    ("everyday_objects", "toothbrush", "Toothbrush", 1, "a bright blue-and-white kids toothbrush"),
    ("everyday_objects", "cup", "Cup", 1, "a bright yellow ceramic mug cup"),
    ("everyday_objects", "plate", "Plate", 1, "a clean round white-and-blue ceramic dinner plate"),
    ("everyday_objects", "bowl", "Bowl", 1, "a clean round pastel ceramic cereal bowl"),
    ("everyday_objects", "key", "Key", 1, "a single shiny brass house key"),
    ("everyday_objects", "umbrella", "Umbrella", 2, "a bright rainbow-colored open umbrella"),
    ("everyday_objects", "glasses", "Glasses", 2, "a pair of clean blue-framed eyeglasses"),
    ("everyday_objects", "backpack", "Backpack", 2, "a cute bright red-and-blue kids school backpack"),
    ("everyday_objects", "scissors", "Scissors", 3, "a pair of rounded-tip yellow kids craft scissors"),
    ("everyday_objects", "pencil", "Pencil", 2, "a single sharpened yellow wooden pencil with pink eraser"),
    ("everyday_objects", "crayon", "Crayon", 1, "a single bright red wax crayon"),
    ("everyday_objects", "hat", "Hat", 1, "a cute woven straw sun hat with a blue ribbon"),
    ("everyday_objects", "watch", "Watch", 2, "a simple colorful kids analog wristwatch"),
    ("everyday_objects", "phone", "Phone", 2, "a classic bright red toy-clean landline telephone"),
    ("everyday_objects", "lamp", "Lamp", 2, "a cozy pastel bedside table lamp"),

    # nature (+16 -> 20)
    ("nature", "sun", "Sun", 1, "a bright golden-yellow glowing sun sphere"),
    ("nature", "moon", "Moon", 1, "a bright glowing full moon sphere"),
    ("nature", "cloud", "Cloud", 1, "a single fluffy white cumulus cloud"),
    ("nature", "rainbow", "Rainbow", 1, "a vibrant curved seven-color rainbow arc"),
    ("nature", "leaf", "Leaf", 1, "a single fresh bright green tree leaf"),
    ("nature", "rock", "Rock", 1, "a smooth rounded gray river stone pebble"),
    ("nature", "seashell", "Seashell", 2, "a single spiral pink-and-cream seashell"),
    ("nature", "mushroom", "Mushroom", 2, "a cute red-and-white spotted toadstool mushroom"),
    ("nature", "cactus", "Cactus", 2, "a small green potted desert cactus"),
    ("nature", "sunflower", "Sunflower", 1, "a single bright yellow blooming sunflower with green stem"),
    ("nature", "pinecone", "Pinecone", 2, "a single natural brown pinecone"),
    ("nature", "feather", "Feather", 2, "a single soft colorful bird feather"),
    ("nature", "acorn", "Acorn", 2, "a single brown oak acorn nut"),
    ("nature", "snowflake", "Snowflake", 2, "a single intricate crystal white-and-ice-blue snowflake"),
    ("nature", "palm_tree", "Palm Tree", 2, "a single green tropical palm tree"),
    ("nature", "waterfall", "Waterfall", 2, "a clean miniature rock-and-water cascade cutout"),

    # fruits (+11 -> 20)
    ("fruits", "orange", "Orange", 1, "a single fresh round bright orange citrus fruit"),
    ("fruits", "pineapple", "Pineapple", 1, "a single fresh golden pineapple with green leafy crown"),
    ("fruits", "cherry", "Cherry", 1, "a pair of glossy red cherries joined by green stems"),
    ("fruits", "peach", "Peach", 2, "a single ripe fuzzy orange-pink peach"),
    ("fruits", "pear", "Pear", 1, "a single fresh green-yellow ripe pear"),
    ("fruits", "lemon", "Lemon", 1, "a single bright yellow fresh lemon"),
    ("fruits", "coconut", "Coconut", 2, "a single brown whole coconut"),
    ("fruits", "papaya", "Papaya", 2, "a single ripe yellow-orange papaya fruit"),
    ("fruits", "pomegranate", "Pomegranate", 2, "a single glossy ruby-red pomegranate"),
    ("fruits", "blueberry", "Blueberry", 1, "a small cluster of fresh plump blueberries"),
    ("fruits", "fig", "Fig", 2, "a single fresh purple fig fruit"),

    # vegetables (+13 -> 20)
    ("vegetables", "corn", "Corn", 1, "a single fresh yellow corn on the cob with peeled green husk leaves"),
    ("vegetables", "tomato", "Tomato", 1, "a single ripe glossy red tomato with a small green stem"),
    ("vegetables", "potato", "Potato", 1, "a single clean golden-brown raw potato"),
    ("vegetables", "onion", "Onion", 2, "a single whole golden-brown onion bulb"),
    ("vegetables", "eggplant", "Eggplant", 2, "a single glossy purple eggplant with green cap"),
    ("vegetables", "cucumber", "Cucumber", 1, "a single fresh green cucumber"),
    ("vegetables", "cabbage", "Cabbage", 2, "a single fresh round green cabbage head"),
    ("vegetables", "cauliflower", "Cauliflower", 2, "a single fresh white cauliflower head with green leaves"),
    ("vegetables", "radish", "Radish", 2, "a single bright red radish with green leafy top"),
    ("vegetables", "garlic", "Garlic", 2, "a single whole white garlic bulb"),
    ("vegetables", "avocado", "Avocado", 2, "a single whole ripe dark-green avocado"),
    ("vegetables", "mushroom_veg", "Mushroom", 2, "a single fresh white button mushroom"),
    ("vegetables", "spinach", "Spinach", 2, "a small neat bunch of fresh green spinach leaves"),

    # food_snacks (+15 -> 20)
    ("food_snacks", "cheese", "Cheese", 1, "a single yellow swiss cheese wedge with holes"),
    ("food_snacks", "milk", "Milk", 1, "a single clear glass of fresh white milk"),
    ("food_snacks", "cookie", "Cookie", 1, "a single round golden chocolate chip cookie"),
    ("food_snacks", "cake", "Cake", 1, "a cute frosted birthday cake with colorful sprinkles"),
    ("food_snacks", "donut", "Donut", 1, "a single pink-frosted glazed donut with colorful sprinkles"),
    ("food_snacks", "pizza", "Pizza", 1, "a single triangular slice of melted cheese pepperoni pizza"),
    ("food_snacks", "sandwich", "Sandwich", 2, "a neat triangle-cut club sandwich"),
    ("food_snacks", "pancake", "Pancakes", 1, "a neat stack of three golden pancakes with butter pat"),
    ("food_snacks", "waffle", "Waffle", 2, "a single golden square belgian waffle"),
    ("food_snacks", "muffin", "Muffin", 2, "a single golden-brown blueberry muffin in paper liner"),
    ("food_snacks", "croissant", "Croissant", 2, "a single flaky golden-brown butter croissant"),
    ("food_snacks", "popcorn", "Popcorn", 2, "a red-and-white striped cup of fluffy white popcorn"),
    ("food_snacks", "pretzel", "Pretzel", 2, "a single golden baked soft pretzel"),
    ("food_snacks", "yogurt", "Yogurt", 2, "a small white bowl of creamy yogurt topped with berries"),
    ("food_snacks", "honey", "Honey", 2, "a clear glass jar of golden honey with wooden dipper"),

    # sea_creatures (+6 -> 20)
    ("sea_creatures", "dolphin", "Dolphin", 1, "a friendly gray-blue dolphin leaping gracefully"),
    ("sea_creatures", "crab", "Crab", 1, "a bright red ocean crab with two claws facing forward"),
    ("sea_creatures", "seahorse", "Seahorse", 2, "a golden-orange seahorse in clean side view"),
    ("sea_creatures", "penguin", "Penguin", 1, "a cute black-and-white penguin standing upright"),
    ("sea_creatures", "pufferfish", "Pufferfish", 2, "a cute round spiky tan pufferfish"),
    ("sea_creatures", "orca", "Orca", 2, "a black-and-white killer whale orca in three-quarter view"),

    # musical_instruments (+20)
    ("musical_instruments", "piano", "Piano", 2, "a glossy black grand piano in three-quarter view"),
    ("musical_instruments", "guitar", "Guitar", 1, "a classic wooden acoustic guitar standing upright"),
    ("musical_instruments", "drum", "Drum", 1, "a bright red-and-silver toy-clean snare drum with drumsticks"),
    ("musical_instruments", "trumpet", "Trumpet", 2, "a shiny golden brass trumpet"),
    ("musical_instruments", "violin", "Violin", 2, "a polished wooden violin with bow"),
    ("musical_instruments", "flute", "Flute", 2, "a shiny silver concert flute"),
    ("musical_instruments", "xylophone", "Xylophone", 1, "a colorful rainbow wooden kids xylophone with mallets"),
    ("musical_instruments", "tambourine", "Tambourine", 1, "a round wooden tambourine with metal jingles"),
    ("musical_instruments", "harp", "Harp", 2, "an elegant golden wooden classical harp"),
    ("musical_instruments", "saxophone", "Saxophone", 2, "a shiny golden brass saxophone"),
    ("musical_instruments", "triangle", "Triangle", 2, "a silver metal musical triangle with striker"),
    ("musical_instruments", "maracas", "Maracas", 1, "a pair of colorful painted wooden maracas"),
    ("musical_instruments", "accordion", "Accordion", 2, "a bright red-and-black folk accordion"),
    ("musical_instruments", "clarinet", "Clarinet", 2, "a black-and-silver woodwind clarinet"),
    ("musical_instruments", "ukulele", "Ukulele", 2, "a small warm-brown wooden ukulele"),
    ("musical_instruments", "bongo_drums", "Bongos", 2, "a pair of wooden bongo drums"),
    ("musical_instruments", "banjo", "Banjo", 2, "a round-bodied wooden banjo"),
    ("musical_instruments", "cello", "Cello", 2, "a polished wooden cello upright"),
    ("musical_instruments", "harmonica", "Harmonica", 2, "a shiny silver metal harmonica"),
    ("musical_instruments", "bell", "Handbell", 1, "a shiny brass handbell with wooden handle"),

    # clothes_wearables (+20)
    ("clothes_wearables", "shirt", "T-Shirt", 1, "a neat bright blue cotton kids t-shirt laid flat"),
    ("clothes_wearables", "pants", "Jeans", 1, "a neat pair of blue denim jeans laid flat"),
    ("clothes_wearables", "dress", "Dress", 1, "a cute pastel pink summer dress"),
    ("clothes_wearables", "socks", "Socks", 1, "a pair of colorful striped cotton socks"),
    ("clothes_wearables", "hat_sun", "Sun Hat", 1, "a wide-brim woven straw sun hat"),
    ("clothes_wearables", "jacket", "Jacket", 2, "a bright red kids zip-up puffer jacket"),
    ("clothes_wearables", "rain_boots", "Boots", 1, "a pair of bright yellow rubber rain boots"),
    ("clothes_wearables", "scarf", "Scarf", 2, "a cozy knitted red-and-white winter scarf"),
    ("clothes_wearables", "gloves", "Gloves", 2, "a pair of cozy blue knitted winter gloves"),
    ("clothes_wearables", "cap", "Baseball Cap", 1, "a bright red-and-white kids baseball cap"),
    ("clothes_wearables", "skirt", "Skirt", 2, "a cute pleated navy-blue skirt"),
    ("clothes_wearables", "sweater", "Sweater", 2, "a cozy knitted yellow wool sweater"),
    ("clothes_wearables", "raincoat", "Raincoat", 2, "a bright yellow hooded raincoat"),
    ("clothes_wearables", "mittens", "Mittens", 1, "a pair of cozy red knitted wool mittens"),
    ("clothes_wearables", "shorts", "Shorts", 1, "a neat pair of bright blue cotton summer shorts"),
    ("clothes_wearables", "sandals", "Sandals", 2, "a pair of colorful kids summer sandals"),
    ("clothes_wearables", "pajamas", "Pajamas", 1, "a cute star-patterned kids pajama set"),
    ("clothes_wearables", "overalls", "Overalls", 2, "a pair of classic blue denim bib overalls"),
    ("clothes_wearables", "beanie", "Beanie", 2, "a cozy knitted orange winter beanie hat with pom-pom"),
    ("clothes_wearables", "sunglasses", "Sunglasses", 2, "a pair of cute blue-framed kids sunglasses"),

    # around_the_house (+20)
    ("around_the_house", "bed", "Bed", 1, "a cozy wooden kids bed with neat blue-and-white bedding"),
    ("around_the_house", "chair", "Chair", 1, "a simple warm-oak wooden dining chair"),
    ("around_the_house", "table", "Dining Table", 1, "a simple clean wooden dining table"),
    ("around_the_house", "sofa", "Sofa", 1, "a cozy pastel blue living room sofa"),
    ("around_the_house", "door", "Door", 1, "a clean painted wooden house door with brass handle"),
    ("around_the_house", "window", "Window", 2, "a clean white-framed wooden house window"),
    ("around_the_house", "pillow", "Pillow", 1, "a single fluffy white cotton bed pillow"),
    ("around_the_house", "blanket", "Blanket", 1, "a neatly folded soft pastel-blue knit blanket"),
    ("around_the_house", "towel", "Bath Towel", 1, "a neatly folded fluffy white-and-mint bath towel"),
    ("around_the_house", "pot", "Cooking Pot", 2, "a shiny stainless-steel cooking pot with lid"),
    ("around_the_house", "trash_can", "Trash Can", 2, "a clean silver stainless-steel pedal trash bin"),
    ("around_the_house", "rug", "Carpet Rug", 2, "a clean round woven pastel floor rug"),
    ("around_the_house", "desk", "Study Desk", 2, "a clean light-wood kids study desk"),
    ("around_the_house", "wardrobe", "Wardrobe", 2, "a clean white wooden bedroom wardrobe closet"),
    ("around_the_house", "comb", "Hair Comb", 1, "a clean pastel-blue plastic hair comb"),
    ("around_the_house", "box", "Box", 1, "a clean closed brown cardboard box"),
    ("around_the_house", "fan", "Electric Fan", 2, "a clean white desk electric fan"),
    ("around_the_house", "mirror", "Mirror", 2, "a clean round wooden-framed wall mirror"),
    ("around_the_house", "kettle", "Kettle", 2, "a clean stainless-steel whistling tea kettle"),
    ("around_the_house", "toaster", "Toaster", 2, "a clean retro pastel-blue two-slice toaster"),

    # toys_play (+15)
    ("toys_play", "blocks", "Toy Blocks", 1, "a neat stack of colorful wooden alphabet building blocks"),
    ("toys_play", "train_toy", "Toy Train", 1, "a colorful wooden toy train locomotive"),
    ("toys_play", "doll", "Baby Doll", 1, "a cute smiling soft plush baby doll"),
    ("toys_play", "kite", "Kite", 1, "a bright colorful diamond kite with ribbon tail"),
    ("toys_play", "puzzle", "Jigsaw Puzzle", 2, "four colorful interlocking wooden jigsaw puzzle pieces"),
    ("toys_play", "rocking_horse", "Rocking Horse", 1, "a classic painted wooden rocking horse toy"),
    ("toys_play", "pinwheel", "Pinwheel", 1, "a bright rainbow-colored spinning pinwheel toy"),
    ("toys_play", "teddy_bear", "Teddy Bear", 1, "a cute soft brown plush teddy bear sitting upright"),
    ("toys_play", "yoyo", "Yo-Yo", 2, "a classic red wooden yo-yo toy"),
    ("toys_play", "balloon", "Balloon", 1, "a glossy bright red party balloon with white string"),
    ("toys_play", "robot_toy", "Toy Robot", 2, "a cute retro blue-and-red tin toy robot"),
    ("toys_play", "rubber_duck", "Rubber Duck", 1, "a classic bright yellow rubber bath duck"),
    ("toys_play", "spinning_top", "Spinning Top", 1, "a colorful striped wooden spinning top toy"),
    ("toys_play", "stacking_rings", "Stacking Rings", 1, "a rainbow wooden baby stacking rings tower"),
    ("toys_play", "playdough", "Playdough", 2, "three colorful tubs of modeling playdough"),

    # bugs_insects (+15)
    ("bugs_insects", "butterfly", "Butterfly", 1, "a vibrant orange-and-black monarch butterfly with open wings"),
    ("bugs_insects", "ladybug", "Ladybug", 1, "a cute glossy red ladybug with black spots"),
    ("bugs_insects", "bee", "Honeybee", 1, "a fuzzy yellow-and-black honeybee"),
    ("bugs_insects", "ant", "Ant", 1, "a single clean brown worker ant in side view"),
    ("bugs_insects", "caterpillar", "Caterpillar", 1, "a cute bright green fuzzy caterpillar"),
    ("bugs_insects", "dragonfly", "Dragonfly", 2, "an iridescent blue dragonfly with spread wings"),
    ("bugs_insects", "snail", "Garden Snail", 1, "a cute brown garden snail with spiral shell"),
    ("bugs_insects", "grasshopper", "Grasshopper", 2, "a bright green grasshopper in clean side view"),
    ("bugs_insects", "spider", "Garden Spider", 2, "a clean brown-and-tan garden spider"),
    ("bugs_insects", "beetle", "Beetle", 2, "a shiny iridescent green scarab beetle"),
    ("bugs_insects", "firefly", "Firefly", 2, "a cute firefly beetle with glowing yellow tail"),
    ("bugs_insects", "moth", "Moth", 2, "a soft cream-and-brown luna moth with open wings"),
    ("bugs_insects", "praying_mantis", "Praying Mantis", 2, "a bright green praying mantis standing upright"),
    ("bugs_insects", "bumblebee", "Bumblebee", 1, "a round fluffy yellow-and-black bumblebee"),
    ("bugs_insects", "millipede", "Millipede", 2, "a smooth brown-and-orange millipede"),
]

items_json = []
for cid, iid, name, min_age, subject in CATALOG:
    items_json.append({
        "cid": cid,
        "iid": iid,
        "name": name,
        "min_age": min_age,
        "prompt": BASE_STYLE.format(subject=subject),
    })

assert len(items_json) == 200, f"Expected 200, got {len(items_json)}"
with open(os.path.join(RUNPOD_DIR, "runpod_catalog.json"), "w", encoding="utf-8") as f:
    json.dump(items_json, f, indent=2, ensure_ascii=False)

# Build Colab .ipynb
nb = {
    "nbformat": 4,
    "nbformat_minor": 0,
    "metadata": {
        "colab": {"provenance": [], "gpuType": "T4"},
        "kernelspec": {"name": "python3", "display_name": "Python 3"},
        "accelerator": "GPU"
    },
    "cells": [
        {
            "cell_type": "markdown",
            "metadata": {},
            "source": [
                "# TrueTouch — Free Colab T4 Batch Generator (200 White-Background Images)\n",
                "Uses **SDXL-Lightning (4-step)** on a free **T4 GPU** (~16 GB VRAM) to generate 200 `1024x1024` `.webp` studio images on pure white backgrounds.\n",
                "\n",
                "**Before running:** Go to `Runtime -> Change runtime type -> T4 GPU`."
            ]
        },
        {
            "cell_type": "code",
            "execution_count": None,
            "metadata": {},
            "outputs": [],
            "source": [
                "!nvidia-smi\n",
                "!pip install -q diffusers transformers accelerate safetensors huggingface_hub pillow"
            ]
        },
        {
            "cell_type": "code",
            "execution_count": None,
            "metadata": {},
            "outputs": [],
            "source": [
                "import os, json, zipfile\n",
                "import torch\n",
                "from PIL import Image\n",
                "from diffusers import StableDiffusionXLPipeline, UNet2DConditionModel, EulerDiscreteScheduler\n",
                "from huggingface_hub import hf_hub_download\n",
                "from safetensors.torch import load_file\n",
                "\n",
                "base = 'stabilityai/stable-diffusion-xl-base-1.0'\n",
                "repo = 'ByteDance/SDXL-Lightning'\n",
                "ckpt = 'sdxl_lightning_4step_unet.safetensors'\n",
                "\n",
                "unet = UNet2DConditionModel.from_config(base, subfolder='unet').to('cuda', torch.float16)\n",
                "unet.load_state_dict(load_file(hf_hub_download(repo, ckpt), device='cuda'))\n",
                "\n",
                "pipe = StableDiffusionXLPipeline.from_pretrained(\n",
                "    base, unet=unet, torch_dtype=torch.float16, variant='fp16', use_safetensors=True\n",
                ").to('cuda')\n",
                "pipe.scheduler = EulerDiscreteScheduler.from_config(pipe.scheduler.config, timestep_spacing='trailing')\n",
                "pipe.vae.enable_slicing()\n",
                "pipe.set_progress_bar_config(disable=True)\n",
                "print('SDXL-Lightning 4-step pipeline ready!')"
            ]
        },
        {
            "cell_type": "code",
            "execution_count": None,
            "metadata": {},
            "outputs": [],
            "source": [
                f"CATALOG = {json.dumps(items_json, indent=2, ensure_ascii=False)}\n",
                "print(f'Loaded {len(CATALOG)} items across {len(set(x[\"cid\"] for x in CATALOG))} categories.')"
            ]
        },
        {
            "cell_type": "code",
            "execution_count": None,
            "metadata": {},
            "outputs": [],
            "source": [
                "OUT_DIR = '/content/out'\n",
                "NEG_PROMPT = 'background scenery, table, grass, sky, floor texture, text, watermark, signature, frame, border, multiple objects, cluttered'\n",
                "\n",
                "def border_white_ratio(im: Image.Image) -> float:\n",
                "    w, h = im.size\n",
                "    px = im.convert('RGB').load()\n",
                "    x0, x1 = int(w * 0.03), int(w * 0.97)\n",
                "    y0, y1 = int(h * 0.03), int(h * 0.97)\n",
                "    rx, ry = max(4, int(w * 0.04)), max(4, int(h * 0.04))\n",
                "    ring = []\n",
                "    for x in range(x0, x1):\n",
                "        for y in list(range(y0, y0 + ry)) + list(range(y1 - ry, y1)):\n",
                "            ring.append(px[x, y])\n",
                "    for y in range(y0 + ry, y1 - ry):\n",
                "        for x in list(range(x0, x0 + rx)) + list(range(x1 - rx, x1)):\n",
                "            ring.append(px[x, y])\n",
                "    nw = sum(1 for r, g, b in ring if r >= 215 and g >= 215 and b >= 215 and (max(r,g,b)-min(r,g,b)) <= 20)\n",
                "    return nw / len(ring)\n",
                "\n",
                "generated, skipped = 0, 0\n",
                "for idx, item in enumerate(CATALOG, 1):\n",
                "    cid, iid, prompt = item['cid'], item['iid'], item['prompt']\n",
                "    cat_dir = os.path.join(OUT_DIR, cid)\n",
                "    os.makedirs(cat_dir, exist_ok=True)\n",
                "    out_path = os.path.join(cat_dir, f'{iid}.webp')\n",
                "    if os.path.exists(out_path):\n",
                "        skipped += 1\n",
                "        continue\n",
                "\n",
                "    best_im, best_ratio = None, -1.0\n",
                "    for attempt in range(2):\n",
                "        seed = 1000 + idx * 10 + attempt\n",
                "        gen = torch.Generator('cuda').manual_seed(seed)\n",
                "        im = pipe(\n",
                "            prompt=prompt,\n",
                "            negative_prompt=NEG_PROMPT,\n",
                "            num_inference_steps=4,\n",
                "            guidance_scale=0,\n",
                "            width=1024,\n",
                "            height=1024,\n",
                "            generator=gen\n",
                "        ).images[0]\n",
                "        ratio = border_white_ratio(im)\n",
                "        if ratio > best_ratio:\n",
                "            best_im, best_ratio = im, ratio\n",
                "        if ratio >= 0.85:\n",
                "            break\n",
                "\n",
                "    best_im.save(out_path, 'WEBP', quality=90)\n",
                "    generated += 1\n",
                "    if idx % 10 == 0 or idx == len(CATALOG):\n",
                "        print(f'[{idx}/{len(CATALOG)}] {cid}/{iid} (white_border={best_ratio:.2f})')\n",
                "\n",
                "print(f'Done! Generated: {generated}, Skipped existing: {skipped}')"
            ]
        },
        {
            "cell_type": "code",
            "execution_count": None,
            "metadata": {},
            "outputs": [],
            "source": [
                "from google.colab import files\n",
                "\n",
                "ZIP_PATH = '/content/generated_board_book.zip'\n",
                "with zipfile.ZipFile(ZIP_PATH, 'w', zipfile.ZIP_DEFLATED) as zf:\n",
                "    for root, _, fnames in os.walk(OUT_DIR):\n",
                "        for fn in fnames:\n",
                "            full = os.path.join(root, fn)\n",
                "            arc = os.path.relpath(full, OUT_DIR)\n",
                "            zf.write(full, arc)\n",
                "\n",
                "print(f'Packaged {ZIP_PATH} ({os.path.getsize(ZIP_PATH) / (1024*1024):.1f} MB)')\n",
                "files.download(ZIP_PATH)"
            ]
        }
    ]
}

with open(os.path.join(HERE, "colab_sdxl_boardbook_gen.ipynb"), "w", encoding="utf-8") as f:
    json.dump(nb, f, indent=2, ensure_ascii=False)

print("Wrote runpod/runpod_catalog.json and colab/colab_sdxl_boardbook_gen.ipynb")

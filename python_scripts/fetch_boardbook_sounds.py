"""Fetch and trim (<5s) real-world animal, bird, vehicle, instrument, and nature sounds from Wikimedia Commons.

Usage:
    python -u python_scripts/fetch_boardbook_sounds.py
"""
import json
import os
import subprocess
import sys
import tempfile
import time
import urllib.parse
import requests
import imageio_ffmpeg

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CONTENT_JSON = os.path.join(REPO_ROOT, "assets", "modules", "board_book", "content.json")
SOUNDS_DIR = os.path.join(REPO_ROOT, "assets", "modules", "board_book", "audio", "sounds")
FFMPEG = imageio_ffmpeg.get_ffmpeg_exe()

# Curated Wikimedia Commons search queries for items that have natural/recognizable sounds
SOUND_QUERIES = {
    # farm_animals
    "sheep": "sheep bleat",
    "horse": "horse neigh",
    "duck": "duck quack",
    "pig": "pig oink grunt",
    "rabbit": "rabbit squeak",
    "goat": "goat bleat",
    "donkey": "donkey bray",
    "turkey": "turkey gobble",
    "rooster": "rooster crow",
    "goose": "goose honk",
    "calf": "calf moo",

    # wild_animals
    "giraffe": "giraffe sound",
    "zebra": "zebra bark bray",
    "tiger": "tiger roar growl",
    "monkey": "monkey chatter",
    "panda": "giant panda vocalization",
    "hippo": "hippopotamus grunt",
    "rhino": "rhinoceros grunt",
    "fox": "red fox bark",
    "wolf": "wolf howl",
    "deer": "deer stag call",
    "koala": "koala bellow",
    "cheetah": "cheetah chirp purr",
    "camel": "camel groan",
    "gorilla": "gorilla chest beat grunt",
    "owl": "owl hoot",

    # vehicles
    "fire_truck": "fire engine siren",
    "sailboat": "sailboat waves rigging",
    "bicycle": "bicycle bell",
    "helicopter": "helicopter rotor",
    "tractor": "tractor engine",
    "ambulance": "ambulance siren",
    "police_car": "police siren",
    "motorcycle": "motorcycle engine",
    "submarine": "submarine sonar ping",
    "rocket": "rocket launch",
    "dump_truck": "truck diesel engine",
    "excavator": "excavator engine",
    "taxi": "car horn",

    # sea_creatures
    "whale": "humpback whale song",
    "dolphin": "dolphin whistle click",
    "seal": "harbor seal bark",
    "otter": "sea otter squeak",
    "penguin": "penguin bray call",
    "orca": "orca killer whale call",

    # musical_instruments
    "piano": "piano chord notes",
    "guitar": "acoustic guitar strum",
    "drum": "snare drum roll",
    "trumpet": "trumpet fanfare",
    "violin": "violin solo",
    "flute": "flute melody",
    "xylophone": "xylophone notes",
    "tambourine": "tambourine shake",
    "harp": "harp arpeggio",
    "saxophone": "saxophone solo",
    "triangle": "musical triangle ding",
    "maracas": "maracas shaker",
    "accordion": "accordion music",
    "clarinet": "clarinet solo",
    "ukulele": "ukulele strum",
    "bongo_drums": "bongo drums",
    "banjo": "banjo solo",
    "cello": "cello solo",
    "harmonica": "harmonica blues",
    "bell": "handbell ring",

    # bugs_insects
    "bee": "honeybee buzz",
    "bumblebee": "bumblebee buzz",
    "cicada": "cicada chirp",
    "dragonfly": "insect wings buzz",
    "fly": "housefly buzz",
    "grasshopper": "grasshopper stridulation",

    # nature & objects
    "waterfall": "waterfall sound",
    "phone": "telephone ring",
    "kettle": "tea kettle whistle",
    "fan": "electric fan hum",
    "scissors": "scissors snip",
    "door": "wooden door knock",
    "rubber_duck": "rubber duck squeak",
}

BAD_KEYWORDS = (
    "pronunciation", "en-us", "en-uk", "ll-q", "spoken", "wikipedia",
    "interview", "lecture", "medical", "reading", "speech", "audiobook",
)


def search_commons_audio(query: str, fallback_query: str = "") -> str | None:
    queries = [query]
    if fallback_query and fallback_query != query:
        queries.append(fallback_query)

    for q in queries:
        for suffix in ("filemime:ogg", "filemime:mpeg", "filemime:wav", "filemime:flac"):
            r = requests.get(
                "https://commons.wikimedia.org/w/api.php",
                params={
                    "action": "query",
                    "list": "search",
                    "srnamespace": 6,
                    "srsearch": f"{q} {suffix}",
                    "format": "json",
                    "srlimit": 10,
                },
                headers={"User-Agent": "TrueTouchKids/1.0 (https://github.com/rejit)"},
                timeout=12,
            )
            if r.status_code != 200:
                continue
            hits = r.json().get("query", {}).get("search", [])
            candidates = []
            for h in hits:
                title = h["title"]
                low = title.lower()
                if not low.endswith((".ogg", ".oga", ".mp3", ".wav", ".flac")):
                    continue
                if any(bad in low for bad in BAD_KEYWORDS):
                    continue
                candidates.append(title)
            if not candidates:
                continue

            info_r = requests.get(
                "https://commons.wikimedia.org/w/api.php",
                params={
                    "action": "query",
                    "titles": "|".join(candidates[:5]),
                    "prop": "imageinfo",
                    "iiprop": "url|size|mime",
                    "format": "json",
                },
                headers={"User-Agent": "TrueTouchKids/1.0 (https://github.com/rejit)"},
                timeout=12,
            )
            pages = info_r.json().get("query", {}).get("pages", {})
            for p in pages.values():
                ii = (p.get("imageinfo") or [{}])[0]
                url = ii.get("url")
                size = ii.get("size", 0)
                if url and 2000 < size < 15_000_000:
                    return url
    return None


def download_and_trim(url: str, dst_mp3: str, max_sec: float = 5.0) -> bool:
    ext = os.path.splitext(urllib.parse.urlparse(url).path)[1] or ".ogg"
    with tempfile.NamedTemporaryFile(suffix=ext, delete=False) as tmp:
        tmp_path = tmp.name
    try:
        r = requests.get(
            url,
            headers={"User-Agent": "TrueTouchKids/1.0 (https://github.com/rejit)"},
            timeout=25,
        )
        r.raise_for_status()
        with open(tmp_path, "wb") as f:
            f.write(r.content)

        # Trim to <= 5s with smooth 0.6s fade-out, mono 44.1kHz 96kbps MP3
        cmd = [
            FFMPEG, "-y", "-i", tmp_path,
            "-t", str(max_sec),
            "-af", "afade=t=out:st=4.2:d=0.8",
            "-ac", "1", "-ar", "44100", "-b:a", "96k",
            dst_mp3,
        ]
        res = subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=30)
        return res.returncode == 0 and os.path.exists(dst_mp3) and os.path.getsize(dst_mp3) > 1500
    except Exception:
        return False
    finally:
        if os.path.exists(tmp_path):
            os.remove(tmp_path)


def main():
    os.makedirs(SOUNDS_DIR, exist_ok=True)
    with open(CONTENT_JSON, "r", encoding="utf-8") as f:
        data = json.load(f)

    found, missed = 0, []
    for cat in data["categories"]:
        for it in cat["items"]:
            iid = it["id"]
            if it.get("sound") and os.path.exists(os.path.join(REPO_ROOT, it["sound"])):
                continue
            query = SOUND_QUERIES.get(iid)
            if not query:
                continue

            dst_rel = f"assets/modules/board_book/audio/sounds/{iid}.mp3"
            dst_abs = os.path.join(REPO_ROOT, dst_rel)
            if os.path.exists(dst_abs) and os.path.getsize(dst_abs) > 1500:
                it["sound"] = dst_rel
                found += 1
                continue

            url = search_commons_audio(query, fallback_query=iid.replace("_", " "))
            if url and download_and_trim(url, dst_abs, max_sec=5.0):
                it["sound"] = dst_rel
                found += 1
                print(f"[OK] {cat['id']}/{iid} -> {dst_rel}", flush=True)
            else:
                missed.append((cat["id"], iid, query))
                print(f"[MISS] {cat['id']}/{iid} ({query})", flush=True)
            time.sleep(0.25)

    with open(CONTENT_JSON, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=4, ensure_ascii=False)

    print(f"\nDone! Added {found} sounds (<5s MP3). Missed: {len(missed)}.", flush=True)


if __name__ == "__main__":
    main()

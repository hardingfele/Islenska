#!/usr/bin/env python3
"""Build the Icelandic language pack for the v2 app.

Copies the course content and word engine output into app/assets/packs/is/ and unpacks
each voice's audio pack (base64 mp3s in web/audio/<voice>.json) into one mp3 per clip.
Each language is one folder under app/assets/packs/, listed in app/assets/packs/index.json.

Run after tools/morph.py:   python tools/build_pack.py
"""
import base64, json, os, shutil

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CONTENT = os.path.join(ROOT, "web", "content")
AUDIO = os.path.join(ROOT, "web", "audio")
PACKS = os.path.join(ROOT, "app", "assets", "packs")
OUT = os.path.join(PACKS, "is")

VOICES = [
    {"id": "salka", "name": "Salka", "g": "f"},
    {"id": "ugla", "name": "Ugla", "g": "f"},
    {"id": "hekla", "name": "Hekla", "g": "f"},
    {"id": "bui", "name": "Búi", "g": "m"},
    {"id": "steinn", "name": "Steinn", "g": "m"},
]


def main():
    if os.path.isdir(OUT):
        shutil.rmtree(OUT)
    os.makedirs(OUT)
    for f in ("scenes.json", "reference.json", "ids.json", "morph.json", "lemmas.json"):
        shutil.copy(os.path.join(CONTENT, f), os.path.join(OUT, f))
    clips = 0
    for v in VOICES:
        src = os.path.join(AUDIO, v["id"] + ".json")
        dst = os.path.join(OUT, "audio", v["id"])
        os.makedirs(dst)
        if not os.path.exists(src):
            print("missing audio pack:", src)
            continue
        for cid, b64 in json.load(open(src, encoding="utf-8")).items():
            if cid.startswith("__"):                 # metadata, e.g. the effect used for Hekla
                continue
            if "," in b64[:40]:                      # tolerate data: URLs
                b64 = b64.split(",", 1)[1]
            with open(os.path.join(dst, cid + ".mp3"), "wb") as fh:
                fh.write(base64.b64decode(b64))
            clips += 1
    manifest = {
        "code": "is", "name": "Icelandic", "native": "Íslenska", "source": "en",
        "voices": VOICES,
        "credits": "Voices: Piper Icelandic voices (Búi, Salka, Steinn, Ugla) from CLARIN-IS, CC BY 4.0; "
                   "Hekla is a pitch-shifted Salka. Word data derived from BÍN (Árni Magnússon Institute "
                   "for Icelandic Studies), CC BY-SA 4.0. Parsing by Greynir (Miðeind ehf.).",
    }
    json.dump(manifest, open(os.path.join(OUT, "manifest.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    json.dump({"packs": ["is"]}, open(os.path.join(PACKS, "index.json"), "w"), indent=1)
    print(f"pack 'is': {clips} clips across {len(VOICES)} voices")


if __name__ == "__main__":
    main()

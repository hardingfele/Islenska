#!/usr/bin/env python3
"""Export every Icelandic line in the course for a native speaker to check.

Writes review/icelandic_review.csv (opens in Excel or Google Sheets): one row per line,
in course order, with the English, where it appears, and empty columns for the reviewer.
Lines written for v2 (tools/scenes_more.py) are marked "new".

Run:  python tools/export_review.py
"""
import csv, json, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
import scenes_more  # noqa: E402

NEW_IDS = {s["id"] for s in scenes_more.MORE}


def main():
    sc = json.load(open(os.path.join(ROOT, "web", "content", "scenes.json"), encoding="utf-8"))
    ref = json.load(open(os.path.join(ROOT, "web", "content", "reference.json"), encoding="utf-8"))
    chapters = {c["id"]: c["en_title"] for c in sc["chapters"]}
    rows, seen = [], set()

    def add(where, kind, is_, en, new):
        if not is_ or is_ in seen:
            return
        seen.add(is_)
        rows.append([where, kind, is_, en, "new" if new else "", "", ""])

    for s in sc["scenes"]:
        where = f'{chapters.get(s["chapter"], "")} › {s["en_title"]}'
        new = s["id"] in NEW_IDS
        for w in s["words"]:
            add(where, "word", w["is"], w["en"], new)
        for l in s["dialogue"]:
            add(where, "you" if l["spk"] == "U" else s["npc"].get("en", "them"), l["is"], l["en"], new)
            for a in l.get("alts", []):
                add(where, "you (alternative)", a["is"], a["en"], new)
        for t in s["tips"]:
            for ex in t["ex"]:
                add(where, "tip example", ex, t["en"], new)
        for b in s["build"]:
            add(where, "your turn", b["is"], b["en"], new)
    for u in sc.get("sounds", []):
        for e in u["ex"]:
            add(f'Sounds › {u["en_title"]}', "example word", e, "", True)
        for p in u["pairs"]:
            add(f'Sounds › {u["en_title"]}', "word pair", p["a"], p["a_en"], True)
            add(f'Sounds › {u["en_title"]}', "word pair", p["b"], p["b_en"], True)
    for y in sc.get("yule", []):
        for l in y["lines"]:
            add(f'Yule Lads › {y["name"]}', "story", l["is"], l["en"], True)
    for g in ref.get("grammar", []):
        for e in g.get("examples", []):
            add(f'Grammar › {g["title"]}', "example", e["is"], e["en"], False)
    for r in ref.get("reading", []):
        for l in r.get("sentences", []):
            add(f'Reading › {r["title"]}', "sentence", l["is"], l["en"], False)

    os.makedirs(os.path.join(ROOT, "review"), exist_ok=True)
    out = os.path.join(ROOT, "review", "icelandic_review.csv")
    with open(out, "w", newline="", encoding="utf-8-sig") as fh:
        w = csv.writer(fh)
        w.writerow(["Where", "Who / what", "Icelandic", "English", "New in v2", "OK? (yes / fix)", "Correction or note"])
        w.writerows(rows)
    print(f"{len(rows)} lines ({sum(1 for r in rows if r[4])} new) -> {out}")


if __name__ == "__main__":
    main()

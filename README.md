# Íslenska — learn Icelandic

A scenario-based Icelandic course: 12 real-life scenes in the order of a trip to Iceland (airport, passport control, customs, bus, hotel, directions, café, grocery store, pool, gas station, small talk, pharmacy). There's also a reference course (vocabulary, grammar, reading, listening, speaking), spaced-repetition review, and pronunciation practice with scoring.

## Install

- **Android:** download `Islenska.apk` from the [latest release](../../releases/tag/latest) and open it on your phone. Android will ask you to allow installs from your browser.
- **Web:** the GitHub Pages site for this repo (see Settings → Pages). It runs on any phone or computer, and you can add it to your home screen.

## Layout

| Path | What |
|---|---|
| `web/` | The app: `index.html`, `journey.js`, `scorer.js`, `content/*.json`, `audio/<voice>.json` |
| `tools/` | Content sources (`content.py`, `scenes.py`) and the audio pipeline (`gen_audio.py`, which uses Piper TTS) |
| `.github/workflows/` | Builds the APK (Capacitor) and deploys the web version to GitHub Pages |

See `tools/PUBLISHING.md` for licences and the roadmap.

## Credits

Voices Búi, Salka, Steinn and Ugla are Piper voice models trained on the Talrómur corpus (Language and Voice Lab, Reykjavík University), released under CC BY 4.0. Hekla is a pitch-shifted version of Salka. The course content is original.

## v2 (work in progress, `v2` branch)

The v2 rebuild starts with a **word engine**: `tools/morph.py` tags every Icelandic string in the course with its lemma, case, gender, number and *why* it has that form (the preposition, verb or role behind it), plus a full inflection table per word.

- Run: `pip install reynir islenska`, then `python tools/morph.py --report`
- Output: `web/content/morph.json` (per string, keyed like the audio) and `web/content/lemmas.json` (per word)
- Hand corrections: `tools/morph_overrides.py`
- Preview: `tools/preview/index.html` (expects the JSON files in a `data/` folder beside it)

Machine-made; every explanation still needs a native speaker's check.

`morph.json` and `lemmas.json` are derived from BÍN, the Database of Icelandic Morphology (Árni Magnússon Institute for Icelandic Studies), and are released under CC BY-SA 4.0. Parsing by Greynir (Miðeind ehf., MIT licence).

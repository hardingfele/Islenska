#!/usr/bin/env python3
"""Word engine for Íslenska v2.

Tags every Icelandic string in the course (web/content/ids.json) word by word with:
  - lemma and word class
  - inflection: case, number, gender, "the" ending, person, tense, mood ...
  - why the word has that form: the preposition, verb or role that decides its case
and builds an inflection table for every word used.

Writes:
  web/content/morph.json   one entry per string, keyed by the same id as the audio
  web/content/lemmas.json  one entry per word: class, gender, English gloss, inflection table

Run:   pip install reynir islenska
       python tools/morph.py            (add --report for a coverage summary)

Hand corrections go in tools/morph_overrides.py. Everything else is machine-made and
still needs a native speaker's check.

Sources: Greynir parser (Miðeind ehf., MIT licence) and BÍN, the Database of Icelandic
Morphology (Árni Magnússon Institute for Icelandic Studies, CC BY-SA 4.0). morph.json and
lemmas.json are derived from BÍN and are released under CC BY-SA 4.0.
"""
import argparse, json, os, re, sys
from collections import Counter

from reynir import Greynir, NounPhrase
from islenska import Bin

sys.path.insert(0, os.path.dirname(__file__))
from morph_overrides import OVERRIDES, CORE_GLOSSES, FIXED, WORD_FIXES, PATTERNS, TOKEN_EN  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CONTENT = os.path.join(ROOT, "web", "content")

CASES = {"nf": "nominative", "þf": "accusative", "þgf": "dative", "ef": "genitive"}
GENDERS = {"kk": "masculine", "kvk": "feminine", "hk": "neuter"}
NUMBERS = {"et": "singular", "ft": "plural"}
PERSONS = {"p1": "1st person", "p2": "2nd person", "p3": "3rd person"}
TENSES = {"nt": "present", "þt": "past"}
NOMINAL = {"no", "lo", "fn", "pfn", "gr", "to", "person", "entity", "töl"}
NOUNISH = {"no", "pfn", "person", "entity"}
TIME_WORDS = {"dagur", "sólarhringur", "vika", "mánuður", "ár", "tími", "klukkutími", "nótt", "kvöld", "morgunn",
              "mínúta", "stund", "helgi", "vetur", "sumar", "vor", "haust"}
# English for personal pronouns by lemma, number and whether it's the subject form
PRONOUN_EN = {
    ("ég", "et", True): "I", ("ég", "et", False): "me", ("ég", "ft", True): "we", ("ég", "ft", False): "us",
    ("þú", "et", True): "you (one person)", ("þú", "et", False): "you (one person)",
    ("þú", "ft", True): "you (several)", ("þú", "ft", False): "you (several)",
    ("hann", "et", True): "he / it", ("hann", "et", False): "him / it",
    ("hún", "et", True): "she / it", ("hún", "et", False): "her / it",
    ("hann", "ft", True): "they (men)", ("hann", "ft", False): "them (men)",
    ("hún", "ft", True): "they (women)", ("hún", "ft", False): "them (women)",
    ("það", "ft", True): "they (mixed)", ("það", "ft", False): "them (mixed)",
}

# Prepositions that only ever take one case
ONE_CASE = {
    "til": "ef", "án": "ef", "vegna": "ef", "meðal": "ef", "auk": "ef", "milli": "ef", "á milli": "ef",
    "frá": "þgf", "hjá": "þgf", "úr": "þgf", "af": "þgf", "að": "þgf", "handa": "þgf", "gegn": "þgf",
    "ásamt": "þgf", "um": "þf", "gegnum": "þf", "kringum": "þf",
}
# Prepositions whose case changes the meaning
TWO_WAY = {
    ("í", "þf"): "í + accusative = into (movement), or for a length of time",
    ("í", "þgf"): "í + dative = in (where something is)",
    ("á", "þf"): "á + accusative = onto / to (movement), or a time",
    ("á", "þgf"): "á + dative = on / at (where something is)",
    ("undir", "þf"): "undir + accusative = in under (movement)",
    ("undir", "þgf"): "undir + dative = under (where something is)",
    ("yfir", "þf"): "yfir + accusative = over / across (movement)",
    ("yfir", "þgf"): "yfir + dative = above (where something is)",
    ("með", "þgf"): "með + dative = with (together with)",
    ("með", "þf"): "með + accusative = having / bringing along",
    ("fyrir", "þf"): "fyrir + accusative = for",
    ("fyrir", "þgf"): "fyrir + dative = in front of / ahead of",
    ("eftir", "þf"): "eftir + accusative = after (in time)",
    ("eftir", "þgf"): "eftir + dative = along / waiting for",
    ("við", "þf"): "við + accusative = at / by / with (talking with)",
    ("við", "þgf"): "við + dative = in response to / against",
}
# Case tables for the guessing fallback (strings the parser can't handle)
PREP_CASES = {p: {c} for p, c in ONE_CASE.items()}
for (p, c) in TWO_WAY:
    PREP_CASES.setdefault(p, set()).add(c)


def feats_from_variants(variants):
    """Greynir/BÍN variant codes -> readable feature dict."""
    v = set(variants)
    f = {}
    for code in CASES:
        if code in v:
            f["case"] = code
    for code in NUMBERS:
        if code in v:
            f["num"] = code
    for code in GENDERS:
        if code in v:
            f["gender"] = code
    for code in PERSONS:
        if code in v:
            f["person"] = code
    for code in TENSES:
        if code in v:
            f["tense"] = code
    if "gr" in v:
        f["def"] = True
    for code, name in (("fh", "indicative"), ("vh", "subjunctive"), ("bh", "imperative")):
        if code in v:
            f["mood"] = name
    for code, name in (("nh", "infinitive"), ("sagnb", "supine"), ("lhþt", "past participle"), ("lhnt", "present participle")):
        if code in v:
            f["form"] = name
    if "mm" in v:
        f["voice"] = "middle"
    for code, name in (("mst", "comparative"), ("esb", "superlative"), ("evb", "superlative")):
        if code in v:
            f["degree"] = name
    if "sb" in v:
        f["decl"] = "strong"
    elif "vb" in v:
        f["decl"] = "weak"
    return f


MARK_TOKENS = [
    ("ÞGF", "þgf"), ("NF", "nf"), ("ÞF", "þf"), ("EF", "ef"), ("ET", "et"), ("FT", "ft"),
    ("KVK", "kvk"), ("KK", "kk"), ("HK", "hk"), ("1P", "p1"), ("2P", "p2"), ("3P", "p3"),
    ("NT", "nt"), ("ÞT", "þt"), ("FH", "fh"), ("VH", "vh"), ("BH", "bh"), ("NH", "nh"),
    ("SAGNB", "sagnb"), ("LHÞT", "lhþt"), ("LHNT", "lhnt"), ("MM", "mm"), ("GM", "gm"),
    ("MST", "mst"), ("FSB", "sb"), ("FVB", "vb"), ("ESB", "esb"), ("EVB", "evb"), ("SB", "sb"), ("VB", "vb"),
]


def variants_from_mark(mark, ofl):
    """BÍN mark string (e.g. 'ÞGFETgr', 'GM-FH-NT-1P-ET', 'FSB-KK-ÞFET') -> variant codes."""
    out = []
    if mark.endswith("gr") or "gr" in mark.split("-")[-1]:
        out.append("gr")
    m = mark.replace("gr", "")
    for part in m.split("-"):
        i = 0
        while i < len(part):
            for tok, code in MARK_TOKENS:
                if part.startswith(tok, i):
                    out.append(code)
                    i += len(tok)
                    break
            else:
                i += 1
    if ofl in GENDERS:
        out.append(ofl)
    return out


def phrase_case(code):
    return CASES.get(code, code).capitalize()


def describe_feats(f):
    bits = []
    if "gender" in f:
        bits.append(GENDERS[f["gender"]])
    if "case" in f:
        bits.append(CASES[f["case"]])
    if "num" in f:
        bits.append(NUMBERS[f["num"]])
    return ", ".join(bits)


class Engine:
    def __init__(self):
        self.g = Greynir()
        self.bin = Bin()
        self.lemmas = {}          # key -> {lemma, cat, ...}
        self.glosses = {}         # lemma key -> English
        self.phrases = {}         # lowercase multi-word phrase -> English
        self.word_gloss = {}      # lowercase single word (as written in a word list) -> English

    # ---------- glosses from the course's own word lists ----------
    def collect_glosses(self, scenes, reference):
        pairs = []
        for sc in scenes["scenes"]:
            pairs += [(w["is"], w["en"]) for w in sc.get("words", [])]
        for cat in reference.get("vocab", []):
            pairs += [(w["is"], w["en"]) for w in cat.get("items", [])]
        for rd in reference.get("reading", []):
            pairs += [(w["is"], w["en"]) for w in rd.get("glossary", [])]
        for is_, en in pairs:
            key = re.sub(r"[.!?,]", "", is_).strip().lower()
            if not key:
                continue
            if " " in key:
                self.phrases.setdefault(key, en)
            else:
                self.word_gloss.setdefault(key, en)

    # ---------- lemma registry + inflection tables ----------
    def lemma_key(self, lemma, cat):
        return f"{lemma}/{cat}"

    def register(self, lemma, cat, surface=None):
        key = self.lemma_key(lemma, cat)
        if key in self.lemmas:
            return key
        entry = {"l": lemma, "c": cat}
        if cat in GENDERS:
            entry["gender"] = cat
        bin_id = None
        try:
            _, ms = self.bin.lookup(lemma)
            cands = [m for m in ms if m.ord == lemma and (m.ofl == cat or (cat == "person" and m.ofl in GENDERS))]
            cands.sort(key=lambda m: (m.hluti != "alm", m.bin_id))
            if cands:
                bin_id = cands[0].bin_id
                if cat == "person":
                    entry["gender"] = cands[0].ofl
        except Exception:
            pass
        if bin_id is not None:
            forms = self.table(bin_id, cats=cat)
            if forms:
                entry["forms"] = forms
        self.lemmas[key] = entry
        return key

    def table(self, bin_id, cats):
        rows = self.bin.lookup_id(bin_id)
        keep = {}
        for r in rows:
            mark = r.mark
            if mark[-1].isdigit():           # alternative spellings (EFFT2) - keep the main one
                continue
            ofl = r.ofl
            if ofl == "so":
                if not (mark in ("GM-NH", "GM-SAGNB", "GM-BH-ST", "MM-NH", "LHÞT-SB-KK-NFET")
                        or re.fullmatch(r"GM-FH-(NT|ÞT)-[123]P-(ET|FT)", mark)):
                    continue
            elif ofl == "lo":
                if not (mark.startswith("FSB-") or mark in ("MST-KK-NFET", "ESB-KK-NFET", "FVB-KK-NFET")):
                    continue
            keep.setdefault(mark, r.bmynd)
        return keep

    # ---------- the parse path ----------
    def annotate_text(self, text):
        result = self.g.parse(text)
        toks, ok = [], []
        vocab = len(text.split()) <= 2 and not text.rstrip().endswith((".", "?", "!"))
        sents = []
        for sent in result["sentences"]:
            sents += self.split_failed(sent)
        for sent in sents:
            has_verb = sent.tree is not None and any(t.tcat == "so" for t in self.terminals_of(sent.tree))
            if sent.tree and has_verb and not vocab:
                toks += self.from_tree(sent.tree)
                ok.append(True)
            else:
                toks += self.from_tokens(sent, text)
                ok.append(False)
        src = "parse" if all(ok) else ("guess" if not any(ok) else "partial")
        for t in toks:
            fix = WORD_FIXES.get(t["t"].lower())
            same_class = fix is not None and t.get("k", "").split("/")[-1] == fix[1]
            if fix and (t.get("l") != fix[0] or not same_class):
                t["l"] = fix[0]
                t["k"] = self.register(fix[0], fix[1])
                if not same_class:
                    t["p"] = "no" if fix[1] in GENDERS else fix[1]
                    t["f"] = {}
                    for k in ("why", "r", "h", "amb"):
                        t.pop(k, None)
        fixed_heads = {t["t"] for t in toks if WORD_FIXES.get(t["t"].lower())}
        for t in toks:
            if t.get("r") == "agree" and t.get("h") in fixed_heads and t.get("f", {}).get("case"):
                t["r"] = "case"
                t["why"] = phrase_case(t["f"]["case"])
                t.pop("h", None)
        self.add_offsets(text, toks)
        self.prep_lookback(toks)
        self.apply_fixed(toks)
        self.apply_patterns(toks)
        self.verb_agreement(toks)
        self.pronoun_glosses(toks)
        self.add_phrases(toks)
        return {"src": src, "toks": toks}

    def split_failed(self, sent):
        """A sentence the parser can't handle is retried in pieces: at a colon, then at commas
        ("Afsakið, talar þú ensku?" -> "Afsakið" + "talar þú ensku?")."""
        if sent.tree:
            return [sent]
        text = sent.tidy_text
        for sep in (":", ","):
            if sep in text:
                parts = [p.strip() for p in text.split(sep) if p.strip()]
                out = []
                for part in parts:
                    for sub in self.g.parse(part)["sentences"]:
                        out += self.split_failed(sub) if sep == ":" else [sub]
                return out
        return [sent]

    def from_tree(self, tree):
        out = []
        sentence_terms = []

        def walk(node, anc):
            if node.is_terminal:
                sentence_terms.append((node, list(anc)))
                return
            anc.append(node)
            for ch in node.children:
                walk(ch, anc)
            anc.pop()

        walk(tree, [])
        subj_verb = next((n for n, _ in sentence_terms if n.terminal and "_subj" in n.terminal), None)
        for node, anc in sentence_terms:
            out.append(self.token_from_node(node, anc, subj_verb))
        return out

    def token_from_node(self, node, anc, subj_verb):
        text = node.text
        if not node.terminal:                     # punctuation
            return {"t": text, "p": "punct"}
        tcat = node.tcat
        cat = node.cat or tcat
        lemma = node.lemma
        variants = list(node.all_variants or [])
        if tcat in ("no",) and cat not in GENDERS:
            g = next((v for v in variants if v in GENDERS), None)
            cat = g or cat
        if tcat == "person":
            cat = "person"
        f = feats_from_variants(variants)
        # Greynir's terminal decides case/number where BÍN alone is ambiguous
        tv = feats_from_variants(node.variants or [])
        for k in ("case", "num", "gender", "person"):
            if k in tv:
                f[k] = tv[k]
        if tcat == "so" and f.get("form") != "past participle":
            f.pop("case", None)
        tok = {"t": text, "l": lemma, "p": tcat, "f": f, "src": "parse"}
        if tcat not in ("punct",) and lemma:
            tok["k"] = self.register(lemma, cat, text)
        self.explain(tok, node, anc, subj_verb)
        return tok

    def explain(self, tok, node, anc, subj_verb):
        f, p = tok["f"], tok["p"]
        if p == "so":
            tok["r"] = "verb"
            tok["why"] = self.verb_text(tok)
            return
        if p == "fs":
            c = f.get("case")
            tok["r"] = "prep"
            if c:
                note = TWO_WAY.get((tok["l"], c))
                tok["why"] = note or (f"Always takes the {CASES[c]}" if ONE_CASE.get(tok["l"]) == c else f"Takes the {CASES[c]} here")
            return
        if p == "nhm":
            tok["r"] = "inf"
            tok["why"] = "“að” before a verb = “to” (infinitive marker)"
            return
        if "case" not in f:
            return
        # nearest ancestor that assigns case
        decider = None
        for a in reversed(anc):
            tag = a.tag or ""
            if tag.startswith("PP") or tag in ("NP-SUBJ", "NP-OBJ", "NP-IOBJ", "NP-PRD", "NP-POSS", "NP-ADP", "NP-DAT", "NP-ES", "NP-AGE", "NP-MEASURE"):
                decider = a
                break
        head = self.head_noun(anc, node)
        agrees = p in ("lo", "fn", "gr", "to") and head is not None and head is not node
        role_txt, role, h = self.role_text(decider, f, subj_verb, anc)
        tok["r"] = "agree" if agrees else role
        if h:
            tok["h"] = h
        desc = describe_feats(f)
        if agrees:
            tok["h"] = head.text
            short = role_txt.split(":")[0] if role_txt else ""
            tok["why"] = f"{desc.capitalize()} — agrees with “{head.text}”" + (f" ({short[0].lower() + short[1:]})" if short else "")
        else:
            tok["why"] = role_txt or f"{phrase_case(f['case'])}"

    def head_noun(self, anc, node):
        for a in reversed(anc):
            if (a.tag or "").startswith("NP"):
                terms =[t for t in self.terminals_of(a) if t.tcat in NOUNISH]
                return terms[0] if terms else None
        return None

    def terminals_of(self, node):
        out = []

        def walk(n):
            if n.is_terminal:
                out.append(n)
            else:
                for c in n.children:
                    walk(c)
        walk(node)
        return out

    def governing_verb(self, decider, anc):
        # look at the clause containing the object for its verb
        idx = anc.index(decider) if decider in anc else len(anc)
        for a in reversed(anc[:idx]):
            for t in self.terminals_of(a):
                if t.tcat == "so" and t.terminal and re.search(r"_[12]_", t.terminal):
                    return t
            if (a.tag or "").startswith(("IP", "S-")):
                break
        return None

    def role_text(self, decider, f, subj_verb, anc):
        c = f["case"]
        C = phrase_case(c)
        if decider is None:
            if c == "þf" and any(t.lemma in TIME_WORDS for t in self.terminals_of(anc[-1])):
                return ("Accusative: says how long or when (a length or point of time)", "time", None)
            return (None, "case", None)
        tag = decider.tag or ""
        if tag.startswith("PP"):
            prep = next((t for t in self.terminals_of(decider) if t.tcat == "fs"), None)
            if prep is not None:
                note = TWO_WAY.get((prep.lemma, c))
                if note:
                    return (f"{C} because of “{prep.text}”: {note}", "prep", prep.text)
                return (f"{C} because of “{prep.text}”", "prep", prep.text)
        if tag == "NP-SUBJ":
            if c == "nf":
                return ("Nominative: the subject", "subj", None)
            if subj_verb is not None:
                return (f"{C} subject: “{subj_verb.lemma}” takes its subject in the {CASES[c]}", "subj", subj_verb.text)
            return (f"{C} subject", "subj", None)
        if tag in ("NP-OBJ", "NP-IOBJ"):
            v = self.governing_verb(decider, anc)
            if v is not None:
                if c == "þf":
                    return (f"Accusative: the object of “{v.lemma}”", "obj", v.text)
                return (f"{C}: “{v.lemma}” takes its object in the {CASES[c]}", "obj", v.text)
            return (f"{C}: the object", "obj", None)
        if tag == "NP-PRD":
            return (f"{C}: after “vera”-type verbs the word describes the subject", "prd", None)
        if tag == "NP-POSS":
            return (f"{C}: shows whose it is", "poss", None)
        if tag == "NP-AGE" or (c == "ef" and any(t.lemma == "ár" for t in self.terminals_of(decider))):
            return (f"{C}: says someone's age (“… ára” = … years old, literally “of … years”)", "age", None)
        return (C, "case", None)

    def verb_text(self, tok):
        text = self._verb_text(tok)
        t, f = tok["t"].lower(), tok["f"]
        m = re.search(r"(tu|ðu|du)$", t)
        if m and (f.get("person") == "p2" or f.get("mood") == "imperative") and t != tok["l"]:
            text += f". The ending “-{m.group(1)}” is “þú” (you) joined on"
        return text

    def _verb_text(self, tok):
        f, l = tok["f"], tok["l"]
        form = f.get("form")
        if form == "infinitive":
            if f.get("voice") == "middle":
                return f"Infinitive of “{l}”, middle voice (-st)"
            return f"Infinitive of “{l}”"
        if form == "supine":
            return f"Supine of “{l}” — the form used after “hafa” and “geta”"
        if form == "past participle":
            return f"Past participle of “{l}”" + (f" ({describe_feats(f)})" if "case" in f else "")
        if f.get("mood") == "imperative":
            return f"Imperative (a request or command) of “{l}”"
        bits = []
        if "tense" in f:
            bits.append(TENSES[f["tense"]] + " tense")
        if "person" in f:
            bits.append(PERSONS[f["person"]] + (" " + NUMBERS[f["num"]] if "num" in f else ""))
        if f.get("mood") == "subjunctive":
            bits.append("subjunctive")
        if f.get("voice") == "middle":
            bits.append("middle voice (-st)")
        return (", ".join(bits).capitalize() + f" of “{l}”") if bits else f"Form of “{l}”"

    # ---------- the fallback path ----------
    def candidates(self, word, val):
        cands = []
        for m in (val or []):
            if not hasattr(m, "ordfl"):                  # person-name tokens ("Sam Smith")
                g = getattr(m, "gender", None) or "kk"
                case = getattr(m, "case", None) or "nf"
                cands.append({"l": getattr(m, "name", word), "c": "person", "p": "person",
                              "f": {"case": case, "gender": g, "num": "et"}})
                continue
            ofl = m.ordfl
            v = variants_from_mark(m.beyging or "", ofl)
            p = "no" if ofl in GENDERS else ofl
            cands.append({"l": m.stofn, "c": ofl, "p": p, "f": feats_from_variants(v)})
        # de-duplicate
        seen, out = set(), []
        for c in cands:
            k = (c["l"], c["c"], json.dumps(c["f"], sort_keys=True))
            if k not in seen:
                seen.add(k)
                out.append(c)
        return out

    def from_tokens(self, sent, whole_text):
        words = []
        for t in sent.tokens:
            if t.kind == 1 or not (t.txt or "").strip():      # punctuation
                if (t.txt or "").strip():
                    words.append({"t": t.txt, "p": "punct"})
                continue
            val = t.val if isinstance(t.val, list) else []
            words.append({"t": t.txt, "cands": self.candidates(t.txt, val)})
        # whole-string noun phrase? (e.g. "Góðan daginn")
        np_case = None
        try:
            np = NounPhrase(sent.tidy_text.rstrip(".!?"))
            if np.parsed:
                np_case = np.case
        except Exception:
            pass
        lex = [w for w in words if "cands" in w]
        single = len(lex) == 1
        gloss_hint = self.word_gloss.get(whole_text.strip(" .!?").lower(), "")
        for i, w in enumerate(lex):
            cs = w["cands"]
            if not cs:
                continue
            # 1. infinitive marker
            if w["t"].lower() == "að" and i + 1 < len(lex) and any(c["f"].get("form") == "infinitive" for c in lex[i + 1]["cands"]):
                w["cands"] = [{"l": "að", "c": "nhm", "p": "nhm", "f": {}}]
                lex[i + 1]["cands"] = [c for c in lex[i + 1]["cands"] if c["f"].get("form") == "infinitive"] or lex[i + 1]["cands"]
                continue
            # 2. noun phrase case (only for phrases with no verb in them, e.g. "Góðan daginn")
            if np_case and len(lex) > 1 and not any(c["c"] in ("so", "fs") for x in lex for c in x["cands"]):
                keep = [c for c in cs if c["f"].get("case") == np_case]
                if keep:
                    cs = keep
            # 3. preposition before this word
            prev = lex[i - 1] if i > 0 else None
            if prev and prev.get("cands") and any(c["c"] == "fs" for c in prev["cands"]):
                allowed = PREP_CASES.get(prev["t"].lower())
                if allowed:
                    keep = [c for c in cs if c["f"].get("case") in allowed
                            or (c["p"] in ("to", "töl") and "case" not in c["f"])]
                    if keep:
                        cs = keep
            # 4. a single word taught with "to ..." is a verb; taught with anything else, it isn't
            if single and gloss_hint:
                if gloss_hint.lower().startswith("to "):
                    keep = [c for c in cs if c["c"] == "so" and c["f"].get("form") == "infinitive"]
                else:
                    keep = [c for c in cs if c["c"] != "so"]
                if keep:
                    cs = keep
            # 5. prefer words the course or the core list can gloss (nætur -> nótt, not nátt)
            keep = [c for c in cs if self.word_gloss.get(c["l"].lower()) or CORE_GLOSSES.get(c["l"]) or CORE_GLOSSES.get(f"{c['l']}/{c['c']}")]
            if keep and len({c["l"] for c in cs}) > 1:
                cs = keep
            # 6. dictionary-form preference for single words (capitalised ones prefer names)
            if single and w["t"][:1].isupper():
                keep = [c for c in cs if c["l"][:1].isupper()]
                if keep:
                    cs = keep
            if single:
                keep = [c for c in cs if c["l"].lower() == w["t"].lower()]
                if keep:
                    cs = keep
                keep = [c for c in cs if c["f"].get("case") in (None, "nf")]
                if keep:
                    cs = keep
            w["cands"] = cs
        # 7. adjective/determiner agreement with the following noun
        for i in range(len(lex) - 1):
            a, n = lex[i], lex[i + 1]
            if not a.get("cands") or not n.get("cands"):
                continue
            pairs = [(x, y) for x in a["cands"] if x["p"] in ("lo", "fn", "to") for y in n["cands"] if y["p"] == "no"
                     and all(x["f"].get(k) == y["f"].get(k) for k in ("case", "num", "gender"))]
            if pairs:
                a["cands"] = [pairs[0][0]]
                n["cands"] = [pairs[0][1]]
        # resolve
        order = {"fs": 0, "nhm": 1, "st": 2, "pfn": 3, "fn": 4, "so": 5, "ao": 6, "uh": 7, "no": 8, "lo": 9, "to": 10}
        out = []
        for w in words:
            if w.get("p") == "punct":
                out.append({"t": w["t"], "p": "punct"})
                continue
            cs = sorted(w["cands"], key=lambda c: order.get(c["p"], 20))
            if not cs:
                out.append({"t": w["t"], "p": "unk", "src": "guess"})
                continue
            if cs[0]["p"] == "so" and len({x["f"].get("person") for x in cs if x["p"] == "so"}) > 1:
                low = {x["t"].lower() for x in words}
                want = "p1" if ({"ég", "við"} & low) else "p2" if ({"þú", "þið"} & low) else "p3"
                cs = sorted(cs, key=lambda x: (order.get(x["p"], 20), x["f"].get("person") != want))
            c = cs[0]
            tok = {"t": w["t"], "l": c["l"], "p": c["p"], "f": c["f"], "src": "guess"}
            alts = {(x["l"], x["p"]) if single else (x["l"], x["p"], json.dumps(x["f"], sort_keys=True)) for x in cs}
            if len(alts) > 1:
                tok["amb"] = len(alts)
            tok["k"] = self.register(c["l"], c["c"], w["t"])
            if " " in w["t"]:
                tok["r"] = "fixed"
                tok["why"] = f"Set phrase: “{w['t'].lower()}”"
            elif tok["p"] == "so":
                tok["r"] = "verb"
                tok["why"] = self.verb_text(tok)
            elif tok["p"] == "nhm":
                tok["r"] = "inf"
                tok["why"] = "“að” before a verb = “to” (infinitive marker)"
            elif tok["p"] == "fs":
                tok["r"] = "prep"
            elif "case" in tok["f"]:
                tok["r"] = "case"
                tok["why"] = phrase_case(tok["f"]["case"])
            out.append(tok)
        # preposition explanations in fragments ("á morgun", "Í þrjár nætur")
        for i, tok in enumerate(out):
            if tok.get("p") == "fs":
                nxt = next((x for x in out[i + 1:] if x.get("f", {}).get("case")), None)
                if not nxt and tok["l"] in ONE_CASE:
                    tok["why"] = f"Always takes the {CASES[ONE_CASE[tok['l']]]}"
                if nxt:
                    c = nxt["f"]["case"]
                    tok["f"] = {"case": c}
                    note = TWO_WAY.get((tok["l"], c))
                    tok["why"] = note or (f"Always takes the {CASES[c]}" if ONE_CASE.get(tok["l"]) == c else f"Takes the {CASES[c]} here")
                    for x in out[i + 1:]:
                        if x.get("p") in ("töl", "to") and "case" not in x.get("f", {}):
                            continue
                        if x.get("p") == "punct" or "case" not in x.get("f", {}):
                            break
                        x["r"], x["h"] = "prep", tok["t"]
                        x["why"] = f"{phrase_case(c)} because of “{tok['t']}”" + (f": {note}" if note else "")
        # verbless requests and answers ("Einn miða, takk"): an accusative is the object of a left-out verb
        if not any(t.get("p") == "so" for t in out):
            for t in out:
                if (t.get("r") == "case" and t.get("f", {}).get("case") == "þf" and not t.get("amb")
                        and t.get("p") not in ("person", "entity")):
                    t["r"] = "obj"
                    t["why"] = "Accusative: the object of a verb that's left out (like “Ég ætla að fá…” — I'd like…)"
        return out

    # ---------- shared ----------
    def add_offsets(self, text, toks):
        pos = 0
        for t in toks:
            i = text.find(t["t"], pos)
            if i < 0:
                i = text.lower().find(t["t"].lower(), pos)
            if i >= 0:
                t["s"], t["e"] = i, i + len(t["t"])
                pos = i + len(t["t"])

    @staticmethod
    def word_seq(toks):
        seq = []
        for i, t in enumerate(toks):
            if t.get("p") != "punct":
                seq += [(i, w) for w in t["t"].lower().split()]
        return seq

    def find_phrase(self, toks, phrase):
        seq, parts = self.word_seq(toks), phrase.split()
        n = len(parts)
        hits = []
        for j in range(len(seq) - n + 1):
            if [w for _, w in seq[j:j + n]] == parts:
                hits.append(sorted({i for i, _ in seq[j:j + n]}))
        return hits

    def prep_lookback(self, toks):
        """A case with no reason, right after a preposition with that case ("Í dag")."""
        for i, t in enumerate(toks):
            c = t.get("f", {}).get("case")
            if not c or t.get("r") not in ("case", None) or t.get("p") == "fs":
                continue
            for j in range(i - 1, max(-1, i - 3), -1):
                prev = toks[j]
                if prev.get("p") == "punct":
                    break
                if prev.get("p") == "fs" and prev.get("f", {}).get("case") == c:
                    note = TWO_WAY.get((prev["l"], c))
                    t["r"], t["h"] = "prep", prev["t"]
                    t["why"] = f"{phrase_case(c)} because of “{prev['t']}”" + (f": {note}" if note else "")
                    break

    def apply_patterns(self, toks):
        """Word-pattern corrections from morph_overrides.PATTERNS, e.g. "hvað kostar X"."""
        for phrase, fixes in PATTERNS.items():
            for idxs in self.find_phrase(toks, phrase):
                lex = [i for i in range(idxs[0], len(toks)) if toks[i].get("p") != "punct"]
                for rel, fix in fixes.items():
                    if rel < len(lex):
                        t = toks[lex[rel]]
                        t.setdefault("f", {}).update(fix.get("f", {}))
                        for k in ("why", "r", "h"):
                            if k in fix:
                                t[k] = fix[k]
                        t["src"] = "override"

    def verb_agreement(self, toks):
        """Ambiguous verb forms (heitir = you are called / he is called) take the subject's person."""
        bounds, start = [], 0
        for i, t in enumerate(toks):
            if t.get("p") == "punct" and t["t"] in ".?!":
                bounds.append((start, i))
                start = i + 1
        bounds.append((start, len(toks)))
        for a, b in bounds:
            subs = [i for i in range(a, b) if toks[i].get("r") == "subj" and toks[i].get("p") == "pfn"
                    and toks[i]["f"].get("case") == "nf" and toks[i]["f"].get("person")]
            for i in range(a, b):
                t = toks[i]
                if t.get("p") != "so" or "person" not in t.get("f", {}) or not subs:
                    continue
                s_ = toks[min(subs, key=lambda j: abs(j - i))]["f"]
                if (t["f"]["person"], t["f"].get("num")) != (s_["person"], s_.get("num")):
                    t["f"]["person"] = s_["person"]
                    if s_.get("num"):
                        t["f"]["num"] = s_["num"]
                    t["why"] = self.verb_text(t)

    def pronoun_glosses(self, toks):
        for t in toks:
            if t["t"].lower() in TOKEN_EN:
                t["en"] = TOKEN_EN[t["t"].lower()]
                continue
            if t.get("p") == "pfn" and t.get("l") in ("ég", "þú", "hann", "hún", "það"):
                f = t.get("f", {})
                en = PRONOUN_EN.get((t["l"], f.get("num", "et"), f.get("case", "nf") == "nf"))
                if en:
                    t["en"] = en

    def apply_fixed(self, toks):
        """Idioms the parser shouldn't explain word by word ("til vinstri")."""
        for phrase, spec in FIXED.items():
            en, why = spec[0], spec[1]
            lemmas = spec[2] if len(spec) > 2 else {}
            for idxs in self.find_phrase(toks, phrase):
                for i in idxs:
                    t = toks[i]
                    t["r"], t["why"], t["ph"] = "fixed", why, {"is": phrase, "en": en}
                    t.pop("h", None)
                    fix = lemmas.get(t["t"].lower())
                    if fix:
                        t["l"], t["p"] = fix[0], ("no" if fix[1] in GENDERS else fix[1])
                        t["k"] = self.register(fix[0], fix[1])
                        t["f"] = {}
                        t.pop("amb", None)

    def add_phrases(self, toks):
        for phrase, en in self.phrases.items():
            for idxs in self.find_phrase(toks, phrase):
                for i in idxs:
                    toks[i].setdefault("ph", {"is": phrase, "en": en})

    def apply_override(self, text, entry):
        ov = OVERRIDES.get(text)
        if not ov:
            return entry
        if "note" in ov:
            entry["note"] = ov["note"]
        for tok in entry["toks"]:
            fix = ov.get("tokens", {}).get(tok["t"])
            if fix:
                if "l" in fix:
                    tok["l"], tok["p"] = fix["l"], fix["p"]
                    tok["k"] = self.register(fix["l"], fix["c"])
                    tok["f"] = {}
                    tok.pop("amb", None)
                tok.setdefault("f", {}).update(fix.get("f", {}))
                for k in ("why", "r", "h"):
                    if k in fix:
                        tok[k] = fix[k]
                tok["src"] = "override"
        entry["src"] = entry["src"] + "+override"
        return entry

    def st_glosses(self, texts):
        """Middle-voice forms (kynnast, sjáumst) get the gloss of the -st verb when there is one."""
        for e in texts.values():
            for t in e["toks"]:
                if t.get("p") == "so" and t.get("f", {}).get("voice") == "middle":
                    en = CORE_GLOSSES.get(t["l"] + "st")
                    if en:
                        t["en"] = en

    def finish_glosses(self):
        for key, e in self.lemmas.items():
            lemma, cat = e["l"], e["c"]
            en = (CORE_GLOSSES.get(key) or CORE_GLOSSES.get(lemma) or CORE_GLOSSES.get(lemma.lower())
                  or CORE_GLOSSES.get(lemma[:1].upper() + lemma[1:]))
            src = "core" if en else None
            if not en:
                en = self.word_gloss.get(lemma.lower())
                src = "course" if en else None
            if not en and cat == "person":
                en, src = "(a name)", "core"
            if en:
                e["en"], e["en_src"] = en, src


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--report", action="store_true", help="print a coverage summary")
    args = ap.parse_args()

    ids = json.load(open(os.path.join(CONTENT, "ids.json"), encoding="utf-8"))
    scenes = json.load(open(os.path.join(CONTENT, "scenes.json"), encoding="utf-8"))
    reference = json.load(open(os.path.join(CONTENT, "reference.json"), encoding="utf-8"))

    eng = Engine()
    eng.collect_glosses(scenes, reference)
    texts = {}
    for text, tid in ids.items():
        entry = eng.annotate_text(text)
        entry["text"] = text
        texts[tid] = eng.apply_override(text, entry)
    used = {t["k"] for e in texts.values() for t in e["toks"] if "k" in t}
    eng.lemmas = {k: v for k, v in eng.lemmas.items() if k in used}
    eng.finish_glosses()
    eng.st_glosses(texts)

    head = {"_licence": "Derived from BÍN (Árni Magnússon Institute for Icelandic Studies), CC BY-SA 4.0. "
                        "Parsed with Greynir (Miðeind ehf.). Machine-made; awaiting native-speaker review."}
    with open(os.path.join(CONTENT, "morph.json"), "w", encoding="utf-8") as fh:
        json.dump({**head, "texts": texts}, fh, ensure_ascii=False, separators=(",", ":"))
    with open(os.path.join(CONTENT, "lemmas.json"), "w", encoding="utf-8") as fh:
        json.dump({**head, "lemmas": eng.lemmas}, fh, ensure_ascii=False, separators=(",", ":"))

    if args.report:
        src = Counter(e["src"].split("+")[0] for e in texts.values())
        toks = [t for e in texts.values() for t in e["toks"] if t.get("p") != "punct"]
        amb = sum(1 for t in toks if t.get("amb"))
        nowhy = sum(1 for t in toks if "case" in t.get("f", {}) and not t.get("why"))
        unk = sum(1 for t in toks if t.get("p") == "unk")
        glossed = sum(1 for e in eng.lemmas.values() if e.get("en"))
        print(f"strings: {len(texts)}  parsed: {src['parse']}  partly: {src['partial']}  guessed: {src['guess']}")
        print(f"words: {len(toks)}  ambiguous guesses: {amb}  unknown: {unk}  case without reason: {nowhy}")
        print(f"lemmas: {len(eng.lemmas)}  with English gloss: {glossed}  with inflection table: "
              f"{sum(1 for e in eng.lemmas.values() if e.get('forms'))}")
        for f in ("morph.json", "lemmas.json"):
            print(f, os.path.getsize(os.path.join(CONTENT, f)) // 1024, "KB")


if __name__ == "__main__":
    main()

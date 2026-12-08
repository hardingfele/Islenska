"""Hand corrections and core glosses for the word engine (tools/morph.py).

OVERRIDES fixes what the parser gets wrong or can't explain, keyed by the exact course string.
  "note":   an explanation for the whole phrase
  "tokens": per-word fixes, keyed by the word as written: {"f": {...features}, "why": "...", "r": role}

CORE_GLOSSES gives English for common words the course word lists don't cover.
Key by "lemma/category" when one spelling is several words (við = we / at), else by lemma.
The text also notes when the parser keeps a set phrase as one unit (á morgun).
Categories: pfn personal pronoun, fn other pronoun, so verb, fs preposition, st conjunction,
ao adverb, uh interjection, to numeral, nhm infinitive marker.
"""

_GREETING = "A greeting is a wish (“I wish you a good day”), so the words are in the accusative."
_GREETING_WHY = "Accusative: a greeting is a wish, so it takes the object form"

OVERRIDES = {
    "Mig langar í kaffi.": {
        "tokens": {
            "í": {"f": {"case": "þf"}, "why": "“langa í” (to want) takes the accusative"},
            "kaffi": {"f": {"case": "þf"}, "r": "prep", "why": "Accusative because of “í”: “langa í” takes the accusative"},
        },
    },
    "Góðan daginn": {"note": _GREETING, "tokens": {"Góðan": {"why": _GREETING_WHY}, "daginn": {"why": _GREETING_WHY}}},
    "góðan daginn": {"note": _GREETING, "tokens": {"góðan": {"why": _GREETING_WHY}, "daginn": {"why": _GREETING_WHY}}},
    "Góðan daginn. Get ég aðstoðað?": {"tokens": {"Góðan": {"why": _GREETING_WHY}, "daginn": {"why": _GREETING_WHY}}},
    "Hvernig segir maður þetta á íslensku?": {
        "tokens": {
            "á": {"l": "á", "c": "fs", "p": "fs", "f": {"case": "þgf"}, "r": "prep",
                  "why": "á + dative: “á íslensku” = in Icelandic"},
            "þetta": {"r": "obj", "h": "segir", "why": "Accusative: the object of “segja”"},
            "íslensku": {"l": "íslenska", "c": "kvk", "p": "no", "f": {"case": "þgf", "num": "et", "gender": "kvk"},
                         "r": "prep", "h": "á", "why": "Dative because of “á”: “á íslensku” = in Icelandic"},
        },
    },
    "Góð börn fá eitthvað lítið í skóinn, en óþæg börn fá kartöflu.": {
        "tokens": {
            "lítið": {"l": "lítill", "c": "lo", "p": "lo", "f": {"case": "þf", "num": "et", "gender": "hk"}, "r": "agree",
                      "h": "eitthvað", "why": "Neuter, accusative, singular — agrees with “eitthvað” (the object of “fá”)"},
        },
    },
    "Ég á einn bróður og eina systur.": {
        "tokens": {
            "eina": {"l": "einn", "c": "to", "p": "to", "f": {"case": "þf", "num": "et", "gender": "kvk"}, "r": "agree",
                     "h": "systur", "why": "Feminine, accusative, singular — agrees with “systur” (the object of “eiga”)"},
        },
    },
    "Á morgnana getur verið sól, en eftir hádegi kemur oft rigning og vindur.": {
        "tokens": {
            "vindur": {"l": "vindur", "c": "kk", "p": "no", "f": {"case": "nf", "num": "et", "gender": "kk"}, "r": "subj",
                       "why": "Nominative: part of the subject (“rigning og vindur” is what comes)"},
        },
    },
    "Á sumrin er bjart allan sólarhringinn.": {
        "tokens": {"bjart": {"r": "prd", "why": "Neuter, nominative: describes the light or weather (“það er bjart” = it's bright)"}},
    },
    "Með súkkulaði?": {"tokens": {
        "Með": {"f": {"case": "þgf"}, "why": "með + dative = with (together with)"},
        "súkkulaði": {"f": {"case": "þgf"}, "r": "prep", "why": "Dative because of “með”: with chocolate"}}},
    "Já, eitt herbergi með sturtu. Kvöldmatur er klukkan sjö.": {"tokens": {
        "með": {"f": {"case": "þgf"}, "why": "með + dative = with (together with)"},
        "sturtu": {"f": {"case": "þgf"}, "r": "prep", "why": "Dative because of “með”: a room with a shower"}}},
    "Jú, með súkkulaði uppi í rúmi. Það er hefð.": {"tokens": {
        "með": {"f": {"case": "þgf"}, "why": "með + dative = with (together with)"},
        "súkkulaði": {"f": {"case": "þgf"}, "r": "prep", "why": "Dative because of “með”: with chocolate"}}},
    "Gleðileg jól! Takk fyrir að bjóða mér.": {"tokens": {
        "fyrir": {"f": {"case": "þf"}, "why": "“Takk fyrir að…” = thanks for (doing something)"},
        "mér": {"r": "obj", "why": "Dative: “bjóða” (to invite) takes the person in the dative"}}},
    "Velkomin á þorrablót! Viltu smakka hákarl?": {"tokens": {
        "á": {"l": "á", "c": "fs", "p": "fs", "f": {"case": "þf"}, "r": "prep", "why": "á + accusative: welcome to (an event you've come to)"},
        "þorrablót": {"l": "þorrablót", "c": "hk", "p": "no", "f": {"case": "þf", "num": "et", "gender": "hk"}, "r": "prep", "h": "á",
                      "why": "Accusative because of “á”: welcome to the feast"}}},
    "Ég heiti Sam Smith.": {"tokens": {"Smith": {"f": {"case": "nf"}, "r": "prd", "why": "Nominative: part of your name"}}},
    "Hvað mælirðu með?": {"tokens": {"Hvað": {"why": "“Hvað” is the thing being recommended. Careful speakers say “Hverju mælirðu með?”, in the dative because of “með”"}}},
    "Ég sakna ykkar. Bestu kveðjur.": {"tokens": {
        "Bestu": {"f": {"case": "þf"}, "why": "Accusative: short for “(I send you) best wishes”"},
        "kveðjur": {"f": {"case": "þf"}, "why": "Accusative: short for “(I send you) best wishes”"}}},
    "Nei, ekki mjög. En það er hálka, svo farið varlega.": {"tokens": {
        "farið": {"l": "fara", "c": "so", "p": "so", "f": {"mood": "imperative", "num": "ft"}, "r": "verb",
                  "why": "Imperative of “fara”, to several people: farið varlega = go carefully"}}},
    "Systir mín á gistiheimili hérna rétt hjá. Ég hringi í hana.": {"tokens": {
        "rétt": {"l": "rétt", "c": "ao", "p": "ao", "why": "“rétt hjá” = right nearby"},
        "hana": {"why": "Accusative because of “í”: “hringja í” someone = to call them"}}},
    "Í alvöru? Takk, Gunna!": {"tokens": {"Í": {"f": {"case": "þgf"}, "why": "Fixed phrase: “í alvöru” = really, seriously (í + dative)"}, "alvöru": {"f": {"case": "þgf"}, "why": "Fixed phrase: “í alvöru” = really, seriously (í + dative)"},
        "Gunna": {"f": {"case": "nf"}, "r": "prd", "why": "Nominative: talking to someone by name"}}},
    "Í alvöru? Hvað lengi?": {"tokens": {"Í": {"f": {"case": "þgf"}, "why": "Fixed phrase: “í alvöru” = really, seriously (í + dative)"}, "alvöru": {"f": {"case": "þgf"}, "why": "Fixed phrase: “í alvöru” = really, seriously (í + dative)"}}},
    "Gott kvöld": {"note": _GREETING, "tokens": {"Gott": {"f": {"case": "þf"}, "why": _GREETING_WHY},
                                                 "kvöld": {"f": {"case": "þf"}, "why": _GREETING_WHY}}},
    "Góða nótt": {"note": _GREETING, "tokens": {"Góða": {"f": {"case": "þf"}, "why": _GREETING_WHY},
                                                "nótt": {"f": {"case": "þf"}, "why": _GREETING_WHY}}},
}

# Idioms the parser gets wrong word by word: phrase -> (English, explanation on each word[, {word: (lemma, category)}])
FIXED = {
    "til vinstri": ("to the left", "Fixed phrase: “til vinstri” = to the left"),
    "til hægri": ("to the right", "Fixed phrase: “til hægri” = to the right"),
    "allt í lagi": ("OK / all right", "Fixed phrase: “allt í lagi” = OK (literally: all in order)",
                    {"allt": ("allur", "fn"), "í": ("í", "fs"), "lagi": ("lag", "hk")}),
    "góðan daginn": ("good morning / good day", _GREETING_WHY),
    "góðan dag": ("good day", _GREETING_WHY),
    "gott kvöld": ("good evening", _GREETING_WHY),
    "góða nótt": ("good night", _GREETING_WHY),
    "í alvöru": ("really? seriously?", "Fixed phrase: “í alvöru” = really, seriously"),
    "hvað lengi": ("how long", "Fixed phrase: “hvað lengi?” = how long?"),
    "á mánuði": ("per month", "“á mánuði” = per month (á + dative)"),
    "takk kærlega": ("thank you very much", "Fixed phrase: “takk kærlega” = thanks a lot"),
    "fram og til baka": ("there and back (return)", "Fixed phrase: “fram og til baka” = there and back, a return trip",
                         {"fram": ("fram", "ao")}),
    "gjörðu svo vel": ("here you go / please", "Fixed phrase: “gjörðu svo vel” = here you go (literally: do so well)"),
    "góða ferð": ("have a good trip", "A wish (“have a good trip”), so it's in the accusative"),
}

# English for a word as written, where the lemma's gloss would mislead (hvað's lemma is hver)
TOKEN_EN = {"hvað": "what", "hvaðan": "where from", "ertu": "are you", "talarðu": "do you speak"}

# Corrections for a word pattern wherever it appears. Numbers count words from the start of the
# pattern (0 = first word), and can reach past it (2 = the word after "kostar").
PATTERNS = {
    "hvað kostar": {
        0: {"f": {"case": "þf"}, "r": "obj", "why": "Accusative: the price is the object of “kosta” (what does it cost?)"},
        2: {"f": {"case": "nf"}, "r": "subj", "why": "Nominative: the subject — the thing that costs"},
    },
    "hvað heitir": {
        0: {"r": "prd", "why": "Nominative: “hvað” stands in for the name you're asking about"},
        2: {"r": "subj", "why": "Nominative: the subject"},
    },
}

# Words the parser gives the wrong lemma or class wherever they appear: surface -> (lemma, category)
WORD_FIXES = {
    "auðvitað": ("auðvitað", "ao"),
    "snemma": ("snemma", "ao"),
    "nætur": ("nótt", "kvk"),
    "tíu": ("tíu", "töl"),
    "aftast": ("aftast", "ao"),
    "nei": ("nei", "uh"),
    "já": ("já", "uh"),
    "mmm": ("mmm", "uh"),
    "kærlega": ("kærlega", "ao"),
    "endilega": ("endilega", "ao"),
    "ef": ("ef", "st"),
    "austur": ("austur", "ao"),
}

CORE_GLOSSES = {
    # set phrases the tokenizer keeps as one unit
    "á morgun": "tomorrow", "í gær": "yesterday", "í dag": "today", "hinum megin": "on the other side",
    "til baka": "back", "á kvöldin": "in the evenings", "á morgnana": "in the mornings",
    # places
    "Ísland": "Iceland", "Reykjavík": "Reykjavík", "Keflavík": "Keflavík", "Ameríka": "America",
    # personal pronouns
    "ég": "I", "þú": "you (one person)", "hann": "he / it", "hún": "she / it", "það/pfn": "it",
    "við/pfn": "we", "þið": "you (several)", "þeir": "they (men)", "þær": "they (women)", "þau": "they (mixed)",
    # other pronouns
    "þessi": "this", "sá": "that / the one", "minn": "my / mine", "þinn": "your (one person)",
    "sinn": "his / her / their own", "hver": "who / which / each", "hvaða": "which / what kind of",
    "hvað": "what", "enginn": "no / none / nobody", "allur": "all", "annar": "other / second",
    "nokkur": "some / any", "einhver": "someone / some", "sjálfur": "-self", "það/fn": "that / it",
    "ekkert": "nothing",
    # verbs
    "vera": "to be", "hafa": "to have", "eiga": "to own / have", "fara": "to go", "koma": "to come",
    "geta": "can / to be able to", "vilja": "to want", "ætla": "to intend / be going to", "fá": "to get",
    "gera": "to do / make", "segja": "to say", "tala": "to speak", "skilja": "to understand",
    "heita": "to be called", "búa": "to live (reside)", "vinna": "to work", "kaupa": "to buy",
    "borga": "to pay", "taka": "to take", "sjá": "to see", "vita": "to know (a fact)",
    "þekkja": "to know (a person or place)", "kunna": "to know how to", "mega": "may / to be allowed to",
    "verða": "to become / have to", "langa": "to want, long for (Mig langar…)", "líka/so": "to like (Mér líkar…)",
    "þakka": "to thank", "hjálpa": "to help", "aðstoða": "to assist", "gista": "to stay (overnight)",
    "læra": "to learn", "drekka": "to drink", "borða": "to eat", "opna": "to open", "loka": "to close",
    "bíða": "to wait", "spyrja": "to ask", "finna": "to find", "leita": "to look for", "kosta": "to cost",
    "panta": "to order / book", "fljúga": "to fly", "lenda": "to land", "keyra": "to drive", "ganga": "to walk",
    "hlaupa": "to run", "skoða": "to look at / visit", "afsaka": "to excuse", "kynnast": "to get to know",
    "sjást": "to see each other (Sjáumst = see you)",
    # prepositions
    "í": "in / into", "á/fs": "on / at", "til": "to", "frá": "from", "með": "with", "um": "about / around",
    "af": "of / off / from", "að/fs": "to / at", "fyrir": "for / in front of", "eftir": "after",
    "undir": "under", "yfir": "over", "við/fs": "at / by / with", "hjá": "at (someone's place) / with",
    "úr": "out of", "án": "without", "vegna": "because of", "milli": "between",
    # conjunctions and the infinitive marker
    "og": "and", "en/st": "but / than", "eða": "or", "ef": "if", "þegar": "when", "sem": "who / which / that",
    "að/st": "that", "að/nhm": "to (before a verb)", "hvort": "whether",
    # adverbs and interjections
    "ekki": "not", "já": "yes", "nei": "no", "jú": "yes (answering a negative question)", "takk": "thanks",
    "hér": "here", "hérna": "here", "þar": "there", "þarna": "over there", "hvar": "where",
    "hvert": "where to", "hvaðan": "where from", "hvenær": "when", "hvernig": "how", "mjög": "very",
    "vel": "well", "líka/ao": "also / too", "aftur": "again / back", "núna": "now", "nú": "now",
    "kannski": "maybe", "bara": "just / only", "svo": "so / then", "alltaf": "always", "aldrei": "never",
    "oft": "often", "stundum": "sometimes", "strax": "right away", "seinna": "later", "fyrst": "first",
    "svona": "like this", "þá": "then", "heima": "at home", "heim": "home (going home)", "úti": "outside",
    "inni": "inside", "niðri": "downstairs / down there", "uppi": "upstairs / up there", "niður": "down",
    "upp": "up", "út": "out", "inn": "in", "beint": "straight", "áfram": "on / forward", "saman": "together",
    "smá": "a little", "of": "too (too much)", "ennþá": "still", "bless": "bye", "halló": "hello", "hæ": "hi",
    # nouns, adjectives and other words in the course sentences (drafted Dec 2026; check in native review)
    "kvöld": "evening", "fyrirgefa": "to forgive (Fyrirgefðu = sorry)", "gjöra": "to do (old form of gera)",
    "velkominn": "welcome", "kaldur": "cold", "hlýr": "warm", "auga": "eye", "Íslendingur": "Icelander",
    "hestur": "horse", "kona": "woman / wife", "íslenska": "Icelandic (the language)", "enska": "English (the language)",
    "sund": "swimming / swimming pool", "maður": "man / person (also “one”, as in “segir maður”)", "lesa": "to read",
    "bók": "book", "margur": "many (fleiri = more)", "hlið": "side / gate", "frábær": "great", "króna": "króna (crown)",
    "breyta": "to change", "hraður": "fast (hratt = quickly)", "hádegi": "noon", "vetur": "winter", "dimmur": "dark",
    "sumar": "summer", "bjartur": "bright", "sólarhringur": "24 hours (a day and night)", "norður": "north",
    "leið": "way / route", "stoppa": "to stop", "jól": "Christmas", "byggð": "settlement / inhabited area",
    "setja": "to put", "skór": "shoe", "gluggi": "window", "óþægur": "naughty", "kartafla": "potato",
    "klósett": "toilet", "Bandaríki": "the United States", "kynna": "to introduce", "reikningur": "bill / account",
    "klukka": "clock (klukkan = o'clock)", "svangur": "hungry", "elska": "to love", "þak": "roof",
    "biðja": "to ask (for)", "hvalur": "whale", "haust": "autumn", "sauður": "sheep", "bátur": "boat",
    "æfing": "practice / exercise", "sitja": "to sit", "köttur": "cat", "hattur": "hat", "fínn": "fine",
    "hnífur": "knife", "sömuleiðis": "likewise", "hægur": "slow (hægt = slowly)", "mál": "language / matter",
    "beinn": "straight", "mikill": "big / much", "þangað": "there (to that place)", "lengi": "for a long time",
    "laga": "to fix", "peningur": "coin (peningar = money)", "æ": "oh", "hjúkk": "phew", "brottför": "departure",
    "snyrting": "restroom", "reyna": "to try", "tilgangur": "purpose", "ferð": "trip", "lag": "order (í lagi = OK)",
    "tollskyldur": "subject to customs duty", "langur": "long", "tími": "time / hour", "bil": "gap / interval",
    "þráðlaus": "wireless", "net": "net / internet", "pantaður": "booked", "þriðji": "third", "nálægur": "nearby",
    "efri": "upper", "gangur": "corridor / hallway", "næstur": "next / nearest", "kær": "dear", "þökk": "thanks",
    "bjóða": "to offer / invite", "smár": "small", "ávöxtur": "fruit", "aftari": "rear / back", "heitur": "hot",
    "pottur": "pot / hot tub", "armband": "wristband", "muna": "to remember", "áður": "before", "laug": "pool",
    "opinn": "open", "athuga": "to check", "vefur": "web / website", "skrítinn": "strange", "svolítið": "a little",
    "leiðbeining": "instruction", "pakki": "package", "neyðartilfelli": "emergency", "hiti": "heat / temperature",
    "þurfa": "to need", "ha": "huh?", "þrjátíu": "thirty", "fimmtíu": "fifty", "fjörutíu": "forty",
    "miðbær": "town centre", "síðari": "later / second", "auðvitað": "of course", "vinstri": "left", "hægri": "right",
    "lítill": "small / little", "Sam": "(a name)", "Halla": "(a name)", "steinn": "stone",
    "þreyta": "to tire (þreyttur = tired)", "hringja": "to call (on the phone)", "snemma": "early", "fram": "forward / out",
    "allur": "all", "lag": "order (í lagi = OK)", "aftast": "at the very back",
    "átta hundruð": "eight hundred", "tíu þúsund krónur": "ten thousand krónur",
    "þrettán hundruð krónur": "thirteen hundred krónur", "níu hundruð krónur": "nine hundred krónur",
    "einn einn tveir": "one one two (112, the emergency number)",
    # places and names
    "Akureyri": "Akureyri (town in north Iceland)", "Eyjafjörður": "Eyjafjörður (fjord in north Iceland)",
    "Borgarnes": "Borgarnes (town in west Iceland)", "Vík": "Vík (village in south Iceland)",
    "Eyjafjöll": "Eyjafjöll (mountains in south Iceland)", "Vegagerðin": "the Icelandic Road Administration",
    "Hallgrímskirkja": "Hallgrímskirkja (church in Reykjavík)", "Skólavörðustígur": "Skólavörðustígur (street in Reykjavík)",
    "Kanada": "Canada", "Grýla": "Grýla (mother of the Yule Lads)", "Leppalúði": "Leppalúði (Grýla's husband)",
    # numerals
    "einn": "one", "tveir": "two", "þrír": "three", "fjórir": "four", "fimm": "five", "sex": "six",
    "sjö": "seven", "átta": "eight", "níu": "nine", "tíu": "ten",
}

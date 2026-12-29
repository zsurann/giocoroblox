"""Traduce le frasi di frasi.luau e scrive src/lingue/Texts.csv, che Rojo trasforma nella tabella di traduzione del gioco.

python3 lingue/traduci.py [rivedi] [it fr ...]   (senza lingue: tutte; "rivedi" fa rileggere e correggere le traduzioni, mai
l'italiano che è riletto a mano). Le traduzioni restano in lingue/tradotte/*.json: si traduce solo
ciò che manca, e una frase corretta a mano lì non viene più toccata. A Gemini vanno solo i testi del gioco.
"""
import csv, json, os, re, subprocess, sys, time, unicodedata, urllib.request
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
API = "https://generativelanguage.googleapis.com/v1beta/models/{}:generateContent"
MODELS = ["gemini-3.1-flash-lite", "gemini-3.5-flash-lite", "gemini-3.1-flash-lite", "gemini-flash-lite-latest"]
LANGUAGES = {
    "it": "Italian", "es": "Spanish (neutral Latin American)", "fr": "French", "de": "German", "pt": "Portuguese (Brazil)",
    "ru": "Russian", "pl": "Polish", "tr": "Turkish", "id": "Indonesian", "vi": "Vietnamese", "th": "Thai", "ja": "Japanese",
    "ko": "Korean", "zh-hans": "Chinese (Simplified)", "zh-hant": "Chinese (Traditional, Taiwan)", "ar": "Arabic", "hi": "Hindi",
    "nl": "Dutch", "sv": "Swedish", "da": "Danish", "nb": "Norwegian Bokmål", "fi": "Finnish", "cs": "Czech", "sk": "Slovak",
    "hu": "Hungarian", "ro": "Romanian", "bg": "Bulgarian", "el": "Greek", "uk": "Ukrainian", "hr": "Croatian",
    "sr": "Serbian (Cyrillic)", "bs": "Bosnian", "sl": "Slovenian", "sq": "Albanian", "et": "Estonian", "lv": "Latvian",
    "lt": "Lithuanian", "ms": "Malay", "fil": "Filipino", "bn": "Bengali", "my": "Burmese", "ka": "Georgian", "kk": "Kazakh (Cyrillic script)",
    "km": "Khmer", "si": "Sinhala",
}
BATCH, LANES = 200, 3  # la quota gratuita: 15 domande al minuto
# I nomi dei tasti: si traducono per primi, e le frasi che li nominano li ripetono uguali.
BUTTONS = ["THROW!", "GOLDEN", "TRAIN", "PAST", "FUTURE", "BOOK", "PETS", "SHOP", "MENU", "TRADE", "REBIRTH", "SETTINGS", "EQUIP BEST", "MY NET",
           "CLAIM ALL", "TIME TREE", "TIME CAPSULE", "READY", "WAIT!", "PERFECT!", "LUCKY", "NORMAL", "HOURGLASSES", "TRAILS",
           "TIME CRACK", "TIME GUARDIAN", "Book powers", "PEN", "HUGE", "BIG", "COLOSSAL", "cash"]
GLOSSARY = """- Meanings: FORCE = strength of the throw. TRAIN is ALWAYS the verb "to exercise, to practise" (get stronger with the hourglass),
  NEVER a railway train; only TIME TRAIN / Time Train is a railway train. PEN is ALWAYS an enclosure for animals (corral, paddock), NEVER
  a writing pen. BOOK = the noun, a collection album. FORGE = workshop. PARTY = celebration effect. TRAIL = ribbon of light behind the
  player. NET = the hand net the player throws to CATCH animals
  (like a butterfly or fishing net), NEVER a computer network. CATCH = to capture a creature. CLAIM = to collect a prize. LUCK, LUCKY = fortune. LV = level. REBIRTH = prestige reset. MARK names (Plain, Amber, Crystal,
  Cosmic, Paradox, Eclipse) and size names (Big, Huge = very large, Colossal) are qualities of a find. AGE = historical era. "1 IN N" =
  one chance in N. FLIP = one turn of the hourglass. SAND = what hourglasses give. PERFECT = the best hit of the aim bar. FIND = an
  object found, a relic. "{1} Mouse", "{1} Fox"... = a creature carrying the object {1}. CASH = the money you spend, the everyday word
  a child uses in that language. THROW = to throw with the hand. EQUIP BEST = put the best creatures in the pen.
  THROW AT ONCE = throw several objects TOGETHER, at the same time (never "immediately"). SLOW TIME = slow motion."""
PROMPT = """You localize a cheerful Roblox game for children into {language}. The player throws a net into a time portal;
it travels to a past (or future) age and comes back with a mystery creature inside, a "find", that lives in a pen and earns cash.
Rules:
- Natural, simple, fun words a 9-year-old understands; address the player informally. Use the usual Roblox/gaming terms of {language}.
- Labels sit on small buttons: be as SHORT as the English, never longer than about 130% of it.
- Keep every placeholder like {{1}} {{2}} exactly once each (you may reorder them), and keep emoji, numbers, $, %, +, x{{1}} and \\n.
- UPPERCASE stays uppercase (if the script has case). Translate everything, including names of items, ages and invented creatures
  (keep a proper nickname only when it cannot be translated). Never leave English unless it is the usual word in {language} games.
{glossary}
Answer only a JSON object: every key is one English phrase below, copied exactly, and its value is the translation of that phrase.
{names}{phrases}"""
REVIEW = """You are the native {language} proofreader of a cheerful Roblox game for children. Below, English phrase -> current {language}
translation. Find the translations that are WRONG: wrong meaning (a homonym, for example), misspelled or invented words, words of
another language, broken grammar, English left where {language} has a normal word, UPPERCASE lost, a button name different from the
list of chosen names, or much longer than the English. Leave good ones alone: do not change style.
Keep every placeholder like {{1}}, emoji, number, $, %, + and \\n exactly.
{glossary}
Answer only a JSON object with the CORRECTED ones: key = the English phrase copied exactly, value = the right translation. Answer {{}} if all are good.
{names}{phrases}"""


def holes(words):
    """I pezzi che cambiano e i numeri: devono esserci tutti, e nessuno in più."""
    return sorted(re.findall(r"\{\d\}|\d+", digits(words)))


def digits(words):
    """Le cifre bengalesi, birmane... diventano le nostre: il gioco scrive i numeri così."""
    return "".join(str(unicodedata.digit(c)) if c.isdigit() and not c.isascii() and unicodedata.category(c) == "Nd" else c for c in words)


def fits(phrase, words):
    # "one more" può diventare "+1": una frase senza cifre né pezzi può guadagnare un numero.
    return isinstance(words, str) and words.strip() and (holes(words) == holes(phrase) or not holes(phrase) and "{" not in words)


def ask(language, phrases, names, prompt=PROMPT):
    names = "Already chosen, reuse them whenever a phrase mentions them: " + json.dumps(names, ensure_ascii=False) + "\n" if names else ""
    body = json.dumps({
        "contents": [{"parts": [{"text": prompt.format(language=LANGUAGES[language], glossary=GLOSSARY, names=names, phrases=json.dumps(
            phrases, ensure_ascii=False, indent=0))}]}],
        "generationConfig": {"responseMimeType": "application/json", "temperature": 0.3, "maxOutputTokens": 40000},
    }).encode()
    for turn in range(8):
        try:
            request = urllib.request.Request(API.format(MODELS[(turn + (prompt is REVIEW)) % len(MODELS)]), body, {"Content-Type": "application/json"})
            reply = json.load(urllib.request.urlopen(request, timeout=90))
            answer = json.loads("".join(p.get("text", "") for p in reply["candidates"][0]["content"]["parts"]))
            answer = {key.replace("\n", "\\n"): words for key, words in answer.items()}
            good = {}
            for phrase in phrases:
                words = answer.get(phrase)
                if fits(phrase, words):
                    good[phrase] = digits(words.strip()).replace("\n", "\\n")
            return good
        except Exception as error:  # rete, limite al minuto, risposta tagliata: si riprova con calma
            print(language, type(error).__name__, getattr(error, "code", ""), flush=True)
            time.sleep(16)
    return {}


def upper(words, language):
    if language == "tr":
        words = words.replace("i", "İ")
    return re.sub(r"X(\{\d\})", r"x\1", words.upper())


def main():
    phrases = json.loads(subprocess.run(["lune", "run", os.path.join(HERE, "frasi"), "json"], capture_output=True, text=True, check=True).stdout)
    mixed = {p.upper(): p for p in phrases if p.upper() != p}  # la maiuscola si ricava, non si traduce due volte
    folder = os.path.join(HERE, "tradotte")
    os.makedirs(folder, exist_ok=True)
    chosen = [a for a in sys.argv[1:] if a != "rivedi"] or list(LANGUAGES)
    done = {}

    def one(language):
        path = os.path.join(folder, language + ".json")
        known = json.load(open(path)) if os.path.exists(path) else {}
        new = [b for b in BUTTONS if b not in known]
        if new:
            known.update(ask(language, new, {}))
        for _ in range(3):
            missing = [p for p in phrases if p not in known and p not in mixed]
            for start in range(0, len(missing), BATCH):
                known.update(ask(language, missing[start:start + BATCH], {b: known[b] for b in BUTTONS if b in known}))
                json.dump(known, open(path, "w"), ensure_ascii=False, indent=0, sort_keys=True)
        fixed = 0
        if "rivedi" in sys.argv and language != "it":
            rest = [p for p in phrases if p in known and p not in BUTTONS]
            for part in [[b for b in BUTTONS if b in known], *(rest[i:i + BATCH] for i in range(0, len(rest), BATCH))]:
                better = ask(language, {p: known[p] for p in part}, {b: known[b] for b in BUTTONS if b in known}, REVIEW)
                fixed += sum(known[p] != words for p, words in better.items())
                known.update(better)
                json.dump(known, open(path, "w"), ensure_ascii=False, indent=0, sort_keys=True)
        missing = [p for p in phrases if p not in known and p not in mixed]
        print(language, len(known), "mancano", len(missing), missing[:4], "corrette", fixed, flush=True)

    with ThreadPoolExecutor(LANES) as pool:
        list(pool.map(one, chosen))

    for language in LANGUAGES:
        path = os.path.join(folder, language + ".json")
        if os.path.exists(path):
            done[language] = json.load(open(path))
    out = os.path.join(HERE, "..", "src", "lingue", "Texts.csv")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w", newline="") as file:
        table = csv.writer(file, lineterminator="\n")
        table.writerow(["Source", *done])
        for phrase in phrases:
            loud = phrase == phrase.upper() and "x{" not in phrase and "\n" not in phrase
            row = [(upper(known[phrase], language) if loud else known[phrase]) if phrase in known else upper(known[mixed[phrase]], language) if mixed.get(phrase) in known else phrase
                   for language, known in done.items()]
            table.writerow([words.replace("\\n", "\n") for words in (phrase, *row)])
    print(out, os.path.getsize(out) // 1024, "KB")


if __name__ == "__main__":
    main()

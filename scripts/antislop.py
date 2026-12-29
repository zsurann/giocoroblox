#!/usr/bin/env python3
"""Controllo anti slop dei testi che il giocatore legge. Uso: scripts/antislop.py [cartella del gioco]
Guarda le stringhe di src, lingue/testi.luau e gli eventuali testi della vetrina. Uscita 1 se trova errori.
Le regole a occhio (icone, modelli, suoni...) stanno in lavoro/ANTISLOP.md del gioco."""
import re, sys
from pathlib import Path

PANEL = {"OwnerPanel.luau", "Owner.luau"}  # li vede solo il proprietario

# (regola, pezzo di testo, motivo): senza motivo non si aggiunge. Una riga che non serve più è un errore.
EXCEPT = [
    ("nome", "creature per throw", "testo d'acquisto dei pass: si cambia solo col sì dell'utente"),
    ("nome", "creatures per throw", "testo d'acquisto dei pass: si cambia solo col sì dell'utente"),
    ("nome", "FIRST CREATURE", "nome di un distintivo già creato su Roblox"),
    ("numeri", "1 IN 987654", "testo finto che serve solo a misurare la larghezza"),
    ("nome", "5 creatures", "nome del passo nelle statistiche (Config.steps), il giocatore non lo legge"),
    ("nome", "10 creatures", "nome del passo nelle statistiche (Config.steps), il giocatore non lo legge"),
    ("nome", "% hourglass sand", "testo del pass VIP, acquisto"),
    ("nome", "x{} sand", "riga col prezzo della clessidra"),
    ("nome", "RELIC SEEKER", "nome di un titolo già assegnato"),
    ("nome", "RELIC SMITH", "nome di un titolo già assegnato"),
    # debito: emoji da sostituire con le icone disegnate (lavoro/ANTISLOP.md)
    ("emoji", "♾️{}", "debito: targhetta sopra la testa"),
    ("emoji", "⭐{}", "debito: targhetta sopra la testa"),
    ("emoji", "🎁 {} gave you", "debito: avviso di regalo"),
    ("emoji", "🍀 {} gave everyone", "debito: avviso di fortuna per tutti"),
    ("emoji", "🎯 {}", "debito: classifiche in piazza"),
    ("emoji", "🌀{} 🏺{}", "debito: classifiche in piazza"),
    ("emoji", "👑 {}", "debito: nome sopra il visitatore"),
    ("emoji", ", ⭐ {}", "debito: premio di pagina nel Libro"),
    ("emoji", "❌ ", "debito: elenco cosa perdi / cosa tieni"),
    ("emoji", "✅ stars", "debito: elenco cosa perdi / cosa tieni"),
    ("emoji", "⭐ LUCK x", "debito: barra della fortuna"),
    ("emoji", "🔥{}", "debito: barra della fortuna"),
    ("emoji", "Gift: ⭐", "debito: fumetto del visitatore"),
    ("emoji", "⏪ REWIND", "debito: riavvolgimento"),
]

AI = re.compile(
    r"(?i)\b(elevate|unleash|delve|dive into|embark|seamless(ly)?|immersive|immerse yourself|supercharge|revolutioni[sz]e|"
    r"game.?changer|cutting.edge|look no further|unlock the (power|potential)|(journey|adventure) (awaits|begins)|awaits you|"
    r"get ready to|whether you'?re|in the (world|realm) of|not just [^.!?]{1,40}, (it'?s|but))\b"
)
ADJ = r"(?:fun|epic|amazing|awesome|exciting|unique|incredible|magical|thrilling|endless|vibrant|stunning|fast|bold)"
RULES = [
    ("frase-ia", AI),
    ("lineetta", re.compile("[—–―]")),
    ("terzina", re.compile(rf"(?i)\b{ADJ}[,.!] {ADJ}(,| and| &|[.!]) (and )?{ADJ}\b")),
    ("esclamativi", re.compile(r"!!|!.*!.*!")),
    ("emoji", re.compile("[\U0001f000-\U0001faff⭐✅❌♾⏪⏳⚡✨☄⚙⚒]")),
    # un tasto nominato in una frase si scrive come sul tasto
    ("maiuscole", re.compile(r"\b[Pp]ress (Throw|Golden|Train|Ready|Wait|Claim|Shop|Book|Menu|Rebirth|Pets)\b|"
                             r"\b[Tt]ap (Throw|Golden|Train|Ready|Wait|Claim|Shop|Book|Menu|Rebirth|Pets)\b")),
    ("nome", re.compile(r"(?i)\b(creatures?|relics?|your bag)\b|\bx\{\} sand\b|\bsand from\b|% hourglass sand")),
    ("segnaposto", re.compile(r"(?i)\b(lorem|ipsum|todo|tbd|fixme|placeholder|asdf)\b")),
    ("doppione", re.compile(r"(?i)\b(the|a|an|to|and|your|you|of|is) \1\b")),
    ("numeri", re.compile(r"\b\d+(\.\d+)?x\b|(?<![\w.,#:/=-])\d{5,}\b")),  # x2 e non 2x; 10,000 e non 10000
]
# Un tasto scritto a mano in minuscolo accanto agli altri, tutti maiuscoli.
BUTTON = re.compile(r'(?:\.Text\s*=|\bthen|\belse)\s*"(Equip|Claim|Buy|Sell|Spin|Send|Redeem|Grow|Dig)"')

TOKEN = re.compile(
    r"--\[(=*)\[.*?\]\1\]|--[^\n]*|\"(?:\\.|[^\"\\\n])*\"|'(?:\\.|[^'\\\n])*'|`(?:\\.|[^`\\])*`|\[(=*)\[.*?\]\2\]",
    re.S,
)


def strings(code):
    for found in TOKEN.finditer(code):
        words = found.group()
        if not words.startswith("--"):
            cut = len(found.group(2)) + 2 if words[0] == "[" else 1
            yield code.count("\n", 0, found.start()) + 1, words[cut:-cut]


def check(words):
    """Le regole rotte da un testo. I nomi interni (senza spazi) contano solo per le emoji."""
    words = re.sub(r"\{(?:[^{}]|\{[^{}]*\})*\}", "{}", words.replace("\\n", " "))
    if not re.search(r"[A-Za-z]{2}|\{\}", words):
        return []
    return [name for name, rule in RULES if (" " in words.strip() or name == "emoji") and rule.search(words)], words


def broken(words):
    return (check(words) or ([], words))[0]


def selftest():
    for bad, rule in [
        ("Unleash your inner hero", "frase-ia"), ("It's not just a game, it's a journey", "frase-ia"),
        ("Throw — and win", "lineetta"), ("Fun, epic and amazing pets", "terzina"), ("WOW!! So cool", "esclamativi"),
        ("🎁 A gift for you", "emoji"), ("Press Throw to start", "maiuscole"), ("Your {n} creatures", "nome"),
        ("TODO write this", "segnaposto"), ("Go to the the shop", "doppione"), ("A 2x slower marker", "numeri"),
        ("Win 100000 cash", "numeri"),
    ]:
        assert rule in broken(bad), (bad, rule)
    for good in ["Press THROW!", "x2 CASH, 15 MIN", "Golden name, crown, net, trail and pad", "THE 13TH HOUR! Go!",
                 "1 in {format(100000)}", "🎁", "creature"]:
        assert not broken(good), (good, broken(good))
    assert list(strings('-- "no"\nlocal a = "x -- y" --[[ "no" ]]\n`b`')) == [(2, "x -- y"), (3, "b")]


def main():
    selftest()
    root = Path(sys.argv[1] if len(sys.argv) > 1 else "giochi/throw-it-into-the-past").resolve()
    if not root.is_dir():
        sys.exit(f"antislop: {root} non esiste")
    texts = []  # (file, riga, testo)
    for path in sorted(root.glob("src/**/*.luau")):
        if path.name in PANEL:
            continue
        code = path.read_text(encoding="utf-8")
        texts += [(path, line, words) for line, words in strings(code)]
    phrases = root / "lingue/testi.luau"
    errors, seen, used = [], {}, set()
    if phrases.is_file():
        for line, block in strings(phrases.read_text(encoding="utf-8")):
            for offset, words in enumerate(block.split("\n")):
                texts.append((phrases, line + offset, words))
                if words and words in seen:
                    errors.append((phrases, line + offset, "doppione", words))
                seen[words] = True
    for path in sorted(root.glob("lavoro/vetrina/*")):
        if path.suffix in (".txt", ".md"):
            texts += [(path, n, words) for n, words in enumerate(path.read_text(encoding="utf-8").split("\n"), 1)]
    for path, line, words in texts:
        for rule in broken(words):
            plain = check(words)[1]
            skip = [i for i, (name, part, why) in enumerate(EXCEPT) if name == rule and why and part in plain]
            used.update(skip)
            if not skip:
                errors.append((path, line, rule, words))
    for path in sorted(root.glob("src/client/*.luau")):
        for n, code in enumerate(path.read_text(encoding="utf-8").split("\n"), 1):
            if path.name not in PANEL and (found := BUTTON.search(code)):
                errors.append((path, n, "maiuscole", found.group(1)))
    # le eccezioni sono di Throw It Into The Past: quelle non usate si segnalano solo lì
    if root.name == "throw-it-into-the-past":
        errors += [(Path(__file__), 1, "eccezione-inutile", part) for i, (_, part, _) in enumerate(EXCEPT) if i not in used]
    for path, line, rule, words in errors:
        shown = path.relative_to(root) if path.is_relative_to(root) else path.name
        print(f"{shown}:{line} {rule} {words}")
    debt = sum(1 for i in used if EXCEPT[i][2].startswith("debito"))
    print(f"antislop: {len(errors)} errori, {len(used)} eccezioni motivate ({debt} di debito)")
    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()

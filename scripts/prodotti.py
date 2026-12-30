#!/usr/bin/env python3
"""Pass e prodotti in Robux di Throw It Into The Past: crea su Roblox quelli scritti in Config.luau e ne riporta i numeri lì.

python3 scripts/prodotti.py          tabella soltanto: legge da Roblox quelli che ci sono già, non crea e non scrive nulla
python3 scripts/prodotti.py --crea   crea quelli che mancano, uno alla volta, e scrive subito ogni numero in Config.luau

Si può rilanciare: chi ha già un numero in Config, o lo stesso nome su Roblox, non si ricrea. Mai modifiche né cancellazioni.
Un server vecchio che non conosce un pass nuovo lo toglie dal salvataggio: prima si pubblica il gioco che lo contiene, si chiudono
tutti i server vecchi (UPDATE OLD SERVERS nel pannello Owner, o Creator Hub), e solo dopo si pubblica la versione con i numeri.
La chiave Open Cloud la mette il proxy: servono game-pass:read/write e developer-product:read/write.
"""
import io, json, os, re, subprocess, sys, tempfile, time
from urllib.parse import quote

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GAME = os.path.join(ROOT, "giochi/throw-it-into-the-past")
CONFIG = os.path.join(GAME, "src/shared/Config.luau")
LUNE = os.path.join(ROOT, ".tools/bin/lune")
API = "https://apis.roblox.com"
UNIVERSE = 10793933079
KINDS = {  # percorso, elenco nella risposta, campo del numero
    "pass": (f"{API}/game-passes/v1/universes/{UNIVERSE}/game-passes", "gamePasses", "gamePassId"),
    "product": (f"{API}/developer-products/v2/universes/{UNIVERSE}/developer-products", "developerProducts", "productId"),
}
DUMP = """
local fs, serde = require("@lune/fs"), require("@lune/serde")
local Config = require("@lune/luau").load(fs.readFile("src/shared/Config.luau"))()
print(serde.encode("json", { passes = Config.passes, products = Config.products, vip = Config.vip }))
"""


def catalogue():
    """Solo ciò che c'è in Config, con nomi tutti diversi."""
    out = subprocess.run([LUNE, "run", "-"], input=DUMP, cwd=GAME, capture_output=True, text=True, check=True).stdout
    config = json.loads(out)
    vip = config["vip"]
    odds = " Random results: the odds are shown in the game before you buy."
    words = {  # dove la frase della carta, da sola, non basta
        "vip": f"x{vip['cash']} cash, +{vip['slots']} pen slots, +{round((vip['sand'] - 1) * 100)}% hourglass sand, "
               f"{vip['gift'] // 60} minutes of cash every day, golden name, crown, net, trail and pad.",
        "season": "Unlocks the Premium prizes of this month's season. It ends with the month." + odds,
        "spins_3": "3 spins on the Lucky Wheel." + odds,
        "server_luck": "x2 luck for everyone in your server, for 15 minutes." + odds,
        "boost_luck": "x2 luck for 15 minutes of play. Stops while you are away." + odds,
        "boost_cash": "x2 cash for 15 minutes of play. Stops while you are away.",
        "cash_30": "30 minutes of the cash your own creatures make.",
        "cash_120": "2 hours of the cash your own creatures make.",
        "cash_480": "8 hours of the cash your own creatures make.",
        "welcome": "10 minutes of the cash your creatures make and the THANK YOU trail. One time only.",
    }

    def item(kind, thing, id, name, text):
        return {"kind": kind, "id": id, "name": name, "text": text, "price": thing["price"], "icon": thing["icon"], "asset": thing["asset"]}

    def text(thing):
        return words.get(thing["id"]) or thing["text"] + "." + (odds if thing["id"].startswith("hand") else "")

    passes = {thing["id"]: thing for thing in config["passes"]}
    items = [item("pass", thing, thing["id"], thing["name"], text(thing))
             for thing in config["passes"] if not thing.get("unlisted")]
    for thing in config["products"]:
        if thing.get("unlisted"):  # oggetti a sorte: un prodotto solo, per sé e per gli altri
            items.append(item("product", thing, thing["id"], thing["name"], text(passes[thing["pass"]])))
        elif "pass" in thing:
            given = passes[thing["pass"]]
            items.append(item("product", thing, thing["id"], "Gift: " + given["name"], "A gift for a friend in your server. " + text(given)))
        else:
            items.append(item("product", thing, thing["id"], thing["name"], text(thing)))
    names = [(each["kind"], each["name"]) for each in items]
    assert len(set(names)) == len(names), "nomi doppi in Config"
    assert all(each["price"] > 0 and each["text"] for each in items), "manca un prezzo o una descrizione"
    return items


def call(url, *fields):
    """GET, o POST quando ci sono campi. Solo il GET si ripete: un POST senza risposta può aver creato lo stesso."""
    for attempt in range(5):
        done = subprocess.run(["curl", "-sS", "-m", "60", "-w", "\n%{http_code}", *fields, url], capture_output=True, text=True)
        body, _, status = done.stdout.rpartition("\n")
        if done.returncode == 0 and status == "200":
            return json.loads(body)
        if fields or done.returncode == 0 and status != "429" and status[:1] != "5":
            break
        time.sleep(2 ** attempt)
    sys.exit(f"Risposta inattesa da {url}: {status} {body[:400]} {done.stderr}\nMi fermo qui: rilanciare è sicuro, si riparte dall'elenco.")


def existing(kind):
    url, field, number = KINDS[kind]
    found, page = {}, ""
    while True:
        reply = call(f"{url}/creator?pageSize=50" + (f"&pageToken={quote(page)}" if page else ""))
        for thing in reply[field]:
            if thing["name"] in found:
                sys.exit(f"Su Roblox ci sono due {kind} chiamati {thing['name']}: scegliere a mano")
            found[thing["name"]] = thing
        page = reply.get("nextPageToken")
        if not page:
            return found


def price_of(thing):
    return (thing.get("priceInformation") or {}).get("defaultPriceInRobux")


def picture(icon):
    """L'icona del gioco, ritagliata dal foglio e messa su un fondo pieno."""
    from PIL import Image
    with open(os.path.join(GAME, "src/client/Icons.luau"), encoding="utf-8") as file:
        cell = int(re.search(rf"\b{icon} = (\d+)", file.read()).group(1))
    x, y = 2 + 112 * (cell % 9), 2 + 112 * (cell // 9)
    with Image.open(os.path.join(GAME, "art/ui-atlas.png")) as sheet:
        art = sheet.convert("RGBA").crop((x, y, x + 108, y + 108)).resize((340, 340), Image.LANCZOS)
    image = Image.new("RGBA", (512, 512), "#7A35E8")
    image.alpha_composite(art, (86, 86))
    data = io.BytesIO()
    image.convert("RGB").save(data, "PNG")
    return data.getvalue()


def with_number(source, item, number):
    """Config con il numero al suo posto: `asset` della voce, o `gift` del pass per i regali."""
    id, field = item["id"], "asset"
    if id.startswith("gift_"):
        id, field = id[len("gift_"):], "gift"
    start = source.index("Config.passes = {" if item["kind"] == "pass" or field == "gift" else "Config.products = {")
    pattern = re.compile(rf'(\bid = "{re.escape(id)}",[^{{}}]*?\b{field} = )0,')
    found = pattern.search(source, start, source.index("\n} ::", start))
    if not found:
        sys.exit(f"Non trovo {field} = 0 di {id} in Config.luau: scrivere a mano {number}")
    return source[:found.start()] + found.group(1) + f"{int(number)}," + source[found.end():]


def write(item, number):
    with open(CONFIG, encoding="utf-8") as file:  # riletto ogni volta: può averlo toccato qualcun altro
        source = with_number(file.read(), item, number)
    with open(CONFIG, "w", encoding="utf-8") as file:
        file.write(source)


def create(item):
    url, _, number = KINDS[item["kind"]]
    with tempfile.NamedTemporaryFile(suffix=".png") as image:
        image.write(picture(item["icon"]))
        image.flush()
        values = {"name": item["name"], "description": item["text"], "price": item["price"], "isForSale": "true", "isManagedPricingEnabled": "false"}
        if item["kind"] == "pass":
            values["isTrialEnabled"] = "false"
        fields = [part for key, value in values.items() for part in ("--form-string", f"{key}={value}")]
        made = call(url, *fields, "-F", f"imageFile=@{image.name};type=image/png")
    if not made.get(number):
        sys.exit(f"{item['name']}: creato senza numero? {made}")
    write(item, made[number])
    if made.get("name") != item["name"] or price_of(made) != item["price"] or not made.get("isForSale"):
        sys.exit(f"{item['name']}: creato ({made[number]}) ma diverso da Config: {made}")
    return made[number]


def main():
    if sys.argv[1:] not in ([], ["--crea"]):
        sys.exit(__doc__)
    making = bool(sys.argv[1:])
    items, there = catalogue(), {kind: existing(kind) for kind in KINDS}
    source = open(CONFIG, encoding="utf-8").read()
    for item in items:  # prima di creare qualunque cosa: ogni icona e ogni posto in Config ci sono
        picture(item["icon"])
        if not item["asset"]:
            source = with_number(source, item, 1)
    print("| type | id | name | price | icon | description | state |\n|---|---|---|---|---|---|---|")
    for item in items:
        old = there[item["kind"]].get(item["name"])
        if item["asset"]:
            state = f"in Config: {item['asset']}"
        elif old:
            state = f"already on Roblox: {old[KINDS[item['kind']][2]]}"
            if price_of(old) != item["price"] or not old.get("isForSale"):
                state += f" WARNING price {price_of(old)}, for sale {old.get('isForSale')}"
            if making:
                write(item, old[KINDS[item["kind"]][2]])
        elif making:
            state = f"CREATED {create(item)}"
            time.sleep(0.5)  # al massimo 3 al secondo
        else:
            state = "to create"
        print(f"| {item['kind']} | {item['id']} | {item['name']} | {item['price']} | {item['icon']} | {item['text']} | {state} |", flush=True)
    hidden = [item["name"] for item in items if item["id"].startswith("gift_") or "odds" in item["text"]]
    print("To hide by hand, before the game goes public (Creator Hub > Monetization > Shop > Item catalog > Hide from Shop):\n- "
          + "\n- ".join(hidden))
    print(f"{len(items)} in Config" + ("" if making else ". Nothing created: --crea to create"))


if __name__ == "__main__":
    main()

---
tags: [economia]
---
# Negozio e prodotti Robux

Pass (per sempre) e prodotti (ripetibili), con regali. Oggi **non si vende niente**: tutti i numeri `asset` in Config sono 0.

## Regole
- Creare prodotti veri: serve il sì dell'utente. Per il lavoro del 29/12 il sì è scritto in RIPRESA.md.
- Ordine: prima il codice con `asset = 0`, chiudere i server vecchi, poi `prodotti.py --crea`.
- Niente conti alla rovescia finti, niente raffiche di finestre, VIP senza fortuna (utente).
- Fortuna a pagamento solo dove la legge lo permette, con le probabilità.
- Pass (`Config.passes`, Robux): VIP 299, x2 CASH 149, x2 FORCE 99, WELCOME 9, STARTER 79; lanci extra 149/249/349.
- Prodotti (`Config.products`): x2 soldi 39, x2 fortuna 59, soldi 49/129/399, fortuna per tutti 199, Season Premium 399.
- Potenziamenti: 15 minuti di gioco (`Config.boost.seconds`).

## Codice
- [Shop](../../src/server/Shop.luau) (`src/server/Shop.luau`)
- [ShopPanel](../../src/client/ShopPanel.luau) (`src/client/ShopPanel.luau`)
- [Offers](../../src/client/Offers.luau) (`src/client/Offers.luau`)
- [Config](../../src/shared/Config.luau) (`src/shared/Config.luau`)

## Documenti
[DESIGN.md](../../DESIGN.md), sezione "Negozio Robux" · [lavoro/RIPRESA.md](../RIPRESA.md) · [scripts/prodotti.py](../../../../scripts/prodotti.py)

Collegate: [[Premi]] · [[Economia e Rebirth]] · [[Salvataggi e pubblicazione]] · [[Idee bocciate]]

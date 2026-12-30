# Interfaccia 3D: "la giostra del tempo" (chiesta il 30/12/2026)

L'utente: "ricrea la UI e i menu completamente [...] devono essere 3D, curati in ogni minimo dettaglio, incredibilmente affascinanti effetto wow, animati, coerenti con lo stile del gioco". Vince su UI.md e UI2.md nell'aspetto; disposizione, nomi dei tasti, regole e testi restano quelli.

**Idea**: ogni pezzo dell'interfaccia è un giocattolo vero preso dalla giostra del gioco: smalto lucido e saturo, orli d'oro, spessore che si vede e si preme, contorno scuro come i pet, clessidre e quadranti come ornamenti. Mai ingranaggi (vietati dall'utente). Mai vetri grigi, sfumature viola generiche o riflessi bianchi che coprono le scritte.

## Stile, uguale per tutti (`art/ui3d/kit3.py`, non si modifica)
- Luce da sinistra in alto, materiale `mat(colore)`, oro `GOLD()`, contorno `outline(.045)` per ultimo, una volta sola.
- Pezzi di cornice: `flat_cam` (fronte). Assi: X destra, Y alto, Z verso chi guarda.
- Forme gonfie e tozze, 3-6 pezzi leggibili, spigoli tondi. Il `bevel` di `poly` sta sotto metà del raggio dato a `soft`/`rrect`, se no la faccia si accartoccia.
- Colori: rosso FF3B4E, arancio FF8A1F, oro FFB81E, giallo FFD23F, verde 35D32F, acqua 14C9B4, azzurro 2C8DF2, blu 3A55F0, viola 8A3FF0, rosa FF4FA8, crema FFF1D6, notte 2A1C66, inchiostro 1C0C38.
- Python: `/tmp/claude-0/s/345570782772/scratchpad/blender/venv/bin/python`, `UI_THREADS=1`.

## Fogli (PNG 1024x1024, trasparenti)
- `chrome.png` + `chrome.json`: `{nome: {x, y, w, h, slice: [sinistra, alto, destra, basso]}}` in pixel; `slice` manca se il pezzo non si allunga. 4 px vuoti fra i pezzi.
- Icone: **restano quelle di oggi** (`Icons.luau`, `art/ui-atlas.png`): l'utente, 30/12/2026: "le icone non cambiarle".
- I pezzi colorabili si disegnano BIANCHI (il gioco li tinge) e il loro oro sta in un'immagine a parte, stessa misura, sovrapponibile: `x_faccia` e `x_orlo`.

## Movimento (codice, `Ui.luau`)
- **Tasto**: sta sollevato; premuto scende davvero (immagine `tasto_giu`, contenuto più in basso), poi rimbalza. Al passaggio si alza e un riflesso corre sull'orlo.
- **Finestra**: arriva dal fondo ruotando appena, atterra con un rimbalzo, il fregio in cima si apre, le carte entrano una dopo l'altra, scintille d'oro dagli angoli. Chiusura rapida, 0,15 s.
- **Profondità**: con mouse o levetta (telefono: giroscopio solo se c'è) strati diversi si spostano di quantità diverse: fondo, cornice, contenuto, icone, fregio.
- **Vita**: le icone respirano sfasate, il fregio batte i secondi, la sabbia scende. Fermo con SETTINGS > calma. Niente lavoro per ciò che non si vede.

## Ruota della fortuna (chiesta il 30/12/2026)
L'utente: fuori dai menu; compare appena si entra, a ogni ingresso, anche se il giro gratis è già usato (per comprare giri); un giro gratis ogni 24 ore; altri 3 giri a 49 Robux; icona sempre in alto a destra con quanto manca; probabilità reali e in vista; il premio più raro dev'essere bello; 3D e curata.
- `src/client/Wheel.luau`, finestra `WheelPanel`, icona `WheelIcon`. Prodotto `spins_3`. Premio raro: il pet esclusivo `peacock` (la coda è una ruota); chi l'ha già vede e vince 40 lanci d'oro.
- Pesi: 32, 22, 16, 12, 8, 5, 3, 2 = 100. Il numero su ogni spicchio è il peso vero, prima di pagare.
- Dove la legge limita gli oggetti casuali a pagamento (`CanBuyThrows` falso) il tasto d'acquisto non esiste, e senza giro gratis la ruota non compare da sola.
- Si chiude con un tocco. Mai durante il tutorial, un lancio o un'altra finestra. Niente "ultima occasione", niente vicino-al-premio finto: si ferma dove ha deciso il server.

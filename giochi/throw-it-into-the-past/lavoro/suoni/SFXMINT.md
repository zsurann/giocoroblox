# Suoni CC0 da SFXMint per il gioco

Ricerca: `GET https://sfxmint.com/api/v1/search` (senza chiave), 29/12/2026. Licenza indicata dalla ricerca: CC0.
Scelte fatte solo sui dati (descrizione, durata, sonorità): **nessuno è stato ascoltato**.

**Presi i tre in grassetto**: scaricati dall'utente dal sito (CC0), WAV in `sfxmint/`, SHA-256 verificati. Il download senza account da qui aveva risposto `429 download_limit`. Gli altri suoni della tabella non sono stati presi.

Indirizzo di ogni suono: `https://sfxmint.com/dl/<nome>.wav` (pagina: `https://sfxmint.com/sounds/<nome>`). Durata = file / parte udibile, in ms.

| Momento (dove) | Scelta | Perché | Riserva |
|---|---|---|---|
| Lazo che gira (`Aim`, `swing` piano) | `spin-03` 596/525 | giro breve, si può ripetere col ritmo | `throw-whoosh-03` 1075/985, oggetto che ruota |
| **Lancio della rete** (`Aim`, `swing`+`boom`) | `throw-whoosh-02` 938/785 | sibilo grave di oggetto pesante | `throw-whoosh-05` 611/475, elastico, attacco rapido |
| Rete nel Portale (`Trip` `tunnel`, `Present`) | `magic-scifi-portal-58` 3000/1690 | portale che si apre con sibilo | `summon-spell-06` 2376/1930 |
| **Presa** (`Trip`, `slam`+`swing`) | `rope-tension-08` 803/585 | corda che si tende di scatto | `sack-drop-04` 803/565, tonfo di sacco |
| Strattoni (`Reveals`, `heart`+`swing`) | `cartoon-stretch-64` 2000/1185 (da tagliare) | tensione che cigola, tiro alla fune | `rope-tension-01` 2500/1740, molto piano |
| **Rete che scoppia** (`Births` `pop`, `shatter`) | `impact-explosion-49` 1045/555 | piccolo scoppio con detriti, non di vetro | `balloon-pop-03` 405/280, secco |
| Creatura che nasce (`Births`) | `egg-crack-12` 1239/1120 | uovo che si apre | `magic-sparkle-11` 1719/1405 |
| Clic di un tasto (`click`) | `ui-click-97` 70/50 | secco e discreto | `ready-click-05` 100/100 |
| Premio ritirato (`coin`, `jackpot`) | `feedback-success-80` 520/520 | quattro campanelle, breve | `gem-collect-03` 763/625 |
| Acquisto (`buy`) | `office-cash-register-17` 2000/1390 | cassa che suona | `office-cash-register-19` 2000/1460 |

## Presi: SHA-256 del WAV (licenza CC0 1.0)

- `throw-whoosh-02.wav` `72b38793127ec8fd0d232774309cf24c3814fa4bec3c11fa8f6e5b4b9ea8af6d`
- `rope-tension-08.wav` `f576044c1132d4a12fa42e713b5762593151c6ab0b7e81290ac9d53ff25b59fb`
- `impact-explosion-49.wav` `5129cae71e923381182374c7644899ca3df1d2abb736622cbfd08eb9895119c5`

## Banca

`python3 lavoro/suoni/sfxmint.py` (numpy, ffmpeg) rifà `sfxmint/banca.ogg`: silenzio tagliato, coda dissolta, mono, picco -3 dB, sonorità pari all'effetto sostituito.
Caricare l'ogg su Roblox e scrivere il numero in `Sound.mint.id` (`src/client/Sound.luau`); con 0 suonano gli effetti di prima.
Usati: `throw` al lancio (`Aim`), `catch` alla presa (`Trip`), `burst` allo scoppio della rete (`Births`). `catch` ha due strappi a 0,45 s: da ascoltare.

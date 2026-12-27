# Viandanti a Sud del Tigri

Versione digitale in italiano di *Wayfarers of the South Tigris* (Shem Phillips e S J Macdonald, Garphill Games), fatta in Godot 4.7.

**Si gioca qui:** https://tannoiser2.github.io/Viandanti/

## Cosa c'è

- Il gioco base completo, da 1 a 4 giocatori, con tutte le carte del modulo (più le 8 promozionali, che si possono togliere).
- I nomi dei 36 Abitanti tradotti sulla grafica originale; tutto il resto delle carte è a icone, come nell'originale.
- Contro l'IA (tre livelli, da 1 a 3 avversari: con uno solo è il solitario), sulla TV con i telefoni e il codice QR, oppure online con un codice di 4 lettere.
- Tutorial con i primi cinque turni guidati, regolamento completo illustrato in 23 pagine, pulsante Consiglio.
- Tabellone ingrandibile (tocca il tabellone), carte ingrandibili (tocca una carta), punti in ogni momento.
- La partita contro l'IA si salva da sola nel browser.

## Scelte di questa versione

- Nel modulo di partenza mancano le quattro plance dell'Automa del solitario: il solitario si gioca contro l'IA del gioco. Se arrivano le immagini delle plance, si può aggiungere l'Automa ufficiale con le carte Piano (già presenti).
- L'espansione *Tides of Trade* non c'è: non era nel materiale di partenza.
- Il tabellone usa sempre lo stesso lato delle tre sezioni (quello del modulo).
- La Gilda gialla si usa sul dado che si piazza; le carte Cielo si mettono da sole sopra le carte Terra e Acqua.
- I nomi degli Abitanti sono tradotti dall'inglese e possono essere diversi da quelli dell'edizione italiana (Fever Games).

## Com'è fatto

| Cartella | Contenuto |
| --- | --- |
| `scripts/motore.gd` | tutte le regole e il punteggio |
| `scripts/ia.gd` | giocatori artificiali e consigli |
| `scripts/vista.gd` | quello che vedono tavolo, ospiti e telefoni |
| `scripts/tavolo.gd`, `panorama.gd`, `main.gd`, `ui.gd` | interfaccia |
| `scripts/guida.gd`, `regole.gd` | tutorial e regolamento |
| `web/` | pagina del gioco, telefono, collegamento a Firebase (`viandanti/`) |
| `assets/dati/carte.json` | dati delle carte (effetti in codice: `S` Argento, `P` Provviste, `J` Diario, `I:y` Influenza gialla...) |
| `assets/dati/tabellone.json` | percorso del Diario, file di carte, Migliorie, plance |
| `tests/` | partite a caso (`regole.gd`), sfide fra IA (`duello.gd`), fotografie (`foto.gd`) |

Costruire: `tools/costruisci_web.sh godot` (risultato in `build/web`). Con `?rete=locale` nell'indirizzo la stanza vive fra le schede dello stesso browser, senza Firebase: serve per le prove.
Prove: `godot --headless --path . -s tests/regole.gd`, `godot --headless --path . -s tests/duello.gd`. Caratteri: `python3 tools/controlla_glifi.py`.

La pubblicazione parte da Actions, "Pubblica", oppure con un commit che contiene `[pubblica]`.

## Crediti

Wayfarers of the South Tigris è di Shem Phillips e S J Macdonald, illustrazioni di Mihajlo Dimitrievski, edito da Garphill Games (in Italia da Fever Games come *Viandanti a Sud del Tigri*). Progetto amatoriale, non ufficiale.
Font: Aref Ruqaa, Reem Kufi, Amiri e Oswald (licenza OFL).

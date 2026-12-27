class_name Guida
extends RefCounted
## Il tutorial: una partita vera contro un avversario, con i primi turni preparati e una spiegazione a ogni passo.
## Ogni passo: tit, t, zona (da evidenziare sul tavolo); i passi con "k" aspettano quella decisione e la mossa indicata da "cerca".

const AVVERSARIO := "Al-Khwarizmi"

const PASSI := [
	{"tit": "Benvenuto a Baghdad", "zona": "", "t": "Sono il tuo maestro di viaggio. Siamo nell'820, alla corte del Califfo: tu e [b]Al-Khwarizmi[/b] partite da Baghdad per disegnare la mappa della terra, dell'acqua e del cielo.\n\nVince chi alla fine ha [b]più punti[/b]. Si gioca un turno a testa finché qualcuno arriva in fondo al [b]Diario[/b]."},
	{"tit": "Il Diario", "zona": "diario", "t": "Questo grande percorso di fogli è il [b]Diario[/b]. Il tuo segnalino parte da sinistra. Fra un foglio e l'altro ci sono macchie d'inchiostro: per passarci sopra devi avere quello che c'è scritto, per esempio [b]2 Città[/b].\n\nChi arriva nell'ultima colonna, a destra, fa finire la partita."},
	{"tit": "Le file di carte", "zona": "file_giu", "t": "Attorno al tabellone ci sono cinque file di carte scoperte: [b]Abitanti[/b] e [b]Cielo[/b] in alto, [b]Terra[/b] e [b]Acqua[/b] in basso, [b]Ispirazione[/b] a destra.\n\nAccanto a ogni carta, sul bordo del tabellone, è stampata l'azione che fai se ci metti un [b]lavoratore[/b]. Passa sopra una carta per vederla grande."},
	{"tit": "La tua plancia", "zona": "plancia", "t": "Questa è la tua Baghdad. In basso ci sono [b]sei spazi per i dadi[/b]: la Città a sinistra, quattro al centro, il Porto a destra.\n\nIn alto a sinistra c'è la [b]carovana[/b]: una colonna per ogni faccia del dado. Dice che cosa ha ogni dado: l'1 ha un {cammello} cammello, il 6 un {telescopio} telescopio."},
	{"tit": "Il turno", "zona": "panorama", "t": "Nel tuo turno fai [b]una sola cosa[/b]: piazzi un dado, mandi un lavoratore, oppure riposi.\n\nHai tre dadi: [b]1, 4 e 6[/b]. Gli spazi dove puoi metterli sono illuminati."},
	{"tit": "Turno 1: un dado sulla Città", "zona": "plancia", "k": "turno", "cerca": {"m": "dado", "sp": "C", "v": 1}, "t": "La Città della plancia vuole un {cammello} cammello: il tuo [b]1[/b] ce l'ha.\n\nSi spendono 2 Provviste {provviste} per prendere una [b]carta Terra[/b] e 1 Argento {argento}.\n\nTocca lo spazio della Città, in basso a sinistra sulla plancia."},
	{"tit": "Prima l'Argento", "zona": "", "k": "pool", "cerca": {"i": "C:l"}, "t": "Hai pagato le Provviste e l'Argento è già tuo. Adesso prendi la carta Terra: tocca [b]prendi una carta Terra[/b]."},
	{"tit": "Una nuova Città", "zona": "terra", "k": "carta", "cerca": {"img": "terra_06"}, "t": "Prendi la [b]Città[/b] (la seconda della fila): ha un nuovo spazio per i dadi, e appena entra ti dà subito [b]1 Influenza gialla[/b] {inf_y}, il suo effetto immediato.\n\nLe carte Terra vanno alla sinistra della plancia."},
	{"tit": "Tocca ad Al-Khwarizmi", "zona": "giocatori", "t": "Guarda il tuo avversario. A sinistra vedi le risorse di tutti: Argento, Provviste, Influenza, lavoratori e dadi in mano.\n\nPremi Avanti e osserva la sua mossa."},
	{"tit": "Turno 2: un lavoratore", "zona": "terra", "k": "turno", "cerca": {"m": "lav", "fila": "terra", "s": 2, "c": "y"}, "t": "Ora prova un [b]lavoratore[/b]. Sulla fila Terra vanno quelli verdi e gialli. Il terzo spazio dà [b]2 Argento e 1 Influenza gialla[/b].\n\nTocca la terza carta della fila Terra: ci va il tuo lavoratore giallo."},
	{"tit": "I lavoratori sono di tutti", "zona": "terra", "t": "Il lavoratore resta sulla carta. Chiunque, anche Al-Khwarizmi, potrà [b]riprenderlo[/b] con un effetto {recupera}, o prenderlo insieme alla carta.\n\nPremi Avanti."},
	{"tit": "Turno 3: il Bazar", "zona": "plancia", "k": "turno", "cerca": {"m": "dado", "sp": "M2", "v": 4}, "t": "Il terzo spazio al centro, il [b]Bazar[/b], accetta qualsiasi dado: un Abitante, oppure 2 Provviste.\n\nMetti lì il dado [b]4[/b]."},
	{"tit": "Un Abitante", "zona": "abitanti", "k": "gruppo", "cerca": {"i": "C:t"}, "t": "Scegli [b]prendi un Abitante[/b]. Gli Abitanti si infilano sotto le tue carte e le rendono più forti."},
	{"tit": "Un Abitante", "zona": "abitanti", "k": "pool", "cerca": {"i": "C:t"}, "t": "Tocca [b]prendi un Abitante[/b]."},
	{"tit": "La Contadina", "zona": "abitanti", "k": "carta", "cerca": {"img": "abitanti_15"}, "t": "La [b]Contadina[/b] costa 2 Argento. Va sotto una carta con il tag Città e ogni volta che usi quella Città con un dado ti dà [b]1 Argento[/b] in più."},
	{"tit": "Dove la metti?", "zona": "panorama", "k": "infila", "cerca": {"p": "t0"}, "t": "Mettila sotto la tua nuova Città, a sinistra della plancia."},
	{"tit": "Turno 4: il Cielo", "zona": "plancia", "k": "turno", "cerca": {"m": "dado", "sp": "M0", "v": 6}, "t": "Il [b]6[/b] ha il telescopio: mettilo sull'[b]Osservatorio[/b] per prendere una carta Cielo."},
	{"tit": "Una carta Cielo", "zona": "cielo", "k": "gruppo", "cerca": {"i": "C:s"}, "t": "Scegli [b]prendi una carta Cielo[/b]."},
	{"tit": "Una carta Cielo", "zona": "cielo", "k": "pool", "cerca": {"i": "C:s"}, "t": "Tocca [b]prendi una carta Cielo[/b]."},
	{"tit": "Le Stelle", "zona": "cielo", "k": "carta", "cerca": {"img": "cielo_16"}, "t": "Le carte Cielo costano secondo la posizione: [b]3, 4, 4, 5[/b] Argento da sinistra.\n\nPrendi la prima, le [b]Stelle[/b]: alla fine ti danno 1 punto per ogni Città che hai. Vanno sopra una tua carta Terra o Acqua."},
	{"tit": "Turno 5: riposare", "zona": "panorama", "k": "turno", "cerca": {"m": "riposo"}, "t": "Hai usato tutti i dadi. Adesso [b]riposa[/b]: riprendi i dadi e li tiri.\n\nSe riposi con [b]nessun dado o uno solo[/b] in mano, si attivano i poteri di Riposo: quello della plancia ti fa avanzare nel Diario e ti dà 1 Argento."},
	{"tit": "Il potere di Riposo", "zona": "", "k": "pool", "cerca": {}, "t": "Scegli il potere di Riposo della plancia."},
	{"tit": "Avanti nel Diario", "zona": "", "k": "pool", "cerca": {"i": "J"}, "t": "Tocca [b]avanza nel Diario[/b]."},
	{"tit": "Il primo passo", "zona": "diario", "k": "diario", "cerca": {}, "t": "Le prime due macchie non chiedono niente. Scegli uno dei due spazi illuminati: chi arriva per primo accanto a un [b]lavoratore verde[/b] lo prende.\n\nOgni spazio ha anche una tessera con un premio."},
	{"tit": "Adesso tocca a te", "zona": "", "t": "Hai visto tutto quello che serve. Da qui in poi [b]decidi tu[/b].\n\nConsigli: costruisci Città e Porti per avere più spazi per i dadi, guarda le macchie del Diario per sapere che cosa ti serve, e riposa con un dado solo in mano.\n\nIl pulsante [b]Consiglio[/b] ti suggerisce la mossa, e Regole spiega tutto in dettaglio."},
]
# preparazione fissa: le prime quattro carte di ogni mazzo sono quelle scoperte
const MAZZI := {
	"abitante": ["abitanti_15", "abitanti_29", "abitanti_09", "abitanti_00", "abitanti_25", "abitanti_19"],
	"terra": ["terra_29", "terra_06", "terra_16", "terra_23", "terra_10", "terra_33"],
	"acqua": ["acqua_00", "acqua_17", "acqua_04", "acqua_21", "acqua_26", "acqua_09"],
	"cielo": ["cielo_16", "cielo_10", "cielo_29", "cielo_36", "cielo_26", "cielo_05"],
	"ispirazione": ["ispirazione_17", "ispirazione_09", "ispirazione_00", "ispirazione_11"],
}
# mosse dell'avversario nei primi turni: [cosa cercare nel turno, cosa cercare dopo]
const COPIONE := {
	2: [{"m": "dado", "sp": "M3"}, {"i": "S"}],
	4: [{"m": "lav", "fila": "acqua", "s": 1, "c": "b"}],
	6: [{"m": "dado", "sp": "M2"}, {"i": "P"}],
	8: [{"m": "riposo"}],
}

var q := 0

static func preparazione() -> Dictionary:
	var d := MAZZI.duplicate(true)
	d.dadi = [[1, 4, 6], [3, 5, 2]]
	d.plance = [0, 2]
	d.diario = [5, 6, 0, 4, 9, 1, 3, 7, 8, 2]
	return d

func passo() -> Dictionary:
	return PASSI[q] if q < PASSI.size() else {}

func avanti() -> void:
	q += 1

## L'IA aspetta mentre si legge un passo informativo
func puo_procedere() -> bool:
	var p := passo()
	return p.is_empty() or p.has("k")

static func _combacia(o: Dictionary, c: Dictionary) -> bool:
	for k in c:
		if k == "i":
			if not o.get("i", []).has(c.i):
				return false
		elif o.get(k) != c[k]:
			return false
	return true

## L'opzione obbligata nel passo corrente (-1: libera)
func obbligata(p: Dictionary) -> int:
	var s := passo()
	if s.is_empty() or s.get("k", "") != p.k:
		return -1
	for k in p.opz.size():
		if _combacia(p.opz[k], s.cerca):
			return k
	return -1

func fatto(p: Dictionary, n: int, m: Motore) -> void:
	var s := passo()
	if s.is_empty() or s.get("k", "") != p.k:
		return
	if _combacia(p.opz[n], s.cerca):
		q += 1
		# i passi che non servono più (per esempio una scelta che il gioco ha fatto da solo) si saltano
		while q < PASSI.size() and PASSI[q].has("k") and m.S.g[0].pend != null and m.S.g[0].pend.k != PASSI[q].k and m.S.att == 0:
			q += 1

## La mossa dell'avversario nei primi turni
func copione(m: Motore) -> int:
	var i: int = m.S.att
	var p: Dictionary = m.S.g[i].pend
	if not COPIONE.has(m.S.turno):
		return -1
	var c: Array = COPIONE[m.S.turno]
	var cerca: Dictionary = c[0] if p.k == "turno" else (c[1] if c.size() > 1 else {})
	if cerca.is_empty():
		return -1
	for k in p.opz.size():
		if _combacia(p.opz[k], cerca):
			return k
	return -1

## Il testo del pannello quando si gioca liberamente
func libero(p: Dictionary) -> Dictionary:
	var t: String = {
		"turno": "Piazza un dado, manda un lavoratore o riposa. Prima di scegliere guarda le macchie del Diario davanti a te: ti dicono che cosa ti serve.",
		"pool": "Puoi fare queste cose nell'ordine che preferisci. Tutto è facoltativo: «Basta così» rinuncia al resto.",
		"carta": "Passa sopra le carte per leggerle. Le Città e i Porti danno spazi per i dadi, i Panorami premi continui.",
		"tessera": "Le Migliorie danno risorse ai dadi della loro colonna, sconti e punti.",
		"posto_tessera": "Scegli la casella della carovana: la colonna è la faccia del dado che ne approfitta. Se copri un'icona stampata ne prendi il premio.",
		"diario": "Scegli dove andare: guarda che cosa chiedono le macchie successive.",
	}.get(p.k, "Scegli l'opzione che ti serve di più.")
	return {"tit": "Gioca tu", "t": t, "zona": ""}

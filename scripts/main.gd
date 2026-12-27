extends Control
## Menu, partita, giocatori artificiali, rete, tutorial e finestre.

const NOMI_IA := ["Zubaida", "Al-Khwarizmi", "Shahrazad", "Ibn Battuta", "Harun", "Fatima", "Al-Biruni", "Yasmina", "Sindbad", "Rabia"]
const BATTUTE := ["Ho visto stelle che nessuno ha ancora segnato.", "La carovana non aspetta.", "Il Califfo sarà contento di me.", "Questa la scrivo subito nel Diario.",
	"Dove va il fiume, vado anch'io.", "Un buon cammello vale più di cento monete.", "Il Tigri racconta storie a chi sa ascoltare."]

var rete: Rete
var tav: Tavolo
var sfondo: TextureRect
var barra: Control
var destra: Control           # pannello delle decisioni
var strato: Control           # menu e finestre
var modo := ""                # ia, tv, online, ospite, tutorial
var m: Motore
var io := -1                  # il mio posto (-1: TV)
var v := {}
var attesi := 0
var nomi_attesi := []
var scelte := {"posti": [{"t": "ia", "liv": 2, "nome": ""}, {"t": "no", "liv": 2, "nome": ""}, {"t": "no", "liv": 2, "nome": ""}], "dove": "qui", "liv": 2, "nome": "Viandante", "promo": true, "aiuti": true, "svelta": false}
var posti := []               # lobby: {uid, nome, ia, liv}
var url_stanza := ""
var errore := ""
var schermata := "menu"
var finestra := ""
var guida: Guida
var codice_partita := ""
var consiglio := -1
var scelta_spazio := ""       # spazio toccato con più dadi possibili
var obbligo := -1             # tutorial: l'unica mossa permessa
var _pausa := 0.0
var _pubblica := 0.0
var _salva := 0.0
var _visto_n := -1
var _pag := 0
var _fine_vista := false

func _ready() -> void:
	randomize()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = UI.tema()
	Motore.carica()
	sfondo = TextureRect.new()
	sfondo.texture = UI.img("sfondo.webp")
	sfondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sfondo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	sfondo.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(sfondo)
	tav = Tavolo.new()
	tav.visible = false
	tav.tocco.connect(_tocco)
	add_child(tav)
	destra = Control.new()
	destra.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(destra)
	barra = Control.new()
	barra.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(barra)
	strato = Control.new()
	strato.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	strato.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(strato)
	rete = Rete.new()
	add_child(rete)
	rete.evento.connect(_evento)
	var j := rete.carica("viandanti_scelte")
	if j != "":
		var d = JSON.parse_string(j)
		if d is Dictionary:
			scelte.merge(d, true)
	get_viewport().size_changed.connect(_ridisegna)
	var par := rete.parametri()
	if par.has("s"):
		_entra(str(par.s))
		return
	_menu()

func _dim() -> Vector2:
	return get_viewport_rect().size

func _ridisegna() -> void:
	if schermata == "partita":
		_mostra()
	elif schermata == "menu":
		_menu()
	elif schermata == "prepara":
		_prepara(modo)
	elif schermata == "stanza":
		_stanza()
	if finestra != "":
		_apri(finestra)

func _salva_scelte() -> void:
	rete.salva("viandanti_scelte", JSON.stringify(scelte))

# ================================================================ menu
func _pagina() -> Control:
	UI.svuota(strato)
	UI.svuota(destra)
	UI.svuota(barra)
	tav.visible = false
	sfondo.modulate = Color.WHITE
	var c := Control.new()
	c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	strato.add_child(c)
	return c

func _menu() -> void:
	schermata = "menu"
	finestra = ""
	var c := _pagina()
	var W := _dim().x
	var H := _dim().y
	var t := UI.titolo("Viandanti", 150, UI.ORO2)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.metti(c, t, Rect2(0, H * .04, W, 190))
	var s := UI.testo("a Sud del Tigri", 46, UI.CARTA, UI.font_testo)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.metti(c, s, Rect2(0, H * .04 + 175, W, 60))
	var sub := UI.testo("Baghdad, 820 d.C.: esploratori, cartografi e astronomi alla corte del Califfo", 24, Color(UI.CARTA, .8), UI.font_lettura)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.metti(c, sub, Rect2(0, H * .04 + 235, W, 40))
	var voci := [["Nuova partita", _prepara, UI.TERRACOTTA],
		["Entra in una partita", _chiedi_codice, UI.TURCHESE],
		["Tutorial guidato", _avvia_tutorial, UI.VERDE.darkened(.15)],
		["Regolamento", func(): _apri("regole"), UI.GRIGIO.darkened(.2)]]
	var salvata := rete.carica("viandanti_partita")
	if salvata != "":
		voci.insert(0, ["Riprendi la partita", func(): _riprendi(salvata), UI.ORO.darkened(.3)])
	var bw := 480.0
	var bh := minf(70.0, (H * .52) / voci.size() - 12)
	var y0 := H * .04 + 300
	for k in voci.size():
		var b := UI.bottone(voci[k][0], voci[k][1], bw, int(bh * .42), voci[k][2])
		UI.metti(c, b, Rect2((W - bw) / 2, y0 + k * (bh + 12), bw, bh))
	var cred := UI.testo("Wayfarers of the South Tigris di Shem Phillips e S J Macdonald, illustrazioni di Mihajlo Dimitrievski (Garphill Games). Versione amatoriale non ufficiale.", 17, Color(UI.CARTA, .7), UI.font_lettura)
	cred.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.metti(c, cred, Rect2(0, H - 40, W, 30))

const TIPI_POSTO := [["gioc", "Giocatore"], ["ia", "IA"], ["bot", "Automa"], ["no", "Nessuno"]]

func _posti_scelti() -> Array:
	var ps: Array = scelte.get("posti", [])
	ps = ps.filter(func(x): return x is Dictionary and x.has("t"))
	while ps.size() < 3:
		ps.append({"t": "no", "liv": 2, "nome": ""})
	if ps.size() > 3:
		ps = ps.slice(0, 3)
	scelte.posti = ps
	return ps

func _campo_nome(testo: String, segnaposto: String, cambia: Callable) -> LineEdit:
	var e := LineEdit.new()
	e.text = testo
	e.max_length = 16
	e.placeholder_text = segnaposto
	e.add_theme_font_size_override("font_size", 24)
	e.add_theme_font_override("font", UI.font_grasso)
	e.add_theme_color_override("font_color", UI.INCHIOSTRO)
	e.add_theme_color_override("font_placeholder_color", Color(UI.INCHIOSTRO, .45))
	e.add_theme_color_override("caret_color", UI.TERRACOTTA)
	for st in ["normal", "focus", "read_only"]:
		e.add_theme_stylebox_override(st, UI.riquadro(Color(1, 1, 1, .75), UI.ORO if st != "focus" else UI.TERRACOTTA, 2, 8, 10))
	e.text_changed.connect(cambia)
	return e

func _prepara(_q := "") -> void:
	schermata = "prepara"
	var c := _pagina()
	var W := _dim().x
	var H := _dim().y
	var pw := minf(1300.0, W - 40)
	var ph := minf(880.0, H - 40)
	var f := Panel.new()
	f.add_theme_stylebox_override("panel", UI.foglio(18, 0))
	UI.metti(c, f, Rect2((W - pw) / 2, (H - ph) / 2, pw, ph))
	var t := UI.titolo("Nuova partita", 54, UI.TERRACOTTA)
	t.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	UI.metti(f, t, Rect2(44, 12, pw - 88, 76))
	var ps := _posti_scelti()
	var umani := ps.filter(func(x): return x.t == "gioc").size()
	var lx := 44.0
	var lw := pw - 88
	var y := 98.0
	var rh := 84.0
	var xb := lx + 196          # pulsanti del tipo
	var bw := minf(150.0, (lw - 196 - 420) / 4.0 - 8)
	var xd := xb + 4 * (bw + 8) + 14   # dettagli
	var wd := lx + lw - xd - 12
	# il tuo posto
	_riga_posto(f, Rect2(lx, y, lw, rh - 12), 0, "Tu")
	UI.metti(f, UI.testo("Il tuo nome", 22, UI.INCHIOSTRO, UI.font_grasso), Rect2(xb, y + 14, 4 * (bw + 8), 44))
	UI.metti(f, _campo_nome(scelte.nome, "Il tuo nome", func(x): scelte.nome = x), Rect2(xd, y + 12, minf(wd, 380), 48))
	y += rh
	for k in 3:
		var pk: Dictionary = ps[k]
		var kk := k
		_riga_posto(f, Rect2(lx, y, lw, rh - 12), k + 1, "Posto %d" % (k + 2), pk.t == "no")
		for q in 4:
			var tipo: String = TIPI_POSTO[q][0]
			var b := UI.bottone_carta(TIPI_POSTO[q][1], func():
				scelte.posti[kk].t = tipo
				# l'Automa gioca solo da solo
				for j in 3:
					if j != kk and (tipo == "bot" or scelte.posti[j].t == "bot"):
						scelte.posti[j].t = "no"
				_prepara(), bw, 20, pk.t == tipo)
			UI.metti(f, b, Rect2(xb + q * (bw + 8), y + 12, bw, 48))
		match pk.t:
			"gioc":
				UI.metti(f, _campo_nome(pk.get("nome", ""), "Nome del giocatore", func(x): scelte.posti[kk].nome = x), Rect2(xd, y + 12, minf(wd, 380), 48))
			"ia":
				var nomi_liv := ["Facile", "Esperto", "Maestro"]
				var lb := minf(130.0, (wd - 16) / 3.0)
				for q in 3:
					var l := q + 1
					var bb := UI.bottone_carta(nomi_liv[q], func():
						scelte.posti[kk].liv = l
						_prepara(), lb, 19, int(pk.get("liv", 2)) == l)
					UI.metti(f, bb, Rect2(xd + q * (lb + 8), y + 12, lb, 48))
			"bot":
				UI.metti(f, UI.paragrafo("Il solitario ufficiale: IA Spaziale e carte Piano", wd, 19, UI.INCHIOSTRO, UI.font_lettura), Rect2(xd, y + 6, wd, 60))
		y += rh
	# dove giocano gli altri
	var avv := ps.filter(func(x): return x.t != "no").size()
	if umani > 0:
		y += 4
		UI.metti(f, UI.testo("Dove giocano gli altri", 24, UI.INCHIOSTRO, UI.font_grasso), Rect2(lx, y + 10, 300, 44))
		var dove := [["qui", "Qui, a turno"], ["tv", "Sulla TV con i telefoni"], ["online", "Online, ognuno da casa"]]
		var db := minf(280.0, (lw - 300) / 3.0 - 10)
		for q in 3:
			var dd: String = dove[q][0]
			var b := UI.bottone_carta(dove[q][1], func():
				scelte.dove = dd
				_prepara(), db, 20, scelte.dove == dd)
			UI.metti(f, b, Rect2(lx + 300 + q * (db + 10), y + 6, db, 52))
		y += 64
		var spd: String = {"qui": "Tutti su questo schermo: a ogni turno tocca a chi è indicato in alto.",
			"tv": "Questo schermo fa da tavolo: tutti, anche tu, scelgono le mosse dal telefono inquadrando il codice QR.",
			"online": "Tu giochi da qui; gli amici aprono il gioco sul loro computer o tablet, scelgono «Entra in una partita» e scrivono il codice."}[scelte.dove]
		UI.metti(f, UI.paragrafo(spd, lw - 300, 20, UI.INCHIOSTRO, UI.font_lettura), Rect2(lx + 300, y, lw - 300, 60))
		y += 60
	elif avv == 0:
		UI.metti(f, UI.paragrafo("Scegli almeno un avversario: un giocatore, l'IA o, per il solitario ufficiale, l'Automa.", lw, 22, UI.TERRACOTTA, UI.font_lettura), Rect2(lx, y + 4, lw, 50))
		y += 56
	var pr := CheckBox.new()
	pr.text = "Carte promozionali (8 carte in più nei mazzi)"
	pr.button_pressed = scelte.promo
	pr.add_theme_font_size_override("font_size", 22)
	for cc in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		pr.add_theme_color_override(cc, UI.INCHIOSTRO)
	pr.toggled.connect(func(x): scelte.promo = x)
	UI.metti(f, pr, Rect2(lx, maxf(y + 4, ph - 160), lw, 46))
	var bt := UI.bottone("Apri la stanza" if umani > 0 and scelte.dove != "qui" else "Comincia", _comincia, 320, 30)
	bt.disabled = avv == 0
	UI.metti(f, bt, Rect2(pw - 364, ph - 94, 320, 70))
	UI.metti(f, UI.bottone_carta("Indietro", _menu, 200, 24), Rect2(44, ph - 94, 200, 70))

## Etichetta colorata di un posto al tavolo
func _riga_posto(f: Control, r: Rect2, k: int, tipo: String, spento := false) -> void:
	var col: Color = UI.COLORI[k] if not spento else UI.GRIGIO
	var riga := Panel.new()
	riga.add_theme_stylebox_override("panel", UI.riquadro(Color(col, .18 if not spento else .1), Color(col, 1 if not spento else .5), 2, 10, 6))
	UI.metti(f, riga, r)
	var et := Panel.new()
	et.add_theme_stylebox_override("panel", UI.riquadro(Color(col, 1 if not spento else .55), Color(0, 0, 0, 0), 0, 8, 4))
	UI.metti(riga, et, Rect2(8, 8, 170, r.size.y - 16))
	var l := UI.testo(tipo, 24, Color.WHITE if col.get_luminance() < .6 else UI.INCHIOSTRO, UI.font_grasso)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.metti(et, l, Rect2(0, 0, 170, r.size.y - 16))

func _comincia() -> void:
	_salva_scelte()
	var ps: Array = _posti_scelti().filter(func(x): return x.t != "no")
	var me: String = scelte.nome if scelte.nome.strip_edges() != "" else "Viandante"
	var nomi := NOMI_IA.duplicate()
	nomi.shuffle()
	var umani := ps.filter(func(x): return x.t == "gioc")
	nomi_attesi = []
	for k in umani.size():
		var nn: String = str(umani[k].get("nome", "")).strip_edges()
		nomi_attesi.append(nn if nn != "" else "Viandante %d" % (k + 2))
	if umani.is_empty() or scelte.dove == "qui":
		modo = "ia"
		var gg := [{"nome": me, "uid": "io", "ia": false}]
		if ps.any(func(x): return x.t == "bot"):
			# solitario ufficiale: l'Automa (IA Spaziale) gioca sempre per secondo
			gg.append({"nome": "Automa", "uid": "", "ia": true, "auto": true, "liv": 2})
			_avvia(gg)
			return
		var n := 0
		var u := 0
		for p_ in ps:
			if p_.t == "gioc":
				gg.append({"nome": nomi_attesi[u], "uid": "loc%d" % (u + 1), "ia": false})
				u += 1
			else:
				gg.append({"nome": nomi[n], "uid": "", "ia": true, "liv": int(p_.get("liv", 2))})
				n += 1
		gg.shuffle()
		_avvia(gg)
		return
	modo = scelte.dove
	posti = []
	if modo == "online":
		posti.append({"uid": "io", "nome": me, "ia": false})
	else:
		nomi_attesi.insert(0, me)
	var n := 0
	for p_ in ps:
		if p_.t == "ia":
			posti.append({"uid": "", "nome": nomi[n], "ia": true, "liv": int(p_.get("liv", 2))})
			n += 1
	attesi = umani.size() + (1 if modo == "tv" else 0)
	rete.avvia()
	_stanza()

# ================================================================ stanza (TV e online)
func _stanza() -> void:
	schermata = "stanza"
	var c := _pagina()
	var W := _dim().x
	var H := _dim().y
	var pw := minf(1500.0, W - 60)
	var ph := minf(900.0, H - 60)
	var f := Panel.new()
	f.add_theme_stylebox_override("panel", UI.foglio(18, 0))
	UI.metti(c, f, Rect2((W - pw) / 2, (H - ph) / 2, pw, ph))
	var t := UI.titolo("La carovana si raduna", 54, UI.TERRACOTTA)
	t.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	UI.metti(f, t, Rect2(50, 20, pw - 100, 80))
	if rete.codice == "":
		var msg := "Apro la stanza..." if errore == "" else "Errore: " + errore
		UI.metti(f, UI.paragrafo(msg, pw - 100, 28), Rect2(50, 140, pw - 100, 100))
		if not rete.web:
			UI.metti(f, UI.paragrafo("Fuori dal browser non c'è la rete: la stanza funziona solo nella versione web del gioco.", pw - 100, 24), Rect2(50, 220, pw - 100, 100))
		UI.metti(f, UI.bottone_carta("Indietro", _menu, 200, 24), Rect2(50, ph - 100, 200, 70))
		return
	var qs := minf(420.0, ph - 260)
	var qr := QR.new()
	if modo == "tv":
		qr.dati = rete.qr(rete.url)
		UI.metti(f, qr, Rect2(50, 120, qs, qs))
		UI.metti(f, UI.paragrafo("Inquadra il codice con il telefono, oppure apri la pagina e scrivi il codice:", qs, 20, UI.INCHIOSTRO, UI.font_lettura), Rect2(50, 130 + qs, qs, 70))
	var cod := UI.testo(rete.codice, 96, UI.TERRACOTTA, UI.font_grasso)
	UI.metti(f, cod, Rect2(50 if modo != "tv" else 50, (130 + qs + 60) if modo == "tv" else 130, qs, 110))
	if modo == "online":
		UI.metti(f, UI.paragrafo("Gli amici scelgono «Entra in una partita» e scrivono questo codice.", qs, 22, UI.INCHIOSTRO, UI.font_lettura), Rect2(50, 250, qs, 100))
	var x := 50 + qs + 60
	var lw := pw - x - 50
	UI.metti(f, UI.testo("Giocatori (%d su 4)" % posti.size(), 30, UI.INCHIOSTRO, UI.font_grasso), Rect2(x, 120, lw, 50))
	for k in posti.size():
		var p: Dictionary = posti[k]
		var riga := Panel.new()
		riga.add_theme_stylebox_override("panel", UI.riquadro(Color(UI.COLORI[k], .25), UI.COLORI[k], 2, 10, 6))
		UI.metti(f, riga, Rect2(x, 180 + k * 74, lw, 64))
		UI.metti(riga, UI.testo(p.nome + ("  (IA)" if p.ia else ("  (telefono)" if modo == "tv" else "")), 26), Rect2(16, 6, lw - 200, 52))
		if p.ia or (p.uid != "io" and modo == "online"):
			var kk := k
			UI.metti(riga, UI.bottone_carta("Togli", func():
				posti.remove_at(kk)
				_stanza(), 120, 20), Rect2(lw - 136, 6, 120, 52))
	if posti.size() < 4:
		UI.metti(f, UI.bottone_carta("Aggiungi un giocatore IA", func():
			var nomi = NOMI_IA.filter(func(n): return not posti.any(func(p): return p.nome == n))
			posti.append({"uid": "", "nome": nomi[randi() % nomi.size()], "ia": true, "liv": scelte.liv})
			_stanza(), 380, 22), Rect2(x, 180 + posti.size() * 74 + 10, 380, 60))
	var dentro := posti.filter(func(p): return not p.ia and p.uid != "io").size()
	if attesi > dentro:
		UI.metti(f, UI.testo("Aspetto ancora %d giocator%s..." % [attesi - dentro, "e" if attesi - dentro == 1 else "i"], 24, UI.TERRACOTTA, UI.font_grasso), Rect2(x, ph - 170, lw, 50))
	var ok = posti.size() >= 1 and (modo != "tv" or posti.any(func(p): return not p.ia)) and posti.size() >= (1 if modo == "tv" else 2)
	if modo == "tv" and posti.size() < 2 and posti.size() == 1 and not posti[0].ia:
		ok = true
	var b := UI.bottone("Si parte!", _avvia_stanza, 300, 30)
	b.disabled = not ok or posti.size() > 4
	UI.metti(f, b, Rect2(pw - 360, ph - 100, 300, 70))
	UI.metti(f, UI.bottone_carta("Annulla", func():
		rete.chiudi()
		_menu(), 200, 24), Rect2(x, ph - 100, 200, 70))

func _avvia_stanza() -> void:
	var gg := []
	for p in posti:
		gg.append({"nome": p.nome, "uid": p.uid, "ia": p.ia, "liv": p.get("liv", 2)})
	if gg.size() == 1:
		gg.append({"nome": NOMI_IA[randi() % NOMI_IA.size()], "uid": "", "ia": true, "liv": scelte.liv})
	gg.shuffle()
	_avvia(gg)

func _avvia(gg: Array, op := {}) -> void:
	m = Motore.new()
	op.promo = scelte.promo
	m.nuova(gg, op)
	io = -1
	for i in gg.size():
		if gg[i].uid == "io":
			io = i
	# più giocatori sullo stesso schermo: il panorama segue chi deve giocare
	if gg.any(func(x): return str(x.uid).begins_with("loc")):
		io = -1
	if modo == "online" or modo == "ia" or modo == "tutorial":
		pass
	codice_partita = _nuovo_codice()
	_fine_vista = false
	tav.visto = maxi(0, io) if io >= 0 else m.S.att
	_inizia_partita()

func _nuovo_codice() -> String:
	var l := "ABCDEFGHJKLMNPQRSTUVWXYZ"
	var s := ""
	for k in 6:
		s += l[randi() % l.length()]
	return s

func _inizia_partita() -> void:
	schermata = "partita"
	UI.svuota(strato)
	finestra = ""
	tav.visible = true
	sfondo.modulate = Color(.55, .55, .6)
	_cambiato()

func _avvia_tutorial() -> void:
	modo = "tutorial"
	guida = Guida.new()
	var gg := [{"nome": scelte.nome if scelte.nome.strip_edges() != "" else "Viandante", "uid": "io", "ia": false}, {"nome": Guida.AVVERSARIO, "uid": "", "ia": true, "liv": 1}]
	_avvia(gg, {"fisso": Guida.preparazione()})

# ================================================================ stato e disegno
func _cambiato() -> void:
	if m == null:
		return
	v = Vista.fai(m)
	consiglio = -1
	scelta_spazio = ""
	_mostra()
	_pubblica = 0.0
	if m.S.fine and not _fine_vista:
		_fine_vista = true
		rete.salva("viandanti_partita", "")
		_apri("fine")

func _mostra() -> void:
	if v.is_empty():
		return
	var att: int = v.att
	if not v.fine and v.g[att].get("ia", false) == false and (io < 0 or io == att):
		tav.visto = att
	tav.aggiorna(v)
	_barra()
	_pannello()

func _mio_turno() -> bool:
	if v.is_empty() or v.fine:
		return false
	var att: int = v.att
	var g: Dictionary = v.g[att]
	if g.get("ia", false):
		return false
	if modo == "ia" or modo == "tutorial":
		return att == io or str(g.get("uid", "")).begins_with("loc")
	if modo == "online" or modo == "ospite":
		return att == io
	return false   # TV: decidono i telefoni

func _pend() -> Variant:
	if v.is_empty() or v.fine:
		return null
	var x = v.mani.get(v.g[v.att].uid if v.g[v.att].uid != "" else "io%d" % v.att)
	return x.pend if x is Dictionary else null

func _barra() -> void:
	UI.svuota(barra)
	var W := _dim().x
	var fondo := Panel.new()
	fondo.add_theme_stylebox_override("panel", UI.riquadro(Color(UI.NOTTE, .92), UI.ORO, 0, 0, 0))
	UI.metti(barra, fondo, Rect2(0, 0, W, Tavolo.ALTO))
	draw_line_barra(fondo, W)
	var t := UI.titolo("Viandanti", 34, UI.ORO2)
	UI.metti(barra, t, Rect2(16, 2, 230, 54))
	var info = "Giro %d" % v.giro
	if v.ultimi >= 0 and not v.fine:
		info += " · ULTIMO GIRO"
	if not v.fine:
		info += " · tocca a %s" % v.g[v.att].nome
	else:
		info += " · partita finita"
	var l := UI.testo(info, 24, UI.CARTA, UI.font_grasso)
	UI.metti(barra, l, Rect2(260, 4, W - 260 - 640, 50))
	var voci := [["Regole", func(): _apri("regole")], ["Diario", func(): _apri("diario")], ["Punti", func(): _apri("punti")], ["Schermo", rete.schermo_intero], ["Menu", func(): _apri("menu")]]
	var x := W - 12
	for k in range(voci.size() - 1, -1, -1):
		var b := UI.bottone_barra(voci[k][0], voci[k][1], 116)
		x -= 124
		UI.metti(barra, b, Rect2(x, 8, 116, 42))

func draw_line_barra(p: Control, W: float) -> void:
	var r := ColorRect.new()
	r.color = UI.ORO
	UI.metti(p, r, Rect2(0, Tavolo.ALTO - 3, W, 3))

# ================================================================ pannello delle decisioni
func _pannello() -> void:
	UI.svuota(destra)
	var W := _dim().x
	var H := _dim().y
	var x := W - Tavolo.W_DESTRA
	var w := Tavolo.W_DESTRA - 10
	var f := Panel.new()
	f.add_theme_stylebox_override("panel", UI.foglio(14, 0, Color(UI.CARTA, .97)))
	UI.metti(destra, f, Rect2(x, Tavolo.ALTO + 6, w, H - Tavolo.ALTO - 12))
	var fw := w
	var fh := H - Tavolo.ALTO - 12
	if v.fine:
		UI.metti(f, UI.titolo("Fine del viaggio", 40, UI.TERRACOTTA), Rect2(20, 10, fw - 40, 60))
		UI.metti(f, UI.bottone("Vedi i punti", func(): _apri("fine"), fw - 40, 26), Rect2(20, 90, fw - 40, 64))
		UI.metti(f, UI.bottone_carta("Torna al menu", _menu, fw - 40, 24), Rect2(20, 170, fw - 40, 60))
		return
	var att: int = v.att
	var g: Dictionary = v.g[att]
	var col: Color = UI.COLORI[g.col]
	var testa := Panel.new()
	testa.add_theme_stylebox_override("panel", UI.riquadro(Color(col, .9), UI.INCHIOSTRO, 2, 10, 4))
	UI.metti(f, testa, Rect2(10, 10, fw - 20, 52))
	var tn = UI.testo("Turno di %s" % g.nome, 26, Color.WHITE if col.get_luminance() < .6 else UI.INCHIOSTRO, UI.font_grasso)
	tn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.metti(testa, tn, Rect2(0, 0, fw - 20, 52))
	var y := 72.0
	_scegli_fuoco()
	# tutorial
	if modo == "tutorial" and guida:
		y = _pannello_guida(f, fw, y)
	var p = _pend()
	if p == null:
		UI.metti(f, UI.paragrafo("Un momento...", fw - 30, 22), Rect2(15, y, fw - 30, 40))
		return
	var mio := _mio_turno()
	if not mio:
		var chi = "%s sta pensando..." % g.nome if g.get("ia", false) else ("%s sceglie sul telefono." % g.nome if modo == "tv" else "%s sta scegliendo." % g.nome)
		UI.metti(f, UI.paragrafo(chi, fw - 30, 24, UI.INCHIOSTRO, UI.font_lettura_b), Rect2(15, y, fw - 30, 70))
		y += 80
	var titolo: String = p.get("titolo", "Che cosa fai in questo turno?" if p.k == "turno" else "Scegli")
	if p.has("src") and p.k == "pool":
		titolo = "%s: %s" % [p.src, titolo]
	var tl := UI.paragrafo(titolo, fw - 30, 24, UI.TERRACOTTA, UI.font_grasso)
	UI.metti(f, tl, Rect2(15, y, fw - 30, 66))
	y += _alto_testo(titolo, fw - 30, 24) + 10
	if p.k == "nega":
		var tx := UI.carta(p.get("img", ""))
		if tx:
			var cw := minf(130.0, fw * .4)
			UI.metti(f, UI.quadro(tx, Vector2(cw, cw / (638.0 / 1016.0))), Rect2((fw - cw) / 2, y, cw, cw / (638.0 / 1016.0)))
			y += cw / (638.0 / 1016.0) + 12
		var sp: String = p.get("testo", "")
		UI.metti(f, UI.paragrafo(sp, fw - 30, 20, UI.INCHIOSTRO, UI.font_lettura), Rect2(15, y, fw - 30, 90))
		y += _alto_testo(sp, fw - 30, 20, UI.font_lettura) * 1.4 + 10
	tav.evid = {}
	tav.consiglio = ""
	obbligo = guida.obbligata(p) if modo == "tutorial" and guida and mio else -1
	if obbligo >= 0:
		consiglio = obbligo
	if p.k == "turno":
		y = _pannello_turno(f, fw, fh, y, p, mio)
	else:
		y = _pannello_lista(f, fw, fh, y, p, mio)
	# consiglio
	if mio and scelte.aiuti and m != null and modo != "ospite":
		UI.metti(f, UI.bottone_carta("Consiglio", _consiglia, 150, 20), Rect2(fw - 165, fh - 62, 150, 50))
	tav.queue_redraw()

## Ingrandisce da solo il panorama o il tabellone, secondo dove si deve toccare (una volta per decisione)
var _nd_fuoco := -1
func _scegli_fuoco() -> void:
	var p = _pend()
	if p == null or not _mio_turno() or p.nd == _nd_fuoco:
		return
	_nd_fuoco = p.nd
	if p.k == "turno":
		tav.fuoco = "pan"
		return
	var pan := false
	var tab := false
	for o in p.opz:
		var r: String = o.get("ref", "")
		if r.begins_with("spazio:") or r.begins_with("pan:") or r.begins_with("car:") or r.begins_with("dado:"):
			pan = true
		elif r.begins_with("fila:") or r.begins_with("tess:") or r.begins_with("nodo:") or r.begins_with("mazzo:") or r.begins_with("gilda:"):
			tab = true
	if pan and not tab:
		tav.fuoco = "pan"
	elif tab and not pan:
		tav.fuoco = "tab"

func _alto_testo(t: String, w: float, px: int, f: Font = null) -> float:
	if f == null:
		f = UI.font_grasso
	# conta le righe andando a capo parola per parola
	var righe := 0
	for par in t.split("\n"):
		righe += 1
		var x := 0.0
		var sp := f.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		for parola in par.split(" "):
			var pw := f.get_string_size(parola, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
			if x > 0 and x + pw > w:
				righe += 1
				x = 0.0
			x += pw + sp
	return righe * px * 1.42 + 4

func _pannello_turno(f: Panel, fw: float, fh: float, y: float, p: Dictionary, mio: bool) -> float:
	var dadi := 0
	var lav := 0
	var riposo := -1
	for k in p.opz.size():
		var o: Dictionary = p.opz[k]
		match o.m:
			"dado":
				dadi += 1
			"lav":
				lav += 1
			"riposo":
				riposo = k
		if o.has("ref") and (obbligo < 0 or obbligo == k):
			tav.evid[o.ref] = true
	if consiglio >= 0 and consiglio < p.opz.size():
		tav.consiglio = p.opz[consiglio].get("ref", "")
	# scelta fra più dadi per lo stesso spazio
	if scelta_spazio != "":
		var opz := []
		for k in p.opz.size():
			if p.opz[k].get("ref", "") == scelta_spazio:
				opz.append(k)
		UI.metti(f, UI.paragrafo("Con quale dado?", fw - 30, 22, UI.INCHIOSTRO, UI.font_grasso), Rect2(15, y, fw - 30, 34))
		y += 40
		for k in opz:
			var b = _opzione(p.opz[k].t, [], func(): _rispondi(k), fw - 30, mio and (obbligo < 0 or obbligo == k), k == consiglio)
			UI.metti(f, b, Rect2(15, y, fw - 30, b.custom_minimum_size.y))
			y += b.custom_minimum_size.y + 8
		UI.metti(f, UI.bottone_carta("Indietro", func():
			scelta_spazio = ""
			_pannello(), 160, 20), Rect2(15, y + 4, 160, 50))
		return y + 60
	var righe := []
	righe.append(["{rinnova}  [b]Piazza un dado[/b]: tocca uno spazio illuminato sulla tua plancia o sulle tue carte (%d possibili)." % dadi if dadi > 0 else "{rinnova}  Nessuno spazio libero per i tuoi dadi."])
	righe.append(["{recupera}  [b]Manda un lavoratore[/b]: tocca una carta illuminata attorno al tabellone (%d possibili)." % lav if lav > 0 else "{recupera}  Nessun lavoratore da mandare."])
	for r in righe:
		var rt := UI.ricco(r[0], fw - 30, 21, UI.INCHIOSTRO, UI.font_lettura)
		var hr := _alto_testo(r[0].replace("[b]", "").replace("[/b]", "") + "      ", fw - 40, 21, UI.font_lettura) * 1.15
		UI.metti(f, rt, Rect2(15, y, fw - 30, hr))
		y += hr + 10
	if riposo >= 0:
		var b = _opzione(p.opz[riposo].t, ["riposo"], func(): _rispondi(riposo), fw - 30, mio and (obbligo < 0 or obbligo == riposo), riposo == consiglio)
		UI.metti(f, b, Rect2(15, y, fw - 30, b.custom_minimum_size.y))
		y += b.custom_minimum_size.y + 12
	if consiglio >= 0:
		var c = UI.ricco("[b]Consiglio[/b]: %s" % p.opz[consiglio].t, fw - 30, 20, UI.VERDE.darkened(.3), UI.font_lettura)
		UI.metti(f, c, Rect2(15, y, fw - 30, 80))
		y += 80
	# gilde utilizzabili: promemoria
	var g: Dictionary = v.g[v.att]
	var prom := "[i]Puoi spendere 1 Influenza gialla per cambiare il dado di 2, 1 blu per avere una nave: il gioco te lo propone da solo quando serve.[/i]"
	UI.metti(f, UI.ricco(prom, fw - 30, 18, Color(UI.INCHIOSTRO, .75), UI.font_lettura), Rect2(15, fh - 140, fw - 190, 70))
	return y

func _pannello_lista(f: Panel, fw: float, fh: float, y: float, p: Dictionary, mio: bool) -> float:
	var n: int = p.opz.size()
	for k in n:
		var o: Dictionary = p.opz[k]
		if o.has("ref") and (obbligo < 0 or obbligo == k):
			tav.evid[o.ref] = true
	if consiglio >= 0 and consiglio < n:
		tav.consiglio = p.opz[consiglio].get("ref", "")
	# carte da mostrare (pesca o carta in arrivo)
	var dati: Dictionary = p
	if p.has("carte"):
		var cw = minf(110.0, (fw - 40) / p.carte.size() - 10)
		for k in p.carte.size():
			var r = UI.quadro(UI.carta(p.carte[k]), Vector2(cw, cw / .628))
			UI.metti(f, r, Rect2(15 + k * (cw + 10), y, cw, cw / .628))
		y += cw / .628 + 10
	elif p.has("carta"):
		var r = UI.quadro(UI.carta(p.carta), Vector2(100, 159))
		UI.metti(f, r, Rect2(15, y, 100, 159))
		y += 170
	elif p.has("tess"):
		var r = UI.quadro(UI.tessera(p.tess), Vector2(120, 80))
		UI.metti(f, r, Rect2(15, y, 120, 80))
		y += 90
	var disp := fh - y - 80
	var colonne := 1
	var px := 20
	var hb := 0.0
	for prova in 6:
		hb = 0.0
		var cw := (fw - 30 - (colonne - 1) * 8) / colonne
		var righe := ceili(float(n) / colonne)
		var mx := 0.0
		for o in p.opz:
			var ni := mini(2, o.get("i", []).filter(func(z): return UI.icona_token(z) != "").size())
			var lx := 24.0 + ni * 36 + 14
			if o.get("img", "") != "" or o.get("tim", "") != "":
				lx = 84.0
			mx = maxf(mx, _alto_testo(o.t, cw - lx, px, UI.font_testo) + 14)
			if o.get("img", "") != "":
				mx = maxf(mx, 72.0)
		hb = maxf(mx, 44)
		if righe * (hb + 6) <= disp:
			break
		if px > 16:
			px -= 2
		else:
			colonne = 2
	var cw2 := (fw - 30 - (colonne - 1) * 8) / colonne
	for k in n:
		var o: Dictionary = p.opz[k]
		var icone: Array = []
		for t in o.get("i", []):
			var ic := UI.icona_token(t)
			if ic != "":
				icone.append(ic)
		var b = _opzione(o.t, icone.slice(0, 2), func(): _rispondi(k), cw2, mio and (obbligo < 0 or obbligo == k), k == consiglio, px, hb, o.get("img", ""), o.get("tim", ""))
		var cx := 15 + (k % colonne) * (cw2 + 8)
		var cy := y + (k / colonne) * (hb + 6)
		UI.metti(f, b, Rect2(cx, cy, cw2, hb))
	return y + ceili(float(n) / colonne) * (hb + 6)

## Un pulsante con testo che va a capo e icone a sinistra
func _opzione(t: String, icone: Array, azione: Callable, w: float, attivo: bool, consigliata := false, px := 20, h := 0.0, img := "", tim := "") -> Control:
	var b := Button.new()
	b.focus_mode = FOCUS_NONE
	var col := UI.CARTA if not consigliata else Color(.82, .95, .78)
	b.add_theme_stylebox_override("normal", UI.foglio(10, 6, col, UI.VERDE if consigliata else UI.ORO, 3 if consigliata else 2))
	b.add_theme_stylebox_override("hover", UI.foglio(10, 6, Color(1, .97, .88), UI.TERRACOTTA, 3))
	b.add_theme_stylebox_override("pressed", UI.foglio(10, 6, UI.CARTA2, UI.TERRACOTTA, 3))
	b.add_theme_stylebox_override("disabled", UI.riquadro(Color(UI.CARTA, .55), Color(UI.ORO, .3), 2, 10, 6))
	var ix := 10.0
	for ic in icone:
		var q := UI.quadro(UI.icona(ic), Vector2(34, 34))
		UI.metti(b, q, Rect2(ix, 0, 34, 34))
		ix += 36
	if img != "" or tim != "":
		icone = []
		ix = 10.0
	var tx := ix + 4 if icone.size() > 0 else 12.0
	if img != "" or tim != "":
		tx = 70.0
	var l := UI.paragrafo(t, w - tx - 10, px, UI.INCHIOSTRO, UI.font_testo)
	var hh := maxf(h, _alto_testo(t, w - tx - 14, px, UI.font_testo) + 14)
	b.custom_minimum_size = Vector2(w, hh)
	UI.metti(b, l, Rect2(tx, 8, w - tx - 10, hh - 12))
	for q in b.get_children():
		if q is TextureRect:
			q.position.y = (hh - 34) / 2
	if img != "":
		var hc := minf(hh - 8, 88.0)
		var q := UI.quadro(UI.carta(img), Vector2(hc * .628, hc))
		UI.metti(b, q, Rect2(8 + (52 - hc * .628) / 2, (hh - hc) / 2, hc * .628, hc))
		b.mouse_entered.connect(func():
			tav.lente = img
			tav.queue_redraw())
		b.mouse_exited.connect(func():
			tav.lente = ""
			tav.queue_redraw())
	elif tim != "":
		var te: Dictionary = Motore.T.tessere[tim]
		var lw := 52.0 if te.forma.size() == 1 or te.forma[1][0] == 0 else 56.0
		var asp := 1.0
		if te.forma.size() == 2:
			asp = 2.0 if te.forma[1][0] == 1 else 0.5
		var hh2 := minf(hh - 10, 52.0 / maxf(1.0, asp))
		var ww2 := hh2 * asp
		if ww2 > 56:
			ww2 = 56
			hh2 = ww2 / asp
		var q := UI.quadro(UI.tessera(tim), Vector2(ww2, hh2))
		UI.metti(b, q, Rect2(8 + (56 - ww2) / 2, (hh - hh2) / 2, ww2, hh2))
	b.disabled = not attivo
	if attivo:
		b.pressed.connect(azione)
	return b

func _consiglia() -> void:
	if m == null:
		return
	var i: int = m.S.att
	if m.S.g[i].pend == null:
		return
	var c := m.copia()
	c.S.g[i].liv = 3
	consiglio = IA.scegli(c, i)
	_pannello()

# ================================================================ risposte
func _rispondi(n: int) -> void:
	var p = _pend()
	if p == null:
		return
	if modo == "ospite":
		rete.azione("scelta", {"nd": p.nd, "n": n})
		return
	var i: int = v.att
	if m.rispondi(i, n):
		if modo == "tutorial" and guida:
			guida.fatto(p, n, m)
		_cambiato()

func _tocco(ref: String) -> void:
	if ref == "fuoco":
		tav.fuoco = "tab" if tav.fuoco == "pan" else "pan"
		tav.queue_redraw()
		return
	if ref.begins_with("giocatore:"):
		_mostra()
		return
	if ref == "tabellone":
		_apri("tabellone")
		return
	if ref.begins_with("vedi:") or ((ref.begins_with("fila:") or ref.begins_with("tess:")) and not tav.evid.has(ref)):
		var id := ref.substr(5)
		if ref.begins_with("fila:"):
			var q := ref.split(":")
			id = v.fila[q[1]][int(q[2])].k
		elif ref.begins_with("tess:"):
			id = ref
		if id != "":
			_lente(id)
		return
	if not _mio_turno():
		if ref.begins_with("vedi:") or ref.begins_with("fila:"):
			pass
		return
	var p = _pend()
	if p == null:
		return
	var trovate := []
	for k in p.opz.size():
		if p.opz[k].get("ref", "") == ref:
			trovate.append(k)
	if obbligo >= 0:
		trovate = trovate.filter(func(z): return z == obbligo)
	if trovate.is_empty():
		return
	if trovate.size() == 1:
		_rispondi(trovate[0])
		return
	if p.k == "turno":
		scelta_spazio = ref
	_pannello()

# ================================================================ ciclo
func _process(dt: float) -> void:
	if schermata != "partita" or m == null:
		if modo == "ospite" and schermata == "partita":
			pass
		return
	if finestra != "" and finestra != "diario" and finestra != "punti":
		return
	# IA
	if not m.S.fine:
		var i: int = m.S.att
		var g: Dictionary = m.S.g[i]
		if g.ia and g.pend != null:
			_pausa += dt
			var attesa = 0.25 if scelte.svelta else (0.9 if g.pend.k == "turno" else 0.45)
			if modo == "tutorial" and guida and not guida.puo_procedere():
				attesa = 1e9
			if _pausa >= attesa:
				_pausa = 0.0
				var k := -1
				if modo == "tutorial" and guida:
					k = guida.copione(m)
				if k < 0:
					k = IA.scegli(m, i)
				m.rispondi(i, k)
				_cambiato()
	# rete: pubblica lo stato per telefoni e ospiti
	if (modo == "tv" or modo == "online") and rete.codice != "":
		_pubblica -= dt
		if _pubblica <= 0.0 and v.get("n", -1) != _visto_n:
			_visto_n = v.n
			_pubblica = 0.3
			rete.stato(v)
	_salva -= dt
	if _salva <= 0.0 and modo != "ospite" and modo != "tutorial":
		_salva = 5.0
		if not m.S.fine:
			var j := JSON.stringify({"modo": modo, "io": io, "S": m.S, "codice": codice_partita})
			rete.salva("viandanti_partita", j)

func _riprendi(j: String) -> void:
	var d = JSON.parse_string(j)
	if not d is Dictionary:
		rete.salva("viandanti_partita", "")
		_menu()
		return
	m = Motore.new()
	m.S = Motore.intero(d.S)
	modo = d.modo if d.modo in ["ia"] else "ia"
	io = int(d.io)
	codice_partita = d.get("codice", _nuovo_codice())
	# i giocatori dei telefoni diventano IA, a meno di riaprire la stanza
	for g in m.S.g:
		if g.uid != "io" and not str(g.uid).begins_with("loc") and not g.ia:
			g.ia = true
	_inizia_partita()

# ================================================================ rete
func _chiedi_codice() -> void:
	finestra = "codice"
	var c := _velo()
	var W := _dim().x
	var H := _dim().y
	var f := _foglio_finestra(c, Rect2((W - 700) / 2, (H - 420) / 2, 700, 420))
	UI.metti(f, UI.titolo("Entra in una partita", 44, UI.TERRACOTTA), Rect2(30, 20, 640, 60))
	UI.metti(f, UI.testo("Codice della stanza", 24), Rect2(30, 110, 300, 50))
	var cod := LineEdit.new()
	cod.max_length = 4
	cod.add_theme_font_size_override("font_size", 40)
	UI.metti(f, cod, Rect2(330, 100, 200, 64))
	UI.metti(f, UI.testo("Il tuo nome", 24), Rect2(30, 190, 300, 50))
	var nome := LineEdit.new()
	nome.text = scelte.nome
	nome.max_length = 16
	nome.add_theme_font_size_override("font_size", 26)
	UI.metti(f, nome, Rect2(330, 184, 340, 56))
	UI.metti(f, UI.bottone("Entra", func():
		scelte.nome = nome.text
		_salva_scelte()
		_entra(cod.text.strip_edges().to_upper()), 220, 28), Rect2(450, 320, 220, 70))
	UI.metti(f, UI.bottone_carta("Annulla", _chiudi_finestra, 180, 24), Rect2(30, 320, 180, 70))

func _entra(cod: String) -> void:
	if cod.length() != 4:
		return
	modo = "ospite"
	errore = ""
	rete.entra(cod, scelte.nome, 0)
	schermata = "attesa"
	var c := _pagina()
	UI.metti(c, UI.titolo("Entro nella stanza %s..." % cod, 50), Rect2(0, _dim().y / 2 - 60, _dim().x, 80))

func _evento(e: Dictionary) -> void:
	match e.get("e", ""):
		"stanza":
			if schermata == "stanza":
				_stanza()
		"errore":
			errore = e.get("msg", "")
			if schermata == "stanza":
				_stanza()
			elif modo == "ospite":
				var c := _pagina()
				UI.metti(c, UI.paragrafo("Non riesco a entrare: %s" % errore, _dim().x - 200, 30, UI.CARTA), Rect2(100, 300, _dim().x - 200, 200))
				UI.metti(c, UI.bottone_carta("Menu", _menu, 200, 24), Rect2(100, 520, 200, 70))
		"entra":
			if schermata == "stanza":
				var uid: String = e.uid
				var gia := false
				for p in posti:
					if p.uid == uid:
						p.nome = e.nome
						gia = true
				if not gia and posti.size() >= 4:
					# un amico prende il posto dell'ultima IA
					for q in range(posti.size() - 1, -1, -1):
						if posti[q].ia:
							posti.remove_at(q)
							break
				if not gia and posti.size() < 4:
					var nn: String = e.nome
					var liberi := nomi_attesi.filter(func(x): return not posti.any(func(p): return p.nome == x))
					if (nn == "" or nn == "Viandante") and not liberi.is_empty():
						nn = liberi[0]
					posti.append({"uid": uid, "nome": nn if nn != "" else "Viandante", "ia": false})
				_stanza()
		"esce":
			if schermata == "stanza":
				posti = posti.filter(func(p): return p.uid != e.uid)
				_stanza()
		"azione":
			_azione_remota(e)
		"dentro":
			pass
		"stato":
			if modo == "ospite":
				var d = JSON.parse_string(e.j)
				if d is Dictionary:
					v = Motore.intero(d)
					io = -1
					for i in v.g.size():
						if v.g[i].uid == rete.uid:
							io = i
					if schermata != "partita":
						schermata = "partita"
						UI.svuota(strato)
						tav.visible = true
						sfondo.modulate = Color(.55, .55, .6)
						tav.visto = maxi(0, io)
					consiglio = -1
					_mostra()
					if v.fine and not _fine_vista:
						_fine_vista = true
						_apri("fine")

## Una mossa che arriva da un telefono o da un ospite
func _azione_remota(e: Dictionary) -> void:
	if m == null or m.S.fine:
		return
	var d = JSON.parse_string(str(e.get("p", "{}")))
	if not d is Dictionary:
		return
	var uid: String = e.uid
	var i: int = m.S.att
	var g: Dictionary = m.S.g[i]
	if g.uid != uid:
		return
	if e.get("k", "") == "consiglio":
		var c := m.copia()
		c.S.g[i].liv = 3
		var k := IA.scegli(c, i)
		v.mani[uid].consiglio = k
		v.n += 1
		_visto_n = -1
		return
	if e.get("k", "") != "scelta" or g.pend == null:
		return
	if int(d.get("nd", -1)) != g.pend.nd:
		return
	if m.rispondi(i, int(d.get("n", -1))):
		_cambiato()

# ================================================================ finestre
func _velo() -> Control:
	UI.svuota(strato)
	var c := ColorRect.new()
	c.color = Color(0, 0, 0, .6)
	c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	c.mouse_filter = MOUSE_FILTER_STOP
	strato.add_child(c)
	return c

func _foglio_finestra(c: Control, r: Rect2) -> Panel:
	var f := Panel.new()
	f.add_theme_stylebox_override("panel", UI.foglio(18, 0))
	UI.metti(c, f, r)
	return f

func _chiudi_finestra() -> void:
	finestra = ""
	UI.svuota(strato)
	if schermata == "menu":
		_menu()

func _apri(q: String) -> void:
	finestra = q
	match q:
		"regole": _regole()
		"diario": _diario()
		"punti": _punti(false)
		"fine": _punti(true)
		"menu": _menu_partita()
		"codice": _chiedi_codice()
		"tabellone": _tabellone()

## Una carta (o una Miglioria) a tutto schermo: si chiude toccando
func _lente(id: String) -> void:
	finestra = "lente"
	var c := _velo()
	var t := UI.tessera(id.substr(5)) if id.begins_with("tess:") else UI.carta(id)
	if t == null:
		return
	var H := _dim().y * .86
	var w := H * t.get_width() / t.get_height()
	if w > _dim().x * .9:
		w = _dim().x * .9
		H = w * t.get_height() / t.get_width()
	UI.metti(c, UI.quadro(t, Vector2(w, H)), Rect2((_dim().x - w) / 2, (_dim().y - H) / 2, w, H))
	c.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:
			_chiudi_finestra())

## Il tabellone ingrandito, per leggere bene il Diario
func _tabellone() -> void:
	var c := _velo()
	var lt := Tavolo.new()
	lt.solo_tab = true
	lt.mouse_filter = MOUSE_FILTER_STOP
	c.add_child(lt)
	lt.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	lt.aggiorna(v)
	lt.tocco.connect(func(r): _chiudi_finestra())
	var n := UI.testo("Tocca per chiudere", 24, UI.CARTA, UI.font_grasso)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.metti(c, n, Rect2(0, _dim().y - 60, _dim().x, 40))

func _menu_partita() -> void:
	var c := _velo()
	var W := _dim().x
	var H := _dim().y
	var f := _foglio_finestra(c, Rect2((W - 640) / 2, (H - 560) / 2, 640, 560))
	UI.metti(f, UI.titolo("Pausa", 50, UI.TERRACOTTA), Rect2(30, 20, 580, 70))
	var voci := [["Riprendi", _chiudi_finestra], ["Regolamento", func(): _apri("regole")],
		["IA veloce: " + ("sì" if scelte.svelta else "no"), func():
			scelte.svelta = not scelte.svelta
			_salva_scelte()
			_apri("menu")],
		["Consigli: " + ("sì" if scelte.aiuti else "no"), func():
			scelte.aiuti = not scelte.aiuti
			_salva_scelte()
			_apri("menu")],
		["Torna al menu principale", func():
			rete.chiudi()
			_menu()]]
	for k in voci.size():
		UI.metti(f, UI.bottone_carta(voci[k][0], voci[k][1], 540, 24), Rect2(50, 110 + k * 80, 540, 66))

func _diario() -> void:
	var c := _velo()
	var W := _dim().x
	var H := _dim().y
	var f := _foglio_finestra(c, Rect2((W - 1100) / 2, 60, 1100, H - 120))
	UI.metti(f, UI.titolo("Il diario della partita", 46, UI.TERRACOTTA), Rect2(30, 14, 800, 64))
	UI.metti(f, UI.bottone("Chiudi", _chiudi_finestra, 170, 24), Rect2(900, 20, 170, 60))
	var righe: Array = v.get("log", [])
	var hmax := H - 120 - 120
	var px := 21
	var n := int(hmax / (px * 1.5))
	var ult := righe.slice(maxi(0, righe.size() - n))
	var y := 96.0
	for r in ult:
		var g: int = r[1]
		var col: Color = UI.COLORI[v.g[g].col] if g < v.g.size() else UI.INCHIOSTRO
		var dot := ColorRect.new()
		dot.color = col
		UI.metti(f, dot, Rect2(30, y + 8, 12, 12))
		UI.metti(f, UI.testo("%d. %s" % [r[0], r[2]], px, UI.INCHIOSTRO, UI.font_lettura), Rect2(52, y, 1020, px * 1.4))
		y += px * 1.5

## Tabella dei punti (anche quella finale)
func _punti(finale: bool) -> void:
	var c := _velo()
	var W := _dim().x
	var H := _dim().y
	var n: int = v.g.size()
	var fw := minf(1300.0, W - 80)
	var fh := minf(820.0, H - 80)
	var f := _foglio_finestra(c, Rect2((W - fw) / 2, (H - fh) / 2, fw, fh))
	var pp: Array = v.punti if finale and v.has("punti") else []
	if pp.is_empty():
		var mm: Motore = m if m != null else Vista.motore(v, io)
		for i in n:
			pp.append(mm.conta(i))
	var tit := "Fine del viaggio" if finale else "Punti se la partita finisse adesso"
	if finale and v.has("classifica"):
		tit = "Vince %s!" % v.g[v.classifica[0]].nome
	UI.metti(f, UI.titolo(tit, 52, UI.TERRACOTTA), Rect2(30, 14, fw - 260, 76))
	UI.metti(f, UI.bottone("Chiudi", _chiudi_finestra, 190, 26), Rect2(fw - 220, 22, 190, 62))
	var voci := [["Città, Panorami, Porti, Mari", "primari"], ["Serie dei quattro tag", "serie"], ["Carte Cielo e Ispirazioni", "cielo"], ["Migliorie della carovana", "carovana"], ["Maggioranze nelle Gilde", "gilde"], ["Totale", "tot"]]
	var x0 := 40.0
	var lw := 420.0
	var cw := (fw - x0 - lw - 40) / n
	var y := 110.0
	for i in n:
		var col: Color = UI.COLORI[v.g[i].col]
		var hd := Panel.new()
		hd.add_theme_stylebox_override("panel", UI.riquadro(Color(col, .85), UI.INCHIOSTRO, 2, 10, 4))
		UI.metti(f, hd, Rect2(x0 + lw + i * cw + 4, y, cw - 8, 54))
		var l = UI.testo(v.g[i].nome, 24, Color.WHITE if col.get_luminance() < .6 else UI.INCHIOSTRO, UI.font_grasso)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UI.metti(hd, l, Rect2(0, 0, cw - 8, 54))
	y += 70
	var rh := minf(80.0, (fh - y - 140) / voci.size())
	for r in voci.size():
		var tot: bool = voci[r][1] == "tot"
		UI.metti(f, UI.testo(voci[r][0], 26 if not tot else 30, UI.INCHIOSTRO, UI.font_grasso if tot else UI.font_testo), Rect2(x0, y, lw, rh))
		for i in n:
			var val: int = pp[i][voci[r][1]]
			var l := UI.testo(str(val), 34 if tot else 28, UI.TERRACOTTA if tot else UI.INCHIOSTRO, UI.font_grasso)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			UI.metti(f, l, Rect2(x0 + lw + i * cw, y, cw, rh))
		var sep := ColorRect.new()
		sep.color = Color(UI.ORO, .5)
		UI.metti(f, sep, Rect2(x0, y + rh - 2, fw - 80, 2))
		y += rh
	if finale:
		UI.metti(f, UI.paragrafo("A parità vince chi ha più Influenza nella Gilda della Scienza, poi del Commercio, poi dell'Esplorazione.", fw - 80, 20, UI.GRIGIO, UI.font_lettura), Rect2(40, fh - 110, fw - 300, 60))
		UI.metti(f, UI.bottone("Nuova partita", _menu, 260, 26), Rect2(fw - 300, fh - 100, 260, 70))

func _regole() -> void:
	Regole.apri(self, strato, _dim(), _pag, func(p):
		_pag = p
		_regole(), _chiudi_finestra)

func _pannello_guida(f: Panel, fw: float, y: float) -> float:
	var p := guida.passo()
	if p.is_empty():
		var pe = _pend()
		if pe == null or not _mio_turno():
			tav.zona_guida = ""
			return y
		p = guida.libero(pe)
	var box := Panel.new()
	box.add_theme_stylebox_override("panel", UI.riquadro(Color(.98, .93, .78), UI.TURCHESE, 3, 12, 8))
	var t = UI.ricco("[b]%s[/b]\n%s" % [p.tit, p.t], fw - 50, 20, UI.INCHIOSTRO, UI.font_lettura)
	var h = Regole.alto("[b]%s[/b]\n%s" % [p.tit, p.t], fw - 50, 20) + 34
	UI.metti(f, box, Rect2(10, y, fw - 20, h + (54 if p.get("avanti", false) else 0)))
	UI.metti(box, t, Rect2(14, 10, fw - 50, h))
	tav.zona_guida = p.get("zona", "")
	if p.get("avanti", false):
		UI.metti(box, UI.bottone("Avanti", func():
			guida.avanti()
			_mostra(), 160, 22), Rect2(fw - 200, h, 160, 50))
	return y + h + (64 if p.get("avanti", false) else 10)

func _alto_ricco(t: String, w: float, px: int) -> float:
	var f := UI.font_lettura
	var parole := t.length()
	var larg := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var a_capo := t.count("\n")
	return (ceilf(larg / maxf(1, w - 30)) + a_capo + 1) * px * 1.45

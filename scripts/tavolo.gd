class_name Tavolo
extends Control
## Il tavolo sulla TV: tabellone con le file di carte, giocatori a sinistra, panorama in basso.
## Disegna tutto in _draw e ricorda le zone toccabili.

signal tocco(ref: String)

const W_GIOCATORI := 300.0
const W_DESTRA := 410.0
const ALTO := 58.0

var v := {}                 # stato (o la sua vista)
var io := -1                # chi guarda (-1: la TV)
var visto := 0              # di chi si vede il panorama
var evid := {}              # ref evidenziati -> true/colore
var consiglio := ""         # ref consigliato (bordo verde)
var aree := []              # [Rect2, ref]
var sopra := ""             # ref sotto il cursore
var lente := ""             # carta ingrandita al passaggio
var geo := {}               # geometria calcolata
var zona_guida := ""        # zona evidenziata dal tutorial
var solo_tab := false       # solo il tabellone, ingrandito
var fuoco := "pan"          # "pan": panorama grande, "tab": tabellone grande
var _t := 0.0

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)

func _process(dt: float) -> void:
	_t += dt
	if not evid.is_empty() or zona_guida != "":
		queue_redraw()

func aggiorna(stato: Dictionary) -> void:
	v = stato
	if v.has("g") and visto >= v.g.size():
		visto = 0
	queue_redraw()

# ================================================================ geometria
func _geometria() -> void:
	var W := size.x
	var H := size.y
	if solo_tab:
		var bw2 := minf(W - 40, (H - 100) * 2.683)
		geo = {"bw": bw2, "bh": bw2 / 2.683, "cw": 0.0, "ch": 0.0, "pan": 0.0}
		geo.tab = Rect2((W - bw2) / 2, (H - geo.bh) / 2, bw2, geo.bh)
		geo.sc = bw2 / 6237.0
		geo.riga_su = 0.0
		geo.riga_giu = 0.0
		geo.isp_x = 0.0
		geo.pan_r = Rect2()
		return
	var x0 := W_GIOCATORI + 10
	var x1 := W - W_DESTRA - 10
	var mw := x1 - x0
	var bw := mw - 80
	var g := {}
	for k in 60:
		var bh := bw / 2.683
		var sp := 593.0 * bw / 6237.0
		var cw := sp * .84
		var ch := cw / .628
		var pan := H - (ALTO + 6 + ch + 4 + bh + 4 + ch + 12)
		g = {"bw": bw, "bh": bh, "cw": cw, "ch": ch, "pan": pan}
		var serve := H * .60 if fuoco == "pan" else maxf(380.0, H * .37)
		if pan >= serve or bw < 420:
			break
		bw -= 16
	var bx := x0 + (mw - bw - 80) / 2.0
	var by = ALTO + 6 + g.ch + 4
	g.tab = Rect2(bx, by, g.bw, g.bh)
	g.sc = g.bw / 6237.0
	g.riga_su = ALTO + 6
	g.riga_giu = by + g.bh + 4
	g.isp_x = bx + g.bw + 8
	g.pan_r = Rect2(x0, g.riga_giu + g.ch + 10, mw, H - (g.riga_giu + g.ch + 10) - 6)
	geo = g

func _p(xy: Array) -> Vector2:
	return geo.tab.position + Vector2(xy[0], xy[1]) * geo.sc

## Rettangolo della carta in uno slot delle file
func rett_slot(t: String, s: int) -> Rect2:
	var cw: float = geo.cw
	var ch: float = geo.ch
	if t == "ispirazione":
		var hi: float = geo.bh / 4.0 - 4
		var wi := hi * .628
		var yc: float = _p(Motore.T.slot.ispirazione[s].xy).y
		return Rect2(geo.isp_x, clampf(yc - hi / 2, geo.tab.position.y, geo.tab.end.y - hi), wi, hi)
	var c = _p(Motore.T.slot[t][s].xy)
	var y: float = geo.riga_su if t in ["abitante", "cielo"] else geo.riga_giu
	return Rect2(c.x - cw / 2, y, cw, ch)

# ================================================================ disegno
func _draw() -> void:
	aree = []
	if v.is_empty() or not v.has("g"):
		return
	_geometria()
	_disegna_tabellone()
	if solo_tab:
		aree.append([Rect2(Vector2.ZERO, size), "chiudi"])
		return
	aree.append([geo.tab, "tabellone"])
	_disegna_file()
	_disegna_giocatori()
	_disegna_panorama()
	_disegna_guida()
	_disegna_lente()

func _disegna_tabellone() -> void:
	var r: Rect2 = geo.tab
	draw_rect(Rect2(r.position + Vector2(4, 7), r.size), Color(0, 0, 0, .5))
	draw_texture_rect(UI.img("tabellone.webp"), r, false)
	var sc: float = geo.sc
	var T := Motore.T
	# Migliorie sul tabellone
	for col in T.migliorie:
		for e in T.migliorie[col]:
			var k: String = e[0]
			var n: int = v.migl.get(k, 0)
			var te: Dictionary = T.tessere[k]
			var wv := 1
			var hv := 1
			for q in te.forma:
				wv = maxi(wv, q[0] + 1)
				hv = maxi(hv, q[1] + 1)
			var dim := Vector2(172 * wv, 172 * hv) * sc
			var c := _p(e[1])
			var rr := Rect2(c - dim / 2, dim)
			if n > 0:
				draw_rect(Rect2(rr.position + Vector2(2, 3), rr.size), Color(0, 0, 0, .45))
				draw_texture_rect(UI.tessera(k), rr, false)
				if n > 1:
					UI.disegna_influenza(self, rr.end - Vector2(4, 4), dim.x * .18, Color(.15, .1, .05), n)
			aree.append([rr, "tess:" + k])
			if evid.has("tess:" + k):
				Panorama._alone(self, rr, evid["tess:" + k])
	# tessere del Diario e lavoratori verdi
	for id in v.diario:
		var c = _p(T.nodi[id].xy)
		var d := 190.0 * sc
		draw_texture_rect(UI.tessera("diario_%d" % v.diario[id]), Rect2(c - Vector2(d, d) / 2, Vector2(d, d)), false)
	for k in 4:
		if v.verdi[k]:
			UI.disegna_lavoratore(self, _p(T.verdi[k][2]), 150 * sc, UI.LAV.g)
	# nodi raggiungibili
	for id in T.nodi:
		if evid.has("nodo:" + id):
			var c = _p(T.nodi[id].xy)
			var rr := Rect2(c - Vector2(150, 150) * sc, Vector2(300, 300) * sc)
			Panorama._alone(self, rr, evid["nodo:" + id], true)
			aree.append([rr, "nodo:" + id])
	# segnalini dei giocatori sul Diario
	var per_nodo := {}
	for i in v.g.size():
		var pos: String = v.g[i].pos
		if not per_nodo.has(pos):
			per_nodo[pos] = []
		per_nodo[pos].append(i)
	for pos in per_nodo:
		var l: Array = per_nodo[pos]
		var c = _p(T.nodi[pos].xy)
		for k in l.size():
			var off := Vector2((k - (l.size() - 1) / 2.0) * 70, 95) * sc
			_pedina(c + off, 62 * sc, UI.COLORI[v.g[l[k]].col])
	# Influenza nelle Gilde
	for gl in ["k", "y", "b"]:
		var c = _p(T.gilde[gl])
		var chi := []
		for i in v.g.size():
			if v.gilde[gl][i] > 0:
				chi.append(i)
		for k in chi.size():
			var i: int = chi[k]
			var off := Vector2((k - (chi.size() - 1) / 2.0) * 130, 0) * sc
			UI.disegna_influenza(self, c + off, 58 * sc, UI.COLORI[v.g[i].col], v.gilde[gl][i])
		var rr := Rect2(c - Vector2(260, 180) * sc, Vector2(520, 360) * sc)
		aree.append([rr, "gilda:" + gl])
		if evid.has("gilda:" + gl):
			Panorama._alone(self, rr, evid["gilda:" + gl], true)

func _pedina(c: Vector2, r: float, col: Color) -> void:
	draw_circle(c + Vector2(2, 4), r, Color(0, 0, 0, .5))
	draw_circle(c, r, col.darkened(.4))
	draw_circle(c - Vector2(0, r * .15), r * .82, col)
	draw_arc(c - Vector2(0, r * .15), r * .82, 0, TAU, 32, Color(1, 1, 1, .35), 1.5, true)

func _disegna_file() -> void:
	var tipi := ["abitante", "terra", "acqua", "cielo", "ispirazione"]
	for t in tipi:
		for s in 4:
			var sl: Dictionary = v.fila[t][s]
			var r := rett_slot(t, s)
			if sl.k == "":
				draw_rect(r, Color(0, 0, 0, .25))
				continue
			draw_rect(Rect2(r.position + Vector2(2, 4), r.size), Color(0, 0, 0, .5))
			draw_texture_rect(UI.carta(sl.k), r, false)
			if t == "cielo":
				# prezzo dello slot
				var pc = Vector2(r.position.x + r.size.x / 2, r.position.y + r.size.y + 0)
				pass
			var ref := "fila:%s:%d" % [t, s]
			aree.append([r, ref])
			if evid.has(ref):
				Panorama._alone(self, r, evid[ref])
			if consiglio == ref:
				Panorama._alone(self, r, Color(.3, 1, .3))
			# lavoratori sulla carta
			for k in sl.lav.size():
				var w: Dictionary = sl.lav[k]
				UI.disegna_lavoratore(self, r.position + Vector2(r.size.x * (.24 + .26 * k), r.size.y * .62), r.size.y * .26, UI.LAV[w.c])
			if sl.inf >= 0:
				UI.disegna_influenza(self, r.position + Vector2(r.size.x * .78, r.size.y * .16), r.size.x * .16, UI.COLORI[v.g[sl.inf].col])
	# mazzi
	var mz: Dictionary = v.get("mazzi_n", {})
	for t in tipi:
		var n: int = mz.get(t, 0)
		var r: Rect2
		match t:
			"abitante":
				r = rett_slot(t, 0)
				r.position.x -= r.size.x + 10
			"terra":
				r = rett_slot(t, 0)
				r.position.x -= r.size.x + 10
			"cielo":
				r = rett_slot(t, 3)
				r.position.x += r.size.x + 10
			"acqua":
				r = rett_slot(t, 3)
				r.position.x += r.size.x + 10
			"ispirazione":
				continue
		if r.position.x < W_GIOCATORI or r.end.x > size.x - W_DESTRA:
			continue
		if n > 0:
			for q in mini(3, 1 + n / 12):
				draw_rect(Rect2(r.position + Vector2(q * 2, q * 2 + 3), r.size), Color(0, 0, 0, .35))
			draw_texture_rect(UI.dorso(t), r, false)
			draw_rect(r, Color(UI.ORO, .8), false, 2.0)
			UI.disegna_influenza(self, r.get_center(), r.size.x * .22, Color(.12, .08, .04), n)
			UI.scritta(self, UI.font_grasso, Vector2(r.get_center().x, r.end.y - 12), "mazzo", 15, UI.CARTA)
		aree.append([r, "mazzo:" + t])
		if evid.has("mazzo:" + t):
			Panorama._alone(self, r, evid["mazzo:" + t])

func _disegna_giocatori() -> void:
	var n: int = v.g.size()
	var top := ALTO + 6
	var h := minf(250.0, (size.y - top - 8) / n)
	for i in n:
		var g: Dictionary = v.g[i]
		var r := Rect2(8, top + i * h, W_GIOCATORI - 12, h - 8)
		var att: bool = v.att == i and not v.fine
		var col: Color = UI.COLORI[g.col]
		var st := UI.foglio(12, 0, Color(UI.CARTA, .96) if visto == i else Color(UI.CARTA2, .9), UI.ORO2 if att else Color(UI.ORO, .5), 5 if att else 2)
		draw_style_box(st, r)
		draw_rect(Rect2(r.position + Vector2(6, 6), Vector2(14, r.size.y - 12)), col)
		var f := UI.font_grasso
		var nome: String = g.nome + ("  (IA)" if g.get("ia", false) and not g.get("auto", false) else "")
		var fsz := 24
		while fsz > 15 and f.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x > r.size.x - 90:
			fsz -= 1
		draw_string(f, r.position + Vector2(30, 34), nome, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 80, fsz, UI.INCHIOSTRO)
		var pv: int = v.punti_ora[i] if v.has("punti_ora") else 0
		_scudo(r.position + Vector2(r.size.x - 40, 30), str(pv))
		var y = r.position.y + 50
		var x = r.position.x + 30
		if g.get("auto", false):
			_giocatore_automa(g, r, x, y, col, h)
			aree.append([r, "giocatore:%d" % i])
			continue
		_icona_num("argento", g.S, Vector2(x, y))
		_icona_num("provviste", g.P, Vector2(x + 62, y))
		UI.disegna_influenza(self, Vector2(x + 140, y + 14), 11, col, 0)
		draw_string(UI.font_grasso, Vector2(x + 155, y + 23), "%d" % g.inf, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, UI.INCHIOSTRO)
		# lavoratori
		var lx = x + 190
		for c in ["g", "y", "b"]:
			for k in g.lav[c]:
				UI.disegna_lavoratore(self, Vector2(lx, y + 14), 24, UI.LAV[c])
				lx += 17
		# dadi in riserva
		var dy = y + 38
		var dx = x
		var ds := minf(30.0, h * .14)
		for k in g.dadi.size():
			var d: Dictionary = g.dadi[k]
			if d.dove == "s":
				var rr := Rect2(dx, dy, ds, ds)
				UI.disegna_dado(self, rr, d.v, col)
				if i == visto or i == v.att:
					var ref := "dado:%d" % k
					if evid.has(ref) and i == v.att:
						Panorama._alone(self, rr, evid[ref])
						aree.append([rr, ref])
				dx += ds + 6
		for k in g.dadi.size():
			if g.dadi[k].dove == "r":
				draw_rect(Rect2(dx, dy, ds, ds), Color(col, .25), false, 2.0)
				dx += ds + 6
		# Diario e carte
		if h > 150:
			var yy = dy + ds + 24
			draw_string(UI.font_testo, Vector2(x, yy), "Diario: %s" % _col_diario(g.pos), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 40, 18, Color(UI.INCHIOSTRO, .85))
			draw_string(UI.font_testo, Vector2(x, yy + 24), "Terra %d · Acqua %d · Cielo %d · Migliorie %d" % [g.terra.size(), g.acqua.size(), g.cielo.size(), g.car.size()], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 40, 16, Color(UI.INCHIOSTRO, .75))
		aree.append([r, "giocatore:%d" % i])

func _giocatore_automa(g: Dictionary, r: Rect2, x: float, y: float, col: Color, h: float) -> void:
	var a: Dictionary = g.au
	draw_texture_rect(UI.icona("cometa"), Rect2(Vector2(x, y), Vector2(28, 28)), false)
	draw_string(UI.font_grasso, Vector2(x + 31, y + 23), str(a.comete), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UI.INCHIOSTRO)
	var lx = x + 80
	for c in ["g", "y", "b"]:
		for k in g.lav[c]:
			UI.disegna_lavoratore(self, Vector2(lx, y + 14), 24, UI.LAV[c])
			lx += 17
	var col_nome := {"g": "verde", "k": "nero", "b": "blu", "y": "giallo"}
	var c0: String = Motore.AU_COL[a.marc]
	draw_string(UI.font_testo, Vector2(x, y + 56), "Priorità %s · valore %d" % [col_nome[c0], Panorama._somma(a)], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 40, 17, Color(UI.INCHIOSTRO, .85))
	if h > 150:
		var yy = y + 84
		draw_string(UI.font_testo, Vector2(x, yy), "Diario: %s%s" % [_col_diario(g.pos), " · poi riposa" if _riposera(a) else ""], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 40, 17, Color(UI.INCHIOSTRO, .85))
		var n := 0
		for t in a.prese:
			n += a.prese[t].size()
		draw_string(UI.font_testo, Vector2(x, yy + 24), "Carte prese %d · Migliorie %d" % [n, a.car.size()], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 40, 16, Color(UI.INCHIOSTRO, .75))

func _riposera(a: Dictionary) -> bool:
	var rr := 0
	var bb := 0
	for k in a.scop:
		if Motore.AU_PIANI[k].col == "r":
			rr += 1
		else:
			bb += 1
	return rr >= 3 or bb >= 3

func _col_diario(pos: String) -> String:
	if pos == "S":
		return "partenza"
	var c := "ABCDEFGHIJ".find(pos.substr(0, 1)) + 1
	return "colonna %d di 10" % c

func _icona_num(ic: String, n: int, p: Vector2) -> void:
	draw_texture_rect(UI.icona(ic), Rect2(p, Vector2(28, 28)), false)
	draw_string(UI.font_grasso, p + Vector2(31, 23), str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UI.INCHIOSTRO)

func _scudo(c: Vector2, t: String) -> void:
	var pts := PackedVector2Array([c + Vector2(-20, -20), c + Vector2(20, -20), c + Vector2(20, 12), c + Vector2(0, 24), c + Vector2(-20, 12)])
	draw_colored_polygon(pts, UI.ORO)
	pts.append(pts[0])
	draw_polyline(pts, UI.INCHIOSTRO, 2, true)
	UI.scritta(self, UI.font_grasso, c + Vector2(0, -1), t, 22, UI.INCHIOSTRO, false)

func _disegna_panorama() -> void:
	var r: Rect2 = geo.pan_r
	var g: Dictionary = v.g[visto]
	var st = UI.riquadro(Color(0, 0, 0, .28), Color(UI.COLORI[g.col], .7), 2, 14, 0)
	draw_style_box(st, r)
	var tit = "Panorama di %s" % g.nome
	draw_string(UI.font_titoli, r.position + Vector2(14, 34), tit, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, UI.ORO2)
	# pulsante per ingrandire il tabellone o il panorama
	var tb := "Ingrandisci il tabellone" if fuoco == "pan" else "Ingrandisci il panorama"
	var tw := UI.font_grasso.get_string_size(tb, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 36
	var rb := Rect2(r.end.x - tw - 10, r.position.y + 8, tw, 38)
	var sb := UI.riquadro(Color(UI.NOTTE, .9) if sopra != "fuoco" else Color(UI.TURCHESE, .95), UI.ORO, 2, 10, 0)
	draw_style_box(sb, rb)
	UI.scritta(self, UI.font_grasso, rb.get_center(), tb, 20, UI.ORO2, false)
	aree.append([rb, "fuoco"])
	var ev = evid if visto == v.att else {}
	var inner = Rect2(r.position + Vector2(10, 40), r.size - Vector2(20, 46))
	if g.get("auto", false):
		geo.pan = Panorama.disegna_automa(self, g, inner, UI.COLORI[g.col], aree)
		return
	var pa = Panorama.disegna(self, g, inner, UI.COLORI[g.col], aree, ev)
	geo.pan = pa
	if consiglio.begins_with("spazio:") and pa.posti.has(consiglio.substr(7)) and visto == v.att:
		var cen: Vector2 = pa.posti[consiglio.substr(7)]
		var ds: float = pa.h * .3
		Panorama._alone(self, Rect2(cen - Vector2(ds, ds), Vector2(ds, ds) * 2), Color(.3, 1, .3), true)

func _disegna_guida() -> void:
	if zona_guida == "":
		return
	var r := zona_rect(zona_guida)
	if r.size == Vector2.ZERO:
		return
	var a := .55 + .45 * sin(_t * 4.0)
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0, 0, 0, 0)
	s.border_color = Color(1, .85, .25, a)
	s.set_border_width_all(6)
	s.set_corner_radius_all(14)
	draw_style_box(s, r.grow(6))

## Le zone che il tutorial può indicare
func zona_rect(z: String) -> Rect2:
	if geo.is_empty():
		return Rect2()
	match z:
		"tabellone": return geo.tab
		"diario": return Rect2(geo.tab.position + Vector2(geo.tab.size.x * .02, geo.tab.size.y * .17), Vector2(geo.tab.size.x * .76, geo.tab.size.y * .66))
		"gilde": return Rect2(geo.tab.position + Vector2(geo.tab.size.x * .8, 0), Vector2(geo.tab.size.x * .2, geo.tab.size.y))
		"file_su": return Rect2(W_GIOCATORI, geo.riga_su, size.x - W_GIOCATORI - W_DESTRA, geo.ch)
		"file_giu": return Rect2(W_GIOCATORI, geo.riga_giu, size.x - W_GIOCATORI - W_DESTRA, geo.ch)
		"abitanti": return Rect2(rett_slot("abitante", 0).position, rett_slot("abitante", 3).end - rett_slot("abitante", 0).position)
		"cielo": return Rect2(rett_slot("cielo", 0).position, rett_slot("cielo", 3).end - rett_slot("cielo", 0).position)
		"terra": return Rect2(rett_slot("terra", 0).position, rett_slot("terra", 3).end - rett_slot("terra", 0).position)
		"acqua": return Rect2(rett_slot("acqua", 0).position, rett_slot("acqua", 3).end - rett_slot("acqua", 0).position)
		"ispirazione": return Rect2(rett_slot("ispirazione", 0).position, rett_slot("ispirazione", 3).end - rett_slot("ispirazione", 0).position)
		"migliorie": return Rect2(geo.tab.position, Vector2(geo.tab.size.x * .73, geo.tab.size.y * .19))
		"panorama": return geo.pan_r
		"plancia": return geo.pan.plancia if geo.has("pan") else Rect2()
		"carovana":
			if geo.has("pan"):
				var b: Rect2 = geo.pan.plancia
				return Rect2(b.position + Vector2(0, b.size.y * .08), Vector2(b.size.x * .66, b.size.y * .42))
		"giocatori": return Rect2(0, ALTO, W_GIOCATORI, size.y - ALTO)
	return Rect2()

func _disegna_lente() -> void:
	if lente == "":
		return
	var t := UI.carta(lente) if not lente.begins_with("tess:") else UI.tessera(lente.substr(5))
	if t == null:
		return
	var h := minf(520.0, size.y * .5)
	var w := h * t.get_width() / t.get_height()
	var m := get_local_mouse_position()
	var p := m + Vector2(30, -h / 2)
	if p.x + w > size.x - 10:
		p.x = m.x - w - 30
	p.y = clampf(p.y, ALTO + 4, size.y - h - 8)
	draw_rect(Rect2(p + Vector2(5, 8), Vector2(w, h)), Color(0, 0, 0, .55))
	draw_texture_rect(t, Rect2(p, Vector2(w, h)), false)
	draw_rect(Rect2(p, Vector2(w, h)), UI.ORO2, false, 3)

# ================================================================ tocchi
func _ref_a(p: Vector2) -> String:
	# prima le zone evidenziate (le scelte), poi tutto il resto
	for k in range(aree.size() - 1, -1, -1):
		var a: Array = aree[k]
		if a[0].has_point(p) and evid.has(a[1]):
			return a[1]
	for k in range(aree.size() - 1, -1, -1):
		var a: Array = aree[k]
		if a[0].has_point(p):
			return a[1]
	return ""

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		var r = _ref_a(e.position)
		var l := ""
		if r.begins_with("vedi:"):
			l = r.substr(5)
		elif r.begins_with("fila:"):
			var q := r.split(":")
			l = v.fila[q[1]][int(q[2])].k
		elif r.begins_with("tess:"):
			l = r
		if l != lente:
			lente = l
			queue_redraw()
		elif lente != "":
			queue_redraw()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var r = _ref_a(e.position)
		if r == "":
			return
		if r.begins_with("giocatore:"):
			visto = int(r.substr(10))
			queue_redraw()
			tocco.emit(r)
			return
		tocco.emit(r)
		accept_event()

func _notification(w: int) -> void:
	if w == NOTIFICATION_MOUSE_EXIT and lente != "":
		lente = ""
		queue_redraw()

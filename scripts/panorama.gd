class_name Panorama
## Il panorama di un giocatore: plancia di Baghdad, Terra a sinistra, Acqua a destra, Cielo sopra, Abitanti sotto.
## Funzioni statiche: calcolano le posizioni e disegnano su qualsiasi CanvasItem.

const AR_CARTA := 638.0 / 1016.0
const AR_PLANCIA := 1100.0 / 1402.0
# spazi dado sulla plancia (frazioni dell'immagine)
const SPAZI_PLANCIA := {"C": Vector2(.072, .858), "M0": Vector2(.393, .661), "M1": Vector2(.393, .726), "M2": Vector2(.393, .792), "M3": Vector2(.393, .857), "P": Vector2(.71, .858)}
const DADO_CARTA := Vector2(.135, .89)

## Posizioni di tutto il panorama dentro r. h = altezza di una carta
static func calcola(g: Dictionary, r: Rect2) -> Dictionary:
	var nt: int = g.terra.size()
	var na: int = g.acqua.size()
	var h = r.size.y / 2.62
	var cw = h * AR_CARTA
	var hb = h / 0.415
	var bw = hb * AR_PLANCIA
	# se non c'è posto, le carte si sovrappongono
	var serve = bw + (nt + na) * cw
	var passo = cw
	if serve > r.size.x and nt + na > 0:
		passo = maxf(cw * .42, (r.size.x - bw) / (nt + na))
	var larg = bw + (nt + na) * passo + (cw - passo if nt + na > 0 else 0.0)
	if larg > r.size.x:
		larg = r.size.x
	var x0 = r.position.x + (r.size.x - larg) / 2.0
	var ys = r.position.y + h * .24          # riga del Cielo
	var yt = ys + h                          # riga di Terra e Acqua
	var bx = x0 + nt * passo
	var p := {"h": h, "cw": cw, "passo": passo, "plancia": Rect2(bx, ys - .08 * hb, bw, hb), "terra": [], "acqua": [], "cielo": [], "isp": [], "colonne": []}
	for k in nt:
		p.terra.append(Rect2(bx - (k + 1) * passo - (cw - passo), yt, cw, h))
	for k in na:
		p.acqua.append(Rect2(bx + bw + k * passo, yt, cw, h))
	# colonne per il Cielo: alternate, prima le più vicine alla plancia
	var col := []
	for k in maxi(nt, na):
		if k < nt:
			col.append(p.terra[k])
		if k < na:
			col.append(p.acqua[k])
	p.colonne = col
	for k in g.cielo.size():
		var base: Rect2 = col[k] if k < col.size() else Rect2(bx + bw + k * passo, yt, cw, h)
		p.cielo.append(Rect2(base.position.x, ys, cw, h))
	# la Stella della plancia (in alto a destra)
	p.stella = Rect2(p.plancia.position.x + .665 * bw, p.plancia.position.y + .08 * hb, .315 * bw, .42 * hb)
	return p

static func spazio_plancia(p: Dictionary, k: String) -> Vector2:
	var b: Rect2 = p.plancia
	return b.position + SPAZI_PLANCIA[k] * b.size

static func cella(p: Dictionary, col: int, riga: int) -> Rect2:
	var b: Rect2 = p.plancia
	var x := (35.0 + 100.0 * (col - 1)) / 992.0
	var y := (275.0 + 102.0 * (riga - 1)) / 1264.0
	return Rect2(b.position + Vector2(x, y) * b.size, Vector2(100.0 / 992.0, 102.0 / 1264.0) * b.size)

## Disegna il panorama. aree: lista dove aggiungere [Rect2, ref] per i tocchi. evid: ref evidenziati
static func disegna(c: CanvasItem, g: Dictionary, r: Rect2, colore: Color, aree: Array, evid: Dictionary, attivo := true) -> Dictionary:
	var p := calcola(g, r)
	var h: float = p.h
	var cw: float = p.cw
	# Ispirazioni infilate: spuntano sopra
	for x in g.isp:
		var sopra: Rect2 = p.stella if x.su == -1 else (p.cielo[x.su] if x.su < p.cielo.size() else p.stella)
		var rr := Rect2(sopra.position.x, sopra.position.y - h * .22, cw, h)
		if x.su == -1:
			rr = Rect2(sopra.position.x + (sopra.size.x - cw) / 2, sopra.position.y - h * .22, cw, h)
		_carta(c, x.k, rr)
		aree.append([Rect2(rr.position, Vector2(cw, h * .22)), "vedi:" + x.k])
	# Cielo
	for k in g.cielo.size():
		_carta(c, g.cielo[k].k, p.cielo[k])
		aree.append([p.cielo[k], "vedi:" + g.cielo[k].k])
		if evid.has("pan:c%d" % k):
			_alone(c, p.cielo[k], evid["pan:c%d" % k])
			aree.append([p.cielo[k], "pan:c%d" % k])
	# Abitanti sotto le carte (si disegnano prima, poi la carta sopra li copre in parte)
	var giu := h * .36
	for k in g.terra.size():
		if g.terra[k].ab != "":
			var rr: Rect2 = p.terra[k]
			_carta(c, g.terra[k].ab, Rect2(rr.position + Vector2(0, giu), rr.size))
			aree.append([Rect2(rr.position.x, rr.end.y, rr.size.x, giu), "vedi:" + g.terra[k].ab])
	for k in g.acqua.size():
		if g.acqua[k].ab != "":
			var rr: Rect2 = p.acqua[k]
			_carta(c, g.acqua[k].ab, Rect2(rr.position + Vector2(0, giu), rr.size))
			aree.append([Rect2(rr.position.x, rr.end.y, rr.size.x, giu), "vedi:" + g.acqua[k].ab])
	var b: Rect2 = p.plancia
	for k in ["C", "P"]:
		if g.base[k] != "":
			var cx := b.position.x + (.02 if k == "C" else .66) * b.size.x
			var rr := Rect2(cx, b.position.y + .5 * b.size.y + giu + h * .05, cw, h)
			_carta(c, g.base[k], rr)
			aree.append([Rect2(rr.position.x, b.end.y - b.size.y * .02, cw, rr.end.y - b.end.y), "vedi:" + g.base[k]])
	# plancia
	c.draw_texture_rect(UI.img("plance/plancia_%d.webp" % g.plancia), Rect2(b.position + Vector2(4, 6), b.size), false, Color(0, 0, 0, .5))
	c.draw_texture_rect(UI.img("plance/plancia_%d.webp" % g.plancia), b, false)
	c.draw_rect(Rect2(b.position, Vector2(b.size.x, 6)), colore)
	# migliorie nella carovana
	for t in g.car:
		var te: Dictionary = Motore.T.tessere[t.t]
		var w := 1
		var hh := 1
		for q in te.forma:
			w = maxi(w, q[0] + 1)
			hh = maxi(hh, q[1] + 1)
		var c0 := cella(p, t.col, t.riga)
		var rr := Rect2(c0.position, Vector2(c0.size.x * w, c0.size.y * hh)).grow(-1)
		c.draw_texture_rect(UI.tessera(t.t, t.f), rr, false)
	# celle per le Migliorie da piazzare
	for col in range(1, 7):
		for riga in range(1, 4):
			for f in 2:
				var ref := "car:%d:%d:%d" % [col, riga, f]
				if evid.has(ref):
					var c0 := cella(p, col, riga)
					_alone(c, c0, evid[ref])
					aree.append([c0, ref])
	# Terra e Acqua
	for k in g.terra.size():
		var rr: Rect2 = p.terra[k]
		_carta(c, g.terra[k].k, rr)
		aree.append([rr, "vedi:" + g.terra[k].k])
		if evid.has("pan:t%d" % k):
			_alone(c, rr, evid["pan:t%d" % k])
			aree.append([rr, "pan:t%d" % k])
	for k in g.acqua.size():
		var rr: Rect2 = p.acqua[k]
		_carta(c, g.acqua[k].k, rr)
		aree.append([rr, "vedi:" + g.acqua[k].k])
		if evid.has("pan:a%d" % k):
			_alone(c, rr, evid["pan:a%d" % k])
			aree.append([rr, "pan:a%d" % k])
	for k in ["C", "P"]:
		if evid.has("pan:" + k):
			var rr := Rect2(b.position.x + (.02 if k == "C" else .66) * b.size.x, b.position.y + .5 * b.size.y, .32 * b.size.x, .415 * b.size.y)
			_alone(c, rr, evid["pan:" + k])
			aree.append([rr, "pan:" + k])
	if evid.has("pan:c-1"):
		_alone(c, p.stella, evid["pan:c-1"])
		aree.append([p.stella, "pan:c-1"])
	# spazi dado: evidenziati e dadi piazzati
	var ds := h * .2
	var posti := {}
	for k in SPAZI_PLANCIA:
		posti[k] = spazio_plancia(p, k)
	for k in g.terra.size():
		posti["t%d" % k] = p.terra[k].position + DADO_CARTA * p.terra[k].size
	for k in g.acqua.size():
		posti["a%d" % k] = p.acqua[k].position + DADO_CARTA * p.acqua[k].size
	for k in posti:
		var cen: Vector2 = posti[k]
		var rr := Rect2(cen - Vector2(ds, ds) * .75, Vector2(ds, ds) * 1.5)
		if evid.has("spazio:" + k):
			_alone(c, rr, evid["spazio:" + k], true)
			aree.append([rr.grow(4), "spazio:" + k])
	for k in g.dadi.size():
		var d: Dictionary = g.dadi[k]
		if posti.has(d.dove):
			var cen: Vector2 = posti[d.dove]
			UI.disegna_dado(c, Rect2(cen - Vector2(ds, ds) / 2, Vector2(ds, ds)), d.v, colore)
			if evid.has("spazio:" + d.dove):
				aree.append([Rect2(cen - Vector2(ds, ds) / 2, Vector2(ds, ds)), "spazio:" + d.dove])
	p.posti = posti
	return p

static func _carta(c: CanvasItem, id: String, r: Rect2) -> void:
	c.draw_rect(Rect2(r.position + Vector2(2, 4), r.size), Color(0, 0, 0, .40))
	var t := UI.carta(id)
	if t:
		c.draw_texture_rect(t, r, false)
	c.draw_rect(r, Color(0, 0, 0, .55), false, 1.0)

## Bordo luminoso attorno a ciò che si può toccare
static func _alone(c: CanvasItem, r: Rect2, forte: Variant, tondo := false) -> void:
	var t := float(Time.get_ticks_msec() % 1400) / 1400.0
	var a := .75 + .25 * sin(t * TAU)
	var col := Color(1, .86, .3, a) if forte is bool and forte else Color(.4, 1, .8, a)
	if forte is Color:
		col = Color(forte, a)
	var s := StyleBoxFlat.new()
	s.bg_color = Color(col, .22)
	s.border_color = col
	s.set_border_width_all(5)
	s.set_corner_radius_all(int(r.size.x * .5) if tondo else 8)
	s.anti_aliasing = true
	c.draw_style_box(s, r.grow(3))

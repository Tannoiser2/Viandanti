class_name UI
## Stile dell'interfaccia: notte stellata di Baghdad, pergamena, oro e turchese, come le carte del gioco.

static var font_titoli: Font      # Aref Ruqaa, calligrafico
static var font_testo: Font       # Reem Kufi
static var font_grasso: Font      # Reem Kufi grassetto
static var font_lettura: Font     # Amiri, per i testi lunghi
static var font_lettura_b: Font
static var font_corsivo: Font
static var font_carta: Font       # Oswald, come i nomi sulle carte
static var cache := {}

const NOTTE := Color(0.075, 0.10, 0.18)
const NOTTE2 := Color(0.12, 0.17, 0.28)
const INCHIOSTRO := Color(0.17, 0.11, 0.06)
const CARTA := Color(0.96, 0.90, 0.76)
const CARTA2 := Color(0.87, 0.78, 0.60)
const ORO := Color(0.86, 0.66, 0.20)
const ORO2 := Color(0.98, 0.84, 0.42)
const TURCHESE := Color(0.13, 0.56, 0.64)
const TERRACOTTA := Color(0.66, 0.31, 0.16)
const SABBIA := Color(0.79, 0.63, 0.36)
const GRIGIO := Color(0.42, 0.40, 0.38)
const VERDE := Color(0.30, 0.60, 0.22)
const ROSSO := Color(0.72, 0.18, 0.14)
# colori dei giocatori come nel modulo: blu, rosso, giallo, viola
const COLORI := [Color(0.40, 0.80, 0.98), Color(0.86, 0.14, 0.12), Color(0.95, 0.72, 0.12), Color(0.52, 0.18, 0.66)]
const GILDA := {"k": Color(0.18, 0.18, 0.20), "y": Color(0.93, 0.74, 0.12), "b": Color(0.12, 0.55, 0.85)}
const LAV := {"g": Color(0.20, 0.66, 0.20), "y": Color(0.93, 0.83, 0.15), "b": Color(0.05, 0.55, 0.95)}

static func prepara() -> void:
	if font_titoli == null:
		font_titoli = load("res://assets/font/ArefRuqaa-Bold.ttf")
		font_testo = load("res://assets/font/ReemKufi_500.ttf")
		font_grasso = load("res://assets/font/ReemKufi_700.ttf")
		font_lettura = load("res://assets/font/Amiri-Regular.ttf")
		font_lettura_b = load("res://assets/font/Amiri-Bold.ttf")
		font_corsivo = load("res://assets/font/Amiri-Italic.ttf")
		font_carta = load("res://assets/font/Oswald_600.ttf")

static func tema() -> Theme:
	prepara()
	var t := Theme.new()
	t.default_font = font_testo
	t.default_font_size = 24
	return t

static func img(p: String) -> Texture2D:
	var q := "res://assets/img/" + p
	if not cache.has(q):
		cache[q] = load(q) if ResourceLoader.exists(q) else null
	return cache[q]

static func carta(id: String) -> Texture2D:
	return img("carte/%s.webp" % id)

static func dorso(t: String) -> Texture2D:
	return img("carte/dorso_%s.webp" % {"abitante": "abitanti", "terra": "terra", "acqua": "acqua", "cielo": "cielo", "ispirazione": "ispirazione"}.get(t, t))

static func tessera(k: String, retro := false) -> Texture2D:
	return img("tessere/%s%s.webp" % [k, "_retro" if retro else ""])

static func icona(n: String) -> Texture2D:
	return img("icone/%s.png" % n)

## Icona per un effetto del motore ("S", "I:y", "C:t"...)
static func icona_token(t: String) -> String:
	match t:
		"S": return "argento"
		"P": return "provviste"
		"J": return "diario"
		"R": return "rinnova"
		"D": return "piumeno"
		"W": return "recupera"
		"IC": return "infcarta"
		"MI": return "sposta"
		"ND": return "nuovodado"
		"I:a": return "inf_a"
		"I:y", "X:y": return "inf_y"
		"I:b", "X:b": return "inf_b"
		"I:k", "X:k": return "inf_k"
		"C:t", "Cf:t": return "c_abitante"
		"C:l": return "c_terra"
		"C:w": return "c_acqua"
		"C:s", "C:s-1", "C:s=0": return "c_cielo"
		"C:i": return "c_ispirazione"
		"C3:l", "C3:w": return "pesca3"
		"U:y", "Uf:y": return "u_terra"
		"U:b", "Uf:b": return "u_acqua"
		"U:k", "Uf:k": return "u_cielo"
		"U:g", "Uf:g": return "u_base"
		"Uf:p", "U:p", "FIN": return "u_speciale"
	return ""

static func riquadro(col: Color, bordo := Color(0, 0, 0, 0), spess := 0, raggio := 12, margine := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.border_color = bordo
	s.set_border_width_all(spess)
	s.set_corner_radius_all(raggio)
	s.set_content_margin_all(margine)
	s.anti_aliasing = true
	return s

static func foglio(raggio := 14, margine := 16, col := CARTA, bordo := ORO, spess := 3) -> StyleBoxFlat:
	var s := riquadro(col, bordo, spess, raggio, margine)
	s.shadow_color = Color(0, 0, 0, .45)
	s.shadow_size = 8
	s.shadow_offset = Vector2(2, 5)
	return s

static func testo(t: String, px := 24, col := INCHIOSTRO, f: Font = null) -> Label:
	prepara()
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", f if f != null else font_testo)
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", col)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func titolo(t: String, px := 44, col := ORO2) -> Label:
	prepara()
	var l := testo(t, px, col, font_titoli)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .6))
	l.add_theme_constant_override("shadow_offset_y", 3)
	return l

## Testo che va a capo, sempre con una larghezza minima: non si schiaccia mai in colonna
static func paragrafo(t: String, larghezza: float, px := 24, col := INCHIOSTRO, f: Font = null) -> Label:
	var l := testo(t, px, col, f)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.custom_minimum_size.x = larghezza
	l.size.x = larghezza
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

static func _colori_testo(b: Button, c: Color, spento: Color) -> void:
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, c)
	b.add_theme_color_override("font_disabled_color", spento)

static func bottone(t: String, azione: Callable, larg := 220.0, px := 28, col := TERRACOTTA) -> Button:
	prepara()
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(larg, px * 2.0)
	b.add_theme_font_override("font", font_grasso)
	b.add_theme_font_size_override("font_size", px)
	_colori_testo(b, CARTA, Color(CARTA, .5))
	b.add_theme_stylebox_override("normal", foglio(12, 8, col, ORO, 3))
	b.add_theme_stylebox_override("hover", foglio(12, 8, col.lightened(.14), ORO2, 3))
	b.add_theme_stylebox_override("pressed", foglio(12, 8, col.darkened(.2), ORO2, 3))
	b.add_theme_stylebox_override("disabled", riquadro(Color(GRIGIO, .45), Color(ORO, .3), 3, 12, 8))
	var f := riquadro(Color(1, 1, 1, 0), ORO2, 4, 14, 8)
	f.set_expand_margin_all(4)
	b.add_theme_stylebox_override("focus", f)
	b.clip_text = true
	if azione.is_valid():
		b.pressed.connect(azione)
	return b

## Pulsante chiaro, color pergamena
static func bottone_carta(t: String, azione: Callable, larg := 160.0, px := 24, acceso := false) -> Button:
	var b := bottone(t, azione, larg, px)
	_colori_testo(b, CARTA if acceso else INCHIOSTRO, Color(GRIGIO, .6))
	b.add_theme_stylebox_override("normal", foglio(10, 8, TURCHESE if acceso else CARTA, ORO, 2))
	b.add_theme_stylebox_override("hover", foglio(10, 8, TURCHESE.lightened(.15) if acceso else Color(1, .97, .88), TERRACOTTA, 3))
	b.add_theme_stylebox_override("pressed", foglio(10, 8, TURCHESE.darkened(.2) if acceso else CARTA2, TERRACOTTA, 3))
	b.add_theme_stylebox_override("disabled", riquadro(Color(CARTA, .35), Color(ORO, .2), 2, 10, 8))
	return b

## Pulsante scuro per la barra in alto
static func bottone_barra(t: String, azione: Callable, larg := 130.0) -> Button:
	var b := bottone(t, azione, larg, 21)
	b.custom_minimum_size.y = 42
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", riquadro(Color(1, 1, 1, .08), Color(ORO, .55), 2, 10, 4))
	b.add_theme_stylebox_override("hover", riquadro(TERRACOTTA, ORO2, 2, 10, 4))
	b.add_theme_stylebox_override("pressed", riquadro(TERRACOTTA.darkened(.2), ORO2, 2, 10, 4))
	return b

static func quadro(t: Texture2D, d: Vector2, copri := false) -> TextureRect:
	var r := TextureRect.new()
	r.texture = t
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if copri else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = d
	r.size = d
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

static func svuota(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

static func metti(p: Node, n: Control, r: Rect2) -> Control:
	n.position = r.position
	n.size = r.size
	p.add_child(n)
	return n

## Testo con le icone del gioco fra graffe: "Prendi {argento} e {inf_y}"
static func ricco(t: String, larg: float, px := 24, col := INCHIOSTRO, f: Font = null) -> RichTextLabel:
	prepara()
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.custom_minimum_size.x = larg
	r.size.x = larg
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_theme_font_override("normal_font", f if f else font_testo)
	r.add_theme_font_override("bold_font", font_lettura_b if f == font_lettura else font_grasso)
	r.add_theme_font_override("italics_font", font_corsivo)
	r.add_theme_font_size_override("normal_font_size", px)
	r.add_theme_font_size_override("bold_font_size", px)
	r.add_theme_font_size_override("italics_font_size", px)
	r.add_theme_color_override("default_color", col)
	r.text = con_icone(t, px)
	return r

static func con_icone(t: String, px: int) -> String:
	var re := RegEx.new()
	re.compile("\\{([a-z_0-9]+)\\}")
	var out := t
	for m in re.search_all(t):
		var n := m.get_string(1)
		if ResourceLoader.exists("res://assets/img/icone/%s.png" % n):
			out = out.replace(m.get_string(), "[img=%dx%d]res://assets/img/icone/%s.png[/img]" % [int(px * 1.35), int(px * 1.35), n])
	return out

## Disegna un dado con i puntini
static func disegna_dado(c: CanvasItem, r: Rect2, v: int, col: Color, bordo := Color(0, 0, 0, .8)) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.border_color = bordo
	s.set_border_width_all(maxi(1, int(r.size.x * .06)))
	s.set_corner_radius_all(int(r.size.x * .2))
	s.anti_aliasing = true
	s.shadow_color = Color(0, 0, 0, .4)
	s.shadow_size = int(r.size.x * .08)
	c.draw_style_box(s, r)
	var pip := Color(1, 1, 1) if col.get_luminance() < .5 else Color(.08, .06, .05)
	var p := {1: [[.5, .5]], 2: [[.27, .27], [.73, .73]], 3: [[.25, .25], [.5, .5], [.75, .75]], 4: [[.27, .27], [.73, .27], [.27, .73], [.73, .73]],
		5: [[.25, .25], [.75, .25], [.5, .5], [.25, .75], [.75, .75]], 6: [[.27, .22], [.73, .22], [.27, .5], [.73, .5], [.27, .78], [.73, .78]]}
	for q in p.get(clampi(v, 1, 6), []):
		c.draw_circle(r.position + Vector2(q[0], q[1]) * r.size, r.size.x * .095, pip)

## Disegna un lavoratore (sagoma di meeple)
static func disegna_lavoratore(c: CanvasItem, centro: Vector2, h: float, col: Color) -> void:
	var w := h * .8
	var pts := PackedVector2Array()
	var o := centro - Vector2(w / 2, h / 2)
	for q in [[.5, 0], [.68, .06], [.72, .24], [.62, .36], [1, .48], [.96, .62], [.7, .58], [.86, 1], [.56, 1], [.5, .8], [.44, 1], [.14, 1], [.3, .58], [.04, .62], [0, .48], [.38, .36], [.28, .24], [.32, .06]]:
		pts.append(o + Vector2(q[0] * w, q[1] * h))
	var ombra := PackedVector2Array()
	for p in pts:
		ombra.append(p + Vector2(2, 3))
	c.draw_colored_polygon(ombra, Color(0, 0, 0, .45))
	c.draw_colored_polygon(pts, col)
	pts.append(pts[0])
	c.draw_polyline(pts, col.darkened(.55), maxf(1.0, h * .05), true)

## Disegna un segnalino di Influenza (cilindro visto dall'alto)
static func disegna_influenza(c: CanvasItem, centro: Vector2, r: float, col: Color, n := 0) -> void:
	c.draw_circle(centro + Vector2(1.5, 3), r, Color(0, 0, 0, .45))
	c.draw_circle(centro, r, col.darkened(.35))
	c.draw_circle(centro - Vector2(0, r * .18), r * .86, col)
	if n > 0:
		prepara()
		var t := str(n)
		var fs := int(r * 1.25)
		var w := font_grasso.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var tc := Color.WHITE if col.get_luminance() < .55 else Color(.1, .07, .05)
		c.draw_string(font_grasso, centro + Vector2(-w / 2, fs * .36 - r * .18), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, tc)

## Scrive un testo centrato in un punto, con ombra
static func scritta(c: CanvasItem, f: Font, centro: Vector2, t: String, px: int, col: Color, ombra := true) -> void:
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var p := centro + Vector2(-w / 2, px * .35)
	if ombra:
		c.draw_string(f, p + Vector2(1.5, 2), t, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(0, 0, 0, .7))
	c.draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)

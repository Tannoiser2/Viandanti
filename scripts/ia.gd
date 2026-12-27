class_name IA
## Giocatori artificiali: provano le mosse su una copia del motore e scelgono quella che rende di più.
## Livelli: 1 principiante, 2 viandante esperto, 3 maestro cartografo.

const ORDINE_POOL := ["W", "IC", "MI", "D", "C:t", "Cf:t", "C:l", "C:w", "C3:l", "C3:w", "C:s", "C:s-1", "C:s=0", "C:i", "U:y", "U:b", "U:k", "U:g", "Uf:y", "Uf:b", "Uf:k", "Uf:g", "Uf:p", "U:p", "FIN", "I:a", "J", "R"]

## Sceglie l'opzione per la domanda in corso del giocatore i
static func scegli(m: Motore, i: int) -> int:
	var p: Dictionary = m.S.g[i].pend
	var liv: int = m.S.g[i].get("liv", 2)
	var n: int = p.opz.size()
	if n <= 1:
		return 0
	if p.k == "turno":
		return _scegli_turno(m, i, liv)
	if p.k in ["gruppo", "carta", "tessera", "posto_tessera", "diario", "pesca", "ispira", "infila", "finale"]:
		return _scegli_profondo(m, i, p, liv)
	return rapida(m, i, p)

## La mossa del turno: ogni mossa viene giocata fino in fondo su una copia
static func _scegli_turno(m: Motore, i: int, liv: int) -> int:
	var p: Dictionary = m.S.g[i].pend
	var punti := []
	for k in p.opz.size():
		var c := m.copia()
		c.rispondi(i, k)
		_completa(c, i)
		var v := valore(c, i)
		# riposare con molti dadi in riserva spreca il turno
		if p.opz[k].m == "riposo":
			var ris := m.riserva_dadi(i).size()
			var lav: int = m.S.g[i].lav.g + m.S.g[i].lav.y + m.S.g[i].lav.b
			if ris >= 2:
				v -= 4.0 * ris
			if lav > 0 and ris > 0:
				v -= 2.0
		punti.append(v)
	return _con_rumore(punti, liv)

static func _scegli_profondo(m: Motore, i: int, p: Dictionary, liv: int) -> int:
	var punti := []
	for k in p.opz.size():
		var c := m.copia()
		c.rispondi(i, k)
		_completa(c, i)
		punti.append(valore(c, i))
	return _con_rumore(punti, liv)

static func _con_rumore(punti: Array, liv: int) -> int:
	var rumore: float = [0.0, 6.0, 1.5, 0.0][clampi(liv, 0, 3)]
	var best := 0
	var bv := -INF
	for k in punti.size():
		var v: float = punti[k] + randf() * rumore
		if v > bv:
			bv = v
			best = k
	return best

## Finisce il turno corrente sulla copia con scelte rapide
static func _completa(c: Motore, i: int) -> void:
	var giri := 0
	while not c.S.fine and giri < 60:
		giri += 1
		var g: Dictionary = c.S.g[c.S.att]
		if c.S.att != i or g.pend == null or g.pend.k == "turno":
			return
		var p: Dictionary = g.pend
		var k := rapida(c, i, p)
		if p.k in ["carta", "tessera", "posto_tessera", "diario", "gruppo", "pesca", "ispira", "infila", "finale"] and p.opz.size() > 1:
			k = _un_passo(c, i, p)
		c.rispondi(c.S.att, k)

## Guarda un passo avanti: applica l'opzione e valuta subito
static func _un_passo(m: Motore, i: int, p: Dictionary) -> int:
	var best := 0
	var bv := -INF
	for k in p.opz.size():
		var c := m.copia()
		c.rispondi(i, k)
		# risolve senza pensare le domande semplici che seguono
		var giri := 0
		while not c.S.fine and giri < 12:
			giri += 1
			var g: Dictionary = c.S.g[c.S.att]
			if c.S.att != i or g.pend == null or g.pend.k == "turno":
				break
			if g.pend.k in ["carta", "tessera", "posto_tessera", "diario", "gruppo", "pesca", "ispira", "infila", "finale"]:
				break
			c.rispondi(i, rapida(c, i, g.pend))
		var v := valore(c, i)
		if v > bv:
			bv = v
			best = k
	return best

## Scelte veloci senza copie
static func rapida(m: Motore, i: int, p: Dictionary) -> int:
	var o: Array = p.opz
	var S := m.S
	var g: Dictionary = S.g[i]
	match p.k:
		"pool":
			var best := o.size() - 1
			var bp := 999
			for k in o.size():
				if o[k].get("fine", false):
					continue
				var it: Dictionary = S.pila[-1].items[o[k].it] if not S.pila.is_empty() and S.pila[-1].has("items") and o[k].it < S.pila[-1].items.size() else {}
				var tok: String = it.get("tok", "ab")
				var pr := ORDINE_POOL.find(tok)
				if pr < 0:
					pr = 5
				if pr < bp:
					bp = pr
					best = k
			return best
		"gilda":
			# dove si può vincere la maggioranza, o dove serve spendere
			var best := 0
			var bv := -INF
			for k in o.size():
				var gl: String = o[k].gl
				var mio: int = S.gilde[gl][i]
				var altri := 0
				for j in S.n:
					if j != i:
						altri = maxi(altri, S.gilde[gl][j])
				var v := 0.0
				if mio <= altri and mio + 1 >= altri:
					v += 3.0
				if gl == "k":
					v += 1.2
				v -= absf(mio - altri) * 0.2
				v += randf() * 0.3
				if v > bv:
					bv = v
					best = k
			return best
		"infcarta":
			# su una carta che serve agli altri (ci pagheranno) o che si vuole prendere
			var best := o.size() - 1
			var bv := -INF
			for k in o.size():
				if o[k].fila == "":
					continue
				var v: float = {"cielo": 1.0, "abitante": 1.5, "terra": 2.0, "acqua": 2.0, "ispirazione": 1.0}[o[k].fila] + randf()
				if v > bv:
					bv = v
					best = k
			return best
		"sposta":
			var best := o.size() - 1
			var bv := 0.5
			for k in o.size():
				if o[k].a == "":
					continue
				var v := _valore_gilda(m, i, o[k].b, 1) - _valore_gilda(m, i, o[k].a, -1)
				if v > bv:
					bv = v
					best = k
			return best
		"rinnova":
			# riprende il dado da uno spazio buono, altrimenti rilancia un dado basso
			for k in o.size():
				if o[k].d >= 0 and g.dadi[o[k].d].dove != "s":
					return k
			return o.size() - 1
		"modifica":
			return o.size() - 1 if randf() < 0.3 else 0
		"recupera":
			for k in o.size():
				if o[k].fila != "" and not (o[k].get("t", "").contains("Influenza")):
					return k
			return 0
		"rilancio":
			var ris := m.riserva_dadi(i)
			var basso := false
			for d in ris:
				if g.dadi[d].v in [2, 3, 4, 5]:
					basso = true
			return 1 if basso else 0
		"paga":
			# paga con l'argento se ne ha abbastanza, altrimenti con l'Influenza
			for k in o.size():
				if o[k].has("c") and o[k].c.has("S") and g.S >= 6:
					return k
			return o.size() - 1
		"sposta_da":
			return 0
		"nero":
			return 0
	return 0

## Quanto manca ai requisiti del prossimo passo del Diario (credito parziale)
static func _verso_diario(m: Motore, i: int) -> float:
	var g: Dictionary = m.S.g[i]
	var best := 0.0
	for a in Motore.T.archi:
		if a.da != g.pos:
			continue
		var r = a.req
		var q := 1.0
		if r != null:
			var rs: String = r
			if rs.begins_with("spendi:"):
				var tot := 0.0
				var ho := 0.0
				for c in rs.substr(7):
					tot += 1.0
					ho += minf(1.0, m.S.gilde[c][i])
				q = ho / tot
			else:
				var pz := rs.substr(2).rsplit(":", true, 1)
				q = minf(1.0, float(m.quanti(i, pz[0])) / float(int(pz[1])))
		best = maxf(best, q)
	return best * 5.0

static func _valore_gilda(m: Motore, i: int, gl: String, d: int) -> float:
	var S := m.S
	var mio: int = S.gilde[gl][i] + d
	var altri := 0
	for j in S.n:
		if j != i:
			altri = maxi(altri, S.gilde[gl][j])
	var v := 0.0
	if mio > altri:
		v += 3.0
	v += 0.3 * mio
	return v

## Quanto vale la posizione del giocatore i
static func valore(m: Motore, i: int) -> float:
	var S := m.S
	var g: Dictionary = S.g[i]
	var p := m.conta(i)
	if S.fine:
		var mio: float = p.tot
		var altri := 0.0
		for j in S.n:
			if j != i:
				altri = maxf(altri, m.conta(j).tot)
		return mio - altri * 0.3 + 100.0
	var v: float = p.tot
	var finale: bool = S.ultimi >= 0
	var col := "SABCDEFGHIJ".find(g.pos.substr(0, 1))
	# in vista della fine le risorse contano meno, ma la valutazione non deve avere salti
	var peso := 0.5 if finale else 1.0
	if g.pos.begins_with("J"):
		var mio_ora: float = p.tot
		var altri_ora := 0.0
		for j in S.n:
			if j != i:
				altri_ora = maxf(altri_ora, m.conta(j).tot)
		v += 4.0 + clampf(mio_ora - altri_ora, -10, 10) * 0.4
	if true:
		v += minf(g.S, 6) * 0.5 + maxf(0, minf(g.S, 14) - 6) * 0.15 + minf(g.P, 6) * 0.45 + maxf(0, minf(g.P, 12) - 6) * 0.12
		v += col * 4.0
		v += _verso_diario(m, i)
		v += (g.lav.g + g.lav.y + g.lav.b) * 1.1
		v += m.riserva_dadi(i).size() * 0.8
		for d in g.dadi:
			if d.dove == "r":
				v -= 0.2
		v += minf(g.inf, 4) * 0.15
		# motore: spazi dado, abitanti, panorami
		for e in g.terra:
			var c: Dictionary = Motore.C[e.k]
			v += 1.6 if c.has("az") else 1.4
			if e.ab != "":
				v += 1.0
		for e in g.acqua:
			var c: Dictionary = Motore.C[e.k]
			v += 1.3 if c.has("az") else 0.6
			if e.ab != "":
				v += 1.0
		if g.base.C != "":
			v += 1.0
		if g.base.P != "":
			v += 1.0
		# carovana: risorse per ogni faccia del dado
		for f in range(1, 7):
			var cv := m.carovana(i, f)
			v += cv.a.size() * 0.35 + (cv.sc.S + cv.sc.P) * 0.3 + (0.2 if cv.piu or cv.meno else 0.0)
		v += maxi(0, m.posti_cielo(i)) * 0.3
		v += m.posti_isp(i).size() * 0.15
		# Ispirazioni non ancora raggiunte: metà del valore se ci si è vicini
		for x in g.isp:
			var c: Dictionary = Motore.C[x.k]
			if not m.obiettivo_ok(i, x.k):
				var q := float(m.quanti(i, c.obiettivo if c.obiettivo != "u:gk" else "u:g")) / float(c.n)
				v += 2.0 * q
		# percorsi del Diario aperti
		v += m.archi_possibili(i).size() * 0.6
	return v

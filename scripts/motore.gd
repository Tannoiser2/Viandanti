class_name Motore
extends RefCounted
## Tutte le regole di Viandanti a Sud del Tigri. Non sa niente di grafica:
## tiene lo stato in S, chiede le decisioni con "pend" e le riceve con rispondi().

const COLORI_GIOCATORE := ["Blu", "Rosso", "Giallo", "Viola"]
const NOMI_GILDA := {"k": "Scienza", "y": "Commercio", "b": "Esplorazione"}
const COLORE_GILDA := {"k": "nera", "y": "gialla", "b": "blu"}
const TAG_NOME := {"citta": "Città", "vista": "Panorama", "porto": "Porto", "mare": "Mare aperto", "osservatorio": "Osservatorio", "biblioteca": "Biblioteca",
	"stelle": "Stelle", "pianeta": "Pianeta", "sole": "Sole", "luna": "Luna", "cometa": "Cometa"}
const PRIMARI := ["citta", "vista", "porto", "mare"]
const SERIE_PV := [0, 0, 2, 3, 5, 8, 12, 16]
const COSTO_CIELO := [3, 4, 4, 5]
const FILE := ["abitante", "terra", "acqua", "cielo", "ispirazione"]
const LAV_FILA := {"abitante": "g", "terra": "gy", "acqua": "gb", "ispirazione": "gyb", "cielo": ""}
const NOME_LAV := {"g": "verde", "y": "giallo", "b": "blu"}
# partenza secondo l'ordine di turno: [provviste, argento, gilde]
const PARTENZA := [[2, 3, ["b"]], [2, 3, ["b", "y"]], [2, 3, ["b", "y", "k"]], [3, 3, ["b", "y", "k"]]]
# spazi dado della plancia
const BASE := {
	"C": {"req": ["cammello"], "cost": ["P", "P"], "opz": [["C:l", "S"]], "nome": "Città di Baghdad"},
	"M0": {"req": ["telescopio"], "cost": [], "opz": [["C:s"], ["U:k"]], "nome": "Osservatorio"},
	"M1": {"req": ["piccione"], "cost": [], "opz": [["J"], ["W", "I:a"]], "nome": "Biblioteca"},
	"M2": {"req": [], "cost": [], "opz": [["C:t"], ["P", "P"]], "nome": "Bazar"},
	"M3": {"req": [], "cost": [], "opz": [["U:g"], ["S", "S"]], "nome": "Laboratorio"},
	"P": {"req": ["nave"], "cost": ["P", "P"], "opz": [["C:w"]], "nome": "Porto di Baghdad"},
}
const PORTO_BASE_DX := {"1": "I:y", "2": "S", "3": "P", "4": "IC"}

static var C := {}          # carte per id
static var T := {}          # tabellone
static var ORDINE := []     # id di tutte le carte

var S := {}
var vede := true            # false nelle simulazioni dell'IA: niente diario

# ================================================================ dati
static func carica() -> void:
	if not C.is_empty():
		return
	for c in intero(JSON.parse_string(FileAccess.get_file_as_string("res://assets/dati/carte.json"))):
		C[c.id] = c
		ORDINE.append(c.id)
	T = intero(JSON.parse_string(FileAccess.get_file_as_string("res://assets/dati/tabellone.json")))

static func intero(x: Variant) -> Variant:
	if x is float and x == floorf(x):
		return int(x)
	if x is Array:
		return x.map(func(y): return intero(y))
	if x is Dictionary:
		var d := {}
		for k in x:
			d[k] = intero(x[k])
		return d
	return x

func copia() -> Motore:
	var m := Motore.new()
	var lg: Array = S.log
	var st: Array = S.storia
	S.log = []
	S.storia = []
	m.S = S.duplicate(true)
	S.log = lg
	S.storia = st
	m.vede = false
	return m

# ================================================================ preparazione
## gg: [{nome, uid, ia, liv}] nell'ordine di turno. op: {promo: bool, fisso: {...} per il tutorial}
func nuova(gg: Array, op := {}) -> void:
	carica()
	var n := gg.size()
	S = {"n": n, "att": 0, "turno": 1, "giro": 1, "log": [], "storia": [], "nd": 0, "ev": 0, "fine": false, "ultimi": -1, "fine_da": -1,
		"mazzi": {}, "fila": {}, "migl": {}, "diario": {}, "verdi": [true, true, true, true], "pila": [], "gilde": {"k": [], "y": [], "b": []},
		"ct": {}, "punti": [], "classifica": [], "ult": {}, "promo": op.get("promo", true), "giocate": 0, "g": [], "au_turno": -1}
	var mazzi := {"abitante": [], "terra": [], "acqua": [], "cielo": [], "ispirazione": []}
	for id in ORDINE:
		var c: Dictionary = C[id]
		if c.get("promo", false) and not S.promo:
			continue
		mazzi[c.tipo].append(id)
	var fisso: Dictionary = op.get("fisso", {})
	for t in mazzi:
		mazzi[t].shuffle()
		if fisso.has(t):
			var d: Array = fisso[t]
			mazzi[t] = d + mazzi[t].filter(func(x): return not d.has(x))
		S.fila[t] = []
		for s in 4:
			S.fila[t].append(_slot(mazzi[t].pop_front()))
	S.mazzi = mazzi
	# migliorie: una per giocatore di ogni tessera verde, nera, gialla e blu; le rosa una sola
	for k in T.tessere:
		S.migl[k] = 1 if T.tessere[k].c == "p" else n
	# tessere del Diario a caso sugli spazi vuoti
	var dt := range(10)
	dt.shuffle()
	if fisso.has("diario"):
		dt = fisso.diario
	var j := 0
	for id in T.nodi:
		if T.nodi[id].eff is String:
			S.diario[id] = dt[j]
			j += 1
	var plance := [0, 1, 2, 3]
	plance.shuffle()
	for i in n:
		var d := {"nome": "", "uid": "", "ia": false, "liv": 2, "volto": 0}
		d.merge(gg[i], true)
		var p: Array = PARTENZA[i]
		d.merge({"col": i, "plancia": plance[i] if not fisso.has("plance") else fisso.plance[i], "S": p[1], "P": p[0], "inf": 15, "lav": {"g": 0, "y": 1, "b": 1},
			"dadi": [], "pos": "S", "terra": [], "acqua": [], "cielo": [], "isp": [], "car": [], "base": {"C": "", "P": ""}, "uso": {}, "pend": null,
			"nero": false, "giallo": false, "blu": false}, true)
		for k in 5:
			d.dadi.append({"v": randi_range(1, 6), "dove": "s" if k < 3 else "r"})
		if fisso.has("dadi"):
			for k in 3:
				d.dadi[k].v = fisso.dadi[i][k]
		S.g.append(d)
		for gl in "kyb":
			S.gilde[gl].append(0)
		for gl in p[2]:
			S.gilde[gl][i] += 1
			d.inf -= 1
		if d.get("auto", false):
			_au_nuovo(i)
	S.att = 0
	nota("Si parte da Baghdad. Comincia %s." % S.g[0].nome)
	_foto("inizio")
	_inizio_turno()

func _slot(id: Variant) -> Dictionary:
	return {"k": id if id != null else "", "lav": [], "inf": -1}

func nota(t: String) -> void:
	if vede:
		S.log.append([S.giro, S.att, t])

func _foto(cosa: String) -> void:
	if not vede:
		return
	var gg := []
	for g in S.g:
		gg.append([g.pos, g.terra.size(), g.acqua.size(), g.cielo.size(), g.car.size(), conta(S.g.find(g)).tot])
	S.storia.append([cosa, S.att, S.giro, gg])

# ================================================================ domande
func g_(i: int) -> Dictionary:
	return S.g[i]

static func carta(id: String) -> Dictionary:
	return C.get(id, {})

## Conteggio dei tag di un giocatore (carte, plancia, tessere rosa)
func tag(i: int) -> Dictionary:
	var g: Dictionary = S.g[i]
	var t := {"citta": 1, "vista": 0, "porto": 1, "mare": 0, "osservatorio": 1, "biblioteca": 1, "stelle": 1, "pianeta": 0, "sole": 0, "luna": 0, "cometa": 0}
	for lista in [g.terra, g.acqua, g.cielo]:
		for e in lista:
			for x in C[e.k].tag:
				t[x] += 1
	for p in g.car:
		for x in T.tessere[p.t].get("tag", []):
			t[x] += 1
	return t

func quanti(i: int, cosa: String) -> int:
	var g: Dictionary = S.g[i]
	if cosa.begins_with("k:"):
		match cosa.substr(2):
			"abitante":
				var n := 1
				for e in g.terra + g.acqua:
					if e.ab != "":
						n += 1
				if g.base.C != "":
					n += 1
				if g.base.P != "":
					n += 1
				return n
			"terra": return g.terra.size() + 1
			"acqua": return g.acqua.size() + 1
			"cielo": return g.cielo.size() + 1
			"ispirazione": return g.isp.size()
			"miglioria": return g.car.size()
	if cosa.begins_with("u:"):
		var c := cosa.substr(2)
		var n := 0
		for p in g.car:
			if c == "tutte" or T.tessere[p.t].c == c:
				n += 1
		return n
	if cosa == "sl":
		var t := tag(i)
		return t.sole + t.luna
	if cosa == "argento":
		return g.S
	if cosa == "provviste":
		return g.P
	if cosa == "influenza":
		return S.gilde.k[i] + S.gilde.y[i] + S.gilde.b[i]
	return tag(i).get(cosa, 0)

func _entry(i: int, dove: String) -> Variant:
	var g: Dictionary = S.g[i]
	if dove.begins_with("t"):
		var k := int(dove.substr(1))
		return g.terra[k] if k < g.terra.size() else null
	if dove.begins_with("a"):
		var k := int(dove.substr(1))
		return g.acqua[k] if k < g.acqua.size() else null
	return null

## Le risorse della carovana per un valore del dado
func carovana(i: int, v: int) -> Dictionary:
	var g: Dictionary = S.g[i]
	var r := {"a": [], "sc": {"S": 0, "P": 0}, "piu": false, "meno": false, "v": 0}
	if v == 1:
		r.a.append("cammello")
	if v == 6:
		r.a.append("telescopio")
	for p in g.car:
		var te: Dictionary = T.tessere[p.t]
		var celle: Array = te.r if p.f and te.has("r") else te.f
		for c in te.forma.size():
			if p.col + te.forma[c][0] != v:
				continue
			for s in celle[c]:
				if s.begins_with("a:"):
					r.a.append(s.substr(2))
				elif s.begins_with("sc:"):
					r.sc[s.substr(3)] += 1
				elif s == "+":
					r.piu = true
				elif s == "-":
					r.meno = true
				elif s == "+-":
					r.piu = true
					r.meno = true
	return r

## Valori raggiungibili con le frecce della carovana (si concatenano, non si sommano)
func raggiungibili(i: int, v: int) -> Array:
	var vis := [v]
	var coda := [v]
	while not coda.is_empty():
		var x: int = coda.pop_front()
		var c := carovana(i, x)
		for y in ([x + 1] if c.piu else []) + ([x - 1] if c.meno else []):
			if y >= 1 and y <= 6 and not vis.has(y):
				vis.append(y)
				coda.append(y)
	return vis

## Spazi dado del giocatore: {chiave: {req, cost, opz, nome, ab}}
func spazi(i: int) -> Dictionary:
	var g: Dictionary = S.g[i]
	var r := {}
	for k in BASE:
		var d: Dictionary = BASE[k].duplicate(true)
		d.ab = g.base[k] if k in ["C", "P"] else ""
		r[k] = d
	for k in g.terra.size():
		var e: Dictionary = g.terra[k]
		if C[e.k].has("az"):
			var d: Dictionary = C[e.k].az.duplicate(true)
			d.nome = "Città"
			d.ab = e.ab
			d.nuovo = e.t == S.turno
			r["t%d" % k] = d
	for k in g.acqua.size():
		var e: Dictionary = g.acqua[k]
		if C[e.k].has("az"):
			var d: Dictionary = C[e.k].az.duplicate(true)
			d.nome = "Porto"
			d.ab = e.ab
			d.nuovo = e.t == S.turno
			r["a%d" % k] = d
	return r

func dado_su(i: int, sp: String) -> int:
	var g: Dictionary = S.g[i]
	for k in g.dadi.size():
		if g.dadi[k].dove == sp:
			return k
	return -1

func riserva_dadi(i: int) -> Array:
	var r := []
	var g: Dictionary = S.g[i]
	for k in g.dadi.size():
		if g.dadi[k].dove == "s":
			r.append(k)
	return r

func posti_cielo(i: int) -> int:
	var g: Dictionary = S.g[i]
	return g.terra.size() + g.acqua.size() - g.cielo.size()

## Carte Cielo (e la Stella della plancia, -1) senza Ispirazione
func posti_isp(i: int) -> Array:
	var g: Dictionary = S.g[i]
	var r := []
	var usati: Array = g.isp.map(func(x): return x.su)
	if not usati.has(-1):
		r.append(-1)
	for k in g.cielo.size():
		if not usati.has(k):
			r.append(k)
	return r

## Carte dove si può infilare un Abitante
func posti_ab(i: int, id: String) -> Array:
	var g: Dictionary = S.g[i]
	var su: Array = C[id].su
	var r := []
	if g.base.C == "" and su.has("citta"):
		r.append("C")
	if g.base.P == "" and su.has("porto"):
		r.append("P")
	for k in g.terra.size():
		var e: Dictionary = g.terra[k]
		if e.ab == "" and C[e.k].tag.any(func(x): return su.has(x)):
			r.append("t%d" % k)
	for k in g.acqua.size():
		var e: Dictionary = g.acqua[k]
		if e.ab == "" and C[e.k].tag.any(func(x): return su.has(x)):
			r.append("a%d" % k)
	return r

# ================================================================ tessere della carovana
func celle_occupate(i: int) -> Dictionary:
	var occ := {}
	for p in S.g[i].car:
		var te: Dictionary = T.tessere[p.t]
		for c in te.forma:
			occ["%d_%d" % [p.col + c[0], p.riga + c[1]]] = true
	return occ

static func cella_valida(col: int, riga: int) -> bool:
	if col < 1 or col > 6 or riga < 1 or riga > 3:
		return false
	if riga == 1 and (col == 1 or col == 6):
		return false
	return true

## Posizioni dove sta una tessera: [{col, riga, f}]
func posti_tessera(i: int, t: String) -> Array:
	var te: Dictionary = T.tessere[t]
	var occ := celle_occupate(i)
	var r := []
	for f in ([false, true] if te.has("r") else [false]):
		for riga in range(1, 4):
			for col in range(1, 7):
				var ok := true
				for c in te.forma:
					var x: int = col + c[0]
					var y: int = riga + c[1]
					if not cella_valida(x, y) or occ.has("%d_%d" % [x, y]):
						ok = false
						break
				if ok:
					r.append({"col": col, "riga": riga, "f": f})
	return r

func stampato(i: int, col: int, riga: int) -> String:
	var pl: Dictionary = T.plance[S.g[i].plancia]
	var rr: Dictionary = pl.get("r%d" % riga, {})
	return rr.get(str(col), "")

# ================================================================ influenza sulle carte
func _pagabile_inf(i: int, slot: Dictionary) -> bool:
	if slot.inf < 0 or slot.inf == i:
		return true
	return S.g[i].S + S.g[i].P > 0

## Paga 1 Argento o Provvista al proprietario dell'Influenza (prima l'argento se ne ha di più)
func _paga_inf(i: int, slot: Dictionary) -> void:
	if slot.inf < 0 or slot.inf == i:
		return
	var g: Dictionary = S.g[i]
	var o: Dictionary = S.g[slot.inf]
	if automa(slot.inf):
		var x := "S" if g.S >= g.P and g.S > 0 else "P"
		if g[x] > 0:
			g[x] -= 1
			_au_muovi(slot.inf, 1)
			nota("%s paga 1 %s a %s per la sua Influenza." % [g.nome, "Argento" if x == "S" else "Provvista", o.nome])
		return
	if g.S >= g.P and g.S > 0:
		g.S -= 1
		o.S += 1
		nota("%s paga 1 Argento a %s per la sua Influenza." % [g.nome, o.nome])
	elif g.P > 0:
		g.P -= 1
		o.P += 1
		nota("%s paga 1 Provvista a %s per la sua Influenza." % [g.nome, o.nome])

# ================================================================ il turno
func _inizio_turno() -> void:
	if automa(S.att):
		_au_turno(S.att)
		return
	var g: Dictionary = S.g[S.att]
	g.nero = false
	g.giallo = false
	g.blu = false
	S.ct = {"sconto": {"S": 0, "P": 0}, "messo": "", "fatto": false}
	S.pila = []
	_chiedi_turno()

func _chiedi_turno() -> void:
	var i: int = S.att
	var opz := opzioni_turno(i)
	_chiedi(i, "turno", opz)

## Le mosse possibili all'inizio del turno
func opzioni_turno(i: int) -> Array:
	var g: Dictionary = S.g[i]
	var r := []
	# dadi
	var sp := spazi(i)
	var ris := riserva_dadi(i)
	for k in sp:
		if dado_su(i, k) >= 0 or sp[k].get("nuovo", false):
			continue
		var visti := {}
		for d in ris:
			var v0: int = g.dadi[d].v
			if visti.has(v0):
				continue
			visti[v0] = true
			var miglior := {}
			for o in _modi_dado(i, v0, sp[k]):
				if miglior.is_empty() or o.peso < miglior.peso:
					miglior = o
			if miglior.is_empty():
				continue
			var e := {"m": "dado", "sp": k, "dado": d, "v": miglior.v, "giallo": miglior.giallo, "blu": miglior.blu}
			var extra := []
			if miglior.giallo:
				extra.append("spendi 1 Influenza gialla")
			if miglior.blu:
				extra.append("spendi 1 Influenza blu per la nave")
			e.t = "Dado %d%s su %s%s" % [v0, (" (diventa %d)" % miglior.v) if miglior.v != v0 else "", sp[k].nome, (": " + " e ".join(extra)) if not extra.is_empty() else ""]
			e.ref = "spazio:%s" % k
			r.append(e)
	# lavoratori
	for t in ["abitante", "terra", "acqua", "ispirazione"]:
		for s in 4:
			var sl: Dictionary = S.fila[t][s]
			if sl.k == "":
				continue
			for c in LAV_FILA[t]:
				if g.lav[c] <= 0:
					continue
				if sl.lav.any(func(x): return x.c == c):
					continue
				if not _pagabile_inf(i, sl):
					continue
				var az: Array = T.slot[t][s].az
				if not _azione_possibile(i, az, t):
					continue
				r.append({"m": "lav", "fila": t, "s": s, "c": c, "t": "Lavoratore %s: %s" % [NOME_LAV[c], testo_effetti(az)], "ref": "fila:%s:%d" % [t, s]})
	r.append({"m": "riposo", "t": "Riposa" + (" (attivi i poteri di Riposo)" if ris.size() <= 1 else " (con %d dadi in riserva i poteri di Riposo non si attivano)" % ris.size()), "ref": "riposo"})
	return r

## Modi di mettere un dado di valore v su uno spazio: [{v, giallo, blu, peso}]
func _modi_dado(i: int, v: int, sp: Dictionary) -> Array:
	var g: Dictionary = S.g[i]
	var res := []
	var valori := {}
	for x in raggiungibili(i, v):
		valori[x] = false
	if S.gilde.y[i] > 0:
		var extra := []
		for x in valori.keys():
			for dlt in [-2, -1, 1, 2]:
				extra.append(x + dlt)
		for dlt in [-2, -1, 1, 2]:
			for x in raggiungibili(i, clampi(v + dlt, 1, 6)):
				extra.append(x)
		for x in extra:
			if x >= 1 and x <= 6 and not valori.has(x):
				valori[x] = true
	var abil: Array = []
	if sp.ab != "" and C[sp.ab].banda == "dado":
		abil = C[sp.ab].get("asset", [])
	for x in valori:
		var cv := carovana(i, x)
		var hanno: Array = cv.a + abil
		var manca := _mancanti(sp.req, hanno)
		var blu := false
		if manca.size() == 1 and manca[0] == "nave" and S.gilde.b[i] > 0:
			blu = true
			manca = []
		if manca.is_empty():
			var peso: int = (3 if valori[x] else 0) + (3 if blu else 0) - cv.sc.S - cv.sc.P
			res.append({"v": x, "giallo": valori[x], "blu": blu, "peso": peso})
	return res

static func _mancanti(req: Array, hanno: Array) -> Array:
	var h := hanno.duplicate()
	var m := []
	for a in req:
		if h.has(a):
			h.erase(a)
		elif h.has("jolly"):
			h.erase("jolly")
		else:
			m.append(a)
	return m

## Un lavoratore si può mettere solo se almeno una parte dell'azione si può fare
func _azione_possibile(i: int, az: Array, fila: String) -> bool:
	if az.has("PP3") and S.g[i].P < 3:
		return false
	for t in az:
		if _token_possibile(i, t, az):
			return true
	return false

func _token_possibile(i: int, t: String, az: Array = []) -> bool:
	var g: Dictionary = S.g[i]
	match t:
		"S", "P", "I:a", "I:y", "I:b", "I:k":
			return true
		"J":
			return not archi_possibili(i).is_empty()
		"PP3":
			return false
		"C3:l", "C3:w":
			return S.mazzi["terra" if t == "C3:l" else "acqua"].size() > 0
		"U:y", "U:b", "U:k", "U:g", "Uf:g":
			return not tessere_prendibili(i, t.substr(t.length() - 1), t.begins_with("Uf")).is_empty()
		"C:t":
			return not carte_prendibili(i, "abitante", false).is_empty()
		"C:s-1":
			return not carte_prendibili(i, "cielo", false, 1).is_empty()
		"R":
			return true
		"D":
			return not riserva_dadi(i).is_empty()
		"W":
			return not lavoratori_ritirabili(i).is_empty()
	return true

# ================================================================ risposte
## Il giocatore i risponde alla domanda in corso con la scelta n
func rispondi(i: int, n: int) -> bool:
	if S.fine:
		return false
	var g: Dictionary = S.g[i]
	if g.pend == null:
		return false
	var p: Dictionary = g.pend
	if n < 0 or n >= p.opz.size():
		return false
	var o: Dictionary = p.opz[n]
	g.pend = null
	S.ev += 1
	match p.k:
		"turno":
			_esegui_turno(i, o)
		"nega":
			_au_risposta(i, o)
		_:
			_risposta_pila(i, p, o)
	_avanza()
	return true

func _chiedi(i: int, k: String, opz: Array, dati := {}) -> void:
	S.nd += 1
	var p := {"k": k, "nd": S.nd, "opz": opz}
	p.merge(dati)
	S.g[i].pend = p

func _esegui_turno(i: int, o: Dictionary) -> void:
	var g: Dictionary = S.g[i]
	match o.m:
		"dado":
			_metti_dado(i, o)
		"lav":
			_metti_lav(i, o)
		"riposo":
			_riposa(i)

func _metti_dado(i: int, o: Dictionary) -> void:
	var g: Dictionary = S.g[i]
	var d: Dictionary = g.dadi[o.dado]
	var prima: int = d.v
	if o.giallo:
		S.gilde.y[i] -= 1
		g.inf += 1
		g.giallo = true
	if o.blu:
		S.gilde.b[i] -= 1
		g.inf += 1
		g.blu = true
	d.v = o.v
	d.dove = o.sp
	var sp: Dictionary = spazi(i)[o.sp]
	var cv := carovana(i, o.v)
	S.ct.sconto = cv.sc.duplicate()
	S.ct.messo = "dado"
	S.ct.spazio = o.sp
	nota("%s mette un dado %s su %s." % [g.nome, str(o.v) if prima == o.v else "%d (era %d)" % [o.v, prima], sp.nome])
	S.ult = {"tipo": "dado", "g": i, "sp": o.sp}
	# abilità dell'Abitante sotto la carta (banda marrone)
	var extra := []
	if sp.ab != "" and C[sp.ab].banda == "dado" and C[sp.ab].has("opz"):
		extra.append({"ab": sp.ab})
	_push({"t": "azione", "cost": sp.cost, "opz": sp.opz, "src": sp.nome, "dado": true, "extra": extra})

func _metti_lav(i: int, o: Dictionary) -> void:
	var g: Dictionary = S.g[i]
	var sl: Dictionary = S.fila[o.fila][o.s]
	_paga_inf(i, sl)
	g.lav[o.c] -= 1
	sl.lav.append({"c": o.c, "da": i, "turno": S.turno})
	S.ct.messo = "lav"
	S.ct.lav_slot = [o.fila, o.s, o.c]
	nota("%s mette un lavoratore %s su %s." % [g.nome, NOME_LAV[o.c], nome_carta(sl.k)])
	S.ult = {"tipo": "lav", "g": i, "fila": o.fila, "s": o.s}
	var az: Array = T.slot[o.fila][o.s].az
	var cost := []
	var eff := []
	for t in az:
		if t == "PP3":
			cost = ["P", "P", "P"]
		else:
			eff.append(t)
	_push({"t": "azione", "cost": cost, "opz": [eff], "src": "lavoratore", "dado": false, "extra": []})

func _riposa(i: int) -> void:
	var g: Dictionary = S.g[i]
	var ris := riserva_dadi(i)
	var attivi := ris.size() <= 1
	var n := 0
	for d in g.dadi:
		if d.dove != "s" and d.dove != "r":
			d.dove = "s"
			d.v = randi_range(1, 6)
			n += 1
	nota("%s riposa e riprende %d dad%s.%s" % [g.nome, n, "o" if n == 1 else "i", " Poteri di Riposo attivi." if attivi else ""])
	S.ult = {"tipo": "riposo", "g": i}
	S.ct.messo = "riposo"
	if attivi:
		var poteri := [{"ab": "_base"}]
		for e in g.acqua:
			if e.ab != "" and C[e.ab].banda == "riposo" and e.ta != S.turno:
				poteri.append({"ab": e.ab})
		_push({"t": "riposo", "poteri": poteri})
	if not ris.is_empty():
		_push({"t": "rilancio"})

# ================================================================ la pila delle decisioni
func _push(f: Dictionary) -> void:
	f._n = S.nd
	S.nd += 1
	S.pila.append(f)

## Fa andare avanti la partita finché serve una decisione
func _avanza() -> void:
	var giri := 0
	while not S.fine:
		giri += 1
		if giri > 500:
			push_error("ciclo infinito nel motore")
			return
		var i: int = S.att
		if S.g[i].pend != null:
			return
		if automa(i):
			if _au_passi(i):
				if not S.fine:
					_fine_turno()
				continue
			return
		if S.pila.is_empty():
			if S.ct.get("messo", "") == "":
				_chiedi_turno()
				return
			_fine_turno()
			continue
		var f: Dictionary = S.pila[-1]
		if _passo(i, f):
			continue
		return

## Elabora la cima della pila. true: si può continuare, false: si aspetta una risposta
func _passo(i: int, f: Dictionary) -> bool:
	var g: Dictionary = S.g[i]
	match f.t:
		"azione":
			# 1) scelta del gruppo (le barre "/")
			if not f.has("gruppo"):
				var gruppi: Array = f.opz
				if gruppi.size() == 1:
					f.gruppo = gruppi[0]
				else:
					var opz := []
					for k in gruppi.size():
						opz.append({"t": testo_effetti(gruppi[k]), "gr": k, "i": gruppi[k]})
					_chiedi(i, "gruppo", opz, {"src": f.src, "titolo": "Scegli l'azione"})
					return false
			# 2) i guadagni dell'Abitante (Argento, Provviste) si possono usare anche per pagare il costo
			if not f.has("pagato") and not f.cost.is_empty():
				for k in range(f.extra.size() - 1, -1, -1):
					var ab: String = f.extra[k].get("ab", "")
					if ab == "" or ab == "_base":
						continue
					var co: Dictionary = C[ab]
					var op: Array = co.get("opz", [])
					if op.size() == 1 and not co.has("scambio") and op[0].all(func(x): return x == "S" or x == "P"):
						for x in op[0]:
							g[x] += 1
						f.extra.remove_at(k)
						nota("%s: %s." % [co.nome, testo_effetti(op[0])])
			# 3) i costi
			if not f.has("pagato"):
				f.pagato = _paga(i, f.cost)
				if not f.pagato and not f.cost.is_empty():
					nota("%s non può pagare il costo: niente azione." % g.nome)
					f.gruppo = []
			var effetti: Array = f.gruppo.duplicate() if f.pagato or f.cost.is_empty() else []
			S.pila.pop_back()
			var items := []
			for t in effetti:
				items.append({"tok": t})
			for e in f.extra:
				items.append(e)
			_push({"t": "pool", "items": items, "src": f.src, "dado": f.dado})
			return true
		"pool":
			# guadagni sicuri subito, poi si sceglie l'ordine del resto
			var auto := ["S", "P", "ND", "I:y", "I:b", "I:k"]
			for k in range(f.items.size() - 1, -1, -1):
				var it: Dictionary = f.items[k]
				if it.has("tok") and auto.has(it.tok) and (not it.tok.begins_with("I:") or g.inf > 0):
					f.items.remove_at(k)
					_risolvi(i, it.tok, f)
			if f.items.is_empty():
				S.pila.erase(f)
				return true
			if S.pila[-1] != f:
				return true
			var opz := []
			for k in f.items.size():
				var it: Dictionary = f.items[k]
				opz.append({"t": _testo_item(it), "it": k, "i": [it.get("tok", "")]})
			opz.append({"t": "Basta così", "fine": true})
			_chiedi(i, "pool", opz, {"src": f.src, "titolo": "Che cosa fai adesso?"})
			return false
		"riposo":
			var items := []
			for p in f.poteri:
				items.append(p)
			S.pila.pop_back()
			_push({"t": "pool", "items": items, "src": "Riposo", "dado": false})
			return true
		"rilancio":
			var ris := riserva_dadi(i)
			if ris.is_empty():
				S.pila.pop_back()
				return true
			_chiedi(i, "rilancio", [{"t": "Rilancia anche i dadi rimasti in riserva", "si": true}, {"t": "Tienili come sono", "si": false}], {"titolo": "Riposo"})
			return false
		"chiedi_nero":
			S.pila.pop_back()
			if not g.nero and S.gilde.k[i] > 0 and not archi_possibili(i).is_empty():
				_scegli_diario(i, true)
			return true
		"scegli":
			if f.opz.is_empty():
				S.pila.pop_back()
				return true
			_chiedi(i, f.k, f.opz, f.get("dati", {}))
			return false
	push_error("passo sconosciuto " + f.t)
	S.pila.pop_back()
	return true

func _testo_item(it: Dictionary) -> String:
	if it.has("tok"):
		return testo_token(it.tok)
	if it.has("ab"):
		if it.ab == "_base":
			return "Riposo della plancia: Diario e 1 Argento"
		var c: Dictionary = C[it.ab]
		return "%s: %s" % [c.nome, testo_opz(c.get("opz", []))]
	if it.has("vista"):
		return "Panorama: %s" % testo_opz(C[it.vista].trig.opz)
	return "?"

func _risposta_pila(i: int, p: Dictionary, o: Dictionary) -> void:
	if S.pila.is_empty():
		return
	var f: Dictionary = S.pila[-1]
	match p.k:
		"gruppo":
			f.gruppo = f.opz[o.gr]
		"pool":
			if o.get("fine", false):
				S.pila.pop_back()
				return
			var it: Dictionary = f.items[o.it]
			f.items.remove_at(o.it)
			if f.items.is_empty():
				S.pila.pop_back()
			_risolvi_item(i, it, f)
		"rilancio":
			S.pila.pop_back()
			if o.si:
				for d in S.g[i].dadi:
					if d.dove == "s":
						d.v = randi_range(1, 6)
				nota("%s rilancia i dadi rimasti." % S.g[i].nome)
		_:
			S.pila.pop_back()
			call(f.fn, i, o, f)

func _risolvi_item(i: int, it: Dictionary, f: Dictionary) -> void:
	if it.has("tok"):
		_risolvi(i, it.tok, f)
	elif it.has("ab"):
		if it.ab == "_base":
			_push({"t": "pool", "items": [{"tok": "J"}, {"tok": "S"}], "src": "Riposo", "dado": false})
			return
		var c: Dictionary = C[it.ab]
		_gruppi_effetto(i, c.get("opz", []), c.get("scambio", []), c.nome)
	elif it.has("vista"):
		var c: Dictionary = C[it.vista]
		_gruppi_effetto(i, c.trig.opz, [], "Panorama")
		if it.get("ab", "") != "":
			pass

## Un effetto con alternative (e un eventuale costo da scegliere, come il Protettore)
func _gruppi_effetto(i: int, opz: Array, scambio: Array, src: String) -> void:
	var cost := []
	if not scambio.is_empty():
		# scambio: si paga una delle alternative
		var g: Dictionary = S.g[i]
		var ok := []
		for s in scambio:
			if _puo_pagare(i, s):
				ok.append(s)
		if ok.is_empty():
			nota("%s non può pagare: niente effetto." % g.nome)
			return
		if ok.size() == 1:
			cost = ok[0]
		else:
			var o := []
			for k in ok.size():
				o.append({"t": "Paga %s" % testo_effetti(ok[k]), "c": ok[k]})
			_push({"t": "scegli", "k": "paga", "opz": o, "fn": "_f_scambio", "opz_eff": opz, "src": src})
			return
	_push({"t": "azione", "cost": cost, "opz": opz, "src": src, "dado": false, "extra": []})

func _f_scambio(i: int, o: Dictionary, f: Dictionary) -> void:
	_push({"t": "azione", "cost": o.c, "opz": f.opz_eff, "src": f.src, "dado": false, "extra": []})

# ================================================================ costi
func _puo_pagare(i: int, cost: Array) -> bool:
	var g: Dictionary = S.g[i]
	var s := 0
	var p := 0
	var inf := {"k": 0, "y": 0, "b": 0}
	for c in cost:
		if c == "S":
			s += 1
		elif c == "P":
			p += 1
		elif c.begins_with("X:"):
			inf[c.substr(2)] += 1
	s = maxi(0, s - S.ct.sconto.S)
	p = maxi(0, p - S.ct.sconto.P)
	if g.S < s or g.P < p:
		return false
	for k in inf:
		if S.gilde[k][i] < inf[k]:
			return false
	return true

## Paga il costo usando gli sconti del dado. false se non basta
func _paga(i: int, cost: Array) -> bool:
	if cost.is_empty():
		return true
	if not _puo_pagare(i, cost):
		return false
	var g: Dictionary = S.g[i]
	for c in cost:
		if c == "S":
			if S.ct.sconto.S > 0:
				S.ct.sconto.S -= 1
			else:
				g.S -= 1
		elif c == "P":
			if S.ct.sconto.P > 0:
				S.ct.sconto.P -= 1
			else:
				g.P -= 1
		elif c.begins_with("X:"):
			S.gilde[c.substr(2)][i] -= 1
			g.inf += 1
	return true

func _paga_argento(i: int, n: int) -> bool:
	var a := []
	for k in n:
		a.append("S")
	return _paga(i, a)

# ================================================================ effetti
func _risolvi(i: int, t: String, f: Dictionary = {}) -> void:
	var g: Dictionary = S.g[i]
	if t.begins_with("I:") and t != "I:a":
		_influenza_gilda(i, t.substr(2))
		return
	match t:
		"S":
			g.S += 1
		"P":
			g.P += 1
		"ND":
			for d in g.dadi:
				if d.dove == "r":
					d.dove = "s"
					d.v = randi_range(1, 6)
					nota("%s prende un nuovo dado dalla riserva: %d." % [g.nome, d.v])
					break
		"I:a":
			var o := []
			for gl in "kyb":
				o.append({"t": "Gilda %s (%s)" % [NOMI_GILDA[gl], COLORE_GILDA[gl]], "gl": gl, "i": ["I:" + gl], "ref": "gilda:" + gl})
			_push({"t": "scegli", "k": "gilda", "opz": o, "fn": "_f_gilda", "dati": {"titolo": "In quale Gilda metti l'Influenza?"}})
		"IC":
			_scegli_infcarta(i)
		"MI":
			_scegli_sposta(i)
		"J":
			_scegli_diario(i, false)
		"R":
			_scegli_rinnova(i)
		"D":
			_scegli_modifica(i, 1)
		"W":
			_scegli_recupera(i)
		"C:t", "Cf:t":
			_scegli_carta(i, "abitante", t == "Cf:t", 0, f.get("dado", false))
		"C:l":
			_scegli_carta(i, "terra", false, 0, f.get("dado", false))
		"C:w":
			_scegli_carta(i, "acqua", false, 0, f.get("dado", false))
		"C:s":
			_scegli_carta(i, "cielo", false, 0, false)
		"C:s-1":
			_scegli_carta(i, "cielo", false, 1, false)
		"C:s=0":
			_scegli_carta(i, "cielo", false, 9, false)
		"C:i":
			_scegli_carta(i, "ispirazione", true, 0, false)
		"C3:l":
			_pesca3(i, "terra")
		"C3:w":
			_pesca3(i, "acqua")
		"FIN":
			var o := [{"t": "Una Miglioria speciale (rosa)", "x": "Uf:p", "i": ["Uf:p"]}, {"t": "Una carta Ispirazione", "x": "C:i", "i": ["C:i"]}]
			_push({"t": "scegli", "k": "finale", "opz": o, "fn": "_f_tok", "dati": {"titolo": "Ultima colonna del Diario"}})
		_:
			if t.begins_with("U:") or t.begins_with("Uf:"):
				_scegli_tessera(i, t.substr(t.length() - 1), t.begins_with("Uf"))
			else:
				push_error("effetto sconosciuto " + t)

func _f_tok(i: int, o: Dictionary, f: Dictionary) -> void:
	_risolvi(i, o.x, f)

func _influenza_gilda(i: int, gl: String) -> void:
	var g: Dictionary = S.g[i]
	if g.inf > 0:
		g.inf -= 1
		S.gilde[gl][i] += 1
		nota("%s mette 1 Influenza nella Gilda %s." % [g.nome, NOMI_GILDA[gl]])
		return
	# niente Influenza in riserva: si sposta da un'altra Gilda o da una carta
	var o := []
	for x in "kyb":
		if x != gl and S.gilde[x][i] > 0:
			o.append({"t": "Sposta dalla Gilda %s" % NOMI_GILDA[x], "da": "g:" + x, "gl": gl})
	for t in FILE:
		for s in 4:
			if S.fila[t][s].inf == i:
				o.append({"t": "Riprendi l'Influenza da %s" % nome_carta(S.fila[t][s].k), "da": "c:%s:%d" % [t, s], "gl": gl})
	if not o.is_empty():
		o.append({"t": "Lascia perdere", "da": ""})
		_push({"t": "scegli", "k": "sposta_da", "opz": o, "fn": "_f_inf_da", "dati": {"titolo": "Non hai più Influenza in riserva"}})

func _f_inf_da(i: int, o: Dictionary, f: Dictionary) -> void:
	if o.da == "":
		return
	if o.da.begins_with("g:"):
		S.gilde[o.da.substr(2)][i] -= 1
	else:
		var p: PackedStringArray = o.da.split(":")
		S.fila[p[1]][int(p[2])].inf = -1
	if o.has("gl"):
		S.gilde[o.gl][i] += 1
		nota("%s sposta 1 Influenza nella Gilda %s." % [S.g[i].nome, NOMI_GILDA[o.gl]])
	elif o.has("carta"):
		var q: PackedStringArray = o.carta.split(":")
		S.fila[q[0]][int(q[1])].inf = i

func _f_gilda(i: int, o: Dictionary, f: Dictionary) -> void:
	_influenza_gilda(i, o.gl)

func _scegli_infcarta(i: int) -> void:
	var o := []
	for t in FILE:
		for s in 4:
			var sl: Dictionary = S.fila[t][s]
			if sl.k != "" and sl.inf < 0:
				o.append({"t": "Influenza su %s" % nome_carta(sl.k), "fila": t, "s": s, "ref": "fila:%s:%d" % [t, s]})
	if o.is_empty():
		return
	o.append({"t": "Non mettere Influenza", "fila": ""})
	_push({"t": "scegli", "k": "infcarta", "opz": o, "fn": "_f_infcarta", "dati": {"titolo": "Su quale carta metti la tua Influenza?"}})

func _f_infcarta(i: int, o: Dictionary, f: Dictionary) -> void:
	if o.fila == "":
		return
	var g: Dictionary = S.g[i]
	if g.inf > 0:
		g.inf -= 1
		S.fila[o.fila][o.s].inf = i
		nota("%s mette la sua Influenza su %s." % [g.nome, nome_carta(S.fila[o.fila][o.s].k)])
		return
	var oo := []
	for x in "kyb":
		if S.gilde[x][i] > 0:
			oo.append({"t": "Prendila dalla Gilda %s" % NOMI_GILDA[x], "da": "g:" + x, "carta": "%s:%d" % [o.fila, o.s]})
	if not oo.is_empty():
		_push({"t": "scegli", "k": "sposta_da", "opz": oo, "fn": "_f_inf_da", "dati": {"titolo": "Non hai più Influenza in riserva"}})

func _scegli_sposta(i: int) -> void:
	var o := []
	for a in "kyb":
		if S.gilde[a][i] <= 0:
			continue
		for b in "kyb":
			if a != b:
				o.append({"t": "Dalla Gilda %s alla Gilda %s" % [NOMI_GILDA[a], NOMI_GILDA[b]], "a": a, "b": b, "i": ["I:" + b]})
	if o.is_empty():
		return
	o.append({"t": "Non spostare", "a": ""})
	_push({"t": "scegli", "k": "sposta", "opz": o, "fn": "_f_sposta", "dati": {"titolo": "Sposta 1 Influenza fra le Gilde"}})

func _f_sposta(i: int, o: Dictionary, f: Dictionary) -> void:
	if o.a == "":
		return
	S.gilde[o.a][i] -= 1
	S.gilde[o.b][i] += 1
	nota("%s sposta 1 Influenza dalla Gilda %s a quella %s." % [S.g[i].nome, NOMI_GILDA[o.a], NOMI_GILDA[o.b]])

# ---------------------------------------------------------------- dadi
func _scegli_rinnova(i: int) -> void:
	var g: Dictionary = S.g[i]
	var o := []
	var sp := spazi(i)
	for k in g.dadi.size():
		var d: Dictionary = g.dadi[k]
		if d.dove == "r":
			continue
		if d.dove == "s":
			o.append({"t": "Rilancia il dado %d in riserva" % d.v, "d": k, "ref": "dado:%d" % k})
		else:
			o.append({"t": "Riprendi il dado %d da %s e rilancialo" % [d.v, sp[d.dove].nome if sp.has(d.dove) else d.dove], "d": k, "ref": "spazio:%s" % d.dove})
	if o.is_empty():
		return
	o.append({"t": "Non rinnovare", "d": -1})
	_push({"t": "scegli", "k": "rinnova", "opz": o, "fn": "_f_rinnova", "dati": {"titolo": "Rinnova un dado"}})

func _f_rinnova(i: int, o: Dictionary, f: Dictionary) -> void:
	if o.d < 0:
		return
	var d: Dictionary = S.g[i].dadi[o.d]
	d.dove = "s"
	d.v = randi_range(1, 6)
	nota("%s rinnova un dado: esce %d." % [S.g[i].nome, d.v])

func _scegli_modifica(i: int, passi: int) -> void:
	var g: Dictionary = S.g[i]
	var o := []
	for k in riserva_dadi(i):
		var v: int = g.dadi[k].v
		if v < 6:
			o.append({"t": "Alza il dado %d a %d" % [v, v + 1], "d": k, "dv": 1, "ref": "dado:%d" % k})
		if v > 1:
			o.append({"t": "Abbassa il dado %d a %d" % [v, v - 1], "d": k, "dv": -1, "ref": "dado:%d" % k})
	if o.is_empty():
		return
	o.append({"t": "Non cambiare", "d": -1})
	_push({"t": "scegli", "k": "modifica", "opz": o, "fn": "_f_modifica", "dati": {"titolo": "Alza o abbassa di 1 un dado in riserva"}})

func _f_modifica(i: int, o: Dictionary, f: Dictionary) -> void:
	if o.d < 0:
		return
	var d: Dictionary = S.g[i].dadi[o.d]
	d.v = clampi(d.v + o.dv, 1, 6)

# ---------------------------------------------------------------- lavoratori
func lavoratori_ritirabili(i: int) -> Array:
	var r := []
	for t in ["abitante", "terra", "acqua", "ispirazione"]:
		for s in 4:
			var sl: Dictionary = S.fila[t][s]
			for k in sl.lav.size():
				var w: Dictionary = sl.lav[k]
				if w.da == i and w.turno == S.turno:
					continue
				if not _pagabile_inf(i, sl):
					continue
				r.append([t, s, k])
	return r

func _scegli_recupera(i: int) -> void:
	var o := []
	for x in lavoratori_ritirabili(i):
		var sl: Dictionary = S.fila[x[0]][x[1]]
		var w: Dictionary = sl.lav[x[2]]
		o.append({"t": "Lavoratore %s da %s%s" % [NOME_LAV[w.c], nome_carta(sl.k), " (paghi l'Influenza)" if sl.inf >= 0 and sl.inf != i else ""], "fila": x[0], "s": x[1], "w": x[2], "ref": "fila:%s:%d" % [x[0], x[1]]})
	if o.is_empty():
		return
	o.append({"t": "Non riprendere nessuno", "fila": ""})
	_push({"t": "scegli", "k": "recupera", "opz": o, "fn": "_f_recupera", "dati": {"titolo": "Riprendi un lavoratore"}})

func _f_recupera(i: int, o: Dictionary, f: Dictionary) -> void:
	if o.fila == "":
		return
	var sl: Dictionary = S.fila[o.fila][o.s]
	_paga_inf(i, sl)
	var w: Dictionary = sl.lav[o.w]
	sl.lav.remove_at(o.w)
	S.g[i].lav[w.c] += 1
	nota("%s riprende un lavoratore %s." % [S.g[i].nome, NOME_LAV[w.c]])

# ---------------------------------------------------------------- Diario
func requisito_ok(i: int, req: Variant) -> bool:
	if req == null:
		return true
	var r: String = req
	if r.begins_with("spendi:"):
		var cs := r.substr(7)
		var serve := {"k": 0, "y": 0, "b": 0}
		for c in cs:
			serve[c] += 1
		for c in serve:
			if S.gilde[c][i] < serve[c]:
				return false
		return true
	var p := r.substr(2).rsplit(":", true, 1)
	return quanti(i, p[0]) >= int(p[1])

func archi_possibili(i: int) -> Array:
	var g: Dictionary = S.g[i]
	var r := []
	for k in T.archi.size():
		var a: Dictionary = T.archi[k]
		if a.da != g.pos:
			continue
		if T.nodi[a.a].get("fin", false) and S.g.any(func(x): return x.pos == a.a):
			continue
		if requisito_ok(i, a.req):
			r.append(k)
	return r

func _scegli_diario(i: int, extra: bool) -> void:
	var o := []
	for k in archi_possibili(i):
		var a: Dictionary = T.archi[k]
		o.append({"t": "Verso %s%s" % [nome_nodo(a.a), "" if a.req == null else " (%s)" % testo_req(a.req)], "arco": k, "ref": "nodo:" + a.a})
	if o.is_empty():
		if not extra:
			nota("%s non può avanzare nel Diario." % S.g[i].nome)
		return
	o.append({"t": "Resta dove sei", "arco": -1})
	_push({"t": "scegli", "k": "diario", "opz": o, "fn": "_f_diario", "extra": extra, "dati": {"titolo": "Avanza nel Diario" if not extra else "Passo in più (1 Influenza nera)"}})

func _f_diario(i: int, o: Dictionary, f: Dictionary) -> void:
	if o.arco < 0:
		return
	var g: Dictionary = S.g[i]
	if f.extra:
		S.gilde.k[i] -= 1
		g.inf += 1
		g.nero = true
	var a: Dictionary = T.archi[o.arco]
	if a.req != null and a.req.begins_with("spendi:"):
		for c in a.req.substr(7):
			S.gilde[c][i] -= 1
			g.inf += 1
	g.pos = a.a
	nota("%s avanza nel Diario: %s." % [g.nome, nome_nodo(a.a)])
	S.ult = {"tipo": "diario", "g": i, "nodo": a.a}
	# lavoratori verdi sul percorso
	for k in 4:
		var v: Array = T.verdi[k]
		if S.verdi[k] and (v[0] == a.a or v[1] == a.a):
			S.verdi[k] = false
			g.lav.g += 1
			nota("%s prende il lavoratore verde." % g.nome)
	# effetti dello spazio
	var nodo: Dictionary = T.nodi[a.a]
	var eff: Array = T.diario[S.diario[a.a]] if nodo.eff is String else nodo.eff
	# passo in più con la Gilda della Scienza (una volta per turno): si chiede dopo gli effetti dello spazio
	if not f.extra:
		_push({"t": "chiedi_nero"})
	if not eff.is_empty():
		var items := []
		for t in eff:
			items.append({"tok": t})
		_push({"t": "pool", "items": items, "src": nome_nodo(a.a), "dado": false})
	if nodo.get("fin", false) and S.fine_da < 0:
		S.fine_da = S.att
		S.ultimi = S.n + 1
		nota("%s raggiunge l'ultima colonna del Diario: comincia l'ultimo giro! Ognuno fa ancora un turno." % g.nome)

func _f_niente(i: int, o: Dictionary, f: Dictionary) -> void:
	pass

# ---------------------------------------------------------------- carte
## Carte che si possono prendere da una fila (indici di slot). sconto: argento in meno; 9 = gratis
func carte_prendibili(i: int, t: String, gratis: bool, sconto := 0) -> Array:
	var g: Dictionary = S.g[i]
	var r := []
	for s in 4:
		var sl: Dictionary = S.fila[t][s]
		if sl.k == "":
			continue
		if sl.lav.any(func(w): return w.da == i and w.turno == S.turno):
			continue
		var prezzo := 0
		var extra_inf := 1 if sl.inf >= 0 and sl.inf != i else 0
		match t:
			"abitante":
				if posti_ab(i, sl.k).is_empty():
					continue
				prezzo = 0 if gratis else C[sl.k].costo
			"cielo":
				if posti_cielo(i) <= 0:
					continue
				prezzo = 0 if sconto >= 9 else maxi(0, COSTO_CIELO[s] - sconto)
		var eff := maxi(0, prezzo - S.ct.sconto.S)
		if eff > g.S:
			continue
		if extra_inf and g.S - eff + g.P < 1:
			continue
		r.append([s, prezzo])
	return r

func _scegli_carta(i: int, t: String, gratis: bool, sconto: int, da_dado: bool) -> void:
	var g: Dictionary = S.g[i]
	var o := []
	for x in carte_prendibili(i, t, gratis, sconto):
		var sl: Dictionary = S.fila[t][x[0]]
		var txt := "Prendi %s" % nome_carta(sl.k)
		if x[1] > 0:
			txt += " (%d Argento)" % x[1]
		if sl.inf >= 0 and sl.inf != i:
			txt += " e paga l'Influenza di %s" % S.g[sl.inf].nome
		if not sl.lav.is_empty():
			txt += ": prendi anche %d lavorator%s" % [sl.lav.size(), "e" if sl.lav.size() == 1 else "i"]
		o.append({"t": txt, "s": x[0], "prezzo": x[1], "ref": "fila:%s:%d" % [t, x[0]], "img": sl.k})
	if t == "cielo" and sconto >= 9 and posti_cielo(i) > 0 and not S.mazzi.cielo.is_empty():
		o.append({"t": "Prendi la prima carta del mazzo Cielo", "s": -1, "prezzo": 0, "ref": "mazzo:cielo"})
	# con un dado, Terra e Acqua si possono pescare: 3 carte e se ne tiene 1 (con un piccione o 1 provvista)
	if da_dado and (t == "terra" or t == "acqua") and not S.mazzi[t].is_empty():
		var piccione := false
		if S.ct.has("spazio") and dado_su(i, S.ct.spazio) >= 0:
			piccione = carovana(i, g.dadi[dado_su(i, S.ct.spazio)].v).a.has("piccione")
			var ab: String = spazi(i)[S.ct.spazio].ab
			if ab != "" and C[ab].get("asset", []).has("piccione"):
				piccione = true
		if piccione:
			o.append({"t": "Pesca 3 carte %s e tienine 1 (hai un piccione)" % nome_tipo(t), "s": -3, "prezzo": 0, "ref": "mazzo:" + t})
		elif g.P + S.ct.sconto.P >= 1:
			o.append({"t": "Spendi 1 Provvista: pesca 3 carte %s e tienine 1" % nome_tipo(t), "s": -3, "prezzo": 0, "pp": 1, "ref": "mazzo:" + t})
	if o.is_empty():
		nota("%s non può prendere una carta %s." % [g.nome, nome_tipo(t)])
		return
	o.append({"t": "Non prendere niente", "s": -9})
	_push({"t": "scegli", "k": "carta", "opz": o, "fn": "_f_carta", "tipo": t, "dati": {"titolo": "Scegli una carta %s" % nome_tipo(t), "fila": t}})

func _f_carta(i: int, o: Dictionary, f: Dictionary) -> void:
	var t: String = f.tipo
	if o.s == -9:
		return
	if o.s == -3:
		if o.get("pp", 0) > 0:
			_paga(i, ["P"])
		_pesca3(i, t)
		return
	var id: String
	if o.s == -1:
		id = S.mazzi[t].pop_front()
	else:
		var sl: Dictionary = S.fila[t][o.s]
		id = sl.k
		_paga_inf(i, sl)
		if sl.inf >= 0:
			S.g[sl.inf].inf += 1
		for w in sl.lav:
			S.g[i].lav[w.c] += 1
		if not sl.lav.is_empty():
			nota("%s prende anche %d lavorator%s dalla carta." % [S.g[i].nome, sl.lav.size(), "e" if sl.lav.size() == 1 else "i"])
		S.fila[t][o.s] = _slot(null)
		_ultimo_slot_isp = o.s
	_paga_argento(i, o.prezzo)
	_aggiungi(i, id)

func _pesca3(i: int, t: String) -> void:
	var m: Array = S.mazzi[t]
	var p := []
	for k in mini(3, m.size()):
		p.append(m.pop_front())
	if p.is_empty():
		return
	var o := []
	for id in p:
		o.append({"t": "Tieni %s" % nome_carta(id), "id": id, "ref": "carta:" + id, "img": id})
	_push({"t": "scegli", "k": "pesca", "opz": o, "fn": "_f_pesca", "pescate": p, "tipo": t, "dati": {"titolo": "Tieni una delle tre carte", "carte": p}})

func _f_pesca(i: int, o: Dictionary, f: Dictionary) -> void:
	for id in f.pescate:
		if id != o.id:
			S.mazzi[f.tipo].append(id)
	_aggiungi(i, o.id)

## Una carta entra nel panorama: posizione, effetti immediati, collegamenti, Panorami
func _aggiungi(i: int, id: String) -> void:
	var g: Dictionary = S.g[i]
	var c: Dictionary = C[id]
	nota("%s prende %s." % [g.nome, nome_carta(id)])
	S.ult = {"tipo": "carta", "g": i, "k": id}
	match c.tipo:
		"abitante":
			var posti := posti_ab(i, id)
			if posti.size() == 1:
				_infila(i, id, posti[0])
			else:
				var o := []
				for p in posti:
					o.append({"t": "Sotto %s" % _nome_posto(i, p), "p": p, "ref": "pan:%s" % p, "img": "" if p in ["C", "P"] else _entry(i, p).k})
				_push({"t": "scegli", "k": "infila", "opz": o, "fn": "_f_infila", "id": id, "dati": {"titolo": "Sotto quale carta metti %s?" % c.nome, "carta": id}})
			_inneschi(i, ["k:abitante"])
		"terra":
			g.terra.append({"k": id, "ab": "", "t": S.turno, "ta": -1})
			_effetti_imm(i, c)
			_inneschi(i, c.tag, true)
		"acqua":
			var prima: Dictionary = {"dx": PORTO_BASE_DX} if g.acqua.is_empty() else C[g.acqua[-1].k]
			g.acqua.append({"k": id, "ab": "", "t": S.turno, "ta": -1})
			var premi := []
			for r in c.sx:
				var dx: Dictionary = prima.dx
				if dx.has(str(r)):
					premi.append(dx[str(r)])
			if not premi.is_empty():
				nota("Collegamenti: %s." % testo_effetti(premi))
			_effetti_imm(i, c, premi)
			_inneschi(i, c.tag, true)
		"cielo":
			g.cielo.append({"k": id, "t": S.turno})
			_effetti_imm(i, c)
			_inneschi(i, c.tag, true)
		"ispirazione":
			var posti := posti_isp(i)
			var o := []
			for p in posti:
				o.append({"t": "Sopra %s" % ("la Stella della plancia" if p == -1 else nome_carta(g.cielo[p].k)), "p": p, "ref": "pan:c%d" % p, "img": "" if p == -1 else g.cielo[p].k})
			var sl_eff: Array = _azione_isp(f_slot_isp(id))
			o.append({"t": "Scartala e ottieni %s" % testo_effetti(sl_eff), "p": -9, "eff": sl_eff})
			_push({"t": "scegli", "k": "ispira", "opz": o, "fn": "_f_ispira", "id": id, "dati": {"titolo": "Dove metti l'Ispirazione?", "carta": id}})

var _ultimo_slot_isp := -1
func f_slot_isp(id: String) -> int:
	return _ultimo_slot_isp

func _azione_isp(s: int) -> Array:
	if s < 0:
		return ["S"]
	return T.slot.ispirazione[s].az

func _f_ispira(i: int, o: Dictionary, f: Dictionary) -> void:
	var g: Dictionary = S.g[i]
	if o.p == -9:
		S.mazzi.ispirazione.append(f.id)
		nota("%s scarta l'Ispirazione per %s." % [g.nome, testo_effetti(o.eff)])
		var items := []
		for t in o.eff:
			items.append({"tok": t})
		_push({"t": "pool", "items": items, "src": "Ispirazione scartata", "dado": false})
		return
	g.isp.append({"k": f.id, "su": o.p})
	nota("%s infila l'Ispirazione sopra %s." % [g.nome, "la Stella della plancia" if o.p == -1 else nome_carta(g.cielo[o.p].k)])

func _f_infila(i: int, o: Dictionary, f: Dictionary) -> void:
	_infila(i, f.id, o.p)

func _infila(i: int, id: String, p: String) -> void:
	var g: Dictionary = S.g[i]
	if p == "C" or p == "P":
		g.base[p] = id
	else:
		var e: Dictionary = _entry(i, p)
		e.ab = id
		e.ta = S.turno
	g.uso[id] = S.turno

func _nome_posto(i: int, p: String) -> String:
	if p == "C":
		return "la Città di Baghdad"
	if p == "P":
		return "il Porto di Baghdad"
	var e = _entry(i, p)
	return nome_carta(e.k) if e else p

func _effetti_imm(i: int, c: Dictionary, prima := []) -> void:
	var items := []
	for t in prima:
		items.append({"tok": t})
	for t in c.get("imm", []):
		items.append({"tok": t})
	if c.has("immopz"):
		_push({"t": "azione", "cost": [], "opz": c.immopz, "src": nome_carta(c.id), "dado": false, "extra": []})
	if not items.is_empty():
		_push({"t": "pool", "items": items, "src": nome_carta(c.id), "dado": false})

## Panorami che si attivano: tag guadagnati (o tipi "k:abitante", "k:miglioria")
func _inneschi(i: int, tags: Array, escludi_ultima := false) -> void:
	var g: Dictionary = S.g[i]
	var n: int = g.terra.size()
	for k in n:
		var e: Dictionary = g.terra[k]
		var c: Dictionary = C[e.k]
		if not c.has("trig") or e.t == S.turno:
			continue
		if not c.trig.su.any(func(x): return tags.has(x)):
			continue
		var items := [{"vista": e.k}]
		if e.ab != "" and C[e.ab].banda == "panorama" and e.ta != S.turno:
			items.append({"ab": e.ab})
		nota("Si attiva il Panorama %s." % nome_carta(e.k))
		_push({"t": "pool", "items": items, "src": "Panorama", "dado": false})

# ---------------------------------------------------------------- migliorie
func tessere_prendibili(i: int, col: String, gratis: bool) -> Array:
	var g: Dictionary = S.g[i]
	var r := []
	for k in T.tessere:
		var te: Dictionary = T.tessere[k]
		if col != "a" and te.c != col:
			continue
		if S.migl[k] <= 0:
			continue
		if posti_tessera(i, k).is_empty():
			continue
		if not gratis and te.c != "p":
			var ok := false
			for cst in T.costi[te.c]:
				if _puo_pagare(i, cst):
					ok = true
			if not ok:
				continue
		r.append(k)
	return r

func _scegli_tessera(i: int, col: String, gratis: bool) -> void:
	var o := []
	for k in tessere_prendibili(i, col, gratis):
		o.append({"t": "Miglioria %s" % testo_tessera(k), "tess": k, "ref": "tess:" + k, "tim": k})
	if o.is_empty():
		nota("%s non può prendere Migliorie di quel tipo." % S.g[i].nome)
		return
	o.append({"t": "Non prendere niente", "tess": ""})
	_push({"t": "scegli", "k": "tessera", "opz": o, "fn": "_f_tessera", "gratis": gratis, "dati": {"titolo": "Scegli una Miglioria" + (" gratis" if gratis else "")}})

func _f_tessera(i: int, o: Dictionary, f: Dictionary) -> void:
	if o.tess == "":
		return
	var te: Dictionary = T.tessere[o.tess]
	# costo
	if not f.gratis and te.c != "p":
		var ok := []
		for cst in T.costi[te.c]:
			if _puo_pagare(i, cst):
				ok.append(cst)
		if ok.size() > 1:
			var oo := []
			for cst in ok:
				oo.append({"t": "Paga %s" % testo_effetti(cst), "c": cst})
			_push({"t": "scegli", "k": "paga", "opz": oo, "fn": "_f_tessera_pagata", "tess": o.tess, "dati": {"titolo": "Come paghi la Miglioria?"}})
			return
		_paga(i, ok[0])
	_chiedi_posto_tessera(i, o.tess)

func _f_tessera_pagata(i: int, o: Dictionary, f: Dictionary) -> void:
	_paga(i, o.c)
	_chiedi_posto_tessera(i, f.tess)

func _chiedi_posto_tessera(i: int, t: String) -> void:
	S.migl[t] -= 1
	var o := []
	for p in posti_tessera(i, t):
		var cop := []
		for c in T.tessere[t].forma:
			var s := stampato(i, p.col + c[0], p.riga + c[1])
			if s != "":
				cop.append(s)
		o.append({"t": "Colonna %d, riga %d%s%s" % [p.col, p.riga, " (girata)" if p.f else "", (": copri %s" % testo_effetti(cop)) if not cop.is_empty() else ""],
			"col": p.col, "riga": p.riga, "f": p.f, "ref": "car:%d:%d:%d" % [p.col, p.riga, 1 if p.f else 0]})
	_push({"t": "scegli", "k": "posto_tessera", "opz": o, "fn": "_f_posto_tessera", "tess": t, "dati": {"titolo": "Dove metti la Miglioria nella carovana?", "tess": t}})

func _f_posto_tessera(i: int, o: Dictionary, f: Dictionary) -> void:
	var g: Dictionary = S.g[i]
	var t: String = f.tess
	g.car.append({"t": t, "col": o.col, "riga": o.riga, "f": o.f})
	nota("%s aggiunge alla carovana la Miglioria %s." % [g.nome, testo_tessera(t)])
	S.ult = {"tipo": "tessera", "g": i, "t": t}
	var cop := []
	for c in T.tessere[t].forma:
		var s := stampato(i, o.col + c[0], o.riga + c[1])
		if s != "":
			cop.append(s)
	var tags: Array = ["k:miglioria"] + T.tessere[t].get("tag", [])
	_inneschi(i, tags)
	if not cop.is_empty():
		var items := []
		for s in cop:
			items.append({"tok": s})
		_push({"t": "pool", "items": items, "src": "Carovana", "dado": false})

# ================================================================ fine del turno
func _fine_turno() -> void:
	var i: int = S.att
	_rifornisci()
	S.ct = {}
	S.giocate += 1
	_foto("turno")
	if S.ultimi >= 0:
		S.ultimi -= 1
		if S.ultimi <= 0:
			_finale()
			return
	S.att = (S.att + 1) % S.n
	if S.att == 0:
		S.giro += 1
	S.turno += 1
	_inizio_turno()

## Le file si ricompattano e si riempiono dal mazzo
func _rifornisci() -> void:
	for t in FILE:
		var f: Array = S.fila[t]
		var piene := f.filter(func(x): return x.k != "")
		var vuote := 4 - piene.size()
		var nuove := []
		for k in vuote:
			nuove.append(_slot(S.mazzi[t].pop_front() if not S.mazzi[t].is_empty() else null))
		# Abitanti e Terra scivolano a destra (le nuove entrano a sinistra); Cielo e Acqua a sinistra; Ispirazione in basso
		if t in ["abitante", "terra", "ispirazione"]:
			S.fila[t] = nuove + piene
		else:
			S.fila[t] = piene + nuove

func _finale() -> void:
	S.fine = true
	for g in S.g:
		g.pend = null
	var pp := []
	for i in S.n:
		pp.append(conta(i))
	S.punti = pp
	var ord := range(S.n)
	ord.sort_custom(func(a, b):
		if pp[a].tot != pp[b].tot:
			return pp[a].tot > pp[b].tot
		for gl in "kyb":
			if S.gilde[gl][a] != S.gilde[gl][b]:
				return S.gilde[gl][a] > S.gilde[gl][b]
		return a < b)
	S.classifica = ord
	nota("Fine della partita: vince %s con %d punti." % [S.g[ord[0]].nome, pp[ord[0]].tot])
	_foto("fine")

# ================================================================ punteggio
func conta(i: int) -> Dictionary:
	var g: Dictionary = S.g[i]
	if automa(i):
		var q := _au_pv(i)
		var ra := {"primari": q.abitanti + q.terre, "serie": 0, "cielo": q.cielo + q.ispirazione, "carovana": q.carovana, "gilde": 0, "dett_cielo": [], "tot": 0, "auto": q}
		ra.gilde = _pv_gilde(i)
		ra.tot = ra.primari + ra.cielo + ra.carovana + ra.gilde
		return ra
	var t := tag(i)
	var r := {"primari": 0, "serie": 0, "cielo": 0, "carovana": 0, "gilde": 0, "dett_cielo": [], "tot": 0}
	for p in PRIMARI:
		r.primari += SERIE_PV[mini(7, t[p])]
	var serie := 99
	for p in PRIMARI:
		serie = mini(serie, t[p])
	r.serie = 5 * serie
	# comete: la maggioranza assoluta vale 4 punti a carta
	var piu := true
	for j in S.n:
		if j != i and (S.g[j].au.comete if automa(j) else tag(j).cometa) >= t.cometa:
			piu = false
	# Stella della plancia
	var base_stella := mini(quanti(i, "k:abitante"), g.car.size())
	var isp := {}
	for x in g.isp:
		isp[x.su] = x.k
	var v0 := base_stella * (2 if isp.has(-1) and obiettivo_ok(i, isp[-1]) else 1)
	r.dett_cielo.append(["stella", v0])
	r.cielo += v0
	for k in g.cielo.size():
		var id: String = g.cielo[k].k
		var v := pv_cielo(i, id, t, piu)
		if isp.has(k) and obiettivo_ok(i, isp[k]):
			v *= 2
		r.dett_cielo.append([id, v])
		r.cielo += v
	for p in g.car:
		var te: Dictionary = T.tessere[p.t]
		var celle: Array = te.r if p.f and te.has("r") else te.f
		for c in celle:
			for s in c:
				if s.begins_with("v:"):
					r.carovana += int(s.substr(2))
	r.gilde = _pv_gilde(i)
	r.tot = r.primari + r.serie + r.cielo + r.carovana + r.gilde
	return r

func _pv_gilde(i: int) -> int:
	var n := 0
	for gl in "kyb":
		var mx := 0
		var chi := -1
		var pari := false
		for j in S.n:
			if S.gilde[gl][j] > mx:
				mx = S.gilde[gl][j]
				chi = j
				pari = false
			elif S.gilde[gl][j] == mx and mx > 0:
				pari = true
		if chi == i and not pari:
			n += 3
	return n

func pv_cielo(i: int, id: String, t: Dictionary, piu_comete: bool) -> int:
	var c: Dictionary = C[id]
	var pv: Dictionary = c.pv
	match pv.k:
		"fisso":
			return pv.v
		"cometa":
			return 4 if piu_comete else pv.base
		"astro":
			return 7 if t.sole > 0 and t.luna > 0 else 3
		"pianeta":
			return 1 + t.pianeta
		"serie":
			var m := 99
			for x in pv.di:
				m = mini(m, quanti(i, x))
			return pv.v * m
		"per":
			return pv.get("base", 0) + quanti(i, pv.di)
		"influenza":
			return 1 + S.gilde[pv.g][i] / 2
	return 0

func obiettivo_ok(i: int, id: String) -> bool:
	var c: Dictionary = C[id]
	if c.obiettivo == "u:gk":
		return quanti(i, "u:g") >= c.n and quanti(i, "u:k") >= c.n
	return quanti(i, c.obiettivo) >= c.n

# ================================================================ testi
static func nome_tipo(t: String) -> String:
	return {"abitante": "Abitante", "terra": "Terra", "acqua": "Acqua", "cielo": "Cielo", "ispirazione": "Ispirazione"}.get(t, t)

static func nome_carta(id: String) -> String:
	if id == "":
		return "spazio vuoto"
	var c: Dictionary = C.get(id, {})
	match c.get("tipo", ""):
		"abitante":
			return c.nome
		"terra":
			if c.has("trig"):
				return "Panorama (%s: %s)" % [", ".join(c.trig.su.map(func(x): return TAG_NOME.get(x, {"k:abitante": "Abitante", "k:miglioria": "Miglioria"}.get(x, x)))), testo_opz(c.trig.opz)]
			return ("Città" if c.tag.has("citta") else "Panorama") + (" con Osservatorio" if c.tag.has("osservatorio") else "") + (" e Biblioteca" if c.tag.has("biblioteca") and c.tag.has("osservatorio") else (" con Biblioteca" if c.tag.has("biblioteca") else ""))
		"acqua":
			return ("Porto" if c.tag.has("porto") else "Mare aperto") + (" con Biblioteca" if c.tag.has("biblioteca") else "")
		"cielo":
			var tt: Array = c.tag
			if tt.has("sole"):
				return "il Sole"
			if tt.has("luna"):
				return "la Luna"
			if tt.has("pianeta"):
				return "un Pianeta"
			if tt.has("cometa"):
				return "Comet%s (%d)" % ["a" if tt.size() == 1 else "e", tt.size()]
			return "Stelle"
		"ispirazione":
			return "Ispirazione: %s" % testo_obiettivo(c)
	return id

static func testo_obiettivo(c: Dictionary) -> String:
	var o: String = c.obiettivo
	var n: int = c.n
	match o:
		"argento": return "%d Argento" % n
		"provviste": return "%d Provviste" % n
		"k:terra": return "%d carte Terra" % n
		"k:acqua": return "%d carte Acqua" % n
		"k:abitante": return "%d Abitanti" % n
		"u:gk": return "%d Migliorie verdi e %d nere" % [n, n]
		"u:b": return "%d Migliorie blu" % n
		"u:y": return "%d Migliorie gialle" % n
		"influenza": return "%d Influenze nelle Gilde" % n
	return "%d %s" % [n, TAG_NOME.get(o, o)]

static func nome_nodo(n: String) -> String:
	var col := n.substr(0, 1)
	var c := "ABCDEFGHIJ".find(col) + 1
	if n == "S":
		return "partenza"
	return "colonna %d, spazio %s" % [c, n.substr(1)]

static func testo_req(r: String) -> String:
	if r.begins_with("spendi:"):
		var parti := []
		for c in r.substr(7):
			parti.append("1 %s" % COLORE_GILDA[c])
		return "spendi " + " e ".join(parti) + (" Influenza" if true else "")
	var p := r.substr(2).rsplit(":", true, 1)
	var cosa: String = p[0]
	var n: String = p[1]
	match cosa:
		"k:abitante": return "%s Abitanti" % n
		"u:y": return "%s Migliori%s gialle" % [n, "a" if n == "1" else "e"]
		"u:b": return "%s Migliori%s blu" % [n, "a" if n == "1" else "e"]
		"u:g": return "%s Migliori%s verdi" % [n, "a" if n == "1" else "e"]
		"u:k": return "%s Migliori%s nere" % [n, "a" if n == "1" else "e"]
		"u:tutte": return "%s Migliorie" % n
		"sl": return "il Sole o la Luna"
	return "%s %s" % [n, TAG_NOME.get(cosa, cosa)]

static func testo_token(t: String) -> String:
	match t:
		"S": return "1 Argento"
		"P": return "1 Provvista"
		"J": return "avanza nel Diario"
		"R": return "rinnova un dado"
		"D": return "alza o abbassa un dado di 1"
		"W": return "riprendi un lavoratore"
		"IC": return "Influenza su una carta"
		"MI": return "sposta 1 Influenza fra le Gilde"
		"ND": return "un nuovo dado"
		"I:a": return "1 Influenza in una Gilda a scelta"
		"I:y": return "1 Influenza gialla"
		"I:b": return "1 Influenza blu"
		"I:k": return "1 Influenza nera"
		"X:y": return "spendi 1 Influenza gialla"
		"X:b": return "spendi 1 Influenza blu"
		"X:k": return "spendi 1 Influenza nera"
		"C:t": return "prendi un Abitante"
		"Cf:t": return "prendi un Abitante gratis"
		"C:l": return "prendi una carta Terra"
		"C:w": return "prendi una carta Acqua"
		"C:s": return "prendi una carta Cielo"
		"C:s-1": return "prendi una carta Cielo con 1 Argento di sconto"
		"C:s=0": return "prendi una carta Cielo senza pagarla"
		"C:i": return "prendi un'Ispirazione"
		"C3:l": return "pesca 3 carte Terra e tienine 1"
		"C3:w": return "pesca 3 carte Acqua e tienine 1"
		"PP3": return "spendi 3 Provviste"
		"U:y": return "compra una Miglioria gialla"
		"U:b": return "compra una Miglioria blu"
		"U:k": return "compra una Miglioria nera"
		"U:g": return "compra una Miglioria verde"
		"Uf:y": return "una Miglioria gialla gratis"
		"Uf:b": return "una Miglioria blu gratis"
		"Uf:k": return "una Miglioria nera gratis"
		"Uf:g": return "una Miglioria verde gratis"
		"Uf:p", "U:p": return "una Miglioria rosa"
		"FIN": return "una Miglioria rosa o un'Ispirazione"
	return t

static func testo_effetti(a: Array) -> String:
	if a.is_empty():
		return "niente"
	var cont := {}
	var ordine := []
	for t in a:
		if not cont.has(t):
			cont[t] = 0
			ordine.append(t)
		cont[t] += 1
	var parti := []
	for t in ordine:
		var n: int = cont[t]
		if n == 1:
			parti.append(testo_token(t))
		else:
			match t:
				"S": parti.append("%d Argento" % n)
				"P": parti.append("%d Provviste" % n)
				"I:y": parti.append("%d Influenze gialle" % n)
				"I:b": parti.append("%d Influenze blu" % n)
				"I:k": parti.append("%d Influenze nere" % n)
				"I:a": parti.append("%d Influenze in Gilde a scelta" % n)
				"X:y": parti.append("spendi %d Influenze gialle" % n)
				"X:b": parti.append("spendi %d Influenze blu" % n)
				"X:k": parti.append("spendi %d Influenze nere" % n)
				"IC": parti.append("Influenza su %d carte" % n)
				"MI": parti.append("sposta %d volte 1 Influenza fra le Gilde" % n)
				"W": parti.append("riprendi %d lavoratori" % n)
				"D": parti.append("alza o abbassa %d volte un dado di 1" % n)
				_: parti.append("%s (×%d)" % [testo_token(t), n])
	return ", ".join(parti)

static func testo_opz(opz: Array) -> String:
	return " oppure ".join(opz.map(func(x): return testo_effetti(x)))

static func testo_tessera(k: String) -> String:
	var te: Dictionary = T.tessere[k]
	var col: String = {"y": "gialla", "b": "blu", "k": "nera", "g": "verde", "p": "rosa"}[te.c]
	var cose := []
	for c in te.f:
		for s in c:
			cose.append(_testo_simbolo(s))
	for x in te.get("tag", []):
		cose.append(TAG_NOME[x])
	return "%s (%s)" % [col, ", ".join(cose)]

static func _testo_simbolo(s: String) -> String:
	if s.begins_with("v:"):
		return "%s punt%s" % [s.substr(2), "o" if s == "v:1" else "i"]
	if s.begins_with("a:"):
		return s.substr(2)
	match s:
		"sc:S": return "sconto di 1 Argento"
		"sc:P": return "sconto di 1 Provvista"
		"+": return "alza il dado"
		"-": return "abbassa il dado"
		"+-": return "alza o abbassa il dado"
	return s

# ================================================================ Automa (IA Spaziale del solitario)
## Plancia dell'IA Spaziale: segnalino sul tracciato delle risorse (8 spazi in senso orario dall'angolo in alto a sinistra)
const AU_COL := ["g", "k", "k", "b", "b", "y", "y", "g"]
const AU_RIGA := [0, 0, 0, 1, 2, 2, 2, 1]
const AU_ISP := [1, 2, 3]          # carta Ispirazione preferita per riga del tracciato
const AU_GIRO := ["g", "k", "b", "y"]
const AU_FILA := {"g": "abitante", "k": "cielo", "b": "acqua", "y": "terra"}
const AU_CENTRO := {"abitante": [3, 2, 1, 0], "terra": [3, 2, 1, 0], "acqua": [0, 1, 2, 3], "cielo": [0, 1, 2, 3]}
const AU_TESS := {"g": ["g4", "g3", "g2", "g1"], "y": ["y3", "y2", "y1"], "b": ["b1", "b2", "b3"], "k": ["k1", "k2", "k3"]}
const AU_ROSA := ["p0", "p1", "p2", "p3", "p4", "p9", "p8", "p7", "p6", "p5"]
const AU_PV_TESS := {"g": 1, "y": 2, "b": 2, "k": 3, "p": 4}
const AU_LAV_FILA := {"g": "abitante", "y": "terra", "b": "acqua"}
## Carovana dell'IA: [riga, colonna, simbolo coperto] nell'ordine del percorso a serpente
const AU_CAROVANA := [[2, 0, "C:w"], [2, 1, ""], [2, 2, "I:k"], [2, 3, ""], [2, 4, "C:l"], [2, 5, ""], [2, 6, "C:s"],
	[1, 6, ""], [1, 5, "C:s"], [1, 4, ""], [1, 3, "C:t"], [1, 2, ""], [1, 1, "C:s"], [1, 0, ""],
	[0, 0, "C:s"], [0, 1, "CO"], [0, 2, "I:k"], [0, 3, "CO"], [0, 4, "C:s"], [0, 5, "CO"], [0, 6, "C:s"]]
## Le 6 carte Piano
const AU_PIANI := [
	{"id": "piani_00", "ag": 1, "col": "r", "sp": "bb", "a1": ["C:w"], "a2": ["I:b", "U:a"], "rosa": "p5", "cometa": true},
	{"id": "piani_01", "ag": 2, "col": "r", "sp": "kk", "a1": ["C:s"], "a2": ["I:k", "C:t"], "rosa": "p7", "cometa": false},
	{"id": "piani_02", "ag": 1, "col": "r", "sp": "yy", "a1": ["C:l"], "a2": ["I:y", "I:y", "IC"], "rosa": "p9", "cometa": true},
	{"id": "piani_03", "ag": 2, "col": "b", "lav": "g", "a2": ["FOCUS"], "rosa": "p0", "cometa": false},
	{"id": "piani_04", "ag": 0, "col": "b", "lav": "gb", "a2": ["I:b", "I:y", "I:k"], "rosa": "p2", "cometa": true},
	{"id": "piani_05", "ag": 0, "col": "b", "lav": "gy", "a2": ["U:a"], "rosa": "p4", "cometa": true}]

func automa(i: int) -> bool:
	return S.g[i].get("auto", false)

func _au_nuovo(i: int) -> void:
	var g: Dictionary = S.g[i]
	g.S = 0
	g.P = 0
	g.inf = 99
	for d in g.dadi:
		d.dove = "x"
	for gl in "kyb":
		S.gilde[gl][i] = 0
	S.gilde.y[i] = 1
	S.gilde.b[i] = 1
	var mz := range(6)
	mz.shuffle()
	g.au = {"marc": 0, "comete": 0, "mazzo": mz, "scop": [], "prese": {"abitante": [], "terra": [], "acqua": [], "cielo": [], "ispirazione": []},
		"car": [], "cella": 0, "pila": [], "ultimo": "", "riposa": false}

## Il valore della somma delle ultime 2 carte Piano scoperte (0-4)
func au_somma(i: int) -> int:
	var sc: Array = S.g[i].au.scop
	var v := 0
	for k in range(maxi(0, sc.size() - 2), sc.size()):
		v += AU_PIANI[sc[k]].ag
	return v

func au_colore(i: int) -> String:
	return AU_COL[S.g[i].au.marc]

## Ordine di priorità su una lista ordinata dal centro del tabellone
func _au_ordine(lista: Array, v: int) -> Array:
	var n := lista.size()
	if n == 0:
		return []
	var start := maxi(0, v - 1)
	var dirz := 1 if v <= 2 else -1
	if start >= n:
		start = n - 1
		dirz = -1
	var r := []
	for k in n:
		r.append(lista[posmod(start + dirz * k, n)])
	return r

func _au_colori_da(c: String) -> Array:
	var k := AU_GIRO.find(c)
	var r := []
	for j in 4:
		r.append(AU_GIRO[(k + j) % 4])
	return r

func _au_umano() -> int:
	for j in S.n:
		if not automa(j):
			return j
	return 0

func _au_colonna(pos: String) -> int:
	return 0 if pos == "S" else "ABCDEFGHIJ".find(pos.substr(0, 1)) + 1

func _au_pv(i: int) -> Dictionary:
	var a: Dictionary = S.g[i].au
	var r := {"abitanti": a.prese.abitante.size(), "terre": 2 * (a.prese.terra.size() + a.prese.acqua.size()), "cielo": 3 * a.prese.cielo.size(),
		"ispirazione": 4 * a.prese.ispirazione.size(), "carovana": 0}
	for x in a.car:
		r.carovana += AU_PV_TESS[T.tessere[x.t].c]
	return r

# ---------------------------------------------------------------- il turno dell'Automa
func _au_turno(i: int) -> void:
	var g: Dictionary = S.g[i]
	var a: Dictionary = g.au
	S.ct = {"sconto": {"S": 0, "P": 0}, "messo": "auto", "fatto": false}
	S.pila = []
	a.pila = []
	var rossi := 0
	var blu := 0
	for k in a.scop:
		if AU_PIANI[k].col == "r":
			rossi += 1
		else:
			blu += 1
	if rossi >= 3 or blu >= 3:
		a.riposa = true
		nota("%s riposa." % g.nome)
		S.ult = {"tipo": "riposo", "g": i}
		# in ordine: cometa dell'ultima carta, Focus (una carta Cielo), Diario
		var pila := []
		pila.append({"k": "rimescola"})
		pila.append({"k": "diario"})
		pila.append({"k": "tok", "t": "FOCUS"})
		if AU_PIANI[a.scop[-1]].cometa:
			pila.append({"k": "tok", "t": "CO"})
		a.pila = pila
		return
	a.riposa = false
	if a.mazzo.is_empty():
		a.mazzo = range(6).filter(func(x): return not a.scop.has(x))
		a.mazzo.shuffle()
	var p: int = a.mazzo.pop_front()
	a.scop.append(p)
	var pi: Dictionary = AU_PIANI[p]
	a.ultimo = pi.id
	nota("%s scopre un Piano %s (valore %d)." % [g.nome, "rosso" if pi.col == "r" else "blu", pi.ag])
	S.ult = {"tipo": "piano", "g": i, "k": pi.id}
	var pila := []
	# seconda il primo passo: l'azione (decisa dopo il movimento del segnalino)
	pila.append({"k": "piano", "p": p})
	if pi.ag > 0:
		pila.append({"k": "marc", "n": pi.ag})
	a.pila = pila

## Esegue i passi dell'Automa finché non serve una domanda al giocatore. true: turno finito
func _au_passi(i: int) -> bool:
	var a: Dictionary = S.g[i].au
	var giri := 0
	while not a.pila.is_empty():
		giri += 1
		if giri > 300:
			push_error("ciclo infinito nell'Automa")
			a.pila = []
			return true
		var st: Dictionary = a.pila[-1]
		if not _au_passo(i, st):
			return false
		if S.fine:
			return true
	return true

func _au_spingi(i: int, toks: Array) -> void:
	var a: Dictionary = S.g[i].au
	for k in range(toks.size() - 1, -1, -1):
		a.pila.append({"k": "tok", "t": toks[k]})

## Un passo. false: aspetta la risposta del giocatore
func _au_passo(i: int, st: Dictionary) -> bool:
	var g: Dictionary = S.g[i]
	var a: Dictionary = g.au
	match st.k:
		"tok":
			a.pila.pop_back()
			_au_token(i, st.t)
		"marc":
			a.pila.pop_back()
			_au_muovi(i, st.n)
		"piano":
			a.pila.pop_back()
			var pi: Dictionary = AU_PIANI[st.p]
			var primo := false
			if pi.has("sp"):
				var serve: int = pi.sp.length()
				var gl: String = pi.sp.substr(0, 1)
				if S.gilde[gl][i] >= serve and not _au_candidati(i, AU_FILA[gl], "prendi").is_empty():
					S.gilde[gl][i] -= serve
					nota("%s spende %d Influenza %s." % [g.nome, serve, COLORE_GILDA[gl]])
					primo = true
					_au_spingi(i, pi.a1)
			elif pi.has("lav"):
				var c := ""
				for x in pi.lav:
					if g.lav[x] > 0 and not _au_candidati(i, AU_LAV_FILA[x], "lav", x).is_empty():
						c = x
						break
				if c != "":
					primo = true
					a.pila.append({"k": "lav", "c": c})
			if not primo:
				_au_spingi(i, pi.a2)
		"rimescola":
			a.pila.pop_back()
			a.mazzo = range(6)
			a.mazzo.shuffle()
			a.scop = []
			a.riposa = false
		"cometa":
			a.pila.pop_back()
			_au_cometa(i)
		"diario":
			a.pila.pop_back()
			var costo := 1
			var cu := _au_colonna(S.g[_au_umano()].pos)
			var ca := _au_colonna(g.pos)
			if ca == cu:
				costo = 2
			elif ca > cu:
				costo = 3
			a.pila.append({"k": "diario_extra", "costo": costo})
			_au_diario(i)
		"diario_extra":
			a.pila.pop_back()
			if S.gilde.k[i] >= st.costo and not _au_archi(i).is_empty():
				S.gilde.k[i] -= st.costo
				nota("%s spende %d Influenza nera per un passo in più nel Diario." % [g.nome, st.costo])
				_au_diario(i)
		"gilda":
			a.pila.pop_back()
			S.gilde[st.gl][i] += 1
			nota("%s mette 1 Influenza nella Gilda %s." % [g.nome, NOMI_GILDA[st.gl]])
		"carta", "lav":
			return _au_su_carta(i, st)
		"infc":
			a.pila.pop_back()
			for c in _au_colori_da(au_colore(i)):
				var f: String = AU_FILA[c]
				var cand := _au_candidati(i, f, "inf")
				if not cand.is_empty():
					var sl: Dictionary = S.fila[f][cand[0]]
					sl.inf = i
					nota("%s mette la sua Influenza su %s." % [g.nome, nome_carta(sl.k)])
					break
		"tess":
			a.pila.pop_back()
			var colori: Array = _au_colori_da(au_colore(i)) if st.c == "a" else [st.c]
			for c in colori:
				var lista: Array = AU_TESS[c].filter(func(x): return S.migl[x] > 0)
				if lista.is_empty():
					continue
				var tt: String = _au_ordine(AU_TESS[c], au_somma(i)).filter(func(x): return S.migl[x] > 0)[0]
				_au_metti_tessera(i, tt)
				break
		"rosa":
			a.pila.pop_back()
			var da := AU_ROSA.find(AU_PIANI[a.scop[-1]].rosa if not a.scop.is_empty() else "p0")
			for k in 10:
				var tt: String = AU_ROSA[(da + k) % 10]
				if S.migl[tt] > 0:
					_au_metti_tessera(i, tt)
					break
		"isp":
			a.pila.pop_back()
			var pref: int = AU_ISP[AU_RIGA[a.marc]]
			for k in 4:
				var s := (pref + k) % 4
				var sl: Dictionary = S.fila.ispirazione[s]
				if sl.k != "":
					a.pila.append({"k": "carta", "f": "ispirazione", "cand": [s]})
					break
		"recupera":
			a.pila.pop_back()
			_au_recupera(i)
		"pesca":
			a.pila.pop_back()
			if not S.mazzi[st.f].is_empty():
				var id: String = S.mazzi[st.f].pop_front()
				a.prese[st.f].append(id)
				nota("%s pesca e tiene %s." % [g.nome, nome_carta(id)])
		_:
			a.pila.pop_back()
	return true

func _au_token(i: int, t: String) -> void:
	var a: Dictionary = S.g[i].au
	if t.begins_with("I:") and t != "I:a":
		a.pila.append({"k": "gilda", "gl": t.substr(2)})
		return
	match t:
		"S", "P":
			a.pila.append({"k": "marc", "n": 1})
		"J":
			a.pila.append({"k": "diario"})
		"ND":
			a.pila.append({"k": "tess", "c": "a"})
		"R", "W":
			a.pila.append({"k": "recupera"})
		"D", "IC":
			a.pila.append({"k": "infc"})
		"I:a":
			var c := au_colore(i)
			a.pila.append({"k": "gilda", "gl": "k" if c == "g" else c})
		"C:t", "Cf:t":
			a.pila.append({"k": "carta", "f": "abitante"})
		"C:l":
			a.pila.append({"k": "carta", "f": "terra"})
		"C:w":
			a.pila.append({"k": "carta", "f": "acqua"})
		"C3:l":
			a.pila.append({"k": "pesca", "f": "terra"})
		"C3:w":
			a.pila.append({"k": "pesca", "f": "acqua"})
		"C:s", "C:s-1", "C:s=0", "FOCUS":
			a.pila.append({"k": "carta", "f": "cielo"})
		"C:i":
			a.pila.append({"k": "isp"})
		"CO":
			a.pila.append({"k": "cometa"})
		"FIN", "U:p", "Uf:p":
			a.pila.append({"k": "rosa"})
		"U:a":
			a.pila.append({"k": "tess", "c": "a"})
		_:
			if t.begins_with("U:") or t.begins_with("Uf:"):
				a.pila.append({"k": "tess", "c": t.substr(t.length() - 1)})

func _au_cometa(i: int) -> void:
	var a: Dictionary = S.g[i].au
	if a.comete < 10:
		a.comete += 1
		nota("%s guadagna una Cometa (%d)." % [S.g[i].nome, a.comete])

func _au_muovi(i: int, n: int) -> void:
	var a: Dictionary = S.g[i].au
	for k in n:
		var prima: int = a.marc
		a.marc = (a.marc + 1) % 8
		if prima == 4:
			_au_cometa(i)

## Slot possibili in una fila, in ordine di priorità. modo: prendi, inf, lav
func _au_candidati(i: int, f: String, modo: String, c := "") -> Array:
	var lista: Array = _au_ordine(AU_CENTRO[f], au_somma(i))
	return lista.filter(func(s):
		var sl: Dictionary = S.fila[f][s]
		if sl.k == "":
			return false
		match modo:
			"inf":
				return sl.inf < 0
			"lav":
				return not sl.lav.any(func(w): return w.c == c)
		return true)

## Prende una carta o mette un lavoratore: se la carta ha l'Influenza del giocatore, lui decide
func _au_su_carta(i: int, st: Dictionary) -> bool:
	var g: Dictionary = S.g[i]
	var a: Dictionary = g.au
	var f: String = st.get("f", AU_LAV_FILA.get(st.get("c", ""), ""))
	if not st.has("cand"):
		st.cand = _au_candidati(i, f, "lav" if st.k == "lav" else "prendi", st.get("c", ""))
	if not st.has("pos"):
		st.pos = 0
	while st.pos < st.cand.size():
		var s: int = st.cand[st.pos]
		var sl: Dictionary = S.fila[f][s]
		if sl.k == "":
			st.pos += 1
			continue
		if sl.inf >= 0 and sl.inf != i and not automa(sl.inf) and not st.get("ok", false):
			# il giocatore sceglie: lasciar fare (e guadagnare) o negare (pagando)
			var j: int = sl.inf
			var uj: Dictionary = S.g[j]
			var altre: bool = st.pos < st.cand.size() - 1
			var o := [{"t": "Lascia fare e prendi 1 Argento", "x": "S"}, {"t": "Lascia fare e prendi 1 Provvista", "x": "P"}]
			if altre and uj.S > 0:
				o.append({"t": "Negagliela: paghi 1 Argento", "x": "-S"})
			if altre and uj.P > 0:
				o.append({"t": "Negagliela: paghi 1 Provvista", "x": "-P"})
			S.au_turno = i
			S.att = j
			_chiedi(j, "nega", o, {"titolo": "%s vuole questa carta" % g.nome, "img": sl.k, "fila": f, "s": s,
				"testo": "C'è la tua Influenza: lascia fare e guadagna, oppure paga per mandare l'Automa alla carta dopo."})
			return false
		st.ok = false
		a.pila.pop_back()
		if st.k == "lav":
			g.lav[st.c] -= 1
			sl.lav.append({"c": st.c, "da": i, "turno": S.turno})
			nota("%s mette un lavoratore %s su %s." % [g.nome, NOME_LAV[st.c], nome_carta(sl.k)])
			S.ult = {"tipo": "lav", "g": i, "fila": f, "s": s}
			_au_spingi(i, T.slot[f][s].az.filter(func(x): return x != "PP3"))
		else:
			var id: String = sl.k
			if sl.inf >= 0:
				S.g[sl.inf].inf += 1
			for w in sl.lav:
				g.lav[w.c] += 1
			S.fila[f][s] = _slot(null)
			a.prese[f].append(id)
			nota("%s prende %s." % [g.nome, nome_carta(id)])
			S.ult = {"tipo": "carta", "g": i, "k": id}
		return true
	a.pila.pop_back()
	return true

## La risposta del giocatore alla domanda dell'Automa
func _au_risposta(j: int, o: Dictionary) -> void:
	var i: int = S.au_turno
	S.att = i
	S.au_turno = -1
	var a: Dictionary = S.g[i].au
	var st: Dictionary = a.pila[-1]
	var uj: Dictionary = S.g[j]
	match o.x:
		"S", "P":
			uj[o.x] += 1
			st.ok = true
			nota("%s lascia fare e prende 1 %s." % [uj.nome, "Argento" if o.x == "S" else "Provvista"])
		"-S", "-P":
			uj[o.x.substr(1)] -= 1
			st.pos += 1
			nota("%s paga 1 %s e la nega." % [uj.nome, "Argento" if o.x == "-S" else "Provvista"])

func _au_metti_tessera(i: int, t: String) -> void:
	var g: Dictionary = S.g[i]
	var a: Dictionary = g.au
	S.migl[t] -= 1
	var n: int = T.tessere[t].forma.size()
	var celle := []
	var cop := []
	for k in n:
		if a.cella < AU_CAROVANA.size():
			celle.append(a.cella)
			if AU_CAROVANA[a.cella][2] != "":
				cop.append(AU_CAROVANA[a.cella][2])
			a.cella += 1
	a.car.append({"t": t, "celle": celle})
	nota("%s aggiunge alla carovana la Miglioria %s." % [g.nome, testo_tessera(t)])
	S.ult = {"tipo": "tessera", "g": i, "t": t}
	_au_spingi(i, cop)

func _au_recupera(i: int) -> void:
	var g: Dictionary = S.g[i]
	var scelte := []
	for t in ["abitante", "terra", "acqua", "ispirazione"]:
		for s in 4:
			var sl: Dictionary = S.fila[t][s]
			for k in sl.lav.size():
				var w: Dictionary = sl.lav[k]
				if w.da == i and w.turno != S.turno:
					scelte.append([t, s, k, w.c])
	if scelte.is_empty():
		return
	var ordine := ["g"]
	for c in _au_colori_da(au_colore(i)):
		if c != "g" and c != "k":
			ordine.append(c)
	for c in ordine:
		var di := scelte.filter(func(x): return x[3] == c)
		if di.is_empty():
			continue
		var x: Array = di[0]
		var sl: Dictionary = S.fila[x[0]][x[1]]
		sl.lav.remove_at(x[2])
		g.lav[c] += 1
		nota("%s riprende un lavoratore %s." % [g.nome, NOME_LAV[c]])
		return

func _au_archi(i: int) -> Array:
	var g: Dictionary = S.g[i]
	var r := []
	for k in T.archi.size():
		var ar: Dictionary = T.archi[k]
		if ar.da != g.pos:
			continue
		var fin: bool = T.nodi[ar.a].get("fin", false)
		if fin and S.g.any(func(x): return x.pos == ar.a):
			continue
		if fin and ar.req != null and str(ar.req).begins_with("spendi:"):
			continue
		r.append(k)
	return r

func _au_diario(i: int) -> void:
	var g: Dictionary = S.g[i]
	var a: Dictionary = g.au
	var archi := _au_archi(i)
	if archi.is_empty():
		return
	var rossi := 0
	var blu := 0
	for k in a.scop:
		if AU_PIANI[k].col == "r":
			rossi += 1
		else:
			blu += 1
	var alto := blu > rossi
	if blu == rossi and not a.scop.is_empty():
		alto = AU_PIANI[a.scop[-1]].col == "b"
	archi.sort_custom(func(x, y): return T.nodi[T.archi[x].a].xy[1] < T.nodi[T.archi[y].a].xy[1])
	var ar: Dictionary = T.archi[archi[0] if alto else archi[-1]]
	g.pos = ar.a
	nota("%s avanza nel Diario: %s." % [g.nome, nome_nodo(ar.a)])
	S.ult = {"tipo": "diario", "g": i, "nodo": ar.a}
	for k in 4:
		var v: Array = T.verdi[k]
		if S.verdi[k] and (v[0] == ar.a or v[1] == ar.a):
			S.verdi[k] = false
			g.lav.g += 1
			nota("%s prende il lavoratore verde." % g.nome)
	var nodo: Dictionary = T.nodi[ar.a]
	var eff: Array = T.diario[S.diario[ar.a]] if nodo.eff is String else nodo.eff
	_au_spingi(i, eff)
	if nodo.get("fin", false) and S.fine_da < 0:
		S.fine_da = S.att
		S.ultimi = S.n + 1
		nota("%s raggiunge l'ultima colonna del Diario: comincia l'ultimo giro!" % g.nome)

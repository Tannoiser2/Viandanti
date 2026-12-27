class_name Vista
## Quello che si vede della partita: uguale per tavolo, ospiti online e telefoni.
## Di nascosto c'è solo l'ordine dei mazzi.

static func fai(m: Motore) -> Dictionary:
	var S := m.S
	var v = {"n": S.ev, "nd": S.nd, "att": S.att, "giro": S.giro, "turno": S.turno, "fine": S.fine, "ultimi": S.ultimi, "fila": S.fila, "migl": S.migl, "diario": S.diario,
		"verdi": S.verdi, "gilde": S.gilde, "ult": S.ult, "log": S.log.slice(-80), "g": [], "mani": {}, "mazzi_n": {}, "punti_ora": []}
	for t in S.mazzi:
		v.mazzi_n[t] = S.mazzi[t].size()
	for i in S.n:
		var g: Dictionary = S.g[i]
		var x := g.duplicate()
		x.erase("pend")
		x.erase("uso")
		x.k = "" if g.pend == null else g.pend.k
		v.g.append(x)
		v.punti_ora.append(m.conta(i).tot)
		if not g.get("ia", false):
			v.mani[g.uid if g.uid != "" else "io%d" % i] = {"i": i, "pend": g.pend}
	if S.fine:
		v.punti = S.punti
		v.classifica = S.classifica
		v.storia = S.storia
	return v

## Un motore ricostruito da quello che si vede: serve al Consiglio per chi gioca da ospite
static func motore(v: Dictionary, io: int) -> Motore:
	var m := Motore.new()
	m.vede = false
	var gg := []
	for x in v.g:
		var g: Dictionary = x.duplicate(true)
		g.pend = null
		g.uso = {}
		gg.append(g)
	var mazzi := {}
	for t in v.mazzi_n:
		var l := []
		for k in v.mazzi_n[t]:
			l.append("")
		mazzi[t] = l
	m.S = {"n": gg.size(), "att": v.att, "giro": v.giro, "turno": v.turno, "fine": false, "ultimi": v.ultimi, "fine_da": -1, "fila": v.fila.duplicate(true), "migl": v.migl.duplicate(),
		"diario": v.diario, "verdi": v.verdi.duplicate(), "gilde": v.gilde.duplicate(true), "g": gg, "mazzi": mazzi, "pila": [], "ct": {}, "log": [], "storia": [], "nd": 0, "ev": 0,
		"punti": [], "classifica": [], "ult": {}, "promo": true, "giocate": 0}
	return m

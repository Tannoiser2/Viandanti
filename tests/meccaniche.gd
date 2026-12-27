extends SceneTree
## Prove mirate delle regole: collegamenti dell'Acqua, carovana, punti, Diario, Influenza.
var errori := 0
func ok(c: bool, t: String) -> void:
	if not c:
		errori += 1
		print("ERRORE: ", t)
	else:
		print("ok: ", t)
func _init() -> void:
	Motore.carica()
	seed(1)
	var m := Motore.new()
	m.nuova([{"nome": "A"}, {"nome": "B"}])
	var S := m.S
	var a: Dictionary = S.g[0]
	# partenza
	ok(a.P == 2 and a.S == 3 and S.gilde.b[0] == 1 and S.gilde.y[1] == 1 and S.gilde.b[1] == 1, "risorse di partenza")
	ok(m.riserva_dadi(0).size() == 3, "tre dadi in mano")
	# punti dei tag principali
	var t := m.tag(0)
	ok(t.citta == 1 and t.porto == 1 and t.stelle == 1, "la plancia conta come Città, Porto e Stella")
	ok(Motore.SERIE_PV[2] == 2 and Motore.SERIE_PV[5] == 8 and Motore.SERIE_PV[7] == 16, "tabella dei tag principali")
	# collegamenti: acqua_00 dopo il Porto della plancia: fulmini 1 e 2 -> Influenza gialla e Argento
	var s0: int = a.S
	var inf0: int = S.gilde.y[0]
	S.att = 0
	a.pend = null
	S.pila = []
	S.ct = {"sconto": {"S": 0, "P": 0}, "messo": "prova"}
	m._aggiungi(0, "acqua_00")
	m._avanza()
	ok(a.S == s0 + 1 + 3 and S.gilde.y[0] == inf0 + 1, "collegamenti e effetto del Mare aperto (%d Argento)" % a.S)
	# carovana: y3 dritta in colonna 1 (alza 1 -> 2, cammello sul 2)
	a.car = [{"t": "y3", "col": 1, "riga": 3, "f": false}]
	ok(m.raggiungibili(0, 1).has(2), "la freccia alza l'1 a 2")
	ok(m.carovana(0, 2).a.has("cammello"), "il 2 ha il cammello")
	a.car.append({"t": "y3", "col": 2, "riga": 2, "f": false})
	ok(m.raggiungibili(0, 1).has(3), "le frecce si concatenano: 1 -> 2 -> 3")
	ok(not m.raggiungibili(0, 6).has(1), "i dadi non girano")
	# maggioranza delle comete
	a.cielo = [{"k": "cielo_06", "t": 0}]
	S.g[1].cielo = [{"k": "cielo_03", "t": 0}]
	var p := m.conta(0)
	ok(p.dett_cielo[1][1] == 4, "con più comete una Cometa vale 4")
	ok(m.pv_cielo(1, "cielo_03", m.tag(1), false) == 2, "senza maggioranza vale il numero stampato")
	# Sole e Luna
	a.cielo = [{"k": "cielo_36", "t": 0}, {"k": "cielo_09", "t": 0}]
	ok(m.conta(0).dett_cielo[1][1] == 7, "Sole con la Luna vale 7")
	# Diario: requisiti
	a.pos = "A1"
	ok(not m.requisito_ok(0, "n:k:abitante:2"), "1 Abitante non basta per 2")
	a.base.C = "abitanti_15"
	ok(m.requisito_ok(0, "n:k:abitante:2"), "2 Abitanti con quello della plancia")
	# Influenza su una carta: chi la usa paga
	S.fila.terra[0].inf = 1
	var b: Dictionary = S.g[1]
	var sa: int = a.S
	m._paga_inf(0, S.fila.terra[0])
	ok(a.S == sa - 1 and b.S == 4, "si paga 1 Argento all'Influenza dell'altro")
	# fine: chi entra nell'ultima colonna fa giocare un ultimo turno a tutti
	var m2 := Motore.new()
	m2.nuova([{"nome": "A"}, {"nome": "B"}, {"nome": "C"}])
	m2.S.g[0].pos = "I1"
	m2.S.g[0].pend = null
	m2.S.gilde.k[0] = 2
	m2.S.pila = []
	m2.S.ct = {"sconto": {"S": 0, "P": 0}, "messo": "prova"}
	m2._f_diario(0, {"arco": m2.T.archi.map(func(x): return x.da + x.a).find("I1J2")}, {"extra": false})
	ok(m2.S.ultimi == 4 and m2.S.g[0].pos == "J2", "fine annunciata")
	var turni := 0
	m2.S.pila = []
	m2._avanza()
	while not m2.S.fine and turni < 50:
		var i: int = m2.S.att
		var pe = m2.S.g[i].pend
		var k := 0
		if pe.k == "turno":
			for z in pe.opz.size():
				if pe.opz[z].m == "riposo":
					k = z
		elif pe.k == "pool":
			k = pe.opz.size() - 1
		m2.rispondi(i, k)
		if pe.k == "turno":
			turni += 1
	ok(m2.S.fine and turni == 3, "dopo la fine ognuno fa un turno (%d)" % turni)
	print("ERRORI: %d" % errori)
	quit()

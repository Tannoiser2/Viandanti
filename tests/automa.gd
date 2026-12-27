extends SceneTree
## Partite in solitario contro l'Automa (IA Spaziale): l'IA gioca la parte dell'umano.
func _init() -> void:
	Motore.carica()
	var n_partite := int(OS.get_environment("PARTITE")) if OS.get_environment("PARTITE") != "" else 6
	var liv := int(OS.get_environment("LIV")) if OS.get_environment("LIV") != "" else 2
	var errori := 0
	for p in n_partite:
		seed(p * 17 + 3)
		var gg := [{"nome": "Umano", "ia": true, "liv": liv}, {"nome": "Automa", "ia": true, "auto": true}]
		var m := Motore.new()
		m.nuova(gg)
		var passi := 0
		var nega := 0
		while not m.S.fine and passi < 4000:
			var i: int = m.S.att
			if m.S.g[i].pend == null:
				print("ERRORE: nessuna decisione in attesa, att ", i)
				errori += 1
				break
			if m.S.g[i].pend.k == "nega":
				nega += 1
			var k := IA.scegli(m, i)
			m.rispondi(i, k)
			passi += 1
		var a: Dictionary = m.S.g[1].au
		if not m.S.fine:
			errori += 1
			print("ERRORE: partita non finita")
		print("partita %d: turni %d, punti %s, domande %d, pos %s, comete %d, prese %s, carovana %d, gilde %s" % [p, m.S.giocate, m.S.punti.map(func(x): return x.tot) if m.S.fine else [], nega,
			m.S.g.map(func(g): return g.pos), a.comete, a.prese.keys().map(func(k): return "%s:%d" % [k, a.prese[k].size()]), a.car.size(), [m.S.gilde.k, m.S.gilde.y, m.S.gilde.b]])
		if p == 0 and m.S.fine:
			print("  automa: ", m.S.punti[1])
	print("ERRORI: ", errori)
	quit()

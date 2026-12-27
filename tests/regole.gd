extends SceneTree
## Partite con scelte a caso: il motore non deve mai bloccarsi e la partita deve finire.
func _init() -> void:
	Motore.carica()
	var tot := 0
	var turni := 0
	var n_partite := int(OS.get_environment("PARTITE")) if OS.get_environment("PARTITE") != "" else 30
	for p in n_partite:
		seed(p * 7919 + 13)
		var n := 1 + p % 4
		if n == 1:
			n = 2
		var gg := []
		for k in n:
			gg.append({"nome": "G%d" % k})
		var m := Motore.new()
		m.nuova(gg)
		var passi := 0
		while not m.S.fine and passi < 20000:
			var i: int = m.S.att
			var pend = m.S.g[i].pend
			if pend == null:
				push_error("nessuna domanda al passo %d" % passi)
				break
			var n_o: int = pend.opz.size()
			var scelta := randi() % n_o
			# il riposo solo se serve, per far durare le partite il giusto
			if pend.k == "turno" and n_o > 1 and pend.opz[scelta].m == "riposo" and randf() < 0.7:
				scelta = randi() % (n_o - 1)
			if pend.k == "pool" and randf() < 0.85:
				scelta = randi() % maxi(1, n_o - 1)
			if not m.rispondi(i, scelta):
				push_error("risposta rifiutata")
				break
			passi += 1
			if passi % 100 == 0: print("passo ", passi, " giro ", m.S.giro, " k ", pend.k, " pila ", m.S.pila.size())
		if not m.S.fine:
			push_error("partita %d non finita (giro %d, pos %s)" % [p, m.S.giro, m.S.g.map(func(g): return g.pos)])
		else:
			tot += 1
			turni += m.S.giocate
			print("partita %d: %d giocatori, %d turni, punti %s" % [p, n, m.S.giocate, m.S.punti.map(func(x): return x.tot)])
	print("FINITE %d su %d, turni medi %.1f" % [tot, n_partite, float(turni) / maxi(1, tot)])
	quit()

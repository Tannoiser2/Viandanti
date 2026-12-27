extends SceneTree
## Partite fra giocatori artificiali: durata, punteggi e tempo di ragionamento.
func _init() -> void:
	Motore.carica()
	var n_partite := int(OS.get_environment("PARTITE")) if OS.get_environment("PARTITE") != "" else 4
	var n_g := int(OS.get_environment("GIOCATORI")) if OS.get_environment("GIOCATORI") != "" else 2
	var livelli: Array = Array(OS.get_environment("LIVELLI").split(",")) if OS.get_environment("LIVELLI") != "" else ["3", "3", "3", "3"]
	for p in n_partite:
		seed(p * 31 + 7)
		var gg := []
		for k in n_g:
			gg.append({"nome": "IA%d" % k, "ia": true, "liv": int(livelli[k])})
		var m := Motore.new()
		m.nuova(gg)
		var t0 := Time.get_ticks_msec()
		var lento := 0
		var passi := 0
		while not m.S.fine and passi < 3000:
			var i: int = m.S.att
			var t1 := Time.get_ticks_msec()
			var k := IA.scegli(m, i)
			lento = maxi(lento, Time.get_ticks_msec() - t1)
			m.rispondi(i, k)
			passi += 1
		var tm := (Time.get_ticks_msec() - t0) / 1000.0
		print("partita %d: turni %d (%.1f a testa), punti %s, pos %s, %.1fs, decisione più lenta %d ms" % [p, m.S.giocate, float(m.S.giocate) / n_g, m.S.punti.map(func(x): return x.tot), m.S.g.map(func(g): return g.pos), tm, lento])
		if p == 0:
			for i in n_g:
				print("  ", m.S.g[i].nome, " ", m.S.punti[i], " terra ", m.S.g[i].terra.size(), " acqua ", m.S.g[i].acqua.size(), " cielo ", m.S.g[i].cielo.size(), " migl ", m.S.g[i].car.size(), " isp ", m.S.g[i].isp.size())
	quit()

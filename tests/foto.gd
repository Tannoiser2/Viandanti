extends SceneTree
## Fotografie dell'interfaccia. xvfb-run godot --path . -s tests/foto.gd -- LARGxALT cartella scena [giri] [seme]
var main
var cart := ""
var pref := ""
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var p := a[0].split("x")
	cart = a[1]
	pref = a[0]
	DirAccess.make_dir_recursive_absolute(cart)
	root.size = Vector2i(int(p[0]), int(p[1]))
	_giro.call_deferred(a)
func scatta(n: String) -> void:
	for i in 30:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("%s/%s_%s.jpg" % [cart, pref, n], .88)
## fa giocare l'IA per tutti finché tocca a me (posto io) a quel turno, o finché la domanda è quella cercata
func avanza(turni: int, fermo := "") -> void:
	var lim := 3000
	while lim > 0 and not main.m.S.fine:
		lim -= 1
		var S: Dictionary = main.m.S
		var d: Dictionary = S.g[S.att].pend
		if S.att == main.io and S.giocate >= turni and ((fermo == "" and d.k == "turno") or d.k == fermo):
			break
		main.m.rispondi(S.att, IA.scegli(main.m, S.att))
	main._cambiato()
func _giro(a: Array) -> void:
	seed(int(a[4]) if a.size() > 4 else 12)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var p: PackedStringArray = a[0].split("x")
	DisplayServer.window_set_size(Vector2i(int(p[0]), int(p[1])))
	root.size = Vector2i(int(p[0]), int(p[1]))
	await process_frame
	var sc: String = a[2]
	match sc:
		"menu":
			await scatta("menu")
		"partita":
			main.scelte.posti = [{"t": "ia", "liv": 2, "nome": ""}, {"t": "ia", "liv": 3, "nome": ""}, {"t": "no", "liv": 2, "nome": ""}]
			main.scelte.svelta = true
			main.modo = "ia"
			main._comincia()
			main.set_process(false)
			await scatta("inizio")
			avanza(int(a[3]) if a.size() > 3 else 12)
			await scatta("metà")
			avanza(int(a[3]) * 2 if a.size() > 3 else 24, "carta")
			await scatta("carta")
		"automa":
			main.scelte.posti = [{"t": "bot", "liv": 2, "nome": ""}, {"t": "no", "liv": 2, "nome": ""}, {"t": "no", "liv": 2, "nome": ""}]
			main.scelte.svelta = true
			main._prepara()
			await scatta("menu_automa")
			main._comincia()
			main.set_process(false)
			avanza(int(a[3]) if a.size() > 3 else 20)
			main._cambiato()
			main.tav.visto = 1
			main.tav.queue_redraw()
			await scatta("automa")
			avanza(1, "nega")
			for prova in 8:
				if not main.m.S.fine:
					break
				main._comincia()
				main.set_process(false)
				avanza(1, "nega")
			main.tav.visto = 0
			main._cambiato()
			await scatta("automa_nega")
		"regole":
			for q in [0, 2, 9, 14, 16, 20, 21, 23]:
				main._pag = q
				main._apri("regole")
				await scatta("regole_%02d" % q)
		"tutorial":
			main._avvia_tutorial()
			main.set_process(false)
			for k in 60:
				var g: Guida = main.guida
				var ps := g.passo()
				if ps.is_empty():
					break
				main._mostra()
				if k in [0, 3, 5, 7, 9, 13, 15, 19, 23, 24]:
					await scatta("tutorial_%02d" % k)
				if not ps.has("k"):
					g.avanti()
				var S: Dictionary = main.m.S
				# fa giocare l'avversario quando tocca a lui
				while not S.fine and S.att != 0:
					var c := g.copione(main.m)
					if c < 0:
						c = IA.scegli(main.m, S.att)
					main.m.rispondi(S.att, c)
				var pe = main.m.S.g[0].pend
				if pe != null and ps.has("k"):
					var ob := g.obbligata(pe)
					if ob < 0:
						print("PASSO ", g.q, " ", ps.tit, ": opzione non trovata per ", pe.k, " ", pe.opz.map(func(o): return o.t))
						ob = IA.scegli(main.m, 0)
					main.v = Vista.fai(main.m)
					main._rispondi(ob)
			main._cambiato()
			await scatta("tutorial_libero")
		"prepara":
			main.scelte.posti = [{"t": "gioc", "liv": 2, "nome": "Marco"}, {"t": "ia", "liv": 3, "nome": ""}, {"t": "no", "liv": 2, "nome": ""}]
			main.scelte.dove = "tv"
			main._prepara()
			await scatta("prepara_tv")
			main.scelte.posti = [{"t": "gioc", "liv": 2, "nome": "Giulia"}, {"t": "gioc", "liv": 2, "nome": ""}, {"t": "ia", "liv": 1, "nome": ""}]
			main.scelte.dove = "qui"
			main._prepara()
			await scatta("prepara_qui")
			main.scelte.posti = [{"t": "bot", "liv": 2, "nome": ""}, {"t": "no", "liv": 2, "nome": ""}, {"t": "no", "liv": 2, "nome": ""}]
			main._prepara()
			await scatta("prepara_bot")
		"qui":
			main.scelte.posti = [{"t": "gioc", "liv": 2, "nome": "Giulia"}, {"t": "ia", "liv": 2, "nome": ""}, {"t": "no", "liv": 2, "nome": ""}]
			main.scelte.dove = "qui"
			main.scelte.svelta = true
			main._comincia()
			main.set_process(false)
			var lim := 400
			while lim > 0 and not main.m.S.fine:
				lim -= 1
				var S: Dictionary = main.m.S
				var gi: Dictionary = S.g[S.att]
				if str(gi.uid).begins_with("loc") and gi.pend.k == "turno" and S.giocate > 3:
					break
				main.m.rispondi(S.att, IA.scegli(main.m, S.att))
			main._cambiato()
			await scatta("qui_turno")
		"fine":
			main.scelte.posti = [{"t": "ia", "liv": 2, "nome": ""}, {"t": "no", "liv": 2, "nome": ""}, {"t": "no", "liv": 2, "nome": ""}]
			main.modo = "ia"
			main._comincia()
			main.set_process(false)
			main.m.S.g[main.io].ia = true
			avanza(99999)
			main._cambiato()
			await scatta("fine")
	quit()

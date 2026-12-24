extends Node
## Fotos de todas las pantallas de la interfaz:  -- --pantallas=<carpeta> [--tactil] [--solo=hud,menus,mini,endless,guardia,lecciones] [--juego=gen+panel]
var main: Node
var dirn: String = ""
var juego: String = ""         # solo estos minijuegos
var vueltas: int = 0            # --vueltas=N: abre, gana y cierra los minijuegos N veces seguidas para ver si algo se traba

func run(m: Node) -> void:
	main = m
	var solo: String = "hud,menus,mini,endless"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--pantallas="):
			dirn = a.substr(12)
		elif a.begins_with("--solo="):
			solo = a.substr(7)
		elif a.begins_with("--juego="):
			juego = a.substr(8)
		elif a.begins_with("--vueltas="):
			vueltas = int(a.substr(10))
	DirAccess.make_dir_recursive_absolute(dirn)
	await _s(0.5)
	if solo.contains("hud"):
		await _hud()
	if solo.contains("menus"):
		await _menus()
	if solo.contains("mini"):
		await _mini()
	if solo.contains("endless"):
		await _endless()
	if solo.contains("guardia"):
		await _guardia()
	if solo.contains("lecciones"):
		await _lecciones()
	print("[pantallas] listas")
	get_tree().quit()

func _s(t: float) -> void:
	await get_tree().create_timer(t, true).timeout

func _foto(n: String, espera: float = 0.35) -> void:
	await _s(espera)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dirn.path_join(n + ".png"))

func _pon(x: float, z: float, yaw: float) -> void:
	var p = main.player
	p.global_position = Vector3(x, 0.05, z)
	p.velocity = Vector3.ZERO
	p.yaw = deg_to_rad(yaw)

func _empieza() -> void:
	main.start_game("normal")
	main.menus.close()
	main.boss = null
	main.story.yard = true
	main.attic.cine_done = true
	for e in main.enemies:
		e.set_physics_process(false)

func _hud() -> void:
	_empieza()
	var p = main.player
	await _foto("hud0", 1.2)
	p.owned = {"cuchilla": true, "machete": true, "pistola": true, "escopeta": true}
	p.ammo = {"pistola": 24, "escopeta": 6}
	p.set_weapon("pistola")
	p.coins = 47
	for i in [1, 3, 4]:
		main.story.pick(i)
	for i in [0, 3, 6, 4, 14]:
		main.story.note_read(i)
	_pon(18.0, 6.5, -90)
	await _foto("hud1", 1.4)
	var j := 0
	for e in main.enemies:
		if j < 4:
			e.global_position = Vector3(18.0 + [-6.0, 5.0, 1.0, -3.0][j], 0.05, 6.5 + [0.4, 0.5, 0.7, -0.6][j])
			e.alert = true
			j += 1
	p.hp = 18.0
	p.atk_cd = 0.4
	main.hud.say("Gaspar Kerrol: \"¡Kimey Pinto! No... no, no, no. Esto se termina aquí, cerdo: aquí abajo nadie va a escuchar cómo te hacemos pedazos.\"", 9.0)
	main.hud.acierto()
	await _foto("hud2", 0.12)
	p.hp = 100.0
	_pon(2.8, 14.4, 20)
	main.hud.say("Tomaste la llave inglesa: arranca el generador y gira válvulas.", 5.0)
	await _foto("hud3", 0.9)
	main.attic.set_process(false)
	main.attic.bars_ui.visible = true
	var y: float = 96.0 if main.touch_on else 54.0      # como en attic.gd
	var fila: int = 0
	for q in [["EL CAPATAZ (ZAHIR ROBINSON)  ·  ¡FURIOSO!", 0.72], ["EL ESCRITOR (KIMEY PINTO)  ·  PÁGINAS: 7", 1.0], ["GASPAR KERROL, LÍDER REBELDE", 0.31]]:
		var r: Ui.Jefe = main.attic.rows[fila]
		fila += 1
		r.offset_left = -r.size.x / 2.0
		r.offset_right = r.size.x / 2.0
		r.offset_top = y
		r.visible = true
		r.poner(q[0], q[1], 0.01)
		y += 66.0
	await _foto("jefes")
	for r in main.attic.rows:
		r.visible = false
	main.attic.set_process(true)
	for q in [[2, "nota1"], [14, "nota2"], [24, "nota3"], [9, "nota4"]]:
		main.hud.show_note(main.W.notes[q[0]].t, main.W.notes[q[0]].s, Autores.DE_NOTA[q[0]])
		await _foto(q[1], 1.2)
		main.hud.close_note()
	main.hud.toggle_pause()
	await _foto("pausa")
	main.hud.toggle_pause()
	p.dead = true                    # así se esconden también los botones del celular
	main.hud.show_over(false)
	await _foto("fin1", 1.0)
	main.hud.show_over(true, "La revolución")
	await _foto("fin2", 1.0)
	main.hud.over.visible = false
	p.dead = false
	main.progress.unlock("capataz")
	await _foto("logro", 1.0)

## Las tarjetas que enseñan a jugar, con teclado y con mando (o con los dedos: --tactil).
func _lecciones() -> void:
	_empieza()
	Ajustes.pon("ensena", true)
	var l: Leccion = main.hud.leccion
	_pon(3.0, 14.7, -90)
	for modo in ([""] if main.touch_on else ["", "mando"]):
		Mando.activo = modo == "mando"
		main.hud.cambia_control()
		for k in Leccion.LECCIONES:
			if main.touch_on and Leccion.LECCIONES[k].dedo == "":
				continue
			l._muestra(k)
			l._antes.giro = 0.7
			await _foto("lec%s_%s" % [modo, k], 0.45)
	Mando.activo = false
	l._muestra("mira")
	await _s(0.4)
	l._logrado()
	await _foto("lec_hecho", 0.4)

## El bloqueo con cada arma, un parry de verdad y un golpe parado a medias.
func _guardia() -> void:
	_empieza()
	var p = main.player
	_pon(18.0, 6.5, -90)
	var malo: Node = null
	for e in main.enemies:
		if e.kind == "club":
			malo = e
			break
	malo.global_position = Vector3(19.55, 0.05, 6.5)
	malo.rotation.y = deg_to_rad(90)
	p.ammo = {"pistola": 24, "escopeta": 6}
	for k in ["cuchilla", "machete", "mazo", "pistola", "escopeta", "espada", "hacha", "ballesta", "v_fuego", "b_hielo"]:
		p.owned[k] = true
		p.set_weapon(k)
		await _s(0.45)
		p.guard(true)
		await _foto("g_" + k, 0.3)
		p.guard(false)
		await _s(0.4)
	malo.hp = 500.0
	malo.alert = true
	malo.set_physics_process(true)
	for k in ["espada", "mazo", "cuchilla"]:
		p.set_weapon(k)
		await _s(0.5)
		for q in [["parry", 0.275], ["bloqueo", 0.12]]:
			p.hp = 100.0
			malo.stun = 0.0
			malo.model.stop("aturdido")
			malo.kb = Vector3.ZERO
			malo.global_position = Vector3(19.4, 0.05, 6.5)
			malo.cd = 0.0
			malo.wind = -1.0
			while malo.wind < 0.05:
				await get_tree().physics_frame
			await _foto("g_%s_%s_a" % [k, q[0]], 0.0)
			while malo.wind >= 0.0 and malo.wind < q[1]:
				await get_tree().physics_frame
			var n0: int = p.parries
			var h0: float = p.hp
			p.guard(true)
			while malo.wind >= 0.0:
				await get_tree().physics_frame
			await _foto("g_%s_%s_b" % [k, q[0]], 0.03)
			await _foto("g_%s_%s_c" % [k, q[0]], 0.12)
			print("[guardia] %s %s: parry %d, vida %.1f, bloquea %.0f %%" % [k, q[0], p.parries - n0, p.hp - h0, p.block_of(k) * 100.0])
			await _s(0.4)
			p.guard(false)
			await _s(0.5)

func _menus() -> void:
	var m = main.menus
	m.difficulty()
	await _foto("m_dif")
	for t in Ajustes.PESTANAS:
		main.menus.ajustes(t[0])
		await _foto("m_aj_" + t[0])
	m.achievements()
	await _foto("m_logros")
	m.open_account()
	await _foto("m_cuenta")
	_empieza()
	main.player.coins = 90
	m.shop()
	await _foto("m_tienda")
	m.keypad()
	m.pad_key("4")
	m.pad_key("7")
	await _foto("m_teclado")
	m.wall("4731")
	await _foto("m_pared")
	m.close()

func _aguante() -> void:
	var g = main.minigame
	for k in range(vueltas):
		for id in g.GAMES:
			if juego != "" and not id in juego.split("+"):
				continue
			main._paso = "%d %s abrir" % [k, id]
			g.start(id, func(): pass, "Abrir el candado rojo")
			main._paso = "%d %s cargar" % [k, id]
			var t0: int = Time.get_ticks_msec()
			while g.escena == null and Time.get_ticks_msec() - t0 < 8000:
				await get_tree().process_frame
			if g.escena == null:
				print("[aguante] sin escena: ", main._paso)
			main._paso = "%d %s ver" % [k, id]
			await _s(0.15)
			main._paso = "%d %s ganar" % [k, id]
			while g.active and g.res <= 0.0:
				if g.kind == "hd":
					g.p = 0.999
					g.x = g.z
					g.update(0.016)
				else:
					if g.kind != "ms":
						g.x = g.z
					g.press()
			main._paso = "%d %s final" % [k, id]
			await _s(0.2)
			main._paso = "%d %s cerrar" % [k, id]
			g.close(k % 2 == 0)
			main._paso = "%d %s cerrado" % [k, id]
			await _s(0.05)
	print("[aguante] %d vueltas sin trabarse" % vueltas)

func _mini() -> void:
	if vueltas > 0:
		await _aguante()
		return
	if main.player.global_position.x > 100.0 or main.menus.is_open():
		_empieza()
	_pon(11.2, 10.8, 0)
	await _s(0.6)
	var g = main.minigame
	for id in g.GAMES:
		if juego != "" and not id in juego.split("+"):
			continue
		g.start(id, func(): pass, "Abrir el candado azul")
		var t0: int = Time.get_ticks_msec()
		while g.escena == null:
			await get_tree().process_frame
		var t1: int = Time.get_ticks_msec()
		await _s(0.4)
		var c0: int = Engine.get_process_frames()
		var t2: int = Time.get_ticks_usec()
		await _s(0.8)
		print("[pantallas] %s: carga %d ms, %.0f fps" % [id, t1 - t0, (Engine.get_process_frames() - c0) * 1000000.0 / (Time.get_ticks_usec() - t2)])
		await _foto("j_%s_1" % id, 0.0)
		# a medio hacer
		if g.kind == "hd":
			for i in range(70):
				g.x = g.z - 0.02
				g.hold = true
				await get_tree().process_frame
		elif g.kind == "ms":
			while g.p < 0.55:
				g.press()
				await _s(0.05)
		elif g.need > 1:
			g.x = g.z
			g.press()
			await _s(0.16)
		else:
			g.x = fmod(g.z + 0.5, 1.0)
			g.press()
			await _s(0.10)
		await _foto("j_%s_2" % id, 0.0)
		# y el final
		var antes: float = g.res
		while antes <= 0.0:
			if g.kind == "hd":
				g.x = g.z
				g.p += 0.03
			else:
				if g.kind != "ms":
					g.x = g.z
				g.press()
			await _s(0.05)
			antes = g.res
		await _foto("j_%s_3" % id, 0.45)
		await _s(0.35)
		await _foto("j_%s_4" % id, 0.0)
		g.close(false)
		await _s(0.1)

func _endless() -> void:
	main.menus.close()
	var e = main.endless
	e.ui.lobby()
	await _foto("e_lobby", 0.6)
	e.save.coins = 130
	for t in ["skin", "hat", "blade", "title"]:
		e.ui.shop(t)
		await _foto("e_ropa_" + t)
	for t in [["skin", "hielo"], ["skin", "neon"], ["hat", "copa"], ["blade", "neon"]]:         # la vitrina, con algo que todavía no se compró
		e.ui.shop(t[0], t[1])
		await _foto("e_prueba_%s_%s" % t)
	e.save.loc = [{"ola": 34, "k": 412, "ti": "Matón de corral"}, {"ola": 21, "k": 240, "ti": "Rebelde"}, {"ola": 9, "k": 77, "ti": "Novato"}]
	e.ui.board("loc")
	await _foto("e_tabla")
	main.menus.close()
	e.start()
	await _foto("e_inicio", 1.2)
	var p = main.player
	p.coins = 640
	e.ui.armory()
	await _foto("e_armeria1")
	e.ui.armory(700)
	await _foto("e_armeria2")
	for k in ["w:b_fuego", "w:v_hielo", "w:hacha", "a:mago_f", "s:runico"]:
		e.armory.buy(k)
	main.menus.close()
	e.armory.mana = 60.0
	e.armory.burn = 60
	e.tm = 170
	await _foto("e_cuenta", 0.3)
	e.tm = 1
	await _foto("e_oleada", 0.9)
	await _foto("e_pelea", 4.0)
	e.game_over()
	await _foto("e_fin", 0.6)

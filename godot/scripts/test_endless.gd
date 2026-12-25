extends Node
## Autoprueba del modo Endless:  -- --endless [--shot=carpeta/nombre] [--srv=http://127.0.0.1:8137]
## Con --medir solo mide el rendimiento con 30 enemigos y qué parte pesa.

var main: Node
var ed: Node
var fails: int = 0

func run(m: Node) -> void:
	main = m
	ed = m.endless
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _wait(10)
	if OS.get_cmdline_user_args().has("--medir"):
		await _bench()
		get_tree().quit()
		return
	await _test()
	print("ENDLESS FALLAS: ", fails)
	get_tree().quit(1 if fails > 0 else 0)

func _check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
	print(("ok    " if ok else "FALLA ") + what)

func _wait(n: int) -> void:
	for i in range(n):
		await get_tree().physics_frame

func _until(f: Callable, max_frames: int) -> bool:
	for i in range(max_frames):
		if f.call():
			return true
		await get_tree().physics_frame
	return false

func _shot(name: String) -> void:
	if main.shot_path == "":
		return
	for i in range(3):
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("%s_%s.png" % [main.shot_path.trim_suffix(".png"), name])

func _clear() -> void:
	ed.queue = []
	for e in main.enemies:
		if not e.dead:
			e.take_damage(99999.0, main.player.global_position, 0.0)
	await _wait(3)

# un enemigo a `d` metros delante del jugador, en el centro despejado de la arena
func _ahead(kind: String, d: float) -> Node:
	var p = main.player
	p.position = Vector3(ed.cx, 0.05, ed.cz + 4.0)
	p.velocity = Vector3.ZERO
	p.yaw = 0.0
	p.pitch = 0.0
	return ed.make(kind, Vector3(ed.cx, 0.05, ed.cz + 4.0 - d), ed.stats(kind))

# deja la partida quieta para que las pruebas no dependan de la oleada
func _hold() -> void:
	ed.state = "rest"
	ed.tm = 999999

func _bench() -> void:
	var p = main.player
	ed.start()
	await _wait(20)
	_hold()
	ed.wave_n = 30
	p.position = Vector3(ed.cx, 0.05, ed.cz + 4.0)
	await _measure("sin enemigos")
	for i in range(30):
		ed.spawn("club")
	p.inv = 9999.0
	await _wait(60)
	await _measure("30 enemigos")
	for e in main.enemies:
		e.model.set_process(false)
	await _measure("sin animarlos")
	for e in main.enemies:
		e.model.visible = false
	await _measure("sin dibujarlos")
	for e in main.enemies:
		e.set_physics_process(false)
	await _measure("sin moverlos")

func _measure(what: String) -> void:
	var vp: RID = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	for i in range(8):
		await get_tree().process_frame
	var n: int = 0
	var cpu: float = 0.0
	var gpu: float = 0.0
	var proc: float = 0.0
	var phys: float = 0.0
	var t0: int = Time.get_ticks_usec()
	while Time.get_ticks_usec() - t0 < 2500000:
		await get_tree().process_frame
		n += 1
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu()
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		proc += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		phys += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
	print("MEDIDA %-16s %5.1f FPS   cuadro %5.1f ms   scripts %5.1f  fisica %5.1f  dibujo cpu %5.1f gpu %5.1f   dibujos %d  tri %d" % [what, n * 1e6 / (Time.get_ticks_usec() - t0), (Time.get_ticks_usec() - t0) / 1000.0 / n, proc / n, phys / n, cpu / n, gpu / n,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])

func _test() -> void:
	var p = main.player
	ed.start()
	await _wait(20)
	_check(ed.on and ed.built and main.enemies.is_empty() and main.coin_nodes.is_empty(), "empieza: arena armada y sin enemigos ni monedas de la historia")
	_check(p.position.x > 200.0 and p.position.y > -0.1 and p.position.y < 0.3, "el jugador está parado en la arena")
	_check(p.mhp == 100.0 and p.coins == 0 and ed.state == "rest", "vida 100, sin monedas, en descanso")
	await _shot("1_arena")
	ed.tm = 2
	await _wait(5)
	_check(ed.wave_n == 1 and ed.state == "fight" and ed.queue.size() == 6, "oleada 1 con 6 enemigos (%d en cola)" % ed.queue.size())
	await _until(func(): return ed.alive() >= 3, 400)
	_check(ed.alive() >= 3, "salen por los portones (%d vivos)" % ed.alive())
	var far: float = main.enemies[0].global_position.distance_to(p.global_position)
	p.inv = 9999.0
	await _wait(120)
	await _until(func(): return ed.queue.is_empty(), 600)
	_check(main.enemies[0].global_position.distance_to(p.global_position) < far - 2.0, "persiguen al jugador")
	await _shot("2_oleada")
	await _clear()
	await _wait(5)
	_check(ed.state == "rest" and ed.save.coins == 1 and ed.kills == 6, "oleada superada: +1 moneda de lobby, 6 bajas")
	_check(p.coins >= 12, "las bajas dan monedas de partida (%d)" % p.coins)
	_check(ed.pickups.size() == 2, "aparecen munición y botiquín")
	var tenia: int = p.coins
	for i in range(4):
		main._coin(p.global_position + Vector3(12.0 * cos(i * 1.6), 0.5, 12.0 * sin(i * 1.6)))
	var sueltas: Array = main.coin_nodes.slice(-4)
	_check(await _until(func(): return sueltas.all(func(c): return not is_instance_valid(c) or not c.visible), 200) and p.coins >= tenia + 8, "superada la oleada, las monedas del piso vuelan hasta el jugador")
	var lejos: Array = ed.pickups.map(func(k): return Vector2(k.x - p.global_position.x, k.z - p.global_position.z).length())
	_check(lejos.min() > 3.0 and Vector2(ed.pickups[0].x - ed.pickups[1].x, ed.pickups[0].z - ed.pickups[1].z).length() >= 4.0, "las cajas no caen encima del jugador ni pegadas: %s" % [lejos])
	p.hp = p.mhp
	for k in ed.pickups.duplicate():
		p.position = Vector3(k.x, 0.05, k.z)
		await _wait(8)
	_check(ed.pickups.size() == 2, "con toda la vida y sin armas de fuego, las cajas quedan para después")
	p.inv = 0.0
	p.hp = 20.0
	for k in ed.pickups.duplicate():
		if k.k == "botiquin":
			p.position = Vector3(k.x, 0.05, k.z)
	await _wait(8)
	_check(p.hp >= 60.0 - 0.1, "el botiquín cura 40 %% (vida %d)" % int(p.hp))
	# tienda entre oleadas
	p.coins = 500
	await _tecla(KEY_B)
	_check(main.menus.kind == "shop", "B abre la tienda de armas en el descanso")
	await _tecla(KEY_B)
	_check(not main.menus.is_open(), "y otra vez B la cierra")
	await _tecla(KEY_B)
	_check(main.menus.kind == "shop", "y la vuelve a abrir")
	for it in main.W.shopi:
		if it.k == "pistola" or it.k == "vida":
			main.menus.buy(it)
	_check(p.owned.has("pistola") and p.mhp == 125.0, "compra pistola y vida +25")
	main.menus.close()
	# oleada especial
	p.inv = 9999.0
	ed.wave_n = 4
	ed.tm = 2
	await _wait(5)
	_check(ed.wave_n == 5 and ed.theme == "ESTAMPIDA", "oleada 5: ESTAMPIDA")
	_check(ed.theme_of(25)[0] == "AQUELARRE", "oleada 25: AQUELARRE")
	ed.open_shop()
	_check(not main.menus.is_open(), "en plena oleada no hay tienda")
	await _until(func(): return ed.alive() >= 4, 500)
	p.inv = 9999.0
	await _wait(60)
	await _shot("3_especial")
	# armería al superar la 10
	await _clear()
	ed.wave_n = 10
	ed.state = "fight"
	ed.queue = []
	await _wait(5)
	_check(ed.state == "rest" and ed.tm > 1400 and ed.armory_open(), "tras la 10 se abre la armería (25 s)")
	p.coins = 9999
	await _tecla(KEY_B)
	_check(main.menus.kind == "e24_arm", "B abre la armería")
	var a = ed.armory
	var base_mhp: float = p.mhp
	for key in ["a:hierro", "s:madera", "x:botas", "x:anillo", "w:b_fuego"]:
		_check(a.buy(key), "compra " + key)
	_check(p.mhp == base_mhp + 80.0, "hierro +50 y anillo +30 de vida (%d)" % int(p.mhp))
	_check(absf(a.speed_k() - 0.98) < 0.001 and absf(a.cd_k() - 1.0 / 0.9) < 0.001, "velocidad -10 %% +8 %%, ataque -10 %%")
	ed.ui.armory()
	await _wait(5)
	await _shot("4_armeria")
	main.menus.close()
	_hold()
	p.position = Vector3(ed.cx, 0.05, ed.cz + 4.0)
	p.yaw = 0.0
	var front: Vector3 = p.position + Vector3(0, 0, -3)
	var back: Vector3 = p.position + Vector3(0, 0, 3)
	_check(absf(a.incoming(10.0, front, "", false, null) - 5.5) < 0.001, "armadura de hierro + escudo de frente: 10 -> 5,5")
	_check(absf(a.incoming(10.0, back, "", false, null) - 7.0) < 0.001, "por la espalda el escudo no tapa: 10 -> 7")
	a.buy("a:mago_f")     # ya se cerró la armería: no debe comprar
	ed.state = "rest"
	ed.wave_n = 10
	ed.tm = 999999
	_check(a.buy("a:mago_f"), "compra la túnica de fuego")
	a.burn = 0
	_check(absf(a.incoming(10.0, back, "f", false, null) - 5.0) < 0.001 and a.burn == 0, "túnica de fuego: 50 % y no te quemas")
	a.incoming(10.0, back, "h", false, null)
	_check(a.slowed > 0, "el hielo frena")
	a.slowed = 0
	a.incoming(10.0, back, "f", false, null)
	a.arm = ""
	a.equip()
	a.incoming(10.0, back, "f", false, null)
	_check(a.burn > 0, "sin túnica el fuego quema")
	var h0: float = p.hp
	await _wait(80)
	_check(p.hp < h0, "la quemadura quita vida")
	a.burn = 0
	p.position = Vector3(ed.cx, 0.05, ed.cz + 4.0)
	# todas las armas nuevas dañan
	ed.wave_n = 10
	p.inv = 9999.0
	for w in ["v_fuego", "v_hielo", "v_tierra", "v_aire", "b_fuego", "b_hielo", "b_tierra", "b_aire", "hacha", "ballesta"]:
		p.owned[w] = true
		p.set_weapon(w)
		a.mana = a.mana_max
		p.atk_cd = 0.0
		var e: Node = _ahead("tanque", 1.7 if w == "hacha" else 4.0)
		e.stun = 30.0
		await _wait(3)
		var hp0: float = e.hp
		if w in ["hacha", "ballesta", "v_aire"]:
			await _shot("arma_" + w)
		p.attack()
		await _wait(100)
		_check(e.hp < hp0, "%s daña (%.1f de %.1f)%s" % [w, hp0 - e.hp, hp0, " y quema" if e.burn > 0 else (" y congela" if e.frozen > 0.0 else (" y frena" if e.slowed > 0 else ""))])
		await _clear()
	p.set_weapon("b_fuego")
	a.mana = 3.0
	p.atk_cd = 0.0
	var np: int = a.projs.size()
	p.attack()
	_check(a.projs.size() == np and main.hud.msg_lbl.text.begins_with("Sin maná"), "sin maná no dispara")
	await _wait(60)
	_check(a.mana > 10.0, "el maná se recarga")
	# brujo
	p.inv = 0.0
	p.hp = p.mhp
	a.shield = ""
	a.equip()
	var br: Node = _ahead("brujo_h", 8.0)
	br.cd = 0.2
	h0 = p.hp
	_check(await _until(func(): return p.hp < h0, 300) and a.slowed > 0, "el brujo de hielo lanza su orbe: daña y frena")
	br.cd = 0.3
	await _wait(30)
	await _shot("5_brujo")
	await _clear()
	a.slowed = 0
	# explosivo
	p.inv = 0.0
	p.hp = p.mhp
	var ex: Node = _ahead("explosivo", 1.2)
	await _wait(10)
	_check(ex.dead and p.hp < p.mhp and a.burn > 0, "el explosivo revienta y quema (%d de vida)" % int(p.hp))
	a.burn = 0
	# élite
	ed.wave_n = 30
	var vistas := 0
	for i in range(30):
		var el: Node = ed.spawn("club")
		if el.elite:
			vistas += 1
	_check(vistas > 0 and vistas < 30, "salen élites (%d de 30)" % vistas)
	p.inv = 9999.0
	await _wait(150)
	print("      FPS con 30 enemigos: ", Engine.get_frames_per_second(), "  dibujos: ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	await _shot("6_multitud")
	await _clear()
	# todos los tipos nuevos tienen modelo
	for k in ["corredor", "tanque", "explosivo", "rafaga", "brujo_f", "brujo_h", "brujo_t", "brujo_a"]:
		var e: Node = _ahead(k, 6.0)
		_check(e.model.kind == k and e.model.mesh.mesh.get_surface_count() >= 2 and e.model.hits.size() + int(k == "explosivo") >= 1, "modelo de " + k)
		e.queue_free()
		main.enemies.erase(e)
	var x := -5.25
	for k in ["corredor", "tanque", "explosivo", "rafaga", "brujo_f", "brujo_h", "brujo_t", "brujo_a"]:
		var e: Node = _ahead(k, 5.5)
		e.position.x += x
		e.rotation.y = PI
		e.stun = 999.0
		x += 1.5
	await _wait(20)
	await _shot("7_nuevos")
	await _clear()
	# Skibidi
	ed.wave_n = 99
	ed.state = "rest"
	ed.tm = 2
	await _wait(5)
	_check(ed.wave_n == 100 and ed.queue[0] == "skibidi", "oleada 100: Skibidi primero en la cola")
	await _until(func(): return ed.boss != null, 100)
	ed.queue = []
	var b: Node = ed.boss
	_check(b != null and b.hp >= 299.0, "aparece el jefe con %d de vida" % (int(b.hp) if b else 0))
	p.position = Vector3(ed.cx, 0.05, ed.cz + 4.0)
	p.yaw = 0.0
	b.position = Vector3(ed.cx, 0.05, ed.cz - 3.0)
	p.inv = 9999.0
	b.flush_cd = 2
	await _wait(30)
	_check(b.mark != null, "avisa con un círculo antes de tirar la cadena")
	await _shot("8_skibidi")
	p.inv = 0.0
	var mhp0: float = p.mhp
	p.mhp = 500.0     # en la oleada 100 la descarga mata sin armadura
	p.hp = p.mhp
	p.position = b.position + Vector3(3.5, 0, 0)
	await _wait(60)
	_check(p.hp < p.mhp, "la descarga daña dentro del círculo (%d de vida)" % int(p.hp))
	p.inv = 9999.0
	var n0: int = ed.alive()
	b.summon_cd = 2
	await _wait(10)
	_check(ed.alive() > n0, "llama corredores")
	b.hp = b.max_hp * 0.4
	await _wait(10)
	_check(b.rage, "se enfurece con media vida")
	p.mhp = mhp0
	p.hp = mhp0
	var c0: int = p.coins
	b.take_damage(999999.0, p.global_position)
	await _wait(5)
	_check(ed.boss == null and ed.save.boss == 1 and p.coins >= c0 + 100 and ed.owns("title", "skib"), "al caer: +100 monedas y título")
	await _clear()
	# fin de partida
	ed.wave_n = 12
	ed.state = "fight"
	ed.queue = ["basic"]
	ed.sc = 999999
	a.arm = ""
	a.equip()
	p.inv = 0.0
	p.hurt(99999.0, p.global_position + Vector3(0, 0, 2))
	await _wait(10)
	_check(ed.over and main.menus.kind == "e24_over", "al morir sale la pantalla final")
	_check(ed.save.loc.size() == 1 and ed.save.loc[0].ola == 12 and FileAccess.file_exists(ed.path), "puntaje guardado")
	await _shot("9_fin")
	# pantallas del lobby y aspectos
	ed.ui.lobby()
	await _wait(5)
	_check(main.menus.kind == "e24_lobby", "lobby")
	await _shot("10_lobby")
	ed.save.coins = 1000
	_check(ed.buy_look("skin", "oro") and ed.buy_look("hat", "corona") and ed.buy_look("blade", "rojo") and ed.buy_look("title", "rebelde"), "compra aspectos")
	_check(ed.save.coins == 1000 - 150 - 200 - 50 - 10, "cobra bien (%d)" % ed.save.coins)
	_check(not ed.buy_look("skin", "oro"), "no cobra dos veces")
	ed.apply_looks()
	ed.ui.lobby()
	await _wait(5)
	await _shot("11_lobby_oro")
	ed.ui.shop("hat")
	await _wait(5)
	await _shot("12_tienda")
	# la vitrina: se prueba sin pagar y se compra con su botón
	var antes: int = ed.save.coins
	ed.ui._elige("skin", "hielo")
	await _wait(3)
	_check(ed.save.skin == "oro" and ed.save.coins == antes and not ed.owns("skin", "hielo"), "probar una piel no la compra")
	await _shot("12_prueba")
	# sin haber vencido al jefe, nada dice quién es
	var vencidos: int = ed.save.boss
	var titulos: Dictionary = ed.save.duplicate(true)
	ed.save.boss = 0
	ed.ui.lobby()
	await _shot("14_lobby_secreto")
	_check(not _dice(main.menus.box, ["skibidi", "inodoro"]), "el lobby no adelanta al jefe")
	ed.ui.shop("title")
	await _shot("15_titulos_secretos")
	_check(not _dice(main.menus.box, ["skibidi", "inodoro"]), "los títulos tampoco")
	ed.save = titulos
	ed.save.boss = vencidos
	var ganado: Dictionary = main.progress.d
	main.progress.d = main.progress.norm({})
	main.menus.achievements()
	await _shot("16_logros")
	_check(not _dice(main.menus.box, ["playa", "capataz", "gaspar", "escritor", "sin liberar", "líderes"]), "los logros no cuentan los finales ni los jefes")
	main.progress.d = ganado
	ed.ui._compra("skin", "hielo")
	await _wait(3)
	_check(ed.save.skin == "hielo" and ed.save.coins == antes - 80, "se compra y queda puesta")
	ed.ui._elige("skin", "oro")
	_check(ed.save.skin == "oro" and ed.save.coins == antes - 80, "volver a ponerse la que ya es tuya no cuesta")
	# cada piel viste los brazos con lo suyo y deja su huella
	var brazos: MeshInstance3D = p.cleaver.brazos
	for piel in Pieles.TIPO:
		ed.save.skin = piel
		ed.apply_looks()
		var puesto: ShaderMaterial = brazos.get_surface_override_material(0)
		_check(puesto.get_shader_parameter("tipo") == Pieles.TIPO[piel] and not p.cleaver.get_meta("piel").is_empty(), "brazos de " + piel)
		for i in range(4):
			main.huellas.anda(0, piel, p.global_position + Vector3(0, 0, i), 0.0, true, 0.1)
		_check(main.huellas._vivas.size() >= 4 and Pasos.VERSIONES.has("paso_" + piel), "pisadas de " + piel)
		main.huellas.olvida(0)
	_check(main.huellas._vivas.is_empty(), "al cambiarse de piel se borran las pisadas")
	ed.save.skin = "rosa"
	ed.apply_looks()
	_check(brazos.get_surface_override_material(0) == p.cleaver.piel, "la piel de siempre vuelve")
	ed.save.skin = "oro"
	ed.apply_looks()
	ed.ui.board("loc")
	await _wait(5)
	_check(main.menus.kind == "e24_board", "clasificación de este PC")
	if main.test_server != "":
		var ac = main.account
		await ac.auth(true, "endless%d" % (randi() % 100000), "clave-de-prueba-123")
		_check(ac.logged(), "cuenta de prueba en el servidor local: " + ac.msg)
		await ed.upload(12, 40)
		_check(ed.online_msg.contains("#"), "puntaje en línea: " + ed.online_msg)
		await ed.ui.board("net")
		await _wait(5)
		await _shot("13_tabla")

## Una tecla de verdad, con todo el camino que hace en el juego: apretarla y soltarla.
func _tecla(k: Key) -> void:
	for baja in [true, false]:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		ev.keycode = k
		ev.pressed = baja
		Input.parse_input_event(ev)
		for i in range(3):
			await get_tree().process_frame

## ¿Algún texto de esta pantalla tiene una de estas palabras?
func _dice(n: Node, palabras: Array) -> bool:
	for l in n.find_children("*", "Label", true, false):
		for w in palabras:
			if l.text.to_lower().contains(w):
				print("     dice: ", l.text)
				return true
	return false

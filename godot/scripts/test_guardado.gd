extends Node
## Autoprueba de la partida guardada:  -- --guardado [--shot=carpeta/nombre]
## Juega a saltos, guarda, recarga la escena como lo hace "Continuar" y mira que esté todo igual. Lo hace dos veces.

static var fase: int = 0
static var antes: Dictionary = {}
static var fails: int = 0

var main: Node

func run(m: Node) -> void:
	main = m
	process_mode = Node.PROCESS_MODE_ALWAYS
	main.minigame.auto = true
	await _wait(6)
	match fase:
		0: await _primera()
		1: await _segunda()
		2: await _tercera()
		_:
			await _final()
			print("GUARDADO FALLAS: ", fails)
			get_tree().quit(1 if fails > 0 else 0)

func _check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
	print(("ok    " if ok else "FALLA ") + what)

func _wait(n: int) -> void:
	for i in range(n):
		await get_tree().physics_frame
	await get_tree().process_frame

func _shot(name: String) -> void:
	if main.shot_path == "":
		return
	while get_tree().root.get_children().any(func(n): return n is Carga):       # que termine de abrirse la escena
		await get_tree().process_frame
	await _wait(12)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s_%s.png" % [main.shot_path.trim_suffix(".png"), name])

func _a(x: float, z: float) -> void:
	main.player.global_position = Vector3(x, 0.05, z)
	main.player.velocity = Vector3.ZERO
	await _wait(5)

func _calma() -> void:
	for e in main.enemies:
		e.alert = false

func _mata(e: Node) -> void:
	e.take_damage(99999.0, e.global_position + Vector3(0, 0, 1))

func _textos() -> Array:
	return main.menus.box.find_children("*", "Label", true, false).map(func(l): return l.text)

## Guarda, y recarga la escena igual que el botón "Seguir desde lo guardado".
func _recarga() -> void:
	_calma()
	await _wait(3)
	_calma()
	var pudo: bool = main.guardado.guarda()
	_check(pudo, "se guarda (fase %d)%s" % [fase, "" if pudo else _por_que()])
	antes = JSON.parse_string(JSON.stringify(main.guardado.foto()))
	fase += 1
	main._otra("continuar")

func _por_que() -> String:
	var m: Node = main
	return "  empezada=%s ganada=%s muerto=%s escena=%s mini=%s cuarto=%s susto=%s piso=%s alarma=%s despiertos=%s" % [m.started, m.won, m.player.dead, m.cine.active, m.minigame.active, m.gallery.in_room,
		m.gallery.scare.active, m.player.is_on_floor(), m.story.alarm, m.enemies.filter(func(e): return e.alert and not e.dead).map(func(e): return e.kind)]

## Compara lo que quedó con lo que había.
func _compara() -> void:
	var va: Dictionary = JSON.parse_string(JSON.stringify(main.guardado.foto()))
	for k in antes:
		if k == "foto":
			for q in antes.foto:
				_check(JSON.stringify(antes.foto[q]) == JSON.stringify(va.foto.get(q)), "igual: %s" % q if JSON.stringify(antes.foto[q]) == JSON.stringify(va.foto.get(q)) else "igual: %s  %s -> %s" % [q, antes.foto[q], va.foto.get(q)])
		elif k == "yo":
			for q in antes.yo:
				var bien: bool = str(antes.yo[q]) == str(va.yo[q]) or (antes.yo[q] is float and absf(antes.yo[q] - va.yo[q]) < 0.06)
				_check(bien, "igual: yo.%s" % q if bien else "igual: yo.%s  %s -> %s" % [q, antes.yo[q], va.yo[q]])
		elif k == "mon":
			var orden := func(l: Array) -> Array:
				var r: Array = l.duplicate()
				r.sort_custom(func(a, b): return a[0] < b[0])
				return r
			_check(str(orden.call(antes.mon)) == str(orden.call(va.mon)), "igual: %d monedas en el piso" % antes.mon.size())
		elif k != "t" and k != "lenta":
			_check(JSON.stringify(antes[k]) == JSON.stringify(va[k]), "igual: %s" % k if JSON.stringify(antes[k]) == JSON.stringify(va[k]) else "igual: %s  %s -> %s" % [k, antes[k], va[k]])

# ---------------------------------------------------------------- media partida
func _primera() -> void:
	var gu: Guardado = main.guardado
	main.menus.inicio()
	_check(not gu.hay() and not _textos().has("Continuar"), "sin partida guardada no hay Continuar")
	main.menus.close()
	_check(not gu.guarda(), "sin haber empezado no se guarda")
	main.start_game("normal")
	await _wait(10)
	_calma()
	_check(gu.puede(), "recién empezada se puede guardar" + ("" if gu.puede() else _por_que()))
	main.enemies[0].alert = true
	_check(not gu.puede(), "con un enemigo despierto no")
	main.enemies[0].alert = false
	main.gallery.in_room = true
	_check(not gu.puede(), "en el cuarto escondido no")
	main.gallery.in_room = false
	# lo que se hace en la planta baja
	var p = main.player
	for i in [0, 2, 5]:
		_mata(main.enemies[i])
	await _wait(3)
	main.haz("toma", [3], 0)
	main.haz("gen", [], 0)
	main.haz("nota", [2], 0)
	main.haz("preso", [1], 0)
	main.haz("come", [0], 0)
	main.haz("caja", [], 0)
	main.haz("toma", [0], 0)
	main.haz("pad", [0], 0)
	main.haz("toma", [5], 0)
	main.hud.close_note()
	main.toma_moneda(1)
	p.coins = 200
	for it in main.W.shopi:
		if it.k in ["pistola", "vida", "fuerza"]:
			main.menus._comprado(it)
	p.hp = 90.0
	p.ammo.pistola = 7
	main.play_time = 500.0
	await _a(8.0, 15.0)
	p.yaw = 1.2
	gu.falta = 0.05
	for i in range(60):               # los de alrededor lo ven llegar: hasta que se calman no guarda
		_calma()
		await _wait(2)
		if gu.hay():
			break
	_check(gu.hay() and gu.falta > 30.0, "se guarda sola: " + gu.resumen())
	await _shot("0_aviso")
	await _recarga()

func _segunda() -> void:
	main.menus.inicio()
	_check(_textos().has("Continuar"), "en la portada aparece Continuar")
	await _shot("1_portada")
	main.menus.difficulty()
	main.menus._empieza("facil")
	_check(main.menus.kind == "pregunta" and not main.started, "empezar otra avisa que se pierde la guardada")
	await _shot("2_pregunta")
	main.menus.continuar()
	await _wait(8)
	_check(main.started and not get_tree().paused and not main.menus.is_open(), "Continuar sigue la partida")
	_compara()
	_check(main.freed == 1 and not main.enemies[0].visible and main.enemies[0].dead and main.enemies[1].visible and not main.enemies[1].alert, "los que cayeron no vuelven y los demás están en calma")
	_check(not main.walls_data.any(func(w): return w.g == "reja"), "la reja sigue abierta")
	_check(absf(main.play_time - 500.0) < 3.0, "el reloj sigue: %.1f" % main.play_time)
	await _shot("3_sigue")
	# hasta después del capataz, con los jefes del ático esperando
	for q in ["chain_cut", "mech"]:
		main.story.call(main.story.PASOS[q], true)
	main.play_time = 900.0
	await _a(15.0, 24.0)
	_check(main.cine.active, "llega el capataz")
	_check(not main.guardado.puede(), "en una escena no se guarda")
	main.cine.skip()
	await _wait(4)
	_check(not main.guardado.puede(), "peleando con el capataz no se guarda")
	_mata(main.boss)
	await _wait(2)
	while main.cine.active:
		main.cine.skip()
		await _wait(4)
	await _recarga()

func _tercera() -> void:
	_check(main.guardado.carga(), "carga la segunda partida")
	await _wait(8)
	_compara()
	_check(main.boss_dead and main.boss.dead and not main.boss.visible and main.story.card_drop != null and not main.cine.active, "el capataz no vuelve y su tarjeta sigue en el piso")
	_check(main.cine.van != null and main.cine.van.visible, "su camioneta sigue en el patio")
	# los del ático
	main.attic.started = true
	main.attic.writer_dead = true
	main.story.revealed.append("ult")
	await _a(8.0, 15.0)
	await _recarga()

func _final() -> void:
	_check(main.guardado.carga(), "carga la tercera partida")
	await _wait(8)
	_compara()
	_check(main.attic._alive(main.attic.leader) and not main.attic._alive(main.attic.writer) and not main.attic.leader.alert, "en el ático espera el que seguía vivo")
	# salir en medio de una pelea
	main.enemies[1].alert = true
	main.menus.al_menu()
	_check(_textos().any(func(t): return t.contains("en peligro")), "salir peleando avisa desde dónde se sigue")
	main.menus.close()
	_calma()
	main.menus.al_menu()
	_check(_textos().any(func(t): return t.contains("queda guardada")), "salir en calma guarda")
	main.menus.close()
	# caer
	main.player.dead = true
	main.perdio()
	var b: Array = main.botones_final(false)
	_check(b.size() == 3 and b[0][0].begins_with("Seguir"), "al caer se puede seguir desde lo guardado")
	await _wait(50)
	await _shot("4_caiste")
	main.dif = "pesadilla"
	main.perdio()
	_check(not main.guardado.hay() and main.botones_final(false).size() == 2, "en Pesadilla caer la borra")
	main.player.dead = false
	main.dif = "normal"
	_calma()
	await _wait(3)
	_calma()
	_check(main.guardado.guarda(), "se vuelve a guardar" + ("" if main.guardado.hay() else _por_que()))
	main.gana("fuga")
	_check(not main.guardado.hay(), "terminar la historia la borra")
	# un archivo roto no rompe la portada
	var f := FileAccess.open(main.guardado.ruta, FileAccess.WRITE)
	f.store_string("{\"v\": 1, \"dif\": ")
	f.close()
	_check(not main.guardado.hay() and main.guardado.resumen() == "", "un archivo a medio escribir se ignora")
	main.guardado.borra()

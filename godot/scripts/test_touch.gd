extends Node
## Autoprueba de los controles de celular:  -- --movil [--shot=carpeta/nombre]
## Manda toques de pantalla de verdad (también generan el clic emulado, como en Android).

var main: Node
var t: CanvasLayer
var fails: int = 0

func run(m: Node) -> void:
	main = m
	t = m.touch
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _wait(10)
	await _test()
	print("MOVIL FALLAS: ", fails)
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
	for i in range(3):
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("%s_%s.png" % [main.shot_path.trim_suffix(".png"), name])

# de coordenadas de la interfaz a píxeles de la ventana
func _px(at: Vector2) -> Vector2:
	return get_tree().root.get_final_transform() * at

func _touch(i: int, at: Vector2, down: bool) -> void:
	var ev := InputEventScreenTouch.new()
	ev.index = i
	ev.position = _px(at)
	ev.pressed = down
	Input.parse_input_event(ev)
	Input.flush_buffered_events()

func _drag(i: int, from: Vector2, to: Vector2) -> void:
	var ev := InputEventScreenDrag.new()
	ev.index = i
	ev.position = _px(to)
	ev.relative = _px(to) - _px(from)
	Input.parse_input_event(ev)
	Input.flush_buffered_events()

func _tap(at: Vector2, frames: int = 6) -> void:
	_touch(0, at, true)
	await _wait(frames)
	_touch(0, at, false)
	await _wait(3)

func _btn(k: String) -> Vector2:
	var bs: Dictionary = t.buttons()
	return bs[k][1] if bs.has(k) else Vector2(-999, -999)

func _test() -> void:
	var p = main.player
	_check(main.touch_on and t != null, "modo táctil activado")
	main.start_game("normal")
	await _wait(20)
	var s: Vector2 = t.screen()
	print("      pantalla ", get_window().size, " -> interfaz ", s)
	_check(absf(s.y - 576.0) < 1.0, "la interfaz se escala a 576 de alto")
	for e in main.enemies:
		e.set_physics_process(false)     # para probar sin que nos peguen
	var start: Vector3 = Vector3(p.position)
	p.yaw = -PI / 2.0
	await _shot("1_juego")
	# joystick
	var j := Vector2(170, s.y - 150)
	_touch(1, j, true)
	_drag(1, j, j + Vector2(0, -52))
	await _wait(40)
	var walk: float = Vector2(p.velocity.x, p.velocity.z).length()
	_check(p.position.distance_to(start) > 1.0 and walk > 3.0 and walk < 4.0, "joystick a medias: camina (%.1f m/s)" % walk)
	_drag(1, j, j + Vector2(0, -130))
	await _wait(30)
	var run_v: float = Vector2(p.velocity.x, p.velocity.z).length()
	_check(run_v > 4.6, "a fondo: corre (%.1f m/s)" % run_v)
	_check(not p.cleaver.busy() and p.atk_cd <= 0.0, "tocar la pantalla no ataca solo")
	# mirar con otro dedo sin soltar el joystick
	var l := Vector2(s.x * 0.68, s.y * 0.35)
	var yaw0: float = p.yaw
	_touch(2, l, true)
	_drag(2, l, l + Vector2(120, 30))
	await _wait(10)
	_check(absf((yaw0 - p.yaw) - 120.0 * t.SENS) < 0.02 and p.pitch < -0.05, "arrastrar gira la vista (%.2f rad) sin soltar el joystick" % (yaw0 - p.yaw))
	_check(Vector2(p.velocity.x, p.velocity.z).length() > 3.0, "sigue moviéndose")
	_touch(2, l + Vector2(120, 30), false)
	_touch(1, j, false)
	await _wait(30)
	_check(Vector2(p.velocity.x, p.velocity.z).length() < 0.3 and not Input.is_physical_key_pressed(KEY_W) and not Input.is_physical_key_pressed(KEY_SHIFT), "al soltar se detiene")
	p.pitch = 0.0
	# PC con  -- --tactil : el mouse hace de dedo
	Input.set_emulate_touch_from_mouse(true)
	p.atk_cd = 0.0
	var mb := InputEventMouseButton.new()
	mb.button_index = MOUSE_BUTTON_LEFT
	mb.position = _px(_btn("atacar"))
	mb.pressed = true
	Input.parse_input_event(mb)
	Input.flush_buffered_events()
	await _wait(3)
	_check(p.atk_cd > 0.0, "con el mouse como dedo también funciona ATACAR")
	mb = mb.duplicate()
	mb.pressed = false
	Input.parse_input_event(mb)
	Input.flush_buffered_events()
	await _wait(3)
	_check(t.fingers.is_empty(), "al soltar el mouse se suelta")
	Input.set_emulate_touch_from_mouse(false)
	await _wait(60)
	# botones
	_touch(0, _btn("atacar"), true)
	await _wait(3)
	_check(p.atk_cd > 0.0, "ATACAR ataca")
	var cd0: float = p.atk_cd
	var again := false
	var last: float = cd0
	for i in range(90):
		await get_tree().physics_frame
		if p.atk_cd > last + 0.05:
			again = true
		last = p.atk_cd
	_check(again, "mantener ATACAR repite")
	_touch(0, _btn("atacar"), false)
	await _wait(50)
	var y0: float = p.position.y
	var top: float = y0
	await _tap(_btn("saltar"), 3)
	for i in range(20):
		await get_tree().physics_frame
		top = maxf(top, p.position.y)
	_check(top > y0 + 0.4, "SALTAR salta (%.2f m)" % (top - y0))
	await _wait(40)
	_touch(0, _btn("saltar"), true)
	await _wait(26)
	_touch(0, _btn("saltar"), false)
	await _wait(20)
	_check(p.crouching and p.capsule.height < 1.1, "mantener SALTAR agacha")
	var piso: float = p.position.y
	await _tap(_btn("saltar"), 3)
	await _wait(20)
	_check(not p.crouching and p.position.y < piso + 0.05, "otro toque: de pie, sin saltar")
	# bloquear: mientras el dedo esté puesto, y ese dedo también apunta
	yaw0 = p.yaw
	var bl := _btn("bloquear")
	_touch(3, bl, true)
	await _wait(2)
	_check(p.guard_up and p.guard_held, "BLOQUEAR sube la guardia")
	_drag(3, bl, bl + Vector2(60, 0))
	await _wait(12)
	_check(absf((yaw0 - p.yaw) - 60.0 * t.SENS) < 0.02 and p.guard_up, "con el dedo en BLOQUEAR también se apunta")
	var sol: Node = null
	for e in main.enemies:
		if not e.dead and e.kind == "club":
			sol = e
			break
	main.on_aviso(sol, 0.3)
	t.aviso(0.3)
	await _wait(4)
	await _shot("1b_bloqueo")
	_check(not t.aros.is_empty(), "el aro avisa cuándo llega el golpe")
	_touch(3, bl, false)
	await _wait(2)
	_check(not p.guard_up and not p.guard_held, "al soltarlo baja")
	# armas: el botón sale al tener dos; un toque cambia y manteniéndolo se elige de la lista
	_check(not t.buttons().has("arma"), "con una sola arma no hay botón ARMA")
	p.owned["machete"] = true
	await _tap(_btn("arma"))
	_check(p.weapon == "machete", "ARMA cambia de arma")
	for k in ["mazo", "pistola", "escopeta", "espada"]:
		p.owned[k] = true
	p.ammo.pistola = 24
	var ba := _btn("arma")
	_touch(0, ba, true)
	await _wait(30)
	_check(t.lista.size() == 6, "mantener ARMA abre la lista")
	var cuadro: Rect2 = t._cuadro_lista()
	var cuarta: Vector2 = cuadro.position + Vector2(t.CASA * 3.5, t.CASA * 0.5)      # la cuarta: pistola
	_drag(0, ba, cuarta)
	await _wait(3)
	await _shot("1c_lista")
	_touch(0, cuarta, false)
	await _wait(3)
	_check(p.weapon == "pistola" and t.lista.is_empty(), "soltar encima elige esa: " + p.weapon)
	_check(main.hud.mis_folded, "las misiones empiezan plegadas")
	var tit: Vector2 = main.hud.misiones.get_child(0).get_global_rect().get_center()
	await _tap(tit)
	await _wait(8)
	_check(not main.hud.mis_folded, "tocar MISIONES las despliega")
	await _shot("1d_misiones")
	await _tap(main.hud.misiones.get_child(0).get_global_rect().get_center())
	_check(main.hud.mis_folded, "otro toque las pliega")
	# comer: con comida sola basta un toque; con algo más que usar, hay que mantener
	p.position = Vector3(18.0, 0.05, 6.5)
	await _wait(12)
	_check(not t.buttons().has("usar"), "lejos de todo no hay botón de usar")
	_check(t.buttons().size() == 5, "a la vista: atacar, bloquear, saltar, arma y pausa (%d)" % t.buttons().size())
	await _shot("1e_limpia")
	var comida: Node3D = main.food_nodes[0]
	var otra: Node3D = main.food_nodes[1]
	comida.global_position = p.global_position + Vector3(0.3, 0.6, 0)
	p.hp = 50.0
	await _wait(12)
	_check(t.buttons().has("usar") and t.buttons().usar[0] == "COMER", "junto a la comida sale COMER")
	await _tap(_btn("usar"))
	_check(p.hp > 55.0 and not comida.visible, "un toque y comes (%.0f)" % p.hp)
	# nota: USAR abre, CERRAR cierra
	var note: Node3D = null
	for n in main.note_nodes:
		if n.visible and absf(n.global_position.y - 0.9) < 1.0:
			note = n
			break
	p.position = Vector3(note.position.x, 0.05, note.position.z)
	p.velocity = Vector3.ZERO
	await _wait(20)
	await RenderingServer.frame_post_draw
	_check(main.hud.tip_lbl.text.begins_with("USAR: "), "el aviso nombra el botón: " + main.hud.tip_lbl.text)
	_check(t.buttons().usar[0] == "LEER", "y el botón dice lo que hace: " + t.buttons().usar[0])
	otra.global_position = p.global_position + Vector3(0.3, 0.6, 0)
	p.hp = 50.0
	await _wait(12)
	await RenderingServer.frame_post_draw
	_touch(0, _btn("usar"), true)
	await _wait(14)
	await _shot("2_aviso")
	await _wait(14)
	_touch(0, _btn("usar"), false)
	await _wait(3)
	_check(p.hp > 55.0 and not otra.visible and not main.hud.note_open, "mantenerlo come y no abre la nota (%.0f)" % p.hp)
	await _wait(10)
	_touch(1, j, true)
	_drag(1, j, j + Vector2(0, -20))
	_touch(0, _btn("usar"), true)
	await _wait(10)
	_touch(0, _btn("usar"), false)
	_touch(1, j, false)
	await _wait(10)
	_check(main.hud.note_open and not t.pad.visible and t.b_close.visible, "un toque abre la nota y aparece CERRAR")
	_check(not Input.is_physical_key_pressed(KEY_E) and t.fingers.is_empty(), "con la nota abierta no queda nada apretado")
	await _shot("3_nota")
	await _tap(t.b_close.get_global_rect().get_center())
	_check(not main.hud.note_open and not get_tree().paused, "CERRAR cierra la nota")
	# pausa
	await _wait(10)
	await _tap(_btn("pausa"))
	_check(main.hud.paused_menu and get_tree().paused and t.b_pause.visible and not t.b_give.visible, "PAUSA pausa")
	await _shot("4_pausa")
	var fv: bool = p.flash.visible
	await _tap(t.b_luz.get_global_rect().get_center())
	_check(p.flash.visible != fv and main.hud.paused_menu, "la linterna se prende y se apaga desde la pausa: " + t.b_luz.text)
	await _tap(t.b_luz.get_global_rect().get_center())
	await _tap(Vector2(s.x / 2.0, 60))
	_check(main.hud.paused_menu, "un toque suelto no quita la pausa")
	await _tap(t.b_resume.get_global_rect().get_center())
	_check(not main.hud.paused_menu and not get_tree().paused, "SEGUIR continúa")
	# soltar una cosa: manteniendo su dibujo
	main.story.pick(3)
	main.story.pick(1)
	await _wait(10)
	var c = main.hud.cinto
	_check(c.cosas.size() == 2, "llevas dos cosas: " + str(c.cosas))
	_touch(0, c.global_position + c.CASA / 2.0 + Vector2(c.PASO, 0), true)
	await _wait(14)
	await _shot("4b_soltar")
	await _wait(14)
	_touch(0, c.global_position + c.CASA / 2.0 + Vector2(c.PASO, 0), false)
	await _wait(10)
	_check(main.story.tools.is_empty() and main.story.key_slot == 1, "mantener el dibujo suelta esa y no la otra")
	_touch(0, c.global_position + c.CASA / 2.0, true)
	_drag(0, c.global_position + c.CASA / 2.0, c.global_position + c.CASA / 2.0 + Vector2(50, 50))
	await _wait(3)
	_check(t.fingers.values().has("joy") and main.story.key_slot == 1, "si el dedo se mueve, es para caminar")
	_touch(0, c.global_position + c.CASA / 2.0 + Vector2(50, 50), false)
	await _wait(3)
	# botón atrás de Android
	t.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _wait(5)
	_check(main.hud.paused_menu, "atrás pausa")
	t.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _wait(5)
	_check(not main.hud.paused_menu, "atrás otra vez continúa")
	# tienda (menú con botones)
	p.coins = 500
	main.menus.shop()
	await _wait(5)
	var panel: Control = main.menus.box.get_child(0).get_child(0)
	_check(panel.size.y * panel.scale.y <= s.y, "la tienda cabe en la pantalla (%d x %.2f)" % [int(panel.size.y), panel.scale.y])
	await _shot("5_tienda")
	var close_b: Button = null
	for b in panel.find_children("*", "Button", true, false):
		if b.text == "Cerrar":
			close_b = b
	_check(close_b != null, "botón Cerrar sin letra de teclado")
	if close_b:
		await _tap(close_b.get_global_rect().get_center())
	_check(not main.menus.is_open() and not get_tree().paused, "Cerrar cierra la tienda")
	main.menus.inicio()
	await _wait(5)
	await _shot("6_menu")
	main.menus.difficulty()
	await _wait(5)
	await _shot("6b_dificultad")
	for tab in ["sonido", "imagen", "controles"]:
		main.menus.ajustes(tab)
		await _wait(5)
		var aj: Control = main.menus.box.get_child(0).get_child(0)
		_check(aj.size.y * aj.scale.y <= s.y, "ajustes (%s) caben (%d x %.2f)" % [tab, int(aj.size.y), aj.scale.y])
		await _shot("6c_" + tab)
	main.menus.buzon.tipo = "resena"
	main.menus.buzon.abre()
	await _wait(5)
	var bz: Control = main.menus.box.get_child(0).get_child(0)
	_check(bz.size.y * bz.scale.y <= s.y, "sugerencias cabe (%d)" % int(bz.size.y))
	await _shot("6d_buzon")
	main.menus.fields["buzon"].grab_focus()
	main.menus._sobre_teclado(int(get_window().size.y * 0.55))
	var abajo: float = main.menus.fields["buzon"].get_global_rect().end.y
	_check(abajo <= main.menus.box.size.y * 0.45 + 1.0, "el teclado no tapa lo que se escribe (%d)" % int(abajo))
	main.menus.fields["buzon"].release_focus()
	main.menus._sobre_teclado(0)
	_check(main.menus.box.position.y == 0.0, "sin teclado la ventana vuelve a su lugar")
	main.menus.atras()
	_check(main.menus.kind == "ajustes", "atrás vuelve de sugerencias a los ajustes")
	t.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _wait(5)
	_check(main.menus.kind == "inicio", "atrás sale de los ajustes")
	main.menus.close()
	# muerte en la historia
	main.guardado.borra()                 # sin partida guardada: con ella, el botón sería "Seguir desde lo guardado"
	main.guardado.falta = 99.0
	p.hurt(99999.0, p.global_position + Vector3(0, 0, 2))
	await _wait(10)
	var otra_vez: Button = main.hud.over_botones.get_child(0)
	_check(main.hud.over.visible and otra_vez.text == "Reintentar" and otra_vez.is_visible_in_tree() and not t.pad.visible, "al caer aparece Reintentar")
	await _shot("7_caiste")
	# Endless
	var ed: Node = main.endless
	p.dead = false
	p.hp = p.mhp
	main.hud.over.visible = false
	ed.start()
	await _wait(30)
	_check(t.buttons().has("usar") and t.buttons().usar[0] == "TIENDA", "Endless: en el descanso el botón de usar es TIENDA")
	await _shot("8_endless")
	await _tap(_btn("usar"))
	_check(main.menus.kind == "shop", "TIENDA abre la tienda")
	main.menus.close()
	ed.wave_n = 10
	ed.state = "rest"
	ed.tm = 999999
	await _wait(5)
	await _tap(_btn("usar"))
	_check(main.menus.kind == "e24_arm", "tras la 10, el botón abre la armería")
	await _wait(5)
	await _shot("9_armeria")
	main.menus.close()
	for k in ["lobby", "shop", "board"]:
		match k:
			"lobby":
				ed.ui.lobby()
			"shop":
				ed.ui.shop("skin")
			"board":
				ed.ui.board("loc")
		await _wait(8)
		var pn: Control = main.menus.box.get_child(0).get_child(0)
		var r: Rect2 = pn.get_global_transform() * Rect2(Vector2.ZERO, pn.size)
		_check(r.position.y >= -1.0 and r.end.y <= s.y + 1.0, "%s cabe (%d x %.2f, de %d a %d)" % [k, int(pn.size.y), pn.scale.y, int(r.position.y), int(r.end.y)])
		await _shot("10_" + k)
	main.menus.close()
	ed.state = "rest"
	ed.tm = 2
	await _wait(200)
	_check(t.buttons().has("atacar") and not t.buttons().has("usar"), "en la oleada no hay TIENDA")
	for k in p.ARMAS:
		p.owned[k] = true
	_touch(0, _btn("arma"), true)
	await _wait(30)
	_check(t.lista.size() == 16 and Rect2(Vector2.ZERO, s).encloses(t._cuadro_lista()), "las 16 armas caben en la lista")
	await _shot("10b_lista")
	_touch(0, _btn("arma"), false)
	await _wait(3)
	await _tap(_btn("pausa"))
	_check(t.b_give.visible, "pausa en Endless: RENDIRSE")
	await _shot("11_pausa_endless")
	await _tap(t.b_give.get_global_rect().get_center())
	_check(ed.over and main.menus.kind == "e24_over", "RENDIRSE termina la partida")
	await _wait(5)
	var fin: Control = main.menus.box.get_child(0).get_child(0)
	_check(fin.size.y * fin.scale.y <= s.y, "la pantalla final cabe (%d x %.2f)" % [int(fin.size.y), fin.scale.y])
	await _shot("12_fin")
	print("      FPS: ", Engine.get_frames_per_second())

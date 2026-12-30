extends Node
## Autoprueba del mando y de los ajustes:  -- --mando [--shot=carpeta/nombre]
## Manda botones y palancas de verdad por el mismo camino que un mando conectado.

var main: Node
var g: Mando
var fails: int = 0

func run(m: Node) -> void:
	main = m
	g = m.mando
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _wait(10)
	await _menus()
	await _juego()
	await _encima()
	await _estilos()
	print("MANDO FALLAS: ", fails)
	get_tree().quit(1 if fails > 0 else 0)

func _check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
	print(("ok    " if ok else "FALLA ") + what)

func _wait(n: int) -> void:
	for i in range(n):
		await get_tree().physics_frame
	await get_tree().process_frame

func _cuadros(n: int) -> void:
	for i in range(n):
		await get_tree().process_frame

func _shot(name: String) -> void:
	if main.shot_path == "":
		return
	await _cuadros(8)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s_%s.png" % [main.shot_path.trim_suffix(".png"), name])

func _manda(ev: InputEvent) -> void:
	Input.parse_input_event(ev)
	Input.flush_buffered_events()

func _boton(b: int, abajo: bool) -> void:
	var ev := InputEventJoypadButton.new()
	ev.device = 0
	ev.button_index = b as JoyButton
	ev.pressed = abajo
	ev.pressure = 1.0 if abajo else 0.0
	_manda(ev)

func _aprieta(b: int, cuadros: int = 4) -> void:
	_boton(b, true)
	await _cuadros(cuadros)
	_boton(b, false)
	await _cuadros(4)

func _eje(a: int, v: float) -> void:
	var ev := InputEventJoypadMotion.new()
	ev.device = 0
	ev.axis = a as JoyAxis
	ev.axis_value = v
	_manda(ev)

func _tecla(k: int) -> void:
	for si in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = k as Key
		ev.physical_keycode = k as Key
		ev.pressed = si
		_manda(ev)
		await _cuadros(2)

func _que(c: Variant) -> String:                   # qué dice lo que está elegido
	if not is_instance_valid(c):
		return "(nada)"
	if c is Button and c.text != "":
		return c.text
	if c is Button:
		for l in c.find_children("*", "Label", true, false):
			return l.text
	return c.get_class()

# ---------------------------------------------------------------- portada, ajustes y flechas
func _menus() -> void:
	main.menus.inicio()
	await _cuadros(4)
	_check(not g.marco.visible and not Mando.activo, "sin mando no hay marco")
	await _aprieta(JOY_BUTTON_BACK)
	_check(Mando.activo and g.marco.visible, "al tocar un botón se pasa al mando")
	_check(_que(g.sel) == "Historia", "elige lo primero: " + _que(g.sel))
	await _shot("1_portada")
	await _aprieta(JOY_BUTTON_DPAD_DOWN)
	_check(_que(g.sel) == "Modo Endless", "abajo: " + _que(g.sel))
	var vistos: Array = []
	for i in range(6):
		await _aprieta(JOY_BUTTON_DPAD_DOWN)
		vistos.append(_que(g.sel))
	_check(vistos.has("Logros") and vistos.has("Ajustes") and vistos.has("Historia"), "bajando se recorre todo y se da la vuelta: " + str(vistos))
	for i in range(8):
		if _que(g.sel) == "Ajustes":
			break
		await _aprieta(JOY_BUTTON_DPAD_DOWN)
	await _aprieta(JOY_BUTTON_DPAD_RIGHT)
	_check(_que(g.sel) == "Salir", "a la derecha: " + _que(g.sel))
	await _aprieta(JOY_BUTTON_DPAD_LEFT)
	await _aprieta(JOY_BUTTON_A)
	await _cuadros(4)
	_check(main.menus.kind == "ajustes" and g.sel is Ui.Perilla, "Ajustes abre con el primer control elegido: " + _que(g.sel))
	await _shot("2_sonido")
	main.menus.buzon.abre()
	await _cuadros(4)
	for i in range(8):
		if g.sel is TextEdit:
			break
		await _aprieta(JOY_BUTTON_DPAD_DOWN)
	_check(g.sel is TextEdit, "el mando llega al cuadro de sugerencias: " + _que(g.sel))
	await _aprieta(JOY_BUTTON_A)
	_check(main.get_viewport().gui_get_focus_owner() is TextEdit, "A empieza a escribir")
	await _aprieta(JOY_BUTTON_B)
	_check(main.get_viewport().gui_get_focus_owner() == null and main.menus.kind == "buzon", "B deja de escribir sin salir")
	await _aprieta(JOY_BUTTON_B)
	await _cuadros(4)
	_check(main.menus.kind == "ajustes", "otra vez B vuelve a Ajustes")
	var v0: int = Ajustes.v.general
	await _aprieta(JOY_BUTTON_DPAD_LEFT)
	_check(Ajustes.v.general == v0 - 5, "izquierda baja el volumen: %d" % Ajustes.v.general)
	_check(AudioServer.get_bus_volume_db(0) < 0.0 and AudioServer.get_bus_index("Voces") > 0, "el volumen llega al sonido: %.1f dB" % AudioServer.get_bus_volume_db(0))
	await _aprieta(JOY_BUTTON_DPAD_RIGHT)
	await _aprieta(JOY_BUTTON_RIGHT_SHOULDER)
	await _cuadros(4)
	_check(main.menus.tabs[1] == "imagen", "RB cambia de pestaña")
	await _shot("3_imagen")
	var vi: Ui.Perilla = null
	for i in range(8):
		if g.sel is Ui.Perilla and g.sel.sufijo == "°":
			vi = g.sel
			break
		await _aprieta(JOY_BUTTON_DPAD_DOWN)
	_check(vi != null, "se llega al campo de visión")
	if vi != null:
		await _aprieta(JOY_BUTTON_DPAD_RIGHT)
		_check(Ajustes.v.vision == 80 and is_equal_approx(main.player.cam.fov, 80.0), "el campo de visión cambia: %.0f" % main.player.cam.fov)
		await _aprieta(JOY_BUTTON_DPAD_LEFT)
	await _aprieta(JOY_BUTTON_RIGHT_SHOULDER)
	await _cuadros(4)
	_check(main.menus.tabs[1] == "controles" and main.menus.box.find_children("*", "Control", true, false).filter(func(c): return c is Ui.Perilla).size() >= 6, "con mando aparecen sus controles")
	await _shot("4_controles")
	await _aprieta(JOY_BUTTON_B)
	_check(main.menus.kind == "inicio", "B vuelve a la portada")
	_check(FileAccess.file_exists(Ajustes.ruta), "los ajustes quedan guardados")
	# un archivo de ajustes roto o raro no hace daño
	var f := FileAccess.open(Ajustes.ruta, FileAccess.WRITE)
	f.store_string('{"general": 9999, "calidad": "carisima", "vision": "ancha", "otro": 3, "vibrar": false}')
	f.close()
	Ajustes.v = Ajustes.FABRICA.duplicate(true)
	Ajustes.lee()
	_check(Ajustes.v.general == 100 and Ajustes.v.calidad == "auto" and Ajustes.v.vision == 78 and Ajustes.v.vibrar == false and not Ajustes.v.has("otro"), "un archivo raro se corrige: " + str(Ajustes.v))
	Ajustes.v = Ajustes.FABRICA.duplicate(true)
	Ajustes.aplica()
	DirAccess.remove_absolute(Ajustes.ruta)
	# flechas del teclado
	await _tecla(KEY_DOWN)
	_check(not Mando.activo and g.marco.visible, "las flechas también mueven el marco")
	await _tecla(KEY_ENTER)
	_check(main.menus.kind != "inicio" or not main.menus.is_open(), "Enter elige: " + main.menus.kind)
	main.menus.inicio()
	await _cuadros(4)
	await _aprieta(JOY_BUTTON_BACK)
	for i in range(8):
		if _que(g.sel) == "Historia":
			break
		await _aprieta(JOY_BUTTON_DPAD_UP)
	await _aprieta(JOY_BUTTON_A)
	await _cuadros(4)
	_check(main.menus.kind == "dif" and _que(g.sel) == main.W.dif.normal.n, "Historia abre la dificultad en Normal: " + _que(g.sel))
	await _shot("5_dificultad")
	await _aprieta(JOY_BUTTON_A)
	_check(main.cine.active and main.cine.kind == "inicio" and main.dif == "normal", "A empieza la partida con su escena")
	for i in range(900):
		if main.cine.t > 0.6:
			break
		await get_tree().process_frame
	await _aprieta(JOY_BUTTON_A)
	await _cuadros(3)
	_check(main.jugando(), "A salta la escena")

# ---------------------------------------------------------------- jugando
func _juego() -> void:
	var p = main.player
	for e in main.enemies:
		e.process_mode = Node.PROCESS_MODE_DISABLED
	await _wait(20)
	var a: Vector3 = p.global_position
	p.yaw = PI
	# caminar: a media palanca se va más lento
	_eje(JOY_AXIS_LEFT_Y, -0.52)
	await _wait(14)
	var medio: float = Vector2(p.velocity.x, p.velocity.z).length()
	_eje(JOY_AXIS_LEFT_Y, -1.0)
	p.global_position = a
	await _wait(14)
	var entero: float = Vector2(p.velocity.x, p.velocity.z).length()
	p.global_position = a
	await _aprieta(JOY_BUTTON_LEFT_STICK)
	p.global_position = a
	await _wait(14)
	var corre: float = Vector2(p.velocity.x, p.velocity.z).length()
	_check(medio > 1.0 and medio < entero * 0.75 and corre > entero * 1.3, "media palanca %.1f, entera %.1f y corriendo %.1f m/s" % [medio, entero, corre])
	_eje(JOY_AXIS_LEFT_Y, 0.0)
	await _wait(20)
	_check(Vector2(p.velocity.x, p.velocity.z).length() < 0.3 and not g.corre, "al soltarla se detiene y deja de correr")
	_eje(JOY_AXIS_LEFT_X, 0.12)
	await _wait(10)
	_check(p.palanca == Vector2.ZERO, "una palanca gastada no mueve al jugador")
	_eje(JOY_AXIS_LEFT_X, 0.0)
	p.global_position = a
	# mirar
	var y0: float = p.yaw
	_eje(JOY_AXIS_RIGHT_X, 0.7)
	await _wait(20)
	_check(p.yaw < y0 - 0.1, "la palanca derecha gira la vista: %.2f" % (p.yaw - y0))
	_eje(JOY_AXIS_RIGHT_X, 0.0)
	y0 = p.pitch
	_eje(JOY_AXIS_RIGHT_Y, 0.7)
	await _wait(14)
	_check(p.pitch < y0 - 0.05, "hacia abajo, mira abajo")
	y0 = p.pitch
	Ajustes.v.invertir = true
	await _wait(10)
	_check(p.pitch > y0, "con la vista invertida, al revés")
	Ajustes.v.invertir = false
	_eje(JOY_AXIS_RIGHT_Y, 0.0)
	p.pitch = 0.0
	# gatillos
	p.atk_cd = 0.0
	_eje(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	await _wait(3)
	_check(p.atk_cd > 0.0, "RT ataca")
	var golpes: int = 0
	var antes: float = p.atk_cd
	for i in range(90):                      # se cuentan los golpes: mirar un solo instante falla si cae justo entre dos
		await _wait(1)
		if p.atk_cd > antes + 0.05:
			golpes += 1
		antes = p.atk_cd
	_check(golpes >= 1, "y mantenido sigue atacando: %d golpes más" % golpes)
	_eje(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	await _wait(60)
	_eje(JOY_AXIS_TRIGGER_LEFT, 1.0)
	await _wait(4)
	var g1: bool = p.guard_up
	_eje(JOY_AXIS_TRIGGER_LEFT, 0.0)
	await _wait(4)
	_check(g1 and not p.guard_up, "LT sube y baja la guardia")
	# botones
	_boton(JOY_BUTTON_A, true)
	await _wait(6)
	_boton(JOY_BUTTON_A, false)
	_check(p.global_position.y > 0.12, "A salta: %.2f m" % p.global_position.y)
	await _wait(60)
	await _aprieta(JOY_BUTTON_B)
	await _wait(12)
	var ag: bool = p.crouching
	await _aprieta(JOY_BUTTON_A)
	await _wait(20)
	_check(ag and not p.crouching and p.is_on_floor(), "B agacha y A levanta sin saltar")
	p.owned.pistola = true
	p.ammo.pistola = 5
	var w0: String = p.weapon
	await _aprieta(JOY_BUTTON_RIGHT_SHOULDER)
	var w1: String = p.weapon
	await _aprieta(JOY_BUTTON_LEFT_SHOULDER)
	_check(w1 != w0 and p.weapon == w0, "RB y LB cambian de arma: %s, %s" % [w0, w1])
	var luz: bool = p.flash.visible
	await _aprieta(JOY_BUTTON_DPAD_UP)
	var luz1: bool = p.flash.visible
	await _aprieta(JOY_BUTTON_RIGHT_STICK)
	_check(luz1 != luz and p.flash.visible == luz, "cruceta arriba y R3 prenden y apagan la linterna")
	var pl: bool = main.hud.mis_folded
	await _aprieta(JOY_BUTTON_BACK)
	_check(main.hud.mis_folded != pl, "Select abre y cierra las misiones")
	await _aprieta(JOY_BUTTON_BACK)
	await _shot("6_jugando")

# ---------------------------------------------------------------- lo que se abre encima
func _encima() -> void:
	var p = main.player
	# nota
	var n: Node3D = main.note_nodes[0]
	p.global_position = n.global_position + Vector3(0, -0.85, 0.8)
	p.yaw = 0.0
	await _wait(14)
	_check(String(main.cur_tip.get("t", "")).contains("Leer nota"), "junto a una nota: " + String(main.cur_tip.get("t", "")))
	await _shot("7_aviso")
	await _aprieta(JOY_BUTTON_X)
	_check(main.hud.note_open, "X lee la nota")
	await _shot("8_nota")
	await _aprieta(JOY_BUTTON_X)
	_check(not main.hud.note_open and main.jugando(), "y la cierra")
	# comida
	var c: Node3D = main.food_nodes[0]
	p.global_position = Vector3(c.global_position.x, 0.05, c.global_position.z + 0.8)
	p.hp = 40.0
	await _wait(14)
	await _aprieta(JOY_BUTTON_Y)
	_check(not c.visible and p.hp > 41.0, "Y come: %.0f" % p.hp)
	# soltar una cosa
	main.story.pick(3)
	await _wait(6)
	await _aprieta(JOY_BUTTON_DPAD_DOWN)
	_check(main.story.tools.is_empty(), "cruceta abajo suelta lo que llevas")
	# pausa
	await _aprieta(JOY_BUTTON_START)
	await _cuadros(6)
	_check(main.hud.paused_menu and _que(g.sel) == "Seguir", "Start pausa y elige Seguir: " + _que(g.sel))
	await _shot("9_pausa")
	await _aprieta(JOY_BUTTON_DPAD_RIGHT)
	await _aprieta(JOY_BUTTON_DPAD_RIGHT)
	await _aprieta(JOY_BUTTON_A)
	await _cuadros(4)
	_check(main.menus.kind == "ajustes", "desde la pausa se llega a Ajustes: " + main.menus.kind)
	await _aprieta(JOY_BUTTON_B)
	await _cuadros(4)
	_check(main.hud.paused_menu and not main.menus.is_open(), "y al volver sigue la pausa")
	await _aprieta(JOY_BUTTON_B)
	_check(main.jugando(), "B sigue jugando")
	# tienda
	p.coins = 500
	main.menus.shop()
	await _cuadros(6)
	_check(g.sel is Button and not g.sel.disabled, "en la tienda elige algo que se puede comprar: " + _que(g.sel))
	await _shot("10_tienda")
	var m0: int = p.coins
	await _aprieta(JOY_BUTTON_A)
	await _cuadros(6)
	_check(p.coins < m0 and is_instance_valid(g.sel), "A compra y el marco no se pierde: %d" % p.coins)
	await _aprieta(JOY_BUTTON_B)
	_check(not main.menus.is_open(), "B cierra la tienda")
	# caja fuerte
	main.menus.keypad()
	await _cuadros(6)
	await _aprieta(JOY_BUTTON_DPAD_RIGHT)
	await _aprieta(JOY_BUTTON_DPAD_DOWN)
	await _aprieta(JOY_BUTTON_A)
	_check(main.menus.pad_value == "5", "se marca el código con la cruceta: " + main.menus.pad_value)
	await _aprieta(JOY_BUTTON_B)
	# minijuego
	main.minigame.auto = false
	var gano := [0]
	main.minigame.start("candado", func(): gano[0] += 1)
	await _cuadros(30)
	var mg = main.minigame
	mg.x = mg.z
	_boton(JOY_BUTTON_A, true)
	_boton(JOY_BUTTON_A, false)
	_check(mg.n == 1, "A juega el minijuego: %d" % mg.n)
	await _shot("11_minijuego")
	await _aprieta(JOY_BUTTON_B)
	_check(not mg.active and gano[0] == 0 and main.jugando(), "B lo deja sin ganar")
	# caer y volver a intentarlo
	main.guardado.borra()                 # sin partida guardada: con ella, el botón sería "Seguir desde lo guardado"
	main.guardado.falta = 99.0
	p.hurt(99999.0, p.global_position + Vector3(0, 0, 2))
	await _cuadros(60)
	_check(main.hud.over.visible and _que(g.sel).begins_with("Reintentar"), "al caer elige Reintentar: " + _que(g.sel))
	await _shot("12_caiste")
	p.dead = false
	p.hp = p.mhp
	main.hud.over.visible = false
	await _cuadros(4)
	# mando desconectado en plena partida
	_check(main.jugando(), "de vuelta en el juego")
	Input.joy_connection_changed.emit(0, false)
	await _cuadros(4)
	_check(main.hud.paused_menu and not Mando.activo and g.cartel != null, "si se desconecta, el juego se pausa y avisa")
	await _shot("13_desconectado")
	main.hud.toggle_pause()
	# cinemática
	await _aprieta(JOY_BUTTON_BACK)
	p.flash.visible = false
	main.cine.play("muerte")
	await _cuadros(10)
	await get_tree().create_timer(0.6).timeout
	await _aprieta(JOY_BUTTON_A, 8)
	await _cuadros(6)
	_check(not main.cine.active, "A salta la cinemática")
	_check(not p.flash.visible, "la linterna que estaba apagada sigue apagada")
	p.flash.visible = true
	# y al tocar el teclado se vuelve a él
	await _tecla(KEY_Q)
	_check(not Mando.activo, "una tecla devuelve el control al teclado")

# ---------------------------------------------------------------- dibujos de cada marca
func _estilos() -> void:
	for q in [["Xbox Wireless Controller", "xbox"], ["PS5 Controller", "ps"], ["DualSense Wireless Controller", "ps"], ["Nintendo Switch Pro Controller", "nintendo"], ["USB Gamepad", "xbox"], ["Wireless Controller", "ps"]]:
		_check(Mando.estilo_de(q[0]) == q[1], "%s es %s" % q)
	Mando.activo = true
	for e in ["xbox", "ps", "nintendo"]:
		Mando.estilo = e
		_check(not Controles.traduce("Tomaste la llave. (T para soltarla)").contains("(T "), "aviso en %s: %s" % [e, Controles.traduce("(T para soltarla) · pulsa B · tienda abierta (B)")])
	if main.shot_path != "":
		var fondo := ColorRect.new()
		fondo.color = Color(0.16, 0.12, 0.11)
		fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
		var capa := CanvasLayer.new()
		capa.layer = 100
		add_child(capa)
		capa.add_child(fondo)
		var y: float = 30.0
		for e in ["xbox", "ps", "nintendo"]:
			for alto in [56.0, 34.0, 26.0]:
				var c := Control.new()
				c.position = Vector2(30, y)
				fondo.add_child(c)
				var estilo: String = e
				c.draw.connect(func():
					Mando.estilo = estilo
					var x: float = 0.0
					for b in ["A", "B", "X", "Y", "LB", "RB", "LT", "RT", "L3", "R3", "START", "VIEW", "ARRIBA", "ABAJO", "IZQ", "DER", "CRUZ", "PALANCA_I", "PALANCA_D"]:
						var w: float = Ui.ancho_boton(b, alto)
						Ui.pinta_boton(c, b, Vector2(x + w / 2.0, alto / 2.0), alto)
						x += w + 10.0)
				y += alto + 14.0
		await _shot("14_botones")
		capa.queue_free()
	Mando.estilo = "xbox"
	Mando.activo = false

extends Node
## Autoprueba de los controles que elige el jugador:  -- --controles [--shot=carpeta/nombre]      teclas, ratón y mando
##                                                    -- --movil --controles [--shot=...]           los botones del celular
## Aprieta teclas, botones y pantalla de verdad, por el mismo camino que el jugador.

var main: Node
var g: Mando
var t: CanvasLayer
var fails: int = 0

func run(m: Node) -> void:
	main = m
	g = m.mando
	t = m.touch
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _wait(10)
	_tabla()
	if t == null:
		await _elegir()
		await _jugar()
		await _nombres()
		await _con_mando()
	else:
		await _medidas()
		await _clasico()
		await _acomodar()
		await _joystick()
	_archivo()
	DirAccess.remove_absolute(Ajustes.ruta)
	print("CONTROLES FALLAS: ", fails)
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

func _shot(n: String) -> void:
	if main.shot_path == "":
		return
	await _cuadros(8)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s_%s.png" % [main.shot_path.trim_suffix(".png"), n])

func _manda(ev: InputEvent) -> void:
	Input.parse_input_event(ev)
	Input.flush_buffered_events()

## Una tecla (número positivo) o un botón del ratón (negativo).
func _pon(c: int, abajo: bool) -> void:
	if c > 0:
		var k := InputEventKey.new()
		k.keycode = c as Key
		k.physical_keycode = c as Key
		k.pressed = abajo
		_manda(k)
	else:
		var r := InputEventMouseButton.new()
		r.button_index = -c as MouseButton
		r.pressed = abajo
		r.position = Vector2(3, 3)
		r.global_position = r.position
		_manda(r)

func _toca(c: int, cuadros: int = 3) -> void:
	_pon(c, true)
	await _wait(cuadros)
	_pon(c, false)
	await _wait(2)

func _boton(b: int, abajo: bool) -> void:
	var ev := InputEventJoypadButton.new()
	ev.device = 0
	ev.button_index = b as JoyButton
	ev.pressed = abajo
	_manda(ev)

func _aprieta(b: int, cuadros: int = 4) -> void:
	_boton(b, true)
	await _wait(cuadros)
	_boton(b, false)
	await _wait(3)

func _eje(a: int, v: float) -> void:
	var ev := InputEventJoypadMotion.new()
	ev.device = 0
	ev.axis = a as JoyAxis
	ev.axis_value = v
	_manda(ev)

func _caben(que: String) -> void:
	var p: Control = main.menus.box.get_child(0).get_child(0)
	var r: Rect2 = p.get_global_transform() * Rect2(Vector2.ZERO, p.size)
	_check(Rect2(Vector2.ZERO, p.get_viewport_rect().size).grow(1.0).encloses(r), "%s cabe en la pantalla (%d x %d)" % [que, int(r.size.x), int(r.size.y)])

# ---------------------------------------------------------------- la tabla
func _tabla() -> void:
	var todas: Array = []
	for q in Controles.GRUPOS:
		todas.append_array(q[1])
	var a: Array = Controles.TECLAS.keys()
	var b: Array = todas.duplicate()
	a.sort()
	b.sort()
	_check(a == b and todas.all(func(k): return Controles.NOMBRES.has(k)), "todas las acciones tienen nombre y salen en la pantalla")
	for t_ in [Controles.TECLAS, Controles.BOTONES]:
		var vistas: Array = []
		for k in t_:
			for c in t_[k]:
				if c:
					_check(not vistas.has(c), "%s se usa una sola vez" % str(c))
					vistas.append(c)
	_check(Controles.BOTONES.values().all(func(p): return p.all(func(x): return x == "" or Controles.BOTONES_HAY.has(x))), "los botones del mando existen")
	_check(Controles.teclas == Controles.TECLAS and Controles.botones == Controles.BOTONES, "sin tocar nada, vale lo de fábrica")

# ---------------------------------------------------------------- la pantalla de elegir, con la mano
func _clic(c: Control) -> void:
	var at: Vector2 = get_tree().root.get_final_transform() * c.get_global_rect().get_center()
	for si in [true, false]:
		var r := InputEventMouseButton.new()
		r.button_index = MOUSE_BUTTON_LEFT
		r.pressed = si
		r.position = at
		r.global_position = at
		_manda(r)
		await _wait(2)

func _con_texto(texto: String) -> Button:
	for b in main.menus.box.find_children("*", "Button", true, false):
		if not b.is_queued_for_deletion() and b.text == texto:
			return b
	return null

func _elegir() -> void:
	main.menus.inicio()
	await _wait(3)
	main.menus.ajustes("controles")
	await _wait(3)
	await _shot("a1_ajustes")
	_check(_con_texto("Cambiar") != null, "en Ajustes está el botón para cambiar las teclas")
	await _clic(_con_texto("Cambiar"))
	await _wait(3)
	_check(main.menus.kind == "teclas", "abre la pantalla de las teclas")
	var u: ControlesUi = main.menus.elige
	await _shot("a2_teclas")
	_caben("la pantalla de teclas")
	# una tecla libre
	await _clic(u.cuadros.linterna[1])
	_check(u.espera == ["linterna", 0] and g.escucha.is_valid(), "espera una tecla para la linterna")
	await _shot("a3_espera")
	await _toca(KEY_G)
	_check(Controles.teclas.linterna[0] == KEY_G and not g.escucha.is_valid(), "G queda para la linterna")
	# una que ya usaba otra acción: se cambian entre ellas
	await _clic(u.cuadros.saltar[1])
	await _toca(KEY_E)
	_check(Controles.teclas.saltar[0] == KEY_E and Controles.teclas.usar[0] == KEY_SPACE, "E pasa a saltar y usar se queda con Espacio: " + u.aviso.text)
	await _shot("a4_cambiadas")
	# Esc no cambia nada ni cierra
	await _clic(u.cuadros.comer[1])
	await _toca(KEY_ESCAPE)
	_check(main.menus.kind == "teclas" and Controles.teclas.comer[0] == KEY_F and not g.escucha.is_valid(), "Esc deja la tecla como estaba y no cierra la pantalla")
	# el ratón, y la rueda donde no sirve
	await _clic(u.cuadros.adelante[2])
	await _toca(-4)
	_check(Controles.teclas.adelante[1] == 0 and g.escucha.is_valid(), "la rueda no sirve para caminar: " + u.aviso.text)
	await _toca(-3)
	_check(Controles.teclas.adelante[1] == -3, "el botón del medio, sí")
	await _clic(u.cuadros.soltar[1])
	await _toca(-1)
	_check(Controles.teclas.soltar[0] == -1 and Controles.teclas.atacar[0] == KEY_T, "el clic izquierdo también se puede dar a otra cosa")
	await _shot("a5_raton")
	# vaciar
	await _clic(u.cuadros.agachar[1])
	await _toca(KEY_DELETE)
	_check(Controles.teclas.agachar == [KEY_CTRL, 0], "Supr vacía un cuadro y la otra pasa a ser la primera")
	await _clic(u.cuadros.agachar[1])
	await _toca(KEY_DELETE)
	_check(Controles.sin_nada(false) == ["agachar"] and u.aviso.text.contains("Agacharse"), "si algo se queda sin tecla, avisa: " + u.aviso.text)
	await _shot("a6_sin_tecla")
	# teclas del sistema
	await _clic(u.cuadros.agachar[1])
	await _toca(KEY_META)
	_check(Controles.teclas.agachar == [0, 0] and g.escucha.is_valid(), "la tecla de Windows no se puede elegir")
	await _toca(KEY_ESCAPE)
	# se guarda y vuelve igual
	var antes: Dictionary = Controles.teclas.duplicate(true)
	await _toca(KEY_ESCAPE)
	_check(main.menus.kind == "ajustes" and FileAccess.file_exists(Ajustes.ruta), "Esc vuelve a Ajustes y queda guardado")
	Ajustes.v = Ajustes.FABRICA.duplicate(true)
	Controles.prepara()
	_check(Controles.teclas == Controles.TECLAS, "(vacío)")
	Ajustes.lee()
	Controles.prepara()
	_check(Controles.teclas == antes, "al abrir el juego de nuevo están las teclas elegidas")
	main.menus.elige.abre(false)
	await _wait(3)
	await _clic(_con_texto("Valores de fábrica"))
	_check(Controles.teclas == Controles.TECLAS and Ajustes.v.teclas_mias.is_empty(), "Valores de fábrica las devuelve")
	# Valores de fábrica de Ajustes no toca lo elegido en las otras pantallas
	Controles.pon("linterna", 0, KEY_G)
	main.menus.ajustes("controles")
	await _wait(3)
	await _clic(_con_texto("Valores de fábrica"))
	_check(Controles.teclas.linterna[0] == KEY_G, "los valores de fábrica de Ajustes no borran las teclas elegidas")
	Controles.de_fabrica(false)
	main.menus.close()

# ---------------------------------------------------------------- jugar con otras teclas
const OTRAS := {"adelante": KEY_UP, "atras": KEY_DOWN, "izquierda": KEY_LEFT, "derecha": KEY_RIGHT, "correr": KEY_KP_0, "agachar": KEY_J, "saltar": KEY_ENTER, "linterna": KEY_L,
	"atacar": KEY_K, "bloquear": -3, "arma_sig": KEY_P, "arma_ant": -9, "arma1": KEY_F1, "arma2": -8, "arma3": KEY_F3, "arma4": KEY_F4, "arma5": KEY_F5, "arma6": KEY_F6,
	"usar": KEY_SEMICOLON, "comer": KEY_COMMA, "soltar": KEY_BACKSPACE, "misiones": KEY_TAB, "tienda": KEY_HOME}

func _jugar() -> void:
	var p = main.player
	main.start_game("normal")
	main.menus.close()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	await _wait(20)
	for e in main.enemies:
		e.set_physics_process(false)
	for k in OTRAS:
		for i in [1, 0]:
			Controles.pon(k, i, 0)
		Controles.pon(k, 0, OTRAS[k])
	main.controles_nuevos()
	_check(OTRAS.keys().all(func(k): return Controles.teclas[k] == [OTRAS[k], 0]), "todas las teclas cambiadas a la vez")
	p.position = Vector3(18.0, 0.05, 6.5)
	p.yaw = 0.0
	await _wait(10)
	# las viejas ya no hacen nada
	var a0: Vector3 = p.position
	var luz: bool = p.flash.visible
	for c in [KEY_W, KEY_D, KEY_Q, KEY_SPACE, KEY_7, -1, -2, KEY_O]:
		await _toca(c, 6)
	_check(p.position.distance_to(a0) < 0.05 and p.flash.visible == luz and p.atk_cd <= 0.0 and not p.guard_held and main.hud.mis_folded == false, "las teclas de antes ya no hacen nada")
	for q in [["adelante", Vector3(0, 0, -1)], ["atras", Vector3(0, 0, 1)], ["izquierda", Vector3(-1, 0, 0)], ["derecha", Vector3(1, 0, 0)]]:
		p.position = Vector3(18.0, 0.05, 6.5)
		_pon(OTRAS[q[0]], true)
		await _wait(22)
		var v := Vector3(p.velocity.x, 0, p.velocity.z)
		_check(v.length() > 3.0 and v.normalized().dot(q[1]) > 0.95, "%s con %s" % [Controles.NOMBRES[q[0]], Controles.tapa(OTRAS[q[0]])])
		if q[0] == "derecha":
			_pon(OTRAS.correr, true)
			await _wait(14)
			_check(Vector2(p.velocity.x, p.velocity.z).length() > 4.6, "y corre con " + Controles.tapa(OTRAS.correr))
			_pon(OTRAS.correr, false)
		_pon(OTRAS[q[0]], false)
		await _wait(8)
	_pon(OTRAS.agachar, true)
	await _wait(20)
	_check(p.crouching, "se agacha con " + Controles.tapa(OTRAS.agachar))
	_pon(OTRAS.agachar, false)
	await _wait(20)
	var y0: float = p.position.y
	_pon(OTRAS.saltar, true)
	await _wait(10)
	_check(p.position.y > y0 + 0.3, "salta con " + Controles.tapa(OTRAS.saltar))
	_pon(OTRAS.saltar, false)
	await _wait(40)
	await _toca(OTRAS.linterna)
	_check(p.flash.visible != luz, "linterna con " + Controles.tapa(OTRAS.linterna))
	await _toca(OTRAS.linterna)
	await _toca(OTRAS.atacar)
	_check(p.atk_cd > 0.0, "ataca con " + Controles.tapa(OTRAS.atacar))
	await _wait(50)
	_pon(OTRAS.bloquear, true)
	await _wait(3)
	_check(p.guard_held and p.guard_up, "bloquea con " + Controles.tapa(OTRAS.bloquear))
	_pon(OTRAS.bloquear, false)
	await _wait(3)
	_check(not p.guard_held, "y al soltarlo baja")
	for k in p.SLOTS:
		p.owned[k] = true
	p.ammo = {"pistola": 24, "escopeta": 6}
	for i in range(6):
		await _toca(OTRAS["arma%d" % (i + 1)])
		_check(p.weapon == p.SLOTS[i], "%s con %s" % [p.SLOTS[i], Controles.tapa(OTRAS["arma%d" % (i + 1)])])
	p.set_weapon("machete")
	await _toca(OTRAS.arma_sig)
	_check(p.weapon == "mazo", "próxima arma con " + Controles.tapa(OTRAS.arma_sig))
	await _toca(OTRAS.arma_ant)
	_check(p.weapon == "machete", "arma anterior con " + Controles.tapa(OTRAS.arma_ant))
	await _toca(OTRAS.misiones)
	_check(main.hud.mis_folded, "misiones con " + Controles.tapa(OTRAS.misiones))
	await _toca(OTRAS.misiones)
	main.story.pick(3)
	await _wait(8)
	await _shot("b1_hud")
	await _toca(OTRAS.soltar)
	_check(main.story.tools.is_empty(), "suelta con " + Controles.tapa(OTRAS.soltar))
	var comida: Node3D = main.food_nodes[0]
	p.position = Vector3(18.0, 0.05, 6.5)
	comida.global_position = p.global_position + Vector3(0.3, 0.6, 0)
	p.hp = 50.0
	await _wait(12)
	await _toca(OTRAS.comer)
	_check(p.hp > 55.0, "come con " + Controles.tapa(OTRAS.comer))
	# usar: abre la nota, y la misma tecla la cierra sin volver a abrirla
	var nota: Node3D = null
	for n in main.note_nodes:
		if n.visible and absf(n.global_position.y - 0.9) < 1.0:
			nota = n
			break
	p.position = Vector3(nota.position.x, 0.05, nota.position.z)
	p.velocity = Vector3.ZERO
	main.food_nodes[1].global_position = p.global_position + Vector3(0.3, 0.6, 0)
	await _wait(14)
	await _shot("b2_aviso")
	await _toca(OTRAS.usar, 8)
	_check(main.hud.note_open, "lee con " + Controles.tapa(OTRAS.usar))
	await _shot("b3_nota")
	await _toca(OTRAS.usar, 8)
	_check(not main.hud.note_open, "y la cierra con la misma")
	await _wait(10)
	_check(not main.hud.note_open, "sin volver a abrirla")
	# minijuego y tienda
	main.minigame.start("mecanismo", func(): pass, "[E] Bajar la palanca")
	await _wait(10)
	_pon(OTRAS.usar, true)
	await _cuadros(2)
	_check(main.minigame.hold, "en los minijuegos también vale la de usar")
	_pon(OTRAS.usar, false)
	await _toca(KEY_ESCAPE)
	_check(not main.minigame.active, "Esc sale del minijuego")
	main.menus.shop()
	await _wait(3)
	await _shot("b4_tienda")
	await _toca(OTRAS.usar)
	_check(not main.menus.is_open(), "la de usar cierra la tienda")
	await _wait(6)
	_check(not main.hud.note_open, "sin usar lo que hay al lado")
	await _toca(KEY_ESCAPE)
	await _wait(3)
	_check(main.hud.paused_menu, "Esc sigue siendo la pausa")
	await _shot("b5_pausa")
	# desde la pausa se cambia una tecla y la lista queda al día
	main.menus.ajustes("controles")
	await _wait(2)
	main.menus.elige.abre(false)
	await _wait(2)
	Controles.de_fabrica(false)
	main.controles_nuevos()
	await _toca(KEY_ESCAPE)
	await _toca(KEY_ESCAPE)
	_check(main.hud.paused_menu and not main.menus.is_open(), "de los ajustes se vuelve a la pausa")
	await _shot("b6_pausa_fabrica")
	await _toca(KEY_ESCAPE)
	_check(not main.hud.paused_menu, "y al juego")
	# correr y agacharse sin mantener, con otra tecla
	Controles.pon("agachar", 0, KEY_X)
	Ajustes.v.fijar = true
	await _toca(KEY_X)
	await _wait(20)
	_check(p.crouching, "sin mantener: un toque agacha")
	await _toca(KEY_X)
	await _wait(20)
	_check(not p.crouching, "y otro levanta")
	Ajustes.v.fijar = false
	Controles.de_fabrica(false)
	main.controles_nuevos()

# ---------------------------------------------------------------- los textos dicen la tecla que es
func _nombres() -> void:
	_check(main.hud.con_que("Tomaste la llave roja. (T para soltarla)") == "Tomaste la llave roja. (T para soltarla)", "de fábrica: " + main.hud.con_que("(T para soltarla)"))
	Controles.pon("soltar", 0, -3)
	Controles.pon("tienda", 0, KEY_UP)
	Controles.pon("usar", 0, KEY_X)
	var q: String = main.hud.con_que("Tomaste la llave roja. (T para soltarla) · pulsa B · tienda abierta (B) · apretar [E].")
	_check(q == "Tomaste la llave roja. (clic del medio para soltarla) · pulsa la flecha arriba · tienda abierta (la flecha arriba) · apretar X.", "con otras: " + q)
	_check(Controles.nombra("Con @arma_sig sacas la próxima arma.") == "Con la rueda hacia abajo sacas la próxima arma." and Controles.nombra("@arma1 y @usar") == "1 y X", "los consejos: " + Controles.nombra("Con @arma_sig sacas la próxima arma."))
	Controles.de_fabrica(false)
	main.controles_nuevos()
	if main.shot_path == "":
		return
	# muestrario de teclas dibujadas
	var fondo := ColorRect.new()
	fondo.color = Color(0.16, 0.12, 0.11)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	var capa := CanvasLayer.new()
	capa.layer = 100
	add_child(capa)
	capa.add_child(fondo)
	var y: float = 24.0
	for alto in [60.0, 34.0, 26.0]:
		for grupo in [[-1, -2, -3, -4, -5, -6, -7, -8, -9, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT], [KEY_E, KEY_SEMICOLON, KEY_COMMA, KEY_SPACE, KEY_SHIFT, KEY_CTRL, KEY_TAB, KEY_KP_0, KEY_KP_ADD, KEY_BACKSPACE, KEY_PAGEUP, KEY_F12, KEY_HOME]]:
			var x: float = 20.0
			for c in grupo:
				var k: Control = Ui.tecla(fondo, "#%d" % c, alto)
				k.position = Vector2(x, y)
				k.size = k.custom_minimum_size
				x += k.size.x + 12.0
			y += alto + 14.0
	await _shot("c1_teclas")
	capa.queue_free()
	# las tarjetas que enseñan, con otras teclas
	for k in OTRAS:
		Controles.pon(k, 0, OTRAS[k])
	main.controles_nuevos()
	Ajustes.v.ensena = true
	for k in ["camina", "usa", "corre", "pega", "bloquea", "arma", "sigilo"]:
		main.hud.leccion._muestra(k)
		await get_tree().create_timer(0.4).timeout
		await _shot("c2_" + k)
	main.hud.leccion._quita()
	Ajustes.v.ensena = false
	Controles.de_fabrica(false)
	main.controles_nuevos()

# ---------------------------------------------------------------- mando
func _con_mando() -> void:
	var p = main.player
	p.position = Vector3(18.0, 0.05, 6.5)
	p.yaw = 0.0
	main.menus.ajustes("controles")
	await _aprieta(JOY_BUTTON_BACK)
	await _wait(4)
	main.menus.ajustes("controles")
	await _wait(4)
	await _shot("d1_ajustes")
	main.menus.elige.abre(true)
	await _wait(14)
	var u: ControlesUi = main.menus.elige
	_check(u.cuadros.size() == Controles.BOTONES.size() and g.sel != null, "la pantalla de los botones se maneja con el mando")
	_caben("la pantalla de botones")
	await _shot("d2_mandos")
	g._pon(u.cuadros.saltar[1])
	await _aprieta(JOY_BUTTON_A)
	_check(u.espera == ["saltar", 0], "A sobre un cuadro: espera un botón")
	await _aprieta(JOY_BUTTON_B)
	_check(Controles.botones.saltar[0] == "B" and Controles.botones.agachar[0] == "A" and main.menus.kind == "mandos", "B queda para saltar, agacharse se queda con A, y no cierra la pantalla")
	g._pon(u.cuadros.atacar[1])
	await _aprieta(JOY_BUTTON_A)
	_eje(JOY_AXIS_TRIGGER_LEFT, 1.0)
	await _wait(3)
	_eje(JOY_AXIS_TRIGGER_LEFT, 0.0)
	await _wait(3)
	_check(Controles.botones.atacar[0] == "LT" and Controles.botones.bloquear[0] == "RT", "los gatillos también se eligen")
	var donde: Control = u.cuadros.usar[1]
	g._pon(donde)
	await _aprieta(JOY_BUTTON_A)
	await _aprieta(JOY_BUTTON_DPAD_DOWN, 40)
	_check(Controles.botones.usar[0] == "ABAJO" and g.sel == donde, "la cruceta se puede elegir y no mueve el marco")
	await _aprieta(JOY_BUTTON_A)
	await _aprieta(JOY_BUTTON_START)
	_check(Controles.botones.usar[0] == "ABAJO" and not g.escucha.is_valid(), "START deja el botón como estaba")
	await _shot("d3_mandos")
	await _aprieta(JOY_BUTTON_B)
	_check(main.menus.kind == "ajustes", "en los menús B sigue siendo volver")
	main.menus.close()
	Controles.pon("correr", 0, "Y")
	main.controles_nuevos()
	await _wait(10)
	# en el juego
	var y0: float = p.position.y
	_boton(JOY_BUTTON_B, true)
	await _wait(10)
	_check(p.position.y > y0 + 0.3, "B salta")
	_boton(JOY_BUTTON_B, false)
	await _wait(40)
	await _aprieta(JOY_BUTTON_A)
	await _wait(20)
	_check(p.crouching, "A se agacha")
	await _aprieta(JOY_BUTTON_A)
	await _wait(20)
	_eje(JOY_AXIS_TRIGGER_LEFT, 1.0)
	await _wait(3)
	_check(p.atk_cd > 0.0 and not p.guard_held, "LT ataca")
	var otra: bool = false
	var ultimo: float = p.atk_cd
	for i in range(70):
		await get_tree().physics_frame
		otra = otra or p.atk_cd > ultimo + 0.05
		ultimo = p.atk_cd
	_check(otra, "y manteniéndolo sigue")
	_eje(JOY_AXIS_TRIGGER_LEFT, 0.0)
	await _wait(50)
	_eje(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	await _wait(3)
	_check(p.guard_held, "RT bloquea")
	_eje(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	await _wait(3)
	_check(not p.guard_held, "y al soltarlo baja")
	_eje(JOY_AXIS_LEFT_Y, -1.0)
	await _wait(12)
	await _aprieta(JOY_BUTTON_Y)
	await _wait(12)
	_check(Vector2(p.velocity.x, p.velocity.z).length() > 4.6, "Y corre")
	_eje(JOY_AXIS_LEFT_Y, 0.0)
	await _wait(20)
	# palancas al revés
	Ajustes.v.palancas = "zurdo"
	main.ajuste_cambio("palancas")
	p.position = Vector3(18.0, 0.05, 6.5)
	_eje(JOY_AXIS_RIGHT_Y, -1.0)
	await _wait(20)
	_check(p.velocity.z < -3.0, "con las palancas al revés se camina con la derecha")
	_eje(JOY_AXIS_RIGHT_Y, 0.0)
	var yaw: float = p.yaw
	_eje(JOY_AXIS_LEFT_X, 1.0)
	await _wait(12)
	_eje(JOY_AXIS_LEFT_X, 0.0)
	_check(p.yaw < yaw - 0.1, "y se mira con la izquierda")
	await _wait(10)
	await _aprieta(JOY_BUTTON_START)
	await _wait(3)
	_check(main.hud.paused_menu, "START sigue siendo la pausa")
	await _shot("d4_pausa")
	await _aprieta(JOY_BUTTON_START)
	Ajustes.v.palancas = "normal"
	Ajustes.v.ensena = true
	for k in ["camina", "corre", "usa"]:
		main.hud.leccion._muestra(k)
		await get_tree().create_timer(0.4).timeout
		await _shot("d5_" + k)
	main.hud.leccion._quita()
	Ajustes.v.ensena = false
	_check(main.hud.con_que("(T para soltarla)") == "(X para soltarla)", "los avisos nombran el botón: " + main.hud.con_que("(T para soltarla)"))
	Controles.de_fabrica(true)
	main.controles_nuevos()
	_check(Controles.botones == Controles.BOTONES, "y vuelven los de fábrica")

# ---------------------------------------------------------------- celular
func _px(at: Vector2) -> Vector2:
	return get_tree().root.get_final_transform() * at

func _dedo(i: int, at: Vector2, abajo: bool) -> void:
	var ev := InputEventScreenTouch.new()
	ev.index = i
	ev.position = _px(at)
	ev.pressed = abajo
	_manda(ev)

func _lleva(i: int, de: Vector2, a: Vector2) -> void:
	var ev := InputEventScreenDrag.new()
	ev.index = i
	ev.position = _px(a)
	ev.relative = _px(a) - _px(de)
	_manda(ev)

func _tap(at: Vector2, cuadros: int = 5) -> void:
	_dedo(0, at, true)
	await _wait(cuadros)
	_dedo(0, at, false)
	await _wait(3)

func _en(k: String) -> Vector2:
	var bs: Dictionary = t.buttons()
	return bs[k][1] if bs.has(k) else Vector2(-999, -999)

## Que en ningún celular un botón tape a otro, quede cortado o caiga encima del plano o de la vida.
func _medidas() -> void:
	for d in Toques.DISENOS:
		for ancho in [1024.0, 1152.0, 1280.0, 1366.0]:
			for borde in [0.0, 44.0]:
				for grande in [80, 100, 130]:
					Ajustes.v.botones = grande
					var s := Vector2(ancho, 576.0)
					var q: Dictionary = {}
					for k in Toques.DISENOS[d]:
						q[k] = Toques.donde(d, k, s, borde)
					var mal: Array = []
					for a in q:
						if not Rect2(borde, 0, s.x - borde * 2.0, s.y).grow(1.0).encloses(Rect2(q[a][0] - Vector2.ONE * q[a][1], Vector2.ONE * q[a][1] * 2.0)):
							mal.append(a + " se sale")
						for b in q:
							if a < b and q[a][0].distance_to(q[b][0]) < q[a][1] + q[b][1] + (3.0 if grande <= 100 else 0.0):
								mal.append("%s tapa a %s" % [a, b])
						for c in [["la vida", Rect2(borde + 10, 6, 284, 62)], ["las cosas", Rect2(borde + 22, 74, 156, 48)], ["el plano", Rect2(s.x - borde - 194, 8, 185, 185)], ["las misiones", Rect2(s.x - borde - 418, 8, 156, 34)]]:
							var cerca: Vector2 = q[a][0].clamp(c[1].position, c[1].end)
							if cerca.distance_to(q[a][0]) < q[a][1] - 2.0:
								mal.append("%s sobre %s" % [a, c[0]])
					_check(mal.is_empty(), "%s a %d %% en %d, borde %d %s" % [d, grande, int(ancho), int(borde), "" if mal.is_empty() else str(mal)])
	Ajustes.v.botones = 100

func _clasico() -> void:
	var p = main.player
	main.start_game("normal")
	await _wait(20)
	for e in main.enemies:
		e.set_physics_process(false)
	p.position = Vector3(18.0, 0.05, 6.5)
	p.yaw = -PI / 2.0
	await _wait(10)
	await _shot("e1_comodo")
	Ajustes.v.diseno = "clasico"
	main.ajuste_cambio("diseno")
	await _wait(5)
	var bs: Dictionary = t.buttons()
	_check(bs.size() == 11 and not bs.usar[3] and not bs.arma[3] and not bs.comer[3] and not bs.soltar[3], "el clásico tiene todos los botones; los que ahora no sirven, apagados: " + str(bs.keys()))
	await _shot("e2_clasico")
	await _tap(_en("atacar"), 3)
	_check(p.atk_cd > 0.0, "ATACAR ataca")
	await _wait(50)
	_dedo(0, _en("bloquear"), true)
	await _wait(3)
	_check(p.guard_held, "BLOQUEAR sube la guardia")
	_dedo(0, _en("bloquear"), false)
	await _wait(3)
	_check(not p.guard_held, "y al soltarlo baja")
	var y0: float = p.position.y
	_dedo(0, _en("saltar"), true)
	await _wait(8)
	_check(p.position.y > y0 + 0.25, "SALTAR salta al tocarlo")
	_dedo(0, _en("saltar"), false)
	await _wait(40)
	await _tap(_en("agachar"))
	await _wait(20)
	_check(p.crouching and t.buttons().agachar[0] == "PARARSE", "AGACHAR agacha")
	await _tap(_en("agachar"))
	await _wait(20)
	_check(not p.crouching, "y otro toque levanta")
	var luz: bool = p.flash.visible
	await _tap(_en("luz"))
	_check(p.flash.visible != luz, "LUZ prende y apaga")
	await _tap(_en("luz"))
	# correr sin llevar el joystick a fondo; vuelve al comienzo para tener piso libre por delante aunque el equipo vaya lento
	p.position = Vector3(16.5, 0.05, 6.5)
	var j: Vector2 = t.sitios.joy[0]
	_dedo(1, j, true)
	_lleva(1, j, j + Vector2(0, -52))
	await _wait(20)
	_check(Vector2(p.velocity.x, p.velocity.z).length() < 4.0, "a medias camina")
	await _tap(_en("correr"))
	await _wait(14)
	_check(Vector2(p.velocity.x, p.velocity.z).length() > 4.6 and t.corre_on, "CORRER corre (%.1f, %s, %s)" % [Vector2(p.velocity.x, p.velocity.z).length(), t.corre_on, p.position])
	_dedo(1, j + Vector2(0, -52), false)
	await _wait(20)
	_check(not t.corre_on and Vector2(p.velocity.x, p.velocity.z).length() < 0.3, "y se apaga al soltar el joystick")
	p.owned["machete"] = true
	p.owned["mazo"] = true
	await _tap(_en("arma"))
	_check(p.weapon == "machete", "ARMA pasa a la siguiente")
	main.story.pick(3)
	await _wait(20)
	_check(t.buttons().soltar[3], "con algo encima se enciende SOLTAR")
	await _tap(_en("soltar"))
	_check(main.story.tools.is_empty(), "y lo suelta")
	var nota: Node3D = null
	for n in main.note_nodes:
		if n.visible and absf(n.global_position.y - 0.9) < 1.0:
			nota = n
			break
	p.position = Vector3(nota.position.x, 0.05, nota.position.z)
	p.velocity = Vector3.ZERO
	main.food_nodes[0].global_position = p.global_position + Vector3(0.3, 0.6, 0)
	p.hp = 50.0
	await _wait(14)
	await RenderingServer.frame_post_draw
	_check(main.hud.tip_lbl.text.begins_with("USAR: ") and main.hud.tip_lbl.text.contains("\nCOMER: "), "el aviso nombra los botones: " + main.hud.tip_lbl.text.replace("\n", " / "))
	await _shot("e3_aviso")
	await _tap(_en("comer"))
	_check(p.hp > 55.0 and not main.hud.note_open, "COMER come")
	await _tap(_en("usar"))
	_check(main.hud.note_open, "USAR lee la nota")
	await _shot("e4_nota")
	main.hud.close_note()
	await _wait(8)
	main.hud.say("Tomaste la llave roja. Abre un candado de la puerta del patio. (T para soltarla)", 5.0)
	await _wait(8)
	var m: Rect2 = main.hud.msg_caja.get_global_rect()
	var libre: bool = true
	for k in t.sitios:
		var c: Vector2 = t.sitios[k][0]
		if c.clamp(m.position, m.end).distance_to(c) < float(t.sitios[k][1]) - 2.0:
			libre = false
	_check(libre and main.hud.msg_lbl.text.contains("SOLTAR"), "los mensajes caben entre los botones: %s %s" % [main.hud.msg_lbl.text, m])
	await _shot("e5_mensaje")
	await _tap(_en("pausa"))
	_check(main.hud.paused_menu, "la pausa pausa")
	await _shot("e6_pausa")
	main.hud.toggle_pause()
	Ajustes.v.ensena = true
	for k in ["sigilo", "linterna", "come"]:
		main.hud.leccion._muestra(k)
		await get_tree().create_timer(0.4).timeout
		await _shot("e7_" + k)
	main.hud.leccion._quita()
	Ajustes.v.ensena = false

func _arrastra(de: Vector2, a: Vector2) -> void:
	_dedo(0, de, true)
	await _wait(2)
	for i in range(1, 7):
		_lleva(0, de.lerp(a, (i - 1) / 6.0), de.lerp(a, i / 6.0))
		await _wait(1)
	_dedo(0, a, false)
	await _wait(4)

func _acomodar() -> void:
	var s: Vector2 = t.screen()
	main.menus.ajustes("controles")
	await _wait(4)
	await _shot("f1_ajustes")
	_check(_con_texto("Acomodar") != null, "en Ajustes está el botón para acomodar")
	await _tap(_con_texto("Acomodar").get_global_rect().get_center())
	await _wait(4)
	_check(main.menus.kind == "acomoda", "abre la pantalla para acomodar")
	var a: Acomoda = main.menus.box.get_child(0)
	await _shot("f2_acomoda")
	_check(a.tapados.is_empty(), "de fábrica ninguno se tapa")
	var de: Vector2 = a.sitios.saltar[0]
	var meta := Vector2(s.x - 330.0, s.y - 330.0)
	await _arrastra(de + Vector2(8, 5), meta + Vector2(8, 5))
	_check(a.sitios.saltar[0].distance_to(meta) < 3.0 and a.cual == "saltar", "arrastrar mueve el botón: " + str(a.sitios.saltar[0]))
	await _arrastra(a.sitios.saltar[0], a.sitios.usar[0] + Vector2(20, 0))
	_check(a.tapados.has("saltar") and a.tapados.has("usar"), "si queda encima de otro, avisa: " + a.nota.text)
	await _shot("f3_tapado")
	await _arrastra(a.sitios.saltar[0], Vector2(s.x + 200.0, -300.0))
	_check(Rect2(Vector2.ZERO, s).encloses(Rect2(a.sitios.saltar[0] - Vector2.ONE * a.sitios.saltar[1], Vector2.ONE * a.sitios.saltar[1] * 2.0)), "no se puede sacar de la pantalla")
	await _arrastra(a.sitios.saltar[0], meta)
	var r0: float = a.sitios.saltar[1]
	a.tamano.pon(150)
	await _wait(2)
	_check(absf(a.sitios.saltar[1] - r0 * 1.5) < 0.6 and a.sitios.saltar[0].distance_to(meta) < 3.0, "se agranda sin moverse (%.0f a %.0f)" % [r0, a.sitios.saltar[1]])
	await _shot("f4_grande")
	var antes: Dictionary = Ajustes.v.toques_mios.duplicate(true)
	await _tap(_con_texto("Listo").get_global_rect().get_center())
	_check(main.menus.kind == "ajustes", "Listo vuelve a Ajustes")
	Ajustes.v.toques_mios = {}
	Ajustes.lee()
	_check(Ajustes.v.toques_mios == antes and Ajustes.v.diseno == "clasico", "queda guardado: " + str(antes))
	main.menus.close()
	t.acomoda()
	await _wait(5)
	_check(_en("saltar").distance_to(meta) < 3.0, "y en el juego está donde se dejó")
	var y0: float = main.player.position.y
	_dedo(0, meta, true)
	await _wait(8)
	_check(main.player.position.y > y0 + 0.25, "tocándolo ahí, salta")
	_dedo(0, meta, false)
	await _wait(40)
	await _shot("f5_juego")
	# el otro diseño tiene sus propios lugares
	main.menus.acomoda_botones("comodo")
	await _wait(4)
	a = main.menus.box.get_child(0)
	_check(Ajustes.v.diseno == "comodo" and Toques.tamano("comodo", "saltar") == 100, "cada diseño guarda lo suyo")
	await _shot("f6_comodo")
	# para zurdos
	await _tap(_con_texto("Para zurdos").get_global_rect().get_center())
	_check(a.sitios.atacar[0].x < s.x * 0.2 and a.sitios.joy[0].x > s.x * 0.8 and a.sitios.pausa[0].x > s.x / 2.0 and a.tapados.is_empty(), "para zurdos: todo pasa al otro lado, menos la pausa")
	await _shot("f7_zurdos")
	main.menus.close()
	await _wait(8)
	_check(t.al_lado("Arrastra por la derecha para mirar") == "Arrastra por la izquierda para mirar", "y los textos también: " + t.al_lado("Arrastra por la izquierda para caminar"))
	var j := Vector2(s.x - 170.0, s.y - 150.0)
	_dedo(1, j, true)
	_lleva(1, j, j + Vector2(0, -60))
	await _wait(14)
	_check(t.fingers.get(1, "") == "joy" and Vector2(main.player.velocity.x, main.player.velocity.z).length() > 2.5, "se camina con la derecha")
	await _shot("f8_zurdo_juego")
	_dedo(1, j + Vector2(0, -60), false)
	await _wait(10)
	main.menus.acomoda_botones()
	await _wait(4)
	await _tap(_con_texto("Todos a su lugar").get_global_rect().get_center())
	_check(not Ajustes.v.toques_mios.has("comodo") and Ajustes.v.toques_mios.has("clasico"), "Todos a su lugar borra solo los de este diseño")
	Toques.olvida("clasico")
	main.menus.close()
	await _wait(5)

func _joystick() -> void:
	var j: Vector2 = t.sitios.joy[0]
	Ajustes.v.joystick = "fijo"
	_dedo(1, j + Vector2(0, -230), true)
	await _wait(3)
	_check(t.fingers.get(1, "") == "mirar", "joystick fijo: lejos de él se mira")
	_dedo(1, j + Vector2(0, -230), false)
	_dedo(1, j + Vector2(0, -60), true)
	await _wait(14)
	_check(t.fingers.get(1, "") == "joy" and t.joy_at == j and t.joy_v.y < -0.6, "y tocándolo se camina para ese lado")
	Ajustes.v.opacidad = 40
	await _shot("g1_transparente")
	_dedo(1, j + Vector2(0, -60), false)
	Ajustes.v.opacidad = 100
	Ajustes.v.joystick = "suelto"
	# Endless
	main.endless.start()
	await _wait(30)
	for d in ["comodo", "clasico"]:
		Ajustes.v.diseno = d
		main.ajuste_cambio("diseno")
		await _wait(5)
		_check(t.buttons().usar[0] == "TIENDA" and not t.buttons().has("comer"), "Endless, %s: TIENDA en el descanso" % d)
		await _shot("g2_endless_" + d)
	main.endless.tm = 2
	await _wait(200)
	_check(not t.buttons().usar[3], "en la oleada se apaga")
	await _shot("g3_oleada")
	Ajustes.v.diseno = "comodo"
	main.ajuste_cambio("diseno")

# ---------------------------------------------------------------- un archivo roto no hace daño
func _archivo() -> void:
	var f := FileAccess.open(Ajustes.ruta, FileAccess.WRITE)
	f.store_string('{"teclas_mias": {"saltar": [69, 0], "volar": [70, 0], "usar": "x", "comer": [16777217, -4], "atacar": [1, 2, 3]}, "botones_mios": {"saltar": ["B", ""], "usar": ["ZZ", 5]}, "toques_mios": {"comodo": {"atacar": [-100, -90, 9], "nada": [1, 2, 3], "saltar": ["a", 1, 1]}, "otro": {}}, "diseno": "raro"}')
	f.close()
	Ajustes.v = Ajustes.FABRICA.duplicate(true)
	Ajustes.lee()
	Controles.prepara()
	_check(Ajustes.v.teclas_mias.keys() == ["comer", "saltar"] or Ajustes.v.teclas_mias.keys() == ["saltar", "comer"], "solo entran acciones y teclas que existen: " + str(Ajustes.v.teclas_mias))
	_check(Controles.teclas.saltar[0] == KEY_E and Controles.teclas.usar[0] != KEY_E, "una tecla no queda en dos cosas: usar " + str(Controles.teclas.usar))
	_check(Controles.botones.saltar[0] == "B" and Controles.botones.agachar[0] == "", "ni un botón: " + str(Controles.botones.agachar))
	_check(Ajustes.v.toques_mios == {"comodo": {"atacar": [-100.0, -90.0, 1.8]}} and Ajustes.v.diseno == "comodo", "lugares raros se corrigen: " + str(Ajustes.v.toques_mios))
	Ajustes.v = Ajustes.FABRICA.duplicate(true)
	Controles.prepara()

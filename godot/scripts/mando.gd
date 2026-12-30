class_name Mando
extends CanvasLayer
## Mando de Xbox, PlayStation, Nintendo o genérico, para todo el juego: partida, minijuegos, cinemáticas y menús.
## Godot ya acomoda cada modelo: A es siempre el botón de abajo, B el de la derecha, X el de la izquierda e Y el de arriba;
## lo único que cambia es cómo se dibuja (Ui.pinta_boton) y cómo se nombra (letrero y nombre).
## Se pasa solo del teclado al mando, y al revés, con lo último que se haya tocado.
## En los menús un marco dorado señala lo elegido; también se mueve con las flechas del teclado y Enter.

## Qué botón reemplaza a las teclas que no se pueden cambiar. Las demás están en controles.gd, con lo que haya elegido el jugador.
const TECLAS := {"R": "A", "Espacio": "A", "Esc": "START"}
const BOTON := {JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3", JOY_BUTTON_START: "START", JOY_BUTTON_BACK: "VIEW", JOY_BUTTON_TOUCHPAD: "VIEW",
	JOY_BUTTON_DPAD_UP: "ARRIBA", JOY_BUTTON_DPAD_DOWN: "ABAJO", JOY_BUTTON_DPAD_LEFT: "IZQ", JOY_BUTTON_DPAD_RIGHT: "DER"}
const CRUCETA := {"ARRIBA": Vector2.UP, "ABAJO": Vector2.DOWN, "IZQ": Vector2.LEFT, "DER": Vector2.RIGHT}
const FLECHAS := {KEY_UP: Vector2.UP, KEY_DOWN: Vector2.DOWN, KEY_LEFT: Vector2.LEFT, KEY_RIGHT: Vector2.RIGHT}
## Lo que lleva escrito cada botón según el mando. Lo que no está se escribe igual.
const LETRAS := {
	"xbox": {"L3": "LS", "R3": "RS"},
	"ps": {"LB": "L1", "RB": "R1", "LT": "L2", "RT": "R2", "START": "OPTIONS", "VIEW": "SHARE"},
	"nintendo": {"A": "B", "B": "A", "X": "Y", "Y": "X", "LB": "L", "RB": "R", "LT": "ZL", "RT": "ZR", "START": "+", "VIEW": "−"}}
const PALABRAS := {"A": "equis", "B": "círculo", "X": "cuadrado", "Y": "triángulo"}         # los de PlayStation no llevan letras
const CRUZ := {"ARRIBA": "cruceta arriba", "ABAJO": "cruceta abajo", "IZQ": "cruceta izquierda", "DER": "cruceta derecha", "START": "Start", "VIEW": "Select"}
const GIRO := Vector2(3.1, 2.1)     # radianes por segundo con la palanca a fondo
const QUIETA := 0.16                # lo que se puede mover una palanca gastada sin que cuente

static var activo: bool = false     # se está jugando con el mando
static var estilo: String = "xbox"
static var dev: int = -1

var main: Node
var marco: Control
var pista: HBoxContainer
var pista_de: String = "-"
var cartel: PanelContainer
var cartel_t: float = 0.0
var gatillo: Dictionary = {"LT": false, "RT": false}
var manten: Dictionary = {}         # botones que se siguen apretando desde que se jugaba, y para qué era cada uno
var escucha := Callable()           # controles_ui.gd espera que se apriete algo: recibe la tecla (número) o el botón (texto)
var corre: bool = false
var andaba: bool = false
var a_fondo: float = 0.0            # hace cuánto que se gira a tope: empieza preciso y después acelera
# menús
var flechas: bool = false           # se están usando las flechas del teclado
var sel: Control = null             # lo que señala el marco
var menu: String = ""
var donde := Vector2.INF            # dónde estaba lo último elegido: al rehacerse un menú se vuelve al mismo lugar
var nuevo: int = 0
var rep_d := Vector2.ZERO
var rep_t: float = 0.0
var caja := Rect2()
var brillo: float = 0.0

func setup(m: Node) -> void:
	main = m
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	marco = Control.new()
	marco.set_anchors_preset(Control.PRESET_FULL_RECT)
	marco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marco.draw.connect(_pinta_marco)
	add_child(marco)
	pista = Ui.fila(self, 8)
	pista.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 0)
	pista.grow_vertical = Control.GROW_DIRECTION_BEGIN
	pista.offset_left = 24.0
	pista.offset_top = -40.0
	pista.offset_bottom = -10.0
	Input.joy_connection_changed.connect(_conexion)

func _exit_tree() -> void:
	if dev >= 0:
		Input.stop_joy_vibration(dev)

# ---------------------------------------------------------------- nombres
static func letrero(b: String) -> String:
	return LETRAS[estilo].get(b, b)

static func nombre(b: String) -> String:
	if estilo == "ps" and PALABRAS.has(b):
		return PALABRAS[b]
	return CRUZ[b] if CRUZ.has(b) and not LETRAS[estilo].has(b) else letrero(b)

## Aceptar y volver: en los de Nintendo van al revés que en los demás.
static func acepta() -> String:
	return "B" if estilo == "nintendo" else "A"

static func vuelve() -> String:
	return "A" if estilo == "nintendo" else "B"

static func hay() -> bool:
	return activo or not Input.get_connected_joypads().is_empty()

static func estilo_de(n: String) -> String:
	n = n.to_lower()
	for q in [["ps", ["ps3", "ps4", "ps5", "playstation", "dualshock", "dualsense", "sony", "wireless controller"]], ["nintendo", ["nintendo", "switch", "joy-con", "joycon"]]]:
		if q[1].any(func(x): return n.contains(x)) and not n.contains("xbox"):
			return q[0]
	return "xbox"

## Vibra el mando que se está usando, o el celular. Los números van de 0 a 1.
static func vibra(flojo: float, fuerte: float, seg: float) -> void:
	if not Ajustes.v.vibrar:
		return
	if activo:
		Input.start_joy_vibration(dev, clampf(flojo, 0.0, 1.0), clampf(fuerte, 0.0, 1.0), seg)
	elif OS.has_feature("mobile"):
		Input.vibrate_handheld(int(clampf(seg * 320.0, 14.0, 220.0)), clampf(maxf(flojo * 0.6, fuerte), 0.08, 1.0))

# ---------------------------------------------------------------- qué se está usando
func _conexion(d: int, si: bool) -> void:
	if si:
		aviso("Mando conectado", Input.get_joy_name(d))
	elif activo and d == dev:
		_deja()
		aviso("Se desconectó el mando", "Sigue con el teclado y el ratón" if not main.touch_on else "Sigue tocando la pantalla")
		if main.jugando():
			main.hud.toggle_pause()

func _usa(d: int) -> void:
	if d != dev:
		dev = d
		estilo = estilo_de(Input.get_joy_name(d))
		if activo:
			_cambia()
	if not activo:
		activo = true
		flechas = false
		if main.touch != null:
			main.touch.release_all()
		_cambia()

func _deja() -> void:
	if activo:
		activo = false
		_suelta()
		if Input.mouse_mode == Input.MOUSE_MODE_HIDDEN:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_cambia()

## Se cambió de control, o con qué se hace algo: lo que dibuja teclas y botones se vuelve a armar.
func refresca() -> void:
	_cambia()

func _cambia() -> void:
	pista_de = "-"
	get_tree().call_group("teclas", "cambia")
	for b in get_tree().get_nodes_in_group("con_tecla"):        # botones que dicen su tecla: "Cerrar (E)"
		b.text = b.get_meta("sin" if activo else "con")
	main.hud.cambia_control()

func _suelta() -> void:
	gatillo = {"LT": false, "RT": false}
	manten.clear()
	corre = false
	andaba = false
	main.player.palanca = Vector2.ZERO
	main.player.palanca_corre = false
	main.player.guard(false)

func _input(ev: InputEvent) -> void:
	if Ajustes.tecla(ev):
		get_viewport().set_input_as_handled()
	elif escucha.is_valid() and (ev is InputEventKey or ev is InputEventMouseButton):
		get_viewport().set_input_as_handled()
		if Controles.baja(ev):
			escucha.call(Controles.codigo(ev))
	elif ev is InputEventJoypadButton:
		get_viewport().set_input_as_handled()
		if BOTON.has(ev.button_index):
			_usa(ev.device)
			if ev.pressed:
				_baja(BOTON[ev.button_index])
			else:
				_sube(BOTON[ev.button_index])
	elif ev is InputEventJoypadMotion:
		get_viewport().set_input_as_handled()
		if absf(ev.axis_value) > 0.5:
			_usa(ev.device)
		if activo and ev.device == dev and ev.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]:
			var g: String = "LT" if ev.axis == JOY_AXIS_TRIGGER_LEFT else "RT"
			var si: bool = ev.axis_value > (0.25 if gatillo[g] else 0.45)
			if si != gatillo[g]:
				gatillo[g] = si
				if si:
					_baja(g)
				else:
					_sube(g)
	elif ev is InputEventMouseMotion:
		if ev.relative.length() > 2.5:
			flechas = false
			_deja()
	elif ev is InputEventScreenTouch or ev is InputEventMouseButton:
		flechas = false
		_deja()
	elif ev is InputEventKey and ev.pressed:
		_deja()
		_tecla(ev)

# flechas y Enter en los menús
func _tecla(ev: InputEventKey) -> void:
	if menu == "" or _texto(get_viewport().gui_get_focus_owner()):
		return
	if FLECHAS.has(ev.physical_keycode):
		flechas = true
		mueve(FLECHAS[ev.physical_keycode])
	elif flechas and ev.physical_keycode in [KEY_ENTER, KEY_KP_ENTER] and not ev.echo and not ev.alt_pressed:
		elige()
	else:
		return
	get_viewport().set_input_as_handled()

# ---------------------------------------------------------------- botones
func _baja(b: String) -> void:
	if escucha.is_valid():
		escucha.call(b)
		return
	if main.gallery.scare.active:
		return
	if main.cine.active:
		if b in ["A", "START"] or b == acepta():
			main.cine.skip()
	elif main.minigame.active:
		if b in ["A", "X", "RT"]:
			main.minigame.press()
		elif b == "B":
			main.minigame.close(false)
	elif main.hud.note_open and not main.menus.is_open():
		if b in ["A", "B", "X"]:
			main.hud.close_note()
	elif _cual_menu() != "":
		_en_menu(b)
	elif main.jugando():
		_juega(b)

func _sube(b: String) -> void:
	manten.erase(b)
	if Controles.de_boton(b) == "bloquear" and not manten.values().has("bloquear"):
		main.player.guard(false)
	if b in ["A", "X", "RT"] and main.minigame.active:
		main.minigame.release()

func _juega(b: String) -> void:
	if b == "START":                        # la pausa es siempre este botón
		main.hud.toggle_pause()
		return
	var p = main.player
	var a: String = Controles.de_boton(b)
	manten[b] = a
	match a:
		"atacar":
			p.attack()
		"bloquear":
			p.guard(true)
		"saltar":
			if p.agacha:
				p.agacha = false
			else:
				p.salta()
		"agachar":
			p.agacha = not p.agacha
			corre = false
		"usar":
			if main.endless.on:
				main.endless.open_shop()
			else:
				main._interact()
		"comer":
			if main.cur_food != null and not main.endless.on:
				main._eat()
			else:
				p.cycle_weapon(1)
		"arma_ant":
			p.cycle_weapon(-1)
		"arma_sig":
			p.cycle_weapon(1)
		"linterna":
			p.linterna()
		"soltar":
			if not main.endless.on:
				main.story.drop()
		"correr":
			corre = not corre
			if corre:
				p.agacha = false
		"misiones":
			main.hud.mis_folded = not main.hud.mis_folded

## ¿Se sigue apretando lo que hace esto? Si la ventana perdió el foco no llega el aviso de que se soltó: se mira el botón.
func _sigue(accion: String) -> bool:
	for b in manten.keys():
		var si: bool = gatillo.get(b, false)
		if not gatillo.has(b):
			for j in BOTON:
				si = si or (BOTON[j] == b and Input.is_joy_button_pressed(dev, j))
		if not si:
			manten.erase(b)
		elif manten[b] == accion:
			return true
	return false

# ---------------------------------------------------------------- por cuadro
func _palanca(x: int, y: int) -> Vector2:
	return Vector2(Input.get_joy_axis(dev, x), Input.get_joy_axis(dev, y)) if dev >= 0 else Vector2.ZERO

func _process(delta: float) -> void:
	var jug: bool = main.jugando()
	if not main.touch_on:
		if activo and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	if activo and jug:
		andaba = true
		_camina()
		_mira(delta)
		if _sigue("atacar"):
			main.player.attack()
		if not main.player.guard_held and _sigue("bloquear"):      # se siguió apretando al cerrar un menú
			main.player.guard(true)
	elif andaba:
		andaba = false
		main.player.palanca = Vector2.ZERO
		main.player.palanca_corre = false
	_menus(delta)
	if cartel != null:
		cartel_t -= delta
		cartel.modulate.a = clampf(cartel_t / 0.4, 0.0, 1.0)
		if cartel_t <= 0.0:
			cartel.queue_free()
			cartel = null

## Una de las dos palancas: con la izquierda se camina y con la derecha se mira, o al revés (Ajustes).
func _lado(camina: bool) -> Vector2:
	return _palanca(JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y) if camina != (Ajustes.v.palancas == "zurdo") else _palanca(JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y)

func _camina() -> void:
	var p = main.player
	var v: Vector2 = _lado(true)
	var l: float = v.length()
	var k: float = clampf((l - QUIETA) / (0.88 - QUIETA), 0.0, 1.0)
	p.palanca = v / l * k if k > 0.0 else Vector2.ZERO
	if k < 0.35:
		corre = false
	p.palanca_corre = corre and not p.agacha

func _mira(delta: float) -> void:
	var p = main.player
	var v: Vector2 = _lado(false)
	var l: float = v.length()
	var k: float = clampf((l - QUIETA) / (0.94 - QUIETA), 0.0, 1.0)
	if k <= 0.0:
		a_fondo = 0.0
		return
	a_fondo = a_fondo + delta if absf(v.x) > 0.90 else 0.0
	var d: Vector2 = v / l * (k * k * 0.72 + k * 0.28)             # suave cerca del centro
	d.x *= 1.0 + 0.75 * clampf((a_fondo - 0.18) / 0.35, 0.0, 1.0)  # a fondo un rato, para darse vuelta
	var s: float = Ajustes.parte("mando") * delta * (0.55 if Ajustes.v.apuntar and _en_la_mira(p) else 1.0)
	p.yaw -= d.x * GIRO.x * s
	p.pitch = clampf(p.pitch - d.y * GIRO.y * s * Ajustes.arriba(), -1.45, 1.45)

# la palanca es menos precisa que un ratón: con un enemigo a la vista cerca del centro, la cámara gira más lento
func _en_la_mira(p: Node3D) -> bool:
	var f := Vector3(-sin(p.yaw), 0, -cos(p.yaw))
	for e in main.enemies:
		if e.dead or not e.visible:
			continue
		var d: Vector3 = e.global_position - p.global_position
		var al: float = d.x * f.x + d.z * f.z
		if al > 0.8 and al < 13.0 and absf(d.x * f.z - d.z * f.x) < 0.45 + al * 0.02:
			return main.has_los(p.global_position + Vector3(0, 1.4, 0), e.global_position + Vector3(0, 1.1, 0))
	return false

# ---------------------------------------------------------------- menús
func _cual_menu() -> String:
	if main.menus.is_open():
		return main.menus.kind
	if main.cine.active or main.gallery.scare.active or main.minigame.active or main.hud.note_open:
		return ""
	if main.hud.over.visible:
		return "final"
	return "pausa" if main.hud.paused_menu else ""

func _raices() -> Array:
	var t: Node = main.touch
	match menu:
		"": return []
		"final": return [main.hud.over]
		"pausa": return [main.hud.pause_panel] + ([t.b_pause] if t != null else [])
	return [main.menus.box] if main.menus.box != null else []

static func _texto(n) -> bool:
	return n is LineEdit or n is TextEdit

func _junta(n: Node, out: Array) -> void:
	if n.is_queued_for_deletion() or (n is CanvasItem and not n.visible):
		return
	if n is BaseButton or _texto(n) or n is Ui.Perilla:
		out.append(n)
		return
	for c in n.get_children():
		_junta(c, out)

func opciones() -> Array:
	var out: Array = []
	for r in _raices():
		_junta(r, out)
	return out

func _menus(delta: float) -> void:
	var m: String = _cual_menu()
	if m != menu:
		menu = m
		sel = null
		donde = Vector2.INF
		nuevo = 2
	var ver: bool = menu != "" and (activo or flechas)
	if ver:
		if not is_instance_valid(sel) or sel.is_queued_for_deletion() or not sel.is_visible_in_tree():
			if sel != null or nuevo <= 0:
				sel = null
				nuevo = maxi(nuevo, 1)
			nuevo -= 1                 # recién armado: todavía no tiene su tamaño
			if nuevo <= 0:
				_primero()
		_repite(delta)
		var v: float = _palanca(JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y).y if activo else 0.0
		var li: ScrollContainer = _lista()
		if li != null and absf(v) > 0.2:
			li.scroll_vertical += int(v * absf(v) * 1500.0 * delta)
	brillo += delta
	if ver and is_instance_valid(sel):
		var r: Rect2 = sel.get_global_rect().grow(5.0)
		caja = r if not marco.visible or caja.size == Vector2.ZERO else Rect2(caja.position.lerp(r.position, 1.0 - exp(-delta * 26.0)), caja.size.lerp(r.size, 1.0 - exp(-delta * 26.0)))
		marco.visible = true
		marco.queue_redraw()
	else:
		marco.visible = false
	_pistas()

func _lista() -> ScrollContainer:
	for r in _raices():
		var l: Array = r.find_children("*", "ScrollContainer", true, false).filter(func(c): return not c.is_queued_for_deletion() and c.is_visible_in_tree())
		if not l.is_empty():
			return l[0]
	return null

# al abrirse un menú: lo que tenga la marca "primero", o el primer botón que se pueda usar. Al rehacerse: lo que quedó en el mismo lugar.
func _primero() -> void:
	var l: Array = opciones()
	if l.is_empty():
		return
	var mejor: Control = null
	if donde != Vector2.INF:
		for c in l:
			if mejor == null or c.get_global_rect().get_center().distance_to(donde) < mejor.get_global_rect().get_center().distance_to(donde):
				mejor = c
	else:
		for c in l:
			if c.has_meta("primero"):
				mejor = c
				break
			if mejor == null and not (c is BaseButton and c.disabled) and not c.has_meta("pestana"):
				mejor = c
	_pon(mejor if mejor != null else l[0])

func _pon(c: Control) -> void:
	sel = c
	var p: Node = c.get_parent()
	while p != null and not (p is ScrollContainer):
		p = p.get_parent()
	if p != null:
		var sc := p as ScrollContainer
		sc.ensure_control_visible(c)
		var y: float = c.get_global_rect().position.y - sc.get_global_rect().position.y + sc.scroll_vertical
		if y < 90.0:                        # la primera fila: que se vea también el título de arriba
			sc.scroll_vertical = 0
	donde = c.get_global_rect().get_center()

func _repite(delta: float) -> void:
	if escucha.is_valid():                  # la cruceta que se está eligiendo no mueve el marco
		rep_d = Vector2.INF
		return
	var d := Vector2.ZERO
	if activo:
		for b in BOTON:
			if CRUCETA.has(BOTON[b]) and Input.is_joy_button_pressed(dev, b):
				d = CRUCETA[BOTON[b]]
		if d == Vector2.ZERO:
			var v: Vector2 = _palanca(JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y)
			if v.length() > (0.40 if rep_d != Vector2.ZERO else 0.58):
				d = Vector2(signf(v.x), 0) if absf(v.x) > absf(v.y) else Vector2(0, signf(v.y))
	if rep_d == Vector2.INF:                # recién elegida: hasta que la suelten
		if d == Vector2.ZERO:
			rep_d = d
	elif d != rep_d:
		rep_d = d
		rep_t = 0.36
		if d != Vector2.ZERO:
			mueve(d)
	elif d != Vector2.ZERO:
		rep_t -= minf(delta, 0.05)          # un tirón del equipo no cuenta como dejarla apretada
		if rep_t <= 0.0:
			rep_t = 0.09
			mueve(d)

## Lleva el marco a lo que esté en esa dirección.
func mueve(d: Vector2) -> void:
	if not is_instance_valid(sel):
		_primero()
		return
	if d.x != 0.0 and sel is Ui.Perilla:
		sel.mueve(int(d.x))
		return
	var l: Array = opciones()
	var li: ScrollContainer = _lista()
	if d.y != 0.0 and li != null and not l.any(func(c): return li.is_ancestor_of(c)):      # una lista para leer, sin nada que elegir
		var y0: int = li.scroll_vertical
		li.scroll_vertical += int(d.y * 90.0)
		if li.scroll_vertical != y0:
			return
	var r0: Rect2 = sel.get_global_rect()
	var mejor: Control = null
	var menos: float = INF
	for vuelta in [false, true]:            # si no hay nada más abajo, se vuelve a empezar por arriba
		for c in l:
			if c == sel:
				continue
			var r: Rect2 = c.get_global_rect()
			var v: Vector2 = r.get_center() - r0.get_center()
			var a: float = v.dot(d)
			var lado: float                 # cuánto se corre hacia un costado
			if d.x != 0.0:
				if minf(r.end.y, r0.end.y) - maxf(r.position.y, r0.position.y) < minf(r.size.y, r0.size.y) * 0.4:
					continue
				lado = absf(v.y)
			else:
				lado = maxf(0.0, maxf(r.position.x - r0.end.x, r0.position.x - r.end.x)) * 3.0 + absf(v.x) * 0.35
				if absf(v.y) < (r.size.y + r0.size.y) * 0.25:
					continue
			var cuesta: float = lado + (a if not vuelta else a * 3.0)
			if (a > 2.0) != vuelta and cuesta < menos:
				menos = cuesta
				mejor = c
		if mejor != null or d.x != 0.0:
			break
	if mejor != null:
		_pon(mejor)
		main.sfx_ui("mueve")

func elige() -> void:
	if not is_instance_valid(sel):
		_primero()
	elif _texto(sel):
		sel.grab_focus()
	elif sel is Ui.Perilla:
		if not sel.opciones.is_empty():
			sel.mueve(1)
	elif sel is BaseButton:
		if sel.disabled:
			main.sfx_ui("niega")
		else:
			sel.pressed.emit()

func _en_menu(b: String) -> void:
	var fo: Control = get_viewport().gui_get_focus_owner()
	if _texto(fo):                      # escribiendo: primero se sale del cuadro de texto
		if b in ["A", "B"]:
			fo.release_focus()
		return
	if CRUCETA.has(b):
		rep_d = CRUCETA[b]
		rep_t = 0.36
		mueve(rep_d)
	elif b == acepta():
		elige()
	elif b == vuelve() or (b == "START" and menu == "pausa"):
		if menu == "pausa":
			main.hud.toggle_pause()
		elif menu != "final":
			main.menus.atras()
	elif b == "LB" or b == "RB":
		main.menus.otra_pestana(-1 if b == "LB" else 1)

# ---------------------------------------------------------------- dibujo
func _pinta_marco() -> void:
	var a: float = 0.80 + 0.20 * sin(brillo * 5.0)
	marco.draw_rect(caja.grow(2.0), Color(0, 0, 0, 0.45), false, 6.0)
	marco.draw_rect(caja, Color(1.0, 0.80, 0.38, a), false, 3.0)
	var l: float = minf(16.0, minf(caja.size.x, caja.size.y) * 0.3)      # esquinas más gruesas
	for q in [[caja.position, 1, 1], [Vector2(caja.end.x, caja.position.y), -1, 1], [caja.end, -1, -1], [Vector2(caja.position.x, caja.end.y), 1, -1]]:
		marco.draw_line(q[0], q[0] + Vector2(l * q[1], 0), Color(1.0, 0.92, 0.66), 5.0)
		marco.draw_line(q[0], q[0] + Vector2(0, l * q[2]), Color(1.0, 0.92, 0.66), 5.0)

# abajo: qué hace cada botón ahora
func _pistas() -> void:
	var que: String = ""
	if activo:
		if menu != "":
			que = menu + str(main.menus.tabs.size())
		elif main.minigame.active:
			que = "mini"
	if que == pista_de:
		return
	pista_de = que
	for c in pista.get_children():
		pista.remove_child(c)
		c.queue_free()
	if que == "":
		return
	var l: Array = []
	if que == "mini":
		l = [["B", "Dejarlo"]]
	else:
		l = [[acepta(), "Elegir"]]
		if menu == "pausa":
			l.append([vuelve(), "Seguir jugando"])
		elif main.menus.con_atras():
			l.append([vuelve(), "Volver"])
		if main.menus.tabs.size() > 0 and main.menus.is_open():
			l.append(["LB", ""])
			l.append(["RB", "Otra pestaña"])
	for q in l:
		Ui.tecla(pista, "", 27.0, q[0])
		if q[1] != "":
			Ui.contorno(Ui.texto(pista, q[1] + "    ", 16, Ui.HUESO, "fuerte"), 5)

## Cartelito de arriba: mando conectado o desconectado.
func aviso(t: String, sub: String = "") -> void:
	if cartel != null:
		cartel.queue_free()
	cartel = Ui.panel(self, Ui.cinta(false, Vector2(70, 8)))
	var v: VBoxContainer = Ui.pila(cartel, -3)
	Ui.contorno(Ui.texto(v, t, 20, Ui.ORO, "titulo", HORIZONTAL_ALIGNMENT_CENTER), 4)
	if sub != "":
		Ui.texto(v, sub.left(46), 14, Ui.HUESO, "texto", HORIZONTAL_ALIGNMENT_CENTER)
	cartel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 12)
	cartel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	cartel_t = 3.6

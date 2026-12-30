extends CanvasLayer
## Menús que pausan el juego: portada, dificultad, ajustes, tienda, teclado de la caja fuerte, pared escrita, logros y cuenta.
## Las pantallas del Endless (endless_ui.gd) usan estas mismas piezas.

const SHOP_MUL := {"facil": 1.0, "normal": 1.2, "dificil": 1.45, "pesadilla": 1.75}
const SHOP_MAX := {"vida": 3, "fuerza": 3, "vel": 2}
const SHOP_ICO := {"am_p": "bala", "am_e": "municion", "vida": "corazon", "fuerza": "fuerza", "vel": "bota", "botiquin": "botiquin"}
# menús que se abren antes de empezar: atrás se ve el patio de la fábrica
const CON_VISTA := ["inicio", "dif", "logros", "cuenta", "ajustes", "teclas", "mandos", "acomoda", "e24_lobby", "e24_shop", "e24_board", "coop", "coop_cod", "coop_dir", "coop_va", "sala"]
const VISTA := {"pos": Vector3(15.7, 0.95, 34.3), "giro": 37.0, "sube": 7.0, "angulo": 62.0}

var main: Node
var kind: String = ""
var box: Control = null
var pad_value: String = ""
var pad_lbl: Label
var fields: Dictionary = {}     # cajas de texto de la pantalla de cuenta
var status_lbl: Label
var msg_lbl: Label
var from_pause: bool = false
var tabs: Array = []            # pestañas del menú abierto: [opciones, la puesta, función]
var cam: Camera3D
var cam_t: float = 0.0
var coop := CoopUi.new()        # pantallas del cooperativo
var buzon := Buzon.new(self)     # pantalla de sugerencias
var elige := ControlesUi.new()  # pantallas para cambiar las teclas y los botones del mando

func _ready() -> void:
	coop.setup(self)
	elige.setup(self)
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10

func is_open() -> bool:
	return kind != ""

# ---------------------------------------------------------------- patio de fondo
func en_vista() -> bool:
	return cam != null and cam.current

func _vista(ver: bool) -> void:
	if ver == en_vista():
		return
	if ver:
		if cam == null:
			cam = Camera3D.new()
			cam.fov = VISTA.angulo
			cam.far = 900.0
			main.add_child(cam)
		_mueve_vista(0.0)
		cam.current = true
		main.ver_patio()
	else:
		main.player.cam.current = true

func _mueve_vista(delta: float) -> void:
	cam_t += delta
	cam.position = VISTA.pos + Vector3(sin(cam_t * 0.17) * 0.35, sin(cam_t * 0.23) * 0.05, cos(cam_t * 0.13) * 0.22)
	cam.rotation = Vector3(deg_to_rad(VISTA.sube + sin(cam_t * 0.21) * 0.5), deg_to_rad(VISTA.giro + sin(cam_t * 0.15) * 1.6), 0)

func _process(delta: float) -> void:
	if en_vista():
		_mueve_vista(delta)
	if kind == "sala":
		coop.cada(delta)
	if box != null and main.touch_on:
		_sobre_teclado(DisplayServer.virtual_keyboard_get_height())

## En el celular, sube la ventana para que el teclado no tape lo que se está escribiendo.
func _sobre_teclado(alto: int) -> void:
	var c: Control = get_viewport().gui_get_focus_owner()
	var sube: float = 0.0
	if alto > 0 and c != null and box.is_ancestor_of(c):
		var pantalla: float = box.size.y
		var tapa: float = alto * pantalla / float(maxi(get_window().size.y, 1))
		sube = clampf(c.get_global_rect().end.y - box.position.y + 10.0 - (pantalla - tapa), 0.0, tapa)
	box.position.y = -sube

# ---------------------------------------------------------------- piezas
func _abre(k: String, dim: float) -> ColorRect:
	close(false)
	tabs = []
	kind = k
	main.pausa(true)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var vista: bool = CON_VISTA.has(k) and not main.player_started()
	_vista(vista)
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.01, 0.01, 0.5 if vista else dim)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	box = bg
	return bg

func _open(k: String, width: float, dim: float = 0.75) -> VBoxContainer:
	var bg: ColorRect = _abre(k, dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.add_child(center)
	var panel: PanelContainer = Ui.panel(center, Ui.placa())
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var vb: VBoxContainer = Ui.pila(panel, 8)
	vb.custom_minimum_size = Vector2(width, 0)
	return vb

func close(resume: bool = true) -> void:
	if kind in ["ajustes", "teclas", "mandos", "acomoda"]:
		Ajustes.guarda()
		elige.cierra()
	if box != null:
		box.queue_free()
		box = null
	kind = ""
	if resume:
		_vista(false)
		if main.hud.paused_menu:
			return
		main.pausa(false)
		if not main.selftest:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _label(vb: Node, t: String, size: int = 16, col: Color = Ui.HUESO) -> Label:
	var l: Label = Ui.texto(vb, t, size, col, "titulo" if size >= 20 else "texto", HORIZONTAL_ALIGNMENT_CENTER)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

## Botón de texto. Un emoji al principio se cambia por su ícono; "[E]" se quita en el celular.
func _button(parent: Node, t: String, f: Callable, disabled: bool = false) -> Button:
	var b := Button.new()
	Ui.rotula(b, t, main.touch_on)
	b.disabled = disabled
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 48 if main.touch_on else 42)
	b.pressed.connect(f)
	parent.add_child(b)
	return b

func _monedas(vb: Node, n: int) -> void:
	var f: HBoxContainer = Ui.fila(vb, 8, BoxContainer.ALIGNMENT_CENTER)
	Ui.ver_icono(f, "moneda", 32)
	Ui.contorno(Ui.texto(f, str(n), 26, Ui.ORO, "titulo"), 4)
	Ui.texto(f, "monedas", 16, Ui.APAGADO)

func _pestanas(vb: Node, opciones: Array, puesta: String, f: Callable) -> void:
	var r: HBoxContainer = Ui.fila(vb, 8, BoxContainer.ALIGNMENT_CENTER)
	tabs = [opciones, puesta, f]
	for q in opciones:
		var b: Button = _button(r, q[1], f.bind(q[0]))
		b.custom_minimum_size.x = 118.0
		b.set_meta("pestana", true)
		if q[0] == puesta:
			b.add_theme_stylebox_override("normal", Ui.caja("boton_hundido", Vector2(16, 14), Vector2(16, 6)))

var nota_calidad: Label             # el aviso debajo de la calidad gráfica

func otra_pestana(d: int) -> void:
	if not tabs.is_empty():
		var i: int = 0
		while tabs[0][i][0] != tabs[1]:
			i += 1
		(tabs[2] as Callable).call(tabs[0][posmod(i + d, tabs[0].size())][0])

# ---------------------------------------------------------------- portada
func _portada(k: String) -> VBoxContainer:
	var bg: ColorRect = _abre(k, 0.94)
	bg.color.a = 0.0 if en_vista() else 0.94
	var l: Label = Ui.contorno(Ui.texto(bg, "♪ «Balefire», de Scott Buckley (CC BY 4.0)\nVersión " + Parche.version(main.VERSION) + ("  ·  Hay un arreglo listo: cierra y abre el juego" if Parche.nuevo > 0 else ""), 14, Color(Ui.HUESO, 0.55), "texto", HORIZONTAL_ALIGNMENT_RIGHT), 3)
	l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 12)
	l.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	l.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var vb: VBoxContainer = Ui.portada(bg)
	bg.move_child(l, -1)
	if Parche.nuevo == 0:
		var p := Parche.new()
		p.listo.connect(func(_n):
			if is_instance_valid(l):
				l.text += "  ·  Hay un arreglo listo: cierra y abre el juego")
		main.add_child(p)
	return vb

func _par(vb: Node, botones: Array) -> void:
	var row: HBoxContainer = Ui.fila(vb, 8)
	for q in botones:
		_button(row, q[0], q[1]).custom_minimum_size.x = 236.0

func inicio() -> void:
	var vb: VBoxContainer = _portada("inicio")
	var sigue: String = main.guardado.resumen()
	var lado := Vector2(480, 64 if sigue == "" else 58)
	if sigue != "":
		vb.add_theme_constant_override("separation", 5)
		Ui.carta(vb, "jugar", "Continuar", sigue, lado, continuar, false, true)
	Ui.carta(vb, "c_cerdo", "Historia" if sigue == "" else "Historia nueva", "Eres el operario 47. Escapa de la fábrica", lado, difficulty, false, sigue == "")
	Ui.carta(vb, "infinito", "Modo Endless", "Oleadas sin fin, armería, jefe y tabla de puntajes", lado, main.endless.ui.lobby)
	Ui.carta(vb, "personas", "Cooperativo", "De 2 a 6 jugadores, en línea o en la misma Wi-Fi", lado, coop.inicio)
	_par(vb, [["🏆 Logros", achievements], ["👤 Cuenta", open_account]])
	_par(vb, [["⚙ Ajustes", ajustes], ["🚪 Salir", main.salir]])
	main.progress.greet()

## Sigue la partida guardada.
func continuar() -> void:
	close()
	main.guardado.carga()

## Hay una sola partida guardada: empezar otra la reemplaza.
func _empieza(k: String) -> void:
	var otra := func():
		close()
		main.guardado.borra()
		main.empieza_historia(k)
	if main.guardado.hay():
		pregunta("¿EMPEZAR DE NUEVO?", "Se pierde la partida guardada: %s." % main.guardado.resumen(), "Empezar", otra, difficulty)
	else:
		otra.call()

func difficulty() -> void:
	Inicio.adelanta()
	var vb: VBoxContainer = _portada("dif")
	var desc := {"facil": "150 de vida · enemigos flojos", "normal": "100 de vida", "dificil": "Enemigos más fuertes y rápidos", "pesadilla": "80 de vida · si caes, empiezas de cero"}
	var ico := {"facil": "corazon", "normal": "c_cerdo", "dificil": "craneo", "pesadilla": "llama"}
	for k in ["facil", "normal", "dificil", "pesadilla"]:
		var b: Button = Ui.carta(vb, ico[k], main.W.dif[k].n, desc[k], Vector2(480, 60), _empieza.bind(k))
		if k == "normal":
			b.set_meta("primero", true)
	_button(vb, "⬅ Volver", inicio)

# ---------------------------------------------------------------- ajustes
func ajustes(tab: String = "sonido") -> void:
	if kind != "ajustes":
		from_pause = main.hud.paused_menu
	var vb := _open("ajustes", 780, 0.94)
	Ui.cabeza(vb, "AJUSTES", "engrane")
	_pestanas(vb, Ajustes.PESTANAS, tab, ajustes)
	var list: VBoxContainer = _lista(vb, 376.0)
	for q in Ajustes.lista(tab, main.touch_on, Mando.hay()):
		var f: HBoxContainer = Ui.fila(Ui.panel(list, Ui.lisa(Color(0.04, 0.03, 0.028, 0.55), Color(0.30, 0.25, 0.22, 0.45), 1, Vector2(16, 4), 5)), 16)
		var l: Label = Ui.texto(f, q[1], 18, Ui.HUESO, "fuerte")
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if q[2] == "b":
			_button(f, q[3], {"teclas": elige.abre.bind(false), "mandos": elige.abre.bind(true), "acomoda": acomoda_botones}[q[0]]).custom_minimum_size.x = 330.0
			continue
		var p := Ui.Perilla.new(q, Ajustes.v[q[0]])
		p.cambio.connect(_ajusta.bind(q[0]))
		f.add_child(p)
		if q[0] == "calidad":
			nota_calidad = _label(list, "", 14, Ui.ORO)
			_avisa_calidad()
	if tab == "controles" and main.touch_on and not Mando.hay():
		_label(list, "También puedes conectar un mando por Bluetooth o por cable: el juego lo reconoce solo.", 14, Ui.APAGADO)
	var pie: HBoxContainer = Ui.fila(vb, 10, BoxContainer.ALIGNMENT_CENTER)
	_button(pie, "Valores de fábrica", func():
		Ajustes.de_fabrica(tab, main.touch_on, Mando.hay())
		for q in Ajustes.lista(tab, main.touch_on, Mando.hay()):
			main.ajuste_cambio(q[0])
		ajustes(tab)).custom_minimum_size.x = 220.0
	_button(pie, "Sugerencias", buzon.abre).custom_minimum_size.x = 220.0
	_button(pie, "Listo", back).custom_minimum_size.x = 220.0

func _avisa_calidad() -> void:
	nota_calidad.text = Patata.aviso()
	nota_calidad.visible = nota_calidad.text != ""

func _ajusta(valor: Variant, k: String) -> void:
	Ajustes.pon(k, valor)
	main.ajuste_cambio(k)
	if k == "calidad":
		_avisa_calidad()
	if k != "musica" and k != "voces":
		main.sfx_ui("tecla")
	if k == "vibrar" and valor:
		Mando.vibra(0.6, 0.6, 0.25)

## En el celular: mover y agrandar los botones de la pantalla.
func acomoda_botones(diseno: String = "") -> void:
	if diseno != "":
		Ajustes.pon("diseno", diseno)
		main.ajuste_cambio("diseno")
	var bg: ColorRect = _abre("acomoda", 0.86)
	bg.color.a = 0.80
	var a := Acomoda.new()
	bg.add_child(a)
	a.setup(main)

## De la pausa al menú de inicio.
func al_menu() -> void:
	if main.coop != null:
		pregunta("¿SALIR DE LA PARTIDA?", "Eres el anfitrión: se termina para todos." if main.coop.host else "Los demás siguen jugando. Puedes volver a entrar con el mismo código.", "Salir", main.al_menu, close)
		return
	var t: String = "Lo que llevas de esta partida se pierde."
	if not main.endless.on:
		if main.guardado.guarda():
			t = "Tu partida queda guardada: la sigues desde Continuar."
		elif main.guardado.hecha >= 0:
			t = "Estás en peligro y ahora no se puede guardar. Seguirás desde lo último guardado, %s." % main.guardado.hace()
	pregunta("¿VOLVER AL MENÚ?", t, "Volver al menú", main.al_menu, close)

## Pregunta antes de algo que no tiene vuelta. `no` = a dónde se vuelve.
func pregunta(titulo: String, t: String, boton: String, si: Callable, no: Callable) -> void:
	var vb := _open("pregunta", 560, 0.80)
	Ui.cabeza(vb, titulo, "duda", 28, Ui.HUESO)
	_label(vb, t, 18)
	var pie: HBoxContainer = Ui.fila(vb, 12, BoxContainer.ALIGNMENT_CENTER)
	_button(pie, boton, si).custom_minimum_size.x = 230.0
	var b: Button = _button(pie, "Cancelar", no)
	b.custom_minimum_size.x = 230.0
	b.set_meta("primero", true)
	vuelve_a = no

var vuelve_a: Callable

# ---------------------------------------------------------------- tienda
func price(item: Dictionary) -> int:
	return maxi(5, int(round(float(item.p) * SHOP_MUL[main.dif] / 5.0)) * 5)

func shop() -> void:
	var vb := _open("shop", 880)
	var p = main.player
	Ui.cabeza(vb, "TIENDA", "carrito")
	_monedas(vb, p.coins)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 7)
	vb.add_child(grid)
	for it in main.W.shopi:
		var k: String = it.k
		var own: bool = main.W.pw.has(k) and p.owned.has(k)
		var full: bool = SHOP_MAX.has(k) and p.ups[k] >= SHOP_MAX[k]
		var cost: int = price(it)
		var det: String = String(it.d).replace(" (tecla 6)", "")
		if main.W.pw.has(k):
			det += " · bloquea %d %%" % int(round(p.block_of(k) * 100.0))
		var b: Button = Ui.carta(grid, SHOP_ICO.get(k, k), it.n, det, Vector2(435, 62), buy.bind(it), own or full or p.coins < cost)
		if SHOP_MAX.has(k):                       # cuántas veces va comprado
			var f: HBoxContainer = Ui.fila(b.get_meta("fila"), 4, BoxContainer.ALIGNMENT_CENTER)
			for i in range(SHOP_MAX[k]):
				var c := ColorRect.new()
				c.custom_minimum_size = Vector2(9, 16)
				c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				c.color = Ui.ORO if i < p.ups[k] else Color(0, 0, 0, 0.55)
				c.mouse_filter = Control.MOUSE_FILTER_IGNORE
				f.add_child(c)
		if own:
			Ui.sello(b, "Ya la tienes")
		elif full:
			Ui.sello(b, "Al máximo")
		else:
			Ui.precio(b, cost, p.coins >= cost)
	var pie: HBoxContainer = Ui.fila(vb, 10, BoxContainer.ALIGNMENT_CENTER)
	if main.endless.on and main.endless.armory_open():
		_button(pie, "🛡 Volver a la armería", main.endless.ui.armory)
	_button(pie, "Cerrar [E]", close).custom_minimum_size.x = 220.0

func buy(it: Dictionary) -> void:
	var p = main.player
	var k: String = it.k
	var cost: int = price(it)
	if p.coins < cost or (main.W.pw.has(k) and p.owned.has(k)) or (SHOP_MAX.has(k) and p.ups[k] >= SHOP_MAX[k]):
		return
	main.paga(cost, _comprado.bind(it))

func _comprado(it: Dictionary) -> void:
	main.guardado.pronto()
	var p = main.player
	var k: String = it.k
	main.sfx_ui("compra")
	if main.W.pw.has(k):
		p.owned[k] = true
		main.progress.add_weapon(k)
		if k == "pistola":
			p.ammo.pistola += 12
		if k == "escopeta":
			p.ammo.escopeta += 6
		p.set_weapon(k)
	elif k == "am_p":
		p.ammo.pistola += 12
	elif k == "am_e":
		p.ammo.escopeta += 6
	elif k == "vida":
		p.ups.vida += 1
		p.mhp += 25.0
		p.hp += 25.0
	elif k == "fuerza":
		p.ups.fuerza += 1
		p.str_mul = 1.0 + 0.15 * p.ups.fuerza
	elif k == "vel":
		p.ups.vel += 1
		p.speed_mul = minf(1.21, p.speed_mul * 1.1)
	elif k == "botiquin":
		p.heal(50.0)
	if kind == "shop":
		shop()

# ---------------------------------------------------------------- caja fuerte
func keypad() -> void:
	pad_value = ""
	var vb := _open("keypad", 300)
	Ui.cabeza(vb, "CAJA FUERTE", "candado", 26, Ui.HUESO)
	var vidrio: PanelContainer = Ui.panel(vb, Ui.lisa(Color(0.02, 0.055, 0.03), Color(0.30, 0.27, 0.24), 3, Vector2(10, 4), 4))
	pad_lbl = Ui.texto(vidrio, "····", 54, Color(0.45, 1.0, 0.45), "maquina", HORIZONTAL_ALIGNMENT_CENTER)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	vb.add_child(grid)
	for k in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "C", "0", "OK"]:
		var b := _button(grid, k, pad_key.bind(k))
		b.custom_minimum_size = Vector2(95, 58)
		b.add_theme_font_override("font", Ui.letra("titulo"))
		b.add_theme_font_size_override("font_size", 26)
		if k == "OK":
			b.add_theme_stylebox_override("normal", Ui.caja("boton_hundido", Vector2(16, 14), Vector2(16, 6)))
	_button(vb, "Cerrar", close)

func pad_key(k: String) -> void:
	if k == "C":
		pad_value = ""
	elif k == "OK":
		_pad_try()
		return
	elif pad_value.length() < 4:
		pad_value += k
		main.sfx_ui("tecla")
	pad_lbl.add_theme_color_override("font_color", Color(0.45, 1.0, 0.45))
	pad_lbl.text = pad_value + "····".substr(pad_value.length())
	if pad_value.length() == 4:
		_pad_try()

func _pad_try() -> void:
	if main.story.safe_try(pad_value):
		close()
	else:
		pad_value = ""
		pad_lbl.text = "····"
		pad_lbl.add_theme_color_override("font_color", Color(1.0, 0.35, 0.3))

# ---------------------------------------------------------------- pared
func wall(code: String) -> void:
	var vb := _open("wall", 620)
	Ui.cabeza(vb, "ESCRITO EN LA PARED", "c_escritor", 26, Ui.HUESO)
	for q in [["\"Soy Kimey. Soy Kimey. Soy Kimey. Lo repito para no olvidarlo, como dicen que pasa con el agua.\n\nDesde la rejilla vi al gerente abrir su caja de hierro. Movía los labios mientras giraba la perilla:", 21, Ui.HUESO], [code, 78, Ui.ROJO],
			["Ahí guardó la llave roja. Yo me quedé con la dorada. Está en mi baúl y no se la voy a dar a nadie.\"", 21, Ui.HUESO]]:
		var l: Label = _label(vb, q[0], q[1], q[2])
		l.add_theme_font_override("font", Ui.letra("mano"))
	_button(vb, "Cerrar [E]", close)

# volver desde logros, cuenta o ajustes: al menú de inicio o a la pausa
func back() -> void:
	if from_pause:
		close()
	else:
		inicio()

## Un paso atrás: Esc, el botón de volver del mando y el del teléfono.
func atras() -> void:
	match kind:
		"inicio", "e24_over", "coop_fin": pass
		"coop": coop.volver()
		"coop_cod", "coop_dir": coop.inicio()
		"coop_va": coop.cancela()
		"sala": coop.sale()
		"dif": inicio()
		"logros", "cuenta", "ajustes": back()
		"teclas", "mandos", "acomoda": ajustes("controles")
		"buzon": ajustes()
		"pregunta": vuelve_a.call()
		"e24_lobby": main.endless.ui.menu()
		"e24_shop": main.endless.ui.lobby()
		"e24_board": main.endless.ui._back_from_board()
		_: close()

func con_atras() -> bool:
	return is_open() and not kind in ["inicio", "e24_over", "coop_fin"]

# ---------------------------------------------------------------- logros
func achievements() -> void:
	from_pause = main.hud.paused_menu
	var pr = main.progress
	var L: Array = pr.list()
	var got: int = L.filter(func(a): return pr.has(a.id)).size()
	var vb := _open("logros", 900, 0.94)
	Ui.cabeza(vb, "LOGROS", "trofeo")
	var av: HBoxContainer = Ui.fila(vb, 12, BoxContainer.ALIGNMENT_CENTER)
	Ui.barra(av, float(got) / L.size(), 420.0, 14.0)
	Ui.texto(av, "%d de %d" % [got, L.size()], 18, Ui.ORO, "fuerte")
	if pr.d.logros.pj:
		_label(vb, "MODO PAJERO ACTIVO: más dificultad en todos los modos. Para quitártelo, termina el juego en Pesadilla.", 14, Color(1.0, 0.62, 0.80))
	elif pr.d.logros.tg:
		_button(vb, "🫣 Modo pajero (etiqueta y dificultad extra): %s" % ("ACTIVADO" if pr.d.logros.pjOn else "DESACTIVADO"), func():
			pr.toggle_pj()
			achievements())
	var list: VBoxContainer = _lista(vb, 430.0)
	var group: String = ""
	var grid: GridContainer = null
	for a in L:
		if a.g != group:
			group = a.g
			var t: Label = Ui.texto(list, group.to_upper(), 17, Color(0.90, 0.58, 0.36), "titulo")
			t.custom_minimum_size = Vector2(0, 30)
			grid = GridContainer.new()
			grid.columns = 2
			grid.add_theme_constant_override("h_separation", 8)
			grid.add_theme_constant_override("v_separation", 8)
			list.add_child(grid)
		var u: bool = pr.has(a.id)
		var hidden: bool = a.get("sec", false) and not u
		var velado: bool = a.has("pista") and not u          # cuenta algo de la historia: hasta ganarlo solo se ve la pista
		var c: PanelContainer = Ui.panel(grid, Ui.lisa(Color(0.24, 0.11, 0.075, 0.85) if u else Color(0.04, 0.03, 0.028, 0.55), Color(0.72, 0.43, 0.20, 0.8) if u else Color(0.30, 0.25, 0.22, 0.6), 1, Vector2(10, 7), 5))
		c.custom_minimum_size = Vector2(432, 78)
		var h: HBoxContainer = Ui.fila(c, 12)
		var ic: TextureRect = Ui.ver_icono(h, "duda" if hidden or velado else pr.icon_of(a), 54, Color.WHITE if u else Color(0.36, 0.33, 0.31))
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var v: VBoxContainer = Ui.pila(h, 0)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		Ui.texto(v, "???" if hidden else (a.get("tapado", "???") if velado else a.n), 17, Ui.HUESO if u else Color(0.72, 0.66, 0.59), "fuerte")
		var det: String = "Logro secreto." if hidden else String(a.pista if velado else a.d)
		if a.get("later", false) and not hidden and not u:
			det += " (Más adelante en esta versión)"
		var l: Label = Ui.texto(v, det, 13, Ui.APAGADO if u else Color(0.55, 0.49, 0.44))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if a.has("pr") and not u:
			var f: HBoxContainer = Ui.fila(v, 8)
			Ui.barra(f, float(a.pr[0]) / maxf(1.0, a.pr[1]), 180.0)
			Ui.texto(f, "%d / %d" % [a.pr[0], a.pr[1]], 13, Ui.ORO, "fuerte")
		if u:
			Ui.ver_icono(h, "hecho", 26).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_button(vb, "Cerrar", back)

func _lista(vb: Node, alto: float) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, alto)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)
	var list: VBoxContainer = Ui.pila(sc, 7)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return list

# ---------------------------------------------------------------- cuenta
func open_account() -> void:
	from_pause = main.hud.paused_menu
	var ac = main.account
	ac.form = 0
	ac.forgot_step = 0
	ac.msg = ""
	fields = {}
	account()
	ac.load_info()

func _field(vb: Node, key: String, title: String, value: String = "", secret: bool = false) -> void:
	var row: HBoxContainer = Ui.fila(vb, 12)
	var l: Label = Ui.texto(row, title, 16, Ui.HUESO, "fuerte", HORIZONTAL_ALIGNMENT_RIGHT)
	l.custom_minimum_size = Vector2(170, 0)
	var e := LineEdit.new()
	e.secret = secret
	e.max_length = 120
	e.text = fields[key].text if fields.has(key) and is_instance_valid(fields[key]) and not secret else value
	e.custom_minimum_size = Vector2(0, 38)
	e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(e)
	fields[key] = e

func _val(key: String) -> String:
	return fields[key].text if fields.has(key) and is_instance_valid(fields[key]) else ""

func _row(vb: Node, buttons: Array) -> void:
	var row: HBoxContainer = Ui.fila(vb, 10, BoxContainer.ALIGNMENT_CENTER)
	for b in buttons:
		_button(row, b[0], b[1])

func _form(n: int) -> void:
	main.account.form = n
	main.account.forgot_step = 0
	main.account.msg = ""
	account()

func account() -> void:
	var ac = main.account
	var pr = main.progress
	var s: Dictionary = ac.s
	var vb := _open("cuenta", 660, 0.94)
	var has_mail: bool = ac.info.get("mail", false)
	Ui.cabeza(vb, String(s.u).to_upper() if ac.logged() else "CUENTA", "persona")
	if ac.logged():
		status_lbl = _label(vb, ac.status(), 14)
		if has_mail or s.get("mail", "") != "" or s.get("pend", false):
			_label(vb, "Correo: " + (s.mail + " (confirmado)" if s.get("mail", "") != "" else ("sin confirmar" if s.get("pend", false) else "ninguno")), 14)
		_label(vb, "Se guardan tus logros (%d) y tus notas leídas (%d de %d)." % [pr.d.logros.u.size(), pr.d.notas.size(), main.W.notes.size()], 14)
		match ac.form:
			1:
				_field(vb, "p0", "Contraseña actual", "", true)
				_field(vb, "p1", "Contraseña nueva", "", true)
				_row(vb, [["Cambiar contraseña", func(): ac.change_password(_val("p0"), _val("p1"))], ["Cancelar", _form.bind(0)]])
			2:
				_label(vb, "Esto borra tu cuenta del servidor. Tu progreso en este aparato se queda. Escribe tu contraseña para confirmar.", 14, Color(1.0, 0.6, 0.55))
				_field(vb, "p0", "Contraseña", "", true)
				_row(vb, [["Borrar cuenta", func(): ac.delete_account(_val("p0"))], ["Cancelar", _form.bind(0)]])
			3:
				_field(vb, "e", "Correo", str(s.get("mail", "")))
				_field(vb, "p0", "Contraseña", "", true)
				_row(vb, [["Enviar código", func(): ac.send_mail(_val("e"), _val("p0"))], ["Cancelar", _form.bind(0)]])
			4:
				_label(vb, "Escribe el código de 6 números que llegó a %s (revisa también spam). Vale 15 minutos." % s.get("pm", "tu correo"), 14)
				_field(vb, "co", "Código")
				_row(vb, [["Confirmar correo", func(): ac.confirm_mail(_val("co"))], ["Pedir otro código", _form.bind(3)], ["Cancelar", _form.bind(0)]])
			_:
				_row(vb, [["Guardar ahora", func():
					if await ac.sync():
						ac.message("Listo: tu progreso está al día.", 1)], ["Cerrar sesión", ac.logout]])
				var more: Array = [["Cambiar contraseña", _form.bind(1)], ["Borrar cuenta", _form.bind(2)]]
				if has_mail:
					more.append(["Cambiar correo" if s.get("mail", "") != "" else "Agregar correo", _form.bind(3)])
				_row(vb, more)
	else:
		status_lbl = null
		if s.get("venc", false):
			_label(vb, "Tu sesión venció. Inicia sesión otra vez.", 14, Color(1.0, 0.6, 0.55))
		_label(vb, "Con una cuenta tus logros y notas se guardan en el servidor. Es la misma cuenta que en el juego del navegador.", 14)
		if ac.form == 5:
			_field(vb, "e", "Correo", ac.forgot_mail)
			if ac.forgot_step == 1:
				_field(vb, "co", "Código")
				_field(vb, "p1", "Contraseña nueva", "", true)
				_row(vb, [["Cambiar contraseña", func(): ac.reset_password(_val("e"), _val("co"), _val("p1"))], ["Cancelar", _form.bind(0)]])
			else:
				_row(vb, [["Enviar código", func(): ac.forgot(_val("e"))], ["Cancelar", _form.bind(0)]])
		else:
			if ac.info.get("ok", false) and not has_mail:
				_label(vb, "El correo es opcional y este servidor todavía no lo tiene activado.", 13, Ui.APAGADO)
			_field(vb, "u", "Usuario o correo" if has_mail else "Usuario", str(s.get("u", "")))
			_field(vb, "p", "Contraseña", "", true)
			if has_mail:
				_field(vb, "e", "Correo (opcional)")
				_label(vb, "Pon tu correo solo al crear la cuenta. Sirve para entrar y para recuperar la contraseña.", 13, Ui.APAGADO)
			_field(vb, "srv", "Servidor", ac.server)
			var row: Array = [["Iniciar sesión", _auth.bind(false)], ["Crear cuenta", _auth.bind(true)]]
			if has_mail:
				row.append(["Olvidé mi contraseña", _form.bind(5)])
			_row(vb, row)
	msg_lbl = _label(vb, "", 14)
	var warn: String = ""
	if ac.info.has("ok"):
		if not ac.info.ok:
			warn = "No se pudo hablar con el servidor (%s)" % ac.info.err
		elif not ac.info.dur:
			warn = "Aviso: este servidor guarda las cuentas en un disco temporal y pueden borrarse. Guarda también un código de respaldo."
	if warn != "":
		_label(vb, warn, 13, Color(1.0, 0.7, 0.4))
	Ui.alambre(vb)
	_label(vb, "Código de respaldo: un texto con tu progreso, sin internet", 15, Ui.ORO)
	_field(vb, "cod", "Código")
	fields.cod.max_length = 0
	_row(vb, [["Copiar mi código", func():
		var t: String = pr.code()
		fields.cod.text = t
		DisplayServer.clipboard_set(t)
		ac.message("Código copiado. Pégalo donde lo necesites.", 1)], ["Usar código", func(): ac.use_code(_val("cod"))]])
	_button(vb, "Cerrar", back)
	account_status()

func _auth(register: bool) -> void:
	main.account.set_server(_val("srv"))
	main.account.auth(register, _val("u"), _val("p"), _val("e"))

# refresca los textos sin reconstruir (no borra lo que se está escribiendo)
func account_status() -> void:
	if kind != "cuenta":
		return
	var ac = main.account
	if status_lbl != null and is_instance_valid(status_lbl):
		status_lbl.text = ac.status()
	msg_lbl.text = ac.msg
	msg_lbl.add_theme_color_override("font_color", [Color(1.0, 0.6, 0.55), Color(0.56, 0.83, 0.56), Ui.HUESO][ac.msg_kind])

func _unhandled_input(ev: InputEvent) -> void:
	if not is_open():
		return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var k: int = ev.physical_keycode
		if k == KEY_ESCAPE:
			atras()
		elif kind == "e24_over":
			if k == KEY_R:
				get_viewport().set_input_as_handled()    # antes de recargar: después ya no hay ventana
				if main.coop == null:
					main.endless.ui.again("endless")
				elif main.coop.host:
					Red.uno.empieza(Red.uno.modo)
				return
		elif kind in ["coop_cod", "coop_dir"]:
			coop.tecla(ev)
		elif kind in ["shop", "wall", "e24_arm"] and (Controles.cual(ev) == "usar" or (Controles.cual(ev) == "tienda" and main.endless.on)):
			close()
			main._e_down = true          # que la tecla todavía apretada no use lo que haya al lado
		elif kind == "keypad":
			var u: int = ev.unicode
			if u >= 48 and u <= 57:
				pad_key(String.chr(u))
			elif k == KEY_ENTER or k == KEY_KP_ENTER:
				pad_key("OK")
			elif k == KEY_BACKSPACE:
				pad_key("C")
		get_viewport().set_input_as_handled()

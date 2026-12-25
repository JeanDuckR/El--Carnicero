extends CanvasLayer
## HUD: vida, arma, monedas, brújula, plano, misiones, avisos, mensajes, notas, pausa y pantalla final.
## Las piezas (tubo de sangre, brújula, mira, placas) están en ui.gd; aquí se arma la pantalla y se ponen los datos.

const MapaScript = preload("res://scripts/minimap.gd")
# Lo que se lee en la pausa. Las teclas y los botones con @ son los que tenga puestos el jugador (controles.gd).
const TECLAS := [[["@adelante", "@izquierda", "@atras", "@derecha"], "Moverte"], [["@usar"], "Usar, leer y tomar"], [["@correr"], "Correr"], [["@comer"], "Comer"], [["@agachar"], "Agacharte"],
	[["@soltar"], "Soltar objeto"], [["@saltar"], "Saltar"], [["@linterna"], "Linterna"], [["@atacar"], "Atacar"], [["@misiones"], "Misiones"], [["@bloquear"], "Bloquear"],
	[["@arma1", "@arma6"], "Elegir arma"], [["L"], "Logros"]]
const TECLAS_ENDLESS := [[["@tienda"], "Tienda en el descanso"], [["@arma_sig"], "Otra arma"]]
const BOTONES := [[["@camina"], "Caminar"], [["@mira"], "Mirar"], [["@atacar"], "Atacar"], [["@bloquear"], "Bloquear. Justo a tiempo, parry"],
	[["@saltar"], "Saltar"], [["@agachar"], "Agacharte y levantarte"], [["@arma_ant", "@arma_sig"], "Cambiar de arma"], [["@linterna"], "Linterna"], [["START"], "Pausa"]]
const BOTONES_HISTORIA := [[["@usar"], "Usar, leer y tomar"], [["@comer"], "Comer, o la próxima arma"], [["@soltar"], "Soltar objeto"], [["@misiones"], "Misiones"]]
const BOTONES_ENDLESS := [[["@tienda"], "Tienda en el descanso"], [["@comer"], "Próxima arma"]]
const TOQUES := {
	"comodo": [["persona", "Joystick: moverte. A fondo, corres"], ["ojo", "Arrastra a la derecha para mirar"],
		["espada", "ATACAR: sin soltarlo también apuntas"], ["escudo", "BLOQUEAR: mantenlo. Justo en el golpe, parry"],
		["salto", "SALTAR: toca y saltas, mantén y te agachas"], ["cambiar", "ARMA: toca para otra, mantén para elegir"]],
	"clasico": [["persona", "Joystick: moverte. A fondo, corres"], ["ojo", "Arrastra a la derecha para mirar"],
		["espada", "ATACAR: sin soltarlo también apuntas"], ["escudo", "BLOQUEAR: mantenlo. Justo en el golpe, parry"],
		["agachar", "AGACHAR: te escondes, y otra vez te paras"], ["cambiar", "ARMA: toca para otra, mantén para elegir"],
		["bota", "CORRER: corres sin llevar el joystick a fondo"], ["linterna", "LUZ: prende y apaga la linterna"]]}
const TOQUES_HISTORIA := {
	"comodo": [["mano", "Sale junto a algo para leer, tomar o abrir"], ["comer", "Mantén ese mismo botón para comer"],
		["lista", "MISIONES: toca el título para verlas"], ["soltar", "Mantén el dibujo de una cosa para soltarla"]],
	"clasico": [["mano", "USAR: junto a algo, para leer, tomar o abrir"], ["comer", "COMER: junto a la comida"],
		["lista", "MISIONES: toca el título para verlas"], ["soltar", "SOLTAR: deja en el piso lo que llevas"]]}
const TOQUES_ENDLESS := {"comodo": [["carrito", "TIENDA: sale entre oleadas"]], "clasico": [["carrito", "TIENDA: se enciende entre oleadas"]]}
const MANUSCRITAS := ["Diario", "Rayado", "Cuaderno", "Post-it", "Nota", "mensaje", "Papel", "Plan", "Día", "hoja", "Cinta"]
const CON_SANGRE := ["última noche", "Nota quemada", "Último mensaje", "Rayado", "Día 30", "Plan de fuga", "Cuaderno"]

var main: Node
var root: Control
var juego: Control             # todo lo que se esconde con una nota, la pausa o el final
var velo: ColorRect
var touch: bool = false
# estado que leen otros guiones
var ghost: float = 100.0
var note_open: bool = false
var paused_menu: bool = false
var mis_folded: bool = false
# piezas
var borde: TextureRect
var golpe: float = 0.0
var vida: Ui.Vida
var monedas: HBoxContainer
var mon_ico: TextureRect
var mon_lbl: Label
var mon_n: int = -1
var estado: HBoxContainer
var estado_f: String = "-"
var zona: PanelContainer
var zona_sub: Label
var zona_lbl: Label
var cuenta: HBoxContainer
var muertos_lbl: Label
var presos_lbl: Label
var cinto: Cinto
var guardada_caja: HBoxContainer
var grupo: Control             # con quién se juega: nombre y vida
var mapa: Control
var mini: Control
var misiones: VBoxContainer
var mis_f: String = "-"
var brujula: Ui.Brujula
var mira: Ui.Mira
var flechas: Array = []
var leccion: Leccion
var tip_lbl: Label              # texto crudo del aviso de "usar"; se dibuja en `avisos`
var avisos: VBoxContainer
var tip_crudo: String = "-"
var marcas: Marcas               # «?» y «!» sobre los enemigos
var tip_visto: String = ""
var msg_pila: VBoxContainer
var msg_caja: PanelContainer
var msg_quien: Label
var msg_lbl: Label
var msg_t: float = 0.0
var msg_ancho: float = 720.0
var toast_caja: PanelContainer
var toast_ico: TextureRect
var toast_head: Label
var toast_txt: Label
var toast_cola: Array = []
var toast_t: float = 0.0
var toast_y: float = 122.0
var zona_tw: Tween
var note_panel: PanelContainer
var retrato: Retrato            # el que la escribió, asomado detrás
var note_title: Label
var note_text: Label
var note_hint: Control
var note_mano: TextureRect
var pause_panel: Control
var pause_teclas: VBoxContainer
var pause_botones: HBoxContainer
var over: Control
var over_tit: Label
var over_lbl: Label
var over_datos: HBoxContainer
var over_botones: HBoxContainer
var fps_lbl: Label
var texto_t: float = 0.0
var vig_t: float = 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 5

# ---------------------------------------------------------------- armado
func _pon(c: Control, ancla: int, x: float, y: float, w: float = 0.0, h: float = 0.0) -> void:
	c.set_anchors_preset(ancla)
	c.offset_left = x
	c.offset_top = y
	c.offset_right = x + w
	c.offset_bottom = y + h

func _capa(c: Control, padre: Node) -> Control:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(c)
	return c

func build(m: Node) -> void:
	main = m
	root = _capa(Control.new(), self)
	# sangre en los bordes: golpes y poca vida
	borde = TextureRect.new()
	borde.texture = Ui.img("borde_sangre")
	borde.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	borde.stretch_mode = TextureRect.STRETCH_SCALE
	_capa(borde, root)
	borde.visible = false
	juego = _capa(Control.new(), root)
	for i in range(4):
		var f: TextureRect = Ui.imagen(juego, "flecha", Rect2(0, 0, 84, 47))
		f.pivot_offset = Vector2(42, 23.5)
		f.modulate.a = 0.0
		flechas.append(f)
	marcas = Marcas.new()
	juego.add_child(marcas)
	marcas.setup(m)
	mira = Ui.Mira.new()
	juego.add_child(mira)
	_pon(mira, Control.PRESET_CENTER, 0, 0)
	_arma_vida()
	_arma_zona()
	_arma_mapa()
	_arma_textos()
	leccion = Leccion.new()
	juego.add_child(leccion)
	leccion.setup(m)
	_arma_nota()
	_arma_pausa()
	_arma_final()
	_arma_fps()
	letra()

func _arma_vida() -> void:
	vida = Ui.Vida.new()
	juego.add_child(vida)
	_pon(vida, Control.PRESET_BOTTOM_LEFT, 16, -80, 330, 72)
	monedas = Ui.fila(juego, 7)
	_pon(monedas, Control.PRESET_BOTTOM_LEFT, 26, -122, 160, 34)
	mon_ico = Ui.ver_icono(monedas, "moneda", 32)
	mon_ico.pivot_offset = Vector2(16, 16)
	mon_lbl = Ui.contorno(Ui.texto(monedas, "0", 25, Ui.ORO, "titulo"))
	estado = Ui.fila(juego, 8)
	_pon(estado, Control.PRESET_BOTTOM_LEFT, 24, -160, 400, 32)
	cinto = Cinto.new()
	juego.add_child(cinto)
	_pon(cinto, Control.PRESET_BOTTOM_RIGHT, -Cinto.ANCHO - 16.0, -Cinto.ALTO - 14.0, Cinto.ANCHO, Cinto.ALTO)

func _arma_zona() -> void:
	zona = Ui.panel(juego, Ui.cinta(false, Vector2(34, 5)))
	_pon(zona, Control.PRESET_TOP_LEFT, 0, 10, 250, 58)
	var v: VBoxContainer = Ui.pila(zona, -5)
	zona_sub = Ui.texto(v, "", 13, Ui.APAGADO, "fuerte")
	zona_lbl = Ui.texto(v, "", 25, Ui.HUESO, "titulo")
	cuenta = Ui.fila(juego, 5)
	_pon(cuenta, Control.PRESET_TOP_LEFT, 32, 74, 200, 28)
	Ui.ver_icono(cuenta, "craneo", 26)
	muertos_lbl = Ui.contorno(Ui.texto(cuenta, "", 18, Ui.HUESO, "fuerte"), 4)
	Ui.texto(cuenta, " ", 10)
	Ui.ver_icono(cuenta, "preso", 26)
	presos_lbl = Ui.contorno(Ui.texto(cuenta, "", 18, Ui.HUESO, "fuerte"), 4)
	grupo = Control.new()
	grupo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	juego.add_child(grupo)
	_pon(grupo, Control.PRESET_TOP_LEFT, 24, 112, 224, 110)
	grupo.draw.connect(_dibuja_grupo)
	grupo.visible = false

func _dibuja_grupo() -> void:
	if main.coop == null:
		return
	var f: Font = Ui.letra("fuerte")
	var y: float = 0.0
	for c in main.coop.companeros.values():
		grupo.draw_rect(Rect2(0, y, 220, 32), Color(0.03, 0.02, 0.02, 0.58))
		grupo.draw_rect(Rect2(0, y, 4, 32), c.color)
		var estado: String = "CAÍDO" if c.dead else ("sin señal" if c.ausente() else "")
		grupo.draw_string(f, Vector2(13, y + 17), c.nombre, HORIZONTAL_ALIGNMENT_LEFT, 128 if estado != "" else 198, 15, c.color.lightened(0.35))
		if estado != "":
			grupo.draw_string(f, Vector2(140, y + 17), estado, HORIZONTAL_ALIGNMENT_RIGHT, 72, 14, Color(1.0, 0.30, 0.22) if c.dead else Ui.APAGADO)
		grupo.draw_rect(Rect2(13, y + 22, 199, 6), Color(0, 0, 0, 0.7))
		if not c.dead:
			grupo.draw_rect(Rect2(14, y + 23, 197.0 * clampf(c.hp / c.mhp, 0.0, 1.0), 4), Color(0.86, 0.13, 0.09))
		y += 37.0

func _arma_mapa() -> void:
	mapa = Control.new()
	mapa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	juego.add_child(mapa)
	_pon(mapa, Control.PRESET_TOP_RIGHT, -234, 12, 220, 220)
	Ui.imagen(mapa, "plano", Rect2(16, 16, 188, 188))
	mini = Control.new()
	mini.set_script(MapaScript)
	mini.main = main
	mini.position = Vector2(17, 17)
	mini.size = Vector2(186, 186)
	mapa.add_child(mini)
	Ui.imagen(mapa, "mapa", Rect2(0, 0, 220, 220))
	misiones = Ui.pila(juego, 5)
	_pon(misiones, Control.PRESET_TOP_RIGHT, -312, 240, 298, 20)
	brujula = Ui.Brujula.new()
	juego.add_child(brujula)
	_pon(brujula, Control.PRESET_CENTER_TOP, -190, 6, 380, 40)

func _arma_textos() -> void:
	# aviso de lo que se puede usar
	tip_lbl = Label.new()
	tip_lbl.visible = false
	juego.add_child(tip_lbl)
	avisos = Ui.pila(juego, 4)
	_pon(avisos, Control.PRESET_CENTER, -400, 48, 800, 20)
	# mensajes y diálogos: crecen hacia arriba
	msg_pila = Ui.pila(juego, 0)
	msg_pila.alignment = BoxContainer.ALIGNMENT_END
	_pon(msg_pila, Control.PRESET_CENTER_BOTTOM, -400, -330, 800, 200)
	msg_caja = Ui.panel(msg_pila, Ui.cinta(false, Vector2(58, 9)))
	msg_caja.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var v: VBoxContainer = Ui.pila(msg_caja, -1)
	msg_quien = Ui.texto(v, "", 15, Ui.ORO, "titulo", HORIZONTAL_ALIGNMENT_CENTER)
	msg_lbl = Ui.texto(v, "", 19, Ui.HUESO, "texto", HORIZONTAL_ALIGNMENT_CENTER)
	msg_caja.visible = false
	# misión nueva o completada: entra por la izquierda
	toast_caja = Ui.panel(juego, Ui.cinta(true, Vector2(30, 9), Color(1, 1, 1, 0.95)))
	toast_caja.visible = false
	var h: HBoxContainer = Ui.fila(toast_caja, 12)
	toast_ico = Ui.ver_icono(h, "lista", 46)
	var tv: VBoxContainer = Ui.pila(h, -4)
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	toast_head = Ui.contorno(Ui.texto(tv, "", 14, Color(1.0, 0.84, 0.62), "fuerte"), 3)
	toast_txt = Ui.contorno(Ui.texto(tv, "", 23, Color(1, 0.97, 0.92), "titulo"), 4)
	Ui.texto(h, "      ", 14)

func _arma_nota() -> void:
	velo = ColorRect.new()
	velo.color = Color(0.02, 0.01, 0.01, 0.55)
	_capa(velo, root)
	velo.visible = false
	retrato = Retrato.new()
	_capa(retrato, root)
	note_panel = Ui.panel(root, Ui.caja("papel", Vector2(70, 70), Vector2(62, 46)))
	note_panel.custom_minimum_size = Vector2(660, 300)
	_pon(note_panel, Control.PRESET_CENTER, -330, -170, 660, 340)
	note_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	note_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	var fondo := Control.new()
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note_panel.add_child(fondo)
	note_mano = Ui.imagen(fondo, "huella", Rect2(0, 0, 180, 200))
	_pon(note_mano, Control.PRESET_BOTTOM_RIGHT, -150, -176, 180, 200)
	note_mano.rotation = 0.35
	note_mano.modulate = Color(1, 1, 1, 0.62)
	var vb: VBoxContainer = Ui.pila(note_panel, 10)
	note_title = Ui.texto(vb, "", 26, Color(0.34, 0.08, 0.05), "titulo")
	note_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_title.custom_minimum_size = Vector2(536, 0)
	note_title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	note_text = Ui.texto(vb, "", 19, Ui.TINTA, "maquina")
	note_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_text.custom_minimum_size = Vector2(536, 0)
	note_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	note_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	note_text.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	var pie: HBoxContainer = Ui.fila(vb, 8)
	note_hint = pie
	Ui.tecla(pie, "@usar", 32, "X")
	var c: Label = Ui.texto(pie, "Cerrar", 16, Color(0.36, 0.24, 0.16), "fuerte")
	c.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	note_panel.visible = false
	retrato.setup(main, _capa(Control.new(), root))

func _arma_pausa() -> void:
	pause_panel = ColorRect.new()
	(pause_panel as ColorRect).color = Color(0.02, 0.01, 0.01, 0.74)
	_capa(pause_panel, root)           # sin atrapar el clic: fuera de los botones, un clic sigue el juego
	var cen: Control = _capa(CenterContainer.new(), pause_panel)
	var v: VBoxContainer = Ui.pila(Ui.panel(cen, Ui.placa()), 10)
	v.custom_minimum_size = Vector2(700, 0)
	Ui.cabeza(v, "PAUSA", "pausa", 38)
	pause_teclas = Ui.pila(v, 8)
	pause_teclas.custom_minimum_size = Vector2(0, 100)
	Ui.alambre(v)
	pause_botones = Ui.fila(v, 14, BoxContainer.ALIGNMENT_CENTER)
	pause_panel.visible = false

func _boton(padre: Node, t: String, icono: String, f: Callable) -> Button:
	var b := Button.new()
	Ui.rotula(b, t, touch)
	b.icon = Ui.icono(icono)
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(164, 48)
	b.pressed.connect(f)
	padre.add_child(b)
	return b

func _llena_pausa() -> void:
	for c in pause_teclas.get_children() + pause_botones.get_children():
		c.queue_free()
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 26)
	g.add_theme_constant_override("v_separation", 7)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pause_teclas.add_child(g)
	if con_dedos():
		var d: String = Ajustes.v.diseno
		var chico: bool = d == "clasico"                 # son más: van más juntos
		if chico:
			g.add_theme_constant_override("v_separation", 3)
		for q in TOQUES[d] + (TOQUES_ENDLESS if main.endless.on else TOQUES_HISTORIA)[d]:
			var f: HBoxContainer = Ui.fila(g, 12)
			Ui.ver_icono(f, q[0], 30 if chico else 34)
			Ui.texto(f, main.touch.al_lado(q[1]), 16 if chico else 17)
	else:
		for q in _ayuda():
			var f: HBoxContainer = Ui.fila(g, 10)
			var caja: HBoxContainer = Ui.fila(f, 2 if not Mando.activo else 6, BoxContainer.ALIGNMENT_END)
			caja.custom_minimum_size = Vector2(142 if not Mando.activo else 92, 0)
			for i in range(q[0].size()):
				if q[0][i] == "@arma6":
					Ui.texto(caja, "a", 15, Ui.APAGADO)
				Ui.tecla(caja, "" if Mando.activo else q[0][i], 34, q[0][i] if Mando.activo else "")
			var t: Label = Ui.texto(f, q[1], 17)
			t.custom_minimum_size = Vector2(176 if not Mando.activo else 236, 0)
	if main.coop != null:
		Ui.texto(pause_teclas, "La partida sigue mientras miras esto.", 15, Ui.ORO, "fuerte", HORIZONTAL_ALIGNMENT_CENTER)
	if touch:
		return                          # los botones los pone touch.gd
	_boton(pause_botones, "Seguir", "jugar", toggle_pause)
	_boton(pause_botones, "Logros", "trofeo", func(): main.menus.achievements())
	_boton(pause_botones, "Ajustes", "engrane", func(): main.menus.ajustes())
	if main.coop != null:
		_boton(pause_botones, "Salir", "puerta", func(): main.menus.al_menu())
	elif main.endless.on:
		_boton(pause_botones, "Rendirme [K]", "craneo", func():
			toggle_pause()
			main.endless.give_up())
	else:
		_boton(pause_botones, "Menú principal", "casa", func(): main.menus.al_menu())

## La lista de la pausa con teclado o con mando, según lo que haya elegido el jugador.
func _ayuda() -> Array:
	if Mando.activo:
		var l: Array = BOTONES.duplicate(true)
		if Controles.corre_con_palanca():
			l[0][1] = "Caminar. Púlsala y corres"
		else:
			l.insert(2, [["@correr"], "Correr"])
		return l + (BOTONES_ENDLESS if main.endless.on else BOTONES_HISTORIA)
	var t: Array = TECLAS.duplicate(true)
	for q in t:
		if q[0][0] == "@bloquear" and Controles.teclas.bloquear[1] != 0:
			q[1] = "Bloquear (o %s)" % Controles.tapa(Controles.teclas.bloquear[1])
		elif q[0][0] == "@arma1" and not Controles.numeros():          # ya no van en fila: se enseña la que pasa a la siguiente
			q[0] = ["@arma_sig"]
			q[1] = "Cambiar de arma"
	return t + (TECLAS_ENDLESS if main.endless.on else [])

# contador de cuadros por segundo (Ajustes)
func _arma_fps() -> void:
	fps_lbl = Ui.contorno(Ui.texto(root, "", 15, Color(0.65, 1.0, 0.62), "fuerte"), 4)
	fps_lbl.set_anchors_preset(Control.PRESET_CENTER_TOP)
	fps_lbl.grow_horizontal = Control.GROW_DIRECTION_BOTH
	fps_lbl.offset_top = 46.0
	fps_lbl.visible = false

func _arma_final() -> void:
	over = ColorRect.new()
	(over as ColorRect).color = Color(0.03, 0.0, 0.0, 0.0)
	_capa(over, root)
	over.mouse_filter = Control.MOUSE_FILTER_STOP
	var b := TextureRect.new()
	b.texture = Ui.img("borde_sangre")
	b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_capa(b, over)
	var cen: Control = _capa(CenterContainer.new(), over)
	var v: VBoxContainer = Ui.pila(cen, 6)
	v.custom_minimum_size = Vector2(760, 0)
	over_tit = Ui.contorno(Ui.texto(v, "", 92, Ui.ROJO, "titulo", HORIZONTAL_ALIGNMENT_CENTER), 12)
	Ui.alambre(v)
	over_lbl = Ui.contorno(Ui.texto(v, "", 30, Ui.HUESO, "titulo", HORIZONTAL_ALIGNMENT_CENTER), 6)
	over_datos = Ui.fila(v, 10, BoxContainer.ALIGNMENT_CENTER)
	over_datos.custom_minimum_size = Vector2(0, 58)
	over_botones = Ui.fila(v, 14, BoxContainer.ALIGNMENT_CENTER)
	over.visible = false

## Celular: abajo van el joystick y los botones, así que la vida sube a la esquina y los mensajes quedan entre los dedos.
func touch_layout() -> void:
	touch = true
	mis_folded = true
	note_hint.visible = false
	vida.scale = Vector2(0.86, 0.86)
	_pon(vida, Control.PRESET_TOP_LEFT, 10, 6, 330, 72)
	_pon(monedas, Control.PRESET_TOP_LEFT, 304, 12, 120, 34)
	_pon(estado, Control.PRESET_TOP_LEFT, 384, 12, 300, 32)
	_pon(cuenta, Control.PRESET_TOP_LEFT, 304, 48, 200, 28)
	cinto.solo_cosas = true
	grupo.scale = Vector2(0.86, 0.86)
	_pon(grupo, Control.PRESET_TOP_LEFT, 24, 186, 224, 110)
	_pon(cinto, Control.PRESET_TOP_LEFT, 22, 74, Cinto.ANCHO, 50)
	_pon(zona, Control.PRESET_TOP_LEFT, 0, 128, 250, 54)          # el nombre del lugar se ve unos segundos al entrar
	zona.modulate.a = 0.0
	toast_y = 190.0
	mapa.scale = Vector2(0.84, 0.84)
	_pon(mapa, Control.PRESET_TOP_RIGHT, -194, 8, 220, 220)
	_pon(misiones, Control.PRESET_TOP_RIGHT, -552, 8, 290, 20)
	brujula.visible = false
	_pon(avisos, Control.PRESET_CENTER, -400, 34, 800, 20)
	msg_pila.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	msg_pila.offset_left = 240.0
	msg_pila.offset_right = -326.0
	msg_pila.offset_top = -210.0
	msg_pila.offset_bottom = -8.0
	letra()

# ---------------------------------------------------------------- avisos
## Mensaje abajo. Si es un diálogo («Nombre: "..."»), el nombre va aparte.
func say(t: String, secs: float = 3.5) -> void:
	var quien: String = ""
	var corte: int = t.find(": \"")
	if corte > 2 and corte < 36 and t.ends_with("\"") and not t.substr(0, corte).contains("\""):
		quien = t.substr(0, corte)
		t = t.substr(corte + 2)
	t = con_que(t)
	msg_quien.text = quien.to_upper()
	msg_quien.visible = quien != ""
	msg_lbl.text = t
	msg_t = secs
	var tope: float = minf(msg_ancho, maxf(320.0, juego.size.x - 672.0))      # sin meterse debajo de la ficha del arma
	if touch:
		tope = minf(msg_ancho, maxf(220.0, juego.size.x - msg_pila.offset_left + msg_pila.offset_right - 118.0))
	var w: float = Ui.letra("texto").get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, msg_lbl.get_theme_font_size("font_size")).x + 6.0
	msg_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if w > tope else TextServer.AUTOWRAP_OFF
	msg_lbl.custom_minimum_size = Vector2(minf(w, tope), 0)
	msg_lbl.size = Vector2(minf(w, tope), 0)
	msg_caja.visible = t != ""
	msg_caja.modulate.a = 1.0
	msg_caja.reset_size()

## Se juega tocando la pantalla: en el celular, mientras no se use un mando.
func con_dedos() -> bool:
	return touch and not Mando.activo

## El mismo texto, nombrando las teclas o los botones de lo que se está usando.
func con_que(t: String) -> String:
	return _dedos(t) if con_dedos() else Controles.traduce(t)

## Se pasó del teclado al mando o al revés, o se cambió con qué se hace algo: lo que nombra teclas se vuelve a armar.
func cambia_control() -> void:
	tip_visto = "-"
	cinto.firma = ""
	cinto.queue_redraw()
	leccion.cambia_control()
	if touch:
		note_hint.visible = Mando.activo
	if paused_menu:
		_llena_pausa()

## Ajustes: tamaño de los textos que hay que leer mientras se juega.
func letra() -> void:
	var k: float = Ajustes.parte("letra")
	msg_lbl.add_theme_font_size_override("font_size", int((16 if touch else 19) * k))
	msg_quien.add_theme_font_size_override("font_size", int(15 * k))

# las teclas de los avisos pasan a ser los nombres de los botones
func _dedos(t: String) -> String:
	if Ajustes.v.diseno == "clasico":
		return t.replace("[E] ", "USAR: ").replace("[F] Comer", "COMER:").replace(" (B)", "").replace("(T para soltarla)", "(SOLTAR para dejarla)")
	if t.contains("[E] "):
		t = t.replace("[F] Comer", "Mantén USAR: comer")
	return t.replace("[E] ", "USAR: ").replace("[F] ", "USAR: ").replace(" (B)", "").replace("(T para soltarla)", "(Mantén su dibujo para soltarla)")

func toast(head: String, text: String) -> void:
	toast_cola.append([head, text])

func _toasts(delta: float) -> void:
	if toast_t > 0.0:
		toast_t -= delta
		if toast_t <= 0.0:
			var fin := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			fin.tween_property(toast_caja, "position:x", -toast_caja.size.x - 40.0, 0.3)
			fin.tween_callback(func(): toast_caja.visible = toast_t > 0.0)
			toast_t = -0.35
	elif toast_t < 0.0:
		toast_t = minf(0.0, toast_t + delta)
	elif not toast_cola.is_empty():
		var q: Array = toast_cola.pop_front()
		var lista: bool = String(q[0]).contains("COMPLETADA")
		toast_head.text = q[0]
		toast_txt.text = q[1]
		toast_ico.texture = Ui.icono("hecho" if lista else "lista")
		toast_caja.visible = true
		toast_caja.reset_size()
		var y: float = toast_y
		if main.coop != null:                 # debajo de la lista de compañeros, que ocupa el mismo rincón
			y = maxf(y, grupo.position.y + (main.coop.companeros.size() * 37.0 + 10.0) * grupo.scale.y)
		toast_caja.position = Vector2(-toast_caja.size.x - 40.0, y)
		create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(toast_caja, "position:x", -14.0, 0.45)
		toast_t = 3.4 if toast_cola.is_empty() else 2.2

## La partida se guardó sola: se avisa un momento, sin molestar.
func guardada() -> void:
	if guardada_caja == null:
		guardada_caja = Ui.fila(juego, 7, BoxContainer.ALIGNMENT_CENTER)
		Ui.ver_icono(guardada_caja, "hecho", 20)
		Ui.contorno(Ui.texto(guardada_caja, "Partida guardada", 15, Ui.APAGADO, "fuerte"), 4)
		guardada_caja.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE)
		guardada_caja.grow_horizontal = Control.GROW_DIRECTION_BOTH
		guardada_caja.position.y = 58.0
	guardada_caja.modulate.a = 0.0
	var tw := guardada_caja.create_tween()
	tw.tween_property(guardada_caja, "modulate:a", 0.9, 0.25)
	tw.tween_interval(1.4)
	tw.tween_property(guardada_caja, "modulate:a", 0.0, 0.6)

func hurt_flash(a: float) -> void:
	golpe = clampf(0.45 + a * 0.02, 0.5, 1.0)

## Un golpe del jugador acertó.
func acierto(mato: bool = false) -> void:
	mira.acierto(mato)

## autor: quién la escribió (Autores.TODOS), para su caricatura. voz: el nombre de su archivo de voz, si tiene.
func show_note(title: String, text: String, autor: String = "", voz: String = "") -> void:
	var a_mano: bool = MANUSCRITAS.any(func(k): return title.contains(k))
	note_title.text = title
	note_title.add_theme_font_override("font", Ui.letra("mano" if a_mano else "titulo"))
	note_title.add_theme_font_size_override("font_size", 28 if a_mano else 26)
	note_text.text = text
	note_text.add_theme_font_override("font", Ui.letra("mano" if a_mano else "maquina"))
	note_text.add_theme_font_size_override("font_size", int((21 if a_mano else 18) * minf(1.3, Ajustes.parte("letra"))))
	note_mano.visible = CON_SANGRE.any(func(k): return title.contains(k))
	note_panel.rotation = -0.012 if a_mano else 0.0
	for l in [note_title, note_text]:       # el alto de un texto con saltos depende del ancho que ya tenga
		l.size = Vector2(536, 0)
	note_panel.reset_size()
	if not touch:
		_pon(note_panel, Control.PRESET_CENTER, -note_panel.size.x / 2.0, -note_panel.size.y / 2.0, note_panel.size.x, note_panel.size.y)
	note_panel.pivot_offset = note_panel.size / 2.0
	note_panel.visible = true
	velo.visible = true
	note_panel.modulate.a = 0.0
	create_tween().tween_property(note_panel, "modulate:a", 1.0, 0.16)
	retrato.muestra(autor, voz, text.length())
	note_open = true
	main.pausa(true)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func close_note() -> void:
	note_panel.visible = false
	velo.visible = false
	retrato.esconde()
	note_open = false
	main.pausa(false)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	main.on_note_closed()

func show_over(win: bool, ending: String = "") -> void:
	if main.coop == null:
		over_tit.text = "¡LO LOGRASTE!" if win else "CAÍSTE"
	else:
		over_tit.text = "¡LO LOGRARON!" if win else "CAYERON TODOS"
	over_tit.add_theme_color_override("font_color", Ui.ORO if win else Ui.ROJO)
	over_lbl.text = ("Final: " + ending) if ending != "" else "La fábrica se queda con tu carne"
	if main.coop != null and not main.coop.host:
		over_lbl.text += "\nEsperando a que el anfitrión empiece otra partida…"
	for c in over_datos.get_children():
		c.queue_free()
	var seg: int = int(main.play_time)
	for q in [["reloj", "%d:%02d" % [seg / 60, seg % 60]], ["craneo", str(main.kills)], ["preso", "%d/%d" % [main.freed, main.prisoners.size()]], ["moneda", str(main.player.coins)]]:
		Ui.ver_icono(over_datos, q[0], 34)
		Ui.contorno(Ui.texto(over_datos, q[1] + "   ", 24, Ui.HUESO, "fuerte"), 5)
	for c in over_botones.get_children():
		over_botones.remove_child(c)
		c.queue_free()
	for q in main.botones_final(win):
		var b: Button = _boton(over_botones, q[0], q[1], q[2])
		b.custom_minimum_size = Vector2(236, 54)
		b.add_theme_font_size_override("font_size", 19)
	if not main.selftest and not touch:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	over.visible = true
	over.modulate.a = 0.0
	(over as ColorRect).color.a = 0.72 if win else 0.62
	create_tween().tween_property(over, "modulate:a", 1.0, 0.7)

# ---------------------------------------------------------------- teclas
func _unhandled_input(ev: InputEvent) -> void:
	if not Controles.baja(ev):
		return
	var k: int = ev.physical_keycode if ev is InputEventKey else 0
	var a: String = Controles.cual(ev)
	if note_open and (a == "usar" or k == KEY_ESCAPE or k == KEY_SPACE):
		close_note()
		get_viewport().set_input_as_handled()
	elif k == KEY_K and paused_menu and main.endless.on and main.coop == null:
		toggle_pause()
		main.endless.give_up()
	elif main.menus.is_open() or main.minigame.active or main.gallery.scare.active or (main.cine.active and k != KEY_ESCAPE):
		return
	elif k == KEY_ESCAPE and not over.visible and (not main.player.dead or main.coop != null) and not main.won:
		toggle_pause()
	elif k == KEY_L and paused_menu:
		main.menus.achievements()
	elif k == KEY_R and over.visible and not main.endless.on and main.manda():
		(over_botones.get_child(0) as Button).pressed.emit()
	elif paused_menu:
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not touch:
			toggle_pause()
	elif a == "misiones":
		mis_folded = not mis_folded

func toggle_pause() -> void:
	paused_menu = not paused_menu
	if paused_menu:
		main.guardado.guarda()
		_llena_pausa()
	pause_panel.visible = paused_menu
	main.pausa(paused_menu)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paused_menu else Input.MOUSE_MODE_CAPTURED

# ---------------------------------------------------------------- por cuadro
func _process(delta: float) -> void:
	if main == null or main.endless == null:
		return
	var p = main.player
	var f: float = p.hp / p.mhp
	ghost = lerpf(ghost, p.hp, minf(1.0, delta * 1.6)) if ghost > p.hp else p.hp
	vida.poner(p.hp, p.mhp, ghost, delta)
	brujula.poner(fposmod(-rad_to_deg(p.yaw), 360.0))       # el norte es -Z, hacia arriba en el plano
	mira.poner(clampf(p.atk_cd / 0.5, 0.0, 1.0), not main.cur_tip.is_empty(), delta)
	mira.guardia(p.guard_up, delta)
	juego.visible = not paused_menu and not note_open and not over.visible and not main.menus.en_vista() and not main.minigame.active
	cinto.avanza(delta, main)
	texto_t -= delta
	if texto_t <= 0.0:
		texto_t = 0.1
		_textos()
		fps_lbl.visible = Ajustes.v.fps
		if fps_lbl.visible:
			fps_lbl.text = "%d FPS" % Engine.get_frames_per_second()
	_avisos()
	leccion.avanza(delta)
	_toasts(delta)
	if msg_t > 0.0 and not main.cine.active:       # durante una escena no se ve: espera a que termine
		msg_t -= delta
		msg_caja.modulate.a = clampf(msg_t / 0.35, 0.0, 1.0)
		if msg_t <= 0.0:
			msg_lbl.text = ""
			msg_caja.visible = false
	# bordes: golpe reciente o latido con poca vida
	golpe = maxf(0.0, golpe - delta * 1.7)
	vig_t += delta
	var a: float = golpe
	if f < 0.35 and not p.dead:
		a = maxf(a, (0.35 - f) / 0.35 * 0.95 * (0.62 + 0.38 * sin(vig_t * (11.0 if f < 0.18 else 5.5))))
	borde.visible = a > 0.01
	borde.modulate.a = a
	_amenazas(p)
	marcas.avanza(delta)

func _textos() -> void:
	var p = main.player
	var en: bool = main.endless.on
	if p.coins != mon_n:
		if mon_n >= 0 and p.coins > mon_n:
			mon_ico.scale = Vector2(1.45, 1.45)
			create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(mon_ico, "scale", Vector2.ONE, 0.3)
		mon_n = p.coins
		mon_lbl.text = str(p.coins)
	# lugar
	var sala: String = mini.nombre()
	var sub: String = "ENDLESS" if en else "%s  ·  %s" % [String(main.floor_name).to_upper(), String(main.W.dif[main.dif].n).to_upper()]
	if sala != "" and (sala != zona_lbl.text or sub != zona_sub.text):
		var otra: bool = sala != zona_lbl.text
		zona_lbl.text = sala
		zona_sub.text = sub
		zona.reset_size()
		if touch:
			if zona_tw != null:
				zona_tw.kill()
			zona_tw = create_tween()
			zona_tw.tween_property(zona, "modulate:a", 1.0, 0.4)
			zona_tw.tween_property(zona, "modulate:a", 0.0, 0.8).set_delay(4.0)
		elif otra:
			zona_lbl.modulate.a = 0.0
			create_tween().tween_property(zona_lbl, "modulate:a", 1.0, 0.5)
	cuenta.visible = not en
	grupo.visible = main.coop != null
	if grupo.visible:
		grupo.queue_redraw()
	brujula.visible = not en and not touch
	misiones.visible = not en
	if not en:
		var todos: int = main.enemies.reduce(func(n, e): return n + (0 if e.minion else 1), 0)
		muertos_lbl.text = "%d/%d" % [mini_(main.kills, todos), todos]
		presos_lbl.text = "%d/%d" % [main.freed, main.prisoners.size()]
		var firma: String = main.story.panel_text(mis_folded)
		if firma != mis_f:
			mis_f = firma
			_llena_misiones()
	_estado()

func mini_(a: int, b: int) -> int:
	return a if a < b else b

func _llena_misiones() -> void:
	for c in misiones.get_children():
		misiones.remove_child(c)
		c.queue_free()
	var datos: Array = main.story.panel_data()
	var cab: PanelContainer = Ui.panel(misiones, Ui.cinta(false, Vector2(26, 2)))
	cab.size_flags_horizontal = Control.SIZE_SHRINK_END
	var h: HBoxContainer = Ui.fila(cab, 7, BoxContainer.ALIGNMENT_END)
	Ui.ver_icono(h, "lista", 24)
	Ui.texto(h, "MISIONES", 17, Ui.HUESO, "titulo")
	var activas: int = datos.filter(func(m): return not m.hecho).size()
	Ui.texto(h, str(activas), 17, Ui.ORO, "titulo")
	if touch:
		var v := Control.new()          # flechita: abajo si se puede abrir, arriba si ya está abierta
		v.custom_minimum_size = Vector2(20, 20)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var y: float = 4.0 if mis_folded else -4.0
		v.draw.connect(func(): v.draw_polyline(PackedVector2Array([Vector2(3, 12.0 - y), Vector2(10, 12.0 + y), Vector2(17, 12.0 - y)]), Ui.ORO, 3.0, true))
		h.add_child(v)
	else:
		Ui.tecla(h, "@misiones", 25)
	if mis_folded:
		return
	if datos.is_empty():
		datos = [{"t": "Lee las notas que encuentres", "pasos": [["Ahí se descubren las misiones", false]], "hecho": false}]
	for m in datos:
		var v: VBoxContainer = Ui.pila(Ui.panel(misiones, Ui.lisa(Color(0.035, 0.022, 0.018, 0.30 if m.hecho else 0.56), Color(0, 0, 0, 0), 0, Vector2(10, 5), 4)), 1)
		var t: HBoxContainer = Ui.fila(v, 7)
		if m.hecho:
			Ui.ver_icono(t, "hecho", 17)
		var l: Label = Ui.texto(t, m.t, 16, Ui.APAGADO if m.hecho else Ui.ORO, "fuerte")
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for s in m.pasos:
			var r: HBoxContainer = Ui.fila(v, 7)
			var ic: TextureRect = Ui.ver_icono(r, "hecho" if s[1] else "casilla", 15, Color(1, 1, 1, 0.75) if s[1] else Color.WHITE)
			ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			var d: Label = Ui.texto(r, s[0], 14, Color(0.60, 0.55, 0.48) if s[1] else Ui.HUESO)
			d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			d.size_flags_horizontal = Control.SIZE_EXPAND_FILL

## En el celular las misiones se abren tocando su título.
func toca_misiones(at: Vector2) -> bool:
	return touch and misiones.visible and misiones.get_child_count() > 0 and (misiones.get_child(0) as Control).get_global_rect().grow(14.0).has_point(at)

# fuego, hielo y armadura (solo en el Endless)
func _estado() -> void:
	var datos: Array = main.endless.armory.status_data() if main.endless.on else []
	var firma: String = str(datos)
	if firma == estado_f:
		return
	estado_f = firma
	for c in estado.get_children():
		c.queue_free()
	for q in datos:
		Ui.ver_icono(estado, q[0], 28)
		Ui.contorno(Ui.texto(estado, q[1] + "  ", 16, q[2], "fuerte"), 4)

# "[E] Leer nota: ..." -> tecla dibujada + texto
func _avisos() -> void:
	var t: String = tip_lbl.text
	if t.contains("[E] ") or t.contains("[F] "):
		if t != tip_crudo:
			tip_crudo = t
		if con_dedos():
			tip_lbl.text = _dedos(t)
	elif t == "":
		tip_crudo = ""
	if tip_crudo == tip_visto:
		return
	tip_visto = tip_crudo
	for c in avisos.get_children():
		avisos.remove_child(c)
		c.queue_free()
	for l in tip_crudo.split("\n", false):
		var caja: PanelContainer = Ui.panel(avisos, Ui.cinta(false, Vector2(42, 4)))
		caja.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var h: HBoxContainer = Ui.fila(caja, 10)
		var come: bool = l.begins_with("[F] ")
		if con_dedos():
			Ui.ver_icono(h, "comer" if come else "mano", 28)
			if come and tip_crudo.contains("[E] ") and Ajustes.v.diseno == "comodo":
				l = "[F] Mantén: comer" + l.substr(9)
		else:
			Ui.tecla(h, "@comer" if come else "@usar", 34)
		Ui.texto(h, l.substr(4), 19, Ui.HUESO, "fuerte")

# flechas hacia los enemigos que te persiguen y no tienes enfrente
func _amenazas(p: Node3D) -> void:
	var vp: Vector2 = juego.size
	var r: float = minf(vp.x, vp.y) * 0.36
	var fw := Vector3(-sin(p.yaw), 0, -cos(p.yaw))
	var rt := Vector3(-fw.z, 0, fw.x)
	var cerca: Array = []
	if not over.visible and not paused_menu:
		for e in main.enemies:
			if e.dead or not e.alert:
				continue
			var dv: Vector3 = e.global_position - p.global_position
			dv.y = 0.0
			var d2: float = dv.length_squared()
			if d2 < 196.0 and d2 > 9.0:
				cerca.append([d2, dv])
		cerca.sort_custom(func(a, b): return a[0] < b[0])
	for i in range(4):
		var ar: TextureRect = flechas[i]
		ar.modulate.a = 0.0
		if i < cerca.size():
			var dv: Vector3 = cerca[i][1]
			var d: float = sqrt(cerca[i][0])
			var fwd: float = dv.dot(fw) / d
			if fwd <= 0.93:
				var ang: float = atan2(dv.dot(rt) / d, fwd)
				ar.position = vp / 2.0 + Vector2(sin(ang), -cos(ang) * 0.86) * r - ar.pivot_offset
				ar.rotation = ang
				ar.scale = Vector2.ONE * lerpf(1.0, 0.62, d / 14.0)
				ar.modulate.a = 0.30 + 0.70 * maxf(0.0, 1.0 - d / 14.0)

# ---------------------------------------------------------------- esquina del arma
## El arma en la mano con su munición, las que tienes (1 a 6) y las cosas que llevas. En celular solo las cosas.
class Cinto extends Control:
	const ANCHO := 318.0
	const ALTO := 202.0
	const CASA := Vector2(48, 46)
	const PASO := 54.0
	var solo_cosas: bool = false
	var firma: String = ""
	var casas: Array = []        # [arma, tecla, la tienes]
	var cosas: Array = []        # [ícono, nombre]
	var arma: String = ""
	var nombre: String = ""
	var bala: int = -1
	var para: int = 0            # cuánto bloquea, en %
	var detalle: String = ""
	var quieto: float = 0.0
	var falta: float = 0.0
	var fuera: int = -1          # en el celular: la cosa que se está por soltar, y cuánto lleva apretada (0 a 1)
	var fuera_k: float = 0.0
	var salta: float = 0.0
	var t: float = 0.0
	var placa: StyleBox
	var puesta: StyleBox

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		placa = Ui.caja("placa_chica", Vector2(14, 14))
		puesta = Ui.lisa(Color(0.55, 0.09, 0.06, 0.55), Color(1.0, 0.62, 0.30), 2)

	func avanza(delta: float, main: Node) -> void:
		var p = main.player
		var w: Dictionary = main.W.pw[p.weapon]
		var cd: float = maxf(0.05, float(w.cd) / 60.0)
		var fal: float = clampf(p.atk_cd / cd, 0.0, 1.0)
		var pinta: bool = absf(fal - falta) > 0.01
		falta = fal
		quieto += delta
		if salta > 0.0:
			salta = maxf(0.0, salta - delta * 4.0)
			pinta = true
		if quieto > 3.0 and quieto < 4.2:
			pinta = true
		t -= delta
		if t <= 0.0:
			t = 0.08
			var co: Array = [] if main.endless.on else main.story.carried()
			var f: String = "%s|%s|%s|%s" % [p.weapon, p.owned.keys(), p.ammo, co]
			if f != firma:
				firma = f
				if arma != p.weapon or co != cosas:
					quieto = 0.0
					salta = 1.0
				arma = p.weapon
				cosas = co
				nombre = String(w.n).to_upper()
				bala = int(p.ammo[p.weapon]) if w.has("gun") else -1
				detalle = "%d de maná" % int(w.mn) if w.has("mag") else ("Atraviesa a 2" if w.has("pj") else "Cuerpo a cuerpo")
				para = int(round(p.block_of(p.weapon) * 100.0))
				casas.clear()
				for i in range(p.SLOTS.size()):
					casas.append([p.SLOTS[i], Controles.letra("arma%d" % (i + 1)), p.owned.has(p.SLOTS[i])])
				for k in p.ARMAS:
					if p.owned.has(k) and not p.SLOTS.has(k):
						casas.append([k, "", true])
				pinta = true
		if pinta:
			queue_redraw()

	func suelta(cual: int, k: float) -> void:
		if cual != fuera or k != fuera_k:
			fuera = cual
			fuera_k = k
			queue_redraw()

	func _casa(q: Vector2, ic: String, a: float, marcada: bool, vacia: bool = false) -> void:
		var r := Rect2(q, CASA)
		draw_set_transform(Vector2.ZERO)
		draw_rect(r.grow(-2), Color(0.03, 0.02, 0.018, 0.62 * a))
		if marcada:
			draw_style_box(puesta, r)
		else:
			draw_rect(r.grow(-1), Color(0.46, 0.38, 0.31, 0.55 * a), false, 1.5)
		draw_texture_rect(Ui.icono(ic), Rect2(q + (CASA - Vector2(42, 42)) / 2.0, Vector2(42, 42)), false, Color(0, 0, 0, 0.42 * a) if vacia else Color(1, 1, 1, a))

	func _draw() -> void:
		if solo_cosas:
			for i in range(cosas.size()):
				_casa(Vector2(PASO * i, 0), cosas[i][0], 0.95, false)
				if i == fuera:
					var q := Vector2(PASO * i, 0)
					draw_rect(Rect2(q + Vector2(0, CASA.y * (1.0 - fuera_k)), Vector2(CASA.x, CASA.y * fuera_k)), Color(0.75, 0.16, 0.08, 0.55))
					draw_texture_rect(Ui.icono("soltar"), Rect2(q + Vector2(12, 50), Vector2(24, 24)), false)
			return
		var f1: Font = Ui.letra("titulo")
		var f2: Font = Ui.letra("fuerte")
		# armas: en la fila de abajo van las que tienen tecla propia; las de la armería, encima
		var a: float = lerpf(1.0, 0.55, clampf((quieto - 3.0) / 1.0, 0.0, 1.0))
		var filas: int = int(ceil(casas.size() / 6.0))
		for i in range(casas.size()):
			var c: Array = casas[i]
			var q := Vector2(PASO * (i % 6), ALTO - CASA.y - 50.0 * int(i / 6.0))
			_casa(q, c[0], 1.0 if c[0] == arma else a, c[0] == arma, not c[2])
			if c[1] != "" and not Mando.activo:
				var lado: int = 13 if c[1].length() < 4 else 10
				draw_string_outline(f2, q + Vector2(5, 2 + lado * 0.95), c[1], HORIZONTAL_ALIGNMENT_LEFT, CASA.x - 8.0, lado, 4, Color(0, 0, 0, 0.8 * a))
				draw_string(f2, q + Vector2(5, 2 + lado * 0.95), c[1], HORIZONTAL_ALIGNMENT_LEFT, CASA.x - 8.0, lado, Color(Ui.ORO if c[0] == arma else Ui.HUESO, 1.0 if c[2] else 0.45))
		# el arma en la mano
		var y: float = ALTO - 50.0 * filas - 84.0
		draw_style_box(placa, Rect2(0, y, ANCHO, 78))
		var g: float = 104.0 + 14.0 * salta
		draw_texture_rect(Ui.icono(arma), Rect2(Vector2(54, y + 33) - Vector2(g, g) / 2.0, Vector2(g, g)), false)
		draw_string_outline(f1, Vector2(116, y + 30), nombre, HORIZONTAL_ALIGNMENT_LEFT, 190, 20, 4, Color(0, 0, 0, 0.7))
		draw_string(f1, Vector2(116, y + 30), nombre, HORIZONTAL_ALIGNMENT_LEFT, 190, 20, Ui.HUESO)
		if bala >= 0:
			draw_texture_rect(Ui.icono("municion"), Rect2(112, y + 35, 32, 32), false)
			draw_string(f1, Vector2(148, y + 62), str(bala), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Ui.ORO if bala > 0 else Ui.ROJO)
		else:
			draw_string(f2, Vector2(116, y + 53), detalle, HORIZONTAL_ALIGNMENT_LEFT, 128, 15, Ui.APAGADO)
		draw_texture_rect(Ui.icono("escudo"), Rect2(ANCHO - 76.0, y + 38, 20, 20), false, Color(Ui.HUESO, 0.8))      # lo que para la guardia
		draw_string(f2, Vector2(ANCHO - 54.0, y + 53), "%d %%" % para, HORIZONTAL_ALIGNMENT_LEFT, 50, 15, Ui.HUESO)
		if falta > 0.0:
			draw_rect(Rect2(116, y + 66, 186, 4), Color(0, 0, 0, 0.5))
			draw_rect(Rect2(116, y + 66, 186.0 * (1.0 - falta), 4), Color(1.0, 0.62, 0.30))
		# cosas que llevas, con la tecla para soltarlas
		for i in range(cosas.size()):
			_casa(Vector2(ANCHO - CASA.x - PASO * (cosas.size() - 1 - i), y - 54.0), cosas[i][0], 1.0, false)
		if not cosas.is_empty():
			var ancho: float = Ui.ancho_tecla("@soltar", 26.0)
			Ui.pinta_tecla(self, "@soltar", Vector2(ANCHO - PASO * cosas.size() - 5.0 - ancho / 2.0, y - 31.0), 26.0)

extends CanvasLayer
## Minijuegos al arreglar cosas. El juego queda en pausa mientras tanto.
## tm = presionar en la zona verde · lk = cerradura (igual, con llave) · ms = presionar rápido · hd = mantener en la zona
## Aquí van las reglas y los medidores; lo que se ve detrás, en 3D, está en mini_escena.gd.

const FINAL := 1.25                       # segundos que se ve el final antes de volver
const CREMA := Color(1.0, 0.95, 0.85)
const ZONA := Color(0.24, 0.92, 0.36)

# id: [tipo, título, ayuda, opciones]     bien/mal/toca/fin = sonidos
const GAMES := {
	"gen": ["tm", "ARRANCA EL GENERADOR", "Tira de la cuerda cuando la aguja pase por la zona verde (3 tirones).", {"need": 3, "ico": "rayo", "v": 1.15, "bien": "cuerda", "mal": "fallo", "fin": "motor"}],
	"candado": ["lk", "METE LA LLAVE", "Alinea cada diente con su perno: presiona en la zona verde.", {"need": 3, "ico": "candado", "v": 1.0, "bien": "trinquete", "mal": "fallo", "fin": "candado"}],
	"cadenas": ["ms", "CORTA LAS CADENAS", "Presiona muy rápido para cerrar el cortacadenas.", {"ico": "cortacadenas", "toca": "cadena", "fin": "corte"}],
	"mecanismo": ["hd", "BAJA LA PALANCA", "Mantén presionado para subir la presión y sostenla en la zona verde.", {"ico": "engrane", "zw": 0.2, "fin": "palanca"}],
	"tablas": ["ms", "ARRANCA LAS TABLAS", "Presiona muy rápido para hacer palanca.", {"ico": "palanca", "toca": "madera", "fin": "astilla"}],
	"baul": ["tm", "FUERZA EL BAÚL", "Presiona en la zona verde para meter la palanca.", {"need": 2, "ico": "moneda", "v": 1.2, "bien": "madera", "mal": "fallo", "fin": "monedas"}],
	"tarjeta": ["tm", "PASA LA TARJETA", "Pásala justo cuando la luz cruce la zona verde.", {"need": 1, "ico": "tarjeta", "v": 1.5, "zw": 0.17, "bien": "pase", "mal": "pase"}],
	"muestras": ["ms", "ROMPE LAS MUESTRAS", "Presiona muy rápido para romper los frascos.", {"ico": "jeringa", "toca": "toque", "fin": "vidrio"}],
	"valvula": ["hd", "GIRA LA VÁLVULA", "Mantén presionado sin pasarte: quédate en la zona verde.", {"ico": "engrane", "zw": 0.18, "fin": "valvula"}],
	"jaula": ["lk", "ABRE LA JAULA", "Fuerza la cerradura: presiona en la zona verde.", {"need": 2, "ico": "jaula", "v": 1.0, "bien": "trinquete", "mal": "fallo", "fin": "puerta"}],
	"panel": ["tm", "PUENTEA EL PANEL", "Conecta los cables: presiona en la zona verde.", {"need": 3, "ico": "rayo", "v": 1.25, "mal": "fallo", "fin": "rele"}],
}

var main: Node
var auto: bool = false          # la autoprueba gana al instante
var seen: Dictionary = {}       # cuáles se pidieron (para la autoprueba)
var active: bool = false
var id: String = ""
var kind: String = ""
var detalle: String = ""        # lo que decía el cartel, para saber de qué color es el candado
var op: Dictionary = {}
var t: float = 0.0
var p: float = 0.0
var n: int = 0
var need: int = 3
var x: float = 0.0
var dir: float = 1.0
var v: float = 1.1
var z: float = 0.5
var zw: float = 0.2
var zw0: float = 0.2
var hold: bool = false
var inz: bool = false
var shake: float = 0.0
var flash: float = 0.0
var res: float = 0.0
var ok: bool = false
var tick_t: float = 0.0
var win: Callable
var root: ColorRect
var vp3: SubViewport
var escena: MiniEscena
var canvas: Control
var title_lbl: Label
var help_lbl: Label
var close_btn: Button
var sounds: Dictionary = {}
var _foto: TextureRect
var _tapa: ColorRect            # negro que se aclara cuando la escena está lista
var _velo: ColorRect            # y el que se aclara al volver al juego
var _sangre: TextureRect
var _cartel: PanelContainer
var _ico: TextureRect
var _cerca: String = ""         # minijuego que ya se está cargando porque el jugador está al lado
var _pide: PackedStringArray = []
var _sobra: PackedStringArray = []
var _listos: Array = []
var _mira_t: float = 0.0
var _lejos: float = 0.0
var _cuadros: int = 0
var _tecla_t: float = 9.0       # hace cuánto se presionó
var _cajas: Dictionary = {}
var _nube: AudioStreamPlayer    # el vapor que se repite

func setup(m: Node) -> void:
	main = m
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = ColorRect.new()
	root.color = Color(0, 0, 0)
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.gui_input.connect(_mouse)
	root.visible = false
	add_child(root)
	vp3 = SubViewport.new()
	vp3.own_world_3d = true
	vp3.gui_disable_input = true
	vp3.msaa_3d = Viewport.MSAA_2X
	vp3.positional_shadow_atlas_size = 2048
	vp3.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(vp3)
	_foto = TextureRect.new()
	_foto.texture = vp3.get_texture()
	_foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_foto.stretch_mode = TextureRect.STRETCH_SCALE
	_lleno(_foto)
	# esquinas oscuras, como mirando de cerca con poca luz
	var g := GradientTexture2D.new()
	g.width = 256
	g.height = 144
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.02, 0.95)
	g.gradient = Gradient.new()
	g.gradient.offsets = PackedFloat32Array([0.0, 0.52, 1.0])
	g.gradient.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.10), Color(0.01, 0, 0, 0.86)])
	var som := TextureRect.new()
	som.texture = g
	som.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_lleno(som)
	_tapa = ColorRect.new()
	_tapa.color = Color.BLACK
	_lleno(_tapa)
	_sangre = TextureRect.new()
	_sangre.texture = Ui.img("borde_sangre")
	_sangre.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sangre.modulate.a = 0.0
	_lleno(_sangre)
	canvas = Control.new()
	canvas.draw.connect(_pinta)
	_lleno(canvas)
	_cartel = Ui.panel(root, Ui.cinta(false, Vector2(100, 12), Color(1, 1, 1, 0.94)))
	var pila: VBoxContainer = Ui.pila(_cartel, -2)
	var f: HBoxContainer = Ui.fila(pila, 14, BoxContainer.ALIGNMENT_CENTER)
	_ico = Ui.ver_icono(f, "candado", 48)
	title_lbl = Ui.contorno(Ui.texto(f, "", 36, Ui.HUESO, "titulo", HORIZONTAL_ALIGNMENT_CENTER), 5)
	help_lbl = Ui.contorno(Ui.texto(pila, "", 23 if main.touch_on else 18, Color(0.86, 0.79, 0.69), "texto", HORIZONTAL_ALIGNMENT_CENTER), 4)
	close_btn = Button.new()
	close_btn.icon = Ui.icono("equis")
	close_btn.expand_icon = true
	close_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.tooltip_text = "Dejarlo (Esc)"
	for e in ["normal", "hover", "pressed", "disabled", "focus"]:
		close_btn.add_theme_stylebox_override(e, Ui.caja("placa_chica", Vector2(14, 14), Vector2(9, 9), Color(1.25, 1.0, 0.95) if e == "hover" else Color.WHITE))
	close_btn.pressed.connect(close.bind(false))
	root.add_child(close_btn)
	_velo = ColorRect.new()
	_velo.color = Color(0, 0, 0, 0)
	_velo.visible = false
	_velo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_velo)
	_cajas = {"marco": Ui.caja("aguja", Vector2(40, 14)), "cinta": Ui.cinta(false, Vector2(0, 0), Color(1, 1, 1, 0.92)), "vidrio": Ui.img("vidrio"), "manometro": Ui.img("manometro")}

func _lleno(c: Control) -> void:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(c)

func start(cual: String, on_win: Callable, cartel: String = "") -> void:
	if active:
		return
	seen[cual] = true
	if auto:
		on_win.call()
		return
	var g: Array = GAMES[cual]
	id = cual
	op = g[3]
	active = true
	kind = g[0]
	win = on_win
	detalle = cartel
	need = int(op.get("need", 3))
	v = float(op.get("v", 1.1))
	zw0 = float(op.get("zw", 0.2))
	t = 0.0
	p = 0.0
	n = 0
	x = 0.0
	dir = 1.0
	hold = false
	inz = false
	shake = 0.0
	flash = 0.0
	res = 0.0
	ok = false
	_tecla_t = 9.0
	_cuadros = 0
	_zone()
	title_lbl.text = g[1]
	_ico.texture = Ui.icono(op.ico)
	help_lbl.text = g[2]
	_tapa.color.a = 1.0
	_sangre.modulate.a = 0.0
	root.visible = true
	_layout()
	_acerca(id)
	get_viewport().disable_3d = true       # el juego está quieto detrás: no hace falta dibujarlo
	main.pausa(true)
	if not main.selftest:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	snd(420, 0.08, 0.03)
	if id == "valvula":
		_nube = suena("vapor", -9.0)

func close(won: bool) -> void:
	if not active:
		return
	active = false
	hold = false
	root.visible = false
	if escena != null:
		escena.queue_free()
		escena = null
	vp3.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_suelta_todo()
	if is_instance_valid(_nube):
		_nube.queue_free()
	get_viewport().disable_3d = false
	main.pausa(false)
	main._e_down = true    # que la tecla E todavía apretada no vuelva a usar nada
	if not main.selftest:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		_velo.color.a = 1.0
		_velo.visible = true
		create_tween().tween_property(_velo, "color:a", 0.0, 0.35).finished.connect(_velo.hide)
	var f: Callable = win
	win = Callable()
	if won:
		main.progress.add_minigame()
		if f.is_valid():
			f.call()

# ---------------------------------------------------------------- carga de las piezas
## Empieza a leer las piezas de un minijuego sin detener el juego.
func _acerca(cual: String) -> void:
	if cual == _cerca:
		return
	_suelta_todo()
	_cerca = cual
	for a in MiniEscena.archivos(cual):
		if ResourceLoader.load_threaded_request(a) == OK:
			_pide.append(a)

func _suelta_todo() -> void:
	_sobra.append_array(_pide)
	_pide.clear()
	_listos.clear()
	_cerca = ""

func _leido(lista: PackedStringArray, guarda: bool) -> bool:
	while not lista.is_empty():
		var e: int = ResourceLoader.load_threaded_get_status(lista[0])
		if e == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return false
		if e == ResourceLoader.THREAD_LOAD_LOADED:
			var r: Resource = ResourceLoader.load_threaded_get(lista[0])
			if guarda:
				_listos.append(r)
		lista.remove_at(0)
	return true

# mientras se camina: si lo que hay al lado abre un minijuego, se va cargando
func _espia(dt: float) -> void:
	_mira_t -= dt
	if not _sobra.is_empty():
		_leido(_sobra, false)
	if _cerca != "":
		_leido(_pide, true)
	if _mira_t > 0.0 or auto:
		return
	_mira_t = 0.25
	var cual: String = "" if main.cur_tip.is_empty() else main._minigame_for(main.cur_tip)
	if cual != "":
		_lejos = 0.0
		_acerca(cual)
	elif _cerca != "":
		_lejos += 0.25
		if _lejos > 6.0:
			_suelta_todo()

# ---------------------------------------------------------------- reglas
func snd(f: float, dur: float, vol: float) -> void:
	var key: String = "%.0f_%.2f_%.3f" % [f, dur, vol]
	if not sounds.has(key):
		sounds[key] = Synth.saw(f, dur, vol)
	_toca(sounds[key], 0.0, 1.0)

func suena(cual: String, db: float = 0.0, tono: float = 1.0) -> AudioStreamPlayer:
	if cual == "":
		return null
	return _toca(load("res://audio/sfx/mini_%s.wav" % cual), db, tono)

func _toca(que: AudioStream, db: float, tono: float) -> AudioStreamPlayer:
	var s := AudioStreamPlayer.new()
	s.stream = que
	s.bus = "Efectos"
	s.volume_db = db
	s.pitch_scale = tono
	s.finished.connect(s.queue_free)
	add_child(s)
	s.play()
	return s

func _zone() -> void:
	z = 0.18 + randf() * 0.64
	zw = maxf(0.09, zw0 * (1.0 - n * 0.12))

func _solved() -> void:
	res = FINAL
	ok = true
	hold = false
	suena(op.get("fin", ""))
	snd(700, 0.1, 0.04)
	snd(1050, 0.14, 0.035)
	Mando.vibra(0.5, 0.9, 0.28)
	if is_instance_valid(_nube):
		create_tween().tween_property(_nube, "volume_db", -50.0, 0.5)

func press() -> void:
	if not active or res > 0.0:
		return
	_tecla_t = 0.0
	var bien: bool = true
	if kind == "hd":
		hold = true
	elif kind == "ms":
		p = minf(1.0, p + 0.075)
		shake = 0.09
		Mando.vibra(0.35, 0.10, 0.06)
		suena(op.toca, 0.0, randf_range(0.88, 1.14))
		if p >= 1.0:
			_solved()
	elif absf(x - z) <= zw / 2.0:
		n += 1
		flash = 0.3
		Mando.vibra(0.3, 0.3, 0.10)
		snd(880 + n * 170, 0.08, 0.04)
		suena(op.get("bien", ""), 0.0, 0.94 + n * 0.05)
		if n >= need:
			_solved()
		else:
			v *= 1.12
			_zone()
	else:
		bien = false
		shake = 0.32
		Mando.vibra(0.0, 0.8, 0.22)
		n = maxi(0, n - 1)
		snd(90, 0.18, 0.05)
		suena(op.get("mal", ""), -2.0)
		_zone()
	if escena != null:
		escena.toque(bien)

func release() -> void:
	hold = false

func update(dt: float) -> void:
	t += dt
	shake = maxf(0.0, shake - dt)
	flash = maxf(0.0, flash - dt)
	if res > 0.0:
		res -= dt
		if res <= 0.0:
			close(true)
		return
	if kind == "tm" or kind == "lk":
		x += v * dt * dir
		if x > 1.0:
			x = 1.0
			dir = -1.0
		if x < 0.0:
			x = 0.0
			dir = 1.0
	elif kind == "ms":
		p = maxf(0.0, p - dt * 0.2)
	else:
		x = clampf(x + (0.95 if hold else -0.75) * dt, 0.0, 1.0)
		z = 0.55 + sin(t * 1.3) * 0.2 + sin(t * 0.53) * 0.08
		inz = absf(x - z) < zw / 2.0
		p = clampf(p + (dt / 2.4 if inz else -dt * 0.3), 0.0, 1.0)
		tick_t -= dt
		if hold and tick_t <= 0.0:
			tick_t = 0.10
			Mando.vibra(0.22 if inz else 0.05, 0.0, 0.09)
			suena("trinquete", -5.0 if inz else -12.0, 1.05 + p * 0.25 if inz else 0.72)
		if is_instance_valid(_nube):
			_nube.volume_db = linear_to_db(maxf(0.02, (1.0 - p) * (0.14 + 0.45 * x)))
			if not _nube.playing:
				_nube.play()
		if p >= 1.0:
			_solved()

func _process(delta: float) -> void:
	if not active:
		_espia(delta)
		return
	_tecla_t += delta
	if not _sobra.is_empty():
		_leido(_sobra, false)
	if escena == null and _leido(_pide, true):
		vp3.size = _pixeles()
		escena = MiniEscena.new()
		vp3.add_child(escena)
		escena.arma(self, id)
		vp3.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	if escena != null:
		_cuadros += 1
		if _cuadros > 2:                   # los primeros cuadros preparan los materiales
			_tapa.color.a = maxf(0.0, _tapa.color.a - delta * 4.5)
	update(minf(0.1, delta))
	if active:
		_layout()
		canvas.queue_redraw()

# tamaño de la imagen 3D: el de la ventana, con un tope para que los equipos modestos la muevan bien
func _pixeles() -> Vector2i:
	var s: Vector2 = Vector2(get_window().size)
	var tope: float = 700000.0 if main.touch_on else 1050000.0
	var k: float = minf(1.0, sqrt(tope / maxf(1.0, s.x * s.y)))
	return Vector2i(maxi(64, int(s.x * k)), maxi(64, int(s.y * k)))

func _unhandled_input(ev: InputEvent) -> void:
	if not active or not (ev is InputEventKey):
		return
	var k: int = ev.physical_keycode
	if k == KEY_ESCAPE:
		if ev.pressed and not ev.echo:
			close(false)
	elif k in [KEY_SPACE, KEY_E, KEY_ENTER, KEY_KP_ENTER]:
		if not ev.pressed:
			release()
		elif not ev.echo:
			press()
	else:
		return
	get_viewport().set_input_as_handled()

func _mouse(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed:
			press()
		else:
			release()

# ---------------------------------------------------------------- medidores
func _escala() -> float:
	return clampf(root.size.y / (630.0 if main.touch_on else 720.0), 0.80, 1.2)       # en el celular todo un poco más grande

func _layout() -> void:
	var s: Vector2 = root.size
	var k: float = _escala()
	_cartel.reset_size()
	_cartel.scale = Vector2(k, k)
	_cartel.position = Vector2((s.x - _cartel.size.x * k) / 2.0, 4.0 * k)
	close_btn.size = Vector2(58, 58)
	close_btn.position = Vector2(s.x - 58.0 - 22.0, 20.0)
	_sangre.modulate.a = 0.0 if kind == "ms" else shake / 0.32 * 0.95

func _pinta() -> void:
	var s: Vector2 = canvas.size
	var k: float = _escala()
	# franjas oscuras para que se lea lo de arriba y lo de abajo
	_franja(0.0, 170.0 * k, 0.80, 0.0)
	_franja(s.y - 190.0 * k, s.y, 0.0, 0.80)
	var d := Vector2(sin(t * 93.0), cos(t * 81.0) * 0.5) * shake * (26.0 if kind != "ms" else 34.0)
	if ok:
		_listo(Vector2(s.x - 230.0 * k, s.y * 0.53) if kind == "hd" else Vector2(s.x / 2.0, s.y - 78.0 * k), k)
	elif kind == "hd":
		_presion(Vector2(s.x - 222.0 * k, s.y * 0.53), k)
	else:
		var r := Rect2(Vector2(s.x / 2.0 - 340.0 * k, s.y - 138.0 * k) + d, Vector2(680, 64) * k)
		if kind == "ms":
			_fuerza(r, k)
		else:
			_aguja(r, k)

func _franja(y0: float, y1: float, a0: float, a1: float) -> void:
	var w: float = canvas.size.x
	canvas.draw_polygon(PackedVector2Array([Vector2(0, y0), Vector2(w, y0), Vector2(w, y1), Vector2(0, y1)]), PackedColorArray([Color(0, 0, 0, a0), Color(0, 0, 0, a0), Color(0, 0, 0, a1), Color(0, 0, 0, a1)]))

func _degrade(r: Rect2, arriba: Color, abajo: Color) -> void:
	canvas.draw_polygon(PackedVector2Array([r.position, r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y)]), PackedColorArray([arriba, arriba, abajo, abajo]))

func _lados(r: Rect2, izq: Color, der: Color) -> void:
	canvas.draw_polygon(PackedVector2Array([r.position, r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y)]), PackedColorArray([izq, der, der, izq]))

func _escribe(que: String, at: Vector2, lado: float, col: Color, fuente: String = "fuerte", borde: int = 5) -> void:
	var f: Font = Ui.letra(fuente)
	var fs: int = int(lado)
	var an: float = f.get_string_size(que, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var o: Vector2 = at + Vector2(-an / 2.0, fs * 0.35)
	if borde > 0:
		canvas.draw_string_outline(f, o, que, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, borde, Color(0.03, 0.01, 0.01, 0.85))
	canvas.draw_string(f, o, que, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

## Hueco del marco: fondo hundido con rayitas de medida. Devuelve la parte útil.
func _hueco(r: Rect2, k: float) -> Rect2:
	var q := Rect2(r.position + Vector2(26, 12) * k, r.size - Vector2(52, 24) * k)
	_degrade(q, Color(0.015, 0.010, 0.008, 0.94), Color(0.11, 0.075, 0.06, 0.94))
	for i in range(1, 40):
		var px: float = q.position.x + q.size.x * i / 40.0
		var h: float = (12.0 if i % 10 == 0 else (8.0 if i % 5 == 0 else 5.0)) * k
		canvas.draw_line(Vector2(px, q.end.y - h), Vector2(px, q.end.y), Color(Ui.HUESO, 0.34 if i % 5 == 0 else 0.18), 1.0)
	return q

func _marco(r: Rect2, q: Rect2, k: float) -> void:
	canvas.draw_texture_rect(_cajas.vidrio, q, false, Color(1, 1, 1, 0.55))
	canvas.draw_set_transform(r.position, 0.0, Vector2(k, k))
	canvas.draw_style_box(_cajas.marco, Rect2(Vector2.ZERO, r.size / k))
	canvas.draw_set_transform(Vector2.ZERO)

func _aguja(r: Rect2, k: float) -> void:
	var q: Rect2 = _hueco(r, k)
	var cerca: float = 1.0 if absf(x - z) <= zw / 2.0 else 0.0
	var br: float = 0.80 + 0.10 * sin(t * 5.0) + 0.20 * cerca
	var g := Rect2(q.position.x + (z - zw / 2.0) * q.size.x, q.position.y, zw * q.size.x, q.size.y)
	var h: float = 26.0 * k
	_lados(Rect2(g.position.x - h, g.position.y, h, g.size.y), Color(ZONA, 0.0), Color(ZONA, 0.30 * br))
	_lados(Rect2(g.end.x, g.position.y, h, g.size.y), Color(ZONA, 0.30 * br), Color(ZONA, 0.0))
	var m := Rect2(g.position, Vector2(g.size.x, g.size.y * 0.45))
	_degrade(m, Color(0.60, 1.0, 0.55) * br, Color(0.20, 0.80, 0.26) * br)
	_degrade(Rect2(m.position + Vector2(0, m.size.y), Vector2(g.size.x, g.size.y - m.size.y)), Color(0.13, 0.62, 0.18) * br, Color(0.05, 0.34, 0.09) * br)
	for px in [g.position.x, g.end.x]:
		canvas.draw_line(Vector2(px, g.position.y), Vector2(px, g.end.y), Color(0.85, 1.0, 0.80, 0.9), 2.0 * k)
	if flash > 0.0:
		canvas.draw_rect(q, Color(0.75, 1.0, 0.75, flash / 0.3 * 0.55))
	# estela de la aguja
	var nx: float = q.position.x + x * q.size.x
	var es: float = v * dir * 0.075 * q.size.x
	var a := Rect2(nx - es, q.position.y, es, q.size.y) if es > 0.0 else Rect2(nx, q.position.y, -es, q.size.y)
	var c0 := Color(1.0, 0.62, 0.30, 0.0)
	var c1 := Color(1.0, 0.62, 0.30, 0.42)
	a = a.intersection(q)
	if a.size.x > 0.5:
		_lados(a, c0 if es > 0.0 else c1, c1 if es > 0.0 else c0)
	_marco(r, q, k)
	# aguja: varilla con una punta roja a cada lado
	var y0: float = r.position.y - 5.0 * k
	var y1: float = r.end.y + 5.0 * k
	for cap in [[Vector2(3, 4) * k, Color(0, 0, 0, 0.5), Color(0, 0, 0, 0.5)], [Vector2.ZERO, CREMA, Ui.ROJO]]:
		var o: Vector2 = cap[0]
		canvas.draw_rect(Rect2(nx - 2.5 * k + o.x, y0 + o.y, 5.0 * k, y1 - y0), cap[1])
		for lado in [[y0, -1.0], [y1, 1.0]]:
			var b: float = lado[0] + o.y
			var s: float = lado[1]
			canvas.draw_colored_polygon(PackedVector2Array([Vector2(nx + o.x, b - s * 9.0 * k), Vector2(nx + o.x - 11.0 * k, b + s * 5.0 * k), Vector2(nx + o.x - 7.0 * k, b + s * 13.0 * k), Vector2(nx + o.x + 7.0 * k, b + s * 13.0 * k), Vector2(nx + o.x + 11.0 * k, b + s * 5.0 * k)]), cap[2])
	canvas.draw_line(Vector2(nx - 1.0 * k, y0), Vector2(nx - 1.0 * k, y1), Color(1, 1, 1, 0.7), 1.0)
	# focos de aciertos y la tecla
	var y: float = r.end.y + 42.0 * k
	var ancho: float = need * 38.0 * k
	for i in range(need):
		_piloto(Vector2(r.get_center().x - ancho / 2.0 + (i + 0.5) * 38.0 * k, y), 11.0 * k, i < n, flash / 0.3 if i == n - 1 else 0.0)
	_boton(Vector2(r.position.x + (54.0 if main.hud.con_dedos() or Mando.activo else 92.0) * k, y), k, "en la zona verde")

## Foquito de tablero.
func _piloto(at: Vector2, r: float, prendido: bool, golpe: float = 0.0) -> void:
	if prendido:
		var l: float = r * (3.0 + golpe * 2.2)
		canvas.draw_texture_rect(MiniEscena.bolita(), Rect2(at - Vector2(l, l), Vector2(l, l) * 2.0), false, Color(ZONA, 0.75))
	canvas.draw_circle(at + Vector2(0, r * 0.18), r * 1.32, Color(0, 0, 0, 0.55))
	canvas.draw_circle(at, r * 1.25, Color(0.42, 0.37, 0.33))
	canvas.draw_circle(at, r * 1.02, Color(0.10, 0.08, 0.07))
	canvas.draw_circle(at, r * 0.90, Color(0.20, 0.86, 0.30) if prendido else Color(0.16, 0.10, 0.09))
	canvas.draw_circle(at - Vector2(r * 0.18, r * 0.22), r * 0.52, Color(0.72, 1.0, 0.70, 0.8) if prendido else Color(0.32, 0.22, 0.19, 0.6))
	canvas.draw_circle(at - Vector2(r * 0.30, r * 0.36), r * 0.17, Color(1, 1, 1, 0.9 if prendido else 0.35))

## Tecla (o mano, en el celular) que se hunde al presionar, con su frase al lado.
func _boton(at: Vector2, k: float, frase: String, bota: bool = false) -> void:
	var baja: float = 1.0 if hold else maxf(0.0, 1.0 - _tecla_t / 0.12)
	if bota:
		baja = maxf(baja, 0.5 + 0.5 * sin(t * 26.0))
	var f: Font = Ui.letra("texto")
	var fs: int = int((22.0 if main.touch_on else 17.0) * k)          # pantalla chica: letra más grande
	var an: float
	if main.hud.con_dedos():
		var l: float = (40.0 - 5.0 * baja) * k
		canvas.draw_texture_rect(Ui.icono("mano"), Rect2(at - Vector2(l, l) / 2.0 + Vector2(0, 3.0 * baja), Vector2(l, l)), false)
		an = 26.0 * k
	else:
		var alto: float = 36.0 * k
		Ui.pinta_tecla(canvas, "Espacio", at + Vector2(0, 3.0 * baja * k), alto)
		if baja > 0.05:
			if Mando.activo:
				canvas.draw_circle(at + Vector2(0, 3.0 * baja * k), alto * 0.46, Color(0, 0, 0, 0.35 * baja))
			else:
				var w: float = Ui.ancho_tecla("Espacio", alto)
				canvas.draw_rect(Rect2(at.x - w / 2.0 + 3.0, at.y - alto / 2.0 + 3.0 + 3.0 * baja * k, w - 6.0, alto - 6.0), Color(0, 0, 0, 0.22 * baja))
		an = (30.0 if Mando.activo else 50.0) * k
	if frase != "":
		var o: Vector2 = at + Vector2(an, fs * 0.35)
		canvas.draw_string_outline(f, o, frase, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0.03, 0.01, 0.01, 0.85))
		canvas.draw_string(f, o, frase, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Ui.HUESO)

func _fuerza(r: Rect2, k: float) -> void:
	var q: Rect2 = _hueco(r, k)
	if p > 0.002:
		var a := Rect2(q.position, Vector2(q.size.x * p, q.size.y))
		var punta: Color = Color(0.86, 0.12, 0.06).lerp(Color(1.0, 0.72, 0.20), p)
		_lados(a, Color(0.38, 0.03, 0.02), punta)
		_degrade(Rect2(a.position, Vector2(a.size.x, a.size.y * 0.42)), Color(1, 1, 1, 0.26), Color(1, 1, 1, 0.04))
		_degrade(Rect2(a.position + Vector2(0, a.size.y * 0.6), Vector2(a.size.x, a.size.y * 0.4)), Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.34))
		var h: float = minf((18.0 + 34.0 * shake / 0.09) * k, q.end.x - a.end.x)
		if h > 1.0:
			_lados(Rect2(a.end.x, a.position.y, h, a.size.y), Color(punta, 0.65), Color(punta, 0.0))
		canvas.draw_rect(Rect2(a.end.x - 3.0 * k, a.position.y, 3.0 * k, a.size.y), Color(1.0, 0.95, 0.75, 0.95))
	_marco(r, q, k)
	var y: float = r.end.y + 40.0 * k
	_boton(Vector2(r.get_center().x - 92.0 * k, y), k, "", true)
	var gr: float = 25.0 * k * (1.0 + 0.10 * shake / 0.09)
	_escribe("¡MÁS RÁPIDO!" if p < 0.72 else "¡YA CASI!", Vector2(r.get_center().x + 62.0 * k, y), gr, Ui.ORO.lerp(Color(1.0, 0.45, 0.2), 0.5 + 0.5 * sin(t * 12.0)), "titulo", 6)

func _presion(c: Vector2, k: float) -> void:
	var ang := func(val: float) -> float: return PI * 0.8 + val * PI * 1.4
	var R: float = 130.0 * k
	# anillo de avance
	canvas.draw_circle(c + Vector2(3, 6) * k, R + 21.0 * k, Color(0, 0, 0, 0.45))
	canvas.draw_arc(c, R + 11.0 * k, 0, TAU, 72, Color(0.07, 0.05, 0.045, 0.95), 17.0 * k, true)
	canvas.draw_arc(c, R + 11.0 * k, 0, TAU, 72, Color(0.30, 0.24, 0.20, 0.5), 1.5, true)
	if p > 0.004:
		var fin: float = -PI / 2 + p * TAU
		for i in range(3):
			canvas.draw_arc(c, R + 11.0 * k, -PI / 2, fin, 72, Color(ZONA, 0.16 if inz else 0.07), (17.0 + 7.0 * i) * k, true)
		canvas.draw_arc(c, R + 11.0 * k, -PI / 2, fin, 72, ZONA if inz else Color(0.20, 0.55, 0.24), 11.0 * k, true)
	canvas.draw_texture_rect(_cajas.manometro, Rect2(c - Vector2(R, R), Vector2(R, R) * 2.0), false)
	# escala: rayas, zona verde que se mueve y zona roja
	var r0: float = 84.0 * k
	canvas.draw_arc(c, r0, ang.call(0.0), ang.call(1.0), 60, Color(0.20, 0.13, 0.09, 0.30), 19.0 * k, true)
	canvas.draw_arc(c, r0, ang.call(0.90), ang.call(1.0), 16, Color(0.78, 0.13, 0.08), 19.0 * k, true)
	canvas.draw_arc(c, r0, ang.call(z - zw / 2.0), ang.call(z + zw / 2.0), 24, Color(0.10, 0.70, 0.20) if inz else Color(0.12, 0.50, 0.18), 19.0 * k, true)
	for q in [z - zw / 2.0, z + zw / 2.0]:
		var u := Vector2.from_angle(ang.call(q))
		canvas.draw_line(c + u * (r0 - 10.0 * k), c + u * (r0 + 10.0 * k), Color(0.02, 0.22, 0.05), 2.0 * k, true)
	var fu: Font = Ui.letra("fuerte")
	for i in range(41):
		var u2 := Vector2.from_angle(ang.call(i / 40.0))
		var largo: float = (15.0 if i % 8 == 0 else (10.0 if i % 4 == 0 else 6.0)) * k
		canvas.draw_line(c + u2 * (r0 + 11.0 * k - largo), c + u2 * (r0 + 11.0 * k), Color(Ui.TINTA, 0.9), (2.2 if i % 8 == 0 else 1.2) * k, true)
		if i % 8 == 0:
			var tx: String = str(i / 4)
			var fs: int = int(15.0 * k)
			var an: float = fu.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			canvas.draw_string(fu, c + u2 * 59.0 * k + Vector2(-an / 2.0, fs * 0.36), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Ui.TINTA)
	_escribe("PRESIÓN", c + Vector2(0, 44) * k, 12.0 * k, Color(Ui.TINTA, 0.85), "maquina", 0)
	_escribe("%d%%" % int(round(p * 100.0)), c + Vector2(0, 74) * k, 25.0 * k, Color(0.07, 0.40, 0.13) if inz else Ui.TINTA, "titulo", 0)
	# aguja con su sombra
	var te: float = 0.010 * sin(t * 70.0) if hold else 0.0
	var dv := Vector2.from_angle(ang.call(x) + te)
	var no: Vector2 = dv.orthogonal()
	for cap in [[Vector2(3, 5) * k, Color(0, 0, 0, 0.30)], [Vector2.ZERO, Color(0.62, 0.07, 0.04)]]:
		var o: Vector2 = c + cap[0]
		canvas.draw_colored_polygon(PackedVector2Array([o - dv * 26.0 * k + no * 5.0 * k, o + dv * 88.0 * k + no * 0.8 * k, o + dv * 88.0 * k - no * 0.8 * k, o - dv * 26.0 * k - no * 5.0 * k]), cap[1])
	canvas.draw_circle(c, 11.0 * k, Color(0.16, 0.12, 0.10))
	canvas.draw_circle(c - Vector2(2, 2) * k, 7.0 * k, Color(0.46, 0.38, 0.32))
	canvas.draw_circle(c - Vector2(3, 3) * k, 2.6 * k, Color(0.9, 0.85, 0.78))
	# reflejo del vidrio
	canvas.draw_arc(c, 98.0 * k, PI * 1.12, PI * 1.55, 30, Color(1, 1, 1, 0.22), 7.0 * k, true)
	_boton(c + Vector2(-84 if main.touch_on else -62, 184) * k, k, "suelta un poco" if x > z + zw * 0.5 else ("¡sostenla!" if inz else "mantén presionado"))

func _listo(c: Vector2, k: float) -> void:
	var u: float = FINAL - res
	var e: float = 1.0 + 0.9 * pow(1.0 - clampf(u / 0.16, 0.0, 1.0), 2.0)
	var a: float = clampf(u / 0.10, 0.0, 1.0)
	var brillo: float = pow(1.0 - clampf(u / 0.45, 0.0, 1.0), 2.0)
	if brillo > 0.01:
		canvas.draw_rect(Rect2(Vector2.ZERO, canvas.size), Color(0.45, 1.0, 0.50, 0.16 * brillo))
	canvas.draw_set_transform(c, 0.0, Vector2(k, k))
	canvas.draw_style_box(_cajas.cinta, Rect2(-240, -50, 480, 100))
	canvas.draw_set_transform(c, 0.0, Vector2(k, k) * e)
	var f: Font = Ui.letra("titulo")
	var an: float = f.get_string_size("¡LISTO!", HORIZONTAL_ALIGNMENT_LEFT, -1, 58).x
	var o := Vector2(-an / 2.0 + 34.0, 21.0)
	canvas.draw_texture_rect(Ui.icono("hecho"), Rect2(-an / 2.0 - 38.0, -32.0, 64, 64), false, Color(1, 1, 1, a))
	canvas.draw_string_outline(f, o, "¡LISTO!", HORIZONTAL_ALIGNMENT_LEFT, -1, 58, 8, Color(0.02, 0.05, 0.02, 0.9 * a))
	canvas.draw_string(f, o, "¡LISTO!", HORIZONTAL_ALIGNMENT_LEFT, -1, 58, Color(Ui.VERDE.lerp(Color.WHITE, brillo), a))
	canvas.draw_set_transform(Vector2.ZERO)

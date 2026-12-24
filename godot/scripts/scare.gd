extends CanvasLayer
## Sustos a pantalla completa: el demonio de los cuadros y el del rincón secreto.

const FINAL_LINES := ["El Carnicero dejó de responder.", "", "ERROR 0xPAJ3R0: demasiado tiempo mirando a las monas chinas.", "Se borró todo tu progreso: logros, notas y contadores.", "Modo pajero activado: etiqueta \"PAJERO\" y más dificultad.", "", "Cerrando el juego..."]

var main: Node
var view: Control
var mode: String = ""
var t: float = 0.0
var frames: Array = []
var red: Texture2D
var painting: Texture2D
var posters: Array = []
var done: Callable
var active: bool = false
var cue: int = 0
var players: Array = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	view = Control.new()
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	view.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	view.draw.connect(_paint)
	view.visible = false
	add_child(view)
	for i in range(4):
		frames.append(load("res://arte/susto%d.png" % i))
	red = load("res://arte/susto_rojo.png")

func sound(name_: String, db: float = 0.0) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = load("res://audio/susto/%s.wav" % name_)
	p.bus = "Efectos"
	p.volume_db = db
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()

func _start(m: String, after: Callable) -> void:
	mode = m
	t = 0.0
	cue = 0
	done = after
	active = true
	view.visible = true
	main.pausa(true)
	Mando.vibra(1.0, 1.0, 0.9)

func paint_scare(cursed: Texture2D, after: Callable) -> void:
	painting = cursed
	_start("cuadro", after)
	sound("grito_cuadro")

func room_scare(imgs: Array, after: Callable) -> void:
	posters = imgs
	_start("rincon", after)
	sound("grito_rincon")

func _end() -> void:
	active = false
	mode = ""
	view.visible = false
	main.pausa(false)
	done.call()

func _process(delta: float) -> void:
	if not active:
		return
	t += delta
	if mode == "cuadro":
		if t >= 1.75:
			_end()
			return
	else:
		if cue == 0 and t >= 2.5:
			cue = 1
			sound("susurro", 6.0)
		if cue == 1 and t >= 3.3:
			cue = 2
			sound("grito_rincon", 3.0)
		if cue == 2 and t >= 4.9:
			cue = 3
			sound("tartamudeo")
		if t >= 9.2:
			_end()
			return
	view.queue_redraw()

func _ease_out(a: float) -> float:
	a = clampf(a, 0.0, 1.0)
	return 1.0 - (1.0 - a) * (1.0 - a)

func _img(tex: Texture2D, center: Vector2, size: Vector2, rot: float, col: Color = Color.WHITE) -> void:
	view.draw_set_transform(center, rot, Vector2.ONE)
	view.draw_texture_rect(tex, Rect2(-size / 2.0, size), false, col)
	view.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _fill(col: Color) -> void:
	view.draw_rect(Rect2(Vector2.ZERO, view.size), col)

func _scan(alpha: float) -> void:
	var off: int = int(t * 400.0) % 4
	for y in range(off, int(view.size.y), 4):
		view.draw_rect(Rect2(0, y, view.size.x, 1), Color(0, 0, 0, alpha))

func _paint() -> void:
	var W: float = view.size.x
	var H: float = view.size.y
	var mid := Vector2(W / 2.0, H / 2.0)
	_fill(Color.BLACK)
	if mode == "cuadro":
		var fuerte: bool = Ajustes.v.destellos
		var pulse: float = 0.5 + 0.5 * sin(t * 38.0) if fuerte else 0.5
		_fill(Color(0.5, 0.0, 0.0, 0.18 + 0.15 * pulse))
		if t < 0.09:
			var s: float = H / 320.0 * (0.75 + t / 0.09 * 1.7)
			_img(painting, mid, Vector2(256, 320) * s, randf_range(-0.03, 0.03))
			if fuerte:
				_fill(Color(1.0, 0.9, 0.86, (1.0 - t / 0.09) * 0.45))
			return
		var sh: float = maxf(0.18, 1.0 - (t - 0.09) / 1.15) if t < 1.25 else 0.0
		var fi: int = 0 if t < 0.15 else (1 if t < 0.21 else (2 if int(t * 22.0) % 2 == 1 else 3))
		if t > 1.25:
			fi = 2
		var z: float
		if t < 0.24:
			z = 0.55 + _ease_out((t - 0.09) / 0.15) * 0.82
		elif t < 1.25:
			z = 1.37 + (t - 0.24) * 0.2 + sin(t * 90.0) * 0.015
		else:
			z = 1.57 + _ease_out((t - 1.25) / 0.2) * 2.8
		var side: float = H * z * 1.1
		var at: Vector2 = mid + Vector2(randf_range(-1, 1) * W, randf_range(-1, 1) * H) * 0.035 * sh
		var rot: float = randf_range(-0.05, 0.05) * sh
		_img(frames[fi], at, Vector2(side, side), rot)
		if fi >= 2:
			_img(red, at + Vector2(W * 0.013 * (1.0 + sh), 0), Vector2(side, side), rot, Color(1, 1, 1, 0.3))
		if t < 0.14 and fuerte:
			_fill(Color(1.0, 0.94, 0.9, 0.8))
		elif t < 1.25 and fuerte and randf() < 0.12:
			_fill(Color(0.8, 0, 0, 0.35))
		_scan(0.28)
		if t > 1.3:
			_fill(Color(0, 0, 0, minf(1.0, (t - 1.3) / 0.18)))
		if t > 1.48:
			var a: float = maxf(0.0, 1.0 - (t - 1.48) / 0.27)
			for sx in [-1, 1]:
				view.draw_circle(Vector2(W / 2.0 + sx * H * 0.11, H * 0.43), H * 0.012, Color(1.0, 0.16, 0.08, a))
		return
	# rincón secreto
	var font: Font = ThemeDB.fallback_font
	if t >= 5.55:
		var fs: int = maxi(13, int(H * 0.034))
		for i in range(FINAL_LINES.size()):
			view.draw_string(font, Vector2(W * 0.07, H * 0.28 + i * fs * 1.6), FINAL_LINES[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.85, 0.85, 0.85))
		return
	if t >= 2.4 and t < 3.3:
		if t > 2.85:
			view.draw_string(font, Vector2(0, H / 2.0), "ella ya te vio", HORIZONTAL_ALIGNMENT_CENTER, W, int(H * 0.06), Color(0.65, 0, 0, minf(1.0, (t - 2.85) * 1.6)))
		return
	var second: bool = t >= 3.3
	var tex: Texture2D = posters[1 if second else 0]
	_fill(Color(0.16, 0, 0) if Ajustes.v.destellos and int(t * 16.0) % 2 == 0 else Color.BLACK)
	var u: float = (t - 3.3) * 1.7 if second else t
	var jit := Vector2(randf_range(-0.5, 0.5) * W, randf_range(-0.5, 0.5) * H) * 0.05
	var zoom: float = 1.5 + u * 0.9 if second else 1.02 + _ease_out(t / 0.18) * 0.12 + u * 0.55
	var ts: Vector2 = tex.get_size()
	var k: float = minf(W / ts.x, H / ts.y) * (zoom + sin(t * 60.0) * 0.03)
	var rot2: float = randf_range(-0.04, 0.04)
	_img(tex, mid + jit, ts * k, rot2)
	_img(tex, mid + jit + Vector2(W * 0.012, 0), ts * k, rot2, Color(1, 0.2, 0.2, 0.35))
	_fill(Color(0.35, 0, 0, 0.3 + (0.3 if Ajustes.v.destellos and randf() < 0.3 else 0.0)))
	_scan(0.25)
	if t >= 4.9:
		for i in range(40):
			view.draw_rect(Rect2(randf_range(-80, W), randf() * H, randf_range(60, W * 0.7), randf_range(3, 40)), Color(randf() * 0.5, 0, 0, 0.8))

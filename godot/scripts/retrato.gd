class_name Retrato
extends Control
## El que escribió la nota, en caricatura: se asoma por detrás de la hoja, casi transparente, la sostiene con los dedos y la lee moviendo
## la boca con la voz (data/bocas_notas.json, que se hace con herramientas/bocas.py). Las notas sin voz las lee para adentro.
## Los dibujos son de autores.gd. Se rehacen doce veces por segundo, como en los dibujos animados, y en otro hilo para no frenar el juego.
## Se apaga en Ajustes, Imagen.

const CUADRO := 1.0 / 12.0
const ZONA := Rect2(-330, -372, 660, 802)       # lo que ocupa la figura, en medidas de dibujo
const TIRA := 176.0                             # al costado de la figura, en la misma imagen, va la mano
const MANO := Rect2(-98, -108, 146, 226)
const EN_TIRA := Vector2(104, 124)              # dónde está la mano dentro de esa tira
const CUELLO := Vector2(0, 226)
const OPACO := 0.40
const CIERRE := [0.5, 1.0, 1.0, 0.45]           # un parpadeo, cuadro por cuadro
const OJOS := [0.6, 1.25, 1.0, 1.1, 0.95, 0.45, -0.12, 0.0]          # y un susto
## Cómo se mueve cada uno: gira (cuánto ladea la cabeza), va (qué tan rápido), tiembla (de nervios), si (dice que sí con la cabeza),
## tic (cada cuántos segundos le salta un músculo) y moscas.
const GENIO := {
	"capataz": {"gira": 0.045, "va": 0.8, "tic": 5.0, "moscas": 3},
	"gerente": {"gira": 0.030, "va": 0.6, "tic": 7.0, "moscas": 2},
	"contador": {"gira": 0.055, "va": 1.5, "tiembla": 2.6, "tic": 1.7, "moscas": 1},
	"seguridad": {"gira": 0.018, "va": 0.5, "tic": 3.4},
	"mantenimiento": {"gira": 0.050, "va": 0.9, "tic": 2.6, "moscas": 3},
	"secretario": {"gira": 0.040, "va": 1.2, "si": 9.0, "tic": 2.2, "moscas": 1},
	"operario": {"gira": 0.040, "va": 0.55, "tic": 6.0, "moscas": 1},
	"escritor": {"gira": 0.026, "va": 0.45, "tiembla": 1.2, "tic": 3.0},
	"rebelde": {"gira": 0.050, "va": 1.0, "tic": 4.0, "moscas": 2},
}

static var _bocas: Dictionary = {}

var main: Node
var dedos: Control                              # la mano: va por delante de la hoja
var quien: String = ""
var hechos: int = 0                             # dibujos mostrados desde que se abrió la nota
var tardo: float = 0.0                          # milisegundos que costó el último
var abre: float = 0.0
var _habla: bool = false                       # todavía le queda algo por leer
var _vp: SubViewport
var _fig: Node2D
var _torso: Node2D
var _cara: Node2D
var _palma: Node2D
var _este := Autores.new()                      # el dibujo que se ve
var _otro := Autores.new()                      # y el que se está haciendo
var _pose: Dictionary
var _tarea: int = -1
var _cuenta: int = 0
var _t: float = 0.0
var _toca: float = 0.0
var _sale: float = 0.0                          # lo que le queda para irse
var _voz: Array = []
var _calla: float = 0.0                         # sin voz: hasta cuándo mueve los labios
var _k: float = 1.0
var _lugar := Vector2.ZERO
var _borde := Vector2.ZERO                      # el punto de la hoja que agarra la mano
var _azar := RandomNumberGenerator.new()
var _mira := Vector2.ZERO
var _fija := Vector2.ZERO
var _raton := Vector2.ZERO
var _movio: float = -9.0
var _reloj := {}                                # cuándo toca cada cosa: mirar, pestaña, tic, traga, tambor

func setup(m: Node, delante: Control) -> void:
	main = m
	dedos = delante
	process_mode = Node.PROCESS_MODE_ALWAYS
	_azar.randomize()
	var junta := CanvasItemMaterial.new()
	junta.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	material = junta
	dedos.material = junta
	dedos.draw.connect(_pinta_mano)
	_vp = SubViewport.new()
	_vp.disable_3d = true
	_vp.transparent_bg = true
	_vp.gui_disable_input = true
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_vp.size = Vector2i(4, 4)
	_vp.size_2d_override = Vector2i(int(TIRA + ZONA.size.x), int(ZONA.size.y))
	_vp.size_2d_override_stretch = true
	add_child(_vp)
	_fig = Node2D.new()
	_fig.position = Vector2(TIRA, 0) - ZONA.position
	_vp.add_child(_fig)
	_torso = _hoja(_fig, func(n): _este.cuerpo.pinta(n))
	_cara = _hoja(_fig, func(n):
		_este.cabeza.pinta(n)
		_este.frente.pinta(n))
	_palma = _hoja(_vp, func(n): _este.mano.pinta(n))
	_palma.position = EN_TIRA
	visible = false
	dedos.visible = false

func _hoja(padre: Node, dibuja: Callable) -> Node2D:
	var n := Node2D.new()
	n.draw.connect(func(): dibuja.call(n.get_canvas_item()))
	padre.add_child(n)
	return n

func _exit_tree() -> void:
	_espera()

func _espera() -> void:
	if _tarea >= 0:
		WorkerThreadPool.wait_for_task_completion(_tarea)
		_tarea = -1

# ---------------------------------------------------------------- entra y sale
## Las bocas de todas las voces de audio/voces (también las usa frases.gd).
static func bocas() -> Dictionary:
	if _bocas.is_empty():
		_bocas = JSON.parse_string(FileAccess.get_file_as_string("res://data/bocas_notas.json"))
	return _bocas

## n: quién (Autores.TODOS). voz: la voz de la nota, "" si no tiene. largo: letras del texto, para saber cuánto tarda en leerla callado.
func muestra(n: String, voz: String = "", largo: int = 0) -> void:
	_espera()
	_corre(0.0)
	quien = n if Ajustes.v.caricaturas and GENIO.has(n) else ""
	visible = quien != ""
	dedos.visible = visible
	if not visible:
		return
	_voz = bocas().voces.get(voz, [])
	_calla = 0.6 + largo / 16.0 if _voz.is_empty() else 0.0
	_t = 0.0
	_toca = 0.0
	_sale = 0.0
	_cuenta = 0
	hechos = 0
	abre = 0.0
	_mira = Vector2(-0.8, 0.3)
	_fija = _mira
	_movio = -9.0
	_reloj = {"mira": 0.7, "pestana": _azar.randf_range(0.8, 2.0), "tic": _azar.randf_range(0.8, 2.0), "traga": _azar.randf_range(2.0, 4.0), "tambor": _azar.randf_range(1.5, 3.0),
		"guino": -1, "salta": 0, "pasa": -1, "golpea": 0.0, "baba": 0.2,
		"susto": _azar.randf_range(1.6, 3.0), "sale": -1, "globo": 0.0, "moja": 0}
	_ajusta()
	_calcula()

func esconde() -> void:
	if not visible:
		return
	_sale = 0.16
	dedos.visible = false

func _corre(x: float) -> void:
	main.hud.note_panel.set_meta("corrido", x)

## Dónde va la figura, y cuánto se corre la hoja para hacerle lugar.
func _ajusta() -> void:
	var s: Vector2 = get_viewport_rect().size
	var hoja: Control = main.hud.note_panel
	_k = s.y * 0.94 / ZONA.size.y
	var ancho: float = hoja.size.x * hoja.scale.x
	var alto: float = hoja.size.y * hoja.scale.y
	var orilla: float = main.touch.borde if main.touch != null else 0.0
	var der: float = minf((s.x + ancho) / 2.0, s.x - orilla - 525.0 * _k)
	der = maxf(12.0 + orilla, der - ancho) + ancho
	_lugar = Vector2(minf(s.x - orilla - 295.0 * _k, der + 230.0 * _k), s.y)
	_borde = Vector2(der - 6.0, s.y / 2.0 + clampf(alto * 0.14, 0.0, alto / 2.0 - 110.0 * _k))
	_corre(der - (s.x + ancho) / 2.0)
	if main.touch == null:                      # en el celular la acomoda Ui.encoge
		hoja.position.x = der - ancho
	var px: float = float(get_window().size.y) / s.y * _k * (1.0 if Ajustes.v.calidad == "baja" or Patata.activo else 1.3)
	var t := Vector2i(Vector2(_vp.size_2d_override) * clampf(px, 0.7, 1.7))
	if t != _vp.size:
		_vp.size = t

func _input(ev: InputEvent) -> void:
	if visible and ev is InputEventMouseMotion and main.touch == null:
		_raton = ev.position
		_movio = _t

func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	if _sale > 0.0:
		_sale -= delta
		if _sale <= 0.0:
			visible = false
		queue_redraw()
		return
	_ajusta()
	if _tarea >= 0 and WorkerThreadPool.is_task_completed(_tarea):
		_espera()
	if _tarea < 0 and _t >= _toca:
		_toca = maxf(_toca + CUADRO, _t - CUADRO * 0.5)
		_cambia()
		_calcula()
	queue_redraw()
	dedos.queue_redraw()

## Pone el dibujo nuevo en lugar del que se veía.
func _cambia() -> void:
	var x: Autores = _este
	_este = _otro
	_otro = x
	_torso.position = Vector2(0, _pose.cuerpo_y)
	_torso.scale = Vector2(_pose.pecho, 1.0)
	_cara.transform = Transform2D(_pose.rot, CUELLO + _pose.corre) * Transform2D(0.0, _pose.estira, 0.0, Vector2.ZERO).translated_local(-CUELLO)
	for n: Node2D in [_torso, _cara, _palma]:
		n.queue_redraw()
	_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	hechos += 1

func _calcula() -> void:
	_pose = _nueva_pose()
	_cuenta += 1
	_tarea = WorkerThreadPool.add_task(_trabaja.bind(_otro, quien, _pose, float((_cuenta >> 1) % 4), _cuenta % 6 < 3), true, "caricatura")

func _trabaja(a: Autores, n: String, p: Dictionary, fase: float, todo: bool) -> void:
	var antes: int = Time.get_ticks_usec()
	a.dibuja(n, p, fase, todo)
	tardo = (Time.get_ticks_usec() - antes) / 1000.0

# ---------------------------------------------------------------- qué cara pone
## Cuánto abre la boca y con qué forma (-1 redonda, 1 estirada).
func _boca() -> Vector2:
	var voz: AudioStreamPlayer = main.voice
	_habla = voz.playing or _t < maxf(0.5, _calla)
	if not _voz.is_empty():
		if voz.playing:
			var s: float = voz.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency() + CUADRO
			var i: int = clampi(int(s / float(_bocas.paso)), 0, _voz[0].length() - 2)
			var a: float = maxf(_voz[0].unicode_at(i), _voz[0].unicode_at(i + 1)) - 97.0
			return Vector2(a / 25.0, (_voz[1].unicode_at(i) - 101.0) / 4.0)
	elif _t < _calla:
		return Vector2(0.44 * maxf(0.0, sin(_t * 13.0)) * (0.6 + 0.4 * sin(_t * 2.9)), sin(_t * 5.3))
	var m: float = fposmod(_t, 7.0)               # terminó: cada tanto mastica
	return Vector2(0.18 * maxf(0.0, sin(m * 8.0)) if m < 1.5 else 0.0, -0.7)

func _pasado(que: String, desde: float, hasta: float) -> bool:
	if _t < _reloj[que]:
		return false
	_reloj[que] = _t + _azar.randf_range(desde, hasta)
	return true

func _nueva_pose() -> Dictionary:
	var g: Dictionary = GENIO[quien]
	var p: Dictionary = Caricatura.pose()
	var t: float = _t + CUADRO
	var b: Vector2 = _boca()
	abre = lerpf(abre, b.x, 0.85 if b.x > abre else 0.62)
	p.t = t
	p.abre = abre
	p.forma = b.y
	# ojos: siguen al ratón si se mueve; si no, miran al que lee, a la hoja o a cualquier lado
	if _t - _movio < 2.2:
		var cara: Vector2 = _lugar + Vector2(0, -470.0 * _k)
		_fija = ((_raton - cara) / Vector2(420, 260)).limit_length(1.0)
	elif _pasado("mira", 0.5, 2.4):
		var r: float = _azar.randf()
		_fija = Vector2(-0.12, 0.16) if r < 0.5 else (Vector2(-0.85, _azar.randf_range(-0.1, 0.6)) if r < 0.8 else Vector2(_azar.randf_range(-1, 1), _azar.randf_range(-0.7, 0.7)))
	_mira = _mira.lerp(_fija, 0.7)
	p.mira = _mira + Vector2(_azar.randf_range(-0.03, 0.03), _azar.randf_range(-0.03, 0.03))
	if _reloj.guino < 0 and _pasado("pestana", 1.2, 4.2):
		_reloj.guino = 0
	if _reloj.guino >= 0:                       # un ojo va siempre un poco atrasado
		var i: int = _reloj.guino
		p.cierra = [CIERRE[i] if i < CIERRE.size() else 0.0, CIERRE[i - 1] if i > 0 else 0.0]
		_reloj.guino = i + 1 if i < CIERRE.size() else -1
	if _pasado("tic", g.tic * 0.6, g.tic * 1.5):
		_reloj.salta = 3
	p.tic = 1.0 if _reloj.salta > 0 else 0.0
	_reloj.salta = maxi(0, _reloj.salta - 1)
	if _reloj.pasa < 0 and _pasado("traga", 3.0, 6.5):
		_reloj.pasa = 0
	if _reloj.pasa >= 0:
		p.traga = sin(PI * _reloj.pasa / 6.0)
		_reloj.pasa = _reloj.pasa + 1 if _reloj.pasa < 6 else -1
	if _pasado("tambor", 3.0, 7.0):
		_reloj.golpea = _t + _azar.randf_range(0.8, 1.5)
	p.tamborilea = 1.0 if _t < _reloj.golpea else 0.0
	_reloj.baba = _reloj.baba + 0.012 + 0.02 * abre if _reloj.baba < 1.15 else 0.0
	p.baba = minf(1.0, _reloj.baba)
	if _reloj.sale < 0 and _pasado("susto", 3.0, 7.0):
		_reloj.sale = 0
	if _reloj.sale >= 0:                        # los ojos se le salen de golpe y vuelven rebotando
		p.sale = OJOS[_reloj.sale]
		_reloj.sale = _reloj.sale + 1 if _reloj.sale < OJOS.size() - 1 else -1
		if p.sale > 0.5:
			p.cierra = [0.0, 0.0]
	if _habla:
		_reloj.globo = 0.0
	else:                                       # callado: el moco se infla al respirar hasta que revienta, solo o por un tic
		_reloj.globo += 0.026 + 0.032 * sin(t * 2.6)
		if _reloj.globo > 1.0 or (p.tic > 0.0 and _reloj.globo > 0.35):
			_reloj.globo = -0.25
			_reloj.moja = 4
			_reloj.salta = 2
			_reloj.sale = 0
	p.globo = maxf(0.0, _reloj.globo)
	p.salpica = _reloj.moja / 4.0
	_reloj.moja = maxi(0, _reloj.moja - 1)
	p.ceja = clampf(abre * 0.9 + 0.35 * sin(t * 0.9) + p.tic * 0.5 + p.sale, -0.4, 1.3)
	p.moscas = g.get("moscas", 0)
	# y cómo mueve la cabeza y el cuerpo
	var va: float = g.va
	var te: float = g.get("tiembla", 0.0)
	p.rot = 1.25 * g.gira * (sin(t * va) + 0.5 * sin(t * va * 2.3 + 1.0)) + 0.045 * (abre - 0.4) * sin(t * 1.9) + 0.07 * p.tic * signf(sin(t * 3.0))
	p.corre = Vector2(6.0 * sin(t * va * 0.7) + _azar.randf_range(-te, te), 3.0 * sin(t * 1.7) + 4.0 - 17.0 * abre - 8.0 * p.sale + g.get("si", 0.0) * absf(sin(t * 3.1)) + _azar.randf_range(-te, te))
	p.estira = Vector2(1.0 - 0.022 * abre + 0.012, 1.0 + 0.030 * abre - 0.012)          # se estira al gritar y se aplasta al cerrar
	p.cuerpo_y = 3.0 * sin(t * 1.7 + 0.7)
	p.pecho = 1.0 + 0.010 * sin(t * 1.7 + 0.7)
	return p

# ---------------------------------------------------------------- a la pantalla
## Un pedazo de la imagen, en filas que ondulan apenas, como una aparición.
func _tiras(donde: RID, de: Rect2, a: Rect2, alfa: float, pierde: float, onda: float) -> void:
	if hechos == 0 or alfa <= 0.0:
		return
	const FILAS := 14
	var p := PackedVector2Array()
	var u := PackedVector2Array()
	var c := PackedColorArray()
	var i := PackedInt32Array()
	var total := Vector2(_vp.size_2d_override)
	for j in range(FILAS + 1):
		var v: float = float(j) / FILAS
		var x: float = onda * (1.0 - v) * (sin(_t * 1.7 + v * 5.0) + 0.5 * sin(_t * 2.9 - v * 9.0))
		var f: float = alfa * (1.0 - smoothstep(pierde, 1.0, v))          # abajo se deshace
		for l: float in [0.0, 1.0]:
			p.append(a.position + a.size * Vector2(l, v) + Vector2(x, 0))
			u.append((de.position + de.size * Vector2(l, v)) / total)
			c.append(Color(f, f, f, f))
		if j < FILAS:
			var o: int = j * 2
			i.append_array([o, o + 1, o + 2, o + 1, o + 3, o + 2])
	RenderingServer.canvas_item_add_triangle_array(donde, i, p, c, u, PackedInt32Array(), PackedFloat32Array(), _vp.get_texture().get_rid())

func _alfa() -> float:
	var a: float = smoothstep(0.0, 0.5, _t) * (OPACO + 0.06 * abre)
	return a * maxf(0.0, _sale) / 0.16 if _sale > 0.0 else a

func _draw() -> void:
	var e: float = clampf(_t / 0.6, 0.0, 1.0)
	var entra: float = pow(1.0 - e, 3.0) - 0.10 * sin(PI * e) * e          # sube de golpe, se pasa un poco y vuelve
	var de := Rect2(Vector2(TIRA, 0), ZONA.size)
	_tiras(get_canvas_item(), de, Rect2(_lugar + Vector2(ZONA.position.x, -ZONA.size.y) * _k + Vector2(90, 260) * _k * entra, ZONA.size * _k), _alfa(), 0.80, 3.0)

func _pinta_mano() -> void:
	var e: float = clampf((_t - 0.12) / 0.4, 0.0, 1.0)
	var at: Vector2 = _borde + Vector2(60.0 * pow(1.0 - e, 3.0), 2.0 * sin(_t * 1.7)) * _k
	_tiras(dedos.get_canvas_item(), Rect2(EN_TIRA + MANO.position, MANO.size), Rect2(at + MANO.position * _k, MANO.size * _k), minf(0.62, _alfa() * 1.5), 0.99, 0.0)

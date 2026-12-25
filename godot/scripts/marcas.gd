class_name Marcas
extends Control
## Lo que piensa cada enemigo, dibujado sobre su cabeza: «?» que se va encendiendo mientras duda, «!» al descubrirte y «?» ámbar
## mientras te busca. Solo en la historia, y solo sobre los que tienes a la vista.

const HASTA := 18.0
const SUSTO := 0.9                 # cuánto dura el «!»

var main: Node
var _de: Dictionary = {}           # enemigo: {ve, alerta, susto, k, busca}
var _reloj: float = 0.0
var _letra: Font

func setup(m: Node) -> void:
	main = m
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_letra = Ui.letra("titulo")

func avanza(delta: float) -> void:
	if main.endless.on or main.cine.active or main.player.dead:
		if not _de.is_empty():
			_de.clear()
			queue_redraw()
		return
	_reloj -= delta
	var mira: bool = _reloj <= 0.0
	if mira:
		_reloj = 0.12
	var habia: bool = not _de.is_empty()
	for e in main.enemies:
		var duda: bool = e.sospecha > 0.12 or e.paseo == 1
		if e.dead or not e.visible or e.has_method("foto_jefe") or not (e.alert or duda) or e.global_position.distance_squared_to(main.player.global_position) > HASTA * HASTA:
			_de.erase(e)
			continue
		if not _de.has(e):
			_de[e] = {"ve": false, "alerta": false, "susto": 0.0, "k": 0.0, "busca": false}
			_reloj = 0.0
		var q: Dictionary = _de[e]
		if mira:
			q.ve = main.has_los(main.player.cam.global_position, e.global_position + Vector3(0, 1.6, 0))
		if e.alert and not q.alerta and e.lo_ve:
			q.susto = SUSTO
		q.alerta = e.alert
		q.busca = e.alert and not e.lo_ve and not e.espera
		q.susto = maxf(0.0, q.susto - delta)
		q.k = move_toward(q.k, clampf(e.sospecha, 0.0, 1.0) if not e.alert else 1.0, delta * 4.0)
	for e in _de.keys():
		if not is_instance_valid(e) or not main.enemies.has(e):
			_de.erase(e)
	if habia or not _de.is_empty():
		queue_redraw()

func _draw() -> void:
	var c: Camera3D = main.player.cam
	for e in _de:
		var q: Dictionary = _de[e]
		var at: Vector3 = e.global_position + Vector3(0, 2.12 * e.model.scale.y, 0)
		if not q.ve or c.is_position_behind(at):
			continue
		var d: float = c.global_position.distance_to(at)
		var a: float = clampf((HASTA - d) / 3.0, 0.0, 1.0)
		var tam: int = int(clampf(210.0 / maxf(d, 1.0), 22.0, 54.0))
		var p: Vector2 = c.unproject_position(at)
		if q.susto > 0.0:
			var salto: float = 1.0 + 0.5 * maxf(0.0, q.susto - SUSTO + 0.18) / 0.18
			_signo(p, "!", int(tam * 1.25 * salto), Color(1.0, 0.20, 0.10, a * minf(1.0, q.susto / 0.3)), 1.0)
		elif q.busca:
			_signo(p, "?", tam, Color(1.0, 0.66, 0.16, a * (0.65 + 0.35 * sin(Time.get_ticks_msec() * 0.008))), 1.0)
		elif not e.alert:
			_signo(p, "?", tam, Color(1.0, 0.88, 0.55, a), maxf(q.k, 0.15))

## lleno = cuánto se enciende, de 0 a 1.
func _signo(p: Vector2, t: String, tam: int, col: Color, lleno: float) -> void:
	var w: float = _letra.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	var en := Vector2(p.x - w / 2.0, p.y)
	draw_string_outline(_letra, en, t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, maxi(4, tam / 5), Color(0.03, 0.01, 0.01, 0.85 * col.a))
	draw_string(_letra, en, t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Color(col.r, col.g, col.b, col.a * (0.30 + 0.70 * lleno)))

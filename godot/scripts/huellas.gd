class_name Huellas
extends Node3D
## Lo que dejan en el piso las pieles de la tienda (ver pieles.gd): escarcha que crece y se derrite, brasas, baba, sangre, purpurina...
## Cada jugador tiene su rueda de pisadas, guardadas de a TRAMO en una malla: así cada malla ocupa poco lugar y la alumbran las luces de ahí.

const TRAMO := 8
const TRAMOS := 11
const VUELTA := 64.0                 # el reloj da la vuelta: la tarjeta gráfica guarda la hora de cada pisada con poca precisión
const PASO := 0.74                   # metros entre pisadas
const ALTO := 0.014                  # sobre el piso
# piel: [clase en arte/huella.gdshader, segundos que dura, medio lado del dibujo en metros]
const CLASES := {"hielo": [0, 12.0, 0.50], "carbon": [1, 8.0, 0.25], "zombi": [2, 12.0, 0.27], "sangre": [3, 14.0, 0.25],
	"oro": [4, 9.0, 0.30], "neon": [5, 5.0, 0.36], "fantasma": [6, 4.5, 0.46]}

static var _malla: PlaneMesh
var reloj: float = 0.0
var _mat: ShaderMaterial
var _de: Dictionary = {}             # jugador: {at, lado, quieto, extra, n, tramos}
var _vivas: Array = []               # [tramo, cuál, hora en que se borra, número], de la más vieja a la más nueva

static func material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://arte/huella.gdshader")
	m.set_shader_parameter("dibujo", load("res://arte/huella.png"))
	m.render_priority = 1
	return m

static func malla() -> PlaneMesh:
	if _malla == null:
		_malla = PlaneMesh.new()
		_malla.size = Vector2(2, 2)
	return _malla

func _init() -> void:
	_mat = material()

## Avisa por dónde va un jugador; aquí se decide cuándo pisa. `pisa`: está parado en un piso parejo.
func anda(quien: int, piel: String, at: Vector3, yaw: float, pisa: bool, delta: float) -> void:
	if not CLASES.has(piel):
		return
	if not _de.has(quien):
		_de[quien] = {"at": Vector3.INF, "lado": 1.0, "quieto": 0.0, "extra": 0, "n": 0, "tramos": []}
	var q: Dictionary = _de[quien]
	if not pisa:
		return
	var lejos: float = Vector2(at.x - q.at.x, at.z - q.at.z).length() if q.at.is_finite() else INF
	if lejos >= PASO or absf(at.y - q.at.y) > 0.3:
		q.lado = -q.lado
		q.quieto = 0.0
		q.extra = 0
		q.at = at
		_pon(q, piel, at + Vector3(cos(yaw), 0, -sin(yaw)) * 0.10 * q.lado, yaw + randf_range(-0.10, 0.10) - 0.10 * q.lado, 1.0)
		return
	# parado en un lugar, lo de alrededor sigue creciendo
	q.quieto += delta
	if q.extra < 6 and q.quieto > 0.7 + 0.55 * q.extra and piel in ["hielo", "zombi", "fantasma"]:
		q.extra += 1
		var a: float = q.extra * 2.4 + yaw
		_pon(q, piel, at + Vector3(cos(a), 0, sin(a)) * (0.16 + 0.055 * q.extra), a, 1.15)

func _pon(q: Dictionary, piel: String, at: Vector3, giro: float, k: float) -> void:
	var c: Array = CLASES[piel]
	var i: int = q.n % TRAMO
	var cual: int = (q.n / TRAMO) % TRAMOS
	q.n += 1
	if q.tramos.size() <= cual:
		var nueva := MultiMeshInstance3D.new()
		nueva.multimesh = MultiMesh.new()
		nueva.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		nueva.multimesh.use_custom_data = true
		nueva.multimesh.mesh = malla()
		nueva.multimesh.instance_count = TRAMO
		nueva.material_override = _mat
		nueva.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		nueva.visibility_range_end = 26.0
		add_child(nueva)
		q.tramos.append({"mm": nueva, "s": PackedInt32Array()})
		q.tramos[cual].s.resize(TRAMO)
	var mm: MultiMeshInstance3D = q.tramos[cual].mm
	at.y += ALTO + 0.0004 * i
	if i == 0:                        # las que todavía no se usan esperan, sin tamaño, en el mismo lugar
		mm.position = at
		for j in range(TRAMO):
			mm.multimesh.set_instance_transform(j, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3.ZERO))
	mm.visible = true
	mm.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, giro).scaled(Vector3.ONE * c[2] * k), at - mm.position))
	mm.multimesh.set_instance_custom_data(i, Color(fmod(reloj, VUELTA), c[0], 0.25 if q.lado < 0.0 else 0.75, c[1]))
	q.tramos[cual].s[i] = q.n
	_vivas.append([q.tramos[cual], i, reloj + c[1], q.n])

func _process(delta: float) -> void:
	if _vivas.is_empty():
		return
	reloj += delta
	_mat.set_shader_parameter("reloj", fmod(reloj, VUELTA))
	while not _vivas.is_empty() and _vivas[0][2] < reloj:
		var v: Array = _vivas.pop_front()
		var mm: MultiMeshInstance3D = v[0].mm
		if v[0].s[v[1]] != v[3]:             # ya hay otra más nueva en su lugar
			continue
		mm.multimesh.set_instance_transform(v[1], Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), mm.multimesh.get_instance_transform(v[1]).origin))

## Se fue ese jugador, o se cambió de piel.
func olvida(quien: int) -> void:
	if _de.has(quien):
		for m in _de[quien].tramos:
			m.mm.queue_free()
		_vivas = _vivas.filter(func(v): return not v[0].mm.is_queued_for_deletion())
		_de.erase(quien)

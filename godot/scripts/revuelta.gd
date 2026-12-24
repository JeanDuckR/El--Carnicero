class_name Revuelta
extends RefCounted
## Lo que hace falta para llenar una calle de fuego y de gente en la escena poscréditos (noticias.gd): llamas, humo, multitud y tanques.
## Fuego y humo: herramientas/estructuras/fuego.py; hoja de la multitud: multitud.gd y multitud.py; tanque: rebelion.py (misma carpeta).

const DIBUJOS := ["s_fuego.png", "s_humo_c.png", "s_multitud_c.png", "s_ciudad_c.png"]
## bloques de la hoja de la multitud (el orden de multitud.gd)
const GRITAN := [0, 1, 2, 3, 4, 5, 6, 7, 23]
const CORREN := [8, 9, 10, 11, 12, 13]
const CERDOS := [14, 15, 16, 17, 18]
const CERDOS_CORREN := [19, 20, 21]
const SOLDADOS := [22]

static var _llama: ShaderMaterial
static var _gente: ShaderMaterial
static var _nube: StandardMaterial3D
static var _cartel: QuadMesh
static var _persona: QuadMesh

static func olvida() -> void:
	_llama = null
	_gente = null
	_nube = null
	_cartel = null
	_persona = null

static func _dibujo(n: String) -> Texture2D:
	return load(Est.DIR + n)

## Un rectángulo parado sobre su base.
static func _parado(ancho: float, alto: float, baja: float = 0.0) -> QuadMesh:
	var q := QuadMesh.new()
	q.size = Vector2(ancho, alto)
	q.center_offset = Vector3(0, alto * 0.5 - baja, 0)
	return q

# ---------------------------------------------------------------- fuego y humo
static func llama() -> ShaderMaterial:
	if _llama == null:
		_llama = ShaderMaterial.new()
		_llama.shader = load("res://scripts/fuego.gdshader")
		_llama.set_shader_parameter("tira", _dibujo("s_fuego.png"))
	return _llama

## Una llama de `alto` metros, parada en el origen del nodo.
static func fuego(alto: float, ancho: float = 0.667) -> MeshInstance3D:
	if _cartel == null:
		_cartel = _parado(1.0, 1.0, 0.03)
		_cartel.material = llama()
	var mi := MeshInstance3D.new()
	mi.mesh = _cartel
	mi.scale = Vector3(alto * ancho, alto, 1.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

static func nube() -> StandardMaterial3D:
	if _nube == null:
		_nube = Tipos.cartel(Color.WHITE, _dibujo("s_humo_c.png"), false)
		_nube.particles_anim_h_frames = 2
		_nube.particles_anim_v_frames = 2
	return _nube

# ---------------------------------------------------------------- multitud
static func gente() -> ShaderMaterial:
	if _gente == null:
		_gente = ShaderMaterial.new()
		_gente.shader = load("res://scripts/multitud.gdshader")
		_gente.set_shader_parameter("gente", _dibujo("s_multitud_c.png"))
	return _gente

## Muchas personas de fondo dentro de `zona` (medidas del padre). `bloques`: quiénes pueden ser; `hueco`: distancia mínima entre dos;
## `desfase`: cuánto se desordenan (cerca de 0 se mueven todos juntos).
static func multitud(cuantos: int, zona: AABB, bloques: Array, semilla: int, hueco: float = 0.55, vueltas: Vector2 = Vector2(1.0, 1.35), desfase: float = 1.0) -> MultiMeshInstance3D:
	if _persona == null:
		_persona = _parado(2.0, 3.0, 0.12)
		_persona.material = gente()
	var r := RandomNumberGenerator.new()
	r.seed = semilla
	var ps: Array = []
	for i in range(cuantos * 12):
		var p := Vector3(r.randf_range(zona.position.x, zona.end.x), zona.position.y, r.randf_range(zona.position.z, zona.end.z))
		if ps.all(func(q): return (q as Vector3).distance_squared_to(p) > hueco * hueco):
			ps.append(p)
			if ps.size() >= cuantos:
				break
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _persona
	mm.instance_count = ps.size()
	for i in range(ps.size()):
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * r.randf_range(0.92, 1.08)), ps[i]))
		mm.set_instance_custom_data(i, Color(float(bloques[r.randi() % bloques.size()]), r.randf() * desfase, r.randf_range(vueltas.x, vueltas.y), r.randf_range(0.62, 1.0)))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

# ---------------------------------------------------------------- tanque
class Tanque extends Node3D:
	const ANILLO := Vector3(0, 1.60, 0)             # donde gira la torre
	const MUNON := Vector3(0, 0.28, 1.02)           # donde sube y baja el cañón, medido desde el anillo
	const BOCA := 2.94
	var torre: Node3D
	var canon: Node3D
	var ruedas: Array = []                          # [nodo, radio]
	var oruga: BaseMaterial3D
	var ido: float = 0.0
	var culatazo: float = 0.0
	var fogonazo: float = 0.0
	var cabeceo: float = 0.0

	func _init() -> void:
		var m: Node3D = Est.pieza("nota_tanque")
		add_child(m)
		torre = Est.bisagra(m, "torre")
		torre.position = ANILLO
		canon = Est.bisagra(m, "canon")
		m.remove_child(canon)
		canon.position = MUNON
		torre.add_child(canon)
		var una: Node3D = Est.bisagra(m, "rueda")
		for z in [1.60, 0.80, 0.0, -0.80, -1.60, 2.30]:
			var n: Node3D = una if z == 1.60 else una.duplicate()
			if n != una:
				m.add_child(n)
			n.position = Vector3(0, 0.375 if z < 2.0 else 0.68, z)
			n.scale = Vector3.ONE * (1.0 if z < 2.0 else 0.9)
			ruedas.append([n, 0.33 if z < 2.0 else 0.30])
		var tr: Node3D = Est.bisagra(m, "tractora")
		tr.position = Vector3(0, 0.70, -2.30)
		ruedas.append([tr, 0.30])
		for mi in m.find_children("*s_oruga*", "MeshInstance3D", true, false):
			oruga = mi.get_active_material(0).duplicate()
			mi.material_override = oruga

	## Lo deja como si hubiera andado `metros` desde que se armó: ruedas y orugas acompañan.
	func anduvo(metros: float) -> void:
		ido = metros
		for r in ruedas:
			r[0].rotation.x = fposmod(metros / float(r[1]), TAU)
		oruga.uv1_offset.y = fposmod(metros / 0.60, 1.0)

	func apunta(giro: float, alza: float) -> void:
		torre.rotation.y = giro
		canon.rotation.x = -alza

	## Lugar de la boca del cañón en el mundo.
	func boca() -> Vector3:
		return canon.global_transform * Vector3(0, 0, BOCA)

	func dispara() -> void:
		culatazo = 1.0
		cabeceo = 1.0

	func _process(delta: float) -> void:
		culatazo = maxf(0.0, culatazo - delta * 1.9)
		cabeceo = maxf(0.0, cabeceo - delta * 1.1)
		canon.position = MUNON - canon.basis.z * 0.34 * pow(culatazo, 2.0) * smoothstep(1.0, 0.92, culatazo)
		var c: Node3D = get_child(0)
		c.rotation.x = -0.045 * sin(cabeceo * 9.0) * cabeceo * cabeceo + 0.004 * sin(ido * 9.0)

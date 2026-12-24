class_name Magia
extends Node3D
## Lo que se ve de las magias del Endless, de las explosiones y del fuego en el piso: bolas que arden, cristales, púas de roca, torbellinos,
## escarcha y tizne. Aquí no se decide ningún daño: eso lo hacen armory.gd, endless.gd y hazards.gd.
## Las imágenes (ruido.png y suelo_magia.png) las hace herramientas/arte/magia.py. Las medidas van en metros y segundos.

const RUIDO := "res://arte/ruido.png"
const SUELO := "res://arte/suelo_magia.png"
## elemento: [núcleo, borde, forma en arte/magia.gdshader, color de la luz]
const TONO := {
	"f": [Color(1.0, 0.86, 0.50), Color(1.0, 0.27, 0.03), 0, Color(1.0, 0.50, 0.18)],
	"h": [Color(0.86, 0.97, 1.0), Color(0.12, 0.42, 0.88), 1, Color(0.42, 0.74, 1.0)],
	"t": [Color(1.0, 0.80, 0.42), Color(0.46, 0.25, 0.06), 3, Color(1.0, 0.72, 0.36)],
	"a": [Color(0.80, 1.0, 0.93), Color(0.08, 0.50, 0.40), 2, Color(0.50, 1.0, 0.82)],
	"": [Color(1.0, 0.90, 0.70), Color(0.40, 0.32, 0.22), 3, Color(1.0, 0.90, 0.70)]}
enum {ESCARCHA, TIZNE, GRIETAS, ONDA, AVISO, FRANJA, ARO}      # las clases de arte/suelo_magia.gdshader

static var _hechas: Dictionary = {}      # mallas y materiales que se repiten

var main: Node
var menos: float = 1.0                   # en el celular van menos partículas
var _vivos: Array = []                   # lo que está pasando: {n: nodo, t: segundos que lleva, d: cuántos dura, p: función que lo mueve}
var _luces: Array = []                   # [luz, segundos que lleva, cuántos dura, fuerza]
var _turno: int = 0

func setup(m: Node) -> void:
	main = m
	if m.touch_on:
		menos = 0.6
	for i in range(1 if m.touch_on else 2):
		var l := OmniLight3D.new()
		l.visible = false
		l.omni_attenuation = 1.2
		add_child(l)
		_luces.append([l, 0.0, 0.0, 0.0])

# ================================================================ piezas
static func _una(k: String, f: Callable) -> Variant:
	if not _hechas.has(k):
		_hechas[k] = f.call()
	return _hechas[k]

static func _pone(padre: Node3D, malla: Mesh, m: Material, pos: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = malla
	mi.material_override = m
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(mi)
	return mi

static func _cuadro() -> Mesh:
	return _una("cuadro", func(): return QuadMesh.new())

static func _nuevo(shader: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://arte/%s.gdshader" % shader)
	m.set_shader_parameter("ruido", load(RUIDO))
	return m

static func _brasa(el: String, estela: bool, azar: float) -> ShaderMaterial:
	var m := _nuevo("magia")
	m.set_shader_parameter("nucleo", TONO[el][0])
	m.set_shader_parameter("borde", TONO[el][1])
	m.set_shader_parameter("forma", TONO[el][2])
	m.set_shader_parameter("estela", 1.0 if estela else 0.0)
	m.set_shader_parameter("azar", azar)
	return m

static func _energia(el: String, estela: bool) -> ShaderMaterial:
	var i: int = randi() % 3
	return _una("e_%s_%s_%d" % [el, estela, i], func(): return _brasa(el, estela, 0.17 + 0.31 * i))

static func _bola(padre: Node3D, el: String, lado: float, m: Material = null) -> MeshInstance3D:
	var b := _pone(padre, _cuadro(), m if m != null else _energia(el, false))
	b.scale = Vector3.ONE * lado
	b.custom_aabb = AABB(Vector3.ONE * -0.5, Vector3.ONE)
	return b

static func _estela(padre: Node3D, el: String, ancho: float, largo: float) -> MeshInstance3D:
	var b := _pone(padre, _cuadro(), _energia(el, true))
	b.scale = Vector3(ancho, 1.0, largo)
	b.custom_aabb = AABB(Vector3(-0.5, -0.5, 0.0), Vector3.ONE)
	return b

## Caras planas: [vértice, UV, color] de a tres.
static func _facetas(v: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0, v.size(), 3):
		var n: Vector3 = (v[i + 2][0] - v[i][0]).cross(v[i + 1][0] - v[i][0])
		if n.length_squared() < 0.0000001:
			continue
		n = n.normalized()
		for j in range(3):
			st.set_normal(n)
			st.set_color(v[i + j][2])
			st.set_uv(v[i + j][1])
			st.add_vertex(v[i + j][0])
	st.generate_tangents()
	return st.commit()

## Algo que sube en anillos hasta una punta. anillos: [altura, radio]; temblor: cuánto se corre cada punta de cada anillo.
static func _torre(semilla: int, lados: int, anillos: Array, temblor: float, chueca: float, sombra: float) -> ArrayMesh:
	var r := RandomNumberGenerator.new()
	r.seed = semilla
	var giro: Array = []
	for i in range(lados):
		giro.append(TAU * (i + r.randf_range(-0.22, 0.22)) / lados)
	var p: Array = []
	for a in anillos:
		var fila: Array = []
		var corre := Vector3(r.randf_range(-1, 1), 0, r.randf_range(-1, 1)) * chueca * maxf(0.0, a[0])
		for i in range(lados):
			var q: float = a[1] * r.randf_range(1.0 - temblor, 1.0 + temblor)
			fila.append(Vector3(cos(giro[i]) * q, a[0] + r.randf_range(-0.5, 0.5) * temblor * 0.35, sin(giro[i]) * q) + corre)
		p.append(fila)
	var punta := Vector3(r.randf_range(-1, 1) * chueca, 1.0, r.randf_range(-1, 1) * chueca)
	var v: Array = []
	var pinta := func(q: Vector3, i: float, tono: float) -> Array:
		var c: float = tono * lerpf(sombra, 1.0, smoothstep(0.0, 0.45, q.y))
		return [q, Vector2(i * 1.6 / lados, q.y), Color(c, c, c)]
	for k in range(p.size()):
		for i in range(lados):
			var j: int = (i + 1) % lados
			var tono: float = r.randf_range(0.82, 1.12)
			var a0: Array = pinta.call(p[k][i], i, tono)
			var a1: Array = pinta.call(p[k][j], i + 1, tono)
			if k + 1 == p.size():
				v.append_array([a0, pinta.call(punta, i + 0.5, tono), a1])
			else:
				var b0: Array = pinta.call(p[k + 1][i], i, tono)
				var b1: Array = pinta.call(p[k + 1][j], i + 1, tono)
				v.append_array([a0, b0, a1, a1, b0, b1])
	return _facetas(v)

## Cristal de hielo: base en el piso, punta a 1 m, radio 1 (se estira al ponerlo).
static func _cristal(i: int) -> ArrayMesh:
	return _una("cristal%d" % i, func(): return _torre(31 + i, 6, [[-0.12, 0.80], [0.10, 1.0], [0.62, 0.90]], 0.16, 0.10, 0.7))

## Colmillo de roca, con las mismas medidas.
static func _roca(i: int) -> ArrayMesh:
	return _una("roca%d" % i, func(): return _torre(61 + i, 7, [[-0.15, 1.10], [0.10, 1.0], [0.36, 0.84], [0.62, 0.60], [0.83, 0.33]], 0.26, 0.22, 0.5))

static func _de_hielo() -> ShaderMaterial:
	return _una("de_hielo", func(): return _nuevo("cristal"))

static func _de_roca() -> Material:
	return _una("de_roca", func():
		var m := Tipos.orm(load(Est.DIR + "s_hormigon_c.jpg"), load(Est.DIR + "s_hormigon_n.png"), load(Est.DIR + "s_hormigon_o.jpg"))
		m.albedo_color = Color(1.30, 1.02, 0.76)
		return m)

static func _dir(abajo: float = -1.0) -> Vector3:
	return Vector3(randf_range(-1, 1), randf_range(abajo, 1), randf_range(-1, 1)).normalized()

# ================================================================ lo que está pasando
func _vive(n: Node, dura: float, paso: Callable = Callable()) -> void:
	_vivos.append({"n": n, "t": 0.0, "d": dura, "p": paso})
	if paso.is_valid():
		paso.call(0.0)

func _process(delta: float) -> void:
	for i in range(_vivos.size() - 1, -1, -1):
		var v: Dictionary = _vivos[i]
		v.t += delta
		if v.t >= v.d:
			v.n.queue_free()
			_vivos.remove_at(i)
		elif v.p.is_valid():
			v.p.call(v.t)
	for q in _luces:
		if q[0].visible:
			q[1] += delta
			var k: float = 1.0 - q[1] / q[2]
			q[0].visible = k > 0.0
			q[0].light_energy = q[3] * k * k

func limpia() -> void:
	for v in _vivos:
		v.n.queue_free()
	_vivos.clear()
	for q in _luces:
		q[0].visible = false

## Un golpe de luz que se apaga.
func luz(at: Vector3, c: Color, fuerza: float, alcance: float, dura: float) -> void:
	var q: Array = _luces[_turno]
	_turno = (_turno + 1) % _luces.size()
	q[0].position = at
	q[0].light_color = c
	q[0].omni_range = alcance
	q[0].light_energy = fuerza
	q[0].visible = true
	q[1] = 0.0
	q[2] = dura
	q[3] = fuerza

## Fogonazo del color de la magia: crece de golpe y se va.
func destello(at: Vector3, el: String, lado: float, dura: float, fuerza: float = 1.0, sigue: Callable = Callable()) -> void:
	var m := _brasa(el, false, randf())
	var b := _bola(self, el, lado, m)
	b.position = at
	_vive(b, dura, func(t: float):
		var k: float = t / dura
		if sigue.is_valid():
			b.position = sigue.call()
		b.scale = Vector3.ONE * lado * (0.35 + 0.65 * (1.0 - pow(1.0 - k, 3.0)))
		m.set_shader_parameter("fuerza", fuerza * (1.0 - k * k)))

## Muchas cosas chicas que salen disparadas a la vez. vel y talla: de cuánto a cuánto; hacia y abre: el cono por donde salen.
func chorro(at: Vector3, n: int, malla: Mesh, m: Material, vida: float, vel: Vector2, hacia: Vector3, abre: float, cae: float, talla: Vector2, colores: Array, radio: float = 0.05) -> void:
	var p := CPUParticles3D.new()
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = maxi(2, int(n * menos))
	p.lifetime = vida
	p.lifetime_randomness = 0.55
	p.mesh = malla
	p.material_override = m
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = radio
	p.direction = hacia
	p.spread = abre
	p.initial_velocity_min = vel.x
	p.initial_velocity_max = vel.y
	p.gravity = Vector3(0, -cae, 0)
	p.particle_flag_align_y = true
	p.scale_amount_min = talla.x
	p.scale_amount_max = talla.y
	p.scale_amount_curve = _una("se_va", func():
		var c := Curve.new()
		c.add_point(Vector2(0, 1))
		c.add_point(Vector2(0.55, 0.85))
		c.add_point(Vector2(1, 0))
		return c)
	var g := Gradient.new()
	g.offsets = PackedFloat32Array(range(colores.size()).map(func(i): return float(i) / maxf(1.0, colores.size() - 1.0)))
	g.colors = PackedColorArray(colores)
	p.color_ramp = g
	add_child(p)
	p.position = at
	p.emitting = true
	_vive(p, vida + 0.1)

## Rayita que se ve desde cualquier lado, para las chispas: dos tiras cruzadas a lo largo de su vuelo.
static func _rayita() -> Mesh:
	return _una("rayita", func():
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for lado in [Vector3(0.5, 0, 0), Vector3(0, 0, 0.5)]:
			for q in [[-1, 0], [1, 0], [1, 1], [-1, 0], [1, 1], [-1, 1]]:
				st.set_color(Color.WHITE)
				st.set_uv(Vector2(q[0] * 0.5 + 0.5, q[1]))
				st.add_vertex(lado * 0.09 * q[0] + Vector3(0, q[1] - 0.5, 0))
		return st.commit())

func _luminoso() -> Material:
	return _una("luminoso", func(): return Tipos.suma(Color.WHITE, main.hazards._glow_tex))

func chispas(at: Vector3, n: int, colores: Array, vel: Vector2 = Vector2(3.0, 8.0), hacia: Vector3 = Vector3.UP, abre: float = 85.0, vida: float = 0.5, talla: Vector2 = Vector2(0.10, 0.26)) -> void:
	chorro(at, n, _rayita(), _luminoso(), vida, vel, hacia, abre, 9.0, talla, colores)

const FUEGO_VIVO := [Color(1.0, 0.92, 0.65), Color(1.0, 0.55, 0.14), Color(0.8, 0.12, 0.01, 0.0)]
const FRIO_VIVO := [Color(1.0, 1.0, 1.0), Color(0.55, 0.85, 1.0), Color(0.12, 0.38, 0.80, 0.0)]
const AIRE_VIVO := [Color(0.9, 1.0, 0.96), Color(0.35, 0.80, 0.66), Color(0.05, 0.30, 0.24, 0.0)]

func _colores(el: String) -> Array:
	return {"f": FUEGO_VIVO, "h": FRIO_VIVO, "a": AIRE_VIVO}.get(el, [Color(1.0, 0.86, 0.55), Color(0.75, 0.45, 0.16), Color(0.3, 0.14, 0.03, 0.0)])

func _esquirlas(at: Vector3, n: int, vel: Vector2, hacia: Vector3, abre: float, talla: Vector2, radio: float = 0.05) -> void:
	chorro(at, n, _una("esquirla", func(): return _torre(91, 4, [[0.0, 0.10], [0.35, 0.16]], 0.2, 0.05, 1.0)), _de_hielo(), 0.75, vel, hacia, abre, 12.0, talla, [Color.WHITE, Color.WHITE], radio)

## Pedazos de piso: saltan, rebotan y se quedan un momento (hazards.gd).
func cascotes(at: Vector3, n: int, fuerza: float, hacia: Vector3 = Vector3.ZERO) -> void:
	var h: Node = main.hazards
	for i in range(int(n * menos)):
		var a: float = randf() * TAU
		var sp: float = randf_range(0.8, 2.6) * fuerza
		var chico: float = randf()
		h._bit(at + Vector3(cos(a), 0, sin(a)) * 0.12, Vector3(cos(a) * sp, randf_range(2.0, 5.2) * fuerza, sin(a) * sp) + hacia, 18.0, 1.1, lerpf(0.35, 1.5, chico * chico), _de_roca(), h._piedras[i % 3])
		h.bits[-1].n.rotation = h._rv(PI, -PI, PI)
		h.bits[-1]["gira"] = h._rv(9.0, -9.0, 9.0)

func _polvo(at: Vector3, n: int, corre: float, talla: float, c: Color, sube: float = 0.5) -> void:
	for i in range(int(ceil(n * menos))):
		var a: float = randf() * TAU
		main.hazards._nube(at + Vector3(cos(a), 0, sin(a)) * talla * 0.4, Vector3(cos(a) * corre, sube * randf(), sin(a) * corre), 0.0, randf_range(0.6, 1.1), talla * randf_range(0.75, 1.3), c)

## Una mancha en el piso que aparece y después se borra.
func calca(at: Vector3, clase: int, radio: float, dura: float) -> void:
	var m := _del_piso(clase, Color.WHITE)
	m.set_shader_parameter("dura", dura)
	var b := _pone(self, Huellas.malla(), m, Vector3(at.x, 0.014 + randf() * 0.006, at.z))
	b.rotation.y = randf() * TAU
	b.scale = Vector3(radio, 1.0, radio)
	_vive(b, dura, func(t: float): m.set_shader_parameter("edad", t))

static func _del_piso(clase: int, c: Color) -> ShaderMaterial:
	var m := _nuevo("suelo_magia")
	m.set_shader_parameter("dibujo", load(SUELO))
	m.set_shader_parameter("clase", clase)
	m.set_shader_parameter("color", c)
	m.render_priority = 1
	return m

## Marca de luz en el piso. AVISO: círculo que se llena (con `llena`) hasta que llega el golpe; FRANJA: por donde va a embestir; ARO: señala algo.
## medio: medio ancho y medio largo, en metros.
static func marca(clase: int, c: Color, medio: Vector2) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = Huellas.malla()
	mi.material_override = _una("aro_" + c.to_html(), func(): return _del_piso(ARO, c)) if clase == ARO else _del_piso(clase, c)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.scale = Vector3(medio.x, 1.0, medio.y)
	return mi

static func llena(mi: MeshInstance3D, cuanto: float) -> void:
	mi.material_override.set_shader_parameter("avance", cuanto)

## La onda de un golpe contra el piso, que corre hasta r metros.
func onda(at: Vector3, r: float, c: Color, dura: float) -> void:
	var b := marca(ONDA, c, Vector2.ONE)
	add_child(b)
	b.position = Vector3(at.x, 0.03, at.z)
	b.rotation.y = randf() * TAU
	b.material_override.set_shader_parameter("dura", dura)
	_vive(b, dura, func(t: float):
		var k: float = 0.09 + 0.91 * (1.0 - pow(1.0 - t / dura, 1.6))
		b.scale = Vector3(r * k, 1.0, r * k)
		b.material_override.set_shader_parameter("edad", t))

## Rayo entre dos puntos (se mueve con tiende).
func rayo(nucleo: Color, borde: Color) -> MeshInstance3D:
	var m := _brasa("f", true, 0.3)
	m.set_shader_parameter("nucleo", nucleo)
	m.set_shader_parameter("borde", borde)
	m.set_shader_parameter("forma", 4)
	var b := _pone(self, _cuadro(), m)
	b.custom_aabb = AABB(Vector3(-0.5, -0.5, 0.0), Vector3.ONE)
	return b

static func tiende(b: MeshInstance3D, a: Vector3, hasta: Vector3, ancho: float) -> void:
	var z: Vector3 = hasta - a
	var x: Vector3 = z.cross(Vector3.UP).normalized() * ancho
	b.global_transform = Transform3D(Basis(x, Vector3.UP, z), a)

## Cristales o rocas que brotan del piso y después se hunden. q: [lugar, hacia dónde apunta, alto, ancho, segundo en que sale].
func _brotan(malla: Mesh, m: Material, q: Array, dura: float) -> void:
	const SUBE := 0.085
	const BAJA := 0.26
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = malla
	mm.instance_count = q.size()
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	var centro := Vector3.ZERO
	for d in q:
		centro += d[0] / q.size()
	mi.position = centro
	var lejos: float = 0.0
	var bases: Array = []
	var ultimo: float = 0.0
	for d in q:
		lejos = maxf(lejos, d[0].distance_to(centro))
		ultimo = maxf(ultimo, d[4])
		bases.append(Basis(Quaternion(Vector3.UP, d[1].normalized())) * Basis(Vector3.UP, randf() * TAU))
	mi.custom_aabb = AABB(Vector3(-lejos - 1.0, -0.5, -lejos - 1.0), Vector3(lejos * 2.0 + 2.0, 2.6, lejos * 2.0 + 2.0))
	var quieto := [false]
	_vive(mi, dura, func(t: float):
		var andan: bool = t < ultimo + SUBE * 2.2 or t > dura - BAJA
		if not andan and quieto[0]:
			return
		quieto[0] = not andan
		for i in range(q.size()):
			var x: float = clampf((t - q[i][4]) / SUBE, 0.0, 2.2)
			var k: float = x if x < 1.0 else 1.0 + 0.13 * sin((x - 1.0) / 1.2 * PI)          # se pasa un poco y vuelve
			var hunde: float = clampf((t - dura + BAJA) / BAJA, 0.0, 1.0)
			k *= 1.0 - hunde * hunde
			var b: Basis = bases[i]
			mm.set_instance_transform(i, Transform3D(b.scaled_local(Vector3(q[i][3], maxf(0.001, q[i][2] * k), q[i][3]) * (0.4 + 0.6 * minf(1.0, x))), q[i][0] - centro)))

# ================================================================ tiros
## Lo que se ve de un tiro. La posición y el rumbo los maneja armory.gd; aquí va solo el cuerpo, que mira hacia donde vuela.
func proyectil(o: Dictionary) -> Node3D:
	var g := Node3D.new()
	add_child(g)
	if o.k == "torn":
		_torbellino(g, float(o.w.R))
		main.suena_siempre(g, "res://audio/sfx/torbellino.wav", Sonidos.TABLA.torbellino[1], Sonidos.TABLA.torbellino[3]).position.y = 1.2
		return g
	var c := Node3D.new()
	g.add_child(c)
	c.basis = Basis.looking_at(o.v)
	var gira := Node3D.new()
	c.add_child(gira)
	var grande: bool = o.k == "ball" or o.k == "nova"
	var k: float = 1.75 if grande else (1.45 if o.enemy else 1.0)
	match o.el:
		"f":
			_estela(c, "f", 0.42 * k, 1.05 + 0.45 * k)
			_bola(c, "f", 0.46 * k)
		"h":
			_estela(c, "h", 0.30 * k, 0.9 + 0.4 * k)
			if grande or o.enemy:                       # un erizo de cristales
				for i in range(9):
					var a: float = i * 2.39996
					var y: float = 1.0 - (i + 0.5) / 4.5
					var d := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
					var q := _pone(gira, _cristal(i % 3), _de_hielo())
					q.transform = Transform3D(Basis(Quaternion(Vector3.UP, d)).scaled_local(Vector3(0.032, 0.15 + 0.05 * (i % 3), 0.032) * k), Vector3.ZERO)
			else:                                        # una esquirla larga y dos chicas
				for q in [[Vector3.ZERO, 0.040, 0.34, -1.0], [Vector3.ZERO, 0.040, 0.13, 1.0], [Vector3(0.055, 0.02, 0.08), 0.018, 0.16, -1.0], [Vector3(-0.045, -0.035, 0.12), 0.016, 0.13, -1.0]]:
					var e := _pone(gira, _cristal(0), _de_hielo(), q[0])
					e.basis = Basis(Quaternion(Vector3.UP, Vector3(0, 0, q[3]))).scaled_local(Vector3(q[1], q[2], q[1]))
			_bola(c, "h", 0.46 * k)
		"t":
			for q in [[Vector3.ZERO, 1.0], [Vector3(0.16, 0.05, 0.14), 0.36], [Vector3(-0.13, 0.10, 0.20), 0.30], [Vector3(-0.03, -0.15, 0.17), 0.26]]:
				var p := _pone(gira, main.hazards._piedras[randi() % 3], _de_roca(), q[0] * k)
				p.scale = Vector3(2.0, 2.7, 2.2) * k * q[1]
				p.rotation = Vector3(randf(), randf(), randf()) * TAU
			_bola(c, "t", 0.80 * k, _una("polvo_dorado", func():
				var m := _brasa("t", false, 0.0)
				m.set_shader_parameter("fuerza", 0.30)
				return m))
		"a":
			var e := _pone(gira, _embudo(), _viento(true), Vector3(0, 0, -0.16 * k))
			e.basis = Basis(Vector3.RIGHT, PI / 2.0).scaled_local(Vector3(0.30, 0.42, 0.30) * k)
			_estela(c, "a", 0.34 * k, 1.0 + 0.3 * k)
			_bola(c, "a", 0.42 * k)
		_:
			_virote(gira)
	return g

## El tiro nace en la punta del arma y en unos pasos se junta con su línea de vuelo. arma: quien tiene la función tip().
func sale(o: Dictionary, arma: Node) -> void:
	var boca: Vector3 = arma.tip()
	zumba(o.el, o.k in ["ball", "nova", "torn"], o.n.global_position if o.enemy or o.ajeno else null)
	if o.k == "torn" or not boca.is_finite():
		return
	o["desvio"] = (boca - o.n.position).limit_length(1.2)
	o.n.get_child(0).position = o.desvio
	destello(boca, o.el, 0.40 if o.el != "" else 0.16, 0.16, 1.0, func(): return arma.tip() if is_instance_valid(arma) else boca)

## El sonido de lanzar: los bastones, más grave y más fuerte. donde = nada si la lanzó el jugador de esta pantalla.
func zumba(el: String, baston: bool, donde: Variant) -> void:
	var n: String = "magia_" + el if el != "" else "tiro_ballesta"
	var db: float = 2.5 if baston else 0.0
	var tono: float = 0.80 if baston else 1.0
	if donde == null:
		main.suena(n, db, tono)
	else:
		main.suena_en(n, donde, db, tono)

## Un paso (1/60 s) de vuelo.
func vuela(o: Dictionary) -> void:
	if o.k == "torn":
		_gira_torbellino(o)
		return
	var c: Node3D = o.n.get_child(0)
	if o.has("desvio"):
		o.desvio *= 0.80
		c.position = o.desvio
	c.get_child(0).rotate_object_local(Vector3.FORWARD, 0.28)
	var grande: bool = o.k == "ball" or o.k == "nova"
	var at: Vector3 = o.n.position + c.position
	var h: Node = main.hazards
	match o.el:
		"f":
			if o.t % 2 == 0:
				h.ember(at + _dir() * 0.08)
			if grande and o.t % 3 == 0:
				h._nube(at - o.v * 1.5, Vector3(0, 0.5, 0), -0.2, 0.8, 0.34, Color(0.10, 0.09, 0.085, 0.45))
		"h":
			if o.t % 3 == 0:
				h._nube(at - o.v * 1.2, _dir() * 0.2, 0.1, 0.55, 0.20 if not grande else 0.34, Color(0.66, 0.82, 0.94, 0.26))
		"t":
			if o.t % 2 == 0:
				h._nube(at - o.v * 1.2, _dir() * 0.25, 0.2, 0.7, 0.24, Color(0.42, 0.34, 0.25, 0.42))

## Se acabó el tiro: la cola se afina y desaparece en vez de cortarse de golpe.
func suelta(o: Dictionary) -> void:
	if o.k == "torn" or o.el == "" or o.el == "t":
		o.n.queue_free()
		return
	var g: Node3D = o.n
	for n in g.get_child(0).get_children():
		if not (n is MeshInstance3D and n.scale.y == 1.0 and n.scale.z > n.scale.x):
			n.visible = false
	_vive(g, 0.13, func(t: float): g.get_child(0).scale = Vector3.ONE * maxf(0.02, 1.0 - t / 0.13))

## Un virote de ballesta: vástago, punta y tres plumas.
static func _virote(g: Node3D) -> void:
	var madera := Figure.mat(Color(0.36, 0.23, 0.13), 0.7)
	var v := CylinderMesh.new()
	v.top_radius = 0.0075
	v.bottom_radius = 0.0075
	v.height = 0.40
	v.radial_segments = 6
	v.rings = 1
	_pone(g, _una("vastago", func(): return v), madera).rotation.x = PI / 2.0
	var acero := Figure.mat(Color(0.55, 0.56, 0.58), 0.35)
	acero.metallic = 0.8
	var punta := _pone(g, _una("punta", func(): return _torre(5, 4, [[0.0, 0.7], [0.28, 1.0]], 0.0, 0.0, 1.0)), acero, Vector3(0, 0, -0.195))
	punta.basis = Basis(Quaternion(Vector3.UP, Vector3.FORWARD)).scaled_local(Vector3(0.016, 0.085, 0.016))
	for i in range(3):
		var q := _pone(g, _una("pluma", func(): return QuadMesh.new()), Figure.mat(Color(0.52, 0.10, 0.08), 0.9), Vector3(0, 0, 0.155))
		(q.material_override as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
		q.basis = Basis(Vector3.FORWARD, TAU * i / 3.0) * Basis(Vector3.UP, PI / 2.0).scaled_local(Vector3(0.075, 0.032, 1.0))
		q.position += Basis(Vector3.FORWARD, TAU * i / 3.0) * Vector3(0, 0.020, 0)

# ================================================================ golpes
## Una magia chica (varita u orbe de brujo) le pegó a algo.
func choca(at: Vector3, el: String, fuerza: float = 1.0) -> void:
	var encima_de_uno: bool = at.distance_to(main.player.cam.global_position) < 1.3        # en la cara: que no tape la pantalla
	main.suena_en("impacto_" + el if el != "" else "clava", at, 0.0, 1.0 if el != "" else 1.35)
	match el:
		"f" when encima_de_uno:
			destello(at, "f", 0.9, 0.22)
			chispas(at, 16, FUEGO_VIVO, Vector2(1.5, 4.0), Vector3.UP, 150.0, 0.45, Vector2(0.04, 0.10))
			luz(at, TONO.f[3], 4.0, 4.0, 0.35)
			for i in range(3):
				main.hazards._nube(at + _dir() * 0.2, Vector3(0, 0.8, 0), -0.3, 0.8, 0.30, Color(0.10, 0.09, 0.085, 0.35))
		"f":
			explosion(at, 0.55 * fuerza, false)
		"h":
			destello(at, "h", 1.0 * fuerza, 0.18)
			_esquirlas(at, int(14 * fuerza), Vector2(1.5, 4.5), Vector3.UP, 110.0, Vector2(0.05, 0.13))
			_polvo(at, 3, 0.7, 0.34 * fuerza, Color(0.70, 0.85, 0.96, 0.34), 0.2)
			luz(at, TONO.h[3], 2.6, 3.5, 0.22)
		"t":
			cascotes(at, int(9 * fuerza), 0.62)
			_polvo(at, 5, 1.1, 0.40 * fuerza, Color(0.42, 0.34, 0.25, 0.50))
			destello(at, "t", 0.7 * fuerza, 0.12)
		"a":
			destello(at, "a", 1.15 * fuerza, 0.20)
			chispas(at, 10, AIRE_VIVO, Vector2(2.0, 5.0), Vector3.UP, 180.0, 0.3, Vector2(0.12, 0.30))
			_polvo(at, 3, 1.6, 0.36 * fuerza, Color(0.62, 0.70, 0.66, 0.24), 0.3)
		_:
			chispas(at, 9, _colores(""), Vector2(1.5, 4.0), Vector3.UP, 120.0, 0.3, Vector2(0.05, 0.12))

## Bola de fuego. en_piso: deja tizne y unas llamas que tardan en apagarse.
func explosion(at: Vector3, r: float, en_piso: bool = true) -> void:
	if en_piso:
		main.suena_en("explosion", at, 0.0, 1.0 if r > 2.0 else 1.15)
	var g := Node3D.new()
	add_child(g)
	g.position = at
	var esfera: Mesh = _una("esfera", func():
		var s := SphereMesh.new()
		s.radius = 1.0
		s.height = 2.0
		s.radial_segments = 40
		s.rings = 22
		return s)
	var bolas: Array = []
	var cuantas: int = 6 if r > 1.0 else 3
	for i in range(cuantas):
		var m := _nuevo("estallido")
		m.set_shader_parameter("azar", randf() * 5.0)
		var d: Vector3 = Vector3.ZERO if i == 0 else _dir(-0.35) * r * randf_range(0.34, 0.52)
		bolas.append([_pone(g, esfera, m), m, d, r * (0.60 if i == 0 else randf_range(0.30, 0.46)), i * 0.013, randf_range(0.44, 0.74) * clampf(0.45 + r * 0.25, 0.55, 1.15)])
		bolas[-1][0].rotation = Vector3(0, randf() * TAU, 0)
	_vive(g, 0.9, func(t: float):
		for q in bolas:
			var x: float = clampf((t - q[4]) / q[5], 0.0, 1.0)
			var s: float = 1.0 - pow(1.0 - minf(1.0, x * 3.4), 3.0)           # revienta rápido y después apenas se infla
			q[0].visible = x < 1.0
			q[0].scale = Vector3.ONE * q[3] * (0.22 + 0.78 * s + 0.24 * x)
			q[0].position = q[2] * s + Vector3(0, x * x * r * 0.32, 0)
			q[1].set_shader_parameter("u", x))
	destello(at, "f", r * 2.3, 0.15)
	luz(at + Vector3(0, 0.3, 0), TONO.f[3], 3.5 + 2.2 * r, 2.5 + r * 3.0, 0.30 + 0.12 * r)
	chispas(at, int(12 + 16 * r), FUEGO_VIVO, Vector2(2.0, 4.0 + 3.2 * r), Vector3.UP, 105.0, 0.65, Vector2(0.10, 0.22 + 0.06 * r))
	for i in range(int((3 + 2.4 * r) * menos)):
		var d := _dir(0.0)
		main.hazards._nube(at + d * r * 0.42, d * 0.9 + Vector3(0, 0.7, 0), -0.35, randf_range(0.9, 1.6), r * randf_range(0.34, 0.55), Color(0.060, 0.052, 0.048, 0.60))
	if en_piso:
		calca(at, TIZNE, r * 0.95, 7.0)
		for i in range(int(5 * menos)):
			var a: float = TAU * (i + randf() * 0.6) / 5.0
			var p := Vector3(at.x + cos(a) * r * randf_range(0.25, 0.62), 0.0, at.z + sin(a) * r * randf_range(0.25, 0.62))
			if not main._point_in_wall(p.x, p.z):
				llama(p, randf_range(0.55, 1.0), randf_range(1.0, 1.9))

## Lo que prende una botella incendiaria: llamas en un charco de r metros, durante `dura` segundos.
func hoguera(at: Vector3, r: float, dura: float) -> void:
	var piso := Vector3(at.x, 0.0, at.z)
	explosion(piso + Vector3(0, 0.35, 0), r * 0.62, false)
	calca(piso, TIZNE, r * 1.05, dura + 4.0)
	var n: int = int(11 * menos)
	for i in range(n):
		var a: float = i * 2.39996 + randf() * 0.6
		var d: float = r * 0.86 * sqrt((i + 0.3) / n)
		var p := piso + Vector3(cos(a) * d, 0, sin(a) * d)
		if not main._point_in_wall(p.x, p.z):
			llama(p, lerpf(1.05, 0.55, d / r) * randf_range(0.8, 1.2), dura * randf_range(0.80, 1.0))
	var l := OmniLight3D.new()
	l.light_color = TONO.f[3]
	l.omni_range = r * 3.2
	l.omni_attenuation = 1.2
	add_child(l)
	l.position = piso + Vector3(0, 0.8, 0)
	main.suena_en("botella", l.position)
	var arde: AudioStreamPlayer3D = main.suena_siempre(l, "res://audio/noticias/fogata.wav", -60.0, 4.0)
	_vive(l, dura, func(t: float):
		arde.volume_db = linear_to_db(maxf(0.001, 0.32 * minf(1.0, t) * minf(1.0, dura - t)))
		l.light_energy = (1.7 + 0.35 * sin(t * 13.0) + 0.25 * sin(t * 29.0 + 1.3)) * minf(1.0, (dura - t) / 1.0))

## Una llama suelta en el piso.
func llama(at: Vector3, alto: float, dura: float) -> void:
	var f := Revuelta.fuego(alto, 0.95)
	add_child(f)
	f.position = at
	_vive(f, dura, func(t: float):
		var k: float = minf(1.0, t * 7.0) * minf(1.0, (dura - t) / 0.5)
		f.scale = Vector3(alto * 0.95 * (0.5 + 0.5 * k), maxf(0.02, alto * k), 1.0))

## El bastón de hielo: el piso se escarcha y brotan cristales desde el centro hacia afuera.
func helada(at: Vector3, r: float, dura: float = 2.5) -> void:
	var piso := Vector3(at.x, 0.0, at.z)
	main.suena_en("helada", at)
	calca(piso, ESCARCHA, r * 1.15, dura + 1.6)
	var q: Array = []
	var n: int = int(30 * menos)
	for i in range(n):
		var a: float = i * 2.39996 + randf() * 0.5
		var d: float = r * 0.94 * sqrt((i + 0.6) / n)
		var p := piso + Vector3(cos(a) * d, 0, sin(a) * d)
		if main._point_in_wall(p.x, p.z):
			continue
		var alto: float = lerpf(1.05, 0.34, d / r) * randf_range(0.65, 1.25)
		q.append([p, Vector3(cos(a) * (0.10 + 0.55 * d / r), 1.0, sin(a) * (0.10 + 0.55 * d / r)) + _dir() * 0.16, alto, alto * randf_range(0.13, 0.20), 0.13 * d / r])
	if not q.is_empty():
		_brotan(_cristal(randi() % 3), _de_hielo(), q, dura)
	destello(at, "h", r * 1.7, 0.24)
	luz(at + Vector3(0, 0.3, 0), TONO.h[3], 6.0, r * 3.4, 0.55)
	_esquirlas(at, 26, Vector2(2.5, 7.0), Vector3.UP, 88.0, Vector2(0.06, 0.18), 0.3)
	chispas(at, 16, FRIO_VIVO, Vector2(2.0, 6.0), Vector3.UP, 95.0, 0.6, Vector2(0.06, 0.16))
	for i in range(int(12 * menos)):
		var a: float = TAU * (i + randf() * 0.7) / 12.0
		var d := Vector3(cos(a), 0, sin(a))
		main.hazards._nube(piso + d * 0.4 + Vector3(0, 0.25, 0), d * r * randf_range(1.5, 2.3) + Vector3(0, 0.15, 0), 0.0, randf_range(0.8, 1.4), r * randf_range(0.24, 0.36), Color(0.70, 0.85, 0.96, 0.32))

## El bastón de tierra: colmillos de roca que salen uno tras otro en línea recta. lugares: los puntos por donde pasa.
func puas(desde: Vector3, u: Vector3, lugares: Array, dura: float) -> void:
	main.suena_en("puas", lugares[lugares.size() / 3])
	var q: Array = []
	var lado := u.cross(Vector3.UP)
	for i in range(lugares.size()):
		var cuando: float = i * 0.033
		var p: Vector3 = Vector3(lugares[i].x, 0.0, lugares[i].z)
		q.append([p, Vector3.UP + u * randf_range(0.05, 0.30) + lado * randf_range(-0.16, 0.16), randf_range(0.80, 1.15), randf_range(0.20, 0.28), cuando])
		for s in [-1.0, 1.0]:
			q.append([p + lado * s * randf_range(0.17, 0.27) + u * randf_range(-0.2, 0.2), Vector3.UP + lado * s * randf_range(0.25, 0.60) + u * randf_range(-0.1, 0.3), randf_range(0.30, 0.62), randf_range(0.12, 0.19), cuando + 0.02])
	_brotan(_roca(randi() % 3), _de_roca(), q, dura)
	# el piso roto debajo de cada uno
	var m := _del_piso(GRIETAS, Color.WHITE)
	m.set_shader_parameter("dura", dura + 1.4)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = Huellas.malla()
	mm.instance_count = lugares.size()
	for i in range(lugares.size()):
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3(0.78, 1.0, 0.78) * randf_range(0.85, 1.15)), Vector3(lugares[i].x, 0.014 + 0.0007 * i, lugares[i].z)))
		mm.set_instance_custom_data(i, Color(i * 0.033, 0, 0, 0))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	var van := [0]
	_vive(mi, dura + 1.4, func(t: float):
		m.set_shader_parameter("edad", t)
		while van[0] < lugares.size() and t >= van[0] * 0.033:
			var p := Vector3(lugares[van[0]].x, 0.05, lugares[van[0]].z)
			van[0] += 1
			cascotes(p, 4, 0.72, u * 0.8)
			_polvo(p, 2, 0.8, 0.46, Color(0.42, 0.35, 0.27, 0.50), 0.9))

# ================================================================ el torbellino
## Embudo sin tapas: radio 0,13 abajo y 1 arriba, 1 m de alto. La pared se abre hacia arriba en curva.
static func _embudo() -> Mesh:
	return _una("embudo", func():
		const N := 26
		const F := 9
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in range(F + 1):
			var y: float = float(j) / F
			var r: float = 0.13 + 0.62 * y * y + 0.25 * y
			for i in range(N + 1):
				var a: float = TAU * i / N
				st.set_uv(Vector2(float(i) / N, y))
				st.set_normal(Vector3(cos(a), -0.55, sin(a)).normalized())
				st.set_color(Color.WHITE)
				st.add_vertex(Vector3(cos(a) * r, y, sin(a) * r))
		for j in range(F):
			for i in range(N):
				var k: int = j * (N + 1) + i
				for q in [k, k + N + 1, k + 1, k + 1, k + N + 1, k + N + 2]:
					st.add_index(q)
		return st.commit())

static func _viento(claro: bool) -> ShaderMaterial:
	return _una("viento_%s" % claro, func():
		var m := _nuevo("torbellino")
		m.set_shader_parameter("color", Color(0.20, 0.42, 0.37) if claro else Color(0.23, 0.21, 0.18))
		m.set_shader_parameter("claro", Color(0.72, 1.0, 0.90) if claro else Color(0.58, 0.60, 0.55))
		m.set_shader_parameter("espeso", 0.85 if claro else 0.95)
		m.set_shader_parameter("rapidez", 1.25 if claro else 0.85)
		m.set_shader_parameter("mece", 0.42 if claro else 0.30)
		m.set_shader_parameter("azar", 0.4 if claro else 0.0)
		return m)

func _torbellino(g: Node3D, r: float) -> void:
	_pone(g, _embudo(), _viento(false)).scale = Vector3(r * 0.56, 2.75, r * 0.56)
	_pone(g, _embudo(), _viento(true)).scale = Vector3(r * 0.36, 2.55, r * 0.36)
	var base := _pone(g, _embudo(), _viento(false), Vector3(0, 0.50, 0))            # el polvo que arrastra por el piso: el mismo embudo, dado vuelta
	base.basis = Basis(Vector3.RIGHT, PI).scaled_local(Vector3(r * 0.44, 0.52, r * 0.44))
	var mm := MultiMesh.new()                       # lo que levantó del piso
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = main.hazards._piedras[0]
	mm.instance_count = 14
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = _de_roca()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-r, 0, -r), Vector3(r * 2.0, 3.0, r * 2.0))
	g.add_child(mi)

func _gira_torbellino(o: Dictionary) -> void:
	var mm: MultiMesh = o.n.get_child(3).multimesh
	var s: float = o.t / 60.0
	for i in range(mm.instance_count):
		var f: float = fposmod(i * 0.618 + s * (0.16 + 0.05 * (i % 4)), 1.0)            # suben dando vueltas y vuelven a empezar
		var rad: float = (0.20 + 0.62 * f * f + 0.25 * f) * float(o.w.R) * (0.50 + 0.10 * (i % 3))
		var a: float = i * 2.4 - s * lerpf(11.0, 6.0, f)
		mm.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(s * 5.0 + i, s * 7.0, i)).scaled(Vector3.ONE * (0.5 + 0.35 * (i % 4))), Vector3(cos(a) * rad, 0.12 + f * 2.3, sin(a) * rad)))
	if o.t % 5 == 0 and o.life > 12:
		var a: float = randf() * TAU
		main.hazards._nube(o.n.position + Vector3(cos(a) * 0.5, 0.12, sin(a) * 0.5), Vector3(-sin(a) * 1.8, 0.5, cos(a) * 1.8), -0.3, 0.9, 0.55, Color(0.44, 0.42, 0.37, 0.42))

# ================================================================ lo que se le nota encima a un enemigo
## que: "burn" se quema, "ice" congelado, "slow" frenado. Devuelve el nodo que hay que guardar para mostrarlo o esconderlo.
func encima(e: Node3D, que: String) -> Node3D:
	var n := Node3D.new()
	e.add_child(n)
	if que == "burn":
		for q in [[Vector3(0.02, 0.84, 0.04), 0.95], [Vector3(-0.23, 1.18, 0.0), 0.72], [Vector3(0.24, 1.10, 0.0), 0.66], [Vector3(-0.15, 0.40, 0.0), 0.60], [Vector3(0.17, 0.26, 0.0), 0.52], [Vector3(0.0, 1.42, 0.0), 0.62]]:
			var f := Revuelta.fuego(q[1], 0.95)
			f.position = q[0]
			f.material_override = _llama_pegada(n.get_child_count() % 3)
			n.add_child(f)
	elif que == "ice":
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _cristal(randi() % 3)
		mm.instance_count = 11
		for i in range(11):
			var a: float = TAU * (i + randf_range(-0.25, 0.25)) / 11.0
			var alto: float = randf_range(0.30, 0.78) if i % 3 else randf_range(0.85, 1.25)
			var d := Vector3(cos(a), 0, sin(a))
			mm.set_instance_transform(i, Transform3D(Basis(Quaternion(Vector3.UP, (Vector3.UP + d * randf_range(0.10, 0.42)).normalized())).scaled_local(Vector3(alto * 0.15, alto, alto * 0.15)), d * randf_range(0.24, 0.40)))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = _de_hielo()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)
	return n

# las llamas de fuego.gdshader cambian según el lugar; las que van pegadas a alguien que camina necesitan su propio número
static func _llama_pegada(i: int) -> ShaderMaterial:
	return _una("llama%d" % i, func():
		var m: ShaderMaterial = Revuelta.llama().duplicate()
		m.set_shader_parameter("semilla", 0.15 + 0.31 * i)
		m.set_shader_parameter("acerca", 0.26)
		m.set_shader_parameter("humo", 0.22)
		return m)

## Cubre a alguien de escarcha: 0 nada, 0,45 manchas, 1 entero.
func escarcha(modelo: Node, cuanto: float) -> void:
	var m: Material = null
	if cuanto > 0.0:
		m = _una("escarcha%d" % int(cuanto * 100.0), func():
			var q := _nuevo("escarcha")
			q.set_shader_parameter("cuanto", cuanto)
			return q)
	for mi in Art.meshes(modelo):
		mi.material_overlay = m

## Se le rompe el hielo.
func descongela(at: Vector3) -> void:
	main.suena_en("descongela", at)
	_esquirlas(at + Vector3(0, 0.8, 0), 22, Vector2(1.2, 4.0), Vector3.UP, 130.0, Vector2(0.06, 0.17), 0.35)
	_polvo(at + Vector3(0, 0.5, 0), 4, 0.8, 0.5, Color(0.70, 0.85, 0.96, 0.30), 0.3)

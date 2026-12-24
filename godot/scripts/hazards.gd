extends Node3D
## Lo que lanzan los jefes (cuchilla, molotov, tinta), el fuego en el piso, el golpe al suelo, el rayo del escritor
## En cooperativo vuelan en todas las pantallas y cada una se fija solo si le dan a su propio jugador.
## y las partículas (polvo, chispas, brasas, papeles). Copiado de jefes22.js: se cuenta en pasos de 1/60 s.

var main: Node
var shots: Array = []     # proyectiles
var fires: Array = []     # charcos de fuego
var waves: Array = []
var bits: Array = []      # partículas
var _guardadas: Array = []      # las que ya se apagaron, para volver a usarlas: crear y borrar nodos en plena pelea cuesta caro
var beam_owner: Node3D
var beam_a: Node3D              # a quién drena
var beam_t: float = 0.0
var beam_mi: MeshInstance3D
var _mats: Dictionary = {}
var _rings: Dictionary = {}
var _glow_tex: GradientTexture2D
var _quad: QuadMesh
var _nubes: Array = []          # el dibujo del humo trae cuatro nubes: una malla para cada una, y otra para su reflejo
var _humos: Dictionary = {}     # color: el mismo humo en TENUE pasos, de casi nada a entero
var _piedras: Array = []
var _astillas: Array = []
const TENUE := 10
const TABLAS := Vector2(115.0, 160.0)        # el ático tiene piso de madera: ahí saltan astillas y no piedras

func setup(m: Node) -> void:
	main = m
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	_glow_tex = GradientTexture2D.new()
	_glow_tex.gradient = g
	_glow_tex.fill = GradientTexture2D.FILL_RADIAL
	_glow_tex.fill_from = Vector2(0.5, 0.5)
	_glow_tex.fill_to = Vector2(0.5, 0.0)
	_quad = QuadMesh.new()
	_quad.size = Vector2(1, 1)
	for i in range(8):
		_nubes.append(_nube_malla(Vector2(i % 2, i / 2 % 2) * 0.5, i > 3))
	for i in range(3):
		_piedras.append(_cascote(i + 1, Vector3(0.058, 0.036, 0.048)))
		_astillas.append(_cascote(i + 7, Vector3(0.013, 0.010, 0.095)))

# ---------------------------------------------------------------- materiales y mallas
func _mat(c: Color, add: bool = false, billboard: bool = true, textured: bool = true) -> StandardMaterial3D:
	var key := "%s%s%s%s" % [c.to_html(), add, billboard, textured]
	if not _mats.has(key):
		var tex: Texture2D = _glow_tex if textured else null
		if billboard:
			_mats[key] = Tipos.cartel(c, tex, add)
		else:
			_mats[key] = Tipos.suma(c, tex) if add else Tipos.mezcla(c, tex)
	return _mats[key]

## Halo redondo que siempre mira a la cámara.
func glow(c: Color, size: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	mi.mesh = q
	mi.material_override = _mat(c, true)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

## Anillo plano de radio 1 (inner = 0 es un disco).
func ring_mesh(inner: float) -> ArrayMesh:
	if not _rings.has(inner):
		var v := PackedVector3Array()
		const N := 40
		for i in range(N):
			var a0: float = TAU * i / N
			var a1: float = TAU * (i + 1) / N
			var o0 := Vector3(cos(a0), 0, sin(a0))
			var o1 := Vector3(cos(a1), 0, sin(a1))
			v.append_array([o0 * inner, o0, o1, o0 * inner, o1, o1 * inner])
		var arr: Array = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		_rings[inner] = am
	return _rings[inner]

func floor_mark(mesh: Mesh, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _mat(c, false, false, false)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

func _nube_malla(uv0: Vector2, al_reves: bool) -> ArrayMesh:
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-0.5, 0.5, 0), Vector3(0.5, 0.5, 0), Vector3(0.5, -0.5, 0), Vector3(-0.5, 0.5, 0), Vector3(0.5, -0.5, 0), Vector3(-0.5, -0.5, 0)])
	var uv := PackedVector2Array()
	for q in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
		uv.append(uv0 + Vector2(1.0 - q.x if al_reves else q.x, q.y) * 0.5)
	arr[Mesh.ARRAY_TEX_UV] = uv
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return am

## Un pedazo de piso: veinte caras, abollado. Se ve por la luz que recibe, como cualquier cosa.
func _cascote(semilla: int, lado: Vector3) -> ArrayMesh:
	const CARAS := [0, 11, 5, 0, 5, 1, 0, 1, 7, 0, 7, 10, 0, 10, 11, 1, 5, 9, 5, 11, 4, 11, 10, 2, 10, 7, 6, 7, 1, 8, 3, 9, 4, 3, 4, 2, 3, 2, 6, 3, 6, 8, 3, 8, 9, 4, 9, 5, 2, 4, 11, 6, 2, 10, 8, 6, 7, 9, 8, 1]
	var r := RandomNumberGenerator.new()
	r.seed = semilla
	const T := 1.618034
	var p: Array = []
	for v in [Vector3(-1, T, 0), Vector3(1, T, 0), Vector3(-1, -T, 0), Vector3(1, -T, 0), Vector3(0, -1, T), Vector3(0, 1, T), Vector3(0, -1, -T), Vector3(0, 1, -T), Vector3(T, 0, -1), Vector3(T, 0, 1), Vector3(-T, 0, -1), Vector3(-T, 0, 1)]:
		p.append(v.normalized() * r.randf_range(0.68, 1.15) * lado)
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	for i in range(0, CARAS.size(), 3):
		var a: Vector3 = p[CARAS[i]]
		var b: Vector3 = p[CARAS[i + 1]]
		var c: Vector3 = p[CARAS[i + 2]]
		var cara: Vector3 = (b - a).cross(c - a).normalized()
		v.append_array([a, c, b])
		n.append_array([cara, cara, cara])
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return am

func _humo(c: Color) -> Array:
	var k: int = c.to_rgba32()
	if not _humos.has(k):
		var r: Array = []
		for i in range(TENUE):
			r.append(Tipos.cartel(Color(c.r, c.g, c.b, c.a * (i + 1.0) / TENUE), Revuelta._dibujo("s_humo_c.png"), false))
		_humos[k] = r
	return _humos[k]

# ---------------------------------------------------------------- partículas
func _bit(pos: Vector3, vel: Vector3, grav: float, life: float, size: float, mat: Material, mesh: Mesh = null) -> void:
	if bits.size() > 240:
		_guarda(bits.pop_front().n)
	var mi: MeshInstance3D = _guardadas.pop_back() if not _guardadas.is_empty() else null
	if mi == null:
		mi = MeshInstance3D.new()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
	mi.mesh = mesh if mesh != null else _quad
	mi.material_override = mat
	mi.position = pos
	mi.rotation = Vector3.ZERO
	mi.scale = Vector3.ONE * size
	mi.show()
	bits.append({"n": mi, "v": vel, "g": grav, "l": life, "ml": life, "s": size})

func _guarda(n: MeshInstance3D) -> void:
	n.hide()
	_guardadas.append(n)

func _rv(h: float, up0: float, up1: float) -> Vector3:
	return Vector3(randf_range(-h, h), randf_range(up0, up1), randf_range(-h, h))

## Una nube que se infla, se frena y se deshace.
func _nube(pos: Vector3, vel: Vector3, grav: float, life: float, size: float, c: Color) -> void:
	var m: Array = _humo(c)
	_bit(pos, vel, grav, life, size, m[TENUE - 1], _nubes[randi() % 8])
	bits[-1]["humo"] = m

func puff(pos: Vector3, n: int) -> void:
	for i in range(n):
		_nube(pos + _rv(0.2, 0.0, 0.2), _rv(1.4, 0.2, 0.9), 0.3, randf_range(0.5, 1.0), randf_range(0.32, 0.62), Color(0.46, 0.42, 0.37, 0.42))

func steam(pos: Vector3, n: int, c: Color) -> void:
	for i in range(n):
		_nube(pos + _rv(0.2, -0.1, 0.2), _rv(0.3, 0.4, 1.0), -0.3, randf_range(0.7, 1.3), randf_range(0.45, 0.8), Color(c.r, c.g, c.b, 0.7))

func spark(pos: Vector3, n: int, c: Color) -> void:
	for i in range(n):
		_bit(pos, _rv(2.6, 0.5, 3.2), 9.0, randf_range(0.2, 0.55), randf_range(0.06, 0.12), _mat(c, true))

## Destello en cruz que sigue un momento al arma de un enemigo: el golpe viene en unos 0,3 s. De lejos se agranda para que se note.
func brillo(model: Rig) -> void:
	var lejos: float = model.global_position.distance_to(main.player.global_position)
	if lejos > 26.0:
		return
	_bit(_hoja(model), Vector3.ZERO, 0.0, 0.22, clampf(lejos / 2.6, 1.0, 3.2), _mat(Color(1.0, 0.95, 0.78), true), _estrella())
	bits[-1]["arma"] = model

# más cerca de la mano que de la punta: en alto, la punta suele quedar fuera de la vista
func _hoja(model: Rig) -> Vector3:
	if model.skel.find_bone("armaR") < 0:       # el Skibidi no lleva arma: pega con la cabeza
		return model.head()
	return model.bone("armaR").origin.lerp(model.tip(), 0.55)

var _estrella_mesh: ArrayMesh
func _estrella() -> ArrayMesh:
	if _estrella_mesh == null:
		var v := PackedVector3Array()
		var uv := PackedVector2Array()
		for i in range(8):
			for k in [i, i + 1]:
				var a: float = TAU * k / 8.0
				var r: float = (0.34 if k % 4 == 0 else 0.24) if k % 2 == 0 else 0.028
				v.append(Vector3(cos(a), sin(a), 0) * r)
				uv.append(Vector2(0.5, 0.5) + Vector2(cos(a), sin(a)) * 0.5)
			v.append(Vector3.ZERO)
			uv.append(Vector2(0.5, 0.5))
		var arr: Array = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_TEX_UV] = uv
		_estrella_mesh = ArrayMesh.new()
		_estrella_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return _estrella_mesh

## Chispazo al chocar dos armas, a menos de un metro de la cámara: por eso las chispas son diminutas.
func choque(pos: Vector3, c: Color, n: int, fuerza: float) -> void:
	for i in range(n):
		_bit(pos + _rv(0.03, -0.03, 0.03), _rv(2.2, -0.8, 2.6) * fuerza, 9.0, randf_range(0.18, 0.5), randf_range(0.012, 0.032), _mat(c, true))
	_bit(pos, Vector3.ZERO, 0.0, 0.16, 0.95 * fuerza, _mat(Color(c.r, c.g, c.b, 0.95), true), _estrella())
	_bit(pos, Vector3.ZERO, 0.0, 0.10, 0.26 * fuerza, _mat(Color(c.r, c.g, c.b, 0.8), true))

## Fogonazo de un disparo.
func flash(pos: Vector3, size: float = 0.55) -> void:
	_bit(pos, Vector3.ZERO, 0.0, 0.07, size, _mat(Color(1.0, 0.72, 0.35, 0.95), true))
	_nube(pos, Vector3(0, 0.35, 0), 0.0, 0.6, size * 0.55, Color(0.56, 0.55, 0.53, 0.34))

func ember(pos: Vector3) -> void:
	_bit(pos, _rv(0.2, 0.4, 1.1), -0.4, randf_range(0.5, 1.0), randf_range(0.06, 0.12), _mat(Color(1.0, 0.35, 0.05), true))

func confetti(pos: Vector3) -> void:
	for i in range(8):
		_bit(pos, _rv(1.6, 0.4, 2.4), 5.0, 1.2, 1.0, _mat(Color(0.85, 0.8, 0.69), false, false, false), _paper())
	main.tone(1400, 0.25, 0.03)

var _paper_mesh: QuadMesh
func _paper() -> QuadMesh:
	if _paper_mesh == null:
		_paper_mesh = QuadMesh.new()
		_paper_mesh.size = Vector2(0.07, 0.09)
	return _paper_mesh

# ---------------------------------------------------------------- golpe al suelo
var _suelto: Array = []        # de qué son los pedazos: piedra, madera
func wave(pos: Vector3, s: float, c: Color) -> void:
	var mi := floor_mark(ring_mesh(0.9), Color(c.r, c.g, c.b, 0.75))
	mi.position = Vector3(pos.x, 0.07, pos.z)
	add_child(mi)
	waves.append({"n": mi, "t": 0.0, "s": s})
	var tablas: bool = pos.x > TABLAS.x and pos.x < TABLAS.y
	if _suelto.is_empty():
		_suelto = [Figure.mat(Color(0.30, 0.265, 0.24), 0.95), Figure.mat(Color(0.34, 0.225, 0.135), 0.85)]
	for i in range(int(round(16.0 * s))):
		var a: float = randf() * TAU
		var sp: float = randf_range(1.8, 5.4) * s
		var chico: float = randf()          # muchos pedacitos y pocos pedazos grandes
		_bit(Vector3(pos.x + cos(a) * 0.7, 0.12, pos.z + sin(a) * 0.7), Vector3(cos(a) * sp, randf_range(3.6, 9.0) * s, sin(a) * sp), 28.0, 1.5, lerpf(0.4, 1.5, chico * chico),
			_suelto[1 if tablas else 0], (_astillas if tablas else _piedras)[i % 3])
		bits[-1].n.rotation = _rv(PI, -PI, PI)
		bits[-1]["gira"] = _rv(9.0, -9.0, 9.0)
	for i in range(int(round(9.0 * s))):          # el anillo de polvo que levanta
		var a: float = TAU * (i + randf() * 0.7) / round(9.0 * s)
		var d := Vector3(cos(a), 0, sin(a))
		_nube(Vector3(pos.x, 0.18, pos.z) + d * 0.5, d * randf_range(2.6, 4.2) * s + Vector3(0, 0.35, 0), 0.0, randf_range(0.7, 1.1), randf_range(0.55, 0.9) * s, Color(0.46, 0.42, 0.37, 0.42))

func slam(pos: Vector3) -> void:
	wave(pos, 1.0, Color(1.0, 0.85, 0.63))
	puff(Vector3(pos.x, 0.1, pos.z), 14)
	main.tone(55, 0.6, 0.16)
	main.sfx_ui("break")
	var d: float = pos.distance_to(main.player.global_position)
	if d < 8.0:
		main.player.shake = 1.0 if d < 4.0 else 0.6

# ---------------------------------------------------------------- proyectiles
func _solid(mesh: Mesh, pos: Vector3, c: Color, metal: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	var m := Figure.mat(c, 0.35 if metal > 0.0 else 0.8)
	m.metallic = metal
	mi.material_override = m
	return mi

func _box(s: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = s
	return b

func _cyl(top: float, bottom: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = h
	c.radial_segments = 8
	return c

func _shot_node(k: String) -> Node3D:
	var g := Node3D.new()
	var sp := Node3D.new()
	sp.name = "giro"
	g.add_child(sp)
	if k == "c":
		sp.add_child(_solid(_box(Vector3(0.035, 0.2, 0.34)), Vector3(0, 0, 0.06), Color(0.77, 0.78, 0.82), 0.2))
		sp.add_child(_solid(_box(Vector3(0.045, 0.05, 0.16)), Vector3(0, -0.06, -0.19), Color(0.29, 0.16, 0.09)))
	elif k == "m":
		sp.add_child(_solid(_cyl(0.05, 0.062, 0.2), Vector3.ZERO, Color(0.23, 0.48, 0.27)))
		sp.add_child(_solid(_cyl(0.02, 0.03, 0.09), Vector3(0, 0.14, 0), Color(0.23, 0.48, 0.27)))
		var f := glow(Color(1.0, 0.65, 0.2), 0.34)
		f.position.y = 0.27
		sp.add_child(f)
	else:
		var s := SphereMesh.new()
		s.radius = 0.13
		s.height = 0.26
		s.radial_segments = 10
		s.rings = 6
		sp.add_child(_solid(s, Vector3.ZERO, Color(0.08, 0.02, 0.11)))
		sp.add_child(glow(Color(0.6, 0.13, 1.0, 0.5), 0.7))
	return g

func throw(k: String, who: Node, from: Vector3, to: Vector3) -> void:
	var dx: float = to.x - from.x
	var dz: float = to.z - from.z
	var d: float = maxf(0.001, Vector2(dx, dz).length())
	var u := Vector3(dx / d, 0, dz / d)
	var p := {"k": k, "dmg": float(who.dmg), "stuck": 0, "g": 0.0, "from": from, "who": who}
	if k == "c":
		p.merge({"pos": Vector3(from.x, 1.35, from.z), "v": u * 0.24, "life": 80})
		main.tone(520, 0.12, 0.05)
	elif k == "m":
		var tf: float = maxf(34.0, minf(72.0, d / 0.18))
		var grav := 0.011
		p.merge({"pos": Vector3(from.x, 1.7, from.z), "v": Vector3(dx / tf, (0.5 * grav * tf * tf - 1.7) / tf, dz / tf), "life": int(tf) + 30}, true)
		p.g = grav
		main.tone(160, 0.2, 0.05)
	else:
		p.merge({"pos": Vector3(from.x, 1.2, from.z), "v": u * 0.2, "life": 75})
		main.tone(110, 0.35, 0.06)
	var n := _shot_node(k)
	add_child(n)
	n.position = p.pos
	n.rotation.y = atan2(p.v.x, p.v.z)
	p["n"] = n
	shots.append(p)

func _ink(pos: Vector3) -> void:
	for i in range(12):
		_bit(Vector3(pos.x, 0.4, pos.z), _rv(1.4, 0.5, 2.0), 6.0, randf_range(0.4, 0.8), randf_range(0.1, 0.22), _mat(Color(0.3, 0.04, 0.45, 0.9)))
	steam(Vector3(pos.x, 0.2, pos.z), 5, Color(0.05, 0.0, 0.07))

func _drop(i: int) -> void:
	shots[i].n.queue_free()
	shots.remove_at(i)

func _tick_shots() -> void:
	var pl: CharacterBody3D = main.player
	for i in range(shots.size() - 1, -1, -1):
		var p: Dictionary = shots[i]
		if p.stuck > 0:
			p.stuck -= 1
			if p.stuck <= 0:
				_drop(i)
			elif p.stuck < 30:
				p.n.scale = Vector3.ONE * (p.stuck / 30.0)
			continue
		var prev: Vector3 = p.pos
		p.v.y -= p.g
		var next: Vector3 = prev + p.v
		p.life -= 1
		var wall: bool = not main.has_los(Vector3(prev.x, 1.2, prev.z), Vector3(next.x, 1.2, next.z))    # como el original: solo paredes, en el plano
		if not wall:
			p.pos = next
		p.n.position = p.pos
		var sp: Node3D = p.n.get_node("giro")
		if p.k == "c":
			sp.rotation.x += 0.55
		elif p.k == "m":
			sp.rotation.x += 0.22
			sp.rotation.z += 0.1
			ember(p.pos + Vector3(0, 0.25, 0))
		else:
			_bit(p.pos + _rv(0.05, -0.02, 0.02), _rv(0.15, -0.2, 0.3), 2.0, 0.45, 0.14, _mat(Color(0.35, 0.05, 0.55, 0.8)))
		if p.k == "m":
			if p.pos.y <= 0.08 or wall or p.life <= 0:
				_fire(p.pos, p.dmg)
				_drop(i)
			continue
		if not pl.dead and Vector2(pl.global_position.x - p.pos.x, pl.global_position.z - p.pos.z).length() < 0.62:
			pl.hurt(maxf(4.0, round(p.dmg * (0.7 if p.k == "c" else 0.42))), p.from, p.who if is_instance_valid(p.who) else null, "", false, pl.TODO, Vector3(p.v.x, 0, p.v.z).normalized() * 0.4)
			if p.k == "i":
				_ink(p.pos)
			_drop(i)
			continue
		if wall and p.k == "c":      # se clava en la pared
			spark(p.pos, 14, Color(1.0, 0.85, 0.5))
			main.tone(1900, 0.1, 0.05)
			p.stuck = 150
			sp.rotation.x = 0.35
		elif wall or p.life <= 0:
			if p.k == "i":
				_ink(p.pos)
			_drop(i)

# ---------------------------------------------------------------- fuego del molotov
func _fire(pos: Vector3, dmg: float) -> void:
	var f := {"pos": Vector3(pos.x, 0, pos.z), "t": 330, "dmg": dmg, "flames": []}
	for i in range(10):
		var a: float = randf() * TAU
		var r: float = sqrt(randf()) * 1.35
		var s := glow(Color(1.0, 0.55, 0.12), 1.0)
		s.position = f.pos + Vector3(cos(a) * r, 0.3, sin(a) * r)
		add_child(s)
		f.flames.append({"n": s, "b": randf_range(0.5, 1.1), "ph": randf() * 6.0})
	fires.append(f)
	spark(f.pos + Vector3(0, 0.3, 0), 24, Color(1.0, 0.6, 0.15))
	steam(f.pos + Vector3(0, 0.2, 0), 5, Color(0.1, 0.06, 0.03))
	main.sfx_ui("break")
	main.tone(80, 0.4, 0.08)

func _tick_fires() -> void:
	var pl: CharacterBody3D = main.player
	for i in range(fires.size() - 1, -1, -1):
		var f: Dictionary = fires[i]
		f.t -= 1
		if randf() < 0.6:
			ember(f.pos + Vector3(randf_range(-1.2, 1.2), 0.1, randf_range(-1.2, 1.2)))
		var fade: float = minf(1.0, f.t / 60.0)
		for s in f.flames:
			var q: float = 0.75 + 0.35 * sin(f.t * 0.23 + s.ph) + 0.15 * randf()
			s.n.scale = Vector3(0.55 * s.b * q * fade + 0.01, 0.95 * s.b * q * fade + 0.01, 1.0)
			s.n.position.y = 0.4 * s.b * q * fade
		if f.t % 30 == 0 and not pl.dead and Vector2(pl.global_position.x - f.pos.x, pl.global_position.z - f.pos.z).length() < 1.65:
			pl.hurt(maxf(3.0, round(f.dmg * 0.28)), f.pos, null, "", false, pl.NADA)
		if f.t <= 0:
			for s in f.flames:
				s.n.queue_free()
			fires.remove_at(i)

# ---------------------------------------------------------------- rayo que drena la vida
func beam(who: Node3D, a: Node3D) -> void:
	if beam_mi == null:
		beam_mi = MeshInstance3D.new()
		beam_mi.mesh = _cyl(0.07, 0.025, 1.0)
		beam_mi.material_override = _mat(Color(1.0, 0.12, 0.06, 0.7), true, false, false)
		add_child(beam_mi)
	beam_owner = who
	beam_a = a
	beam_t = 0.5
	main.tone(180, 0.45, 0.05)

func _update_beam(delta: float) -> void:
	if beam_mi == null:
		return
	beam_t -= delta
	if beam_t <= 0.0 or not is_instance_valid(beam_owner) or beam_owner.dead or not is_instance_valid(beam_a):
		beam_mi.visible = false
		return
	var a: Vector3 = beam_owner.global_position + Vector3(0, 1.35, 0)
	var b: Vector3 = beam_a.global_position + Vector3(0, 1.0, 0)
	var d: Vector3 = b - a
	var l: float = maxf(0.1, d.length())
	var y: Vector3 = d / l
	var x: Vector3 = y.cross(Vector3.UP).normalized()
	beam_mi.visible = true
	beam_mi.global_transform = Transform3D(Basis(x, y * l, x.cross(y)), (a + b) / 2.0)
	if randf() < 0.7:
		_bit(b + _rv(0.1, -0.1, 0.1), -y * 6.0, 0.0, minf(0.4, l / 6.0), 0.09, _mat(Color(0.6, 0.02, 0.02, 0.95)))

# ---------------------------------------------------------------- cada cuadro
func _physics_process(_delta: float) -> void:
	if main.cine.active:
		return
	_tick_shots()
	_tick_fires()

func _process(delta: float) -> void:
	for i in range(bits.size() - 1, -1, -1):
		var b: Dictionary = bits[i]
		b.l -= delta
		if b.l <= 0.0:
			_guarda(b.n)
			bits.remove_at(i)
			continue
		b.v.y -= b.g * delta
		b.n.position += b.v * delta
		if b.has("arma") and is_instance_valid(b.arma):
			b.n.position = _hoja(b.arma)
		var queda: float = b.l / b.ml
		if b.has("humo"):
			b.v *= maxf(0.0, 1.0 - 2.2 * delta)
			b.n.scale = Vector3.ONE * b.s * (0.45 + 1.25 * (1.0 - queda * queda))
			b.n.material_override = b.humo[int(minf(1.0, 1.5 * queda) * (TENUE - 0.01))]
			continue
		if b.n.position.y < 0.04:
			b.n.position.y = 0.04
			b.v = Vector3(b.v.x * 0.5, -b.v.y * 0.3, b.v.z * 0.5)
			if b.has("gira"):
				b.gira *= 0.5
		if b.has("gira"):
			b.n.rotation += b.gira * delta
		b.n.scale = Vector3.ONE * b.s * minf(1.0, 2.5 * queda)
	for i in range(waves.size() - 1, -1, -1):
		var w: Dictionary = waves[i]
		w.t += delta
		var r: float = 0.6 + w.t * 15.0 * w.s
		w.n.scale = Vector3(r, 1, r)
		if w.t > 0.42:
			w.n.queue_free()
			waves.remove_at(i)
	_update_beam(delta)

func clear() -> void:
	for p in shots:
		p.n.queue_free()
	shots = []
	for f in fires:
		for s in f.flames:
			s.n.queue_free()
	fires = []
	beam_t = 0.0

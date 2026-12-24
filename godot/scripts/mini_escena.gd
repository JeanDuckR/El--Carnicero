class_name MiniEscena
extends Node3D
## La escena de cerca de cada minijuego: arma las piezas (modelos/est/mini_*), las luces y la cámara, y las mueve
## según cómo va la partida (mg = minigame.gd). Las bisagras vienen anotadas en herramientas/estructuras/minis.py;
## allá "arriba" es z y el frente mira a -y, por eso las medidas pasan por e().

const DIR := "res://modelos/est/"
const PIEZAS := {"gen": ["mini_gen"], "candado": ["mini_candado"], "cadenas": ["mini_corta"], "mecanismo": ["mini_palanca"], "tablas": ["mini_tablas", "mini_barra"],
	"baul": ["mini_baul", "mini_barra", "moneda"], "tarjeta": ["mini_tarjeta"], "muestras": ["mini_frascos", "mini_barra"], "valvula": ["mini_valvula"], "jaula": ["mini_jaula"], "panel": ["mini_panel"]}
const FRASCOS := [[-0.60, 0.115, 0.34], [-0.30, 0.100, 0.30], [0.0, 0.125, 0.37], [0.30, 0.105, 0.32], [0.60, 0.110, 0.28]]      # x, radio, alto
const ORDEN := [1, 3, 0, 4, 2]           # en qué orden se rompen

var mg: Node
var id: String
var m: Node3D
var cam: Camera3D
var t: float = 0.0
var av: float = 0.0            # avance suavizado, 0 a 1
var golpe: float = 0.0         # 1 al acertar y baja a 0
var falla: float = 0.0         # 1 al fallar y baja a 0
var fin: float = 0.0           # segundos desde que quedó resuelto
var pz: Dictionary = {}        # partes que se mueven
var caidas: Array = []         # cosas sueltas: {n, v, w, piso}
var _mats: Dictionary = {}
var _ojo: Vector3
var _mira: Vector3
var _clave: SpotLight3D
var _fuerza: float = 1.0
var _vio: int = 0              # aciertos ya dibujados
var _g: float = 0.0            # giro propio de cada escena
var _w: float = 0.0
var _pase: float = 9.0
var _rotos: int = 0
var _solto: bool = false       # ya se soltó lo que cae al ganar
static var _suave: GradientTexture2D

static func e(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, z, -y)

## Archivos que conviene tener cargados antes de abrir el minijuego.
static func archivos(q: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for n in PIEZAS.get(q, []):
		out.append(DIR + n + ".glb")
		for s in ["_c", "_n", "_o"]:
			for x in [".jpg", ".png"]:
				if ResourceLoader.exists(DIR + n + s + x):
					out.append(DIR + n + s + x)
					break
	return out

func arma(juego: Node, q: String) -> void:
	mg = juego
	id = q
	cam = Camera3D.new()
	cam.near = 0.05
	cam.far = 30.0
	add_child(cam)
	_ambiente()
	call("_arma_" + id)
	call("_mueve_" + id, 0.0)
	_camara_en(0.0)

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	t += dt
	golpe = maxf(0.0, golpe - dt * 3.2)
	falla = maxf(0.0, falla - dt * 2.6)
	if mg.ok:
		fin += dt
	var meta: float = 1.0 if mg.ok else (mg.p if mg.kind in ["ms", "hd"] else float(mg.n) / maxf(1.0, mg.need))
	av = lerpf(av, meta, 1.0 - exp(-dt * (16.0 if mg.kind == "ms" else 9.0)))
	call("_mueve_" + id, dt)
	_caen(dt)
	_camara_en(dt)
	if _clave != null:
		_clave.light_energy = _fuerza * (1.0 + sin(t * 11.0) * 0.012 + sin(t * 37.0) * 0.010 - falla * 0.35 * absf(sin(t * 60.0)))

## minigame.gd avisa cada vez que se presiona.
func toque(bien: bool) -> void:
	if bien:
		golpe = 1.0
	else:
		falla = 1.0
	if has_method("_toque_" + id):
		call("_toque_" + id, bien)

# ---------------------------------------------------------------- armado común
func _ambiente() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.012, 0.010, 0.010)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.52, 0.50, 0.56)
	env.ambient_light_energy = 0.30
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.sky = mg.main.env.sky             # el mismo reflejo del juego, que ya está listo
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.background_energy_multiplier = 0.85
	env.fog_enabled = true                # invisible: es para usar los mismos programas de la tarjeta gráfica que el mapa
	env.fog_density = 0.0
	env.fog_sky_affect = 0.0              # si no, tapa los reflejos
	cam.environment = env

func _camara(ojo: Vector3, mira: Vector3, campo: float) -> void:
	_ojo = ojo
	_mira = mira
	cam.fov = campo

func _camara_en(_dt: float) -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size if is_inside_tree() else Vector2(16, 9)
	var lejos: float = maxf(1.0, 1.62 / maxf(0.5, vp.x / maxf(1.0, vp.y)))
	var d: Vector3 = (_ojo - _mira) * lejos * (1.0 - 0.05 * av - 0.02 * golpe)
	var s := Vector3(sin(t * 0.61) * 0.010 + sin(t * 1.37) * 0.004, sin(t * 0.83 + 1.0) * 0.008, 0.0)
	var q: float = falla * 0.018 + golpe * 0.006
	s += Vector3(sin(t * 71.0), sin(t * 57.0 + 2.0), 0.0) * q
	cam.look_at_from_position(_mira + d + s, _mira + s * 0.35)

## Luz principal con sombra, contraluz de color y un relleno débil.
func _luces(de: Vector3, a: Vector3, col: Color, fuerza: float, contra: Vector3, ccol: Color, cfuerza: float, ancho: float = 34.0) -> void:
	_clave = SpotLight3D.new()
	_clave.light_color = col
	_clave.spot_range = 9.0
	_clave.spot_angle = ancho
	_clave.spot_attenuation = 0.6
	_clave.spot_angle_attenuation = 0.8
	_clave.shadow_enabled = true
	_clave.shadow_bias = 0.02
	_clave.shadow_normal_bias = 0.6
	_clave.shadow_blur = 1.4
	_fuerza = fuerza
	_clave.light_energy = fuerza
	add_child(_clave)
	_clave.look_at_from_position(de, a, Vector3.UP if absf((a - de).normalized().y) < 0.95 else Vector3.RIGHT)
	_foco(contra, ccol, cfuerza, 4.0)

func _foco(at: Vector3, col: Color, fuerza: float, alcance: float) -> OmniLight3D:
	var o := OmniLight3D.new()
	o.position = at
	o.light_color = col
	o.light_energy = fuerza
	o.omni_range = alcance
	o.omni_attenuation = 1.3
	add_child(o)
	return o

func _mat(n: String) -> Material:
	if n.begins_with("luz_"):
		return Est.mat(n)
	if not _mats.has(n):
		_mats[n] = Est._nuevo(n)
	return _mats[n]

func _modelo(n: String) -> Node3D:
	var o: Node3D = load(DIR + n + ".glb").instantiate()
	for mi in Art.meshes(o):
		for i in range(mi.mesh.get_surface_count()):
			var q: Material = mi.mesh.surface_get_material(i)
			if q != null and q.resource_name != "":
				mi.set_surface_override_material(i, _mat(q.resource_name.get_slice(".", 0)))
	add_child(o)
	return o

func _parte(n: String, eje: Vector3 = Vector3.ZERO) -> Node3D:
	pz[n] = Est.bisagra(m, n, eje)
	return pz[n]

func _tinte(n: String, col: Color) -> void:
	for mi in Art.meshes(pz[n]):
		var q: Material = mi.get_surface_override_material(0).duplicate()
		q.albedo_color = col
		mi.set_surface_override_material(0, q)

## Pared o piso con una de las texturas del mapa (metros = lo que mide una repetición).
func _plano(mat_n: String, ancho: float, alto: float, metros: float, donde: Transform3D, tono: float = 1.0, corre: Vector2 = Vector2.ZERO) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var p := [Vector3(-ancho / 2, -alto / 2, 0), Vector3(ancho / 2, -alto / 2, 0), Vector3(ancho / 2, alto / 2, 0), Vector3(-ancho / 2, alto / 2, 0)]
	for i in [0, 2, 1, 0, 3, 2]:
		st.set_normal(Vector3.BACK)
		st.set_tangent(Plane(1, 0, 0, 1))
		st.set_color(Color(tono, tono, tono))
		st.set_uv(Vector2(p[i].x + corre.x, -p[i].y - corre.y) / metros)
		st.add_vertex(p[i])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = Est.mat(mat_n)
	mi.transform = donde
	add_child(mi)

func _muro(mat_n: String, z: float, metros: float = 2.4, tono: float = 0.8) -> void:
	_plano(mat_n, 9.0, 5.0, metros, Transform3D(Basis.IDENTITY, Vector3(0, 0.4, z)), tono)

func _piso(mat_n: String, y: float, metros: float = 2.4, tono: float = 0.8) -> void:
	_plano(mat_n, 9.0, 6.0, metros, Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(0, y, 0.0)), tono)

## Pilotos rojo y verde del tablero, con su resplandor.
func _pilotos(rojo: Vector3, verde: Vector3) -> void:
	for q in [["luzr", rojo, Color(0.85, 0.10, 0.05)], ["luzv", verde, Color(0.12, 0.75, 0.22)]]:
		_parte(q[0])
		var h := Est.halo(q[2], 0.16)
		h.position = q[1] + Vector3(0, 0, 0.03)
		pz[q[0]].add_child(h)

func _prende() -> void:
	pz.luzv.visible = mg.ok
	pz.luzr.visible = not mg.ok and (falla <= 0.0 or fmod(t, 0.14) < 0.07)

## Una pieza que queda suelta y cae.
func _suelta(n: Node3D, v: Vector3, w: Vector3, piso: float = -99.0) -> void:
	caidas.append({"n": n, "v": v, "w": w, "piso": piso})

func _caen(dt: float) -> void:
	for c in caidas:
		c.v.y -= 7.5 * dt
		c.n.position += c.v * dt
		if c.w.length() > 0.01:
			c.n.rotate((c.w as Vector3).normalized(), c.w.length() * dt)
		if c.n.position.y < c.piso:
			c.n.position.y = c.piso
			c.v = Vector3(c.v.x * 0.4, absf(c.v.y) * 0.22, c.v.z * 0.4)
			c.w = c.w * 0.25
	for i in range(caidas.size() - 1, -1, -1):          # las astillas se borran cuando salen de la vista
		if caidas[i].n.position.y < -1.6 and caidas[i].n.has_meta("resto"):
			caidas[i].n.queue_free()
			caidas.remove_at(i)

# ---------------------------------------------------------------- partículas
static func bolita() -> Texture2D:
	if _suave == null:
		_suave = GradientTexture2D.new()
		_suave.width = 64
		_suave.height = 64
		_suave.fill = GradientTexture2D.FILL_RADIAL
		_suave.fill_from = Vector2(0.5, 0.5)
		_suave.fill_to = Vector2(0.5, 0.0)
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.38), Color(1, 1, 1, 0)])
		_suave.gradient = g
	return _suave

func _nube_mat(suma: bool) -> StandardMaterial3D:
	var k: String = "_nube_%s" % suma
	if not _mats.has(k):
		_mats[k] = Tipos.cartel(Color.WHITE, bolita(), suma)
	return _mats[k]

func _particulas(n: int, at: Vector3, vida: float, una: bool, malla: Mesh, col: Gradient) -> CPUParticles3D:
	var c := CPUParticles3D.new()
	c.amount = n
	c.position = at
	c.lifetime = vida
	c.one_shot = una
	c.explosiveness = 0.95 if una else 0.0
	c.mesh = malla
	c.color_ramp = col
	c.local_coords = false
	add_child(c)
	if una:
		c.finished.connect(c.queue_free)
	c.emitting = true
	return c

static func _rampa(c0: Color, c1: Color, c2: Color) -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	g.colors = PackedColorArray([c0, c1, c2])
	return g

func _chispas(at: Vector3, hacia: Vector3, n: int = 26, vel: float = 2.4, azul: bool = false) -> void:
	var b := BoxMesh.new()
	b.size = Vector3(0.0045, 0.030, 0.0045)
	b.material = Tipos.plano(Color.WHITE)
	var c := _particulas(n, at, 0.55, true, b, _rampa(Color(2.0, 2.2, 3.0) if azul else Color(3.0, 2.4, 1.2), Color(0.5, 0.9, 2.4) if azul else Color(2.4, 1.0, 0.2), Color(0.4, 0.05, 0.0, 1.0)))
	c.direction = hacia
	c.spread = 55.0
	c.initial_velocity_min = vel * 0.35
	c.initial_velocity_max = vel
	c.gravity = Vector3(0, -6.0, 0)
	c.particle_flag_align_y = true
	c.scale_amount_min = 0.5
	c.scale_amount_max = 1.3
	var o := _foco(at + hacia * 0.20, Color(0.5, 0.7, 1.0) if azul else Color(1.0, 0.7, 0.35), 0.5 + 0.012 * n, 1.6)
	create_tween().tween_property(o, "light_energy", 0.0, 0.28).finished.connect(o.queue_free)

func _humo(at: Vector3, hacia: Vector3, n: int, vida: float, una: bool, col: Color, lado: float, vel: float) -> CPUParticles3D:
	var q := QuadMesh.new()
	q.size = Vector2(lado, lado)
	q.material = _nube_mat(false)
	var ra: Gradient = _rampa(Color(col, 0.0), Color(col, col.a), Color(col, 0.0))
	ra.offsets = PackedFloat32Array([0.0, 0.07, 1.0])          # se ve desde que sale
	var c := _particulas(n, at, vida, una, q, ra)
	c.explosiveness = 0.75 if una else 0.0
	c.direction = hacia
	c.spread = 16.0
	c.initial_velocity_min = vel * 0.6
	c.initial_velocity_max = vel
	c.gravity = Vector3(0, 0.25, 0)
	c.damping_min = vel * 0.5
	c.damping_max = vel * 0.8
	var cr := Curve.new()
	cr.add_point(Vector2(0, 0.25))
	cr.add_point(Vector2(1, 1.0))
	c.scale_amount_curve = cr
	c.angle_max = 360.0
	return c

## Pedazos sólidos que saltan girando: astillas, vidrios, gotas. (mallas = varias formas para que no salgan iguales)
func _pedazos(at: Vector3, hacia: Vector3, n: int, mallas: Array, vel: float, desde: float = 0.05) -> void:
	for i in range(n):
		var o := MeshInstance3D.new()
		o.mesh = mallas[i % mallas.size()]
		o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		o.set_meta("resto", true)
		o.position = at + _azar() * desde
		o.rotation = _azar() * PI
		o.scale = Vector3.ONE * randf_range(0.35, 1.25)
		add_child(o)
		_suelta(o, (hacia.normalized() * 0.9 + _azar() * 0.8) * vel * randf_range(0.35, 1.0), _azar() * 14.0)

static func _azar() -> Vector3:
	return Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1))

func _polvo(col: Color = Color(1.0, 0.86, 0.66, 0.30)) -> void:
	var q := QuadMesh.new()
	q.size = Vector2(0.011, 0.011)
	q.material = _nube_mat(true)
	var c := _particulas(46, Vector3(0.1, 0.1, 0.45), 9.0, false, q, _rampa(Color(col, 0.0), col, Color(col, 0.0)))
	c.preprocess = 8.0
	c.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	c.emission_box_extents = Vector3(1.0, 0.55, 0.45)
	c.direction = Vector3(0.3, 0.4, 0)
	c.spread = 180.0
	c.initial_velocity_min = 0.005
	c.initial_velocity_max = 0.035
	c.gravity = Vector3.ZERO
	c.scale_amount_min = 0.4
	c.scale_amount_max = 1.2

func _astilla(col: Color, lado: Vector3) -> Array:
	var clave: String = "_astilla_%s" % lado
	if not _mats.has(clave):
		var out: Array = []
		for i in range(3):
			var b := PrismMesh.new()              # una punta afilada, no un ladrillo
			b.size = Vector3(lado.y * (1.0 + 0.6 * i), lado.x * (1.0 - 0.22 * i), lado.z)
			b.left_to_right = 0.2 + 0.3 * i
			b.material = Tipos.solido(col * (0.75 + 0.25 * i))
			out.append(b)
		_mats[clave] = out
	return _mats[clave]

## Pedazos de vidrio: triángulos de distinta forma.
func _cristales() -> Array:
	if not _mats.has("_cristales"):
		var out: Array = []
		for q in [[0.050, 0.062, 0.2], [0.034, 0.070, 0.8], [0.058, 0.036, 0.45], [0.022, 0.050, 0.6]]:
			var b := PrismMesh.new()
			b.size = Vector3(q[0], q[1], 0.0035)
			b.left_to_right = q[2]
			b.material = _vidrio(Color(0.85, 1.0, 0.95, 0.22), 0.7, 0.05, 4)
			out.append(b)
		_mats["_cristales"] = out
	return _mats["_cristales"]

# ---------------------------------------------------------------- mallas de vidrio
static func _vidrio(tinte: Color, canto: float, luz: float = 0.0, orden: int = 0) -> ShaderMaterial:
	var s := ShaderMaterial.new()
	s.shader = load("res://scripts/vidrio.gdshader")
	s.set_shader_parameter("tinte", tinte)
	s.set_shader_parameter("canto", canto)
	s.set_shader_parameter("luz", luz)
	s.render_priority = orden
	return s

## Perfil (radio, alto) girado en el eje y. roto = el borde de arriba queda a distintas alturas.
static func _torno(perfil: Array, seg: int = 28, roto: float = 0.0, semilla: int = 1) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rn := RandomNumberGenerator.new()
	rn.seed = semilla
	var alt: Array = []
	for j in range(seg):
		alt.append(rn.randf_range(-roto, roto * 0.35) if j % 2 == 0 else rn.randf_range(-roto * 0.5, roto))
	var p := func(i: int, j: int) -> Vector3:
		var q: Vector2 = perfil[i]
		var a: float = TAU * j / seg
		return Vector3(cos(a) * q.x, q.y + (alt[j % seg] if i == perfil.size() - 1 else 0.0), -sin(a) * q.x)
	for i in range(perfil.size() - 1):
		for j in range(seg):
			var a: Vector3 = p.call(i, j)
			var b: Vector3 = p.call(i, j + 1)
			var c: Vector3 = p.call(i + 1, j + 1)
			var d: Vector3 = p.call(i + 1, j)
			st.set_smooth_group(0)
			for v in [a, c, b, a, d, c]:
				st.add_vertex(v)
	st.index()
	st.generate_normals()
	return st.commit()

static func _inst(padre: Node3D, me: Mesh, mt: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = me
	mi.material_override = mt
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(mi)
	return mi

# ---------------------------------------------------------------- 1. generador
func _arma_gen() -> void:
	m = _modelo("mini_gen")
	_parte("volante", e(0, -0.02, 0.30))
	_parte("mango", e(0.19, -0.268, 0.46))
	_pilotos(e(0.395, -0.075, 0.245), e(0.455, -0.075, 0.245))
	var cy := CylinderMesh.new()
	cy.top_radius = 0.0060
	cy.bottom_radius = 0.0060
	cy.height = 1.0
	cy.radial_segments = 8
	pz.cuerda = _inst(self, cy, Figure.mat(Color(0.33, 0.26, 0.16)))
	pz.cuerda.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_muro("s_bloque", -0.75, 2.2, 0.75)
	_piso("s_hormigon", -0.03, 2.4, 0.75)
	_camara(e(0.20, -1.98, 0.60), e(0.06, 0.0, 0.350), 35.0)
	_luces(e(-1.1, -1.7, 1.75), e(0.02, 0, 0.30), Color(1.0, 0.86, 0.68), 3.4, e(1.3, 0.2, 0.95), Color(1.0, 0.42, 0.20), 1.5)
	_polvo()

func _toque_gen(bien: bool) -> void:
	_pase = 0.0
	_w += 26.0 if bien else 5.0
	if bien:
		_humo(e(-0.42, -0.02, 0.56), Vector3(-0.1, 1, 0.1), 14, 1.6, true, Color(0.30, 0.29, 0.28, 0.42), 0.30, 0.7)

func _mueve_gen(dt: float) -> void:
	_pase += dt
	var tir: float = 0.0
	if _pase < 0.12:
		tir = _pase / 0.12
	elif _pase < 0.60:
		tir = 1.0 - smoothstep(0.0, 1.0, (_pase - 0.12) / 0.48)
	if falla > 0.0 and golpe <= 0.0:
		tir *= 0.35
	var va := Vector3(0.42, -0.30, 0.86) * 0.62        # hacia el jugador
	pz.mango.position = e(0.19, -0.268, 0.46) + va * tir + Vector3(0, -0.004, 0) * sin(t * 2.1)
	pz.mango.rotation.z = -0.35 * tir
	var a: Vector3 = e(0.192, -0.266, 0.459)
	var b: Vector3 = pz.mango.position
	pz.cuerda.visible = a.distance_to(b) > 0.01
	if pz.cuerda.visible:
		pz.cuerda.transform = Transform3D(Basis(Quaternion(Vector3.UP, (b - a).normalized())) * Basis.from_scale(Vector3(1, a.distance_to(b), 1)), (a + b) / 2.0)
	if mg.ok:
		_w = lerpf(_w, 46.0, 1.0 - exp(-dt * 6.0))
		m.position = Vector3(sin(t * 83.0), sin(t * 97.0) * 0.8, 0.0) * 0.0035
		if not pz.has("escape"):
			pz.escape = _humo(e(-0.42, -0.02, 0.56), Vector3(-0.1, 1, 0.1), 26, 1.1, false, Color(0.34, 0.33, 0.32, 0.40), 0.32, 1.1)
	else:
		_w *= exp(-dt * 1.3)
		m.position = Vector3(sin(t * 60.0), sin(t * 71.0), 0.0) * 0.0025 * golpe
	pz.volante.rotation.z -= _w * dt
	_prende()

# ---------------------------------------------------------------- 2. candado
func _arma_candado() -> void:
	m = _modelo("mini_candado")
	var eje: Vector3 = e(0, -0.036, -0.075)
	_parte("pintura")
	_parte("arco")
	_parte("llave", eje)
	_parte("llave_color", eje)
	for i in range(3):
		_parte("perno%d" % i)
		_parte("resorte%d" % i, e(0, 0, 0.134))
		var h := Est.halo(Color(0.10, 0.70, 0.22), 0.13)
		h.position = e((i - 1) * 0.12, -0.075, -0.010)
		m.add_child(h)
		pz["brillo%d" % i] = h
	var c := Color(0.74, 0.49, 0.12)
	if mg.detalle.contains("rojo"):
		c = Color(0.62, 0.07, 0.045)
	elif mg.detalle.contains("azul"):
		c = Color(0.08, 0.17, 0.46)
	_tinte("pintura", c)
	_tinte("llave_color", c)
	_muro("s_chapa", -0.42, 1.6, 0.55)
	_camara(e(0.34, -2.08, 0.24), e(0.12, 0.0, 0.125), 35.0)
	_luces(e(-1.0, -1.6, 1.3), e(0.08, 0, 0.05), Color(1.0, 0.90, 0.76), 3.3, e(1.2, -0.3, 0.9), Color(0.45, 0.62, 1.0), 1.4)
	_foco(e(0.0, -0.5, 0.03), Color(1.0, 0.86, 0.60), 0.55, 0.9)
	_polvo()

func _mueve_candado(dt: float) -> void:
	var falta: float = 0.36 * (1.0 - av) + falla * 0.012 * sin(t * 63.0)
	var giro: float = 0.0
	if mg.ok:
		giro = smoothstep(0.10, 0.34, fin) * 1.35
		var q: float = clampf((fin - 0.36) / 0.22, 0.0, 1.0)
		pz.arco.position.y = 0.085 * (1.0 - pow(1.0 - q, 3.0)) + 0.012 * sin(q * PI)
		pz.arco.rotation.y = -0.5 * smoothstep(0.55, 0.95, fin)
	for n in ["llave", "llave_color"]:
		pz[n].position = e(falta, -0.036, -0.075)
		pz[n].rotation.x = giro
	for i in range(3):
		var sube: float = 0.0
		for j in range(3):
			sube = maxf(sube, 1.0 - smoothstep(0.012, 0.050, absf((j - 1) * 0.12 + falta - (i - 1) * 0.12)))
		pz["perno%d" % i].position.y = sube * 0.025
		pz["resorte%d" % i].scale.y = (0.118 - sube * 0.025) / 0.118
		var b: float = smoothstep(0.80, 1.0, sube)
		pz["brillo%d" % i].visible = b > 0.02
		pz["brillo%d" % i].scale = Vector3.ONE * (b * (0.85 + 0.15 * sin(t * 6.0 + i)))
	m.rotation = Vector3(sin(t * 0.9) * 0.012, sin(t * 0.7) * 0.030 + falla * 0.05 * sin(t * 40.0), sin(t * 1.1) * 0.010 + golpe * 0.02 * sin(t * 50.0))
	if _vio < mg.n:
		_chispas(e(0.14, -0.10, -0.05), Vector3(0.2, 0.5, 0.8), 9, 1.0)
	_vio = mg.n

# ---------------------------------------------------------------- 3. cadenas
func _arma_cadenas() -> void:
	m = _modelo("mini_corta")
	for q in ["arriba", "abajo", "sano", "roto"]:
		_parte(q)
	pz.corta = Node3D.new()
	add_child(pz.corta)
	for q in [["quijada_i", -0.055, -0.115], ["quijada_d", 0.055, -0.115], ["mango_i", -0.040, -0.21], ["mango_d", 0.040, -0.21], ["cuerpo", 0.0, 0.0]]:
		var n: Node3D = _parte(q[0], e(0.0475 + q[1], q[2], 0))
		m.remove_child(n)
		pz.corta.add_child(n)
	_muro("s_chapa", -0.80, 1.8, 0.5)
	_camara(e(0.30, -1.42, 0.80), e(0.045, -0.22, -0.02), 37.0)
	_luces(e(-0.9, -1.3, 1.7), e(0.04, -0.15, 0), Color(1.0, 0.90, 0.78), 3.4, e(1.0, 0.45, 0.5), Color(0.50, 0.65, 1.0), 1.8)
	_foco(e(-0.8, 0.3, -0.5), Color(1.0, 0.35, 0.15), 1.0, 2.4)
	_polvo()

func _toque_cadenas(_bien: bool) -> void:
	if mg.p > 0.40:
		_chispas(e(0.0475, -0.02, 0.012), Vector3(randf_range(-0.6, 0.6), 0.7, 0.6), 6, 1.4)

func _mueve_cadenas(_dt: float) -> void:
	var o: float = 1.0 - av
	var tem: float = golpe * 0.012 * sin(t * 90.0)
	pz.quijada_i.rotation.y = deg_to_rad(17.0) * o + tem
	pz.quijada_d.rotation.y = -deg_to_rad(17.0) * o - tem
	pz.mango_i.rotation.y = -deg_to_rad(13.0) * o + tem * 2.0
	pz.mango_d.rotation.y = deg_to_rad(13.0) * o - tem * 2.0
	pz.corta.position = Vector3(sin(t * 1.3) * 0.003, sin(t * 1.7) * 0.004 - golpe * 0.004, 0.0)
	pz.roto.visible = mg.ok
	pz.sano.visible = not mg.ok
	if mg.ok:
		if not _solto:
			_solto = true
			_suelta(pz.abajo, Vector3(-0.15, -0.3, 0.1), Vector3(0.4, 0.2, -0.5))
			_chispas(e(0.0475, -0.02, 0), Vector3(0.1, 0.5, 0.8), 60, 3.4)
		var a: float = 0.16 * sin(fin * 9.0) * exp(-fin * 1.6)
		for n in ["arriba", "roto"]:
			pz[n].rotation = Vector3(a * 0.5, 0, a)
			pz[n].position = Vector3(0, 0.03 * smoothstep(0.0, 0.1, fin), 0)
		pz.corta.position.z = 0.10 * smoothstep(0.0, 0.25, fin)
	else:
		var j: float = golpe * 0.004
		for n in ["arriba", "abajo", "sano"]:
			pz[n].position = Vector3(sin(t * 77.0) * j, 0, cos(t * 69.0) * j)

# ---------------------------------------------------------------- 4. mecanismo
func _arma_mecanismo() -> void:
	m = _modelo("mini_palanca")
	_parte("palanca", e(-0.20, 0, 0))
	_parte("engrane1", e(-0.20, 0, 0))
	_parte("engrane2", e(-0.4075, 0, 0.222))
	_parte("engrane3", e(-0.396, 0, -0.216))
	_pilotos(e(0.455, -0.055, -0.33), e(0.525, -0.055, -0.33))
	pz.vapor = _humo(e(0.60, -0.06, 0.25), Vector3(-0.1, 1, 0.3), 22, 0.9, false, Color(0.80, 0.82, 0.84, 0.30), 0.26, 1.0)
	_muro("s_ladrillo", -0.07, 2.2, 0.6)
	_camara(e(0.42, -2.24, 0.12), e(0.34, 0.0, 0.035), 35.0)
	_luces(e(-1.0, -1.7, 1.3), e(0.05, 0, 0), Color(1.0, 0.88, 0.70), 3.6, e(1.5, -0.7, 0.8), Color(1.0, 0.45, 0.22), 1.3)
	_polvo()

func _mueve_mecanismo(dt: float) -> void:
	var tem: float = (0.010 if mg.inz else 0.004) * sin(t * 58.0) * (1.0 if mg.hold else 0.0)
	_g = lerpf(_g, (1.0 if mg.hold else 0.0) * 0.05, 1.0 - exp(-dt * 12.0))
	var a: float = deg_to_rad(44.0 - 88.0 * av) - _g + tem
	if mg.ok:
		a -= 0.10 * sin(minf(fin * 14.0, PI))
	pz.palanca.rotation.z = a
	pz.engrane1.rotation.z = a
	pz.engrane2.rotation.z = -a * 24.0 / 13.0 + 0.13
	pz.engrane3.rotation.z = -a * 24.0 / 12.0 + 0.10
	pz.vapor.emitting = mg.x > mg.z + mg.zw * 0.5 or mg.ok
	if mg.ok and _vio == 0:
		_vio = 1
		_chispas(e(-0.02, -0.12, -0.18), Vector3(0.3, 0.4, 1), 24, 2.0)
	_prende()

# ---------------------------------------------------------------- 5. tablas
func _arma_tablas() -> void:
	m = _modelo("mini_tablas")
	for i in range(3):
		_parte("tabla%d" % i, e(0.61, -0.02, [0.205, -0.005, -0.21][i]))
	pz.barra = _modelo("mini_barra")
	# la pared deja libre el hueco de la trampilla
	for q in [[Vector3(-2.55, 0, -0.05), 4.0, 4.0], [Vector3(2.55, 0, -0.05), 4.0, 4.0], [Vector3(0, 1.36, -0.05), 1.12, 2.0], [Vector3(0, -1.36, -0.05), 1.12, 2.0]]:
		_plano("s_madera", q[1], q[2], 1.6, Transform3D(Basis.IDENTITY, q[0]), 0.45, Vector2(q[0].x, q[0].y))
	_camara(e(0.02, -1.98, -0.22), e(-0.02, 0.0, 0.02), 35.0)
	_luces(e(0.9, -1.6, 1.2), e(0, 0, 0), Color(1.0, 0.84, 0.62), 3.3, e(-1.2, -0.7, -0.6), Color(0.45, 0.58, 0.95), 1.2)
	_polvo()

func _toque_tablas(_bien: bool) -> void:
	if randf() < 0.6:
		var i: int = mini(2, _rotos)
		_pedazos(e(-0.55, -0.08, [0.25, -0.005, -0.21][i]), Vector3(-0.3, 0.6, 1.0), 5, _astilla(Color(0.50, 0.36, 0.22), Vector3(0.05, 0.007, 0.010)), 1.3)

func _mueve_tablas(_dt: float) -> void:
	var u: float = 0.0
	for i in range(3):
		if i < _rotos:
			continue
		var q: float = clampf(av * 3.0 - i, 0.0, 1.0)
		var b: Node3D = pz["tabla%d" % i]
		if q > 0.965 or mg.ok:                # se soltó y ya no vuelve
			_rotos = i + 1
			b.position += Vector3(0, 0, 0.05)
			_suelta(b, Vector3(-0.55 + 0.5 * i, 0.35, 0.80), Vector3(1.0, 1.2, -2.2 + i))
			_pedazos(e(0.55, -0.08, [0.21, -0.05, -0.18][i]), Vector3(0.1, 0.4, 1.0), 16, _astilla(Color(0.50, 0.36, 0.22), Vector3(0.06, 0.008, 0.012)), 1.9)
			_humo(e(0, -0.05, [0.2, 0, -0.2][i]), Vector3(0, 0.2, 1), 10, 1.0, true, Color(0.55, 0.45, 0.34, 0.25), 0.5, 0.5)
			continue
		if i == _rotos:
			u = q
			b.rotation.y = deg_to_rad(21.0) * q + golpe * 0.030 * sin(t * 45.0)
			b.rotation.z = -deg_to_rad(3.0) * q
	# la uña de la barra bajo la punta izquierda de la tabla de turno
	var k: int = mini(_rotos, 2)
	var fi: float = deg_to_rad(10.0 + 34.0 * u + golpe * 9.0)
	var ex := Vector3(-cos(fi), -0.10, sin(fi)).normalized()
	var ey := Vector3(-sin(fi), 0.0, -cos(fi)).normalized()
	var bs := Basis(ex, ey, ex.cross(ey)).orthonormalized()
	var at: Vector3 = e(-0.575, -0.030 - 0.10 * u, [0.17, 0.055, -0.235][k]) + Vector3(-0.02, 0, 0)
	if mg.ok:
		at += Vector3(-0.8, -0.5, 0.6) * smoothstep(0.05, 0.6, fin)
	var antes: Transform3D = pz.barra.transform
	var va := Transform3D(bs, at)
	pz.barra.transform = va if t < 0.05 else antes.interpolate_with(va, 0.35)

# ---------------------------------------------------------------- 6. baúl
func _arma_baul() -> void:
	m = _modelo("mini_baul")
	_parte("tapa", e(0, 0.33, 0.44))
	_parte("aldaba", e(0, 0.33, 0.44))
	_parte("candado")
	pz.barra = _modelo("mini_barra")
	var rn := RandomNumberGenerator.new()
	rn.seed = 5
	var me: Mesh = Est.malla("moneda")
	for i in range(46):
		var c := MeshInstance3D.new()
		c.mesh = me
		var x: float = rn.randf_range(-0.44, 0.44)
		var y: float = rn.randf_range(-0.24, 0.24)
		c.position = e(x, y, 0.300 + 0.10 * maxf(0.0, 1.0 - Vector2(x / 0.46, y / 0.26).length()) + rn.randf() * 0.02)
		c.rotation = Vector3(-PI / 2 + rn.randf_range(-0.5, 0.5), rn.randf() * TAU, rn.randf_range(-0.5, 0.5))
		c.scale = Vector3.ONE * 0.62
		m.add_child(c)
	pz.oro = _foco(e(0, -0.04, 0.56), Color(1.0, 0.68, 0.34), 0.0, 1.7)
	_muro("s_atico", -1.0, 2.6, 0.7)
	_piso("s_piso_atico", 0.0, 2.2, 0.8)
	_camara(e(0.42, -2.10, 1.10), e(0.06, 0.0, 0.33), 35.0)
	_luces(e(-1.0, -1.6, 1.9), e(0, -0.1, 0.3), Color(1.0, 0.85, 0.64), 3.4, e(1.4, 0.4, 1.0), Color(0.42, 0.55, 1.0), 1.4)
	_polvo()

func _toque_baul(bien: bool) -> void:
	_pedazos(e(0.27, -0.36, 0.46), Vector3(0.2, 0.5, 1.0), 14 if bien else 5, _astilla(Color(0.36, 0.20, 0.11), Vector3(0.045, 0.007, 0.010)), 1.6)
	if bien:
		_chispas(e(0.02, -0.40, 0.36), Vector3(0, 0.4, 1), 14, 1.6)

func _mueve_baul(_dt: float) -> void:
	var ab: float = deg_to_rad(1.0 + 10.0 * av) + golpe * 0.05 * absf(sin(t * 20.0)) + falla * 0.012 * sin(t * 60.0)
	var baja: float = 0.10 + 0.32 * av + golpe * 0.10
	if mg.ok:
		var q: float = smoothstep(0.0, 1.0, clampf((fin - 0.05) / 0.55, 0.0, 1.0))
		ab = lerpf(ab, deg_to_rad(82.0), q)
		if not _solto:
			_solto = true
			_suelta(pz.candado, Vector3(0.25, 0.7, 0.9), Vector3(3.0, 1.0, 4.0))
			_chispas(e(0, -0.42, 0.36), Vector3(0, 0.6, 1), 34, 2.4)
			_suelta(pz.barra, Vector3(0.5, 0.2, 0.9), Vector3(1.0, -1.0, -2.0))
		pz.oro.light_energy = 1.25 * smoothstep(0.10, 0.6, fin)
		if fin > 0.2 and _vio < 90:
			_vio = 90
			var g := QuadMesh.new()
			g.size = Vector2(0.03, 0.03)
			g.material = _nube_mat(true)
			var c := _particulas(40, e(0, -0.05, 0.42), 1.3, true, g, _rampa(Color(1.6, 1.2, 0.4, 0.0), Color(1.6, 1.1, 0.35, 0.9), Color(1.2, 0.6, 0.1, 0.0)))
			c.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			c.emission_box_extents = Vector3(0.42, 0.02, 0.2)
			c.direction = Vector3.UP
			c.spread = 25.0
			c.initial_velocity_min = 0.2
			c.initial_velocity_max = 0.8
			c.gravity = Vector3(0, -0.3, 0)
	pz.tapa.rotation.x = -ab
	pz.aldaba.rotation.x = -ab
	if not mg.ok:
		pz.candado.position = Vector3(0, 0.33 * sin(ab) * 1.2, 0)
		pz.candado.rotation = Vector3(0.0, 0.0, golpe * 0.10 * sin(t * 24.0) + falla * 0.05 * sin(t * 50.0))
		var ex := Vector3(0.34, -baja, 1.0).normalized()
		var ez := ex.cross(Vector3.DOWN).normalized()
		var ey := ez.cross(ex).normalized()
		pz.barra.transform = Transform3D(Basis(ex, ey, ez), e(0.255, -0.318, 0.452 + 0.30 * sin(ab)))

# ---------------------------------------------------------------- 7. tarjeta
func _arma_tarjeta() -> void:
	m = _modelo("mini_tarjeta")
	_parte("tarjeta")
	_parte("luza")
	_pilotos(e(-0.135, -0.12, 0.290), e(-0.055, -0.12, 0.290))
	var l := Label3D.new()
	l.font = Ui.letra("maquina")
	l.font_size = 52
	l.pixel_size = 0.00062
	l.outline_size = 0
	l.modulate = Color(0.35, 1.0, 0.50)
	l.line_spacing = -8.0
	l.position = e(-0.03, -0.1045, 0.195)
	add_child(l)
	pz.letrero = l
	_foco(e(-0.03, -0.30, 0.20), Color(0.30, 1.0, 0.45), 0.07, 0.6)
	_muro("s_lab", -0.02, 1.5, 0.50)
	_camara(e(-0.94, -1.36, 0.22), e(0.075, -0.06, 0.025), 35.0)
	_luces(e(-0.5, -1.9, 1.5), e(0.05, 0, 0), Color(1.0, 0.95, 0.86), 1.9, e(1.1, -0.9, 0.3), Color(0.35, 1.0, 0.60), 0.45, 26.0)
	_polvo(Color(0.8, 1.0, 0.9, 0.22))
	_pase = 9.0

func _toque_tarjeta(_bien: bool) -> void:
	_pase = 0.0

func _mueve_tarjeta(dt: float) -> void:
	_pase += dt
	var y: float = 0.40 + sin(t * 1.9) * 0.012
	if _pase < 0.22:
		y = lerpf(0.40, -0.42, smoothstep(0.0, 1.0, _pase / 0.22))
	elif mg.ok:
		y = -0.42 - 0.25 * smoothstep(0.22, 0.8, _pase)
	elif _pase < 0.85:
		y = lerpf(-0.42, 0.40, smoothstep(0.35, 0.85, _pase))
	pz.tarjeta.position = Vector3(0, y, 0.05 * smoothstep(0.0, 0.3, y))
	pz.tarjeta.rotation.z = 0.0
	_prende()
	pz.luza.visible = not mg.ok and falla <= 0.0 and fmod(t, 0.9) < 0.45
	pz.luzr.visible = not mg.ok and (falla > 0.0 and fmod(t, 0.16) < 0.08 or falla <= 0.0)
	pz.letrero.text = "ACCESO\nCONCEDIDO" if mg.ok else ("ERROR\nREPITA" if falla > 0.0 else "DESLICE LA\nTARJETA" + ("_" if fmod(t, 0.8) < 0.4 else " "))
	pz.letrero.modulate = Color(1.0, 0.35, 0.25) if falla > 0.0 and not mg.ok else Color(0.35, 1.0, 0.50)

# ---------------------------------------------------------------- 8. muestras
func _arma_muestras() -> void:
	m = _modelo("mini_frascos")
	pz.barra = _modelo("mini_barra")
	var vid := _vidrio(Color(0.80, 0.96, 0.90, 0.05), 0.60, 0.05, 3)
	var liq := _vidrio(Color(0.10, 0.50, 0.22, 0.20), 0.26, 0.07, 1)
	for i in range(5):
		var x: float = FRASCOS[i][0]
		var r: float = FRASCOS[i][1]
		var h: float = FRASCOS[i][2]
		_parte("tapa%d" % i, e(x, 0, 0))
		_parte("bicho%d" % i, e(x, 0, 0))
		var f := Node3D.new()
		f.position = e(x, 0, 0)
		add_child(f)
		_inst(f, _torno([Vector2(0.001, 0.010), Vector2(r * 0.94, 0.010), Vector2(r * 0.94, h * 0.80), Vector2(0.001, h * 0.80)], 30), liq)
		_inst(f, _torno([Vector2(0.001, 0.0), Vector2(r * 0.93, 0.0), Vector2(r * 0.985, 0.006), Vector2(r, 0.016), Vector2(r, h * 0.78), Vector2(r * 0.985, h * 0.83), Vector2(r * 0.92, h * 0.875), Vector2(r * 0.87, h * 0.90), Vector2(r * 0.87, h * 0.95)], 30), vid)
		pz["vidrio%d" % i] = f
		var c := _foco(e(x, -0.02, h * 0.35), Color(0.25, 1.0, 0.45), 0.11, 0.42)
		pz["luz%d" % i] = c
	_muro("s_lab", -0.26, 1.5, 0.42)
	_camara(e(0.0, -1.98, 0.50), e(0.0, 0.0, 0.135), 34.0)
	_luces(e(-1.2, -1.5, 1.5), e(0, 0, 0.1), Color(1.0, 0.94, 0.84), 2.0, e(1.3, -0.6, 0.7), Color(0.30, 1.0, 0.50), 0.55, 40.0)
	_polvo(Color(0.7, 1.0, 0.8, 0.20))

func _toque_muestras(_bien: bool) -> void:
	_pase = 0.0

func _rompe(i: int) -> void:
	var x: float = FRASCOS[i][0]
	var r: float = FRASCOS[i][1]
	var h: float = FRASCOS[i][2]
	for c in pz["vidrio%d" % i].get_children():
		c.queue_free()
	var vid := _vidrio(Color(0.80, 0.96, 0.90, 0.10), 0.75, 0.06, 3)
	_inst(pz["vidrio%d" % i], _torno([Vector2(0.001, 0.0), Vector2(r * 0.94, 0.0), Vector2(r, 0.016), Vector2(r, h * 0.16)], 26, h * 0.12, i + 3), vid)
	# charco que se estira por la repisa
	var ch := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.62, 0.40)
	var mt := Est.pintura(bolita(), 0.08, Color(0.03, 0.16, 0.06))
	mt.albedo_color = Color(0.14, 0.62, 0.26, 0.95)
	q.material = mt
	ch.mesh = q
	ch.rotation.x = -PI / 2.0
	ch.position = e(x, 0.0, 0.002 + i * 0.0006)
	ch.scale = Vector3.ONE * 0.2
	add_child(ch)
	create_tween().tween_property(ch, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pedazos(e(x, -0.03, h * 0.5), Vector3(randf_range(-0.3, 0.3), 0.5, 0.9), 22, _cristales(), 2.1, 0.10)
	var gota := SphereMesh.new()
	gota.radius = 0.012
	gota.height = 0.024
	gota.radial_segments = 8
	gota.rings = 4
	gota.material = _vidrio(Color(0.12, 0.60, 0.26, 0.70), 0.3, 0.12, 4)
	_pedazos(e(x, -0.03, h * 0.45), Vector3(0, 0.6, 0.8), 18, [gota], 1.8, 0.09)
	pz["luz%d" % i].visible = false
	_suelta(pz["tapa%d" % i], Vector3(randf_range(-0.3, 0.3), 1.1, 0.8), Vector3(randf_range(2, 5), 1.0, randf_range(-4, 4)))
	var b: Node3D = pz["bicho%d" % i]
	create_tween().tween_property(b, "position", e(x, -0.03, [-0.075, -0.018, -0.062, -0.050, -0.002][i]), 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	create_tween().tween_property(b, "rotation", Vector3(0.10, 0.25 * (1 if i % 2 else -1), 0.12 * (1 if i % 2 else -1)), 0.25)
	mg.suena("vidrio")

func _mueve_muestras(dt: float) -> void:
	_pase += dt
	while _rotos < 5 and (av > (_rotos + 1) / 6.0 or mg.ok):
		_rompe(ORDEN[_rotos])
		_rotos += 1
	for i in range(5):                 # los que siguen enteros flotan apenas
		if not ORDEN.slice(0, _rotos).has(i):
			pz["bicho%d" % i].position = e(FRASCOS[i][0], 0, 0.004 * sin(t * 1.1 + i * 1.7) + 0.004)
			pz["bicho%d" % i].rotation.y = 0.10 * sin(t * 0.6 + i * 2.1)
	# la barra golpea al frasco que toca
	var k: int = ORDEN[mini(_rotos, 4)]
	var s: float = 0.0
	if _pase < 0.07:
		s = _pase / 0.07
	elif _pase < 0.26:
		s = 1.0 - smoothstep(0.07, 0.26, _pase)
	var blanco: Vector3 = e(float(FRASCOS[k][0]) + 0.02, -float(FRASCOS[k][1]) - 0.015, float(FRASCOS[k][2]) * 0.62)
	var alza: Vector3 = blanco + Vector3(0.10, 0.16, 0.30)
	var at: Vector3 = alza.lerp(blanco, s)
	var ex: Vector3 = Vector3(0.45, -0.38 - 0.30 * (1.0 - s), 0.90).normalized()
	var ez: Vector3 = ex.cross(Vector3(-0.3, 1, 0)).normalized()
	var va := Transform3D(Basis(ex, ez.cross(ex).normalized(), ez), at)
	if mg.ok:
		va.origin += Vector3(0.5, -0.9, 0.6) * smoothstep(0.1, 0.6, fin)
	pz.barra.transform = va if t < 0.05 else (pz.barra.transform as Transform3D).interpolate_with(va, 0.55 if s > 0.0 else 0.22)

# ---------------------------------------------------------------- 9. válvula
func _arma_valvula() -> void:
	m = _modelo("mini_valvula")
	_parte("rueda", e(0, -0.25, 0))
	pz.vapor = _humo(e(0.375, -0.10, 0.12), Vector3(0.40, 0.85, 0.30), 70, 0.9, false, Color(0.88, 0.90, 0.92, 0.50), 0.36, 1.5)
	pz.vapor2 = _humo(e(-0.330, -0.10, -0.13), Vector3(-0.55, -0.45, 0.35), 46, 0.7, false, Color(0.88, 0.90, 0.92, 0.42), 0.26, 1.2)
	_muro("s_sotano", -0.26, 2.2, 0.75)
	_camara(e(0.62, -2.16, 0.20), e(0.37, 0.0, 0.0), 35.0)
	_luces(e(-1.1, -1.9, 1.5), e(0.0, 0, 0), Color(1.0, 0.90, 0.76), 3.5, e(1.4, -0.5, -0.5), Color(0.35, 0.60, 1.0), 1.5)
	_foco(e(-1.0, -0.6, -0.8), Color(1.0, 0.40, 0.16), 0.9, 2.2)
	_polvo(Color(0.85, 0.9, 1.0, 0.25))

func _mueve_valvula(dt: float) -> void:
	_g = lerpf(_g, 0.10 if mg.hold else 0.0, 1.0 - exp(-dt * 14.0))
	var tem: float = 0.012 * sin(t * 55.0) if mg.hold and not mg.inz else 0.0
	pz.rueda.rotation.z = -av * TAU * 1.25 - _g + tem
	var escapa: float = 0.0 if mg.ok else (1.0 - av) * (0.35 + 0.65 * mg.x)
	for n in ["vapor", "vapor2"]:
		pz[n].emitting = not mg.ok
		pz[n].speed_scale = 0.7 + escapa
		pz[n].scale_amount_max = 0.35 + escapa
		pz[n].scale_amount_min = 0.2 + escapa * 0.6

# ---------------------------------------------------------------- 10. jaula
func _arma_jaula() -> void:
	m = _modelo("mini_jaula")
	pz.puerta = _parte("puerta", e(-0.95, 0, 0))
	for q in [["pasador", Vector3.ZERO], ["ganzua", e(0.17, -0.118, 0.0)], ["tensor", e(0.17, -0.118, -0.02)]]:
		var n: Node3D = _parte(q[0], q[1])
		m.remove_child(n)
		pz.puerta.add_child(n)
		n.position = q[1] - e(-0.95, 0, 0)
		n.set_meta("en", n.position)
	var fig := Figure.build("preso")
	fig.position = Vector3(-0.44, -1.50, -0.90)
	fig.rotation.y = PI
	fig.scale = Vector3.ONE * 1.12
	fig.look = cam
	add_child(fig)
	pz.preso = fig
	_piso("s_piso_sotano", -1.50, 2.2, 0.6)
	_muro("s_sotano", -2.2, 2.2, 0.5)
	_camara(e(0.10, -1.86, 0.10), e(0.06, 0.0, 0.0), 35.0)
	_luces(e(0.7, -2.0, 0.9), e(0.0, 0.3, -0.05), Color(1.0, 0.90, 0.76), 3.3, e(-1.0, 1.5, 0.6), Color(0.40, 0.55, 1.0), 1.6)
	_foco(e(0.9, 0.9, -0.5), Color(1.0, 0.45, 0.2), 0.9, 2.4)
	_polvo()

func _toque_jaula(bien: bool) -> void:
	_pase = 0.0
	if bien:
		_chispas(e(0.17, -0.13, 0.0), Vector3(-0.2, 0.3, 1), 9, 0.9)

func _mueve_jaula(dt: float) -> void:
	_pase += dt
	var busca: float = 0.05 * sin(t * 3.1) + 0.03 * sin(t * 7.3)
	var clic: float = golpe * 0.35 * sin(minf(1.0, _pase / 0.2) * PI) + falla * 0.10 * sin(t * 48.0)
	pz.ganzua.rotation = Vector3(busca + clic, 0.04 * sin(t * 2.3), -clic * 0.5)
	pz.tensor.rotation.z = -0.16 * av - 0.02 * sin(t * 2.0) + falla * 0.06 * sin(t * 40.0)
	pz.pasador.position = (pz.pasador.get_meta("en") as Vector3) + Vector3(-0.185 * av, 0, 0)
	if mg.ok:
		var q: float = clampf((fin - 0.22) / 0.75, 0.0, 1.0)
		pz.puerta.rotation.y = deg_to_rad(38.0) * smoothstep(0.0, 1.0, q)
		if _vio < 99:
			_vio = 99
			pz.preso.idle = "preso_libre"

# ---------------------------------------------------------------- 11. panel
func _arma_panel() -> void:
	m = _modelo("mini_panel")
	for i in range(3):
		_parte("suelto%d" % i, e([-0.17, 0.0, 0.17][i], 0.010, -0.250))
		_parte("unido%d" % i)
	_pilotos(e(-0.030, -0.115, 0.385), e(0.045, -0.115, 0.385))
	_muro("s_bloque", -0.10, 2.2, 0.7)
	_camara(e(0.20, -1.98, 0.10), e(-0.04, 0.0, 0.0), 35.0)
	_luces(e(1.2, -1.6, 1.3), e(0, 0, 0), Color(1.0, 0.86, 0.68), 2.0, e(-1.3, -1.2, 0.5), Color(0.45, 0.62, 1.0), 0.8)
	_polvo()

func _toque_panel(bien: bool) -> void:
	var i: int = clampi(mg.n - 1 if bien else mg.n, 0, 2)
	_chispas(e([-0.187, 0.014, 0.190][i], -0.05, 0.02), Vector3(0, 0.3, 1), 46 if bien else 26, 2.6, true)
	mg.suena("chispa")

func _mueve_panel(_dt: float) -> void:
	for i in range(3):
		var va: bool = i < mg.n or mg.ok
		pz["unido%d" % i].visible = va
		pz["suelto%d" % i].visible = not va
		pz["suelto%d" % i].rotation = Vector3(0.05 * sin(t * 2.2 + i), 0, 0.07 * sin(t * 1.7 + i * 2.0) + falla * 0.10 * sin(t * 50.0))
	if not mg.ok and _vio == 0 and fmod(t, 2.6) < 0.05 and mg.n < 3:       # cada tanto salta una chispa sola
		_vio = 1
		var k: int = mg.n
		_chispas(e([-0.187, 0.014, 0.190][k], -0.05, 0.05), Vector3(0, -0.2, 1), 7, 1.2, true)
	elif fmod(t, 2.6) > 0.5:
		_vio = 0
	_prende()

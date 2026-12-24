class_name Playa
extends Node3D
## La playa del final secreto (cine.gd): mar, arena, palmar, reposera y el cerdo de vacaciones. El mar está hacia -z.
## Texturas, palmar y sombras pintadas: herramientas/estructuras/playa.py; muebles: playa_cosas.py.

const LUZ := Vector3(-27, 206, 0)           # la misma con que se pintaron las sombras (playa_medidas.py)
const MODELOS := {"playa_fondo": Vector3.ZERO, "playa_cosas": Vector3.ZERO, "playa_reposera": Vector3(0, 0, 2.45), "playa_sombrilla": Vector3(-1.12, 0, 3.0)}
const TEXTURAS := ["s_arena_c.jpg", "s_arena_n.png", "s_agua_n.png", "s_espuma_c.png", "s_tarde_c.png", "s_playa_sombra_c.png", "s_palmera_c.jpg", "s_palmera_n.png", "s_palmera_o.jpg", "tex_palma.png", "tex_mata.png"]
## x, z, giro, tamaño
const ROCAS := [[15.5, -6.2, 20, 1.5], [18.2, -7.6, 130, 2.3], [20.6, -5.0, 250, 1.2], [23.5, -9.0, 60, 2.8], [13.2, -8.6, 300, 0.8], [-17.5, -9.5, 200, 1.6], [-20.4, -7.4, 80, 2.4], [-15.2, -11.5, 10, 0.9]]

var cerdo: Rig
var bote: Node3D
var gaviotas: Array = []
var t: float = 0.0

## Va leyendo los archivos en otros hilos mientras se ve la escena anterior.
static func adelanta() -> void:
	var l: Array = TEXTURAS.map(func(q): return Est.DIR + q) + ["res://modelos/gente/playa.glb"]
	for n in MODELOS.keys() + ["playa_bote", "playa_gaviota", "playa_roca"]:
		l.append_array(Est.archivos(n))
	Est.adelanta(l)

## Altura de la arena (la misma cuenta de arena.gdshader).
static func alto(x: float, z: float) -> float:
	var y: float = minf(z + 4.0, 0.0) * 0.055
	y += smoothstep(11.0, 34.0, z) * (1.9 + 0.9 * sin(x * 0.07 + 1.3) * cos(z * 0.05) + 0.45 * sin(x * 0.19 + z * 0.11))
	var lejos: float = smoothstep(3.5, 8.0, Vector2(x, z - 2.0).length()) * smoothstep(-4.0, -1.0, z)
	return y + lejos * (0.07 * sin(x * 0.55 + 0.8) * sin(z * 0.47) + 0.035 * sin(x * 1.3 - z * 0.9))

func _ready() -> void:
	var _leidos: Array = Est.recoge()
	# más puntos cerca de la cámara, menos a lo lejos
	var zs: Array = []
	for i in range(8):
		zs.append(-40.0 + i * 4.0)
	for i in range(46):
		zs.append(-8.0 + i * 0.5)
	for i in range(20):
		zs.append(15.5 + pow(i / 19.0, 1.6) * 170.0)
	_manto(zs, 340.0, 0.0, _pinta("arena", {"color_t": "s_arena_c.jpg", "relieve_t": "s_arena_n.png", "sombra_t": "s_playa_sombra_c.png"}))
	zs = []
	for i in range(34):
		zs.append(-880.0 + (1.0 - pow(1.0 - i / 33.0, 2.6)) * 850.0)
	for i in range(1, 91):
		zs.append(-30.0 + i * 0.3)
	_manto(zs, 60.0, 1.7, _pinta("olas", {"relieve_t": "s_agua_n.png", "espuma_t": "s_espuma_c.png"}))
	for n in MODELOS:
		var m: Node3D = Est.pieza(n)
		m.position = MODELOS[n]
		add_child(m)
	for r in ROCAS:
		var m: Node3D = Est.pieza("playa_roca")
		m.position = Vector3(r[0], alto(r[0], r[1]) - 0.12 * r[3], r[1])
		m.rotation_degrees.y = r[2]
		m.scale = Vector3.ONE * r[3]
		add_child(m)
	bote = Est.pieza("playa_bote")
	add_child(bote)
	for i in range(6):
		var g: Node3D = Est.pieza("playa_gaviota")
		add_child(g)
		gaviotas.append({"g": g, "d": g.find_child("ala_d*", true, false), "i": g.find_child("ala_i*", true, false), "a": randf() * TAU, "rad": randf_range(9, 26), "h": randf_range(7, 15),
			"s": randf_range(0.16, 0.28) * (1.0 if randf() < 0.5 else -1.0), "cx": randf_range(-14, 10), "cz": randf_range(-34, -14), "f": randf_range(5.0, 7.5)})
	add_child(Est.astro(LUZ, Color(1.0, 0.87, 0.68), 1.75, Vector3.ZERO, 2500.0))
	# el cerdo de vacaciones: recostado, con lentes y un coco (la pose calza con la reposera: herramientas/blender/playa.py)
	cerdo = Figure.build("playa")
	add_child(cerdo)
	cerdo.position = MODELOS["playa_reposera"]
	cerdo.loop("playa_descansa")
	_process(0.0)

func _process(delta: float) -> void:
	t += delta
	bote.position = Vector3(46.0 - t * 0.55, 0.05 + sin(t * 0.9) * 0.10, -105.0)
	bote.rotation = Vector3(sin(t * 0.7) * 0.05, 0.12, sin(t * 0.9 + 1.0) * 0.03)
	for g in gaviotas:
		g.a += float(g.s) * delta
		var n: Node3D = g.g
		n.position = Vector3(float(g.cx) + cos(g.a) * float(g.rad), float(g.h) + sin(t * 0.5 + float(g.rad)) * 1.5, float(g.cz) + sin(g.a) * float(g.rad))
		n.rotation = Vector3(0, -float(g.a) + (0.0 if g.s > 0.0 else PI), 0.28 * signf(g.s))
		# aletea un rato y después planea
		var bate: float = smoothstep(-0.1, 0.4, sin(t * 0.55 + float(g.rad)))
		var ala: float = 0.10 + bate * 0.55 * sin(t * float(g.f) + float(g.rad))
		g.d.rotation.z = ala
		g.i.rotation.z = -ala

## Cielo de atardecer. Usa el mismo tipo de ambiente que el resto del juego para no compilar de más (ver Est.astro).
static func ambiente() -> Environment:
	var env := Environment.new()
	var pan := PanoramaSkyMaterial.new()
	pan.panorama = load(Est.DIR + "s_tarde_c.png")
	env.sky = Sky.new()
	env.sky.sky_material = pan
	env.sky.process_mode = Sky.PROCESS_MODE_QUALITY
	env.background_mode = Environment.BG_SKY
	env.background_energy_multiplier = 0.95
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.80, 1.0)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 1.6
	env.fog_enabled = true
	env.fog_density = 0.0
	env.fog_sky_affect = 0.0
	return env

func _pinta(sombreador: String, dibujos: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/%s.gdshader" % sombreador)
	for k in dibujos:
		m.set_shader_parameter(k, load(Est.DIR + dibujos[k]))
	return m

# Rejilla plana con las filas en `zs`; `abre` la ensancha con la distancia. La altura la pone el sombreador.
func _manto(zs: Array, ancho: float, abre: float, m: Material) -> void:
	const N := 92
	var v := PackedVector3Array()
	var ix := PackedInt32Array()
	for z in zs:
		for i in range(N + 1):
			var u: float = i * 2.0 / N - 1.0
			v.append(Vector3(signf(u) * lerpf(absf(u) * 0.12, 1.0, pow(absf(u), 2.4)) * (ancho + abre * absf(z)), 0, z))
	for j in range(zs.size() - 1):
		for i in range(N):
			var a: int = j * (N + 1) + i
			ix.append_array([a, a + 1, a + N + 1, a + 1, a + N + 2, a + N + 1])
	var nn := PackedVector3Array()
	nn.resize(v.size())
	nn.fill(Vector3.UP)
	var ar: Array = []
	ar.resize(Mesh.ARRAY_MAX)
	ar[Mesh.ARRAY_VERTEX] = v
	ar[Mesh.ARRAY_NORMAL] = nn
	ar[Mesh.ARRAY_INDEX] = ix
	var me := ArrayMesh.new()
	me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
	var mi := MeshInstance3D.new()
	mi.mesh = me
	mi.material_override = m
	mi.extra_cull_margin = 6.0
	add_child(mi)

class_name Est
## Materiales del escenario. Los modelos armados con herramientas/estructuras solo guardan el nombre de cada
## material; aquí se le pone la textura: <nombre>_c (color), <nombre>_n (relieve) y <nombre>_o (sombra, aspereza, metal).

const DIR := "res://modelos/est/"
## luz_x: [color, fuerza]
const LUCES := {
	"luz_blanca": [Color(1.0, 0.95, 0.84), 2.6], "luz_roja": [Color(1.0, 0.10, 0.05), 2.2], "luz_ambar": [Color(1.0, 0.55, 0.12), 2.2], "luz_verde": [Color(0.25, 1.0, 0.35), 1.9],
	"luz_azul": [Color(0.25, 0.5, 1.0), 2.2], "luz_farol": [Color(1.0, 0.74, 0.42), 2.6], "luz_ventana": [Color(1.0, 0.68, 0.34), 0.85], "luz_lampara": [Color(1.0, 0.90, 0.72), 2.0],
	"luz_fria": [Color(0.80, 0.92, 1.0), 2.0], "luz_globo": [Color(1.0, 0.80, 0.55), 1.25], "luz_tanque": [Color(0.30, 0.95, 0.55), 0.8], "luz_fuego": [Color(1.0, 0.42, 0.10), 2.2], "luz_runa": [Color(0.54, 0.48, 1.0), 2.0], "luz_luna": [Color(0.52, 0.66, 1.0), 0.75],
}
## los que no tienen las tres imágenes: [aspereza, metal]
const SUELTOS := {"s_negro": [Color(0.012, 0.012, 0.014), 0.95, 0.0], "s_vidrio": [Color(0.030, 0.036, 0.040), 0.10, 0.0]}
## superficies ásperas y grandes: sin cálculo de brillo se ven igual y la tarjeta gráfica descansa
const MATE := ["s_palmera", "s_techo", "s_techo_ger", "s_atico", "s_sotano", "s_bloque", "s_ladrillo", "s_gerencia", "s_tierra", "s_hormigon", "s_fachada", "carton", "carton_b", "pasto"]
const PLANTAS := {"tex_pino": 1.25, "tex_pasto": 1.75, "tex_palma": 1.5, "tex_mata": 1.35}      # cuánto se aclaran
const PANTALLAS := {"s_pantallas_luz": 1.15, "s_tienda_luz": 0.95, "s_cortinas_luz": 1.1}
static var _mats: Dictionary = {}
static var _halos: Dictionary = {}
static var _vestidas: Dictionary = {}
static var _escenas: Dictionary = {}      # modelos ya leídos: muchos se repiten (notas, cuadros, jaulas, comida)
static var _reflejo: Sky
static var _pedidos: Array = []

static func _tex(n: String) -> Texture2D:
	for e in [".jpg", ".png"]:
		if ResourceLoader.exists(DIR + n + e):
			return load(DIR + n + e)
	return null

static func mat(n: String) -> Material:
	if not _mats.has(n):
		_mats[n] = _nuevo(n)
	return _mats[n]

static func _nuevo(n: String) -> Material:
	if n == "luz_charco":         # luz de luna en el piso
		var q := Tipos.suma(Color(0.10, 0.14, 0.24), _tex("s_luna_c"))
		q.resource_name = n
		q.render_priority = -1
		return q
	if n == "luz_tubo":           # tanques de ensayo: el líquido y lo que flota adentro
		var tu := ShaderMaterial.new()
		tu.resource_name = n
		tu.shader = load("res://scripts/tanque.gdshader")
		tu.set_shader_parameter("ser", _tex("s_tanque_c"))
		tu.set_shader_parameter("olas", _tex("s_olas_c"))
		return tu
	if LUCES.has(n):
		var l := Tipos.plano(Color(LUCES[n][0].r * LUCES[n][1], LUCES[n][0].g * LUCES[n][1], LUCES[n][0].b * LUCES[n][1]), _tex("s_ventana_c") if n == "luz_ventana" else null)
		l.resource_name = n
		return l
	if PANTALLAS.has(n):          # imágenes que alumbran: vigilancia y vitrina de la máquina
		var v := Tipos.plano(Color(PANTALLAS[n], PANTALLAS[n], PANTALLAS[n]), _tex(n.trim_suffix("_luz") + "_c"))
		v.resource_name = n
		return v
	if SUELTOS.has(n):
		var s := Tipos.solido(SUELTOS[n][0], SUELTOS[n][1], Color.BLACK, SUELTOS[n][2])
		s.resource_name = n
		return s
	if n == "s_cielo":
		var c := Tipos.mezcla(Color.WHITE, _tex("s_cielo_c"))
		c.resource_name = n
		c.disable_fog = true
		c.render_priority = -30
		return c
	if n == "s_sombra":           # sombra pintada debajo de los muebles
		var o := Tipos.mezcla(Color(1, 1, 1, 0.80), _tex("s_sombra_c"))
		o.resource_name = n
		o.render_priority = -1
		return o
	var base: String = n.trim_suffix("_luz")
	if n.begins_with("tex_"):
		var t := StandardMaterial3D.new()
		t.resource_name = n
		t.albedo_texture = _tex(n)
		t.vertex_color_use_as_albedo = true
		t.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		t.alpha_scissor_threshold = 0.42
		t.cull_mode = BaseMaterial3D.CULL_DISABLED
		var planta: bool = PLANTAS.has(n)
		if planta:
			t.albedo_color = Color(PLANTAS[n], PLANTAS[n], PLANTAS[n])
		t.roughness = 0.95 if planta else 0.45
		t.metallic = 0.0 if planta else 0.6
		t.metallic_specular = 0.1 if planta else 0.5
		return t
	if n in ["s_manchas", "s_sangre", "s_charco", "s_telarana", "s_flecha", "s_letra", "s_pintadas", "s_ojo"]:
		var p := pintura(_tex("s_manchas_c" if n == "s_sangre" else n + "_c"), {"s_manchas": 0.92, "s_sangre": 0.24, "s_charco": 0.05, "s_telarana": 1.0, "s_flecha": 0.85, "s_letra": 0.35, "s_pintadas": 0.55, "s_ojo": 0.07}[n])
		p.resource_name = n
		p.render_priority = {"s_flecha": -5, "s_letra": -3, "s_manchas": -4, "s_sangre": -3, "s_charco": -2, "s_telarana": 1, "s_pintadas": -2, "s_ojo": 2}[n]
		if n in ["s_flecha", "s_letra"]:          # marcas del piso y escrito del ático: se notan un poco aun sin luz
			p.emission_texture = p.albedo_texture
			p.emission_energy_multiplier = 0.10 if n == "s_flecha" else 0.55
		return p
	var m := Tipos.orm(_tex(base + "_c"), _tex(base + "_n"), _tex(base + "_o"))
	m.resource_name = n
	if n in MATE:
		m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	if n.ends_with("_luz"):
		m.emission_enabled = true
		m.emission_texture = m.albedo_texture
		m.emission_energy_multiplier = 0.45
	return m

## Capa transparente que recibe luz: manchas, charcos, letras pintadas.
static func pintura(tex: Texture2D, aspereza: float, brillo: Color = Color.BLACK) -> ORMMaterial3D:
	var m := ORMMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_texture = tex
	m.orm_texture = Tipos.punto(Color(1.0, aspereza, 0.0))
	m.emission_enabled = true
	m.emission = brillo
	return m

## Pone los materiales por nombre a todo lo que cuelga de `raiz`.
static func vestir(raiz: Node) -> Node:
	for mi in Art.meshes(raiz):
		var me: Mesh = mi.mesh
		if _vestidas.has(me.get_rid()):
			continue
		_vestidas[me.get_rid()] = true
		for i in range(me.get_surface_count()):
			var q: Material = me.surface_get_material(i)
			if q != null and q.resource_name != "":
				me.surface_set_material(i, mat(q.resource_name.get_slice(".", 0)))      # Blender agrega .001 a los nombres repetidos
	return raiz

## Empieza a leer archivos en otros hilos, para que el juego no se trabe cuando hagan falta.
static func adelanta(rutas: Array) -> void:
	for p in rutas:
		if ResourceLoader.exists(p) and not ResourceLoader.has_cached(p) and ResourceLoader.load_threaded_request(p) == OK:
			_pedidos.append(p)

## Recoge lo pedido con `adelanta` (espera lo que falte). Quien llama lo guarda hasta haberlo puesto en la escena.
static func recoge(cuantos: int = 9999) -> Array:
	var l: Array = []
	for i in range(mini(cuantos, _pedidos.size())):
		l.append(ResourceLoader.load_threaded_get(_pedidos.pop_front()))
	return l

static func faltan() -> int:
	return _pedidos.size()

## ¿Ya se terminó de leer todo lo pedido? (entonces recogerlo no traba nada)
static func leidos() -> bool:
	for p in _pedidos:
		if ResourceLoader.load_threaded_get_status(p) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return false
	return true

## Suelta de la memoria modelos que no se van a volver a usar.
static func olvida(nombres: Array) -> void:
	for n in nombres:
		_escenas.erase(n)
		_mats.erase(n)

## Los archivos de un modelo de modelos/est.
static func archivos(n: String) -> Array:
	return [DIR + n + ".glb", DIR + n + "_c.jpg", DIR + n + "_n.png", DIR + n + "_o.jpg"]

## Copia nueva de un modelo de modelos/est con sus materiales puestos.
static func pieza(n: String) -> Node3D:
	if not _escenas.has(n):
		_escenas[n] = load(DIR + n + ".glb")
	return vestir(_escenas[n].instantiate())

## Aire del matadero: niebla, luz pareja y lo que se refleja en los metales.
static func ambiente() -> Environment:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.01, 0.01, 0.012)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.5, 0.45, 0.45)
	env.ambient_light_energy = 0.32
	env.fog_enabled = true
	env.fog_light_color = Color(0.05, 0.04, 0.04)
	env.fog_density = 0.028
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	# lo que se refleja en los metales y en lo mojado; sin esto el acero se ve negro (el dibujo lo hace herramientas/reflejo.py)
	if _reflejo == null:
		var pan := PanoramaSkyMaterial.new()
		pan.panorama = load("res://arte/reflejo.png")
		_reflejo = Sky.new()
		_reflejo.sky_material = pan
		_reflejo.radiance_size = Sky.RADIANCE_SIZE_128
		_reflejo.process_mode = Sky.PROCESS_MODE_QUALITY
	env.sky = _reflejo
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.background_energy_multiplier = 0.75      # qué tan fuerte es el reflejo
	env.fog_sky_affect = 0.0                     # si no, el motor pinta el reflejo del color de la niebla y no se ve nada
	return env

static func _es_de(nombre: String, nodo: String) -> bool:
	if nombre == nodo:
		return true
	return nombre.begins_with(nodo + "_luz_") or nombre.begins_with(nodo + "_s_") or nombre.begins_with(nodo + "_tex_")

## Junta una parte del modelo bajo un nodo nuevo que gira alrededor de `eje` (la bisagra, en medidas del modelo).
static func bisagra(raiz: Node3D, nodo: String, eje: Vector3 = Vector3.ZERO) -> Node3D:
	var p := Node3D.new()
	p.name = nodo + "_eje"
	p.position = eje
	for c in raiz.get_children():
		if _es_de(String(c.name), nodo):
			c.owner = null
			raiz.remove_child(c)
			c.position -= eje
			p.add_child(c)
	raiz.add_child(p)
	return p

## Igual, pero la bisagra queda en el centro de la parte (ruedas).
static func rueda(raiz: Node3D, nodo: String) -> Node3D:
	var b := AABB()
	for c in raiz.get_children():
		if String(c.name) == nodo and c is MeshInstance3D:
			b = c.transform * c.get_aabb()
	return bisagra(raiz, nodo, b.get_center())

## Una sola parte de un modelo.
static func trozo(modelo: String, nodo: String, eje: Vector3 = Vector3.ZERO) -> Node3D:
	var todo: Node3D = pieza(modelo)
	var p: Node3D = bisagra(todo, nodo, eje)
	todo.remove_child(p)
	todo.free()
	return p

## Le pone en la mano a un personaje una de las armas de la rebelión (nota_armas.glb): el puño va en el origen y la punta hacia abajo.
const EN_MANO := Basis(Vector3(-0.46744, 0.55821, 0.68550), Vector3(-0.42572, 0.53745, -0.72795), Vector3(-0.77476, -0.63210, -0.01358))
static func arma(r: Rig, cual: String) -> Node3D:
	var n: Node3D = trozo("nota_armas", cual)
	var ba := BoneAttachment3D.new()
	r.skel.add_child(ba)
	ba.bone_name = "armaR"
	n.basis = r.skel.get_bone_global_rest(r.skel.find_bone("armaR")).basis.inverse() * EN_MANO
	ba.add_child(n)
	return n

## Primera malla de un modelo (para repetirla muchas veces, como las monedas).
static func malla(modelo: String) -> Mesh:
	var todo: Node3D = pieza(modelo)
	var me: Mesh = Art.meshes(todo)[0].mesh
	todo.free()
	return me

## Resplandor suave para que se note de lejos lo que se puede recoger. suelo = a cuánto está lo que hay debajo.
static func halo(c: Color, lado: float = 0.55, suelo: float = 0.08) -> MeshInstance3D:
	var k: String = "%s_%.2f_%.2f" % [c.to_html(), lado, suelo]
	if not _halos.has(k):
		var q := QuadMesh.new()
		q.size = Vector2(lado, lado)
		var m := ShaderMaterial.new()
		m.shader = load("res://arte/halo.gdshader")
		m.set_shader_parameter("color", c)
		m.set_shader_parameter("lado", lado)
		m.set_shader_parameter("suelo", suelo)
		q.material = m
		_halos[k] = q
	var mi := MeshInstance3D.new()
	mi.mesh = _halos[k]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

## Dibujo pegado al piso (flechas de las escaleras).
static func calca(mat_n: String, ancho: float, largo: float, uv: Rect2 = Rect2(0, 0, 1, 1)) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var p := [Vector3(-ancho / 2, 0, largo / 2), Vector3(-ancho / 2, 0, -largo / 2), Vector3(ancho / 2, 0, -largo / 2), Vector3(ancho / 2, 0, largo / 2)]
	var u := [Vector2(uv.position.x, uv.end.y), uv.position, Vector2(uv.end.x, uv.position.y), uv.end]
	for i in [0, 1, 2, 0, 2, 3]:
		st.set_normal(Vector3.UP)
		st.set_tangent(Plane(1, 0, 0, 1))
		st.set_uv(u[i])
		st.add_vertex(p[i])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat(mat_n)
	return mi

## Luna o sol. Es una luz común puesta muy lejos: una "direccional" obligaría a compilar de nuevo cada material para usarla.
static func astro(giro: Vector3, c: Color, fuerza: float, centro: Vector3 = Vector3.ZERO, lejos: float = 600.0) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = c
	l.light_energy = fuerza
	l.omni_range = lejos * 4.0
	l.omni_attenuation = 0.0001
	l.position = astro_en(giro, centro, lejos)
	return l

static func astro_en(giro: Vector3, centro: Vector3 = Vector3.ZERO, lejos: float = 600.0) -> Vector3:
	return centro + Basis.from_euler(giro * PI / 180.0).z * lejos

## Agua del pasillo inundado, con chispas.
static func agua(w: float, d: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(w, d)
	mi.mesh = pm
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/agua.gdshader")
	m.set_shader_parameter("olas", load("res://modelos/est/s_olas_c.png"))
	mi.material_override = m
	return mi

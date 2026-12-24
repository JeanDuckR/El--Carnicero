class_name Tipos
## Los "tipos" de sombreado que usa el juego. La tarjeta gráfica compila cada tipo la primera vez que lo ve (medio segundo o más cada
## uno), así que conviene que sean pocos; carga.gd los prepara todos con una barra antes de empezar, usando la lista de data/tipos.json.
## La lista la arma herramientas/preparar_carga.py, que corre las pruebas con  --tipos=<archivo>  (ver test_vigia.gd).

const NO_CUENTAN := ["render_priority", "resource_local_to_scene", "particles_anim_h_frames", "particles_anim_v_frames", "particles_anim_loop", "heightmap_min_layers", "heightmap_max_layers", "heightmap_flip_tangent", "heightmap_flip_binormal", "heightmap_flip_texture", "heightmap_deep_parallax"]
static var _base: Dictionary = {}       # valores de fábrica
static var _puntos: Dictionary = {}     # imágenes de un solo color
static var _propios: Dictionary = {}

# ---------------------------------------------------------------- los materiales del juego salen de aquí
## Imagen de un solo color.
static func punto(c: Color) -> Texture2D:
	if not _puntos.has(c):
		var im := Image.create(4, 4, false, Image.FORMAT_RGBA8)
		im.fill(c)
		_puntos[c] = ImageTexture.create_from_image(im)
	return _puntos[c]

## Recibe luz. brillo = color que alumbra solo (con `dibujo` alumbra esa imagen).
static func solido(c: Color, aspereza: float = 0.9, brillo: Color = Color.BLACK, metal: float = 0.0, dibujo: Texture2D = null) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = aspereza
	m.metallic = metal
	_alumbra(m)
	m.emission = brillo
	if dibujo != null:
		m.albedo_texture = dibujo
		m.emission_texture = dibujo
	return m

static func _alumbra(m: BaseMaterial3D) -> void:
	m.emission_enabled = true
	m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	if m.emission_texture == null:
		m.emission_texture = punto(Color.WHITE)

static func _sin_luz(c: Color, tex: Texture2D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = c
	m.albedo_texture = tex
	return m

## Color parejo, sin luces: lámparas encendidas, pantallas, chispas.
static func plano(c: Color, tex: Texture2D = null) -> StandardMaterial3D:
	return _sin_luz(c, tex)

## Transparente, sin luces.
static func mezcla(c: Color, tex: Texture2D = null) -> StandardMaterial3D:
	var m := _sin_luz(c, tex)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

## Se suma a lo que hay detrás: rayos, resplandores.
static func suma(c: Color, tex: Texture2D = null) -> StandardMaterial3D:
	var m := mezcla(c, tex)
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.disable_fog = true
	return m

## Dibujo que siempre mira a la cámara (halos, humo, sangre que salta). Sirve también para partículas.
static func cartel(c: Color, tex: Texture2D, sumado: bool) -> StandardMaterial3D:
	var m := suma(c, tex) if sumado else mezcla(c, tex)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	return m

## Con textura de color, relieve y ORM (sombra, aspereza, metal). La que falte se reemplaza por una pareja.
static func orm(color: Texture2D, relieve: Texture2D, o: Texture2D, aspereza: float = 0.55) -> ORMMaterial3D:
	var m := ORMMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.albedo_texture = color
	m.orm_texture = o if o != null else punto(Color(1.0, aspereza, 0.0))
	m.normal_enabled = true
	m.normal_texture = relieve if relieve != null else punto(Color(0.5, 0.5, 1.0))
	return m

## Como el de arriba, para lo que se mueve con huesos (ver arte/relieve.gdshaderinc). dos = se ve por los dos lados.
static func gente(color: Texture2D, relieve: Texture2D, o: Texture2D, dos: bool = false) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://arte/gente_dos.gdshader" if dos else "res://arte/gente.gdshader")
	m.set_shader_parameter("color", color)
	m.set_shader_parameter("relieve", relieve)
	m.set_shader_parameter("orm", o)
	m.set_shader_parameter("tinte", Color.WHITE)
	return m

## Tiñe un material, sea de los de fábrica o de `gente`.
static func tinte(m: Material, c: Color) -> void:
	if m is ShaderMaterial:
		m.set_shader_parameter("tinte", c)
	else:
		m.albedo_color = c

static func su_tinte(m: Material) -> Color:
	return m.get_shader_parameter("tinte") if m is ShaderMaterial else m.albedo_color

## Lo que alumbra solo, parejo.
static func alumbra(m: Material, c: Color) -> void:
	if m is ShaderMaterial:
		m.set_shader_parameter("alumbra", c)
	else:
		m.emission = c

## Se dibuja más cerca de la cámara de lo que está (1 = donde está).
static func acerca(m: Material, k: float) -> void:
	if m is ShaderMaterial:
		m.set_shader_parameter("cerca", k)
	else:
		m.use_z_clip_scale = k != 1.0
		m.z_clip_scale = k

## Los materiales que vienen dentro de un .glb (personajes, brazos) leen tres veces la misma imagen; con ORM se lee una.
static func propio(m: Material) -> Material:
	var s := m as StandardMaterial3D
	if s == null:
		return m
	if _propios.has(s):
		return _propios[s]
	var q: Material = s
	if s.normal_texture != null and s.metallic_texture != null and s.metallic_texture == s.roughness_texture:
		q = gente(s.albedo_texture, s.normal_texture, s.metallic_texture, s.cull_mode == BaseMaterial3D.CULL_DISABLED)
		tinte(q, s.albedo_color)
		q.resource_name = s.resource_name
	elif s.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
		s.vertex_color_use_as_albedo = true
	elif s.blend_mode == BaseMaterial3D.BLEND_MODE_MIX and s.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED:
		if not s.emission_enabled:
			s.emission = Color.BLACK
		_alumbra(s)
	_propios[s] = q
	return q

# ---------------------------------------------------------------- la lista para preparar

## Lo que distingue a un material de otro para la tarjeta gráfica: {clase, y las opciones que no son las de fábrica}.
static func ficha(m: Material) -> Dictionary:
	if m is ShaderMaterial:
		return {"clase": "shader", "de": m.shader.resource_path}
	var clase: String = m.get_class()
	if not _base.has(clase):
		var b: Material = ClassDB.instantiate(clase)
		var d: Dictionary = {}
		for p in b.get_property_list():
			if p.usage & PROPERTY_USAGE_STORAGE and p.type in [TYPE_BOOL, TYPE_INT] and not p.name in NO_CUENTAN:
				d[p.name] = b.get(p.name)
		_base[clase] = d
	var f: Dictionary = {"clase": clase}
	for n in _base[clase]:
		var v: Variant = m.get(n)
		if v != _base[clase][n] and not (n == "emission_operator" and not m.emission_enabled):
			f[n] = v
	return f

## Un material nuevo del mismo tipo.
static func material(f: Dictionary) -> Material:
	if f.clase == "shader":
		var s := ShaderMaterial.new()
		s.shader = load(f.de)
		return s
	var m: Material = ClassDB.instantiate(f.clase)
	for n in f:
		if not n in ["clase", "uno", "muchos"]:
			m.set(n, f[n])
	return m

## Suma a `en` los tipos que haya colgando de `raiz`: {ficha en texto: {quienes: los primeros que lo usan}}.
static func mira(raiz: Node, en: Dictionary) -> void:
	for o in raiz.find_children("*", "GeometryInstance3D", true, false):
		if not o.is_visible_in_tree():
			continue
		var de: String = "%s<%s" % [o.name, o.get_parent().name]
		var me: Mesh = null
		var uso: String = "uno"
		if o is MeshInstance3D:
			me = o.mesh
		elif o is CPUParticles3D:
			me = o.mesh
			uso = "muchos"
		elif o is MultiMeshInstance3D:
			me = o.multimesh.mesh if o.multimesh != null else null
			uso = "muchos"
		elif o is Label3D:
			# el material que Label3D se arma por dentro
			var l := StandardMaterial3D.new()
			l.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL if o.shaded else BaseMaterial3D.SHADING_MODE_UNSHADED
			l.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			l.cull_mode = BaseMaterial3D.CULL_DISABLED if o.double_sided else BaseMaterial3D.CULL_BACK
			l.vertex_color_is_srgb = true
			l.vertex_color_use_as_albedo = true
			l.no_depth_test = o.no_depth_test
			l.fixed_size = o.fixed_size
			l.billboard_mode = o.billboard
			l.billboard_keep_scale = o.billboard != BaseMaterial3D.BILLBOARD_DISABLED
			l.texture_filter = o.texture_filter
			anota(ficha(l), "uno", de, en)
			continue
		if o.material_override != null:
			anota(ficha(o.material_override), uso, de, en)
		elif me != null:
			for i in range(me.get_surface_count()):
				var m: Material = o.get_active_material(i) if o is MeshInstance3D else me.surface_get_material(i)
				if m != null:
					anota(ficha(m), uso, m.resource_name if m.resource_name != "" else de, en)

static func anota(f: Dictionary, uso: String, quien: String, en: Dictionary) -> void:
	f["uso"] = uso
	var k: String = JSON.stringify(f, "", true)
	if not en.has(k):
		en[k] = {"quienes": []}
	if en[k].quienes.size() < 12 and not quien in en[k].quienes:
		en[k].quienes.append(quien)

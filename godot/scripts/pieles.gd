class_name Pieles
## Las pieles de la tienda del Endless. Visten al cerdo visto desde afuera (vitrina, compañeros, cinemáticas) y a los brazos de primera persona:
## cada una tiene su pintura, adornos en 3D, ojos y algo que suelta al aire. Lo que dejan en el piso está en huellas.gd.
## Las texturas y los adornos salen de herramientas/personas/pieles.py y adornos.py.

const RUTA := "res://modelos/pieles/"
const TIPO := {"carbon": 1, "zombi": 2, "hielo": 3, "sangre": 4, "oro": 5, "neon": 6, "fantasma": 7}      # los de arte/piel.gdshader
const DICE := {
	"rosa": "El de siempre: delantal manchado y botas de goma.",
	"carbon": "Piel de carbón agrietada con brasas vivas, delantal quemado y púas en la espalda. Deja pisadas al rojo que se apagan en hollín.",
	"zombi": "Podrido y a medio coser: se le ven las costillas y lleva un cuchillo clavado. Moscas, delantal con moho y un rastro de baba.",
	"hielo": "Delantal congelado con carámbanos en el ruedo y cristales en los hombros. Congela el piso por donde pisa.",
	"sangre": "Empapado de pies a cabeza: chorrea del delantal y del hocico. Deja pisadas frescas que se van secando.",
	"oro": "Oro grabado a mano, delantal bordado, cadena con medallón y argolla en el hocico. Deja pisadas de purpurina.",
	"neon": "Piel negra con luces que cambian de color, lentes y delantal de los ochenta. El piso se enciende donde pisa.",
	"fantasma": "Translúcido, con cadenas y grilletes. Los pies se deshacen en niebla y el piso se riza a su paso."}
# ojos: [color parejo o blanco para dejar los suyos, tinte, luz]
const OJOS := {"carbon": [Color(0.10, 0.03, 0.01), Color.WHITE, Color(2.6, 0.75, 0.10)], "zombi": [Color(0.74, 0.76, 0.62), Color.WHITE, Color.BLACK],
	"hielo": [Color(0.72, 0.90, 1.0), Color.WHITE, Color(0.16, 0.42, 0.62)], "sangre": [Color.WHITE, Color(1.0, 0.42, 0.36), Color.BLACK],
	"neon": [Color(0.05, 0.02, 0.06), Color.WHITE, Color(1.6, 0.10, 0.80)], "fantasma": [Color(0.7, 0.9, 1.0), Color.WHITE, Color(0.75, 1.35, 1.7)]}
# materiales de los adornos, por el nombre que traen en el .glb
const ADORNOS := {
	"hielo": {"claro": true, "base": Color(0.42, 0.66, 0.86), "punta": Color(0.92, 0.98, 1.0), "aspereza": 0.06, "vidrio": 0.60, "alumbra": Color(0.55, 0.82, 1.0), "fuerza": 0.05, "filo": 0.34},
	"carbon": {"base": Color(0.20, 0.17, 0.16), "punta": Color(0.32, 0.30, 0.29), "aspereza": 0.55},
	"brasa": {"base": Color(0.5, 0.2, 0.05), "punta": Color(0.8, 0.45, 0.2), "aspereza": 0.8, "alumbra": Color(1.0, 0.52, 0.16), "fuerza": 2.4, "late": 0.55},
	"hueso": {"base": Color(0.52, 0.30, 0.22), "punta": Color(0.90, 0.86, 0.74), "aspereza": 0.5},
	"acero": {"base": Color(0.62, 0.60, 0.58), "punta": Color(0.72, 0.71, 0.70), "aspereza": 0.42, "metal": 0.85},
	"madera": {"base": Color(0.30, 0.19, 0.11), "punta": Color(0.36, 0.23, 0.14), "aspereza": 0.7},
	"sangre": {"base": Color(0.52, 0.03, 0.03), "punta": Color(0.60, 0.04, 0.04), "aspereza": 0.07},
	"oro": {"base": Color(1.0, 0.88, 0.60), "punta": Color(1.0, 0.88, 0.60), "aspereza": 0.20, "metal": 1.0, "alumbra": Color(1.0, 0.82, 0.48), "fuerza": 0.05},
	"hondo": {"base": Color(0.36, 0.24, 0.12), "punta": Color(0.36, 0.24, 0.12), "aspereza": 0.5, "metal": 0.8},
	"neon": {"base": Color(0.1, 0.02, 0.06), "punta": Color(0.1, 0.02, 0.06), "aspereza": 0.3, "alumbra": Color(1.0, 0.16, 0.66), "fuerza": 2.6, "late": 0.25},
	"neon2": {"base": Color(0.02, 0.08, 0.1), "punta": Color(0.02, 0.08, 0.1), "aspereza": 0.3, "alumbra": Color(0.16, 0.76, 1.0), "fuerza": 2.4, "late": 0.25},
	"hierro": {"claro": true, "base": Color(0.42, 0.60, 0.72), "punta": Color(0.42, 0.60, 0.72), "aspereza": 0.35, "vidrio": 0.45, "alumbra": Color(0.55, 0.86, 1.0), "fuerza": 0.07, "filo": 0.75}}
# lo que sueltan al aire: cuántas, cuánto duran, tamaño, colores (nace, medio, muere), velocidad, hacia, peso, sumado a la luz, dibujo
const AIRE := {
	"carbon": [15, 1.5, 0.020, [Color(3.0, 1.5, 0.35, 1), Color(2.4, 0.55, 0.05, 0.9), Color(0.7, 0.04, 0.0, 0)], 0.42, 40.0, Vector3(0.05, 0.55, 0), true, "bola"],
	"zombi": [6, 3.0, 0.013, [Color(0.02, 0.02, 0.015, 0), Color(0.02, 0.02, 0.015, 1), Color(0.02, 0.02, 0.015, 0)], 0.75, 180.0, Vector3.ZERO, false, "bola"],
	"hielo": [11, 2.4, 0.42, [Color(0.60, 0.76, 0.88, 0), Color(0.60, 0.76, 0.88, 0.115), Color(0.60, 0.76, 0.88, 0)], 0.16, 70.0, Vector3(0, -0.22, 0), false, "nube"],
	"sangre": [9, 0.42, 0.0, [Color(0.36, 0.012, 0.014), Color(0.30, 0.010, 0.012), Color(0.22, 0.008, 0.010)], 0.02, 20.0, Vector3(0, -9.8, 0), false, "gota"],
	"oro": [7, 0.75, 0.085, [Color(1.0, 0.80, 0.42, 0), Color(1.6, 1.30, 0.72, 1), Color(1.0, 0.70, 0.30, 0)], 0.0, 0.0, Vector3.ZERO, true, "estrella"],
	"neon": [12, 1.6, 0.016, [Color(1.6, 0.10, 0.70, 0), Color(0.40, 0.75, 1.8, 1), Color(0.10, 0.75, 1.6, 0)], 0.10, 30.0, Vector3(0, 0.35, 0), true, "cuadro"],
	"fantasma": [12, 2.2, 0.46, [Color(0.36, 0.60, 0.76, 0), Color(0.36, 0.60, 0.76, 0.13), Color(0.30, 0.52, 0.70, 0)], 0.10, 60.0, Vector3(0, 0.12, 0), false, "nube"]}

static var _mats: Dictionary = {}
static var _estrella: Texture2D
static var _fotos: Dictionary = {}

# ---------------------------------------------------------------- vestir
## El cerdo entero. "rosa" (o algo que no existe) lo deja como siempre.
static func cuerpo(r: Rig, id: String) -> void:
	var puesto: Array = _limpia(r)
	var hay: bool = TIPO.has(id)
	for i in range(r.mesh.mesh.get_surface_count()):
		var suyo: Material = r.mesh.mesh.surface_get_material(i)
		if suyo.resource_name == "cerdo":
			r.mesh.set_surface_override_material(i, _pintura("cuerpo_" + id, id, 1.0) if hay else null)
	r._eyes = -1
	r.eyes(0)
	if not hay:
		return
	if OJOS.has(id):
		for i in r._eye_ids:
			r.mesh.set_surface_override_material(i, _ojo(id, r.mesh.mesh.surface_get_material(i)))
	puesto.append(_adornos(r.skel, "adorno_" + id, 1.0))
	puesto[0].custom_aabb = r.mesh.custom_aabb
	puesto[0].visibility_range_end = 24.0
	var a: CPUParticles3D = aire(id)
	a.visibility_range_end = 18.0
	r.add_child(a)
	puesto.append(a)

## Los brazos de primera persona.
static func brazos(h: Hands, id: String) -> void:
	var puesto: Array = _limpia(h)
	if not TIPO.has(id):
		h.brazos.set_surface_override_material(0, h.piel)
		return
	h.brazos.set_surface_override_material(0, _pintura("brazos_" + id, id, 0.3))
	puesto.append(_adornos(h.skel, "adorno_brazos_" + id, 0.3))
	puesto[0].custom_aabb = h.brazos.custom_aabb
	puesto[0].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if id != "sangre":                # las gotas no se alcanzan a ver
		var a: CPUParticles3D = aire(id, true)
		h.add_child(a)
		puesto.append(a)

static func _limpia(n: Node) -> Array:
	for q in n.get_meta("piel", []):
		if is_instance_valid(q):
			q.queue_free()
	n.set_meta("piel", [])
	return n.get_meta("piel")

static func _pintura(archivo: String, id: String, cerca: float) -> ShaderMaterial:
	if not _mats.has(archivo):
		var m := ShaderMaterial.new()
		m.shader = load("res://arte/piel_fantasma.gdshader" if id == "fantasma" else "res://arte/piel.gdshader")
		for q in [["color", "_c.jpg"], ["relieve", "_n.png"], ["orm", "_o.png"], ["luz", "_l.png"]]:
			m.set_shader_parameter(q[0], load(RUTA + archivo + q[1]))
		m.set_shader_parameter("tipo", TIPO[id])
		m.set_shader_parameter("cerca", cerca)
		m.set_shader_parameter("claro", 1.0 if cerca == 1.0 else 0.6)
		_mats[archivo] = m
	return _mats[archivo]

static func _ojo(id: String, suyo: BaseMaterial3D) -> Material:
	if not _mats.has("ojo_" + id):
		var o: Array = OJOS[id]
		var m: BaseMaterial3D
		if o[0] == Color.WHITE:
			m = suyo.duplicate()
			m.albedo_color = o[1]
		else:
			m = Tipos.solido(o[0], 0.22, o[2])
			if id == "fantasma":      # solo el frente del ojo: si no, desde atrás se ven dos faros a través de la cabeza
				var g := GradientTexture2D.new()
				g.width = 64
				g.height = 64
				g.fill = GradientTexture2D.FILL_RADIAL
				g.fill_from = Vector2(0.5, 0.5)
				g.fill_to = Vector2(0.5, 0.0)
				g.gradient = Gradient.new()
				g.gradient.offsets = PackedFloat32Array([0.0, 0.42, 0.62])
				g.gradient.colors = PackedColorArray([Color.WHITE, Color(0.8, 0.8, 0.8), Color.BLACK])
				m.albedo_texture = g
				m.emission_texture = g
		_mats["ojo_" + id] = m
	return _mats["ojo_" + id]

static func _adornos(sk: Skeleton3D, archivo: String, cerca: float) -> MeshInstance3D:
	var p := {"mesh": {}}
	var raiz: Node = load(RUTA + archivo + ".glb").instantiate()
	var de: MeshInstance3D = raiz.find_children("*", "MeshInstance3D", true, false)[0]
	p.mesh[archivo] = [de.mesh, de.skin]
	var mi: MeshInstance3D = Rig.skinned(sk, p, archivo)
	for i in range(mi.mesh.get_surface_count()):
		mi.set_surface_override_material(i, _adorno(mi.mesh.surface_get_material(i).resource_name, cerca))
	raiz.free()
	return mi

static func _adorno(n: String, cerca: float) -> ShaderMaterial:
	var k: String = "%s_%.1f" % [n, cerca]
	if not _mats.has(k):
		var m := ShaderMaterial.new()
		var de: Dictionary = ADORNOS[n]
		m.shader = load("res://arte/adorno_claro.gdshader" if de.has("claro") else "res://arte/adorno.gdshader")
		for q in de:
			if q != "claro":
				m.set_shader_parameter(q, de[q])
		m.set_shader_parameter("cerca", cerca)
		_mats[k] = m
	return _mats[k]

## La cara, para los botones de la tienda (la imagen la hace herramientas/personas/foto_piel.gd --fotos).
static func foto(id: String) -> Texture2D:
	if not _fotos.has(id):
		var a := AtlasTexture.new()
		a.atlas = load("res://arte/ui/pieles.png")
		a.region = Rect2(DICE.keys().find(id) * 128, 0, 128, 128)
		_fotos[id] = a
	return _fotos[id]

# ---------------------------------------------------------------- lo que sueltan al aire
static func estrella() -> Texture2D:
	if _estrella == null:
		var im := Image.create_empty(48, 48, false, Image.FORMAT_RGBA8)
		for y in range(48):
			for x in range(48):
				var q := Vector2(absf(x - 23.5), absf(y - 23.5)) / 23.5
				var v: float = maxf(0.0, 1.0 - q.x) * exp(-q.y * 26.0) + maxf(0.0, 1.0 - q.y) * exp(-q.x * 26.0) + exp(-q.length_squared() * 60.0)
				im.set_pixel(x, y, Color(1, 1, 1, clampf(v, 0.0, 1.0)))
		_estrella = ImageTexture.create_from_image(im)
	return _estrella

static func aire(id: String, mano: bool = false) -> CPUParticles3D:
	var q: Array = AIRE[id]
	var c := CPUParticles3D.new()
	c.amount = q[0]
	c.lifetime = q[1]
	c.lifetime_randomness = 0.35
	c.local_coords = false
	c.spread = q[5]
	c.direction = Vector3.UP
	c.initial_velocity_min = q[4] * 0.4
	c.initial_velocity_max = q[4]
	c.gravity = q[6]
	c.preprocess = q[1]
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
	g.colors = PackedColorArray(q[3])
	c.color_ramp = g
	c.scale_amount_min = 0.55
	c.scale_amount_max = 1.2
	c.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	c.position = Vector3(0, 1.0, 0)
	c.emission_box_extents = Vector3(0.22, 0.65, 0.16)
	var lado: float = q[2] * (0.42 if mano else 1.0)
	var malla: Mesh = QuadMesh.new()
	match q[8]:
		"gota":
			malla = BoxMesh.new()
			malla.size = Vector3(0.006, 0.030, 0.006)
			malla.material = Tipos.plano(Color.WHITE)
			c.particle_flag_align_y = true
			c.position.y = 0.55
			c.emission_box_extents = Vector3(0.20, 0.03, 0.17)
		"nube":
			malla.size = Vector2(lado, lado)
			malla.material = Revuelta.nube()
			c.angle_max = 360.0
			c.anim_offset_max = 1.0
			if id == "fantasma":
				c.position.y = 0.45
				c.emission_box_extents = Vector3(0.20, 0.35, 0.16)
		_:
			malla.size = Vector2(lado, lado)
			var tex: Texture2D = {"bola": MiniEscena.bolita(), "estrella": estrella(), "cuadro": Tipos.punto(Color.WHITE)}[q[8]]
			var k: String = "aire_" + id
			if not _mats.has(k):
				_mats[k] = Tipos.cartel(Color.WHITE, tex, q[7])
			malla.material = _mats[k]
	if id == "zombi":                 # moscas: dan vueltas y vuelven
		c.radial_accel_min = -2.6
		c.radial_accel_max = -1.4
		c.tangential_accel_min = -2.0
		c.tangential_accel_max = 2.0
		c.position.y = 1.35
		c.emission_box_extents = Vector3(0.35, 0.35, 0.35)
	elif id == "oro":
		var cr := Curve.new()
		cr.add_point(Vector2(0, 0))
		cr.add_point(Vector2(0.4, 1))
		cr.add_point(Vector2(1, 0))
		c.scale_amount_curve = cr
		c.emission_box_extents = Vector3(0.28, 0.70, 0.22)
	c.mesh = malla
	if mano:
		c.amount = maxi(4, q[0] / 2)
		c.position = Vector3(0, -0.28, -0.42)
		c.emission_box_extents = Vector3(0.26, 0.05, 0.13)
		if q[8] == "nube":
			c.color_ramp.colors = PackedColorArray(q[3].map(func(x): return Color(x, x.a * 0.55)))
	return c

## En la vitrina: el piso como queda cuando se para encima.
static func podio(id: String) -> MeshInstance3D:
	if not Huellas.CLASES.has(id):
		return null
	var mi := MeshInstance3D.new()
	mi.mesh = Huellas.malla()
	var m: ShaderMaterial = Huellas.material()
	m.set_shader_parameter("reloj", 3.2)
	m.set_shader_parameter("fija", Vector4(0.0, Huellas.CLASES[id][0], 0.25, 30.0))
	mi.material_override = m
	mi.scale = Vector3.ONE * Huellas.CLASES[id][2] * (1.9 if id in ["hielo", "zombi", "sangre"] else 1.2)
	mi.position.y = 0.004
	return mi

class_name Art
## Ayudas para usar los .glb de res://modelos (personajes, brazos y armas). Los del escenario van por est.gd.

static var _cache: Dictionary = {}

## Copia nueva de un .glb de res://modelos
static func scene(name: String) -> Node3D:
	if not _cache.has(name):
		_cache[name] = load("res://modelos/%s.glb" % name)
	var n: Node3D = _cache[name].instantiate()
	_tune(n)
	return n

static func meshes(n: Node) -> Array:
	var out: Array = n.find_children("*", "MeshInstance3D", true, false)
	if n is MeshInstance3D:
		out.append(n)
	return out

# los haces de luz usan mezcla aditiva y glTF no la guarda (van marcados con "_add")
static func _tune(n: Node) -> void:
	for mi in meshes(n):
		var me: Mesh = mi.mesh
		for i in range(me.get_surface_count()):
			var m: BaseMaterial3D = me.surface_get_material(i) as BaseMaterial3D
			if m == null:
				continue
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			if m.resource_name.ends_with("_add"):
				m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD

static func dim(n: Node, k: float) -> void:
	for mi in meshes(n):
		for i in range(mi.mesh.get_surface_count()):
			var m: Material = mi.mesh.surface_get_material(i)
			if m != null:
				var c: Material = m.duplicate()
				var t: Color = Tipos.su_tinte(c)
				Tipos.tinte(c, Color(t.r * k, t.g * k, t.b * k, t.a))
				mi.set_surface_override_material(i, c)

static func hide_visuals(body: Node) -> void:
	for c in body.get_children():
		if c is VisualInstance3D:
			c.visible = false

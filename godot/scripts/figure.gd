class_name Figure
## Materiales y piezas sueltas, y la entrada a los personajes animados.

static func mat(c: Color, rough: float = 0.9, emis: Color = Color(0, 0, 0)) -> StandardMaterial3D:
	return Tipos.solido(c, rough, emis)

static func box(parent: Node3D, size: Vector3, pos: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	mi.mesh = b
	mi.position = pos
	mi.material_override = m
	parent.add_child(mi)
	return mi

static func ball(parent: Node3D, r: float, pos: Vector3, m: Material, squash: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 14
	s.rings = 8
	mi.mesh = s
	mi.position = pos
	mi.scale = squash
	mi.material_override = m
	parent.add_child(mi)
	return mi

## Personaje animado (ver rig.gd). Mira hacia -Z.
static func build(kind: String) -> Rig:
	return Rig.new(kind)

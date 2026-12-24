class_name Rumbo
extends RefCounted
## Por dónde se llega caminando de un punto a otro sin chocar con paredes, muebles ni puertas cerradas.
## Es una malla de navegación plana hecha con los mismos rectángulos de choque del mapa (world.json); se rehace sola, en otro hilo,
## cada vez que se abre una puerta. La usan los enemigos y los jefes para perseguir (enemy.gd, _hacia).

const RADIO := 0.38          # medio cuerpo y un poco de aire
const E := 100.0             # la malla se calcula en centímetros: el que la hace redondea a dos decimales
const LEJOS := 0.9           # si el camino termina a más de esto de donde está el otro, es que no se puede llegar
## Cuántos enemigos te buscan a la vez cuando ninguno te ve. Los demás esperan su turno: si no, el edificio entero hace fila en la puerta.
const BUSCAN := {"facil": 2, "normal": 3, "dificil": 4, "pesadilla": 6}

var lista: bool = false
var _mapa: RID
var _zona: RID
var _malla: NavigationPolygon
var _vez: int = 0

func _init() -> void:
	_mapa = NavigationServer2D.map_create()
	NavigationServer2D.map_set_active(_mapa, true)
	_zona = NavigationServer2D.region_create()
	NavigationServer2D.region_set_map(_zona, _mapa)

func _notification(que: int) -> void:
	if que == NOTIFICATION_PREDELETE:
		NavigationServer2D.free_rid(_zona)
		NavigationServer2D.free_rid(_mapa)

static func _rect(x: float, z: float, w: float, d: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x, z) * E, Vector2(x + w, z) * E, Vector2(x + w, z + d) * E, Vector2(x, z + d) * E])

## pisos = [{x, z, w, d}], paredes = [{r: [x, z, w, d]}]. Mientras se calcula sirve la malla anterior.
func rehace(pisos: Array, paredes: Array, ya: bool = false) -> void:
	var g := NavigationMeshSourceGeometryData2D.new()
	for p in pisos:
		g.add_traversable_outline(_rect(p.x, p.z, p.w, p.d))
	for w in paredes:
		g.add_obstruction_outline(_rect(w.r[0], w.r[1], w.r[2], w.r[3]))
	var m := NavigationPolygon.new()
	m.agent_radius = RADIO * E
	_vez += 1
	if ya:
		NavigationServer2D.bake_from_source_geometry_data(m, g)
		_pone(m, _vez)
	else:
		NavigationServer2D.bake_from_source_geometry_data_async(m, g, _pone.bind(m, _vez))

func _pone(m: NavigationPolygon, vez: int) -> void:
	if vez != _vez:              # se abrió otra puerta mientras tanto: vale la última
		return
	_malla = m
	NavigationServer2D.region_set_navigation_polygon(_zona, m)
	lista = true

## Las esquinas por las que hay que pasar, en metros; la primera es el punto de partida. Con dos, el paso es derecho.
func camino(a: Vector3, b: Vector3) -> PackedVector2Array:
	var de := Vector2(a.x, a.z)
	var hasta := Vector2(b.x, b.z)
	if not lista or NavigationServer2D.map_get_iteration_id(_mapa) == 0:
		return PackedVector2Array([de, hasta])
	var c: PackedVector2Array = NavigationServer2D.map_get_path(_mapa, de * E, hasta * E, true)
	if c.is_empty():
		return PackedVector2Array([de, hasta])
	for i in range(c.size()):
		c[i] /= E
	return c

static func llega(c: PackedVector2Array, b: Vector3) -> bool:
	return c.is_empty() or c[-1].distance_to(Vector2(b.x, b.z)) < LEJOS

static func largo(c: PackedVector2Array) -> float:
	var l: float = 0.0
	for i in range(1, c.size()):
		l += c[i].distance_to(c[i - 1])
	return l

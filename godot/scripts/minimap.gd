extends Control
## Plano del piso donde estás: salas (más claras las que ya visitaste), paredes, puertas, escaleras, tiendas,
## notas, prisioneros y enemigos. Llena el marco por el lado corto del piso y se corre siguiendo al jugador.

# x, z, ancho, fondo, nombre. La primera que contiene el punto manda; fuera de todas vale el nombre del piso.
const SALAS := [
	[0.5, 0.5, 2.0, 3.1, "Escalera de gerencia"], [0.5, 3.6, 2.0, 8.4, "Pasillo oeste"], [3.0, 0.5, 5.0, 4.5, "Almacén de carne"],
	[8.5, 0.5, 5.5, 4.5, "Cámaras frigoríficas"], [14.5, 0.5, 6.5, 4.5, "Línea de producción"], [21.5, 0.5, 8.0, 4.5, "Matadero principal"],
	[2.5, 5.0, 27.0, 3.0, "Pasillo central"], [3.0, 8.0, 5.0, 4.0, "Oficinas"], [8.5, 8.0, 5.5, 4.0, "Generador"],
	[14.5, 8.0, 5.5, 4.0, "Mantenimiento"], [20.5, 8.0, 9.0, 4.0, "Celdas"], [0.5, 12.5, 6.5, 4.5, "Cámara de carga"],
	[7.5, 12.5, 7.5, 4.5, "Almacén general"], [15.5, 12.5, 5.5, 4.5, "Sala de procesamiento"], [21.0, 12.5, 8.5, 4.5, "Seguridad"],
	[8.0, 17.5, 13.0, 2.0, "Pasillo de salida"], [21.5, 17.5, 8.0, 2.0, "Casa de guardia"],
	[1.0, 22.0, 6.0, 5.0, "Oficina del capataz"], [21.0, 20.0, 8.6, 6.0, "Barracón"], [24.0, 30.4, 5.6, 5.2, "Torre de vigilancia"],
	[19.5, 28.0, 4.0, 6.6, "Corrales"], [0.1, 20.0, 29.8, 15.9, "Patio de carga"],
	[41.0, 1.5, 5.5, 4.5, "Escalera del sótano"], [49.0, 1.5, 6.0, 6.0, "Calderas"], [41.0, 7.0, 6.5, 8.0, "Depósito"],
	[49.0, 10.0, 6.0, 5.0, "Celdas del sótano"], [41.0, 16.0, 6.5, 10.0, "Pasillo inundado"], [48.0, 16.0, 7.0, 10.0, "Planta de agua"],
	[41.0, 26.5, 7.0, 7.5, "Cámara de pruebas"], [48.5, 26.5, 6.5, 7.5, "Morgue"],
	[70.5, 0.5, 4.0, 4.5, "Escalera"], [75.0, 0.5, 6.0, 4.5, "Secretaría"], [81.5, 0.5, 9.5, 4.5, "Gerencia general"],
	[91.5, 0.5, 8.0, 4.5, "Sala de directorio"], [70.5, 5.5, 29.0, 2.5, "Pasillo norte"], [70.5, 8.5, 7.5, 4.5, "Archivo"],
	[78.5, 8.5, 5.0, 4.5, "Baño"], [84.0, 8.0, 2.5, 5.5, "Pasillo norte"], [87.0, 8.5, 12.5, 4.5, "Laboratorio"],
	[70.5, 13.5, 29.0, 2.0, "Pasillo sur"], [70.5, 16.0, 8.5, 3.5, "Sala de vigilancia"], [79.5, 16.0, 10.5, 3.5, "Comedor"],
	[90.5, 16.0, 9.0, 3.5, "Habitación del gerente"],
	[116.5, 12.5, 9.5, 7.0, "Rincón del escritor"], [134.5, 11.5, 11.0, 8.0, "Guarida"], [136.5, 0.5, 9.0, 5.5, "Cuarto cerrado"],
	[116.5, 0.5, 29.0, 19.0, "Ático"]]

const HUESO := Color(0.80, 0.72, 0.60)
const ORO := Color(1.0, 0.80, 0.38)

var main: Node
var fijo: Control          # lo que no se mueve: se dibuja una vez y después solo se corre
var vivo: Control          # notas, prisioneros y enemigos
var yo: Control            # flecha del jugador
var piso: Dictionary = {}
var paredes: int = -1
var sala: int = -1
var vistas: Dictionary = {}
var esc: float = 6.0
var t: float = 0.0

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	fijo = _capa(self, _dibuja_fijo)
	vivo = _capa(fijo, _dibuja_vivo)
	yo = _capa(fijo, _dibuja_yo)

func _capa(padre: Node, f: Callable) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(f)
	padre.add_child(c)
	return c

## Número de sala (o -1) en ese punto del mapa.
static func sala_en(x: float, z: float) -> int:
	for i in range(SALAS.size()):
		var s: Array = SALAS[i]
		if x >= s[0] and x <= s[0] + s[2] and z >= s[1] and z <= s[1] + s[3]:
			return i
	return -1

func nombre() -> String:
	return SALAS[sala][4] if sala >= 0 else String(piso.get("n", ""))

func _process(delta: float) -> void:
	if main == null or main.player == null or main.floor_rect.is_empty():
		return
	var p: Vector3 = main.player.global_position
	var cambia: bool = main.floor_rect != piso or main.walls_data.size() != paredes
	if cambia:
		piso = main.floor_rect
		paredes = main.walls_data.size()
		esc = maxf(size.x / float(piso.w), size.y / float(piso.d))
	var s: int = -1 if main.endless.on else sala_en(p.x, p.z)
	if main.endless.on:
		sala = -1
	elif s >= 0 and s != sala:
		sala = s
		vistas[s] = true
		cambia = true
	if cambia:
		fijo.queue_redraw()
	# el plano se corre para que el jugador quede al centro, sin pasarse de los bordes
	var en := Vector2(p.x - float(piso.x), p.z - float(piso.z)) * esc
	var todo := Vector2(piso.w, piso.d) * esc
	fijo.position = Vector2(_corre(en.x, todo.x, size.x), _corre(en.y, todo.y, size.y))
	yo.position = en
	yo.rotation = -main.player.yaw
	t -= delta
	if t <= 0.0:
		t = 0.08
		vivo.queue_redraw()

static func _corre(en: float, todo: float, ve: float) -> float:
	return (ve - todo) / 2.0 if todo <= ve else clampf(ve / 2.0 - en, ve - todo, 0.0)

func _en(x: float, z: float) -> Vector2:
	return Vector2(x - float(piso.x), z - float(piso.z)) * esc

func _dentro(x: float, z: float) -> bool:
	return x >= piso.x and x <= piso.x + piso.w and z >= piso.z and z <= piso.z + piso.d

func _dibuja_fijo() -> void:
	if piso.is_empty():
		return
	if main.endless.on:
		fijo.draw_rect(Rect2(Vector2.ZERO, Vector2(piso.w, piso.d) * esc), Color(0.30, 0.24, 0.20, 0.85))
	for i in range(SALAS.size() - 1, -1, -1):       # las chicas quedan encima de las que las contienen
		var s: Array = SALAS[i]
		if main.endless.on or not _dentro(s[0] + s[2] / 2.0, s[1] + s[3] / 2.0):
			continue
		var c: Color = Color(0.46, 0.33, 0.24, 0.95) if i == sala else (Color(0.31, 0.255, 0.21, 0.92) if vistas.has(i) else Color(0.155, 0.13, 0.115, 0.92))
		fijo.draw_rect(Rect2(_en(s[0], s[1]), Vector2(s[2], s[3]) * esc), c)
	var altas: Array = []
	for w in main.walls_data:
		var r: Array = w.r
		if r[0] + r[2] < piso.x or r[0] > piso.x + piso.w or r[1] + r[3] < piso.z or r[1] > piso.z + piso.d:
			continue
		var q := Rect2(_en(r[0], r[1]), Vector2(maxf(1.0, r[2] * esc), maxf(1.0, r[3] * esc)))
		if w.h == null or float(w.h) >= 2.0:
			altas.append(q)
		else:
			fijo.draw_rect(q, Color(0.10, 0.075, 0.06, 0.85))       # muebles y máquinas
	for q in altas:
		fijo.draw_rect(q.grow(1.0), Color(0.03, 0.02, 0.02, 0.9))
	for q in altas:
		fijo.draw_rect(q, HUESO)
	if main.endless.on:
		return
	for d in main.W.doors:
		if _dentro(d[0], d[1]):
			fijo.draw_rect(Rect2(_en(d[0], d[1]), Vector2(d[2], d[3]) * esc).grow(-0.5), Color(0.55, 0.28, 0.15, 0.95))
	for s in main.stair_list:
		if _dentro(s.x, s.z):
			var c: Vector2 = _en(s.x, s.z)
			for k in range(4):
				fijo.draw_rect(Rect2(c + Vector2(-6.0, -6.0 + 3.6 * k), Vector2(12.0, 1.8)), ORO)
	for s in main.W.shops:
		if _dentro(s[0], s[1]):
			fijo.draw_texture_rect(Ui.icono("carrito"), Rect2(_en(s[0], s[1]) - Vector2(8, 8), Vector2(16, 16)), false)

func _dibuja_vivo() -> void:
	if piso.is_empty():
		return
	for n in main.note_nodes:
		if n.visible and _dentro(n.position.x, n.position.z):
			var c: Vector2 = _en(n.position.x, n.position.z)
			vivo.draw_rect(Rect2(c - Vector2(4, 5), Vector2(8, 10)), Color(0, 0, 0, 0.8))
			vivo.draw_rect(Rect2(c - Vector2(3, 4), Vector2(6, 8)), Color(1.0, 0.90, 0.45))
	for pr in main.prisoners:
		var a: Vector3 = pr.node.position
		if not pr.freed and _dentro(a.x, a.z):
			vivo.draw_circle(_en(a.x, a.z), 4.5, Color(0, 0, 0, 0.8))
			vivo.draw_circle(_en(a.x, a.z), 3.2, Color(0.55, 0.88, 1.0))
	for e in main.enemies:
		if e.dead or not _dentro(e.global_position.x, e.global_position.z):
			continue
		var c: Vector2 = _en(e.global_position.x, e.global_position.z)
		if e.alert and not e.lo_ve:           # te perdió de vista y te busca
			vivo.draw_circle(c, 6.0, Color(1.0, 0.62, 0.10, 0.30))
			vivo.draw_circle(c, 3.4, Color(1.0, 0.66, 0.16))
		elif e.alert:
			vivo.draw_circle(c, 6.5, Color(1.0, 0.10, 0.05, 0.35))
			vivo.draw_circle(c, 3.6, Color(1.0, 0.22, 0.12))
		else:
			vivo.draw_circle(c, 3.6, Color(0, 0, 0, 0.6))
			vivo.draw_circle(c, 2.6, Color(0.72, 0.18, 0.14))

	if main.coop != null:
		for c in main.coop.companeros.values():
			var en: Vector3 = c.global_position
			if c.escondido or not _dentro(en.x, en.z) or (c.dead and Time.get_ticks_msec() % 600 < 200):
				continue
			var k: Vector2 = _en(en.x, en.z)
			var u: Vector2 = Vector2.UP.rotated(-c.yaw)
			var v: Vector2 = u.orthogonal()
			for q in [[1.3, Color(0, 0, 0, 0.85)], [1.0, c.color]]:
				vivo.draw_colored_polygon(PackedVector2Array([k + u * 8.0 * q[0], k + (v * 5.6 - u * 5.6) * q[0], k - u * 2.8 * q[0], k - (v * 5.6 + u * 5.6) * q[0]]), q[1])

func _dibuja_yo() -> void:
	yo.draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(-17, -30), Vector2(17, -30)]), Color(1.0, 0.92, 0.70, 0.16))
	yo.draw_colored_polygon(PackedVector2Array([Vector2(0, -10.5), Vector2(7.5, 7.5), Vector2(0, 4), Vector2(-7.5, 7.5)]), Color(0, 0, 0, 0.85))
	yo.draw_colored_polygon(PackedVector2Array([Vector2(0, -8), Vector2(5.4, 5.6), Vector2(0, 2.8), Vector2(-5.4, 5.6)]), Color(1, 0.98, 0.92))

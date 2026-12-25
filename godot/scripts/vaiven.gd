class_name Vaiven
extends Node3D
## Las puertas de vaivén de la Cámara de Carga, la sala donde empieza la historia: dos hojas con ojo de buey que se abren solas al
## empujarlas y vuelven bailando, como las de una cocina. No frenan a nadie, pero cerradas no dejan ver: a través de ellas ningún
## enemigo te descubre (capa VISTA, que miran main.has_los y main.a_la_vista). Tú sí ves por el vidrio.
## Cada pantalla las mueve sola, según quién ande cerca. El modelo es puerta_cocina.glb (herramientas/estructuras/piezas.py).

const VISTA := 16                  # capa de choque que solo tapa la mirada
## [lugar, giro, cuánto se abre cada hoja hacia -z y hacia +z (en grados)]. En la del norte hay cajas detrás de la hoja derecha.
const PUERTAS := [
	[Vector3(5.0, 0.0, 12.25), 0.0, [[88.0, 88.0], [88.0, 28.0]]],
	[Vector3(7.25, 0.0, 15.0), 90.0, [[88.0, 88.0], [88.0, 88.0]]],
]
const BISAGRA := 0.955             # de la mitad del paso a la bisagra
const TAPA := 0.38                 # con menos giro que esto (radianes) la hoja sigue tapando
const LEJOS := 26.0                # más allá de esto no se mueven ni se dibujan

var main: Node
var hojas: Array = []              # {n, lado, max, min, g, v, tapa, puerta}
var puertas: Array = []            # {n, sala, dentro, sono, cerca}
var _antes: Dictionary = {}        # dónde estaba cada uno que anda cerca

func setup(m: Node) -> void:
	main = m
	for q in PUERTAS:
		var n: Node3D = Est.pieza("puerta_cocina")
		n.position = q[0]
		n.rotation_degrees.y = q[1]
		add_child(n)
		var p: Dictionary = {"n": n, "sono": -9000, "cerca": []}
		puertas.append(p)
		for i in range(2):
			var lado: float = -1.0 if i == 0 else 1.0
			var eje: Node3D = Est.bisagra(n, "hojaL" if i == 0 else "hojaR", Vector3(lado * BISAGRA, 0, 0))
			var cuerpo := StaticBody3D.new()
			cuerpo.collision_layer = VISTA
			cuerpo.collision_mask = 0
			var cs := CollisionShape3D.new()
			var caja := BoxShape3D.new()
			caja.size = Vector3(0.96, 2.34, 0.05)
			cs.shape = caja
			cs.position = Vector3(lado * 0.48, 1.17, 0)
			cuerpo.add_child(cs)
			n.add_child(cuerpo)
			hojas.append({"n": eje, "lado": lado, "max": deg_to_rad(q[2][i][0]), "min": -deg_to_rad(q[2][i][1]), "g": 0.0, "v": 0.0, "tapa": cuerpo, "puerta": p})

## Los que pueden empujar: [dónde está, a qué velocidad va].
func _gente(delta: float) -> Array:
	var l: Array = []
	var quedan: Dictionary = {}
	var quienes: Array = main.jugadores()
	for e in main.enemies:
		if not e.dead and e.visible:
			quienes.append(e)
	for q in quienes:
		var at: Vector3 = q.global_position
		if at.x > 12.0 or at.z < 7.0 or at.z > 20.0:       # las dos puertas están juntas
			continue
		var k: int = q.get_instance_id()
		var v := Vector3.ZERO
		if _antes.has(k):
			v = ((at - _antes[k]) / maxf(delta, 0.001)).limit_length(7.0)
		quedan[k] = at
		l.append([at, v])
	_antes = quedan
	return l

func _physics_process(delta: float) -> void:
	var c: Vector3 = main.player.global_position
	visible = not main.endless.on and c.distance_to(PUERTAS[0][0]) < LEJOS
	if main.endless.on or main.cine.active:
		return
	var l: Array = _gente(delta)
	for p in puertas:
		p.cerca = []
		for q in l:
			var a: Vector3 = p.n.global_transform.affine_inverse() * q[0]
			if absf(a.x) < 1.3 and absf(a.z) < 3.0:
				var v: Vector3 = p.n.global_basis.inverse() * q[1]
				p.cerca.append([a, v])
	for h in hojas:
		_mueve(h, delta)

## g > 0: la hoja abierta hacia -z.
func _mueve(h: Dictionary, delta: float) -> void:
	var quiere: float = 0.0
	for q in h.puerta.cerca:
		var a: Vector3 = q[0]
		if a.x * h.lado < -0.35:                                   # pasa por la otra hoja
			continue
		var hacia: float = 1.0 if a.z >= 0.0 else -1.0             # empuja para el otro lado de donde está
		if absf(h.g) > 0.3 and signf(h.g) == -hacia and absf(a.z) < 1.15:
			quiere = signf(h.g)                                    # ya pasó, pero todavía está donde barre la hoja
			break
		if absf(a.z) < 0.52 + clampf(-q[1].z * hacia * 0.30, 0.0, 1.7):
			quiere = signf(h.g) if absf(h.g) > 0.3 and absf(a.z) < 0.3 else hacia
	var antes: float = h.g
	if quiere == 0.0 and h.g == 0.0 and h.v == 0.0:
		return
	var dt: float = minf(delta, 0.03)
	if quiere != 0.0:
		var hasta: float = h.max if quiere > 0.0 else h.min
		if absf(h.g) < 0.12 and absf(h.v) < 1.0:
			_suena(h, "vaiven_abre", 0.0)
		h.v += ((hasta - h.g) * 170.0 - h.v * 21.0) * dt
	else:
		h.v += (-h.g * 34.0 - h.v * 2.7) * dt
	h.g += h.v * dt
	if h.g > h.max or h.g < h.min:
		h.g = clampf(h.g, h.min, h.max)
		h.v *= -0.15
	if quiere == 0.0:
		if signf(antes) != signf(h.g) and absf(h.v) > 0.9:         # pasó por el marco: cada vez más despacio
			_suena(h, "vaiven_bate", linear_to_db(clampf(absf(h.v) / 6.0, 0.10, 1.0)))
		if absf(h.g) < 0.006 and absf(h.v) < 0.05:
			h.g = 0.0
			h.v = 0.0
	h.n.rotation.y = h.g * -h.lado
	h.tapa.collision_layer = VISTA if absf(h.g) < TAPA else 0

## Las dos hojas de una puerta suenan como una.
func _suena(h: Dictionary, n: String, db: float) -> void:
	var ya: int = Time.get_ticks_msec()
	if ya - h.puerta.sono < 170:
		return
	h.puerta.sono = ya
	main.suena_en(n, h.puerta.n.global_position + Vector3(0, 1.2, 0), db)

func cerradas() -> bool:
	return hojas.all(func(h): return absf(h.g) < TAPA)

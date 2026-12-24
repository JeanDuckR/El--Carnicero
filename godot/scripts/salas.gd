class_name Salas
extends Node
## Dibuja solo las salas que se alcanzan a ver desde donde está la cámara. La lista de qué se ve desde cada metro
## cuadrado viene calculada en data/salas.json (herramientas/estructuras/salas.py).

const NADA := 65535
var x0: float
var z0: float
var nz: int
var nz2: int
var sala: PackedByteArray          # sala de cada cuadro de 50 cm
var ve: PackedByteArray            # conjunto a la vista desde cada cuadro de 1 m
var ve_c: PackedByteArray          # igual, con la puerta del patio cerrada
var grupos: Array
var fuera: Dictionary = {}         # salas del patio
var nodos: Dictionary = {}         # nombre -> número
var mapa: Node3D
var viva: PackedByteArray          # 1 = sala a la vista
var cosas: Array = []              # [mallas, sala, se toma]: lo suelto (comida, notas, monedas, jaulas)
var sin_tomar: bool = false        # en las escenas no se dibuja lo que se puede recoger
var ahora: String = ""
var afuera: bool = false           # se alcanza a ver el patio

func setup() -> void:
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/salas.json"))
	x0 = j.x
	z0 = j.z
	nz = int(j.nz)
	nz2 = int(j.nz2)
	sala = Marshalls.base64_to_raw(j.sala)
	ve = Marshalls.base64_to_raw(j.ve)
	ve_c = Marshalls.base64_to_raw(j.ve_c)
	grupos = j.grupos
	for k in j.fuera:
		fuera[int(k)] = true
	for i in range(j.nodos.size()):
		nodos[j.nodos[i]] = i
	viva.resize(j.nodos.size())
	viva.fill(1)

## Número de sala de un punto del mapa (-1 = ninguna).
func de(x: float, z: float) -> int:
	var i: int = int(floor((x - x0) * 2.0)) * nz2 + int(floor((z - z0) * 2.0))
	if z < z0 or z >= z0 + nz2 * 0.5 or i < 0 or i >= sala.size():
		return -1
	return sala[i]

func se_ve(k: int) -> bool:
	return k < 0 or k >= viva.size() or viva[k] == 1

## Algo que no se mueve y se esconde junto con su sala. Se usa la capa de dibujo y no "visible", que en las monedas,
## notas y comida significa "todavía no lo toman".
func cuelga(n: Node3D, se_toma: bool = false) -> void:
	var p: Vector3 = n.global_position if n.is_inside_tree() else n.position
	var l: Array = Art.meshes(n)
	if n is MeshInstance3D and not l.has(n):
		l.append(n)
	cosas.append([l, de(p.x, p.z), se_toma])

static func piso_de(x: float) -> String:
	return "pb" if x < 35.0 else ("so" if x < 63.0 else ("ge" if x < 108.0 else "at"))

## Lo que se puede recoger aparece o desaparece (para las escenas).
func recogibles(se_ven: bool) -> void:
	sin_tomar = not se_ven
	ahora = ""

## Devuelve true si cambió lo que está a la vista. piso "-" = nada (Endless tiene su propio galpón).
func mira(cam: Vector3, piso: String, puerta_abierta: bool) -> bool:
	var g: int = NADA
	var i: int = int(floor(cam.x - x0)) * nz + int(floor(cam.z - z0))
	if piso != "-" and cam.y < 2.9 and cam.y > 0.0 and cam.z >= z0 and cam.z < z0 + nz and i >= 0 and i * 2 + 1 < ve.size():
		g = (ve if puerta_abierta else ve_c).decode_u16(i * 2)
	var clave: String = str(g) if g != NADA else piso
	if clave == ahora:
		return false
	ahora = clave
	afuera = false
	if g != NADA:
		viva.fill(0)
		for k in grupos[g]:
			viva[int(k)] = 1
			if fuera.has(int(k)):
				afuera = true
	else:
		for n in nodos:
			viva[nodos[n]] = 1 if String(n).begins_with(piso) else 0
		afuera = piso == "pb"
	for n in mapa.get_children():
		var k: int = nodos.get(String(n.name), -1)
		n.visible = viva[k] == 1 if k >= 0 else afuera
	for c in cosas:
		var capa: int = 1 if (c[1] < 0 or viva[c[1]] == 1) and not (sin_tomar and c[2]) else 0
		for h in c[0]:
			if is_instance_valid(h):
				h.layers = capa
	return true

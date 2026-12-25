class_name Companero
extends CharacterBody3D
## Otro jugador, visto desde esta pantalla. Se mueve con lo que llega por la red (coop.gd).
## Para los enemigos del anfitrión vale lo mismo que el jugador: tiene lugar, vida, hurt() y push(). El daño se le manda a su pantalla,
## que es la que sabe si estaba bloqueando.

enum {NADA, FRENA, TODO}            # las mismas de player.gd
# cómo sostiene cada arma: familia de movimientos y espera
const MANOS := {"cuchilla": ["cuchillo", "reposo_arma"], "machete": ["cuchillo", "reposo_arma"], "espada": ["garrote", "reposo_arma"],
	"mazo": ["mazo", "reposo_mazo"], "hacha": ["mazo", "reposo_mazo"], "pistola": ["pistola", "reposo_pistola"],
	"escopeta": ["escopeta", "reposo_escopeta"], "ballesta": ["escopeta", "reposo_escopeta"], "v": ["brujo", "reposo_brujo"], "b": ["mazo", "reposo_mazo"]}
const SE_FUE := 4000                # sin noticias suyas por este tiempo (ms), los enemigos lo dejan en paz

var main: Node
var red_id: int = 0
var clave: int = 0
var puesto: int = 0                 # 0 a 3: su color
var nombre: String = "Cerdo"
var color: Color = Color.WHITE
var look: Dictionary = {}
var model: Rig
var arma: String = ""
var hp: float = 100.0
var mhp: float = 100.0
var dead: bool = false              # caído
var guardia: bool = false
var crouching: bool = false         # agachado: los enemigos se fijan menos
var ocupado: bool = false           # tiene algo abierto encima: un menú, una nota, un minijuego
var escondido: bool = false         # está en un lugar que los demás no ven
var visto: int = 0
var rastro := Rastro.new()
var yaw: float = 0.0
var pitch: float = 0.0
# lo que miran los enemigos en un jugador
var parries: int = 0
var shake: float = 0.0
var inv: float = 0.0
var _filo: BoneAttachment3D
var _punta := Vector3.ZERO
var _n: int = 0
var _alerta: float = 0.0
var _vive: int = 0                  # hasta cuándo no se le cree que sigue caído (acaban de levantarlo)
var _letrero: Label3D
var _luz: SpotLight3D
var _aro: MeshInstance3D
var _puesto: Array = []             # lo que lleva puesto: sombrero, pañuelo

func setup(m: Node, id: int, q: Dictionary) -> void:
	main = m
	red_id = id
	collision_layer = 2
	collision_mask = 0
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.33
	cap.height = 1.7
	cs.shape = cap
	cs.position.y = 0.85
	add_child(cs)
	model = Rig.new("amigo")
	add_child(model)
	_letrero = Label3D.new()
	_letrero.font = Ui.letra("fuerte")
	_letrero.font_size = 44
	_letrero.outline_size = 14
	_letrero.pixel_size = 0.0036
	_letrero.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_letrero.position.y = 2.12
	_letrero.outline_modulate = Color(0.05, 0.02, 0.02, 0.9)
	add_child(_letrero)
	_luz = SpotLight3D.new()
	_luz.position = Vector3(0.16, 1.42, -0.25)
	_luz.spot_range = 13.0
	_luz.spot_angle = 34.0
	_luz.light_energy = 0.8
	_luz.spot_attenuation = 1.4
	add_child(_luz)
	es(id, q)
	empuna("cuchilla")
	visto = Time.get_ticks_msec()

## Quién es: puede volver con otro número de conexión, y cambiar de aspecto.
func es(id: int, q: Dictionary) -> void:
	red_id = id
	clave = int(q.clave)
	puesto = int(q.x)
	nombre = q.n
	color = Red.COLORES[puesto % Red.COLORES.size()]
	if _aro == null:
		_aro = Magia.marca(Magia.ARO, color, Vector2(0.48, 0.48))
		_aro.position.y = 0.03
		add_child(_aro)
	_viste(q.look)
	_escribe()

# piel y sombrero de la tienda del Endless; el pañuelo es del color del jugador, para distinguirlo de lejos
func _viste(l: Dictionary) -> void:
	if not _puesto.is_empty() and l == look:
		return
	look = l
	for n in _puesto:
		n.queue_free()
	_puesto = []
	var ui: RefCounted = main.endless.ui
	Pieles.cuerpo(model, str(l.get("skin", "rosa")))
	main.huellas.olvida(clave)
	var hat: Node3D = ui._hat(str(l.get("hat", "nada")))
	if hat != null:
		var ba := BoneAttachment3D.new()
		model.skel.add_child(ba)
		ba.bone_name = "cabeza"
		hat.scale = Vector3.ONE * 0.72
		hat.position = Vector3(0, 1.625, 0.035) - model.skel.get_bone_global_rest(model.skel.find_bone("cabeza")).origin
		ba.add_child(hat)
		_puesto.append(ba)
	_puesto.append(_panuelo())
	if main.endless.data.sh.has(l.get("esc", "")):
		_puesto.append(_escudo(l.esc))

# en el antebrazo izquierdo, con la cara para afuera
func _escudo(k: String) -> BoneAttachment3D:
	var ba := BoneAttachment3D.new()
	model.skel.add_child(ba)
	ba.bone_name = "antebrazoL"
	var hueso: Transform3D = model.skel.get_bone_global_rest(model.skel.find_bone("antebrazoL"))
	var mano: Vector3 = model.skel.get_bone_global_rest(model.skel.find_bone("manoL")).origin
	var largo: Vector3 = (mano - hueso.origin).normalized()                # del codo a la mano
	var afuera: Vector3 = (Vector3(1, 0, 0) - largo * largo.x).normalized()
	var n: Node3D = Est.trozo("escudos", k)
	n.transform = hueso.affine_inverse() * Transform3D(Basis(largo.cross(afuera), -largo, afuera).orthonormalized().scaled(Vector3.ONE * 0.8), hueso.origin.lerp(mano, 0.55) + afuera * 0.07)
	ba.add_child(n)
	return ba

func _panuelo() -> BoneAttachment3D:
	var ba := BoneAttachment3D.new()
	model.skel.add_child(ba)
	ba.bone_name = "cuello"
	var m := Figure.mat(color.darkened(0.25), 0.9)
	var g := Node3D.new()
	g.transform = model.skel.get_bone_global_rest(model.skel.find_bone("cuello")).affine_inverse()
	ba.add_child(g)
	var at: Vector3 = model.skel.get_bone_global_rest(model.skel.find_bone("cuello")).origin
	var t := TorusMesh.new()
	t.inner_radius = 0.072
	t.outer_radius = 0.118
	t.rings = 18
	t.ring_segments = 8
	var aro := MeshInstance3D.new()
	aro.mesh = t
	aro.material_override = m
	aro.position = at + Vector3(0, 0.015, 0.012)
	aro.rotation.x = 0.22
	g.add_child(aro)
	var pico := MeshInstance3D.new()
	var pr := PrismMesh.new()
	pr.size = Vector3(0.19, 0.15, 0.022)
	pico.mesh = pr
	pico.material_override = m
	pico.position = at + Vector3(0, -0.075, 0.125)
	pico.rotation = Vector3(-0.35, 0, PI)
	g.add_child(pico)
	return ba

## Cambia el arma que se le ve en la mano.
func empuna(k: String) -> void:
	if k == arma:
		return
	arma = k
	if _filo != null:
		Coop.borra(_filo)
	_filo = Coop.en_mano(main.player.cleaver, model, k)
	var mi: MeshInstance3D = _filo.get_child(0)
	var lejos: float = 0.0
	_punta = Vector3.ZERO
	for v in mi.mesh.get_faces():
		var q: Vector3 = mi.transform * v
		if q.length_squared() > lejos:
			lejos = q.length_squared()
			_punta = q
	var f: Array = MANOS.get(k, MANOS.get(k.left(1), MANOS.cuchilla))
	model.usa(f[0], f[1])

func punta() -> Vector3:
	return _filo.global_transform * _punta

# ---------------------------------------------------------------- lo que llega
## Dónde y cómo está: [ms, x, y, z, giro, inclinación, marcas, arma, vida, vida máxima]
func llega(s: Array) -> void:
	if s.size() < 10:
		return
	visto = Time.get_ticks_msec()
	rastro.pon(int(s[0]), Vector3(s[1], s[2], s[3]) / 100.0, float(s[4]) / 1000.0, Coop.CADA_ESTADO * 1000 / 60)
	pitch = float(s[5]) / 1000.0
	var f: int = int(s[6])
	guardia = f & Coop.GUARDIA != 0
	ocupado = f & Coop.OCUPADO != 0
	escondido = f & Coop.ESCONDIDO != 0
	_luz.visible = f & Coop.LINTERNA != 0 and f & Coop.CAIDO == 0
	crouching = f & Coop.AGACHADO != 0
	model.gait = "escritor_acecho" if crouching else ""
	model.idle = "escritor_guardia" if f & Coop.AGACHADO else MANOS.get(arma, MANOS.get(arma.left(1), MANOS.cuchilla))[1]
	empuna(main.player.ARMAS[clampi(int(s[7]), 0, main.player.ARMAS.size() - 1)])
	hp = float(s[8])
	mhp = maxf(1.0, float(s[9]))
	var cae: bool = f & Coop.CAIDO != 0
	if cae != dead and not (cae and Time.get_ticks_msec() < _vive):
		if cae:
			_cae()
		else:
			levanta()
	_escribe()

func _cae() -> void:
	dead = true
	collision_layer = 0
	model.die(Vector3(sin(yaw), 0, cos(yaw)), "muerte_atras")
	main.coop.cayo(self)

func levanta() -> void:
	_vive = Time.get_ticks_msec() + 900
	if not dead:
		return
	dead = false
	collision_layer = 2
	model.levanta()

## Hace casi nada que se supo de él.
func ausente() -> bool:
	return Time.get_ticks_msec() - visto > SE_FUE

func golpea() -> void:
	_alerta = 3.0
	_n += 1
	model.act(model.hits[_n % model.hits.size()])

func dispara(balas: Array) -> void:
	golpea()
	var de: Vector3 = punta()
	main.disparo(de, balas, de)

# ---------------------------------------------------------------- para los enemigos
func hurt(a: float, from: Vector3, src: Node = null, el: String = "", melee: bool = false, para: int = TODO, empuje := Vector3.ZERO, fuerte: bool = false, _cuando: int = 0) -> void:
	if not dead and not main.cine.active:
		main.coop.dano(self, a, from, src, el, melee, para, empuje, fuerte)

func push(_v: Vector3) -> void:          # va junto con el daño
	pass

func choque() -> Vector3:
	return global_position + Vector3(0, 1.32, 0) + Vector3(-sin(yaw), 0, -cos(yaw)) * 0.7

# ---------------------------------------------------------------- cada cuadro
func _physics_process(delta: float) -> void:
	var hora: float = main.coop.ahora(red_id) - Coop.ATRASO
	var r: Array = rastro.en(hora)
	if r.is_empty():
		velocity = Vector3.ZERO
	else:
		var v: Vector3 = rastro.velocidad(position, r[0], hora)
		if v.length() < 9.0:           # más que eso es ponerse al día con un aviso que llegó tarde: sigue caminando como venía
			velocity = v
		position = r[0]
		yaw = r[1]
	rotation.y = yaw
	_alerta -= delta
	model.vel = Vector3.ZERO if dead else Vector3(velocity.x, 0.0, velocity.z)
	model.alert = guardia or _alerta > 0.0
	visible = not escondido and not main.cine.active and not r.is_empty()
	_luz.rotation.x = pitch
	if visible and not dead:
		main.huellas.anda(clave, str(look.get("skin", "")), position, yaw, absf(velocity.y) < 0.4, delta)
	_aro.visible = not dead
	var lejos: float = global_position.distance_to(main.player.global_position)
	_letrero.visible = lejos < (60.0 if dead else 24.0)
	_letrero.no_depth_test = dead
	_letrero.pixel_size = 0.0036 * clampf(lejos / 7.0, 0.55, 2.6 if dead else 1.6)
	_letrero.position.y = 0.95 if dead else 2.12

func _escribe() -> void:
	var t: String = nombre + ("\nCAÍDO" if dead else (" (ocupado)" if ocupado else (" (sin señal)" if ausente() else "")))
	if _letrero.text != t:
		_letrero.text = t
	_letrero.modulate = Color(1.0, 0.30, 0.24) if dead else color.lightened(0.25)

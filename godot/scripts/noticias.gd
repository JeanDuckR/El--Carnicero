class_name Noticias
extends Node3D
## Escena poscréditos del final de la playa: OINK 24 transmite la rebelión de los humanos saqueadores. Los cuatro Matarifes trajeron a
## cientos de humanos, cocinan vecinos, los cerdos salen a pelear, llegan los tanques y los cuatro dejan un mensaje para el operario 47,
## que lo ve en la tele del hotel. La maneja cine.gd: cuadro() arma cada momento a partir del reloj.
## Decorado: herramientas/estructuras/noticias.py, rebelion.py y hotel.py; gente: herramientas/personas/noticiero.py y saqueadores.py;
## gestos: herramientas/blender/noticias.py y rebelion.py; sonidos y voces: herramientas/sonidos_noticias.py y sonidos_rebelion.py.
## Fuego, multitud y tanques: revuelta.gd. Lo que el canal dibuja encima de la imagen: tele.gd.

# en qué segundo empieza cada parte
const CORTINA := 6.6
const ESTUDIO := 9.0
const CALLE := 23.4
const BANDIDOS := 35.2
const COCINA := 47.9
const PELEA := 60.7
const TANQUES := 72.6
const MENSAJE := 85.4
const HOTEL := 97.8
const DURA := 123.2

const ES := Vector3(1000, 0, 0)       # el estudio, la calle y el hotel se arman lejos del mapa y de la playa
const CA := Vector3(1600, 0, 0)
const HO := Vector3(2200, 0, 0)
const SALA := Vector3(0, 0, -90)      # la recepción, respecto del frente del hotel
const DIR := "res://audio/noticias/"
const PIEZAS := ["nota_mesa", "nota_estudio", "nota_casa_a", "nota_casa_b", "nota_casa_c", "nota_arco", "nota_puesto_a", "nota_puesto_b", "nota_restos", "nota_trozos", "nota_sacos", "nota_farol", "nota_banderines", "nota_calle",
	"nota_tanque", "nota_olla", "nota_asador", "nota_auto", "nota_barricada", "nota_barril", "nota_botin", "nota_armas", "nota_hotel", "nota_lobby", "nota_frente"]
const DIBUJOS := ["s_ocaso_c.png", "s_oink_c.jpg", "s_buscados_c.jpg", "s_rebelion_c.jpg", "s_mensaje_c.jpg", "s_cortinas_c.jpg", "s_nieve_c.png", "s_senal_c.png"]
const SONIDOS := ["voz_rosa5", "voz_rosa6", "voz_rosa7", "voz_rosa8", "voz_movil2", "voz_movil3", "voz_movil4", "voz_movil5", "voz_oficinista1", "voz_cocinero1", "voz_vendedor1", "voz_capitan3", "voz_capitan2", "voz_matarife3", "voz_cuatro",
	"voz_conserje1", "voz_cerdos1", "intro", "base", "oeste", "estatica", "corte", "boom", "tiro", "escopeta", "impacto", "destrozo", "espuela", "tension", "turba", "coro", "fogata", "hierve", "sirena", "helice", "tanques", "canon", "metralla",
	"marcha", "mazazo", "sarten", "vidrio", "prende", "timbre", "coco", "neon", "mensaje_tele"]
const GENTE := ["conductora", "vendedor", "dona", "oficinista", "vecino", "panadera", "bandolero", "viuda", "martillo", "flaco", "saqueador", "saqueadora", "grandote", "cocinero", "soldado", "capitan", "conserje", "playa", "javier"]
const REPITEN := ["vecino2", "panadera2", "saqueador2", "saqueador3", "saqueadora2", "grandote2", "soldado2", "soldado3", "soldado4", "playa2"]
const CASA := {"conductora": "estudio", "playa": "hotel", "playa2": "lobby", "javier": "lobby", "conserje": "lobby"}         # los demás, en la calle
const ARMAS := {"vendedor": "mazo", "dona": "palo", "oficinista": "cuchillo", "vecino": "horquilla", "panadera": "sarten", "vecino2": "pala", "panadera2": "cuchilla", "saqueador": "bate", "saqueador2": "antorcha", "saqueador3": "barreta",
	"saqueadora": "hacha", "saqueadora2": "cuchilla", "grandote": "mazo", "grandote2": "antorcha", "cocinero": "cucharon"}
## los cuatro que mandan, en el orden en que se presentan: puesto en la fila, letras de su ficha y de qué lado van
const BANDA := [{"k": "flaco", "p": Vector3(2.75, 0, -0.55), "n": "EL FLACO", "d": "Vació catorce bancos. Reparte con su gente.", "p$": "$ 120.000", "izq": true},
	{"k": "martillo", "p": Vector3(-1.55, 0, 0.0), "n": "MARTILLO", "d": "Abre las puertas de la ciudad a mazazos.", "p$": "$ 200.000", "izq": false},
	{"k": "viuda", "p": Vector3(1.45, 0, 0.15), "n": "LA VIUDA", "d": "Siete maridos. Cero testigos.", "p$": "$ 350.000", "izq": true},
	{"k": "bandolero", "p": Vector3(0.0, 0, 0.95), "n": "EL MATARIFE", "d": "Jefe de la rebelión. Busca al operario 47.", "p$": "$ 1.000.000", "izq": false}]
const GOLPES := [4.34, 6.20, 8.06, 9.92]     # golpes de la música (oeste.wav): la imagen se congela en cada uno
const LODO := "VILLA LODO"

var cine: Node
var t: float = 0.0
var tv: Tele
var estudio: Node3D
var gran: StandardMaterial3D          # la pantalla del estudio
var luces_estudio: Array = []         # [luz, fuerza]
var calle: Node3D
var hotel: Node3D
var fachada: Node3D
var lobby: Node3D
var tele3: StandardMaterial3D         # la tele de la recepción
var brillo_tv: OmniLight3D
var ambar: Node3D                     # letras de neón del hotel
var entrada: Node3D                   # pared de la puerta de la recepción
var afuera: Node3D                    # la playa que se ve por las ventanas
var aspas: Node3D
var coco: Node3D
var gente: Dictionary = {}            # nombre: Rig (repetidos: vecino2, soldado3...)
var armas: Dictionary = {}            # nombre: lo que lleva en la mano
var grupos: Dictionary = {}           # cosas que solo están en una parte: caos, cocina, pelea, tanques
var masas: Dictionary = {}            # multitudes de fondo
var brasas: Array = []                # luces de fuego: [luz, fuerza, desfase]
var puestos: Array = []
var puesto: Node3D
var restos: Node3D
var trozos: Array = []
var tanques: Array = []
var olla: Node3D
var agua: Node3D
var vara: Node3D
var asador: Node3D
var auto_: Node3D                     # el que aplasta el tanque
var tele_robada: Node3D
var caja_robada: Node3D
var carrito: Node3D
var molotov: Node3D
var reflector: MeshInstance3D
var luz_tiro: OmniLight3D
var fuego: OmniLight3D
var relleno: OmniLight3D              # aclara a los que quedan a contraluz
var golpe: float = 0.0                # sacudida de la cámara
var temblor: float = 0.0              # el piso tiembla mientras pasan los tanques
var sigue: Vector3                    # cara que va siguiendo la cámara
var delta_: float = 0.0
var origen: Vector3
var pasos: Array = []                 # lo que falta armar, de a poco para que no se trabe
var guardados: Array = []
var habla: Dictionary = {}            # quién está hablando: {r, e: apertura de la boca, t0}
var bocas: Dictionary = {}
var musica: Dictionary = {}
var aire: Dictionary = {}             # ambientes: playa, estudio, calle, hotel, lobby
var lugar: String = ""
var masa_t: float = 0.0               # reloj de la multitud (se para con la imagen congelada)
var quieto: bool = false
var cerdo_era: Transform3D            # donde descansaba el de la playa

# ---------------------------------------------------------------- carga y armado
## Va leyendo todo en otros hilos mientras pasan los créditos.
static var _pedida: bool = false
static var _cola: Array = []
## Va pidiendo los archivos de la escena, de a pocos por cuadro para que los créditos no se traben.
static func adelanta(cuantos: int = 2) -> void:
	if not _pedida:
		_pedida = true
		_cola = (DIBUJOS + Revuelta.DIBUJOS).map(func(q): return Est.DIR + q) + SONIDOS.map(func(q): return DIR + q + ".wav") + Tele.DIBUJOS
		for n in PIEZAS:
			_cola.append_array(Est.archivos(n))
		_cola.append_array(GENTE)
	for i in range(mini(cuantos, _cola.size())):
		var q: String = _cola.pop_front()
		if q in GENTE:
			Rig.warm([q])
		else:
			Est.adelanta([q])

static func leida() -> bool:
	return _pedida and _cola.is_empty() and Est.leidos() and Rig.leidos()

func _init(c: Node) -> void:
	cine = c
	bocas = JSON.parse_string(FileAccess.get_file_as_string("res://data/bocas.json"))
	_pedida = false
	estudio = Node3D.new()
	estudio.position = ES
	calle = Node3D.new()
	calle.position = CA
	hotel = Node3D.new()
	hotel.position = HO
	lobby = Node3D.new()
	lobby.position = SALA
	hotel.add_child(lobby)
	for n in [estudio, calle, hotel]:
		n.visible = false
		add_child(n)
	for g in ["caos", "cocina", "pelea", "tanques"]:
		grupos[g] = Node3D.new()
		grupos[g].visible = false
		calle.add_child(grupos[g])
	for i in range(ceili(Est.faltan() / 4.0)):
		pasos.append(func(): guardados.append_array(Est.recoge(4)))
	pasos.append_array([_arma_tele, _arma_estudio, _arma_cielo, _arma_calle])
	for c_ in [[-1, "c", 5.5], [-1, "b", -0.6], [-1, "a", -7.2], [-1, "c", -13.0], [1, "b", 4.6], [1, "a", -2.1], [1, "c", -7.9], [1, "b", -14.0], [-1, "a", 12.2], [1, "c", 11.0], [1, "a", 17.0], [-1, "b", 19.0],
			[-1, "b", -26.4], [1, "a", -26.0], [-1, "a", -33.0], [1, "c", -32.6]]:
		pasos.append(_pieza.bind("nota_casa_" + c_[1], Vector3(6.7 * c_[0], 0, c_[2]), -90.0 * c_[0]))
	for p in [["nota_calle", Vector3.ZERO, 0], ["nota_calle", Vector3(0, 0, 28), 180], ["nota_arco", Vector3(0, 0, -20), 0], ["nota_farol", Vector3(-5.15, 0.1, -3.9), 90], ["nota_farol", Vector3(5.15, 0.1, -11.2), -90],
			["nota_banderines", Vector3(0, 6.1, -4.6), 14], ["nota_banderines", Vector3(0, 6.0, -11.4), -12]]:
		pasos.append(_pieza.bind(p[0], p[1], float(p[2])))
	for p in [["nota_puesto_b", Vector3(-4.35, 0.1, -12.2), 90], ["nota_puesto_a", Vector3(-4.35, 0.1, 0.6), 90], ["nota_puesto_b", Vector3(4.35, 0.1, -2.0), -90], ["nota_puesto_a", Vector3(4.35, 0.1, -14.4), -90]]:
		pasos.append(func(): puestos.append(_pieza(p[0], p[1], float(p[2]))))
	pasos.append_array([_arma_puesto, _arma_trozos, _arma_manzanas, _arma_caos, _arma_cocina, _arma_asador, _arma_pelea, _arma_tanque.bind(0), _arma_tanque.bind(1), _arma_tanque.bind(2), _arma_tanques,
		_arma_masa.bind("lejos"), _arma_masa.bind("calle"), _arma_masa.bind("coro"), _arma_masa.bind("corre"), _arma_masa.bind("cerdos"), _arma_masa.bind("firmes"), _arma_masa.bind("tropa"), _arma_fachada, _arma_lobby])
	for k in GENTE:
		pasos.append_array(Rig.pasos(k))
		pasos.append(_persona.bind(k))
	for k in REPITEN:
		pasos.append(_persona.bind(k))
	pasos.append_array([_arma_botin, _arma_coco, _arma_pistola, _termina])

func falta() -> bool:
	return not pasos.is_empty()

## Arma lo que quepa en `ms` milésimas de segundo.
func arma(ms: float) -> void:
	var a: int = Time.get_ticks_usec()
	while falta() and Time.get_ticks_usec() - a < ms * 1000.0:
		var b: int = Time.get_ticks_usec()
		var f: Callable = pasos.pop_front()
		f.call()
		if OS.get_cmdline_user_args().has("--tiempos") and Time.get_ticks_usec() - b > 5000:
			print("[armado] %5.1f ms  %s %s" % [(Time.get_ticks_usec() - b) / 1000.0, f.get_method(), f.get_bound_arguments()])

func _pieza(n: String, p: Vector3, giro: float, padre: Node3D = null) -> Node3D:
	var m: Node3D = Est.pieza(n)
	m.position = p
	m.rotation_degrees.y = giro
	(padre if padre != null else calle).add_child(m)
	return m

func _persona(k: String) -> void:
	var r := Figure.build(k.rstrip("0123456789"))
	r.auto = true
	r.visible = false
	({"estudio": estudio, "hotel": hotel, "lobby": lobby}.get(CASA.get(k, ""), calle) as Node3D).add_child(r)
	gente[k] = r
	if ARMAS.has(k):
		armas[k] = Est.arma(r, ARMAS[k])
		if ARMAS[k] == "antorcha":
			var f: MeshInstance3D = Revuelta.fuego(0.95)
			f.position = Vector3(0, -0.50, 0)
			armas[k].add_child(f)

static func _con_imagen(raiz: Node3D, fuerza: float) -> StandardMaterial3D:
	var m := Tipos.plano(Color(fuerza, fuerza, fuerza), load(Est.DIR + "s_nieve_c.png"))
	(raiz.find_child("pantalla*", true, false) as MeshInstance3D).material_override = m
	return m

func _arma_tele() -> void:
	tv = Tele.new()
	tv.visible = false
	cine.ui.add_child(tv)
	cine.ui.move_child(tv, 0)
	aire["playa"] = cine.beach_env
	cerdo_era = cine.beach.cerdo.transform

func _foco(padre: Node3D, p: Vector3, c: Color, fuerza: float, radio: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = p
	l.light_color = c
	l.light_energy = fuerza
	l.omni_range = radio
	padre.add_child(l)
	return l

## Luz de fuego: tiembla sola.
func _brasa(padre: Node3D, p: Vector3, fuerza: float, radio: float) -> void:
	brasas.append([_foco(padre, p, Color(1.0, 0.46, 0.15), fuerza, radio), fuerza, randf() * 20.0])

func _llama(padre: Node3D, p: Vector3, alto: float, ancho: float = 0.667) -> MeshInstance3D:
	var f: MeshInstance3D = Revuelta.fuego(alto, ancho)
	f.position = p
	padre.add_child(f)
	return f

## Un incendio: varias llamas juntas de distinto tamaño. `lado`: hacia dónde se reparten.
func _incendio(padre: Node3D, p: Vector3, alto: float, lado: Vector3 = Vector3.RIGHT) -> void:
	for q in [[0.0, 0.0, 1.0, 0.86], [-0.27, 0.05, 0.76, 0.80], [0.29, 0.03, 0.68, 0.84], [-0.10, 0.09, 0.50, 1.05], [0.15, 0.10, 0.44, 1.05]]:
		_llama(padre, p + lado * alto * q[0] + Vector3(0, 0, alto * q[1]), alto * q[2], q[3])

func _arma_estudio() -> void:
	var s: Node3D = Est.pieza("nota_estudio")
	estudio.add_child(s)
	gran = _con_imagen(s, 1.15)
	var m: Node3D = Est.pieza("nota_mesa")
	m.position.y = 0.10
	estudio.add_child(m)
	for l in [[Vector3(-1.1, 2.4, 1.7), Color(1.0, 0.92, 0.82), 3.4, 7.0], [Vector3(1.9, 1.9, 1.9), Color(0.72, 0.84, 1.0), 1.3, 6.0], [Vector3(0.7, 2.6, -2.0), Color(0.45, 0.62, 1.0), 1.5, 4.5]]:       # principal, relleno y contraluz
		luces_estudio.append([_foco(estudio, l[0], l[1], l[2], l[3]), l[2]])
	var e: Environment = Est.ambiente()
	e.fog_density = 0.0
	e.background_color = Color(0.010, 0.018, 0.055)      # en pantallas muy anchas se asoma el fin del decorado
	e.ambient_light_color = Color(0.62, 0.68, 0.90)
	e.ambient_light_energy = 0.55
	aire["estudio"] = e

func _arma_cielo() -> void:
	var cielo := MeshInstance3D.new()                # el cielo es una esfera pintada; el sol queda detrás del arco (norte)
	var q := SphereMesh.new()
	q.radius = 420.0
	q.height = 840.0
	q.radial_segments = 40
	q.rings = 20
	var m := Tipos.mezcla(Color(0.60, 0.50, 0.56), load(Est.DIR + "s_ocaso_c.png"))
	m.disable_fog = true
	m.render_priority = -30
	q.material = m
	cielo.mesh = q
	cielo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	calle.add_child(cielo)
	calle.add_child(Est.astro(Vector3(-11, 173, 0), Color(1.0, 0.44, 0.20), 1.35, Vector3.ZERO, 2500.0))
	# la ciudad en llamas, detrás de todo: una tira curva pintada
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(20):
		for v in [[0, 0], [0, 1], [1, 1], [0, 0], [1, 1], [1, 0]]:
			var u: float = (i + float(v[0])) / 20.0
			var a: float = deg_to_rad(lerpf(-62.0, 62.0, u))
			st.set_color(Color.WHITE)
			st.set_uv(Vector2(u, 1.0 - float(v[1])))
			st.add_vertex(Vector3(sin(a) * 66.0, -1.5 + 32.0 * float(v[1]), -6.0 - cos(a) * 66.0))
	var ciudad := MeshInstance3D.new()
	ciudad.mesh = st.commit()
	var mc := Tipos.mezcla(Color(1.0, 0.92, 0.92), load(Est.DIR + "s_ciudad_c.png"))
	mc.disable_fog = true
	mc.render_priority = -20
	ciudad.material_override = mc
	ciudad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	calle.add_child(ciudad)

func _arma_calle() -> void:
	luz_tiro = _foco(calle, Vector3.ZERO, Color(1.0, 0.72, 0.38), 0.0, 6.5)
	fuego = _foco(calle, Vector3(1.5, 1.6, -19.0), Color(1.0, 0.45, 0.14), 0.0, 24.0)
	relleno = _foco(calle, Vector3(0, 3.4, 0), Color(1.0, 0.82, 0.68), 0.0, 9.0)
	var piso := MeshInstance3D.new()                 # lo que se ve entre las casas desde el helicóptero
	var pl := PlaneMesh.new()
	pl.size = Vector2(150, 90)
	piso.mesh = pl
	piso.position = Vector3(0, -0.06, -28)
	var ma: BaseMaterial3D = Est.mat("s_asfalto").duplicate()
	ma.uv1_scale = Vector3(42, 25, 1)
	piso.material_override = ma
	calle.add_child(piso)
	for c in [[Vector3(-19, 0, -46), 13.0], [Vector3(16, 0, -52), 15.0], [Vector3(31, 0, -40), 11.0], [Vector3(-36, 0, -38), 12.0]]:       # columnas de humo de la ciudad
		_columna(calle, c[0], float(c[1]), 30.0, 11, Color(0.17, 0.11, 0.11, 0.62), Color(0.62, 0.24, 0.10, 0.75))
	for q in [["s_pintadas", Vector3(-5.02, 1.75, -9.2), 90.0, 0], ["s_pintadas", Vector3(5.02, 1.8, -5.0), -90.0, 1], ["s_pintadas", Vector3(5.02, 1.7, -17.2), -90.0, 2]]:
		var c: MeshInstance3D = Est.calca(q[0], 3.4, 1.7, Rect2(0.5 * (int(q[3]) % 2), 0.5 * (int(q[3]) / 2), 0.5, 0.5))
		c.position = q[1]
		c.rotation_degrees = Vector3(90, float(q[2]), 0)
		c.rotation_order = EULER_ORDER_YXZ
		calle.add_child(c)
	var e: Environment = Est.ambiente()
	e.fog_light_color = Color(0.37, 0.175, 0.115)
	e.fog_density = 0.0095
	e.ambient_light_color = Color(0.78, 0.66, 0.74)
	e.ambient_light_energy = 0.86
	e.tonemap_white = 1.5
	aire["calle"] = e

## Las manzanas de alrededor: solo se ven desde el helicóptero.
func _arma_manzanas() -> void:
	manzanas = Node3D.new()
	manzanas.visible = false
	calle.add_child(manzanas)
	var r := RandomNumberGenerator.new()
	r.seed = 47
	var donde: Dictionary = {"a": [], "b": [], "c": []}
	for s in [-1.0, 1.0]:
		for fila in [[9.4, 1.0], [18.2, -1.0], [20.9, 1.0]]:
			for i in range(8):
				var c: String = ["a", "b", "c", "b"][r.randi() % 4]
				donde[c].append(Transform3D(Basis(Vector3.UP, deg_to_rad(90.0 * s * fila[1])), Vector3(s * fila[0], r.randf_range(-0.5, 0.2), 8.0 - 7.1 * i + r.randf_range(-0.3, 0.3))))
	for c in donde:
		var casa: Node3D = Est.pieza("nota_casa_" + c)
		for mi in Art.meshes(casa):
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = mi.mesh
			mm.instance_count = donde[c].size()
			for i in range(donde[c].size()):
				mm.set_instance_transform(i, donde[c][i] * mi.transform)
			var m := MultiMeshInstance3D.new()
			m.multimesh = mm
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			manzanas.add_child(m)
		casa.free()
	for f in [[Vector3(-13.6, 0.0, -9.0), 5.0], [Vector3(14.0, 0.0, -17.0), 6.0], [Vector3(-14.5, 0.0, -28.0), 7.0], [Vector3(12.6, 5.0, -5.0), 3.6], [Vector3(-20.0, 5.0, -18.0), 5.0], [Vector3(22.0, 4.0, -30.0), 7.0]]:
		_incendio(manzanas, f[0], f[1])
	_columna(manzanas, Vector3(-13.6, 2.5, -9.4), 2.8, 15.0, 11, Color(0.12, 0.09, 0.085, 0.60), Color(0.62, 0.24, 0.10, 0.70))
	_columna(manzanas, Vector3(14.0, 3.0, -17.4), 3.2, 17.0, 11, Color(0.12, 0.09, 0.085, 0.60), Color(0.62, 0.24, 0.10, 0.70))
var manzanas: Node3D

func _arma_puesto() -> void:                         # el que el grandote hace pedazos
	puesto = _pieza("nota_puesto_a", Vector3(4.35, 0.1, -8.2), -90.0)
	restos = _pieza("nota_restos", Vector3(4.35, 0.1, -8.2), -90.0)
	restos.visible = false

func _arma_trozos() -> void:
	for c in [["tabla0", 3], ["tabla1", 3], ["tabla2", 3], ["tomate", 6], ["zapallo", 2], ["lechuga", 3], ["choclo", 3], ["manzana", 6], ["berenjena", 3], ["cajon", 2]]:
		var uno: Node3D = Est.trozo("nota_trozos", c[0])
		for i in range(c[1]):
			var n: Node3D = uno if i == 0 else uno.duplicate()
			n.visible = false
			calle.add_child(n)
			trozos.append({"n": n, "v": Vector3.ZERO, "w": Vector3.ZERO, "r": 0.03 if String(c[0]).begins_with("tabla") else 0.07})

func _arma_caos() -> void:
	var g: Node3D = grupos["caos"]
	_pieza("nota_auto", Vector3(-2.7, 0, -12.6), 28.0, g)
	_pieza("nota_auto", Vector3(3.3, 0, -20.5), -62.0, g)
	_pieza("nota_barril", Vector3(3.55, 0, 0.4), 40.0, g)
	_llama(g, Vector3(3.55, 0.75, 0.4), 1.25)
	_llama(g, Vector3(3.42, 0.72, 0.5), 0.8)
	_incendio(g, Vector3(-2.7, 0.55, -12.3), 3.0)
	_incendio(g, Vector3(3.2, 0.55, -20.2), 3.2)
	_incendio(g, Vector3(0.9, 0.0, -29.5), 2.2)
	for f in [[Vector3(-5.35, 2.9, -7.4), 2.9], [Vector3(5.35, 2.8, -13.6), 3.2], [Vector3(-5.4, 3.2, -26.2), 3.6], [Vector3(5.4, 3.0, -32.6), 4.0]]:
		_incendio(g, f[0], f[1], Vector3(0, 0, 1))
	_columna(g, Vector3(-2.7, 1.8, -12.4), 1.9, 9.5, 14, Color(0.11, 0.085, 0.08, 0.70), Color(0.66, 0.26, 0.10, 0.70))
	_columna(g, Vector3(4.6, 4.2, -17.5), 2.6, 13.0, 12, Color(0.12, 0.09, 0.085, 0.66), Color(0.62, 0.24, 0.10, 0.70))
	_brasa(g, Vector3(-2.6, 2.0, -12.2), 3.0, 11.0)
	_brasa(g, Vector3(2.9, 2.2, -19.8), 3.0, 12.0)
	reflector = Est.calca("s_pintadas", 7.5, 7.5)
	reflector.material_override = Tipos.suma(Color(0.42, 0.46, 0.55), MiniEscena.bolita())
	g.add_child(reflector)
	molotov = Est.trozo("nota_armas", "molotov")
	molotov.visible = false
	calle.add_child(molotov)
	var f2: MeshInstance3D = Revuelta.fuego(0.42)
	f2.position = Vector3(0, -0.27, 0)
	molotov.add_child(f2)

## La olla gigante y el que revuelve.
const OLLA := Vector3(-1.30, 0, -6.40)
const ASADOR := Vector3(2.15, 0, -10.2)
func _arma_cocina() -> void:
	var g: Node3D = grupos["cocina"]
	olla = _pieza("nota_olla", OLLA, 0.0, g)
	agua = Est.bisagra(olla, "agua")
	agua.position.y = 1.13
	for i in range(6):
		var a: float = TAU * i / 6.0 + 0.4
		_llama(g, OLLA + Vector3(cos(a) * 0.82, 0.0, sin(a) * 0.72), [1.15, 0.9, 1.3, 1.0, 1.2, 0.85][i])
	_brasa(g, OLLA + Vector3(0.35, 0.75, 1.55), 2.6, 7.5)
	_columna(g, OLLA + Vector3(0, 1.5, 0), 0.55, 2.6, 10, Color(0.80, 0.74, 0.70, 0.20), Color(0.90, 0.80, 0.70, 0.26))        # vapor
	_pieza("nota_auto", Vector3(-3.0, 0, -15.6), 62.0, g)
	_incendio(g, Vector3(-2.8, 0.55, -15.3), 3.0)
	_incendio(g, Vector3(5.35, 2.8, -15.6), 3.0, Vector3(0, 0, 1))
	_columna(g, Vector3(-2.8, 1.6, -15.5), 1.9, 9.0, 11, Color(0.12, 0.09, 0.085, 0.66), Color(0.66, 0.26, 0.10, 0.70))
	_pieza("nota_barril", Vector3(3.3, 0, -3.2), 20.0, g)
	_llama(g, Vector3(3.3, 0.75, -3.2), 1.3)

func _arma_asador() -> void:
	var g: Node3D = grupos["cocina"]
	asador = _pieza("nota_asador", ASADOR, -14.0, g)
	vara = Est.bisagra(asador, "vara")
	vara.position.y = 1.12
	for x in [-0.55, 0.0, 0.5]:
		_llama(asador, Vector3(x, 0.02, 0.0), 0.72 + 0.2 * absf(x))
	_brasa(asador, Vector3(0.1, 0.55, 0.95), 2.2, 6.0)

func _arma_pelea() -> void:
	var g: Node3D = grupos["pelea"]
	_pieza("nota_auto", Vector3(-3.15, 0, -9.0), 20.0, g)
	_pieza("nota_barricada", Vector3(1.9, 0, -13.0), 8.0, g)
	_incendio(g, Vector3(-3.05, 0.55, -8.8), 2.9)
	_incendio(g, Vector3(1.9, 0.5, -13.0), 2.7)
	_incendio(g, Vector3(-5.35, 2.9, -7.4), 2.9, Vector3(0, 0, 1))
	_incendio(g, Vector3(5.35, 2.8, -13.6), 3.2, Vector3(0, 0, 1))
	_columna(g, Vector3(-3.0, 1.7, -9.0), 1.9, 9.0, 12, Color(0.12, 0.09, 0.085, 0.66), Color(0.66, 0.26, 0.10, 0.70))
	_brasa(g, Vector3(-2.6, 1.9, -8.6), 3.0, 11.0)
	_brasa(g, Vector3(1.8, 1.9, -12.2), 2.6, 10.0)

func _arma_tanque(i: int) -> void:
	var q := Revuelta.Tanque.new()
	grupos["tanques"].add_child(q)
	q.rotation.y = PI
	q.position = [Vector3(-0.35, 0, 14), Vector3(2.25, 0, 22), Vector3(-1.2, 0, 31)][i]
	tanques.append(q)
	for x in [-0.98, 0.98]:
		var h: MeshInstance3D = Est.halo(Color(1.0, 0.92, 0.72), 1.5)
		h.position = Vector3(x, 1.39, 2.52)
		q.add_child(h)
	if i == 0:
		_foco(q, Vector3(0, 1.3, 4.3), Color(1.0, 0.86, 0.62), 2.4, 10.0)

func _arma_tanques() -> void:
	var g: Node3D = grupos["tanques"]
	auto_ = _pieza("nota_auto", Vector3(-0.35, 0, 7.6), 74.0, g)
	_pieza("nota_auto", Vector3(3.0, 0, -12.5), 24.0, g)
	_pieza("nota_barricada", Vector3(-1.5, 0, -14.8), -6.0, g)
	_incendio(g, Vector3(3.0, 0.55, -12.4), 3.0)
	_incendio(g, Vector3(-1.6, 0.5, -14.8), 2.6)
	_incendio(g, Vector3(-5.35, 2.9, -7.4), 2.9, Vector3(0, 0, 1))
	_incendio(g, Vector3(5.35, 2.8, -13.6), 3.2, Vector3(0, 0, 1))
	_incendio(g, Vector3(-5.30, 0.2, 0.9), 2.3, Vector3(0, 0, 1))
	_columna(g, Vector3(3.0, 1.7, -12.4), 1.9, 9.0, 12, Color(0.12, 0.09, 0.085, 0.66), Color(0.66, 0.26, 0.10, 0.70))
	_brasa(g, Vector3(2.6, 1.9, -11.8), 3.0, 11.0)
	_brasa(g, Vector3(-4.4, 1.5, 0.8), 2.4, 9.0)
	_humo_fijo = _humo(Vector3(0, 0.3, 20), Vector3(4.0, 0.3, 2.0), 14, 4.0, false, Color(0.46, 0.33, 0.27, 0.42), 3.6, 0.9)
	calle.remove_child(_humo_fijo)
	g.add_child(_humo_fijo)
var _humo_fijo: CPUParticles3D

func _arma_masa(n: String) -> void:
	var m: MultiMeshInstance3D
	match n:
		"lejos": m = Revuelta.multitud(190, AABB(Vector3(-4.9, 0, -48), Vector3(9.8, 0, 24)), Revuelta.GRITAN, 5, 0.72)
		"calle": m = Revuelta.multitud(230, AABB(Vector3(-4.2, 0, -19.5), Vector3(8.4, 0, 17)), Revuelta.GRITAN, 6, 0.62)
		"coro": m = Revuelta.multitud(76, AABB(Vector3(-4.3, 0, -21), Vector3(8.6, 0, 8.6)), Revuelta.GRITAN, 7, 0.68, Vector2(1.25, 1.25), 0.10)
		"corre": m = Revuelta.multitud(170, AABB(Vector3(-4.1, 0, -30), Vector3(8.2, 0, 27)), Revuelta.CORREN, 8, 0.85, Vector2(1.45, 1.85))
		"cerdos": m = Revuelta.multitud(62, AABB(Vector3(-4.0, 0, 0), Vector3(8.0, 0, 15)), Revuelta.CERDOS_CORREN, 9, 0.80, Vector2(1.45, 1.85))
		"firmes": m = Revuelta.multitud(62, AABB(Vector3(-4.0, 0, 0), Vector3(8.0, 0, 15)), Revuelta.CERDOS, 11, 0.80, Vector2(0.95, 1.30))
		"tropa": m = Revuelta.multitud(40, AABB(Vector3(-4.0, 0, 0), Vector3(8.0, 0, 16)), Revuelta.SOLDADOS, 10, 0.95, Vector2(1.35, 1.55))
	m.visible = false
	calle.add_child(m)
	masas[n] = m

const GIRO_CIELO := 18.0              # deja el sol bajo, atrás del hotel
func _arma_fachada() -> void:
	fachada = Est.pieza("nota_hotel")
	hotel.add_child(fachada)
	ambar = fachada.find_child("*luz_ambar*", true, false)
	_foco(fachada, Vector3(0, 9.9, 2.4), Color(1.0, 0.62, 0.22), 1.6, 9.0)
	_foco(fachada, Vector3(0, 2.7, 2.6), Color(1.0, 0.78, 0.48), 1.9, 6.5)
	_foco(fachada, Vector3(-1.75, 1.0, 8.2), Color(1.0, 0.74, 0.42), 1.0, 4.2)
	_foco(fachada, Vector3(1.75, 1.0, 5.2), Color(1.0, 0.74, 0.42), 1.0, 4.2)
	fachada.add_child(Est.astro(Vector3(-24, 32, 0), Color(1.0, 0.71, 0.50), 0.95, Vector3.ZERO, 2500.0))
	var arena := MeshInstance3D.new()
	var pl := PlaneMesh.new()
	pl.size = Vector2(160, 90)
	arena.mesh = pl
	arena.position = Vector3(0, -0.02, 12)
	var mr: BaseMaterial3D = Est.mat("s_arena").duplicate()
	mr.uv1_scale = Vector3(46, 26, 1)
	arena.material_override = mr
	fachada.add_child(arena)
	for q in [[Vector3(4.0, 0, 13.0), 180.0], [Vector3(-46.0, 0, -4.0), 90.0]]:       # el palmar de la playa, atrás y a un costado
		var pal: Node3D = Est.pieza("playa_fondo")
		pal.position = q[0]
		pal.rotation_degrees.y = q[1]
		fachada.add_child(pal)
	var e: Environment = cine.beach_env.duplicate()
	e.sky_rotation = Vector3(0, deg_to_rad(GIRO_CIELO), 0)
	e.background_energy_multiplier = 0.72
	e.ambient_light_color = Color(0.66, 0.60, 0.86)
	e.ambient_light_energy = 0.52
	aire["hotel"] = e

func _arma_lobby() -> void:
	var s: Node3D = Est.pieza("nota_lobby")
	lobby.add_child(s)
	aspas = Est.rueda(s, "aspas")
	tele3 = _con_imagen(s, 1.25)
	brillo_tv = _foco(lobby, Vector3(-2.35, 1.95, -1.75), Color(0.62, 0.76, 1.0), 1.0, 3.6)
	_foco(lobby, Vector3(1.4, 2.5, -1.2), Color(1.0, 0.80, 0.56), 1.7, 5.5)
	_foco(lobby, Vector3(-0.4, 2.5, 1.7), Color(1.0, 0.84, 0.62), 1.5, 6.0)
	_foco(lobby, Vector3(3.3, 1.7, 0.4), Color(1.0, 0.56, 0.36), 1.2, 4.0)
	entrada = Est.pieza("nota_frente")          # solo en las tomas que miran hacia la calle
	lobby.add_child(entrada)
	var arena := MeshInstance3D.new()           # lo que se ve por las ventanas
	var pl := PlaneMesh.new()
	pl.size = Vector2(60, 70)               # hacia la derecha se corta antes: ahí empieza el mar
	arena.mesh = pl
	arena.position = Vector3(-17.5, -0.12, 25.0)
	var mr: BaseMaterial3D = Est.mat("s_arena").duplicate()
	mr.uv1_scale = Vector3(17, 20, 1)
	mr.albedo_color = Color(2.0, 1.75, 1.45)       # afuera es de día y acá no llega el sol del otro escenario
	arena.material_override = mr
	afuera = Node3D.new()
	afuera.add_child(arena)
	var pal: Node3D = Est.pieza("playa_fondo")
	pal.position = Vector3(0.6, -0.1, 1.5)
	afuera.add_child(pal)
	lobby.add_child(afuera)
	var e: Environment = cine.beach_env.duplicate()
	e.sky_rotation = Vector3(0, deg_to_rad(200.0), 0)
	e.background_energy_multiplier = 0.85
	e.ambient_light_color = Color(0.92, 0.78, 0.66)
	e.ambient_light_energy = 0.50
	aire["lobby"] = e

## Lo robado: una tele en brazos, la caja registradora y el carrito.
func _arma_botin() -> void:
	tele_robada = _en_brazos("saqueadora", "tele")
	caja_robada = _en_brazos("saqueadora2", "registradora")
	carrito = Est.trozo("nota_botin", "carrito")
	carrito.visible = false
	calle.add_child(carrito)

func _en_brazos(k: String, que: String) -> Node3D:
	var r: Rig = gente[k]
	var ba := BoneAttachment3D.new()
	r.skel.add_child(ba)
	ba.bone_name = "pecho"
	var n: Node3D = Est.trozo("nota_botin", que)
	n.transform = r.skel.get_bone_global_rest(r.skel.find_bone("pecho")).affine_inverse() * Transform3D(Basis(), Vector3(0, 1.06, 0.41))
	ba.add_child(n)
	n.visible = false
	return n

## El coco de Javier, separado de su mano para que se pueda caer.
func _arma_coco() -> void:
	var r: Rig = gente["playa2"]
	var o: Vector3 = r.skel.get_bone_global_rest(r.skel.find_bone("armaR")).origin
	var id: int = -1
	for i in range(r.mesh.skin.get_bind_count()):
		if r.mesh.skin.get_bind_name(i) == "armaR":
			id = i
	coco = Node3D.new()
	coco.visible = false
	lobby.add_child(coco)
	for s in range(r.mesh.mesh.get_surface_count()):
		var a: Array = r.mesh.mesh.surface_get_arrays(s)
		var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var bs = a[Mesh.ARRAY_BONES]
		var ws = a[Mesh.ARRAY_WEIGHTS]
		var n: int = bs.size() / vs.size()
		var va: Dictionary = {}
		for i in range(vs.size()):
			if bs[i * n] == id and ws[i * n] > 0.9:
				va[i] = true
		if va.is_empty():
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for k in range(0, ix.size(), 3):
			if va.has(ix[k]) and va.has(ix[k + 1]) and va.has(ix[k + 2]):
				for j in range(3):
					var q: int = ix[k + j]
					st.set_normal(a[Mesh.ARRAY_NORMAL][q])
					st.set_uv(a[Mesh.ARRAY_TEX_UV][q])
					st.set_color(Color.WHITE)
					st.add_vertex(vs[q] - o)
		st.generate_tangents()
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = r.mesh.mesh.surface_get_material(s)
		coco.add_child(mi)

## Uno de los saqueadores también anda con pistola.
func _arma_pistola() -> void:
	pistola = Est.arma(gente["saqueador3"], "pistola")
	pistola.visible = false
var pistola: Node3D

func _termina() -> void:
	guardados.clear()

## Se sueltan las mallas y la gente: ya no hacen falta.
func recoge_todo() -> void:
	if tv != null:
		tv.queue_free()
		cine.beach.cerdo.auto = false
		cine.beach.cerdo.gait = ""
		cine.beach.cerdo.transform = cerdo_era
	Est.olvida(PIEZAS)
	Rig.olvida(GENTE)
	Revuelta.olvida()
	queue_free()

# ---------------------------------------------------------------- ayudas
func _ss(x: float) -> float:
	return cine._ss(x)

func _once(k: String, at: float) -> bool:
	return cine.once(k, at)

func _son(n: String, db: float = 0.0, tono: float = 1.0) -> AudioStreamPlayer:
	return cine.play_sound(load(DIR + n + ".wav"), db, false, tono, "Voces" if n.begins_with("voz_") else "Efectos")

func _sfx(n: String, db: float = 0.0, tono: float = 1.0) -> void:
	cine.play_sound(load("res://audio/sfx/" + n), db, false, tono)

func _fondo(n: String, db: float) -> void:           # sonidos que se repiten: se crean una vez y después solo cambia el volumen
	if not musica.has(n):
		if db <= -60.0:
			return
		var s: AudioStream = Synth.largo(n) if n in Synth.LARGOS else load("res://audio/musica/persecucion.mp3" if n == "corre" else DIR + n + ".wav")
		musica[n] = [cine.play_sound(s, -80.0, true, 1.0, "Musica" if n == "corre" else "Efectos"), -80.0]
	musica[n][1] = db

## Los fondos que esta parte no pidió se van apagando.
func _mezcla(delta: float) -> void:
	for n in musica:
		var p: AudioStreamPlayer = musica[n][0]
		if is_instance_valid(p):
			p.volume_db = musica[n][1] if musica[n][1] >= p.volume_db or musica[n][1] > -60.0 else maxf(-80.0, p.volume_db - delta * 160.0)
		musica[n][1] = -80.0

## Alguien dice algo: voz, movimiento de la boca y subtítulo.
func _voz(n: String, at: float, quien: String, db: float = 0.0) -> void:
	if _once("v_" + n, at):
		_son("voz_" + n, db)
		habla = {"r": gente.get(quien), "e": bocas["voz_" + n], "t0": at}

func _dice(a: float, b: float, texto: String) -> void:
	if t >= a and t < b:
		cine.sub_lbl.text = texto

func _bocas(delta: float) -> void:
	if habla.is_empty() or habla.r == null:
		return
	var i: int = int((t - float(habla.t0)) * 30.0)
	var fin: bool = i < 0 or i >= habla.e.length()
	for r in [habla.r] + habla.get("coro", []):
		r.boca = 0.0 if fin else lerpf(r.boca, int(habla.e[i]) / 9.0, 1.0 - exp(-delta * 34.0))
	if fin:
		habla = {}

func _lugar(n: String) -> void:
	if lugar == n:
		return
	lugar = n
	cine.beach.visible = n == "playa"
	estudio.visible = n == "estudio"
	calle.visible = n == "calle"
	hotel.visible = n in ["hotel", "lobby"]
	fachada.visible = n == "hotel"
	lobby.visible = n == "lobby"
	cine.cam.environment = aire[n]
	cine.lamp.visible = n == "calle"                  # la lámpara de la cámara del móvil
	cine.lamp.light_color = Color(1.0, 0.93, 0.84)
	cine.lamp.omni_range = 15.0
	origen = {"playa": Vector3(cine.BX, 0, 0), "estudio": ES, "calle": CA, "hotel": HO, "lobby": HO + SALA}[n]

func _muestra(k: String, si: bool) -> void:
	var r: Rig = gente[k]
	if si and not r.visible:
		r._skip = 0                  # los que no se ven se actualizan cada tanto: que aparezca ya en su pose
	r.visible = si

## Deja a la vista solo a estos (los del estudio y el hotel no cuentan), el decorado de esta parte y las multitudes que se pidan.
func _solo(quienes: Array, grupo: String = "", gentio: Array = []) -> void:
	for k in gente:
		if not CASA.has(k):
			_muestra(k, k in quienes)
	for g in grupos:
		grupos[g].visible = g == grupo
	for m in masas:
		masas[m].visible = m in gentio

static func _mira(r: Node3D, d: Vector3) -> void:
	r.rotation.y = atan2(-d.x, -d.z)

## Camina o corre en línea recta desde `a` hacia `b`; con u negativo todavía no salió.
func _va(k: String, a: Vector3, b: Vector3, vel: float, u: float, marcha: String = "") -> float:
	var r: Rig = gente[k]
	var d: Vector3 = b - a
	var hecho: float = clampf(vel * u, 0.0, d.length())
	r.gait = marcha
	r.position = a + d.normalized() * hecho
	_mira(r, d)
	if r._last.distance_to(r.global_position) > 1.0:      # recién aparece: que ya venga corriendo
		r._last = r.global_position
		r._v = Vector2(0, vel)
	return hecho / d.length()

## Igual, pero sin dejar de mirar hacia `mira` (retrocede, avanza apuntando, se corre de lado).
func _pasa(k: String, a: Vector3, b: Vector3, vel: float, u: float, mira: Vector3) -> void:
	_va(k, a, b, vel, u)
	_mira(gente[k], mira - gente[k].position)

func _pon(k: String, p: Vector3, hacia: Vector3) -> Rig:
	var r: Rig = gente[k]
	r.position = p
	_mira(r, hacia - p)
	return r

## Quieto en `p` repitiendo un gesto; cada uno lo empieza en otro momento.
func _hace(k: String, p: Vector3, hacia: Vector3, gesto: String, desde: float = 0.0) -> Rig:
	var r: Rig = _pon(k, p, hacia)
	if r.doing != gesto:
		r.loop(gesto, true, 1.0)
		r.doing_t = desde
	return r

## Un golpe: arranca en `a` y pega a los 18 pasos. Devuelve si acaba de pegar.
func _pega(k: String, gesto: String, a: float) -> bool:
	if _once("g_%s_%.2f" % [k, a], a):
		gente[k].act(gesto, 0.0, true, 4.0)
	return _once("p_%s_%.2f" % [k, a], a + 18.0 / 60.0)

func _cae(k: String, empuje: Vector3, como: String = "") -> void:
	var r: Rig = gente[k]
	if not r.doing.begins_with("muerte"):
		r.die(empuje, como)

## Los que se cayeron o hacían algo en la parte anterior empiezan de nuevo.
func _despierta(quienes: Array) -> void:
	for k in quienes:
		var r: Rig = gente[k]
		r.stop()
		r.set_process(true)
		r.frozen = false
		r.alert = false
		r.gait = ""
		r.look = null
		r.boca = 0.0

func _armado(k: String, si: bool) -> void:
	armas[k].visible = si

## mano: cuánto se mueve la cámara al hombro
func _cam(p: Vector3, l: Vector3, fov: float, mano: float = 0.0, giro: float = 0.0) -> void:
	if lugar in ["estudio", "lobby"]:           # en pantallas más anchas que 16:9 se asomaría el fin del decorado: se cierra el cuadro
		var vp: Vector2 = cine.get_viewport().get_visible_rect().size
		fov = minf(fov, rad_to_deg(2.0 * atan(tan(deg_to_rad(fov / 2.0)) * vp.y * 16.0 / 9.0 / vp.x)))
	var a := Vector3(sin(t * 1.7) + 0.5 * sin(t * 3.9 + 1.0), sin(t * 2.3 + 2.0) + 0.5 * sin(t * 5.1), 0.6 * sin(t * 1.1 + 0.5)) * 0.022 * mano
	var b := Vector3(sin(t * 2.1 + 0.7) + 0.6 * sin(t * 4.7), sin(t * 2.9) + 0.6 * sin(t * 6.3 + 2.0), 0.0) * 0.045 * mano
	var s: float = golpe * golpe + 0.10 * temblor
	a += _azar() * 0.07 * s
	b += _azar() * 0.30 * s
	cine._camera(origen + p + a, origen + l + b, fov, 0.0, giro + sin(t * 1.9) * 0.012 * mano + randf_range(-0.05, 0.05) * s)

static func _azar() -> Vector3:
	return Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1))

func _titular(a: String, b: String) -> void:
	tv.titular = a
	tv.bajada = b

# ---------------------------------------------------------------- humo, disparos y golpes
static func _rampa(c: Color, sube: float) -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, sube, 1.0])
	g.colors = PackedColorArray([Color(c, 0.0), c, Color(c, 0.0)])
	return g

func _nubes(at: Vector3, caja: Vector3, n: int, vida: float, lado: float) -> CPUParticles3D:
	var q := QuadMesh.new()
	q.size = Vector2(lado, lado)
	q.material = Revuelta.nube()
	var c := CPUParticles3D.new()
	c.amount = n
	c.lifetime = vida
	c.mesh = q
	c.local_coords = false
	c.position = at
	c.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	c.emission_box_extents = caja
	c.scale_amount_min = 0.7
	c.scale_amount_max = 1.25
	c.angle_max = 360.0
	c.anim_offset_max = 1.0
	return c

func _humo(at: Vector3, caja: Vector3, n: int, vida: float, una: bool, col: Color, lado: float, vel: float, hacia: Vector3 = Vector3.UP) -> CPUParticles3D:
	var c: CPUParticles3D = _nubes(at, caja, n, vida, lado * 1.25)
	c.one_shot = una
	c.explosiveness = 0.85 if una else 0.0
	c.color_ramp = _rampa(col, 0.08 if una else 0.35)
	c.direction = hacia
	c.spread = 60.0
	c.initial_velocity_min = vel * 0.3
	c.initial_velocity_max = vel
	c.gravity = Vector3(0, 0.12, 0)
	c.damping_min = vel * 0.5
	c.damping_max = vel * 0.9
	var cr := Curve.new()
	cr.add_point(Vector2(0, 0.35))
	cr.add_point(Vector2(1, 1.0))
	c.scale_amount_curve = cr
	calle.add_child(c)
	if una:
		c.finished.connect(c.queue_free)
	c.emitting = true
	return c

## Columna que sube sin parar: abajo la alumbra el fuego (`abajo`) y arriba se oscurece.
func _columna(padre: Node3D, p: Vector3, lado: float, alto: float, n: int, col: Color, abajo: Color) -> void:
	var vel: float = 1.1 + alto * 0.10
	var c: CPUParticles3D = _nubes(p, Vector3(lado * 0.16, 0.1, lado * 0.16), n, alto / vel, lado * 1.7)
	c.direction = Vector3(0.16, 1, 0)
	c.spread = 7.0
	c.initial_velocity_min = vel * 0.85
	c.initial_velocity_max = vel * 1.15
	c.gravity = Vector3(0.05 * vel, 0, 0)
	c.angular_velocity_min = -9.0
	c.angular_velocity_max = 9.0
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.10, 0.34, 0.75, 1.0])
	g.colors = PackedColorArray([Color(abajo, 0.0), abajo, col, Color(col, col.a * 0.8), Color(col, 0.0)])
	c.color_ramp = g
	var cr := Curve.new()
	cr.add_point(Vector2(0, 0.42))
	cr.add_point(Vector2(0.4, 0.85))
	cr.add_point(Vector2(1, 1.45))
	c.scale_amount_curve = cr
	c.preprocess = c.lifetime
	padre.add_child(c)

func _chispas(at: Vector3, hacia: Vector3, n: int, vel: float, col: Color = Color.WHITE) -> void:
	var b := BoxMesh.new()
	b.size = Vector3(0.005, 0.030, 0.005)
	b.material = Tipos.plano(Color.WHITE)
	var c := CPUParticles3D.new()
	c.amount = n
	c.lifetime = 0.5
	c.one_shot = true
	c.explosiveness = 0.95
	c.mesh = b
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	g.colors = PackedColorArray([Color(1.0, 0.84, 0.52) * col, Color(1.0, 0.42, 0.08) * col, Color(0.4, 0.05, 0.0) * col])
	c.color_ramp = g
	c.local_coords = false
	c.position = at
	c.direction = hacia
	c.spread = 50.0
	c.initial_velocity_min = vel * 0.3
	c.initial_velocity_max = vel
	c.gravity = Vector3(0, -8.0, 0)
	c.particle_flag_align_y = true
	calle.add_child(c)
	c.finished.connect(c.queue_free)
	c.emitting = true

func _breve(n: Node3D, dura: float) -> void:
	calle.add_child(n)
	get_tree().create_timer(dura, false).timeout.connect(n.queue_free)

## Un disparo: fogonazo, luz, línea hasta donde pega, chispas y humo. `a` en medidas de la calle.
func _dispara(k: String, a: Vector3, db: float = -6.0, chispa: bool = true) -> void:
	var grande: bool = k == "bandolero" or k.begins_with("soldado")
	_fogonazo(gente[k].tip() - CA, a, 1.5 if grande else 1.0, chispa)
	if db > -60.0:
		_son("escopeta" if k == "bandolero" else "tiro", db, randf_range(0.92, 1.10))

func _fogonazo(p: Vector3, a: Vector3, grande: float, chispa: bool) -> void:
	for i in range(2):
		var h: MeshInstance3D = Est.halo(Color(1.0, 0.80, 0.45) if i == 0 else Color(1.0, 0.42, 0.10), (0.34 if i == 0 else 0.95) * grande)
		h.position = p + (a - p).normalized() * 0.10
		_breve(h, 0.07)
	luz_tiro.position = p + Vector3(0, 0.15, 0)
	luz_tiro.light_energy = 2.6 * grande
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(0.020, 0.020, p.distance_to(a))
	b.material = Tipos.plano(Color(3.0, 2.2, 1.0))
	mi.mesh = b
	mi.look_at_from_position((p + a) / 2.0, a, Vector3.UP)
	_breve(mi, 0.07)
	_humo(p, Vector3.ONE * 0.03, 4, 0.9, true, Color(0.72, 0.66, 0.60, 0.34), 0.55, 1.1, (a - p).normalized())
	if chispa:
		_chispas(a, (p - a).normalized() + Vector3(0, 0.6, 0), 9, 3.4)

## Bola de fuego, humo, chispas y pedazos que vuelan.
func _estalla(at: Vector3, db: float, tam: float = 1.0) -> void:
	golpe = maxf(golpe, tam)
	if db > -60.0:
		_son("boom", db)
	fuego.position = at + Vector3(0, 1.8, 0)
	fuego.light_energy = 16.0 * tam
	for i in range(3):
		var h: MeshInstance3D = Est.halo([Color(1.0, 0.94, 0.75), Color(1.0, 0.62, 0.20), Color(0.9, 0.26, 0.06)][i], [6.0, 11.0, 17.0][i] * tam)
		h.position = at + Vector3(randf_range(-0.6, 0.6), 1.6 + 0.5 * i, 0)
		h.scale = Vector3.ONE * 0.45
		_breve(h, 0.14 + 0.13 * i)
		h.create_tween().tween_property(h, "scale", Vector3.ONE, 0.10 + 0.10 * i).set_ease(Tween.EASE_OUT)
	for i in range(5):               # llamaradas que se abren y se apagan
		var f: MeshInstance3D = Revuelta.fuego(1.0)
		var alto: float = randf_range(3.2, 5.6) * tam
		f.position = at + Vector3(randf_range(-1.5, 1.5) * tam, 0, randf_range(-0.7, 0.7))
		f.scale = Vector3(alto * 0.5, alto * 0.3, 1.0)
		_breve(f, 1.25)
		var tw: Tween = f.create_tween()
		tw.tween_property(f, "scale", Vector3(alto * 0.95, alto, 1.0), 0.16).set_ease(Tween.EASE_OUT)
		tw.tween_property(f, "scale", Vector3(alto * 0.4, alto * 0.25, 1.0), 1.0).set_ease(Tween.EASE_IN)
	_humo(at + Vector3(0, 1.0, 0), Vector3(1.6, 0.8, 0.8) * tam, 16, 4.2, true, Color(0.20, 0.13, 0.11, 0.80), 4.6 * tam, 9.0 * tam)
	_humo(at, Vector3(2.4, 0.2, 0.8) * tam, 9, 3.0, true, Color(0.62, 0.38, 0.24, 0.46), 3.8 * tam, 9.0 * tam, Vector3(0, 0.25, 1))
	_chispas(at + Vector3(0, 0.6, 0), Vector3(0, 1, 0.4), 60, 15.0 * tam)
	for i in range(0, trozos.size(), 2):
		_lanza(trozos[i], at + Vector3(randf_range(-1.5, 1.5), randf_range(0.5, 2.0), 0.4), Vector3(randf_range(-5, 5), randf_range(5.0, 10.0), randf_range(2.0, 9.0)) * tam)

## Fuego que prende donde cayó una botella y se queda ardiendo.
func _incendia(at: Vector3, alto: float, dura: float, db: float = -5.0) -> void:
	_son("prende", db, randf_range(0.94, 1.06))
	golpe = maxf(golpe, 0.35)
	fuego.position = at + Vector3(0, 1.0, 0.4)
	fuego.light_energy = 9.0
	for i in range(4):
		var f: MeshInstance3D = Revuelta.fuego(1.0)
		var h: float = alto * [1.0, 0.72, 0.8, 0.55][i]
		f.position = at + Vector3([0.0, -0.8, 0.75, 0.2][i] * alto * 0.35, 0, [0.0, 0.2, -0.15, 0.45][i])
		f.scale = Vector3(h * 0.25, h * 0.15, 1.0)
		_breve(f, dura)
		f.create_tween().tween_property(f, "scale", Vector3(h * 0.667, h, 1.0), 0.45).set_ease(Tween.EASE_OUT)
	_chispas(at + Vector3(0, 0.3, 0), Vector3.UP, 30, 6.0)
	_humo(at + Vector3(0, 1.2, 0), Vector3(0.5, 0.3, 0.3), 7, 2.6, true, Color(0.20, 0.14, 0.12, 0.6), 1.8, 2.6)

func _lanza(c: Dictionary, at: Vector3, v: Vector3) -> void:
	c.n.visible = true
	c.n.position = at
	c.n.rotation = _azar() * PI
	c.v = v
	c.w = _azar() * 9.0

func _revienta(at: Vector3) -> void:
	golpe = 0.8
	puesto.visible = false
	restos.visible = true
	_son("destrozo", -1.0)
	_humo(at + Vector3(0, 0.5, 0), Vector3(0.4, 0.4, 1.0), 10, 1.8, true, Color(0.62, 0.42, 0.30, 0.45), 1.5, 3.0)
	for c in trozos:
		_lanza(c, at + Vector3(randf_range(-0.4, 0.4), randf_range(0.4, 1.3), randf_range(-1.1, 1.1)), Vector3(randf_range(-4.6, 0.6), randf_range(1.4, 5.2), randf_range(-1.2, 3.6)))

func _caen(dt: float) -> void:
	for c in trozos:
		if not c.n.visible or c.w == Vector3.ZERO:
			continue
		c.v.y -= 9.8 * dt
		c.n.position += c.v * dt
		c.n.rotate((c.w as Vector3).normalized(), c.w.length() * dt)
		var piso: float = 0.08 + float(c.r)
		if c.n.position.y < piso and c.v.y < 0.0:
			c.n.position.y = piso
			c.v = Vector3(c.v.x * 0.55, absf(c.v.y) * 0.28, c.v.z * 0.55)
			c.w *= 0.5
			if c.v.length() < 0.35:
				c.w = Vector3.ZERO

## Una botella encendida que vuela de `a` a `b`; k va de 0 a 1.
func _vuela(a: Vector3, b: Vector3, alto: float, k: float) -> void:
	molotov.visible = k > 0.0 and k < 1.0
	molotov.position = a.lerp(b, k) + Vector3(0, alto * 4.0 * k * (1.0 - k), 0)
	molotov.rotation = Vector3(k * 14.0, 0.4, k * 5.0)

# ================================================================ el reloj manda: qué se ve en cada segundo
func cuadro(ahora: float, delta: float) -> void:
	t = ahora
	delta_ = delta
	quieto = false
	golpe = maxf(0.0, golpe - delta * 1.7)
	temblor = maxf(0.0, temblor - delta * 1.4)
	relleno.light_energy = 0.0
	luz_tiro.light_energy = maxf(0.0, luz_tiro.light_energy - delta * 45.0)
	fuego.light_energy = move_toward(fuego.light_energy, 0.0, delta * 11.0)
	for b in brasas:
		b[0].light_energy = b[1] * (0.84 + 0.10 * sin(t * 11.0 + b[2]) + 0.09 * sin(t * 23.7 + b[2] * 2.0))
	cine.sub_lbl.text = ""
	cine.fade_rect.color.a = 0.0
	tv.visible = t >= CORTINA          # en el hotel queda solo el fondo de los subtítulos
	tv.pantalla = 1.0 if t < HOTEL else 0.0
	tv.intro = t - CORTINA if t >= CORTINA and t < ESTUDIO + 0.25 else -1.0
	tv.ficha = {}
	tv.sin_senal = 0.0
	tv.apagon = -1.0
	tv.lugar = LODO
	var baja: bool = (t >= ESTUDIO + 0.5 and t < BANDIDOS - 0.4) or (t >= COCINA + 0.3 and t < MENSAJE - 0.1)
	tv.franja = move_toward(tv.franja, 1.0 if baja else 0.0, delta * 2.6)
	tv.vivo = move_toward(tv.vivo, 1.0 if t >= CALLE and t < PISOTON else 0.0, delta * 4.0)
	var n: float = 0.05 if t >= CALLE and t < HOTEL else 0.0
	for c in [ESTUDIO, CALLE, COCINA, PELEA, TANQUES, MENSAJE]:       # un golpe de nieve en cada cambio de la transmisión
		if t >= c - 0.05 and t < c + 0.13:
			n = 0.85
	tv.nieve = n
	for q in [[HOTEL, _en_hotel], [MENSAJE, _en_mensaje], [TANQUES, _en_tanques], [PELEA, _en_pelea], [COCINA, _en_cocina], [BANDIDOS, _en_bandidos], [CALLE, _en_calle], [ESTUDIO, _en_estudio], [CORTINA, _en_cortina], [0.0, _en_playa]]:
		if t >= q[0]:
			q[1].call(t - q[0])
			break
	_mezcla(delta)
	_bocas(delta)
	_caen(delta)
	if not quieto:
		masa_t += delta
	Revuelta.gente().set_shader_parameter("reloj", masa_t)

## Cómo le pega la luz a la gente del fondo: la del cielo y la del fuego.
func _ilumina(cielo: Color, llama: Color, foco: Vector4 = Vector4(0, 0, 1, 0)) -> void:
	var m: ShaderMaterial = Revuelta.gente()
	m.set_shader_parameter("luz", Vector3(cielo.r, cielo.g, cielo.b))
	m.set_shader_parameter("llama", Vector3(llama.r, llama.g, llama.b) * (0.92 + 0.10 * sin(t * 9.0) + 0.07 * sin(t * 17.3)))
	m.set_shader_parameter("foco", foco)

const CIELO := Color(0.84, 0.67, 0.65)
const LUMBRE := Color(0.62, 0.30, 0.13)

func _nieva(m: StandardMaterial3D) -> void:
	_imagen(m, "s_nieve_c.png")
	m.uv1_offset = Vector3(randf(), randf(), 0)
	m.uv1_scale = Vector3(0.75, 0.6, 1.0)

func _imagen(m: StandardMaterial3D, dibujo: String) -> void:
	var x: Texture2D = load(Est.DIR + dibujo)
	if m.albedo_texture != x:
		m.albedo_texture = x
		m.uv1_offset = Vector3.ZERO
		m.uv1_scale = Vector3.ONE

func _gruñe(at: float, n: String, db: float, tono: float) -> void:
	if _once("s_%s_%.2f" % [n, at], at):
		_sfx(n, db, tono)

# ---------------------------------------------------------------- 1) la reposera vacía
func _en_playa(u: float) -> void:
	_lugar("playa")
	var j: Rig = cine.beach.cerdo
	if _once("a0", 0.0):
		j.stop()
		j.loop("playa_camina", true, 0.0)
		j._low_clip = ""
		j._up_clip = ""
	var a := Vector3(-0.55, 0, 4.1)
	var d: Vector3 = (Vector3(-1.9, 0, 16.0) - a).normalized()
	var p: Vector3 = a + d * 1.306 * u
	j.position = Vector3(p.x, Playa.alto(p.x, p.z), p.z)
	_mira(j, d)
	cine.fade_rect.color.a = maxf(0.0, 1.0 - u / 1.0)
	_fondo("olas", -9.0)
	if u < 3.5:
		_fondo("ukelele", -10.0)
	elif u < CORTINA - 0.5:
		_fondo("estatica", -21.0 + 5.0 * sin(u * 9.0))
	if _once("a1", 3.5):
		_son("corte", -17.0, 1.3)
	if _once("a2", CORTINA - 0.42):
		_son("intro", -4.0)
	var k: float = _ss((u - 0.4) / 6.0)
	_cam(Vector3(1.62, 0.60, 1.75).lerp(Vector3(1.42, 0.66, 2.35), k), Vector3(0.42, 0.72, 4.4).lerp(Vector3(0.86, 0.60, 3.9), k), lerpf(50.0, 42.0, k), 0.15)
	_dice(0.0 if cine.fx.has("cargando") else 0.9, 4.4, "Esa misma tarde...")

func _en_cortina(u: float) -> void:
	if _once("calienta", CORTINA):
		_calienta()
		return
	_solo([])
	if u > 0.3:
		_en_estudio(0.0)

## Con la cortina tapando todo se dibuja una vez la calle entera: la tarjeta gráfica deja todo listo ahí y no se traba después, en el corte.
func _calienta() -> void:
	_lugar("calle")
	_solo(gente.keys(), "", masas.keys())
	for g in grupos:
		grupos[g].visible = true
	manzanas.visible = true
	_cam(Vector3(4.4, 12.6, 10.4), Vector3(0.3, 0.6, -9.5), 60.0)

# ---------------------------------------------------------------- 2) el estudio
func _en_estudio(u: float) -> void:
	_lugar("estudio")
	var r: Rig = gente["conductora"]
	_muestra("conductora", true)
	r.position = Vector3(0.0, 0.145, -0.66)
	r.rotation.y = PI                       # mira al sur, a la cámara
	_titular("CAOS EN VILLA LODO" if u < 4.5 else "REBELIÓN HUMANA EN VILLA LODO", "Una banda de saqueadores levantó a cientos de humanos contra la ciudad" if u < 9.9 else "Piden a los vecinos que no salgan a la calle")
	_fondo("base", -13.0)
	_voz("rosa5", ESTUDIO + 0.6, "conductora")
	_voz("rosa6", ESTUDIO + 4.6, "conductora")
	_voz("rosa7", ESTUDIO + 10.1, "conductora")
	_voz("rosa8", ESTUDIO + 13.5, "conductora")
	if u > 0.45 and u < 9.7:
		r.loop("conductora_habla", true, 14.0)
	elif u >= 9.7 and _once("b_oido", ESTUDIO + 9.7):
		r.act("conductora_oido", 0.0, true, 14.0)
	elif u > 12.0:
		r.loop("conductora_habla", true, 16.0)
	_dice(ESTUDIO + 0.6, ESTUDIO + 4.5, "Rosa Pancetti: \"Interrumpimos la programación.\nHay caos en las calles de la ciudad.\"")
	_dice(ESTUDIO + 4.6, ESTUDIO + 10.0, "Rosa Pancetti: \"Lo que empezó como un saqueo ya es una rebelión.\nCientos de humanos tomaron el centro de Villa Lodo.\"")
	_dice(ESTUDIO + 10.1, ESTUDIO + 13.4, "Rosa Pancetti: \"No salgan a la calle.\nY si huele a asado, no se acerquen.\"")
	_dice(ESTUDIO + 13.5, CALLE, "Rosa Pancetti: \"Vamos en vivo.\"")
	_imagen(gran, "s_oink_c.jpg" if u < 4.4 else ("s_buscados_c.jpg" if u < 7.3 else "s_rebelion_c.jpg"))
	if _once("b_lejos", ESTUDIO + 9.55):    # algo explota cerca del canal: tiemblan las luces
		_son("boom", -13.0, 0.62)
		golpe = 0.62
	var baile: float = 1.0
	if u > 9.6 and u < 11.0:
		baile = 1.0 if fposmod(u * 7.3, 1.0) > 0.34 * (11.0 - u) else 0.45
	for l in luces_estudio:
		l[0].light_energy = l[1] * baile
	if u < 3.9:
		var k: float = _ss(u / 4.4)
		_cam(Vector3(-0.55, 1.88, 3.55).lerp(Vector3(-0.20, 1.64, 2.55), k), Vector3(lerpf(0.14, 0.36, k), 1.38, -0.8), 43.0)
	elif u < 9.4:
		var k2: float = (u - 3.9) / 5.5
		_cam(Vector3(0.42, 1.62, 1.75).lerp(Vector3(0.54, 1.62, 1.50), k2), Vector3(0.74, 1.52, -0.95), 44.0)
	else:
		var k3: float = _ss((u - 9.4) / 4.6)
		_cam(Vector3(-0.24, 1.66, 1.40).lerp(Vector3(-0.08, 1.66, 0.82), k3), Vector3(0.10, 1.60, -0.66), 38.0)

# ---------------------------------------------------------------- 3) caos en las calles
func _en_calle(u: float) -> void:
	_lugar("calle")
	_titular("REBELIÓN HUMANA EN VILLA LODO", "Cientos de humanos armados saquean y queman el centro")
	_fondo("turba", -7.0)
	_fondo("sirena", -21.0)
	_fondo("fogata", -20.0)
	if _once("c0", CALLE):
		_despierta(["dona", "vendedor", "oficinista", "panadera", "saqueador", "saqueador2", "saqueador3", "saqueadora", "saqueadora2", "grandote", "grandote2"])
	_ilumina(CIELO, LUMBRE)
	manzanas.visible = false
	if u < 3.9:
		_desde_el_aire(u)
	elif u < 8.0:
		_corren(u - 3.9)
	else:
		_rompen(u - 8.0)

## El helicóptero del canal da una vuelta sobre la calle principal.
func _desde_el_aire(u: float) -> void:
	tv.lugar = "DESDE EL AIRE"
	_solo(["dona", "vendedor", "oficinista", "panadera", "saqueador", "saqueador2", "saqueador3", "grandote", "saqueadora"], "caos", ["calle", "lejos"])
	manzanas.visible = true
	_fondo("helice", -8.0)
	cine.lamp.light_energy = 0.0
	masas["calle"].position.z = 0.55 * u
	masas["lejos"].position.z = 0.4 * u
	_va("dona", Vector3(1.0, 0, -0.6), Vector3(1.9, 0, 16.0), 3.1, u, "civil_huye")
	_va("oficinista", Vector3(-1.3, 0, 0.5), Vector3(-1.6, 0, 16.0), 3.1, u, "civil_corre")
	_va("panadera", Vector3(2.7, 0, 1.8), Vector3(2.9, 0, 16.0), 3.0, u, "civil_huye")
	_va("vendedor", Vector3(-0.2, 0, 2.6), Vector3(-0.5, 0, 16.0), 2.9, u, "civil_huye")
	for i in range(5):
		var x: float = [-2.6, -0.9, 0.7, 2.2, 3.3][i]
		_va(["saqueador", "grandote", "saqueador2", "saqueador3", "saqueadora"][i], Vector3(x, 0, -4.6 - 0.7 * (i % 3)), Vector3(x * 0.8, 0, 16.0), 2.5, u, "turba_corre")
	var f := Vector3(sin(u * 0.9 - 0.6) * 2.1, 0.0, -9.0 + 2.6 * cos(u * 0.75))
	reflector.position = f + Vector3(0, 0.10, 0)
	_ilumina(CIELO * 1.15, LUMBRE * 1.2, Vector4(CA.x + f.x, f.z, 3.7, 1.7))
	var k: float = u / 3.9
	_cam(Vector3(4.4, 12.6, 10.4).lerp(Vector3(1.0, 9.6, 5.8), k), Vector3(0.3, 0.6, -9.5).lerp(Vector3(-0.2, 0.9, -11.5), k), 54.0, 1.3, 0.05 - 0.09 * k)

## Abajo, el móvil corre con los que escapan.
func _corren(v: float) -> void:
	_solo(["dona", "oficinista", "panadera", "saqueador", "saqueador2", "saqueador3", "saqueadora", "saqueadora2", "grandote"], "caos", ["corre", "lejos"])
	_fondo("corre", -14.0)
	cine.lamp.light_energy = 1.6
	for k in ["saqueador", "saqueadora", "saqueadora2", "dona", "oficinista", "panadera"]:       # con las manos ocupadas o escapando
		_armado(k, false)
	reflector.position.y = -5.0
	masas["corre"].position.z = -13.5 + 3.7 * v
	masas["lejos"].position.z = 1.8
	tele_robada.visible = true
	caja_robada.visible = true
	carrito.visible = true
	_va("dona", Vector3(1.5, 0, -4.6), Vector3(2.8, 0, 12.0), 3.35, v, "civil_corre")
	_va("oficinista", Vector3(-1.0, 0, -6.4), Vector3(-2.3, 0, 12.0), 3.3, v, "civil_huye")
	_va("panadera", Vector3(0.4, 0, -8.4), Vector3(0.9, 0, 12.0), 3.5, v, "civil_huye")
	_va("saqueadora", Vector3(2.75, 0, -9.6), Vector3(3.2, 0, 12.0), 3.40, v, "turba_carga")
	_va("saqueadora2", Vector3(-1.5, 0, -14.8), Vector3(-1.3, 0, 12.0), 3.44, v, "turba_carga")
	_va("saqueador", Vector3(-3.0, 0, -9.4), Vector3(-3.3, 0, 12.0), 3.55, v, "turba_empuja")
	carrito.position = gente["saqueador"].position + Vector3(-0.02, 0.03, 1.10)
	carrito.rotation = Vector3(0, -0.015 + 0.03 * sin(t * 13.0), 0.012 * sin(t * 21.0))
	_va("grandote", Vector3(0.1, 0, -13.6), Vector3(-0.1, 0, 12.0), 4.05, v, "turba_corre")
	_va("saqueador2", Vector3(-2.0, 0, -15.6), Vector3(-1.9, 0, 12.0), 4.1, v, "turba_corre")
	_va("saqueador3", Vector3(1.6, 0, -15.0), Vector3(1.7, 0, 12.0), 4.1, v, "turba_corre")
	_voz("movil2", CALLE + 4.15, "")
	_dice(CALLE + 4.15, CALLE + 7.6, "Móvil de OINK 24: \"¡Son cientos! ¡Están rompiendo todo!\"")
	_gruñe(CALLE + 4.4, "grito.mp3", -15.0, 1.35)
	_gruñe(CALLE + 6.2, "grito.mp3", -17.0, 1.6)
	if _once("boom", CALLE + 5.1):
		_estalla(Vector3(3.7, 0.1, -13.6), -2.0)
	var k: float = v / 4.1
	_cam(Vector3(0.75, 1.62, 5.0).lerp(Vector3(0.95, 1.66, 7.2), k), Vector3(0.30, 1.34, -9.0).lerp(Vector3(0.05, 1.30, -4.0), k), 57.0, 1.7)

func _rompen(v: float) -> void:
	_solo(["grandote", "saqueador", "saqueador3", "saqueadora"], "caos", ["calle", "lejos"])
	_fondo("corre", -15.0)
	cine.lamp.light_energy = 1.9
	carrito.visible = false
	tele_robada.visible = false
	reflector.position.y = -5.0
	for k in ["saqueador", "saqueadora", "saqueador3"]:
		_armado(k, true)
	masas["calle"].position.z = -7.0
	masas["lejos"].position.z = 0.0
	if v < 1.6:                      # el grandote contra un puesto del mercado
		_pon("grandote", Vector3(2.75, 0, -7.75), Vector3(4.3, 0, -8.2))
		if _once("rompe", CALLE + 8.12):
			gente["grandote"].act("mazo_ataque1", 0.0, true, 2.0)
		if _once("rompe2", CALLE + 8.12 + 0.30):
			_revienta(Vector3(4.35, 0.1, -8.2))
		_hace("saqueadora", Vector3(1.2, 0, -10.4), Vector3(3.8, 0, -8.6), "turba_grita_b")
		_cam(Vector3(0.75, 1.30, -4.35).lerp(Vector3(0.95, 1.35, -4.75), v / 1.6), Vector3(3.55, 1.15, -8.3), 54.0, 1.2)
		return
	var w: float = v - 1.6           # una botella encendida contra el puesto de enfrente
	if _once("tira", CALLE + 9.6):
		_pon("saqueador3", Vector3(-1.35, 0, -6.6), Vector3(-3.9, 0, -12.2))
		_armado("saqueador3", false)
		gente["saqueador3"].act("turba_molotov", 8.0, true, 1.0)
	_armado("saqueador3", false)
	var suelta: float = (38.0 - 8.0) / 60.0
	var mano: Vector3 = gente["saqueador3"].bone("armaR").origin - CA
	if w < suelta:
		molotov.visible = true
		molotov.position = mano
		molotov.rotation = Vector3(2.6, 0, 0)
		sale = mano
	else:
		_vuela(sale, Vector3(-4.0, 0.95, -12.1), 0.9, (w - suelta) / 0.55)
	if _once("arde", CALLE + 9.6 + suelta + 0.55):
		_incendia(Vector3(-3.95, 0.15, -12.0), 3.4, 14.0)
		_son("vidrio", -7.0, 1.1)
	if v < 3.0:
		_cam(Vector3(0.35, 1.42, -3.7).lerp(Vector3(0.15, 1.45, -4.2), w / 1.4), Vector3(-2.75, 1.45, -10.6), 52.0, 1.3)
		return
	# y uno se da cuenta de que lo están filmando
	if _once("ve", CALLE + 11.0):
		gente["saqueador"].stop()
	_muestra("saqueador3", false)
	_va("saqueador", Vector3(-0.6, 0, -7.6), Vector3(0.10, 0, -5.2), 4.6, v - 2.95, "turba_corre")
	if _once("lente", CALLE + 11.38):
		gente["saqueador"].act("garrote_ataque1", 0.0, true, 3.0)
	if _once("lente2", CALLE + 11.38 + 0.27):
		golpe = 1.0
		_son("corte", -3.0)
		_son("vidrio", -5.0)
	_cam(Vector3(0.20, 1.50, -3.75), Vector3(-0.25, 1.48, -8.0), 54.0, 1.6)
var sale: Vector3

# ---------------------------------------------------------------- 4) los cuatro que mandan
## [segundos que llevan caminando, a quién se presenta (-1 a nadie), segundos con la imagen congelada (-1 si se mueve)]
static func _marcha(u: float) -> Array:
	var m: float = u
	var quien: int = -1
	var hielo: float = -1.0
	for i in range(4):
		var hasta: float = GOLPES[i + 1] - 0.34 if i < 3 else 99.0
		if u >= GOLPES[i] - 0.34:
			quien = i
			hielo = -1.0
		if u >= GOLPES[i]:
			hielo = u - GOLPES[i] if u < hasta else -1.0
			m -= minf(u, hasta) - GOLPES[i]
	return [m, quien, hielo]

func _en_bandidos(u: float) -> void:
	_lugar("calle")
	_solo(["flaco", "martillo", "viuda", "bandolero"], "", ["lejos"])
	if _once("oeste", BANDIDOS):
		_despierta(["flaco", "martillo", "viuda", "bandolero"])
		_son("oeste", -1.0)
	if polvo == null:
		polvo = _humo(Vector3(0, 0.6, -25.2), Vector3(5.0, 0.5, 1.4), 14, 6.0, false, Color(0.80, 0.42, 0.24, 0.30), 5.0, 0.6)
		polvo.preprocess = 6.0
		polvo.restart()
		_humo(Vector3(0, 0.7, -21.0), Vector3(4.5, 0.6, 1.5), 13, 3.6, true, Color(0.86, 0.46, 0.26, 0.46), 4.2, 0.8)
	var q: Array = _marcha(u)
	var hielo: float = q[2]
	quieto = hielo >= 0.0
	polvo.speed_scale = 0.0 if quieto else 1.0
	masas["lejos"].position.z = -1.6 + 0.80 * q[0]
	_ilumina(CIELO * 0.80, LUMBRE * 1.5)
	if not quieto:
		_fondo("turba", -17.0)
	for i in range(4):
		var b: Dictionary = BANDA[i]
		var r: Rig = gente[b.k]
		var a: Vector3 = Vector3(0, 0, -22.4) + b.p
		_va(b.k, a, a + Vector3(0, 0, 20), 0.80, q[0] + 0.01, "bandido_hombro" if b.k in ["bandolero", "martillo"] else "bandido_cadera")
		r.frozen = quieto
	if not quieto and cine.t >= cine.fx.get("esp_n", 0.0):
		cine.fx["esp_n"] = cine.t + 0.62
		_son("espuela", -13.0, randf_range(0.9, 1.1))
	if q[1] < 0:                     # cuatro siluetas salen del polvo, con su gente atrás
		var k: float = u / GOLPES[0]
		_cam(Vector3(-1.0 + 1.5 * k, 0.52, -14.6), Vector3(0.1, 1.42 - 0.12 * k, -21.0), lerpf(44.0, 39.0, k), 0.15)
		cine.lamp.light_energy = lerpf(0.0, 0.9, k)
		return
	cine.lamp.light_energy = 3.1
	var f: Dictionary = BANDA[q[1]]
	var h: Vector3 = gente[f.k].position + Vector3(0, 1.58, 0)
	var s: float = 1.0 if f.izq else -1.0
	var ult: bool = q[1] == 3
	var cerca: float = (1.55 if not ult else 1.75) - 0.10 * maxf(hielo, 0.0)
	_cam(h + Vector3(s * 0.10, -0.42 if not ult else -0.55, cerca), h + Vector3(-s * 0.34, -0.03, 0), 46.0, 0.0 if quieto else 0.3, -0.05 * s)
	if quieto:
		tv.ficha = {"n": f.n, "d": f.d, "p": f["p$"], "izq": f.izq}
		tv.ficha_t = hielo
	if _once("ficha%d" % int(q[1]), BANDIDOS + GOLPES[q[1]]):
		_son("impacto", -3.0)
var polvo: CPUParticles3D

# ---------------------------------------------------------------- 5) cocinan vecinos vivos
func _en_cocina(u: float) -> void:
	_lugar("calle")
	_titular("COCINAN VECINOS VIVOS", "Armaron una olla y un asador en plena calle principal")
	var salva: bool = u >= 9.6
	var ronda: Array = ["oficinista", "cocinero", "dona", "saqueador3", "saqueador", "saqueadora", "grandote2", "saqueador2"]
	_solo(["cocinero", "oficinista", "panadera", "vendedor", "vecino", "vecino2", "panadera2"] if salva else ronda, "cocina", ["coro"] if u < 10.75 else ["firmes"])
	if _once("k0", COCINA):
		_despierta(ronda + ["panadera", "vendedor", "vecino", "vecino2", "panadera2"])
		molotov.visible = false
		_cuelga("dona", vara, Transform3D(Basis(Vector3(0, 1, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1)), Vector3(0.84, 0, 0.185)))
		gente["dona"].loop("civil_atado", true, 1.0)
		for k in ["dona", "oficinista", "saqueador3"]:
			_armado(k, false)
	_fondo("coro", -5.0 if u < 7.7 else (-13.0 if not salva else -80.0))
	_fondo("fogata", -9.0)
	_fondo("hierve", -11.0 if u >= 2.5 and u < 5.4 or u >= 7.7 and not salva else -19.0)
	_ilumina(CIELO * 0.82, LUMBRE * 1.5)
	cine.lamp.light_energy = 1.1
	relleno.position = OLLA + Vector3(0.4, 2.7, 3.0)
	relleno.light_energy = 1.0
	# la olla: uno adentro, protestando, y el que revuelve
	_hace("oficinista", OLLA + Vector3(0, 0.335, 0), OLLA + Vector3(0.12, 0, 5.0), "civil_olla")
	var c: Rig = gente["cocinero"]
	if not salva:
		_hace("cocinero", OLLA + Vector3(1.42, 0.44, 0.02), OLLA + Vector3(-1.2, 0, 0.72), "turba_revuelve" if u < 7.6 else "turba_sala")
	agua.position = Vector3(0.012 * sin(t * 7.0), 1.13 + 0.008 * sin(t * 11.0), 0.012 * cos(t * 8.3))
	agua.rotation.y = 0.12 * sin(t * 2.2)
	# el asador: uno da vueltas a la manija
	if not salva:
		var g: Rig = _hace("saqueador3", asador.transform * Vector3(2.37, 0, -0.17), asador.transform * Vector3(-4.0, 0, -0.17), "turba_gira")
		vara.rotation.x = TAU * g.doing_t / 200.0
		_hace("saqueador", Vector3(-3.55, 0, -7.6), OLLA, "turba_grita_a")
		_hace("saqueadora", Vector3(0.10, 0, -11.9), ASADOR + Vector3(0, 0, 4), "turba_grita_b", 40.0)
		_hace("grandote2", Vector3(-2.7, 0, -9.3), OLLA, "turba_grita_a")
		_hace("saqueador2", Vector3(4.0, 0, -11.9), ASADOR, "turba_grita_a")
	if u < 2.5:
		_voz("movil3", COCINA + 0.25, "")
		_dice(COCINA + 0.25, COCINA + 2.5, "Móvil de OINK 24: \"¡Los están cocinando, vivos!\"")
		_cam(Vector3(1.25, 1.72, -0.7).lerp(Vector3(1.0, 1.66, -1.7), u / 2.5), Vector3(0.22, 1.16, -8.2), 54.0, 1.1)
	elif u < 5.4:
		_voz("oficinista1", COCINA + 2.65, "oficinista", 1.0)
		_dice(COCINA + 2.65, COCINA + 5.4, "Vecino: \"¡Yo solo vine a comprar pan!\"")
		_cam(OLLA + Vector3(-0.35, 1.95, 2.65).lerp(Vector3(-0.22, 1.90, 2.35), (u - 2.5) / 2.9), OLLA + Vector3(0.24, 1.50, 0), 44.0, 0.7)
	elif u < 7.7:
		var y: Vector3 = asador.transform * Vector3(-0.25, 1.15, 0)
		relleno.position = y + Vector3(-0.6, 1.4, 2.2)
		_gruñe(COCINA + 5.9, "grito.mp3", -14.0, 1.5)
		_cam(asador.transform * Vector3(-0.95, 1.42, 2.75).lerp(Vector3(-0.55, 1.34, 2.45), (u - 5.4) / 2.3), y + Vector3(0.32, -0.05, 0), 46.0, 0.8)
	elif u < 9.6:
		_voz("cocinero1", COCINA + 7.95, "cocinero", 1.0)
		_dice(COCINA + 7.95, COCINA + 9.5, "Cocinero: \"Le falta sal.\"")
		_cam(OLLA + Vector3(0.10, 2.02, 1.42).lerp(Vector3(0.16, 2.02, 1.25), (u - 7.7) / 1.9), OLLA + Vector3(1.08, 1.92, 0.0), 40.0, 0.4)
	elif u < 10.75:                  # llega la panadera
		var pie := OLLA + Vector3(1.75, 0, 0.92)
		if _once("sarten0", COCINA + 9.6):
			_hace("cocinero", OLLA + Vector3(1.42, 0.44, 0.02), OLLA + Vector3(-1.2, 0, 0.72), "turba_sala")
		_va("panadera", OLLA + Vector3(3.6, 0, 2.6), pie, 4.4, u - 9.45, "turba_corre")
		_mira(gente["panadera"], c.position - gente["panadera"].position)
		if _once("sarten1", COCINA + 9.80):
			gente["panadera"].act("garrote_ataque1", 0.0, true, 3.0)
		if _once("sarten2", COCINA + 10.10):
			_son("sarten", 0.0)
			golpe = 0.5
			_chispas(c.head() - CA, Vector3(-1, 0.4, 0.2), 12, 3.0)
			c.die(Vector3(-1, 0, -0.4), "muerte_giro")
		if u > 10.10:
			c.position = OLLA + Vector3(1.42, 0.44, 0.02) + Vector3(0.75, -0.44, -0.9) * _ss((u - 10.15) / 0.55)
		_cam(OLLA + Vector3(-0.05, 1.95, 1.95), OLLA + Vector3(1.45, 1.72, 0.25), 46.0, 0.8)
	else:                            # y no vino sola
		c.visible = false
		gente["oficinista"].visible = false
		if _once("ofertas", COCINA + 10.75):
			for q in [["vendedor", 0.25, -1.55, "mazo_guardia"], ["panadera", -1.15, -1.05, "garrote_guardia"], ["vecino", 1.55, -0.95, "garrote_guardia"], ["vecino2", -2.45, -0.15, "garrote_guardia"], ["panadera2", 2.75, -0.05, "garrote_guardia"]]:
				var r: Rig = _pon(q[0], Vector3(q[1], 0, q[2]), Vector3(q[1] * 0.4, 0, -9.0))
				r.loop(q[3], true, 1.0)
				r.doing_t = randf() * 60.0
		masas["firmes"].position.z = 2.6
		cine.lamp.light_energy = 2.2
		relleno.position = Vector3(0.6, 2.6, -3.4)
		relleno.light_energy = 1.4
		_voz("vendedor1", COCINA + 10.95, "vendedor", 1.0)
		_dice(COCINA + 10.95, COCINA + 12.8, "Vendedor: \"¡Se acabó la oferta!\"")
		_cam(Vector3(-0.50, 0.98, -4.55).lerp(Vector3(-0.32, 1.02, -4.15), (u - 10.75) / 2.0), Vector3(0.22, 1.28, -1.2), 47.0, 0.5)

## Cambia de quién cuelga un personaje (el que va atado a la vara, el capitán en la torre).
func _cuelga(k: String, padre: Node3D, donde: Transform3D = Transform3D()) -> void:
	var r: Rig = gente[k]
	if r.get_parent() != padre:
		r.get_parent().remove_child(r)
		padre.add_child(r)
	r.transform = donde

# ---------------------------------------------------------------- 6) los vecinos salen a pelear
## [vecino, su golpe, humano, su golpe, x, segundo del primer golpe, quién lo da (0 vecino, 1 humano)]
const DUELOS := [["vendedor", "mazo_ataque1", "saqueador", "garrote_ataque1", 0.45, 0.98, 0], ["panadera", "garrote_ataque2", "saqueadora", "garrote_ataque1", -0.95, 1.16, 1],
	["vecino", "garrote_ataque1", "grandote", "mazo_ataque1", -2.25, 1.02, 1], ["vecino2", "garrote_ataque1", "saqueador3", "garrote_ataque2", 1.75, 0.90, 0], ["panadera2", "garrote_ataque2", "saqueadora2", "garrote_ataque1", -3.5, 1.30, 0]]

func _en_pelea(u: float) -> void:
	_lugar("calle")
	_titular("LOS VECINOS SALEN A PELEAR" if u < 9.4 else "SON DEMASIADOS", "Con mazos, palas y cuchillos de cocina defienden la calle principal" if u < 9.4 else "Siguen llegando humanos desde las afueras de la ciudad")
	if _once("p0", PELEA):
		_cuelga("dona", calle)
		_despierta(gente.keys().filter(func(k): return not CASA.has(k)))
		for k in armas:
			_armado(k, true)
		tele_robada.visible = false
		caja_robada.visible = false
		molotov.visible = false
	_fondo("turba", -8.0)
	_fondo("corre", -11.0)
	_fondo("fogata", -22.0)
	cine.lamp.light_energy = 1.7
	_ilumina(CIELO, LUMBRE)
	if u < 2.3:
		_al_ataque(u)
	elif u < 5.6:
		_chocan(u - 2.3)
	elif u < 9.4:
		_duelos(u - 5.6)
	else:
		_son_mas(u - 9.4)

func _al_ataque(v: float) -> void:
	_solo(["vendedor", "panadera", "vecino", "vecino2", "panadera2", "dona", "oficinista"], "pelea", ["cerdos"])
	var fila: Array = [["vendedor", 0.35, 0.9], ["panadera", -1.05, 1.5], ["vecino", 1.75, 1.7], ["vecino2", -2.55, 2.3], ["panadera2", 3.0, 2.5], ["dona", -0.35, 3.3], ["oficinista", 1.05, 3.7]]
	for q in fila:
		_va(q[0], Vector3(q[1], 0, q[2]), Vector3(q[1] * 0.86, 0, -14.0), 4.15, v, "turba_corre")
	masas["cerdos"].position.z = 6.6 - 3.9 * v
	relleno.position = Vector3(0, 2.6, -5.2)
	relleno.light_energy = 1.3
	_voz("cerdos1", PELEA + 0.25, "vendedor", 1.0)
	if habla.get("r") == gente["vendedor"]:
		habla["coro"] = [gente["panadera"], gente["vecino"], gente["dona"], gente["vecino2"], gente["oficinista"]]
	_dice(PELEA + 0.25, PELEA + 2.2, "Vecinos: \"¡Por el corral!\"")
	_cam(Vector3(-0.30, 0.62, -8.1).lerp(Vector3(-0.15, 0.70, -8.9), v / 2.3), Vector3(0.12, 1.30, 0.0), 48.0, 1.1)

func _chocan(v: float) -> void:
	var todos: Array = []
	for d in DUELOS:
		todos.append_array([d[0], d[2]])
	_solo(todos + ["dona", "saqueador2"], "pelea", ["calle", "firmes"])
	masas["calle"].position.z = -7.4 + 0.5 * v
	masas["firmes"].position.z = 5.0
	_voz("movil4", PELEA + 3.6, "")
	_dice(PELEA + 3.6, PELEA + 5.6, "Móvil de OINK 24: \"¡Los vecinos salieron a pelear!\"")
	const Z := -4.7
	for d in DUELOS:
		var x: float = d[4]
		var a: float = d[5]
		var chanta: float = 0.72 if d[1].begins_with("mazo") or d[3].begins_with("mazo") else 0.62
		if v < a:
			_va(d[0], Vector3(x + 0.1, 0, Z + chanta + 4.3 * a), Vector3(x + 0.1, 0, Z + chanta), 4.3, v, "turba_corre")
			_va(d[2], Vector3(x - 0.1, 0, Z - chanta - 4.3 * a), Vector3(x - 0.1, 0, Z - chanta), 4.3, v, "turba_corre")
		var t0: float = PELEA + 2.3 + a - 0.24
		var va: String = d[0] if d[6] == 0 else d[2]
		var ga: String = d[1] if d[6] == 0 else d[3]
		var vb: String = d[2] if d[6] == 0 else d[0]
		var gb: String = d[3] if d[6] == 0 else d[1]
		var hacia: Vector3 = Vector3(0, 0, -1.0 if d[6] == 0 else 1.0)
		if _pega(va, ga, t0):
			_impacto(vb, hacia, 0.75)
		if _pega(vb, gb, t0 + 0.85):
			_impacto(va, -hacia, 0.75)
		if _pega(va, ga if ga.begins_with("mazo") else "garrote_ataque2", t0 + 1.55):
			_impacto(vb, hacia, 1.0)
			_cae(vb, hacia)
	_va("dona", Vector3(2.4, 0, 3.6), Vector3(-0.2, 0, -3.6), 4.0, v - 1.2, "turba_corre")
	_va("saqueador2", Vector3(-1.4, 0, -13.5), Vector3(0.2, 0, -6.4), 4.0, v - 0.9, "turba_corre")
	relleno.position = Vector3(1.6, 3.0, -2.4)
	relleno.light_energy = 1.5
	_cam(Vector3(3.10, 1.50, -2.5).lerp(Vector3(2.95, 1.44, -3.1), v / 3.3), Vector3(-1.0, 1.02, -5.5), 55.0, 1.5)

func _impacto(k: String, hacia: Vector3, fuerza: float, metal: bool = true) -> void:
	var r: Rig = gente[k]
	r.hit(hacia, 1.7 * fuerza)
	_son("mazazo", -8.0 + 5.0 * fuerza, randf_range(0.92, 1.12))
	golpe = maxf(golpe, 0.42 * fuerza)
	if metal:
		_chispas(r.position + Vector3(0, 1.45, 0) - hacia * 0.25, -hacia + Vector3(0, 0.6, 0), 8, 3.2)

func _duelos(v: float) -> void:
	masas["calle"].position.z = -7.0
	masas["firmes"].position.z = 4.6
	if v < 1.35:                     # mazo contra mazo
		_solo(["martillo", "vendedor", "saqueador", "vecino"], "pelea", ["calle"])
		if _once("d1", PELEA + 5.6):
			_despierta(["martillo", "vendedor", "saqueador", "vecino"])
		var ap: float = 0.16 * _ss((v - 0.62) / 0.4)
		_pon("martillo", Vector3(-0.25, 0, -6.62 - ap), Vector3(0.05, 0, 0))
		_pon("vendedor", Vector3(0.10, 0, -5.02 + ap), Vector3(-0.25, 0, -9))
		_hace("saqueador", Vector3(-2.3, 0, -8.6), Vector3(0, 0, -5), "turba_grita_a")
		_pega("martillo", "mazo_ataque1", PELEA + 5.75)
		if _pega("vendedor", "mazo_ataque1", PELEA + 5.75):
			_son("mazazo", 0.0, 0.85)
			golpe = 0.9
			_chispas(Vector3(-0.1, 1.55, -5.8), Vector3(0.6, 1, 0), 46, 6.5)
			_fogonazo(Vector3(-0.1, 1.55, -5.8), Vector3(-0.1, 1.6, -5.7), 0.5, false)
		_cam(Vector3(2.55, 1.42, -5.35).lerp(Vector3(2.25, 1.42, -5.55), v / 1.35), Vector3(-0.35, 1.34, -5.85), 50.0, 0.9)
	elif v < 2.6:                    # la sartén contra la viuda
		_solo(["viuda", "panadera", "saqueadora", "vecino2"], "pelea", ["calle", "firmes"])
		if _once("d2", PELEA + 6.95):
			_despierta(["viuda", "panadera", "saqueadora", "vecino2"])
		var z: float = 0.30 * _ss((v - 1.35 - 0.60) / 0.35)
		_pon("viuda", Vector3(0.55, 0, -7.9 - z), Vector3(0.55, 0, 0))
		_pon("panadera", Vector3(0.50, 0, -6.62), Vector3(0.55, 0, -12))
		_pega("viuda", "cuchillo_ataque1", PELEA + 7.05)
		if _pega("panadera", "garrote_ataque1", PELEA + 7.10):
			_son("sarten", 1.0, 1.08)
			golpe = 0.7
			_chispas(Vector3(0.5, 1.5, -7.25), Vector3(-0.6, 1, -0.3), 34, 5.5)
			gente["viuda"].hit(Vector3(0.2, 0, -1), 2.2)
		_cam(Vector3(-1.45, 1.36, -6.35).lerp(Vector3(-1.25, 1.40, -6.45), (v - 1.35) / 1.25), Vector3(0.75, 1.36, -7.35), 50.0, 0.9)
	else:                            # el flaco dispara y los vecinos se cubren
		_solo(["flaco", "dona", "oficinista", "saqueador3", "saqueadora"], "pelea", ["calle"])
		if _once("d3", PELEA + 8.2):
			_despierta(["flaco", "dona", "oficinista", "saqueador3", "saqueadora"])
		_armado("saqueador3", false)
		pistola.visible = true
		relleno.position = Vector3(0.3, 2.6, -3.6)
		relleno.light_energy = 1.7
		_pasa("flaco", Vector3(0.30, 0, -6.7), Vector3(0.2, 0, -3), 0.8, v - 2.6, Vector3(0.35, 0, 4))
		gente["flaco"].alert = true
		_hace("saqueador3", Vector3(-1.45, 0, -7.4), Vector3(-0.6, 0, 2), "pistola_guardia")
		_hace("saqueadora", Vector3(1.9, 0, -7.9), Vector3(0.6, 0, 0), "turba_grita_b", 30.0)
		_hace("dona", Vector3(1.22, 0, -3.35), Vector3(1.0, 0, 4), "civil_ovillo")
		_hace("oficinista", Vector3(-0.92, 0, -3.15), Vector3(-0.7, 0, 4), "civil_ovillo", 40.0)
		for i in range(4):
			if _once("bang%d" % i, PELEA + 8.32 + 0.27 * i):
				var quien: String = "flaco" if i % 2 == 0 else "saqueador3"
				if quien == "flaco":
					gente["flaco"].act("pistola_ataque1", 0.0, false, 2.0)
				_fogonazo((gente["flaco"].tip() if i % 2 == 0 else pistola.global_transform * Vector3(0, -0.20, 0)) - CA, Vector3([0.8, -0.4, 1.6, -1.3][i], [0.85, 0.7, 1.05, 0.9][i], -3.7), 1.1, true)
				_son("tiro", -3.0, randf_range(0.92, 1.10))
				golpe = 0.4
		_cam(Vector3(0.30, 1.04, -1.35), Vector3(-0.02, 1.24, -7.4), 46.0, 1.0)

func _son_mas(v: float) -> void:
	_solo(["vendedor", "panadera", "vecino", "vecino2", "dona", "saqueador", "grandote", "saqueadora", "saqueador2", "saqueador3"], "pelea", ["corre", "calle", "lejos"])
	if _once("d4", PELEA + 9.4):
		_despierta(["vendedor", "panadera", "vecino", "vecino2", "dona", "saqueador", "grandote", "saqueadora", "saqueador2", "saqueador3"])
		_armado("saqueador3", true)
		pistola.visible = false
	var ya: float = v + 0.6
	masas["corre"].position.z = -10.0 + 3.1 * ya
	masas["calle"].position.z = -12.5 + 1.2 * ya
	masas["lejos"].position.z = 1.4 * ya
	for i in range(5):               # los vecinos retroceden sin dejar de mirarlos
		var x: float = [-2.6, -1.1, 0.5, 1.9, 3.2][i]
		var q: String = ["vecino", "dona", "vendedor", "panadera", "vecino2"][i]
		gente[q].alert = true
		_pasa(q, Vector3(x, 0, -3.4 + 0.5 * (i % 2)), Vector3(x * 1.05, 0, 8), 1.25, v, Vector3(x * 0.5, 0, -20))
		var w: float = [-3.0, -1.5, 0.2, 1.6, 3.0][i]
		_va(["saqueador", "grandote", "saqueadora", "saqueador2", "saqueador3"][i], Vector3(w, 0, -13.0 - 0.8 * (i % 3)), Vector3(w * 0.9, 0, 10), 3.3, ya, "turba_corre")
	temblor = clampf((v - 0.9) / 1.4, 0.0, 1.0)
	if v > 0.9:
		_fondo("tanques", lerpf(-26.0, -9.0, (v - 0.9) / 1.6))
	var k: float = _ss(v / 2.5)
	_cam(Vector3(1.0, 1.7, 2.4).lerp(Vector3(0.4, 6.4, 8.2), k), Vector3(-0.1, 1.2, -9.0).lerp(Vector3(-0.1, 0.4, -10.5), k), 56.0, 1.0)

# ---------------------------------------------------------------- 7) llegan los tanques
const FUEGO := 8.45                   # segundo del primer cañonazo
func _en_tanques(u: float) -> void:
	_lugar("calle")
	var tropa: Array = ["soldado", "soldado2", "soldado3", "soldado4", "capitan"]
	_titular("LLEGA EL EJÉRCITO" if u < 9.1 else "NO RETROCEDEN", "La milicia no alcanzó: el gobierno manda tanques al centro" if u < 9.1 else "Ni los cañones frenan a los humanos")
	if _once("t0", TANQUES):
		_despierta(gente.keys().filter(func(k): return not CASA.has(k)))
		_son("marcha", -2.0)
		var c: Rig = gente["capitan"]
		c.auto = false
		c.vel = Vector3.ZERO
		_cuelga("capitan", tanques[0].torre, Transform3D(Basis(Vector3.UP, PI), Vector3(-0.36, -0.52, -0.30)))
	_fondo("tanques", -6.0)
	_fondo("turba", -20.0 if u < 9.1 else -9.0)
	_fondo("fogata", -22.0)
	_ilumina(CIELO, LUMBRE)
	cine.lamp.light_energy = 1.4
	temblor = maxf(temblor, 0.55 if u < 6.6 else 0.25)
	var z: float = 14.2 - 2.0 * minf(u, 3.5) - 1.5 * clampf(u - 3.5, 0.0, 3.0) - 0.9 * maxf(0.0, u - 9.3)
	var q: Revuelta.Tanque = tanques[0]
	q.position = Vector3(-0.35, 0, z)
	q.rotation.x = 0.0
	q.anduvo(14.2 - z)
	tanques[1].position = Vector3(2.35, 0, z + 7.8)
	tanques[1].anduvo(14.2 - z)
	tanques[2].position = Vector3(-1.4, 0, z + 15.6)
	tanques[2].anduvo(14.2 - z)
	_aplasta(z)
	_humo_fijo.position.z = z + 3.4
	masas["tropa"].position.z = z + 6.0
	if u < 3.5:                      # pasa por encima de un auto
		_solo(["soldado", "soldado2", "capitan"], "tanques", ["tropa"])
		_voz("movil5", TANQUES + 0.2, "")
		_dice(TANQUES + 0.2, TANQUES + 3.4, "Móvil de OINK 24: \"¡Tiembla el piso! ¡Llegan los tanques!\"")
		_va("soldado", Vector3(-3.3, 0, 13.6), Vector3(-3.1, 0, -8), 2.05, u, "escopeta_caminar")
		_va("soldado2", Vector3(2.5, 0, 14.6), Vector3(2.3, 0, -8), 2.05, u, "escopeta_caminar")
		q.apunta(0.10 * sin(u * 0.9), 0.02)
		relleno.position = Vector3(1.4, 2.6, z - 5.4)
		relleno.light_energy = 1.2
		_cam(Vector3(2.35, 0.52, 1.9).lerp(Vector3(2.10, 0.60, 1.5), u / 3.5), Vector3(-0.30, 1.05, 8.6), 47.0, 0.9)
	elif u < 6.6:                    # el capitán, asomado en la torre
		_solo(tropa, "tanques", ["tropa"])
		if _once("orden", TANQUES + 3.55):
			gente["capitan"].act("capitan_orden", 18.0, true, 6.0)
		_voz("capitan3", TANQUES + 4.0, "capitan", 1.0)
		_dice(TANQUES + 4.0, TANQUES + 6.3, "Capitán: \"¡Avancen! ¡Por el corral!\"")
		q.apunta(-0.05, 0.03)
		for i in range(4):
			var x: float = [-2.75, 1.95, -3.6, 3.3][i]
			_va(tropa[i], Vector3(x, 0, 12.6 + 1.5 * i), Vector3(x, 0, -12), 3.2, u - 3.5, "soldado_trote")
		relleno.position = Vector3(-2.4, 3.4, z - 3.6)
		relleno.light_energy = 1.5
		_cam(Vector3(-2.35, 2.35, z - 4.5), Vector3(0.10, 2.32, z + 0.4), 47.0, 0.7)
	elif u < 9.1:                    # ¡fuego!
		_solo(["capitan", "soldado", "soldado2"], "tanques", ["tropa"])
		var k: float = _ss((u - 6.6) / 0.9)
		q.apunta(lerpf(0.42, 0.0, k), lerpf(-0.02, 0.05, k))
		for i in range(2):
			_hace(tropa[i], Vector3([-2.7, 2.2][i], 0, z - 0.4), Vector3([-2.4, 2.0][i], 0, -20), "milicia_rodilla", 30.0 * i)
		_voz("capitan2", TANQUES + 7.62, "capitan", 2.0)
		_dice(TANQUES + 7.62, TANQUES + 9.1, "Capitán: \"¡Fuego!\"")
		_canonazo(0, TANQUES + FUEGO)
		relleno.position = Vector3(-2.6, 3.0, z - 4.4)
		relleno.light_energy = 1.3
		_cam(Vector3(-3.30, 1.45, -4.6).lerp(Vector3(-3.20, 1.48, -4.3), (u - 6.6) / 2.5), Vector3(-0.35, 1.86, -0.4), 50.0, 0.4)
	else:                            # desde atrás de los tanques: les tiran con todo y siguen viniendo
		_en_la_linea(u, z)

## El auto se hunde a medida que el tanque le pasa por encima, y el tanque cabecea.
func _aplasta(z: float) -> void:
	var q: Node3D = tanques[0]
	var k: float = clampf((11.9 - z) / 3.4, 0.0, 1.0)            # 0: lo toca, 1: lo tiene debajo
	auto_.scale.y = lerpf(1.0, 0.30, _ss(k))
	auto_.position.y = 0.0
	var sube: float = _ss((11.3 - z) / 2.6) * (1.0 - _ss((7.4 - z) / 3.6))
	q.position.y = 0.40 * sube
	q.rotation.x = -0.135 * _ss((11.6 - z) / 1.8) * (1.0 - _ss((9.6 - z) / 2.6)) + 0.10 * _ss((7.6 - z) / 1.6) * (1.0 - _ss((5.6 - z) / 1.8))
	if _once("cruje", TANQUES + 1.10):
		_son("destrozo", 0.0, 0.72)
		_son("vidrio", -2.0, 0.9)
		_chispas(Vector3(-0.4, 0.9, 6.6), Vector3(0.3, 1, -1), 40, 6.0)
		golpe = 0.7
	if _once("cruje2", TANQUES + 1.85):
		_son("mazazo", -2.0, 0.55)
		_son("vidrio", -7.0, 1.2)
		_chispas(Vector3(0.3, 0.6, 6.4), Vector3(0.6, 1, -1), 30, 5.0)
		golpe = 0.8

func _canonazo(i: int, at: float) -> void:
	if not _once("canon%d_%.1f" % [i, at], at):
		return
	var q: Revuelta.Tanque = tanques[i]
	var b: Vector3 = q.boca() - CA
	q.dispara()
	golpe = 1.0
	_son("canon", 0.0, randf_range(0.95, 1.05))
	for j in range(3):
		var h: MeshInstance3D = Est.halo([Color(1.0, 0.95, 0.80), Color(1.0, 0.66, 0.24), Color(1.0, 0.36, 0.08)][j], [1.6, 3.2, 6.0][j])
		h.position = b + Vector3(0, 0, -0.5 - 0.45 * j)
		_breve(h, 0.09 + 0.05 * j)
	var f: MeshInstance3D = Revuelta.fuego(2.2)
	f.position = b + Vector3(0, -0.9, -0.9)
	_breve(f, 0.16)
	luz_tiro.position = b + Vector3(0, 0.3, -0.6)
	luz_tiro.light_energy = 9.0
	_humo(b + Vector3(0, 0, -0.6), Vector3(0.15, 0.15, 0.4), 14, 2.6, true, Color(0.72, 0.60, 0.50, 0.58), 1.9, 7.5, Vector3(0, 0.06, -1))
	_humo(Vector3(b.x, 0.25, b.z + 1.2), Vector3(1.8, 0.1, 1.6), 14, 2.8, true, Color(0.66, 0.46, 0.34, 0.50), 2.2, 4.2, Vector3(0, 0.12, 0))

func _en_la_linea(u: float, z: float) -> void:
	var v: float = u - 9.1
	_solo(["soldado", "soldado2", "soldado3", "soldado4", "saqueador", "saqueadora", "grandote", "saqueador2", "saqueador3", "grandote2"], "tanques", ["calle", "lejos", "corre"])
	_fondo("corre", -12.0)
	if _once("linea", TANQUES + 9.1):
		_despierta(["soldado", "soldado2", "soldado3", "soldado4", "saqueador", "saqueadora", "grandote", "saqueador2", "saqueador3", "grandote2"])
	masas["calle"].position.z = -6.4 + 0.5 * v
	masas["corre"].position.z = -8.0 + 1.0 * v
	relleno.position = Vector3(0.0, 3.4, -5.0)
	relleno.light_energy = 1.6
	masas["lejos"].position.z = 0.0
	for i in range(4):
		var p := Vector3([-2.55, 1.65, -3.5, 3.75][i], 0, z + [-0.9, -0.2, 0.9, 5.6][i])
		_hace(tropa_[i], p, Vector3([-1.0, 0.8, -2.0, 2.0][i], 0, -20), "soldado_rafaga", 11.0 * i)
	for i in range(3):
		var at: float = TANQUES + 9.25 + 0.95 * i
		if _once("raf%d" % i, at):
			_son("metralla", -6.0, randf_range(0.94, 1.06))
	if cine.t >= cine.fx.get("bala_n", 0.0):
		cine.fx["bala_n"] = cine.t + 0.075
		var s: int = randi() % 4
		_dispara(tropa_[s], Vector3(randf_range(-3.4, 3.4), randf_range(0.4, 1.7), randf_range(-13.0, -9.0)), -80.0, randf() < 0.4)
	var frente: Array = ["saqueador", "saqueadora", "grandote", "saqueador2", "saqueador3"]
	for i in range(5):
		var x: float = [-3.0, -1.5, 0.3, 1.7, 3.1][i]
		_va(frente[i], Vector3(x, 0, -9.4 - 0.9 * (i % 2)), Vector3(x * 0.85, 0, -2.0), 0.95 + 0.2 * (i % 3), v, "turba_marcha" if i % 2 == 0 else "turba_corre")
	tanques[1].apunta(0.05, 0.03)
	tanques[0].apunta(-0.06, 0.02)
	_canonazo(1, TANQUES + 9.75)
	_canonazo(0, TANQUES + 11.25)
	if _once("bum1", TANQUES + 9.92):
		_estalla(Vector3(-1.5, 0, -13.0), -1.0, 0.95)
	if _once("bum2", TANQUES + 11.42):
		_estalla(Vector3(-0.2, 0, -14.0), -1.0, 1.0)
	# una botella contra el tanque
	if _once("tira2", TANQUES + 9.55):
		gente["grandote2"].act("turba_molotov", 0.0, true, 1.0)
	_pon("grandote2", Vector3(-1.0, 0, -7.2), Vector3(-0.4, 0, 2))
	if cine.t >= cine.fx.get("resp_n", 0.0):       # ellos también tiran
		cine.fx["resp_n"] = cine.t + randf_range(0.10, 0.28)
		_fogonazo(Vector3(randf_range(-3.2, 3.0), 1.45, randf_range(-9.5, -8.0)), Vector3(randf_range(-1.5, 0.9), randf_range(0.9, 1.9), z - 3.1), 0.8, true)
	var w: float = u - (9.55 + 38.0 / 60.0)
	if w >= 0.0:
		_vuela(Vector3(-0.8, 2.1, -7.0), Vector3(-0.35, 1.5, z - 1.9), 1.2, w / 0.65)
	if _once("arde2", TANQUES + 9.55 + 38.0 / 60.0 + 0.65):
		_incendia(Vector3(-0.35, 1.35, z - 1.8), 1.9, 6.0)
		_son("vidrio", -6.0)
	var k: float = v / 3.7
	_cam(Vector3(-3.50, 2.75, 8.6).lerp(Vector3(-3.35, 2.60, 7.2), k), Vector3(-0.10, 1.15, -9.5), 45.0, 1.3)
	if _once("tumba", MENSAJE - 0.30):       # la última cae al lado del camarógrafo
		_estalla(Vector3(-1.6, 0, 3.4), 0.0, 1.0)
const tropa_ := ["soldado", "soldado2", "soldado3", "soldado4"]

# ---------------------------------------------------------------- 8) el mensaje
const PISOTON := MENSAJE + 10.55      # la bota llega al lente
## alrededor de la cámara tirada: quién, dónde se para, cómo se asoma y cuándo
const RUEDA := [["bandolero", Vector3(-0.20, 0, -3.93), "bandido_asoma_a", 2.95], ["martillo", Vector3(-1.02, 0, -3.18), "bandido_asoma_a", 3.35], ["viuda", Vector3(0.76, 0, -3.67), "bandido_asoma_b", 3.65], ["flaco", Vector3(0.98, 0, -2.68), "bandido_asoma_b", 3.95]]
const LENTE := Vector3(0.0, 0.11, -3.0)

func _en_mensaje(u: float) -> void:
	_lugar("calle")
	_solo(["bandolero", "martillo", "viuda", "flaco"], "caos", ["calle", "lejos"])
	if _once("m0", MENSAJE):
		_despierta(["bandolero", "martillo", "viuda", "flaco"])
		golpe = 1.0
		_son("destrozo", -13.0, 1.5)
		molotov.visible = false
	masas["calle"].position.z = -8.0
	masas["lejos"].position.z = 0.0
	reflector.position.y = -5.0
	_ilumina(CIELO * 0.85, LUMBRE * 1.2)
	_fondo("turba", lerpf(-15.0, -25.0, u / 3.0) if u < 10.6 else -80.0)
	_fondo("fogata", -22.0 if u < 10.6 else -80.0)
	if u < 2.75:                     # la cámara quedó tirada: se acercan unas botas
		for i in range(4):
			var x: float = [0.15, -1.1, 1.05, 2.0][i]
			_va(RUEDA[i][0], Vector3(x * 1.5, 0, -9.3 - 0.5 * i), Vector3(x, 0, -3.95), 1.80, u, "bandido_hombro" if i < 2 else "bandido_cadera")
		for i in range(6):
			if _once("bota%d" % i, MENSAJE + 0.18 + 0.45 * i):
				_son("espuela", -17.0 + 2.6 * i, randf_range(0.92, 1.05))
		cine.lamp.light_energy = 0.9
		_cam(LENTE + Vector3(0, 0.05, 0), Vector3(0.10, 1.15, -7.0), 54.0, 0.12, 1.02)
		return
	for q in RUEDA:
		var r: Rig = gente[q[0]]
		var ya: float = u - float(q[3])
		var guia: bool = q[0] == "bandolero"        # el que venía caminando ya está ahí: termina de acercarse
		var fuera: Vector3 = (q[1] - Vector3(LENTE.x, 0, LENTE.z)).normalized() * (0.42 if guia else 0.9) * (1.0 - _ss(ya / 0.5))
		r.position = q[1] + fuera
		_mira(r, Vector3(LENTE.x, 0, LENTE.z) - q[1])
		r.visible = ya > -0.1 or guia
		if r.doing != "bandido_pisa" and r.doing != q[2]:
			r.loop(q[2], true, 1.0)
			r.doing_t = randf() * 80.0
	for i in range(4):
		if _once("asoma%d" % i, MENSAJE + float(RUEDA[i][3])):
			_son("espuela", -9.0, randf_range(0.9, 1.05))
	_voz("matarife3", MENSAJE + 4.75, "bandolero", 2.0)
	if _once("v_cuatro", MENSAJE + 7.35):
		_son("voz_cuatro", 2.0)
		habla = {"r": gente["bandolero"], "e": bocas["voz_cuatro"], "t0": MENSAJE + 7.35, "coro": [gente["martillo"], gente["viuda"], gente["flaco"]]}
	_dice(MENSAJE + 4.75, MENSAJE + 7.25, "El Matarife: \"Operario 47...\"")
	_dice(MENSAJE + 7.35, MENSAJE + 9.6, "Los cuatro: \"...te estamos buscando.\"")
	if _once("pisa", PISOTON - 30.0 / 60.0):
		gente["bandolero"].act("bandido_pisa", 0.0, true, 5.0)
	if _once("crack", PISOTON):
		_son("vidrio", 0.0, 0.85)
		_son("corte", 0.0)
	if t >= PISOTON:                 # se cortó la señal, y después alguien apaga
		tv.nieve = 1.0
		tv.apagon = t - PISOTON - 1.15
		if tv.apagon < 0.0:
			_fondo("estatica", -13.0)
		if _once("apaga", PISOTON + 1.15):
			_son("corte", -9.0, 1.7)
	var k: float = _ss((u - 2.75) / 0.55)
	cine.lamp.light_energy = lerpf(0.9, 1.35, k)
	relleno.position = LENTE + Vector3(0.1, 0.35, 0.15)
	relleno.light_energy = 1.7 * k
	var ojo: Vector3 = LENTE + Vector3(0, 0.05 * (1.0 - k), 0)
	_cam(ojo, Vector3(0.10, 1.15, -7.0).lerp(LENTE + Vector3(0.05, 1.60, -0.46), k), lerpf(54.0, 70.0, k), 0.12, 1.02 * (1.0 - k) + 0.05 * sin((u - 3.0) * 5.0) * exp(-maxf(0.0, u - 3.2) * 2.0) * k)

# ---------------------------------------------------------------- 9) el hotel
const ENTRA := 4.9                    # segundos de cada toma, contados desde HOTEL
const TELE_ := 9.9
const VE := 12.5
const CARA := 15.3
const SALE := 19.9
const NEGRO := 21.4

func _en_hotel(u: float) -> void:
	_fondo("olas", -17.0 if u < ENTRA else -27.0)
	if u < ENTRA:
		_llega(u)
		return
	_lugar("lobby")
	aspas.rotation.y = -t * 2.1
	brillo_tv.light_energy = 0.9 + 0.5 * sin(t * 13.0) * sin(t * 5.3)
	for k in ["playa2", "javier"]:
		_muestra(k, (k == "javier") == (u >= CARA))
	_muestra("conserje", true)
	var c: Rig = gente["conserje"]
	c.auto = false
	_pon("conserje", Vector3(1.15, 0, -2.36), Vector3(0.75, 0, 2.0))
	entrada.visible = u >= VE and u < SALE
	afuera.visible = entrada.visible
	if u < TELE_:
		_imagen(tele3, "s_rebelion_c.jpg")
	else:
		_imagen(tele3, "s_mensaje_c.jpg")       # el mismo mensaje que vimos: 40 cuadros en una sola hoja
		var n: int = clampi(int((u - TELE_) * 8.0), 0, 39)
		tele3.uv1_scale = Vector3(1.0 / 8.0, 1.0 / 5.0, 1.0)
		tele3.uv1_offset = Vector3((n % 8) / 8.0, (n / 8) / 5.0, 0)
		if u > TELE_ + 5.0:
			_nieva(tele3)
	if _once("tele_habla", HOTEL + TELE_ + 0.12):
		_son("mensaje_tele", -2.0)
	if u < TELE_:
		_recepcion(u - ENTRA)
	elif u < VE:
		_dice(HOTEL + TELE_ + 0.12, HOTEL + TELE_ + 2.5, "Tele: \"Operario 47...\"")
		var k: float = _ss((u - TELE_) / 2.6)
		_cam(Vector3(-1.55, 1.92, -0.55).lerp(Vector3(-2.02, 2.02, -1.28), k), Vector3(-2.75, 2.10, -2.45), 40.0, 0.12)
	elif u < CARA:
		_lo_ve(u - VE)
	else:
		_decide(u - CARA)

## Afuera: atardece y se prende el cartel.
func _llega(u: float) -> void:
	_lugar("hotel")
	var j: Rig = gente["playa"]
	_muestra("playa", true)
	if _once("h0", HOTEL):
		j.loop("playa_camina", true, 1.0)
	j.position = Vector3(-0.25, 0.05, 11.9 - 1.306 * u)
	_mira(j, Vector3(0.02, 0, -1))
	if ambar != null:
		ambar.visible = u > 0.55 and not (u > 0.70 and u < 0.80) and not (u > 1.02 and u < 1.08)
	_fondo("neon", -21.0)
	cine.lamp.light_energy = 0.0
	_dice(HOTEL + 0.6, HOTEL + 4.2, "Mientras tanto, frente al mar...")
	var k: float = _ss(u / 6.0)
	_cam(Vector3(1.10, 0.82, 14.9).lerp(Vector3(1.75, 1.10, 14.3), k), Vector3(-0.30, 4.5, 0.0).lerp(Vector3(-0.30, 4.2, 0.0), k), 60.0, 0.12)
	cine.fade_rect.color.a = maxf(0.0, 1.0 - u / 0.5)

## Entra, y el conserje lo recibe.
func _recepcion(v: float) -> void:
	var j: Rig = gente["playa2"]
	var a := Vector3(-0.75, 0, 3.15)
	var b := Vector3(0.62, 0, -0.42)
	var d: Vector3 = b - a
	var llega: float = d.length() / 1.306
	if v < llega:
		if _once("j0", HOTEL + ENTRA):
			j.loop("playa_camina", true, 1.0)
		j.position = a + d.normalized() * 1.306 * v
		_mira(j, d)
	elif _once("j1", HOTEL + ENTRA + llega):
		j.act("playa_tele", 0.0, true, 14.0)
		j.set_meta("quieto", true)
	if v >= llega and j.doing_t > 30.0 and j.doing == "playa_tele" and v < TELE_ - ENTRA:
		j.doing_t = 30.0
	if _once("campana", HOTEL + ENTRA + 0.25):
		_son("timbre", -12.0)
	if _once("saluda", HOTEL + ENTRA + 0.75):
		gente["conserje"].act("conserje_saluda", 0.0, true, 8.0)
	_voz("conserje1", HOTEL + ENTRA + 1.0, "conserje", 0.0)
	_dice(HOTEL + ENTRA + 1.0, HOTEL + ENTRA + 4.6, "Conserje: \"¡Buenas tardes! ¿Habitación con vista al mar?\"")
	if v < 2.3:
		var k: float = _ss(v / 2.6)
		_cam(Vector3(1.75, 1.72, 3.30).lerp(Vector3(1.55, 1.70, 2.95), k), Vector3(-0.35, 1.28, -1.6), 60.0, 0.12)
	else:
		var k2: float = (v - 2.3) / 2.7
		_cam(Vector3(2.55, 1.70, 0.55).lerp(Vector3(2.40, 1.68, 0.40), k2), Vector3(0.15, 1.42, -1.75), 48.0, 0.12)

## Desde la tele: gira la cabeza, entiende, y se le cae el coco.
func _lo_ve(v: float) -> void:
	var j: Rig = gente["playa2"]
	var donde := Vector3(0.35, 0, 0.15)
	if _once("ve0", HOTEL + VE):
		j.act("playa_tele", 34.0, true, 1.0)
	j.position = donde
	var hacia: Vector3 = (Vector3(-2.75, 0, -2.45) - donde).normalized()
	_mira(j, hacia.rotated(Vector3.UP, PI / 4.0))
	_dice(HOTEL + VE, HOTEL + VE + 2.3, "Tele: \"...te estamos buscando.\"")
	var mano: Transform3D = j.bone("armaR")
	var suelta: float = (150.0 - 34.0) / 60.0
	if v < suelta:
		coco.visible = false
		cae_de = mano
	else:
		j.skel.set_bone_pose_scale(j.skel.find_bone("armaR"), Vector3.ONE * 0.001)
		coco.visible = true
		var w: float = v - suelta
		var p: Vector3 = cae_de.origin - (HO + SALA)
		var y: float = p.y - 4.9 * w * w
		coco.global_basis = cae_de.basis.rotated(Vector3(0.6, 0, 0.8), w * 3.2)
		coco.position = Vector3(p.x - 0.35 * w, maxf(0.09, y), p.z - 0.25 * w)
	if _once("coco", HOTEL + VE + suelta + 0.45):
		_son("coco", -3.0)
	_cam(Vector3(-1.75, 1.78, -1.30).lerp(Vector3(-1.45, 1.72, -1.08), _ss(v / 2.8)), Vector3(0.30, 1.30, 0.15), 44.0, 0.12)
var cae_de: Transform3D

## Se saca los lentes. Se terminaron las vacaciones.
func _decide(v: float) -> void:
	var j: Rig = gente["javier"]
	coco.visible = true
	coco.position = Vector3(0.75, 0.09, 0.62)
	var p := Vector3(0.35, 0, 0.15)
	var hacia := Vector3(-2.75, 0, -2.45) - p
	_fondo("neon", -80.0)
	var sale_: float = SALE - CARA
	if v < sale_:
		j.position = p
		_mira(j, hacia)
		if _once("lentes", HOTEL + CARA):
			j.hold("javier_lentes", true, 1.0)
		_gruñe(HOTEL + CARA + 1.3, "bufido.mp3", -8.0, 0.9)
		_dice(HOTEL + CARA + 2.2, HOTEL + SALE + 0.2, "Javier Simpape: \"Tengo que volver a la ciudad.\"")
		var k: float = _ss(v / 4.4)
		var f: Vector3 = hacia.normalized()
		_cam(p + f * lerpf(1.62, 1.12, k) + Vector3(0.22, lerpf(1.58, 1.62, k), 0.0), p + Vector3(0.0, lerpf(1.46, 1.60, k), 0.0), lerpf(42.0, 36.0, k), 0.10)
	else:
		if _once("se_va", HOTEL + SALE):
			j.stop()
			_son("tension", 0.0)
		_va("javier", Vector3(0.10, 0, -0.35), Vector3(-0.15, 0, 6.0), 1.856, v - sale_, "javier_camina")
		_dice(HOTEL + SALE + 0.35, HOTEL + NEGRO, "Conserje: \"¿Señor? ¿Y la habitación?\"")
		_cam(Vector3(0.62, 0.92, 3.38), Vector3(0.05, 1.30, -0.6), 50.0, 0.12)
	var ido: float = clampf((v + CARA - NEGRO) / 0.12, 0.0, 1.0)
	cine.fade_rect.color.a = ido
	if ido > 0.0:
		cine.sub_lbl.text = ""
	var fin: float = DURA - HOTEL
	var u: float = v + CARA
	cine.cartel_fin(clampf((u - NEGRO - 0.15) / 0.3, 0.0, 1.0) * clampf((fin - 0.25 - u) / 0.7, 0.0, 1.0))

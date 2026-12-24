class_name Inicio
extends Node3D
## La escena con la que empieza la historia: el parlante del gerente, la manzana entre los barrotes, la noche del corte y lo que decide Javier.
## Pasa en el mapa de verdad, con sus lámparas y sus prisioneros. La maneja cine.gd: cuadro() arma cada momento a partir del reloj.
## El sonido son tres pistas largas ya sincronizadas; las hace herramientas/sonidos_inicio.py leyendo de aquí MARCAS y VOCES.

const MARCAS := {"patio": 0.0, "matadero": 3.8, "cartel": 6.85, "jaulas": 8.45, "manzana": 10.4, "gesto": 12.93, "mano": 14.35, "pecho": 17.7,
	"pasillo": 20.9, "corte": 22.9, "rojo": 24.2, "puerta": 27.1, "ataque": 32.0, "nada": 32.25, "javier": 33.0, "titulo": 36.9, "ojos": 39.5, "fin": 39.5}
## grabación de audio/voces, desde qué segundo, hasta cuál, cuándo suena y cómo se oye
const VOCES := [["1", 3.05, 11.28, 1.30, "gerente"], ["2", 10.10, 20.10, 10.60, "preso"], ["17", 0.0, 2.15, 21.15, "seguridad"],
	["17", 5.62, 10.60, 24.25, "seguridad"], ["17", 10.70, 13.45, 29.35, "seguridad"], ["12", 2.50, 5.25, 33.50, "javier"]]
## cuánto abre la boca Javier en cada trigésimo de segundo (lo escribe el mismo guion de Python)
const BOCA := "2245699999867887786677788866655644442002599679999988768896777688765799666887677676"
const TEXTOS := [[1.2, 3.85, "Alonso Menz: \"Desde la Gran Fiebre, los humanos son ganado...\""], [3.85, 6.9, "Alonso Menz: \"...y nosotros, los cerdos, somos dueños de la cadena.\""],
	[6.95, 9.9, "Alonso Menz: \"Producción récord este mes. ¡Carne para todos!\""],
	[10.5, 13.45, "Kimey Pinto: \"Hoy un cerdo con delantal...\""], [13.45, 17.55, "Kimey Pinto: \"...me pasó una manzana entre los barrotes.\""], [17.65, 20.8, "Kimey Pinto: \"Tenía el número 47.\""],
	[21.1, 23.5, "Benjamín Pérez: \"00:12. Se corta la energía.\""], [24.25, 26.75, "Benjamín Pérez: \"00:20. El capataz me ordena sellar todo...\""],
	[26.75, 29.3, "Benjamín Pérez: \"...y no abrirle a nadie. Ni siquiera a los nuestros.\""], [29.35, 31.5, "Benjamín Pérez: \"00:22. Golpean la puerta.\""], [31.55, 32.4, "Benjamín Pérez: \"No abro.\""],
	[33.45, 36.7, "Javier Simpape: \"Voy a abrir las jaulas o voy a morir intentándolo.\""]]
const ORDEN := ["patio", "matadero", "cartel", "jaulas", "manzana", "mano", "pecho", "pasillo", "rojo", "puerta", "nada", "javier", "titulo"]
const GENTE := ["cerdo", "vendedor", "oficinista"]      # los que no andan por el mapa: hay que leerlos
const PISTAS := {"voces": "Voces", "musica": "Musica", "efectos": "Efectos"}
const DIR := "res://audio/inicio/"
const PULSO := 1.15                        # lo que tarda cada vuelta de la luz roja
const DA := 196.0 / 60.0                   # en qué segundo del gesto cambia de mano la manzana (herramientas/blender/inicio.py)
const VIDRIOS := ["luz_blanca", "luz_lampara", "luz_fria", "luz_globo", "luz_farol", "luz_ventana"]
const KIMEY := Vector3(25.0, 0.0, 10.19)   # en su jaula, pegado a los barrotes del sur
const JAVIER := Vector3(25.0, 0.0, 11.21)  # del otro lado
const PUERTA := Vector3(28.40, 0.0, 6.5)   # el que se quedó afuera; la cámara es la mirilla

var cine: Node
var main: Node
var t: float = 0.0
var gente: Dictionary = {}                 # nombre: Rig
var preso: Rig                             # el de la jaula del medio
var presos: Array = []                     # [Rig, transform, a quién miraba]
var manzana: Node3D
var roja: OmniLight3D
var clave: OmniLight3D
var mirilla: Node3D
var ojos: Node3D                           # para que alguien mire a la cámara
var pistas: Array = []
var aire: Dictionary = {}
var vidrios: Array = []                    # [material, su color]
var titulo: Control
var ficha: Label
var momento: String = ""
var _armada: bool = false

# ---------------------------------------------------------------- carga y armado
## Va leyendo en otros hilos lo que el mapa no usa. Se llama al abrir la elección de dificultad.
static func adelanta() -> void:
	Rig.warm(GENTE)
	for n in PISTAS:
		var p: String = DIR + n + ".ogg"
		if not ResourceLoader.has_cached(p) and ResourceLoader.load_threaded_get_status(p) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			ResourceLoader.load_threaded_request(p)

static func leida() -> bool:
	for n in PISTAS:
		if ResourceLoader.load_threaded_get_status(DIR + n + ".ogg") == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return false
	return Rig.leidos()

func _init(c: Node) -> void:
	cine = c
	main = c.main
	adelanta()

func lista() -> bool:
	if not _armada and leida():
		_armada = true
		_arma()
	return _armada

func _persona(n: String, tipo: String) -> Rig:
	var r: Rig = Figure.build(tipo)
	r.auto = true
	r.visible = false
	add_child(r)
	gente[n] = r
	return r

func _arma() -> void:
	var javier: Rig = _persona("javier", "cerdo")
	Coop.en_mano(main.player.cleaver, javier, "cuchilla").name = "cuchilla"
	Coop.en_mano(main.player.cleaver, _persona("carnicero", "vendedor"), "cuchilla")
	_persona("capataz", "jefe")
	_persona("afuera", "oficinista")
	_persona("guardia", "traje")
	for q in [["r1", "club"], ["r2", "navaja"], ["r3", "mazo"], ["r4", "basic"], ["r5", "corredor"]]:
		_persona(q[0], q[1])
	manzana = Est.trozo("comida", "manzana")
	manzana.visible = false
	manzana.scale = Vector3.ONE * 0.52                   # la del piso es más grande para que se vea
	add_child(manzana)
	roja = _luz(Color(1.0, 0.09, 0.04), 13.0)
	clave = _luz(Color(0.62, 0.78, 1.0), 4.0)
	_arma_mirilla()
	ojos = Node3D.new()
	add_child(ojos)
	# el aire: adentro, en el patio y sin luz
	aire["dentro"] = main.env.duplicate()
	aire["patio"] = main.env.duplicate()
	aire.patio.ambient_light_color = Color(0.40, 0.47, 0.62)
	aire.patio.ambient_light_energy = 0.55
	aire.patio.fog_light_color = Color(0.044, 0.05, 0.064)
	aire["negro"] = main.env.duplicate()
	aire.negro.background_energy_multiplier = 0.10
	for n in VIDRIOS:
		var m: Material = Est.mat(n)
		if m is BaseMaterial3D:
			vidrios.append([m, m.albedo_color])
	# los que andan por el mapa no salen, y lo que se recoge tampoco
	main.gente_oculta = true
	for e in main.enemies:
		if e.model != null:
			e.model.visible = false
	main.salas.recogibles(false)
	for p in main.prisoners:
		var r: Rig = p.node
		if r.position.x < 30.0 and r.position.z > 8.0 and r.position.z < 12.0:
			presos.append([r, r.transform, r.look])
			if absf(r.position.x - 25.0) < 0.5:
				preso = r
	_arma_titulo()

func suena() -> void:
	for n in PISTAS:
		var s: AudioStream = ResourceLoader.load_threaded_get(DIR + n + ".ogg") if ResourceLoader.load_threaded_get_status(DIR + n + ".ogg") == ResourceLoader.THREAD_LOAD_LOADED else load(DIR + n + ".ogg")
		pistas.append(cine.play_sound(s, 0.0, false, 1.0, PISTAS[n]))

func _luz(c: Color, alcance: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = c
	l.omni_range = alcance
	l.light_energy = 0.0
	add_child(l)
	return l

## La puerta de seguridad vista desde adentro: una plancha con una ranura para mirar.
func _arma_mirilla() -> void:
	mirilla = Node3D.new()
	mirilla.visible = false
	add_child(mirilla)
	var m: Material = Est.mat("s_negro")
	var a := Vector2(0.150, 0.056)               # media ranura
	for q in [[Vector3(0, 0.30 + a.y, 0), Vector3(2.4, 0.60, 0.03)], [Vector3(0, -0.30 - a.y, 0), Vector3(2.4, 0.60, 0.03)],
			[Vector3(-0.60 - a.x, 0, 0), Vector3(1.20, a.y * 2.0, 0.03)], [Vector3(0.60 + a.x, 0, 0), Vector3(1.20, a.y * 2.0, 0.03)],
			[Vector3(-0.052, 0, 0), Vector3(0.007, a.y * 2.0, 0.008)], [Vector3(0.052, 0, 0), Vector3(0.007, a.y * 2.0, 0.008)]]:
		Figure.box(mirilla, q[1], q[0], m)

func _arma_titulo() -> void:
	ficha = Ui.contorno(Ui.texto(cine.ui, "", 19, Ui.HUESO, "maquina"), 5)
	titulo = Control.new()
	titulo.set_anchors_preset(Control.PRESET_FULL_RECT)
	titulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	titulo.visible = false
	cine.ui.add_child(titulo)
	var vb: VBoxContainer = Ui.pila(titulo, -42)
	vb.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	vb.grow_horizontal = Control.GROW_DIRECTION_BOTH
	vb.grow_vertical = Control.GROW_DIRECTION_BOTH
	Ui.contorno(Ui.texto(vb, "CARNE DE", 60, Ui.HUESO, "titulo", HORIZONTAL_ALIGNMENT_CENTER), 8)
	Ui.contorno(Ui.texto(vb, "CORRAL", 176, Color(0.80, 0.09, 0.06), "titulo", HORIZONTAL_ALIGNMENT_CENTER), 14)

# ---------------------------------------------------------------- terminar
## Deja todo como estaba para que empiece el juego.
func quita() -> void:
	cine.light_k = 1.0
	for v in vidrios:
		v[0].albedo_color = v[1]
	for q in presos:
		var r: Rig = q[0]
		r.stop()
		r.transform = q[1]
		r.look = q[2]
		r.visible = true
	if _armada:
		main.gente_oculta = false
		main.salas.recogibles(true)
	for p in pistas:
		if is_instance_valid(p):
			var tw: Tween = p.create_tween()
			tw.tween_property(p, "volume_db", -60.0, 0.35 if t < MARCAS.titulo else 1.4)
			tw.tween_callback(p.queue_free)
	if titulo != null:
		titulo.queue_free()
		ficha.queue_free()
	for n in find_children("*", "BoneAttachment3D", true, false):
		Coop.borra(n)
	Rig.olvida(["vendedor", "oficinista"])
	queue_free()

# ---------------------------------------------------------------- ayudas
static func _ss(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)

static func _entre(a: float, b: float, x: float) -> float:
	return clampf((x - a) / (b - a), 0.0, 1.0)

static func _mira(r: Node3D, d: Vector3) -> void:
	r.rotation.y = atan2(-d.x, -d.z)

func _pon(k: String, p: Vector3, hacia: Vector3) -> Rig:
	var r: Rig = gente[k]
	if not r.visible or r.position.distance_to(p) > 0.8:      # recién aparece: que ya venga en su pose
		r._skip = 0
	r.visible = true
	r.position = p
	_mira(r, hacia - p)
	return r

func _hace(k: String, p: Vector3, hacia: Vector3, gesto: String, desde: float = 0.0) -> Rig:
	var r: Rig = _pon(k, p, hacia)
	if r.doing != gesto:
		r.loop(gesto, true, 1.0)
		r.doing_t = desde
	return r

## Camina o corre en línea recta desde `a` hacia `b`; con u negativo todavía no salió.
func _va(k: String, a: Vector3, b: Vector3, vel: float, u: float, marcha: String = "") -> float:
	var r: Rig = gente[k]
	var d: Vector3 = b - a
	var hecho: float = clampf(vel * u, 0.0, d.length())
	r.gait = marcha
	r.position = a + d.normalized() * hecho
	_mira(r, d)
	if not r.visible or r._last.distance_to(r.global_position) > 1.0:      # recién aparece: que ya venga corriendo
		r.visible = true
		r._skip = 0
		r._last = r.global_position
		r._v = Vector2(0, vel)
	return hecho / d.length()

func _solo(quienes: Array) -> void:
	for k in gente:
		if not k in quienes:
			gente[k].visible = false

## La luz de emergencia: se enciende de golpe, aguanta y se apaga de a poco.
static func pulso(x: float) -> float:
	if x < MARCAS.rojo:
		return 0.0
	var u: float = fposmod(x - MARCAS.rojo, PULSO) / PULSO
	return smoothstep(0.0, 0.10, u) * (1.0 - smoothstep(0.38, 0.68, u))

## Cuánta corriente llega a las lámparas.
static func corriente(x: float) -> float:
	var c: float = MARCAS.corte
	if x >= c:
		return 0.0
	if x > c - 0.42 and x < c - 0.32:
		return 0.18
	if x > c - 0.14 and x < c - 0.07:
		return 0.45
	if x > 20.32 and x < 20.40:                       # un aviso, todavía en las celdas
		return 0.55
	return 1.0

func _luces(k: float) -> void:
	cine.light_k = 1.30 * k
	for v in vidrios:
		v[0].albedo_color = Color(v[1].r * k, v[1].g * k, v[1].b * k, v[1].a)

# ---------------------------------------------------------------- cada cuadro
func cuadro(ahora: float, _delta: float) -> void:
	t = ahora
	var i: int = ORDEN.find(momento) + 1
	while i < ORDEN.size() and t >= MARCAS[ORDEN[i]]:      # de a uno, aunque el equipo se haya trabado y toque saltarse alguno
		momento = ORDEN[i]
		_empieza()
		i += 1
	for p in pistas:                                      # si el equipo se trabó, el sonido se vuelve a juntar con la imagen
		if is_instance_valid(p) and p.playing and absf(p.get_playback_position() - t) > 0.18 and t < p.stream.get_length() - 0.3:
			p.seek(t)
	_luces(corriente(t))
	cine.sub_lbl.text = ""
	for q in TEXTOS:
		if t >= q[0] and t < q[1]:
			cine.sub_lbl.text = q[2]
	cine.fade_rect.color.a = 0.0
	ficha.text = ""
	cine.lamp.light_energy = 0.0
	roja.light_energy = 0.0
	clave.light_energy = 0.0
	call("_" + momento)
	ojos.global_position = cine.cam.global_position - Vector3(0, 1.45, 0)      # los personajes miran a la altura de la cara

## Lo que se acomoda una sola vez al pasar de un momento a otro.
func _empieza() -> void:
	cine.cam.environment = aire["patio" if momento == "patio" else ("dentro" if t < MARCAS.corte else "negro")]
	mirilla.visible = momento in ["puerta", "nada"]
	manzana.visible = momento in ["manzana", "mano"]
	for k in gente:
		gente[k].alert = false
		gente[k].look = null
	match momento:
		"patio", "cartel", "titulo":
			_solo([])
		"matadero":
			_solo(["carnicero", "javier", "capataz"])
		"jaulas":
			_solo([])
			for q in presos:
				q[0].look = ojos
		"manzana":
			_solo(["javier"])
			gente.javier.stop()
			gente.javier.skel.get_node("cuchilla").visible = false
			for q in presos:
				q[0].look = null
			preso.position = KIMEY
			_mira(preso, JAVIER - KIMEY)
		"pasillo":
			_solo(["guardia"])
			for q in presos:
				q[0].stop()
		"rojo":
			_solo([])
		"puerta":
			_solo(["afuera"])
		"javier":
			_solo(["javier"])
			gente.javier.skel.get_node("cuchilla").visible = true
			gente.javier.stop()

func _camara(p: Vector3, l: Vector3, fov: float, mano: float = 0.4, giro: float = 0.0) -> void:
	var a := Vector3(sin(t * 1.7) + 0.5 * sin(t * 3.9 + 1.0), sin(t * 2.3 + 2.0) + 0.5 * sin(t * 5.1), 0.6 * sin(t * 1.1 + 0.5)) * 0.010 * mano
	var b := Vector3(sin(t * 2.1 + 0.7) + 0.6 * sin(t * 4.7), sin(t * 2.9) + 0.6 * sin(t * 6.3 + 2.0), 0.0) * 0.018 * mano
	cine._camera(p + a, l + b, fov, 0.0, giro)

## La bocina de la fachada, y de ahí al patio entero.
func _patio() -> void:
	var k: float = _ss(_entre(0.75, 4.1, t))
	cine.fade_rect.color.a = 1.0 - _ss(t / 0.8)
	_camara(Vector3(12.55, 3.55, 22.3).lerp(Vector3(14.9, 2.2, 32.6), k), Vector3(11.42, 4.02, 20.3).lerp(Vector3(14.7, 3.25, 20.0), minf(1.0, k * 1.5)), lerpf(34.0, 62.0, k), 0.5)
	var texto: String = "Carnicería La Matanza S.A.\nTurno de noche, 23:48"
	ficha.text = texto.substr(0, int(maxf(0.0, t - 0.9) * 34.0))
	var vp: Vector2 = cine.get_viewport().get_visible_rect().size
	ficha.position = Vector2(vp.x * 0.055, vp.y * 0.13 + 10.0)

## Los cerdos trabajan; el capataz mira.
func _matadero() -> void:
	var u: float = t - MARCAS.matadero
	_hace("carnicero", Vector3(24.75, 0, 1.92), Vector3(24.75, 0, 5.0), "civil_pica", 0.0)
	_hace("javier", Vector3(26.55, 0, 1.92), Vector3(26.55, 0, 5.0), "civil_pica", 48.0)
	_pon("capataz", Vector3(28.55, 0, 3.75), Vector3(25.0, 0, 2.4))
	_camara(Vector3(22.75 + 0.14 * u, 1.36, 4.35), Vector3(25.9 + 0.05 * u, 1.22, 2.3), 52.0, 0.6)

func _cartel() -> void:
	var u: float = t - MARCAS.cartel
	_camara(Vector3(28.30 - 0.10 * u, 1.50, 7.30 - 0.32 * u), Vector3(27.82, 1.555, 5.5), 38.0, 0.5)

## «Carne para todos»: los que esperan.
func _jaulas() -> void:
	var u: float = t - MARCAS.jaulas
	for q in presos:
		_mira(q[0], Vector3(24.4 + u, 0, 11.6) - q[0].position)
	_camara(Vector3(23.75 + 0.95 * u, 1.36, 11.62), Vector3(24.35 + 0.90 * u, 1.33, 9.9), 54.0, 0.7)

## Desde el fondo de la jaula: un cerdo se acerca.
func _manzana() -> void:
	var u: float = t - MARCAS.manzana
	_ofrecen()
	_camara(Vector3(25.44 - 0.03 * u, 1.62, 9.38 + 0.02 * u), Vector3(24.98, 1.40, 11.2), 50.0, 0.7)

func _mano() -> void:
	var u: float = t - MARCAS.mano
	_ofrecen()
	_camara(Vector3(26.30 - 0.05 * u, 1.42, 11.32 - 0.03 * u), Vector3(25.02, 1.30 + 0.02 * u, 10.70), 36.0, 0.5)

func _ofrecen() -> void:
	var j: Rig = gente.javier
	var g: float = t - MARCAS.gesto
	if g < 0.0:                                          # llega por el costado de la jaula y se da vuelta
		var k: float = _va("javier", Vector3(22.7, 0, JAVIER.z), JAVIER, 1.18, t - MARCAS.manzana, "")
		if k >= 1.0:
			j.rotation.y = lerp_angle(atan2(-1.0, 0.0), 0.0, _ss(_entre(MARCAS.manzana + 1.95, MARCAS.gesto, t)))
	else:
		j.visible = true
		j.position = JAVIER
		j.rotation.y = 0.0
		if cine.once("ofrece", MARCAS.gesto):
			j.hold("cerdo_ofrece", true, 12.0)
			preso.hold("preso_toma", true, 12.0)
		for r in [j, preso]:
			if r.doing != "":
				r.doing_t = minf(g * 60.0, r.dur(r.doing))
	var a: Transform3D = j.bone("armaR")
	var b: Transform3D = preso.bone("armaR")
	manzana.global_position = a.origin.lerp(b.origin, _ss(_entre(DA - 0.05, DA + 0.08, g))) - Vector3(0, 0.045, 0)
	manzana.visible = g < 5.2

## Lo que él ve: el pecho, el nombre, la cara.
func _pecho() -> void:
	var u: float = t - MARCAS.pecho
	var j: Rig = gente.javier
	preso.visible = false
	j.visible = true
	j.position = JAVIER
	j.rotation.y = 0.0
	j.stop()
	j.look = ojos
	var k: float = _ss(_entre(1.25, 2.35, u))
	_camara(Vector3(25.0725, 1.50 + 0.04 * k, 10.50), Vector3(25.02, lerpf(1.215, 1.69, k), 11.16), lerpf(32.0, 42.0, k), 0.4)      # entre dos barrotes

func _pasillo() -> void:
	preso.visible = true
	var u: float = t - MARCAS.pasillo
	if t < MARCAS.corte:
		_va("guardia", Vector3(9.6, 0, 6.25), Vector3(25.0, 0, 6.4), 1.25, u, "")
	elif cine.once("negro", MARCAS.corte):
		cine.cam.environment = aire.negro
		aire.negro.ambient_light_energy = 0.0
	_camara(Vector3(5.1 + 0.16 * u, 1.55, 6.62), Vector3(26.0, 1.18, 6.45), 44.0, 0.6)

## Los que se soltaron, a la carrera.
func _rojo() -> void:
	var p: float = pulso(t)
	var u: float = t - MARCAS.rojo
	roja.position = Vector3(9.5, 2.35, 6.5)
	roja.light_energy = 5.0 * p
	aire.negro.ambient_light_color = Color(1.0, 0.16, 0.10)
	aire.negro.ambient_light_energy = 0.012 + 0.11 * p
	for q in [["r1", 6.9, 6.0, "garrote_caminar"], ["r4", 5.6, 7.0, ""], ["r2", 4.9, 6.35, "cuchillo_correr"], ["r5", 3.6, 5.9, "cuchillo_correr"], ["r3", 2.8, 6.75, ""]]:
		_va(q[0], Vector3(q[1], 0, q[2]), Vector3(29.0, 0, q[2]), 4.3, u, q[3])
	_camara(Vector3(17.6, 0.60, 7.12), Vector3(10.0, 1.28, 6.35), 60.0, 1.4)

## La puerta de Benjamín Pérez. Solo se mueven cuando no hay luz.
func _puerta() -> void:
	var p: float = pulso(t)
	var u: float = t - MARCAS.puerta
	if t < MARCAS.ataque:
		_hace("afuera", PUERTA, PUERTA + Vector3(1, 0, 0), "civil_golpea")
	var v: int = int(floor((t - MARCAS.rojo) / PULSO + 0.12))         # en qué vuelta de la luz vamos
	var filas: Array = {4: [["r1", 20.6, 6.0], ["r3", 21.6, 7.1]], 5: [["r1", 23.9, 5.95], ["r3", 24.7, 7.15], ["r4", 23.2, 6.6]],
		6: [["r1", 27.35, 5.98], ["r3", 27.55, 7.05], ["r4", 26.6, 6.45], ["r2", 26.0, 6.9]]}.get(v, [])
	for k in ["r1", "r2", "r3", "r4", "r5"]:
		gente[k].visible = false
	for q in filas:
		var r: Rig = _pon(q[0], Vector3(q[1], 0, q[2]), Vector3(29.0, 0, 6.5))
		r.gait = ""
		r.alert = v >= 6
	if t >= MARCAS.ataque:
		gente.afuera.visible = false
	roja.position = Vector3(25.6, 2.4, 6.5)
	roja.light_energy = 4.2 * p if t < MARCAS.ataque else 0.0
	clave.position = Vector3(29.0, 1.95, 6.9)
	clave.light_energy = (0.42 + 0.05 * sin(t * 31.0) * sin(t * 13.0)) * (1.0 if t < MARCAS.ataque else 0.0)
	aire.negro.ambient_light_energy = 0.010 + 0.085 * (p if t < MARCAS.ataque else 0.0)
	var golpe: float = 0.0
	for q in [7, 20, 33, 46, 106, 113]:                             # la puerta tiembla con cada puño
		var d: float = fposmod(u, 2.0) - q / 60.0
		if d >= 0.0 and d < 0.16 and t < MARCAS.ataque:
			golpe = maxf(golpe, 1.0 - d / 0.16)
	if t >= MARCAS.ataque:
		golpe = 2.2 * (1.0 - _entre(MARCAS.ataque, MARCAS.nada, t))
	_mirilla(Vector3(29.14, 1.60, 6.5), Vector3(26.0, 1.44, 6.5), golpe)

func _mirilla(p: Vector3, l: Vector3, golpe: float) -> void:
	_camara(p, l, 58.0, 0.5)
	mirilla.global_transform = cine.cam.global_transform.translated_local(Vector3(0.004 * golpe * sin(t * 90.0), 0.004 * golpe * sin(t * 71.0), -0.135))

## Queda uno, mirando para adentro.
func _nada() -> void:
	var p: float = pulso(t)
	var r: Rig = _pon("r5", Vector3(28.46, 0, 6.49), Vector3(29.5, 0, 6.5))
	r.gait = ""
	r.look = ojos
	roja.position = Vector3(27.4, 2.3, 7.3)
	roja.light_energy = 3.0 * p
	clave.position = Vector3(29.05, 1.86, 6.8)
	clave.light_energy = 0.55 * p
	aire.negro.ambient_light_energy = 0.01 + 0.06 * p
	var h: Vector3 = r.head()
	_mirilla(Vector3(29.14, h.y + 0.01, 6.5), h, 0.0)

## Javier, a oscuras, en su puesto. Desde acá lo maneja el jugador.
func _javier() -> void:
	var u: float = t - MARCAS.javier
	var a: Vector3 = main.player.global_position
	a.y = 0.0
	var j: Rig = _pon("javier", a, a + Vector3(1, 0, 0))
	if j.doing != "cerdo_decide":
		j.hold("cerdo_decide", true, 1.0)
	var i: int = int((t - VOCES[5][3]) * 30.0)
	j.boca = int(BOCA[i]) / 9.0 if i >= 0 and i < BOCA.length() else 0.0
	var p: float = pulso(t)
	roja.position = a + Vector3(-1.5, 2.2, -1.3)
	roja.light_energy = 3.4 * p
	clave.position = a + Vector3(1.05, 1.95, 1.15)
	clave.light_energy = 0.50 * _ss(u / 0.7)
	aire.negro.ambient_light_energy = 0.012 + 0.05 * p
	_camara(a + Vector3(1.10 - 0.055 * u, 1.62, 0.34 - 0.03 * u), a + Vector3(0, 1.62, 0.02), 38.0, 0.5)
	cine.fade_rect.color.a = _entre(MARCAS.titulo - 0.12, MARCAS.titulo, t)

func _titulo() -> void:
	var u: float = t - MARCAS.titulo
	cine.fade_rect.color.a = 1.0
	titulo.visible = true
	titulo.pivot_offset = titulo.size / 2.0
	var s: float = 1.0 + 0.10 * exp(-u * 16.0) + 0.012 * u
	titulo.scale = Vector2(s, s)
	titulo.position = Vector2(sin(u * 97.0), sin(u * 83.0)) * 9.0 * exp(-u * 7.0)
	titulo.modulate.a = 1.0 - _ss(_entre(MARCAS.ojos - 0.55, MARCAS.ojos - 0.05, t))

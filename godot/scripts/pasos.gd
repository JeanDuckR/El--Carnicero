class_name Pasos
extends Node3D
## Lo que se oye sin que nadie lo pida: los pasos de cada uno, el corazón cuando queda poca vida y la fábrica, que nunca está callada.
## Los sonidos salen de herramientas/sonidos_pasos.py y el fondo de cada lugar, de herramientas/sonidos_fondo.py.

const VERSIONES := {"paso": 4, "paso_patio": 4, "paso_madera": 3, "paso_agua": 3,
	"paso_hielo": 3, "paso_carbon": 3, "paso_zombi": 3, "paso_sangre": 3, "paso_oro": 2, "paso_neon": 2, "paso_fantasma": 2}
const FABRICA := ["amb_goteo", "amb_golpe", "amb_cadena", "amb_crujido", "amb_vapor", "amb_arrastre"]
const PATIO := ["amb_golpe", "amb_cadena", "amb_crujido"]
const SUELTOS := ["latido", "cae", "linterna", "saca_filo", "saca_fuego", "saca_palo"]
const FUEGO := ["pistola", "escopeta", "ballesta"]
const PESADOS := ["jefe", "mazo", "club", "lider"]
const SIN_PIES := ["skibidi"]
const OYE := 15.0                # hasta dónde se oyen los pasos de otros
const ZANCADA := 1.15            # metros entre un paso y el siguiente
const POCA := 0.30               # con menos de esta parte de la vida late el corazón
## Cuánto eco hace cada lugar: [cuánto se oye, tamaño, cuánto lo apagan las cosas].
const ECO := {"nave": [0.15, 0.66, 0.45], "sotano": [0.21, 0.76, 0.30], "tablas": [0.08, 0.40, 0.75], "atico": [0.13, 0.64, 0.60], "patio": [0.045, 0.85, 0.55], "arena": [0.14, 0.78, 0.45]}
## El fondo de cada lugar y a cuántos dB va: el extractor, las calderas, el aire acondicionado, el viento en las tejas, los grillos, la lata.
const FONDO := {"nave": -6.0, "sotano": -6.0, "tablas": -8.0, "atico": -5.0, "patio": -6.0, "arena": -9.0}

var main: Node
var voces: Array = []            # para los pasos de los demás; si están todas ocupadas, ese paso no se oye
var lleva: Dictionary = {}       # quién -> metros desde su último paso
var _cual: Dictionary = {}       # la última versión que sonó de cada uno: no se repite dos veces seguidas
var _t: float = 0.0
var _late: float = 0.0
var _amb: float = 14.0
var _amb_ult: String = ""
var aire: Dictionary = {}        # lugar -> [quien lo toca, cuánto suena de 0 a 1]

func setup(m: Node) -> void:
	main = m
	for k in VERSIONES:
		for i in range(VERSIONES[k]):
			main._stream("res://audio/sfx/%s%d.wav" % [k, i + 1])
	for k in FABRICA + SUELTOS:
		main._stream("res://audio/sfx/%s.wav" % k)
	for k in Sonidos.todos():
		main._stream(k)
	for i in range(8):
		var p := AudioStreamPlayer3D.new()
		p.bus = "Sala"
		p.unit_size = 3.2
		p.max_distance = OYE + 4.0
		add_child(p)
		voces.append(p)
	for k in FONDO:
		var a := AudioStreamPlayer.new()
		a.stream = main._stream("res://audio/sfx/fondo_%s.wav" % k)
		a.bus = "Efectos"            # sin eco: ya lo trae
		add_child(a)
		aire[k] = [a, 0.0]

func _uno(k: String) -> AudioStream:
	var n: int = VERSIONES[k]
	var i: int = (int(_cual.get(k, 0)) + randi_range(1, maxi(1, n - 1))) % n
	_cual[k] = i
	return main._stream("res://audio/sfx/%s%d.wav" % [k, i + 1])

func suelo(p: Vector3) -> String:
	if main.endless.on:
		return "paso"
	var agua: Array = main.W.flood
	if main.story.drain < 1.0 and p.x > agua[0] and p.x < agua[0] + agua[2] and p.z > agua[1] and p.z < agua[1] + agua[3]:
		return "paso_agua"
	if p.x > 115.0 or (p.x > 60.0 and p.x < 101.0):          # el ático y la gerencia tienen piso de tablas
		return "paso_madera"
	return "paso_patio" if p.z > 20.6 and p.x < 30.0 else "paso"

## Un paso del jugador. La piel que lleva puesta suma lo suyo: el hielo cruje, el oro tintinea.
func mio(corre: bool, agachado: bool) -> void:
	var db: float = -25.0 if agachado else (-11.0 if corre else -16.0)
	main._canta(_uno(suelo(main.player.global_position)), db, randf_range(0.94, 1.05))
	var piel: String = "paso_" + str(main.endless.save.skin)
	if VERSIONES.has(piel):
		main._canta(_uno(piel), db - 5.0, randf_range(0.92, 1.08))

func cae(fuerte: float) -> void:
	main.sfx("cae", lerpf(-16.0, -7.0, fuerte), randf_range(0.94, 1.04))

func saca(arma: String) -> void:
	main.sfx("saca_fuego" if arma in FUEGO else ("saca_palo" if arma == "mazo" or arma.begins_with("b_") or arma.begins_with("v_") else "saca_filo"), -13.0, randf_range(0.95, 1.05))

func _physics_process(delta: float) -> void:
	_t += delta
	if _t < 0.05:
		return
	var dt: float = _t
	_t = 0.0
	var at: Vector3 = main.player.global_position
	_aire(at, dt)
	if main.cine.active or main.won:
		return
	for e in main.enemies:
		if not e.dead and e.visible and not e.kind in SIN_PIES:
			_otro(e, e.model.vel, at, dt, 0.78 if e.kind in PESADOS else 1.0, "")
	if main.coop != null:
		for c in main.coop.presentes():
			if c.visible and not c.dead:
				_otro(c, c.velocity, at, dt, 1.0, str(c.look.get("skin", "")))
	_corazon(dt)
	_fabrica(dt, at)
	_eco(at, dt)

func _lugar(p: Vector3) -> String:
	if main.endless.on:
		return "arena"
	if p.x > 115.0:
		return "atico"
	if p.x > 60.0:
		return "tablas"
	if p.x > 38.0:
		return "sotano"
	return "patio" if p.z > 20.6 else "nave"

## El fondo se funde al pasar de un lugar a otro y se corre a un lado si te persiguen. Las escenas y el rincón traen el suyo.
func _aire(at: Vector3, dt: float) -> void:
	var aqui: String = _lugar(at) if main.started and not main.cine.active and main.musica.cual() in ["explorar", "persecucion"] else ""
	for k in FONDO:
		var a: Array = aire[k]
		a[1] = move_toward(a[1], (0.5 if main.musica.persigue > 0.0 else 1.0) if k == aqui else 0.0, dt * 0.7)
		if a[1] > 0.003:
			a[0].volume_db = FONDO[k] + linear_to_db(a[1])
			if not a[0].playing:
				a[0].play(randf() * 20.0)
		elif a[0].playing:
			a[0].stop()

## El eco cambia de a poco al pasar de un lugar a otro.
func _eco(at: Vector3, dt: float) -> void:
	var r: AudioEffectReverb = AudioServer.get_bus_effect(AudioServer.get_bus_index("Sala"), 0)
	var q: Array = ECO[_lugar(at)]
	var k: float = minf(1.0, dt * 3.0)
	r.wet = lerpf(r.wet, q[0], k)
	r.room_size = lerpf(r.room_size, q[1], k)
	r.damping = lerpf(r.damping, q[2], k)

func _otro(quien: Node3D, vel: Vector3, at: Vector3, dt: float, tono: float, piel: String) -> void:
	var v: float = Vector2(vel.x, vel.z).length()
	var id: int = quien.get_instance_id()
	if v < 0.5 or v > 14.0 or quien.global_position.distance_squared_to(at) > OYE * OYE:
		lleva.erase(id)
		return
	var m: float = float(lleva.get(id, ZANCADA * 0.6)) + v * dt
	if m >= ZANCADA:
		m = fmod(m, ZANCADA)
		_pisa(quien.global_position, suelo(quien.global_position), -4.0 if tono < 1.0 else -7.0, tono)
		if VERSIONES.has("paso_" + piel):
			_pisa(quien.global_position, "paso_" + piel, -12.0, 1.0)
	lleva[id] = m

func _pisa(p: Vector3, k: String, db: float, tono: float) -> void:
	for a in voces:
		if not a.playing:
			a.stream = _uno(k)
			a.global_position = p
			a.volume_db = db
			a.pitch_scale = tono * randf_range(0.93, 1.07)
			a.play()
			return

func _corazon(dt: float) -> void:
	var p = main.player
	var f: float = p.hp / maxf(p.mhp, 1.0)
	if p.dead or f >= POCA:
		_late = 0.0
		return
	_late -= dt
	if _late <= 0.0:
		_late = lerpf(0.60, 1.05, f / POCA)
		main.sfx("latido", lerpf(-3.0, -11.0, f / POCA))
		Mando.vibra(0.22, 0.0, 0.07)

## Cada tanto, algo suena lejos. Con alguien persiguiéndote no hace falta.
func _fabrica(dt: float, at: Vector3) -> void:
	if main.endless.on or main.selftest or not main.started or main.gallery.in_room or not main.jugando() or main.musica.persigue > 0.0:
		return
	_amb -= dt
	if _amb > 0.0:
		return
	_amb = randf_range(13.0, 34.0)
	var l: Array = (PATIO if main.amb_k > 0.5 else FABRICA).filter(func(k): return k != _amb_ult)
	_amb_ult = l.pick_random()
	var a: float = randf() * TAU
	var lejos: Vector3 = at + Vector3(cos(a) * randf_range(8.0, 15.0), 2.4, sin(a) * randf_range(8.0, 15.0))
	if randf() < 0.10:                       # un grito, muy lejos
		main._canta3d(main._stream("res://audio/sfx/grito.mp3"), lejos, -17.0, 6.0, 0.72)
	else:
		main._canta3d(main._stream("res://audio/sfx/%s.wav" % _amb_ult), lejos, randf_range(-13.0, -8.0), 6.0, randf_range(0.88, 1.06))

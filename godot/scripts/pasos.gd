class_name Pasos
extends Node3D
## Lo que se oye sin que nadie lo pida: los pasos de cada uno, el corazón cuando queda poca vida y la fábrica, que nunca está callada.
## Los sonidos salen de herramientas/sonidos_pasos.py.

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

var main: Node
var voces: Array = []            # para los pasos de los demás; si están todas ocupadas, ese paso no se oye
var lleva: Dictionary = {}       # quién -> metros desde su último paso
var _cual: Dictionary = {}       # la última versión que sonó de cada uno: no se repite dos veces seguidas
var _t: float = 0.0
var _late: float = 0.0
var _amb: float = 14.0
var _amb_ult: String = ""

func setup(m: Node) -> void:
	main = m
	for k in VERSIONES:
		for i in range(VERSIONES[k]):
			main._stream("res://audio/sfx/%s%d.wav" % [k, i + 1])
	for k in FABRICA + SUELTOS:
		main._stream("res://audio/sfx/%s.wav" % k)
	for i in range(8):
		var p := AudioStreamPlayer3D.new()
		p.bus = "Efectos"
		p.unit_size = 3.2
		p.max_distance = OYE + 4.0
		add_child(p)
		voces.append(p)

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
	if main.cine.active or main.won:
		return
	var at: Vector3 = main.player.global_position
	for e in main.enemies:
		if not e.dead and e.visible and not e.kind in SIN_PIES:
			_otro(e, e.model.vel, at, dt, 0.78 if e.kind in PESADOS else 1.0, "")
	if main.coop != null:
		for c in main.coop.presentes():
			if c.visible and not c.dead:
				_otro(c, c.velocity, at, dt, 1.0, str(c.look.get("skin", "")))
	_corazon(dt)
	_fabrica(dt, at)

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

extends "res://scripts/enemy.gd"
## Jefe del Endless (oleada 100): el Skibidi Inodoro. Persigue, golpea, tira la cadena (círculo de aviso)
## y llama corredores. No retrocede ni se aturde.

const RADIO := 5.5
var rage: bool = false
var flush_t: int = 0        # pasos que faltan para la descarga (aviso)
var flush_cd: int = 300
var summon_cd: int = 420
var mark: Node3D
var n: int = 0

func setup(m: Node, k: String, st: Dictionary, pos: Vector3) -> void:
	super.setup(m, k, st, pos)
	var cs := get_child(0) as CollisionShape3D
	(cs.shape as CapsuleShape3D).radius = 0.75

func take_damage(a: float, from: Vector3, _knock: float = 4.0, _stun: float = 0.0) -> void:
	super.take_damage(a, from, 0.0, 0.0)

# no se aturde: el parry solo le hace perder el golpe
func parried(melee: bool, quien: Node3D = null) -> void:
	if titere:
		main.coop.devolvi(self, melee)
		return
	wind = -1.0
	cd = cd_max * 1.5
	super.take_damage(4.0, (quien if quien != null else main.player).global_position, 0.0, 0.0)

func para_todos() -> Array:
	return ["_warn", "_furia"]

func die() -> void:
	_clear_mark()
	fall = "skibidi_muerte"
	super.die()

func _clear_mark() -> void:
	if mark != null:
		mark.queue_free()
		mark = null

func _physics_process(delta: float) -> void:
	if dead or main.cine.active or (main.presa(self).dead and not titere):
		return
	stun = 0.0
	frozen = 0.0
	super._physics_process(delta)
	n += 1
	var notes: Array = main.endless.data.skn
	if n % 12 == 0 and global_position.distance_to(main.player.global_position) < 30.0:
		main.tone(float(notes[(n / 12) % notes.size()]) * 0.5, 0.16, 0.035)
	if flush_t > 0:
		flush_t -= 1
		mark.position = Vector3(global_position.x, 0.06, global_position.z)
		mark.get_child(1).scale = Vector3.ONE * maxf(0.02, 1.0 - flush_t / 70.0) * RADIO
		if flush_t == 0:
			_flush()
	if titere:
		return
	if not rage and hp < max_hp * 0.5:
		spd *= 1.4
		_todos("_furia")
	if flush_t <= 0:
		flush_cd -= 1
		if flush_cd <= 0 and global_position.distance_to(main.presa(self).global_position) < 17.0:
			flush_cd = 300 if rage else 430
			model.act("skibidi_descarga")
			_todos("_warn")
	summon_cd -= 1
	if summon_cd <= 0:
		summon_cd = 380 if rage else 560
		_summon()

func _furia() -> void:
	rage = true
	main.endless.banner("SKIBIDI SE ENFURECE", "corre y llama a más ayuda")
	main.tone(80, 0.8, 0.14)

func _warn() -> void:
	_clear_mark()
	flush_t = 70
	mark = Node3D.new()
	var rim: MeshInstance3D = main.hazards.floor_mark(main.hazards.ring_mesh(0.945), Color(1.0, 0.19, 0.06, 0.9))
	rim.scale = Vector3(RADIO, 1.0, RADIO)
	mark.add_child(rim)
	mark.add_child(main.hazards.floor_mark(main.hazards.ring_mesh(0.0), Color(1.0, 0.29, 0.13, 0.4)))
	mark.position = Vector3(global_position.x, 0.06, global_position.z)
	main.add_child(mark)
	main.hud.say("¡SKIBIDI va a tirar la cadena! ¡Sal del círculo!", 1.6)
	main.tone(110, 0.5, 0.14)

# cada pantalla se ocupa de su jugador
func _flush() -> void:
	_clear_mark()
	var p: Vector3 = main.player.global_position
	if Vector2(p.x - global_position.x, p.z - global_position.z).length() < RADIO:
		main.player.hurt(dmg * 1.3, global_position, self, "", false, main.player.FRENA)
	main.hazards.wave(global_position, 1.8, Color(0.35, 0.7, 1.0))
	main.hazards.puff(global_position + Vector3(0, 0.4, 0), 16)
	main.tone(60, 0.7, 0.16)
	main.player.shake = maxf(main.player.shake, 0.9)

func _summon() -> void:
	var ed: Node = main.endless
	for i in range(5 if rage else 3):
		var a: float = randf() * TAU
		var x: float = global_position.x + cos(a) * 2.4
		var z: float = global_position.z + sin(a) * 2.4
		if main._point_in_wall(x, z):
			continue
		var st: Dictionary = ed.stats("corredor")
		st.hp = float(st.hp) * ed.hp_mul(maxi(1, ed.wave_n))
		ed.make("corredor", Vector3(x, 0.05, z), st)

extends CharacterBody3D
## Cerdo armado. Estadísticas del juego original (WP0): spd/cd en "ticks" de 1/60 s.

const AVISO := 0.3            # cuánto antes de disparar brilla el arma, en segundos (el golpe también tarda eso)
const ATURDE := 1.4           # cuánto lo aturde un parry

var kind: String = "basic"
var hp: float = 2.0
var spd: float = 1.8
var rng: float = 1.0
var dmg: float = 6.0
var cd_max: float = 1.2
var ranged: bool = false
var keep: float = 0.0
var spread: float = 0.06
var pellets: int = 1
var alert: bool = false
var dead: bool = false
var cd: float = 1.0
var wind: float = -1.0
var avisado: bool = false
var stuck: float = 0.0
var side: float = 1.0
var kb: Vector3 = Vector3.ZERO
var main: Node
var model: Rig
var swings: int = 0           # alterna sus dos ataques
var cast_at: int = -999       # paso en que un brujo empezó a cargar la esfera
var last_pos: Vector3
var stun: float = 0.0
var minion: bool = false     # refuerzo llamado por un jefe
# modo Endless
var relentless: bool = false     # persigue aunque esté lejos
var elite: bool = false
var element: String = ""         # brujos: f fuego, h hielo, t tierra, a aire
var max_hp: float = 1.0
var burn: int = 0                # pasos de 1/60 s que le quedan quemándose, frenado o congelado
var slowed: int = 0
var frozen: float = 0.0
var lamp: MeshInstance3D         # luz del explosivo
var fx_nodes: Dictionary = {}
var fall: String = ""         # muerte obligada; vacío = según de dónde vino el golpe
# cooperativo (coop.gd)
var id: int = -1              # su número, el mismo en todas las pantallas
var titere: bool = false      # en la de un invitado: lo mueve el anfitrión
var presa: CharacterBody3D    # a quién persigue
var presa_t: int = 0
var golpeo: int = 0           # quién le pegó último (la clave del jugador; 0 = el de esta pantalla)
var rastro: Rastro            # por dónde va, si es un títere
var dicho: Array = []         # lo último que se contó de él
var dicho_n: int = 0
var pego_t: int = 0           # cuándo le pegó un invitado, en su pantalla

func setup(m: Node, k: String, st: Dictionary, pos: Vector3) -> void:
	main = m
	kind = k
	hp = float(st.get("hp", 2))
	spd = float(st.get("spd", 0.03)) * 60.0
	rng = float(st.get("rng", 1.0))
	dmg = float(st.get("dmg", 6))
	cd_max = float(st.get("cd", 75)) / 60.0
	ranged = int(st.get("ranged", 0)) == 1
	keep = float(st.get("keep", 0.0))
	spread = float(st.get("spread", 0.06))
	pellets = int(st.get("pel", 1))
	position = pos
	collision_layer = 4
	collision_mask = 1 | 2 | 4 | 8
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.7
	cs.shape = cap
	cs.position.y = 0.88            # apenas despegado del piso: rozarlo en cada paso costaba más que perseguir
	add_child(cs)
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	wall_min_slide_angle = 0.0
	max_slides = 3
	_build_model(k)
	cd = randf_range(0.2, cd_max)
	last_pos = position
	max_hp = hp

func _build_model(k: String) -> void:
	model = Figure.build(k)
	model.look = main.player
	add_child(model)
	if k == "mazo":
		model.scale = Vector3.ONE * 1.12

## Más grande, más fuerte y con un aro rojo en el piso.
func make_elite() -> void:
	elite = true
	model.scale *= 1.12
	var ring: MeshInstance3D = main.hazards.floor_mark(main.hazards.ring_mesh(0.76), Color(1.0, 0.16, 0.06, 0.75))
	ring.scale = Vector3(0.55, 1.0, 0.55)
	ring.position.y = 0.04
	add_child(ring)
	var gem := MeshInstance3D.new()
	var gm := SphereMesh.new()
	gm.radius = 0.07
	gm.height = 0.18
	gm.radial_segments = 4
	gm.rings = 1
	gem.mesh = gm
	gem.material_override = Figure.mat(Color(1.0, 0.18, 0.12), 0.4, Color(1.0, 0.1, 0.05))
	gem.position.y = 2.15
	add_child(gem)
	fx_nodes["elite"] = [ring, gem]

# la luz roja del explosivo parpadea
func blink() -> void:
	if lamp == null:
		lamp = Figure.ball(self, 0.07, Vector3(0, 1.3, -0.3), Figure.mat(Color(1.0, 0.2, 0.1), 0.4, Color(1.0, 0.1, 0.05)))
	lamp.visible = not lamp.visible

func _physics_process(delta: float) -> void:
	model.vel = Vector3.ZERO
	if titere:
		main.coop.mueve(self, delta)
		return
	if dead or main.cine.active:
		return
	model.alert = alert
	if main.freed >= 4 and kind != "jefe":
		alert = false
		return
	stun = maxf(stun, frozen)
	frozen = maxf(0.0, frozen - delta)
	model.frozen = frozen > 0.0
	if stun > 0.0:
		stun -= delta
		wind = -1.0
		if stun <= 0.0:
			model.stop("aturdido")
		velocity = Vector3(kb.x, 0.0, kb.z) if frozen <= 0.0 else Vector3.ZERO
		kb = kb.lerp(Vector3.ZERO, minf(1.0, delta * 9.0))
		_avanza()
		return
	var pl: CharacterBody3D = main.presa(self)
	var to: Vector3 = pl.global_position - global_position
	to.y = 0.0
	var d: float = to.length()
	if d > 34.0 and not relentless:
		alert = alert and d <= 45.0          # lejos, o en otro piso: se le pasa
		return
	if not alert:
		if d < 11.0 and not pl.dead and main.has_los(global_position + Vector3(0, 1.4, 0), pl.global_position + Vector3(0, 1.2, 0)):
			if d < 5.0 or (to.normalized().dot(Vector3(-sin(rotation.y), 0, -cos(rotation.y))) > -0.2):
				wake()
		return
	if pl.dead:
		alert = false
		return
	cd -= delta
	var dir: Vector3 = to / maxf(d, 0.001)
	rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), minf(1.0, delta * 8.0))
	var mv: Vector3 = Vector3.ZERO
	var reach: float = rng + 0.5
	var sp: float = spd * (0.5 if slowed > 0 else 1.0)
	if ranged:
		if d < keep:
			mv = -dir * sp * 0.8
		elif d > rng - 1.0:
			mv = dir * sp
		else:
			mv = dir.rotated(Vector3.UP, PI / 2.0) * side * sp * 0.35
		var casts: bool = element != "" and cd <= 16.0 / 60.0 and Engine.get_physics_frames() - cast_at > 40
		var ve: bool = d <= rng and (cd <= AVISO or casts) and main.has_los(global_position + Vector3(0, 1.4, 0), pl.global_position + Vector3(0, 1.2, 0))
		if element == "" and ve and not avisado:
			avisado = true
			cd = AVISO            # si recién te vio, igual avisa antes de disparar
			_avisa()
		elif cd <= 0.0 and not ve:
			avisado = false       # te escondiste: la próxima vez vuelve a avisar
		if ve and (cd <= 0.0 or casts):
			if casts:            # la esfera sale en el paso 16 de la animación
				_avisa(0.0)
				cast_at = Engine.get_physics_frames()
				model.act("brujo_ataque1", 16.0 - maxf(0.0, cd) * 60.0)
			if cd <= 0.0:
				fire(pl)
				cd = cd_max
				avisado = false
	else:
		if d > reach:
			mv = dir * sp
		if d <= reach + 0.2 and cd <= 0.0 and wind < 0.0:
			wind = 0.0
			_avisa()
			cd = cd_max
			swings += 1
			if model.doing != "skibidi_descarga":
				model.act(model.hits[swings % model.hits.size()])
	# ataque cuerpo a cuerpo: el golpe llega a los 0,3 s, cuando la animación tiene el arma adelante
	if wind >= 0.0:
		wind += delta
		if wind >= 0.3:
			wind = -1.0
			if global_position.distance_to(pl.global_position) <= reach + 0.6 and main.has_los(global_position + Vector3(0, 1.2, 0), pl.global_position + Vector3(0, 1.0, 0)):
				pl.hurt(dmg, global_position, self, "", true)
	# atascado: probar el otro lado
	var moved: float = (position - last_pos).length()
	last_pos = position
	if mv.length() > 0.1 and moved < delta * sp * 0.15:
		stuck += delta
		if stuck > 0.4:
			side = -side
			stuck = 0.0
		mv = mv.rotated(Vector3.UP, side * 0.9)
	else:
		stuck = maxf(0.0, stuck - delta)
	velocity.x = mv.x + kb.x
	velocity.z = mv.z + kb.z
	kb = kb.lerp(Vector3.ZERO, minf(1.0, delta * 9.0))
	_avanza()
	var real: Vector3 = get_real_velocity()
	model.vel = Vector3(real.x - kb.x, 0, real.z - kb.z) if mv.length() > 0.1 else Vector3.ZERO
	model.eyes(1)

# todos los pisos son planos: solo hay que bajar si apareció un poco en el aire
func _avanza() -> void:
	velocity.y = -4.0 if position.y > 0.01 else 0.0
	if velocity.length_squared() > 0.0004:
		move_and_slide()
	if position.y < 0.0 or absf(position.y) < 0.012:
		position.y = 0.0

## El arma brilla justo antes del golpe o del disparo: es la señal para bloquear o hacer el parry.
## seg = cuánto falta para que llegue; 0 si es una esfera, que todavía tiene que volar.
func _avisa(seg: float = AVISO) -> void:
	main.on_aviso(self, seg, presa)

## El jugador le devolvió el golpe: queda aturdido. Si fue una bala o una esfera, le vuelve a él.
func parried(melee: bool, quien: Node3D = null) -> void:
	if titere:
		main.coop.devolvi(self, melee)
		return
	if quien == null:
		quien = main.player
	wind = -1.0
	avisado = false
	cd = maxf(cd, cd_max)
	if melee:
		stun = maxf(stun, ATURDE)
		kb = (global_position - quien.global_position).normalized() * 3.5
		model.hit(kb, 1.0)
		model.loop("aturdido", true, 6.0)
	else:
		main.eco("tracer", [quien.choque(), global_position + Vector3(0, 1.25, 0)])
		take_damage(maxf(2.5, max_hp * 0.3), quien.global_position, 3.0)
		if not dead and quien == main.player:
			main.sfx_hit(global_position)

## Lo hace aquí y, si es el anfitrión, también en las otras pantallas. Solo los métodos de PARA_TODOS (o los de cada jefe).
func _todos(metodo: String, args: Array = []) -> void:
	callv(metodo, args)
	if main.coop != null and not titere:
		main.coop.hace_enemigo(self, metodo, args)

func para_todos() -> Array:
	return []

func wake() -> void:
	if titere:
		return
	alert = true
	cd = maxf(cd, 0.5)
	for e in main.enemies:
		if e != self and not e.dead and not e.alert and e.global_position.distance_to(global_position) < 6.0:
			e.alert = true

func fire(pl: CharacterBody3D) -> void:
	if element != "":
		main.endless.armory.orb(self, pl)
		return
	model.act(model.hits[0])
	var muzzle: Vector3 = model.tip()
	var balas: Array = []
	var from: Vector3 = global_position + Vector3(0, 1.45, 0) + Vector3(-sin(rotation.y), 0, -cos(rotation.y)) * 0.5
	var target: Vector3 = pl.global_position + Vector3(0, 1.1, 0)
	for i in range(pellets):
		var off := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * spread * from.distance_to(target)
		var tg: Vector3 = target + off
		balas.append(tg)
		var miss: float = off.length()
		if miss < 0.55:
			pl.hurt(dmg / float(pellets), global_position, self)
	main.eco("disparo", [muzzle, balas, from])

func apply_diff(d: Dictionary) -> void:
	hp *= float(d.hp)
	dmg *= float(d.dmg)
	spd *= float(d.spd)

func take_damage(a: float, from: Vector3, knock: float = 4.0, stun_secs: float = 0.0) -> void:
	if dead:
		return
	if titere:
		main.coop.golpe(self, a, from, knock, stun_secs)
		return
	hp -= a
	if not alert:
		wake()
	var push: Vector3 = global_position - from
	push.y = 0.0
	kb = push.normalized() * knock
	stun = maxf(stun, stun_secs)
	if hp <= 0.0:
		die()
		return
	model.hit(push, clampf(0.55 + a * 0.12, 0.6, 1.3))
	if stun_secs > 0.3:
		model.loop("aturdido", true, 6.0)

func die() -> void:
	dead = true
	collision_layer = 0
	collision_mask = 1
	for k in fx_nodes:
		for n3 in (fx_nodes[k] if fx_nodes[k] is Array else [fx_nodes[k]]):
			n3.queue_free()
	fx_nodes.clear()
	if lamp != null:
		lamp.visible = false
	model.die(kb, fall)
	main.on_kill(self)

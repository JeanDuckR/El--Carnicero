extends CharacterBody3D
## Cerdo armado. Estadísticas del juego original (WP0): spd/cd en "ticks" de 1/60 s.

const AVISO := 0.3            # cuánto antes de disparar brilla el arma, en segundos (el golpe también tarda eso)
const ATURDE := 1.4           # cuánto lo aturde un parry
const OLVIDA := 8.5           # segundos sin verte hasta que deja de buscarte
const OYE := 1.4              # los primeros te sigue por los pasos; después va hasta donde te vio y revisa los alrededores
const OYE_AGACHADO := 0.25
const BUSCANDO := 0.8         # cuánto de su velocidad usa el que perdió de vista a su presa
const RINCONES := 2           # cuántos lugares más revisa si no estabas donde te vio
const TARDA := Vector2(0.16, 1.15)      # segundos que necesita para estar seguro de que eres tú: a 2 metros y a 11
const DUDAS := {"facil": 1.35, "normal": 1.0, "dificil": 0.85, "pesadilla": 0.7}
const LADOS := [0.0, 1.35, -1.35, 2.4, -2.4, 0.7, -0.7]      # por dónde llega cada uno cuando son varios (radianes)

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
# buscar a quien se escondió (rumbo.gd)
var camino: PackedVector2Array   # las esquinas por las que hay que pasar
var camino_i: int = 1
var camino_t: float = 0.0        # cuánto falta para volver a calcularlo
var lo_ve: bool = true           # la última vez que miró, lo tenía a la vista
var llega: bool = true           # hay por dónde llegar
var rodeo: bool = false          # va a llegar por un costado
var espera: bool = false         # ya lo buscan otros que están más cerca
var sin_ver: float = 0.0         # segundos que lleva sin verlo
var visto: Vector3               # dónde estaba la última vez que lo vio o lo oyó
var va_presa: Vector3            # hacia dónde iba, y a qué velocidad
var _presa_en: Vector3
var _presa_t: float = -9.0
var rincon: int = 0              # cuántos lugares lleva revisados
var llego_t: float = 0.0         # cuánto lleva mirando para los lados
var tapado: bool = false         # hay uno de los suyos en la línea de tiro
var aparta: float = 0.0          # hacia qué lado tiene más espacio, si está pegado a otro
var sin_atras: bool = false      # tiene una pared a la espalda
# mientras está tranquilo
var sospecha: float = 0.0        # de 0 a 1: cuánto le falta para darse cuenta
var raro: Vector3                # dónde vio algo
var _curioso: bool = false
var paseo: int = 0               # 0 en su puesto, 1 va a mirar algo, 2 vuelve
var casa: Vector3
var casa_giro: float = INF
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
	casa = position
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
	var ring: MeshInstance3D = Magia.marca(Magia.ARO, Color(1.0, 0.12, 0.04), Vector2(0.62, 0.62))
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
	add_child(gem)
	var cabeza: Transform3D = model.skel.global_transform * model.skel.get_bone_global_rest(model.skel.find_bone("cabeza"))
	gem.position.y = cabeza.origin.y - global_position.y + 0.42 * model.scale.y        # flota sobre la cabeza, sea del alto que sea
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
		if alert:                            # lejos, o en otro piso: se le pasa
			lo_ve = false
			_no_lo_ve(delta * 3.0)
		elif paseo > 0:
			_tranquilo(pl, to, d, delta)
		return
	if not alert:
		_tranquilo(pl, to, d, delta)
		return
	if pl.dead or main.a_salvo(pl):
		_se_calma()
		return
	cd -= delta
	var dir: Vector3 = to / maxf(d, 0.001)
	var va: Vector3 = _hacia(pl, dir, delta)
	if not lo_ve and not relentless and not _no_lo_ve(delta * (1.0 if llega else 3.0)):
		return
	if va == Vector3.ZERO and not lo_ve:      # llegó y ya no está: mira para los dos lados y va a revisar otro rincón
		rotation.y += sin(sin_ver * 2.4) * 1.9 * delta
		if not espera:
			_revisa(delta)
	else:
		var mira: Vector3 = dir if lo_ve and (ranged or d < 6.0 or va == Vector3.ZERO) else va
		rotation.y = lerp_angle(rotation.y, atan2(-mira.x, -mira.z), minf(1.0, delta * 8.0))
	if espera:
		va = Vector3.ZERO
	var mv: Vector3 = Vector3.ZERO
	var reach: float = rng + 0.5
	var sp: float = spd * (0.5 if slowed > 0 else 1.0) * (BUSCANDO if not lo_ve and _cede() and sin_ver > OYE else 1.0)
	if ranged:
		if not lo_ve:
			mv = va * sp
		elif tapado and cd <= AVISO:          # uno de los suyos está en medio: se corre para tener el tiro limpio
			mv = dir.rotated(Vector3.UP, PI / 2.0) * side * sp * 0.6
		elif d < keep:                         # retrocede; contra una pared, se escapa por el costado
			mv = dir.rotated(Vector3.UP, PI / 2.0) * side * sp * 0.8 if sin_atras else -dir * sp * 0.8
		elif d > rng - 1.0:
			mv = va * sp
		else:
			mv = dir.rotated(Vector3.UP, PI / 2.0) * side * sp * 0.35
		var casts: bool = element != "" and cd <= 16.0 / 60.0 and Engine.get_physics_frames() - cast_at > 40
		var ve: bool = d <= rng and lo_ve and not (tapado and not avisado and cd > -1.5) and (cd <= AVISO or casts) and main.has_los(global_position + Vector3(0, 1.4, 0), pl.global_position + Vector3(0, 1.2, 0))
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
		if d > reach or not lo_ve:
			mv = va * sp
		elif aparta != 0.0 and cd > 0.25 and wind < 0.0:      # mientras espera su turno, se abre para no quedar pegado a otro
			mv = dir.rotated(Vector3.UP, PI / 2.0) * aparta * sp * 0.5
		if d <= reach + 0.2 and cd <= 0.0 and wind < 0.0 and lo_ve and not model.hits.is_empty():      # el explosivo no pega: revienta al llegar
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

## Hacia dónde caminar para llegar a su presa: derecho si hay paso y, si no, por el camino que rodea paredes y muebles.
## Cero = no hay más que avanzar: está detrás de una puerta cerrada, o ya no está donde lo vio.
func _hacia(pl: CharacterBody3D, dir: Vector3, delta: float) -> Vector3:
	camino_t -= delta
	if camino_t <= 0.0:
		camino_t = randf_range(0.30, 0.42)
		_sigue_a(pl)
		lo_ve = _ve(pl, dir)
		if lo_ve or not _cede() or sin_ver < (OYE_AGACHADO if pl.get("crouching") == true else OYE):
			visto = pl.global_position
			rincon = 0
			llego_t = 0.0
		if lo_ve and _cede():
			_avisa_donde()
		espera = not lo_ve and _cede() and main.sobran(self)
		var meta: Vector3 = _por_donde(pl, dir) if lo_ve and _rodea() else visto
		rodeo = meta != visto
		camino = main.rumbo.camino(global_position, meta)
		if rodeo and (not Rumbo.llega(camino, meta) or Rumbo.largo(camino) > global_position.distance_to(meta) * 1.35):      # por ahí no hay paso: derecho
			rodeo = false
			camino = main.rumbo.camino(global_position, visto)
		camino_i = 1
		llega = Rumbo.llega(camino, visto) or rodeo
		aparta = main.hueco(self, dir) if lo_ve and _rodea() else 0.0
		if ranged and lo_ve:
			tapado = _cede() and main.en_medio(self, pl.global_position)
			sin_atras = global_position.distance_to(pl.global_position) < keep and not main.has_los(global_position + Vector3(0, 1.0, 0), global_position + Vector3(0, 1.0, 0) - dir * 1.3)
	if lo_ve:
		sin_ver = minf(sin_ver, 0.0)
	if lo_ve and camino.size() < 3 and llega and not rodeo:
		return dir
	return _camina(dir)

## Hacia la próxima esquina del camino. Cero = ya llegó.
func _camina(dir: Vector3) -> Vector3:
	var yo := Vector2(global_position.x, global_position.z)
	while camino_i < camino.size() - 1 and yo.distance_squared_to(camino[camino_i]) < 0.09:
		camino_i += 1
	if camino_i >= camino.size():
		return dir
	var v: Vector2 = camino[camino_i] - yo
	if camino_i == camino.size() - 1 and v.length_squared() < 0.09:
		return dir if lo_ve and llega else Vector3.ZERO
	v = v.normalized()
	return Vector3(v.x, 0, v.y)

## ¿Lo tiene a la vista? Al que perdió hace un rato lo tiene que volver a encontrar: de frente, y más cerca si va agachado.
func _ve(pl: CharacterBody3D, dir: Vector3) -> bool:
	if not _cede():
		return main.has_los(global_position + Vector3(0, 1.4, 0), pl.global_position + Vector3(0, 1.2, 0))
	if not main.a_la_vista(global_position + Vector3(0, 1.4, 0), pl):
		return false
	if sin_ver < 0.8:
		return true
	var ag: bool = pl.get("crouching") == true
	var d: float = global_position.distance_to(pl.global_position)
	return d < (1.5 if ag else 2.6) or (d < (8.0 if ag else 16.0) and _enfrente(dir) > 0.1)

func _enfrente(dir: Vector3) -> float:
	return dir.dot(Vector3(-sin(rotation.y), 0, -cos(rotation.y)))

## Hacia dónde va su presa: sirve para cortarle el paso y para adivinar dónde se metió.
func _sigue_a(pl: CharacterBody3D) -> void:
	var ya: float = Engine.get_physics_frames() / 60.0
	var seg: float = ya - _presa_t
	if lo_ve and seg > 0.05 and seg < 1.0:
		va_presa = ((pl.global_position - _presa_en) / seg).limit_length(6.0)
		va_presa.y = 0.0
	_presa_en = pl.global_position
	_presa_t = ya

## El primero va de frente, adelantándose a donde vas; los demás llegan por los costados y por detrás.
func _por_donde(pl: CharacterBody3D, dir: Vector3) -> Vector3:
	var at: Vector3 = pl.global_position
	var d: float = global_position.distance_to(at)
	if d < rng + 0.6:                # ya alcanza a pegarle
		return at
	var n: int = main.lugar_de(self)
	if n == 0 or d > 11.0:
		return at + va_presa * minf(0.5, d / maxf(spd, 0.5) * 0.35) if d > 3.5 else at
	return at + (-dir).rotated(Vector3.UP, LADOS[n % LADOS.size()]) * 1.7

func _rodea() -> bool:
	return not ranged

## Mientras lo ve, les va diciendo dónde está a los que lo buscan cerca.
func _avisa_donde() -> void:
	for e in main.enemies:
		if e != self and e.alert and not e.dead and not e.lo_ve and e.presa == presa and e.global_position.distance_to(global_position) < 8.0:
			e.visto = visto
			e.sin_ver = minf(e.sin_ver, OYE)
			e.rincon = 0

## No estaba donde lo vio: mira un momento y va a revisar otro lugar. Primero hacia donde iba; ninguno repite el de otro.
func _revisa(delta: float) -> void:
	llego_t += delta
	if llego_t < 1.0 or rincon >= RINCONES or not llega:
		return
	llego_t = 0.0
	rincon += 1
	for i in range(6):
		var v: Vector3 = va_presa.normalized() * 4.0 if i == 0 and rincon == 1 and va_presa.length() > 1.0 else Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(2.5, 4.5)
		var p: Vector3 = visto + v
		var c: PackedVector2Array = main.rumbo.camino(global_position, p)
		if not Rumbo.llega(c, p) or Rumbo.largo(c) > 7.0 or main.enemies.any(func(e): return e != self and e.alert and not e.lo_ve and not e.dead and e.visto.distance_to(p) < 1.8):
			continue
		visto = p
		camino_t = 0.0
		return

# ---------------------------------------------------------------- tranquilo
## Se da cuenta de a poco: primero se da vuelta a mirar, si te escondes va a ver qué era, y después vuelve a su puesto.
func _tranquilo(pl: CharacterBody3D, to: Vector3, d: float, delta: float) -> void:
	var dir: Vector3 = to / maxf(d, 0.001)
	var nota: Vector2 = main.se_nota(pl)
	var ve: bool = d < nota.x and not pl.dead and not main.a_salvo(pl) and (d < nota.y or _enfrente(dir) > 0.0) and main.a_la_vista(global_position + Vector3(0, 1.4, 0), pl)
	if ve:
		var seg: float = lerpf(TARDA.x, TARDA.y, clampf((d - 2.0) / 9.0, 0.0, 1.0)) * (1.35 if pl.get("crouching") == true else 1.0) * float(DUDAS.get(main.dif, 1.0))
		sospecha += delta / seg
		raro = pl.global_position
		_curioso = _curioso or sospecha > 0.5
		if sospecha >= 1.0:
			wake()
			return
	elif sospecha > 0.0:
		sospecha = maxf(0.0, sospecha - delta * 0.45)
		if _curioso:
			_curioso = false
			if casa_giro == INF:
				casa_giro = rotation.y
			paseo = 1
			llego_t = 0.0
			camino_t = 0.0
	if sospecha > 0.12 and (ve or paseo == 0):
		if casa_giro == INF:
			casa_giro = rotation.y
		var v: Vector3 = raro - global_position
		rotation.y = lerp_angle(rotation.y, atan2(-v.x, -v.z), minf(1.0, delta * 5.0))
	elif paseo > 0:
		_pasea(delta)
	elif casa_giro != INF:
		rotation.y = lerp_angle(rotation.y, casa_giro, minf(1.0, delta * 2.5))
		if absf(angle_difference(rotation.y, casa_giro)) < 0.03:
			casa_giro = INF

## Camina sin apuro hasta lo que le llamó la atención, o de vuelta a su puesto.
func _pasea(delta: float) -> void:
	var meta: Vector3 = raro if paseo == 1 else casa
	camino_t -= delta
	if camino_t <= 0.0:
		camino_t = 0.5
		camino = main.rumbo.camino(global_position, meta)
		camino_i = 1
	var va: Vector3 = _camina(Vector3.ZERO)
	if va == Vector3.ZERO or not _avanzo(delta):
		llego_t += delta
		if paseo == 1:
			rotation.y += sin(llego_t * 2.4) * 1.9 * delta
		if llego_t > 2.4 or paseo == 2:
			paseo = 2 if paseo == 1 else 0
			llego_t = 0.0
			camino_t = 0.0
			stuck = 0.0
		return
	rotation.y = lerp_angle(rotation.y, atan2(-va.x, -va.z), minf(1.0, delta * 6.0))
	velocity.x = va.x * spd * 0.5
	velocity.z = va.z * spd * 0.5
	_avanza()
	var real: Vector3 = get_real_velocity()
	model.vel = Vector3(real.x, 0, real.z)

## Falso = lleva un rato sin poder avanzar.
func _avanzo(delta: float) -> bool:
	stuck = stuck + delta if position.distance_to(last_pos) < delta * spd * 0.1 else 0.0
	last_pos = position
	return stuck < 0.8

## Un ruido: va a ver qué fue, sin saber todavía dónde estás.
func oye(p: Vector3) -> void:
	if titere or lo_ve and alert:
		return
	if not alert:
		alert = true
		lo_ve = false
		sin_ver = OYE
		_presa_t = -9.0
		va_presa = Vector3.ZERO
		_guarda_puesto()
	sin_ver = minf(sin_ver, OYE)
	visto = p
	rincon = 0
	llego_t = 0.0
	camino_t = 0.0

func _guarda_puesto() -> void:
	if casa_giro == INF:
		casa_giro = rotation.y
	paseo = 0
	sospecha = 0.0
	_curioso = false

## Se cansó de buscar: vuelve a su puesto.
func _se_calma() -> void:
	sin_ver = 0.0
	alert = false
	espera = false
	sospecha = 0.0
	rincon = 0
	llego_t = 0.0
	wind = -1.0
	avisado = false
	camino = PackedVector2Array()
	camino_t = 0.0
	paseo = 2 if not minion and position.distance_to(casa) > 1.0 else 0

## Los jefes y los de Endless no esperan turno para perseguir.
func _cede() -> bool:
	return not relentless

## Suma el tiempo que lleva sin verlo; falso = se cansó y vuelve a estar tranquilo.
func _no_lo_ve(seg: float) -> bool:
	sin_ver += seg
	if sin_ver < OLVIDA:
		return true
	_se_calma()
	return false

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
			main.sfx_hit(self)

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
	if not alert:
		main.grita(self)
		_guarda_puesto()
		lo_ve = true
		sin_ver = 0.0
		va_presa = Vector3.ZERO
		_presa_t = -9.0
		camino_t = 0.0
	alert = true
	visto = main.presa(self).global_position
	cd = maxf(cd, 0.5)
	for e in main.enemies:                    # les avisa a los que tiene cerca, pero no a través de las paredes
		if e != self and not e.dead and not e.alert and e.global_position.distance_to(global_position) < 6.0 \
				and Rumbo.largo(main.rumbo.camino(global_position, e.global_position)) < 8.0:
			e.alert = true
			e._guarda_puesto()
			e.visto = visto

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
	main.se_descubre(from)
	if not alert and hp > 0.0:              # al que cae de un golpe por sorpresa no le da tiempo de avisar
		wake()
	sin_ver = minf(sin_ver, 0.0)            # el que te estaba buscando ya sabe dónde estás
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
	if frozen > 0.0:
		main.hazards.magia.descongela(global_position)
	if lamp != null:
		lamp.visible = false
	model.die(kb, fall)
	main.on_kill(self)

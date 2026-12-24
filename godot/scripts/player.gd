extends CharacterBody3D
## Operario 47 en primera persona.

const WALK := 3.6
const SPRINT := 5.6
const CROUCH := 1.9
const GRAV := 17.0
const JUMP := 5.9
const SENS := 0.0023

var cam: Camera3D
var pivot: Node3D
var flash: SpotLight3D
var glow: OmniLight3D
var shape: CollisionShape3D
var capsule: CapsuleShape3D
var cleaver: Hands          # brazos y arma en primera persona
var main: Node

var hp: float = 100.0
var mhp: float = 100.0
var coins: int = 0
var dmg_mul: float = 1.0
var str_mul: float = 1.0
var speed_mul: float = 1.0
var weapon: String = "cuchilla"
var owned: Dictionary = {"cuchilla": true}
var ammo: Dictionary = {"pistola": 0, "escopeta": 0}
var ups: Dictionary = {"vida": 0, "fuerza": 0, "vel": 0}
const SLOTS := ["cuchilla", "machete", "mazo", "pistola", "escopeta", "espada"]
# todas, incluidas las de la armería del Endless (rueda del mouse o tecla 7)
const ARMAS := ["cuchilla", "machete", "mazo", "pistola", "escopeta", "espada", "v_fuego", "v_hielo", "v_tierra", "v_aire", "b_fuego", "b_hielo", "b_tierra", "b_aire", "hacha", "ballesta"]
var dead: bool = false
var crouching: bool = false
var yaw: float = 0.0
var pitch: float = 0.0
var atk_cd: float = 0.0
var inv: float = 0.0
var shake: float = 0.0
var bob: float = 0.0
var _aire: float = 0.0                  # segundos sin tocar el piso
var eye_y: float = 1.55
var in_menu: bool = false
# lo que escriben el mando y los controles táctiles (las teclas se leen con Controles, que sabe cuáles eligió el jugador)
var palanca := Vector2.ZERO             # hacia dónde se camina, de 0 a 1: empujándola poco se va más lento
var palanca_corre: bool = false
var agacha: bool = false                # agachado sin tener que mantener la tecla
var fijo_corre: bool = false            # lo mismo para correr (Ajustes: "sin mantener")
# Guardia: se mantiene apretada (clic derecho o R; en el celular, BLOQUEAR). Apretarla justo antes del golpe es un parry.
enum {NADA, FRENA, TODO}                # qué puede la guardia contra un daño: nada, solo bloquearlo, o también devolverlo
const PARRY_USEC := 40_000              # la ventana del parry: 40 milisegundos
const PARRY_DESCANSO := 350_000         # apretar muchas veces seguidas no abre más ventanas
const GUARDIA_FRENTE := 0.34            # para lo que viene de adelante, unos 70 grados a cada lado
const GUARDIA_PASO := 0.6               # con el arma en guardia se camina más lento
var guard_held: bool = false            # el botón está apretado
var guard_up: bool = false              # el arma está adelante (mientras golpea, no)
var guard_at: int = -10_000_000         # cuándo se abrió la última ventana de parry, en microsegundos
var parries: int = 0
var _press_at: int = -10_000_000
var _parry_src: int = 0
var _parry_paso: int = -999
var _para: Dictionary = {}

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1 | 4 | 8
	shape = CollisionShape3D.new()
	capsule = CapsuleShape3D.new()
	capsule.radius = 0.33
	capsule.height = 1.7
	shape.shape = capsule
	shape.position.y = 0.85
	add_child(shape)
	pivot = Node3D.new()
	pivot.position.y = eye_y
	add_child(pivot)
	cam = Camera3D.new()
	cam.fov = float(Ajustes.v.vision)
	cam.near = 0.05
	cam.far = 120.0
	cam.current = true
	pivot.add_child(cam)
	flash = SpotLight3D.new()
	flash.spot_range = 20.0
	flash.spot_angle = 38.0
	flash.light_energy = 0.95
	flash.spot_attenuation = 1.3
	flash.shadow_enabled = false    # la sombra duplicaba el trabajo de la tarjeta gráfica
	cam.add_child(flash)
	glow = OmniLight3D.new()
	glow.omni_range = 5.5
	glow.light_energy = 0.2
	glow.light_color = Color(1.0, 0.85, 0.7)
	cam.add_child(glow)
	cleaver = Hands.new()
	cam.add_child(cleaver)
	cleaver.equip(weapon)

func set_weapon(k: String) -> void:
	if not owned.has(k):
		return
	if k != weapon or cleaver.weapon != k:
		guard_up = false                # si sigue apretada, sube cuando termine de sacar el arma nueva
		cleaver.equip(k)
		main.pasos.saca(k)
	weapon = k

func cycle_weapon(dir: int) -> void:
	var have: Array = ARMAS.filter(func(k): return owned.has(k))
	set_weapon(have[posmod(have.find(weapon) + dir, have.size())])

func salta() -> void:
	if is_on_floor():
		velocity.y = JUMP

func linterna() -> void:
	flash.visible = not flash.visible
	main.sfx("linterna", -9.0)

func gira(dx: float, dy: float) -> void:
	yaw -= dx
	pitch = clampf(pitch - dy * Ajustes.arriba(), -1.45, 1.45)

# soltar vale siempre, aunque se haya abierto un menú
func _input(ev: InputEvent) -> void:
	if guard_held and (ev is InputEventMouseButton or ev is InputEventKey) and not ev.pressed and Controles.cual(ev) == "bloquear" and not Controles.aprieta("bloquear"):
		guard(false)

func _notification(que: int) -> void:
	if que == NOTIFICATION_PAUSED or que == NOTIFICATION_APPLICATION_FOCUS_OUT:
		guard(false)

func _unhandled_input(ev: InputEvent) -> void:
	if dead or in_menu or main.quieto or (main.touch_on and ev is InputEventMouse):
		return    # en celular mandan los botones: un toque no es un clic de ataque
	if ev is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var s: float = SENS * Ajustes.parte("raton")
		gira(ev.screen_relative.x * s, ev.screen_relative.y * s)
	elif ev is InputEventMouseButton and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		if ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:      # el primer clic solo le devuelve el ratón al juego
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif Controles.baja(ev):
		_accion(Controles.cual(ev))

## Lo que se hace al apretar. Caminar, correr y agacharse se miran en cada paso; usar y comer, en main.gd; misiones, en hud.gd.
func _accion(a: String) -> void:
	match a:
		"atacar":
			attack()
		"bloquear":
			guard(true)
		"saltar":
			salta()
		"linterna":
			linterna()
		"soltar":
			main.story.drop()
		"arma_sig":
			cycle_weapon(1)
		"arma_ant":
			cycle_weapon(-1)
		"arma1", "arma2", "arma3", "arma4", "arma5", "arma6":
			set_weapon(SLOTS[int(a.right(1)) - 1])
		"correr":
			if Ajustes.v.fijar:
				fijo_corre = not fijo_corre
				agacha = false
		"agachar":
			if Ajustes.v.fijar:
				agacha = not agacha

const SORPRESA := 2.0                   # cuánto más daño hace el golpe a quien no te vio

func attack() -> void:
	if atk_cd > 0.0 or dead:
		return
	var w: Dictionary = main.W.pw[weapon]
	guard_up = false                    # para golpear hay que bajar la guardia
	atk_cd = float(w.cd) / 60.0
	if main.endless.on:
		atk_cd *= main.endless.armory.cd_k()
	if w.has("mag") or w.has("pj"):
		main.endless.armory.cast(weapon, w)
		return
	if w.has("gun"):
		_shoot(w)
		return
	cleaver.attack()
	main.cuento(["golpe"])
	var fwd: Vector3 = Vector3(-sin(yaw), 0, -cos(yaw))
	var reach: float = float(w.rng) * 0.87
	var hit: Array = []
	for e in main.enemies:
		if e.dead or not e.visible:
			continue
		var d: Vector3 = e.global_position - global_position
		d.y = 0.0
		var dist: float = d.length()
		if dist < reach and (dist < 0.6 or d.normalized().dot(fwd) > float(w.arc) + 0.05):
			if main.has_los(global_position + Vector3(0, 1.3, 0), e.global_position + Vector3(0, 1.0, 0)):
				hit.append(e)
	main.suena(Sonidos.golpe(weapon))
	for e in main.enemies:     # las páginas del escritor
		if e.has_method("hit_pages") and e.hit_pages(global_position, fwd, reach, float(w.arc), false) > 0:
			shake = 0.25
	for e in hit:
		var a: float = float(w.dmg) * str_mul * dmg_mul
		if weapon == "espada" and main.HUMANOS.has(e.kind):
			a = maxf(a, e.hp) if not e.titere else 999.0
		elif not e.alert and not e.has_method("hit_pages"):      # no te vio llegar (los jefes no se sorprenden)
			a *= SORPRESA
			main.hud.mira.sorpresa()
		e.take_damage(a, global_position, float(w.kb) * 8.0, 0.65 if float(w.dmg) > 2.0 else 0.0)
		shake = 0.25
		main.sfx_hit(e, weapon)

func _shoot(w: Dictionary) -> void:
	if ammo[weapon] <= 0:
		main.suena("vacio")
		main.hud.say("Sin munición. Compra más en la máquina expendedora.", 2.5)
		return
	ammo[weapon] -= 1
	var muzzle: Vector3 = cleaver.tip()
	cleaver.attack()
	main.hazards.flash(muzzle, 0.3)
	shake = 0.7 if w.has("pel") else 0.4
	var from: Vector3 = global_position + Vector3(0, eye_y - 0.15, 0)
	main.suena("tiro_escopeta" if w.has("pel") else "tiro_pistola")
	if main.manda():
		main.ruido(global_position)
	else:
		main.coop.pide(["ruido"])
	var balas: Array = []
	var pego: Array = []               # a cada uno se le oye un solo golpe, aunque le lleguen varios perdigones
	var aim := Vector3(-sin(yaw), 0, -cos(yaw))
	for e in main.enemies:     # la perdigonada puede romper dos páginas
		if e.has_method("hit_pages") and e.hit_pages(global_position, aim, float(w.range), 0.0, true) > 0 and w.has("pel"):
			e.hit_pages(global_position, aim, float(w.range), 0.0, true)
	for q in range(int(w.get("pel", 1))):
		var a: float = yaw + randf_range(-0.5, 0.5) * float(w.spread)
		var u := Vector3(-sin(a), 0, -cos(a))
		var best: Node = null
		var bd: float = float(w.range)
		for e in main.enemies:
			if e.dead or not e.visible:
				continue
			var d: Vector3 = e.global_position - global_position
			var along: float = d.x * u.x + d.z * u.z
			if along > 0.0 and along < bd and absf(d.x * u.z - d.z * u.x) < 0.42 and main.has_los(from, e.global_position + Vector3(0, 1.1, 0)):
				bd = along
				best = e
		balas.append(from + u * (bd if best != null else minf(bd, 8.0)))
		main.tracer(muzzle, balas[-1])
		if best != null:
			best.take_damage(float(w.dmg) * str_mul * dmg_mul, global_position, 2.0)
			if not best in pego:
				pego.append(best)
				main.sfx_hit(best, weapon)
	main.cuento(["tiro", balas])

# ---------------------------------------------------------------- guardia
func guard(on: bool) -> void:
	if on == guard_held or (on and (dead or in_menu or main.quieto or main.cine.active)):
		return
	guard_held = on
	guard_up = on
	if on:
		var ya: int = Time.get_ticks_usec()
		if ya - _press_at >= PARRY_DESCANSO:
			guard_at = ya
		_press_at = ya
	cleaver.guard(on)

## Qué parte del daño para cada arma con la guardia normal, de 0 a 1: depende de su tamaño (medido en el modelo) y de su daño.
## En las que disparan el daño cuenta mucho menos, porque lo hace la bala (o el hechizo) y no el peso del arma.
func block_of(k: String) -> float:
	if not _para.has(k):
		var s: Vector3 = cleaver.size_of(k)
		var largo: float = maxf(s.x, maxf(s.y, s.z))
		var ancho: float = s.x + s.y + s.z - largo - minf(s.x, minf(s.y, s.z))
		var w: Dictionary = main.W.pw[k]
		var golpe: float = float(w.dmg) * float(w.get("pel", 1)) * (0.25 if w.has("gun") or w.has("pj") else (0.5 if w.has("mag") else 1.0))
		var talla: float = clampf((largo + ancho * 0.6 - 0.2) / 1.4, 0.0, 1.0)
		_para[k] = roundf(8.0 + 42.0 * talla + 42.0 * clampf(golpe / 4.0, 0.0, 1.0)) / 100.0
	return _para[k]

func _de_frente(from: Vector3) -> bool:
	var to: Vector3 = from - global_position
	to.y = 0.0
	return to.length() < 0.05 or to.normalized().dot(Vector3(-sin(yaw), 0, -cos(yaw))) > GUARDIA_FRENTE

# el golpe llegó dentro de la ventana: no hace daño y quien lo dio queda aturdido (o recibe su propia bala)
func _parry(src: Node, melee: bool) -> void:
	var paso: int = Engine.get_physics_frames()
	var id: int = src.get_instance_id() if is_instance_valid(src) else 0
	if id == _parry_src and paso - _parry_paso < 15:
		return                          # los otros perdigones del mismo disparo
	_parry_src = id
	_parry_paso = paso
	parries += 1
	inv = maxf(inv, 0.35)
	atk_cd = 0.0                        # se puede responder enseguida
	shake = maxf(shake, 0.35)
	cleaver.parry()
	main.on_parry(choque(), melee)
	if id != 0 and not src.dead and src.has_method("parried"):
		src.parried(melee)

## Dónde choca lo que para la guardia, en el mundo.
func choque() -> Vector3:
	return cam.global_transform * Vector3(-0.02, -0.06, -0.8)

## src = quién lo hizo; el = elemento de los brujos; para = qué puede hacer la guardia contra este daño.
## empuje = cuánto lo corre si no lo devuelve, y fuerte = además lo sacude. cuando = la hora a la que llegó, en microsegundos (0 = ahora).
func hurt(a: float, from: Vector3, src: Node = null, el: String = "", melee: bool = false, para: int = TODO, empuje := Vector3.ZERO, fuerte: bool = false, cuando: int = 0) -> void:
	if dead or main.cine.active:
		return
	var parado: bool = para != NADA and guard_up and _de_frente(from)
	var hace: int = (cuando if cuando > 0 else Time.get_ticks_usec()) - guard_at
	if parado and para == TODO and hace <= PARRY_USEC and hace >= -PARRY_USEC / 2:
		_parry(src, melee)
		return
	if empuje != Vector3.ZERO:
		push(empuje)
	if fuerte:
		main.hazards.spark(global_position + Vector3(0, 1.1, 0), 12, Color(1.0, 0.75, 0.35))
		main.suena("porrazo", 1.0, 0.8)
		shake = 1.0
	if inv > 0.0:
		return
	if parado:
		a *= 1.0 - block_of(weapon)
	if main.endless.on:
		a = main.endless.armory.incoming(a, from, el, melee, src)
		if a <= 0.0:
			return
	hp -= a
	inv = 0.35
	shake = maxf(shake if fuerte else 0.0, 0.3 if parado else 0.6)
	if parado:
		cleaver.bump()
		main.on_block(choque(), el)
	main.on_player_hurt(a, from)
	if hp <= 0.0:
		hp = 0.0
		dead = true
		guard(false)
		main.on_player_dead()

# empujón de un golpe fuerte
func push(v: Vector3) -> void:
	if not dead:
		move_and_collide(Vector3(v.x, 0, v.z))

## Un compañero lo levantó.
func levanta(vida: float) -> void:
	if not dead:
		return
	dead = false
	hp = minf(mhp, vida)
	inv = 1.5
	velocity = Vector3.ZERO
	cleaver.equip(weapon)

func heal(a: float) -> void:
	hp = minf(mhp, hp + a)

# la vista gira en cada cuadro dibujado y no solo en los pasos de física: responde antes
func _process(_delta: float) -> void:
	if not dead:
		rotation.y = yaw
		pivot.rotation.x = pitch

func _physics_process(delta: float) -> void:
	if inv > 0.0:
		inv -= delta
	if atk_cd > 0.0:
		atk_cd -= delta
	if guard_held:
		if in_menu or main.quieto or main.cine.active:
			guard(false)
		elif not guard_up and atk_cd <= 0.0 and not cleaver.drawing():      # después de golpear vuelve sola, sin parry
			guard_up = true
			cleaver.guard(true)
	rotation.y = yaw
	pivot.rotation.x = pitch
	if dead:
		eye_y = lerpf(eye_y, 0.35, delta * 3.0)
		pivot.position.y = eye_y
		cam.rotation.z = lerpf(cam.rotation.z, 0.5, delta * 2.0)
		cleaver.fall_down(delta)
		return
	var want_crouch: bool = agacha or (not Ajustes.v.fijar and Controles.aprieta("agachar"))
	if want_crouch != crouching:
		if want_crouch:
			crouching = true
		elif not main.head_blocked(global_position):
			crouching = false
	var th: float = 1.0 if crouching else 1.7
	capsule.height = lerpf(capsule.height, th, minf(1.0, delta * 14.0))
	shape.position.y = capsule.height / 2.0
	eye_y = lerpf(eye_y, 0.98 if crouching else 1.55, minf(1.0, delta * 12.0))
	var ix: float = float(Controles.aprieta("derecha")) - float(Controles.aprieta("izquierda"))
	var iz: float = float(Controles.aprieta("atras")) - float(Controles.aprieta("adelante"))
	var corre: bool = fijo_corre if Ajustes.v.fijar else Controles.aprieta("correr")
	if palanca != Vector2.ZERO:
		ix = palanca.x
		iz = palanca.y
		corre = palanca_corre
	var dir := Vector3(ix, 0, iz)
	if in_menu or main.quieto:
		dir = Vector3.ZERO
	if dir.length() > 1.0:
		dir = dir.normalized()
	if dir == Vector3.ZERO:
		fijo_corre = false
	dir = dir.rotated(Vector3.UP, yaw)
	var sp: float = speed_mul * (main.endless.armory.speed_k() if main.endless.on else 1.0) * (CROUCH if crouching else (SPRINT if corre and not guard_up else WALK))
	if guard_up:
		sp *= GUARDIA_PASO
	var moving: bool = dir.length() > 0.1
	velocity.x = lerpf(velocity.x, dir.x * sp, minf(1.0, delta * 12.0))
	velocity.z = lerpf(velocity.z, dir.z * sp, minf(1.0, delta * 12.0))
	if is_on_floor() and velocity.y <= 0.0:    # al saltar, el piso no debe anular el impulso
		velocity.y = -1.0
	else:
		velocity.y -= GRAV * delta
	var cayendo: float = -velocity.y
	move_and_slide()
	if is_on_floor() and _aire > 0.18:
		main.pasos.cae(clampf(cayendo / 9.0, 0.0, 1.0))
	_aire = 0.0 if is_on_floor() else _aire + delta
	main.huellas.anda(0, main.endless.save.skin, global_position, yaw, is_on_floor() and get_floor_normal().y > 0.97, delta)
	# balanceo de la cámara y de los brazos
	if moving and is_on_floor():
		var pie: int = int(bob / PI)
		bob += delta * (sp * dir.length() * 2.2)
		if int(bob / PI) != pie:
			main.pasos.mio(sp > WALK * speed_mul * 1.2, crouching)
	var tb: float = Ajustes.parte("temblor")
	var by: float = sin(bob) * 0.035 * (tb if moving else 0.0)
	shake = maxf(0.0, shake - delta * 2.5)
	pivot.position = Vector3(randf_range(-1, 1) * shake * 0.03 * tb, eye_y + by, randf_range(-1, 1) * shake * 0.03 * tb)
	cam.rotation.z = lerpf(cam.rotation.z, -ix * 0.025 * tb, minf(1.0, delta * 8.0))
	var run: bool = moving and sp > WALK * speed_mul * 1.2
	cam.fov = lerpf(cam.fov, float(Ajustes.v.vision) + (4.0 * tb if run else 0.0), minf(1.0, delta * 7.0))
	cleaver.sway(delta, bob, 1.0 if moving and is_on_floor() else 0.0, 1.0 if run else 0.0, yaw, pitch, 0.0 if is_on_floor() else velocity.y)

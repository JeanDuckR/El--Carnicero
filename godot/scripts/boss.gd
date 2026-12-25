extends "res://scripts/enemy.gd"
## Jefes: el capataz ("jefe") y los dos del ático ("lider" y "escritor").
## Reglas de boss.js, jefes21.js y jefes22.js del juego original. Como allí, todo se cuenta en pasos de 1/60 s
## (un paso por cuadro de física) y las distancias por paso son metros.
## En cooperativo piensa solo en la pantalla del anfitrión. Lo que tiene que verse en todas va con _todos (enemy.gd), y los golpes
## en área (salto, lanzamientos) se resuelven en cada una con su propio jugador.

const PAGES := 6
const NAMES := {"jefe": "EL CAPATAZ (ZAHIR ROBINSON)", "lider": "GASPAR KERROL, LÍDER REBELDE", "escritor": "EL ESCRITOR (KIMEY PINTO)"}

# max_hp viene de enemy.gd
var step: Vector3 = Vector3.ZERO      # movimiento de este paso
var ticks: int = 0
var cdt: int = 60
var atk: int = 0                      # golpe en curso (20 pasos)
var hit_at: int = 0                   # pasos hasta que el golpe hace daño
var heavy: bool = false               # el golpe en curso es el mazazo del combo
var combo: int = 0
var combo_at: int = 0
var sl: int = 0                       # salto con golpe al suelo
var slcd: int = 0
var chg: int = 0                      # embestida
var chw: int = 0                      # aviso de la embestida
var ccd: int = 0
var charge_vel: Vector3 = Vector3.ZERO
var th: int = 180                     # espera para lanzar
var tw: int = 0                       # preparando el lanzamiento
var tr: int = 0                       # soltándolo
var rage: bool = false
var rg: int = 0                       # rugido
var sum1: bool = false
var sum2: bool = false
var sum_t: int = 0
var said_half: bool = false
var app: float = 0.0                  # el líder cae del techo
var landed: bool = false
var dropping: bool = false
var hit_t: int = 0
var gone: bool = false
# el escritor
var vuln: bool = false
var shown_hp: float = 0.0
var pages: Array = []
var page_a: float = 0.0
var page_r: float = 0.12
var drain_t: float = 0.0
var summon_t: int = 0
var ink_t: int = 0
var ink_w: int = 0
var cast: int = 0
var phase: String = "idle"
var phase_t: int = 0
var sd: float = 1.0
var said_immune: bool = false
var wander: float = 0.0
var moving: bool = false
var _anim_t: float = 0.0
var _warn: MeshInstance3D
var va: Vector3                   # por dónde se llega hasta la presa
var _strip: MeshInstance3D
var _aura: MeshInstance3D

func setup(m: Node, k: String, st: Dictionary, pos: Vector3) -> void:
	super.setup(m, k, st, pos)
	cd_max = float(st.get("cd", 62))      # aquí en pasos
	cdt = 60
	model.process_mode = Node.PROCESS_MODE_PAUSABLE      # el capataz espera desactivado, pero en la cinemática se mueve
	if k == "jefe":
		fall = "muerte_frente"            # la cámara de su muerte lo espera adelante
	if k == "escritor":
		page_a = randf() * 6.0
		_make_pages()
	wander = randf() * TAU
	model.eyes(1)

func apply_diff(d: Dictionary) -> void:
	super.apply_diff(d)
	max_hp = hp
	shown_hp = hp

func para_todos() -> Array:
	return ["_despierta", "_dice", "_grita", "_salta", "_corre", "_lanza", "_enfurece", "_rompe", "_rayo"]

func wake() -> void:
	if alert or dead or titere:
		return
	_todos("_despierta")

func _despierta() -> void:
	alert = true
	if kind == "lider":
		if app <= 0.0 and not landed:
			app = 72.0
		if not main.frases.hace_poco("lider_llega"):          # si no lo acaba de decir en la escena
			_dice("Gaspar Kerrol: \"Llegaste, cerdo. Mataste a todos los que confiaron en ti. Ahora te toca a ti.\"")
	elif kind == "escritor":
		main.hazards.puff(global_position + Vector3(0, 0.6, 0), 8)

func _dice(t: String, seg: float = 6.0) -> void:
	main.frases.di(t, seg, model)

func _grita() -> void:
	main.play3d("res://audio/sfx/grito.mp3", global_position, 2.0)

func _salta() -> void:                   # empieza el salto: 40 pasos después golpea el suelo
	sl = 54

func _corre() -> void:                   # aviso de la embestida
	chw = 14

func _lanza(k: String, from: Vector3, a: Array) -> void:
	for to in a:
		main.hazards.throw(k, self, from, to)

func _rayo(quien: int) -> void:
	main.hazards.beam(self, main.jugador(quien))

# ---------------------------------------------------------------- daño
func take_damage(a: float, from: Vector3, knock: float = 4.0, stun_secs: float = 0.0) -> void:
	if dead or gone:
		return
	if kind == "escritor" and not vuln:
		_immune()
		if not titere:
			wake()
			return
	if titere:                 # también le cuenta al anfitrión cuando no le hizo nada: así despierta
		main.coop.golpe(self, a, from, knock, stun_secs)
		return
	hit_t = 12
	if kind == "escritor" and phase != "back":
		phase = "back"
		phase_t = 40
	super.take_damage(a, from, knock, stun_secs)

## Cómo va la pelea, para quien entra en medio.
func foto_jefe() -> Array:
	var hay: int = 0
	for i in range(pages.size()):
		if pages[i].on:
			hay |= 1 << i
	return [rage, vuln, landed or app > 0.0, hay, snappedf(shown_hp, 0.01)]

func pon_jefe(a: Array) -> void:
	rage = a[0]
	vuln = a[1]
	landed = a[2]
	for i in range(pages.size()):
		pages[i].on = int(a[3]) & (1 << i) != 0
	shown_hp = float(a[4])
	if alert:
		page_r = 1.0

func sin_paginas() -> void:
	for p in pages:
		p.on = false
		p.node.visible = false

func die() -> void:
	for p in pages:
		if p.on:
			main.hazards.confetti(p.node.global_position)
		p.on = false
		p.node.visible = false
	_hide_marks()
	super.die()

# se va sin pelear (ya liberaste a 4 o más humanos)
func leave() -> void:
	gone = true
	main.hazards.puff(global_position + Vector3(0, 0.6, 0), 24)
	main.hazards.steam(global_position + Vector3(0, 1.2, 0), 9, Color(0.05, 0.05, 0.06))
	for p in pages:
		p.node.queue_free()
	pages = []
	queue_free()

func _immune() -> void:
	main.hazards.steam(global_position + Vector3(0, 1.2, 0), 4, Color(0.05, 0.02, 0.02))
	main.suena_en("protegido", global_position + Vector3(0, 1.2, 0))
	if not said_immune and global_position.distance_to(main.player.global_position) < 12.0:
		said_immune = true
		main.hud.say("Las páginas del diario protegen a Kimey Pinto. Destrúyelas primero.", 5.0)

# ---------------------------------------------------------------- páginas del diario
static var _page_tex: ImageTexture

func _page_texture() -> ImageTexture:
	if _page_tex != null:
		return _page_tex
	var img := Image.create(64, 80, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.85, 0.80, 0.69))
	var r := RandomNumberGenerator.new()
	r.seed = 21
	for y in range(9, 74, 5):
		var x := 5
		var yy := y
		while x < 58:
			yy = y + r.randi_range(-1, 1)
			for q in range(r.randi_range(2, 4)):
				img.set_pixel(x + q, yy, Color(0.14, 0.10, 0.08))
			x += r.randi_range(3, 5)
	for i in range(3):
		var c := Vector2(r.randi_range(10, 54), r.randi_range(10, 70))
		var rad := r.randf_range(2.0, 5.0)
		for y in range(80):
			for x in range(64):
				if Vector2(x, y).distance_to(c) < rad:
					img.set_pixel(x, y, Color(0.47, 0.04, 0.03))
	_page_tex = ImageTexture.create_from_image(img)
	return _page_tex

func _make_pages() -> void:
	var m := Tipos.plano(Color.WHITE, _page_texture())
	var quad := QuadMesh.new()
	quad.size = Vector2(0.3, 0.38)
	for i in range(PAGES):
		var n := Node3D.new()
		var mi := MeshInstance3D.new()
		mi.mesh = quad
		mi.material_override = m
		mi.visibility_range_end = 36.0
		n.add_child(mi)
		var glow: MeshInstance3D = main.hazards.glow(Color(1.0, 0.75, 0.45, 0.22), 0.7)
		n.add_child(glow)
		main.add_child(n)
		n.position = position + Vector3(0, 1.1, 0)
		pages.append({"node": n, "mesh": mi, "on": true})

func pages_left() -> int:
	var n := 0
	for p in pages:
		if p.on:
			n += 1
	return n

## Golpea páginas con un arma. Devuelve cuántas rompió. "ray" = disparo.
func hit_pages(from: Vector3, dir: Vector3, reach: float, arc: float, ray: bool) -> int:
	if kind != "escritor" or dead or gone:
		return 0
	var n := 0
	for p in pages:
		if not p.on:
			continue
		var g: Vector3 = p.node.global_position
		var dx: float = g.x - from.x
		var dz: float = g.z - from.z
		var d: float = maxf(0.01, Vector2(dx, dz).length())
		if ray:
			var along: float = dx * dir.x + dz * dir.z
			if along <= 0.0 or along > reach or absf(dx * dir.z - dz * dir.x) > 0.42 or not main.has_los(Vector3(from.x, 1.2, from.z), Vector3(g.x, 1.2, g.z)):
				continue
		elif d > reach + 0.35 or (dx * dir.x + dz * dir.z) / d < arc - 0.08:
			continue
		var i: int = pages.find(p)
		if titere:
			_rompe(i)
			main.coop.pide(["pagina", id, i])
		else:
			rompe(i, main.player)
		n += 1
		if ray:
			break
	return n

## Alguien le rompió una página.
func rompe(i: int, quien: Node3D) -> void:
	if i < 0 or i >= pages.size() or not pages[i].on or dead or gone:
		return
	_todos("_rompe", [i])
	model.hit(global_position - quien.global_position, 0.9)
	wake()
	if vuln:
		stun = 1.5
		model.loop("escritor_rodillas")

func _rompe(i: int) -> void:
	if i >= pages.size() or not pages[i].on:
		return
	var p: Dictionary = pages[i]
	p.on = false
	p.node.visible = false
	main.hazards.confetti(p.node.global_position)
	var left := pages_left()
	shown_hp = maxf(max_hp * 0.04, max_hp * float(left) / PAGES)
	if left == 0 and not vuln:
		vuln = true
		hp = maxf(1.0, max_hp * 0.75)
		shown_hp = hp
		_dice("Las páginas de Kimey Pinto se deshacen en el aire. Cae de rodillas... y se levanta furioso.")

# ---------------------------------------------------------------- IA
func _physics_process(delta: float) -> void:
	model.vel = Vector3.ZERO
	if titere:
		main.coop.mueve(self, delta)
		if not dead and not gone and not main.cine.active and not model.frozen:
			_cuentas()
		return
	if dead or gone or main.cine.active:
		return
	model.alert = alert
	model.frozen = stun > 0.0 and sl > 0      # aturdido en pleno salto: queda suspendido, como su cuenta
	var pl: CharacterBody3D = main.presa(self)
	var to: Vector3 = pl.global_position - global_position
	to.y = 0.0
	var d: float = to.length()
	if d > 34.0 and (kind != "jefe" or not alert):
		return
	step = Vector3.ZERO
	moving = false
	if pl.dead:
		return
	ticks += 1
	if not alert:
		if kind != "jefe":
			if d < 10.0 and main.has_los(global_position + Vector3(0, 1.4, 0), pl.global_position + Vector3(0, 1.2, 0)):
				wake()
			else:
				wander += randf_range(-0.1, 0.1)
				_move(Vector3(cos(wander), 0, sin(wander)), 0.01)
				_face(Vector3(cos(wander), 0, sin(wander)), 1.0)
				_apply(delta)
		return
	if stun > 0.0:
		stun -= delta
		atk = 0
		hit_at = 0
		if stun <= 0.0:
			_resume()
		_apply(delta)
		return
	if cdt > 0:
		cdt -= 1
	if hit_t > 0:
		hit_t -= 1
	if app > 0.0:
		return
	var dir: Vector3 = to / maxf(d, 0.001)
	va = _hacia(pl, dir, delta)
	if not (_extra_writer(d, dir) if kind == "escritor" else _extra(d, dir)):
		if kind == "escritor":
			_ai_writer(d, dir)
		else:
			_ai_brute(d, dir)
	_melee_tick()
	_apply(delta)

# en la pantalla de un invitado: solo las cuentas que se ven en el piso
func _cuentas() -> void:
	if sl > 0:
		sl -= 1
		if sl == 14:
			_slam()
	if chw > 0:
		chw -= 1
		_polvo()

func _polvo() -> void:
	if chw % 3 == 0:
		main.hazards.puff(global_position + Vector3(randf_range(-0.2, 0.2), 0.1, randf_range(-0.2, 0.2)), 2)

func _apply(delta: float) -> void:
	velocity.x = step.x * 60.0 + kb.x
	velocity.z = step.z * 60.0 + kb.z
	velocity.y = -4.0
	move_and_slide()
	if moving:
		var real: Vector3 = get_real_velocity()
		model.vel = Vector3(real.x - kb.x, 0, real.z - kb.z)
	kb = kb.lerp(Vector3.ZERO, minf(1.0, delta * 9.0))

# se le pasó el aturdimiento: sigue con lo que estaba haciendo
func _resume() -> void:
	model.stop("aturdido")
	model.stop("escritor_rodillas")
	if chw > 0:
		_anim("aviso", 14 - chw, true)
	elif tw > 0:
		_anim("lanzar", 28 - tw)
	elif ink_w > 0:
		_anim("tinta", 22 - ink_w)
	elif rg > 0:
		_anim("rugido", 80 - rg, true)

func _anim(n: String, from: int = 0, all: bool = false) -> void:
	model.act(model.fam + "_" + n, from, all)

func _move(dir: Vector3, per_tick: float) -> void:
	step += dir * per_tick
	moving = true

func _face(dir: Vector3, k: float = 0.2) -> void:
	rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), k)

func _cede() -> bool:
	return false

func _rodea() -> bool:
	return false

func _sees() -> bool:
	return main.has_los(global_position + Vector3(0, 1.4, 0), presa.global_position + Vector3(0, 1.2, 0))

# n = qué golpe; la animación empieza donde haga falta para que el arma llegue justo a los `wait` pasos
func _strike(wait: int, n: String) -> void:
	atk = 20
	hit_at = wait
	_anim(n, maxi(0, int(Rig.clips[model.fam + "_" + n].g) - wait))
	_avisa(wait / 60.0)
	main.eco("play3d", ["res://audio/sfx/gruido%d.mp3" % (randi() % 3 + 1), global_position, -4.0])

func _melee_tick() -> void:
	if atk > 0:
		atk -= 1
	if hit_at <= 0:
		return
	hit_at -= 1
	if hit_at > 0:
		return
	var pl: CharacterBody3D = presa
	var to: Vector3 = pl.global_position - global_position
	to.y = 0.0
	if to.length() > rng + 0.8 or not main.has_los(global_position + Vector3(0, 1.2, 0), pl.global_position + Vector3(0, 1.0, 0)):
		return
	var a: float = dmg
	if kind == "escritor" and not vuln:
		a = round(a * 1.6)
	if heavy:
		a = round(a * 1.35)
	pl.hurt(a, global_position, self, "", true, pl.TODO, to.normalized() * (0.7 if heavy else 0.0), heavy)

## Un parry también aturde a los jefes, aunque menos que a los demás, y les corta el combo o la embestida.
func parried(melee: bool, quien: Node3D = null) -> void:
	if titere:
		main.coop.devolvi(self, melee)
		return
	if quien == null:
		quien = main.player
	if not melee:
		main.eco("tracer", [quien.choque(), global_position + Vector3(0, 1.25, 0)])
		take_damage(3.0, quien.global_position, 0.0)
		return
	combo = 0
	if chg > 0:
		chg = 0
		model.gait = ""
	stun = maxf(stun, 0.9)
	model.hit(global_position - quien.global_position, 1.0)
	model.loop("aturdido", true, 6.0)

# ataques extra de capataz y líder; true = este paso ya está ocupado
func _extra(d: float, dir: Vector3) -> bool:
	if rg > 0:
		rg -= 1
		_face(dir, 1.0)
		return true
	if not rage and hp / max_hp < 0.35 and sl <= 0 and chg <= 0 and hit_at <= 0:
		_rage()
		return true
	if chw > 0:
		chw -= 1
		_face(dir, 1.0)
		_polvo()
		if chw == 0:
			model.gait = model.fam + "_embestida"
			charge_vel = dir * (1.25 if rage else 1.0) * 0.11
		return true
	if tw > 0:
		tw -= 1
		_face(dir, 1.0)
		if tw == 0:
			_throw()
			tr = 10
		return true
	if tr > 0:
		tr -= 1
	if rage:
		if cdt > 0 and randf() < 0.5:
			cdt -= 1
		if d > rng * 0.8 and chg <= 0 and sl <= 0 and hit_at <= 0:
			_move(va, spd / 60.0 * 0.35)
	# combo: hasta dos golpes más; el último es un mazazo
	if combo > 0 and atk <= 0 and hit_at <= 0 and sl <= 0 and chg <= 0 and ticks >= combo_at:
		if d < rng * 1.2:
			combo -= 1
			heavy = combo == 0
			_strike(9, "mazazo" if heavy else "golpe2")
			cdt = int(cd_max)
			combo_at = ticks + 37
			_face(dir, 1.0)
			return true
		combo = 0
	# lanzamiento a media distancia
	if th > 0:
		th -= 1
	elif d > 5.0 and d < 13.0 and sl <= 0 and chg <= 0 and hit_at <= 0 and atk <= 0 and _sees():
		tw = 28
		_anim("lanzar")
		th = 200 if rage else 320
		_todos("_grita")
		return true
	return false

func _ai_brute(d: float, dir: Vector3) -> void:
	var speed: float = spd / 60.0
	_face(dir if lo_ve or va == Vector3.ZERO else va)
	if sl > 0:
		sl -= 1
		if sl == 14:
			_slam()
		return
	if slcd > 0:
		slcd -= 1
	if d < 5.2 and d > 1.6 and slcd <= 0 and chg <= 0 and hit_at <= 0:
		_todos("_salta")
		_anim("salto", 0, true)
		slcd = 400 if kind == "jefe" else 420
		_todos("_grita")
		return
	_summons()
	if kind == "lider" and not said_half and hp / max_hp < 0.5:
		said_half = true
		_todos("_dice", ["Gaspar Kerrol: \"Te abrimos la puerta de las jaulas... y nos encerraste en una peor.\""])
	if chg > 0:
		chg -= 1
		step += charge_vel
		moving = true
		if d < 1.5 and hit_at <= 0 and cdt <= 0:
			cdt = int(cd_max)
			heavy = false
			_strike(6, "golpe_carga")
		if chg == 0:
			model.gait = ""
		return
	if ccd > 0:
		ccd -= 1
	if d > 3.0 and d < 9.0 and ccd <= 0 and hit_at <= 0 and _sees():
		chg = 38
		ccd = 330
		_todos("_corre")
		_anim("aviso", 0, true)
		_todos("_grita")
		return
	if d > rng * 0.8 or not lo_ve:
		_move(va, speed)
	if d < rng and cdt <= 0 and hit_at <= 0 and lo_ve:
		cdt = int(cd_max)
		heavy = false
		_strike(14, "golpe1")
		combo = 2 if randf() < (0.7 if rage else 0.45) else 0
		combo_at = ticks + 37

func _summons() -> void:
	var f: float = hp / max_hp
	if kind == "jefe":
		if not sum1 and f < 0.7:
			sum1 = true
			main.call_suits()
		elif not sum2 and f < 0.35:
			sum2 = true
			main.call_suits()
		else:
			sum_t += 1
			if sum_t > 1500:
				sum_t = 0
				if main.minions(["traje", "trajep"]) < 2:
					main.call_suits()
		return
	if not sum1 and f < 0.7:
		sum1 = true
		if main.call_rebels(self, ["club", "navaja"]) > 0:
			_todos("_dice", ["Gaspar Kerrol: \"¡Rebeldes! ¡Al cerdo!\"", 5.0])
	elif not sum2 and f < 0.35:
		sum2 = true
		if main.call_rebels(self, ["cuchillo", "club"]) > 0:
			_todos("_dice", ["Gaspar Kerrol: \"¡Todavía quedamos algunos!\"", 5.0])
	else:
		sum_t += 1
		if sum_t > 1500:
			sum_t = 0
			if main.minions(["basic", "club", "navaja", "cuchillo"]) < 2:
				main.call_rebels(self, ["navaja"])

func _extra_writer(d: float, dir: Vector3) -> bool:
	if not vuln:
		if pages_left() <= 3:
			drain_t += 0.6
		return false
	if not rage:
		_rage()
		return true
	if rg > 0:
		rg -= 1
		_face(dir, 1.0)
		return true
	if ink_w > 0:
		ink_w -= 1
		cast = 6
		_face(dir, 1.0)
		if ink_w == 0:
			_throw()
		return true
	ink_t += 1
	if ink_t >= 100 and d > 2.0 and d < 12.0 and _sees():
		ink_t = 0
		ink_w = 22
		_anim("tinta")
		return true
	if phase == "lunge" or phase == "back":
		_move(dir * (-1.0 if phase == "back" else 1.0), spd / 60.0 * 0.6)
	if cdt > 0 and randf() < 0.4:
		cdt -= 1
	return false

func _ai_writer(d: float, dir: Vector3) -> void:
	var speed: float = spd / 60.0
	var pl: CharacterBody3D = presa
	_face(dir, 0.35)
	if cast > 0:
		cast -= 1
	if not vuln:
		# drena a distancia
		drain_t += 1.0
		if drain_t >= 80.0:
			drain_t = 0.0
			if d < 13.0 and _sees():
				var dm: float = maxf(2.0, round(5.0 * float(main.dif_d.get("dmg", 1.0))))
				pl.hurt(round(dm * 1.6), global_position, self)
				_todos("_rayo", [main.clave_de(pl)])
				cast = 30
				_anim("drena")
		# invoca poseídos
		summon_t += 1
		if summon_t >= 840:
			summon_t = 0
			if main.minions(["basic"]) < 4 and main.call_rebels(self, ["basic", "basic"]) > 0:
				cast = 40
				_anim("invoca")
	model.gait = "escritor_acecho" if phase == "idle" or phase == "stalk" else ("escritor_correr" if phase == "lunge" else "")
	var side_dir := Vector3(-dir.z, 0, dir.x) * sd
	if phase == "idle" or phase == "stalk":
		if phase == "idle":
			phase = "stalk"
			phase_t = 60 + randi() % 70
			sd = 1.0 if randf() < 0.5 else -1.0
		var rad: float = 1.0 if d > 4.6 else (-1.0 if d < 3.0 else 0.0)
		var zig: float = sin(ticks * 0.15) * 0.6
		if lo_ve:
			_move(side_dir + dir * rad * 0.8 + side_dir * zig, speed * 1.25)
		else:                                            # te escondiste: deja de dar vueltas y va a buscarte
			_move(va, speed * 1.25)
		if randf() < 0.01:
			sd = -sd
		phase_t -= 1
		if phase_t <= 0 and _sees():
			phase = "lunge"
			phase_t = 34
	elif phase == "lunge":
		_move(dir, speed * 2.7)
		phase_t -= 1
		if d < 1.25 and cdt <= 0 and hit_at <= 0:
			cdt = int(cd_max)
			heavy = false
			_strike(5, "ataque1")
			phase = "back"
			phase_t = 46
		elif phase_t <= 0:
			phase = "back"
			phase_t = 30
	else:
		_move(-dir, speed * 1.5)
		phase_t -= 1
		if phase_t <= 0:
			phase = "stalk"
			phase_t = 50 + randi() % 80
			sd = 1.0 if randf() < 0.5 else -1.0

func _rage() -> void:
	rg = 80
	_anim("rugido", 0, true)
	_todos("_enfurece")

func _enfurece() -> void:
	rage = true
	var line: String = {
		"jefe": "Capataz Zahir Robinson: \"¡Basta de juegos, cuarenta y siete! ¡Esta fábrica es MÍA!\"",
		"lider": "Gaspar Kerrol: \"¡No me vas a quitar nada más!\"",
		"escritor": "Kimey Pinto: \"¡Mis páginas! ¡Me las vas a pagar con sangre!\""}[kind]
	_dice(line)
	_grita()
	main.suena_en("furia", global_position)
	main.hazards.wave(global_position, 0.7, Color(1.0, 0.23, 0.12))
	main.hazards.spark(global_position + Vector3(0, 1.2, 0), 24, Color(1.0, 0.45, 0.15))
	if global_position.distance_to(main.player.global_position) < 12.0:
		main.player.shake = 0.8

# cada pantalla se ocupa de su jugador
func _slam() -> void:
	main.hazards.slam(global_position)
	var pl: CharacterBody3D = main.player
	var to: Vector3 = pl.global_position - global_position
	to.y = 0.0
	var d: float = to.length()
	const R := 5.6
	if d < R:
		var mx: float = round(34.0 * dmg / 27.0)
		pl.hurt(maxf(4.0, round(mx * (1.0 - d / (R + 1.8)))), global_position, self, "", false, pl.FRENA, to.normalized() * 0.8)

func _throw() -> void:
	var pl: CharacterBody3D = presa
	var k: String = "m" if kind == "lider" else ("i" if kind == "escritor" else "c")
	var lead: float = (22.0 if k == "m" else 12.0) / 60.0
	var at: Vector3 = pl.global_position + Vector3(pl.velocity.x, 0, pl.velocity.z) * lead
	var dx: float = at.x - global_position.x
	var dz: float = at.z - global_position.z
	var d: float = maxf(1.0, Vector2(dx, dz).length())
	var a0: float = atan2(dx, dz)
	var fan: Array = [-0.24, 0.0, 0.24] if k == "i" else ([-0.15, 0.15] if k == "c" and rage else [0.0])
	_todos("_lanza", [k, global_position, fan.map(func(da): return global_position + Vector3(sin(a0 + da) * d, 0, cos(a0 + da) * d))])

# ---------------------------------------------------------------- cada cuadro
func _process(delta: float) -> void:
	if dead or gone:
		return
	_anim_t += delta
	if kind == "escritor":
		_update_pages(delta)
	if main.cine.active and main.cine.kind != "jefes":
		return
	if app > 0.0:      # el líder cae del techo: toca el piso en el paso 24
		if not dropping:
			dropping = true
			model.act("lider_entrada", 72.0 - app, true, 0.0)      # sin mezcla: ya empieza arriba
		app = maxf(0.0, app - delta * 60.0)
		if app <= 48.0 and not landed:
			landed = true
			main.hazards.puff(global_position + Vector3(0, 0.1, 0), 18)
			main.suena_en("aterriza", global_position)
			_grita()
			if global_position.distance_to(main.player.global_position) < 14.0:
				main.player.shake = 0.9
	_marks(_anim_t)

func _update_pages(delta: float) -> void:
	page_a += delta * 0.85
	if alert and page_r < 1.0 and not main.cine.active:
		page_r = minf(1.0, page_r + delta / 1.4)
	var tt: float = _anim_t
	for i in range(pages.size()):
		var p: Dictionary = pages[i]
		p.node.visible = visible and p.on
		if not p.node.visible:
			continue
		var a: float = page_a + i * TAU / PAGES
		var r: float = 0.25 + (1.55 + 0.22 * sin(tt * 1.3 + i * 1.7)) * page_r
		p.node.position = global_position + Vector3(sin(a) * r, 1.05 + (0.25 + 0.3 * sin(tt * 1.9 + i * 2.1)) * page_r, cos(a) * r)
		p.mesh.rotation = Vector3(sin(tt * 3.0 + i) * 0.35, a + PI / 2.0 + sin(tt * 2.2 + i) * 0.3, sin(tt * 2.7 + i * 1.3) * 0.25)

func _hide_marks() -> void:
	for n in [_warn, _strip, _aura]:
		if n != null:
			n.visible = false

# avisos en el piso (golpe al suelo y embestida) y aura de furia
func _marks(tt: float) -> void:
	if sl > 14 and app <= 0.0:
		if _warn == null:
			_warn = Magia.marca(Magia.AVISO, Color(1.0, 0.07, 0.02), Vector2(5.6, 5.6))
			add_child(_warn)
		_warn.visible = true
		_warn.position.y = 0.06 - position.y
		Magia.llena(_warn, minf(1.0, (54.0 - sl) / 40.0))
	elif _warn != null:
		_warn.visible = false
	if chw > 0:
		if _strip == null:
			_strip = Magia.marca(Magia.FRANJA, Color(1.0, 0.07, 0.02), Vector2(0.42, 2.3))
			add_child(_strip)
		_strip.visible = true
		_strip.position = Vector3(0, 0.07 - position.y, -2.3)
	elif _strip != null:
		_strip.visible = false
	if rage:
		if _aura == null:
			_aura = Est.halo(Color(0.40, 0.055, 0.02), 2.9, 1.05)
			_aura.position.y = 1.05
			add_child(_aura)
		_aura.visible = true
		_aura.scale = Vector3.ONE * (1.0 + 0.08 * sin(tt * 7.0))
		if randf() < 0.5:
			main.hazards.ember(global_position + Vector3(randf_range(-0.35, 0.35), randf_range(0.3, 1.8), randf_range(-0.35, 0.35)))

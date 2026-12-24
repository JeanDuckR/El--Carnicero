extends Node3D
## Cuadros (mirada fija y susto), retrato del gerente con su hueco y rincón secreto.
## Reglas copiadas de cuadros21.js, cuadro22.js y rincon22.js del juego original.

const HARD := ["dificil", "pesadilla"]
const STAGE_AT := [0.2, 0.4, 0.6, 0.8, 0.95, 1.0]

var main: Node
var G: Dictionary
var scare: CanvasLayer
# cada cuadro: {p, n, node, mat, cursed, gz, used, boss}
var paints: Array = []
var boss_paint: Dictionary = {}
var target: Dictionary = {}
var hole: Node3D
var debris: Node3D
var open: bool = false
var fallen: bool = false
var room: Node3D
var posters: Array = []          # {mat, node, tex, cursed, pos, n}
var flames: Array = []
var neon: Label3D
var radio: AudioStreamPlayer
var in_room: bool = false
var need: float = 300.0
var looked: float = 0.0
var outside: float = 0.0
var stage: int = 0
var over: bool = false
var quit_enabled: bool = true
var glitch_t: float = 0.0
var whisper_t: float = 0.0

func setup(m: Node) -> void:
	main = m
	var f := FileAccess.open("res://data/cuadros.json", FileAccess.READ)
	G = JSON.parse_string(f.get_as_text())
	need = float(G.sala.espera)
	scare = CanvasLayer.new()
	scare.set_script(load("res://scripts/scare.gd"))
	scare.main = m
	add_child(scare)
	for i in range(G.cuadros.size()):
		var c: Dictionary = G.cuadros[i]
		var n := Vector3(c.nx, 0, c.nz)
		paints.append(_painting(Vector3(c.x, 1.72, c.z) + n * 0.03, n, load("res://arte/cuadro%d.png" % i), load("res://arte/cuadro%d_m.png" % i)))
	var g: Dictionary = G.gerente
	boss_paint = _painting(Vector3(g.x, 1.72, float(g.z) + 0.03), Vector3(0, 0, 1), load("res://arte/gerente.png"), load("res://arte/gerente_m.png"))
	boss_paint.boss = true
	var dirs := {"s": Vector3(0, 0, 1), "n": Vector3(0, 0, -1), "e": Vector3(1, 0, 0), "w": Vector3(-1, 0, 0)}
	for d in G.deco:
		var nd: Vector3 = dirs[d.f]
		_painting(Vector3(d.x, 1.72, d.z) + nd * 0.02, nd, load("res://arte/deco_%s.png" % d.k), null)

func start(dif: String) -> void:
	# el retrato del gerente solo está maldito en Difícil o Pesadilla
	if HARD.has(dif) and not paints.has(boss_paint):
		paints.append(boss_paint)

func _painting(pos: Vector3, n: Vector3, tex: Texture2D, cursed: Texture2D) -> Dictionary:
	var node := Node3D.new()
	node.position = pos
	node.rotation.y = atan2(n.x, n.z)
	add_child(node)
	var frame: Node3D = Est.pieza("marco")
	frame.position.z = -0.028          # el respaldo toca la pared
	node.add_child(frame)
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.78, 0.98)
	mi.mesh = q
	mi.position.z = 0.006
	var m := Tipos.solido(Color(0.7, 0.7, 0.7), 0.85, Color.BLACK, 0.0, tex)
	mi.material_override = m
	node.add_child(mi)
	return {"p": pos, "n": n, "node": node, "mat": m, "cursed": cursed, "gz": 0.0, "used": false, "boss": false}

# ---------------------------------------------------------------- mirada fija
func _gaze(delta: float) -> void:
	target = {}
	var cam: Camera3D = main.player.cam
	var eye: Vector3 = cam.global_position
	var fwd: Vector3 = -cam.global_transform.basis.z
	for p in paints:
		if p.used:
			continue
		var pos: Vector3 = p.p
		if absf(pos.x - eye.x) > 4.4 or absf(pos.z - eye.z) > 4.4:
			if p.gz > 0.0:
				p.gz = 0.0
				p.mat.emission = Color(0, 0, 0)
			continue
		var at := Vector3(pos.x, clampf(eye.y, 1.3, 2.1), pos.z)
		var v: Vector3 = at - eye
		var d: float = v.length()
		var n: Vector3 = p.n
		var front: float = (eye.x - pos.x) * n.x + (eye.z - pos.z) * n.z
		var looking: bool = d < 4.2 and front > 0.25 and v.dot(fwd) / d > (0.84 if d < 1.9 else 0.93) and main.has_los(eye, at + n * 0.3)
		p.gz = p.gz + delta if looking else maxf(0.0, p.gz - delta * 2.0)
		if p.gz >= 0.5 and looking:
			target = p
		var e: float = minf(1.0, p.gz / 0.9)
		p.mat.emission = Color(0.22 * e, 0.07 * e, 0.04 * e)

func observe(p: Dictionary) -> void:
	if p.used or scare.active:
		return
	p.used = true
	target = {}
	if p.boss:                         # durante el susto se lee lo del cuarto escondido
		var l: Array = ["res://audio/susto/radio.wav"]
		for k in ["rincon", "carton", "carton_b", "colchon", "sillon"]:
			l.append_array(Est.archivos(k))
		for c in G.carteles:
			l.append_array(["res://arte/cartel_%s.jpg" % c.k, "res://arte/cartel_%s_m.jpg" % c.k])
		Est.adelanta(l)
	scare.paint_scare(p.cursed, _after_scare.bind(p))

func _after_scare(p: Dictionary) -> void:
	p.mat.albedo_texture = p.cursed
	p.mat.emission_texture = p.cursed
	p.mat.emission = Color(0.06, 0.01, 0.01)
	main.player.shake = 1.0
	main.progress.unlock("cuadro")
	if p.boss:
		_open_hole()
	else:
		main.hud.say("El cuadro ya no es el mismo...", 4.0)

# ---------------------------------------------------------------- hueco del gerente
func _open_hole() -> void:
	open = true
	var g: Dictionary = G.gerente
	var x: float = g.x
	var z: float = g.z
	hole = Node3D.new()
	hole.position = Vector3(x, 1.72, z + 0.01)
	add_child(hole)
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.84, 1.06)
	mi.mesh = q
	mi.material_override = Tipos.mezcla(Color.WHITE, load("res://arte/hueco.png"))
	hole.add_child(mi)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.35, 0.75)
	light.omni_range = 2.6
	light.light_energy = 0.9
	light.position.z = 0.35
	hole.add_child(light)
	debris = Node3D.new()
	add_child(debris)
	var dust := Figure.mat(Color(0.7, 0.67, 0.6), 1.0)
	for i in range(9):
		var s: float = randf_range(0.04, 0.13)
		var b := Figure.box(debris, Vector3(s, s * 0.6, s * 1.2), Vector3(x + randf_range(-0.55, 0.55), s * 0.3, z + randf_range(0.15, 0.65)), dust)
		b.rotation = Vector3(randf(), randf() * 3.0, randf())
	# el cuadro se suelta, se inclina y cae
	var node: Node3D = boss_paint.node
	var tw := create_tween()
	tw.tween_property(node, "rotation:x", 0.38, 0.2)
	tw.parallel().tween_property(node, "position", Vector3(x, 1.66, z + 0.15), 0.2)
	tw.tween_property(node, "position", Vector3(x, 0.54, z + 0.17), 0.39).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(node, "rotation:x", -0.27, 0.39)
	tw.tween_callback(func():
		fallen = true
		main.suena("cuadro_cae"))
	_build_room()
	main.hud.say("El cuadro se suelta de la pared y cae. Detrás hay un hueco...", 4.5)

func enter() -> void:
	var s: Array = G.sala.salida
	main.player.global_position = Vector3(s[0], 0.05, float(s[1]) - 0.35)
	main.player.velocity = Vector3.ZERO
	main.player.yaw = 0.0
	main.player.pitch = 0.0
	main.hud.say("Un cuarto escondido. Huele a encierro... y a perfume barato.", 4.5)

func leave() -> void:
	var s: Array = G.sala.entrada
	main.player.global_position = Vector3(s[0], 0.05, s[1])
	main.player.velocity = Vector3.ZERO
	main.player.yaw = PI
	main.hud.say("Vuelves a la oficina del gerente.", 3.0)

func candidates(c: Array) -> void:
	if open and fallen:
		var g: Dictionary = G.gerente
		c.append({"x": g.x, "z": float(g.z) + 0.7, "r": 1.3, "t": "[E] Trepar por el hueco", "f": enter})
	if room != null:
		var s: Array = G.sala.salida
		c.append({"x": s[0], "z": s[1], "r": 1.1, "t": "[E] Volver a la oficina por la rejilla", "f": leave})

# ---------------------------------------------------------------- rincón secreto
const VELAS := [[105.2, 2.6, 0.16], [105.6, 2.55, 0.10], [106.6, 2.6, 0.13], [107.4, 2.55, 0.18], [108.4, 2.6, 0.09], [108.8, 2.55, 0.14]]      # x, z, alto: igual que en rincon.py

# pared, piso o techo del cuarto: un plano de `t` metros con la textura cada `cada` metros, apoyada en el borde de abajo
func _cara(tex_name: String, energy: float, en: Vector3, giro: Vector3, t: Vector2, cada: float) -> void:
	var m := Tipos.orm(load("res://modelos/est/%s_c.jpg" % tex_name), load("res://modelos/est/%s_n.png" % tex_name), null, 0.9)
	m.uv1_scale = Vector3(t.x / cada, t.y / cada, 1.0)
	m.uv1_offset = Vector3(0.0, 1.0 - t.y / cada, 0.0)
	m.emission_enabled = true
	m.emission_texture = m.albedo_texture
	m.emission_energy_multiplier = energy
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = t
	mi.mesh = q
	mi.material_override = m
	mi.position = en
	mi.rotation_degrees = giro
	room.add_child(mi)

func _build_room() -> void:
	if room != null:
		return
	var _leidos: Array = Est.recoge()
	room = Node3D.new()
	add_child(room)
	var s: Dictionary = G.sala
	var x0: float = s.x0
	var z0: float = s.z0
	var x1: float = s.x1
	var z1: float = s.z1
	var h: float = s.h
	var cx: float = (x0 + x1) / 2.0
	var cz: float = (z0 + z1) / 2.0
	# cajas invisibles que frenan al jugador y, por dentro, un plano con la textura bien puesta (el zócalo abajo)
	for b in [[Vector3(cx, -0.2, cz), Vector3(x1 - x0, 0.4, z1 - z0)], [Vector3(cx, h + 0.2, cz), Vector3(x1 - x0, 0.4, z1 - z0)],
			[Vector3(cx, h / 2.0, z0 + 0.15), Vector3(x1 - x0, h, 0.3)], [Vector3(cx, h / 2.0, z1 - 0.15), Vector3(x1 - x0, h, 0.3)],
			[Vector3(x0 + 0.15, h / 2.0, cz), Vector3(0.3, h, z1 - z0)], [Vector3(x1 - 0.15, h / 2.0, cz), Vector3(0.3, h, z1 - z0)]]:
		main._body_box(room, b[0], b[1], null, 1)
	_cara("s_parquet", 0.3, Vector3(cx, 0, cz), Vector3(-90, 0, 0), Vector2(x1 - x0, z1 - z0), 2.4)
	_cara("s_techo_ger", 0.12, Vector3(cx, h, cz), Vector3(90, 0, 0), Vector2(x1 - x0, z1 - z0), 2.4)
	_cara("s_gerencia", 0.42, Vector3(cx, h / 2.0, z0 + 0.3), Vector3.ZERO, Vector2(x1 - x0, h), 3.0)
	_cara("s_gerencia", 0.42, Vector3(cx, h / 2.0, z1 - 0.3), Vector3(0, 180, 0), Vector2(x1 - x0, h), 3.0)
	_cara("s_gerencia", 0.42, Vector3(x0 + 0.3, h / 2.0, cz), Vector3(0, 90, 0), Vector2(z1 - z0, h), 3.0)
	_cara("s_gerencia", 0.42, Vector3(x1 - 0.3, h / 2.0, cz), Vector3(0, -90, 0), Vector2(z1 - z0, h), 3.0)
	# carteles
	for c in G.carteles:
		var n := Vector3(c.nx, 0, c.nz)
		var mi := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(c.w, c.h)
		mi.mesh = q
		mi.position = Vector3(c.x, c.y, c.z) + n * 0.005
		mi.rotation.y = atan2(n.x, n.z)
		var tex: Texture2D = load("res://arte/cartel_%s.jpg" % c.k)
		var m := Tipos.plano(Color(0.87, 0.87, 0.87), tex)
		mi.material_override = m
		room.add_child(mi)
		posters.append({"mat": m, "tex": tex, "cursed": load("res://arte/cartel_%s_m.jpg" % c.k), "pos": mi.position, "n": n})
	neon = Label3D.new()
	neon.text = "♡ WAIFU ♡"
	neon.font_size = 96
	neon.pixel_size = 0.0028
	neon.modulate = Color(1.0, 0.48, 0.82)
	neon.outline_modulate = Color(0.6, 0.05, 0.4)
	neon.outline_size = 18
	neon.position = Vector3(107, 2.5, z0 + 0.34)
	room.add_child(neon)
	var light := OmniLight3D.new()
	light.position = Vector3(cx, 2.3, cz)
	light.omni_range = 6.0
	light.light_energy = 0.9
	light.light_color = Color(1.0, 0.5, 0.8)
	room.add_child(light)
	# mesa con radio, velas, latas, pizza, rejilla y cinta de los afiches (herramientas/estructuras/rincon.py), silla, cajas y colchón
	main._body_box(room, Vector3(105.2, 0.45, 6.85), Vector3(0.9, 0.05, 0.55), null, 8)
	for o in [["rincon", 107.0, 5.0, 0.0, 1.0], ["carton_b", 109.2, 2.75, -20.0, 1.0], ["carton", 109.25, 3.3, 8.0, 1.0], ["carton", 109.2, 2.9, 24.0, 1.0], ["colchon", 108.6, 6.95, 90.0, 0.8]]:
		var it: Node3D = Est.pieza(o[0])
		it.position = Vector3(o[1], 0.35 if o[0] == "carton" and o[3] > 20.0 else 0.0, o[2])
		it.rotation_degrees.y = o[3]
		it.scale = Vector3.ONE * o[4]
		room.add_child(it)
	var chair: StaticBody3D = main._body_box(room, Vector3(108.5, 0.44, 5.4), Vector3(0.56, 0.1, 0.55), null, 8)
	Art.hide_visuals(chair)
	chair.rotation.y = 0.35 + PI
	var seat: Node3D = Est.pieza("sillon")
	seat.position.y = -0.44
	chair.add_child(seat)
	var fire := Figure.mat(Color(1.0, 0.85, 0.5), 0.5, Color(1.0, 0.72, 0.30))
	for p in VELAS:
		var f := Node3D.new()
		f.position = Vector3(p[0], p[2] + 0.004, p[1])
		room.add_child(f)
		Figure.ball(f, 0.012, Vector3(0, 0.024, 0), fire, Vector3(1.0, 2.1, 1.0))
		var brillo := Est.halo(Color(0.60, 0.27, 0.07), 0.34)
		brillo.position.y = 0.03
		f.add_child(brillo)
		flames.append(f)
	# resplandor detrás de la rejilla de salida
	Figure.box(room, Vector3(0.54, 0.30, 0.004), Vector3(107, 0.24, z1 - 0.302), Figure.mat(Color(0.25, 0.06, 0.17), 0.6, Color(0.30, 0.05, 0.18)))
	radio = AudioStreamPlayer.new()
	var wav: AudioStreamWAV = load("res://audio/susto/radio.wav")
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = int(wav.get_length() * wav.mix_rate)
	radio.stream = wav
	radio.volume_db = -11.0
	radio.bus = "Musica"
	room.add_child(radio)

func _cursed(on: bool) -> void:
	for p in posters:
		p.mat.albedo_texture = p.cursed if on else p.tex

func _set_stage() -> void:
	var st: int = 0
	for i in range(STAGE_AT.size()):
		if looked >= need * STAGE_AT[i]:
			st = i + 1
	if st <= stage:
		return
	stage = st
	match st:
		1: main.hud.say("La canción de la radio se desafina un poco.", 4.0)
		2: main.hud.say("\"¿Sigues aquí?\" — algo susurra detrás del papel tapiz.", 5.0)
		3: main.hud.say("Las chicas de los carteles ya no sonríen igual.", 5.0)
		4:
			main.hud.say("\"Ellas también te miran, cerdo.\"", 6.0)
			_cursed(true)
			scare.sound("susurro", 6.0)
			main.player.shake = 1.0
		5: main.hud.say("", 0.1)

func _final() -> void:
	over = true
	radio.stop()
	# el progreso se borra apenas empieza el susto (aunque cierren el juego a la fuerza)
	main.progress.secret_punish()
	var imgs: Array = []
	for p in posters.slice(0, 4):
		imgs.append(p.cursed)
	imgs.shuffle()
	scare.room_scare(imgs, _kick)

func _kick() -> void:
	if quit_enabled:
		get_tree().quit()

func tick(delta: float) -> void:
	_gaze(delta)
	if room == null:
		return
	var s: Dictionary = G.sala
	var p: Vector3 = main.player.global_position
	in_room = p.x > s.x0 and p.x < s.x1 and p.z > s.z0 and p.z < s.z1
	var k: float = minf(1.0, looked / need)
	if in_room and not over and stage < 5:
		if not radio.playing:
			radio.play()
		radio.pitch_scale = 1.0 - k * 0.05 + (randf_range(-0.06, 0.03) * k if k > 0.4 else 0.0)
	elif radio.playing:
		radio.stop()
	if not in_room:
		if looked > 0.0 and not over:
			outside += delta
			if outside > 20.0:
				looked = 0.0
				stage = 0
				_cursed(false)
		return
	outside = 0.0
	if over:
		return
	neon.modulate = Color(1.0, 0.12, 0.1) if stage >= 4 else Color(1.0, 0.48, 0.82)
	neon.modulate.a = randf_range(0.2, 0.5) if randf() < 0.01 + stage * 0.035 else 1.0
	for f in flames:
		var v: float = randf_range(0.85, 1.1)
		f.scale = Vector3(v, v, v)
	var cam: Camera3D = main.player.cam
	var eye: Vector3 = cam.global_position
	var fwd: Vector3 = -cam.global_transform.basis.z
	var looking: bool = false
	for q in posters:
		var at: Vector3 = q.pos
		var v3: Vector3 = at - eye
		var d: float = v3.length()
		if d < 6.5 and d > 0.05 and v3.dot(fwd) / d > 0.93 and q.n.dot(eye - at) > 0.0:
			looking = true
	looked = looked + delta if looking else maxf(0.0, looked - delta / 3.0)
	if stage == 3:
		glitch_t -= delta
		if glitch_t <= 0.0:
			_cursed(false)
			if randf() < delta * 0.4:
				var q2: Dictionary = posters[randi() % posters.size()]
				q2.mat.albedo_texture = q2.cursed
				glitch_t = 0.2
	if stage >= 2 and stage < 5:
		whisper_t -= delta
		if whisper_t <= 0.0:
			whisper_t = randf_range(4.0, 14.0 - stage * 2.0)
			scare.sound("susurro", float(stage) * 2.0 - 4.0)
	_set_stage()
	if stage >= 6:
		_final()

extends Node3D
## Autoprueba de las animaciones:  -- --animaciones=<carpeta>
## Mide que los pies no patinen, que el arma esté adelante cuando el golpe hace daño y que los muertos queden en el suelo.
## También guarda hojas de cuadros para mirarlas. Con --arma=mazo (o la que sea) solo saca de cerca los ataques de esa arma,
## con --cine=llegada (muerte, jefes, fuga, revolucion, carnicero, playa) los cuadros de esa cinemática y con --desfile=1 (a 4) un video de muestra.

const AT := Vector3(0, 200, 0)       # lejos del mapa
const CELL := Vector2i(150, 190)
var main: Node
var dir: String
var cam: Camera3D
var bad: int = 0

func _check(ok: bool, what: String) -> void:
	print("  ", "OK   " if ok else "FALLA", " ", what)
	if not ok:
		bad += 1

func run(m: Node, d: String) -> void:
	main = m
	dir = d
	DirAccess.make_dir_recursive_absolute(dir)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--cine="):
			process_mode = Node.PROCESS_MODE_ALWAYS
			await _film(a.substr(7))
			get_tree().quit()
			return
	main.process_mode = Node.PROCESS_MODE_DISABLED
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--arma="):
			for c in main.find_children("*", "CanvasLayer", true, false):
				c.visible = false
			for k in a.substr(7).split(","):
				await _closeup(k)
			get_tree().quit()
			return
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.42, 0.43, 0.46)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.78, 0.85)
	env.ambient_light_energy = 0.8
	cam = Camera3D.new()
	cam.environment = env
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 2.75
	add_child(cam)
	cam.current = true
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.8, 0.7, 0)
	sun.light_energy = 1.1
	add_child(sun)
	var img := Image.create(64, 64, false, Image.FORMAT_RGB8)
	for y in range(64):
		for x in range(64):
			img.set_pixel(x, y, Color(0.3, 0.31, 0.33) if (x < 32) == (y < 32) else Color(0.37, 0.38, 0.4))
	var fm := Figure.mat(Color.WHITE)
	fm.albedo_texture = ImageTexture.create_from_image(img)
	fm.uv1_triplanar = true
	fm.uv1_world_triplanar = true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--desfile="):
			for c in main.find_children("*", "CanvasLayer", true, false):
				c.visible = false
			fm.uv1_world_triplanar = false    # cada personaje lleva su piso, que corre por debajo
			sun.light_energy = 1.5
			await _parade(int(a.substr(10)), fm)
			get_tree().quit()
			return
	var floor_mi := Figure.box(self, Vector3(60, 0.1, 60), AT - Vector3(0, 0.05, 0), fm)
	floor_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var t0: int = Time.get_ticks_msec()
	_feet()
	_strikes()
	_deaths()
	print("      medidas: %d ms" % (Time.get_ticks_msec() - t0))
	for c in main.find_children("*", "CanvasLayer", true, false):
		c.visible = false
	await _sheets()
	await _hands()
	print("ANIMACIONES: %d fallas" % bad)
	get_tree().quit(1 if bad > 0 else 0)

func _rig(k: String) -> Rig:
	var r := Rig.new(k)
	r.position = AT
	add_child(r)
	r.set_process(false)
	r.alert = true
	return r

# avanza `n` pasos de 1/60 s moviendo el cuerpo a `v`; llama a `each` en cada paso
func _run(r: Rig, n: int, v: Vector3, each: Callable = Callable()) -> void:
	r.vel = v
	for i in range(n):
		r.position += v / 60.0
		r._step(1.0 / 60.0)
		if each.is_valid():
			each.call(i)

# velocidad de cada personaje en el juego (metros por segundo) y hacia dónde: x costado, z adelante es negativo
const SPEEDS := {"basic": 1.8, "navaja": 2.58, "club": 1.92, "cuchillo": 2.2, "mazo": 1.44, "traje": 2.2, "corredor": 3.96, "tanque": 1.2, "explosivo": 3.0,
	"jefe": 2.46, "lider": 2.46, "pistola": 1.68, "escopeta": 1.56, "trajep": 1.8, "rafaga": 1.8, "brujo_f": 1.62, "cerdo": 1.25, "preso": 1.2, "escritor": 4.2}

func _slide(k: String, v: Vector3, gait: String = "") -> float:
	var r := _rig(k)
	r.gait = gait
	_run(r, 70, v)
	var was: Array = [r.bone("pieR").origin, r.bone("pieL").origin]
	var low: Array = [INF, INF]
	var rec: Array = []
	_run(r, 120, v, func(_i):
		for q in range(2):
			var p: Vector3 = r.bone(["pieR", "pieL"][q]).origin
			low[q] = minf(low[q], p.y)
			rec.append([q, p.y, Vector2(p.x - was[q].x, p.z - was[q].z).length() * 60.0])
			was[q] = p)
	var sum: float = 0.0
	var n: int = 0
	for e in rec:
		if e[1] < low[e[0]] + 0.012:      # pie apoyado
			sum += e[2]
			n += 1
	r.queue_free()
	return sum / n if n > 20 else INF      # sin pasos medidos no hay prueba

func _feet() -> void:
	for k in SPEEDS:
		var sp: float = SPEEDS[k]
		var line := ""
		var worst: float = 0.0
		var ways := {"adelante": Vector3(0, 0, -sp)}
		if k in ["pistola", "escopeta", "trajep", "rafaga", "brujo_f"]:
			ways["atrás"] = Vector3(0, 0, sp * 0.8)
			ways["costado"] = Vector3(sp * 0.35, 0, 0)
			ways["otro"] = Vector3(-sp * 0.35, 0, 0)
		if k == "escritor":
			ways["costado"] = Vector3(sp, 0, 0)
			ways["atrás"] = Vector3(0, 0, sp * 1.2)
		for w in ways:
			var s: float = _slide(k, ways[w], "escritor_acecho" if k == "escritor" and w != "atrás" else "")
			worst = maxf(worst, s / ways[w].length())
			line += "%s %.2f/%.2f  " % [w, s, ways[w].length()]
		_check(worst < 0.3, "pies de %s: patinan %s m/s" % [k, line])

# en el paso del golpe, el arma (o el puño) tiene que estar adelante
func _strikes() -> void:
	for k in ["basic", "navaja", "club", "cuchillo", "mazo", "traje", "corredor", "tanque"]:
		var probe := Rig.new(k)
		var hits: Array = probe.hits
		probe.free()
		for a in hits:
			for v in [Vector3.ZERO, Vector3(0, 0, -SPEEDS[k])]:
				var r := _rig(k)
				_run(r, 30, v)
				r.act(a)
				var best: Array = [-9.0, 0]
				_run(r, 30, v, func(i):
					if i < 6:          # todavía manda la pose anterior: el puño puede ir adelante por el paso
						return
					var f: float = -r.to_local(r.tip()).z if k != "basic" else maxf(-r.to_local(r.bone("dedos1L").origin).z, -r.to_local(r.bone("dedos1R").origin).z)     # los nudillos
					if f > best[0]:
						best[0] = f
						best[1] = i + 1)
				_check(best[0] > 0.55 and absi(best[1] - 18) <= 5, "%s %s %s: llega a %.2f m en el paso %d" % [k, a, "caminando" if v != Vector3.ZERO else "quieto", best[0], best[1]])
				r.queue_free()

func _deaths() -> void:
	for k in ["basic", "tanque", "jefe", "escritor", "brujo_f"]:
		for push in [Vector3(0, 0, 1), Vector3(0, 0, -1), Vector3(1, 0, 0)]:
			var r := _rig(k)
			_run(r, 20, Vector3(0, 0, -1.5))
			r.die(push)
			_run(r, 100, Vector3.ZERO)
			var top: float = r.bone("cabeza").origin.y - AT.y
			_check(top < 0.55 and r.dead(), "%s cae (%s), cabeza a %.2f m" % [k, r.doing, top])
			r.queue_free()

# ---------------------------------------------------------------- hojas
# cada fila: [título, personaje, velocidad, cámara (radianes; 0 = de frente, 1.57 = de costado), cuadros, qué hace en qué paso]
func _sheet(name: String, rows: Array, cols: int = 10) -> void:
	var out := Image.create(CELL.x * cols, CELL.y * rows.size(), false, Image.FORMAT_RGB8)
	for y in range(rows.size()):
		var row: Array = rows[y]
		var r := _rig(row[1])
		r.look = null
		var ticks: Array = row[4]
		var at: int = 0
		_run(r, 40, row[2])
		var tall: float = r.turn.scale.y
		cam.size = 2.6 * maxf(1.0, tall)
		for x in range(cols):
			while at < ticks[x]:
				if row[5].has(at):
					row[5][at].call(r)
				_run(r, 1, row[2])
				at += 1
			var c: Vector3 = r.position + Vector3(0, 1.08 * maxf(1.0, tall), 0)
			cam.look_at_from_position(c + Vector3(sin(row[3]), 0.12, -cos(row[3])) * 6.0, c)
			await RenderingServer.frame_post_draw
			var img: Image = get_viewport().get_texture().get_image()
			var h: int = img.get_height()
			var w: int = h * CELL.x / CELL.y
			img = img.get_region(Rect2i((img.get_width() - w) / 2, 0, w, h))
			img.resize(CELL.x, CELL.y)
			img.convert(Image.FORMAT_RGB8)
			out.blit_rect(img, Rect2i(Vector2i.ZERO, CELL), Vector2i(x * CELL.x, y * CELL.y))
		r.queue_free()
	out.save_png(dir.path_join(name + ".png"))

func _every(n: int, from: int = 0, cols: int = 10) -> Array:
	return range(cols).map(func(i): return from + i * n)

func _sheets() -> void:
	var fwd := Vector3(0, 0, -1)
	var side: float = PI / 2.0
	await _sheet("1_caminar_y_pegar", [
		["", "navaja", fwd * 2.58, side, _every(4), {4: func(r): r.act("cuchillo_ataque1")}],
		["", "club", fwd * 1.92, side, _every(5), {4: func(r): r.act("garrote_ataque2")}],
		["", "tanque", fwd * 1.2, side, _every(7), {4: func(r): r.act("tanque_ataque1")}],
		["", "pistola", fwd * -1.3, 0.9, _every(4), {8: func(r): r.act("pistola_ataque1")}],
		["", "pistola", Vector3(0.6, 0, 0), 0.4, _every(5), {}],
		["", "brujo_f", fwd * 1.6, 0.8, _every(6), {4: func(r): r.act("brujo_ataque1")}]])
	await _sheet("2_golpes_y_caidas", [
		["", "basic", Vector3.ZERO, 0.9, _every(2), {2: func(r): r.hit(Vector3(0, 0, 1), 1.3)}],
		["", "club", Vector3.ZERO, 0.9, _every(7), {2: func(r): r.loop("aturdido"), 40: func(r): r.stop("aturdido")}],
		["", "cuchillo", fwd * 2.2, side, _every(8), {4: func(r): r.die(Vector3(0, 0, 1), "muerte_atras")}],
		["", "traje", fwd * 2.2, side, _every(9), {4: func(r): r.die(Vector3(0, 0, -1), "muerte_frente")}],
		["", "corredor", fwd * 3.96, side, _every(9), {4: func(r): r.die(Vector3(1, 0, 0), "muerte_giro")}],
		["", "mazo", fwd.rotated(Vector3.UP, 0.9) * 1.44, 0.7, _every(5), {}]])
	await _sheet("3_jefes", [
		["", "jefe", fwd * 2.46, side, _every(6), {4: func(r): r.act("jefe_golpe1"), 41: func(r): r.act("jefe_golpe2", 8)}],
		["", "jefe", Vector3.ZERO, side, _every(7), {4: func(r): r.act("jefe_salto", 0, true)}],
		["", "jefe", fwd * 7.0, side, _every(4), {0: func(r): r.gait = "jefe_embestida", 16: func(r): r.act("jefe_golpe_carga")}],
		["", "lider", Vector3.ZERO, 0.8, _every(8), {0: func(r): r.act("lider_entrada", 0, true, 0)}],
		["", "escritor", Vector3(4.2, 0, 0), 0.5, _every(4), {0: func(r): r.gait = "escritor_acecho"}],
		["", "escritor", fwd * 9.0, side, _every(4), {0: func(r): r.gait = "escritor_correr", 20: func(r): r.act("escritor_ataque1")}]])
	await _sheet("4_otros", [
		["", "skibidi", fwd * 1.92, 0.7, _every(6), {4: func(r): r.act("skibidi_ataque1")}],
		["", "skibidi", Vector3.ZERO, 0.7, _every(11), {4: func(r): r.die(Vector3(0, 0, 1), "skibidi_muerte")}],
		["", "explosivo", fwd * 3.0, 0.7, _every(4), {}],
		["", "preso", fwd * 1.2, 0.7, _every(6), {}],
		["", "cerdo", fwd * 3.1, side, _every(4), {}],
		["", "jefe", fwd * 1.0, side, _every(7), {0: func(r): r.loop("cerdo_empujar", false), 35: func(r): r.hold("cerdo_alzar", false)}]])

# ---------------------------------------------------------------- primera persona, dentro del mapa y con la linterna
const GUNS := ["cuchilla", "machete", "espada", "hacha", "mazo", "pistola", "escopeta", "ballesta", "v_fuego", "v_hielo", "v_tierra", "v_aire", "b_fuego", "b_hielo", "b_tierra", "b_aire"]

func _hands() -> void:
	get_window().size = Vector2i(960, 540)
	var p = main.player
	var h: Hands = p.cleaver
	h.set_process(false)
	p.cam.current = true
	await RenderingServer.frame_post_draw
	for part in range(2):
		var out := Image.create(1536, 8 * 144, false, Image.FORMAT_RGB8)
		for y in range(8):
			var k: String = GUNS[part * 8 + y]
			h.equip(k)
			for x in range(6):
				var n: int = [6, 60, 3, 4, 4, 8][x]      # sacarla, reposo y cuatro momentos del ataque
				if x == 2:
					h.attack()
				for i in range(n):
					h._process(1.0 / 60.0)
				await _snap(out, x, y, Vector2i(256, 144))
		out.save_png(dir.path_join("5_manos_%d.png" % (part + 1)))
	h.set_process(true)

func _closeup(what: String) -> void:
	get_window().size = Vector2i(960, 540)
	var k: String = what.get_slice("+", 0)
	var arm = main.endless.armory
	arm.shield = what.get_slice("+", 1) if what.contains("+") else ""
	arm._show_shield()
	var h: Hands = main.player.cleaver
	h.set_process(false)
	h.equip(k)
	for i in range(70):
		h._process(1.0 / 60.0)
	var out := Image.create(1536, 864, false, Image.FORMAT_RGB8)
	for x in range(16):
		if x == 1 or x == 9:
			h.attack()
		for i in range([2, 1][int(x == 1 or x == 9)]):
			h._process(1.0 / 60.0)
		await _snap(out, x % 4, x / 4, Vector2i(384, 216))
		if x in [0, 2, 4, 12] and OS.get_cmdline_user_args().has("--lupa"):      # además, cuatro momentos a tamaño completo
			get_viewport().get_texture().get_image().save_png(dir.path_join("lupa_%s_%d.png" % [k, x]))
		if x == 8:                        # deja pasar lo que tarda en poder pegar otra vez
			for i in range(8):
				h._process(1.0 / 60.0)
	out.save_png(dir.path_join("arma_%s.png" % what.replace("+", "_")))

func _film(k: String) -> void:
	get_tree().root.gui_disable_input = true       # una tecla o un clic en esta ventana saltaría la escena que se está filmando
	await get_tree().physics_frame
	main.start_game("normal")
	var p = main.player
	p.inv = 9999.0
	if k.ends_with("revolucion") and main.freed == 0:      # los que se van con Javier
		main.freed = 5
	if k == "jefes":
		for e in main.enemies.duplicate():
			if not e.dead and not e.minion:
				e.take_damage(9999.0, e.global_position + Vector3(1, 0, 0))
		p.global_position = Vector3(5.0, 0.05, 5.0)
		while main.cine.kind != "jefes" or not main.cine.active:
			await get_tree().physics_frame
			if main.cine.active and main.cine.kind != "jefes":
				main.cine.skip()
			if main.hud.note_open:
				main.hud.close_note()
				p.global_position = Vector3(122.0, 0.05, 6.0)
	elif k == "muerte":
		main.story.yard = true
		p.global_position = Vector3(13.3, 0.05, 25.5)
		main.boss.visible = true
		main._boss_ready()
		main.boss.global_position = Vector3(13.3, 0.05, 28.8)
		for i in range(20):
			await get_tree().physics_frame
		main.boss.take_damage(9999.0, p.global_position)
	elif k.begins_with("creditos-"):           # los créditos de un final:  --cine=creditos-fuga
		p.global_position = Vector3(15.0, 0.05, 24.0)
		main.freed = 7
		main.cine.play(k.trim_prefix("creditos-"))
		main.cine.t = main.cine.DURATION[main.cine.kind] - 0.05
		while main.cine.active:
			await get_tree().process_frame
		main.cine.play("creditos")
	else:
		if k != "inicio":
			p.global_position = Vector3(15.0, 0.05, 24.0)
		main.cine.play(k)
	var shots: Array = []
	var every: float = 0.36
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--cada="):
			every = float(a.substr(7))
	var desde: float = 0.0
	var hasta: float = 999.0
	for a in OS.get_cmdline_user_args():       # --desde=44 --hasta=55: solo un pedazo
		if a.begins_with("--desde="):
			desde = float(a.substr(8))
		elif a.begins_with("--hasta="):
			hasta = float(a.substr(8))
	var antes: int = Time.get_ticks_msec()
	while main.cine.active and main.cine.t < 0.02:       # las noticias esperan a tener todo cargado
		await get_tree().process_frame
	print("%s: %d ms en negro antes de empezar" % [k, Time.get_ticks_msec() - antes])
	if desde > 0.0:
		main.cine.t = desde
	if OS.get_cmdline_user_args().has("--fluidez"):      # sin fotos: cuadros por segundo de cada segundo de la escena
		await _fluidez(hasta)
		return
	var next: float = maxf(0.05, desde)
	if OS.get_cmdline_user_args().has("--pelada"):       # sin letras encima: así se sacan las imágenes que se ven dentro de los televisores
		main.cine.ui.visible = false
	while main.cine.active and main.cine.t < hasta and shots.size() < 72:
		await RenderingServer.frame_post_draw
		if main.cine.t >= next:
			next += every
			var img: Image = get_viewport().get_texture().get_image()
			if OS.get_cmdline_user_args().has("--lupa"):
				img.save_png(dir.path_join("cine_%s_%02d.png" % [k, shots.size()]))
			img.resize(320, 180)
			img.convert(Image.FORMAT_RGB8)
			shots.append(img)
	var out := Image.create(1920, 180 * ceili(shots.size() / 6.0), false, Image.FORMAT_RGB8)
	for i in range(shots.size()):
		out.blit_rect(shots[i], Rect2i(0, 0, 320, 180), Vector2i(i % 6 * 320, i / 6 * 180))
	out.save_png(dir.path_join("cine_%s.png" % k))

func _fluidez(hasta: float) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var seg: int = int(main.cine.t)
	var n: int = 0
	var peor: float = 0.0
	var a: int = Time.get_ticks_usec()
	var a0: int = a
	while main.cine.active and main.cine.t < hasta:
		await get_tree().process_frame
		var b: int = Time.get_ticks_usec()
		peor = maxf(peor, (b - a) / 1000.0)
		a = b
		n += 1
		if int(main.cine.t) != seg:
			print("[fluidez] %s %3d s: %5.1f FPS, el cuadro más lento %5.1f ms, %d dibujos, %dk triángulos" % [main.cine.kind, seg, n / ((b - a0) / 1000000.0), peor,
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
			seg = int(main.cine.t)
			n = 0
			peor = 0.0
			a0 = b

func _snap(out: Image, x: int, y: int, cell: Vector2i) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	img.resize(cell.x, cell.y)
	img.convert(Image.FORMAT_RGB8)
	out.blit_rect(img, Rect2i(Vector2i.ZERO, cell), Vector2i(x * cell.x, y * cell.y))

# ---------------------------------------------------------------- video de muestra
# godot --path . --write-movie salida.avi --fixed-fps 60 --resolution 1280x720 -- --animaciones=<carpeta> --desfile=1   (partes 1 a 4)
const TITLES := {"basic": "Rebelde", "navaja": "Navaja", "club": "Garrote", "cuchillo": "Cuchillo", "mazo": "Mazo", "traje": "Traje", "pistola": "Pistola", "escopeta": "Escopeta", "trajep": "Traje armado",
	"corredor": "Corredor", "tanque": "Tanque", "explosivo": "Explosivo", "rafaga": "Ráfaga", "brujo_f": "Brujo de fuego", "brujo_h": "Brujo de hielo", "jefe": "Capataz Zahir Robinson", "lider": "Gaspar Kerrol",
	"escritor": "Kimey Pinto", "cerdo": "Javier Simpape", "preso": "Prisionero"}
const GUN_NAMES := {"cuchilla": "Cuchilla", "machete": "Machete", "espada": "Espada carmesí", "hacha": "Hacha", "mazo": "Mazo", "pistola": "Pistola", "escopeta": "Escopeta", "ballesta": "Ballesta",
	"v_fuego": "Varita de fuego", "b_fuego": "Bastón de fuego", "b_tierra": "Bastón de tierra"}
var strips: Dictionary = {}
var strip_mat: Material

func _parade(part: int, fm: Material) -> void:
	strip_mat = fm
	var env: Environment = cam.environment
	env.background_color = Color(0.36, 0.35, 0.38)
	env.ambient_light_energy = 1.25
	env.fog_enabled = true
	env.fog_light_color = env.background_color
	env.fog_density = 0.045
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = 42.0
	var ui := CanvasLayer.new()
	ui.layer = 100
	add_child(ui)
	var head := Label.new()
	head.position = Vector2(40, 28)
	head.add_theme_font_size_override("font_size", 32)
	head.add_theme_constant_override("outline_size", 8)
	head.add_theme_color_override("font_outline_color", Color.BLACK)
	ui.add_child(head)
	if part == 1:
		await _troop([["basic", "navaja", "club"], ["cuchillo", "mazo", "traje"], ["corredor", "explosivo", "tanque"]], head)
	elif part == 2:
		await _troop([["pistola", "escopeta", "rafaga"], ["trajep", "brujo_f", "brujo_h"]], head)
		await _others(head)
	elif part == 3:
		await _bosses(head)
	else:
		await _own_hands(head)

# caminan y atacan sin dejar de caminar; después atacan quietos, reciben un golpe y caen
func _troop(groups: Array, head: Label) -> void:
	for group in groups:
		var rigs: Array = []
		for i in range(group.size()):
			rigs.append(_actor(group[i], (i - 1) * 1.55))
		head.text = "Caminar y atacar a la vez"
		await _roll(rigs, 105, func(r, n):
			r.vel = -r.global_basis.z * SPEEDS.get(r.kind, 1.8)
			if n % 54 == 24 and not r.hits.is_empty():
				r.act(r.hits[(n / 54) % r.hits.size()]))
		head.text = "Ataque, golpe recibido y caída"
		await _roll(rigs, 160, func(r, n):
			r.vel = Vector3.ZERO
			if n == 8 and not r.hits.is_empty():
				r.act(r.hits[r.hits.size() - 1])
			if n == 62:
				r.hit(r.global_basis.z, 1.2)
			if n == 84:
				r.die(r.global_basis.z, ["muerte_atras", "muerte_giro", "muerte_frente"][rigs.find(r)]))
		_clear(rigs)

func _bosses(head: Label) -> void:
	head.text = "Jefes"
	for boss in [["jefe", [["jefe_golpe1", 40], ["jefe_golpe2", 44], ["jefe_salto", 72], ["jefe_rugido", 60]], "jefe_embestida", 5.0, 1.25],
			["lider", [["lider_golpe1", 40], ["lider_mazazo", 62], ["lider_lanzar", 52]], "lider_embestida", 5.6, 0.92],
			["escritor", [["escritor_ataque1", 28], ["escritor_invoca", 54], ["escritor_drena", 40]], "escritor_acecho", 3.6, 0.86]]:
		var r := _actor(boss[0], 0.0, -0.4)
		await _roll([r], 50, func(q, _n): q.vel = -q.global_basis.z * SPEEDS[q.kind] * (0.55 if q.kind == "escritor" else 1.0), boss[4])
		r.gait = boss[2]
		await _roll([r], 45, func(q, _n): q.vel = -q.global_basis.z * boss[3], boss[4])
		r.gait = ""
		for a in boss[1]:
			await _roll([r], a[1], func(q, n):
				q.vel = Vector3.ZERO
				if n == 0:
					q.act(a[0], 0, true), boss[4])
		_clear([r])

func _others(head: Label) -> void:
	var sk := _actor("skibidi", 0.0, -0.4)
	head.text = "Skibidi inodoro, jefe del Endless"
	await _roll([sk], 60, func(q, _n): q.vel = -q.global_basis.z * 1.92, 1.75)
	await _roll([sk], 60, func(q, n):
		q.vel = Vector3.ZERO
		if n == 0:
			q.act("skibidi_ataque1"), 1.75)
	await _roll([sk], 100, func(q, n):
		if n == 0:
			q.die(q.global_basis.z, "skibidi_muerte"), 1.75)
	_clear([sk])
	var pals: Array = [_actor("cerdo", -0.775), _actor("preso", 0.775)]
	for r in pals:
		r.alert = false
	head.text = "Javier y los prisioneros"
	await _roll(pals, 70, func(q, _n): q.vel = -q.global_basis.z * 1.25)
	await _roll(pals, 80, func(q, n):
		q.vel = -q.global_basis.z * 3.1 if q.kind == "cerdo" else Vector3.ZERO
		if n == 0 and q.kind == "preso":
			q.idle = "preso_libre")
	_clear(pals)

# primera persona, dentro del juego
func _own_hands(head: Label) -> void:
	var p = main.player
	p.cam.current = true
	var h: Hands = p.cleaver
	h.set_process(false)
	for k in GUN_NAMES:
		head.text = "Tus manos: " + GUN_NAMES[k]
		h.equip(k)
		for i in range(90):
			if i == 30 or (i == 56 and k != "escopeta" and k != "ballesta"):
				if k in ["pistola", "escopeta"]:
					main.hazards.flash(h.tip(), 0.3)
				h.attack()
			main.hazards._process(1.0 / 60.0)
			h._process(1.0 / 60.0)
			h.sway(1.0 / 60.0, i * 0.17, 1.0 if i < 28 else 0.0, 0.0, p.yaw, 0.0, 0.0)
			await get_tree().process_frame

# un personaje con su nombre y su propio piso, mirando a la cámara
func _actor(k: String, x: float, turn: float = 0.0) -> Rig:
	var r := _rig(k)
	r.position = AT + Vector3(x, 0, 0)
	r.rotation.y = PI + turn
	var f: MeshInstance3D = Figure.box(self, Vector3(1.55 if turn == 0.0 else 40.0, 0.1, 60), AT + Vector3(x, -0.05, 0), strip_mat)
	f.rotation.y = r.rotation.y
	f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	strips[r] = f
	if k == "skibidi":
		return r
	var l := Label3D.new()
	l.text = TITLES[k]
	l.font_size = 48
	l.pixel_size = 0.0032
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position.y = {"jefe": 2.5, "lider": 2.12, "escritor": 1.98, "tanque": 2.5}.get(k, 2.05)
	l.outline_size = 12
	r.add_child(l)
	return r

func _clear(rigs: Array) -> void:
	for r in rigs:
		strips[r].queue_free()
		strips.erase(r)
		r.queue_free()

# un cuadro de video por paso; el personaje camina en su sitio y su piso retrocede
func _roll(rigs: Array, n: int, each: Callable, far: float = 1.0) -> void:
	for i in range(n):
		for r in rigs:
			each.call(r, i)
			var v: Vector3 = r.vel
			strips[r].position -= v / 60.0
			r._step(1.0 / 60.0)
		cam.look_at_from_position(AT + Vector3(0.5, 1.45, 4.5) * far, AT + Vector3(0, 1.0 if far < 1.1 else 1.15 * minf(far, 1.25), 0))
		await get_tree().process_frame

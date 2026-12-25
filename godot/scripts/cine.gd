extends Node3D
## Cinemáticas: la que abre la historia (inicio.gd), llegada y muerte del capataz, los tres finales, sus créditos, la playa y su escena poscréditos (noticias.gd).
## Tiempos, cámaras y textos copiados de boss.js, cine21.js y ending18.js del juego original.
## Los ángulos originales miran a +Z; aquí los modelos miran a -Z, por eso se suma PI.

const DURATION := {"inicio": Inicio.MARCAS.fin, "jefes": 9.0, "llegada": 18.8, "muerte": 7.2, "fuga": 9.6, "revolucion": 12.5, "carnicero": 11.2, "creditos": 46.0, "playa": 70.0, "noticias": Noticias.DURA}
const FOV := 75.0
const COMPARTIDAS := ["inicio", "llegada", "muerte", "jefes"]      # entre varios las ven todos a la vez y las corta el anfitrión
const CUTP1 := [Vector2(13.25, 30.75), Vector2(12.9, 33.6), Vector2(11.48, 35.25)]
const CUTP2 := [Vector2(15.1, 35.15), Vector2(13.3, 34.55), Vector2(13.1, 31.2), Vector2(13.3, 28.8)]
## qué es cada línea: t título, s bajada, h cargo, n nombre, p texto, f fin
const CREDITOS := [["t", "CARNE DE CORRAL"], ["s", "Carnicería La Matanza S.A."], ["h", "IDEA Y DIRECCIÓN"], ["n", "JeanDuckR"],
	["h", "VOCES"], ["n", "Kimey Pinto"], ["n", "Gaspar Kerrol"], ["n", "Valentino Torres"], ["n", "Zahir Robinson"], ["n", "Alonso Menz"], ["n", "Benjamín Pérez"], ["n", "Javier Simpape"], ["n", "Alonso Pezuña"], ["n", "Damián Quiroz"],
	["h", "PROGRAMACIÓN, ARTE Y SONIDO"], ["n", "JeanDuckR con Claude"],
	["h", "MÚSICA DEL MENÚ"], ["n", "«Balefire», de Scott Buckley"], ["p", "Licencia CC BY 4.0 · www.scottbuckley.com.au"], ["h", "GRACIAS POR JUGAR"], ["p", "Ningún cerdo fue procesado durante la realización de este juego."], ["f", "FIN"]]
const AMENAZA := 13.5         # en la llegada, cuándo empieza «¿Creíste que te ibas a ir...?»
const ALZA := AMENAZA + 1.6   # y cuándo levanta la cuchilla: «¡Cuarenta y siete!»
const SIGUE := ["inicio", "llegada", "muerte", "jefes"]      # después de estas se sigue jugando
const PASILLO := Vector2(26.6, 6.5)      # dónde espera la cámara en los créditos del carnicero

var main: Node
var active: bool = false
var light_k: float = 1.0    # apaga las lámparas en el final malo
var kind: String = ""
var t: float = 0.0
var fx: Dictionary = {}
var after: Callable
var cam: Camera3D
var lamp: OmniLight3D
var ui: CanvasLayer
var bar_top: ColorRect
var bar_bot: ColorRect
var sub_lbl: Label
var skip_lbl: Control
var quien_lbl: Label
var dicho: String = ""
var fade_rect: ColorRect
var bolt_rect: ColorRect
var roll: VBoxContainer
var de: String = ""          # el final que se acaba de ver
var luz_era: bool = true     # si la linterna estaba prendida antes de la escena
var luna: Light3D
var alba: MeshInstance3D
const BARROTES := 17.30        # la hoja derecha del portón: ahí el tirante pasa por encima de la cabeza
const SOL := Vector3(-16, -158, 0)      # de dónde alumbra al amanecer: donde está pintado, un poco más alto (SOL_ALBA, en superficies.py)
var noche: Dictionary = {}   # niebla, fondo y luz ambiente de antes del final
var van: Node3D
var van_door: Node3D
var van_blue: StandardMaterial3D
var van_red: StandardMaterial3D
var van_lights: Array = []
var van_wheels: Array = []
var van_glow: OmniLight3D
var van_body: StaticBody3D
const CAMION := [13.9, 29.0, 2.2, 5.0]      # x, z, ancho y largo de lo que choca del camión del capataz
var road: Node3D
var av: Rig
var allies: Array = []
var beach: Playa
var beach_env: Environment
var noti: Noticias
var ini: Inicio
var _sonidos: int = -1            # tarea que calcula los sonidos largos en otro hilo
var fin_lbl: Label
var boss_center: Vector3
var boss_angle: float = 0.0
var loops: Array = []
var mudo: bool = false              # recién saltada: lo que quedaba por sonar no suena todo junto

func setup(m: Node) -> void:
	main = m
	_sonidos = WorkerThreadPool.add_task(Synth.prepara, false, "sonidos largos")
	tree_exiting.connect(func(): WorkerThreadPool.wait_for_task_completion(_sonidos))
	cam = Camera3D.new()
	cam.fov = FOV
	cam.near = 0.05
	cam.far = 900.0
	add_child(cam)
	lamp = OmniLight3D.new()
	lamp.omni_range = 9.0
	lamp.light_energy = 0.55
	lamp.light_color = Color(0.85, 0.85, 1.0)
	lamp.visible = false
	cam.add_child(lamp)
	ui = CanvasLayer.new()
	ui.layer = 8
	ui.visible = false
	add_child(ui)
	bolt_rect = _rect(Color(0.9, 0.93, 1.0, 0.0), Control.PRESET_FULL_RECT)
	fade_rect = _rect(Color(0, 0, 0, 0.0), Control.PRESET_FULL_RECT)
	bar_top = _rect(Color.BLACK, Control.PRESET_TOP_WIDE)
	bar_bot = _rect(Color.BLACK, Control.PRESET_BOTTOM_WIDE)
	_arma_rueda()
	fin_lbl = _label(58, Ui.HUESO)
	fin_lbl.add_theme_font_override("font", Ui.letra("titulo"))
	fin_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fin_lbl.text = "CONTINUARÁ..."
	fin_lbl.visible = false
	quien_lbl = _label(17, Ui.ORO)
	quien_lbl.add_theme_font_override("font", Ui.letra("titulo"))
	sub_lbl = _label(22, Ui.HUESO)
	sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Ui.contorno(sub_lbl, 6)          # en la playa va sobre la arena clara
	letra()
	skip_lbl = Ui.fila(ui, 7, BoxContainer.ALIGNMENT_END)
	skip_lbl.modulate.a = 0.75
	if main.touch_on:
		Ui.ver_icono(skip_lbl, "mano", 26)
		Ui.contorno(Ui.texto(skip_lbl, "Toca para saltar", 15, Ui.HUESO, "fuerte"), 4)
	else:
		Ui.tecla(skip_lbl, "@usar", 26, "A")
		Ui.contorno(Ui.texto(skip_lbl, "Saltar", 16, Ui.HUESO, "fuerte"), 4)

## Ajustes: tamaño de los subtítulos.
func letra() -> void:
	var k: float = Ajustes.parte("letra")
	sub_lbl.add_theme_font_size_override("font_size", int(22 * k))
	quien_lbl.add_theme_font_size_override("font_size", int(17 * k))

func _rect(col: Color, preset: int) -> ColorRect:
	var r := ColorRect.new()
	r.color = col
	r.set_anchors_preset(preset)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(r)
	return r

func _label(fs: int, col: Color) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", Color.BLACK)
	ui.add_child(l)
	return l

# ---------------------------------------------------------------- utilidades
func _ss(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)

func _eo(x: float) -> float:
	return 1.0 - pow(1.0 - clampf(x, 0.0, 1.0), 3.0)

func once(key: String, at: float) -> bool:
	if t >= at and not fx.has(key):
		fx[key] = true
		return true
	return false

func play_sound(s: AudioStream, db: float = 0.0, keep: bool = false, tono: float = 1.0, canal: String = "Efectos") -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.bus = canal
	p.volume_db = db
	p.pitch_scale = tono
	add_child(p)
	if keep:
		loops.append(p)
	else:
		p.finished.connect(p.queue_free)
		if mudo:
			p.volume_db = -80.0
	p.play()
	return p

## Al saltar la escena se apaga lo que estaba sonando.
func _calla() -> void:
	for p in get_children():
		if p is AudioStreamPlayer and not p in loops:
			var tw: Tween = p.create_tween()
			tw.tween_property(p, "volume_db", -60.0, 0.2)
			tw.tween_callback(p.queue_free)
	main.frases.calla()

## Una frase con voz. Si la escena se saltó, no se dice.
func frase(k: String, at: float, quien: Rig) -> void:
	if once("voz_" + k, at) and not mudo:
		main.frases.suena(k, quien)

## Un sonido de sonidos.gd.
func son(n: String, db: float = 0.0, tono: float = 1.0) -> void:
	play_sound(main._stream(Sonidos.ruta(n)), Sonidos.TABLA[n][1] + db, false, tono)

## Una pisada: los mismos pasos que se oyen al jugar.
func pisa(suelo: String, db: float, tono: float = 1.0) -> void:
	play_sound(main.pasos._uno(suelo), db, false, tono * randf_range(0.95, 1.05))

func bolt(v: float) -> void:
	bolt_rect.color.a = 0.6 if Ajustes.v.destellos else 0.16
	Mando.vibra(0.2, 0.5, 0.35)
	play_sound(Synth.largo("trueno"), linear_to_db(v / 0.6), false, randf_range(0.86, 1.10))

func _camera(p: Vector3, l: Vector3, fov: float = FOV, shake: float = 0.01, roll_: float = 0.0) -> void:
	var at := p + Vector3(sin(t * 1.3) * shake, sin(t * 1.9 + 1.0) * shake, 0)
	cam.look_at_from_position(at, l, Vector3.UP)
	if roll_ != 0.0:
		cam.rotate_object_local(Vector3.BACK, roll_)
	cam.fov = fov

# ---------------------------------------------------------------- control
func play(k: String, done: Callable = Callable()) -> void:
	if active:
		stop()
	if main.player.cleaver.visible:          # si viene pegada a otra escena, vale lo de antes de la primera
		luz_era = main.player.flash.visible
	active = true
	kind = k
	t = 0.0
	fx = {}
	after = done
	ui.visible = true
	sub_lbl.text = ""
	skip_lbl.visible = main.manda() or not COMPARTIDAS.has(k)
	roll.visible = false
	fade_rect.color.a = 0.0
	main.hud.visible = false
	main.player.in_menu = true
	main.player.velocity = Vector3.ZERO
	main.player.flash.visible = false
	main.player.glow.visible = false
	main.player.cleaver.visible = false
	main.patio_roof.visible = false
	lamp.visible = true
	lamp.light_color = Color(0.85, 0.85, 1.0)
	cam.environment = null
	cam.current = true
	match k:
		"inicio": _start_opening()
		"llegada": _start_arrival()
		"muerte": _start_death()
		"jefes": _start_attic()
		"fuga", "revolucion", "carnicero": _start_ending()
		"creditos": _start_credits()
		"playa": _start_beach()
		"noticias": _start_news()
	_frame(0.0)

func skip() -> void:
	if active and COMPARTIDAS.has(kind) and not main.manda():
		return
	if active and kind == "noticias" and t < 1.2:       # quien saltó los créditos no se la salta sin querer con el mismo toque
		fx["salta"] = fx.has("cargando") and t <= 0.0
	elif active and t >= 0.4:
		_calla()
		mudo = true
		if kind == "llegada" and t < DURATION.llegada - 1.5:
			t = DURATION.llegada - 1.5
		else:
			t = DURATION[kind]

func stop() -> void:
	if not active:
		return
	active = false
	var k: String = kind
	if t < DURATION[k] - 0.3:           # la cortó el anfitrión
		_calla()
	if main.coop != null and main.coop.host and COMPARTIDAS.has(k):
		main.coop.fin_escena(k)
	if k == "inicio":
		_end_opening()
	elif k == "llegada":
		_end_arrival()
	elif k == "jefes":
		_end_attic()
	elif k == "noticias":
		_end_news()
	for p in loops:
		p.queue_free()
	loops.clear()
	if k == "muerte":
		main.salas.recogibles(true)
	if SIGUE.has(k):
		# el juego sigue: devolver cámara y HUD
		ui.visible = false
		lamp.visible = false
		main.hud.visible = true
		main.player.in_menu = false
		main.player.flash.visible = luz_era
		main.player.glow.visible = true
		main.player.cleaver.visible = true
		main.patio_roof.visible = true
		main.player.cam.current = true
	var f: Callable = after
	after = Callable()
	if f.is_valid():
		f.call()

# quita lo que puso un final (solo lo usa la autoprueba, que ve los tres seguidos)
func reset_world() -> void:
	main.salas.recogibles(true)
	road.queue_free()
	if van != null:
		van.position.x = 15.0
	av.queue_free()
	for o in allies:
		o.n.queue_free()
	allies = []
	light_k = 1.0
	ui.visible = false
	lamp.visible = false
	main.hud.visible = true
	main.player.in_menu = false
	main.player.flash.visible = luz_era
	main.player.glow.visible = true
	main.player.cleaver.visible = true
	main.patio_roof.visible = true
	main.player.cam.current = true
	for e in main.enemies:
		e.visible = true
	for p in main.prisoners:
		p.node.visible = true
	for l in main.lamps:
		l.l.light_color = l.c
		if l.has("e0"):
			l.e = l.e0
			l.erase("e0")

# tras los finales: se quita la cinemática pero la cámara queda en la última imagen
func clear_ui() -> void:
	ui.visible = false
	main.hud.visible = true

func _unhandled_input(ev: InputEvent) -> void:
	if not active:
		return
	if ev is InputEventMouseButton and ev.pressed or Controles.baja(ev) and (Controles.cual(ev) == "usar" or ev.physical_keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]):
		main._e_down = true
		skip()
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if not active:
		return
	t += delta
	_frame(delta)
	mudo = false
	if t >= DURATION[kind]:
		stop()

## «Nombre: "..."»: el nombre pasa a la línea de arriba, en dorado.
func _habla() -> void:
	if sub_lbl.text == dicho:
		return
	var c: int = sub_lbl.text.find(": \"")
	quien_lbl.text = sub_lbl.text.substr(0, c).to_upper() if c > 2 else ""
	if c > 2:
		sub_lbl.text = sub_lbl.text.substr(c + 2)
	dicho = sub_lbl.text

func _frame(delta: float) -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var tele: bool = kind == "noticias"
	var fina: bool = kind in ["playa", "creditos"] or tele
	var bar: float = vp.y * (0.0 if tele else (0.06 if fina else 0.12)) * minf(1.0, t / 0.6)
	bar_top.size.y = bar
	bar_bot.offset_top = -bar
	bar_bot.size.y = bar
	var alto: float = maxf(vp.y * 0.12, sub_lbl.get_minimum_size().y + 10.0)      # si el texto no cabe en la franja, crece hacia arriba
	sub_lbl.position = Vector2(vp.x * 0.08, vp.y - alto - (vp.y * 0.04 if fina else 0.0))
	sub_lbl.size = Vector2(vp.x * 0.84, alto)
	quien_lbl.position = Vector2(vp.x * 0.08, minf(vp.y - bar, sub_lbl.position.y) - 30.0 * maxf(1.0, Ajustes.parte("letra")))
	quien_lbl.size = Vector2(vp.x * 0.84, 24)
	skip_lbl.position = Vector2(vp.x - 272, vp.y * 0.12 + 8) if not fina else Vector2(24, vp.y * 0.94 - 40.0)
	skip_lbl.size = Vector2(250, 28)
	(skip_lbl as BoxContainer).alignment = BoxContainer.ALIGNMENT_BEGIN if fina else BoxContainer.ALIGNMENT_END
	if tele:
		skip_lbl.position = Vector2(vp.x * 0.035, 78.0 * vp.y / 720.0)
	bolt_rect.color.a = maxf(0.0, bolt_rect.color.a - delta * 2.2)
	match kind:
		"inicio": _opening(delta)
		"llegada": _arrival(delta)
		"muerte": _death()
		"jefes": _attic(delta)
		"fuga": _escape()
		"revolucion": _revolution()
		"carnicero": _butcher()
		"creditos": _credits()
		"playa": _beach()
		"noticias": _news(delta)
	_habla()
	if tele and noti != null and noti.tv != null:
		_subtitulo_tele(vp)

## En las noticias los subtítulos van como en la tele: encima de los titulares y sobre una caja oscura.
func _subtitulo_tele(vp: Vector2) -> void:
	var pie: float = noti.tv.piso() if noti.tv.visible else vp.y * 0.94
	sub_lbl.size.y = maxf(sub_lbl.get_minimum_size().y + 6.0, 44.0)
	sub_lbl.position.y = pie - sub_lbl.size.y - 8.0
	quien_lbl.position.y = sub_lbl.position.y - 24.0
	noti.tv.caja = Rect2()
	if sub_lbl.text != "":
		var ancho: float = sub_lbl.get_theme_font("font").get_multiline_string_size(sub_lbl.text, HORIZONTAL_ALIGNMENT_CENTER, sub_lbl.size.x, sub_lbl.get_theme_font_size("font_size")).x
		var arriba: float = 26.0 if quien_lbl.text != "" else 4.0
		noti.tv.caja = Rect2((vp.x - ancho) / 2.0 - 16.0, sub_lbl.position.y - arriba, ancho + 32.0, sub_lbl.size.y + arriba + 4.0)

# ---------------------------------------------------------------- la que abre la historia
func _start_opening() -> void:
	ini = Inicio.new(self)
	add_child(ini)
	fx["cargando"] = true

func _opening(delta: float) -> void:
	if fx.has("cargando"):              # a oscuras hasta tener todo leído (y a todos, si se juega entre varios)
		t = 0.0
		fade_rect.color.a = 1.0
		if not ini.lista() or (main.coop != null and not main.coop.todos_listos()):
			return
		fx.erase("cargando")
		ini.suena()
	ini.cuadro(t, delta)

## La imagen vuelve de a poco, ya con el jugador al mando y sacando la cuchilla.
func _end_opening() -> void:
	ini.quita()
	ini = null
	fade_rect.color.a = 0.0
	lamp.light_energy = 0.55
	var velo := CanvasLayer.new()
	velo.layer = 7
	var c := ColorRect.new()
	c.color = Color.BLACK
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	velo.add_child(c)
	add_child(velo)
	var tw: Tween = velo.create_tween()
	tw.tween_property(c, "color:a", 0.0, 1.1).set_ease(Tween.EASE_IN)
	tw.tween_callback(velo.queue_free)
	main.player.cleaver.equip(main.player.weapon)
	main.sfx("saca_filo")

# ---------------------------------------------------------------- la camioneta del capataz
func _build_van() -> void:
	if van != null:
		return
	van = Node3D.new()
	add_child(van)
	var body: Node3D = Est.pieza("camioneta")
	van_door = Est.bisagra(body, "puerta", Vector3(0.985, 0, 1.02))
	for i in range(4):
		van_wheels.append(Est.rueda(body, "rueda%d" % i))
	body.rotation.y = PI           # el modelo mira al sur y la camioneta entra hacia el norte
	van.add_child(body)
	for x in [-0.72, 0.72]:
		var sp := SpotLight3D.new()
		sp.position = Vector3(x, 1.0, -2.6)
		sp.spot_range = 22.0
		sp.spot_angle = 30.0
		sp.light_energy = 2.0
		sp.light_color = Color(1.0, 0.94, 0.8)
		van.add_child(sp)
		van_lights.append(sp)
	# las dos mitades de la baliza se turnan
	van_blue = Figure.mat(Color(0.17, 0.1, 0.03), 0.3, Color(0.1, 0.05, 0.0))
	van_red = van_blue.duplicate()
	for i in range(2):
		for mi in Art.meshes(Est.bisagra(body, "baliza%d" % i)):
			mi.material_override = van_blue if i == 0 else van_red
	van_glow = OmniLight3D.new()
	van_glow.position = Vector3(0, 2.35, -0.45)
	van_glow.omni_range = 9.0
	van_glow.light_color = Color(1.0, 0.55, 0.12)
	van_glow.visible = false
	van.add_child(van_glow)

func _bar(on: bool) -> void:
	var flip: bool = int(t * 6.0) % 2 == 0
	van_blue.emission = Color(1.0, 0.6, 0.05) if on and flip else Color(0.1, 0.05, 0.0)
	van_red.emission = Color(1.0, 0.6, 0.05) if on and not flip else Color(0.1, 0.05, 0.0)
	van_glow.visible = on
	van_glow.light_energy = 1.3 if flip else 0.35

# ---------------------------------------------------------------- 1) llegada del capataz
func _start_arrival() -> void:
	_build_van()
	van.visible = true
	van.position = Vector3(15, 0, 44)
	var b: Node3D = main.boss
	b.visible = false
	b.model.auto = true
	fx["hidden"] = main.enemies.filter(func(e): return e != b and e.visible)
	for e in fx["hidden"]:
		e.visible = false

## Para quien entra a la partida cuando el capataz ya había llegado.
func ya_llego() -> void:
	_build_van()
	van.visible = true
	fx = {}
	_end_arrival()

func _end_arrival() -> void:
	for e in fx.get("hidden", []):
		e.visible = true
	van.position = Vector3(15, 0, 31.5)
	van_door.rotation.y = 0.0
	_bar(false)
	if van_body == null:
		van_body = StaticBody3D.new()
		van_body.collision_layer = 8
		van_body.position = Vector3(15, 0.9, 31.5)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(2.2, 1.8, 5.0)
		cs.shape = bs
		van_body.add_child(cs)
		add_child(van_body)
		main.rehace_rumbo()
	main.story.gate_visual.position.x = 15.0 - main.story.gate_p * 5.8
	var p: Vector3 = main.player.global_position
	if p.x > 13.5 and p.x < 16.5 and p.z > 28.6 and p.z < 34.4:
		main.player.global_position.x = 13.4 if p.x < 15.0 else 16.6
	var b: Node3D = main.boss
	b.position = Vector3(13.3, 0.05, 28.8)
	var to: Vector3 = main.player.global_position - b.position
	b.rotation.y = atan2(-to.x, -to.z)
	b.visible = true
	b.model.auto = false
	b.model.alert = true
	b.model.stop()
	if b.titere:
		b.rastro.limpia()

func _gate(x: float) -> float:
	if x < 0.3:
		return 0.0
	if x < 1.7:
		return _ss((x - 0.3) / 1.4)
	if x < 8.2:
		return 1.0
	return 1.0 - pow(clampf((x - 8.2) / 1.5, 0.0, 1.0), 1.35)

func _path(points: Array, k: float) -> Array:
	var total: float = 0.0
	for i in range(1, points.size()):
		total += points[i].distance_to(points[i - 1])
	var r: float = clampf(k, 0.0, 1.0) * total
	for i in range(points.size() - 1):
		var d: float = points[i + 1].distance_to(points[i])
		if r <= d or i == points.size() - 2:
			var a: Vector2 = points[i]
			var dv: Vector2 = points[i + 1] - a
			var at: Vector2 = a + dv * minf(1.0, r / d)
			return [at.x, at.y, atan2(dv.x, dv.y)]
		r -= d
	return [points[0].x, points[0].y, 0.0]

# posición del capataz en cada instante: [x, z, giro, camina, empuja, levanta]
func _boss_pose() -> Array:
	if t < 4.9:
		return []
	if t < 5.7:
		var k: float = _eo((t - 4.9) / 0.8)
		return [14.15 - 0.9 * k, 30.75, -PI / 2.0 + 0.4 * k, true, false, 0.0]
	if t < 8.2:
		var p: Array = _path(CUTP1, (t - 5.7) / 2.5)
		return [p[0], p[1], p[2], true, false, 0.0]
	if t < 9.7:                                   # corre el portón de lado, con las manos en el canto de la hoja
		return [18.0 - 5.8 * _gate(t) - 0.72, 35.25, 1.36, true, true, 0.0]
	if t < 10.35:                                 # y mira hacia afuera por entre los barrotes, a un costado del letrero
		return [17.28, 35.25, lerpf(1.36, -0.42, _eo((t - 9.7) / 0.35)), false, false, 0.0]
	if t < 13.0:
		var p2: Array = _path(CUTP2, (t - 10.35) / 2.65)
		return [p2[0], p2[1], p2[2], true, false, 0.0]
	var pp: Vector3 = main.player.global_position
	return [13.3, 28.8, atan2(pp.x - 13.3, pp.z - 28.8), false, false, minf(1.0, (t - ALZA) / 0.6)]

func _arrival(delta: float) -> void:
	var vz: float = 44.0 if t < 1.2 else (44.0 - 12.5 * _eo((t - 1.2) / 3.0) if t < 4.2 else 31.5)
	van.position.z = vz
	for w in van_wheels:
		w.rotation.x = (44.0 - vz) / 0.42
	if once("control", 0.1):
		son("pitido_control")
	if once("corre", 0.3):
		son("porton_corre")
	if once("motor", 0.5):
		son("furgon")
	if once("frena", 3.75):
		son("frena")
	if once("baja", 4.6):
		son("puerta_abre")
	if once("cierra", 6.0):
		son("puerta_cierra")
	if once("susto", 4.95):
		son("tension")
	if once("empuja", 8.15):
		son("porton_empuja")
	if once("tope", 9.7):
		son("porton_cierra")
	if once("traba", 10.0):
		play_sound(main._stream("res://audio/sfx/mini_candado.wav"), -7.0)
	frase("jefe_nadie", 10.4, main.boss.model)
	if once("line", 13.0):
		main.play3d("res://audio/sfx/bufido.mp3", main.boss.position, 2.0)
	frase("jefe_intro", AMENAZA, main.boss.model)
	if once("filo", ALZA + 0.05):
		play_sound(main._stream("res://audio/sfx/saca_filo.wav"), -8.0)
	van_door.rotation.y = 0.0 if t < 4.6 else (-(t - 4.6) / 0.4 * 1.15 if t < 5.0 else (-1.15 if t < 5.7 else (-1.15 + (t - 5.7) / 0.35 * 1.15 if t < 6.05 else 0.0)))
	_bar(t < 6.3)
	main.story.gate_visual.position.x = 15.0 - maxf(main.story.gate_p, _gate(t)) * 5.8
	var b: Node3D = main.boss
	var P: Array = _boss_pose()
	b.visible = not P.is_empty()
	var bx: float = 15.0
	var bz: float = 31.0
	if not P.is_empty():
		bx = P[0]
		bz = P[1]
		b.position = Vector3(bx, 0.05, bz)
		b.rotation.y = lerp_angle(b.rotation.y, float(P[2]) + PI, minf(1.0, delta * 9.0)) if delta > 0.0 else float(P[2]) + PI
		if P[3] and t >= fx.get("st_n", 0.0):
			fx["st_n"] = t + 0.42
			pisa("paso_patio", -4.0, 0.80)
		if P[4]:                                  # empuja el portón con todo el cuerpo
			b.model.loop("cerdo_empujar", false)
		elif P[5] > 0.0:                          # y levanta la cuchilla
			b.model.hold("cerdo_alzar", false)
		else:
			b.model.stop()
	sub_lbl.text = "El capataz Zahir Robinson: \"Nadie sale de aquí sin mi permiso.\"" if t > 10.4 and t < 13.0 else ("El capataz Zahir Robinson: \"¿Creíste que te ibas a ir, cuarenta y siete? Esta fábrica es mía.\"" if t >= AMENAZA else "")
	if t < 4.4:
		var q: float = _ss(t / 4.4)
		_camera(Vector3(12.45 + 0.45 * q, 1.45 + 0.1 * q, 26.2 + 0.3 * q), Vector3(15, 1.3, clampf(vz - 0.8, 30.8, 37.5)), FOV, 0.012)
	elif t < 6.2:
		_camera(Vector3(12.3, 1.55, 28.35), Vector3(13.7, 1.5, 30.8), FOV, 0.012)
	elif t < 8.3:
		_camera(Vector3(16.35, 3.9, 32.7), Vector3(bx, 1.2, bz), FOV, 0.012)
	elif t < 10.35:
		var q2: float = _ss((t - 8.3) / 1.9)
		_camera(Vector3(15.6 + 0.5 * q2, 1.7, 39.8 - 0.9 * q2), Vector3((bx + 14.6) / 2.0 + 0.55 * q2, 1.55, 35.4), FOV * (1.0 - 0.12 * q2), 0.012)
	else:
		var q3: float = _ss((t - 10.35) / 8.45)
		_camera(Vector3(12.35 + 0.35 * q3, 1.55 + 0.25 * q3, 25.3 + 1.75 * q3), Vector3(bx, 1.85 + 0.35 * q3, bz), FOV, 0.012)

# ---------------------------------------------------------------- 2) muerte del capataz
func _start_death() -> void:
	boss_center = main.boss.global_position - main.boss.global_transform.basis.z.normalized() * 1.1
	var p: Vector3 = main.player.global_position
	boss_angle = atan2(p.x - boss_center.x, p.z - boss_center.z)

func _death() -> void:
	main.salas.recogibles(false)
	if once("bolt", 0.0):
		bolt(0.7)
	if once("flash", 1.6):
		bolt_rect.color.a = 0.6
	frase("jefe_muere", 0.9, main.boss.model)
	sub_lbl.text = "El capataz Zahir Robinson: \"La fábrica... nunca... se detiene.\"" if t > 0.9 and t < 6.9 else ""
	var ang: float = boss_angle + 0.35 + t * 0.30
	var want: float = 3.4 - 0.5 * _ss(t / 7.2)
	var from := Vector3(boss_center.x, 1.4, boss_center.z)
	var dir := Vector3(sin(ang), 0, cos(ang))
	var q := PhysicsRayQueryParameters3D.create(from, from + dir * want, 1 | 8)
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
	var r: float = maxf(0.6, from.distance_to(hit.position) - 0.25) if not hit.is_empty() else want
	fx["r"] = lerpf(fx.get("r", r), r, 0.12)
	var at := Vector3(boss_center.x, 1.75 - 0.6 * _ss(t / 3.2), boss_center.z) + dir * float(fx["r"])
	_camera(at, Vector3(boss_center.x, 0.3 + 0.8 * (1.0 - _ss((t - 0.2) / 1.8)), boss_center.z), FOV * 0.88, 0.006, 0.05 * sin(t * 0.6))

# ---------------------------------------------------------------- jefes del ático
# busca un punto a "r" metros del jefe desde donde se lo vea, empezando por el lado del jugador
func _spot_near(b: Node3D, r: float) -> Vector3:
	var p: Vector3 = main.player.global_position
	var a0: float = atan2(p.x - b.global_position.x, p.z - b.global_position.z)
	var from: Vector3 = b.global_position + Vector3(0, 1.2, 0)
	for dist in [r, r * 0.7]:
		for off in [0.0, 0.6, -0.6, 1.2, -1.2, 2.0, -2.0, PI]:
			var at: Vector3 = b.global_position + Vector3(sin(a0 + off), 0, cos(a0 + off)) * float(dist)
			if main.has_los(from, Vector3(at.x, 1.2, at.z)):
				return at
	return b.global_position + Vector3(sin(a0), 0, cos(a0))

func _start_attic() -> void:
	var w: Variant = main.attic.writer
	var l: Variant = main.attic.leader
	fx["es"] = w if main.attic._alive(w) else null
	fx["li"] = l if main.attic._alive(l) else null
	var pl: Node3D = main.player
	fx["eye"] = pl.global_position + Vector3(0, pl.eye_y, 0)
	var a: Node3D = fx.es if fx.es != null else fx.li
	var b: Node3D = fx.li if fx.li != null else fx.es
	var mid: Vector3 = (a.global_position + b.global_position) / 2.0
	fx["yaw"] = atan2(-(mid.x - pl.global_position.x), -(mid.z - pl.global_position.z))
	fx["lejos"] = pl.global_position.x < 115.0          # el que subió es otro: la cámara no vuelve hasta él
	if fx.lejos:
		fx["yaw"] = pl.yaw
	if fx.es != null:
		fx["c1"] = _spot_near(fx.es, 2.2)
		_face_to(fx.es, fx.c1)
		fx.es.page_r = 0.12
		fx.es.model.alert = true
	if fx.li != null:
		fx["c2"] = _spot_near(fx.li, 3.2)
		_face_to(fx.li, fx.c2)
	if fx.es == null:
		t = 2.7     # sin escritor se salta su toma

func _face_to(n: Node3D, at: Vector3) -> void:
	n.rotation.y = atan2(-(at.x - n.global_position.x), -(at.z - n.global_position.z))

const CALLA_L := 7.4          # cuándo termina de hablar Gaspar y la cámara vuelve al jugador
func _attic(_delta: float) -> void:
	var es: Variant = fx.es
	var li: Variant = fx.li
	if es != null:
		es.page_r = 0.12 if t < 0.6 else minf(1.0, 0.12 + (t - 0.6) / 1.6 * 0.88)
		if once("pages", 0.35):
			es.model.act("escritor_invoca", 0.0, true)
	if li != null and once("drop", 2.75):
		li.app = 72.0
		bolt(0.8)
	if li != null:
		frase("lider_llega", 3.15, li.model)
	elif once("corta", 2.7):
		t += CALLA_L - 5.6                    # nadie habla: el resto dura lo de siempre
	if es != null and t < 2.7:
		var k: float = _ss(t / 2.7)
		var rel: Vector3 = fx.c1 - es.global_position
		var a: float = atan2(rel.x, rel.z) + 0.25 * k
		var r: float = Vector2(rel.x, rel.z).length() * (1.0 - 0.18 * k)
		_camera(es.global_position + Vector3(sin(a) * r, 1.3 + 0.25 * k, cos(a) * r), es.global_position + Vector3(0, 1.45, 0), FOV * 0.8)
		sub_lbl.text = "Kimey Pinto: \"Cada nombre que tachaste ya estaba escrito en mi diario. Falta uno: el tuyo.\""
		return
	var who: Node3D = li if li != null else es
	var at: Vector3 = fx.c2 if li != null else fx.c1
	fx["head"] = lerpf(fx.get("head", who.model.head().y), who.model.head().y - 0.15, 0.3)      # sigue la caída sin copiar cada cabeceo
	var head := Vector3(who.global_position.x, fx.head, who.global_position.z)
	if t < CALLA_L or fx.lejos:
		var k2: float = _ss((t - 2.7) / (CALLA_L - 2.7))
		_camera(Vector3(lerpf(at.x, who.global_position.x, 0.12 * k2), 0.8 + 0.3 * k2, lerpf(at.z, who.global_position.z, 0.12 * k2)), head, FOV * 0.85)
		sub_lbl.text = "Gaspar Kerrol: \"Llegaste, cerdo. Mataste a todos los que confiaron en ti. Ahora te toca a ti.\"" if li != null and t >= 3.15 else ""
	else:
		var k3: float = _ss((t - CALLA_L) / 1.6)
		var eye: Vector3 = fx.eye
		var ahead := Vector3(-sin(fx.yaw), 0, -cos(fx.yaw)) * 4.0
		_camera(Vector3(at.x, 1.1, at.z).lerp(eye, k3), head.lerp(eye + ahead, k3), FOV * (0.85 + 0.15 * k3))
		sub_lbl.text = ""

# el jugador queda mirando a los jefes y la pelea empieza
func _end_attic() -> void:
	var pl: Node3D = main.player
	pl.yaw = fx.yaw
	pl.pitch = 0.0
	if fx.es != null:
		fx.es.page_r = 1.0
		fx.es.wake()
	if fx.li != null:
		fx.li.landed = fx.li.landed or fx.has("drop") and fx.li.app <= 26.0
		if not fx.has("drop"):
			fx.li.app = 0.0
			fx.li.landed = true
		fx.li.wake()
	if fx.es != null and not fx.es.said_immune:
		fx.es.said_immune = true
		main.hud.say("Las páginas del diario protegen a Kimey Pinto. Destrúyelas primero.", 5.0)

# ---------------------------------------------------------------- 3) finales
func _build_road() -> void:
	road = Node3D.new()            # el camino, el bosque y el cielo ya vienen en mapa.glb
	add_child(road)
	var moon := Est.astro(Vector3(-38, -150, 0), Color(0.55, 0.65, 0.9), 0.35, Vector3(15, 0, 60))
	road.add_child(moon)
	luna = moon
	if kind == "revolucion":       # el cielo del amanecer espera detrás del de la noche, que se va borrando (_amanece)
		alba = MeshInstance3D.new()
		alba.mesh = (main.map_node.find_child("pb_cielo*", true, false) as MeshInstance3D).mesh
		var m := Tipos.mezcla(Color(1, 1, 1, 0), load("res://modelos/est/s_alba_c.png"))
		m.disable_fog = true
		m.render_priority = -31
		alba.material_override = m
		alba.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		road.add_child(alba)

func _person(k: String) -> Rig:
	var n := Figure.build(k)
	n.auto = true
	add_child(n)
	return n

func _start_ending() -> void:
	de = kind
	main.salas.recogibles(false)
	if kind == "fuga" and main.freed == 0:
		Playa.adelanta()                # después viene la playa
	_build_road()
	if van != null:
		van.position.x = 17.7
	for e in main.enemies:
		e.visible = false
	for p in main.prisoners:
		p.node.visible = false
	main.story.gate_visual.position.x = 15.0 - 5.8
	av = _person("cerdo")
	Pieles.cuerpo(av, main.endless.save.skin)
	var env: Environment = main.env
	noche = {"fog": env.fog_light_color, "bg": env.background_color, "amb": env.ambient_light_color}
	env.fog_density = 0.018
	env.ambient_light_energy = 0.5
	if kind == "revolucion":
		allies = []
		for i in range(main.freed):
			var r: int = i / 3 + 1
			var c: int = i % 3 - 1
			var a := _person("preso")
			a.idle = "preso_libre"
			allies.append({"n": a, "x": 15.0 + c * 1.05 + (r % 2) * 0.35, "z": 34.4 - r * 1.25, "dl": 0.2 + r * 0.22 + randf() * 0.15})
	if kind == "carnicero":
		av.eyes(2)
		env.ambient_light_color = Color(0.29, 0.03, 0.02)
		env.fog_light_color = Color(0.09, 0.01, 0.01)
		for l in main.lamps:
			l.l.light_color = Color(1.0, 0.16, 0.08)

func _face(n: Node3D, three_ry: float) -> void:
	n.rotation.y = three_ry + PI

func _escape() -> void:
	var z: float = 34.4 if t < 0.3 else 34.4 + (t - 0.3) * 3.1
	av.position.x = 15.0 + sin(t * 1.7) * 0.15
	av.position.z = z
	_face(av, sin(t * 1.7) * 0.08)
	if t > 0.3 and t >= fx.get("st_n", 0.0):
		fx["st_n"] = t + 0.27
		pisa("paso_patio", -5.0 - maxf(0.0, t - 6.0) * 3.0)
	if once("bolt", 4.3):
		bolt(0.9)
	if t < 3.2:
		var k: float = _ss(t / 3.2)
		_camera(Vector3(13.7 + 0.5 * k, 1.0 + 0.5 * k, 31.6 + 1.6 * k), Vector3(15, 1.15, z + 0.5), FOV * 0.9)
	elif t < 6.4:
		_camera(Vector3(17.2, 1.25, 50.5), Vector3(15, 1.2, z), FOV * 0.85)
	else:
		var k2: float = _ss((t - 6.4) / 3.2)
		_camera(Vector3(13, 5.5 + 1.5 * k2, 48), Vector3(15, 0.6, z), FOV)
	sub_lbl.text = "Javier Simpape no miró atrás." if t > 3.9 and t < 6.6 else ""
	fade_rect.color.a = clampf((t - 7.8) / 1.8, 0.0, 1.0)

func _revolution() -> void:
	var z: float = 34.4 + maxf(0.0, t - 0.15) * 1.2
	av.position.x = 15.0
	av.position.z = z
	_face(av, 0.0)
	for o in allies:
		var zz: float = float(o.z) + maxf(0.0, t - float(o.dl)) * 1.2
		o.n.position.x = float(o.x) + sin(t * 0.9 + float(o.dl) * 7.0) * 0.08
		o.n.position.z = zz
		_face(o.n, sin(t * 0.7 + float(o.dl) * 5.0) * 0.12)
	_amanece(_ss(t / 9.0))
	if t < 4.6:
		var a: float = _ss(t / 4.6)
		_camera(Vector3(13.6, 0.85 + 0.15 * a, 41.6 + 1.4 * a), Vector3(15, 1.35, maxf(35.5, z - 1.2)), FOV * 0.95)
	elif t < 8.6:
		var b: float = _ss((t - 4.6) / 4.0)
		_camera(Vector3(17.8 + 0.8 * b, 1.2 + 4.6 * b, 40.6 + 4.0 * b), Vector3(15, 1.0, z - 1.8))
	else:
		var c: float = _ss((t - 8.6) / 3.9)
		_camera(Vector3(15.4, 2.4 + 0.6 * c, 39.0 + 2.0 * c), Vector3(15, 1.3, z + 6.0), FOV * 0.92)
	sub_lbl.text = "Por primera vez, nadie los contó." if t > 4.9 and t < 8.3 else ("Nadie volvió a ponerles un número." if t > 8.9 and t < 11.8 else "")
	fade_rect.color.a = clampf((t - 10.6) / 1.9, 0.0, 1.0)

func _amanece(k: float) -> void:
	var env: Environment = main.env
	env.fog_light_color = noche.fog.lerp(Color(0.64, 0.47, 0.42), k)
	env.background_color = noche.bg.lerp(Color(0.80, 0.60, 0.47), k)
	env.ambient_light_color = noche.amb.lerp(Color(0.66, 0.56, 0.58), k)
	env.ambient_light_energy = 0.5 + 0.5 * k
	env.fog_density = 0.018 - 0.005 * k
	(Est.mat("s_cielo") as StandardMaterial3D).albedo_color.a = 1.0 - k      # la noche se borra
	if is_instance_valid(alba):
		(alba.material_override as StandardMaterial3D).albedo_color.a = _ss(k * 2.2)
	luna.light_color = Color(0.55, 0.65, 0.9).lerp(Color(1.0, 0.74, 0.50), k)
	luna.light_energy = 0.35 + 1.15 * k
	luna.position = Est.astro_en(Vector3(-38, -150, 0).lerp(SOL, k), Vector3(15, 0, 60))

func _butcher() -> void:
	var z: float = 37.4 if t < 4.3 else (37.4 - (t - 4.3) * 1.25 if t < 7.6 else 37.4 - 3.3 * 1.25)
	var ry: float = 0.0
	var x: float = 15.0
	if t >= 3.4 and t < 4.3:
		ry = PI * _ss((t - 3.4) / 0.9)
	elif t >= 4.3 and t < 7.6:               # vuelve a entrar y se corre hacia los barrotes, para que el letrero del portón no lo tape
		var u: float = clampf((t - 4.6) / 2.6, 0.0, 1.0)
		x = lerpf(15.0, BARROTES, _ss(u))
		ry = atan2((BARROTES - 15.0) * 6.0 * u * (1.0 - u) / 2.6, -1.25)
	elif t >= 7.6:
		ry = PI * (1.0 - _ss((t - 7.7) / 1.1))
		x = BARROTES
		z = main.story.gate_visual.global_position.z - 0.55
	av.position.x = x
	av.position.z = z
	_face(av, ry)
	var open: float = 1.0 if t < 5.8 else (1.0 - _ss((t - 5.8) / 1.3) if t < 7.1 else 0.0)
	main.story.gate_visual.position.x = 15.0 - 5.8 * open
	if once("bolt", 1.2):
		bolt(0.8)
	if once("corre", 5.75):
		son("porton_empuja")
	if once("tope", 7.1):
		son("porton_cierra")
	if once("corte", 8.2):
		son("apagon")
	# las luces se apagan
	var k: float = _ss((t - 8.2) / 1.8)
	main.env.ambient_light_energy = 0.5 * (1.0 - k)
	var claro: float = 1.0 - 0.8 * k
	(Est.mat("s_cielo") as StandardMaterial3D).albedo_color = Color(claro, claro * 0.55, claro * 0.5)
	luna.light_energy = 0.3 * (1.0 - k)
	light_k = 1.0 - k
	lamp.visible = false
	if t < 3.4:
		var a: float = _ss(t / 3.4)
		_camera(Vector3(15.12, 1.62, 39.0 - 0.6 * a), Vector3(15, 1.58, 37.4), FOV * 0.75, 0.004)
	elif t < 7.6:
		var b: float = _ss((t - 3.4) / 4.2)
		_camera(Vector3(14.0 + 0.4 * b, 1.4 + 0.1 * b, 41.0 - 1.4 * b), Vector3(15, 1.3, z), FOV * 0.9)
	else:
		var c: float = _ss((t - 7.6) / 3.6)      # del otro lado de los barrotes
		_camera(Vector3(x + 0.34 - 0.20 * c, 1.62, z + 1.66 - 0.30 * c), Vector3(x - 0.10, 1.66, z), FOV * (0.74 - 0.16 * c), 0.004)
	sub_lbl.text = "Javier Simpape podía irse." if t > 0.6 and t < 3.3 else ("Pero alguien tenía que quedarse a cargo de la carnicería." if t > 3.8 and t < 7.4 else ("La fábrica tiene un nuevo dueño." if t > 8.1 and t < 10.6 else ""))
	fade_rect.color.a = clampf((t - 10.2) / 0.9, 0.0, 1.0)

# ---------------------------------------------------------------- 4) créditos
func _arma_rueda() -> void:
	roll = VBoxContainer.new()
	roll.add_theme_constant_override("separation", 0)
	roll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	roll.visible = false
	ui.add_child(roll)
	ui.move_child(roll, 0)           # debajo de las franjas negras y del fundido
	for c in CREDITOS:
		var q: Array = {"t": [64, Ui.HUESO, "titulo", 0], "s": [22, Ui.ORO, "fuerte", 0], "h": [18, Ui.ORO, "fuerte", 56], "n": [31, Color(1.0, 0.98, 0.94), "titulo", 2], "p": [22, Color(1.0, 0.98, 0.94), "texto", 6], "f": [58, Ui.HUESO, "titulo", 110]}[c[0]]
		if q[3] > 0:
			var aire := Control.new()
			aire.custom_minimum_size.y = q[3]
			roll.add_child(aire)
		var l: Label = Ui.contorno(Ui.texto(roll, c[1], q[0], q[1], q[2], HORIZONTAL_ALIGNMENT_CENTER), 8 if q[0] > 40 else 6)
		if c[0] in ["p", "t"]:
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

## Los créditos suben por una columna de la pantalla.
func _rueda(desde: float, dura: float, x: float, ancho: float) -> void:
	roll.visible = true              # desde el primer cuadro, bajo el borde: así las letras quedan listas y no traban después
	roll.size = Vector2(ancho, 0)
	roll.position = Vector2(x, lerpf(get_viewport().get_visible_rect().size.y, -roll.size.y, maxf(0.0, t - desde) / dura))

# le da a un personaje una de las armas del jugador
func _en_mano(r: Rig, k: String) -> void:
	Coop.en_mano(main.player.cleaver, r, k)
	if r.kind == "cerdo" and k in ["cuchilla", "machete"]:
		r.usa("armado", "reposo_arma")

func _start_credits() -> void:
	fade_rect.color.a = 1.0
	fx["mus"] = play_sound(Musica.pide("menu" if de == "revolucion" else "explorar"), -7.0, true, 0.74 if de == "carnicero" else 1.0, "Musica")
	if de == "carnicero":           # la fábrica sigue funcionando, con otro capataz
		light_k = 1.0
		lamp.light_color = Color(1.0, 0.30, 0.18)
		main.env.ambient_light_energy = 0.36
		_en_mano(av, "cuchilla")
		av.position = Vector3(3.6, 0, PASILLO.y)
		_face(av, PI / 2.0)
		for l in main.lamps:
			l.l.light_color = Color(1.0, 0.22, 0.10)

func _credits() -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var fin: float = DURATION["creditos"]
	match de:
		"revolucion": _credits_dawn()
		"carnicero": _credits_corridor()
		_: _credits_road()
	_rueda(1.6, fin - 4.0, vp.x * 0.45, vp.x * 0.52)
	var cae: float = clampf((t - fin + 2.4) / 2.0, 0.0, 1.0)
	fade_rect.color.a = maxf(1.0 - t / 2.0, cae)
	fx["mus"].volume_db = -7.0 - 40.0 * cae

# Javier se aleja por el camino con la fábrica a la espalda
func _credits_road() -> void:
	var z: float = 45.0 + t * 0.74
	av.position = Vector3(15.0 + sin(t * 0.5) * 0.12, 0, z)
	_face(av, sin(t * 0.5) * 0.05)
	if t >= fx.get("st_n", 0.0):
		fx["st_n"] = t + 0.62
		pisa("paso_patio", -12.0)
	if once("bolt", 13.0) or once("bolt2", 31.0):
		bolt(0.5)
	var k: float = _ss(t / 46.0)
	_camera(Vector3(16.1, 1.35 + 0.55 * k, z + 2.5 + 0.9 * k), Vector3(16.5 + 0.1 * k, 1.35 - 0.15 * k, z - 3.0), FOV * 0.72, 0.012)

# todos juntos, de día
func _credits_dawn() -> void:
	_amanece(1.0)
	var z: float = 47.0 + t * 0.7
	av.position = Vector3(15.0, 0, z)
	_face(av, sin(t * 0.4) * 0.06)
	for o in allies:
		o.n.position = Vector3(float(o.x) - 0.2 + sin(t * 0.7 + float(o.dl) * 7.0) * 0.10, 0, z + float(o.z) - 34.4)
		_face(o.n, sin(t * 0.5 + float(o.dl) * 5.0) * 0.14)
	var k: float = _ss(t / 46.0)
	_camera(Vector3(16.6, 1.5 + 1.7 * k, z + 3.4 + 1.8 * k), Vector3(16.8, 1.15 - 0.35 * k, z - 4.0), FOV * 0.76, 0.012)

# el nuevo capataz recorre su pasillo; las lámparas se apagan a su paso
func _credits_corridor() -> void:
	var x: float = minf(3.6 + maxf(0.0, t - 1.0) * 0.52, PASILLO.x - 1.95)
	av.position = Vector3(x, 0, PASILLO.y)
	_face(av, PI / 2.0)
	if x < PASILLO.x - 1.96 and t >= fx.get("st_n", 0.0):
		fx["st_n"] = t + 0.86
		pisa("paso", -7.0, 0.82)
	for l in main.lamps:
		if absf(float(l.z) - PASILLO.y) < 1.6 and float(l.x) < x - 0.6 and not l.has("e0"):
			l["e0"] = l.e
			l.e = 0.0
			son("lampara_muere")
	if once("alza", 43.0):
		av.hold("cerdo_alzar", false)
		play_sound(main._stream("res://audio/sfx/saca_filo.wav"), -8.0)
	var k: float = _ss(t / 43.0)
	var sube: float = _ss((t - 42.5) / 1.1)      # la cámara sigue a la cuchilla hacia arriba
	_camera(Vector3(PASILLO.x, 1.5 - 0.45 * sube, PASILLO.y), Vector3(PASILLO.x - 5.0, 1.42 + 0.05 * k + 1.30 * sube, PASILLO.y - 1.15 + 0.35 * k + 0.45 * sube), FOV * (0.74 + 0.05 * sube), 0.008)

# ---------------------------------------------------------------- 5) la playa
const BX := 600.0    # la playa se construye lejos del mapa

func _start_beach() -> void:
	beach = Playa.new()
	beach.position.x = BX
	add_child(beach)
	beach_env = Playa.ambiente()
	cam.environment = beach_env
	lamp.visible = false
	fade_rect.color.a = 1.0
	play_sound(Synth.largo("olas"), -6.0, true)
	play_sound(Synth.largo("ukelele"), -8.0, true, 1.0, "Musica")

func _lerp3(a: Vector3, b: Vector3, k: float) -> Vector3:
	return a.lerp(b, k)

func _beach() -> void:
	if t >= fx.get("gull_n", 2.0):
		fx["gull_n"] = t + randf_range(2.0, 6.0)
		play_sound(Synth.largo("gaviota%d" % (randi() % 3)), -10.0, false, randf_range(0.92, 1.10))
	fade_rect.color.a = maxf(0.0, 1.0 - t / 2.5)
	var p: Vector3
	var l: Vector3
	if t < 6.0:
		p = _lerp3(Vector3(0, 3.2, 10), Vector3(1.5, 2.8, 8), _ss(t / 6.0))
		l = Vector3(-20, 6, -120)
	elif t < 16.0:
		var k: float = _ss((t - 6.0) / 10.0)
		p = _lerp3(Vector3(6, 2.6, 6), Vector3(1.4, 1.35, 0.9), k)
		l = _lerp3(Vector3(0, 1, 2.4), Vector3(0, 0.95, 2.9), k)
	elif t < 22.0:
		var k2: float = _ss((t - 16.0) / 6.0)
		p = _lerp3(Vector3(1.4, 1.35, 0.9), Vector3(0.85, 1.45, 1.55), k2)
		l = _lerp3(Vector3(0, 0.95, 2.9), Vector3(0, 0.9, 3.0), k2)
	else:
		var k3: float = _ss((t - 22.0) / 40.0)
		p = _lerp3(Vector3(0.85, 1.45, 1.55), Vector3(3.4, 3.5, 8.5), k3)
		l = _lerp3(Vector3(0, 0.9, 3.0), Vector3(-8, 1, -60), k3)
	_camera(p + Vector3(BX, 0, 0), l + Vector3(BX, 0, 0), 62.0, 0.0)
	sub_lbl.text = "Semanas después..." if t > 0.8 and t < 5.6 else ("Javier Simpape, ex operario 47. Sin delantal, sin número." if t > 16.5 and t < 21.5 else "")
	_rueda(22.0, 46.0, 0.0, get_viewport().get_visible_rect().size.x)
	# mientras descansa se van leyendo los archivos de la escena que viene, y con los créditos se arma, de a pocos
	if t > 16.5:
		if noti == null:
			if Engine.get_process_frames() % 3 == 0:
				Noticias.adelanta(1)
			if t > 24.0 and Noticias.leida():
				_arma_noticias()
		elif noti.falta():
			noti.arma(4.0)

# ---------------------------------------------------------------- 6) poscréditos: las noticias (noticias.gd)
func _arma_noticias() -> void:
	noti = Noticias.new(self)
	add_child(noti)

func _start_news() -> void:
	if beach == null:                # al probarla suelta
		_start_beach()
		for p in loops:
			p.queue_free()
		loops.clear()
	lamp.visible = false
	fade_rect.color.a = 1.0
	if noti == null:
		Noticias.adelanta(999)

func _news(delta: float) -> void:
	if noti == null or noti.falta():          # saltaron los créditos y todavía falta algo
		fx["cargando"] = fx.get("cargando", 0.0) + delta
		if fx["cargando"] > 0.4:
			sub_lbl.text = "Esa misma tarde..."
		if fx.get("salta", false):
			t = DURATION["noticias"]
			return
		t = 0.0
		if noti != null:
			noti.arma(30.0)
		elif Noticias.leida():
			_arma_noticias()
		return
	noti.cuadro(t, delta)

func cartel_fin(a: float) -> void:
	fin_lbl.visible = a > 0.0
	fin_lbl.modulate.a = a

func _end_news() -> void:
	fin_lbl.visible = false
	lamp.omni_range = 9.0
	lamp.light_energy = 0.55
	sub_lbl.text = ""
	fade_rect.color.a = 0.0
	if noti != null:
		noti.recoge_todo()
		noti = null
	beach.visible = true
	beach.cerdo.stop()
	beach.cerdo.loop("playa_descansa")
	cam.environment = beach_env
	lamp.visible = false
	t = 62.0                         # detrás de la pantalla final queda la vista larga de la playa
	_camera(Vector3(BX + 3.4, 3.5, 8.5), Vector3(BX - 8, 1, -60), 62.0, 0.0)

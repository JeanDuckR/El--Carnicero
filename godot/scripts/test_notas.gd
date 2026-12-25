extends Node
## Autoprueba de las notas y de la caricatura de quien las escribió:  -- --notas [--movil] [--shot=carpeta/nombre]
##   con --medir dice cuánto le cuesta al juego, y con --tira=5 --shot=foto.png junta veinte dibujos seguidos de la nota 5 (con --callado, cuando ya terminó de leer)
##   con --desfile pasan todos los autores, cada uno en su sala, para grabarlos (--write-movie salida.avi --fixed-fps 30 antes del --)
## Abre las notas de todos los autores por el mismo camino que el jugador, y mira que aparezca el que es, que hable, y que la hoja no se salga.

var main: Node
var fails: int = 0

func run(m: Node) -> void:
	main = m
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _espera(0.3)
	if OS.get_cmdline_user_args().has("--medir"):
		await _medir()
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--desfile"):
		await _desfile()
		get_tree().quit()
		return
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--fotos="):             # estas notas, con la letra más grande: --fotos=3+14 --shot=carpeta/nombre
			Ajustes.pon("letra", 150)
			for i in a.substr(8).split("+"):
				main._act({"k": "note", "i": int(i)})
				await _espera(1.4)
				await _shot("nota" + i)
				main.hud.close_note()
				await _espera(0.3)
			get_tree().quit()
			return
		if a.begins_with("--tira="):
			await _tira(int(a.substr(7)))
			get_tree().quit()
			return
	_tabla()
	var vistos := {}
	for i in range(main.W.notes.size()):
		var de: String = Autores.DE_NOTA[i]
		if vistos.has(de):
			continue
		vistos[de] = true
		main._act({"k": "note", "i": i})
		await _mira_nota(de, main.W.notes[i].v != null)
	main.hud.show_note("Una hoja clavada con un cuchillo", main.attic.NOTE, "rebelde", "b2")
	main.lee("b2")
	await _mira_nota("rebelde", true)
	Ajustes.pon("caricaturas", false)
	main._act({"k": "note", "i": 0})
	await _espera(0.2)
	_check(not main.hud.retrato.visible and not main.hud.retrato.dedos.visible, "apagadas en Ajustes, no aparecen")
	_check(absf(_hoja().get_center().x - main.hud.root.size.x / 2.0) < 2.0, "y la hoja queda en el centro")
	main.hud.close_note()
	Ajustes.pon("caricaturas", true)
	print("NOTAS FALLAS: ", fails)
	get_tree().quit(1 if fails > 0 else 0)

## Una nota de cada autor, leída cuatro segundos donde está en el mapa.
func _desfile() -> void:
	main.start_game("normal")
	main.menus.close()
	Ajustes.v.ensena = false
	for e in main.enemies:
		e.set_physics_process(false)
	await _espera(2.5)
	print("DESFILE desde el cuadro ", Engine.get_process_frames())
	var aire: PhysicsDirectSpaceState3D = main.player.get_world_3d().direct_space_state
	var vistos := {}
	for i in range(main.W.notes.size()):
		var de: String = Autores.DE_NOTA[i]
		if vistos.has(de):
			continue
		vistos[de] = true
		var n: Vector3 = main.note_nodes[i].global_position * Vector3(1, 0, 1)
		var lejos: float = 0.0
		var a: Vector3 = n
		for g in range(16):                    # mirando hacia donde haya más sala
			var d := Vector3(sin(g * TAU / 16.0), 0, cos(g * TAU / 16.0))
			var q: Dictionary = aire.intersect_ray(PhysicsRayQueryParameters3D.create(n + Vector3(0, 1.6, 0), n + Vector3(0, 1.6, 0) + d * 14.0, 1))
			var l: float = 14.0 if q.is_empty() else (q.position - n).length()
			if l > lejos:
				lejos = l
				a = d
		main.player.position = n + Vector3(0, 0.05, 0)
		main.player.yaw = atan2(-a.x, -a.z)
		await _espera(0.5)
		main._act({"k": "note", "i": i})
		await _espera(4.4)
		if vistos.size() == 5:                 # a uno se lo deja terminar, para ver qué hace callado
			while main.voice.playing:
				await _espera(0.1)
			await _espera(5.5)
		main.hud.close_note()
		await _espera(0.25)

## Veinte dibujos seguidos de una nota en una sola foto, para ver cómo se mueve.
func _tira(nota: int) -> void:
	main._act({"k": "note", "i": nota})
	var r: Retrato = main.hud.retrato
	if OS.get_cmdline_user_args().has("--callado"):
		while main.voice.playing:
			await _espera(0.1)
		await _espera(1.6)
	var fotos: Array = []
	var ultimo: int = 0
	while fotos.size() < 20:
		await RenderingServer.frame_post_draw
		if r.hechos != ultimo:
			ultimo = r.hechos
			var f: Image = get_viewport().get_texture().get_image()
			fotos.append(f.get_region(Rect2i(int(f.get_width() * 0.55), 0, int(f.get_width() * 0.45), f.get_height())))
	var t: Vector2i = fotos[0].get_size()
	var todo := Image.create_empty(t.x * 5, t.y * 4, false, fotos[0].get_format())
	for i in range(20):
		todo.blit_rect(fotos[i], Rect2i(Vector2i.ZERO, t), Vector2i(i % 5, i / 5) * t)
	todo.save_png(main.shot_path)

## Cuánto le cuesta al juego: solo, con la hoja y con la caricatura.
func _medir() -> void:
	for x in ["jugando", "con la hoja", "con la caricatura", "con la hoja", "con la caricatura"]:
		Ajustes.pon("caricaturas", x == "con la caricatura")
		var ya: int = Time.get_ticks_usec()
		if x != "jugando":
			main._act({"k": "note", "i": 0})
		var peor: float = 0.0
		var desde: int = ya
		while Time.get_ticks_usec() - desde < 800000:
			await get_tree().process_frame
			peor = maxf(peor, (Time.get_ticks_usec() - ya) / 1000.0)
			ya = Time.get_ticks_usec()
		var antes: int = Time.get_ticks_msec()
		var cuadros: int = 0
		while Time.get_ticks_msec() - antes < 2000:
			await get_tree().process_frame
			cuadros += 1
		print("%s: %.1f cuadros por segundo; al empezar, el cuadro más lento tardó %.0f ms" % [x, cuadros * 1000.0 / (Time.get_ticks_msec() - antes), peor])
		if x != "jugando":
			main.hud.close_note()

func _check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
	print(("ok    " if ok else "FALLA ") + what)

func _espera(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout

func _shot(n: String) -> void:
	if main.shot_path == "":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s_%s.png" % [main.shot_path.trim_suffix(".png"), n])

func _hoja() -> Rect2:
	var h: Control = main.hud.note_panel
	return Rect2(h.position + h.size * (Vector2.ONE - h.scale) / 2.0, h.size * h.scale)

func _tabla() -> void:
	_check(Autores.DE_NOTA.size() == main.W.notes.size(), "cada nota tiene su autor")
	_check(Autores.DE_NOTA.all(func(k): return Autores.TODOS.has(k) and Retrato.GENIO.has(k)), "y todos los autores existen")
	var firmas := {"Zahir": "capataz", "Menz,": "gerente", "Pezuña": "contador", "Pérez": "seguridad", "Torres": "mantenimiento", "Quiroz": "secretario", "Gaspar Kerrol": "rebelde", "K. P.": "escritor", "Kimey Pinto": "escritor"}
	for i in range(main.W.notes.size()):
		var s: String = main.W.notes[i].s
		var firma: String = s.substr(s.rfind("—")) if s.contains("—") else ""
		for k in firmas:
			if firma.contains(k):
				_check(Autores.DE_NOTA[i] == firmas[k], "la nota %d es de %s" % [i, firmas[k]])
		if s.contains("Me llamo Kimey Pinto") or s.contains("soy Kimey Pinto"):          # las que no firma, pero son suyas
			_check(Autores.DE_NOTA[i] == "escritor", "la nota %d es de Kimey Pinto" % i)

func _mira_nota(de: String, con_voz: bool) -> void:
	var r: Retrato = main.hud.retrato
	_check(r.visible and r.quien == de, "aparece " + de)
	_check(main.voice.playing == con_voz, "con voz" if con_voz else "sin voz")
	var mas: float = 0.0
	var peor: float = 0.0
	var antes: int = Time.get_ticks_msec()
	var cuadros: int = 0
	while Time.get_ticks_msec() - antes < 1500:
		await get_tree().process_frame
		cuadros += 1
		mas = maxf(mas, r.abre)
		peor = maxf(peor, r.tardo)
	_check(mas > (0.6 if con_voz else 0.25), "mueve la boca (%.2f)" % mas)
	_check(r.hechos >= mini(11, int(cuadros * 0.6)), "%d dibujos en 1,5 s, el más lento de %.0f ms, y el juego a %d por segundo" % [r.hechos, peor, cuadros / 1.5])
	for x in range(60):
		if main.shot_path == "" or r.abre > (0.45 if con_voz else 0.2):
			break
		await get_tree().process_frame
	await _shot(de)
	var h: Rect2 = _hoja()
	var s: Vector2 = main.hud.root.size
	_check(h.position.x >= 8.0 and h.end.x <= s.x - 100.0 and h.position.y >= 0.0 and h.end.y <= s.y, "la hoja entera en la pantalla")
	main.hud.close_note()
	for x in range(20):
		await _espera(0.05)
		if not r.visible:
			break
	_check(not r.visible and not r.dedos.visible and not main.hud.note_open and not get_tree().paused, "y se va con la hoja (%s %s %s %s)" % [r.visible, r.dedos.visible, main.hud.note_open, get_tree().paused])

extends Node
## Cuánta memoria ocupa el juego y en qué se va:  -- --memoria [--patata] [--detalle] [--todo]
## Con --todo recorre los lugares grandes, y al final entra al Endless.

var fallas: int = 0

func run(main: Node) -> void:
	Ajustes.ruta = "user://prueba_ajustes.json"      # se abre con los ajustes del jugador, pero nunca se los cambia
	await get_tree().create_timer(1.0).timeout
	_anota("portada")
	main.start_game("normal")
	main.menus.close()
	await get_tree().create_timer(4.0).timeout
	_anota("historia")
	if OS.get_cmdline_user_args().has("--todo"):
		for q in [["patio", 15.0, 35.0], ["sotano", 42.0, 14.0], ["gerencia", 90.5, 4.5], ["atico", 135.0, 18.5]]:
			main.player.global_position = Vector3(q[1], 0.05, q[2])
			main.player.hp = 100.0
			await get_tree().create_timer(2.5).timeout
			_anota(q[0])
	if OS.get_cmdline_user_args().has("--detalle"):
		_detalle()
	_revisa(main)
	print("MEMORIA FALLAS: %d" % fallas)
	get_tree().quit()

func _ve(bien: bool, que: String) -> void:
	if not bien:
		fallas += 1
		print("  FALLA: " + que)

## Cada textura quedó del tamaño que toca, y Ajustes avisa cuando hay que volver a abrir el juego.
func _revisa(main: Node) -> void:
	var p: bool = Patata.activo
	for q in [["est/s_muro_c.jpg", 512], ["est/s_muro_n.png", 512], ["est/s_letreros_c.jpg", 1024], ["est/camion_c.jpg", 1024], ["primera/brazos_c.jpg", 1024], ["gente/jefe_c.jpg", 512], ["est/mini_gen_c.jpg", 1024]]:
		var t: Texture2D = load("res://modelos/" + q[0])
		var grande: int = maxi(t.get_width(), t.get_height())
		_ve(grande == q[1] if p else grande >= q[1], "%s mide %d" % [q[0], grande])
		_ve(t.get_image().has_mipmaps(), "%s tiene sus versiones reducidas" % q[0])
	var texturas: float = Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0
	_ve(not p or texturas < 190.0, "las texturas ocupan %d MB" % texturas)
	main.menus.ajustes("imagen")
	var antes: String = Ajustes.v.calidad
	for k in ["patata", "media", "auto"]:
		main.menus._ajusta(k, "calidad")
		_ve(main.menus.nota_calidad.visible == (p or k == "patata"), "el aviso con la calidad en " + k)
	_ve(Patata.poca_memoria(3.8) and not Patata.poca_memoria(7.8) and not Patata.poca_memoria(-1.0), "reconoce un PC de 4 GB")
	Ajustes.v.calidad = antes
	main.menus.close()

func _anota(donde: String) -> void:
	print("MEMORIA %-10s texturas %4d MB  modelos %3d MB  resto %3d MB  (máximo %d)  recursos %d  nodos %d" % [donde, Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0,
			Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576.0, Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, Performance.get_monitor(Performance.MEMORY_STATIC_MAX) / 1048576.0,
			Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])

## Las imágenes que están en la memoria ahora, por carpeta y las más pesadas.
func _detalle() -> void:
	var l: Array = []
	_busca("res://modelos", l)
	_busca("res://arte", l)
	l.sort_custom(func(a, b): return a[0] > b[0])
	var suma: Dictionary = {}
	for t in l:
		var k: String = t[1].get_base_dir()
		suma[k] = suma.get(k, 0.0) + t[0]
	for k in suma:
		print("  %7.1f MB  %s" % [suma[k], k])
	for t in l.slice(0, 40):
		print("  %6.1f MB  %s  %s" % [t[0], t[2], t[1]])

func _busca(carpeta: String, l: Array) -> void:
	for d in DirAccess.get_directories_at(carpeta):
		_busca(carpeta.path_join(d), l)
	for f in DirAccess.get_files_at(carpeta):
		f = f.trim_suffix(".import")
		var p: String = carpeta.path_join(f)
		if not (f.get_extension() in ["png", "jpg"]) or not ResourceLoader.has_cached(p) or l.any(func(q): return q[1] == p):
			continue
		var t: Texture2D = load(p)
		var im: int = (t.get_format() if t.has_method("get_format") else Image.FORMAT_RGBA8)
		var bytes: float = {Image.FORMAT_DXT1: 0.5, Image.FORMAT_RGTC_R: 0.5, Image.FORMAT_L8: 1.0, Image.FORMAT_RGB8: 3.0, Image.FORMAT_RGBA8: 4.0}.get(im, 1.0)
		l.append([t.get_width() * t.get_height() * bytes * 1.33 / 1048576.0, p, "%dx%d f%d" % [t.get_width(), t.get_height(), im]])

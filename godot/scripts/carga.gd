class_name Carga
extends CanvasLayer
## Pantalla de carga. Mientras se ve la barra:
##  - lee en varios hilos los archivos de data/carga.json;
##  - le hace preparar a la tarjeta gráfica todos los tipos de material de data/tipos.json. La primera vez que se abre el juego los
##    compila y tarda; después los encuentra guardados y pasa rápido. Sin esto el juego se congelaba cada vez que aparecía uno nuevo.
##    Las dos listas se arman con herramientas/preparar_carga.py.
## Al final arma main.tscn y se desvanece sobre la portada. Para probarla:  -- --carga=<carpeta para las fotos>  [--tactil]

const PRUEBAS := ["--selftest", "--movil", "--mando", "--controles", "--endless", "--ritmo", "--jefes", "--coop=", "--pantallas=", "--animaciones=", "--vistas="]      # van directo al juego
const A_LA_VEZ := 32            # archivos que se leen al mismo tiempo
const SITIOS := ["", "o", "f", "of", "s"]      # luces que recibe cada muestra: ninguna, lámpara, linterna, las dos, foco con sombra
const CONSEJOS := [
	"Lee las notas: ahí se descubren las misiones.",
	"La fruta y la lechuga te devuelven vida. Guárdalas para cuando haga falta.",
	"Los enemigos sueltan monedas. Gástalas en la tienda.",
	"La llave inglesa arranca el generador y también gira las válvulas.",
	"Con una palanca se arrancan tablas y se fuerzan cerraduras.",
	"Si el agua echa chispas, no la pises.",
	"No mires fijo los cuadros de la gerencia.",
	"Un disparo se oye en las salas de al lado. La cuchilla, no.",
	"Si doblas dos esquinas y te agachas, te pierden el rastro.",
	"El golpe a quien no te vio llegar hace el doble de daño.",
	"Cada prisionero que liberas cuenta. Alguien lo va a recordar.",
	"En el Endless, la tienda y la armería abren en el descanso entre oleadas.",
	"El capataz tiene lo que hace falta para salir por el portón.",
]
# los que llevan @ nombran la tecla o el botón que tenga puesto el jugador (controles.gd)
const CONSEJOS_PC := ["Con @linterna prendes y apagas la linterna.", "Con @correr corres mientras caminas.", "Con @arma_sig sacas la próxima arma.", "Puedes cambiar todas las teclas en Ajustes, Controles."]
const CONSEJOS_MANDO := ["Con @correr corres mientras caminas.", "Con @linterna prendes y apagas la linterna.", "En el centro la palanca de mirar es más suave: úsala para apuntar.", "Puedes cambiar los botones del mando en Ajustes, Controles."]
const CONSEJOS_CELULAR := ["Lleva el joystick a fondo para correr.", "Deja el dedo en el botón de atacar y arrástralo para apuntar.", "Puedes mover y agrandar cada botón en Ajustes, Controles.",
	"Hay dos diseños de botones: uno con pocos y otro con todos. Se eligen en Ajustes, Controles."]

static var _tipos: Array = []           # materiales ya preparados: mientras alguien los tenga, la tarjeta no los olvida

var solo_tapa: bool = false             # al reintentar: solo tapa mientras se vuelve a armar la escena
var fotos: String = ""
var celular: bool = false
var todo: Control
var columna: VBoxContainer
var barra: ColorRect
var letrero: Label
var numero: Label
var consejo: Label
var avance: float = 0.0
var meta: float = 0.0
var empezo: int = 0                     # el reloj de los cuadros se queda corto cuando un cuadro tarda mucho: aquí se usa la hora
var leidos: int = 0
var archivos: int = 1
var hechos: int = 0
var pasos: Array = []                   # [material, sitio, uno | muchos]
var de_a: int = 1
var taller: SubViewport
var muestras: Array = []
var _malla: ArrayMesh
var _guardados: Array = []              # lo leído, para que no se suelte antes de que la escena lo use
var _consejos: Array = []

func _ready() -> void:
	layer = 120
	empezo = Time.get_ticks_msec()
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args: PackedStringArray = OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--carga="):
			fotos = a.substr(8)
	Ajustes.prepara(en_prueba())
	Patata.prepara()
	if not solo_tapa and fotos == "" and en_prueba():
		get_tree().change_scene_to_file.call_deferred("res://main.tscn")
		return
	celular = OS.has_feature("mobile") or args.has("--tactil")
	var mando: bool = Mando.hay()
	if mando and not Mando.activo and not Input.get_connected_joypads().is_empty():
		Mando.estilo = Mando.estilo_de(Input.get_joy_name(Input.get_connected_joypads()[0]))
	_consejos = CONSEJOS + (CONSEJOS_MANDO if mando else (CONSEJOS_CELULAR if celular else CONSEJOS_PC)).map(func(c): return Controles.nombra(c, mando)).filter(func(c): return not c.contains("(sin "))
	_consejos.shuffle()
	Ui.escala(get_window(), 1.25 if celular else 1.0)
	Ui.vestir()
	_dibuja()
	if not solo_tapa:
		_carga.call_deferred()

## Se abrió para una prueba automática.
static func en_prueba() -> bool:
	return Array(OS.get_cmdline_user_args()).any(func(a): return PRUEBAS.any(func(p): return a.begins_with(p)))

## Vuelve a armar la escena actual (reintentar, ir al Endless) con esta pantalla encima.
static func recarga(arbol: SceneTree) -> void:
	var c: Carga = load("res://scripts/carga.gd").new()
	c.solo_tapa = true
	arbol.root.add_child(c)
	for i in range(2):
		await arbol.process_frame
	arbol.reload_current_scene()
	for i in range(4):
		await arbol.process_frame
	c.meta = 1.0
	c._se_va()

func _dibuja() -> void:
	todo = ColorRect.new()
	todo.color = Color(0.02, 0.01, 0.01)
	todo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(todo)
	var fondo := TextureRect.new()
	fondo.texture = Ui.img("portada")
	fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fondo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	todo.add_child(fondo)
	var vb: VBoxContainer = Ui.portada(todo)
	columna = vb
	var aire := Control.new()
	aire.custom_minimum_size.y = 14.0
	vb.add_child(aire)
	var tubo := Control.new()
	tubo.custom_minimum_size = Vector2(480, 38)
	vb.add_child(tubo)
	barra = Ui.liquido(tubo, Rect2(31, 9, 419, 19), Color(0.86, 0.10, 0.05), Color(0.26, 0.01, 0.01))
	Ui.imagen(tubo, "jefe", Rect2(0, 0, 480, 37))
	var f: HBoxContainer = Ui.fila(vb, 8)
	letrero = Ui.texto(f, "Cargando...", 16, Ui.APAGADO)
	letrero.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	numero = Ui.texto(f, "", 18, Ui.HUESO, "titulo")
	var aire2 := Control.new()
	aire2.custom_minimum_size.y = 34.0
	vb.add_child(aire2)
	Ui.texto(vb, "CONSEJO", 18, Ui.ROJO, "titulo")
	consejo = Ui.contorno(Ui.texto(vb, _consejos[0], 24, Ui.HUESO, "mano"), 5)
	consejo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	consejo.custom_minimum_size = Vector2(480, 64)
	consejo.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	if not solo_tapa:
		var av: Label = Ui.contorno(Ui.texto(todo, "Este juego tiene violencia, sangre, sustos y luces que parpadean. Los destellos se apagan en Ajustes, en Imagen.", 14, Color(Ui.HUESO, 0.62)), 3)
		av.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 14)
		av.grow_vertical = Control.GROW_DIRECTION_BEGIN
		av.offset_left = 62.0
	if solo_tapa:
		avance = 0.55
		meta = 0.9

func _process(d: float) -> void:
	if barra == null:
		return
	if celular:
		Ui.encoge(columna)
	avance = maxf(avance, lerpf(avance, meta, 1.0 - exp(-minf(d, 0.1) * 7.0)))
	(barra.material as ShaderMaterial).set_shader_parameter("nivel", avance)
	(barra.material as ShaderMaterial).set_shader_parameter("antes", 0.0)
	numero.text = "" if solo_tapa else "%d %%" % int(round(avance * 100.0))
	consejo.text = _consejos[int(_segundos() / 6.0) % _consejos.size()]

func _segundos() -> float:
	return (Time.get_ticks_msec() - empezo) / 1000.0

# ---------------------------------------------------------------- leer y preparar
func _carga() -> void:
	for i in range(2):                       # primero, que se vea la pantalla
		await get_tree().process_frame
	var t0: int = Time.get_ticks_msec()
	var texturas: Array = []
	var modelos: Array = []
	for p in JSON.parse_string(FileAccess.get_file_as_string("res://data/carga.json")):
		(modelos if String(p).ends_with(".glb") else texturas).append(p)
	archivos = texturas.size() + modelos.size() + 1
	var leyendo: Array = ["res://main.tscn"]
	ResourceLoader.load_threaded_request(leyendo[0])
	_arma_taller()
	var total: int = maxi(1, pasos.size())
	var t_archivos: int = 0
	var t_tipos: int = 0
	var siguiente: float = 1.0
	var a_la_vez: int = 6 if Patata.activo else A_LA_VEZ
	while true:
		for i in range(leyendo.size() - 1, -1, -1):
			var e: int = ResourceLoader.load_threaded_get_status(leyendo[i])
			if e == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				continue
			if e == ResourceLoader.THREAD_LOAD_LOADED:
				_guardados.append(ResourceLoader.load_threaded_get(leyendo[i]))
			leyendo.remove_at(i)
			leidos += 1
		# los modelos usan las texturas: van después
		while leyendo.size() < a_la_vez and not (texturas.is_empty() and modelos.is_empty()):
			if texturas.is_empty() and leyendo.any(func(q): return not String(q).ends_with(".glb") and not String(q).ends_with(".tscn")):
				break
			var p: String = texturas.pop_front() if not texturas.is_empty() else modelos.pop_front()
			if ResourceLoader.exists(p) and ResourceLoader.load_threaded_request(p) == OK:
				leyendo.append(p)
			else:
				leidos += 1
		if leyendo.is_empty() and texturas.is_empty() and modelos.is_empty() and t_archivos == 0:
			t_archivos = Time.get_ticks_msec() - t0
		if not pasos.is_empty() or not muestras.is_empty():
			_prepara()
			if pasos.is_empty() and muestras.is_empty():
				t_tipos = Time.get_ticks_msec() - t0
		elif t_archivos > 0:
			break
		meta = 0.35 * leidos / archivos + 0.60 * hechos / total
		if _segundos() > 5.0 and hechos < total:
			letrero.text = "Preparando los gráficos. Tarda así solo la primera vez."
		if fotos != "" and _segundos() > siguiente:
			_foto("carga_%02d" % int(siguiente))
			siguiente += 4.0
		await get_tree().process_frame
	taller.queue_free()
	letrero.text = "Entrando..."
	meta = 1.0
	for i in range(8):
		await get_tree().process_frame
	var escena: PackedScene = ResourceLoader.load("res://main.tscn")
	var t1: int = Time.get_ticks_msec()
	var juego: Node = escena.instantiate()
	get_tree().root.add_child(juego)
	get_tree().current_scene = juego
	var t2: int = Time.get_ticks_msec()
	for i in range(4):
		await get_tree().process_frame
	print("carga: archivos %d ms, tipos %d ms (%d), escena %d ms, primeros cuadros %d ms, total %d ms" % [t_archivos, t_tipos, total, t2 - t1, Time.get_ticks_msec() - t2, Time.get_ticks_msec()])
	_guardados.clear()
	_se_va()

func _se_va() -> void:
	Parche.Arranque.llego()
	todo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if fotos != "":
		await _foto("carga_fin")
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(todo, "modulate:a", 0.0, 0.5)
	await tw.finished
	if fotos != "":
		await _foto("portada")
		get_tree().quit()
	queue_free()

func _foto(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(fotos.path_join(n + ".png"))

# ---------------------------------------------------------------- muestras de cada material, una por combinación de luces
func _arma_taller() -> void:
	taller = SubViewport.new()
	taller.size = Vector2i(64, 64)
	taller.own_world_3d = true
	taller.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(taller)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 34.0
	cam.position.z = 10.0
	cam.environment = Est.ambiente()
	taller.add_child(cam)
	for i in range(SITIOS.size()):
		var x: float = _x(i)
		if "o" in SITIOS[i] or SITIOS[i] == "s":
			var o := OmniLight3D.new()
			o.omni_range = 2.5
			o.position = Vector3(x, 0, 1)
			taller.add_child(o)
		if "f" in SITIOS[i] or SITIOS[i] == "s":
			var f := SpotLight3D.new()
			f.spot_range = 3.0
			f.spot_angle = 25.0
			f.position = Vector3(x, 0, 2)
			f.shadow_enabled = SITIOS[i] == "s"
			taller.add_child(f)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in [Vector3(-0.5, -0.5, 0), Vector3(0.5, 0.5, 0), Vector3(0.5, -0.5, 0), Vector3(-0.5, -0.5, 0), Vector3(-0.5, 0.5, 0), Vector3(0.5, 0.5, 0)]:
		st.set_normal(Vector3.BACK)
		st.set_tangent(Plane(1, 0, 0, 1))
		st.set_color(Color.WHITE)
		st.set_uv(Vector2(v.x + 0.5, 0.5 - v.y))
		st.add_vertex(v)
	_malla = st.commit()
	var fichas: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/tipos.json"))
	for f in fichas:
		var m: Material = Tipos.material(f)
		_tipos.append(m)
		for uso in ["uno", "muchos"]:
			for luz in f.get(uso, []):
				pasos.append([m, SITIOS.find(luz), uso])

func _x(i: int) -> float:
	return (i - (SITIOS.size() - 1) / 2.0) * 6.5

# Pone algunas muestras delante de la cámara. Si el cuadro anterior tardó es que está compilando: van de a una, para que la barra avance.
func _prepara() -> void:
	hechos += muestras.size()
	for m in muestras:
		m.queue_free()
	muestras.clear()
	de_a = mini(de_a * 2, 24) if get_process_delta_time() < 0.05 else 1
	for i in range(mini(de_a, pasos.size())):
		var p: Array = pasos.pop_front()
		var n: Node3D
		if p[2] == "muchos":
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.use_custom_data = true
			mm.mesh = _malla
			mm.instance_count = 1
			mm.set_instance_color(0, Color.WHITE)
			mm.set_instance_transform(0, Transform3D.IDENTITY)
			var q := MultiMeshInstance3D.new()
			q.multimesh = mm
			q.material_override = p[0]
			n = q
		else:
			var mi := MeshInstance3D.new()
			mi.mesh = _malla
			mi.material_override = p[0]
			n = mi
		n.position = Vector3(_x(p[1]), 0, 0)
		taller.add_child(n)
		muestras.append(n)
	if not muestras.is_empty():
		taller.render_target_update_mode = SubViewport.UPDATE_ONCE

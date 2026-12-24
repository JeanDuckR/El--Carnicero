class_name CoopUi
extends RefCounted
## Pantallas para jugar entre varios: cómo juntarse, el código, la sala y los avisos de la conexión. Usa las piezas de menus.gd.

const LETRAS := "ABCDEFGHJKLMNPQRSTUVWXYZ"      # las del servidor: sin la I ni la O, que se confunden con números
const MODOS := [["facil", "Fácil", "corazon"], ["normal", "Normal", "c_cerdo"], ["dificil", "Difícil", "craneo"], ["pesadilla", "Pesadilla", "llama"], ["endless", "Endless", "infinito"]]
const TIPO_VIEJO := 8000                        # si en este tiempo (ms) no saludó, juega con la versión anterior

var menus: CanvasLayer
var main: Node
var cod: String = ""
var casillas: Array = []
var dir_lbl: Label
var dir: String = ""
var estado: Label
var lista: VBoxContainer         # salas de esta Wi-Fi
var modo: String = "normal"
var _firma: String = ""

func setup(m: CanvasLayer) -> void:
	menus = m
	main = m.main

func _nombre() -> String:
	if Ajustes.v.nombre != "":
		return Ajustes.v.nombre
	return Red.limpia(str(main.account.s.u)) if main.account.logged() else "Cerdo"

func _guarda_nombre() -> void:
	if menus.fields.has("quien") and is_instance_valid(menus.fields.quien):
		Ajustes.v.nombre = Red.limpia(menus.fields.quien.text)
		Ajustes.guarda()

func aspecto() -> Dictionary:
	var s: Dictionary = main.endless.save
	return {"skin": s.skin, "hat": s.hat, "title": s.title}

# ---------------------------------------------------------------- cómo juntarse
func inicio(por: String = "") -> void:
	main.oye_red()
	Red.uno.busca(true)
	menus.fields = {}
	var vb: VBoxContainer = menus._open("coop", 940, 0.94)
	Ui.cabeza(vb, "COOPERATIVO", "personas")
	if por != "":
		menus._label(vb, por, 17, Color(1.0, 0.62, 0.52))
	menus._label(vb, "Hasta %d cerdos, en la Historia o en el Endless. Las monedas, las llaves y las misiones son de todos. Si uno cae, otro lo levanta." % Red.MAXP, 16, Ui.APAGADO)
	var f: HBoxContainer = Ui.fila(vb, 12, BoxContainer.ALIGNMENT_CENTER)
	Ui.texto(f, "Tu nombre", 17, Ui.HUESO, "fuerte")
	var e := LineEdit.new()
	e.max_length = 16
	e.text = _nombre()
	e.custom_minimum_size = Vector2(280, 42)
	e.text_submitted.connect(func(_t): e.release_focus())
	f.add_child(e)
	menus.fields["quien"] = e
	var h: HBoxContainer = Ui.fila(vb, 20)
	var a: VBoxContainer = _columna(h, "POR INTERNET")
	Ui.carta(a, "jugar", "Crear una sala", "Te da un código de 4 letras para tus amigos", Vector2(450, 64), _crea.bind(false), false, true)
	Ui.carta(a, "candado", "Entrar con un código", "Lo ve en su pantalla quien creó la sala", Vector2(450, 64), codigo)
	menus._label(a, "Usa el servidor gratuito del juego. Si nadie lo estaba usando, tarda hasta un minuto en despertar.", 14, Ui.APAGADO)
	var b: VBoxContainer = _columna(h, "EN LA MISMA WI-FI, SIN INTERNET")
	Ui.carta(b, "casa", "Crear una sala aquí", "Los demás la ven aparecer en esta pantalla", Vector2(450, 64), _crea.bind(true))
	lista = Ui.pila(b, 8)
	lista.custom_minimum_size = Vector2(450, 140)
	_salas()
	menus._button(vb, "⬅ Volver", volver)

func _columna(padre: Node, t: String) -> VBoxContainer:
	var v: VBoxContainer = Ui.pila(padre, 8)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Ui.texto(v, t, 17, Color(0.98, 0.62, 0.34), "titulo", HORIZONTAL_ALIGNMENT_CENTER)
	return v

# las que contestaron en esta Wi-Fi
func _salas() -> void:
	if not is_instance_valid(lista):
		return
	for c in lista.get_children():
		lista.remove_child(c)
		c.queue_free()
	var l: Dictionary = Red.uno.cerca
	for d in l:
		var s: Dictionary = l[d]
		Ui.carta(lista, "personas", "Sala de " + s.n, "%d de %d jugadores%s" % [s.j, Red.MAXP, " · ya está jugando" if s.e else ""], Vector2(450, 60), _entra_en.bind("%s:%d" % [d, s.p]), s.j >= Red.MAXP, true)
	if l.is_empty():
		menus._label(lista, "Buscando salas en tu Wi-Fi…", 16, Ui.APAGADO)
	menus._button(lista, "No aparece: escribir su dirección", direccion)

func volver() -> void:
	_guarda_nombre()
	Red.uno.busca(false)
	menus.inicio()

func _crea(wifi: bool) -> void:
	_guarda_nombre()
	Red.uno.pon_aspecto(aspecto())
	Red.uno.crea(_nombre(), wifi)

func _entra_en(d: String) -> void:
	_guarda_nombre()
	Red.uno.pon_aspecto(aspecto())
	Red.uno.une_en(_nombre(), d)

# ---------------------------------------------------------------- código de la sala
func codigo() -> void:
	_guarda_nombre()
	cod = ""
	var vb: VBoxContainer = menus._open("coop_cod", 640, 0.94)
	Ui.cabeza(vb, "CÓDIGO DE LA SALA", "candado", 28)
	var f: HBoxContainer = Ui.fila(vb, 12, BoxContainer.ALIGNMENT_CENTER)
	casillas = []
	for i in range(4):
		var p: PanelContainer = Ui.panel(f, Ui.lisa(Color(0.02, 0.055, 0.03), Color(0.30, 0.27, 0.24), 3, Vector2(10, 2), 4))
		p.custom_minimum_size = Vector2(78, 84)
		casillas.append(Ui.texto(p, "·", 56, Color(0.45, 1.0, 0.45), "maquina", HORIZONTAL_ALIGNMENT_CENTER))
	_teclado(vb, LETRAS.split(""), 8, Vector2(72, 54), letra)
	var pie: HBoxContainer = Ui.fila(vb, 10, BoxContainer.ALIGNMENT_CENTER)
	for q in [["Borrar", borra], ["⬅ Volver", inicio]]:
		menus._button(pie, q[0], q[1]).custom_minimum_size.x = 220.0

func _teclado(vb: Node, teclas: Array, columnas: int, lado: Vector2, f: Callable) -> void:
	var c := CenterContainer.new()
	vb.add_child(c)
	var g := GridContainer.new()
	g.columns = columnas
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	c.add_child(g)
	for k in teclas:
		var b: Button = menus._button(g, k, f.bind(k))
		b.custom_minimum_size = lado
		b.add_theme_font_override("font", Ui.letra("titulo"))
		b.add_theme_font_size_override("font_size", 25)

func letra(k: String) -> void:
	k = k.to_upper()
	if cod.length() >= 4 or not LETRAS.contains(k):
		return
	cod += k
	main.sfx_ui("tecla")
	_pinta_cod()
	if cod.length() == 4:
		Red.uno.pon_aspecto(aspecto())
		Red.uno.une(_nombre(), cod)

func borra() -> void:
	if menus.kind == "coop_dir":
		dir = dir.left(-1)
		dir_lbl.text = dir
	else:
		cod = cod.left(-1)
		_pinta_cod()
	main.sfx_ui("tecla")

func _pinta_cod() -> void:
	for i in range(4):
		casillas[i].text = cod[i] if i < cod.length() else "·"

# ---------------------------------------------------------------- dirección en la Wi-Fi
func direccion() -> void:
	_guarda_nombre()
	var mias: Array = Red.direcciones()
	dir = (mias[0] as String).rsplit(".", true, 1)[0] + "." if not mias.is_empty() else ""
	var vb: VBoxContainer = menus._open("coop_dir", 460, 0.94)
	Ui.cabeza(vb, "DIRECCIÓN", "casa", 28)
	menus._label(vb, "La que ve en su pantalla quien creó la sala. Se parece a 192.168.1.20", 15, Ui.APAGADO)
	var p: PanelContainer = Ui.panel(vb, Ui.lisa(Color(0.02, 0.055, 0.03), Color(0.30, 0.27, 0.24), 3, Vector2(10, 4), 4))
	dir_lbl = Ui.texto(p, dir, 34, Color(0.45, 1.0, 0.45), "maquina", HORIZONTAL_ALIGNMENT_CENTER)
	_teclado(vb, ["1", "2", "3", "4", "5", "6", "7", "8", "9", ".", "0", ":"], 3, Vector2(110, 50), cifra)
	var pie: HBoxContainer = Ui.fila(vb, 10, BoxContainer.ALIGNMENT_CENTER)
	for q in [["Entrar", entra_dir], ["Borrar", borra], ["⬅ Volver", inicio]]:
		menus._button(pie, q[0], q[1]).custom_minimum_size.x = 142.0

func cifra(k: String) -> void:
	if dir.length() < 21:
		dir += k
		dir_lbl.text = dir
		main.sfx_ui("tecla")

func entra_dir() -> void:
	_entra_en(dir)

## Teclado de verdad en las pantallas del código y de la dirección.
func tecla(ev: InputEventKey) -> void:
	var u: String = String.chr(ev.unicode) if ev.unicode > 32 else ""
	if ev.physical_keycode == KEY_BACKSPACE:
		borra()
	elif ev.ctrl_pressed and ev.physical_keycode == KEY_V:
		for c in DisplayServer.clipboard_get().strip_edges().left(21):
			letra(c) if menus.kind == "coop_cod" else cifra(c)
	elif menus.kind == "coop_cod" and u != "":
		letra(u)
	elif menus.kind == "coop_dir":
		if ev.physical_keycode in [KEY_ENTER, KEY_KP_ENTER]:
			entra_dir()
		elif u != "" and "0123456789.:".contains(u):
			cifra(u)

# ---------------------------------------------------------------- entrando
func conectando() -> void:
	if menus.kind != "coop_va":
		var vb: VBoxContainer = menus._open("coop_va", 600, 0.94)
		Ui.cabeza(vb, "COOPERATIVO", "personas")
		estado = menus._label(vb, "", 18)
		estado.custom_minimum_size.y = 90.0
		estado.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		menus._button(vb, "Cancelar", cancela)
	var r: Red = Red.uno
	match r.fase:
		"despierta": estado.text = "Despertando el servidor…\nSi nadie lo estaba usando, puede tardar hasta un minuto."
		"vuelve": estado.text = "Se cortó la conexión. Volviendo a entrar…"
		_: estado.text = "Abriendo la sala…" if r.soy_host else "Entrando a la sala…"

func cancela() -> void:
	Red.uno.sal()
	inicio()

# ---------------------------------------------------------------- la sala
func sala() -> void:
	var r: Red = Red.uno
	r.busca(false)
	_firma = _foto()
	var vb: VBoxContainer = menus._open("sala", 940, 0.94)
	if r.en_wifi:
		Ui.cabeza(vb, "SALA EN TU WI-FI", "casa")
		if r.soy_host:
			var mias: Array = Red.direcciones()
			menus._label(vb, "A los demás les aparece sola en Cooperativo. Si no la ven, que escriban esta dirección:", 16, Ui.APAGADO)
			Ui.contorno(Ui.texto(vb, "   ".join(mias.slice(0, 2)) if not mias.is_empty() else "Este aparato no está en una Wi-Fi", 30, Color(0.45, 1.0, 0.45), "maquina", HORIZONTAL_ALIGNMENT_CENTER), 4)
	else:
		Ui.cabeza(vb, "SALA", "personas")
		var f: HBoxContainer = Ui.fila(vb, 16, BoxContainer.ALIGNMENT_CENTER)
		Ui.texto(f, "Código para tus amigos", 17, Ui.APAGADO, "fuerte")
		var p: PanelContainer = Ui.panel(f, Ui.lisa(Color(0.02, 0.055, 0.03), Color(0.30, 0.27, 0.24), 3, Vector2(22, 0), 4))
		Ui.texto(p, " ".join(r.codigo.split("")), 46, Color(0.45, 1.0, 0.45), "maquina")
		if not main.touch_on:
			menus._button(f, "Copiar", func(): DisplayServer.clipboard_set(r.codigo)).custom_minimum_size.x = 120.0
	var h: HBoxContainer = Ui.fila(vb, 22)
	var a: VBoxContainer = _columna(h, "JUGADORES")
	var l: Array = r.jugadores.keys()
	l.sort_custom(func(x, y): return r.jugadores[x].x < r.jugadores[y].x)
	for i in l:
		_jugador(a, i, r.jugadores[i])
	for i in range(r.lugares - l.size()):
		var v: PanelContainer = Ui.panel(a, Ui.lisa(Color(0.04, 0.03, 0.028, 0.35), Color(0.30, 0.25, 0.22, 0.35), 1, Vector2(14, 0), 5))
		v.custom_minimum_size = Vector2(440, 46)
		Ui.texto(v, "Lugar libre", 16, Color(Ui.APAGADO, 0.5))
	var b: VBoxContainer = _columna(h, "QUÉ JUGAR")
	if r.soy_host:
		var g := GridContainer.new()
		g.columns = 2
		g.add_theme_constant_override("h_separation", 8)
		g.add_theme_constant_override("v_separation", 8)
		b.add_child(g)
		for q in MODOS:
			var c: Button = Ui.carta(g, q[2], ("Historia: " if q[0] != "endless" else "") + q[1], "", Vector2(217, 52), _elige.bind(q[0]))
			if q[0] == modo:
				c.add_theme_stylebox_override("normal", Ui.caja("boton_hundido", Vector2(16, 14), Vector2(16, 6)))
				(c.get_meta("fila").get_child(1).get_child(0) as Label).add_theme_color_override("font_color", Ui.ORO)
		var j: Button = Ui.carta(b, "jugar", "EMPEZAR", "", Vector2(0, 66), func(): Red.uno.empieza(modo), false, true)
		j.set_meta("primero", true)
		(j.get_meta("fila").get_child(1).get_child(0) as Label).add_theme_font_size_override("font_size", 30)
		menus._label(b, "También se puede entrar con la partida empezada.", 14, Ui.APAGADO)
	else:
		menus._label(b, "%s elige qué jugar y empieza la partida." % r.jugadores.get(r.host_id, {}).get("n", "El anfitrión"), 17)
		menus._label(b, "Quédate cerca del equipo: si caes, alguien tiene que llegar a levantarte.", 15, Ui.APAGADO)
	menus._button(vb, "⬅ Salir de la sala", sale)

func _elige(m: String) -> void:
	modo = m
	sala()

func _jugador(padre: Node, i: int, q: Dictionary) -> void:
	var col: Color = Red.COLORES[q.x]
	var p: PanelContainer = Ui.panel(padre, Ui.lisa(Color(col.r * 0.16, col.g * 0.16, col.b * 0.16, 0.85), Color(col, 0.75), 1, Vector2(12, 1), 5))
	p.custom_minimum_size = Vector2(440, 46)
	var h: HBoxContainer = Ui.fila(p, 12)
	Ui.ver_icono(h, "c_cerdo", 34).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var v: VBoxContainer = Ui.pila(h, -4)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Ui.contorno(Ui.texto(v, q.n, 20, col.lightened(0.25), "fuerte"), 3)
	if not q.ok:
		var viejo: bool = Time.get_ticks_msec() - int(q.t) > TIPO_VIEJO
		Ui.texto(v, "Tiene la versión anterior del juego: no puede jugar" if viejo else "Entrando…", 13, Color(1.0, 0.62, 0.52) if viejo else Ui.APAGADO)
	else:
		var t: Array = main.endless.find_item("title", str(q.look.get("title", "novato")))
		if not t.is_empty():
			Ui.texto(v, t[1], 13, Ui.APAGADO)
	var marca: String = "Anfitrión" if i == Red.uno.host_id else ""
	if i == Red.uno.id:
		marca = "Tú" + (" · anfitrión" if marca != "" else "")
	Ui.texto(h, marca, 15, Ui.ORO, "fuerte")

func sale() -> void:
	menus.pregunta("¿SALIR DE LA SALA?", "La sala se cierra para todos." if Red.uno.soy_host else "Puedes volver a entrar mientras la sala siga abierta.", "Salir", cancela, sala)

# lo que se ve de la sala: si no cambió, no hay que rehacer la pantalla
func _foto() -> String:
	var r: Red = Red.uno
	var t: int = Time.get_ticks_msec()
	return str([r.codigo, r.soy_host, modo, r.jugadores.keys().map(func(i): return [i, r.jugadores[i].n, r.jugadores[i].x, r.jugadores[i].ok, r.jugadores[i].look, not r.jugadores[i].ok and t - int(r.jugadores[i].t) > TIPO_VIEJO])])

var _t: float = 0.0
func cada(delta: float) -> void:
	_t += delta
	if _t > 0.5 and menus.kind == "sala":
		_t = 0.0
		if Red.hay() and _foto() != _firma:
			sala()

# ---------------------------------------------------------------- cambios de la conexión
func cambio() -> void:
	var r: Red = Red.uno
	match r.fase:
		"despierta", "conecta", "vuelve":
			conectando()
		"sala":
			if menus.kind != "pregunta" and (menus.kind != "sala" or _foto() != _firma):
				sala()
		"":
			if r.error != "" and menus.kind in ["coop", "coop_va", "coop_cod", "coop_dir", "sala", "pregunta"]:
				inicio(r.error)
				r.error = ""
			elif menus.kind == "coop":
				_salas()

## La partida se terminó porque se cerró la sala.
func fin(por: String) -> void:
	var vb: VBoxContainer = menus._open("coop_fin", 600, 0.88)
	Ui.cabeza(vb, "FIN DE LA PARTIDA", "personas")
	menus._label(vb, por, 19)
	menus._button(vb, "🏠 Volver al menú", main._otra.bind(""))

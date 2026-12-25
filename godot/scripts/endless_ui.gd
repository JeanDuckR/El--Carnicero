extends RefCounted
## Pantallas del Endless: lobby, tienda de aspectos, clasificación, armería y fin de partida.

const TABS := [["skin", "Skins"], ["hat", "Sombreros"], ["blade", "Filos"], ["title", "Títulos"]]
const EL_VERBO := {"f": "quemas", "h": "congelas", "t": "empujan", "a": "arrastran"}

var ed: Node
var main: Node
var from_over: bool = false
var net_rows: String = ""

func setup(e: Node) -> void:
	ed = e
	main = e.main

func _m() -> CanvasLayer:
	return main.menus

## Recarga la escena: "endless" empieza otra partida, "lobby" abre el lobby y "" vuelve al menú principal.
func again(mode: String) -> void:
	main.set_boot(mode)
	main.restart()

# ---------------------------------------------------------------- piezas
## Número grande con su ícono y su nombre.
func _dato(padre: Node, ico: String, n: String, t: String) -> void:
	var c: PanelContainer = Ui.panel(padre, Ui.lisa(Color(0.04, 0.03, 0.028, 0.6), Color(0.30, 0.25, 0.22, 0.6), 1, Vector2(12, 7), 5))
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h: HBoxContainer = Ui.fila(c, 10)
	Ui.ver_icono(h, ico, 40)
	var v: VBoxContainer = Ui.pila(h, -5)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	Ui.texto(v, n, 24, Ui.HUESO, "titulo")
	Ui.texto(v, t, 13, Ui.APAGADO)

func _rejilla(padre: Node) -> GridContainer:
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	padre.add_child(g)
	return g

# ---------------------------------------------------------------- lobby
func lobby() -> void:
	from_over = false
	var vb: VBoxContainer = _m()._open("e24_lobby", 880, 0.94)
	Ui.cabeza(vb, "MODO ENDLESS", "infinito")
	var h: HBoxContainer = Ui.fila(vb, 22)
	_vitrina(h, Vector2i(260, 372))
	var v: VBoxContainer = Ui.pila(h, 10)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var d: Dictionary = ed.save
	var g: GridContainer = _rejilla(v)
	_dato(g, "trofeo", "Oleada %d" % d.best, "tu récord")
	_dato(g, "craneo", str(d.bk), "bajas en tu mejor partida")
	_dato(g, "moneda", str(d.coins), "monedas para la tienda")
	_dato(g, "c_skibidi" if d.boss > 0 else "duda", str(d.boss) if d.boss > 0 else "???", "Skibidis vencidos" if d.boss > 0 else "algo te espera muy lejos")
	var l: Label = Ui.texto(v, "Oleadas sin fin con 10 segundos de descanso. Cada oleada superada te da 1 moneda." + (" Desde la oleada 100, algo sale del inodoro." if d.boss > 0 else " Pocos han llegado a la 100."), 15, Ui.APAGADO)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var j: Button = Ui.carta(v, "jugar", "JUGAR", "", Vector2(0, 74), play, false, true)
	(j.get_meta("fila").get_child(1).get_child(0) as Label).add_theme_font_size_override("font_size", 34)
	var r: HBoxContainer = Ui.fila(v, 8)
	for b in [_m()._button(r, "🛒 Tienda", shop.bind("skin")), _m()._button(r, "🏆 Clasificación", board.bind("loc"))]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_m()._button(v, "⬅ Menú principal", menu)

func play() -> void:
	if main.player_started():
		again("endless")
		return
	_m().close()
	ed.start()

func menu() -> void:
	if main.player_started():
		again("")
		return
	_m().difficulty()

# el cerdo con el aspecto puesto, dentro de una vitrina con su título. `prueba`: lo que se está mirando en la tienda sin haberlo comprado
func _vitrina(padre: Node, lado: Vector2i, prueba: Dictionary = {}) -> void:
	var v: VBoxContainer = Ui.pila(padre, 6)
	var marco: PanelContainer = Ui.panel(v, Ui.lisa(Color(0.035, 0.025, 0.024, 0.8), Color(0.42, 0.33, 0.27, 0.8), 2, Vector2(3, 3), 6))
	marco.add_child(_preview(lado, prueba))
	var f: HBoxContainer = Ui.fila(v, 6, BoxContainer.ALIGNMENT_CENTER)
	Ui.ver_icono(f, "corona", 24)
	Ui.texto(f, ed.title_name() if not prueba.has("title") else str(ed.find_item("title", prueba.title)[1]), 19, Ui.ORO, "titulo")

func _preview(lado: Vector2i, prueba: Dictionary = {}) -> Control:
	var de := func(q: String) -> String: return str(prueba.get(q, ed.save[q]))
	var box := SubViewportContainer.new()
	var vp := SubViewport.new()
	vp.size = lado
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_2X if Patata.activo else Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	box.add_child(vp)
	var cam := Camera3D.new()
	var alto: bool = str(de.call("hat")) in ["chef", "copa", "cuernos", "corona", "aureola"]
	cam.fov = 29.0 if alto else 25.5
	cam.position = Vector3(0, 1.28 if alto else 1.15, 4.3)
	cam.rotation.x = -0.045
	vp.add_child(cam)
	cam.environment = Est.ambiente()          # el mismo del mapa pero apagado: con otro distinto habría que compilar todo de nuevo
	cam.environment.background_mode = Environment.BG_CLEAR_COLOR
	cam.environment.background_energy_multiplier = 0.0
	cam.environment.ambient_light_energy = 0.0
	cam.environment.fog_density = 0.0
	cam.environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	for s in [[Vector3(-0.6, 0.6, 0), Color(1.0, 0.94, 0.88), 1.25], [Vector3(-0.3, -2.0, 0), Color(1.0, 0.35, 0.25), 0.8], [Vector3(-0.15, -0.9, 0), Color(0.62, 0.74, 1.0), 0.35]]:
		vp.add_child(Est.astro(s[0] * 180.0 / PI, s[1], s[2]))
	var pig := Figure.build("cerdo")
	pig.rotation.y = PI + 0.55
	pig.usa("armado", "reposo_arma")
	vp.add_child(pig)
	var hoja: Array = ed.find_item("blade", de.call("blade"))
	main.player.cleaver.hoja(Coop.en_mano(main.player.cleaver, pig, "cuchilla").get_child(0), "cuchilla", Color.WHITE if hoja.is_empty() or hoja[0] == "acero" else ed.rgb(hoja[3]))
	box.tree_entered.connect(func():          # gira despacio para verlo por todos lados
		box.create_tween().set_loops().tween_property(pig, "rotation:y", TAU, 14.0).as_relative(), CONNECT_ONE_SHOT)
	Pieles.cuerpo(pig, de.call("skin"))
	var piso: MeshInstance3D = Pieles.podio(de.call("skin"))
	if piso != null:
		vp.add_child(piso)
	var hat: Node3D = _hat(de.call("hat"))
	if hat != null:
		var on_head := BoneAttachment3D.new()      # el sombrero sigue a la cabeza
		pig.skel.add_child(on_head)
		on_head.bone_name = "cabeza"
		hat.scale = Vector3.ONE * 0.72
		hat.position = Vector3(0, 1.625, 0.035) - pig.skel.get_bone_global_rest(pig.skel.find_bone("cabeza")).origin
		on_head.add_child(hat)
	return box

func _hat_part(g: Node3D, mesh: Mesh, m: Material, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = pos
	g.add_child(mi)
	return mi

func _cyl(top: float, bottom: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = h
	c.radial_segments = 16
	return c

func _dome(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r
	s.is_hemisphere = true
	return s

# los sombreros de enHat24 (miran hacia +Z, como en el original)
func _hat(id: String) -> Node3D:
	if id == "" or id == "nada":
		return null
	var g := Node3D.new()
	match id:
		"gorra":
			var m := Figure.mat(Color(0.78, 0.13, 0.1), 0.6)
			_hat_part(g, _dome(0.17), m, Vector3(0, 0.12, 0))
			Figure.box(g, Vector3(0.24, 0.02, 0.16), Vector3(0, 0.13, 0.17), m)
		"chef":
			var m := Figure.mat(Color(0.96, 0.96, 0.94))
			_hat_part(g, _cyl(0.15, 0.15, 0.16), m, Vector3(0, 0.2, 0))
			Figure.ball(g, 0.19, Vector3(0, 0.33, 0), m, Vector3(1, 0.7, 1))
		"vaquero":
			var m := Figure.mat(Color(0.48, 0.32, 0.19), 0.7)
			_hat_part(g, _cyl(0.32, 0.32, 0.02), m, Vector3(0, 0.14, 0))
			_hat_part(g, _cyl(0.14, 0.17, 0.17), m, Vector3(0, 0.23, 0))
			_hat_part(g, _cyl(0.175, 0.175, 0.03), Figure.mat(Color(0.16, 0.1, 0.06)), Vector3(0, 0.16, 0))
		"casco":
			var m := Figure.mat(Color(0.91, 0.76, 0.13), 0.4)
			_hat_part(g, _dome(0.19), m, Vector3(0, 0.11, 0))
			_hat_part(g, _cyl(0.22, 0.22, 0.02), m, Vector3(0, 0.11, 0))
			_hat_part(g, _cyl(0.04, 0.045, 0.05), Figure.mat(Color(1, 0.96, 0.75), 0.4, Color(1, 0.95, 0.7)), Vector3(0, 0.2, 0.16)).rotation.x = PI / 2.0
		"copa":
			var m := Figure.mat(Color(0.08, 0.08, 0.09), 0.5)
			_hat_part(g, _cyl(0.28, 0.28, 0.02), m, Vector3(0, 0.14, 0))
			_hat_part(g, _cyl(0.15, 0.15, 0.3), m, Vector3(0, 0.3, 0))
			_hat_part(g, _cyl(0.152, 0.152, 0.04), Figure.mat(Color(0.54, 0.06, 0.06)), Vector3(0, 0.18, 0))
		"cuernos":
			var m := Figure.mat(Color(0.54, 0.06, 0.06), 0.4, Color(0.2, 0, 0))
			for s in [-1.0, 1.0]:
				_hat_part(g, _cyl(0.0, 0.045, 0.22), m, Vector3(s * 0.12, 0.2, 0.02)).rotation.z = -s * 0.45
		"corona":
			var m := Figure.mat(Color(0.95, 0.76, 0.19), 0.3, Color(0.23, 0.16, 0))
			m.metallic = 0.5
			_hat_part(g, _cyl(0.16, 0.16, 0.08), m, Vector3(0, 0.17, 0))
			for i in range(6):
				var a: float = i / 6.0 * TAU
				_hat_part(g, _cyl(0.0, 0.03, 0.09), m, Vector3(sin(a) * 0.15, 0.25, cos(a) * 0.15))
			Figure.ball(g, 0.025, Vector3(0, 0.18, 0.16), Figure.mat(Color(1, 0.13, 0.25), 0.3, Color(0.8, 0.05, 0.15)))
		"aureola":
			var t := TorusMesh.new()
			t.inner_radius = 0.148
			t.outer_radius = 0.192
			_hat_part(g, t, Figure.mat(Color(1, 0.95, 0.63), 0.4, Color(1, 0.9, 0.5)), Vector3(0, 0.38, 0))
	return g

# ---------------------------------------------------------------- tienda de aspectos
## `mira`: algo que todavía no es tuyo, puesto en el cerdo de la vitrina para verlo antes de comprar.
func shop(tab: String, mira: String = "") -> void:
	var vb: VBoxContainer = _m()._open("e24_shop", 950, 0.94)
	Ui.cabeza(vb, "TIENDA DE ASPECTOS", "carrito", 28)
	var h: HBoxContainer = Ui.fila(vb, 20)
	var izq: VBoxContainer = Ui.pila(h, 7)
	_vitrina(izq, Vector2i(250, 292), {tab: mira} if mira != "" else {})
	var visto: Array = ed.find_item(tab, mira if mira != "" else ed.save[tab])
	if tab == "skin" and not visto.is_empty():
		var q: Label = Ui.texto(izq, Pieles.DICE.get(visto[0], ""), 13, Ui.APAGADO)
		q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		q.custom_minimum_size = Vector2(258, 74)
		q.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	if mira != "" and not visto.is_empty():
		var cuesta: int = int(visto[2])
		if cuesta < 0:
			Ui.texto(izq, "Este no se compra: se gana", 15, Ui.ORO, "fuerte", HORIZONTAL_ALIGNMENT_CENTER)
		else:
			Ui.precio(Ui.carta(izq, "carrito", "COMPRAR", "", Vector2(258, 48), _compra.bind(tab, mira), ed.save.coins < cuesta, true), cuesta, ed.save.coins >= cuesta)
	_m()._monedas(izq, ed.save.coins)
	var v: VBoxContainer = Ui.pila(h, 10)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_m()._pestanas(v, TABS, tab, shop)
	var g: GridContainer = _rejilla(_m()._lista(v, 380.0))
	for it in ed.catalog(tab):
		var id: String = it[0]
		var price: int = int(it[2])
		var own: bool = ed.owns(tab, id)
		var secreto: bool = not own and ed.save.boss == 0 and id in ["skib", "cazador"]      # sus nombres adelantan quién es el jefe
		var on: bool = ed.save[tab] == id
		var ico: String = {"skin": "c_cerdo", "blade": "cuchilla", "title": "corona", "hat": "s_" + id if Ui.hay("s_" + id) else "equis"}[tab]
		var b: Button = Ui.carta(g, "duda" if secreto else ico, "???" if secreto else it[1], "", Vector2(328, 60), _elige.bind(tab, id), secreto or on and mira == "", mira == id)
		var foto: TextureRect = b.get_meta("foto")
		if tab == "skin":
			foto.texture = Pieles.foto(id)
		elif tab == "blade":
			foto.modulate = ed.rgb(it[3]).lightened(0.25)
		if on:
			b.get_meta("fila").modulate = Color.WHITE
			for estilo in ["disabled", "normal"]:
				b.add_theme_stylebox_override(estilo, Ui.caja("boton_hundido", Vector2(16, 14), Vector2(16, 6)))
			Ui.sello(b, "Puesto")
		elif own:
			Ui.sello(b, "Ponerme", "")
		elif secreto or price < 0:
			Ui.sello(b, "Secreto", "candado")
		else:
			Ui.precio(b, price, ed.save.coins >= price)
	_m()._button(vb, "⬅ Volver al lobby", lobby)

# lo que ya es tuyo se pone; lo demás se prueba en la vitrina, con su botón para comprarlo
func _elige(tab: String, id: String) -> void:
	if ed.owns(tab, id):
		ed.wear(tab, id)
		shop(tab)
	else:
		shop(tab, id)

func _compra(tab: String, id: String) -> void:
	ed.buy_look(tab, id)
	shop(tab)

# ---------------------------------------------------------------- clasificación
func board(tab: String) -> void:
	var vb: VBoxContainer = _m()._open("e24_board", 780, 0.94)
	Ui.cabeza(vb, "CLASIFICACIÓN", "trofeo", 30)
	_m()._pestanas(vb, [["loc", "Este celular" if main.touch_on else "Este PC"], ["net", "En línea"]], tab, board)
	var list: VBoxContainer = _m()._lista(vb, 340.0)
	list.add_theme_constant_override("separation", 5)
	_m()._button(vb, "⬅ Volver", _back_from_board)
	if tab == "loc":
		var rows: Array = []
		for e in ed.save.loc:
			rows.append({"u": str(main.account.s.u) if main.account.logged() else "Tú", "ola": e.ola, "k": e.k, "ti": e.get("ti", "")})
		_rows(list, rows, "")
		return
	_m()._label(list, "Conectando con el servidor… (si estaba dormido puede tardar un minuto)", 15)
	var j: Dictionary = await main.account.fetch("tabla", HTTPClient.METHOD_GET)
	if not is_instance_valid(list) or _m().kind != "e24_board":
		return
	for c in list.get_children():
		c.queue_free()
	if not j.get("ok", false):
		_m()._label(list, "No se pudo cargar la tabla en línea: " + str(j.get("mensaje", "sin conexión")), 15)
		return
	var me: String = str(main.account.s.u) if main.account.logged() else ""
	_rows(list, j.get("tabla", []), me)
	if me == "":
		_m()._label(list, "Para salir en la tabla en línea, inicia sesión en Cuenta desde el menú principal.", 14, Ui.APAGADO)

func _rows(list: Node, rows: Array, me: String) -> void:
	if rows.is_empty():
		_m()._label(list, "Todavía no hay puntajes.", 16, Ui.APAGADO)
		return
	_renglon(list, ["", "Nombre", "Título", "Oleada", "Bajas"], Ui.APAGADO, Color(0, 0, 0, 0))
	var i := 0
	for e in rows:
		i += 1
		var mio: bool = me != "" and str(e.get("u", "")) == me
		_renglon(list, [str(i), str(e.get("u", "Tú")), str(e.get("ti", "")), str(int(e.ola)), str(int(e.k))], Ui.ORO if mio else Ui.HUESO, Color(0.24, 0.11, 0.075, 0.85) if mio else Color(0.04, 0.03, 0.028, 0.6))

func _renglon(list: Node, datos: Array, col: Color, fondo: Color) -> void:
	var h: HBoxContainer = Ui.fila(Ui.panel(list, Ui.lisa(fondo, Color(0, 0, 0, 0), 0, Vector2(12, 4), 4)), 12)
	var puesto: int = int(datos[0]) if datos[0] != "" else 0
	for i in range(5):
		if i == 0 and puesto >= 1 and puesto <= 3:
			Ui.ver_icono(h, "trofeo", 32, [Color(1.0, 0.95, 0.75), Color(0.75, 0.85, 1.05), Color(0.90, 0.55, 0.38)][puesto - 1])
			continue
		var l: Label = Ui.texto(h, datos[i], 17 if puesto > 0 else 14, col if i != 2 else Ui.APAGADO, "fuerte" if i != 2 else "texto", HORIZONTAL_ALIGNMENT_RIGHT if i >= 3 else HORIZONTAL_ALIGNMENT_LEFT)
		l.custom_minimum_size = Vector2([32, 210, 120, 80, 80][i], 32)
		l.clip_text = true
		if i == 0:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if i == 2:
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func _back_from_board() -> void:
	if from_over:
		game_over()
	else:
		lobby()

# ---------------------------------------------------------------- fin de partida
func game_over() -> void:
	from_over = true
	var vb: VBoxContainer = _m()._open("e24_over", 700, 0.8)
	var r: Dictionary = ed.result
	Ui.contorno(Ui.texto(vb, "TE DEVORARON" if main.coop == null else "LOS DEVORARON", 68, Ui.ROJO, "titulo", HORIZONTAL_ALIGNMENT_CENTER), 9)
	Ui.alambre(vb)
	if r.nr:
		var f: HBoxContainer = Ui.fila(vb, 8, BoxContainer.ALIGNMENT_CENTER)
		Ui.ver_icono(f, "corona", 34)
		Ui.contorno(Ui.texto(f, "¡NUEVO RÉCORD!", 26, Ui.ORO, "titulo"), 5)
	var g: GridContainer = _rejilla(vb)
	_dato(g, "reloj", "Oleada %d" % r.n, "hasta donde llegaste" if main.coop == null else "hasta donde llegó el equipo")
	_dato(g, "craneo", str(r.k), "enemigos derribados")
	_dato(g, "moneda", "+%d" % ed.earn, "monedas ganadas (tienes %d)" % ed.save.coins)
	_dato(g, "trofeo", "Oleada %d" % ed.save.best, "tu récord")
	if ed.online_msg != "":
		_m()._label(vb, ed.online_msg, 15, Ui.APAGADO)
	if main.coop != null:
		if not main.coop.host:
			_m()._label(vb, "Esperando a que el anfitrión empiece otra partida…", 17)
		for q in main.botones_sala():
			Ui.carta(vb, q[1], q[0].replace(" [R]", ""), "", Vector2(0, 56), q[2], false, q[1] == "jugar")
		return
	var j: Button = Ui.carta(vb, "jugar", "Jugar otra vez", "", Vector2(0, 62), again.bind("endless"), false, true)
	if not main.touch_on:
		Ui.tecla(j.get_meta("fila"), "R", 34)
	var h: HBoxContainer = Ui.fila(vb, 8)
	for b in [_m()._button(h, "🏆 Clasificación", board.bind("loc")), _m()._button(h, "🛒 Lobby y tienda", again.bind("lobby")), _m()._button(h, "⬅ Menú principal", again.bind(""))]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL

# ---------------------------------------------------------------- armería
static func pct(v: float) -> String:
	return "%d %%" % int(round(v * 100.0))

func _text(c: String, id: String, it: Dictionary) -> String:
	var t: Array = []
	if c == "w":
		if it.has("mag"):
			var dps: float = float(it.dmg) * (6.0 if it.k == "torn" else 1.0)
			t.append("Daño %s%s · %d de maná" % [str(snappedf(dps, 0.1)).replace(".", ","), "/s" if it.k == "torn" else "", int(it.mn)])
		else:
			t.append("Daño %s · %s" % [str(it.dmg).replace(".", ","), "a distancia" if it.has("pj") else "cuerpo a cuerpo"])
		t.append("bloquea " + pct(ed.main.player.block_of(id)))
		t.append(it.d)
		return " · ".join(t)
	if it.has("el"):
		return "+30 %% daño de %s, +10 %% las demás · resiste %s 50 %%, otras magias 10 %% · física 5 %% · no te %s" % [ed.armory.EL_NOMBRE[it.el], ed.armory.EL_NOMBRE[it.el], EL_VERBO[it.el]]
	for q in [["ph", "física "], ["fph", "de frente: física "], ["fmr", "de frente: magia "], ["mr", "mágica "], ["md", "magia +"]]:
		if float(it.get(q[0], 0)) != 0.0:
			t.append(q[1] + pct(it[q[0]]))
	if it.has("hp"):
		t.append("vida +%d" % int(it.hp))
	if it.has("mn"):
		t.append("maná +%d" % int(it.mn))
	if it.has("mreg"):
		t.append("recarga de maná +" + pct(it.mreg))
	if it.has("dg"):
		t.append("esquiva " + pct(it.dg))
	if it.has("rf"):
		t.append("devuelve golpes")
	for q in [["spd", "velocidad "], ["asp", "ataque "]]:
		if float(it.get(q[0], 0)) != 0.0:
			t.append(q[1] + ("+" if it[q[0]] > 0 else "−") + pct(absf(it[q[0]])))
	if it.has("d") and c != "x":
		t.append(it.d)
	return " · ".join(t)

func armory(scroll: int = 0) -> void:
	var vb: VBoxContainer = _m()._open("e24_arm", 1010)
	var p = main.player
	var a = ed.armory
	Ui.cabeza(vb, "ARMERÍA", "espada", 30)
	_m()._monedas(vb, p.coins)
	_m()._label(vb, "Abre cada 10 oleadas. Lo que compras dura hasta el final de esta partida y se puede volver a equipar gratis.", 14, Ui.APAGADO)
	var list: VBoxContainer = _m()._lista(vb, 400.0)
	var sc := list.get_parent() as ScrollContainer
	var mw: Array = ed.data.mw.keys()
	var cats := [["ARMADURAS", "a", ed.data.arm.keys()], ["ESCUDOS", "s", ed.data.sh.keys()], ["ARMAS MÁGICAS", "w", mw.filter(func(k): return ed.data.mw[k].has("mag"))],
		["ARMAS", "w", ["hacha", "ballesta"]], ["ACCESORIOS", "x", ed.data.ac.keys()]]
	for cat in cats:
		var t: Label = Ui.texto(list, cat[0], 18, Color(0.98, 0.62, 0.34), "titulo")
		t.custom_minimum_size = Vector2(0, 32)
		var grid: GridContainer = _rejilla(list)
		for id in cat[2]:
			var key: String = cat[1] + ":" + id
			var it: Dictionary = a.item(key)
			var own: bool = a.has_item(key)
			var eq: bool = a.equipped(key)
			var ico: String = id if cat[1] == "w" else ("e_" + id if cat[1] == "s" else Ui.ROPA[id])
			var b: Button = Ui.carta(grid, ico, it.n, _text(cat[1], id, it), Vector2(486, 82), _buy.bind(key, sc), eq or (not own and p.coins < int(it.p)))
			if eq:
				b.get_meta("fila").modulate = Color.WHITE
				b.add_theme_stylebox_override("disabled", Ui.caja("boton_hundido", Vector2(16, 14), Vector2(16, 6)))
				Ui.sello(b, "En uso")
			elif own:
				Ui.sello(b, "Usar", "")
			else:
				Ui.precio(b, int(it.p), p.coins >= int(it.p))
	var r: HBoxContainer = Ui.fila(vb, 10, BoxContainer.ALIGNMENT_CENTER)
	_m()._button(r, "🛒 Expendedora: munición, vida y fuerza", main.menus.shop)
	_m()._button(r, "Cerrar [B]", main.menus.close).custom_minimum_size.x = 200.0
	if scroll > 0:
		sc.set_deferred("scroll_vertical", scroll)

func _buy(key: String, sc: ScrollContainer) -> void:
	var at: int = sc.scroll_vertical
	ed.armory.buy(key, func():
		if _m().kind == "e24_arm":
			armory(at))

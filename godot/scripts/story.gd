extends Node3D
## Historia: objetos (llaves y herramientas), generador, candados, caja fuerte, ático, agua, laboratorio,
## patio, capataz, portón y panel de misiones. Reglas copiadas del juego original (items18, main.js, v13, missions18).

const KEY_NAMES := ["roja", "azul", "dorada"]
const KEY_COLORS := [Color(0.85, 0.15, 0.15), Color(0.2, 0.45, 0.9), Color(0.9, 0.7, 0.1)]
const PAD_NAMES := ["rojo", "azul", "dorado"]
const DRAIN_SECS := 10.0
const GATE_SECS := 25.0

var main: Node
var W: Dictionary
# objetos: {k, name, color, node, where: "floor"|"held"|"used"|"hidden", de: quién lo tiene, n: en qué orden se tomó}
var items: Array = []
var _van: int = 0               # cuántas veces se ha tomado algo
var key_slot: int = -1          # llave o tarjeta en la mano
var tools: Array = []           # hasta 2 herramientas (índices)
var gen: bool = false
var pads: Array = [false, false, false]
var chain_cut: bool = false
var mech: bool = false
var safe_open: bool = false
var chest_open: bool = false
var boards: bool = false
var lab_open: bool = false
var fiebre: bool = false
var valves: int = 0
var drain: float = 0.0
var drain_secs: float = DRAIN_SECS
var code: String = ""
var code_seen: bool = false
var card_taken: bool = false
var card_drop: Node3D = null
var alarm: bool = false
var gate_p: float = 0.0
var gate_secs: float = GATE_SECS
var yard: bool = false
var seen_ger: bool = false
var seen_att: bool = false
var seen_proof: bool = false
var zap: float = 0.0
var revealed: Array = []
var done: Array = []
var mis_t: float = 0.0

var water: Node3D
var door_patio: Node3D
var pad_nodes: Array = []
var chain_node: Node3D
var hojas: Array = []
var gears: Array = []
var lever: Node3D
var mech_light: Node3D
var chest_lock: Node3D
var samples: Array = []
var water_y: float = 0.3
var boards_node: Node3D
var valve_nodes: Array = []
var safe_door: Node3D
var chest_lid: Node3D
var gate_visual: Node3D

func setup(m: Node) -> void:
	main = m
	W = m.W
	code = str(1000 + randi() % 9000)
	_build_items()
	_build_props()

# ---------------------------------------------------------------- construcción
## Objeto que se recoge: el modelo y un resplandor del color que le toca.
func _item_mesh(kind: String, col: Color) -> Node3D:
	var nodo: String = {"wrench": "inglesa", "cutter": "cortacadenas", "crowbar": "palanca", "card": "tarjeta"}.get(kind, "")
	if kind == "key":
		nodo = "llave%d" % maxi(0, KEY_COLORS.find(col))
	var n := Node3D.new()
	n.add_child(Est.trozo("objetos", nodo))
	var glow := Est.halo(Color(col.r * 0.55, col.g * 0.55, col.b * 0.55), 0.8 if kind != "card" else 0.55)
	glow.position.y = 0.05
	n.add_child(glow)
	return n

func _build_items() -> void:
	var defs := [
		["key", "roja", KEY_COLORS[0], "safe"], ["key", "azul", KEY_COLORS[1], "azul"], ["key", "dorada", KEY_COLORS[2], "chest"],
		["wrench", "llave inglesa", Color(0.7, 0.72, 0.78), "wrench"], ["cutter", "cortacadenas", Color(0.85, 0.25, 0.1), "cutter"],
		["crowbar", "palanca", Color(0.65, 0.12, 0.08), "crowbar"], ["card", "tarjeta del laboratorio", Color(0.15, 0.65, 0.8), "card"]]
	for d in defs:
		var node := _item_mesh(d[0], d[2])
		add_child(node)
		var it := {"k": d[0], "name": d[1], "color": d[2], "node": node, "where": "floor", "de": 0, "n": 0}
		if d[3] == "safe" or d[3] == "chest":
			it.where = "hidden"
			node.visible = false
		else:
			var spots: Array = W.spots[d[3]]
			var p: Array = spots[randi() % spots.size()]
			node.position = Vector3(p[0], float(p[1]) + 0.03, p[2])
			node.rotation.y = randf() * TAU
		items.append(it)

func _body(size: Vector3, pos: Vector3, m: Material, layer: int = 8) -> StaticBody3D:
	return main._body_box(self, pos, size, m, layer)

## Piezas que se mueven. Cada una gira en su propia bisagra (Est.trozo); lo fijo ya viene en mapa.glb.
func _build_props() -> void:
	# puerta doble del patio: la caja que choca y el modelo, que mira al norte
	var d: Array = W.door
	door_patio = _body(Vector3(d[2], 3.2, d[3]), Vector3(d[0] + d[2] / 2.0, 1.6, d[1] + d[3] / 2.0), Figure.mat(Color(0.3, 0.19, 0.11), 0.8), 1)
	Art.hide_visuals(door_patio)
	var gate := Est.pieza("puerta_patio")
	gate.position = Vector3(14.5, 0, 19.7)
	gate.rotation.y = PI
	add_child(gate)
	hojas = [Est.bisagra(gate, "hojaR", Vector3(1.488, 0, 0)), Est.bisagra(gate, "hojaL", Vector3(-1.488, 0, 0))]
	lever = Est.bisagra(gate, "palanca", Vector3(-2.315, 1.075, 0.17))
	gears = [Est.bisagra(gate, "engrane1", Vector3(-2.65, 1.42, 0.05)), Est.bisagra(gate, "engrane2", Vector3(-2.3765, 1.2605, 0.05))]
	mech_light = Est.bisagra(gate, "foco")
	chain_node = Est.bisagra(gate, "cadenas")
	for i in range(3):
		var p := Est.trozo("candados", "candado%d" % i)
		add_child(p)
		p.position = Vector3(14.18 + i * 0.32, 1.17, 19.50)
		p.rotation = Vector3(0, PI, 0.12 - i * 0.12)
		pad_nodes.append(p)
	# tablas de la trampilla del ático
	boards_node = Est.pieza("tablas_techo")
	boards_node.position = Vector3(76.6, 3.0, 10.86)
	add_child(boards_node)
	# volantes de las válvulas, cada uno mirando hacia afuera de su pared
	for v in [[W.valves[0][0], 16.0, 0.0], [55.0, W.valves[1][1], -90.0], [W.valves[2][0], 26.0, 180.0]]:
		var base := Node3D.new()
		base.position = Vector3(v[0], 1.25, v[1])
		base.rotation_degrees.y = v[2]
		add_child(base)
		var wheel := Est.trozo("valvula", "rueda")
		wheel.position.z = 0.27
		base.add_child(wheel)
		valve_nodes.append(wheel)
	_writing()
	# caja fuerte, baúl y muestras
	var sf: Dictionary = W.safe
	safe_door = Est.pieza("caja_puerta")
	safe_door.position = Vector3(float(sf.x) - 0.46, 0.45, 1.335)
	add_child(safe_door)
	var ch: Dictionary = W.chest
	chest_lid = Est.pieza("baul_tapa")
	chest_lid.position = Vector3(ch.x, 0.52, 18.555)
	chest_lid.rotation.y = PI
	add_child(chest_lid)
	chest_lock = Est.trozo("candados", "candado3")
	chest_lock.position = Vector3(ch.x, 0.50, 17.76)
	chest_lock.rotation.y = PI
	add_child(chest_lock)
	for k in range(2):
		for q in ["frascos", "rotos"]:
			var f := Est.trozo("muestras", q)
			f.position = Vector3(99.1, 0, 9.6 + k * 1.8)
			f.rotation.y = -PI / 2.0
			f.visible = q == "frascos"
			add_child(f)
			samples.append(f)
	# agua electrificada del sótano
	var fl: Array = W.flood
	water = Est.agua(fl[2], fl[3])
	water_y = 0.32
	water.position = Vector3(fl[0] + fl[2] / 2.0, water_y, fl[1] + fl[3] / 2.0)
	add_child(water)

## Lo que Kimey escribió con sangre en la pared, con la combinación al final.
func _writing() -> void:
	var wr: Array = W.writing
	var at := Vector3(wr[0], 0, float(wr[1]) + 0.015)
	_letra(at + Vector3(0.12, 1.78, 0), Vector2(2.2, 0.774), Rect2(0, 0, 1, 0.703))
	_combinacion()

var _digitos: Array = []
func _combinacion() -> void:
	var wr: Array = W.writing
	var at := Vector3(wr[0], 0, float(wr[1]) + 0.015)
	for i in range(4):
		var k: int = int(code.substr(i, 1))
		_digitos.append(_letra(at + Vector3(-0.62 + i * 0.37, 1.13, 0.002), Vector2(0.37, 0.50), Rect2(k * 0.0996, 0.73, 0.0996, 0.27)))

func _letra(pos: Vector3, tam: Vector2, uv: Rect2) -> Node3D:
	var mi := Est.calca("s_letra", tam.x, tam.y, uv)
	mi.position = pos
	mi.rotation.x = PI / 2.0
	add_child(mi)
	return mi

# ---------------------------------------------------------------- inventario
# Cada objeto sabe quién lo tiene (de = clave del jugador; 0 si se juega solo). De ahí sale lo que lleva el de esta pantalla.
func has_tool(kind: String) -> bool:
	for i in tools:
		if items[i].k == kind:
			return true
	return false

func held_key() -> String:
	return String(items[key_slot].name) if key_slot >= 0 and items[key_slot].k == "key" else ""

func has_card() -> bool:
	return key_slot >= 0 and items[key_slot].k == "card"

## La tiene cualquiera del equipo (para las misiones).
func _alguien(kind: String) -> bool:
	return items.any(func(it): return it.k == kind and it.where == "held")

func item_name(i: int) -> String:
	var it: Dictionary = items[i]
	match String(it.k):
		"key": return "la llave " + String(it.name)
		"wrench": return "la llave inglesa"
		"cutter": return "el cortacadenas"
		"crowbar": return "la palanca"
	return "la tarjeta del laboratorio"

static func _de_mano(it: Dictionary) -> bool:       # va en la mano de las llaves, no en la de las herramientas
	return it.k == "key" or it.k == "card"

## Lo que lleva un jugador: la llave o tarjeta primero y después las herramientas, de la más vieja a la más nueva.
func lleva(quien: int) -> Array:
	var l: Array = range(items.size()).filter(func(i): return items[i].where == "held" and items[i].de == quien)
	l.sort_custom(func(a, b): return items[a].n < items[b].n)
	return l.filter(func(i): return _de_mano(items[i])) + l.filter(func(i): return not _de_mano(items[i]))

func _mias() -> void:
	var l: Array = lleva(main.clave_de(main.player))
	key_slot = -1
	if not l.is_empty() and _de_mano(items[l[0]]):
		key_slot = l.pop_front()
	tools = l

func _place(i: int, pos: Vector3) -> void:
	items[i].where = "floor"
	items[i].de = 0
	items[i].node.visible = true
	items[i].node.position = pos

func pick(i: int) -> void:
	if items[i].where == "floor":
		main.hace("toma", [i])

func _toma(i: int, quien: int) -> void:
	var it: Dictionary = items[i]
	if it.where != "floor":
		return
	var pos: Vector3 = it.node.position
	var iguales: Array = lleva(quien).filter(func(q): return _de_mano(items[q]) == _de_mano(it))
	var deja: int = -1
	if iguales.size() >= (1 if _de_mano(it) else 2):          # no le caben más: cambia la más vieja
		deja = iguales[0]
		_place(deja, pos)
	_van += 1
	it.where = "held"
	it.de = quien
	it.n = _van
	it.node.visible = false
	_mias()
	if quien == main.clave_de(main.player):
		_avisa_toma(i, deja)

func _avisa_toma(i: int, deja: int) -> void:
	var it: Dictionary = items[i]
	main.sfx_ui("toma")
	if deja >= 0:
		main.hud.say("Tomas %s y dejas %s." % [item_name(i), item_name(deja)], 3.5)
		return
	match String(it.k):
		"key": main.hud.say("Tomaste la llave %s. Abre un candado de la puerta del patio. (T para soltarla)" % it.name, 4.5)
		"wrench": main.hud.say("Tomaste la llave inglesa: arranca el generador y gira válvulas.", 4.5)
		"cutter": main.hud.say("Tomaste el cortacadenas: corta las cadenas de la puerta del patio.", 4.5)
		"crowbar": main.hud.say("Tomaste la palanca: arranca tablas y fuerza cerraduras.", 4.5)
		"card": main.hud.say("Tomaste la tarjeta del laboratorio.", 4.0)

## Sin decir cuál: la llave o tarjeta primero y después la última herramienta. En el celular se elige (el orden es el de carried()).
func drop(cual: int = -1) -> void:
	var l: Array = ([key_slot] if key_slot >= 0 else []) + tools
	if cual >= l.size() or l.is_empty():
		return
	var i: int = l[cual] if cual >= 0 else (key_slot if key_slot >= 0 else l[-1])
	var p: Vector3 = main.player.global_position
	var f := Vector3(-sin(main.player.yaw), 0, -cos(main.player.yaw))
	var q: Vector3 = p + f * 0.6
	if not main.has_los(p + Vector3(0, 0.5, 0), q + Vector3(0, 0.5, 0)):
		q = p
	main.hace("suelta", [i, Vector3(q.x, 0.03, q.z)])
	main.hud.say("Soltaste %s." % item_name(i), 2.0)

func _suelta(i: int, pos: Vector3, quien: int) -> void:
	if items[i].where == "held" and items[i].de == quien:
		_place(i, pos)
		_mias()

## Un jugador se fue: lo que llevaba queda donde estaba.
func suelta_todo(quien: int, pos: Vector3) -> void:
	for i in lleva(quien):
		_place(i, Vector3(pos.x + randf_range(-0.4, 0.4), 0.03, pos.z + randf_range(-0.4, 0.4)))

func _use_up(i: int) -> void:
	items[i].where = "used"
	items[i].de = 0
	items[i].node.visible = false
	_mias()

# ---------------------------------------------------------------- acciones
# Cada acción tiene dos partes: la que usa el jugador comprueba lo que él lleva y pide el cambio con main.hace;
# la que empieza con "_" lo hace, se ve y suena, y sirve también para las otras pantallas y para una partida guardada (ya = sin mostrar el paso).

## Algo que se suelta y cae al piso, donde se queda tirado.
func _caer(n: Node3D, y: float, giro: Vector3, corre: Vector3, ya: bool = false) -> void:
	var tw := create_tween()
	tw.tween_property(n, "position:y", y, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(n, "position:x", n.position.x + corre.x, 0.42)
	tw.parallel().tween_property(n, "position:z", n.position.z + corre.z, 0.42)
	tw.parallel().tween_property(n, "rotation", giro, 0.42)
	_ya(tw, ya)

static func _ya(tw: Tween, ya: bool) -> void:
	if ya:
		tw.custom_step(60.0)

func _say(t: String, s: float = 4.0) -> void:
	main.hud.say(t, s)

# el sonido y la frase de una acción, salvo que se esté cargando una partida
func _cuenta(ya: bool, sonido: String, t: String, s: float = 4.0) -> void:
	if not ya:
		main.sfx_ui(sonido)
		_say(t, s)

## Lo que pide un jugador, ya sea el de esta pantalla o (en la del anfitrión) un invitado. Devuelve false si no es de aquí.
func haz(que: String, a: Array, quien: int) -> bool:
	match que:
		"toma": _toma(clampi(int(a[0]), 0, items.size() - 1), quien)
		"suelta": _suelta(clampi(int(a[0]), 0, items.size() - 1), a[1], quien)
		"gen":
			if not gen:
				_gen()
		"pad":
			var c: int = clampi(int(a[0]), 0, 2)
			if not pads[c]:
				_use_up(c)
				_pad(c)
		"cadenas":
			if not chain_cut:
				_cut()
		"mecanismo":
			if gen and not mech and _missing_door() == "":
				_mech()
		"caja":
			if not safe_open:
				var sf: Dictionary = W.safe
				_place(0, Vector3(float(sf.x) - 0.2, 0.03, float(sf.z) + 0.30))
				_safe()
		"baul":
			if not chest_open:
				var ch: Dictionary = W.chest
				_place(2, Vector3(ch.x, 0.03, float(ch.z) - 0.75))
				_chest()
		"tablas":
			if not boards:
				_boards()
		"lab":
			if not lab_open:
				_use_up(6)
				_lab()
		"muestras":
			if not fiebre:
				_vials()
		"valvula":
			var v: int = clampi(int(a[0]), 0, 2)
			if not valves & (1 << v):
				_valve(v)
		"codigo": code_seen = true
		"tarjeta":
			if card_drop != null:
				_card()
		"panel":
			if card_taken and not alarm:
				_panel()
				main.alarm_wake()
		"nota": _nota(int(a[0]))
		_: return false
	return true

func _missing_door() -> String:
	var f: Array = []
	var p: Array = []
	for i in range(3):
		if not pads[i]:
			p.append(PAD_NAMES[i])
	if p.size() > 0:
		f.append(("los candados " if p.size() > 1 else "el candado ") + ", ".join(p))
	if not chain_cut:
		f.append("las cadenas")
	return " y ".join(f)

func _after_door() -> String:
	var m: String = _missing_door()
	return "Falta: " + m + "." if m != "" else "Ahora acciona el mecanismo."

func gen_on() -> void:
	if gen:
		return
	if not has_tool("wrench"):
		_say("El generador está trabado. Necesitas una llave inglesa para arrancarlo.")
		return
	main.hace("gen")

func _gen(ya: bool = false) -> void:
	gen = true
	var andando: AudioStreamPlayer3D = _prende("gen_anda", Vector3(W.gen[0], 0.9, W.gen[1]), 15.0)
	if not ya:                            # primero se oye arrancar
		andando.volume_db = -60.0
		create_tween().tween_property(andando, "volume_db", Sonidos.TABLA.gen_anda[1], 1.6).set_delay(3.2)
	main.open_group("reja", ya)
	main.set_power(true)
	_cuenta(ya, "generador", "El generador ruge. Las rejas eléctricas se abrieron... y los gritos también.", 5.0)

func pad(c: int) -> void:
	if held_key() == KEY_NAMES[c] and not pads[c]:
		main.hace("pad", [c])

func _pad(c: int, ya: bool = false) -> void:
	pads[c] = true
	_caer(pad_nodes[c], 0.035, Vector3(-PI / 2.0, PI, 0.6 * (c - 1)), Vector3(0, 0, -0.22), ya)
	_cuenta(ya, "candado_cae", "Abriste el candado %s. %s" % [PAD_NAMES[c], _after_door()] if main.coop == null else "El candado %s está abierto. %s" % [PAD_NAMES[c], _after_door()])

func cut() -> void:
	if not chain_cut and has_tool("cutter"):
		main.hace("cadenas")

func _cut(ya: bool = false) -> void:
	chain_cut = true
	var tw := create_tween()
	tw.tween_property(chain_node, "position:y", -2.4, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(chain_node.hide)
	_ya(tw, ya)
	_cuenta(ya, "candado_cae", "Las cadenas caen al suelo. " + _after_door())

func mechanism() -> void:
	if not gen:
		_say("El mecanismo no tiene energía. Arranca el generador.")
		return
	var m: String = _missing_door()
	if m != "":
		_say("La palanca no baja: falta " + m + ".")
		return
	main.hace("mecanismo")

func _mech(ya: bool = false) -> void:
	mech = true
	_cuenta(ya, "engranajes", "Los engranajes giran... la puerta del patio se abre.")
	var tw := create_tween()
	tw.tween_property(hojas[0], "rotation:y", -1.55, 1.6)
	tw.parallel().tween_property(hojas[1], "rotation:y", 1.55, 1.6)
	tw.parallel().tween_property(lever, "rotation:z", -2.2, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(gears[0], "rotation:z", 5.0, 1.8)
	tw.parallel().tween_property(gears[1], "rotation:z", -7.8, 1.8)
	tw.tween_callback(door_patio.queue_free)
	tw.tween_callback(func():
		main.hoja_abierta([12.97, 19.7, 0.09, 1.45], 2.9)
		main.hoja_abierta([15.94, 19.7, 0.09, 1.45], 2.9)
		main.rehace_rumbo())
	_ya(tw, ya)
	for mi in Art.meshes(mech_light):
		mi.material_override = Est.mat("luz_verde")

func safe_try(v: String) -> bool:
	if safe_open or v != code:
		main.sfx_ui("niega")
		return false
	main.hace("caja")
	return true

func _safe(ya: bool = false) -> void:
	safe_open = true
	var tw := create_tween()
	tw.tween_property(safe_door, "rotation:y", -1.7, 0.7)
	_ya(tw, ya)
	_cuenta(ya, "caja_fuerte", "Clic. La caja fuerte se abre.")

func open_chest() -> void:
	if chest_open:
		return
	if not has_tool("crowbar"):
		_say("Un baúl con un candado oxidado. Una palanca lo abriría.")
		return
	main.hace("baul")

func _chest(ya: bool = false) -> void:
	chest_open = true
	var tw := create_tween()
	tw.tween_property(chest_lid, "rotation:x", -1.45, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_ya(tw, ya)
	_caer(chest_lock, 0.03, Vector3(-PI / 2.0, PI, 0.7), Vector3(0.30, 0, -0.16), ya)
	_cuenta(ya, "candado_cae", "El candado salta. Dentro del baúl brilla algo dorado.")

func remove_boards() -> void:
	if boards:
		return
	if not has_tool("crowbar"):
		_say("La trampilla del techo está clavada con tablas. Con una palanca podrías arrancarlas.")
		return
	main.hace("tablas")

func _boards(ya: bool = false) -> void:
	boards = true
	_caer(boards_node, 0.085, Vector3(0, 0.35, 0), Vector3.ZERO, ya)
	_cuenta(ya, "escalera", "Las tablas ceden. Baja una escalera plegable desde el ático.")

func open_lab() -> void:
	if lab_open:
		return
	if not has_card():
		_say("Puerta del laboratorio: necesita la tarjeta magnética del gerente.")
		return
	main.hace("lab")

func _lab(ya: bool = false) -> void:
	lab_open = true
	main.open_group("lab", ya)
	_cuenta(ya, "puerta_lab", "Bip. La puerta del laboratorio se desliza.")

func vials() -> void:
	if not fiebre:
		main.hace("muestras")

func _vials(ya: bool = false) -> void:
	fiebre = true
	for s in samples:
		s.visible = not s.visible       # se van los frascos y quedan los vidrios rotos
	if ya:
		return                          # la vida ya está contada en la partida guardada
	main.player.mhp += 20.0
	if not main.player.dead:
		main.player.hp = main.player.mhp
	_cuenta(ya, "jeringa", "Rompes los frascos de la cepa F-7. En el estante hay una jeringa con suero: te la inyectas. +20 de vida máxima." if main.coop == null else "La cepa F-7 está destruida. En el estante había suero para todos: +20 de vida máxima.", 6.0)

func valve_count() -> int:
	var n: int = 0
	for i in range(3):
		if valves & (1 << i):
			n += 1
	return n

func valve(i: int) -> void:
	if valves & (1 << i):
		return
	if not has_tool("wrench"):
		_say("La válvula está trabada por el óxido. Con una llave inglesa podrías girarla.")
		return
	main.hace("valvula", [i])

func _valve(i: int, ya: bool = false) -> void:
	valves |= 1 << i
	var tw := create_tween()
	tw.tween_property(valve_nodes[i], "rotation:z", valve_nodes[i].rotation.z + TAU, 1.0)
	_ya(tw, ya)
	var ok := Est.halo(Color(0.15, 0.8, 0.25), 0.5)
	ok.position = Vector3(0, 0.0, 0.30)
	valve_nodes[i].get_parent().add_child(ok)
	var n: int = valve_count()
	if n < 3:
		_cuenta(ya, "agua_corre", "Válvula abierta (%d/3)." % n)
	elif gen:
		_cuenta(ya, "agua_corre", "Las tres válvulas abiertas. La bomba empieza a drenar el pasillo.")
	else:
		_cuenta(ya, "agua_corre", "Las tres válvulas abiertas, pero la bomba no tiene energía. Arranca el generador.")

func _seco() -> void:
	drain = 1.0
	water.visible = false
	main.open_group("agua")

func drop_card(pos: Vector3) -> void:
	if card_drop != null or card_taken:
		return
	card_drop = _item_mesh("card", Color(0.95, 0.75, 0.1))
	add_child(card_drop)
	card_drop.position = Vector3(clampf(pos.x, 1.0, 29.0), 0.05, clampf(pos.z, 21.0, 35.0))
	card_drop.scale = Vector3(1.8, 1.8, 1.8)

func take_card() -> void:
	main.hace("tarjeta")

func _card(ya: bool = false) -> void:
	card_taken = true
	if card_drop != null:
		card_drop.queue_free()
		card_drop = null
	_cuenta(ya, "toma", "Tienes la tarjeta del capataz. Úsala en el panel de la torre de vigilancia.", 5.0)

func panel_use() -> void:
	if alarm:
		_say("El portón ya está abierto. ¡Corre!" if gate_p >= 1.0 else "El portón se está abriendo (%d%%)." % int(gate_p * 100.0))
		return
	if not card_taken:
		_say("El panel pide una tarjeta. La tiene el capataz.")
		return
	main.hace("panel")

## Algo que queda sonando en su lugar mientras está prendido.
func _prende(n: String, at: Vector3, hasta: float) -> AudioStreamPlayer3D:
	var p: AudioStreamPlayer3D = main.suena_siempre(self, "res://audio/sfx/%s.wav" % n, Sonidos.TABLA[n][1], Sonidos.TABLA[n][3], hasta)
	p.position = at
	return p

var _sirena: AudioStreamPlayer3D
func _panel(ya: bool = false) -> void:
	alarm = true
	if gate_p < 1.0:
		_sirena = _prende("alarma", Vector3(15.0, 5.0, 36.0), 60.0)       # avisa fuerte y después deja oír lo demás
		_sirena.create_tween().tween_property(_sirena, "volume_db", Sonidos.TABLA.alarma[1] - 9.0, 3.0).set_delay(7.0)
	main.open_group("casetapuerta", ya)
	if not ya:
		_say("¡ALARMA! El portón se está abriendo... ¡resiste hasta que se abra!", 6.0)

# ---------------------------------------------------------------- guardar, y contarles a los demás
const PASOS := {"gen": "_gen", "chain_cut": "_cut", "mech": "_mech", "safe_open": "_safe", "chest_open": "_chest", "boards": "_boards",
	"lab_open": "_lab", "fiebre": "_vials", "card_taken": "_card", "alarm": "_panel"}
const SUELTAS := ["code", "code_seen", "yard", "seen_ger", "seen_att", "seen_proof"]
const DONDE := ["hidden", "floor", "held", "used"]

## Todo lo de la historia, en datos que se pueden escribir en un archivo o mandar por la red.
func foto() -> Dictionary:
	var d: Dictionary = {"items": items.map(func(it): return [DONDE.find(it.where), snappedf(it.node.position.x, 0.01), snappedf(it.node.position.y, 0.01), snappedf(it.node.position.z, 0.01), it.de, it.n]),
		"pads": pads.duplicate(), "valves": valves, "revealed": revealed.duplicate(), "done": done.duplicate(),
		"card_drop": [] if card_drop == null else [snappedf(card_drop.position.x, 0.01), snappedf(card_drop.position.z, 0.01)]}
	for k in PASOS.keys() + SUELTAS:
		d[k] = get(k)
	return d

## Lo que avanza solo: cada pantalla lleva su cuenta, y solo hace falta al entrar tarde o al cargar.
func foto_lenta() -> Dictionary:
	return {"drain": drain, "gate_p": gate_p}

## Pone lo que traiga d (puede ser todo o solo lo que cambió). Con ya = true, sin mostrar cada paso.
func pon(d: Dictionary, ya: bool) -> void:
	if d.has("items"):
		_pon_items(d.items, ya)
	for k in SUELTAS:
		if d.has(k) and k != "code":
			set(k, d[k] == true)
	if d.has("code") and str(d.code) != code:
		code = str(d.code)
		for n in _digitos:
			n.queue_free()
		_digitos = []
		_combinacion()
	if d.has("pads"):
		for c in range(3):
			if d.pads[c] and not pads[c]:
				_pad(c, ya)
	if d.has("card_drop") and d.card_drop is Array and d.card_drop.size() == 2:
		drop_card(Vector3(d.card_drop[0], 0.0, d.card_drop[1]))
	for k in PASOS:
		if d.has(k) and d[k] == true and not get(k):
			call(PASOS[k], ya)
	if d.has("valves"):
		for i in range(3):
			if int(d.valves) & (1 << i) and not valves & (1 << i):
				_valve(i, ya)
	if d.has("drain"):
		drain = float(d.drain)
		water.position.y = water_y - drain * 0.38
		if drain >= 1.0:
			_seco()
	if d.has("gate_p"):
		gate_p = float(d.gate_p)
		if gate_visual != null:
			gate_visual.position.x = 15.0 - gate_p * 5.8
		if gate_p >= 1.0:
			main.open_group("porton")
	if d.has("revealed"):
		for id in d.revealed:
			if not revealed.has(id):
				revealed.append(id)
				if not ya and not (d.get("done", done) as Array).has(id):
					main.hud.toast("NUEVA MISIÓN", title_of(id))
	if d.has("done"):
		for id in d.done:
			if not done.has(id):
				done.append(id)
				if not ya:
					main.hud.toast("MISIÓN COMPLETADA", title_of(id))

func _pon_items(l: Array, ya: bool) -> void:
	var antes: Array = lleva(main.clave_de(main.player))
	for i in range(mini(l.size(), items.size())):
		var q: Array = l[i]
		items[i].where = DONDE[clampi(int(q[0]), 0, 3)]
		items[i].node.visible = items[i].where == "floor"
		items[i].node.position = Vector3(q[1], q[2], q[3])
		items[i].de = int(q[4])
		items[i].n = int(q[5])
		_van = maxi(_van, items[i].n)
	_mias()
	var ahora: Array = lleva(main.clave_de(main.player))
	if not ya:
		for i in ahora:
			if not antes.has(i):
				var dejo: Array = antes.filter(func(q): return not ahora.has(q) and items[q].where == "floor")
				_avisa_toma(i, dejo[0] if not dejo.is_empty() else -1)

# ---------------------------------------------------------------- interacciones
func _add(c: Array, x: float, z: float, r: float, t: String, f: Callable) -> void:
	c.append({"x": x, "z": z, "r": r, "t": "[E] " + t, "f": f})

func candidates(c: Array) -> void:
	for i in range(items.size()):
		if items[i].where != "floor":
			continue
		var p: Vector3 = items[i].node.position
		var t: String = "Tomar " + item_name(i)
		if items[i].k == "key" and held_key() != "":
			t += " (dejas la %s)" % held_key()
		_add(c, p.x, p.z, 1.5, t, pick.bind(i))
	var g: Array = W.gen
	if not gen:
		_add(c, g[0], g[1], 2.0, "Arrancar el generador (llave inglesa)" if has_tool("wrench") else "Generador (falta una llave inglesa)", gen_on)
		for w in main.walls_data:
			if w.g == "reja":
				var r: Array = w.r
				_add(c, r[0] + r[2] / 2.0, r[1] + r[3] / 2.0, 2.0, "Reja eléctrica", func(): _say("La reja está electrificada. Enciende el generador... o busca otro camino."))
	if not mech:
		var myk: String = held_key()
		var ci: int = KEY_NAMES.find(myk)
		if ci >= 0 and not pads[ci]:
			_add(c, 14.5, 19.1, 2.0, "Abrir el candado " + PAD_NAMES[ci], pad.bind(ci))
		elif has_tool("cutter") and not chain_cut:
			_add(c, 14.5, 19.1, 2.0, "Cortar las cadenas", cut)
		else:
			_add(c, 14.5, 19.1, 2.0, "Revisar la puerta del patio", func():
				var m: String = _missing_door()
				_say("Puerta trabada: %s. Después, el mecanismo de la derecha." % m if m != "" else "Ya está libre. Acciona el mecanismo de la derecha."))
		_add(c, 17.05, 19.15, 1.3, "Accionar el mecanismo", mechanism)
	if not safe_open:
		var sf: Dictionary = W.safe
		_add(c, sf.x, float(sf.z) + 0.55, 1.3, "Abrir la caja fuerte (código)", main.menus.keypad)
	if not chest_open:
		var ch: Dictionary = W.chest
		_add(c, ch.x, float(ch.z) - 0.75, 1.3, "Forzar el baúl (palanca)" if has_tool("crowbar") else "Baúl con candado (falta una palanca)", open_chest)
	if not lab_open:
		var la: Dictionary = W.lab
		_add(c, la.x, la.z, 1.3, "Pasar la tarjeta del laboratorio" if has_card() else "Lector de tarjetas (falta la tarjeta)", open_lab)
	elif not fiebre:
		var vi: Dictionary = W.vials
		_add(c, vi.x, vi.z, 1.7, "Destruir las muestras de la Fiebre", vials)
	for i in range(3):
		if valves & (1 << i):
			continue
		var v: Array = W.valves[i]
		_add(c, v[0], v[1], 1.2, "Girar la válvula (llave inglesa)" if has_tool("wrench") else "Válvula trabada (falta una llave inglesa)", valve.bind(i))
	var bo: Array = W.bomba
	_add(c, bo[0], bo[1], 1.2, "Revisar la bomba", func():
		if drain >= 1.0:
			_say("La bomba terminó: el pasillo está seco.")
		elif drain > 0.0:
			_say("La bomba está drenando el pasillo (%d%%)." % int(drain * 100.0))
		else:
			_say("Bomba de drenaje. Válvulas abiertas: %d/3. Energía: %s." % [valve_count(), "sí" if gen else "no"]))
	if drain < 1.0:
		_add(c, 44.25, 16.2, 1.4, "Agua electrificada", func(): _say("Un cable pelado cuelga dentro del agua. Si la tocas, te fríes. Hay que drenar el pasillo desde la planta de agua.", 6.0))
	var wr: Array = W.writing
	_add(c, wr[0], float(wr[1]) + 0.9, 1.8, "Leer la pared", func():
		main.hace("codigo")
		main.menus.wall(code))
	var pn: Array = W.panel
	_add(c, pn[0], pn[1], 1.6, "Usar el panel del portón" if card_taken else "Panel del portón (necesita tarjeta)", panel_use)
	if card_drop != null:
		_add(c, card_drop.position.x, card_drop.position.z, 1.5, "Tomar la tarjeta del capataz", take_card)
	if gate_p < 1.0:
		_add(c, 15.0, 35.3, 2.2, "El portón se está abriendo (%d%%)" % int(gate_p * 100.0) if alarm else "Portón cerrado",
			func(): _say("Se está abriendo... ¡aguanta!" if alarm else "El portón se abre desde el panel de la torre de vigilancia."))

# ---------------------------------------------------------------- cada cuadro
func tick(delta: float) -> void:
	if main.cine.active:
		return
	var p: Vector3 = main.player.global_position
	if main.manda():                      # lo que pasa por llegar a un sitio, llegue quien llegue
		for o in main.jugadores():
			_llego(o.global_position)
	# drenaje y agua electrificada
	if valves == 7 and gen and drain < 1.0:
		drain = minf(1.0, drain + delta / drain_secs)
		water.position.y = water_y - drain * 0.38
		if drain >= 1.0:
			_seco()
			_say("El pasillo inundado quedó seco.")
	if zap > 0.0:
		zap -= delta
	var fl: Array = W.flood
	if drain < 1.0 and zap <= 0.0 and not main.player.dead and p.x > fl[0] - 0.4 and p.x < fl[0] + fl[2] + 0.4 and p.z > fl[1] - 0.4 and p.z < fl[1] + fl[3] + 0.4:
		zap = 1.3
		main.player.inv = 0.0
		main.player.hurt(6.0, p, null, "", false, main.player.NADA)
		main.suena("electrico")
		_say("¡El agua está electrificada!", 2.5)
	# portón
	if alarm and gate_p < 1.0:
		gate_p = minf(1.0, gate_p + delta / gate_secs)
		if gate_visual != null:
			gate_visual.position.x = 15.0 - gate_p * 5.8
		if gate_p >= 1.0:
			main.open_group("porton")
			main.suena_en("porton_cierra", Vector3(12.0, 1.5, 36.0), 2.0)
			_say("¡El portón está abierto! ¡Corre!", 5.0)
	if _sirena != null and gate_p >= 1.0:
		var fin := _sirena.create_tween()
		fin.tween_property(_sirena, "volume_db", -60.0, 2.5)
		fin.tween_callback(_sirena.queue_free)
		_sirena = null
	if gate_p >= 1.0 and not main.won and main.manda() and main.jugadores().any(func(o): return not o.dead and o.global_position.z > 36.3 and o.global_position.x > 11.0 and o.global_position.x < 19.0):
		main.win()
	mis_t -= delta
	if mis_t <= 0.0:
		mis_t = 0.4
		if main.manda():
			_check_missions()

func _llego(p: Vector3) -> void:
	if not yard and p.z > 20.6 and p.x < 30.0:
		yard = true
		main.wake_boss()
	if p.x > 69.0 and p.x < 101.0:
		seen_ger = true
	elif p.x > 115.0:
		seen_att = true
	elif p.x > 40.0 and p.x < 48.0 and p.z > 26.5:
		seen_proof = true

# ---------------------------------------------------------------- misiones
func _key_done(i: int) -> bool:
	return pads[i] or items[i].where == "held"

func steps(id: String) -> Array:
	match id:
		"esc": return [["Abre la puerta del patio", mech], ["Sal al patio", yard], ["Quítale la tarjeta al capataz", card_taken], ["Abre el portón desde la torre de vigilancia", alarm], ["Escapa por el portón", main.won]]
		"gen": return [["Consigue una llave inglesa", gen or _alguien("wrench")], ["Arranca el generador", gen]]
		"puerta": return [["Abre el candado rojo", pads[0]], ["Abre el candado azul", pads[1]], ["Abre el candado dorado", pads[2]], ["Corta las cadenas (cortacadenas)", chain_cut], ["Acciona el mecanismo de la derecha", mech]]
		"ger": return [["Sube a la gerencia (escalera del Pasillo oeste)", seen_ger], ["Abre la caja fuerte del gerente", safe_open], ["Toma la llave roja", _key_done(0)]]
		"ult": return main.attic.steps()
		"code": return [["Busca al escritor que vio la combinación", code_seen], ["Ingresa la combinación en la caja fuerte", safe_open]]
		"atico": return [["Consigue una palanca", boards or _alguien("crowbar")], ["Arranca las tablas de la trampilla", boards], ["Sube al ático", seen_att]]
		"agua": return [["Abre las válvulas de la planta de agua (%d/3)" % valve_count(), valves == 7], ["Drena el pasillo (%d%%)" % int(drain * 100.0) if drain > 0.0 and drain < 1.0 else "Drena el pasillo (la bomba necesita energía)", drain >= 1.0], ["Entra a la Cámara de pruebas", seen_proof], ["Toma la llave azul", _key_done(1)]]
		"dorada": return [["Fuerza el baúl de la guarida (palanca)", chest_open], ["Toma la llave dorada", _key_done(2)]]
		"fiebre": return [["Consigue la tarjeta del laboratorio", lab_open or _alguien("card")], ["Abre el laboratorio", lab_open], ["Destruye las muestras de la Fiebre", fiebre]]
		"presos": return [["Libera prisioneros (%d/4)" % mini(main.freed, 4), main.freed >= 4]]
	return []

func _all_done(id: String) -> bool:
	for s in steps(id):
		if not s[1]:
			return false
	return true

func note_read(i: int) -> void:
	main.hace("nota", [i])

func _nota(i: int) -> void:
	for m in W.misiones:
		if m.id == "ult" or revealed.has(m.id):
			continue
		for r in m.rev:
			if r != null and int(r) == i:
				revealed.append(m.id)
				if _all_done(m.id):
					done.append(m.id)
				else:
					main.hud.toast("NUEVA MISIÓN", m.t)
				break

func title_of(id: String) -> String:
	for m in W.misiones:
		if m.id == id:
			return m.t
	return id

func _check_missions() -> void:
	for id in revealed:
		if not done.has(id) and _all_done(id):
			done.append(id)
			main.hud.toast("MISIÓN COMPLETADA", title_of(id))

func panel_text(folded: bool) -> String:
	var act: Array = []
	for id in revealed:
		if not done.has(id):
			act.append(id)
	if folded:
		return "📋 MISIONES ▸ (%d)  [O]" % act.size()
	var t: String = "📋 MISIONES ▾  [O]"
	if act.is_empty() and done.is_empty():
		return t + "\nLee las notas que encuentres para descubrir misiones."
	for id in act:
		t += "\n■ " + title_of(id)
		var shown: int = 0
		for s in steps(id):
			if s[1]:
				t += "\n    ✔ " + s[0]
			else:
				t += "\n    ☐ " + s[0]
				shown += 1
				if shown >= 2 and id != "esc":
					break
	for id in done.slice(-2):
		t += "\n✔ " + title_of(id)
	return t

## Lo mismo que panel_text, en datos y sin llenar la pantalla: con muchas misiones se ven menos pasos de cada una.
## Devuelve [{t, pasos: [[texto, hecho]], hecho}].
func panel_data() -> Array:
	var out: Array = []
	var act: Array = revealed.filter(func(id): return not done.has(id))
	for n in range(act.size()):
		var tope: int = [3, 3, 2, 1, 1][mini(act.size(), 5) - 1] if n < 3 else 0
		var faltan: Array = steps(act[n]).filter(func(s): return not s[1])
		out.append({"t": title_of(act[n]), "pasos": faltan.slice(0, tope), "hecho": false})
	if act.size() < 4:
		for id in done.slice(-1):
			out.append({"t": title_of(id), "pasos": [], "hecho": true})
	return out

## Íconos de lo que llevas: [ícono, nombre]. La llave o tarjeta va primero.
const ICONOS := {"key": "llave_", "card": "tarjeta", "wrench": "inglesa", "cutter": "cortacadenas", "crowbar": "palanca"}

func carried() -> Array:
	var out: Array = []
	for i in ([key_slot] if key_slot >= 0 else []) + tools:
		var it: Dictionary = items[i]
		out.append([ICONOS[it.k] + (String(it.name) if it.k == "key" else ""), item_name(i)])
	return out

func inventory_text() -> String:
	var k: String = "—"
	if key_slot >= 0:
		k = "llave " + String(items[key_slot].name) if items[key_slot].k == "key" else "tarjeta"
	var a: Array = ["—", "—"]
	for j in range(tools.size()):
		a[j] = String(items[tools[j]].name)
	return "🔑 %s      🛠 %s      🛠 %s" % [k, a[0], a[1]]

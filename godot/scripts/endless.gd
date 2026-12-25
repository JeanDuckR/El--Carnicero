extends Node3D
## Modo Endless: arena aparte, oleadas, portones, élites, cajas, Skibidi y puntajes.
## Copiado de endless24.js. Todo se cuenta en pasos de 1/60 s.
## Entre varios, las oleadas y las cajas las decide el anfitrión y las cuenta con avisos ["z", qué, ...], que se leen en oye().

const EnemyScript := preload("res://scripts/enemy.gd")
const SkibidiScript := preload("res://scripts/skibidi.gd")
const ArmoryScript := preload("res://scripts/armory.gd")
const UiScript := preload("res://scripts/endless_ui.gd")
const TIPOS_HISTORIA := ["basic", "club", "navaja", "cuchillo", "mazo", "pistola", "escopeta"]
const BRUJOS := ["brujo_f", "brujo_h", "brujo_t", "brujo_a"]
const MAX_VIVOS := 26     # el original permite 34; en esta tarjeta gráfica se traba
const MAX_CADAVERES := 8

func max_vivos() -> int:
	return 18 if OS.has_feature("mobile") else MAX_VIVOS    # menos en el celular

var main: Node
var data: Dictionary = {}
var armory: Node3D
var ui: RefCounted
var on: bool = false
var over: bool = false
var path: String = ""
var save: Dictionary = {}
# partida
var wave_n: int = 0
var queue: Array = []
var state: String = "rest"
var tm: int = 0
var kills: int = 0
var earn: int = 0
var cap: int = 10
var si: int = 50
var sc: int = 30
var theme: String = ""
var boss: Node = null
var boss_n: int = 0
var tick_n: int = 0
var result: Dictionary = {}
var best0: int = 0              # el récord con que se empezó
var faltan: int = 0             # los que todavía no salen de esta oleada
var caja_n: int = 0             # número de la próxima caja
var online_msg: String = ""
# escena
var built: bool = false
var gates: Array = []
var pickups: Array = []
var corpses: Array = []
var strip_mat: StandardMaterial3D
var cx: float = 0.0
var cz: float = 0.0
# pantalla
var hud: CanvasLayer
var l_wave: Label
var l_theme: Label
var l_count: Label
var l_banner: Label
var l_sub: Label
var l_estado: Label
var l_nums: Array = []          # [ícono, número]: enemigos, bajas y monedas del lobby
var l_shop: PanelContainer
var shop_ico: TextureRect
var shop_txt: Label
var cartel: PanelContainer
var boss_bar: Ui.Jefe
var banner_t: float = 0.0

func setup(m: Node, file: String) -> void:
	main = m
	path = file
	data = JSON.parse_string(FileAccess.get_file_as_string("res://data/endless.json"))
	var a: Dictionary = data.arena
	cx = float(a.x0) + float(a.w) / 2.0
	cz = float(a.z0) + float(a.d) / 2.0
	_load()
	ui = UiScript.new()
	ui.setup(self)
	armory = Node3D.new()
	armory.set_script(ArmoryScript)
	add_child(armory)
	armory.setup(self)

# ---------------------------------------------------------------- datos guardados
func _load() -> void:
	var d: Dictionary = {}
	if FileAccess.file_exists(path):
		var j = JSON.parse_string(FileAccess.get_file_as_string(path))
		if j is Dictionary:
			d = j
	for k in ["coins", "tot", "best", "bk", "boss"]:
		d[k] = int(d.get(k, 0))
	if not (d.get("own") is Dictionary):
		d["own"] = {}
	d["skin"] = str(d.get("skin", "rosa"))
	d["hat"] = str(d.get("hat", "nada"))
	d["blade"] = str(d.get("blade", "acero"))
	d["title"] = str(d.get("title", "novato"))
	if not (d.get("loc") is Array):
		d["loc"] = []
	save = d

func write() -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(save))

# ---------- tienda de aspectos (monedas del lobby) ----------
func catalog(tab: String) -> Array:
	return data[{"skin": "skins", "hat": "hats", "blade": "blades", "title": "titles"}[tab]]

func find_item(tab: String, id: String) -> Array:
	for it in catalog(tab):
		if it[0] == id:
			return it
	return []

func owns(tab: String, id: String) -> bool:
	var it: Array = find_item(tab, id)
	if it.is_empty():
		return false
	return int(it[2]) == 0 or save.own.has(tab + ":" + id) or (id == "skib" and save.boss > 0)

func buy_look(tab: String, id: String) -> bool:
	var it: Array = find_item(tab, id)
	if it.is_empty() or int(it[2]) < 0 or save.coins < int(it[2]) or owns(tab, id):
		return false
	save.coins -= int(it[2])
	save.own[tab + ":" + id] = 1
	wear(tab, id)
	main.sfx_ui("compra")
	return true

func wear(tab: String, id: String) -> void:
	if owns(tab, id):
		save[tab] = id
		write()
		apply_looks()

func title_name() -> String:
	var t: Array = find_item("title", save.title)
	return str(t[1]) if not t.is_empty() else "Novato"

static func rgb(v: float) -> Color:
	return Color.hex((int(v) << 8) | 0xff)

func apply_looks() -> void:
	var bl: Array = find_item("blade", save.blade)
	main.player.cleaver.paint(Color.WHITE if save.blade == "acero" or bl.is_empty() else rgb(bl[3]), save.skin)
	main.huellas.olvida(0)

# ---------------------------------------------------------------- arena
func _build() -> void:
	if built:
		return
	built = true
	var a: Dictionary = data.arena
	var x0: float = a.x0
	var z0: float = a.z0
	var w: float = a.w
	var d: float = a.d
	var h: float = a.h
	var hall: Node3D = Est.pieza("arena")         # hecho con herramientas/estructuras/arena.py
	var roll: Node3D = Est.bisagra(hall, "rollo")
	hall.remove_child(roll)
	add_child(hall)
	# colisiones: suelo, muros y obstáculos (tan altos que no se puede subir encima)
	main._body_box(self, Vector3(cx, -0.25, cz), Vector3(w, 0.5, d), null, 1)
	var boxes: Array = [[x0, z0, w, 0.4], [x0, z0 + d - 0.4, w, 0.4], [x0, z0, 0.4, d], [x0 + w - 0.4, z0, 0.4, d]]
	for r in a.rects:
		boxes.append([r[0], r[1], r[2], r[3]])
	for r in boxes:
		main._body_box(self, Vector3(r[0] + r[2] / 2.0, h / 2.0, r[1] + r[3] / 2.0), Vector3(r[2], h, r[3]), null, 1)
		main.walls_data.append({"r": r, "h": null})
	main.floors.append({"n": "Arena", "x": x0, "z": z0, "w": w, "d": d})
	main.rehace_rumbo()
	# franja de alarma: ámbar en el descanso, roja durante la oleada
	strip_mat = _unshaded(Color(1.0, 0.63, 0.25))
	for s in [[w - 1.0, 0.06, cx, z0 + 0.43], [w - 1.0, 0.06, cx, z0 + d - 0.43], [0.06, d - 1.0, x0 + 0.43, cz], [0.06, d - 1.0, x0 + w - 0.43, cz]]:
		Figure.box(self, Vector3(s[0], 0.12, s[1]), Vector3(s[2], h - 0.35, s[3]), strip_mat)
	for g in a.gates:
		var root := Node3D.new()
		root.position = Vector3(g.px, 0, g.pz)
		root.rotation.y = g.ry
		add_child(root)
		var door := Node3D.new()                   # cortina metálica; su centro va a 1.5 m
		door.position = Vector3(0, 1.5, 0)
		var leaf: Node3D = roll.duplicate()
		leaf.position.y = -1.5
		door.add_child(leaf)
		root.add_child(door)
		var lm := _unshaded(Color(0.25, 0.06, 0.06))
		Figure.ball(root, 0.13, Vector3(0, 3.75, 0.18), lm)
		gates.append({"x": float(g.x), "z": float(g.z), "door": door, "lamp": lm, "t": 0, "open": 0.0})
	roll.free()
	for i in range(9):
		var l := OmniLight3D.new()
		l.position = Vector3(x0 + 6.0 + (i % 3) * 12.0, h - 0.6, z0 + 6.0 + (i / 3) * 12.0)
		l.omni_range = 13.0
		l.omni_attenuation = 0.8
		l.light_energy = 2.1
		l.light_color = Color(1.0, 0.86, 0.66)
		add_child(l)

static func _unshaded(c: Color) -> StandardMaterial3D:
	return Tipos.plano(c)

# ---------------------------------------------------------------- empezar
func start() -> void:
	_build()
	_build_hud()
	on = true
	over = false
	wave_n = 0
	queue = []
	state = "rest"
	tm = 360
	kills = 0
	earn = 0
	boss = null
	boss_n = 0
	theme = ""
	result = {}
	best0 = save.best
	faltan = 0
	# fuera la historia: sus enemigos y sus monedas no existen en la arena
	for l in [main.enemies, main.coin_nodes]:
		for e in l:
			e.queue_free()
		l.clear()
	main.boss = null
	main.dif = "normal"
	main.dif_d = main.W.dif["normal"]
	var p = main.player
	p.mhp = float(main.dif_d.php)
	p.hp = p.mhp
	p.coins = 0
	p.position = Vector3(cx, 0.05, cz + 3.0)
	p.yaw = 0.0
	p.pitch = 0.0
	p.inv = 1.0
	p.cam.far = 60.0
	main.hud.ghost = p.hp
	main.cur_tip = {}
	main.hud.tip_lbl.text = ""
	armory.reset()
	apply_looks()
	hud.visible = true
	Rig.warm(["corredor", "explosivo", "tanque", "rafaga"] + BRUJOS)     # los que no están en la historia
	main.hud.say("Modo Endless: la primera oleada empieza en unos segundos. Los enemigos entran por los portones.", 6.0)

## Cuántos juegan: entre varios salen más, y más duros.
func cuantos() -> int:
	return 1 if main.coop == null else 1 + main.coop.companeros.size()

func _cuenta(q: Array) -> void:
	if main.coop != null and main.coop.host:
		main.coop.red.avisa(["z"] + q)

# ---------------------------------------------------------------- oleadas
func alive() -> int:
	var n := 0
	for e in main.enemies:
		if not e.dead:
			n += 1
	return n

func theme_of(n: int) -> Array:
	if n % 5 != 0 or (n >= 100 and n % 10 == 0):
		return []
	return data.temas[(n / 5 - 1) % data.temas.size()]

func pick_type(n: int, th: Array) -> String:
	if th.is_empty() and n >= 11 and randf() < minf(0.28, (n - 10) * 0.025):
		return BRUJOS[randi() % 4]
	var list: Array = []
	if not th.is_empty():
		list = th[1]
	else:
		list = [["basic", 5.0], ["club", 3.0], ["navaja", 3.0]]
		if n >= 3:
			list.append_array([["corredor", 3.0 + n / 6.0], ["cuchillo", 2.0]])
		if n >= 5:
			list.append(["pistola", 2.0])
		if n >= 6:
			list.append(["explosivo", 2.0])
		if n >= 8:
			list.append_array([["mazo", 2.0], ["escopeta", 2.0]])
		if n >= 10:
			list.append_array([["tanque", 1.0 + (n - 10) / 12.0], ["rafaga", 2.0]])
	var total := 0.0
	for q in list:
		total += float(q[1])
	var r: float = randf() * total
	for q in list:
		r -= float(q[1])
		if r <= 0.0:
			return q[0]
	return list[0][0]

func start_wave(n: int) -> void:
	var th: Array = theme_of(n)
	var total: int = mini(150, int(round((5.0 + floor(n * 1.3)) * (1.0 + 0.5 * (cuantos() - 1)))))
	queue = []
	for i in range(total):
		queue.append(pick_type(n, th))
	cap = mini(10 + (n >> 1) + 4 * (cuantos() - 1), max_vivos())
	si = maxi(16, 50 - n)
	sc = 30
	if n >= 100 and n % 10 == 0:
		queue.push_front("skibidi")
	faltan = queue.size()
	_cuenta(["ola", n, total])
	_ola(n, total)

# lo que se ve al empezar una oleada
func _ola(n: int, total: int) -> void:
	var th: Array = theme_of(n)
	wave_n = n
	state = "fight"
	theme = "" if th.is_empty() else str(th[0])
	if n > save.best:
		save.best = n
		write()
	var is_boss: bool = n >= 100 and n % 10 == 0
	if n >= 98:
		Rig.warm(["skibidi"])
	banner("OLEADA %d" % n, "¡SKIBIDI INODORO!" if is_boss else ("Oleada especial: " + theme if theme != "" else "%d enemigos" % total))
	main.suena("oleada_jefe" if is_boss else "oleada")

## Estadísticas de un tipo ya escaladas a la oleada.
func stats(t: String) -> Dictionary:
	var base: Dictionary = data.wp[t] if data.wp.has(t) else main.W.wp[t]
	var st: Dictionary = base.duplicate()
	var n: int = maxi(1, wave_n)
	st.dmg = float(st.dmg) * minf(4.0, 1.0 + 0.035 * (n - 1))
	st.spd = float(st.spd) * minf(1.35, 1.0 + 0.004 * (n - 1))
	return st

func hp_mul(n: int) -> float:
	return minf(12.0, 1.0 + 0.07 * (n - 1)) * (1.0 + 0.25 * (cuantos() - 1))

## A cuánto está el jugador en pie más cercano.
func cerca(x: float, z: float) -> float:
	var d: float = 999.0
	for o in main.jugadores():
		if not o.dead:
			d = minf(d, Vector2(o.global_position.x - x, o.global_position.z - z).length())
	return d

## Sale por uno de los dos portones más lejos de los jugadores.
func gate_spot() -> Vector3:
	var list: Array = range(gates.size())
	list.sort_custom(func(a, b): return cerca(gates[a].x, gates[a].z) > cerca(gates[b].x, gates[b].z))
	var i0: int = list[0 if randf() < 0.65 else 1]
	var g: Dictionary = gates[i0]
	_abre(i0)
	_cuenta(["porton", i0])
	for i in range(12):
		var x: float = g.x + randf_range(-1.0, 1.0)
		var z: float = g.z + randf_range(-1.0, 1.0)
		if not main._point_in_wall(x, z):
			return Vector3(x, 0.05, z)
	return Vector3(g.x, 0.05, g.z)

func _abre(i: int) -> void:
	gates[i].t = 90
	gates[i].open = maxf(gates[i].open, 0.01)

func spawn(t: String) -> Node:
	var st: Dictionary = stats(t)
	var elite: bool = false
	if t == "skibidi":
		st.hp = float(st.hp) * (1.0 + 0.6 * boss_n) * minf(12.0, 1.0 + 0.04 * (wave_n - 100)) * (1.0 + 0.5 * (cuantos() - 1))
		boss_n += 1
	else:
		elite = wave_n >= 12 and t != "explosivo" and randf() < minf(0.25, (wave_n - 10) * 0.012)
		st.hp = float(st.hp) * hp_mul(maxi(1, wave_n)) * (2.5 if elite else 1.0)
		if elite:
			st.dmg = float(st.dmg) * 1.3
	return make(t, gate_spot(), st, elite)

func make(t: String, pos: Vector3, st: Dictionary, elite: bool = false) -> Node:
	var en: Node = pone(t, pos, st, elite)
	if main.coop != null:
		main.coop.nacio(en)
	return en

## Lo pone en la arena y nada más (en la pantalla de un invitado lo mueve después el anfitrión).
func pone(t: String, pos: Vector3, st: Dictionary, elite: bool = false, callado: bool = false) -> Node:
	var en := CharacterBody3D.new()
	en.set_script(SkibidiScript if t == "skibidi" else EnemyScript)
	main.add_child(en)
	en.setup(main, t, st, pos)
	en.apply_diff(main.dif_d)
	en.alert = true
	en.relentless = true
	en.element = str(st.get("el", ""))
	en.max_hp = en.hp
	if elite:
		en.make_elite()
	main.enemies.append(en)
	if not callado:
		main.hazards.puff(pos + Vector3(0, 0.6, 0), 8)
	if t == "skibidi":
		boss = en
	return en

func on_kill(e: Node) -> void:
	kills += 1
	if main.manda():
		var bonus: int = {"tanque": 8, "skibidi": 100, "explosivo": 1}.get(e.kind, 2)
		main.player.coins += bonus * (3 if e.elite else 1)
	if e.kind == "skibidi":
		save.boss += 1
		write()
		boss = null
		banner("SKIBIDI INODORO DERROTADO", "Ganaste el título «Rey del Inodoro»")
		main.suena_en("cisterna", e.global_position, 2.0, 0.85)

func clear_wave() -> void:
	if main.coop != null:
		main.coop.cuenta_ya()
	_cuenta(["limpia", wave_n])
	_limpia()
	_spawn_pickups()

# lo que gana cada uno al superar una oleada. Los caídos se levantan.
func _limpia() -> void:
	state = "rest"
	faltan = 0
	tm = 600
	earn += 1
	save.coins += 1
	save.tot += 1
	save.best = maxi(save.best, wave_n)
	write()
	var p = main.player
	if p.dead:
		p.levanta(maxf(30.0, p.mhp * 0.35))
		main.hud.say("Sobreviviste a la oleada: vuelves a levantarte.", 4.0)
	else:
		p.heal(p.mhp * 0.35)
	if wave_n % 10 == 0:
		tm = 1500
		banner("ARMERÍA ABIERTA", "Oleada %d superada · armaduras, escudos y magia · %s · 25 s" % [wave_n, "toca ARMERÍA" if main.hud.con_dedos() else "pulsa B"])
		main.suena("oleada_fin")
		main.suena("armeria")
	else:
		banner("OLEADA %d SUPERADA" % wave_n, "+1 moneda · siguiente en 10 s · tienda abierta" + ("" if main.hud.con_dedos() else " (B)"))
		main.suena("oleada_fin")

func armory_open() -> bool:
	return on and state == "rest" and wave_n > 0 and wave_n % 10 == 0

## Armería (cada 10 oleadas) o la tienda de armas, solo entre oleadas.
func open_shop() -> void:
	if over or main.player.dead:
		return
	if armory_open():
		ui.armory()
	elif state == "rest":
		main.menus.shop()
	else:
		main.hud.say("La tienda de armas abre entre oleadas.", 2.0)

# ---------------------------------------------------------------- cajas
func _spawn_pickups() -> void:
	var a: Dictionary = data.arena
	var l: Array = ["municion"]
	for i in range(cuantos()):
		l.append("botiquin")
	for kind in l:
		for j in range(30):
			var x: float = a.x0 + 3.0 + randf() * (a.w - 6.0)
			var z: float = a.z0 + 3.0 + randf() * (a.d - 6.0)
			if main._point_in_wall(x, z) or _ocupado(x, z):
				continue
			add_pickup(kind, Vector3(x, 0, z))
			break

## Ni pegada a otra caja (se tomarían las dos de una vez) ni a los pies de un jugador.
func _ocupado(x: float, z: float) -> bool:
	return pickups.any(func(k): return Vector2(k.x - x, k.z - z).length() < 4.0) \
		or main.jugadores().any(func(q): return Vector2(q.global_position.x - x, q.global_position.z - z).length() < 4.0)

func add_pickup(kind: String, pos: Vector3, numero: int = -1) -> void:
	if numero < 0:
		numero = caja_n
		_cuenta(["caja", numero, kind, roundi(pos.x * 100.0), roundi(pos.z * 100.0)])
	caja_n = maxi(caja_n, numero + 1)
	var model: Node3D = Est.pieza(kind)
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	model.position = Vector3(0, 0.04, 0)
	root.add_child(model)
	var ring: MeshInstance3D = Magia.marca(Magia.ARO, Color(0.10, 1.0, 0.22) if kind == "botiquin" else Color(1.0, 0.68, 0.10), Vector2(0.52, 0.52))
	ring.position.y = 0.03
	root.add_child(ring)
	pickups.append({"n": root, "box": model, "k": kind, "x": pos.x, "z": pos.z, "id": numero, "pedida": 0, "pisada": false})
	while pickups.size() > 8:
		pickups.pop_front().n.queue_free()

func _cajas() -> void:
	var p = main.player
	for i in range(pickups.size() - 1, -1, -1):
		var k: Dictionary = pickups[i]
		k.box.rotation.y += 0.03
		k.pedida -= 1
		if p.dead or k.pedida > 0 or Vector2(p.global_position.x - k.x, p.global_position.z - k.z).length() >= 1.1:
			k.pisada = false
			continue
		if not _sirve(k):
			continue
		if main.manda():
			_da_caja(i, main.clave_de(p))
		else:
			k.pedida = 40
			main.coop.pide(["caja", k.id])

## Con toda la vida, o sin un arma de fuego, la caja se queda en el piso para después.
func _sirve(k: Dictionary) -> bool:
	var p = main.player
	if p.hp < p.mhp if k.k == "botiquin" else (p.owned.has("pistola") or p.owned.has("escopeta")):
		return true
	if not k.pisada:
		k.pisada = true
		main.hud.say("Tienes toda la vida. Mejor lo dejas para después." if k.k == "botiquin" else "Munición: compra una pistola o escopeta en la tienda (B).", 2.5)
	return false

func _da_caja(i: int, quien: int) -> void:
	var k: Dictionary = pickups[i]
	_cuenta(["tomada", k.id, quien])
	_quita_caja(i, quien)

func _quita_caja(i: int, quien: int) -> void:
	var k: Dictionary = pickups[i]
	pickups.remove_at(i)
	k.n.queue_free()
	if quien == main.clave_de(main.player):
		use_pickup(k.k)

func _cual_caja(numero: int) -> int:
	for i in range(pickups.size()):
		if pickups[i].id == numero:
			return i
	return -1

## Un invitado pasó por encima de una caja: es suya si todavía está y de verdad anda cerca.
func pide_caja(numero: int, c: Node) -> void:
	var i: int = _cual_caja(numero)
	if i >= 0 and not c.dead and Vector2(c.global_position.x - pickups[i].x, c.global_position.z - pickups[i].z).length() < 2.6:
		_da_caja(i, c.clave)

func use_pickup(kind: String) -> void:
	var p = main.player
	if kind == "botiquin":
		p.heal(p.mhp * 0.4)
		main.hud.say("+40 % de vida.", 2.0)
		main.suena("cura")
		return
	if p.owned.has("pistola"):
		p.ammo.pistola += 12
	if p.owned.has("escopeta"):
		p.ammo.escopeta += 6
	main.hud.say("Munición recogida.", 2.5)
	main.suena("municion")

# ---------------------------------------------------------------- bucle
func tick() -> void:
	if over or (main.player.dead and main.coop == null):
		return
	tick_n += 1
	if state == "rest":
		tm -= 1
		if tm <= 0 and main.manda():
			start_wave(wave_n + 1)
		elif tm > 0 and tm <= 180 and tm % 60 == 0:
			main.suena("cuenta")
	elif main.manda():
		if not queue.is_empty() and alive() < cap:
			sc -= 1
			if sc <= 0:
				spawn(queue.pop_front())
				sc = si
		if faltan != queue.size():
			faltan = queue.size()
			_cuenta(["faltan", faltan])
		if queue.is_empty() and alive() == 0:
			clear_wave()
	_explosives()
	_corpses()
	_gates()
	_cajas()
	armory.tick()

func _explosives() -> void:
	for e in main.enemies:
		if e.dead or e.kind != "explosivo":
			continue
		var d: float = cerca(e.global_position.x, e.global_position.z)
		if tick_n % (4 if d > 4.0 else 2) == 0:
			e.blink()
		if d < 1.5 and main.manda():
			explode(e)

func explode(e: Node) -> void:
	_cuenta(["explota", e.id])
	_explota(e)
	e.golpeo = -1                       # se mató solo: no es de nadie
	e.take_damage(e.hp + 1.0, main.presa(e).global_position, 0.0)

# cada pantalla se ocupa de su jugador
func _explota(e: Node) -> void:
	var at: Vector3 = e.global_position
	var lejos: float = at.distance_to(main.player.global_position)
	if lejos < 3.2:
		main.player.hurt(e.dmg, at, e, "f", false, main.player.FRENA)
	main.hazards.magia.explosion(at + Vector3(0, 0.9, 0), 2.5)
	main.hazards.magia.cascotes(at, 12, 1.1)
	if lejos < 14.0:
		main.player.shake = maxf(main.player.shake, 0.8 * clampf(1.4 - lejos / 10.0, 0.0, 1.0))

# ---------------------------------------------------------------- entre varios
## Lo que cuenta el anfitrión: ["z", qué, datos...]
func oye(q: Array) -> void:
	match q[1]:
		"ola":
			_ola(int(q[2]), int(q[3]))
		"faltan":
			faltan = int(q[2])
		"limpia":
			wave_n = int(q[2])
			_limpia()
		"porton":
			_abre(clampi(int(q[2]), 0, gates.size() - 1))
		"caja":
			if _cual_caja(int(q[2])) < 0:
				add_pickup("botiquin" if q[3] == "botiquin" else "municion", Vector3(q[4] / 100.0, 0.0, q[5] / 100.0), int(q[2]))
		"tomada":
			var i: int = _cual_caja(int(q[2]))
			if i >= 0:
				_quita_caja(i, int(q[3]))
		"explota":
			var e: Node = main.coop.en.get(int(q[2]))
			if e != null and not e.dead:
				_explota(e)
		"orbe":
			var e: Node = main.coop.en.get(int(q[2]))
			if e != null and not e.dead:
				armory.lanza_orbe(e, float(q[3]))

## Cómo va la partida, para el que entra en medio.
func foto() -> Array:
	return [wave_n, state, tm, kills, faltan, boss_n, pickups.map(func(k): return [k.id, k.k, roundi(k.x * 100.0), roundi(k.z * 100.0)])]

func pon(a: Array) -> void:
	wave_n = int(a[0])
	state = "rest" if a[1] == "rest" else "fight"
	tm = int(a[2])
	kills = int(a[3])
	faltan = int(a[4])
	boss_n = int(a[5])
	var th: Array = theme_of(wave_n) if wave_n > 0 else []
	theme = "" if th.is_empty() else str(th[0])
	var hay: Array = a[6].map(func(q): return int(q[0]))
	for i in range(pickups.size() - 1, -1, -1):
		if not hay.has(pickups[i].id):
			_quita_caja(i, -1)
	for q in a[6]:
		oye(["z", "caja"] + q)

func _corpses() -> void:
	for i in range(main.enemies.size() - 1, -1, -1):
		var e: Node = main.enemies[i]
		if e.dead:
			main.enemies.remove_at(i)
			corpses.append(e)
	while corpses.size() > MAX_CADAVERES:
		corpses.pop_front().queue_free()
	for i in range(main.coin_nodes.size() - 1, -1, -1):
		if not main.coin_nodes[i].visible:
			main.coin_nodes[i].queue_free()
			main.coin_nodes.remove_at(i)

func _gates() -> void:
	for g in gates:
		if g.t > 0:
			g.t -= 1
			g.open = minf(1.0, g.open + 0.06)
			g.lamp.albedo_color = Color(1.0, 0.12, 0.06) if (tick_n >> 3) & 1 else Color(0.38, 0.06, 0.06)
		elif g.open > 0.0:
			g.open = maxf(0.0, g.open - 0.03)
			if g.open == 0.0:
				g.lamp.albedo_color = Color(0.25, 0.06, 0.06)
		g.door.scale.y = 1.0 - 0.93 * g.open        # se enrolla en el cajón de arriba
		g.door.position.y = 3.0 - 1.5 * g.door.scale.y
	if state == "fight":
		var k: float = 0.55 + 0.45 * sin(tick_n * 0.12)
		strip_mat.albedo_color = Color(k, 0.08 * k, 0.04 * k)
	else:
		strip_mat.albedo_color = Color(1.0, 0.63, 0.25)

# ---------------------------------------------------------------- terminar
func game_over() -> void:
	if over:
		return
	over = true
	var nr: bool = wave_n > best0
	save.best = maxi(save.best, wave_n)
	save.bk = maxi(save.bk, kills)
	if wave_n > 0:
		save.loc.append({"ola": wave_n, "k": kills, "ti": title_name(), "ts": int(Time.get_unix_time_from_system())})
		save.loc.sort_custom(func(a, b): return int(a.ola) > int(b.ola) or (int(a.ola) == int(b.ola) and int(a.k) > int(b.k)))
		save.loc = save.loc.slice(0, 10)
	write()
	result = {"n": wave_n, "k": kills, "nr": nr}
	boss_bar.visible = false
	banner_t = 0.0
	l_banner.text = ""
	l_sub.text = ""
	var logged: bool = main.account.logged()
	online_msg = "" if wave_n <= 0 else ("Subiendo tu puntaje a la tabla en línea…" if logged else "Inicia sesión en Cuenta para subir tu puntaje a la tabla en línea.")
	ui.game_over()
	if logged and wave_n > 0:
		await upload(wave_n, kills)

func upload(n: int, k: int) -> void:
	var j: Dictionary = await main.account.fetch("puntaje", HTTPClient.METHOD_POST, {"ola": n, "k": k, "ti": title_name(), "c": cuantos()}, "", str(main.account.s.tk))
	if j.get("ok", false):
		online_msg = "Tabla en línea: eres el puesto #%d." % int(j.pos) if j.get("mejor", false) else "Tu mejor marca en línea sigue siendo más alta (puesto #%d)." % int(j.pos)
	else:
		online_msg = "No se pudo subir el puntaje: " + str(j.get("mensaje", "sin conexión"))
	if main.menus.kind == "e24_over":
		ui.game_over()

## Rendirse cuenta como partida terminada.
func give_up() -> void:
	main.player.hp = 0.0
	main.player.dead = true
	main.on_player_dead()

# ---------------------------------------------------------------- pantalla
# centrado arriba: se fijan los márgenes respecto del ancla (position sería respecto de la esquina)
func _top(l: Control, y: float, w: float, h: float) -> void:
	l.set_anchors_preset(Control.PRESET_CENTER_TOP)
	l.offset_left = -w / 2.0
	l.offset_right = w / 2.0
	l.offset_top = y
	l.offset_bottom = y + h

func _build_hud() -> void:
	if hud != null:
		return
	hud = CanvasLayer.new()
	hud.layer = 6
	add_child(hud)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(root)
	var y: float = 4.0 if main.touch_on else 10.0
	var humo := TextureRect.new()              # sombra suave detrás: arriba cuelgan lámparas y el número tiene que leerse igual
	humo.texture = Ui.humo()
	humo.stretch_mode = TextureRect.STRETCH_SCALE
	humo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	humo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(humo)
	_top(humo, -96.0, 620, 208)
	var cen: VBoxContainer = Ui.pila(root, 4)
	_top(cen, y, 700, 100)
	var caja: PanelContainer = Ui.panel(cen, Ui.cinta(false, Vector2(64, 2)))
	caja.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var v: VBoxContainer = Ui.pila(caja, -5)
	l_wave = Ui.texto(v, "", 32, Color(1.0, 0.36, 0.24), "titulo", HORIZONTAL_ALIGNMENT_CENTER)
	l_theme = Ui.texto(v, "", 15, Ui.ORO, "fuerte", HORIZONTAL_ALIGNMENT_CENTER)
	var f: HBoxContainer = Ui.fila(cen, 6, BoxContainer.ALIGNMENT_CENTER)
	l_estado = Ui.contorno(Ui.texto(f, "", 17, Ui.APAGADO, "fuerte"), 4)
	for q in [["preso", 0], ["craneo", 1], ["moneda", 2]]:
		var ic: TextureRect = Ui.ver_icono(f, "persona" if q[1] == 0 else q[0], 25)
		var l: Label = Ui.contorno(Ui.texto(f, "", 19, Ui.HUESO, "fuerte"), 4)
		l.custom_minimum_size = Vector2(38, 0)
		l_nums.append([ic, l])
	boss_bar = Ui.Jefe.new("c_skibidi")
	boss_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cen.add_child(boss_bar)
	boss_bar.visible = false
	l_count = Ui.contorno(Ui.texto(root, "", 96, Ui.ORO, "titulo", HORIZONTAL_ALIGNMENT_CENTER), 12)
	_top(l_count, y + 92, 200, 110)
	l_count.pivot_offset = Vector2(100, 55)
	cartel = Ui.panel(root, Ui.cinta(true, Vector2(110, 8), Color(1, 1, 1, 0.96)))
	cartel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	var cv: VBoxContainer = Ui.pila(cartel, -4)
	l_banner = Ui.contorno(Ui.texto(cv, "", 46, Color(1, 0.96, 0.90), "titulo", HORIZONTAL_ALIGNMENT_CENTER), 7)
	l_sub = Ui.contorno(Ui.texto(cv, "", 19, Color(1.0, 0.87, 0.72), "fuerte", HORIZONTAL_ALIGNMENT_CENTER), 4)
	cartel.modulate.a = 0.0
	l_shop = Ui.panel(root, Ui.cinta(false, Vector2(30, 3)))
	l_shop.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	l_shop.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	l_shop.offset_left = -200.0
	l_shop.offset_right = -14.0
	l_shop.offset_top = 240.0
	l_shop.offset_bottom = 280.0
	var sf: HBoxContainer = Ui.fila(l_shop, 9)
	Ui.tecla(sf, "@tienda", 32)
	shop_ico = Ui.ver_icono(sf, "carrito", 28)
	shop_txt = Ui.texto(sf, "Tienda", 19, Ui.ORO, "fuerte")
	l_shop.visible = false

func banner(t: String, sub: String) -> void:
	l_banner.text = t
	l_sub.text = main.hud.con_que(sub)
	banner_t = 2.8
	cartel.reset_size()
	_top(cartel, 190.0 if main.touch_on else 206.0, cartel.size.x, cartel.size.y)
	cartel.pivot_offset = cartel.size / 2.0
	cartel.scale = Vector2(1.35, 1.35)
	create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(cartel, "scale", Vector2.ONE, 0.32)

func _process(delta: float) -> void:
	if not on or hud == null:
		return
	var rest: bool = state == "rest"
	l_wave.text = "PREPÁRATE" if rest and wave_n == 0 else "OLEADA %d" % wave_n
	l_theme.text = theme if not rest and theme != "" else ""
	l_theme.visible = l_theme.text != ""
	l_estado.text = "DESCANSO  " if rest else ""
	l_nums[0][0].visible = not rest
	l_nums[0][1].visible = not rest
	l_nums[0][1].text = str(alive() + faltan)
	l_nums[1][1].text = str(kills)
	l_nums[2][1].text = str(int(save.coins))
	var cd: int = int(ceil(tm / 60.0))
	var falta: String = str(cd) if rest and cd <= 5 and cd > 0 else ""
	if falta != l_count.text:
		l_count.text = falta
		l_count.scale = Vector2(1.5, 1.5)
	l_count.scale = l_count.scale.lerp(Vector2.ONE, minf(1.0, delta * 9.0))
	banner_t = maxf(0.0, banner_t - delta)
	cartel.modulate.a = clampf(banner_t / 0.5, 0.0, 1.0)
	l_shop.visible = rest and not main.touch_on and not over
	if l_shop.visible:
		shop_txt.text = "Armería" if armory_open() else "Tienda"
		shop_ico.texture = Ui.icono("escudo" if armory_open() else "carrito")
	boss_bar.visible = boss != null and not over
	if boss != null:
		boss_bar.poner("SKIBIDI INODORO", boss.hp / maxf(1.0, boss.max_hp), delta)
	main.hud.vida.poner_mana(armory.mana / armory.mana_max if armory.has_magic() else -1.0)

func _unhandled_input(ev: InputEvent) -> void:
	if on and Controles.baja(ev) and Controles.cual(ev) == "tienda" and not over and not main.menus.is_open() and not main.hud.paused_menu and not main.hud.note_open:
		get_viewport().set_input_as_handled()      # si no, la misma pulsación le llega al menú recién abierto y lo cierra
		open_shop()

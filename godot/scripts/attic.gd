extends Node
## Los jefes del ático (boss18.js y cine21.js): aparecen si matas a todos los humanos sin rescatar a ninguno.
## También lleva la misión "Los últimos humanos" y las barras de vida de los jefes.
## En cooperativo decide el anfitrión; a los invitados les llega con foto y pon, y con los avisos de coop.gd.

const NOTE := "\"No quedó nadie. Ni uno. Los que gritaban en las jaulas, los que se escondían en el sótano, los que creyeron en mí... Solo quedamos Kimey Pinto y yo, arriba, en el ático. Él ya no habla: desde que tomó el agua solo escribe. Sube, cerdo. Termina lo que empezaste. — Gaspar Kerrol\""
const AX := 116.0

var main: Node
var started: bool = false     # ya aparecieron
var seen: bool = false        # subiste o te vieron
var writer_dead: bool = false
var leader_dead: bool = false
var left: bool = false        # se fueron porque liberaste 4 o más
var cine_done: bool = false
var writer: CharacterBody3D
var leader: CharacterBody3D
var check_t: float = 0.0
var note_t: float = -1.0
var bars_ui: CanvasLayer
var rows: Array = []

func setup(m: Node) -> void:
	main = m
	bars_ui = CanvasLayer.new()
	bars_ui.layer = 2
	add_child(bars_ui)
	for q in [["c_jefe", 0], ["c_escritor", 1], ["c_lider", 2]]:
		var b := Ui.Jefe.new(q[0])
		b.set_anchors_preset(Control.PRESET_CENTER_TOP)
		b.visible = false
		bars_ui.add_child(b)
		rows.append(b)

func steps() -> Array:
	return [["Sube al ático", seen], ["Derrota al escritor", writer_dead], ["Derrota a Gaspar Kerrol", leader_dead]]

func _humans_alive() -> bool:
	for e in main.enemies:
		if not e.dead and main.HUMANOS.has(e.kind):
			return true
	return false

func _check() -> void:
	if started or main.endless.on or main.won or main.player.dead or main.freed > 0 or main.kills <= 0 or _humans_alive():
		return
	trigger()

func foto() -> Array:
	return [started, seen, writer_dead, leader_dead, left, cine_done]

func pon(a: Array, ya: bool) -> void:
	var antes: bool = started
	started = a[0]
	seen = a[1]
	writer_dead = a[2]
	leader_dead = a[3]
	left = a[4]
	cine_done = a[5]
	if started and not antes and not ya:
		note_t = 0.6

# aparecen lo más lejos posible de ustedes
func _spot(cands: Array) -> Vector3:
	var ps: Array = main.jugadores().map(func(o): return o.global_position)
	var best: Array = cands[0]
	var bd := -1.0
	for c in cands:
		var d: float = ps.map(func(p): return Vector2(p.x - c[0], p.z - c[1]).length()).min()
		if d > bd:
			bd = d
			best = c
	return Vector3(best[0], 0.05, best[1])

func trigger() -> void:
	if started or main.freed >= 4:
		return
	started = true
	writer = main.spawn_enemy("escritor", _spot([[AX + 24.0, 15.5], [AX + 26.0, 16.0], [AX + 8.0, 15.0]]))
	leader = main.spawn_enemy("lider", _spot([[AX + 12.0, 6.0], [AX + 5.0, 8.0], [AX + 22.0, 9.0]]))
	if not main.story.revealed.has("ult"):
		main.story.revealed.append("ult")
		main.hud.toast("NUEVA MISIÓN", main.story.title_of("ult"))
	note_t = 0.6

## Al seguir una partida guardada: los que seguían en pie esperan de nuevo arriba.
func vuelve() -> void:
	if not started or left:
		return
	if not writer_dead:
		writer = main.spawn_enemy("escritor", Vector3(AX + 24.0, 0.05, 15.5))
	if not leader_dead:
		leader = main.spawn_enemy("lider", Vector3(AX + 12.0, 0.05, 6.0))

func on_death(e: Node) -> void:
	if e.kind == "escritor":
		writer_dead = true
		main.progress.unlock("escritor")
		if _alive(leader):
			main.frases.di("Gaspar Kerrol: \"¡Kimey Pinto! No... no, no, no.\"", 6.0, leader.model)
	elif e.kind == "lider":
		leader_dead = true
		main.progress.unlock("lider")
		main.frases.di("Gaspar Kerrol: \"Al menos... nosotros morimos con nombre.\"", 6.0, e.model)

func _alive(b: Variant) -> bool:
	return b != null and is_instance_valid(b) and not b.dead and not b.gone

# con 4 o más humanos liberados ya no hay pelea
func _leave() -> void:
	var any := false
	for b in [writer, leader]:
		if _alive(b):
			main.quita(b)
			any = true
	if any:
		se_van()

func se_van() -> void:
	left = true
	main.hazards.clear()
	main.hud.say("Gaspar Kerrol y Kimey Pinto ven a los humanos que liberaste. Bajan las armas y se pierden por el techo: esta pelea ya no es tuya.", 7.0)

func _free_to_show() -> bool:
	return not main.player.dead and not main.won and not main.cine.active and not main.hud.note_open \
		and not main.menus.is_open() and not main.minigame.active

func _process(delta: float) -> void:
	if not main.cine.active:
		check_t -= delta
		if check_t <= 0.0 and main.manda():
			check_t = 1.0
			_check()
			if started and main.freed >= 4:
				_leave()
		if started and main.manda():
			if main.jugadores().any(func(o): return o.global_position.x > 115.0) or (_alive(writer) and writer.alert) or (_alive(leader) and leader.alert):
				seen = true
		if note_t > 0.0:
			note_t -= delta
			if note_t <= 0.0:
				if _free_to_show():
					main.suena("tension")
					main.hud.show_note("Una hoja clavada con un cuchillo", NOTE, "rebelde", "b2")
					main.lee("b2")
				else:
					note_t = 0.5
		elif started and not cine_done and main.manda() and _free_to_show() and (_alive(writer) or _alive(leader)):
			var ve: Array = main.jugadores().filter(func(o): return not o.dead and o.global_position.x > 115.0)
			if not ve.is_empty():
				cine_done = true
				main.escena("jefes")
	_bars()

func _bars() -> void:
	bars_ui.visible = main.hud.visible and not main.cine.active and not main.player.dead and not main.won and not main.hud.note_open
	var p: Vector3 = main.player.global_position
	var list: Array = [main.boss, writer, leader]
	var y: float = 96.0 if main.touch_on else 54.0         # en el celular, debajo de las monedas, las cuentas y las misiones
	for i in range(rows.size()):
		var b: Variant = list[i]
		var r: Ui.Jefe = rows[i]
		r.visible = _alive(b) and b.visible and b.alert and absf(b.global_position.x - p.x) + absf(b.global_position.z - p.z) < 22.0
		if not r.visible:
			continue
		r.offset_left = -r.size.x / 2.0
		r.offset_right = r.size.x / 2.0
		r.offset_top = y
		r.offset_bottom = y + 62.0
		y += 66.0
		var name_: String = b.NAMES[b.kind]
		var v: float = b.hp
		if b.kind == "escritor":
			var n: int = b.pages_left()
			name_ += "  ·  PÁGINAS: %d" % n if n > 0 else "  ·  ¡FURIOSO!"
			if not b.vuln:
				v = b.shown_hp
		elif b.rage:
			name_ += "  ·  ¡FURIOSO!"
		r.poner(name_.to_upper(), v / maxf(0.001, b.max_hp), get_process_delta_time())

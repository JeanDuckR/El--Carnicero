extends CanvasLayer
## Progreso entre partidas: logros, contadores y notas leídas. Mismo formato que el juego JS
## (cuenta22.js y logros22.js), así que sirve con las mismas cuentas y códigos de respaldo.

signal changed

var main: Node
var path: String = "user://progreso.json"
var d: Dictionary = {}
var queue: Array = []
var panel: PanelContainer = null
var panel_t: float = 0.0
var badge: HBoxContainer

func setup(m: Node, file: String) -> void:
	main = m
	path = file
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	d = norm({})
	if FileAccess.file_exists(path):
		var j = JSON.parse_string(FileAccess.get_file_as_string(path))
		if j is Dictionary:
			d = norm(j)
			d["nuevo"] = 1 if j.get("nuevo") else 0
	badge = Ui.fila(self, 6)
	Ui.ver_icono(badge, "ojo", 24, Color(1.0, 0.45, 0.72))
	Ui.contorno(Ui.texto(badge, "PAJERO", 16, Color(1.0, 0.36, 0.67), "titulo"), 4)
	badge.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	badge.offset_left = 152.0 if not main.touch_on else 12.0      # al lado de las monedas
	badge.offset_top = -118.0 if not main.touch_on else -30.0
	_badge()

func _badge() -> void:
	badge.visible = pj_on()

# ---------------------------------------------------------------- paquete
static func _flags(o) -> Dictionary:
	var r := {}
	if o is Dictionary:
		for k in o:
			if o[k]:
				r[str(k)] = 1
	return r

static func norm(b) -> Dictionary:
	var src: Dictionary = b if b is Dictionary else {}
	var l: Dictionary = src.get("logros") if src.get("logros") is Dictionary else {}
	var st: Dictionary = l.get("st") if l.get("st") is Dictionary else {}
	var u := {}
	if l.get("u") is Dictionary:
		for k in l.u:
			if (l.u[k] is float or l.u[k] is int) and l.u[k] > 0:
				u[str(k)] = int(l.u[k])
	return {"v": 1, "era": maxi(0, int(src.get("era", 0))), "t": maxi(0, int(src.get("t", 0))),
		"logros": {"u": u, "st": {"muertes": maxi(0, int(st.get("muertes", 0))), "mg": maxi(0, int(st.get("mg", 0))), "armas": _flags(st.get("armas"))},
			"pj": 1 if l.get("pj") else 0, "tg": 1 if l.get("tg") else 0, "pjOn": 1 if l.get("pjOn") else 0},
		"notas": _flags(src.get("notas"))}

# unión de dos paquetes: gana la era más alta; en la misma era se suma todo
static func merge(a, b) -> Dictionary:
	if not (a is Dictionary):
		return norm(b)
	if not (b is Dictionary):
		return norm(a)
	var x: Dictionary = norm(a)
	var y: Dictionary = norm(b)
	if x.era != y.era:
		return x if x.era > y.era else y
	var o: Dictionary = x.duplicate(true)
	o.t = maxi(x.t, y.t)
	var L: Dictionary = o.logros
	for id in y.logros.u:
		if not L.u.has(id) or y.logros.u[id] < L.u[id]:
			L.u[id] = y.logros.u[id]
	L.st.armas.merge(y.logros.st.armas)
	o.notas.merge(y.notas)
	L.pj = 1 if x.logros.pj or y.logros.pj else 0
	L.tg = 1 if x.logros.tg or y.logros.tg else 0
	L.st.muertes = maxi(x.logros.st.muertes, y.logros.st.muertes)
	L.st.mg = maxi(x.logros.st.mg, y.logros.st.mg)
	if x.t == y.t:
		L.pjOn = 1 if x.logros.pjOn or y.logros.pjOn else 0
	else:
		L.pjOn = x.logros.pjOn if x.t > y.t else y.logros.pjOn
	return o

static func same(a, b) -> bool:
	return JSON.stringify(norm(a), "", true) == JSON.stringify(norm(b), "", true)

func blob() -> Dictionary:
	return norm(d)

# deja el paquete unido en el aparato; true si cambió algo
func apply(m: Dictionary) -> bool:
	if same(d, m):
		return false
	var nuevo: int = d.get("nuevo", 0)
	d = norm(m)
	d["nuevo"] = nuevo
	_write()
	_badge()
	changed.emit()
	return true

func _write() -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(d))

# guardar un cambio hecho aquí (y pedir que se suba a la cuenta)
func save(secs: float = 8.0) -> void:
	d.t = int(Time.get_unix_time_from_system() * 1000.0)
	_write()
	_badge()
	changed.emit()
	if main.account != null:
		main.account.soon(secs)

# ---------------------------------------------------------------- código de respaldo
static func _hash(s: String) -> String:
	var h: int = 2166136261
	for c in s.to_utf8_buffer():
		h = ((h ^ c) * 16777619) & 0xFFFFFFFF
	return "%08x" % h

func code() -> String:
	var j: String = Marshalls.utf8_to_base64(JSON.stringify(blob()))
	return "CARN1-%s-%s" % [j, _hash(j)]

static func decode(t: String):
	var s: String = t.replace(" ", "").replace("\n", "").replace("\r", "").replace("\t", "")
	var re := RegEx.create_from_string("^CARN1-([A-Za-z0-9+/=]+)-([0-9a-f]{8})$")
	var m := re.search(s)
	if m == null or _hash(m.get_string(1)) != m.get_string(2):
		return null
	var j = JSON.parse_string(Marshalls.base64_to_utf8(m.get_string(1)))
	return j if j is Dictionary else null

# ---------------------------------------------------------------- logros
func weapons_for_sale() -> Array:
	var r: Array = []
	for it in main.W.shopi:
		if main.W.pw.has(it.k):
			r.append(it.k)
	return r

func list() -> Array:
	var L: Array = []
	var fin := [["fuga", "La fuga", "🚪", "Escapa sin liberar a 4 humanos y sin matarlos a todos"], ["rev", "La revolución", "✊", "Libera a 4 o más humanos y escapa con ellos"], ["car", "El carnicero", "🔪", "Mata a los humanos y a sus líderes antes de escapar"]]
	for i in range(fin.size()):
		var f: Array = fin[i]
		var visto: bool = ["facil", "normal", "dificil", "pesadilla"].any(func(q): return has("fin_%s_%s" % [f[0], q]))
		for k in ["facil", "normal", "dificil", "pesadilla"]:
			var dn: String = main.W.dif[k].n
			L.append({"id": "fin_%s_%s" % [f[0], k], "n": "%s · %s" % [f[1], dn], "ic": f[2], "d": "%s (dificultad %s)." % [f[3], dn], "g": "Finales"})
			if not visto:                          # quien ya vio ese final sabe de qué se trata: en las otras dificultades se lo dice
				L[-1]["tapado"] = "Final %d de 3 · %s" % [i + 1, dn]
				L[-1]["pista"] = "La historia puede terminar de varias formas. Encuentra esta en %s." % dn
	L.append({"id": "playa", "n": "Vacaciones", "ic": "🏖", "d": "Escapa sin liberar a nadie y llega a la playa.", "g": "Finales", "pista": "Hay un final después de un final."})
	L.append({"id": "notas", "n": "Archivista", "ic": "📜", "d": "Lee todas las notas de la fábrica (se suman entre partidas).", "g": "Exploración", "pr": [mini(main.W.notes.size(), d.notas.size()), main.W.notes.size()]})
	L.append({"id": "speed", "n": "Speedrun", "ic": "⏱", "d": "Termina el juego en menos de 12 minutos de juego.", "g": "Desafíos"})
	L.append({"id": "manos", "n": "Manos limpias", "ic": "🕊", "d": "Escapa sin matar a ningún humano (los jefes y los trajeados no cuentan).", "g": "Desafíos"})
	L.append({"id": "libre", "n": "Libertador", "ic": "🔓", "d": "Libera a todos los prisioneros en una sola partida.", "g": "Desafíos"})
	L.append({"id": "coop", "n": "Somos dos", "ic": "👥", "d": "Termina el juego en cooperativo.", "g": "Desafíos"})
	L.append({"id": "capataz", "n": "Fin del turno", "ic": "🐗", "d": "Derrota al capataz.", "g": "Jefes", "pista": "Alguien manda en esta fábrica."})
	L.append({"id": "escritor", "n": "Fin del diario", "ic": "📖", "d": "Rompe todas las páginas del escritor y derrótalo.", "g": "Jefes", "pista": "No todo lo que hiciste quedó sin anotar."})
	L.append({"id": "lider", "n": "Sin nombre", "ic": "💀", "d": "Derrota a Gaspar Kerrol, el líder humano.", "g": "Jefes", "pista": "Hay quien espera para cobrarte lo que hiciste."})
	var w: Array = weapons_for_sale()
	L.append({"id": "arsenal", "n": "Arsenal", "ic": "🗡", "d": "Compra todas las armas de la tienda (se suman entre partidas).", "g": "Colección", "pr": [w.filter(func(k): return d.logros.st.armas.has(k)).size(), w.size()]})
	L.append({"id": "mini", "n": "Manos firmes", "ic": "🔧", "d": "Completa 15 minijuegos.", "g": "Colección", "pr": [mini(15, d.logros.st.mg), 15]})
	L.append({"id": "muertes", "n": "Plato del día", "ic": "🍖", "d": "Muere 10 veces.", "g": "Colección", "pr": [mini(10, d.logros.st.muertes), 10]})
	L.append({"id": "cuadro", "n": "No debiste mirar", "ic": "🖼", "d": "Mira fijamente un cuadro grotesco hasta que te mire de vuelta.", "g": "Secretos", "sec": true})
	L.append({"id": "pajero", "n": "Eres un pajero", "ic": "🫣", "d": "Quédate 5 minutos mirando a las monas chinas.", "g": "Secretos", "sec": true, "keep": true})
	L.append({"id": "tryhard", "n": "Eres un pajero y un tryhard", "ic": "👑", "d": "Termina el juego en Pesadilla con el modo pajero puesto.", "g": "Secretos", "sec": true, "keep": true})
	return L

static func icon_of(a: Dictionary) -> String:
	return Ui.EMOJI.get(String(a.ic).trim_suffix("\uFE0F"), "trofeo")

func _find(id: String) -> Dictionary:
	for a in list():
		if a.id == id:
			return a
	return {}

func has(id: String) -> bool:
	return d.logros.u.has(id)

func unlock(id: String) -> bool:
	if has(id):
		return false
	var a: Dictionary = _find(id)
	if a.is_empty():
		return false
	d.logros.u[id] = int(Time.get_unix_time_from_system() * 1000.0)
	save()
	toast(a)
	_check_pj()
	return true

## Terminar el juego en Pesadilla (con cualquier final) quita el modo pajero. Los logros ganados se quedan. El castigo borró los de antes,
## así que si hay un final en Pesadilla se ganó con el modo puesto. La "era" nueva hace que la cuenta no lo vuelva a prender.
func _check_pj() -> void:
	if not d.logros.pj or not ["fuga", "rev", "car"].any(func(f): return has("fin_%s_pesadilla" % f)):
		return
	d.logros.u["tryhard"] = int(Time.get_unix_time_from_system() * 1000.0)
	d.era += 1
	d.logros.pj = 0
	d.logros.tg = 1
	d.logros.pjOn = 0
	save(2.0)
	toast(_find("tryhard"), "Se apagó el modo pajero. Desde Logros puedes activarlo o desactivarlo.")

# borra el progreso; deja los 2 logros del modo pajero. La "era" nueva gana a lo que haya en la cuenta.
func _wipe() -> void:
	var u := {}
	for k in ["pajero", "tryhard"]:
		if d.logros.u.has(k):
			u[k] = d.logros.u[k]
	d.logros.u = u
	d.logros.st = {"muertes": 0, "mg": 0, "armas": {}}
	d.notas = {}
	d.era += 1

# el susto de los carteles: borra todo y activa el modo pajero
func secret_punish() -> void:
	_wipe()
	if not d.logros.u.has("pajero"):
		d.logros.u["pajero"] = int(Time.get_unix_time_from_system() * 1000.0)
	d.logros.pj = 1
	d["nuevo"] = 1
	save(2.0)

# aviso pendiente del castigo, al volver al menú
func greet() -> void:
	if d.get("nuevo", 0):
		d["nuevo"] = 0
		_write()
		toast(_find("pajero"), "Perdiste todo tu progreso. Ahora tienes la etiqueta \"PAJERO\" y más dificultad. Termina el juego en Pesadilla para quitártela.")
	_check_pj()                            # quien ya lo había terminado antes de que bastara con eso

func pj_on() -> bool:
	return bool(d.logros.pj) or (bool(d.logros.tg) and bool(d.logros.pjOn))

func toggle_pj() -> void:
	if d.logros.tg and not d.logros.pj:
		d.logros.pjOn = 0 if d.logros.pjOn else 1
		save()

# ---------------------------------------------------------------- contadores
func add_death() -> void:
	d.logros.st.muertes += 1
	save()
	if d.logros.st.muertes >= 10:
		unlock("muertes")

func add_weapon(k: String) -> void:
	if not (k in weapons_for_sale()) or d.logros.st.armas.has(k):
		return
	d.logros.st.armas[k] = 1
	save()
	if weapons_for_sale().all(func(w): return d.logros.st.armas.has(w)):
		unlock("arsenal")

func add_minigame() -> void:
	d.logros.st.mg += 1
	save()
	if d.logros.st.mg >= 15:
		unlock("mini")

func read_note(i: int) -> void:
	if not d.notas.has(str(i)):
		d.notas[str(i)] = 1
		save()
	if d.notas.size() >= main.W.notes.size():
		unlock("notas")

# ---------------------------------------------------------------- aviso en pantalla
func toast(a: Dictionary, extra: String = "") -> void:
	if a.is_empty():
		return
	queue.append([a, extra])

func _show_next() -> void:
	var item: Array = queue.pop_front()
	var a: Dictionary = item[0]
	var sec: bool = a.get("sec", false)
	panel = Ui.panel(self, Ui.placa())
	panel.custom_minimum_size = Vector2(500, 0)
	var h: HBoxContainer = Ui.fila(panel, 18)
	var marco: PanelContainer = Ui.panel(h, Ui.caja("placa_chica", Vector2(14, 14), Vector2(6, 6), Color(1.0, 0.82, 0.45) if sec else Color.WHITE))
	marco.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	Ui.ver_icono(marco, icon_of(a), 60)
	var v: VBoxContainer = Ui.pila(h, 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Ui.texto(v, "LOGRO SECRETO" if sec else "LOGRO DESBLOQUEADO", 14, Ui.ORO if sec else Ui.ROJO, "fuerte")
	Ui.texto(v, a.n, 25, Ui.HUESO, "titulo")
	var l: Label = Ui.texto(v, item[1] if item[1] != "" else a.d, 15, Ui.APAGADO)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(340, 0)
	panel.reset_size()
	var vw: float = get_viewport().get_visible_rect().size.x
	panel.position = Vector2((vw - panel.size.x) / 2.0, -panel.size.y - 20.0)
	create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(panel, "position:y", 10.0, 0.45)
	panel_t = 7.0 if a.get("keep", false) else 4.3
	var s := AudioStreamPlayer.new()
	s.stream = Synth.chime([58, 57, 56, 55] if a.id == "pajero" else ([62, 69, 74, 78, 81] if sec else [67, 71, 74, 79]), 0.42 if a.id == "pajero" else 0.085, a.id == "pajero")
	s.volume_db = -6.0
	s.bus = "Efectos"
	s.finished.connect(s.queue_free)
	add_child(s)
	s.play()

func _process(delta: float) -> void:
	if panel != null:
		panel_t -= delta
		if panel_t <= 0.0:
			panel.queue_free()
			panel = null
	elif not queue.is_empty() and not main.minigame.active and not main.cine.active:      # sin tapar las escenas ni las instrucciones
		_show_next()

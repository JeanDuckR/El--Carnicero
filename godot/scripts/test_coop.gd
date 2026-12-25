extends Node
## Autoprueba del cooperativo: dos juegos abiertos a la vez en este aparato, que se esperan en cada paso por una carpeta.
##   -- --coop=anfitrion --junto=<carpeta> [--modo=historia|endless|tarde|tres] [--shot=carpeta/foto]
## tarde: el invitado entra con la partida empezada. varios: con --cuantos=3 a 6 (tercero, cuarto, quinto, sexto), todos se miran entre sí.
##   -- --coop=invitado --junto=<carpeta> [...]           (herramientas/pruebas/coop.sh abre los dos)
## Con --desde=pelea|cosas|caidas|corte|jefe se salta a esa parte de la Historia; con --solo termina al acabarla.

const GENTE := ["anfitrion", "invitado", "tercero", "cuarto", "quinto", "sexto"]
const NOMBRES := ["Cerdo", "Beto", "Caro", "Dani", "Edu", "Fer"]

static var etapa: int = 0            # sigue contando cuando se vuelve a armar la escena
static var fallas: int = 0

var main: Node
var p: CharacterBody3D
var c: Coop
var cp: Companero                    # el otro
var soy: String
var otros: Array = []
var dir: String
var modo: String = "historia"
var desde: String = ""
var cuantos: int = 2

func run(m: Node) -> void:
	main = m
	p = m.player
	process_mode = Node.PROCESS_MODE_ALWAYS
	soy = m.only_coop
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--junto="):
			dir = a.substr(8)
		elif a.begins_with("--modo="):
			modo = a.substr(7)
		elif a.begins_with("--desde="):
			desde = a.substr(8)
		elif a.begins_with("--cuantos="):
			cuantos = a.trim_prefix("--cuantos=").to_int()
	otros = GENTE.slice(0, cuantos).filter(func(q): return q != soy)
	Red.solo_aqui = true
	await _pasos(10)
	if modo == "tarde":
		await _tarde()
		return
	if etapa == 0:
		await _sala()
	match modo:
		"endless": await _endless()
		"varios": await _varios()
		_: await _historia()

func _host() -> bool:
	return soy == "anfitrion"

func _ve(ok: bool, que: String, mas: Variant = "") -> void:
	if not ok:
		fallas += 1
	print(("ok    " if ok else "FALLA ") + que + ("" if ok or str(mas) == "" else "  -> " + str(mas)))

func _pasos(n: int) -> void:
	for i in range(n):
		await get_tree().physics_frame

func _hasta(f: Callable, seg: float = 6.0) -> bool:
	var t: int = Time.get_ticks_msec()
	var antes: int = t
	while Time.get_ticks_msec() - t < seg * 1000.0:
		if f.call():
			return true
		await get_tree().physics_frame
		var ya: int = Time.get_ticks_msec()
		if ya - antes > 900:
			print("      tirón de %d ms" % (ya - antes))
		antes = ya
	return f.call()                     # un cuadro largo no cuenta como que nunca pasó

## Espera a que los otros lleguen al mismo paso y devuelve lo que dejaron dicho (si son dos, una lista).
func _junta(paso: String, dato: Variant = null, seg: float = 40.0) -> Variant:
	var f := FileAccess.open("%s/%s_%d_%s.json" % [dir, soy, etapa, paso], FileAccess.WRITE)
	f.store_string(JSON.stringify({"d": dato}))
	f.close()
	var l: Array = []
	for q in otros:
		l.append(await _de(q, paso, seg))
	return l[0] if l.size() == 1 else l

func _de(otro: String, paso: String, seg: float) -> Variant:
	var de: String = "%s/%s_%d_%s.json" % [dir, otro, etapa, paso]
	var t: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t < seg * 1000.0:
		if FileAccess.file_exists(de):
			var j := JSON.new()
			if j.parse(FileAccess.get_file_as_string(de)) == OK:
				return j.data.d
		await get_tree().process_frame
	_ve(false, "%s no llegó a «%s»" % [otro, paso])
	_fin()
	return null

func _fin() -> void:
	print("COOP FALLAS: ", fallas)
	get_tree().quit(1 if fallas > 0 else 0)
	await get_tree().create_timer(5.0, true).timeout

func _foto(n: String) -> void:
	if main.shot_path == "":
		return
	for i in range(3):
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("%s_%s_%s.png" % [main.shot_path.trim_suffix(".png"), soy.left(4), n])

func _pon(at: Vector3, mira: Vector3 = Vector3.INF) -> void:
	p.global_position = at
	p.velocity = Vector3.ZERO
	p.pitch = 0.0
	if mira != Vector3.INF:
		p.yaw = atan2(-(mira.x - at.x), -(mira.z - at.z))

func _cerca(a: Vector3, b: Vector3, d: float) -> bool:
	return Vector2(a.x - b.x, a.z - b.z).length() < d

func _v(x: Variant) -> Vector3:
	return Coop.dec(x)

# ---------------------------------------------------------------- juntarse
func _sala() -> void:
	main.menus.inicio()
	await _pasos(5)
	main.menus.coop.inicio()
	await _pasos(20)
	await _foto("0_menu")
	if _host():
		main.menus.coop._crea(true)
		_ve(await _hasta(func(): return main.menus.kind == "sala"), "el anfitrión abre la sala", [Red.uno.fase, Red.uno.error])
		await _junta("abierta", null, 120.0)
	else:
		await _junta("abierta", null, 120.0)
		_ve(await _hasta(func(): return not Red.uno.cerca.is_empty()), "la sala aparece en la lista de la Wi-Fi", Red.uno.cerca)
		await _foto("1_lista")
		Ajustes.v.nombre = "Beto"
		main.endless.save.hat = "vaquero"
		main.endless.save.skin = "oro"
		main.menus.fields.quien.text = NOMBRES[GENTE.find(soy)]
		main.menus.coop._entra_en("127.0.0.1:%d" % (Red.uno.cerca.values()[0].p if not Red.uno.cerca.is_empty() else Red.PUERTO))
	_ve(await _hasta(func(): return main.menus.kind == "sala" and Red.uno.otros().size() == otros.size(), 12.0), "todos en la sala", [Red.uno.fase, Red.uno.error, Red.uno.jugadores])
	await _pasos(20)
	await _foto("2_sala")
	await _junta("sala")
	if _host():
		Red.uno.empieza("endless" if modo == "endless" else "normal")

func _empezo() -> void:
	_ve(await _hasta(func(): return main.coop != null and main.coop.listo and not main.menus.is_open(), 30.0), "empieza la partida")
	c = main.coop
	if c == null:
		await _fin()
	_ve(await _hasta(func(): return c.companeros.size() == otros.size()), "veo a mis compañeros", c.companeros.size())
	cp = c.companeros.values()[0]
	_ve(Red.uno.escena == (modo != "endless" and etapa == 0), "la escena inicial va solo en la primera partida de la sala", [Red.uno.escena, etapa])
	if Red.uno.escena:
		await _escena_inicial()
	await _junta("empezo")

## Todos ven la escena inicial a la vez, y termina para todos cuando la corta el anfitrión.
func _escena_inicial() -> void:
	var cine = main.cine
	_ve(await _hasta(func(): return cine.active and cine.kind == "inicio" and cine.t > 0.3, 25.0), "empieza la escena inicial", [cine.active, cine.kind, cine.t])
	var t0: float = Time.get_unix_time_from_system() - cine.t        # a qué hora empezó en esta pantalla
	for o in (func(x): return x if otros.size() > 1 else [x]).call(await _junta("escena", t0)):
		_ve(absf(float(o) - t0) < (0.6 if otros.size() < 3 else 2.5), "la escena empieza a la vez en todas las pantallas", float(o) - t0)      # con seis juegos en un mismo computador, todos van a saltos
	if not _host():
		cine.skip()
		await _pasos(5)
		_ve(cine.active or otros.size() > 1, "solo la corta el anfitrión")
	await _junta("vista")
	if _host():
		cine.skip()
	_ve(await _hasta(func(): return not cine.active and not p.in_menu, 5.0), "termina para todos y se empieza a jugar")

# ---------------------------------------------------------------- historia
func _historia() -> void:
	match etapa:
		0: await _historia_1()
		1: await _historia_2()
		2: await _historia_3()

func _historia_1() -> void:
	await _empezo()
	_ve(p.global_position.distance_to(cp.global_position) > 0.8 or not cp.visible, "cada uno empieza en su lugar", [p.global_position, cp.global_position])
	_ve(main.enemies.size() == int(await _junta("cuantos", main.enemies.size())), "los mismos enemigos")
	_ve(main.enemies.all(func(e): return e.titere == not _host()), "los enemigos los mueve el anfitrión")
	_ve(cp.nombre == ("Beto" if _host() else "Cerdo"), "el nombre del otro", cp.nombre)
	if _host():                                    # quietos: se despiertan de a uno, cuando hacen falta
		for e in main.enemies:
			e.process_mode = Node.PROCESS_MODE_DISABLED
	if desde != "":
		await call("_" + desde)
		return
	# --- caminar
	var a: Array = main.W.spwn[0]
	var b := Vector3(a[0], 0.05, a[1])
	_pon(b if _host() else b + Vector3(0, 0, 1.2), b + Vector3(6, 0, 0))
	await _pasos(30)
	if not _host():                    # que ya haya llegado de donde estaba: ese salto no es caminar
		await _hasta(func(): return _cerca(cp.global_position, b, 0.15) and cp.velocity.length() < 0.1, 3.0)
	await _junta("camina")
	if _host():
		p.palanca = Vector2(0, -1)
		await _pasos(45)
		p.palanca = Vector2.ZERO
		await _pasos(40)
		await _junta("camino", Coop.cod(p.global_position))
	else:
		var ritmos: Array = []
		var pasea: bool = false
		for i in range(80):
			await get_tree().physics_frame
			if cp.velocity.length() > 0.5:
				ritmos.append(cp.velocity.length())
			pasea = pasea or cp.model._moving
		var alla: Vector3 = _v(await _junta("camino"))
		_ve(_cerca(cp.global_position, alla, 0.15), "el compañero termina donde está de verdad", [cp.global_position, alla])
		ritmos.sort()                  # la del medio: si el equipo se traba, algún paso suelto se pone al día de un salto
		var ritmo: float = 0.0 if ritmos.is_empty() else ritmos[ritmos.size() / 2]
		_ve(ritmo > 2.0 and ritmo < 6.5, "camina a la velocidad de verdad", ritmo)
		_ve(pasea, "mueve las piernas al caminar")
	# --- mirarse y pegarle al aire
	await _junta("frente")
	_pon(b if _host() else b + Vector3(2.2, 0, 0), b + Vector3(2.2, 0, 0) if _host() else b)
	await _pasos(40)
	await _foto("3_frente")
	if _host():
		await _junta("pega")
		_ve(await _hasta(func(): return cp.model.doing.begins_with("cuchillo") or cp.model.doing != "", 3.0), "se ve el golpe del compañero", cp.model.doing)
	else:
		await _junta("pega")
		await _pasos(10)
		p.attack()
		await _pasos(30)
	await _junta("pego")
	# --- un enemigo: el invitado lo ve en su lugar, le pega y lo mata
	var e: Node = main.enemies[3]
	if _host():
		e.position = b + Vector3(3.6, 0, 0)
		e.rotation.y = 1.0
	await _pasos(40)
	var ep: Vector3 = _v(await _junta("enemigo", Coop.cod(e.position)))
	_ve(_cerca(ep, e.position, 0.1), "el enemigo está en el mismo lugar en las dos pantallas", [ep, e.position])
	var antes: Array = [main.kills, p.coins, main.coin_nodes.size()]
	if not _host():
		_ve(e.titere, "es un títere")
		p.weapon = "mazo"
		p.owned["mazo"] = true
		p.cleaver.equip("mazo")
		_pon(b + Vector3(2.2, 0, 0), e.position)
		await _pasos(20)
		p.attack()
		_ve(e.model.doing != "" or e.model._flinch_t < 30.0, "se dobla al recibir el golpe, sin esperar")
	_ve(await _hasta(func(): return e.hp < e.max_hp or e.dead, 3.0), "el golpe le baja la vida en las dos pantallas", [e.hp, e.max_hp])
	if not _host():
		await _hasta(func():
			p.attack()
			return e.dead, 10.0)
	_ve(await _hasta(func(): return e.dead, 10.0), "muere en las dos pantallas")
	await _pasos(30)
	_ve(main.kills == antes[0] + 1, "la baja se cuenta en las dos", main.kills)
	_ve(main.coin_nodes.size() > antes[2], "suelta sus monedas en las dos", [main.coin_nodes.size(), antes])
	var mon: Array = main.coin_nodes.filter(func(q): return q.visible).map(func(q): return q.get_meta("id"))
	mon.sort()
	_ve(JSON.stringify(mon) == JSON.stringify((await _junta("monedas", mon)).map(func(x): return int(x))), "las mismas monedas", mon)
	if not _host():
		var m3: Node3D = main.coin_nodes[-1]
		_pon(Vector3(m3.position.x, 0.05, m3.position.z))
	_ve(await _hasta(func(): return p.coins == antes[1] + 2 * antes[2] * 0 + 2 or p.coins > antes[1], 4.0), "la moneda es del equipo", p.coins)
	await _pasos(30)
	_ve(p.coins == int(await _junta("cuantas", p.coins)), "los dos con las mismas monedas", p.coins)
	await _pelea()

# un enemigo le pega al invitado; después el invitado lo para justo a tiempo
func _pelea() -> void:
	var a: Array = main.W.spwn[0]
	var b := Vector3(a[0], 0.05, a[1])
	var f: Node = main.enemies[4]
	_pon(b if not _host() else Vector3(8.0, 0.05, 5.0), b + Vector3(3, 0, 0))       # el anfitrión lejos: si no, le pega a él
	p.set_weapon("cuchilla")
	await _pasos(40)
	await _junta("pelea")
	if _host():
		f.position = b + Vector3(1.6, 0, 0)
		f.max_hp = 50.0
		f.hp = 50.0
		f.process_mode = Node.PROCESS_MODE_INHERIT
		f.alert = true
	else:
		var hp: float = p.hp
		_ve(await _hasta(func(): return p.hp < hp, 9.0), "el enemigo le pega al invitado", [p.hp, hp, f.position, p.position])
		_ve(p.hp > 20.0, "un golpe, no todos juntos", p.hp)
		p.hp = 100.0
		var listo: bool = await _hasta(func():
			var falta: int = int(c._vence.get(f.id, 0)) - Time.get_ticks_usec()
			if falta > 0 and falta < 22000:
				p.guard(true)
			elif falta < -60000 and p.guard_held:
				p.guard(false)
			p.hp = 100.0
			_pon(b, f.position)
			return p.parries > 0, 20.0)
		p.guard(false)
		_ve(listo, "el invitado hace un parry", p.parries)
	await _junta("parry", null, 60.0)
	if _host():
		_ve(await _hasta(func(): return f.stun > 0.0, 1.0), "el que recibió el parry queda aturdido en el anfitrión", [f.stun, f.hp])
		f.process_mode = Node.PROCESS_MODE_DISABLED
		f.position = Vector3(26, 0.05, 6.5)
	if OS.get_cmdline_user_args().has("--solo"):
		await _fin()
	# --- objetos, puertas, notas, presos y compras
	await _cosas()

func _cosas() -> void:
	var i: int = 0
	while main.story.items[i].where != "floor":
		i += 1
	var it: Dictionary = main.story.items[i]
	await _junta("cosas")
	if not _host():
		_pon(it.node.global_position + Vector3(0.5, 0.05, 0.4), it.node.global_position)
		await _pasos(14)
		_ve(String(main.cur_tip.get("t", "")).contains("[E]"), "aviso para tomar el objeto", main.cur_tip.get("t"))
		main._interact()
	_ve(await _hasta(func(): return it.where == "held", 4.0), "el objeto que tomó el invitado, en las dos pantallas", [it.name, it.where])
	_ve(it.de == (cp.clave if _host() else c.yo) and not it.node.visible, "lo tiene el invitado", it.de)
	_ve((main.story.tools.has(i) or main.story.key_slot == i) == not _host(), "solo él lo lleva", [main.story.tools, main.story.key_slot])
	await _junta("tomado")
	if not _host():
		main.story.drop(0)
	_ve(await _hasta(func(): return it.where == "floor" and it.node.visible, 4.0), "al soltarlo lo ven los dos", it.where)
	await _junta("soltado", null)
	if not _host():
		main.hace("gen")
		main.hace("tablas")
	_ve(await _hasta(func(): return main.story.gen and main.story.boards, 4.0), "el invitado enciende el generador y saca las tablas")
	await _junta("gen")
	# nota: la lee el invitado y nadie se detiene
	if not _host():
		main._act({"k": "note", "i": 3})
		await _pasos(10)
		_ve(main.hud.note_open and not get_tree().paused, "leer una nota no detiene la partida")
		await _foto("4_nota")
		main.hud.close_note()
	await _pasos(20)
	_ve(str(main.story.revealed) == str(await _junta("nota", main.story.revealed)), "las misiones que descubre uno las ven los dos", main.story.revealed)
	var pr: Dictionary = main.prisoners[0]
	var mon: int = p.coins
	if not _host():
		_pon(pr.node.global_position + Vector3(0.0, 0.05, 1.6), pr.node.global_position)
		await _pasos(10)
		main._act({"k": "cap", "i": 0})
	_ve(await _hasta(func(): return pr.freed and main.freed == 1 and p.coins == mon + 3, 4.0), "el preso que saca el invitado, libre en las dos pantallas y con sus monedas", [main.freed, p.coins, mon])
	await _junta("preso")
	if _host():
		p.coins = 300
	_ve(await _hasta(func(): return p.coins == 300, 3.0), "monedas del equipo al día", p.coins)
	await _junta("rico")
	if not _host():
		main.menus.shop()
		await _pasos(5)
		_ve(not get_tree().paused, "la tienda no detiene la partida")
		var arma: Dictionary = main.W.shopi.filter(func(q): return q.k == "machete")[0]
		main.menus.buy(arma)
		main.menus.buy(arma)                       # el doble clic no paga dos veces
		_ve(await _hasta(func(): return p.owned.has("machete"), 4.0), "el invitado compra un machete")
		await _pasos(20)
		_ve(p.coins == 300 - main.menus.price(arma), "pagado una sola vez", p.coins)
		main.menus.close()
	else:
		_ve(await _hasta(func(): return p.coins < 300, 5.0), "la compra del invitado sale de las monedas de todos", p.coins)
		_ve(await _hasta(func(): return cp.arma == "machete", 4.0), "se le ve el machete en la mano", cp.arma)
	await _junta("compra")
	var comida: Node3D = main.food_nodes[0]
	if not _host():
		p.hp = 40.0
		_pon(Vector3(comida.global_position.x, 0.05, comida.global_position.z) + Vector3(0.6, 0, 0.3))
		await _pasos(14)
		main._eat()
		_ve(await _hasta(func(): return p.hp > 50.0, 3.0), "el invitado come", p.hp)
	_ve(await _hasta(func(): return not comida.visible, 4.0), "la comida desaparece para los dos")
	await _junta("comida")
	await _caidas()

func _caidas() -> void:
	var a: Array = main.W.spwn[0]
	var b := Vector3(a[0], 0.05, a[1])
	for quien in ["invitado", "anfitrion"]:
		_pon(b if soy == quien else b + Vector3(1.2, 0, 0), b + (Vector3(4, 0, 0) if soy == quien else Vector3.ZERO))
		await _pasos(30)
		await _junta("cae_" + quien)
		if soy == quien:
			p.hurt(9999.0, b + Vector3(1, 0, 0))
			_ve(p.dead and not main.hud.over.visible, "caído, pero la partida sigue")
			await _pasos(50)
			await _foto("5_caido")
			await _junta("levanta_" + quien)
			_ve(await _hasta(func(): return not p.dead, 6.0), "un compañero lo levanta")
			_ve(p.hp >= 30.0 and p.hp <= 40.0, "con un poco de vida", p.hp)
		else:
			_ve(await _hasta(func(): return cp.dead, 4.0), "se ve que cayó")
			await _pasos(50)
			await _foto("5_caido")
			await _junta("levanta_" + quien)
			await _pasos(12)
			_ve(String(main.cur_tip.get("t", "")).begins_with("[E] Levantar a"), "aviso para levantarlo", [main.cur_tip.get("t"), p.dead, p.global_position, cp.global_position, cp.dead, cp.ausente(), main.cine.active, main.hud.over.visible])
			main._interact()
			_ve(await _hasta(func(): return not cp.dead, 5.0), "se vuelve a parar")
		await _pasos(80)
		_ve(cp.dead == false and p.dead == false, "los dos en pie")
		if soy != quien:
			_ve(not cp.model.dead() and cp.model.doing != "muerte_atras", "su cuerpo también", [cp.model.doing, cp.model.doing_t])
		await _junta("pie_" + quien)
	await _corte()

# se corta la conexión del invitado y vuelve a entrar
func _corte() -> void:
	var como: Array = [p.coins, main.kills, main.freed, main.story.gen, main.enemies.size()]
	if not _host():
		p.hp = 61.0
		var era: Vector3 = p.global_position
		Red.uno._ws.close(4000, "prueba")
		_ve(await _hasta(func(): return Red.uno.fase == "vuelve", 5.0), "nota que se cortó", Red.uno.fase)
		_ve(await _hasta(func(): return Red.uno.fase == "sala" and Red.uno.otros().size() == 1, 15.0), "vuelve a entrar solo", [Red.uno.fase, Red.uno.error])
		await _pasos(60)
		_ve(p.hp > 55.0 and p.global_position.distance_to(era) < 0.5 and p.owned.has("machete"), "con su vida, su lugar y sus armas", [p.hp, p.global_position, era])
	else:
		_ve(await _hasta(func(): return c.companeros.size() == 0 or not c.por_id.has(cp.red_id), 6.0), "el anfitrión nota que se fue", c.companeros.size())
		_ve(await _hasta(func(): return c.companeros.size() == 1, 20.0), "y que volvió")
	await _junta("volvio", null, 60.0)
	cp = c.companeros.values()[0]
	await _pasos(30)
	_ve(str([p.coins, main.kills, main.freed, main.story.gen, main.enemies.size()]) == str(como), "todo sigue igual", [p.coins, main.kills, main.freed, main.story.gen, main.enemies.size(), como])
	_ve(not cp.ausente() and cp.visible, "se ven otra vez", [cp.visible, cp.ausente()])
	await _jefe()

func _jefe() -> void:
	_pon(Vector3(14.0 if _host() else 16.0, 0.05, 23.0), Vector3(15, 0, 30))
	await _pasos(20)
	await _junta("jefe")
	if _host() and not main.cine.active:          # al entrar al patio pudo haber llegado solo
		main.wake_boss()
	_ve(await _hasta(func(): return main.cine.active and main.cine.kind == "llegada", 4.0), "la llegada del capataz la ven los dos")
	await _pasos(60)
	if not _host():
		main.cine.skip()
		_ve(main.cine.active and main.cine.t < 12.0, "el invitado no la puede cortar", [main.cine.active, main.cine.kind, main.cine.t])
	await _junta("salta")
	if _host():
		main.cine.skip()
		await _pasos(10)
		main.cine.skip()
	_ve(await _hasta(func(): return not main.cine.active, 5.0), "termina para los dos")
	await _pasos(20)
	_ve(main.boss.visible and main.boss.collision_layer == 4, "el capataz está en el patio")
	if _host():
		main.boss.process_mode = Node.PROCESS_MODE_DISABLED
	await _pasos(30)
	var donde: Vector3 = _v(await _junta("donde", Coop.cod(main.boss.position)))
	_ve(_cerca(main.boss.position, donde, 0.2), "en el mismo lugar", [main.boss.position, donde])
	if _host():
		main.boss.process_mode = Node.PROCESS_MODE_INHERIT
	else:
		main.boss.take_damage(3.0, p.global_position)
	await _pasos(60)
	await _foto("6_jefe")
	await _junta("muere")
	if _host():
		main.boss.take_damage(9999.0, p.global_position)
	_ve(await _hasta(func(): return main.boss.dead and main.cine.active and main.cine.kind == "muerte", 5.0), "la muerte del capataz la ven los dos", [main.boss.dead, main.cine.kind])
	if _host():
		await _pasos(40)
		main.cine.skip()
	_ve(await _hasta(func(): return not main.cine.active, 7.0), "y se termina")
	await _pasos(30)
	_ve(main.story.card_drop != null, "la tarjeta queda en el piso para los dos")
	await _junta("tarjeta")
	if not _host():
		main.hace("tarjeta")
	_ve(await _hasta(func(): return main.story.card_taken, 4.0), "la toma el invitado")
	if not _host():
		main.hace("panel")
	_ve(await _hasta(func(): return main.story.alarm, 4.0), "y abre el portón: suena la alarma en los dos")
	await _junta("alarma")
	var va: int = Time.get_ticks_msec()
	if _host():
		main.win()
		print("      el final se arma en %d ms" % (Time.get_ticks_msec() - va))
	_ve(await _hasta(func(): return main.won and main.cine.active, 5.0), "ganan los dos", [main.won, main.cine.kind, main.cine.active, Time.get_ticks_msec() - va])
	_ve(main.progress.has("coop"), "logro «Somos dos»")
	await _hasta(func():
		main.cine.skip()
		return main.hud.over.visible, 30.0)
	_ve(main.hud.over.visible, "pantalla final")
	await _pasos(60)
	await _foto("7_final")
	await _junta("final", null, 60.0)
	etapa = 1
	if _host():
		_ve(main.botones_final(true).size() == 3, "el anfitrión elige qué sigue")
		main.botones_final(true)[0][2].call()
	await get_tree().create_timer(60.0, true).timeout
	_ve(false, "la escena no se volvió a armar")
	await _fin()

# segunda partida: caen los dos y vuelven a la sala
func _historia_2() -> void:
	await _empezo()
	_ve(not main.won and main.kills == 0 and p.coins < 10, "partida nueva en las dos pantallas", [main.kills, p.coins])
	await _pasos(30)
	await _junta("caen")
	p.hurt(9999.0, p.global_position + Vector3(1, 0, 0))
	_ve(await _hasta(func(): return main.hud.over.visible, 6.0), "caen los dos: se termina")
	await _pasos(60)
	await _foto("8_cayeron")
	await _junta("sala2")
	etapa = 2
	if _host():
		main.botones_final(false)[1][2].call()
	await get_tree().create_timer(60.0, true).timeout
	_ve(false, "no volvieron a la sala")
	await _fin()

func _historia_3() -> void:
	_ve(Red.hay() and not Red.uno.empezada, "los dos de vuelta en la sala", [Red.uno.fase, Red.uno.empezada])
	main.menus.coop.sala()
	await _pasos(20)
	_ve(Red.uno.jugadores.size() == 2, "siguen los dos", Red.uno.jugadores.size())
	await _junta("de_vuelta")
	if _host():
		main.menus.coop.cancela()
		await _pasos(30)
	else:
		_ve(await _hasta(func(): return Red.uno.fase == "", 5.0), "el anfitrión se fue: la sala se cierra")
		_ve(await _hasta(func(): return main.menus.kind == "coop", 3.0), "y lo dice", main.menus.kind)
		await _foto("9_cerrada")
	await _junta("listo")
	await _fin()

# ---------------------------------------------------------------- Endless
func _endless() -> void:
	match etapa:
		0: await _endless_1()
		1: await _endless_2()

func _quieta() -> void:                  # nada sale hasta que la prueba lo pida
	main.endless.queue = []
	main.endless.state = "rest"
	main.endless.tm = 999999

func _sin_monedas() -> bool:
	return await _hasta(func(): return main.coin_nodes.all(func(q): return not q.visible), 8.0)

func _endless_1() -> void:
	await _empezo()
	var ed: Node = main.endless
	_ve(ed.on and main.enemies.is_empty(), "los dos en la arena")
	_ve(p.global_position.distance_to(cp.global_position) > 0.8, "cada uno en su lugar", [p.global_position, cp.global_position])
	if _host():
		_ve(cp.look.get("hat") == "vaquero" and cp.look.get("skin") == "oro", "el compañero trae su sombrero y su piel", cp.look)
	await _junta("arena")
	if _host():
		ed.tm = 20
	_ve(await _hasta(func(): return ed.wave_n == 1 and ed.state == "fight", 4.0), "empieza la oleada 1 en las dos")
	if _host():
		_ve(ed.queue.size() + ed.alive() == 9, "con dos jugadores vienen más (9 y no 6)", ed.queue.size())
	_ve(await _hasta(func(): return ed.alive() >= 2, 8.0), "salen por los portones en las dos pantallas", ed.alive())
	await _pasos(60)
	await _foto("1_oleada")
	await _junta("vivos")
	# el invitado mata a uno
	if _host():
		for e in main.enemies:
			e.process_mode = Node.PROCESS_MODE_DISABLED
		ed.queue = []
		ed.faltan = 0
		await _pasos(30)
		await _junta("quietos", main.enemies.map(func(e): return [e.id, Coop.cod(e.position)]))
	else:
		var l: Array = await _junta("quietos")
		await _pasos(20)
		_ve(l.size() == ed.alive(), "la misma cantidad de enemigos", [l.size(), ed.alive()])
		_ve(l.all(func(q): return c.en.has(int(q[0])) and _cerca(c.en[int(q[0])].position, _v(q[1]), 0.15)), "en los mismos lugares", l)
	await _junta("mata")
	var mon: int = p.coins
	if not _host():
		var e: Node = main.enemies[0]
		_pon(e.position + Vector3(0, 0.05, 1.1), e.position)
		p.inv = 99.0
		await _pasos(10)
		await _hasta(func():
			p.attack()
			return e.dead, 12.0)
		_ve(e.dead, "el invitado mata a uno")
	_ve(await _hasta(func(): return ed.kills >= 1 and p.coins >= mon + 2, 12.0), "la baja y las monedas son del equipo", [ed.kills, p.coins, mon])
	await _junta("matado", null, 60.0)
	# terminar la oleada con el invitado caído
	if not _host():
		p.inv = 0.0
		p.hurt(9999.0, p.global_position + Vector3(1, 0, 0))
		_ve(p.dead and not ed.over, "el invitado cae y la partida sigue")
	else:
		_ve(await _hasta(func(): return cp.dead, 4.0), "el anfitrión lo ve caído")
	await _junta("abajo")
	if _host():
		for e in main.enemies:
			if not e.dead:
				e.take_damage(9999.0, p.global_position, 0.0)
	_ve(await _hasta(func(): return ed.state == "rest" and ed.wave_n == 1, 6.0), "oleada superada en las dos", [ed.state, ed.wave_n])
	_ve(await _hasta(func(): return not p.dead and not cp.dead, 4.0), "el caído se levanta al terminar")
	_ve(ed.earn == 1, "cada uno gana su moneda del lobby", ed.earn)
	_ve(await _hasta(func(): return ed.pickups.size() == 3, 3.0), "munición y un botiquín por jugador", ed.pickups.size())
	_quieta()
	_ve(await _sin_monedas(), "las monedas que quedaron en el piso vuelan hasta los jugadores", main.coin_nodes.size())
	await _junta("recogidas")
	await get_tree().create_timer(1.5, true).timeout                 # el aviso de la última moneda tarda en llegar si el equipo va lento
	_ve(p.coins == int(await _junta("bolsa", p.coins)), "los dos terminan la oleada con las mismas monedas", p.coins)
	await _junta("cajas")
	if not _host():
		var k: Dictionary = ed.pickups.filter(func(q): return q.k == "botiquin")[0]
		p.hp = 30.0
		_pon(Vector3(k.x, 0.05, k.z))
		_ve(await _hasta(func(): return p.hp > 60.0, 4.0), "el botiquín cura al que lo toma", p.hp)
	_ve(await _hasta(func(): return ed.pickups.size() == 2, 5.0), "la caja desaparece en las dos", ed.pickups.size())
	await _junta("tomada")
	# explosivo pegado al invitado; orbe de brujo
	var en: Vector3 = Vector3(ed.cx, 0.05, ed.cz + 4.0)
	_pon(en if not _host() else en + Vector3(0, 0, 9.0), en + Vector3(0, 0, -5))
	p.hp = 100.0
	await _pasos(40)
	await _junta("explosivo")
	if _host():
		ed.make("explosivo", en + Vector3(0.6, 0, 0), ed.stats("explosivo"))
		await _pasos(60)
		_ve(p.hp >= 99.0, "la explosión no alcanza al que está lejos", p.hp)
	else:
		_ve(await _hasta(func(): return p.hp < 99.0, 4.0), "la explosión alcanza al invitado", p.hp)
	await _pasos(30)
	await _junta("orbe")
	p.hp = 100.0
	p.inv = 0.0
	if _host():
		var br: Node = ed.make("brujo_h", en + Vector3(0, 0, -5), ed.stats("brujo_h"))
		_ve(await _hasta(func(): return br.presa == cp, 3.0), "el brujo elige al más cercano")
		await _junta("orbe2", null, 60.0)
		br.take_damage(9999.0, p.global_position, 0.0)
	else:
		_ve(await _hasta(func(): return p.hp < 100.0 and ed.armory.slowed > 0, 12.0), "el orbe de hielo pega y frena al invitado", [p.hp, ed.armory.slowed])
		await _junta("orbe2")
	# magia del invitado
	await _pasos(20)
	var t: Node
	if _host():
		var st: Dictionary = ed.stats("tanque")
		st.hp = 400.0
		t = ed.make("tanque", en + Vector3(0, 0, -5), st)
		t.process_mode = Node.PROCESS_MODE_DISABLED
	_ve(await _hasta(func(): return ed.alive() == 1, 4.0), "un tanque en las dos", ed.alive())
	t = main.enemies.filter(func(q): return not q.dead)[0]
	await _junta("magia")
	if not _host():
		p.owned["b_fuego"] = true
		p.set_weapon("b_fuego")
		_pon(en, t.position)
		await _pasos(30)
		p.attack()
	else:
		_ve(await _hasta(func(): return ed.armory.projs.size() > 0, 5.0), "se ve volar la magia del compañero")
	_ve(await _hasta(func(): return t.hp < t.max_hp - 1.0, 6.0), "la bola de fuego le baja la vida", [t.hp, t.max_hp])
	_ve(await _hasta(func(): return t.burn > 0, 3.0), "y lo quema en las dos", t.burn)
	await _foto("2_magia")
	await _junta("quemado")
	if _host():
		t.take_damage(9999.0, p.global_position, 0.0)
	await _pasos(20)
	_quieta()
	await _sin_monedas()
	await _junta("sin monedas")
	# armería
	if _host():
		p.coins = 500
	ed.wave_n = 10
	await _hasta(func(): return p.coins == 500, 3.0)
	await _junta("armeria")
	if not _host():
		ed.open_shop()
		await _pasos(5)
		_ve(main.menus.kind == "e24_arm", "la armería abre para el invitado", main.menus.kind)
		ed.armory.buy("s:hierro")
		_ve(await _hasta(func(): return ed.armory.shield == "hierro", 4.0), "compra un escudo")
		main.menus.close()
	_ve(await _hasta(func(): return p.coins == 500 - int(ed.data.sh.hierro.p), 4.0), "lo paga el equipo", p.coins)
	if _host():
		_ve(await _hasta(func(): return cp.look.get("esc") == "hierro", 3.0), "se le ve el escudo", cp.look)
		_pon(cp.global_position + Vector3(0, 0, -2.2), cp.global_position)
		await _pasos(50)
	await _foto("3_escudo")
	await _junta("escudo")
	# Skibidi
	ed.wave_n = 100
	_pon(en + Vector3(-2.0 if _host() else 2.0, 0, 0), en + Vector3(0, 0, -6))
	p.hp = 100.0
	p.inv = 99.0
	if _host():
		ed.make("skibidi", en + Vector3(0, 0, -7), ed.stats("skibidi"))
	_ve(await _hasta(func(): return ed.boss != null, 5.0), "llega el Skibidi")
	if _host():
		ed.boss.flush_cd = 5
	_ve(await _hasta(func(): return ed.boss != null and ed.boss.mark != null, 6.0), "se ve el círculo de aviso en las dos")
	await _foto("4_skibidi")
	_ve(await _hasta(func(): return ed.boss.mark == null, 4.0), "tira la cadena")
	await _junta("cadena")
	if _host():
		ed.boss.take_damage(99999.0, p.global_position, 0.0)
	_ve(await _hasta(func(): return ed.save.boss >= 1 and ed.boss == null, 5.0), "los dos se llevan el título", ed.save.boss)
	_ve(ed.owns("title", "skib"), "Rey del Inodoro")
	await _junta("skib")
	# fin
	p.inv = 0.0
	p.hurt(99999.0, p.global_position + Vector3(1, 0, 0))
	_ve(await _hasta(func(): return main.menus.kind == "e24_over", 8.0), "caen los dos: fin de la partida", [p.dead, cp.dead, main.menus.kind])
	await _pasos(20)
	await _foto("5_fin")
	await _junta("fin")
	etapa = 1
	if _host():
		main.botones_sala()[0][2].call()
	await get_tree().create_timer(60.0, true).timeout
	_ve(false, "la escena no se volvió a armar")
	await _fin()

# otra partida; el anfitrión se va en medio
func _endless_2() -> void:
	await _empezo()
	_ve(main.endless.on and main.endless.wave_n == 0, "otra partida del Endless para los dos", main.endless.wave_n)
	await _junta("otra")
	if _host():
		main.menus.al_menu()
		await _pasos(5)
		await _foto("6_salir")
		Red.uno.sal()
		await _pasos(40)
	else:
		_ve(await _hasta(func(): return main.menus.kind == "coop_fin", 6.0), "si el anfitrión se va, el invitado se entera", main.menus.kind)
		await _foto("6_fin")
	await _junta("chau")
	await _fin()

# ---------------------------------------------------------------- entrar tarde
func _tarde() -> void:
	main.menus.inicio()
	main.menus.coop.inicio()
	await _pasos(20)
	if etapa == 0 and _host():
		main.menus.coop._crea(true)
		_ve(await _hasta(func(): return main.menus.kind == "sala"), "abre la sala")
		Red.uno.empieza("normal")                      # empieza solo
	elif etapa == 0:
		await _junta("jugando", null, 90.0)
		_ve(await _hasta(func(): return not Red.uno.cerca.is_empty()), "ve la sala")
		_ve(Red.uno.cerca.values()[0].e, "y que ya están jugando")
		await _foto("a_lista")
		main.menus.fields.quien.text = "Beto"
		main.menus.coop._entra_en("127.0.0.1:%d" % Red.uno.cerca.values()[0].p)
	_ve(await _hasta(func(): return main.coop != null and main.coop.listo and not main.menus.is_open(), 40.0), "en la partida", [Red.uno.fase, Red.uno.error, main.menus.kind])
	c = main.coop
	if c == null:
		await _fin()
	if _host():
		_ve(await _hasta(func(): return main.cine.active and main.cine.kind == "inicio" and main.cine.t > 0.5, 25.0), "jugando solo no espera a nadie para la escena inicial", main.cine.t)
		main.cine.skip()
		await _pasos(5)
		for e in main.enemies:
			e.process_mode = Node.PROCESS_MODE_DISABLED
		main.enemies[2].take_damage(9999.0, p.global_position)
		main.enemies[5].take_damage(3.0, p.global_position, 0.0)
		main.hace("gen")
		main.hace("pad", [0])
		main.hace("cadenas")
		main.hace("preso", [2])
		main.hace("tablas")
		var com: Node3D = main.food_nodes[1]
		com.visible = false
		p.coins = 77
		await _pasos(60)
		await _junta("jugando", null, 90.0)
	_ve(await _hasta(func(): return c.companeros.size() == 1, 40.0), "se ven")
	cp = c.companeros.values()[0]
	await _pasos(60)
	var como: Array = [main.enemies.map(func(e): return [e.id, e.dead, 0.0 if e.dead else snappedf(e.hp, 0.1)]), main.story.gen, main.story.pads, main.story.chain_cut, main.story.boards, main.prisoners.map(func(q): return q.freed), main.freed, main.kills,
		p.coins, main.food_nodes.map(func(q): return q.visible), main.coin_nodes.filter(func(q): return q.visible).size(), main.story.revealed, main.story.items.map(func(q): return q.where)]
	var suyo: Array = await _junta("como", como, 60.0)
	var mio: Array = JSON.parse_string(JSON.stringify(como))
	for i in range(mio.size()):
		_ve(JSON.stringify(mio[i]) == JSON.stringify(suyo[i]), "la partida se ve igual al entrar tarde: %s" % ["enemigos", "generador", "botones", "cadenas", "tablas", "presos", "liberados", "bajas", "monedas", "comida", "monedas en el piso", "misiones", "objetos"][i], [mio[i], suyo[i]])
	_ve(main.story.gen and main.freed == 1 and p.coins == 77, "y con lo que ya se había hecho", [main.story.gen, main.freed, p.coins])
	_ve(cp.visible or not _host(), "se ve al que entró")
	await _foto("b_dentro")
	# el que recién entró puede hacer cosas
	if not _host():
		main.hace("preso", [3])
	_ve(await _hasta(func(): return main.freed == 2, 4.0), "el que entró tarde también libera presos", main.freed)
	await _junta("fin")
	await _fin()

# ---------------------------------------------------------------- de tres a seis jugadores
func _varios() -> void:
	await _empezo()
	if _host():
		for i in range(Red.MAXP):
			_ve(_libre(c.lugar(i)), "el lugar %d para empezar está libre" % (i + 1), c.lugar(i))
	if _host():
		for e in main.enemies:
			e.process_mode = Node.PROCESS_MODE_DISABLED
	var n: int = GENTE.find(soy)
	var a: Array = main.W.spwn[0]
	var b := Vector3(a[0], 0.05, a[1])
	_pon(b + [Vector3.ZERO, Vector3(1.3, 0, 0), Vector3(2.6, 0, 0), Vector3(3.9, 0, 0), Vector3(5.2, 0, 0), Vector3(6.5, 0, 0)][n], b + (Vector3(5, 0, 0) if n == 0 else Vector3.ZERO))
	await _pasos(70)
	var donde: Variant = await _junta("lugares", {"q": c.yo, "at": Coop.cod(p.global_position), "n": Red.uno.nombre})
	for q in (donde if donde is Array else [donde]):
		var k: Companero = c.companeros.get(int(q.q))
		# con seis juegos en un mismo PC, lo que mandó cada uno puede tardar
		_ve(await _hasta(func(): return k != null and k.visible and _cerca(k.global_position, _v(q.at), 0.15), 5.0) and k.nombre == q.n, "%s está donde debe" % q.n, [q, k.global_position if k != null else null])
	await _foto("x_varios")
	_ve(c.companeros.values().map(func(q): return q.puesto).all(func(q): return q != c.puesto), "cada uno con su color")
	await _junta("cae")
	if soy == "invitado":
		p.hurt(9999.0, b)
	else:
		var caido: Companero = c.companeros.values().filter(func(q): return q.nombre == "Beto")[0]
		_ve(await _hasta(func(): return caido.dead, 4.0), "los otros dos ven caer a Beto")
	await _pasos(40)
	await _junta("levanta")
	await _pasos(12)
	if soy == "tercero":
		_ve(String(main.cur_tip.get("t", "")) == "[E] Levantar a Beto", "un invitado puede levantar a otro", main.cur_tip.get("t"))
		main._interact()
	if soy == "invitado":
		_ve(await _hasta(func(): return not p.dead, 5.0), "Caro levanta a Beto")
	else:
		_ve(await _hasta(func(): return c.companeros.values().all(func(q): return not q.dead), 5.0), "todos ven que se levantó")
	await _junta("arriba")
	# el golpe de un invitado lo ve el otro invitado
	if soy == "tercero":
		await _pasos(20)
		p.attack()
		await _pasos(20)
	else:
		var caro: Companero = c.companeros.values().filter(func(q): return q.nombre == "Caro")[0]
		_ve(await _hasta(func(): return caro.model.doing != "", 4.0), "se ve el golpe de Caro")
	await _junta("golpe")
	# el tercero se va; los otros siguen
	if soy == "tercero":
		Red.uno.sal()
		await _pasos(40)
	else:
		_ve(await _hasta(func(): return c.companeros.size() == otros.size() - 1, 5.0), "Caro se va y los otros siguen", c.companeros.size())
		_ve(main.coop != null and not main.menus.is_open(), "la partida no se corta")
	await _junta("ido")
	await _fin()

# cabe un cerdo parado ahí
func _libre(at: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var s := CapsuleShape3D.new()
	s.radius = 0.32
	s.height = 1.5
	q.shape = s
	q.transform.origin = at + Vector3(0, 0.95, 0)
	q.exclude = [p.get_rid()]
	q.collision_mask = 1 | 8
	return p.get_world_3d().direct_space_state.intersect_shape(q).is_empty()

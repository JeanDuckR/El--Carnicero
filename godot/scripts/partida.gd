class_name Partida
## Cómo está el mundo, en datos simples: para contárselo al que entra a una partida entre varios y para guardar la propia.

## Lo que comparten todos y cambia de a poco. Se compara con lo último que se contó y solo viaja lo distinto.
static func comun(m: Node) -> Dictionary:
	var d: Dictionary = {}
	var h: Dictionary = m.story.foto()
	for k in h:
		d["h:" + k] = h[k]
	d["atico"] = m.attic.foto()
	d["presos"] = range(m.prisoners.size()).filter(func(i): return m.prisoners[i].freed)
	d["comida"] = range(m.food_nodes.size()).filter(func(i): return not m.food_nodes[i].visible)
	return d

## ya = sin mostrar cómo pasó: la partida se está cargando.
static func pon(m: Node, d: Dictionary, ya: bool) -> void:
	var h: Dictionary = {}
	for k in d:
		if k.begins_with("h:"):
			h[k.substr(2)] = d[k]
	if not h.is_empty():
		m.story.pon(h, ya)
	if d.has("atico"):
		m.attic.pon(d.atico, ya)
	for i in d.get("presos", []):
		if int(i) < m.prisoners.size() and not m.prisoners[int(i)].freed:
			m.libera(int(i), null, ya)
	for i in d.get("comida", []):
		if int(i) < m.food_nodes.size():
			m.food_nodes[int(i)].visible = false

# ---------------------------------------------------------------- enemigos
## [número, clase, x, z, giro, vida, vida máxima, daño, marcas, elemento, lo suyo si es un jefe]
static func enemigo(e: Node) -> Array:
	var f: int = (1 if e.alert else 0) | (2 if e.dead else 0) | (4 if e.minion else 0) | (8 if e.elite else 0) | (16 if e.process_mode == Node.PROCESS_MODE_DISABLED else 0)
	return [e.id, e.kind, roundi(e.position.x * 100.0), roundi(e.position.z * 100.0), roundi(wrapf(e.rotation.y, -PI, PI) * 100.0), snappedf(e.hp, 0.01), snappedf(e.max_hp, 0.01),
		snappedf(e.dmg, 0.01), f, e.element, e.foto_jefe() if e.has_method("foto_jefe") else []]

## Uno que apareció en la pantalla del anfitrión.
static func nace(m: Node, q: Array, ya: bool) -> Node:
	var c: Coop = m.coop
	var n: int = int(q[0])
	if c.en.has(n):
		return c.en[n]
	var f: int = int(q[8])
	var e: Node = m.pone_enemigo(str(q[1]), Vector3(q[2] / 100.0, 0.05, q[3] / 100.0), f & 8 != 0, ya)
	if e == null:
		return null
	c._numera(e, n)
	e.minion = f & 4 != 0
	e.element = str(q[9])
	_iguala(m, e, q)
	return e

static func _iguala(m: Node, e: Node, q: Array) -> void:
	var f: int = int(q[8])
	e.rotation.y = q[4] / 100.0
	e.hp = float(q[5])
	e.max_hp = float(q[6])
	e.dmg = float(q[7])
	e.alert = f & 1 != 0
	if e.alert:
		e.model.eyes(1)
	if e.has_method("pon_jefe") and q[10] is Array and not q[10].is_empty():
		e.pon_jefe(q[10])

# ---------------------------------------------------------------- monedas
## Las que siguen en el piso: [número, x, z]
static func monedas(m: Node) -> Array:
	return m.coin_nodes.filter(func(c): return c.visible).map(func(c): return [c.get_meta("id"), roundi(c.position.x * 100.0), roundi(c.position.z * 100.0)])

static func pon_monedas(m: Node, l: Array) -> void:
	var hay: Dictionary = {}
	for q in l:
		hay[int(q[0])] = q
	for c in m.coin_nodes:
		var n: int = c.get_meta("id")
		c.visible = hay.has(n)
		hay.erase(n)
	for n in hay:
		m._coin(Vector3(hay[n][1] / 100.0, 0.5, hay[n][2] / 100.0), n)

# ---------------------------------------------------------------- todo
static func todo(m: Node) -> Dictionary:
	var d: Dictionary = {"dif": m.dif, "dif_d": m.dif_d, "t": snappedf(m.play_time, 0.1), "bajas": m.kills, "humanos": m.human_kills, "eq": m.player.coins,
		"en": m.enemies.filter(func(e): return e.id >= 0).map(func(e): return enemigo(e)),
		"mon": monedas(m)}
	if m.endless.on:
		d["z"] = m.endless.foto()
	else:
		d["foto"] = comun(m)
		d["lenta"] = m.story.foto_lenta()
		d["llego"] = m.boss != null and m.boss.process_mode != Node.PROCESS_MODE_DISABLED
		d["cayo"] = m.boss_dead
	return d

## El que entra (o vuelve a entrar) deja su mundo igual al del anfitrión.
static func pon_todo(m: Node, d: Dictionary) -> void:
	m.play_time = float(d.t)
	m.kills = int(d.bajas)
	m.human_kills = int(d.humanos)
	m.player.coins = int(d.eq)
	if not m.coop.listo and not d.has("z"):         # al volver no: se perdería la vida que tenía
		m.pon_dificultad(str(d.dif), d.dif_d)
	if d.has("z"):
		m.endless.pon(d.z)
	else:
		pon(m, d.foto, true)
		m.story.pon(d.lenta, true)
		if d.llego and m.boss != null and m.boss.process_mode == Node.PROCESS_MODE_DISABLED:
			m.cine.ya_llego()
			m._boss_ready(true)
		m.boss_dead = d.cayo == true
	pon_monedas(m, d.mon)
	# enemigos
	var c: Coop = m.coop
	var estan: Dictionary = {}
	for q in d.en:
		var n: int = int(q[0])
		estan[n] = true
		if int(q[8]) & 2:
			if c.en.has(n):
				m.borra_enemigo(c.en[n], Vector3(q[2] / 100.0, 0.0, q[3] / 100.0))
			continue
		var e: Node = c.en.get(n)
		if e == null:
			e = nace(m, q, true)
		else:
			_iguala(m, e, q)
		if e != null:
			e.rastro.limpia()
			e.position = Vector3(q[2] / 100.0, 0.05, q[3] / 100.0)
	for n in c.en.keys():
		if not estan.has(n):
			m.borra_enemigo(c.en[n], c.en[n].position)
	for e in m.enemies:
		if e.kind == "escritor":
			m.attic.writer = e
		elif e.kind == "lider":
			m.attic.leader = e

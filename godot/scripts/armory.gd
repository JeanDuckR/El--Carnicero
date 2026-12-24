extends Node3D
## Armería del Endless (armeria24.js): armaduras, escudos, accesorios, armas mágicas con maná, orbes de los brujos
## y los efectos de cada elemento (fuego quema, hielo frena, tierra empuja, aire atraviesa). En pasos de 1/60 s.

const EL_NOMBRE := {"f": "fuego", "h": "hielo", "t": "tierra", "a": "aire"}
const EL_COLOR := {"f": Color(1.0, 0.35, 0.1), "h": Color(0.54, 0.86, 1.0), "t": Color(0.75, 0.54, 0.28), "a": Color(0.66, 0.96, 0.85)}
const SUMAS := ["ph", "mr", "md", "spd", "asp", "hp", "mn", "mreg", "dg"]

var main: Node
var ed: Node              # endless.gd
var arm: String = ""
var shield: String = ""
var acc: Dictionary = {}
var bought: Dictionary = {}
var hp_bonus: float = 0.0
var cache: Dictionary = {}
var mana: float = 100.0
var mana_max: float = 100.0
var burn: int = 0
var slowed: int = 0
var blocked: int = 0
var warn_t: int = 0
var tick_n: int = 0
var projs: Array = []
var shield_node: Node3D

func setup(e: Node) -> void:
	ed = e
	main = e.main

func reset() -> void:
	arm = ""
	shield = ""
	acc = {}
	bought = {}
	hp_bonus = 0.0
	cache = {}
	mana = 100.0
	mana_max = 100.0
	burn = 0
	slowed = 0
	for p in projs:
		p.n.queue_free()
	projs = []
	main.hazards.magia.limpia()
	_show_shield()

# ---------------------------------------------------------------- equipo
func gst() -> Dictionary:
	if not cache.is_empty():
		return cache
	var s: Dictionary = {"er": {}, "ed": {}, "imm": ""}
	for k in SUMAS:
		s[k] = 0.0
	var parts: Array = []
	if arm != "":
		parts.append(ed.data.arm[arm])
	if shield != "":
		parts.append(ed.data.sh[shield])
	for k in acc:
		parts.append(ed.data.ac[k])
	for o in parts:
		for k in SUMAS:
			s[k] += float(o.get(k, 0.0))
		if o.has("el"):
			s.imm = o.el
			s.er[o.el] = 0.5
			s.ed[o.el] = 0.3
	cache = s
	return s

func equip() -> void:
	if main.coop != null:
		main.coop.aspecto()
	cache = {}
	var s: Dictionary = gst()
	var p = main.player
	var dh: float = float(s.hp) - hp_bonus
	if dh != 0.0:
		p.mhp += dh
		p.hp = p.hp + dh if dh > 0.0 else minf(p.hp, p.mhp)
		hp_bonus = s.hp
	mana_max = 100.0 + float(s.mn)
	mana = minf(mana, mana_max)
	_show_shield()

func speed_k() -> float:
	return maxf(0.4, 1.0 + float(gst().spd)) * (0.6 if slowed > 0 else 1.0)

func cd_k() -> float:
	return 1.0 / maxf(0.5, 1.0 + float(gst().asp))

func has_magic() -> bool:
	for k in main.player.owned:
		if main.W.pw[k].has("mag"):
			return true
	return false

## Lo que llevas puesto o te está pasando: [ícono, texto, color].
func status_data() -> Array:
	var out: Array = []
	if burn > 0:
		out.append(["llama", "Quemándote", Color(1.0, 0.55, 0.25)])
	if slowed > 0:
		out.append(["copo", "Frenado", Color(0.65, 0.88, 1.0)])
	if arm != "":
		out.append([Ui.ROPA.get(arm, "a_hierro"), str(ed.data.arm[arm].n), Ui.HUESO])
	return out

func _show_shield() -> void:
	if shield_node != null:
		shield_node.queue_free()
		shield_node = null
	if shield == "" or main.player == null:
		return
	var model: Node3D = Est.trozo("escudos", shield)
	Art.dim(model, 0.6)
	Hands.in_front(model)
	shield_node = Node3D.new()
	shield_node.position = Vector3(-0.5, -0.5, -0.6)
	shield_node.rotation = Vector3(0.15, 0.8, 0.1)
	shield_node.scale = Vector3.ONE * 0.8
	shield_node.add_child(model)
	main.player.cleaver.add_child(shield_node)      # se mueve con los brazos

# ---------------------------------------------------------------- daño que recibe el jugador
## Devuelve cuánto daño queda después de la armadura y el escudo.
func incoming(d: float, from: Vector3, el: String, melee: bool, src: Node) -> float:
	var s: Dictionary = gst()
	var p = main.player
	if el == "" and s.dg > 0.0 and randf() < s.dg:
		p.inv = 0.35
		main.hud.say("¡Esquivado!", 0.8)
		main.suena("esquiva")
		return 0.0
	var r: float = float(s.er.get(el, s.mr)) if el != "" else float(s.ph)
	var to: Vector3 = from - p.global_position
	to.y = 0.0
	if shield != "" and to.length() > 0.01 and to.normalized().dot(Vector3(-sin(p.yaw), 0, -cos(p.yaw))) > 0.34:
		var sh: Dictionary = ed.data.sh[shield]
		var b: float = float(sh.get("fmr" if el != "" else "fph", 0.0))
		if b > 0.0:
			r += b
			blocked = 8
			main.suena("escudo_magia" if el != "" else "escudo")
		if sh.has("rf") and melee and src != null and not src.dead:
			src.take_damage(d * float(sh.rf), p.global_position, 0.0)
	r = minf(0.85, r)
	if el != "" and s.imm != el:
		var dir: Vector3 = -to.normalized()
		if el == "f":
			burn = 150
		elif el == "h":
			slowed = 120
		elif el == "t":
			p.push(dir * 0.9)
		else:
			p.push(dir * 1.4)
	return d * (1.0 - r)

# ---------------------------------------------------------------- ataques
# fuego, hielo y escarcha. Si al enemigo lo mueve otra pantalla, se le pide a ella.
func _efecto(e: Node, que: String, v: float) -> void:
	match que:
		"burn": e.burn = int(v)
		"slowed": e.slowed = int(v)
		"frozen": e.frozen = v
	if e.titere:
		main.coop.pide(["efecto", e.id, que, v])

func _damage(e: Node, a: float, from: Vector3, knock: float = 1.5, stun: float = 0.0) -> bool:
	if e.dead:
		return false
	e.take_damage(a, from, knock, stun)
	if not e.dead:
		main.sfx_hit(e)
	return true

func _wall(a: Vector3, b: Vector3) -> bool:
	return not main.has_los(Vector3(a.x, 1.2, a.z), Vector3(b.x, 1.2, b.z))

## Disparo de varita, bastón o ballesta (lo llama player.attack, que ya puso la espera).
func cast(k: String, w: Dictionary) -> void:
	var p = main.player
	var magic: bool = w.has("mag")
	if magic and mana < float(w.mn):
		if warn_t <= 0:
			main.hud.say("Sin maná: espera a que se recargue.", 1.5)
			warn_t = 90
		main.suena("sin_mana")
		p.atk_cd = 10.0 / 60.0
		return
	if magic:
		mana -= float(w.mn)
	p.cleaver.attack()
	main.cuento(["mag", k, p.global_position, snappedf(p.yaw, 0.001)])
	var el: String = str(w.get("mag", ""))
	var mul: float = p.dmg_mul * p.str_mul * (1.0 + float(gst().ed.get(el, gst().md)) if magic else 1.0)
	_lanza(w, el, p.global_position, p.yaw, mul, false, p.cleaver)

## La magia (o el virote) de un compañero: se ve igual, pero el daño lo cuenta su pantalla.
func ajeno(c: Node, k: String, from: Vector3, giro: float) -> void:
	if not main.W.pw.has(k) or not main.W.pw[k].has("k"):
		return
	c.golpea()
	_lanza(main.W.pw[k], str(main.W.pw[k].get("mag", "")), from, giro, 0.0, true, c.model)

## arma: los brazos o el personaje que la tiene, para que se vea salir de la punta.
func _lanza(w: Dictionary, el: String, from: Vector3, giro: float, mul: float, ajeno_: bool, arma: Node) -> void:
	var u := Vector3(-sin(giro), 0, -cos(giro))
	if w.k == "line":
		_quake(from, u, w, mul, ajeno_)
		return
	var pos: Vector3 = Vector3(from.x + u.x * 0.5, 1.3, from.z + u.z * 0.5)
	var o: Dictionary = {"k": w.k, "w": w, "el": el, "enemy": false, "ajeno": ajeno_, "v": u * float(w.v), "mul": mul,
		"life": int(w.get("life", round(16.0 / float(w.v)))), "pc": int(w.get("pc", 1)), "hit": {}, "t": 0, "dead": false}
	o["n"] = main.hazards.magia.proyectil(o)
	o.n.position = Vector3(pos.x, 0.0 if w.k == "torn" else pos.y, pos.z)
	projs.append(o)
	main.hazards.magia.sale(o, arma)
	if _wall(from, pos):
		o.n.position = Vector3(from.x, o.n.position.y, from.z)
		_end(o)

## El orbe de un brujo hacia ese jugador. Vuela en todas las pantallas y cada una mira si le pega al suyo.
func orb(e: Node, pl: Node3D) -> void:
	var p: Vector3 = pl.global_position
	var a: float = atan2(p.z - e.global_position.z, p.x - e.global_position.x) + randf_range(-0.03, 0.03)
	ed._cuenta(["orbe", e.id, snappedf(a, 0.001)])
	lanza_orbe(e, a)

func lanza_orbe(e: Node, a: float) -> void:
	if not EL_COLOR.has(e.element):
		return
	var u := Vector3(cos(a), 0, sin(a))
	var o: Dictionary = {"k": "orb", "el": e.element, "enemy": true, "v": u * 0.17, "dmg": e.dmg, "src": e, "life": 85, "t": 0, "dead": false}
	o["n"] = main.hazards.magia.proyectil(o)
	o.n.position = Vector3(e.global_position.x + u.x * 0.5, 1.25, e.global_position.z + u.z * 0.5)
	projs.append(o)
	main.hazards.magia.sale(o, e.model)

func _end(o: Dictionary) -> void:
	if o.dead:
		return
	o.dead = true
	var at: Vector3 = o.n.position
	if o.k == "ball" or o.k == "nova":
		var r: float = o.w.R
		if o.el == "h":
			main.hazards.magia.helada(at, r)
		else:
			main.hazards.magia.explosion(Vector3(at.x, 1.0, at.z), r)
		var cerca: float = Vector2(main.player.global_position.x - at.x, main.player.global_position.z - at.z).length()
		if cerca < 8.0:
			main.player.shake = maxf(main.player.shake, 0.5)
		for e in ([] if o.ajeno else ed.main.enemies):
			var d: float = Vector2(e.global_position.x - at.x, e.global_position.z - at.z).length()
			if e.dead or d > r or _wall(at, e.global_position):
				continue
			if _damage(e, float(o.w.dmg) * o.mul * (1.0 - 0.45 * d / r), Vector3(at.x, 0, at.z)):
				if o.el == "f":
					_efecto(e, "burn", 180)
				elif o.el == "h":
					_efecto(e, "frozen", 2.5)
	else:
		main.hazards.magia.choca(at, o.el, 1.2 if o.enemy else 0.85)

func _hit(o: Dictionary, e: Node) -> void:
	var from: Vector3 = e.global_position - o.v.normalized()
	var knock: float = 10.0 if o.el == "t" else (4.5 if o.el == "a" else 1.5)
	if not _damage(e, float(o.w.dmg) * o.mul, from, knock):
		return
	if o.el == "":
		main.suena_en("carne", e.global_position)
	elif o.el == "f":
		_efecto(e, "burn", 180)
	elif o.el == "h":
		_efecto(e, "slowed", 180)

# bastón de tierra: púas en línea recta
func _quake(from: Vector3, u: Vector3, w: Dictionary, mul: float, ajeno_: bool = false) -> void:
	var length: float = 0.6
	while length < float(w.L) and not _wall(from, from + u * (length + 0.4)):
		length += 0.4
	var s: float = 0.9
	var lugares: Array = []
	while s <= length:
		lugares.append(from + u * s + Vector3(randf_range(-0.15, 0.15), 0.0, randf_range(-0.15, 0.15)))
		s += 0.7
	if not lugares.is_empty():
		main.hazards.magia.puas(from, u, lugares, 1.15)
		main.hazards.magia.zumba("t", true, null if not ajeno_ else from + Vector3(0, 1.3, 0))
	if ajeno_:
		return
	main.player.shake = maxf(main.player.shake, 0.35)
	for e in main.enemies:
		if e.dead:
			continue
		var d: Vector3 = e.global_position - from
		var t: float = d.x * u.x + d.z * u.z
		if t < 0.0 or t > length + 0.5 or Vector2(d.x - u.x * t, d.z - u.z * t).length() > 1.1:
			continue
		_damage(e, float(w.dmg) * mul, from, 1.5, 0.83)

# ---------------------------------------------------------------- bucle
func tick() -> void:
	tick_n += 1
	var p = main.player
	var s: Dictionary = gst()
	mana = minf(mana_max, mana + 0.15 * (1.0 + float(s.mreg)))
	warn_t -= 1
	blocked = maxi(0, blocked - 1)
	slowed = maxi(0, slowed - 1)
	if burn > 0:
		burn -= 1
		if burn % 15 == 0 and not p.dead:
			p.hp -= 0.45 * (1.0 - float(s.er.get("f", s.mr)))
			main.hud.hurt_flash(0.5)
			if p.hp <= 0.0:
				p.hp = 0.0
				p.dead = true
				p.guard(false)
				burn = 0
				main.on_player_dead()
	if shield_node != null:
		var b: float = blocked / 8.0
		shield_node.position = Vector3(-0.5 + b * 0.06, -0.5 + b * 0.05, -0.6 + b * 0.06)
		shield_node.rotation.y = 0.8 - b * 0.35
	_tick_projs()
	_tick_status()

func _tick_projs() -> void:
	var p = main.player
	for o in projs:
		if o.dead:
			continue
		o.t += 1
		o.life -= 1
		var at: Vector3 = o.n.position
		var next: Vector3 = at + o.v
		if o.k == "torn":
			if _wall(at, next):
				o.v = Vector3.ZERO
			else:
				o.n.position = next
			var w: Dictionary = o.w
			for e in ([] if o.ajeno else main.enemies):
				if e.dead:
					continue
				var d: Vector3 = o.n.position - e.global_position
				d.y = 0.0
				if d.length() < float(w.R):
					if d.length() > 0.25 and e.kind != "skibidi":
						if not e.titere:
							e.move_and_collide(d.normalized() * 0.035)
						elif o.t % 6 == 0:
							main.coop.pide(["arrastra", e.id, roundi(d.normalized().x * 21.0), roundi(d.normalized().z * 21.0)])
					if o.t % 6 == 0:
						_damage(e, float(w.dmg) * 6.0 * o.mul, o.n.position, 0.0)
			main.hazards.magia.vuela(o)
			o.n.scale = Vector3.ONE * maxf(0.01, minf(1.0, minf(o.t / 10.0, o.life / 12.0)))
			if o.life <= 0:
				o.dead = true
			continue
		if _wall(at, next):
			_end(o)
			continue
		o.n.position = next
		main.hazards.magia.vuela(o)
		if o.enemy:
			for j in main.jugadores():
				if j.dead or Vector2(j.global_position.x - next.x, j.global_position.z - next.z).length() >= 0.5:
					continue
				if j == p:
					var src: Node = o.src if is_instance_valid(o.src) else null
					p.hurt(o.dmg, Vector3(next.x - o.v.x * 6.0, 0, next.z - o.v.z * 6.0), src, o.el)
				_end(o)
				break
		else:
			for e in main.enemies:
				if e.dead or o.hit.has(e.get_instance_id()):
					continue
				if Vector2(e.global_position.x - next.x, e.global_position.z - next.z).length() < (1.2 if e.kind == "skibidi" else 0.62):
					o.hit[e.get_instance_id()] = true
					if o.k == "ball" or o.k == "nova":
						_end(o)
						break
					if not o.ajeno:
						_hit(o, e)
					main.hazards.magia.choca(next, o.el, 0.85)
					o.pc -= 1
					if o.pc <= 0:
						o.dead = true
						break
		if not o.dead and o.life <= 0:
			_end(o)
	for i in range(projs.size() - 1, -1, -1):
		if projs[i].dead:
			main.hazards.magia.suelta(projs[i])
			projs.remove_at(i)

# llamas, hielo y escarcha sobre los enemigos
func _tick_status() -> void:
	for e in main.enemies:
		if e.dead:
			continue
		if not e.titere:
			if e.burn > 0:
				e.burn -= 1
				e.hp -= 0.0075
				if e.hp <= 0.0:
					e.die()
					continue
			if e.slowed > 0:
				e.slowed -= 1
		_mark(e, "burn", e.burn > 0)
		_mark(e, "ice", e.frozen > 0.0)
		_mark(e, "slow", e.slowed > 0 and e.frozen <= 0.0)

func _mark(e: Node, k: String, show: bool) -> void:
	var n: Node3D = e.fx_nodes.get(k)
	var magia: Magia = main.hazards.magia
	if n == null:
		if not show:
			return
		n = magia.encima(e, k)
		n.visible = false
		e.fx_nodes[k] = n
	if n.visible != show:
		n.visible = show
		if k != "burn":
			magia.escarcha(e.model, 1.0 if e.frozen > 0.0 else (0.45 if e.slowed > 0 else 0.0))
		if k == "ice" and not show:
			magia.descongela(e.global_position)
	if show and k == "burn" and tick_n % 6 == 0:
		main.hazards.ember(e.global_position + Vector3(randf_range(-0.25, 0.25), randf_range(0.7, 1.4), randf_range(-0.25, 0.25)))

# ---------------------------------------------------------------- compras
## "a:cuero" armadura, "s:madera" escudo, "x:botas" accesorio, "w:hacha" arma
func item(key: String) -> Dictionary:
	var c: String = key.get_slice(":", 0)
	var id: String = key.get_slice(":", 1)
	return main.W.pw[id] if c == "w" else ed.data[{"a": "arm", "s": "sh", "x": "ac"}[c]][id]

func has_item(key: String) -> bool:
	if key.begins_with("w:"):
		return main.player.owned.has(key.get_slice(":", 1))
	return bought.has(key)

func equipped(key: String) -> bool:
	var c: String = key.get_slice(":", 0)
	var id: String = key.get_slice(":", 1)
	return (c == "a" and arm == id) or (c == "s" and shield == id) or (c == "x" and acc.has(id)) or (c == "w" and main.player.weapon == id)

## Compra (con las monedas de la partida) o vuelve a ponerse algo ya comprado. luego() corre cuando ya está puesto.
func buy(key: String, luego: Callable = Callable()) -> bool:
	if not ed.armory_open():
		main.hud.say("La armería ya cerró: abre cada 10 oleadas.", 2.0)
		return false
	var it: Dictionary = item(key)
	if not has_item(key):
		if main.player.coins < int(it.p):
			return false
		main.paga(int(it.p), func():
			bought[key] = true
			main.sfx_ui("compra")
			main.hud.say("Equipado: %s." % it.n, 2.0)
			_ponte(key)
			if luego.is_valid():
				luego.call())
		return true
	_ponte(key)
	if luego.is_valid():
		luego.call()
	return true

func _ponte(key: String) -> void:
	var c: String = key.get_slice(":", 0)
	var id: String = key.get_slice(":", 1)
	var p = main.player
	if c == "a":
		arm = id
	elif c == "s":
		shield = id
	elif c == "x":
		acc[id] = true
	else:
		p.owned[id] = true
		p.set_weapon(id)
	equip()

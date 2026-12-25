class_name Coop
extends Node
## Una partida entre varios. El anfitrión simula todo (enemigos, puertas, misiones, oleadas) y lo cuenta; los invitados mueven a su
## jugador, ven a los enemigos como títeres y le piden lo que quieren hacer. red.gd lleva los mensajes.
##   de cada uno    su estado, 15 veces por segundo, y lo que se ve que hace: golpe, tiro, magia, cae
##   al anfitrión   g (golpeé a uno), parry, haz (abrir, tomar, comer...), c (una moneda), paga, revive, mundo (quiero la foto entera)
##   del anfitrión  dónde están los enemigos, 12 veces por segundo, y avisos: r (movimientos), b (jefes), av, dano, nace, muere, foto...

const AGACHADO := 1                # marcas del estado de un jugador
const GUARDIA := 2
const CAIDO := 4
const LINTERNA := 8
const OCUPADO := 16
const CORRE := 32
const AIRE := 64
const ESCONDIDO := 128
const CADA_ESTADO := 4             # pasos de 1/60 s entre un aviso y otro
const CADA_MUNDO := 5
const ATRASO := 130                # lo de los demás se dibuja así de atrasado, en milisegundos
const ESPERA_VUELTA := 20.0        # segundos que se le guardan las cosas a uno que se cortó
const LUGARES := [[3.0, 16.0], [4.2, 14.4]]      # dónde empiezan el quinto y el sexto
const REVIVE := 1.9                # a qué distancia se levanta a un compañero
const CUERPO := ["act", "loop", "hold", "stop", "hit", "eyes"]
const ECOS := ["tracer", "disparo", "play3d"]

var main: Node
var red: Red
var host: bool = false
var yo: int = 0                    # mi clave
var puesto: int = 0
var companeros: Dictionary = {}    # clave -> Companero
var por_id: Dictionary = {}        # número en la sala -> Companero
var en: Dictionary = {}            # número -> enemigo vivo
var listo: bool = false            # ya sé cómo está el mundo
var perdida: bool = false          # cayeron todos
var paso: int = 0
var _sig: int = 1000               # número del próximo enemigo que aparezca
var _moneda: int = 0
var _desfase: Dictionary = {}      # reloj de cada uno respecto del mío
var _dicho: Dictionary = {}        # lo último que se contó de la historia
var _dicho_yo: Array = []
var _dicho_n: int = 0
var _equipo: int = -1
var _vence: Dictionary = {}        # enemigo -> cuándo llega el golpe que avisó, en microsegundos
var _golpes: Array = []            # golpes que llegaron antes de tiempo
var _pagos: Dictionary = {}
var _hora: float = 0.0              # la hora, pero pareja: avanza lo mismo en cada paso aunque la pantalla vaya a saltos
var _pago_n: int = 0
var _pago_ms: int = 0
var _esperan: Dictionary = {}      # clave -> [segundos, lugar] de los que se cortaron
var _chau: Dictionary = {}
var _cae_t: float = 0.0
var _cargaron: Dictionary = {}     # quiénes ya tienen el mapa armado (lo sabe el anfitrión)
var _arranca: bool = false         # la escena inicial ya puede empezar
var _nacio: int = Time.get_ticks_msec()

# ---------------------------------------------------------------- datos que viajan
## Vector3 y Color no existen en JSON.
static func cod(x: Variant) -> Variant:
	match typeof(x):
		TYPE_VECTOR3:
			return {"x": snappedf(x.x, 0.01), "y": snappedf(x.y, 0.01), "z": snappedf(x.z, 0.01)}
		TYPE_COLOR:
			return {"c": x.to_html()}
		TYPE_FLOAT:
			return snappedf(x, 0.001)
		TYPE_ARRAY:
			return x.map(func(q): return Coop.cod(q))
	return x

static func dec(x: Variant) -> Variant:
	if x is Dictionary:
		if x.has("c"):
			return Color.from_string(str(x.c), Color.WHITE)
		return Vector3(float(x.get("x", 0.0)), float(x.get("y", 0.0)), float(x.get("z", 0.0)))
	if x is Array:
		return x.map(func(q): return Coop.dec(q))
	return x

static func cm(v: float) -> int:
	return roundi(v * 100.0)

## Le pone a un personaje una de las armas del jugador en la mano.
# Las armas de los brazos del jugador se modelaron para la cámara: en el puño de un personaje, la punta y el filo miran para otro lado.
const CORTA := Basis(Vector3(1, 0, 0), Vector3(0, -1, 0), Vector3(0, 0, -1))
const TIRA := Basis(Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0))
static func en_mano(h: Hands, r: Rig, k: String) -> BoneAttachment3D:
	var de_el: MeshInstance3D = h.guns[k]
	var mi := MeshInstance3D.new()
	mi.mesh = de_el.mesh
	for i in range(mi.mesh.get_surface_count()):
		var m: Material = de_el.get_surface_override_material(i).duplicate()
		Tipos.acerca(m, 1.0)
		mi.set_surface_override_material(i, m)
	var ba := BoneAttachment3D.new()
	r.skel.add_child(ba)
	ba.bone_name = "armaR"
	mi.transform = Transform3D(Est.EN_MANO * (TIRA if k in ["pistola", "escopeta", "ballesta"] else CORTA), Vector3.ZERO) * h.skel.get_bone_global_rest(h.skel.find_bone("armaR")).affine_inverse()
	ba.add_child(mi)
	return ba

## Saca algo de la escena. Sus materiales propios se sueltan antes: si no, el motor se queja de que ya no están.
static func borra(n: Node) -> void:
	for m in n.find_children("*", "MeshInstance3D", true, false):
		for i in range(m.get_surface_override_material_count()):
			m.set_surface_override_material(i, null)
	n.queue_free()

# ---------------------------------------------------------------- empezar
func setup(m: Node, r: Red) -> void:
	main = m
	red = r
	process_physics_priority = -10       # la hora, antes que los que se mueven con ella
	host = r.soy_host
	yo = r.clave
	puesto = int(r.jugadores.get(r.id, {}).get("x", 0))
	listo = host
	r.cambio.connect(_sala, CONNECT_DEFERRED)

func _exit_tree() -> void:
	if is_instance_valid(red) and red.quien == self:
		red.quien = null

## La escena ya está armada y la partida puesta en marcha.
func empieza() -> void:
	var i: int = 0
	for e in main.enemies:
		_numera(e, i)
		i += 1
	_moneda = main.coin_nodes.size()
	gente()
	if host:
		_equipo = main.player.coins
		_dicho = Partida.comun(main)
	red.atiende(self)
	if not host:
		pide(["mundo"])
		main.hud.say("Entrando a la partida…", 60.0)

func _numera(e: Node, n: int) -> void:
	e.id = n
	en[n] = e
	if host:
		e.model.eco = _cuerpo.bind(n)
	else:
		e.titere = true
		e.rastro = Rastro.new()

func _cuerpo(que: String, a: Array, n: int) -> void:
	red.avisa(["r", n, que, cod(a)])

# ---------------------------------------------------------------- quién está
func presentes() -> Array:
	return companeros.values().filter(func(c): return not c.ausente())

func de_clave(k: int) -> Node:
	return companeros.get(k, main.player)

func nombre_de(k: int) -> String:
	if k == yo:
		return red.nombre
	return companeros[k].nombre if companeros.has(k) else "Alguien"

## La escena inicial empieza a la vez en todas las pantallas. El anfitrión espera a que terminen de cargar, pero no se cuelga por uno que no llega.
func todos_listos() -> bool:
	var va: int = Time.get_ticks_msec() - _nacio
	if _arranca:
		return true
	if host and (va > 15000 or red.otros().all(func(i): return _cargaron.has(i))):
		_arranca = true
		red.avisa(["cine", "inicio"])
	elif not host and va > 45000:                  # el anfitrión no avisó nunca: se entra a jugar
		main.cine.stop()
	return _arranca

## Red avisa que cambió la lista de gente (entró uno, volvió, o cambió de aspecto).
func gente() -> void:
	_dicho_yo = []                     # quien entra o vuelve tiene que verme ya, aunque esté quieto
	por_id.clear()
	for i in red.otros():
		var q: Dictionary = red.jugadores[i]
		var k: int = q.clave
		if k == yo or k == 0:
			continue
		if companeros.has(k):
			companeros[k].es(i, q)
		else:
			var c := Companero.new()
			main.add_child(c)
			c.setup(main, i, q)
			c.position = lugar(c.puesto)
			c.visible = false
			companeros[k] = c
			if listo and paso > 60:
				main.hud.toast("SE UNIÓ", c.nombre)
		_esperan.erase(k)
		_chau.erase(k)
		por_id[i] = companeros[k]

## Dónde empieza cada uno.
func lugar(n: int) -> Vector3:
	if main.endless.on:
		var o: Array = [[0.0, 0.0], [1.4, 0.0], [-1.4, 0.0], [0.0, 1.4], [1.4, 1.4], [-1.4, 1.4]][n % 6]
		return Vector3(main.endless.cx + o[0], 0.05, main.endless.cz + 3.0 + o[1])
	var s: Array = (main.W.spwn + LUGARES)[n % (main.W.spwn.size() + LUGARES.size())]
	return Vector3(s[0], 0.05, s[1])

func se_despide(i: int) -> void:
	if por_id.has(i):
		_chau[por_id[i].clave] = true

func se_fue(i: int, _q: Dictionary) -> void:
	var c: Companero = por_id.get(i)
	if c == null:
		return
	por_id.erase(i)
	companeros.erase(c.clave)
	_desfase.erase(i)
	main.hud.toast("SE FUE" if _chau.has(c.clave) else "SE CORTÓ", c.nombre)
	if host:
		_esperan[c.clave] = [0.0 if _chau.has(c.clave) else ESPERA_VUELTA, c.global_position]
	borra(c)

# lo que llevaba el que no volvió queda en el piso
func _espero(delta: float) -> void:
	for k in _esperan.keys():
		_esperan[k][0] -= delta
		if _esperan[k][0] <= 0.0:
			if not main.endless.on:
				main.story.suelta_todo(k, _esperan[k][1])
			_esperan.erase(k)

## Cambió la sala: se cerró, se cortó o el anfitrión volvió a ella.
func _sala() -> void:
	if red.fase == "vuelve":
		main.hud.say("Se cortó la conexión. Volviendo a entrar…", 4.0)

## El invitado que se había cortado ya está de nuevo adentro.
func volvi() -> void:
	pide(["mundo"])
	main.hud.say("Conexión recuperada.", 3.0)

## Se cortó del todo y era el anfitrión: sigue solo, sin nada de esto.
func sigue_solo() -> void:
	for k in companeros:
		borra(companeros[k])
	for e in main.enemies:
		e.presa = null
		e.golpeo = 0
		e.model.eco = Callable()
	main.coop = null
	if not main.endless.on:
		for it in main.story.items:
			if it.where == "held":
				if it.de == yo:
					it.de = 0
				else:
					it.where = "floor"
					it.de = 0
					it.node.visible = true
		main.story._mias()
	queue_free()

# ---------------------------------------------------------------- relojes
## La hora en el aparato del otro, según el aviso que menos tardó en llegar.
func ahora(i: int) -> float:
	return _hora + _desfase.get(i, 0.0)

func _reloj(i: int, ms: int) -> void:
	var d: float = ms - Time.get_ticks_msec()
	var antes: float = _desfase.get(i, d)
	_desfase[i] = d if d > antes or d < antes - 2000.0 else maxf(d, antes - 0.15)

# ---------------------------------------------------------------- mandar
func pide(q: Array) -> void:
	red.pedido(q)

## Cómo me ven: la piel y el sombrero del Endless, y el escudo de la armería.
func aspecto() -> void:
	var a: Dictionary = main.menus.coop.aspecto()
	if main.endless.on and main.endless.armory.shield != "":
		a["esc"] = main.endless.armory.shield
	red.pon_aspecto(a)

## Algo mío que ven los demás.
func cuenta(q: Array) -> void:
	red.todos(cod(q))

func _physics_process(delta: float) -> void:
	paso += 1
	var real: float = Time.get_ticks_msec()
	_hora += delta * 1000.0
	_hora = real if absf(real - _hora) > 120.0 else lerpf(_hora, real, 0.04)
	if main.player.dead and not perdida and main.hud.msg_t <= 0.0:
		main.hud.say("Estás en el piso. Aguanta: un compañero puede levantarte%s." % (", o te levantas solo al terminar la oleada" if main.endless.on else ""), 6.0)
	if paso % CADA_ESTADO == 0:
		_como_estoy()
	_espero(delta)
	if host:
		if paso % CADA_MUNDO == 0 and not por_id.is_empty():
			_mundo()
		if paso % 10 == 0:
			cuenta_ya()
		_todos_caidos(delta)
	elif not _golpes.is_empty():
		var ya: int = Time.get_ticks_usec()
		for g in _golpes.duplicate():
			if g[0] <= ya:
				_golpes.erase(g)
				_me_pegan(g[1], g[0])

func _como_estoy() -> void:
	var p: CharacterBody3D = main.player
	var f: int = 0
	if p.crouching:
		f |= AGACHADO
	if p.guard_up:
		f |= GUARDIA
	if p.dead:
		f |= CAIDO
	if p.flash.visible:
		f |= LINTERNA
	if main.quieto:
		f |= OCUPADO
	if not p.is_on_floor():
		f |= AIRE
	if main.gallery.in_room or main.gallery.scare.active:
		f |= ESCONDIDO
	var q: Array = [cm(p.global_position.x), cm(p.global_position.y), cm(p.global_position.z), roundi(wrapf(p.yaw, -PI, PI) * 1000.0),
		roundi(p.pitch * 1000.0), f, p.ARMAS.find(p.weapon), ceili(p.hp), roundi(p.mhp)]
	_dicho_n = _dicho_n + 1 if q == _dicho_yo else 0
	if _dicho_n > 1 and _dicho_n % 12 != 0:        # quieto: alcanza con decirlo cada tanto
		return
	_dicho_yo = q
	red.estoy([roundi(_hora)] + q)

func _mundo() -> void:
	var l: Array = []
	var vuelta: int = paso / CADA_MUNDO
	for e in main.enemies:
		if e.dead or e.id < 0:
			continue
		var q: Array = [e.id, cm(e.position.x), cm(e.position.z), roundi(wrapf(e.rotation.y, -PI, PI) * 100.0), ceili(e.hp * 10.0), _marcas(e)]
		if e.model.gait != "":
			q.append(e.model.gait)
		e.dicho_n = e.dicho_n + 1 if q == e.dicho else 0
		if e.dicho_n > 1 and (vuelta + e.id) % 24 != 0:
			continue
		e.dicho = q
		l.append(q)
	red.mundo(roundi(_hora), l)

# estado de un enemigo que se ve
func _marcas(e: Node) -> int:
	return (1 if e.alert else 0) | (2 if e.model.frozen else 0) | (4 if e.frozen > 0.0 else 0) | (8 if e.burn > 0 else 0) | (16 if e.slowed > 0 else 0) \
		| (32 if e.sospecha > 0.12 else 0) | (64 if e.alert and not e.lo_ve else 0)

func _marca(e: Node, f: int) -> void:
	e.alert = f & 1 != 0
	e.model.alert = e.alert
	e.model.frozen = f & 2 != 0
	e.frozen = 1.0 if f & 4 else 0.0
	e.burn = 2 if f & 8 else 0
	e.slowed = 2 if f & 16 else 0
	e.sospecha = 0.5 if f & 32 else 0.0
	e.lo_ve = f & 64 == 0

## Cuenta lo que cambió en la historia desde la última vez: puertas, objetos, misiones, monedas.
func cuenta_ya() -> void:
	if not host:
		return
	if main.player.coins != _equipo:
		_equipo = main.player.coins
		red.avisa(["$", _equipo])
	if main.endless.on:
		return
	var f: Dictionary = Partida.comun(main)
	var d: Dictionary = {}
	for k in f:
		if f[k] != _dicho.get(k):
			d[k] = f[k]
	if not d.is_empty():
		_dicho = f
		red.avisa(["foto", d])

# ---------------------------------------------------------------- lo que cuenta el anfitrión
func nacio(e: Node) -> void:
	_numera(e, _sig)
	_sig += 1
	red.avisa(["nace", Partida.enemigo(e)])

func murio(e: Node) -> void:
	en.erase(e.id)
	red.avisa(["muere", e.id, cm(e.kb.x), cm(e.kb.z), e.model.doing, e.golpeo if e.golpeo != 0 else yo])

func quita(e: Node) -> void:
	en.erase(e.id)
	red.avisa(["quita", e.id])

func hace_enemigo(e: Node, metodo: String, a: Array) -> void:
	red.avisa(["b", e.id, metodo, cod(a)])

func eco(que: String, a: Array) -> void:
	red.avisa(["eco", que, cod(a)])

func aviso(e: Node, seg: float, para: Node) -> void:
	red.avisa(["av", e.id, snappedf(seg, 0.001), main.clave_de(para) if para != null else 0])

func dano(c: Companero, a: float, from: Vector3, src: Node, el: String, melee: bool, para: int, empuje: Vector3, fuerte: bool) -> void:
	red.avisa(["dano", snappedf(a, 0.01), cm(from.x), cm(from.z), src.id if is_instance_valid(src) and "id" in src else -1, el, melee, para, cm(empuje.x), cm(empuje.z), fuerte], c.red_id)

func moneda(c: Node3D) -> void:
	c.set_meta("id", _moneda)
	red.avisa(["c+", _moneda, cm(c.position.x), cm(c.position.z)])
	_moneda += 1

func escena(k: String) -> void:
	red.avisa(["cine", k])

func fin_escena(k: String) -> void:
	red.avisa(["cinefin", k])

func gano(cual: String) -> void:
	cuenta_ya()
	red.avisa(["gano", cual, main.freed, snappedf(main.play_time, 0.1), main.human_kills])

## A quién persigue un enemigo: el que tenga más cerca y en pie. No cambia por poca diferencia.
func elige_presa(e: Node) -> void:
	e.presa_t -= 1
	if e.presa_t > 0 and is_instance_valid(e.presa) and _sirve(e.presa):
		return
	e.presa_t = 12
	var mejor: Node3D = null
	var md: float = INF
	for j in [main.player] + companeros.values():
		if not _sirve(j):
			continue
		var d: float = j.global_position.distance_to(e.global_position) - (1.5 if j == e.presa else 0.0)
		if d < md:
			md = d
			mejor = j
	if mejor == null:
		mejor = main.player
	if mejor != e.presa:
		e.presa = mejor
		if not e.dead:
			e.model.look = mejor

func _sirve(j: Node) -> bool:
	return not j.dead and not main.a_salvo(j) and (j == main.player or not (j.escondido or j.ausente()))

# ---------------------------------------------------------------- lo que hace un invitado con los enemigos
## Un enemigo que mueve el anfitrión.
func mueve(e: Node, _delta: float) -> void:
	if e.dead or main.cine.active:
		return
	var hora: float = ahora(red.host_id) - ATRASO
	var r: Array = e.rastro.en(hora)
	if r.is_empty():
		return
	var v: Vector3 = e.rastro.velocidad(e.position, r[0], hora)
	v.y = 0.0
	e.position = Vector3(r[0].x, 0.0, r[0].z)
	e.rotation.y = r[1]
	e.model.vel = v if v.length() < 14.0 else Vector3.ZERO

func golpe(e: Node, a: float, from: Vector3, knock: float, stun: float) -> void:
	pide(["g", e.id, snappedf(a, 0.01), cm(from.x), cm(from.z), snappedf(knock, 0.01), snappedf(stun, 0.01)])
	var push: Vector3 = e.global_position - from
	push.y = 0.0
	e.model.hit(push, clampf(0.55 + a * 0.12, 0.6, 1.3))       # se dobla ya, sin esperar la respuesta
	e.pego_t = Time.get_ticks_msec()

func devolvi(e: Node, melee: bool) -> void:
	pide(["parry", e.id, melee])
	if melee:
		e.model.hit(e.global_position - main.player.global_position, 1.0)
		e.pego_t = Time.get_ticks_msec()

# ---------------------------------------------------------------- caídos
## Me bajaron: quedo en el piso hasta que alguien me levante.
func cai() -> void:
	main.cierra_todo()
	cuenta(["cae"])
	_dicho_yo = []
	_como_estoy()
	main.hud.say("Caíste. Un compañero puede levantarte: tiene que acercarse y apretar %s." % ("USAR" if main.hud.con_dedos() else "[E]"), 8.0)

## Cayó un compañero.
func cayo(c: Companero) -> void:
	main.hud.toast("CAÍDO", c.nombre)
	main.suena_en("me_duele", c.global_position, 8.0, 0.85)

## Al que se puede levantar desde aquí.
func caido_cerca() -> Companero:
	var mejor: Companero = null
	var md: float = REVIVE
	for c in presentes():
		var d: float = c.global_position.distance_to(main.player.global_position)
		if c.dead and d < md:
			md = d
			mejor = c
	return mejor

func levanta(c: Companero) -> void:
	if host:
		_levanta(c.clave, yo)
	else:
		pide(["revive", c.clave])

# el anfitrión comprueba que se pueda y lo cuenta
func _levanta(a: int, por: int) -> void:
	var c: Node = main.player if a == yo else companeros.get(a)
	var q: Node = main.player if por == yo else companeros.get(por)
	if c == null or q == null or not c.dead or q.dead or c.global_position.distance_to(q.global_position) > 3.4:
		return
	red.avisa(["arriba", a, por])
	arriba(a, por)

func arriba(a: int, por: int) -> void:
	if a == yo:
		main.player.levanta(maxf(30.0, main.player.mhp * 0.35))
		main.hud.say("%s te levantó. ¡Sigue!" % nombre_de(por), 3.5)
		_dicho_yo = []
	elif companeros.has(a):
		companeros[a].levanta()
		main.hud.say(("Levantaste a %s." % nombre_de(a)) if por == yo else ("%s levantó a %s." % [nombre_de(por), nombre_de(a)]), 3.0)
	main.sfx_ui("compra")

# ya no queda nadie en pie
func _todos_caidos(delta: float) -> void:
	if perdida or main.won or main.cine.active or not main.player.dead or presentes().any(func(c): return not c.dead):
		_cae_t = 0.0
		return
	_cae_t += delta
	if _cae_t > 0.6:
		red.avisa(["perdimos"])
		_perdimos()

func _perdimos() -> void:
	if not perdida:
		perdida = true
		main.perdio()

# ---------------------------------------------------------------- compras: las monedas son del equipo
func paga(precio: int, listo_: Callable) -> void:
	if host:
		if _cobra(precio):
			listo_.call()
		else:
			main.hud.say("Al equipo no le alcanzan las monedas.", 2.5)
		return
	if not _pagos.is_empty() and Time.get_ticks_msec() - _pago_ms < 2500:      # todavía no contesta la anterior: que un doble clic no pague dos veces
		return
	_pagos.clear()
	_pago_ms = Time.get_ticks_msec()
	_pago_n += 1
	_pagos[_pago_n] = listo_
	pide(["paga", _pago_n, precio])

func _cobra(precio: int) -> bool:
	if precio < 0 or main.player.coins < precio:
		return false
	main.player.coins -= precio
	cuenta_ya()
	return true

# ---------------------------------------------------------------- recibir
func llega_estado(de: int, s: Array) -> void:
	var c: Companero = por_id.get(de)
	if c != null and not s.is_empty():
		_reloj(de, int(s[0]))
		c.llega(s)

func llega_mundo(_de: int, x: Array) -> void:
	var h: int = x[0]
	_reloj(red.host_id, h)
	if not listo:
		return
	for q in x[1]:
		if not (q is Array) or q.size() < 6:
			continue
		var e: Node = en.get(int(q[0]))
		if e == null or e.dead:
			continue
		e.rastro.pon(h, Vector3(q[1], 0.0, q[2]) / 100.0, q[3] / 100.0, CADA_MUNDO * 1000 / 60)
		e.hp = q[4] / 10.0
		_marca(e, int(q[5]))
		e.model.gait = str(q[6]) if q.size() > 6 and Rig.clips.has(str(q[6])) else ""

func llega_aviso(de: int, x: Array) -> void:
	match x[0]:
		"p":
			if por_id.has(de):
				_de_uno(por_id[de], x[1])
		"a":
			if host and por_id.has(de):
				_pedido(por_id[de], x[1])
		"e":
			if not host:
				_aviso(x[1])

# lo que hace otro jugador y se ve
func _de_uno(c: Companero, q: Array) -> void:
	match q[0]:
		"golpe":
			c.golpea()
			main.suena_en(Sonidos.golpe(c.arma), c.global_position)
		"tiro":
			c.dispara(dec(q[1]))
		"dolor":
			c.model.hit(Vector3(sin(c.yaw), 0, cos(c.yaw)), 0.8)
		"para":
			main.hazards.choque(c.choque(), Color(1.0, 0.86, 0.5), 26 if q[1] else 10, 0.9)
			main.sfx_lejos("parry" if q[1] else "guardia_metal", c.global_position)
		"mag":
			if main.endless.on:
				main.endless.armory.ajeno(c, str(q[1]), dec(q[2]), float(q[3]))
		"cae":
			pass

# lo que pide un invitado
func _pedido(c: Companero, q: Array) -> void:
	match q[0]:
		"mundo":
			red.avisa(["mundo", Partida.todo(main)], c.red_id)
			_cargaron[c.red_id] = true
			if _arranca:                      # terminó de cargar cuando la escena inicial ya había empezado
				red.avisa(["cine" if main.cine.active and main.cine.kind == "inicio" else "cinefin", "inicio"], c.red_id)
		"haz":
			if not c.dead:
				main.haz(str(q[1]), dec(q[2]), c.clave)
		"g":
			var e: Node = en.get(int(q[1]))
			if e != null and not e.dead:
				e.golpeo = c.clave
				var a: float = clampf(float(q[2]), 0.0, 5000.0)
				e.take_damage(a, Vector3(q[3], 0.0, q[4]) / 100.0, clampf(float(q[5]), 0.0, 20.0), clampf(float(q[6]), 0.0, 3.0))
				if not e.dead:
					e.golpeo = 0
					main.se_queja(e, -7.0)
		"parry":
			var e: Node = en.get(int(q[1]))
			if e != null and not e.dead:
				e.golpeo = c.clave
				e.parried(q[2] == true, c)
				if not e.dead:
					e.golpeo = 0
		"pagina":
			var e: Node = en.get(int(q[1]))
			if e != null and e.has_method("rompe"):
				e.rompe(int(q[2]), c)
		"ruido":
			main.ruido(c.global_position)
		"efecto":
			var e: Node = en.get(int(q[1]))
			if e != null and not e.dead and main.endless.on:
				main.endless.armory._efecto(e, str(q[2]), clampf(float(q[3]), 0.0, 240.0))
		"arrastra":
			var e: Node = en.get(int(q[1]))
			if e != null and not e.dead:
				e.move_and_collide(Vector3(clampf(float(q[2]), -30.0, 30.0), 0.0, clampf(float(q[3]), -30.0, 30.0)) / 100.0)
		"c":
			main.toma_moneda(int(q[1]))
		"paga":
			red.avisa(["pagado", q[1], _cobra(int(q[2]))], c.red_id)
		"revive":
			_levanta(int(q[1]), c.clave)
		"caja":
			main.endless.pide_caja(int(q[1]), c)

# lo que cuenta el anfitrión
func _aviso(q: Array) -> void:
	if q[0] == "mundo":
		_golpes.clear()
		Partida.pon_todo(main, q[1])
		if not listo:
			listo = true
			main.hud.msg_t = 0.01
			main.entro()
		return
	if not listo:
		return
	match q[0]:
		"r":
			var e: Node = en.get(int(q[1]))
			if e == null or e.dead or not CUERPO.has(q[2]):
				return
			if q[2] == "hit":
				if Time.get_ticks_msec() - e.pego_t < 600:      # ese golpe es mío: ya se vio
					return
				main.se_queja(e, -7.0)
			e.model.callv(q[2], dec(q[3]))
		"b":
			var e: Node = en.get(int(q[1]))
			if e != null and e.para_todos().has(q[2]):
				e.callv(q[2], dec(q[3]))
		"av":
			var e: Node = en.get(int(q[1]))
			if e == null:
				return
			if int(q[3]) == yo and float(q[2]) > 0.0:
				_vence[int(q[1])] = Time.get_ticks_usec() + int(float(q[2]) * 1000000.0)
			main.on_aviso(e, float(q[2]), main.player if int(q[3]) == yo else companeros.get(int(q[3])))
		"dano":
			# el golpe tiene que caer cuando prometió el brillo del arma, llegue antes o después: si no, el parry dependería de la conexión
			var ya: int = Time.get_ticks_usec()
			var vence: int = _vence.get(int(q[4]), 0)
			if vence > ya:
				_golpes.append([vence, q])
			else:
				_me_pegan(q, vence if ya - vence < 300_000 else 0)
		"nace":
			Partida.nace(main, q[1], false)
		"muere":
			var e: Node = en.get(int(q[1]))
			if e != null and not e.dead:
				en.erase(e.id)
				e.kb = Vector3(q[2], 0.0, q[3]) / 100.0
				e.fall = str(q[4]) if Rig.clips.has(str(q[4])) else ""
				e.golpeo = 0 if int(q[5]) == yo else int(q[5])
				e.die()
		"quita":
			var e: Node = en.get(int(q[1]))
			if e != null:
				en.erase(e.id)
				main.enemies.erase(e)
				e.leave()
				main.attic.se_van()
		"eco":
			if ECOS.has(q[1]):
				main.callv(q[1], dec(q[2]))
		"c+":
			main._coin(Vector3(q[2] / 100.0, 0.5, q[3] / 100.0), int(q[1]))
		"c-":
			main.tomaron_moneda(int(q[1]))
		"$":
			main.player.coins = int(q[1])
		"foto":
			Partida.pon(main, q[1], false)
		"comiste":
			main.comio(int(q[1]))
		"pagado":
			var f: Callable = _pagos.get(int(q[1]), Callable())
			_pagos.erase(int(q[1]))
			if q[2] != true:
				main.hud.say("Al equipo no le alcanzan las monedas.", 2.5)
			elif f.is_valid():
				f.call()
		"arriba":
			arriba(int(q[1]), int(q[2]))
		"cine":
			_arranca = true
			if q[1] == "inicio" and main.cine.active and main.cine.kind == "inicio":       # ya la tengo, a oscuras
				return
			main.cierra_todo()
			main.cine.play(str(q[1]), main._boss_ready if q[1] == "llegada" else Callable())
		"cinefin":
			if main.cine.active and main.cine.kind == q[1]:
				main.cine.stop()
		"gano":
			main.freed = int(q[2])
			main.play_time = float(q[3])
			main.human_kills = int(q[4])
			main.gana(str(q[1]))
		"perdimos":
			_perdimos()
		"z":
			main.endless.oye(q)

func _me_pegan(q: Array, cuando: int) -> void:
	var p: CharacterBody3D = main.player
	main.player.hurt(float(q[1]), Vector3(q[2], 0.0, q[3]) / 100.0, en.get(int(q[4])), str(q[5]), q[6] == true, int(q[7]), Vector3(q[8], 0.0, q[9]) / 100.0, q[10] == true, cuando)

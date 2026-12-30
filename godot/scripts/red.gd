class_name Red
extends Node
## La conexión entre los que juegan juntos. Hay una sola y cuelga de la raíz: sigue viva cuando se vuelve a armar la escena.
## En línea usa las salas del servidor del juego (server/server.js); en Wi-Fi, la sala que abre el anfitrión (relevo.gd). Las dos hablan igual:
##   p  lo que hace uno, para todos          a  un pedido al anfitrión
##   e  un aviso del anfitrión               w  cómo está el mundo, del anfitrión, varias veces por segundo
## Cada mensaje lleva en "v" una lista de avisos cortos, ["nombre", datos...], que se juntan y salen de una vez.
## Aquí se resuelve la sala (quién está, empezar, cortes); los avisos de la partida se le pasan a coop.gd.

signal cambio                     # cambió la sala o la conexión

const VERSION_SALA := 6           # la que pide el servidor
const PROTO := 1                  # la de este juego: hay que subirla cuando cambian los avisos
const MAXP := 6
const PUERTO := 47047             # sala por Wi-Fi
const PUERTO_BUSCA := 47061       # y para encontrarla
const PREGUNTA := "CARNE?1"
const RESPUESTA := "CARNE!1"
const CADA := 0.030               # segundos entre envíos
const INTENTOS := 25              # para despertar al servidor
const VUELTAS := 6                # para volver a entrar si se corta
const COLORES := [Color(1.0, 0.72, 0.30), Color(0.42, 0.80, 1.0), Color(0.62, 0.92, 0.45), Color(0.95, 0.55, 0.95), Color(0.94, 0.94, 0.90), Color(1.0, 0.40, 0.34)]

static var uno: Red = null
static var solo_aqui: bool = false        # las pruebas no salen de este aparato: así Windows no pregunta por el cortafuegos

var fase: String = ""             # "" | despierta | conecta | sala | vuelve
var error: String = ""            # por qué no se pudo o se cerró
var intento: int = 0
var en_wifi: bool = false
var soy_host: bool = false
var codigo: String = ""
var id: int = 0
var host_id: int = 0
var clave: int = 0                # me reconoce si me corto y vuelvo
var nombre: String = ""
var aspecto: Dictionary = {}      # cómo me ven los demás: piel, sombrero y título del Endless
var lugares: int = MAXP           # cuántos caben en esta sala
var jugadores: Dictionary = {}    # id -> {n, x, clave, look, ok, t}
var empezada: bool = false
var modo: String = ""             # facil, normal, dificil, pesadilla o endless
var partida: int = 0              # se cuenta cada vez que se empieza: lo que llega de una anterior no vale
var por_empezar: bool = false     # llegó la orden y la escena todavía no la cumplió
var tarde: bool = false           # entré con la partida ya empezada
var ping: int = 0
var cerca: Dictionary = {}        # salas en mi Wi-Fi: dirección -> {c, n, j, e, p, t}
var relevo: Relevo = null
var quien: Object = null          # coop.gd, que atiende la partida

var _ws: WebSocketPeer = null
var _yendo: Array = []            # conexiones que se están despidiendo: [ws, segundos]
var _url: String = ""
var _entra: Dictionary = {}       # con qué se pidió entrar
var _saludo: bool = false
var _t: float = 0.0
var _espera: float = 0.0
var _sale_t: float = 0.0
var _ping_t: float = 0.0
var _http: HTTPRequest = null
var escena: bool = false          # esta partida abre con la escena inicial (solo la primera de la sala, no al reintentar)
var _vista: bool = false
var _busco: PacketPeerUDP = null
var _busca_t: float = 0.0
var _cola: Array = []             # lo que llega mientras la escena se arma
var _junta: Dictionary = {"p": [], "a": [], "e": []}
var _para: Dictionary = {}        # avisos para uno solo: id -> lista
var _estado: Variant = null       # el último estado propio que falta mandar

static func pide() -> Red:
	if uno == null:
		uno = Red.new()
		(Engine.get_main_loop() as SceneTree).root.add_child.call_deferred(uno)
	return uno

static func hay() -> bool:
	return uno != null and uno.fase in ["sala", "vuelve"]

static func oye_en() -> String:
	return "127.0.0.1" if solo_aqui else "*"

static func limpia(n: String) -> String:
	var o: String = ""
	for c in n:
		if c.unicode_at(0) >= 32 and not (c in "<>&\"'`\\"):
			o += c
	while o.contains("  "):
		o = o.replace("  ", " ")
	o = o.strip_edges().left(16)
	return o if o != "" else "Cerdo"

func _init() -> void:
	name = "Red"
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 1000              # después de todos: lo que se hizo en este cuadro sale en este cuadro
	clave = 1 + randi() % 0x3FFFFFFF

func _exit_tree() -> void:
	sal()
	if uno == self:
		uno = null

# ---------------------------------------------------------------- entrar y salir
func crea(n: String, wifi: bool) -> void:
	_prepara(n, wifi)
	soy_host = true
	_entra = {"t": "create", "name": nombre, "v": VERSION_SALA, "max": MAXP}
	if not wifi:
		_despierta()
		return
	relevo = Relevo.new()
	add_child(relevo)
	if relevo.abre(PUERTO, PUERTO_BUSCA):
		_conecta("ws://127.0.0.1:%d/ws" % relevo.puerto)
	else:
		_corta("No se pudo abrir la sala en este aparato. Revisa que otro programa no esté usando la red.")

func une(n: String, cod: String) -> void:
	_prepara(n, false)
	_entra = {"t": "join", "code": cod.to_upper().strip_edges(), "name": nombre, "v": VERSION_SALA}
	_despierta()

## Por Wi-Fi: la dirección del anfitrión, "192.168.1.20" o "192.168.1.20:47048".
func une_en(n: String, dir: String) -> void:
	_prepara(n, true)
	_entra = {"t": "join", "code": "", "name": nombre, "v": VERSION_SALA}
	dir = dir.strip_edges()
	var p: PackedStringArray = dir.split(":")
	if not p[0].is_valid_ip_address() or p.size() > 2 or (p.size() == 2 and not p[1].is_valid_int()):
		_corta("Esa dirección no sirve. Se parece a 192.168.1.20 y la ve el anfitrión en su pantalla.")
		return
	_conecta("ws://%s:%d/ws" % [p[0], int(p[1]) if p.size() == 2 else PUERTO])

func _prepara(n: String, wifi: bool) -> void:
	_vista = false
	sal()
	nombre = limpia(n)
	en_wifi = wifi
	error = ""

## Se va de la sala. Si es el anfitrión, la sala se cierra para todos.
func sal() -> void:
	if _ws != null and _ws.get_ready_state() == WebSocketPeer.STATE_OPEN and fase == "sala":
		if not soy_host:
			pedido(["adios"])
		_manda_todo()
		_yendo.append([_ws, 0.4])
		_ws = null
	_corta("")

func _corta(por: String) -> void:
	var antes: String = fase
	if _ws != null:
		_ws.close()
		_ws.poll()
		_ws = null
	if _http != null:
		_http.queue_free()
		_http = null
	if relevo != null:
		relevo.cierra()
		relevo = null
	busca(false)
	fase = ""
	error = por
	soy_host = false
	codigo = ""
	id = 0
	host_id = 0
	intento = 0
	jugadores = {}
	empezada = false
	por_empezar = false
	tarde = false
	_cola.clear()
	_junta = {"p": [], "a": [], "e": []}
	_para = {}
	_estado = null
	if antes != "" or por != "":
		cambio.emit()

# ---------------------------------------------------------------- conexión
## El servidor gratuito se duerme cuando nadie lo usa: primero se lo despierta, y puede tardar hasta un minuto.
func _despierta() -> void:
	var s: String = Red.servidor()
	fase = "despierta" if fase != "vuelve" else fase
	intento += 1
	_http = HTTPRequest.new()
	_http.timeout = 20.0
	_http.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_http)
	_http.request_completed.connect(_desperto)
	if _http.request(s + "/health") != OK:
		_desperto(HTTPRequest.RESULT_CANT_CONNECT, 0, PackedStringArray(), PackedByteArray())
	cambio.emit()

static func servidor() -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sala="):
			return a.substr(7).trim_suffix("/")
	return "https://el-carnicero-1.onrender.com"

func _desperto(res: int, http: int, _h: PackedStringArray, _b: PackedByteArray) -> void:
	if _http == null:
		return
	_http.queue_free()
	_http = null
	if res == HTTPRequest.RESULT_SUCCESS and http == 200:
		_conecta(Red.servidor().replace("https://", "wss://").replace("http://", "ws://") + "/ws")
	elif intento >= INTENTOS or (intento >= 3 and res in [HTTPRequest.RESULT_CANT_RESOLVE, HTTPRequest.RESULT_CANT_CONNECT]):
		_corta("No se pudo llegar al servidor. Revisa tu internet, o juega por Wi-Fi: no lo necesita.")
	else:
		_espera = 4.0

func _conecta(u: String) -> void:
	_url = u
	_ws = WebSocketPeer.new()
	_ws.inbound_buffer_size = 1 << 19
	_ws.outbound_buffer_size = 1 << 19
	_ws.max_queued_packets = 8192
	_ws.heartbeat_interval = 8.0
	_saludo = false
	_t = 0.0
	if fase != "vuelve":
		fase = "conecta"
	if _ws.connect_to_url(u) != OK:
		_se_corto()
	cambio.emit()

func _se_corto() -> void:
	_ws = null
	if fase == "sala" and not soy_host:         # estaba jugando: se intenta volver a entrar con la misma clave
		fase = "vuelve"
		intento = 0
		_entra = {"t": "join", "code": codigo, "name": nombre, "v": VERSION_SALA}
	if fase == "vuelve":
		intento += 1
		if intento > VUELTAS:
			_corta("Se cortó la conexión.")
		else:
			_espera = 2.5
			cambio.emit()
	elif soy_host and fase == "sala":
		_corta("Se cortó la conexión.")
	else:
		_corta("No se pudo entrar. %s" % ("Tienen que estar los dos en la misma Wi-Fi, y el anfitrión permitir el juego si Windows lo pregunta." if en_wifi else "Inténtalo otra vez en un momento."))

func _process(d: float) -> void:
	_busca(d)
	for q in _yendo.duplicate():            # la despedida tiene que alcanzar a salir antes de cerrar
		q[1] -= d
		q[0].poll()
		if q[1] <= 0.0:
			q[0].close()
			q[0].poll()
			_yendo.erase(q)
	if fase == "":
		return
	if _espera > 0.0:
		_espera -= d
		if _espera <= 0.0:
			if fase == "vuelve":
				_conecta(_url)
			else:
				_despierta()
	if _ws == null:
		return
	_t += d
	_ws.poll()
	match _ws.get_ready_state():
		WebSocketPeer.STATE_OPEN:
			if not _saludo:
				_saludo = true
				_ws.send_text(JSON.stringify(_entra))
			while _ws != null and _ws.get_available_packet_count() > 0:
				_lee(_ws.get_packet().get_string_from_utf8())
		WebSocketPeer.STATE_CLOSED:
			_se_corto()
		WebSocketPeer.STATE_CONNECTING:
			if _t > (12.0 if en_wifi else 40.0):
				_ws.close()
				_se_corto()
	if _ws == null or fase != "sala":
		return
	if not soy_host and host_id != 0 and not jugadores.get(host_id, {}).get("ok", false) and _t > 9.0:
		_corta("Esa sala es de la versión anterior del juego. Pídele que abra una desde esta.")
		return
	_ping_t -= d
	if _ping_t <= 0.0:
		_ping_t = 2.0
		_ws.send_text("{\"t\":\"ping\",\"c\":%d}" % Time.get_ticks_msec())
	_sale_t -= d
	if _sale_t <= 0.0:
		_sale_t = CADA
		_manda_todo()

# ---------------------------------------------------------------- mandar
## Lo que hago yo, para que lo vean todos.
func todos(q: Array) -> void:
	_junta.p.append(q)

## Dónde y cómo estoy.
func estoy(s: Array) -> void:
	_estado = s

## Algo que decide el anfitrión.
func pedido(q: Array) -> void:
	_junta.a.append(q)

## Aviso del anfitrión, a todos o a uno.
func avisa(q: Array, a: int = 0) -> void:
	if a == 0:
		_junta.e.append(q)
	else:
		if not _para.has(a):
			_para[a] = []
		_para[a].append(q)

func mundo(h: int, e: Array) -> void:
	if _ws != null and fase == "sala":
		_ws.send_text(JSON.stringify({"t": "w", "g": partida, "h": h, "e": e}))

func _manda_todo() -> void:
	if _ws == null:
		return
	for a in _para:
		_en_partes({"t": "e", "g": partida, "to": a}, _para[a])
	_para = {}
	if not _junta.e.is_empty():
		_en_partes({"t": "e", "g": partida}, _junta.e)
		_junta.e = []
	if not _junta.a.is_empty():
		_en_partes({"t": "a", "g": partida}, _junta.a)
		_junta.a = []
	if _estado != null or not _junta.p.is_empty():
		var m: Dictionary = {"t": "p", "g": partida}
		if _estado != null:
			m["s"] = _estado
			_estado = null
		_en_partes(m, _junta.p)
		_junta.p = []

# el servidor no acepta mensajes de más de 64 KB: los avisos largos van en varios
func _en_partes(m: Dictionary, v: Array) -> void:
	var parte: Array = []
	var largo: int = 0
	for q in v:
		var l: int = JSON.stringify(q).length() if v.size() > 60 else 100
		if largo + l > 40000 and not parte.is_empty():
			m["v"] = parte
			_ws.send_text(JSON.stringify(m))
			parte = []
			largo = 0
		parte.append(q)
		largo += l
	if not parte.is_empty():
		m["v"] = parte
	else:
		m.erase("v")
	_ws.send_text(JSON.stringify(m))

# ---------------------------------------------------------------- recibir
func _lee(t: String) -> void:
	var j := JSON.new()
	if j.parse(t) != OK or not (j.data is Dictionary):
		return
	var m: Dictionary = j.data
	match m.get("t"):
		"pong":
			ping = Time.get_ticks_msec() - int(m.get("c", 0))
		"err":
			var por: String = str(m.get("m", "No se pudo entrar."))
			_corta(por.replace("codigo", "código").replace("esta llena (maximo", "está llena (máximo").replace("esta lleno, intenta mas", "está lleno, intenta más"))
		"joined":
			_dentro(m)
		"peer":
			var i: int = int(m.get("i", 0))
			jugadores[i] = {"n": Red.limpia(str(m.get("n", ""))), "x": int(m.get("x", 0)) % MAXP, "clave": 0, "look": {}, "ok": false, "t": Time.get_ticks_msec()}
			cambio.emit()
		"left":
			_se_fue(int(m.get("i", 0)))
		"hostleft":
			_corta("El anfitrión cerró la sala.")
		"p", "a", "e", "w":
			var de: int = int(m.get("i", host_id)) if m.t in ["p", "a"] else host_id
			if not jugadores.has(de):
				return
			if m.get("v") is Array:
				for q in m.v:
					if q is Array and not q.is_empty() and q[0] is String:
						if not _de_sala(de, m.t, q):
							_pasa(int(m.get("g", 0)), "aviso", de, [m.t, q])
			if m.t == "p" and m.get("s") is Array:
				_pasa(int(m.get("g", 0)), "estado", de, m.s)
			elif m.t == "w" and m.get("e") is Array:
				_pasa(int(m.get("g", 0)), "mundo", de, [int(m.get("h", 0)), m.e])

func _dentro(m: Dictionary) -> void:
	var volvi: bool = fase == "vuelve"
	fase = "sala"
	intento = 0
	_t = 0.0
	id = int(m.get("id", 0))
	host_id = int(m.get("hostId", 0))
	codigo = str(m.get("code", ""))
	soy_host = m.get("host", false) == true
	lugares = clampi(int(m.get("max", 4)), 2, MAXP)          # un servidor viejo no lo dice: ahí caben 4
	jugadores = {}
	for p in m.get("players", []):
		if p is Dictionary:
			jugadores[int(p.get("i", 0))] = {"n": Red.limpia(str(p.get("n", ""))), "x": int(p.get("x", 0)) % MAXP, "clave": 0, "look": {}, "ok": false, "t": Time.get_ticks_msec()}
	if not jugadores.has(id):
		_corta("El servidor respondió algo raro.")
		return
	jugadores[id].merge({"ok": true, "clave": clave, "look": aspecto}, true)
	if not soy_host:
		pedido(["hola", PROTO, clave, aspecto, volvi, Parche.Arranque.puesto])
		_manda_todo()
	cambio.emit()

func _se_fue(i: int) -> void:
	if not jugadores.has(i):
		return
	var q: Dictionary = jugadores[i]
	jugadores.erase(i)
	if quien != null and q.ok:
		quien.se_fue(i, q)
	cambio.emit()

# los avisos de la sala, que se atienden aquí. Devuelve false si es de la partida.
func _de_sala(de: int, t: String, q: Array) -> bool:
	match [t, q[0]]:
		["a", "hola"]:
			if not soy_host or q.size() < 4:
				return true
			if int(q[1]) != PROTO:
				avisa(["version", PROTO], de)
				return true
			var suyo: int = int(q[5]) if q.size() > 5 else 0
			if suyo != Parche.Arranque.puesto:
				avisa(["arreglo", Parche.Arranque.puesto], de)
				return true
			for i in jugadores.keys():             # el mismo de antes, que se había cortado
				if i != de and jugadores[i].clave == int(q[2]):
					var viejo: Dictionary = jugadores[i]
					jugadores.erase(i)
					if quien != null:
						quien.se_fue(i, viejo)
			jugadores[de].merge({"ok": true, "clave": int(q[2]), "look": q[3] if q[3] is Dictionary else {}}, true)
			_presenta()
			if empezada:
				avisa(["empieza", modo, partida, true], de)
			cambio.emit()
		["a", "adios"]:
			if quien != null and jugadores[de].ok:
				quien.se_despide(de)
		["a", "aspecto"]:
			if soy_host and q.size() > 1 and q[1] is Dictionary:
				jugadores[de].look = q[1]
				_presenta()
		["e", "version"]:
			_corta("El anfitrión tiene %s del juego. Los dos necesitan la misma." % ("una versión más nueva" if q.size() > 1 and int(q[1]) > PROTO else "una versión más vieja"))
		["e", "arreglo"]:
			var otro: int = int(q[1]) if q.size() > 1 else 0
			_corta("El anfitrión tiene un arreglo más nuevo del juego. Espera un minuto en la portada, cierra el juego y vuelve a abrirlo." if otro > Parche.Arranque.puesto
				else "Tu juego tiene un arreglo más nuevo que el del anfitrión. Quien creó la sala tiene que esperar un minuto en la portada, cerrar el juego y volver a abrirlo.")
		["e", "gente"]:
			for g in (q[1] if q.size() > 1 and q[1] is Array else []):
				if g is Array and g.size() >= 5 and jugadores.has(int(g[0])):
					jugadores[int(g[0])].merge({"ok": true, "x": int(g[1]) % MAXP, "clave": int(g[3]), "look": g[4] if g[4] is Dictionary else {}}, true)
			if quien != null:
				quien.gente()
			cambio.emit()
		["e", "empieza"]:
			if q.size() < 3 or int(q[2]) == partida:      # volví a entrar a la misma
				if quien != null:
					quien.volvi()
				return true
			modo = str(q[1])
			partida = int(q[2])
			empezada = true
			tarde = q.size() > 3 and q[3] == true
			escena = q.size() > 4 and q[4] == true
			_empieza()
		["e", "sala"]:                                    # el anfitrión llevó a todos de vuelta a la sala
			empezada = false
			cambio.emit()
		_:
			return false
	return true

# el anfitrión les cuenta a todos quién es quién
func _presenta() -> void:
	var l: Array = []
	for i in jugadores:
		var q: Dictionary = jugadores[i]
		if q.ok:
			l.append([i, q.x, q.n, q.clave, q.look])
	avisa(["gente", l])
	if quien != null:
		quien.gente()

## El anfitrión empieza (o vuelve a empezar) para todos.
func empieza(m: String) -> void:
	if not soy_host or fase != "sala":
		return
	modo = m
	partida = partida + 1 if partida > 0 else 1 + randi() % 100000
	empezada = true
	tarde = false
	if relevo != null:
		relevo.empezada = true
	escena = modo != "endless" and not _vista
	_vista = _vista or escena
	avisa(["empieza", modo, partida, false, escena])
	_manda_todo()
	_empieza()

func _empieza() -> void:
	por_empezar = true
	quien = null
	_cola.clear()
	cambio.emit()

func a_la_sala() -> void:
	if soy_host and empezada:
		empezada = false
		if relevo != null:
			relevo.empezada = false
		avisa(["sala"])
		_manda_todo()
		cambio.emit()

func pon_aspecto(a: Dictionary) -> void:
	if a == aspecto:
		return
	aspecto = a
	if fase == "sala":
		jugadores[id].look = a
		if soy_host:
			_presenta()
		else:
			pedido(["aspecto", a])

# ---------------------------------------------------------------- lo de la partida, para coop.gd
func _pasa(g: int, que: String, de: int, x: Variant) -> void:
	if g != partida or not empezada:
		return
	if quien != null:
		quien.call("llega_" + que, de, x)
	elif que != "estado" and _cola.size() < 6000:
		_cola.append([que, de, x])

## coop.gd está listo: se le entrega lo que llegó mientras se armaba la escena.
func atiende(c: Object) -> void:
	quien = c
	var l: Array = _cola
	_cola = []
	for q in l:
		quien.call("llega_" + q[0], q[1], q[2])

func otros() -> Array:
	return jugadores.keys().filter(func(i): return i != id and jugadores[i].ok)

# ---------------------------------------------------------------- salas en mi Wi-Fi
func busca(si: bool) -> void:
	if si == (_busco != null):
		return
	cerca = {}
	if si:
		_busco = PacketPeerUDP.new()
		_busco.set_broadcast_enabled(true)
		_busca_t = 0.0
		if _busco.bind(0, Red.oye_en()) != OK:
			_busco = null
	else:
		_busco.close()
		_busco = null

func _busca(d: float) -> void:
	if _busco == null:
		return
	_busca_t -= d
	if _busca_t <= 0.0:
		_busca_t = 1.0
		for dir in (["127.0.0.1"] if solo_aqui else ["255.255.255.255"] + Red.direcciones().map(func(a): return a.rsplit(".", true, 1)[0] + ".255")):
			_busco.set_dest_address(dir, PUERTO_BUSCA)
			_busco.put_packet(PREGUNTA.to_ascii_buffer())
	var cambia: bool = false
	for i in range(16):
		if _busco.get_available_packet_count() <= 0:
			break
		var t: String = _busco.get_packet().get_string_from_utf8()
		var dir: String = _busco.get_packet_ip()
		var j := JSON.new()
		if not t.begins_with(RESPUESTA) or t.length() > 300 or j.parse(t.trim_prefix(RESPUESTA)) != OK or not (j.data is Dictionary):
			continue
		var s := {"c": str(j.data.get("c", "")).left(4), "n": Red.limpia(str(j.data.get("n", ""))), "j": int(j.data.get("j", 1)), "e": j.data.get("e") == true, "p": clampi(int(j.data.get("p", PUERTO)), 1, 65535)}
		# el mismo aparato puede contestar por varias direcciones: se muestra una vez
		for otra in cerca.keys():
			if otra != dir and cerca[otra].c == s.c and cerca[otra].n == s.n:
				dir = otra
		cambia = cambia or not cerca.has(dir) or cerca[dir].j != s.j or cerca[dir].e != s.e or cerca[dir].c != s.c
		s["t"] = Time.get_ticks_msec()
		cerca[dir] = s
	for dir in cerca.keys():
		if Time.get_ticks_msec() - int(cerca[dir].t) > 4500:
			cerca.erase(dir)
			cambia = true
	if cambia:
		cambio.emit()

## Las direcciones de este aparato en la red de la casa, las más probables primero.
static func direcciones() -> Array:
	var l: Array = []
	for a in IP.get_local_addresses():
		var p: PackedStringArray = a.split(".")
		if p.size() == 4 and (a.begins_with("192.168.") or a.begins_with("10.") or (p[0] == "172" and int(p[1]) >= 16 and int(p[1]) <= 31)):
			l.append(a)
	l.sort_custom(func(a, b): return _peso(a) < _peso(b))
	return l

static func _peso(a: String) -> int:
	return 0 if a.begins_with("192.168.") else (1 if a.begins_with("10.") else 2)

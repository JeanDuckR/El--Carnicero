class_name Relevo
extends Node
## La sala dentro del propio aparato: sirve para jugar en la misma Wi-Fi, sin internet. Hace lo mismo que la parte de salas
## de server/server.js, pero con una sola sala. También le contesta a quien pregunta en la red si hay alguna (Red.busca).

const LETRAS := "ABCDEFGHJKLMNPQRSTUVWXYZ"
const MAX_TEXTO := 65536
const POR_SEGUNDO := 200          # mensajes que se le aceptan a cada uno, igual que en el servidor

var puerto: int = 0
var codigo: String = ""
var empezada: bool = false        # lo pone el anfitrión: se ve en la lista de salas
var _oye: TCPServer = TCPServer.new()
var _voz: PacketPeerUDP = null
var _gente: Array = []            # {ws, id, n, x, dentro, t, cuenta, seg}
var _sig: int = 1
var _jefe: int = 0                # id del anfitrión
var _cierra_t: float = 0.0

func _init() -> void:
	name = "Relevo"
	process_mode = Node.PROCESS_MODE_ALWAYS

func abre(desde: int, busca: int) -> bool:
	for p in range(desde, desde + 8):
		if _oye.listen(p, Red.oye_en()) == OK:
			puerto = p
			break
	if puerto == 0:
		return false
	for i in range(4):
		codigo += LETRAS[randi() % LETRAS.length()]
	_voz = PacketPeerUDP.new()
	_voz.set_broadcast_enabled(true)       # en Android, además, hace que la antena no bote los mensajes para todos
	if _voz.bind(busca, Red.oye_en()) != OK:
		_voz = null                        # ya hay otra sala en este aparato: a esta se entra escribiendo la dirección
	return true

## Avisa que la sala se cerró, deja de recibir gente y se borra sola cuando el aviso ya salió.
func cierra() -> void:
	if _cierra_t > 0.0:
		return
	_cierra_t = 1.0
	_oye.stop()
	if _voz != null:
		_voz.close()
		_voz = null
	for q in _gente:
		if q.id != _jefe:
			_di(q, {"t": "hostleft"})
	_jefe = 0

func _exit_tree() -> void:
	for q in _gente:
		q.ws.close()
	_oye.stop()

func dentro() -> Array:
	return _gente.filter(func(q): return q.dentro)

func _process(d: float) -> void:
	if _cierra_t > 0.0:
		_cierra_t -= d
		for q in _gente:
			q.ws.poll()
		if _cierra_t <= 0.0:
			queue_free()
		return
	while _oye.is_connection_available():
		var s: StreamPeerTCP = _oye.take_connection()
		if _gente.size() >= Red.MAXP * 3:
			s.disconnect_from_host()
			continue
		s.set_no_delay(true)
		var ws := WebSocketPeer.new()
		ws.inbound_buffer_size = 1 << 19
		ws.outbound_buffer_size = 1 << 19
		ws.max_queued_packets = 4096
		ws.heartbeat_interval = 8.0
		if ws.accept_stream(s) == OK:
			_gente.append({"ws": ws, "id": _sig, "n": "", "x": 0, "dentro": false, "t": Time.get_ticks_msec(), "cuenta": 0, "seg": 0})
			_sig += 1
	for q in _gente.duplicate():
		_atiende(q)
	_contesta()

func _atiende(q: Dictionary) -> void:
	var ws: WebSocketPeer = q.ws
	ws.poll()
	var ahora: int = Time.get_ticks_msec()
	match ws.get_ready_state():
		WebSocketPeer.STATE_OPEN:
			while ws.get_available_packet_count() > 0:
				var b: PackedByteArray = ws.get_packet()
				if ahora - q.seg > 1000:
					q.seg = ahora
					q.cuenta = 0
				q.cuenta += 1
				if b.size() <= MAX_TEXTO and q.cuenta <= POR_SEGUNDO:
					_lee(q, b.get_string_from_utf8())
		WebSocketPeer.STATE_CONNECTING:
			if ahora - q.t > 6000:
				ws.close()
				_gente.erase(q)
		WebSocketPeer.STATE_CLOSED:
			_gente.erase(q)
			_sale(q)

func _di(q: Dictionary, m: Variant) -> void:
	if q.ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
		q.ws.send_text(m if m is String else JSON.stringify(m))

func _a_todos(m: Variant, menos: int = 0) -> void:
	var t: String = m if m is String else JSON.stringify(m)
	for q in dentro():
		if q.id != menos:
			_di(q, t)

func _lee(q: Dictionary, t: String) -> void:
	var j := JSON.new()
	if j.parse(t) != OK or not (j.data is Dictionary) or not (j.data.get("t") is String):
		return
	var m: Dictionary = j.data
	if m.t == "ping":
		_di(q, {"t": "pong", "c": m.get("c")})
		return
	if not q.dentro:
		if m.t in ["create", "join"]:
			_entra(q, m)
		return
	match m.t:
		"w":
			if q.id == _jefe:
				_a_todos(t, q.id)
		"e":
			if q.id == _jefe:
				if m.get("to"):
					for o in dentro():
						if o.id == int(m.to):
							_di(o, t)
				else:
					_a_todos(t, q.id)
		"p":
			_a_todos(_con_id(t, q.id), q.id)
		"a":
			for o in dentro():
				if o.id == _jefe:
					_di(o, _con_id(t, q.id))

# el número de quien lo manda va al final: si el texto ya traía uno, vale este
func _con_id(t: String, id: int) -> String:
	return t.strip_edges().trim_suffix("}") + ",\"i\":%d}" % id

func _entra(q: Dictionary, m: Dictionary) -> void:
	var ya: Array = dentro()
	if m.t == "create" and _jefe != 0:
		_di(q, {"t": "err", "m": "En este aparato ya hay una sala."})
		return
	if m.t == "join":
		var c: String = str(m.get("code", "")).to_upper()
		if _jefe == 0 or (c != "" and c != codigo):
			_di(q, {"t": "err", "m": "No existe una sala con ese código."})
			return
		if ya.size() >= Red.MAXP:
			_di(q, {"t": "err", "m": "La sala está llena (máximo %d jugadores)." % Red.MAXP})
			return
	else:
		_jefe = q.id
	var x: int = 0
	while ya.any(func(o): return o.x == x):
		x += 1
	q.n = Red.limpia(str(m.get("name", "")))
	q.x = x
	q.dentro = true
	_di(q, {"t": "joined", "code": codigo, "id": q.id, "host": q.id == _jefe, "hostId": _jefe, "idx": x,
		"players": dentro().map(func(o): return {"i": o.id, "n": o.n, "x": o.x}), "started": false, "diff": "normal", "max": Red.MAXP})
	_a_todos({"t": "peer", "i": q.id, "n": q.n, "x": x}, q.id)

func _sale(q: Dictionary) -> void:
	if not q.dentro:
		return
	q.dentro = false
	if q.id == _jefe:
		_a_todos({"t": "hostleft"})
		_jefe = 0
	else:
		_a_todos({"t": "left", "i": q.id})

# "¿hay salas?" -> cómo se llama la mía y por dónde se entra
func _contesta() -> void:
	if _voz == null:
		return
	for i in range(8):
		if _voz.get_available_packet_count() <= 0:
			return
		var b: PackedByteArray = _voz.get_packet()
		if _jefe == 0 or b.size() > 32 or b.get_string_from_ascii() != Red.PREGUNTA:
			continue
		var n: String = ""
		for q in _gente:
			if q.id == _jefe:
				n = q.n
		_voz.set_dest_address(_voz.get_packet_ip(), _voz.get_packet_port())
		_voz.put_packet((Red.RESPUESTA + JSON.stringify({"c": codigo, "n": n, "j": dentro().size(), "e": empezada, "p": puerto})).to_utf8_buffer())

extends Node
## Cuenta: iniciar sesión y guardar el progreso en el servidor (mismas rutas que server/cuentas.js).

signal changed     # cambió el estado (textos)
signal rebuild     # cambió la pantalla que hay que mostrar

const DEFAULT_SERVER := "https://el-carnicero-1.onrender.com"

var main: Node
var path: String = "user://cuenta.json"
var server: String = DEFAULT_SERVER
var s: Dictionary = {}      # sesión: u, tk, rev, t, srv, mail, pend, pm, venc
var info: Dictionary = {}   # /estado: ok, dur, mail
var busy: bool = false
var again: bool = false
var due: float = -1.0
var form: int = 0           # 0 normal, 1 clave, 2 borrar, 3 correo, 4 código, 5 olvidé
var forgot_step: int = 0
var forgot_mail: String = ""
var err: String = ""
var note: String = ""
var msg: String = ""
var msg_kind: int = 2       # 1 bien, 0 mal, 2 neutro
var last_ok: bool = true

func setup(m: Node, file: String) -> void:
	main = m
	path = file
	process_mode = Node.PROCESS_MODE_ALWAYS
	if FileAccess.file_exists(path):
		var j = JSON.parse_string(FileAccess.get_file_as_string(path))
		if j is Dictionary:
			server = str(j.get("servidor", DEFAULT_SERVER))
			if j.get("sesion") is Dictionary and j.sesion.get("u") is String and j.sesion.get("tk") is String:
				s = j.sesion
	if logged():
		due = 5.0

func logged() -> bool:
	return not s.is_empty() and not s.get("venc", false)

func _save() -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"servidor": server, "sesion": s}))

func set_server(u: String) -> void:
	u = u.strip_edges().trim_suffix("/")
	if u != "" and not u.contains("://"):
		u = "https://" + u
	if u != server:
		server = u
		info = {}
		_save()

func soon(secs: float = 8.0) -> void:
	if logged() and due < 0.0:
		due = secs

func _process(delta: float) -> void:
	if due >= 0.0:
		due -= delta
		if due < 0.0:
			sync()

func message(t: String, k: int = 2) -> void:
	msg = t
	msg_kind = k
	changed.emit()

# pide algo al servidor; devuelve el JSON con "http", o {ok:false, mensaje} si no hubo respuesta útil
func fetch(route: String, method: int, body = null, srv: String = "", token: String = "") -> Dictionary:
	var base: String = srv if srv != "" else server
	if base == "":
		return {"ok": false, "http": 0, "mensaje": "No hay dirección de servidor."}
	var h := HTTPRequest.new()
	h.timeout = 70.0
	h.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(h)
	var headers := PackedStringArray(["Content-Type: application/json"])
	if token != "":
		headers.append("Authorization: Bearer " + token)
	var e: int = h.request(base + "/api/cuenta/" + route, headers, method, "" if body == null else JSON.stringify(body))
	if e != OK:
		h.queue_free()
		return {"ok": false, "http": 0, "mensaje": "La dirección del servidor no es válida."}
	var r: Array = await h.request_completed
	h.queue_free()
	if r[0] != HTTPRequest.RESULT_SUCCESS:
		return {"ok": false, "http": 0, "mensaje": "El servidor tardó demasiado. Si estaba dormido, inténtalo otra vez en un minuto." if r[0] == HTTPRequest.RESULT_TIMEOUT else "No se pudo conectar con el servidor. Revisa tu internet."}
	var json := JSON.new()
	if json.parse(r[3].get_string_from_utf8()) != OK or not (json.data is Dictionary):
		return {"ok": false, "http": r[1], "mensaje": "Este servidor todavía no tiene cuentas: falta actualizarlo." if r[1] == 404 else "El servidor respondió algo raro."}
	var j: Dictionary = json.data
	j["http"] = r[1]
	return j

func _fail_text(j: Dictionary) -> String:
	return str(j.get("mensaje", "No se pudo."))

func _expired(j: Dictionary) -> void:
	if j.get("http") == 401 and j.get("error", "sesion") == "sesion":
		s["venc"] = true
		_save()

func _mail(j: Dictionary) -> void:
	if not s.is_empty() and j.get("correo") is String:
		s["mail"] = j.correo
		s["pend"] = bool(j.get("pend", false))
		_save()

func load_info() -> void:
	if not info.is_empty():
		return
	info = {"cargando": true}
	var j: Dictionary = await fetch("estado", HTTPClient.METHOD_GET, null, s.get("srv", ""))
	info = {"ok": bool(j.get("ok", false)) and bool(j.get("cuentas", false)), "dur": j.get("duradero", true) != false, "mail": bool(j.get("correo", false)), "err": "" if j.get("ok", false) else _fail_text(j)}
	rebuild.emit()

# bajar, unir, aplicar y subir (si otro aparato guardó en medio, se repite)
func sync() -> bool:
	if not logged():
		return false
	if busy:
		again = true
		return false
	busy = true
	err = ""
	note = ""
	due = -1.0
	changed.emit()
	var pr = main.progress
	var done: bool = false
	var bad: Dictionary = {}
	var srv: String = s.get("srv", server)
	var token: String = s.tk
	for i in range(5):
		var g: Dictionary = await fetch("datos", HTTPClient.METHOD_GET, null, srv, token)
		if not g.get("ok", false):
			bad = g
			break
		if s.is_empty() or s.tk != token:
			break
		var remote = g.get("datos")
		if remote is Dictionary and int(remote.get("v", 1)) > 1:
			bad = {"mensaje": "Tu cuenta tiene datos de una versión más nueva del juego."}
			break
		var era0: int = pr.d.era
		var m: Dictionary = pr.merge(pr.blob(), remote)
		if pr.apply(m) and m.era > era0:
			note = "Tu cuenta tenía el progreso reiniciado (modo pajero) y se aplicó aquí."
		s["rev"] = int(g.rev)
		_mail(g)
		if remote is Dictionary and pr.same(m, remote):
			done = true
			break
		var p: Dictionary = await fetch("datos", HTTPClient.METHOD_PUT, {"rev": int(g.rev), "datos": m}, srv, token)
		if p.get("ok", false):
			s["rev"] = int(p.rev)
			done = true
			break
		if p.get("http") != 409:
			bad = p
			break
	busy = false
	last_ok = done
	if done:
		s["t"] = int(Time.get_unix_time_from_system())
		_save()
	elif not bad.is_empty():
		err = _fail_text(bad)
		if bad.get("http") == 401:
			s["venc"] = true
			_save()
			rebuild.emit()
	if again:
		again = false
		soon(1.5)
	elif not done:
		soon(60.0)
	changed.emit()
	return done

func status() -> String:
	if busy:
		return "Guardando…"
	if err != "":
		return "No se pudo guardar (%s)%s" % [err, "" if s.get("venc", false) else " Se vuelve a intentar solo."]
	if not s.get("t"):
		return "Todavía no se guardó."
	var m: int = int((Time.get_unix_time_from_system() - float(s.t)) / 60.0)
	var ago: String = "hace unos segundos" if m < 1 else ("hace %d min" % m if m < 60 else "hace %d h" % (m / 60))
	return "Guardado %s. %s" % [ago, note]

func _start_session(j: Dictionary) -> void:
	s = {"u": j.u, "tk": j.token, "rev": int(j.get("rev", 0)), "t": 0, "srv": server}
	err = ""
	_mail(j)
	_save()

func auth(register: bool, u: String, p: String, email: String = "") -> void:
	if busy:
		return
	u = u.strip_edges()
	email = email.strip_edges() if register else ""
	if u == "" or p == "":
		message("Escribe tu usuario y tu contraseña.", 0)
		return
	busy = true
	message("Conectando… si el servidor estaba dormido puede tardar hasta un minuto.")
	var body := {"u": u, "p": p}
	if email != "":
		body["e"] = email
	var j: Dictionary = await fetch("registro" if register else "entrar", HTTPClient.METHOD_POST, body)
	busy = false
	if not j.get("ok", false):
		message(_fail_text(j), 0)
		return
	_start_session(j)
	form = 4 if s.get("pend", false) and email != "" else 0
	if form == 4:
		s["pm"] = email
	msg = "Cuenta creada. Guardando tu progreso…" if register else "Sesión iniciada. Combinando tu progreso…"
	msg_kind = 2
	rebuild.emit()
	if await sync():
		message("Cuenta creada y progreso guardado." if register else "Listo: tu progreso está al día.", 1)
	else:
		message("")

func logout() -> void:
	if not s.is_empty():
		fetch("salir", HTTPClient.METHOD_POST, null, s.get("srv", ""), s.tk)
	s = {}
	due = -1.0
	form = 0
	err = ""
	_save()
	msg = "Sesión cerrada. Tu progreso sigue en este aparato."
	msg_kind = 1
	rebuild.emit()

# petición con sesión desde un formulario; true si salió bien
func _action(route: String, body: Dictionary) -> bool:
	if busy or s.is_empty():
		return false
	busy = true
	changed.emit()
	var j: Dictionary = await fetch(route, HTTPClient.METHOD_POST, body, s.get("srv", ""), s.get("tk", ""))
	busy = false
	if not j.get("ok", false):
		_expired(j)
		message(_fail_text(j), 0)
		if s.get("venc", false):
			rebuild.emit()
		return false
	_mail(j)
	return true

func _done(t: String, next_form: int = 0) -> void:
	form = next_form
	msg = t
	msg_kind = 1
	rebuild.emit()

func change_password(old: String, new_: String) -> void:
	if old == "" or new_.length() < 6:
		message("Escribe tu contraseña actual y una nueva de 6 letras o más.", 0)
	elif await _action("clave", {"p": old, "nueva": new_}):
		_done("Contraseña cambiada. Las otras sesiones se cerraron.")

func delete_account(p: String) -> void:
	if p == "":
		message("Escribe tu contraseña para confirmar.", 0)
	elif await _action("borrar", {"p": p}):
		s = {}
		_save()
		_done("Cuenta borrada. Tu progreso sigue en este aparato.")

func send_mail(email: String, p: String) -> void:
	email = email.strip_edges()
	if email == "" or p == "":
		message("Escribe tu correo y tu contraseña.", 0)
	elif await _action("correo", {"e": email, "p": p}):
		s["pend"] = true
		s["pm"] = email.to_lower()
		_save()
		_done("Te mandamos un código a %s." % s.pm, 4)

func confirm_mail(c: String) -> void:
	c = c.replace(" ", "")
	if c.length() != 6 or not c.is_valid_int():
		message("El código tiene 6 números.", 0)
	elif await _action("correo/confirmar", {"c": c}):
		s.erase("pm")
		_save()
		_done("Correo confirmado.")

func forgot(email: String) -> void:
	email = email.strip_edges()
	if busy:
		return
	if email == "":
		message("Escribe el correo de tu cuenta.", 0)
		return
	busy = true
	message("Enviando…")
	var j: Dictionary = await fetch("olvide", HTTPClient.METHOD_POST, {"e": email})
	busy = false
	if not j.get("ok", false):
		message(_fail_text(j), 0)
		return
	forgot_mail = email.to_lower()
	forgot_step = 1
	_done("Si ese correo está confirmado en una cuenta, te mandamos un código. Vale 15 minutos.", 5)

func reset_password(email: String, c: String, new_: String) -> void:
	if busy:
		return
	if email.strip_edges() == "" or c.strip_edges() == "" or new_.length() < 6:
		message("Escribe el correo, el código y una contraseña nueva de 6 letras o más.", 0)
		return
	busy = true
	message("Cambiando…")
	var j: Dictionary = await fetch("restablecer", HTTPClient.METHOD_POST, {"e": email.strip_edges(), "c": c.strip_edges(), "nueva": new_})
	busy = false
	if not j.get("ok", false):
		message(_fail_text(j), 0)
		return
	_start_session(j)
	forgot_step = 0
	_done("Contraseña cambiada. Combinando tu progreso…")
	if await sync():
		message("Contraseña cambiada y progreso al día.", 1)

func use_code(t: String) -> void:
	var pr = main.progress
	var b = pr.decode(t)
	if b == null:
		message("Ese código no sirve. Revisa que esté completo.", 0)
		return
	if int(b.get("v", 1)) > 1:
		message("Ese código es de una versión más nueva del juego.", 0)
		return
	var era0: int = pr.d.era
	var m: Dictionary = pr.merge(pr.blob(), b)
	if not pr.apply(m):
		message("Ese código no trae nada nuevo.")
		return
	soon(0.8)
	message("Código aplicado: tenía el progreso reiniciado (modo pajero) y se aplicó aquí." if m.era > era0 else "Código aplicado: se sumó su progreso.", 1)

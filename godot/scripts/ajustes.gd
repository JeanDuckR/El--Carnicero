class_name Ajustes
## Preferencias del jugador: sonido, imagen y controles. Se guardan en user://ajustes.json y valen para todas las partidas.
## Las pruebas automáticas usan otro archivo y siempre empiezan con los valores de fábrica.
## La pantalla está en menus.gd (ajustes) y cada control se dibuja con Ui.Perilla.

const CANALES := {"musica": "Musica", "efectos": "Efectos", "voces": "Voces"}
const FABRICA := {
	"general": 100, "musica": 100, "efectos": 100, "voces": 100,
	"completa": false, "calidad": "auto", "vision": 78, "temblor": 100, "destellos": true, "letra": 100, "caricaturas": true, "fps": false, "actualiza": true,
	"raton": 100, "mando": 100, "dedo": 100, "invertir": false, "fijar": false, "apuntar": true, "vibrar": true, "botones": 100,
	"nombre": "",                 # con el que se entra a las salas
	"ensena": true, "lecciones": 0,      # tarjetas que explican los controles, y cuáles ya se aprendieron (leccion.gd)
	"diseno": "comodo", "joystick": "suelto", "opacidad": 100,      # botones del celular (touch.gd)
	"palancas": "normal",         # mando: con cuál se camina
	"teclas_mias": {}, "botones_mios": {}, "toques_mios": {},      # solo lo que el jugador cambió: controles.gd y touch.gd
}
const PESTANAS := [["sonido", "Sonido"], ["imagen", "Imagen"], ["controles", "Controles"]]

static var v: Dictionary = FABRICA.duplicate(true)
static var ruta: String = "user://ajustes.json"
static var _leido: bool = false

# ---------------------------------------------------------------- guardar y leer
static func prepara(en_prueba: bool = false) -> void:
	if _leido:
		return
	_leido = true
	v = FABRICA.duplicate(true)
	# el juego ya instalado abre a pantalla completa; desde el editor o un .bat, en ventana
	v.completa = OS.has_feature("template") and not OS.has_feature("mobile")
	if en_prueba:
		ruta = "user://prueba_ajustes.json"
		DirAccess.remove_absolute(ruta)
		v.ensena = false
	lee()
	Controles.prepara()
	_canales()
	aplica()

## Solo entra lo que este juego conoce y es del mismo tipo: un archivo roto o de otra versión no hace daño.
static func lee() -> void:
	if not FileAccess.file_exists(ruta):
		return
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(ruta))
	if not (j is Dictionary):
		return
	for k in FABRICA:
		if not j.has(k):
			continue
		if FABRICA[k] is bool and j[k] is bool:
			v[k] = j[k]
		elif FABRICA[k] is Dictionary:
			if j[k] is Dictionary:
				v[k] = Toques.limpia(j[k]) if k == "toques_mios" else Controles.limpia(k, j[k])
		elif FABRICA[k] is int and (j[k] is float or j[k] is int):
			var q: Array = _ficha(k)
			v[k] = clampi(int(j[k]), q[3], q[4]) if not q.is_empty() else int(j[k])
		elif k == "nombre":
			v[k] = str(j[k]).left(16)
		elif FABRICA[k] is String and j[k] is String and _ficha(k)[3].any(func(o): return o[0] == j[k]):
			v[k] = j[k]

static func guarda() -> void:
	var f := FileAccess.open(ruta, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(v, "\t"))

static func pon(k: String, valor: Variant) -> void:
	v[k] = valor
	if k == "ensena":                   # volver a encenderlas es empezar de nuevo
		v.lecciones = 0
	if k == "general" or CANALES.has(k):
		_volumen(k)
	elif k == "completa":
		_pantalla()

static func de_fabrica(pestana: String, celular: bool, con_mando: bool) -> void:
	for q in lista(pestana, celular, con_mando):
		if q[2] != "b":
			pon(q[0], FABRICA[q[0]])

static func aplica() -> void:
	_volumen("general")
	for k in CANALES:
		_volumen(k)
	_pantalla()

# ---------------------------------------------------------------- sonido
## La música, los efectos y las voces van por canales separados que terminan en el general.
static func _canales() -> void:
	for k in CANALES:
		if AudioServer.get_bus_index(CANALES[k]) < 0:
			AudioServer.add_bus()
			var i: int = AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, CANALES[k])
			AudioServer.set_bus_send(i, "Master")
	if AudioServer.get_bus_index("Sala") < 0:             # los efectos del mundo pasan antes por el eco del lugar (pasos.gd)
		AudioServer.add_bus()
		var i: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, "Sala")
		AudioServer.set_bus_send(i, "Efectos")
		var eco := AudioEffectReverb.new()
		eco.predelay_msec = 28.0
		eco.predelay_feedback = 0.15
		eco.hipass = 0.25                                   # sin graves: que no retumbe
		AudioServer.add_bus_effect(i, eco)

static func _volumen(k: String) -> void:
	var i: int = 0 if k == "general" else AudioServer.get_bus_index(CANALES[k])
	if i < 0:
		return
	var f: float = float(v[k]) / 100.0
	AudioServer.set_bus_mute(i, f <= 0.0)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(0.0001, f * f)))        # al cuadrado: así el oído nota parejo cada paso

# ---------------------------------------------------------------- pantalla
static func con_ventana() -> bool:
	return not OS.has_feature("mobile") and not OS.has_feature("web") and DisplayServer.get_name() != "headless"

static func _pantalla() -> void:
	if not con_ventana():
		return
	var w: Window = (Engine.get_main_loop() as SceneTree).root
	var esta: bool = w.mode == Window.MODE_FULLSCREEN or w.mode == Window.MODE_EXCLUSIVE_FULLSCREEN
	if v.completa != esta:
		w.mode = Window.MODE_FULLSCREEN if v.completa else Window.MODE_WINDOWED

## F11 o Alt+Enter, en cualquier momento. Devuelve true si la tecla era para esto.
static func tecla(ev: InputEvent) -> bool:
	if not (ev is InputEventKey) or not ev.pressed or ev.echo or not con_ventana():
		return false
	if ev.physical_keycode == KEY_F11 or (ev.alt_pressed and (ev.physical_keycode == KEY_ENTER or ev.physical_keycode == KEY_KP_ENTER)):
		pon("completa", not v.completa)
		guarda()
		return true
	return false

# ---------------------------------------------------------------- lo que se ve en la pantalla de ajustes
## Fichas de cada pestaña. Número: [clave, nombre, "n", mínimo, máximo, paso, sufijo]. Opciones: [clave, nombre, "o", [[valor, nombre], ...]].
## Botón que abre otra pantalla: [cuál, nombre, "b", texto].
static func lista(pestana: String, celular: bool, con_mando: bool) -> Array:
	var si_no := [[true, "Sí"], [false, "No"]]
	match pestana:
		"sonido":
			return [["general", "Volumen general", "n", 0, 100, 5, " %"], ["musica", "Música", "n", 0, 100, 5, " %"],
				["efectos", "Efectos", "n", 0, 100, 5, " %"], ["voces", "Voces", "n", 0, 100, 5, " %"]]
		"imagen":
			var out: Array = []
			if con_ventana():
				out.append(["completa", "Pantalla completa (F11)", "o", si_no])
			out.append_array([["calidad", "Calidad gráfica", "o", [["auto", "Automática"], ["patata", "Patata"], ["baja", "Baja"], ["media", "Media"], ["alta", "Alta"]]],
				["vision", "Campo de visión", "n", 60, 100, 2, "°"], ["temblor", "Temblor de cámara", "n", 0, 100, 10, " %"],
				["destellos", "Destellos fuertes", "o", si_no], ["letra", "Tamaño de los textos", "n", 80, 150, 10, " %"],
				["caricaturas", "Caricatura del autor al leer una nota", "o", si_no], ["fps", "Mostrar los FPS", "o", si_no],
				["actualiza", "Bajar arreglos chicos por internet", "o", si_no]])
			return out
		"controles":
			var out: Array = []
			if celular:
				out.append_array([["diseno", "Diseño de los botones", "o", [["comodo", "Cómodo: pocos"], ["clasico", "Clásico: todos"]]],
					["acomoda", "Lugar y tamaño de cada botón", "b", "Acomodar"], ["dedo", "Sensibilidad al mirar", "n", 30, 250, 10, " %"],
					["botones", "Tamaño de todos los botones", "n", 80, 130, 5, " %"], ["opacidad", "Qué tanto se ven", "n", 20, 100, 10, " %"],
					["joystick", "Joystick", "o", [["suelto", "Donde pongas el dedo"], ["fijo", "Siempre en su lugar"]]]])
			else:
				out.append_array([["teclas", "Teclas y botones del ratón", "b", "Cambiar"], ["raton", "Sensibilidad del ratón", "n", 20, 300, 10, " %"],
					["fijar", "Correr y agacharse sin mantener", "o", si_no]])
			if con_mando:
				out.append_array([["mandos", "Botones del mando", "b", "Cambiar"], ["palancas", "Palancas del mando", "o", [["normal", "Caminar con la izquierda"], ["zurdo", "Caminar con la derecha"]]],
					["mando", "Sensibilidad del mando", "n", 30, 250, 10, " %"], ["apuntar", "Ayuda para apuntar (mando)", "o", si_no]])
			out.append(["invertir", "Invertir arriba y abajo al mirar", "o", si_no])
			out.append(["ensena", "Enseñarme los controles mientras juego", "o", si_no])
			if con_mando or celular:
				out.append(["vibrar", "Vibración", "o", si_no])
			return out
	return []

static func _ficha(k: String) -> Array:
	for p in PESTANAS:
		for celular in [false, true]:
			for q in lista(p[0], celular, true):
				if q[0] == k:
					return q
	return []

# ---------------------------------------------------------------- atajos
static func parte(clave: String) -> float:         # los porcentajes, como número: 100 % = 1.0
	return float(v[clave]) / 100.0

static func arriba() -> float:                     # 1 normal, -1 invertido
	return -1.0 if v.invertir else 1.0

class_name Controles
## Con qué se hace cada cosa: teclas y ratón, y botones del mando. Cada acción tiene hasta dos.
## Lo de fábrica está aquí; el jugador lo cambia en Ajustes > Controles (controles_ui.gd) y solo se guardan las diferencias (Ajustes).
## Una tecla es su código físico, que vale igual en cualquier idioma del teclado; un botón del ratón va en negativo (-1 izquierdo,
## -2 derecho, -3 medio, -4 y -5 la rueda). 0 = ninguna. Los botones del mando se llaman como en mando.gd: A, RB, ARRIBA...
## Los textos del juego nombran las acciones con @ ("@usar") y aquí se cambian por la tecla o el botón que tengan.
## Los botones de la pantalla del celular se acomodan aparte: touch.gd y acomoda.gd.

const GRUPOS := [
	["MOVERSE", ["adelante", "atras", "izquierda", "derecha", "correr", "agachar", "saltar", "linterna"]],
	["PELEAR", ["atacar", "bloquear", "arma_sig", "arma_ant", "arma1", "arma2", "arma3", "arma4", "arma5", "arma6"]],
	["USAR", ["usar", "comer", "soltar", "misiones", "tienda"]],
]
const NOMBRES := {
	"adelante": "Adelante", "atras": "Atrás", "izquierda": "Izquierda", "derecha": "Derecha", "correr": "Correr", "agachar": "Agacharse", "saltar": "Saltar",
	"linterna": "Linterna", "atacar": "Atacar", "bloquear": "Bloquear y parry", "arma_sig": "Próxima arma", "arma_ant": "Arma anterior",
	"arma1": "Cuchilla", "arma2": "Machete", "arma3": "Mazo", "arma4": "Pistola", "arma5": "Escopeta", "arma6": "Espada",
	"usar": "Usar, leer y tomar", "comer": "Comer", "soltar": "Soltar objeto", "misiones": "Misiones", "tienda": "Tienda del Endless",
}
## Lo que cambia de nombre con el mando.
const NOMBRES_MANDO := {"usar": "Usar, leer y tienda", "comer": "Comer o cambiar arma"}
const TECLAS := {
	"adelante": [KEY_W, 0], "atras": [KEY_S, 0], "izquierda": [KEY_A, 0], "derecha": [KEY_D, 0], "correr": [KEY_SHIFT, 0], "agachar": [KEY_C, KEY_CTRL],
	"saltar": [KEY_SPACE, 0], "linterna": [KEY_Q, 0], "atacar": [-1, 0], "bloquear": [-2, KEY_R], "arma_sig": [-5, KEY_7], "arma_ant": [-4, 0],
	"arma1": [KEY_1, 0], "arma2": [KEY_2, 0], "arma3": [KEY_3, 0], "arma4": [KEY_4, 0], "arma5": [KEY_5, 0], "arma6": [KEY_6, 0],
	"usar": [KEY_E, 0], "comer": [KEY_F, 0], "soltar": [KEY_T, 0], "misiones": [KEY_O, 0], "tienda": [KEY_B, 0],
}
const BOTONES := {
	"atacar": ["RT", ""], "bloquear": ["LT", ""], "saltar": ["A", ""], "agachar": ["B", ""], "usar": ["X", ""], "comer": ["Y", ""],
	"arma_sig": ["RB", "DER"], "arma_ant": ["LB", "IZQ"], "correr": ["L3", ""], "linterna": ["R3", "ARRIBA"], "soltar": ["ABAJO", ""], "misiones": ["VIEW", ""],
}
const BOTONES_HAY := ["A", "B", "X", "Y", "LB", "RB", "LT", "RT", "L3", "R3", "VIEW", "ARRIBA", "ABAJO", "IZQ", "DER"]      # START es siempre la pausa
const SE_MANTIENEN := ["adelante", "atras", "izquierda", "derecha", "correr", "agachar", "bloquear", "usar", "comer"]       # la rueda del ratón no sirve
const DEL_SISTEMA := [KEY_ESCAPE, KEY_F11, KEY_META, KEY_MENU, KEY_PRINT]                                                    # no se pueden elegir
const RATON := {1: ["Clic", "clic"], 2: ["Clic der.", "clic derecho"], 3: ["Clic medio", "clic del medio"], 4: ["Rueda arriba", "la rueda hacia arriba"], 5: ["Rueda abajo", "la rueda hacia abajo"],
	6: ["Rueda izq.", "la rueda a la izquierda"], 7: ["Rueda der.", "la rueda a la derecha"], 8: ["Lateral 1", "el botón lateral 1"], 9: ["Lateral 2", "el botón lateral 2"]}
const ESPECIALES := {KEY_SPACE: "Espacio", KEY_SHIFT: "Shift", KEY_CTRL: "Ctrl", KEY_ALT: "Alt", KEY_TAB: "Tab", KEY_ENTER: "Enter", KEY_BACKSPACE: "Borrar", KEY_DELETE: "Supr",
	KEY_INSERT: "Ins", KEY_HOME: "Inicio", KEY_END: "Fin", KEY_PAGEUP: "RePág", KEY_PAGEDOWN: "AvPág", KEY_CAPSLOCK: "Mayús", KEY_NUMLOCK: "Bloq Núm", KEY_SCROLLLOCK: "Bloq Despl",
	KEY_PAUSE: "Pausa", KEY_UP: "Arriba", KEY_DOWN: "Abajo", KEY_LEFT: "Izq.", KEY_RIGHT: "Der.", KEY_KP_ENTER: "Num Enter", KEY_KP_ADD: "Num +", KEY_KP_SUBTRACT: "Num −",
	KEY_KP_MULTIPLY: "Num ×", KEY_KP_DIVIDE: "Num /", KEY_KP_PERIOD: "Num ."}
const DICHAS := {KEY_UP: "la flecha arriba", KEY_DOWN: "la flecha abajo", KEY_LEFT: "la flecha izquierda", KEY_RIGHT: "la flecha derecha"}
## Frases del juego que nombran una tecla: [como está escrita, con lo que haya elegido el jugador, la acción].
const FRASES := [["(T para soltarla)", "(%s para soltarla)", "soltar"], [" (B)", " (%s)", "tienda"], ["pulsa B", "pulsa %s", "tienda"], ["[E]", "%s", "usar"]]

static var teclas: Dictionary = {}               # lo que vale ahora: acción -> [tecla, otra]
static var botones: Dictionary = {}              # acción -> [botón, otro]
static var celular: bool = false                 # un dedo en la pantalla llega también como clic: no cuenta
static var _de_tecla: Dictionary = {}            # al revés: tecla -> acción
static var _de_boton: Dictionary = {}
static var _escritas: Dictionary = {}

# ---------------------------------------------------------------- guardar y leer
static func prepara() -> void:
	teclas = _con(TECLAS, Ajustes.v.teclas_mias)
	botones = _con(BOTONES, Ajustes.v.botones_mios)
	_indices()

static func _con(fabrica: Dictionary, mias: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k in fabrica:
		out[k] = (mias[k] if mias.has(k) else fabrica[k]).duplicate()
	var vistas: Dictionary = {}                  # un archivo tocado a mano puede repetir una tecla: gana la que eligió el jugador
	for k in mias.keys() + fabrica.keys():
		if not out.has(k):
			continue
		for i in range(2):
			var c: Variant = out[k][i]
			if not c:
				continue
			if vistas.has(c) and vistas[c] != k + str(i):
				out[k][i] = _nada(fabrica)
			else:
				vistas[c] = k + str(i)
	return out

static func _nada(t: Dictionary) -> Variant:
	return "" if t.atacar[0] is String else 0

static func _indices() -> void:
	_de_tecla.clear()
	_de_boton.clear()
	for k in teclas:
		for c in teclas[k]:
			if c != 0:
				_de_tecla[c] = k
	for k in botones:
		for b in botones[k]:
			if b != "":
				_de_boton[b] = k

static func _diferencias(ahora: Dictionary, fabrica: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k in fabrica:
		if ahora[k] != fabrica[k]:
			out[k] = ahora[k].duplicate()
	return out

## Lo que venía en el archivo de ajustes: solo entran acciones, teclas y botones que existen.
static func limpia(clave: String, d: Dictionary) -> Dictionary:
	var fabrica: Dictionary = TECLAS if clave == "teclas_mias" else BOTONES
	var out: Dictionary = {}
	for k in fabrica:
		if not (d.get(k) is Array) or d[k].size() != 2:
			continue
		var par: Array = []
		for c in d[k]:
			if clave == "teclas_mias":
				par.append(int(c) if (c is float or c is int) and (int(c) == 0 or sirve(k, int(c)) == "") else 0)
			else:
				par.append(c if c is String and BOTONES_HAY.has(c) else "")
		out[k] = par
	return out

static func de_fabrica(mando: bool) -> void:
	Ajustes.v["botones_mios" if mando else "teclas_mias"] = {}
	prepara()

static func cambiadas(mando: bool) -> bool:
	return not Ajustes.v["botones_mios" if mando else "teclas_mias"].is_empty()

# ---------------------------------------------------------------- elegir
## Por qué una tecla no se puede usar para algo ("" = sí se puede).
static func sirve(accion: String, codigo: int) -> String:
	if codigo > 0 and DEL_SISTEMA.has(codigo as Key):
		return "Esa tecla ya la usa el juego o el sistema."
	if codigo < 0 and not RATON.has(-codigo):
		return "Ese botón del ratón no se puede usar."
	if codigo <= -4 and codigo >= -7 and SE_MANTIENEN.has(accion):
		return "La rueda no se puede mantener apretada: elige otra cosa."
	return ""

## Le da una tecla (o un botón del mando) a una acción. Si ya era de otra, se la cambia por la que tenía esta.
## Devuelve a quién se la sacó ("" si a nadie).
static func pon(accion: String, lugar: int, nuevo: Variant) -> String:
	var mando: bool = nuevo is String
	var t: Dictionary = botones if mando else teclas
	var viejo: Variant = t[accion][lugar]
	var otra: String = ""
	if nuevo:
		for k in t:
			for i in range(2):
				if t[k][i] == nuevo and not (k == accion and i == lugar):
					t[k][i] = viejo if mando or not viejo or sirve(k, viejo) == "" else 0
					if k != accion:
						otra = k
	t[accion][lugar] = nuevo
	for k in t:                                  # la que se dibuja en pantalla es la primera: que no quede vacía si hay otra
		if not t[k][0] and t[k][1]:
			t[k] = [t[k][1], t[k][0]]
	if mando:
		Ajustes.v.botones_mios = _diferencias(botones, BOTONES)
	else:
		Ajustes.v.teclas_mias = _diferencias(teclas, TECLAS)
	_indices()
	return otra

## Acciones que se quedaron sin nada.
static func sin_nada(mando: bool) -> Array:
	var t: Dictionary = botones if mando else teclas
	return t.keys().filter(func(k): return not t[k][0] and not t[k][1])

# ---------------------------------------------------------------- jugar
static func codigo(ev: InputEvent) -> int:
	if ev is InputEventKey:
		return ev.physical_keycode if ev.physical_keycode != 0 else ev.keycode
	return -ev.button_index if ev is InputEventMouseButton else 0

## La acción de esa tecla o botón del ratón ("" si no tiene).
static func cual(ev: InputEvent) -> String:
	return "" if celular and ev is InputEventMouse else _de_tecla.get(codigo(ev), "")

## Se acaba de apretar algo (sin contar la repetición de una tecla mantenida).
static func baja(ev: InputEvent) -> bool:
	return (ev is InputEventKey and ev.pressed and not ev.echo) or (ev is InputEventMouseButton and ev.pressed)

## ¿Está apretada ahora?
static func aprieta(accion: String) -> bool:
	for c in teclas[accion]:
		if c > 0 and Input.is_physical_key_pressed(c):
			return true
		if c < 0 and not celular and Input.is_mouse_button_pressed(-c):
			return true
	return false

## La acción de un botón del mando.
static func de_boton(b: String) -> String:
	return _de_boton.get(b, "")

# ---------------------------------------------------------------- cómo se escriben
## Lo que lleva escrito la tecla.
static func tapa(c: int) -> String:
	if c == 0:
		return "—"
	if not _escritas.has(c):
		_escritas[c] = _escribe(c)
	return _escritas[c]

static func _escribe(c: int) -> String:
	if c < 0:
		return RATON[-c][0] if RATON.has(-c) else "Ratón %d" % -c
	if ESPECIALES.has(c):
		return ESPECIALES[c]
	if c >= KEY_KP_0 and c <= KEY_KP_9:
		return "Num %d" % (c - KEY_KP_0)
	var k: int = c
	if OS.has_feature("pc") and DisplayServer.get_name() != "headless":       # en un teclado en español, la tecla de «;» dice Ñ
		k = DisplayServer.keyboard_get_label_from_physical(c as Key)
		if k == 0:
			k = c
	return String.chr(k).to_upper() if (k & KEY_SPECIAL) == 0 else OS.get_keycode_string(k as Key)

## La misma, dentro de una frase: "pulsa clic derecho".
static func dicha(c: int) -> String:
	if c < 0 and RATON.has(-c):
		return RATON[-c][1]
	return DICHAS.get(c, tapa(c))

static func primera(accion: String) -> int:
	var t: Array = teclas.get(accion, [0, 0])
	return t[0] if t[0] != 0 else t[1]

static func letra(accion: String) -> String:
	return tapa(primera(accion))

## El botón del mando de una acción ("" si no tiene). En el Endless la tienda se abre con el de usar.
static func boton(accion: String) -> String:
	var t: Array = botones.get("usar" if accion == "tienda" else accion, ["", ""])
	return t[0] if t[0] != "" else t[1]

## Lo que va dibujado para un texto del juego: "@usar" -> "E", "#-2" -> "Clic der."; lo demás queda igual.
static func letrero(t: String) -> String:
	var c: int = codigo_de(t)
	return tapa(c) if c != 0 or t.begins_with("@") or t.begins_with("#") else t

## La tecla que hay detrás de "@acción" o de "#código"; 0 si es un texto cualquiera.
static func codigo_de(t: String) -> int:
	if t.begins_with("@"):
		return primera(t.substr(1))
	return int(t.substr(1)) if t.begins_with("#") else 0

## El botón del mando que va en ese lugar. "@camina" y "@mira" son las palancas.
static func boton_de(t: String) -> String:
	if t == "@camina" or t == "@mira":
		return "PALANCA_I" if (t == "@camina") != (Ajustes.v.palancas == "zurdo") else "PALANCA_D"
	return boton(t.substr(1)) if t.begins_with("@") else Mando.TECLAS.get(t, t)

## Correr es apretar la misma palanca con la que se camina.
static func corre_con_palanca() -> bool:
	return boton("correr") == ("L3" if boton_de("@camina") == "PALANCA_I" else "R3")

## Cómo se llama en una frase lo que hace esa acción, con lo que se esté usando.
static func como(accion: String, mando: bool = Mando.activo) -> String:
	if mando:
		var b: String = boton(accion)
		return Mando.nombre(b) if b != "" else "(sin botón)"
	var c: int = primera(accion)
	return dicha(c) if c != 0 else "(sin tecla)"

## Nombra en una frase la tecla o el botón que haya elegido el jugador.
static func traduce(t: String) -> String:
	for q in FRASES:
		if t.contains(q[0]):
			t = t.replace(q[0], q[1] % como(q[2]))
	return t

## Lo mismo en los textos escritos con @: "Con @linterna prendes la linterna".
static func nombra(t: String, mando: bool = Mando.activo) -> String:
	for m in RegEx.create_from_string("@([a-z_]+[0-9]?)").search_all(t):
		t = t.replace(m.get_string(), como(m.get_string(1), mando))
	return t

## Las armas siguen en los números de siempre.
static func numeros() -> bool:
	return range(1, 7).all(func(i): return teclas["arma%d" % i][0] == TECLAS["arma%d" % i][0])

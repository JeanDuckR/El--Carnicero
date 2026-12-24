class_name Toques
## Los botones de la pantalla del celular: cuáles tiene cada diseño y dónde va cada uno. Los usa touch.gd y se acomodan en acomoda.gd.
## Lo que mueve el jugador se guarda en Ajustes (toques_mios): diseño -> botón -> [x, y, tamaño], solo los que tocó.

## nombre: [texto, x, y, radio]. Con signo menos se cuenta desde la derecha o desde abajo; sin él, desde la izquierda o desde arriba.
const DISENOS := {
	"comodo": {
		"joy": ["JOYSTICK", 150, -140, 80], "atacar": ["ATACAR", -118, -122, 66], "bloquear": ["BLOQUEAR", -266, -82, 50], "usar": ["USAR", -248, -210, 47],
		"saltar": ["SALTAR", -86, -254, 41], "arma": ["ARMA", -362, -150, 35], "pausa": ["", -222, 32, 23]},
	"clasico": {
		"joy": ["JOYSTICK", 150, -140, 80], "atacar": ["ATACAR", -112, -118, 64], "bloquear": ["BLOQUEAR", -252, -76, 48], "saltar": ["SALTAR", -72, -254, 40],
		"agachar": ["AGACHAR", -184, -246, 38], "usar": ["USAR", -294, -186, 44], "arma": ["ARMA", -366, -76, 38], "comer": ["COMER", -400, -178, 35],
		"soltar": ["SOLTAR", -292, -292, 32], "luz": ["LUZ", 142, -262, 29], "correr": ["CORRER", 62, -262, 33], "pausa": ["", -222, 32, 23]},
}
const NOMBRES := {"joy": "Joystick", "atacar": "Atacar", "bloquear": "Bloquear", "saltar": "Saltar", "agachar": "Agacharse", "usar": "Usar", "arma": "Cambiar de arma",
	"comer": "Comer", "soltar": "Soltar", "luz": "Linterna", "correr": "Correr", "pausa": "Pausa"}
const CHICO := 60                   # tamaño de cada botón, en % del de fábrica
const GRANDE := 180

static func de(d: String) -> Dictionary:
	return Ajustes.v.toques_mios.get(d, {})

## Centro y radio de un botón en una pantalla de tamaño s. `borde` = lo que tapan la cámara o las esquinas redondas.
static func donde(d: String, k: String, s: Vector2, borde: float) -> Array:
	var f: Array = DISENOS[d][k]
	var g: float = 1.0 if k == "joy" else Ajustes.parte("botones")
	var mio: Array = de(d).get(k, [])
	if mio.is_empty():
		var h: float = g if f[2] < 0 else 1.0           # los de abajo se separan al crecer; el de arriba va pegado al plano
		if f[1] > 0:                                    # los que rodean al joystick no se le acercan: él no se achica
			h = maxf(h, 1.0)
		return [_centro(f[1] * h, f[2] * h, s, borde), f[3] * g]
	var r: float = f[3] * g * float(mio[2])
	return [adentro(_centro(mio[0], mio[1], s, borde), r, s, borde), r]

static func _centro(x: float, y: float, s: Vector2, borde: float) -> Vector2:
	return Vector2(s.x - borde + x if x < 0.0 else borde + x, s.y + y if y < 0.0 else y)

## Ningún botón puede quedar fuera de la pantalla.
static func adentro(c: Vector2, r: float, s: Vector2, borde: float) -> Vector2:
	return Vector2(clampf(c.x, borde + r + 2.0, s.x - borde - r - 2.0), clampf(c.y, r + 2.0, s.y - r - 2.0))

static func tamano(d: String, k: String) -> int:
	return int(roundf(float(de(d).get(k, [0, 0, 1.0])[2]) * 100.0))

## Lo deja con el centro en c. Se guarda desde el costado que le quede más cerca, para que sirva en pantallas más anchas.
static func pon(d: String, k: String, c: Vector2, porciento: int, s: Vector2, borde: float) -> void:
	var todos: Dictionary = Ajustes.v.toques_mios.duplicate(true)
	if not todos.has(d):
		todos[d] = {}
	var x: float = c.x - (s.x - borde) if c.x > s.x / 2.0 else c.x - borde
	var y: float = c.y - s.y if c.y > s.y / 2.0 else c.y
	todos[d][k] = [snappedf(x, 0.1), snappedf(y, 0.1), clampi(porciento, CHICO, GRANDE) / 100.0]
	Ajustes.v.toques_mios = todos

## Uno solo vuelve a su lugar, o todos los del diseño (k = "").
static func olvida(d: String, k: String = "") -> void:
	var todos: Dictionary = Ajustes.v.toques_mios.duplicate(true)
	if k == "":
		todos.erase(d)
	elif todos.has(d):
		todos[d].erase(k)
		if todos[d].is_empty():
			todos.erase(d)
	Ajustes.v.toques_mios = todos

## Para zurdos: todo pasa al otro lado, menos la pausa (en la otra esquina está la vida).
static func espejo(d: String, s: Vector2, borde: float) -> void:
	for k in DISENOS[d]:
		if k != "pausa":
			var l: Array = donde(d, k, s, borde)
			pon(d, k, Vector2(s.x - l[0].x, l[0].y), tamano(d, k), s, borde)

## El joystick está a la derecha: se camina con esa mano y se mira con la otra.
static func zurdo(s: Vector2, borde: float) -> bool:
	return donde(Ajustes.v.diseno, "joy", s, borde)[0].x > s.x / 2.0

# ---------------------------------------------------------------- dibujo
## Un botón redondo. nombre: de 0 a 1, cuánto se lee su texto; a: cuánto se ve; prendido: rojo; marcado: con el borde dorado.
static func pinta(ci: CanvasItem, at: Vector2, r: float, ico: String, t: String, nombre: float, a: float, prendido: bool, marcado: bool, lado: float = 1.18) -> void:
	ci.draw_circle(at + Vector2(0, 2), r + 2.0, Color(0, 0, 0, 0.28 * a))
	ci.draw_circle(at, r, Color(0.60, 0.10, 0.07, 0.78 * a) if prendido else Color(0.08, 0.05, 0.045, 0.50 * a))
	ci.draw_arc(at, r - 1.0, 0.0, TAU, 44, Color(1.0, 0.80, 0.38, 0.95 * a) if marcado else Color(0.70, 0.58, 0.48, 0.55 * a), 3.5 if marcado else 2.0, true)
	if t == "":
		nombre = 0.0
	var l: float = r * lado
	ci.draw_texture_rect(Ui.icono(ico), Rect2(at - Vector2(l, l) / 2.0 - Vector2(0, r * 0.16 * nombre), Vector2(l, l)), false, Color(1, 1, 1, 0.95 * a))
	if nombre > 0.0:
		letras(ci, Ui.letra("fuerte"), at + Vector2(-r * 1.2, r * 0.74), t, r * 2.4, int(clampf(6.6 + r * 0.128, 9.0, 24.0)), Color(Ui.HUESO, nombre * a))

static func letras(ci: CanvasItem, f: Font, en: Vector2, t: String, ancho: float, fs: int, c: Color) -> void:
	ci.draw_string_outline(f, en, t, HORIZONTAL_ALIGNMENT_CENTER, ancho, fs, 4, Color(0, 0, 0, 0.8 * c.a))
	ci.draw_string(f, en, t, HORIZONTAL_ALIGNMENT_CENTER, ancho, fs, c)

## El joystick, de radio r, con la perilla corrida según v (de 0 a 1 para cada lado).
static func pinta_joy(ci: CanvasItem, base: Vector2, r: float, v: Vector2, activo: bool, corre: bool) -> void:
	var k: float = r / 80.0
	ci.draw_circle(base, r, Color(0.08, 0.05, 0.045, 0.34 if activo else 0.22))
	ci.draw_arc(base, r, 0.0, TAU, 48, Color(0.70, 0.58, 0.48, 0.60 if activo else 0.34), 2.0, true)
	if activo:
		for i in range(4):
			var d: Vector2 = Vector2.UP.rotated(i * PI / 2.0)
			var c: Vector2 = base + d * (r - 13.0 * k)
			ci.draw_colored_polygon(PackedVector2Array([c + d * 6.0 * k, c + (d.orthogonal() * 7.0 - d * 3.0) * k, c - (d.orthogonal() * 7.0 + d * 3.0) * k]), Color(0.93, 0.88, 0.79, 0.55))
	var perilla: Vector2 = base + v * r * 0.72
	ci.draw_circle(perilla + Vector2(0, 2), 35.0 * k, Color(0, 0, 0, 0.30 if activo else 0.18))
	ci.draw_circle(perilla, 33.0 * k, Color(0.52, 0.12, 0.09, 0.88 if activo else 0.42))
	ci.draw_arc(perilla, 33.0 * k, 0.0, TAU, 36, Color(1.0, 0.80, 0.38, 0.95) if corre else Color(0.93, 0.78, 0.62, 0.7 if activo else 0.34), 3.0 if corre else 2.0, true)
	if corre:
		ci.draw_texture_rect(Ui.icono("bota"), Rect2(perilla - Vector2(19, 19) * k, Vector2(38, 38) * k), false, Color(1, 1, 1, 0.9))

## Los textos del juego hablan de alguien que camina con la izquierda y mira con la derecha.
static func al_lado(t: String, es_zurdo: bool) -> String:
	return t.replace("la derecha", "la *").replace("la izquierda", "la derecha").replace("la *", "la izquierda") if es_zurdo else t

## Lo que venía en el archivo de ajustes: solo entran diseños y botones que existen, con números que sirvan.
static func limpia(d: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for q in DISENOS:
		if not (d.get(q) is Dictionary):
			continue
		for k in DISENOS[q]:
			var m: Variant = d[q].get(k)
			if m is Array and m.size() == 3 and m.all(func(n): return (n is float or n is int) and is_finite(n)):
				if not out.has(q):
					out[q] = {}
				out[q][k] = [clampf(m[0], -4000.0, 4000.0), clampf(m[1], -4000.0, 4000.0), clampf(m[2], CHICO / 100.0, GRANDE / 100.0)]
	return out

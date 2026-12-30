class_name Ui
## Estilo común de la interfaz: letras, colores, placas, botones, íconos y medidores.
## Las imágenes salen de herramientas/estructuras (interfaz.py, interfaz2d.py, iconos.gd, iconos.py).

const DIR := "res://arte/ui/"
const HUESO := Color(0.93, 0.88, 0.79)
const APAGADO := Color(0.68, 0.61, 0.53)
const ROJO := Color(0.90, 0.20, 0.14)
const ORO := Color(1.0, 0.80, 0.38)
const VERDE := Color(0.55, 0.88, 0.44)
const TINTA := Color(0.15, 0.10, 0.07)
const SOMBRA := Color(0.02, 0.01, 0.01, 0.85)
const ALTO_PORTADA := 597.0        # lo que mide la portada, tenga lo que tenga: así el título queda siempre en el mismo lugar

static var _letras: Dictionary = {}
static var _iconos: Dictionary = {}
static var _vestida: bool = false

# ---------------------------------------------------------------- piezas sueltas
## titulo (condensada muy gruesa), fuerte, texto, mano (manuscrita), maquina (de escribir)
static func letra(k: String) -> Font:
	if not _letras.has(k):
		var f := FontVariation.new()
		if k == "mano" or k == "maquina":
			f.base_font = load("res://arte/letras/%s.ttf" % ("ComingSoon" if k == "mano" else "CutiveMono"))
			f.variation_embolden = 0.55 if k == "mano" else 0.35
		else:
			f.base_font = load("res://arte/letras/Roboto-Regular.ttf")
			var q: Array = {"titulo": [900, 75, 1], "fuerte": [750, 78, 0], "texto": [460, 86, 0]}[k]
			f.variation_opentype = {"weight": q[0], "width": q[1]}
			f.spacing_glyph = q[2]
		_letras[k] = f
	return _letras[k]

static func img(n: String) -> Texture2D:
	return load(DIR + n + ".png")

static func hay(n: String) -> bool:
	_lista()
	return _iconos.has(n)

static func _lista() -> void:
	if _iconos.is_empty():
		var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/iconos.json"))
		var l: float = j.lado
		for i in range(j.n.size()):
			var a := AtlasTexture.new()
			a.atlas = img("iconos")
			a.region = Rect2((i % int(j.cols)) * l, (i / int(j.cols)) * l, l, l)
			_iconos[j.n[i]] = a

static func icono(n: String) -> Texture2D:
	_lista()
	return _iconos.get(n, _iconos.get("equis"))

static func ver_icono(padre: Node, n: String, lado: float, tinte: Color = Color.WHITE) -> TextureRect:
	var t := TextureRect.new()
	t.texture = icono(n) if n != "" else null
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(lado, lado)
	t.size = t.custom_minimum_size
	t.modulate = tinte
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(t)
	return t

static func texto(padre: Node, t: String, lado: int = 16, col: Color = HUESO, fuente: String = "texto", alinea: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = alinea
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", letra(fuente))
	l.add_theme_font_size_override("font_size", lado)
	l.add_theme_color_override("font_color", col)
	padre.add_child(l)
	return l

## Fondo que se estira sin deformar los bordes. margen = pixeles que no se estiran; dentro = aire hasta el contenido.
static var _marcos: Dictionary = {}

## Imagen de un marco. Queda guardada: lo que se pinta a mano en un _draw() no la retiene, y si nadie más la usa sale en blanco.
static func marco(n: String) -> Texture2D:
	if not _marcos.has(n):
		_marcos[n] = img(n)
	return _marcos[n]

static func caja(n: String, margen: Vector2, dentro: Vector2 = Vector2(-1, -1), tinte: Color = Color.WHITE) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = marco(n)
	s.texture_margin_left = margen.x
	s.texture_margin_right = margen.x
	s.texture_margin_top = margen.y
	s.texture_margin_bottom = margen.y
	if dentro.x >= 0.0:
		s.content_margin_left = dentro.x
		s.content_margin_right = dentro.x
		s.content_margin_top = dentro.y
		s.content_margin_bottom = dentro.y
	s.modulate_color = tinte
	return s

static func lisa(fondo: Color, borde: Color = Color(0, 0, 0, 0), ancho: int = 0, dentro: Vector2 = Vector2(10, 6), radio: int = 3) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fondo
	s.border_color = borde
	s.set_border_width_all(ancho)
	s.set_corner_radius_all(radio)
	s.content_margin_left = dentro.x
	s.content_margin_right = dentro.x
	s.content_margin_top = dentro.y
	s.content_margin_bottom = dentro.y
	return s

static func panel(padre: Node, estilo: StyleBox) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", estilo)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(p)
	return p

static func placa() -> StyleBoxTexture:
	return caja("placa", Vector2(42, 42), Vector2(34, 28))

## Brochazo de tinta detrás de un texto.
static func cinta(roja: bool = false, dentro: Vector2 = Vector2(46, 6), tinte: Color = Color(1, 1, 1, 0.86)) -> StyleBoxTexture:
	return caja("cinta_roja" if roja else "cinta", Vector2(90, 0), dentro, tinte)

static func fila(padre: Node, aire: int = 6, alinea: int = BoxContainer.ALIGNMENT_BEGIN) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", aire)
	h.alignment = alinea
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(h)
	return h

static func pila(padre: Node, aire: int = 4) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", aire)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(v)
	return v

## Contorno oscuro para letras que van directo sobre el juego.
static func contorno(l: Label, ancho: int = 5, col: Color = Color(0.03, 0.01, 0.01, 0.85)) -> Label:
	l.add_theme_constant_override("outline_size", ancho)
	l.add_theme_color_override("font_outline_color", col)
	return l

## Alambre de púas para separar el título del contenido.
static func alambre(padre: Node, alto: float = 22.0) -> TextureRect:
	var t := TextureRect.new()
	t.texture = img("pua")
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_TILE
	t.custom_minimum_size = Vector2(0, alto)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(t)
	return t

## Título de un panel: ícono, letras grandes y alambre debajo.
static func cabeza(padre: Node, t: String, ico: String = "", lado: int = 32, col: Color = ROJO) -> Label:
	var f: HBoxContainer = fila(padre, 12, BoxContainer.ALIGNMENT_CENTER)
	if ico != "":
		ver_icono(f, ico, lado + 8.0)
	var l: Label = contorno(texto(f, t, lado, col, "titulo", HORIZONTAL_ALIGNMENT_CENTER), 4)
	alambre(padre)
	return l

## Tecla dibujada: "Esc", "Espacio"... o la que el jugador haya elegido para una acción ("@usar"), o un código cualquiera ("#69").
## Si se está jugando con mando se ve su botón. `boton` = cuál, si no es el de siempre (Mando.TECLAS); también puede ser "@usar".
## Con `t` vacío se ve siempre el botón, y con un código, siempre la tecla.
static func tecla(padre: Node, t: String, alto: float = 32.0, boton: String = "") -> Control:
	var p := Tecla.new(t, alto, boton)
	padre.add_child(p)
	return p

class Tecla extends Control:
	var t: String
	var alto: float
	var boton: String

	func _init(que: String, lado: float, cual: String) -> void:
		t = que
		alto = lado
		boton = cual
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		add_to_group("teclas")
		cambia()

	func cambia() -> void:             # se pasó del teclado al mando o al revés
		custom_minimum_size = Vector2(Ui.ancho_tecla(t, alto, boton), alto)
		queue_redraw()

	func _draw() -> void:
		Ui.pinta_tecla(self, t, size / 2.0, alto, boton)

## Emojis del juego original y el ícono que los reemplaza.
const EMOJI := {"🪙": "moneda", "🏆": "trofeo", "👤": "persona", "👥": "personas", "🛒": "carrito", "⚔": "espada", "♾": "infinito", "⬅": "izquierda", "▶": "jugar",
	"✔": "hecho", "🔑": "llave", "🛠": "inglesa", "🔧": "inglesa", "📋": "lista", "🔥": "llama", "❄": "copo", "🛡": "escudo", "💀": "craneo", "🚪": "puerta", "✊": "fuerza",
	"🔪": "cuchilla", "🏖": "sol", "📜": "nota", "⏱": "reloj", "🕊": "mano", "🔓": "candado", "🐗": "c_jefe", "📖": "c_escritor", "🗡": "machete", "🍖": "comer", "🖼": "ojo",
	"🫣": "ojo", "👑": "corona", "❔": "duda", "🔨": "mazo", "🔫": "pistola", "💥": "escopeta", "🪨": "roca", "🌪": "viento", "🪓": "hacha", "🏹": "ballesta", "⚙": "engrane", "🏠": "casa"}

## Ícono de cada cosa de la armería que no es un arma.
const ROPA := {"cuero": "a_cuero", "malla": "a_malla", "hierro": "a_hierro", "placas": "a_placas", "sombra": "a_sombra", "mago": "a_mago", "mago_f": "a_mago_f", "mago_h": "a_mago_h",
	"mago_t": "a_mago_t", "mago_a": "a_mago_a", "amuleto": "x_amuleto", "anillo": "x_anillo", "botas": "x_botas", "guantes": "x_guantes"}

## Separa el emoji del principio: "🏆 Logros" -> ["trofeo", "Logros"].
static func sin_emoji(t: String) -> Array:
	for e in EMOJI:
		if t.begins_with(e):
			return [EMOJI[e], t.substr(e.length()).lstrip("\uFE0F ")]
	return ["", t]

## Lo que se escribe en los botones que también tienen una tecla, y cuál es.
const DE_BOTON := {" [E]": "@usar", " [B]": "@tienda", " [R]": "R", " [K]": "K"}

## Texto e ícono de un botón: "🛒 Tienda", "Cerrar [E]". La tecla no se dice en el celular ni con el mando.
static func rotula(b: Button, t: String, celular: bool) -> void:
	var sin: String = t
	for q in DE_BOTON:
		sin = sin.replace(q, "")
		t = t.replace(q, "" if celular else " (%s)" % Controles.letrero(DE_BOTON[q]))
	var par: Array = sin_emoji(t)
	b.text = par[1]
	if par[0] != "":
		b.icon = icono(par[0])
	if sin != t:
		b.set_meta("con", par[1])
		b.set_meta("sin", sin_emoji(sin)[1])
		b.add_to_group("con_tecla")
		if Mando.activo:
			b.text = b.get_meta("sin")

# debajo de 32 px la foto de la tecla no se entiende: va una lisa
static func _tecla_chica() -> StyleBoxFlat:
	var s: StyleBoxFlat = lisa(Color(0.90, 0.80, 0.67), Color(0.20, 0.13, 0.10), 2, Vector2(7, 0), 5)
	s.border_width_bottom = 4
	return s

static func _lado_letra(t: String, alto: float) -> int:
	return int(alto * (0.50 if t.length() < 3 else 0.42))

const FLECHA := {KEY_UP: Vector2.UP, KEY_DOWN: Vector2.DOWN, KEY_LEFT: Vector2.LEFT, KEY_RIGHT: Vector2.RIGHT}      # se dibujan: las letras del juego no las traen

static func ancho_tecla(t: String, alto: float, boton: String = "") -> float:
	if t == "" or (Mando.activo and not t.begins_with("#")):
		return ancho_boton(_que_boton(t, boton), alto)
	var cod: int = Controles.codigo_de(t)
	if cod < 0 and cod >= -7:
		return alto * (0.72 if cod > -4 else 1.14)
	if FLECHA.has(cod):
		return alto
	t = Controles.letrero(t)
	return maxf(alto, letra("titulo").get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, _lado_letra(t, alto)).x + 18.0)

static func _que_boton(t: String, boton: String) -> String:
	var b: String = Controles.boton_de(boton if boton != "" else t)
	return b if b != "" else "—"

## Lo mismo, dentro de un _draw().
static func pinta_tecla(ci: CanvasItem, t: String, centro: Vector2, alto: float, boton: String = "") -> void:
	if t == "" or (Mando.activo and not t.begins_with("#")):
		pinta_boton(ci, _que_boton(t, boton), centro, alto)
		return
	var cod: int = Controles.codigo_de(t)
	if cod < 0 and cod >= -7:
		pinta_raton(ci, -cod, centro, alto)
		return
	var w: float = ancho_tecla(t, alto)
	ci.draw_style_box(caja("tecla", Vector2(12, 12)) if alto >= 32.0 else _tecla_chica(), Rect2(centro - Vector2(w, alto) / 2.0, Vector2(w, alto)))
	var tinta := Color(0.13, 0.09, 0.07)
	if FLECHA.has(cod):
		var d: Vector2 = FLECHA[cod] * alto * 0.19
		ci.draw_colored_polygon(PackedVector2Array([centro + d * 1.1, centro - d * 0.7 + d.orthogonal() * 1.2, centro - d * 0.7 - d.orthogonal() * 1.2]), tinta)
		return
	t = Controles.letrero(t)
	_centra(ci, t, centro, _lado_letra(t, alto), tinta)

## Un ratón con lo que hay que apretar en rojo: 1 izquierdo, 2 derecho, 3 medio; de 4 a 7, la rueda y hacia dónde se gira.
static func pinta_raton(ci: CanvasItem, b: int, c: Vector2, alto: float) -> void:
	var gira: bool = b >= 4
	if gira:
		var d: Vector2 = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT][b - 4] * alto * 0.15
		var p: Vector2 = c + Vector2(alto * 0.36, 0)
		for q in [[Vector2(0, alto * 0.05), Color(0, 0, 0, 0.6)], [Vector2.ZERO, ORO]]:
			ci.draw_colored_polygon(PackedVector2Array([p + q[0] + d * 1.2, p + q[0] - d * 0.8 + d.orthogonal() * 1.25, p + q[0] - d * 0.8 - d.orthogonal() * 1.25]), q[1])
		c.x -= alto * 0.20
	var t := Vector2(alto * 0.66, alto * 0.96)
	var r := Rect2(c - t / 2.0, t)
	var esq: int = int(t.x * 0.46)
	var hueso := Color(0.90, 0.80, 0.67)
	var tinta := Color(0.20, 0.13, 0.10)
	ci.draw_style_box(lisa(Color(0, 0, 0, 0.5), Color(0, 0, 0, 0), 0, Vector2.ZERO, esq), Rect2(r.position + Vector2(0, alto * 0.05), t))
	ci.draw_style_box(lisa(hueso, tinta, 2, Vector2.ZERO, esq), r)
	var medio: float = r.position.y + t.y * 0.44
	if b == 1 or b == 2:
		var s: StyleBoxFlat = lisa(ROJO, tinta, 2, Vector2.ZERO, 0)
		if b == 1:
			s.corner_radius_top_left = esq
		else:
			s.corner_radius_top_right = esq
		ci.draw_style_box(s, Rect2(Vector2(r.position.x if b == 1 else c.x - 1.0, r.position.y), Vector2(t.x / 2.0 + 1.0, medio - r.position.y + 1.0)))
	ci.draw_line(Vector2(r.position.x + 1.0, medio), Vector2(r.end.x - 1.0, medio), tinta, 2.0)
	ci.draw_line(Vector2(c.x, r.position.y + 1.0), Vector2(c.x, medio), tinta, 2.0)
	var rueda := Vector2(maxf(5.0, alto * 0.17), alto * 0.27)
	ci.draw_style_box(lisa(ROJO if b >= 3 else Color(0.62, 0.50, 0.40), tinta, 2, Vector2.ZERO, int(rueda.x / 2.0)), Rect2(Vector2(c.x, r.position.y + t.y * 0.24) - rueda / 2.0, rueda))

static func _centra(ci: CanvasItem, t: String, centro: Vector2, fs: int, col: Color) -> void:
	var f: Font = letra("titulo")
	var an: float = f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	ci.draw_string(f, centro + Vector2(-an / 2.0, fs * 0.34), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

# ---------------------------------------------------------------- botones del mando
const BOTON_XBOX := {"A": Color(0.50, 0.82, 0.28), "B": Color(0.94, 0.32, 0.25), "X": Color(0.34, 0.62, 0.98), "Y": Color(0.99, 0.80, 0.24)}
const BOTON_PS := {"A": Color(0.58, 0.73, 0.98), "B": Color(0.98, 0.46, 0.42), "X": Color(0.94, 0.60, 0.84), "Y": Color(0.42, 0.86, 0.72)}
const _CRUZ := {"ARRIBA": Vector2.UP, "ABAJO": Vector2.DOWN, "IZQ": Vector2.LEFT, "DER": Vector2.RIGHT}

static func ancho_boton(b: String, alto: float) -> float:
	if b in ["A", "B", "X", "Y", "PALANCA_I", "PALANCA_D", "CRUZ"] or _CRUZ.has(b):
		return alto
	if b in ["START", "VIEW"]:
		return alto * 1.25
	return maxf(alto * 1.25, letra("titulo").get_string_size(Mando.letrero(b), HORIZONTAL_ALIGNMENT_LEFT, -1, int(alto * 0.46)).x + alto * 0.55)

## Dibuja un botón del mando (A B X Y LB RB LT RT L3 R3 START VIEW, la cruceta o una palanca) como es en el que está conectado.
static func pinta_boton(ci: CanvasItem, b: String, c: Vector2, alto: float) -> void:
	var r: float = alto * 0.46
	var claro := Color(0.95, 0.91, 0.84)
	var fondo := Color(0.13, 0.11, 0.11)
	if BOTON_XBOX.has(b):
		var col: Color = claro if Mando.estilo == "nintendo" else (BOTON_PS if Mando.estilo == "ps" else BOTON_XBOX)[b]
		ci.draw_circle(c + Vector2(0, alto * 0.06), r, Color(0, 0, 0, 0.55))
		ci.draw_circle(c, r, fondo)
		ci.draw_arc(c, r - alto * 0.04, 0.0, TAU, 32, Color(col, 0.95), maxf(1.5, alto * 0.065), true)
		if Mando.estilo == "ps":
			_figura(ci, b, c, alto * 0.19, col, maxf(2.0, alto * 0.085))
		else:
			_centra(ci, Mando.letrero(b), c, int(alto * 0.56), col)
	elif b == "CRUZ" or _CRUZ.has(b):
		var g: float = alto * 0.155                      # medio ancho de cada brazo
		for q in [[Vector2(0, alto * 0.05), 1.5, Color(0, 0, 0, 0.55)], [Vector2.ZERO, 1.5, claro], [Vector2.ZERO, 0.0, fondo]]:
			var h: float = g + q[1]
			ci.draw_rect(Rect2(c + q[0] - Vector2(h, r + q[1] - 1.5), Vector2(h, r + q[1] - 1.5) * 2.0), q[2])
			ci.draw_rect(Rect2(c + q[0] - Vector2(r + q[1] - 1.5, h), Vector2(r + q[1] - 1.5, h) * 2.0), q[2])
		for k in _CRUZ:
			var d: Vector2 = _CRUZ[k]
			var p: Vector2 = c + d * (r - alto * 0.03)
			var lado: Vector2 = d.orthogonal() * alto * 0.13
			var si: bool = k == b
			ci.draw_colored_polygon(PackedVector2Array([p, p - d * alto * 0.20 + lado, p - d * alto * 0.20 - lado]), ORO if si else Color(claro, 0.35 if b != "CRUZ" else 0.75))
	elif b == "PALANCA_I" or b == "PALANCA_D":
		ci.draw_circle(c, r, Color(0, 0, 0, 0.5))
		ci.draw_arc(c, r - 1.0, 0.0, TAU, 32, Color(claro, 0.55), 1.5, true)
		ci.draw_circle(c + Vector2(0, alto * 0.03), r * 0.70, Color(0, 0, 0, 0.6))
		ci.draw_circle(c, r * 0.70, Color(0.24, 0.21, 0.20))
		ci.draw_arc(c, r * 0.68, 0.0, TAU, 28, claro, 1.5, true)
		_centra(ci, "L" if b == "PALANCA_I" else "R", c, int(alto * 0.44), claro)
	else:
		var w: float = ancho_boton(b, alto)
		var h: float = alto * 0.80
		var s: StyleBoxFlat = lisa(fondo, claro, 2, Vector2.ZERO, int(alto * 0.22))
		s.shadow_color = Color(0, 0, 0, 0.5)
		s.shadow_size = 1
		s.shadow_offset = Vector2(0, 2)
		if b == "LT" or b == "RT":                       # los gatillos son más altos de un lado
			s.corner_radius_top_left = int(alto * (0.40 if b == "LT" else 0.16))
			s.corner_radius_top_right = int(alto * (0.40 if b == "RT" else 0.16))
		ci.draw_style_box(s, Rect2(c - Vector2(w, h) / 2.0, Vector2(w, h)))
		if b == "START" and Mando.estilo != "nintendo":
			for i in [-1.0, 0.0, 1.0]:
				ci.draw_line(c + Vector2(-alto * 0.20, i * alto * 0.15), c + Vector2(alto * 0.20, i * alto * 0.15), claro, maxf(1.5, alto * 0.065))
		elif b == "VIEW" and Mando.estilo == "xbox":
			var q := Vector2(alto * 0.30, alto * 0.24)
			ci.draw_rect(Rect2(c - q * 0.80, q), claro, false, maxf(1.5, alto * 0.05))
			ci.draw_rect(Rect2(c - q * 0.20, q), fondo)
			ci.draw_rect(Rect2(c - q * 0.20, q), claro, false, maxf(1.5, alto * 0.05))
		else:
			_centra(ci, Mando.letrero(b), c, int(alto * (0.46 if Mando.letrero(b).length() < 4 else 0.30)), claro)

# equis, círculo, cuadrado y triángulo de PlayStation
static func _figura(ci: CanvasItem, b: String, c: Vector2, l: float, col: Color, g: float) -> void:
	match b:
		"A":
			ci.draw_line(c - Vector2(l, l), c + Vector2(l, l), col, g, true)
			ci.draw_line(c + Vector2(-l, l), c + Vector2(l, -l), col, g, true)
		"B":
			ci.draw_arc(c, l * 1.15, 0.0, TAU, 24, col, g, true)
		"X":
			ci.draw_polyline(PackedVector2Array([c + Vector2(-l, -l), c + Vector2(l, -l), c + Vector2(l, l), c + Vector2(-l, l), c + Vector2(-l, -l - g * 0.5)]), col, g, true)
		"Y":
			var u := Vector2(0, -l * 1.25)
			ci.draw_polyline(PackedVector2Array([c + u, c + u.rotated(TAU / 3.0), c + u.rotated(-TAU / 3.0), c + u, c + u.rotated(TAU / 3.0).lerp(u, 0.7)]), col, g, true)

# ---------------------------------------------------------------- control de los ajustes
## Un número [−] ▓▓▓░ [+] o una lista ◀ Automática ▶. Sirve con ratón, dedo, flechas y mando.
class Perilla extends Control:
	signal cambio(valor: Variant)
	const LADO := 42.0
	var opciones: Array = []         # [[valor, nombre], ...]; vacío = número
	var valor: Variant = 0
	var minimo: int = 0
	var maximo: int = 100
	var paso: int = 5
	var sufijo: String = ""
	var agarra: bool = false
	var sobre: int = 0               # el lado que está bajo el ratón: -1 menos, 1 más

	func _init(ficha: Array, inicial: Variant, ancho: float = 330.0) -> void:
		if ficha[2] == "n":
			minimo = ficha[3]
			maximo = ficha[4]
			paso = ficha[5]
			sufijo = ficha[6]
		else:
			opciones = ficha[3]
		valor = inicial
		custom_minimum_size = Vector2(ancho, LADO)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_exited.connect(func():
			sobre = 0
			queue_redraw())

	func cual() -> int:
		for i in range(opciones.size()):
			if opciones[i][0] == valor:
				return i
		return 0

	func pon(x: Variant) -> void:
		if x != valor:
			valor = x
			queue_redraw()
			cambio.emit(valor)

	func mueve(d: int) -> void:
		if opciones.is_empty():
			pon(clampi(int(snappedf(float(valor), paso)) + d * paso, minimo, maximo))
		else:
			pon(opciones[posmod(cual() + d, opciones.size())][0])

	func _riel() -> Rect2:
		return Rect2(LADO + 8.0, 0, size.x - (LADO + 8.0) * 2.0, size.y)

	func _lleva(x: float) -> void:
		var r: Rect2 = _riel()
		pon(clampi(int(snappedf(minimo + clampf((x - r.position.x) / r.size.x, 0.0, 1.0) * (maximo - minimo), paso)), minimo, maximo))

	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
			agarra = false
			if ev.pressed:
				if ev.position.x < LADO + 4.0:
					mueve(-1)
				elif ev.position.x > size.x - LADO - 4.0 or not opciones.is_empty():
					mueve(1)
				else:
					agarra = true
					_lleva(ev.position.x)
			accept_event()
		elif ev is InputEventMouseMotion:
			var s: int = -1 if ev.position.x < LADO + 4.0 else (1 if ev.position.x > size.x - LADO - 4.0 else 0)
			if s != sobre:
				sobre = s
				queue_redraw()
			if agarra:
				_lleva(ev.position.x)
				accept_event()

	func _draw() -> void:
		var m := Vector2(16, 14)
		for s in [-1, 1]:
			var r := Rect2(0.0 if s < 0 else size.x - LADO, 0, LADO, LADO)
			var tope: bool = opciones.is_empty() and int(valor) == (minimo if s < 0 else maximo)
			draw_style_box(Ui.caja("boton_rojo" if sobre == s and not tope else "boton", m, Vector2(-1, -1), Color(0.6, 0.6, 0.6, 0.7) if tope else Color.WHITE), r)
			var c: Vector2 = r.get_center()
			var col: Color = Color(Ui.HUESO, 0.35 if tope else 1.0)
			if opciones.is_empty():
				draw_rect(Rect2(c - Vector2(7, 1.5), Vector2(14, 3)), col)
				if s > 0:
					draw_rect(Rect2(c - Vector2(1.5, 7), Vector2(3, 14)), col)
			else:
				draw_colored_polygon(PackedVector2Array([c + Vector2(6.0 * s, 0), c + Vector2(-5.0 * s, -8), c + Vector2(-5.0 * s, 8)]), col)
		var q: Rect2 = _riel()
		var f: Font = Ui.letra("fuerte")
		draw_style_box(Ui.lisa(Color(0.02, 0.013, 0.011, 0.80), Color(0.46, 0.36, 0.30, 0.75), 1, Vector2.ZERO, 5), q)
		if opciones.is_empty():
			var k: float = float(int(valor) - minimo) / maxf(1.0, maximo - minimo)
			var u := Rect2(q.position + Vector2(3, 3), Vector2((q.size.x - 6.0) * k, q.size.y - 6.0))
			if u.size.x > 1.0:
				draw_polygon(PackedVector2Array([u.position, u.position + Vector2(u.size.x, 0), u.end, u.position + Vector2(0, u.size.y)]),
					PackedColorArray([Color(0.30, 0.03, 0.02), Color(0.78, 0.12, 0.07), Color(0.56, 0.07, 0.04), Color(0.20, 0.02, 0.01)]))
				draw_rect(Rect2(u.end.x - 3.0, u.position.y, 3.0, u.size.y), Color(1.0, 0.86, 0.62))
			_escribe(f, "%d%s" % [int(valor), sufijo], q, 18)
		else:
			_escribe(f, opciones[cual()][1], q, 18)
			for i in range(opciones.size()):
				draw_circle(Vector2(q.get_center().x + (i - (opciones.size() - 1) / 2.0) * 11.0, q.end.y - 6.0), 2.2, Ui.ORO if i == cual() else Color(Ui.HUESO, 0.28))

	func _escribe(f: Font, t: String, q: Rect2, fs: int) -> void:
		var at := Vector2(q.position.x, q.get_center().y + fs * 0.36 - (3.0 if not opciones.is_empty() else 0.0))
		draw_string_outline(f, at, t, HORIZONTAL_ALIGNMENT_CENTER, q.size.x, fs, 5, Color(0.05, 0.01, 0.01, 0.85))
		draw_string(f, at, t, HORIZONTAL_ALIGNMENT_CENTER, q.size.x, fs, Ui.HUESO)

## Mancha oscura que se desvanece hacia los bordes, para poner detrás de un texto que va sobre el juego.
static var _humo: GradientTexture2D
static func humo() -> Texture2D:
	if _humo == null:
		_humo = GradientTexture2D.new()
		_humo.width = 128
		_humo.height = 64
		_humo.fill = GradientTexture2D.FILL_RADIAL
		_humo.fill_from = Vector2(0.5, 0.5)
		_humo.fill_to = Vector2(1.0, 0.5)
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		g.colors = PackedColorArray([Color(0, 0, 0, 0.80), Color(0, 0, 0, 0.58), Color(0, 0, 0, 0)])
		_humo.gradient = g
	return _humo

## Botón grande: ícono en su marco, nombre, detalle y, a la derecha, lo que se agregue a su meta "fila".
static func carta(padre: Node, ico: String, nombre: String, detalle: String, lado: Vector2, f: Callable, apagada: bool = false, roja: bool = false) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = lado
	b.disabled = apagada
	b.pressed.connect(f)
	if roja:
		b.add_theme_stylebox_override("normal", caja("boton_rojo", Vector2(16, 14), Vector2(16, 6), Color(0.82, 0.78, 0.76)))
	var h: HBoxContainer = fila(b, 12)
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 12.0
	h.offset_right = -16.0
	h.offset_top = 5.0
	h.offset_bottom = -6.0
	if ico != "":
		var marco: PanelContainer = panel(h, lisa(Color(0.02, 0.012, 0.01, 0.42), Color(0.62, 0.48, 0.38, 0.30), 1, Vector2(3, 3), 4))
		marco.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.set_meta("foto", ver_icono(marco, ico, minf(lado.y - 20.0, 58.0)))
	var v: VBoxContainer = pila(h, -1)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var n: Label = contorno(texto(v, nombre, 19 if lado.y < 64.0 else 18, HUESO, "fuerte"), 3)
	n.clip_text = true
	var d: Label = null
	if detalle != "":
		d = texto(v, detalle, 13, Color(0.80, 0.72, 0.63))
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.resized.connect(_cabe.bind(v, n, d, 19 if lado.y < 64.0 else 18, lado.y - 11.0))
	if apagada:
		h.modulate = Color(1, 1, 1, 0.55)
	b.set_meta("fila", h)
	padre.add_child(b)
	return b

## Achica la letra de una carta hasta que el nombre entre en una línea y el detalle no se salga por abajo.
static func _cabe(v: VBoxContainer, n: Label, d: Label, lado: int, alto: float) -> void:
	var f: Font = n.get_theme_font("font")
	var k: int = lado
	while k > 13 and f.get_string_size(n.text, HORIZONTAL_ALIGNMENT_LEFT, -1, k).x > v.size.x:
		k -= 1
	if n.get_theme_font_size("font_size") != k:
		n.add_theme_font_size_override("font_size", k)
	if d == null or v.size.x < 60.0:
		return
	var g: Font = d.get_theme_font("font")
	var q: int = 13
	while q > 10 and g.get_multiline_string_size(d.text, HORIZONTAL_ALIGNMENT_LEFT, v.size.x, q).y > alto - f.get_height(k) + 1.0:
		q -= 1
	if d.get_theme_font_size("font_size") != q:
		d.add_theme_font_size_override("font_size", q)

## Precio con la moneda, o en rojo si no alcanza.
static func precio(b: Button, n: int, alcanza: bool = true) -> void:
	var h: HBoxContainer = b.get_meta("fila")
	contorno(texto(h, str(n), 21, ORO if alcanza else ROJO, "titulo"), 4)
	ver_icono(h, "moneda", 28).size_flags_vertical = Control.SIZE_SHRINK_CENTER

## Estado en lugar del precio: "Tuya", "En uso"...
static func sello(b: Button, t: String, ico: String = "hecho") -> void:
	var h: HBoxContainer = b.get_meta("fila")
	texto(h, t, 15, VERDE if ico == "hecho" else APAGADO, "fuerte")
	if ico != "":
		ver_icono(h, ico, 24).size_flags_vertical = Control.SIZE_SHRINK_CENTER

## Barra fina de avance.
static func barra(padre: Node, f: float, ancho: float, alto: float = 8.0, col: Color = ORO) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(ancho, alto)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.draw.connect(func():
		c.draw_rect(Rect2(0, 0, c.size.x, alto), Color(0, 0, 0, 0.6))
		c.draw_rect(Rect2(1, 1, (c.size.x - 2.0) * clampf(f, 0.0, 1.0), alto - 2.0), col))
	padre.add_child(c)
	return c

# ---------------------------------------------------------------- aspecto de todo lo demás
## Cambia el estilo de siempre de Godot: así cualquier botón, cuadro de texto o lista sale con el de la fábrica.
static func vestir() -> void:
	if _vestida:
		return
	_vestida = true
	var t: Theme = ThemeDB.get_default_theme()
	t.default_font = letra("texto")
	ThemeDB.fallback_font = letra("texto")
	t.set_color("font_color", "Label", HUESO)
	t.set_color("font_shadow_color", "Label", SOMBRA)
	t.set_constant("shadow_offset_x", "Label", 1)
	t.set_constant("shadow_offset_y", "Label", 1)
	t.set_font("font", "Button", letra("fuerte"))
	t.set_font_size("font_size", "Button", 17)
	var m := Vector2(16, 14)
	var d := Vector2(16, 6)
	t.set_stylebox("normal", "Button", caja("boton", m, d))
	t.set_stylebox("hover", "Button", caja("boton_rojo", m, d))
	t.set_stylebox("pressed", "Button", caja("boton_hundido", m, d))
	t.set_stylebox("hover_pressed", "Button", caja("boton_hundido", m, d))
	t.set_stylebox("disabled", "Button", caja("boton", m, d, Color(0.55, 0.55, 0.55, 0.62)))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for c in [["font_color", HUESO], ["font_hover_color", Color(1, 0.97, 0.90)], ["font_pressed_color", Color(1.0, 0.86, 0.72)], ["font_hover_pressed_color", Color(1.0, 0.86, 0.72)], ["font_focus_color", HUESO], ["font_disabled_color", Color(0.60, 0.54, 0.48)], ["font_outline_color", Color(0, 0, 0, 0.7)]]:
		t.set_color(c[0], "Button", c[1])
	t.set_constant("outline_size", "Button", 3)
	t.set_constant("h_separation", "Button", 8)
	t.set_constant("icon_max_width", "Button", 30)
	t.set_color("icon_disabled_color", "Button", Color(1, 1, 1, 0.45))
	t.set_stylebox("panel", "PanelContainer", placa())
	t.set_stylebox("normal", "LineEdit", caja("placa_chica", Vector2(14, 14), Vector2(12, 6)))
	t.set_stylebox("focus", "LineEdit", lisa(Color(0, 0, 0, 0), Color(0.90, 0.35, 0.22), 2))
	t.set_color("font_color", "LineEdit", HUESO)
	t.set_color("caret_color", "LineEdit", ORO)
	for q in ["normal", "focus"]:
		t.set_stylebox(q, "TextEdit", t.get_stylebox(q, "LineEdit"))
	t.set_color("font_color", "TextEdit", HUESO)
	t.set_color("caret_color", "TextEdit", ORO)
	var riel := lisa(Color(0, 0, 0, 0.45), Color(0, 0, 0, 0), 0, Vector2(5, 0))
	t.set_stylebox("scroll", "VScrollBar", riel)
	t.set_stylebox("scroll_focus", "VScrollBar", riel)
	for q in [["grabber", Color(0.42, 0.20, 0.15)], ["grabber_highlight", Color(0.66, 0.22, 0.15)], ["grabber_pressed", Color(0.80, 0.26, 0.17)]]:
		t.set_stylebox(q[0], "VScrollBar", lisa(q[1], Color(0.08, 0.04, 0.03), 1, Vector2(5, 5)))

## La interfaz está dibujada para 1280x720 y se agranda con la ventana (el 3D no cambia).
static func escala(w: Window, k: float) -> void:
	w.content_scale_size = Vector2i(1280, 720)
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	w.content_scale_factor = k

## En las pantallas bajas de los celulares, lo que no cabe se encoge y queda centrado.
static func encoge(c: Control) -> void:
	var s: Vector2 = c.get_viewport().get_visible_rect().size
	var k: float = minf(1.0, (s.y - 16.0) / maxf(1.0, c.size.y))
	var izq: bool = c.has_meta("izquierda")        # la portada va a un lado
	c.pivot_offset = Vector2(0.0 if izq else c.size.x / 2.0, c.size.y / 2.0)
	c.scale = Vector2(k, k)
	c.position = Vector2(44.0 if izq else (s.x - c.size.x) / 2.0 + float(c.get_meta("corrido", 0.0)), (s.y - c.size.y) / 2.0)          # corrido: retrato.gd

## Título del juego a la izquierda, con una sombra detrás para que se lea sobre el patio. Lo demás se cuelga debajo.
static func portada(padre: Node) -> VBoxContainer:
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.025, 0.012, 0.012, 0.97), Color(0.025, 0.012, 0.012, 0.90), Color(0.02, 0.01, 0.01, 0.10), Color(0.02, 0.01, 0.01, 0.0)])
	g.offsets = PackedFloat32Array([0.0, 0.30, 0.56, 1.0])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 256
	gt.height = 4
	var s := TextureRect.new()
	s.texture = gt
	s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	s.set_anchors_preset(Control.PRESET_FULL_RECT)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(s)
	var vb: VBoxContainer = pila(s, 8)
	vb.set_meta("izquierda", true)
	vb.custom_minimum_size = Vector2(480, ALTO_PORTADA)
	vb.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	vb.grow_vertical = Control.GROW_DIRECTION_BOTH
	vb.offset_left = 62.0
	vb.offset_top = 0.0
	vb.offset_bottom = 0.0
	var tit: VBoxContainer = pila(vb, -34)
	contorno(texto(tit, "CARNE DE", 46, HUESO, "titulo"), 8)
	contorno(texto(tit, "CORRAL", 132, Color(0.80, 0.09, 0.06), "titulo"), 14)
	alambre(vb)
	return vb

# ---------------------------------------------------------------- medidores
static func liquido(padre: Node, r: Rect2, claro: Color, hondo: Color) -> ColorRect:
	var c := ColorRect.new()
	c.position = r.position
	c.size = r.size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/sangre.gdshader")
	m.set_shader_parameter("nube", img("nube"))
	m.set_shader_parameter("lado", r.size)
	m.set_shader_parameter("claro", claro)
	m.set_shader_parameter("hondo", hondo)
	c.material = m
	padre.add_child(c)
	return c

static func imagen(padre: Node, n: String, r: Rect2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = img(n)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.position = r.position
	t.size = r.size
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(t)
	return t

## Tubo de vidrio con la sangre del jugador, el corazón que late y el maná debajo (330 x 72).
class Vida extends Control:
	var tubo: ColorRect
	var mana: ColorRect
	var pecho: TextureRect
	var num: Label
	var de: Label
	var late: float = 0.0
	var agita: float = 0.0
	var ultimo: float = -1.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size = Vector2(330, 72)
		custom_minimum_size = size
		var fondo := ColorRect.new()
		fondo.color = Color(0.04, 0.025, 0.022, 0.86)
		fondo.position = Vector2(9, 9)
		fondo.size = Vector2(44, 44)
		fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(fondo)
		mana = Ui.liquido(self, Rect2(74, 53, 240, 9), Color(0.35, 0.62, 1.0), Color(0.05, 0.10, 0.42))
		mana.visible = false
		tubo = Ui.liquido(self, Rect2(70, 14, 248, 34), Color(0.80, 0.06, 0.04), Color(0.22, 0.01, 0.01))
		Ui.imagen(self, "vidrio", Rect2(70, 13, 248, 36))
		Ui.imagen(self, "vida", Rect2(0, 0, 330, 62))
		pecho = Ui.ver_icono(self, "corazon", 40)
		pecho.position = Vector2(11, 11)
		pecho.pivot_offset = Vector2(20, 20)
		num = Ui.texto(self, "", 25, Color(1, 0.96, 0.90), "titulo")
		num.position = Vector2(84, 13)
		num.size = Vector2(80, 34)
		num.add_theme_constant_override("outline_size", 5)
		num.add_theme_color_override("font_outline_color", Color(0.10, 0.0, 0.0, 0.85))
		de = Ui.texto(self, "", 14, Color(1, 0.88, 0.80, 0.85), "fuerte", HORIZONTAL_ALIGNMENT_RIGHT)
		de.position = Vector2(246, 14)
		de.size = Vector2(58, 34)
		de.add_theme_constant_override("outline_size", 4)
		de.add_theme_color_override("font_outline_color", Color(0.10, 0.0, 0.0, 0.7))

	func poner(hp: float, tope: float, antes: float, delta: float) -> void:
		var f: float = clampf(hp / maxf(1.0, tope), 0.0, 1.0)
		if ultimo >= 0.0 and absf(hp - ultimo) > 0.5:
			agita = minf(1.0, agita + absf(hp - ultimo) / tope * 4.0 + 0.25)
		ultimo = hp
		agita = maxf(0.0, agita - delta * 0.9)
		var m: ShaderMaterial = tubo.material
		m.set_shader_parameter("nivel", f)
		m.set_shader_parameter("antes", clampf(antes / maxf(1.0, tope), 0.0, 1.0))
		m.set_shader_parameter("agita", agita)
		num.text = str(ceili(hp))
		de.text = "/ %d" % int(tope)
		# late más rápido con menos vida
		late = fposmod(late + delta * lerpf(2.6, 1.0, f), 1.0)
		var g: float = 1.0 + (0.16 + 0.10 * (1.0 - f)) * (exp(-late * 9.0) + 0.6 * exp(-absf(late - 0.22) * 16.0)) if hp > 0.0 else 0.92
		pecho.scale = Vector2(g, g)
		pecho.modulate = Color(1, 1, 1) if hp > 0.0 else Color(0.35, 0.35, 0.35)

	func poner_mana(f: float) -> void:
		mana.visible = f >= 0.0
		if mana.visible:
			(mana.material as ShaderMaterial).set_shader_parameter("nivel", clampf(f, 0.0, 1.0))
			(mana.material as ShaderMaterial).set_shader_parameter("antes", 0.0)

## Vida de un jefe: retrato, nombre y barra (560 x 62).
class Jefe extends Control:
	var barra: ColorRect
	var nombre: Label
	var cara: TextureRect
	var antes: float = 1.0
	var agita: float = 0.0
	var viejo: float = 1.0

	func _init(quien: String = "") -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(560, 62)
		size = custom_minimum_size
		barra = Ui.liquido(self, Rect2(74, 29, 454, 20), Color(0.86, 0.10, 0.05), Color(0.26, 0.01, 0.01))
		Ui.imagen(self, "jefe", Rect2(40, 19, 520, 40))
		var p := Ui.panel(self, Ui.caja("placa_chica", Vector2(14, 14), Vector2(4, 4)))
		p.position = Vector2(0, 2)
		p.size = Vector2(60, 60)
		cara = Ui.ver_icono(p, quien, 50)
		nombre = Ui.texto(self, "", 19, Ui.HUESO, "titulo")
		nombre.position = Vector2(74, -4)
		nombre.size = Vector2(460, 26)
		nombre.add_theme_constant_override("outline_size", 5)
		nombre.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))

	func poner(t: String, f: float, delta: float) -> void:
		f = clampf(f, 0.0, 1.0)
		nombre.text = t
		if f < viejo - 0.001:
			agita = minf(1.0, agita + 0.5)
		viejo = f
		agita = maxf(0.0, agita - delta)
		antes = f if antes < f else maxf(f, antes - delta * 0.22)
		var m: ShaderMaterial = barra.material
		m.set_shader_parameter("nivel", f)
		m.set_shader_parameter("antes", antes)
		m.set_shader_parameter("agita", agita * 0.6)

## Cinta con el norte (380 x 40).
class Brujula extends Control:
	const NOMBRES := {0: "N", 45: "NE", 90: "E", 135: "SE", 180: "S", 225: "SO", 270: "O", 315: "NO"}
	var rumbo: float = 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(380, 40)
		size = custom_minimum_size

	func poner(g: float) -> void:
		if absf(wrapf(g - rumbo, -180.0, 180.0)) > 0.15:
			rumbo = g
			queue_redraw()

	func _draw() -> void:
		draw_texture_rect(Ui.marco("cinta"), Rect2(-26, -6, size.x + 52, 46), false, Color(1, 1, 1, 0.62))
		var c: float = size.x / 2.0
		var esc: float = size.x / 150.0            # 150 grados a la vista
		var f1: Font = Ui.letra("titulo")
		var f2: Font = Ui.letra("fuerte")
		var g0: int = int(floor((rumbo - 75.0) / 15.0)) * 15
		for i in range(12):
			var g: int = g0 + i * 15
			var x: float = c + (g - rumbo) * esc
			var a: float = clampf((1.0 - absf(x - c) / c) * 2.4, 0.0, 1.0)
			if a <= 0.0:
				continue
			var k: int = posmod(g, 360)
			if NOMBRES.has(k):
				var card: bool = k % 90 == 0
				var t: String = NOMBRES[k]
				var fs: int = 21 if card else 14
				var f: Font = f1 if card else f2
				var w: float = f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
				var col: Color = Ui.ROJO if k == 0 else (Ui.HUESO if card else Ui.APAGADO)
				draw_string_outline(f, Vector2(x - w / 2.0, 24 if card else 22), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.7 * a))
				draw_string(f, Vector2(x - w / 2.0, 24 if card else 22), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(col, a))
			else:
				draw_line(Vector2(x, 11), Vector2(x, 21), Color(Ui.APAGADO, a * 0.8), 2.0)
		draw_colored_polygon(PackedVector2Array([Vector2(c - 6, 34), Vector2(c + 6, 34), Vector2(c, 26)]), Ui.ORO)

## Mira: se abre al atacar, se vuelve dorada si hay algo que usar y marca con una equis los golpes que aciertan.
class Mira extends Control:
	var abre: float = 0.0
	var usa: bool = false
	var marca: float = 0.0
	var mato: bool = false
	var guarda: float = 0.0       # arcos a los lados mientras se bloquea
	var freno: float = 0.0        # la guardia paró un golpe
	var oro: float = 0.0          # parry
	var dice: String = "¡PARRY!"
	var tinte := Color(1.0, 0.84, 0.42)

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func acierto(m: bool) -> void:
		mato = m or (mato and marca > 0.5)
		marca = 1.0
		queue_redraw()

	func para() -> void:
		freno = 1.0

	func parry() -> void:
		oro = 1.0
		dice = "¡PARRY!"
		tinte = Color(1.0, 0.84, 0.42)

	func sorpresa() -> void:
		oro = 1.0
		dice = "¡POR SORPRESA!"
		tinte = Color(1.0, 0.36, 0.24)

	func guardia(arriba: bool, delta: float) -> void:
		var g: float = move_toward(guarda, 1.0 if arriba else 0.0, delta * 12.0)
		if g != guarda or freno > 0.0 or oro > 0.0:
			queue_redraw()
		guarda = g
		freno = maxf(0.0, freno - delta * 3.6)
		oro = maxf(0.0, oro - delta * 1.7)

	func _arcos(r: float, ancho: float, c: Color) -> void:
		for lado in [0.0, PI]:
			draw_arc(Vector2.ZERO, r, lado - 0.72, lado + 0.72, 18, c, ancho, true)

	func poner(a: float, u: bool, delta: float) -> void:
		if marca > 0.0:
			marca = maxf(0.0, marca - delta * 3.4)
			queue_redraw()
		if absf(a - abre) > 0.01 or u != usa:
			abre = a
			usa = u
			queue_redraw()

	func _draw() -> void:
		var col: Color = Color(1.0, 0.82, 0.42, 0.95) if usa else Color(0.96, 0.92, 0.85, 0.78)
		var g: float = 6.0 + 9.0 * abre
		for q in [[Color(0, 0, 0, 0.55), 4.0, 1.0], [col, 2.0, 0.0]]:
			for d in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
				draw_line(d * (g - q[2]), d * (g + 6.0 + q[2]), q[0], q[1])
			draw_circle(Vector2.ZERO, q[1] * (0.95 if usa else 0.62), q[0])
		if guarda > 0.0:
			var rg: float = 40.0 - 8.0 * guarda - 6.0 * freno
			_arcos(rg, 6.0, Color(0, 0, 0, 0.45 * guarda))
			_arcos(rg, 3.0 + 2.5 * freno, Color(0.80, 0.90, 1.0, 0.85 * guarda).lerp(Color(1.0, 0.66, 0.28, guarda), minf(1.0, freno * 1.5)))
		if oro > 0.0:
			var av: float = 1.0 - oro
			var ro: float = 30.0 + 62.0 * (1.0 - pow(1.0 - av, 3.0))
			draw_arc(Vector2.ZERO, ro, 0.0, TAU, 56, Color(0, 0, 0, 0.35 * oro), 9.0 * oro + 2.0, true)
			draw_arc(Vector2.ZERO, ro, 0.0, TAU, 56, Color(tinte, minf(1.0, oro * 1.6)), 6.0 * oro + 1.0, true)
			var f: Font = Ui.letra("titulo")
			var en := Vector2(-150, 84.0 - 10.0 * oro)
			draw_string_outline(f, en, dice, HORIZONTAL_ALIGNMENT_CENTER, 300, 30, 7, Color(0.05, 0.02, 0.0, minf(1.0, oro * 2.2) * 0.85))
			draw_string(f, en, dice, HORIZONTAL_ALIGNMENT_CENTER, 300, 30, Color(tinte, minf(1.0, oro * 2.2)))
		if marca > 0.0:
			var c: Color = Color(1.0, 0.18, 0.10, marca) if mato else Color(1, 1, 1, marca * 0.95)
			var r: float = 13.0 + 7.0 * (1.0 - marca)
			for q in [[Color(0, 0, 0, 0.6 * marca), 6.0, 1.5], [c, 3.0, 0.0]]:
				for d in [Vector2(1, 1), Vector2(1, -1), Vector2(-1, 1), Vector2(-1, -1)]:
					draw_line(d.normalized() * (r - q[2]), d.normalized() * (r + (13.0 if mato else 9.0) + q[2]), q[0], q[1])

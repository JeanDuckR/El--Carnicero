class_name Tele
extends Control
## Lo que el canal OINK 24 pone encima de la imagen: cortina, titulares, letras que corren, reloj, presentación de cada bandido,
## y lo que pone el televisor: líneas, esquinas oscuras, nieve y barras de «sin señal». Lo maneja noticias.gd.

const ROJO := Color(0.80, 0.07, 0.10)
const MARINO := Color(0.035, 0.075, 0.20)
const BLANCO := Color(0.96, 0.97, 1.0)
const ORO := Color(1.0, 0.80, 0.30)
const CINTA := ["Piden a los vecinos de Villa Lodo que cierren puertas y ventanas", "Se agotaron los mazos en todas las ferreterías de la ciudad", "La Matanza S.A. sigue cerrada tras la fuga de un operario",
	"Médicos recuerdan: el agua de la olla no es un spa", "Los saqueadores preguntan por el ex operario 47: lo vieron en una playa, con un coco", "Pronóstico: noche calurosa, con chaparrones de barro"]

var k: float = 1.0                # alto de la pantalla / 720
var intro: float = -1.0           # segundos de la cortina del canal (-1: no se ve)
var franja: float = 0.0           # cuánto asomó el titular (0 a 1)
var titular: String = ""
var bajada: String = ""
var vivo: float = 0.0             # cartel EN VIVO
var lugar: String = ""
var nieve: float = 0.0            # 1 = solo nieve
var sin_senal: float = 0.0
var ficha: Dictionary = {}        # bandido que se presenta: {n: nombre, d: apodo, p: precio, izq: letras a la izquierda}
var ficha_t: float = 0.0
var aviso: String = ""            # letra grande en el centro (Sintonizando..., CONTINUARÁ...)
var aviso_a: float = 0.0
var pantalla: float = 1.0         # líneas y esquinas de televisor
var apagon: float = -1.0          # segundos desde que se apagó el televisor (menos de 0: prendido)
var caja: Rect2                   # fondo oscuro de los subtítulos (lo pone cine.gd)
var reloj: float = 19 * 3600.0 + 47 * 60.0
var _t: float = 0.0
var _cinta: float = 0.0
var _rojo: ColorRect
var _capa: Control                # lo que va encima del teñido rojo
var _lineas: ImageTexture
var _esquinas: GradientTexture2D
var _nieve: Texture2D
var _barras: Texture2D
var _fondo: Texture2D
var _logo: Texture2D
var _logo_g: Texture2D

const DIBUJOS := ["res://modelos/est/s_nieve_c.png", "res://modelos/est/s_senal_c.png", "res://arte/ui/oink_fondo.jpg", "res://arte/ui/oink.png", "res://arte/ui/oink_g.png"]

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_nieve = load(DIBUJOS[0])
	_barras = load(DIBUJOS[1])
	_fondo = load(DIBUJOS[2])
	_logo = load(DIBUJOS[3])
	_logo_g = load(DIBUJOS[4])
	var im := Image.create(1, 4, false, Image.FORMAT_RGBA8)
	for y in range(4):
		im.set_pixel(0, y, Color(0, 0, 0, [0.0, 0.05, 0.14, 0.05][y]))
	_lineas = ImageTexture.create_from_image(im)
	_esquinas = GradientTexture2D.new()
	_esquinas.width = 256
	_esquinas.height = 256
	_esquinas.fill = GradientTexture2D.FILL_RADIAL
	_esquinas.fill_from = Vector2(0.5, 0.5)
	_esquinas.fill_to = Vector2(1.0, 1.0)
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.66, 0.88, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.02), Color(0, 0, 0, 0.24), Color(0, 0, 0, 0.72)])
	_esquinas.gradient = g
	_rojo = ColorRect.new()          # tiñe la imagen congelada en cada presentación
	_rojo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rojo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rojo.color = Color(1.0, 0.52, 0.33)
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	_rojo.material = m
	_rojo.visible = false
	add_child(_rojo)
	_capa = Control.new()
	_capa.set_anchors_preset(Control.PRESET_FULL_RECT)
	_capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_capa.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_capa.draw.connect(_dibuja)
	add_child(_capa)

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_t += delta
	reloj += delta
	_cinta += delta
	_rojo.visible = not ficha.is_empty()
	_capa.queue_redraw()

## Alto que ocupan los titulares: los subtítulos van justo encima.
func piso() -> float:
	return size.y - lerpf(24.0, 128.0, 1.0 - pow(1.0 - franja, 3.0)) * k

func _dibuja() -> void:
	k = size.y / 720.0
	var c: Control = _capa
	if intro >= 0.0:
		_cortina(c)
	if not ficha.is_empty():
		_presenta(c)
	if franja > 0.001:
		_titulares(c)
	if vivo > 0.001:
		_en_vivo(c)
	if caja.has_area():
		c.draw_rect(caja, Color(0.01, 0.01, 0.02, 0.62))
	if sin_senal > 0.0:
		c.draw_texture_rect(_barras, Rect2(Vector2.ZERO, size), false, Color(1, 1, 1, sin_senal))
	if nieve > 0.0:
		var lado: Vector2 = size / (2.6 * k)
		c.draw_texture_rect_region(_nieve, Rect2(Vector2.ZERO, size), Rect2(Vector2(randi() % 256, randi() % 256), lado), Color(1, 1, 1, nieve))
		if nieve > 0.25:             # una franja que baja, como en los televisores viejos
			var y: float = fposmod(_t * 0.7, 1.3) - 0.15
			c.draw_rect(Rect2(0, y * size.y, size.x, size.y * 0.09), Color(1, 1, 1, 0.10 * nieve))
	if pantalla > 0.0:
		c.draw_texture_rect(_lineas, Rect2(Vector2.ZERO, size), true, Color(1, 1, 1, pantalla))
		c.draw_texture_rect(_esquinas, Rect2(Vector2.ZERO, size), false, Color(1, 1, 1, pantalla))
	if apagon >= 0.0:
		_se_apaga(c)
	if aviso != "" and aviso_a > 0.0:
		_centro(c, aviso, size.y * 0.5, int(58 * k), Color(BLANCO, aviso_a), "titulo")

## Como los televisores de tubo: la imagen se aplasta en una raya, la raya se junta en un punto y se va.
func _se_apaga(c: Control) -> void:
	var h: float = size.y * 0.5 * pow(clampf(apagon / 0.12, 0.0, 1.0), 0.6)
	c.draw_rect(Rect2(0, 0, size.x, h), Color.BLACK)
	c.draw_rect(Rect2(0, size.y - h, size.x, h), Color.BLACK)
	var a: float = 1.0 - clampf((apagon - 0.18) / 0.26, 0.0, 1.0)
	var w: float = size.x * lerpf(1.0, 0.02, smoothstep(0.08, 0.34, apagon))
	for q in [[26.0, 0.10], [10.0, 0.28], [4.0, 1.0]]:
		c.draw_rect(Rect2((size.x - w) / 2.0, size.y / 2.0 - q[0] * k / 2.0, w, q[0] * k), Color(0.86, 0.94, 1.0, a * q[1]))

func _centro(c: Control, t: String, y: float, lado: int, col: Color, letra: String) -> void:
	var f: Font = Ui.letra(letra)
	var w: float = f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, lado).x
	var p := Vector2((size.x - w) / 2.0, y + lado * 0.35)
	c.draw_string_outline(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, lado, int(9 * k), Color(0, 0, 0, 0.75 * col.a))
	c.draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, lado, col)

static func _sale(x: float) -> float:         # llega pasándose un poco y vuelve
	x = clampf(x, 0.0, 1.0)
	return 1.0 + 2.7 * pow(x - 1.0, 3.0) + 1.7 * pow(x - 1.0, 2.0)

# ---------------------------------------------------------------- cortina del canal
func _cortina(c: Control) -> void:
	var t: float = intro
	var alto: float = size.y * (1.10 + 0.05 * t)
	var ancho: float = maxf(alto * 1280.0 / 720.0, size.x * 1.05)
	alto = maxf(alto, ancho * 720.0 / 1280.0)
	c.draw_texture_rect(_fondo, Rect2((size.x - ancho) / 2.0, (size.y - alto) * 0.5, ancho, alto), false)
	for i in range(3):                       # tres barridos de luz, uno por golpe de la música
		var u: float = (t - 0.42 - 0.19 * i) / 0.45
		if u > 0.0 and u < 1.0:
			var x: float = lerpf(-0.3, 1.3, u) * size.x
			var w: float = size.x * 0.10
			c.draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + w, 0), Vector2(x + w - size.y * 0.35, size.y), Vector2(x - size.y * 0.35, size.y)]), Color(0.75, 0.88, 1.0, 0.30 * sin(u * PI)))
	var e: float = _sale((t - 0.20) / 0.42)
	var lw: float = minf(size.x * 0.62, size.y * 1.15) * lerpf(2.4, 1.0, e) * (1.0 + 0.012 * maxf(0.0, t - 0.7))
	var lh: float = lw * 320.0 / 1024.0
	var a: float = clampf((t - 0.20) / 0.18, 0.0, 1.0)
	c.draw_texture_rect(_logo_g, Rect2((size.x - lw) / 2.0 + 7.0 * k, size.y * 0.47 - lh / 2.0 + 9.0 * k, lw, lh), false, Color(0, 0, 0, 0.45 * a))
	c.draw_texture_rect(_logo_g, Rect2((size.x - lw) / 2.0, size.y * 0.47 - lh / 2.0, lw, lh), false, Color(1, 1, 1, a))
	var b: float = clampf((t - 1.06) / 0.16, 0.0, 1.0)
	if b > 0.0:                              # el acorde final trae la placa roja
		var f: Font = Ui.letra("titulo")
		var ls: int = int(40 * k)
		var txt: String = "EDICIÓN ESPECIAL"
		var tw: float = f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, ls).x + 64.0 * k
		var r := Rect2((size.x - tw * b) / 2.0, size.y * 0.70, tw * b, 60.0 * k)
		c.draw_rect(r, ROJO)
		c.draw_rect(Rect2(r.position + Vector2(0, r.size.y - 5.0 * k), Vector2(r.size.x, 5.0 * k)), ORO)
		if b >= 1.0:
			c.draw_string(f, Vector2(r.position.x + 32.0 * k, r.position.y + 43.0 * k), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, ls, BLANCO)
		c.draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.55 * clampf(1.0 - (t - 1.06) / 0.35, 0.0, 1.0)))

# ---------------------------------------------------------------- titulares
func _titulares(c: Control) -> void:
	var s: float = 1.0 - pow(1.0 - franja, 3.0)
	var f1: Font = Ui.letra("titulo")
	var f2: Font = Ui.letra("fuerte")
	var y: float = size.y - 116.0 * k * s
	var x0: float = size.x * 0.035
	var ancho: float = size.x - x0 * 2.0
	# ÚLTIMA HORA
	var ls: int = int(25 * k)
	var tag: String = "ÚLTIMA HORA"
	var tw: float = f1.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, ls).x + 34.0 * k
	c.draw_rect(Rect2(x0, y, tw, 76.0 * k), ROJO)
	c.draw_rect(Rect2(x0, y, tw, 76.0 * k * (0.5 + 0.5 * sin(_t * 3.0)) * 0.18), Color(1, 1, 1, 0.20))
	c.draw_string(f1, Vector2(x0 + 17.0 * k, y + 47.0 * k), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, ls, BLANCO)
	# titular
	c.draw_rect(Rect2(x0 + tw, y, ancho - tw, 76.0 * k), Color(0.95, 0.955, 0.97, 0.96))
	c.draw_rect(Rect2(x0 + tw, y, 7.0 * k, 76.0 * k), ORO)
	var hueco: float = ancho - tw - 36.0 * k
	var l1: int = int(34 * k)
	while l1 > 8 and f1.get_string_size(titular, HORIZONTAL_ALIGNMENT_LEFT, -1, l1).x > hueco:
		l1 -= 1
	c.draw_string(f1, Vector2(x0 + tw + 22.0 * k, y + 38.0 * k), titular, HORIZONTAL_ALIGNMENT_LEFT, -1, l1, MARINO)
	var l2: int = int(21 * k)
	while l2 > 7 and f2.get_string_size(bajada, HORIZONTAL_ALIGNMENT_LEFT, -1, l2).x > hueco:
		l2 -= 1
	c.draw_string(f2, Vector2(x0 + tw + 22.0 * k, y + 64.0 * k), bajada, HORIZONTAL_ALIGNMENT_LEFT, -1, l2, Color(0.24, 0.26, 0.34))
	# letras que corren y reloj
	var yc: float = y + 76.0 * k
	c.draw_rect(Rect2(0, yc, size.x, size.y - yc), MARINO)
	c.draw_rect(Rect2(0, yc, size.x, 3.0 * k), ROJO)
	var lc: int = int(19 * k)
	var base: float = yc + 27.0 * k
	var todo: String = "      ●      ".join(CINTA) + "      ●      "
	var largo: float = f2.get_string_size(todo, HORIZONTAL_ALIGNMENT_LEFT, -1, lc).x
	var x: float = x0 - fposmod(_cinta * 95.0 * k, largo)
	while x < size.x:
		c.draw_string(f2, Vector2(x, base), todo, HORIZONTAL_ALIGNMENT_LEFT, -1, lc, Color(0.86, 0.90, 1.0))
		x += largo
	var h: String = "%02d:%02d" % [int(reloj / 3600.0) % 24, int(reloj / 60.0) % 60]
	var hw: float = f1.get_string_size(h, HORIZONTAL_ALIGNMENT_LEFT, -1, int(24 * k)).x + 28.0 * k
	c.draw_rect(Rect2(size.x - x0 - hw, yc, hw + x0, size.y - yc), ROJO)
	c.draw_string(f1, Vector2(size.x - x0 - hw + 14.0 * k, base + 1.0 * k), h, HORIZONTAL_ALIGNMENT_LEFT, -1, int(24 * k), BLANCO)
	# logo, arriba a la derecha
	var gw: float = 168.0 * k
	c.draw_texture_rect(_logo, Rect2(size.x - x0 - gw, 26.0 * k, gw, gw * 120.0 / 384.0), false, Color(1, 1, 1, 0.92 * s))

func _en_vivo(c: Control) -> void:
	var f1: Font = Ui.letra("titulo")
	var f2: Font = Ui.letra("fuerte")
	var x0: float = size.x * 0.035
	var y: float = 28.0 * k
	var ls: int = int(23 * k)
	var tw: float = f1.get_string_size("EN VIVO", HORIZONTAL_ALIGNMENT_LEFT, -1, ls).x + 54.0 * k
	c.draw_rect(Rect2(x0, y, tw, 38.0 * k), Color(ROJO, vivo))
	c.draw_circle(Vector2(x0 + 21.0 * k, y + 19.0 * k), 7.0 * k, Color(1, 1, 1, vivo * (1.0 if fposmod(_t, 1.0) < 0.6 else 0.25)))
	c.draw_string(f1, Vector2(x0 + 38.0 * k, y + 27.5 * k), "EN VIVO", HORIZONTAL_ALIGNMENT_LEFT, -1, ls, Color(BLANCO, vivo))
	if lugar != "":
		var lw: float = f2.get_string_size(lugar, HORIZONTAL_ALIGNMENT_LEFT, -1, int(19 * k)).x + 28.0 * k
		c.draw_rect(Rect2(x0 + tw, y, lw, 38.0 * k), Color(MARINO, 0.86 * vivo))
		c.draw_string(f2, Vector2(x0 + tw + 14.0 * k, y + 26.0 * k), lugar, HORIZONTAL_ALIGNMENT_LEFT, -1, int(19 * k), Color(BLANCO, vivo))

# ---------------------------------------------------------------- presentación de un bandido: imagen congelada, nombre enorme y precio
func _presenta(c: Control) -> void:
	var t: float = ficha_t
	var izq: bool = ficha.izq
	var f1: Font = Ui.letra("titulo")
	var f2: Font = Ui.letra("fuerte")
	var e: float = _sale(t / 0.20)
	var e2: float = _sale((t - 0.10) / 0.20)
	var e3: float = _sale((t - 0.20) / 0.20)
	var ln: int = int(118 * k)
	var tope: float = size.x * 0.60
	while ln > 20 and f1.get_string_size(ficha.n, HORIZONTAL_ALIGNMENT_LEFT, -1, ln).x > tope:
		ln -= 2
	var nw: float = f1.get_string_size(ficha.n, HORIZONTAL_ALIGNMENT_LEFT, -1, ln).x
	var x0: float = size.x * 0.045 if izq else size.x * 0.955 - nw
	var fuera: float = -size.x * 0.7 if izq else size.x * 0.7
	var y0: float = size.y * 0.60
	c.draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.95, 0.85, 0.75 * clampf(1.0 - t / 0.13, 0.0, 1.0)))       # destello de la foto
	var gira := Transform2D(-0.075, Vector2(x0 + nw * 0.5, y0))
	gira.x *= 1.0
	gira.y = Vector2(gira.y.x - 0.16, gira.y.y)            # letras inclinadas
	var va: float = lerpf(fuera, 0.0, e) + (8.0 * t * k if izq else -8.0 * t * k)
	c.draw_set_transform_matrix(gira)
	var h: float = ln * 1.0
	c.draw_colored_polygon(PackedVector2Array([Vector2(-nw * 0.5 - 30 * k + va, -h * 0.62), Vector2(nw * 0.5 + 46 * k + va, -h * 0.74), Vector2(nw * 0.5 + 24 * k + va, h * 0.40), Vector2(-nw * 0.5 - 52 * k + va, h * 0.34)]), Color(0.03, 0.015, 0.015, 0.94))
	c.draw_colored_polygon(PackedVector2Array([Vector2(-nw * 0.5 - 52 * k + va, h * 0.34), Vector2(nw * 0.5 + 24 * k + va, h * 0.40), Vector2(nw * 0.5 + 18 * k + va, h * 0.50), Vector2(-nw * 0.5 - 40 * k + va, h * 0.44)]), ROJO)
	c.draw_string(f1, Vector2(-nw * 0.5 + 6 * k + va, h * 0.24 + 6 * k), ficha.n, HORIZONTAL_ALIGNMENT_LEFT, -1, ln, ROJO)
	c.draw_string(f1, Vector2(-nw * 0.5 + va, h * 0.24), ficha.n, HORIZONTAL_ALIGNMENT_LEFT, -1, ln, Color(0.98, 0.94, 0.86))
	var ld: int = int(29 * k)
	var dw: float = f2.get_string_size(ficha.d, HORIZONTAL_ALIGNMENT_LEFT, -1, ld).x
	var xd: float = (-nw * 0.5 if izq else nw * 0.5 - dw) + lerpf(fuera, 0.0, e2)
	c.draw_rect(Rect2(xd - 14 * k, h * 0.58, dw + 28 * k, 42 * k), Color(0.98, 0.94, 0.86))
	c.draw_string(f2, Vector2(xd, h * 0.58 + 31 * k), ficha.d, HORIZONTAL_ALIGNMENT_LEFT, -1, ld, Color(0.10, 0.04, 0.03))
	var lp: int = int(33 * k)
	var pr: String = "SE BUSCA   " + ficha.p
	var pw: float = f1.get_string_size(pr, HORIZONTAL_ALIGNMENT_LEFT, -1, lp).x
	var xp: float = (-nw * 0.5 if izq else nw * 0.5 - pw) + lerpf(fuera, 0.0, e3)
	c.draw_string_outline(f1, Vector2(xp, -h * 0.86), pr, HORIZONTAL_ALIGNMENT_LEFT, -1, lp, int(9 * k), Color(0.03, 0.015, 0.015, 0.9))
	c.draw_string(f1, Vector2(xp, -h * 0.86), pr, HORIZONTAL_ALIGNMENT_LEFT, -1, lp, ORO)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)

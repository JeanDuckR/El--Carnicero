class_name Tinta
extends RefCounted
## Dibujo a mano para las caricaturas de las notas (caricatura.gd): figuras con volumen, manchas suaves y líneas de tinta de ancho variable.
## Todo termina en una lista de triángulos, así una figura entera se pinta de una sola vez y sin cargar ninguna imagen.
## Cada repaso mueve un poco los trazos: al alternarlos, la figura tiembla como en los dibujos animados hechos a mano.

const NEGRO := Color(0.085, 0.03, 0.028)
const LUZ := Vector2(-0.55, -0.83)            # de dónde viene la luz

var p := PackedVector2Array()
var c := PackedColorArray()
var i := PackedInt32Array()
var repaso: float = 0.0
var tiembla: float = 1.3
var recorte := PackedVector2Array()           # si tiene algo, las manchas no se salen de esta figura
var _f1: float = 0.0
var _f2: float = 0.0
var _vueltas := {}                            # cuántos puntos -> esos puntos repartidos en un círculo

func _circulo(n: int) -> PackedVector2Array:
	if not _vueltas.has(n):
		var l := PackedVector2Array()
		for j in range(n):
			l.append(Vector2.from_angle(TAU * j / n))
		_vueltas[n] = l
	return _vueltas[n]

func limpia(fase: float) -> void:
	p.clear()
	c.clear()
	i.clear()
	recorte = PackedVector2Array()
	repaso = fase
	_f1 = fase * 2.4
	_f2 = fase * 3.1

func pinta(lienzo: RID) -> void:
	if not i.is_empty():
		RenderingServer.canvas_item_add_triangle_array(lienzo, i, p, c)

## Corre un punto lo que tiembla la mano: los que están cerca se mueven parecido, así las figuras no se rompen.
func mueve(q: Vector2) -> Vector2:
	return Vector2(q.x + tiembla * 1.2 * sin(q.y * 0.061 + q.x * 0.043 + _f1), q.y + tiembla * 1.2 * cos(q.x * 0.057 - q.y * 0.037 - _f2))

# ---------------------------------------------------------------- líneas
## Una curva suave que pasa por todos los puntos.
func curva(k: PackedVector2Array, cerrada: bool = true, n: int = 6) -> PackedVector2Array:
	var m: int = k.size()
	var q := PackedVector2Array()
	q.resize(m)
	for j in range(m):
		q[j] = mueve(k[j])
	var tramos: int = m if cerrada else m - 1
	var out := PackedVector2Array()
	out.resize(tramos * n + (0 if cerrada else 1))
	var o: int = 0
	for j in range(tramos):
		var a: Vector2 = q[j]
		var b: Vector2 = q[(j + 1) % m]
		var antes: Vector2 = q[(j - 1 + m) % m] if cerrada or j > 0 else a * 2.0 - b
		var luego: Vector2 = q[(j + 2) % m] if cerrada or j < m - 2 else b * 2.0 - a
		for s in range(n):
			out[o] = a.cubic_interpolate(b, antes, luego, float(s) / n)
			o += 1
	if not cerrada:
		out[o] = q[m - 1]
	return out

## Contorno de un óvalo, un poco desparejo. Ya viene con el temblor.
func ovalo(centro: Vector2, radios: Vector2, giro: float = 0.0, n: int = 20, deforme: float = 0.0) -> PackedVector2Array:
	var out: PackedVector2Array = _circulo(n).duplicate()
	var cg: float = cos(giro)
	var sg: float = sin(giro)
	for j in range(n):
		var d: Vector2 = out[j] * radios
		if deforme > 0.0:
			var a: float = TAU * j / n
			d *= 1.0 + deforme * (sin(a * 2.0 + centro.x) * 0.6 + sin(a * 3.0 + centro.y * 1.7) * 0.4)
		out[j] = mueve(centro + Vector2(d.x * cg - d.y * sg, d.x * sg + d.y * cg))
	return out

## Trazo que empieza con un ancho, engorda o adelgaza en el medio y termina con otro.
func trazo(q: PackedVector2Array, a0: float, a1: float, a2: float, col: Color = NEGRO) -> void:
	var n: int = q.size()
	if n < 2:
		return
	var b: int = p.size()
	p.resize(b + n * 2)
	_tine(n * 2, col)
	var paso: float = 2.0 / (n - 1)
	var u: float = 0.0
	var o: int = b
	var antes: Vector2 = q[0]
	for j in range(n):
		var este: Vector2 = q[j]
		var w: float = (a0 + (a1 - a0) * u if u < 1.0 else a1 + (a2 - a1) * (u - 1.0)) * 0.5
		var t: Vector2 = ((q[j + 1] if j < n - 1 else este) - antes).normalized().orthogonal() * w
		p[o] = este + t
		p[o + 1] = este - t
		o += 2
		u += paso
		antes = este
	_cose(b, n, false)

func _tine(n: int, col: Color) -> void:
	var l := PackedColorArray()
	l.resize(n)
	l.fill(col)
	c.append_array(l)

## Une los pares de puntos que empiezan en b en una tira de triángulos.
func _cose(b: int, n: int, cerrada: bool) -> void:
	var o: int = i.size()
	var tramos: int = n if cerrada else n - 1
	i.resize(o + tramos * 6)
	for j in range(tramos):
		var x: int = b + j * 2
		var y: int = x + 2 if j < n - 1 else b
		i[o] = x
		i[o + 1] = x + 1
		i[o + 2] = y
		i[o + 3] = x + 1
		i[o + 4] = y + 1
		i[o + 5] = y
		o += 6

## Lo mismo, dando los puntos por los que pasa.
func linea(k: PackedVector2Array, a0: float, a1: float, a2: float, col: Color = NEGRO, n: int = 5) -> void:
	trazo(curva(k, false, n), a0, a1, a2, col)

## Borde de una figura cerrada: más gordo abajo y a la derecha, donde no da la luz.
func contorno(q: PackedVector2Array, ancho: float, col: Color = NEGRO) -> void:
	var n: int = q.size()
	var b: int = p.size()
	var medio := Vector2.ZERO
	for x in q:
		medio += x
	medio /= n
	p.resize(b + n * 2)
	_tine(n * 2, col)
	var o: int = b
	var fase: float = repaso * 2.0
	var antes: Vector2 = q[n - 1]
	for j in range(n):
		var este: Vector2 = q[j]
		var t: Vector2 = (q[j + 1 if j < n - 1 else 0] - antes).normalized().orthogonal()
		t *= ancho * (0.62 - 0.34 * (este - medio).normalized().dot(LUZ) + 0.10 * sin(j * 1.9 + fase))
		p[o] = este + t
		p[o + 1] = este - t
		o += 2
		antes = este
	_cose(b, n, true)

# ---------------------------------------------------------------- rellenos
## Relleno con volumen: claro en el centro, corrido hacia la luz, y oscuro en el borde de la sombra. El centro tiene que ver todo el contorno.
func bulto(q: PackedVector2Array, centro: Vector2, claro: Color, medio: Color, oscuro: Color) -> void:
	var n: int = q.size()
	var b: int = p.size()
	var tam: float = q[0].distance_to(q[n >> 1]) * 0.5
	var corre: Vector2 = LUZ * tam * 0.24
	p.resize(b + 1 + n * 3)
	c.resize(b + 1 + n * 3)
	p[b] = centro + corre
	c[b] = claro
	var c1: Vector2 = centro + corre * 0.55
	var c2: Vector2 = centro + corre * 0.20
	var o: int = b + 1
	var o2: int = o + n
	var o3: int = o2 + n
	for j in range(n):
		var d: Vector2 = q[j] - centro
		var k: float = 0.5 + 0.5 * d.normalized().dot(LUZ)
		p[o] = c1 + d * 0.45
		p[o2] = c2 + d * 0.80
		p[o3] = q[j]
		c[o] = claro.lerp(medio, 0.55 - 0.30 * k)
		c[o2] = medio.lerp(oscuro, 0.45 * (1.0 - k)).lerp(claro, 0.22 * k)
		c[o3] = oscuro.lerp(medio, 0.62 * k)
		o += 1
		o2 += 1
		o3 += 1
	_abanico(b, n, 3)

## Une un centro (b) con sus anillos de n puntos.
func _abanico(b: int, n: int, anillos: int) -> void:
	var o: int = i.size()
	i.resize(o + n * (3 + 6 * (anillos - 1)))
	for j in range(n):
		var x: int = b + 1 + j
		var y: int = x + 1 if j < n - 1 else b + 1
		i[o] = b
		i[o + 1] = x
		i[o + 2] = y
		o += 3
		for a in range(anillos - 1):
			i[o] = x
			i[o + 1] = x + n
			i[o + 2] = y
			i[o + 3] = y
			i[o + 4] = x + n
			i[o + 5] = y + n
			o += 6
			x += n
			y += n

## Relleno de una figura cualquiera, de un color arriba y otro abajo.
func plano(q: PackedVector2Array, arriba: Color, abajo: Color = Color(0, 0, 0, -1)) -> void:
	var t: PackedInt32Array = Geometry2D.triangulate_polygon(q)
	if t.is_empty():
		return
	var y0: float = q[0].y
	var y1: float = y0
	for x in q:
		y0 = minf(y0, x.y)
		y1 = maxf(y1, x.y)
	var b: int = p.size()
	for x in q:
		p.append(x)
		c.append(arriba if abajo.a < 0.0 else arriba.lerp(abajo, (x.y - y0) / maxf(1.0, y1 - y0)))
	for x in t:
		i.append(b + x)

## Mancha que se va perdiendo hacia el borde, como un aerógrafo.
func mancha(centro: Vector2, radios: Vector2, col: Color, giro: float = 0.0, lleno: float = 0.25) -> void:
	var n: int = 16
	var b: int = p.size()
	var cg: float = cos(giro)
	var sg: float = sin(giro)
	var corta: bool = not recorte.is_empty()
	var dentro: float = maxf(0.05, lleno)
	var v: PackedVector2Array = _circulo(n)
	p.resize(b + 1 + n * 2)
	p[b] = centro
	_tine(1 + n, col)
	_tine(n, Color(col, 0.0))
	for j in range(n):
		var d: Vector2 = v[j] * radios
		d = Vector2(d.x * cg - d.y * sg, d.x * sg + d.y * cg)
		p[b + 1 + j] = centro + d * dentro
		if corta and not Geometry2D.is_point_in_polygon(centro + d, recorte):
			var entra: float = 0.5
			for x in range(3):
				entra += (0.25 if Geometry2D.is_point_in_polygon(centro + d * entra, recorte) else -0.25) / (1 << x)
			d *= entra
		p[b + 1 + n + j] = centro + d
	_abanico(b, n, 2)

func disco(centro: Vector2, radio: float, col: Color, n: int = 10) -> void:
	var b: int = p.size()
	p.append(centro)
	p.append_array(Transform2D(0.0, Vector2(radio, radio), 0.0, centro) * _circulo(n))
	_tine(n + 1, col)
	_abanico(b, n, 1)

# ---------------------------------------------------------------- detalles
## Rayitas de sombra que salen del borde hacia adentro, entre dos ángulos (en grados, 0 = derecha, 90 = abajo).
func rayado(centro: Vector2, radios: Vector2, desde: float, hasta: float, cuantas: int, largo: float, ancho: float, col: Color) -> void:
	for j in range(cuantas):
		var a: float = deg_to_rad(lerpf(desde, hasta, (j + 0.5) / cuantas) + 2.2 * sin(j * 7.3))
		var d := Vector2(cos(a) * radios.x, sin(a) * radios.y)
		var l: float = largo * (0.65 + 0.35 * sin(j * 2.9 + 1.0))
		var q: Vector2 = centro + d * 0.985
		linea([q, centro + d * (0.985 - l * 0.55) + Vector2(-d.y, d.x).normalized() * 3.0, centro + d * (0.985 - l)], ancho, ancho * 0.8, 0.3, col, 3)

func pelo(at: Vector2, ang: float, largo: float, ancho: float, col: Color, dobla: float = 0.35) -> void:
	var d := Vector2.from_angle(deg_to_rad(ang))
	linea([at, at + d.rotated(dobla * 0.3) * largo * 0.5, at + d.rotated(dobla) * largo], ancho, ancho * 0.75, 0.3, col, 3)

func verruga(at: Vector2, r: float, claro: Color, medio: Color, oscuro: Color, pelos: int = 0) -> void:
	mancha(at + Vector2(r * 0.35, r * 0.55), Vector2(r * 1.7, r * 1.4), Color(oscuro, 0.55))
	var q: PackedVector2Array = ovalo(at, Vector2(r, r * 0.92), 0.0, 11, 0.10)
	bulto(q, at, claro, medio, oscuro)
	contorno(q, maxf(1.6, r * 0.20))
	disco(at + Vector2(-r * 0.32, -r * 0.36), r * 0.20, Color(1, 0.96, 0.9, 0.75), 7)
	for j in range(pelos):
		pelo(at + Vector2(0, -r * 0.4), -90.0 + (j - (pelos - 1) / 2.0) * 34.0 + 9.0 * sin(at.x + j), r * (2.0 + 0.7 * sin(j * 3.0 + at.y)), 2.4, NEGRO, 0.5 * sin(j * 2.0 + at.x))

## Vena hinchada, con sus ramas.
func vena(k: PackedVector2Array, ancho: float, col: Color) -> void:
	var q: PackedVector2Array = curva(k, false, 5)
	trazo(q, ancho, ancho * 0.8, 0.6, col)
	var n: int = q.size()
	for u: float in [0.38, 0.66]:
		var j: int = int(n * u)
		var d: Vector2 = (q[mini(j + 1, n - 1)] - q[j]).normalized()
		var l: float = q[0].distance_to(q[n - 1]) * 0.26
		var s: float = 1.0 if u < 0.5 else -1.0
		linea([q[j], q[j] + d.rotated(0.7 * s) * l * 0.55, q[j] + d.rotated(0.45 * s) * l], ancho * 0.6, ancho * 0.4, 0.4, col, 3)

## Tajo cosido: la línea y sus puntadas.
func costura(k: PackedVector2Array, puntadas: int, largo: float, hilo: Color = NEGRO, carne: Color = Color(0.55, 0.10, 0.09)) -> void:
	var q: PackedVector2Array = curva(k, false, 6)
	trazo(q, 3.0, 8.0, 3.0, carne)
	trazo(q, 1.0, 2.6, 1.0, NEGRO)
	var n: int = q.size()
	for j in range(puntadas):
		var o: int = clampi(int((j + 0.5) / puntadas * n), 1, n - 2)
		var d: Vector2 = (q[o + 1] - q[o - 1]).normalized().orthogonal().rotated(0.25 * sin(j * 5.0))
		var l: float = largo * (0.85 + 0.25 * sin(j * 3.7))
		trazo(PackedVector2Array([q[o] - d * l, q[o] + d * l]), 3.2, 3.6, 3.2, hilo)

## Gota que cuelga: baba, sudor o lágrima.
func gota(at: Vector2, ancho: float, alto: float, col: Color) -> void:
	var q: PackedVector2Array = curva([at, at + Vector2(ancho * 0.30, alto * 0.45), at + Vector2(ancho * 0.55, alto * 0.80), at + Vector2(0, alto), at + Vector2(-ancho * 0.55, alto * 0.80), at + Vector2(-ancho * 0.30, alto * 0.45)], true, 3)
	plano(q, Color(col, col.a * 0.55), col)
	contorno(q, 1.5, Color(NEGRO, 0.7))
	trazo(PackedVector2Array([at + Vector2(-ancho * 0.22, alto * 0.62), at + Vector2(-ancho * 0.24, alto * 0.82)]), 1.0, maxf(1.6, ancho * 0.18), 1.0, Color(1, 1, 1, 0.85))

## Tira entre dos líneas que tienen la misma cantidad de puntos: párpados, labios, encías.
func banda(a: PackedVector2Array, b: PackedVector2Array, ca: Color, cb: Color) -> void:
	var n: int = a.size()
	var o: int = p.size()
	for j in range(n):
		p.append(a[j])
		p.append(b[j])
		c.append(ca)
		c.append(cb)
	_cose(o, n, false)

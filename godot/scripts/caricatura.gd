class_name Caricatura
extends RefCounted
## Las piezas de las caricaturas de las notas: ojos, bocas, dientes, hocicos, narices, tajos y mugre, dibujados trazo por trazo con tinta.gd.
## Con ellas arma autores.gd a los que escribieron las notas. No sabe de tiempo ni de pantallas: recibe la pose (cuánto abre la boca, para
## dónde mira, cuánto cierra los ojos...) y deja listas las capas. Las mueve y las muestra retrato.gd.
## Medidas en píxeles de dibujo: el centro de la cara es (0, 0) y el borde de abajo de la figura está en y = 430.

const ROJO := Color(0.72, 0.07, 0.06)
const BABA := Color(0.86, 0.93, 0.86, 0.62)

var t: Tinta                              # la capa en la que se está dibujando
var cuerpo := Tinta.new()
var cabeza := Tinta.new()
var frente := Tinta.new()                 # lo que va encima de la cara y no cambia de forma: gorras, lentes, pelo
var mano := Tinta.new()                   # los dedos que agarran la hoja; el borde de la hoja es x = 0
var q: Dictionary                         # la pose
var claro: Color                          # la piel de este
var medio: Color
var oscuro: Color

static func pose() -> Dictionary:
	return {"abre": 0.0, "forma": 0.0, "mira": Vector2.ZERO, "cierra": [0.0, 0.0], "ceja": 0.0, "aire": 0.0, "tic": 0.0, "t": 0.0, "baba": 0.3, "traga": 0.0, "sale": 0.0, "globo": 0.0, "salpica": 0.0}

## todo = false deja el cuerpo como estaba: se mueve menos que la cara y así cuesta la mitad de las veces.
func dibuja(quien: String, la_pose: Dictionary, fase: float, todo: bool = true) -> void:
	q = la_pose
	if todo:
		cuerpo.limpia(fase)
		call("_" + quien + "_cuerpo")
	if todo or float(q.get("tamborilea", 0.0)) > 0.0:
		mano.limpia(fase)
		call("_" + quien + "_mano")
	cabeza.limpia(fase)
	frente.limpia(fase)
	call("_" + quien)
	var n: int = q.get("moscas", 0)
	if n > 0:
		t = frente
		_moscas(n, Vector2(0, -30), Vector2(250, 200))

func _piel(a: Color, b: Color, o: Color) -> void:
	claro = a
	medio = b
	oscuro = o

# ---------------------------------------------------------------- ojos
## o: iris, r_iris, venas, bolsas, ciego, sueno (cuánto caen los párpados), abajo (cuánto sube el de abajo), giro, pestanas
func _ojo(at: Vector2, tam: Vector2, o: Dictionary, lado: int) -> void:
	var r: Vector2 = tam * (1.0 + 0.24 * q.sale)          # se le salen
	var s: float = at.x * 0.37 + at.y
	var cierra: float = clampf(float(o.get("sueno", 0.12)) + float(q.cierra[lado]) * 1.05, 0.0, 1.0)
	t.mancha(at + Vector2(0, r.y * 0.16), r * 1.75, Color(oscuro, 0.80), 0.0, 0.45)
	var b: PackedVector2Array = t.ovalo(at, r, 0.0, 22, 0.03)
	var sucio: Color = o.get("blanco", Color(0.95, 0.85, 0.66))
	t.bulto(b, at, o.get("brillo", Color(1.0, 0.97, 0.88)), sucio, o.get("borde", Color(0.78, 0.33, 0.28)))
	var n: int = o.get("venas", 9)
	for j in range(n):
		var a: float = TAU * (j + 0.4 * sin(j * 4.1 + s)) / n
		var d := Vector2(cos(a) * r.x, sin(a) * r.y)
		var l: float = 0.34 + 0.30 * absf(sin(j * 2.3 + s))
		t.linea([at + d * 0.98, at + d.rotated(0.13) * (1.0 - l * 0.4), at + d.rotated(-0.08) * (1.0 - l * 0.72), at + d.rotated(0.09) * (1.0 - l)], 3.2, 1.9, 0.5, Color(ROJO, 0.9), 3)
	var ri: float = minf(r.x, r.y) * float(o.get("r_iris", 0.38))
	var en: Vector2 = at + Vector2(q.mira.x * (r.x - ri) * 0.80, q.mira.y * (r.y - ri) * 0.72)
	var iris: Color = o.get("iris", Color(0.42, 0.62, 0.30))
	if o.get("ciego", false):
		t.mancha(en, Vector2(ri, ri) * 1.35, Color(0.72, 0.78, 0.80, 0.95), 0.0, 0.7)
		t.mancha(en, Vector2(ri, ri) * 0.6, Color(0.93, 0.95, 0.95, 0.9), 0.0, 0.5)
	else:
		var ir: PackedVector2Array = t.ovalo(en, Vector2(ri, ri), 0.0, 16)
		t.bulto(ir, en, iris.lightened(0.45), iris, iris.darkened(0.62))
		for j in range(9):
			var d2: Vector2 = Vector2.from_angle(TAU * j / 9.0 + 0.3) * ri
			t.trazo(PackedVector2Array([en + d2 * 0.42, en + d2 * 0.90]), 1.0, 1.7, 0.6, Color(iris.darkened(0.7), 0.7))
		t.contorno(ir, maxf(1.8, ri * 0.10))
		t.disco(en, ri * float(o.get("pupila", 0.42)) * (1.0 - 0.28 * q.abre), Color(0.02, 0.01, 0.01), 14)
	t.mancha(at + Vector2(-r.x * 0.34, -r.y * 0.30), Vector2(r.x * 0.24, r.y * 0.17), Color(1, 1, 1, 0.95), -0.5, 0.55)
	t.disco(at + Vector2(r.x * 0.42, r.y * 0.44), r.x * 0.055, Color(1, 1, 1, 0.65), 7)
	t.contorno(b, maxf(3.2, r.x * 0.085))
	_parpado(at, r, cierra, -1.0, o)
	_parpado(at, r, clampf(float(o.get("abajo", 0.10)) + float(q.cierra[lado]) * 0.35, 0.0, 0.8), 1.0, o)
	for j in range(int(o.get("bolsas", 2))):
		var k: float = 1.26 + 0.20 * j
		var arco := PackedVector2Array()
		for u in [0.0, 0.25, 0.5, 0.75, 1.0]:
			var a2: float = lerpf(2.72, 0.42, u)
			arco.append(at + Vector2(cos(a2) * r.x * k, sin(a2) * r.y * k))
		t.linea(arco, 0.8, 4.2 - j, 0.8, Color(Tinta.NEGRO, 0.85), 4)
	t.mancha(at + Vector2(0, r.y * 1.36), Vector2(r.x * 1.05, r.y * 0.36), Color(0.40, 0.12, 0.26, 0.42))

## Un párpado: signo -1 el de arriba, 1 el de abajo. cuanto = 0 abierto, 1 cerrado.
func _parpado(at: Vector2, r: Vector2, cuanto: float, signo: float, o: Dictionary) -> void:
	var n: int = 12
	var fuera := PackedVector2Array()
	var filo := PackedVector2Array()
	var cae: float = float(o.get("cae", 0.0)) * -signo                 # torcido: un lado más caído que el otro
	var medio_y: float = signo * r.y * lerpf(1.02, -0.52, cuanto)
	for j in range(n):
		var u: float = -1.0 + 2.0 * j / (n - 1)
		var alto: float = sqrt(maxf(0.0, 1.0 - u * u))
		fuera.append(t.mueve(at + Vector2(u * r.x * 1.09, signo * r.y * 1.11 * alto + r.y * 0.06)))
		filo.append(t.mueve(at + Vector2(u * r.x * 1.07, medio_y * (1.0 - u * u) + r.y * (0.06 + cae * sin(PI * u) * 0.26))))
	t.banda(fuera, filo, medio if signo < 0.0 else claro.lerp(medio, 0.5), claro.lerp(medio, 0.35) if signo < 0.0 else o.get("borde", Color(0.86, 0.36, 0.34)))
	t.trazo(fuera, 2.0, 4.6, 2.0)
	t.trazo(filo, 3.0, 6.4 if signo < 0.0 else 3.6, 3.0)
	if signo < 0.0:
		var pliegue := PackedVector2Array()
		for j in range(n):
			pliegue.append(fuera[j].lerp(filo[j], 0.40 + 0.04 * sin(j * 0.7)))
		t.trazo(pliegue, 0.5, 2.6, 0.5, Color(Tinta.NEGRO, 0.65))
		for j in range(int(o.get("pestanas", 0))):
			var k2: int = 2 + j * 2
			if k2 < n:
				t.pelo(filo[k2], -90.0 + (k2 - n / 2.0) * 13.0 + 180.0 * cuanto, r.y * 0.42, 2.6, Tinta.NEGRO, 0.3)

# ---------------------------------------------------------------- boca
func _labio(at: Vector2, w: float, u: float, arriba: bool, o: Dictionary, h: float) -> Vector2:
	var tuerce: float = float(o.get("tuerce", 0.0)) * u + float(o.get("esquinas", 14.0)) * u * u
	var y: float
	if arriba:
		y = -float(o.get("arco", 16.0)) * (1.0 - u * u) * (1.0 + 0.45 * q.abre) + 3.0 * sin(u * 6.0 + at.x)
	else:
		y = (float(o.get("base", 5.0)) + h) * (1.0 - pow(absf(u), 2.8)) + 3.0 * sin(u * 5.0 + 2.0)
	return at + Vector2(u * w, y + tuerce)

## o: arriba y abajo = [[lugar de -1 a 1, ancho, alto, inclinación, tipo], ...]; labio, arco, esquinas, tuerce, mandibula, lengua, hilos
func _boca(at: Vector2, ancho: float, o: Dictionary) -> void:
	var h: float = float(o.get("mandibula", 88.0)) * q.abre
	var w: float = ancho * (1.0 + 0.09 * q.forma * q.abre - 0.24 * maxf(0.0, -q.forma) * q.abre)
	var n: int = 17
	var sup := PackedVector2Array()
	var inf := PackedVector2Array()
	var cen := PackedVector2Array()
	for j in range(n):
		var u: float = -1.0 + 2.0 * j / (n - 1)
		sup.append(t.mueve(_labio(at, w, u, true, o, h)))
		inf.append(t.mueve(_labio(at, w, u, false, o, h)))
		cen.append(sup[j].lerp(inf[j], 0.45))
	var negra: bool = o.get("negra", false)
	t.banda(sup, cen, Color(0.02, 0.02, 0.05) if negra else Color(0.30, 0.03, 0.04), Color(0.07, 0.0, 0.01))
	t.banda(cen, inf, Color(0.07, 0.0, 0.01), Color(0.02, 0.02, 0.05) if negra else Color(0.42, 0.06, 0.07))
	if q.abre > 0.10 and o.get("lengua", true):     # la lengua, con su surco y sus granos
		var lr := Vector2(w * 0.50, 8.0 + h * 0.30)
		var lc: Vector2 = at + Vector2(w * 0.10 * sin(q.t * 5.1), h * 0.80 - lr.y * 0.25)
		var le: PackedVector2Array = t.ovalo(lc, lr, 0.05 * sin(q.t * 3.7), 18, 0.05)
		t.bulto(le, lc, Color(0.97, 0.52, 0.48), Color(0.78, 0.24, 0.25), Color(0.38, 0.05, 0.08))
		t.contorno(le, 3.6)
		t.linea([lc + Vector2(-2, -lr.y * 0.8), lc + Vector2(5, -lr.y * 0.1), lc + Vector2(0, lr.y * 0.75)], 1.0, 3.6, 1.0, Color(0.33, 0.03, 0.06), 4)
		for j in range(9):
			var d := Vector2(sin(j * 2.4) * lr.x * 0.72, cos(j * 3.9) * lr.y * 0.62)
			t.disco(lc + d, 2.6, Color(1.0, 0.68, 0.62, 0.8), 6)
	if not negra:
		_encia(inf, -1.0, 13.0 + 5.0 * q.abre)
	for d in o.get("abajo", []):
		_diente(_labio(at, w, d[0], false, o, h) + Vector2(0, 6), -90.0 + d[3], d[1], d[2], d[4])
	if not negra:
		_encia(sup, 1.0, 15.0 + 7.0 * q.abre)
	for d in o.get("arriba", []):
		_diente(_labio(at, w, d[0], true, o, h) + Vector2(0, -6), 90.0 + d[3], d[1], d[2], d[4])
	for x in o.get("hilos", []):                   # hilos de baba entre los dientes: se estiran y se cortan
		if q.abre > 0.08 and h < x[2]:
			var a: Vector2 = _labio(at, w, x[0], true, o, h) + Vector2(0, 12)
			var b: Vector2 = _labio(at, w, x[1], false, o, h) + Vector2(0, -12)
			var fino: float = 1.0 - h / float(x[2])
			t.linea([a, a.lerp(b, 0.5) + Vector2(4.0 * sin(q.t * 9.0 + x[0]), 0), b], 6.5 * fino + 1.2, 1.2 + 2.6 * fino, 6.5 * fino + 1.2, BABA, 4)
			t.disco(a.lerp(b, 0.62), 2.0 + 3.0 * fino, Color(0.95, 1.0, 0.95, 0.75), 8)
	# labios
	var g: float = o.get("labio", 17.0)
	var bajo := PackedVector2Array()
	var brillo := PackedVector2Array()
	var alto := PackedVector2Array()
	for j in range(n):
		var u: float = -1.0 + 2.0 * j / (n - 1)
		var k: float = 1.0 - pow(absf(u), 3.0)
		bajo.append(inf[j] + Vector2(0, g * k * (1.0 + 0.10 * sin(j * 2.1)) + 1.0))
		brillo.append(inf[j] + Vector2(0, g * k * 0.36 + 1.0))
		alto.append(sup[j] - Vector2(0, g * 0.62 * k + 1.0))
	var rosa: Color = o.get("color", Color(0.80, 0.36, 0.34))
	t.banda(alto, sup, medio, rosa.darkened(0.22))
	t.banda(inf, bajo, rosa.lightened(0.10), rosa.darkened(0.36))
	t.trazo(brillo.slice(3, 9), 0.6, g * 0.26, 0.6, Color(1.0, 0.92, 0.88, 0.70))
	for j in range(3, n - 3, 2):                   # grietas
		t.trazo(PackedVector2Array([inf[j] + Vector2(1, 1), inf[j] + Vector2(3.0 * sin(j * 3.0), g * 0.72)]), 2.6, 1.8, 0.4, Color(0.36, 0.05, 0.06, 0.85))
	t.trazo(alto, 1.0, 3.0, 1.0, Color(Tinta.NEGRO, 0.8))
	t.trazo(sup, 6.0, 4.6, 6.0)
	t.trazo(inf, 6.0, 4.2, 6.0)
	t.trazo(bajo, 2.0, 5.4, 2.0)
	for s in [-1.0, 1.0]:                          # comisuras
		var e: Vector2 = sup[0] if s < 0.0 else sup[n - 1]
		t.mancha(e, Vector2(20, 24), Color(oscuro, 0.65))
		t.linea([e + Vector2(-6.0 * s, -5), e + Vector2(6.0 * s, 2), e + Vector2(12.0 * s, 17), e + Vector2(9.0 * s, 33)], 2.0, 5.2, 0.6)

func _encia(l: PackedVector2Array, signo: float, alto: float) -> void:
	var b := PackedVector2Array()
	for j in range(l.size()):
		var u: float = absf(-1.0 + 2.0 * j / (l.size() - 1))
		b.append(l[j] + Vector2(0, signo * alto * (1.0 - u * u) * (0.80 + 0.28 * absf(sin(j * 1.57)))))
	t.banda(l, b, Color(0.72, 0.22, 0.24), Color(0.50, 0.10, 0.13))
	t.trazo(b, 1.0, 2.2, 1.0, Color(0.24, 0.02, 0.04, 0.9))

## tipo: 0 gastado, 1 en punta, 2 quebrado, 3 de oro, 4 podrido
func _diente(base: Vector2, ang: float, ancho: float, alto: float, tipo: int) -> void:
	var d := Vector2.from_angle(deg_to_rad(ang))
	var l: Vector2 = d.orthogonal() * ancho * 0.5
	var f: Vector2 = base + d * alto
	var k: PackedVector2Array
	match tipo:
		1:
			k = [base - l * 0.95, base + d * alto * 0.45 - l * 0.92, f - l * 0.10, f + l * 0.16, base + d * alto * 0.50 + l * 0.80, base + l * 0.95]
		2:
			k = [base - l, base + d * alto * 0.62 - l * 1.02, f - l * 0.62, base + d * alto * 0.66 - l * 0.08, base + d * alto * 0.90 + l * 0.55, base + d * alto * 0.48 + l * 0.98, base + l]
		_:
			k = [base - l * 0.90, base + d * alto * 0.50 - l * 1.05, f - l * 0.82, f + l * 0.66, base + d * alto * 0.55 + l * 1.04, base + l * 0.90]
	var qd: PackedVector2Array = t.curva(k, true, 3)
	var cc: Array = [Color(0.98, 0.93, 0.70), Color(0.84, 0.70, 0.38), Color(0.42, 0.26, 0.10)]
	if tipo == 3:
		cc = [Color(1.0, 0.95, 0.60), Color(0.92, 0.66, 0.14), Color(0.44, 0.24, 0.02)]
	elif tipo == 4:
		cc = [Color(0.74, 0.64, 0.36), Color(0.48, 0.36, 0.16), Color(0.16, 0.09, 0.04)]
	var cen: Vector2 = base + d * alto * 0.5
	t.bulto(qd, cen, cc[0], cc[1], cc[2])
	t.contorno(qd, 2.7)
	if tipo == 4:
		t.mancha(cen + l * 0.25 + d * alto * 0.16, Vector2(ancho * 0.26, ancho * 0.30), Color(0.05, 0.02, 0.01, 0.95), 0.0, 0.6)
	elif tipo != 3:
		t.trazo(PackedVector2Array([base + d * 3.0 + l * 0.2, base + d * alto * 0.45 + l * 0.32]), 1.8, 1.4, 0.3, Color(0.35, 0.20, 0.07, 0.75))
	t.trazo(PackedVector2Array([cen - l * 0.45 - d * alto * 0.10, cen - l * 0.45 + d * alto * 0.24]), 0.8, maxf(2.0, ancho * 0.14), 0.8, Color(1, 1, 0.95, 0.75))

# ---------------------------------------------------------------- hocico
## o: pelos, moco, arrugas, color
func _hocico(at: Vector2, r: Vector2, o: Dictionary) -> void:
	var c: Vector2 = at + Vector2(0, -7.0 * q.abre + 2.5 * sin(q.t * 11.0) * q.tic)
	var pu: PackedVector2Array = t.curva([c + Vector2(-r.x * 0.62, -r.y * 1.75), c + Vector2(r.x * 0.62, -r.y * 1.75), c + Vector2(r.x * 0.98, -r.y * 0.72), c + Vector2(r.x * 1.10, r.y * 0.30),
		c + Vector2(r.x * 0.66, r.y * 1.10), c + Vector2(-r.x * 0.66, r.y * 1.10), c + Vector2(-r.x * 1.10, r.y * 0.30), c + Vector2(-r.x * 0.98, -r.y * 0.72)], true, 5)
	t.mancha(c + Vector2(r.x * 0.25, r.y * 0.65), r * Vector2(1.55, 1.25), Color(oscuro, 0.85), 0.0, 0.5)
	t.bulto(pu, c + Vector2(0, -r.y * 0.35), claro, medio, medio.lerp(oscuro, 0.35))
	for s in [-1.0, 1.0]:
		t.linea([c + Vector2(s * r.x * 0.50, -r.y * 1.72), c + Vector2(s * r.x * 0.90, -r.y * 0.95), c + Vector2(s * r.x * 1.12, -r.y * 0.10)], 1.0, 4.6, 5.0)
	for j in range(int(o.get("arrugas", 4))):
		var y: float = -r.y * (0.98 + 0.21 * j)
		var x: float = r.x * (0.76 - 0.10 * j)
		t.linea([c + Vector2(-x, y + 6), c + Vector2(-x * 0.4, y - 5), c + Vector2(x * 0.35, y - 4), c + Vector2(x, y + 7)], 0.6, 3.4, 0.6, Color(Tinta.NEGRO, 0.8), 4)
	var rosa: Color = o.get("color", Color(0.93, 0.52, 0.50))
	var di: PackedVector2Array = t.ovalo(c, r, 0.0, 26, 0.035)
	t.bulto(di, c, rosa.lightened(0.42), rosa, rosa.darkened(0.55))
	t.contorno(di, 6.2)
	var br := PackedVector2Array()
	for u in range(8):
		var a: float = lerpf(3.4, 5.3, u / 7.0)
		br.append(c + Vector2(cos(a) * r.x * 0.84, sin(a) * r.y * 0.80))
	t.trazo(br, 0.6, 6.0, 0.6, Color(1, 0.93, 0.90, 0.72))
	for j in range(16):                             # poros
		var a3: float = j * 2.4
		t.disco(c + Vector2(cos(a3) * r.x, sin(a3) * r.y) * (0.40 + 0.42 * absf(sin(j * 1.9))), 1.9, Color(rosa.darkened(0.62), 0.7), 6)
	for s in [-1.0, 1.0]:
		var ab: float = 1.0 + 0.16 * sin(q.t * 2.6) + 0.25 * q.tic
		var nr := Vector2(r.x * 0.185 * ab, r.y * 0.43)
		var nc: Vector2 = c + Vector2(s * r.x * 0.41, r.y * 0.02)
		var na: PackedVector2Array = t.ovalo(nc, nr, -0.24 * s, 16, 0.06)
		t.bulto(na, nc, Color(0.05, 0.0, 0.0), Color(0.12, 0.01, 0.01), Color(0.52, 0.12, 0.12))
		t.contorno(na, 4.0)
		for j in range(int(o.get("pelos", 5))):
			t.pelo(nc + Vector2((j - 2) * nr.x * 0.36, nr.y * 0.42), 90.0 + (j - 2) * 15.0 + 6.0 * sin(j * 5.0), r.y * (0.42 + 0.14 * sin(j * 2.7 + s)), 2.6, Tinta.NEGRO, 0.3 * s)
	var mo: float = o.get("moco", 0.0)
	if mo > 0.0:
		var m0: Vector2 = c + Vector2(r.x * 0.44, r.y * 0.30)
		var la: float = mo * (0.72 + 0.28 * sin(q.t * 1.3)) * (1.0 - 0.6 * q.tic)
		if q.globo > 0.05:
			_globo(c + Vector2(r.x * 0.44, r.y * 0.30), r.x * 1.02 * q.globo)
		elif q.salpica > 0.0:
			_salpica(c + Vector2(r.x * 0.75, r.y * 0.85), r.x, q.salpica)
		else:
			t.gota(m0, r.x * 0.23, la, Color(0.72, 0.80, 0.30, 0.88))

## Un globo de moco que se infla con el aire de la nariz.
func _globo(at: Vector2, r: float) -> void:
	var c: Vector2 = at + Vector2(r * 0.35, r * 0.80)
	var b: PackedVector2Array = t.ovalo(c, Vector2(r, r * 1.04), 0.0, 20, 0.03)
	t.bulto(b, c, Color(0.90, 1.0, 0.52, 0.60), Color(0.74, 0.92, 0.24, 0.76), Color(0.42, 0.60, 0.04, 0.95))
	t.contorno(b, 3.6, Color(0.14, 0.20, 0.02, 0.97))
	t.linea([c + Vector2(-r * 0.66, r * 0.05), c + Vector2(-r * 0.52, -r * 0.46), c + Vector2(-r * 0.12, -r * 0.70)], 1.0, r * 0.20, 1.0, Color(1, 1, 1, 0.95))
	for x in [[0.45, 0.50, 0.12], [0.10, 0.66, 0.07], [0.60, 0.12, 0.06]]:
		t.disco(c + Vector2(r * x[0], r * x[1]), r * x[2], Color(1, 1, 0.85, 0.85), 8)

## Y cuando revienta: k va de 1 a 0.
func _salpica(at: Vector2, r: float, k: float) -> void:
	const N := 11
	var mancha := PackedVector2Array()
	for i in range(N):
		var a: float = i * TAU / N + 0.25 * sin(i * 7.0)
		var d := Vector2(cos(a), sin(a))
		var l: float = r * (0.62 + 0.26 * sin(i * 3.7))
		mancha.append(at + d.rotated(-PI / N) * r * 0.30)
		mancha.append(at + d * l * (0.75 + 0.35 * (1.0 - k)))
		var g: Vector2 = at + d * l * (2.3 - k)               # la gota que salió volando
		var z: float = r * (0.13 + 0.05 * sin(i * 5.1)) * (0.6 + 0.4 * k)
		t.disco(g, z + 3.4, Color(0.14, 0.20, 0.02, 0.97), 10)
		t.disco(g, z, Color(0.72, 0.90, 0.22, 0.97), 10)
		t.disco(g + Vector2(-0.3, -0.35) * z, z * 0.3, Color(1, 1, 0.9, 0.9), 6)
	t.bulto(mancha, at, Color(0.84, 0.98, 0.42, 0.90), Color(0.70, 0.88, 0.22, 0.92), Color(0.44, 0.62, 0.06, 0.96))
	t.contorno(mancha, 3.2, Color(0.14, 0.20, 0.02, 0.97))

# ---------------------------------------------------------------- piezas sueltas
## Mancha de piel (moretón, rubor, mugre) sin borde.
func _manchas(l: Array) -> void:
	for m in l:
		t.mancha(Vector2(m[0], m[1]), Vector2(m[2], m[3]), m[4], m[5] if m.size() > 5 else 0.0, 0.2)

## Figura rellena y con su borde de tinta, dando los puntos por los que pasa.
func _forma(k: PackedVector2Array, arriba: Color, abajo: Color, borde: float = 5.0, n: int = 5) -> PackedVector2Array:
	var f: PackedVector2Array = t.curva(k, true, n)
	t.plano(f, arriba, abajo)
	if borde > 0.0:
		t.contorno(f, borde)
	return f

## La cabeza: puntos con cuánto acompaña cada uno a la mandíbula (0 = quieto, 1 = baja con ella).
func _craneo(l: Array, baja: float, centro: Vector2) -> PackedVector2Array:
	var k := PackedVector2Array()
	for x in l:
		k.append(Vector2(x[0] * (1.0 + 0.05 * q.abre * x[2]), x[1] + baja * q.abre * x[2]))
	var f: PackedVector2Array = t.curva(k, true, 6)
	t.bulto(f, centro, claro, medio, oscuro)
	t.recorte = f
	return f

func _sangre(at: Vector2, r: float, chorro: float = 0.0) -> void:
	var col := Color(0.42, 0.02, 0.02, 0.92)
	t.plano(t.ovalo(at, Vector2(r, r * 0.86), 0.3, 12, 0.22), col)
	for j in range(5):
		var a: float = j * 2.1 + at.x
		t.disco(at + Vector2.from_angle(a) * r * (1.35 + 0.35 * sin(j * 3.0)), r * (0.12 + 0.10 * absf(sin(j * 1.7))), col, 7)
	if chorro > 0.0:
		t.linea([at + Vector2(r * 0.2, r * 0.3), at + Vector2(r * 0.25, chorro * 0.5), at + Vector2(r * 0.18, chorro)], r * 0.5, r * 0.26, r * 0.34, col, 4)

# ---------------------------------------------------------------- porquerías
## Grano reventado, con su pus.
func _pustula(at: Vector2, r: float, chorrea: float = 0.0) -> void:
	t.mancha(at, Vector2(r * 2.6, r * 2.3), Color(0.80, 0.08, 0.08, 0.62), 0.0, 0.3)
	var b: PackedVector2Array = t.ovalo(at, Vector2(r * 1.18, r), 0.2, 12, 0.14)
	t.bulto(b, at, Color(1.0, 0.98, 0.76), Color(0.94, 0.82, 0.40), Color(0.72, 0.28, 0.14))
	t.contorno(b, maxf(1.8, r * 0.17), Color(0.30, 0.04, 0.04))
	t.disco(at + Vector2(r * 0.1, -r * 0.08), r * 0.22, Color(0.36, 0.10, 0.05, 0.9), 7)
	t.disco(at + Vector2(-r * 0.36, -r * 0.40), r * 0.20, Color(1, 1, 0.95, 0.9), 7)
	if chorrea > 0.0:
		t.gota(at + Vector2(r * 0.2, r * 0.55), r * 0.80, chorrea, Color(0.93, 0.87, 0.48, 0.92))

## Carne viva: una herida abierta, mojada, con el borde quemado.
func _llaga(k: PackedVector2Array, centro: Vector2) -> PackedVector2Array:
	var f: PackedVector2Array = t.curva(k, true, 5)
	t.bulto(f, centro, Color(0.86, 0.24, 0.20), Color(0.58, 0.07, 0.07), Color(0.24, 0.02, 0.03))
	t.contorno(f, 5.0, Color(0.16, 0.03, 0.03))
	return f

func _pecas(centro: Vector2, radios: Vector2, n: int, col: Color) -> void:
	for j in range(n):
		var a: float = j * 2.39996
		var d: float = sqrt((j + 0.5) / n)
		t.disco(centro + Vector2(cos(a) * radios.x, sin(a) * radios.y) * d, 1.6 + 1.5 * absf(sin(j * 3.3)), col, 6)

## Líneas de puntos, como el mapa de los cortes de una res.
func _corte(k: PackedVector2Array, col: Color, paso: int = 2) -> void:
	var l: PackedVector2Array = t.curva(k, false, 7)
	var j: int = 0
	while j + paso < l.size():
		t.trazo(l.slice(j, j + paso + 1), 3.0, 4.2, 3.0, col)
		j += paso + 2

const LETRAS := {"K": [[0.05, 0, 0.02, 1], [0.92, 0, 0.08, 0.52], [0.30, 0.42, 0.98, 1]], "P": [[0.05, 0, 0.02, 1], [0.05, 0.04, 0.95, 0.10, 0.85, 0.48, 0.06, 0.54]], "Y": [[0, 0, 0.48, 0.48], [1, 0, 0.32, 1]], "0": [[0.5, 0, 1, 0.25, 1, 0.75, 0.5, 1, 0, 0.75, 0, 0.25, 0.5, 0]], "1": [[0.15, 0.22, 0.55, 0, 0.55, 1]], "2": [[0, 0.22, 0.5, 0, 0.95, 0.26, 0, 1], [0, 1, 1, 0.98]],
	"3": [[0, 0.06, 0.9, 0.10, 0.38, 0.45, 1, 0.72, 0.5, 1, 0, 0.90]], "4": [[0.62, 0, 0, 0.66, 1, 0.64], [0.72, 0.30, 0.70, 1]], "5": [[0.95, 0, 0.12, 0.02], [0.12, 0.02, 0.06, 0.45, 0.75, 0.42, 1, 0.74, 0.5, 1, 0, 0.92]],
	"6": [[0.85, 0, 0.18, 0.42, 0, 0.76, 0.45, 1, 0.95, 0.80, 0.60, 0.50, 0.06, 0.70]], "7": [[0, 0.02, 1, 0], [1, 0, 0.36, 1]], "8": [[0.5, 0.48, 0.10, 0.25, 0.5, 0, 0.9, 0.25, 0.5, 0.48, 0, 0.76, 0.5, 1, 1, 0.76, 0.5, 0.48]],
	"9": [[0.95, 0.30, 0.5, 0.52, 0.05, 0.28, 0.5, 0, 0.95, 0.30, 0.80, 1]], "L": [[0.05, 0, 0, 1], [0, 1, 0.9, 0.97]], "O": [[0.5, 0, 1, 0.3, 0.95, 0.75, 0.5, 1, 0.03, 0.72, 0.05, 0.25, 0.5, 0]],
	"M": [[0, 1, 0.08, 0], [0.08, 0, 0.5, 0.62], [0.5, 0.62, 0.92, 0], [0.92, 0, 1, 1]], "-": [[0.1, 0.52, 0.9, 0.48]], "I": [[0.5, 0, 0.5, 1]], "S": [[0.95, 0.10, 0.4, 0, 0.1, 0.27, 0.9, 0.66, 0.5, 1, 0, 0.88]]}

func _ancho(que: String, alto: float) -> float:
	var x: float = -0.26 * alto
	for l in que:
		x += alto * (0.44 if l in "1I" else (0.5 if l == " " else 0.84))
	return x

## Números y letras a mano (solo los que hacen falta).
func _letras(que: String, at: Vector2, alto: float, col: Color, ancho: float = 4.0, giro: float = 0.0) -> void:
	var x: float = 0.0
	for l in que:
		for l2: Array in LETRAS.get(l, []):
			var k := PackedVector2Array()
			for j in range(0, l2.size(), 2):
				k.append(at + (Vector2(x + l2[j] * alto * 0.58, l2[j + 1] * alto)).rotated(giro))
			if k.size() == 2:
				t.trazo(k, ancho, ancho * 1.1, ancho * 0.8, col)
			else:
				t.linea(k, ancho, ancho * 1.1, ancho * 0.8, col, 4)
		x += alto * (0.44 if l in "1I" else (0.5 if l == " " else 0.84))

## Bocanadas que suben y se deshacen: humo, vapor, tufo.
func _humo(at: Vector2, alto: float, col: Color, apuro: float = 0.35, n: int = 6) -> void:
	var cara: PackedVector2Array = t.recorte
	t.recorte = PackedVector2Array()
	for j in range(n):
		var k: float = fposmod(q.t * apuro + float(j) / n, 1.0)
		var x: float = sin(k * 5.0 + j * 2.0 + q.t * 0.7) * 26.0 * k
		t.mancha(at + Vector2(x, -alto * k), Vector2(9, 8) * (1.0 + 3.6 * k), Color(col, col.a * sin(PI * minf(1.0, k * 1.1 + 0.05))), k * 2.0, 0.35)
	t.recorte = cara

## Moscas: dan vueltas, se posan en la cara un rato y vuelven a salir.
func _moscas(n: int, centro: Vector2, radio: Vector2) -> void:
	for j in range(n):
		var k: float = q.t * (0.21 + 0.05 * j) + j * 0.37
		var vuelo: float = smoothstep(0.30, 0.42, fposmod(k, 1.0)) * (1.0 - smoothstep(0.90, 1.0, fposmod(k, 1.0)))
		var s: float = floorf(k) * 1.7 + j * 2.3
		var posa: Vector2 = centro + Vector2(cos(s * 2.1), sin(s * 3.3)) * radio * 0.52
		var a: float = q.t * (5.0 + j)
		var aire: Vector2 = centro + Vector2(cos(a + s) * radio.x * (1.0 + 0.16 * sin(a * 2.3)), sin(a * 1.31 + s) * radio.y * 0.9)
		var c: Vector2 = posa.lerp(aire, vuelo) + (Vector2(4.0 * sin(q.t * 2.0 + s), 0) if vuelo < 0.05 else Vector2.ZERO)
		var g: float = s if vuelo < 0.05 else a
		for l in [-1.0, 1.0]:                      # alas
			var al: PackedVector2Array = t.ovalo(c + Vector2(-5, 6.5 * l).rotated(g), Vector2(11, 5), g + l * (0.45 if vuelo < 0.05 else 1.2 + 0.5 * sin(q.t * 61.0)), 9)
			t.plano(al, Color(0.86, 0.92, 1.0, 0.62), Color(0.62, 0.70, 0.82, 0.42))
			t.contorno(al, 1.3, Color(Tinta.NEGRO, 0.75))
		t.bulto(t.ovalo(c, Vector2(9, 5.6), g, 10), c, Color(0.22, 0.46, 0.34), Color(0.05, 0.10, 0.09), Color(0.01, 0.01, 0.02))
		t.disco(c + Vector2(8.5, 0).rotated(g), 4.2, Color(0.50, 0.05, 0.05), 8)

## Lengua larga que sale de la boca y se mueve sola. o: sucia (color del barro o betún de la punta), color
func _lengua(raiz: Vector2, largo: float, ancho: float, gira: float, o: Dictionary) -> void:
	var n: int = 11
	var iz := PackedVector2Array()
	var me := PackedVector2Array()
	var de := PackedVector2Array()
	var p: Vector2 = raiz
	var ang: float = 1.35
	for j in range(n):
		var u: float = float(j) / (n - 1)
		var d := Vector2.from_angle(ang)
		var w: float = ancho * (1.0 - 0.35 * u) * (1.0 if u < 0.80 else sqrt(maxf(0.0, 1.0 - pow((u - 0.80) / 0.20, 2.0)))) * (1.0 + 0.07 * sin(j * 1.9))
		me.append(t.mueve(p))
		iz.append(t.mueve(p + d.orthogonal() * w))
		de.append(t.mueve(p - d.orthogonal() * w))
		p += d * largo / (n - 1)
		ang += gira / n + 0.16 * sin(q.t * 3.4 - u * 4.0)
	t.banda(iz, me, Color(0.62, 0.14, 0.18), Color(0.95, 0.46, 0.44))
	t.banda(me, de, Color(0.95, 0.46, 0.44), Color(0.72, 0.20, 0.23))
	if o.has("sucia"):
		for j in range(6, n):
			t.mancha(me[j], Vector2(ancho * 0.95, ancho * 0.62) * (0.5 + 0.09 * (j - 5)), Color(o.sucia, 0.72), 0.4 * j, 0.35)
	for j in range(12):
		var u2: int = 1 + (j * 7) % (n - 3)
		t.disco(me[u2].lerp(iz[u2] if j % 2 else de[u2], 0.25 + 0.5 * absf(sin(j * 2.2))), 2.8, Color(1.0, 0.74, 0.68, 0.85), 6)
	t.trazo(me.slice(0, n - 1), 3.0, 4.0, 0.8, Color(0.36, 0.03, 0.07))
	t.trazo(iz, 5.0, 5.0, 4.0)
	t.trazo(de, 5.0, 5.0, 4.0)
	t.gota(me[n - 1] + Vector2(0, -3), 9.0, 26.0 + 38.0 * q.baba, BABA)

## Pedazo de piel de otro, cosido encima. alr = cada cuántos puntos del borde va una puntada.
func _parche(k: PackedVector2Array, centro: Vector2, a: Color, b: Color, c: Color, alr: int = 3) -> PackedVector2Array:
	var f: PackedVector2Array = t.curva(k, true, 5)
	t.bulto(f, centro, a, b, c)
	t.contorno(f, 4.2, Color(0.28, 0.03, 0.04))
	for j in range(0, f.size(), alr):
		var d: Vector2 = (f[j] - centro).normalized()
		var o: Vector2 = f[j] + d.orthogonal() * 2.0
		t.trazo(PackedVector2Array([o - d * 9.0, o + d * 9.0]), 2.0, 3.4, 2.0)
		t.disco(o + d * 9.5, 2.2, Color(0.40, 0.02, 0.03), 6)
	return f

# ---------------------------------------------------------------- caras de humano
## o: ancho de la punta, pelos, moco, color, quebrada
func _nariz(at: Vector2, r: Vector2, o: Dictionary) -> void:
	var c: Vector2 = at + Vector2(0, -3.0 * q.abre)
	var d: float = float(o.get("quebrada", 0.0)) * r.x
	var pu: PackedVector2Array = t.curva([c + Vector2(-r.x * 0.30, -r.y), c + Vector2(r.x * 0.28, -r.y), c + Vector2(r.x * 0.44 + d, -r.y * 0.42), c + Vector2(r.x * 0.52, r.y * 0.28), c + Vector2(r.x * 1.02, r.y * 0.62),
		c + Vector2(r.x * 0.86, r.y * 0.98), c + Vector2(r.x * 0.30, r.y * 1.02), c + Vector2(0, r.y * 1.14), c + Vector2(-r.x * 0.32, r.y * 1.02), c + Vector2(-r.x * 0.88, r.y * 0.98), c + Vector2(-r.x * 1.04, r.y * 0.62), c + Vector2(-r.x * 0.52, r.y * 0.28), c + Vector2(-r.x * 0.44 + d, -r.y * 0.42)], true, 5)
	t.mancha(c + Vector2(r.x * 0.5, r.y * 0.9), Vector2(r.x * 1.7, r.y * 0.62), Color(oscuro, 0.72), 0.0, 0.3)
	t.mancha(c + Vector2(r.x * 0.7, 0), Vector2(r.x * 0.9, r.y * 1.1), Color(oscuro, 0.42))
	t.bulto(pu, c + Vector2(0, r.y * 0.42), claro, medio, medio.lerp(oscuro, 0.4))
	t.mancha(c + Vector2(0, r.y * 0.72), Vector2(r.x * 0.86, r.y * 0.42), Color(o.get("color", Color(0.86, 0.20, 0.18)), 0.55))
	t.linea([c + Vector2(r.x * 0.30, -r.y * 0.92), c + Vector2(r.x * 0.46 + d, -r.y * 0.40), c + Vector2(r.x * 0.55, r.y * 0.24)], 0.8, 5.0, 2.0)
	for s in [-1.0, 1.0]:
		t.linea([c + Vector2(s * r.x * 0.58, r.y * 0.34), c + Vector2(s * r.x * 1.04, r.y * 0.60), c + Vector2(s * r.x * 0.92, r.y * 0.96), c + Vector2(s * r.x * 0.46, r.y * 1.0)], 1.0, 6.4, 3.0)
		var na: PackedVector2Array = t.ovalo(c + Vector2(s * r.x * 0.46, r.y * 0.86), Vector2(r.x * 0.29, r.y * 0.13) * (1.0 + 0.3 * q.tic), 0.30 * s, 12, 0.05)
		t.plano(na, Color(0.10, 0.01, 0.01))
		for j in range(int(o.get("pelos", 3))):
			t.pelo(c + Vector2(s * r.x * (0.30 + 0.16 * j), r.y * 0.90), 90.0 + (j - 1) * 16.0, r.y * 0.26, 2.2, Tinta.NEGRO, 0.4 * s)
	t.linea([c + Vector2(-r.x * 0.30, r.y * 1.02), c + Vector2(0, r.y * 1.15), c + Vector2(r.x * 0.32, r.y * 1.02)], 1.5, 5.0, 1.5)
	t.trazo(PackedVector2Array([c + Vector2(-r.x * 0.20, r.y * 0.10), c + Vector2(-r.x * 0.26, r.y * 0.52), c + Vector2(-r.x * 0.16, r.y * 0.74)]), 1.0, r.x * 0.20, 1.0, Color(1, 0.96, 0.92, 0.68))
	for j in range(12):
		t.disco(c + Vector2(sin(j * 2.4) * r.x * 0.72, r.y * (0.56 + 0.34 * cos(j * 3.7))), 1.7, Color(oscuro, 0.7), 6)
	var mo: float = o.get("moco", 0.0)
	if mo > 0.0:
		if q.globo > 0.05:
			_globo(c + Vector2(r.x * 0.46, r.y * 0.88), r.x * 1.45 * q.globo)
		elif q.salpica > 0.0:
			_salpica(c + Vector2(r.x * 0.9, r.y * 1.7), r.x * 1.3, q.salpica)
		else:
			t.gota(c + Vector2(r.x * 0.44, r.y * 0.92), r.x * 0.36, mo * (0.75 + 0.25 * sin(q.t * 1.3)), Color(0.76, 0.84, 0.36, 0.85))

func _oreja_h(at: Vector2, lado: float, tam: float, mordida: bool = false) -> void:
	var k: PackedVector2Array = []
	for x in [[0, -52], [28, -76], [46, -72], [44, -54], [54, -50], [48, -34], [60, -28], [70, -12], [50, 34], [26, 70], [2, 58]] if mordida else [[0, -52], [30, -76], [66, -62], [72, -14], [50, 34], [26, 70], [2, 58]]:
		k.append(at + Vector2(x[0] * lado, x[1]) * tam)
	_forma(k, claro.lerp(medio, 0.5), oscuro.lerp(medio, 0.35), 5.4)
	t.linea([at + Vector2(8 * lado, -40) * tam, at + Vector2(36 * lado, -58) * tam, at + Vector2(54 * lado, -34) * tam, at + Vector2(48 * lado, 4) * tam, at + Vector2(30 * lado, 34) * tam], 1.0, 4.6, 1.0)
	t.linea([at + Vector2(12 * lado, -14) * tam, at + Vector2(32 * lado, -26) * tam, at + Vector2(30 * lado, 2) * tam, at + Vector2(12 * lado, 14) * tam], 1.0, 5.4, 1.0, Color(0.30, 0.05, 0.05))
	t.mancha(at + Vector2(24 * lado, -6) * tam, Vector2(20, 26) * tam, Color(0.55, 0.10, 0.10, 0.55))

# ---------------------------------------------------------------- la mano que sostiene la hoja
## Cuatro dedos gordos que doblan sobre el borde. o: gordo, largo, una (color de la uña), sucio, anillos
func _dedos(o: Dictionary) -> void:
	var g: float = o.get("gordo", 17.0)
	var l: float = o.get("largo", 62.0)
	for j in range(4):
		var y: float = -60.0 + j * g * 2.12
		var toca: float = maxf(0.0, sin(q.t * 7.0 - j * 0.75)) * float(q.get("tamborilea", 0.0))      # los mueve de a uno sobre el papel
		var largo: float = l * [0.84, 1.0, 0.95, 0.72][j]
		var pun := Vector2(-largo, y + 6.0 - 11.0 * toca)
		var nud := Vector2(-largo * 0.34, y - 5.0 - 7.0 * toca)
		var raiz := Vector2(42, y + 4)
		t.mancha(pun + Vector2(12, 15 + 8.0 * toca), Vector2(g * 2.0, g * 0.95), Color(0.05, 0.01, 0.01, 0.55), 0.0, 0.3)
		var k: PackedVector2Array = t.curva([raiz + Vector2(0, -g), nud + Vector2(6, -g * 1.10), pun + Vector2(g * 0.7, -g * 0.88), pun + Vector2(-g * 0.42, -g * 0.10), pun + Vector2(g * 0.5, g * 0.86), nud + Vector2(8, g * 0.98), raiz + Vector2(0, g)], true, 5)
		t.plano(k, claro.lerp(medio, 0.35), medio.lerp(oscuro, 0.62))
		t.mancha(nud + Vector2(0, -g * 0.35), Vector2(g * 1.3, g * 0.55), Color(claro, 0.85))
		t.contorno(k, 4.6)
		for x in [-5.0, 2.0, 9.0]:
			t.linea([nud + Vector2(x, -g * 0.72), nud + Vector2(x - 3.0, 0), nud + Vector2(x + 1.0, g * 0.52)], 0.6, 2.6, 0.6, Color(Tinta.NEGRO, 0.75), 3)
		var un: PackedVector2Array = t.curva([pun + Vector2(g * 1.05, -g * 0.52), pun + Vector2(g * 0.25, -g * 0.60), pun + Vector2(-g * 0.62, -g * 0.12), pun + Vector2(g * 0.18, g * 0.34), pun + Vector2(g * 1.0, g * 0.26)], true, 4)
		t.bulto(un, pun + Vector2(g * 0.34, -g * 0.12), o.get("una", Color(0.92, 0.82, 0.62)).lightened(0.25), o.get("una", Color(0.92, 0.82, 0.62)), Color(0.35, 0.18, 0.10))
		t.contorno(un, 2.4)
		t.trazo(PackedVector2Array([pun + Vector2(g * 0.18, -g * 0.56), pun + Vector2(-g * 0.52, -g * 0.10), pun + Vector2(g * 0.14, g * 0.30)]), 2.0, 5.0, 2.0, o.get("sucio", Color(0.12, 0.05, 0.03)))
		if j in o.get("anillos", []):
			var a := Vector2(nud.x + 26, nud.y + 5)
			t.banda(PackedVector2Array([a + Vector2(-6, -g * 1.06), a + Vector2(-9, 0), a + Vector2(-5, g * 1.0)]), PackedVector2Array([a + Vector2(7, -g * 1.06), a + Vector2(4, 0), a + Vector2(8, g * 1.0)]), Color(1.0, 0.86, 0.36), Color(0.62, 0.38, 0.06))
			var pi: PackedVector2Array = t.ovalo(a + Vector2(-1, -g * 0.2), Vector2(9, 8), 0.0, 8)
			t.bulto(pi, a + Vector2(-1, -g * 0.2), Color(1, 0.6, 0.6), Color(0.85, 0.05, 0.10), Color(0.30, 0.0, 0.03))
			t.contorno(pi, 2.2)

class_name Autores
extends Caricatura
## Los que escribieron las notas de la fábrica, en caricatura grotesca. Cada función dibuja a uno entero con las piezas de caricatura.gd.

## Quién firma cada nota de data/world.json, en orden.
const DE_NOTA := ["capataz", "gerente", "escritor", "mantenimiento", "escritor", "contador", "capataz", "rebelde", "seguridad", "capataz",
	"operario", "operario", "operario", "gerente", "gerente", "contador", "contador", "seguridad", "seguridad", "mantenimiento",
	"mantenimiento", "rebelde", "rebelde", "escritor", "gerente", "secretario", "mantenimiento", "mantenimiento", "gerente", "seguridad",
	"gerente", "gerente", "escritor", "contador", "mantenimiento", "gerente", "seguridad", "secretario", "seguridad"]
const TODOS := ["capataz", "gerente", "contador", "seguridad", "mantenimiento", "secretario", "operario", "escritor", "rebelde"]

const TINTO := Color(0.42, 0.02, 0.02)

## Oreja de cerdo: por fuera y por dentro.
func _oreja(fuera: PackedVector2Array, dentro: PackedVector2Array, n: int = 6) -> void:
	_forma(fuera, claro.lerp(medio, 0.45), oscuro.lerp(medio, 0.15), 6.0, n)
	_forma(dentro, Color(0.74, 0.27, 0.28), Color(0.32, 0.06, 0.09), 2.6, n)

func _cejas(y: float, enojo: float, largo: float, gordo: float, col: Color, adentro: float = 26.0) -> void:
	for s in [-1.0, 1.0]:
		t.linea([Vector2(s * (adentro + largo), y - enojo), Vector2(s * (adentro + largo * 0.55), y - 6.0), Vector2(s * adentro, y + enojo)], gordo * 0.3, gordo * 0.8, gordo * 0.5, col.darkened(0.35), 5)
		for j in range(20):
			var u: float = j / 19.0
			var ba: float = 0.36 * gordo * (0.5 - absf(sin(j * 2.3)))
			t.pelo(Vector2(s * (adentro + largo * (1.0 - u)), y - enojo + 2.0 * enojo * u - 3.0 * sin(PI * u) + ba), -90.0 + s * (58.0 - 78.0 * u + 9.0 * sin(j * 5.0)), gordo * (0.95 + 0.35 * sin(j * 4.0)), 4.2, col if j % 3 else col.darkened(0.5), 0.5 * s)

func _arrugas(y: float, ancho: float, n: int, sube: float = 0.0) -> void:
	for j in range(n):
		var w: float = ancho * (1.0 - 0.07 * j)
		t.linea([Vector2(-w, y - j * 15 + sube), Vector2(-w * 0.3, y - 9 - j * 16), Vector2(w * 0.32, y - 7 - j * 16), Vector2(w, y - 1 - j * 14 + sube)], 0.8, 4.4 - 0.6 * j, 0.8, Color(Tinta.NEGRO, 0.8))

func _sudor(l: Array) -> void:
	for j in range(l.size()):
		var k: float = fposmod(q.t * 0.23 + j * 0.37, 1.0)
		t.gota(l[j] + Vector2(0, 150.0 * k * k), 12, 26, Color(0.80, 0.90, 0.95, 0.78 * sin(PI * k)))

# ---------------------------------------------------------------- Zahir Robinson, capataz
func _capataz() -> void:
	_piel(Color(1.0, 0.78, 0.68), Color(0.88, 0.50, 0.44), Color(0.42, 0.13, 0.14))
	var ba: float = 82.0 * q.abre
	t = cabeza
	_oreja([Vector2(-118, -132), Vector2(-176, -186), Vector2(-256, -188), Vector2(-284, -122), Vector2(-252, -50), Vector2(-200, -26), Vector2(-128, -66)], [Vector2(-142, -122), Vector2(-198, -158), Vector2(-250, -144), Vector2(-250, -92), Vector2(-212, -60), Vector2(-150, -78)])
	_oreja([Vector2(112, -134), Vector2(160, -194), Vector2(206, -214), Vector2(216, -178), Vector2(244, -196), Vector2(268, -158), Vector2(230, -130), Vector2(260, -100), Vector2(218, -52), Vector2(132, -62)], [Vector2(138, -124), Vector2(178, -166), Vector2(206, -152), Vector2(214, -114), Vector2(196, -78), Vector2(148, -80)], 4)
	t.vena([Vector2(-160, -108), Vector2(-200, -118), Vector2(-236, -98)], 3.6, Color(0.42, 0.05, 0.14, 0.85))
	var cab: PackedVector2Array = _craneo([[0, -196, 0], [72, -186, 0], [122, -142, 0], [134, -78, 0], [146, -14, 0.1], [194, 52, 0.35], [224, 132, 0.7], [194, 208, 0.95], [98, 244, 1.0], [0, 254, 1.0],
		[-100, 246, 1.0], [-198, 210, 0.95], [-228, 128, 0.7], [-196, 46, 0.35], [-148, -18, 0.1], [-136, -80, 0], [-124, -142, 0], [-74, -186, 0]], 82.0, Vector2(0, 20))
	_manchas([[-132, 96, 82, 64, Color(0.92, 0.18, 0.18, 0.46)], [140, 100, 78, 62, Color(0.92, 0.18, 0.18, 0.46)], [0, 218 + ba, 160, 46, Color(0.30, 0.06, 0.10, 0.58)], [-96, -112, 60, 34, Color(1, 0.90, 0.82, 0.40)], [104, 178 + ba * 0.7, 64, 32, Color(0.34, 0.24, 0.10, 0.42), 0.4]])
	_pecas(Vector2(-140, 96 + ba * 0.4), Vector2(56, 60), 22, Color(0.45, 0.10, 0.10, 0.55))
	_pecas(Vector2(152, 92 + ba * 0.4), Vector2(50, 56), 18, Color(0.45, 0.10, 0.10, 0.55))
	t.rayado(Vector2(0, 40 + ba * 0.6), Vector2(214, 208 + 26 * q.abre), 12, 78, 16, 0.14, 3.6, Color(Tinta.NEGRO, 0.78))
	t.contorno(cab, 7.4)
	for s in [-1.0, 1.0]:
		t.linea([Vector2(s * 98, 34), Vector2(s * 150, 70), Vector2(s * 168, 122 + ba * 0.4), Vector2(s * 150, 178 + ba * 0.8)], 1.0, 6.4, 1.0)
		t.linea([Vector2(s * 130, 58), Vector2(s * 178, 100), Vector2(s * 192, 146 + ba * 0.5)], 0.8, 3.8, 0.6, Color(Tinta.NEGRO, 0.75))
	t.linea([Vector2(-120, 214 + ba), Vector2(-40, 232 + ba), Vector2(44, 232 + ba), Vector2(122, 212 + ba)], 0.8, 6.0, 0.8)
	_boca(Vector2(4, 124), 132, {"mandibula": 82.0, "labio": 21.0, "esquinas": 20.0, "tuerce": -7.0, "arco": 10.0,
		"arriba": [[-0.62, 21, 27, 4, 4], [-0.38, 25, 34, -5, 0], [-0.13, 27, 38, 3, 0], [0.13, 26, 30, -2, 3], [0.37, 25, 36, 5, 2], [0.61, 20, 26, -4, 0]],
		"abajo": [[-0.42, 22, 26, -8, 0], [-0.19, 22, 30, 4, 4], [0.04, 22, 25, -3, 0], [0.26, 21, 29, 6, 2], [0.47, 19, 23, -4, 0]],
		"hilos": [[-0.40, -0.36, 78.0], [0.18, 0.12, 60.0], [0.44, 0.40, 90.0]]})
	for s in [-1.0, 1.0]:
		var b := Vector2(s * 98 + 4, 142 + ba * 0.78 - 7.0 * s)
		var k: PackedVector2Array = t.curva([b + Vector2(-16, 6), b + Vector2(-18 + s * 8, -28), b + Vector2(s * 21, -70 - 8 * s), b + Vector2(s * 26 + 3, -69 - 8 * s), b + Vector2(17 + s * 9, -24), b + Vector2(16, 7)], true, 5)
		t.bulto(k, b + Vector2(s * 4, -20), Color(1.0, 0.96, 0.78), Color(0.90, 0.76, 0.46), Color(0.46, 0.28, 0.12))
		t.contorno(k, 3.6)
		t.mancha(b + Vector2(0, 4), Vector2(18, 10), Color(0.45, 0.10, 0.08, 0.7))
	t.gota(Vector2(-116, 158 + ba * 0.5), 20, 50 + 84 * q.baba, BABA)
	t.gota(Vector2(124, 150 + ba * 0.5), 13, 26 + 40 * q.baba, BABA)
	_ojo(Vector2(-70, -66), Vector2(55, 49), {"iris": Color(0.74, 0.52, 0.12), "r_iris": 0.34, "venas": 14, "sueno": 0.16 + 0.10 * q.tic, "cae": -0.8, "bolsas": 3}, 0)
	_ojo(Vector2(74, -62), Vector2(46, 40), {"ciego": true, "venas": 15, "sueno": 0.30, "cae": 0.9, "bolsas": 3, "blanco": Color(0.90, 0.76, 0.62)}, 1)
	_hocico(Vector2(2, 26), Vector2(84, 56), {"pelos": 6, "moco": 40.0, "arrugas": 3, "color": Color(0.92, 0.48, 0.46)})
	t.costura([Vector2(108, -176), Vector2(88, -120), Vector2(80, -56), Vector2(98, 0), Vector2(128, 44)], 10, 16.0)
	_cejas(-124 - 4.0 * q.ceja, 17.0 + 8.0 * q.ceja, 94.0, 23.0, Color(0.20, 0.07, 0.05))
	t.vena([Vector2(-122, -48), Vector2(-138, -88), Vector2(-114, -122), Vector2(-124, -156)], 7.0 + 3.0 * q.abre, Color(0.44, 0.06, 0.20, 0.85))
	t.verruga(Vector2(-158, 40), 14, claro, Color(0.80, 0.36, 0.32), oscuro, 3)
	t.verruga(Vector2(128, -18), 8, claro, Color(0.84, 0.40, 0.34), oscuro, 1)
	_pustula(Vector2(66, 204 + ba), 11, 16.0 + 10.0 * sin(q.t * 0.7))
	_pustula(Vector2(-186, 122 + ba * 0.6), 8)
	for j in range(34):
		var a: float = 0.35 + 2.45 * j / 33.0
		var rr: float = 0.74 + 0.20 * absf(sin(j * 2.7))
		t.pelo(Vector2(cos(a) * 202 * rr, 76 + sin(a) * 164 * rr + ba), 82.0 + 24.0 * sin(j * 3.1), 10.0, 2.3, Color(0.16, 0.05, 0.05, 0.85), 0.2)
	_sudor([Vector2(-140, -60), Vector2(148, -28), Vector2(-114, -10)])

	t = frente
	_forma([Vector2(-128, -184), Vector2(-172, -232), Vector2(-152, -290), Vector2(-62, -318), Vector2(40, -322), Vector2(144, -298), Vector2(180, -240), Vector2(130, -182), Vector2(0, -164)], Color(0.24, 0.23, 0.27), Color(0.05, 0.045, 0.06), 7.0, 7)
	t.mancha(Vector2(-60, -280), Vector2(84, 26), Color(0.80, 0.82, 0.92, 0.42), -0.15)
	_forma([Vector2(-134, -208), Vector2(-60, -196), Vector2(0, -192), Vector2(64, -196), Vector2(136, -210), Vector2(132, -178), Vector2(66, -162), Vector2(0, -158), Vector2(-66, -162), Vector2(-132, -176)], Color(0.36, 0.05, 0.05), Color(0.16, 0.02, 0.02), 4.0)
	_forma([Vector2(-128, -182), Vector2(-60, -164), Vector2(0, -160), Vector2(62, -164), Vector2(128, -184), Vector2(150, -152), Vector2(74, -136), Vector2(0, -132), Vector2(-76, -136), Vector2(-152, -150)], Color(0.10, 0.09, 0.11), Color(0.03, 0.03, 0.04), 5.0)
	t.linea([Vector2(-112, -166), Vector2(-52, -152), Vector2(10, -148)], 1.0, 7.0, 1.0, Color(0.88, 0.90, 1.0, 0.55))
	var ch: PackedVector2Array = t.ovalo(Vector2(0, -234), Vector2(27, 29), 0.0, 18, 0.03)
	t.bulto(ch, Vector2(0, -234), Color(1, 0.93, 0.62), Color(0.80, 0.58, 0.20), Color(0.34, 0.18, 0.04))
	t.contorno(ch, 3.6)
	for s in [-1.0, 1.0]:
		t.disco(Vector2(s * 9, -242), 3.6, Tinta.NEGRO, 8)
		t.disco(Vector2(s * 4, -226), 1.9, Tinta.NEGRO, 6)
	t.contorno(t.ovalo(Vector2(0, -226), Vector2(11, 7.5), 0.0, 12), 2.4)
	_sangre(Vector2(100, -256), 16, 46)

func _capataz_cuerpo() -> void:
	_piel(Color(1.0, 0.78, 0.68), Color(0.88, 0.50, 0.44), Color(0.42, 0.13, 0.14))
	t = cuerpo
	_forma([Vector2(-290, 480), Vector2(-276, 338), Vector2(-204, 262), Vector2(-96, 226), Vector2(0, 236), Vector2(100, 224), Vector2(208, 258), Vector2(278, 334), Vector2(294, 480)], Color(0.24, 0.33, 0.62), Color(0.07, 0.10, 0.24), 6.0)
	for s in [-1.0, 1.0]:
		t.mancha(Vector2(s * 206, 330), Vector2(80, 70), Color(0.04, 0.06, 0.18, 0.55))
		t.mancha(Vector2(s * 120, 300), Vector2(52, 90), Color(0.55, 0.66, 0.92, 0.28), 0.3 * s)
		t.linea([Vector2(s * 240, 300), Vector2(s * 210, 352), Vector2(s * 218, 420)], 1.0, 5.0, 1.0, Color(Tinta.NEGRO, 0.8))
		t.linea([Vector2(s * 180, 284), Vector2(s * 168, 330), Vector2(s * 186, 372)], 1.0, 3.6, 1.0, Color(Tinta.NEGRO, 0.7))
		_forma([Vector2(s * 92, 238), Vector2(s * 126, 250), Vector2(s * 122, 350), Vector2(s * 112, 480), Vector2(s * 74, 480), Vector2(s * 84, 350)], Color(0.30, 0.18, 0.12), Color(0.10, 0.05, 0.04), 4.6)
	_forma([Vector2(-118, 176), Vector2(118, 176), Vector2(132, 246), Vector2(58, 300), Vector2(0, 372), Vector2(-56, 300), Vector2(-134, 246)], medio, oscuro, 5.0)
	for j in range(4):
		t.linea([Vector2(-104 + j * 9, 214 + j * 22), Vector2(-30, 240 + j * 25), Vector2(40, 240 + j * 25), Vector2(104 - j * 9, 212 + j * 22)], 0.8, 5.0, 0.8)
	for j in range(18):
		t.pelo(Vector2(-34 + (j * 37) % 70, 288 + (j * 23) % 60), 60.0 + (j * 47) % 70, 24.0 + (j * 13) % 12, 2.8, Tinta.NEGRO, 0.8 * sin(j * 2.0))
	for s in [-1.0, 1.0]:
		_forma([Vector2(s * 124, 214), Vector2(s * 148, 236), Vector2(s * 92, 322), Vector2(s * 44, 330), Vector2(s * 62, 288)], Color(0.34, 0.45, 0.76), Color(0.13, 0.18, 0.38), 5.0)
	_sangre(Vector2(-172, 366), 22, 74)
	_sangre(Vector2(166, 404), 15)

func _capataz_mano() -> void:
	_piel(Color(1.0, 0.78, 0.68), Color(0.88, 0.50, 0.44), Color(0.42, 0.13, 0.14))
	t = mano
	_dedos({"gordo": 20.0, "largo": 66.0, "una": Color(0.80, 0.66, 0.40)})
	_sangre(Vector2(-34, 28), 9, 30)

# ---------------------------------------------------------------- Alonso Menz, gerente general
func _gerente() -> void:
	_piel(Color(1.0, 0.89, 0.74), Color(0.93, 0.64, 0.50), Color(0.50, 0.19, 0.15))
	var ba: float = 70.0 * q.abre
	t = cabeza
	_oreja([Vector2(-104, -96), Vector2(-150, -146), Vector2(-206, -138), Vector2(-214, -84), Vector2(-176, -44), Vector2(-118, -46)], [Vector2(-126, -92), Vector2(-160, -118), Vector2(-190, -106), Vector2(-186, -76), Vector2(-150, -62)])
	_oreja([Vector2(104, -98), Vector2(154, -146), Vector2(208, -134), Vector2(212, -80), Vector2(172, -42), Vector2(118, -48)], [Vector2(126, -92), Vector2(162, -116), Vector2(188, -102), Vector2(184, -74), Vector2(150, -60)])
	t.contorno(t.ovalo(Vector2(-196, -58), Vector2(12, 14), 0.0, 14), 5.0, Color(0.95, 0.72, 0.18))
	# papadas, de atrás para adelante
	for j in range(2):
		var y: float = 304.0 - j * 38.0 + ba * (0.40 + 0.26 * j)
		var w: float = 158.0 + j * 26.0
		var pa: PackedVector2Array = t.curva([Vector2(-w * 0.80, y - 52), Vector2(-w * 1.03, y - 16), Vector2(-w * 0.94, y + 20), Vector2(-w * 0.52, y + 42), Vector2(6, y + 50), Vector2(w * 0.55, y + 40), Vector2(w * 0.96, y + 18), Vector2(w * 1.02, y - 18), Vector2(w * 0.80, y - 52)], true, 6)
		t.bulto(pa, Vector2(0, y), claro, medio, oscuro)
		t.contorno(pa, 6.4)
		t.mancha(Vector2(-62, y + 18), Vector2(66, 11), Color(1, 1, 0.92, 0.50), 0.12)
		t.linea([Vector2(-w * 0.62, y + 6), Vector2(-w * 0.44, y + 22), Vector2(-w * 0.20, y + 30)], 0.8, 3.4, 0.6, Color(Tinta.NEGRO, 0.7))
	var cab: PackedVector2Array = _craneo([[0, -224, 0], [66, -212, 0], [108, -170, 0], [118, -106, 0], [126, -44, 0.05], [172, 18, 0.2], [222, 96, 0.5], [230, 166, 0.8], [180, 224, 1.0], [92, 248, 1.0], [0, 254, 1.0],
		[-94, 250, 1.0], [-184, 226, 1.0], [-234, 166, 0.8], [-224, 94, 0.5], [-174, 16, 0.2], [-128, -46, 0.05], [-118, -108, 0], [-108, -172, 0], [-66, -212, 0]], 70.0, Vector2(0, 20))
	_manchas([[-150, 108, 86, 66, Color(0.96, 0.26, 0.20, 0.44)], [150, 108, 82, 64, Color(0.96, 0.26, 0.20, 0.44)], [-40, -168, 54, 30, Color(1, 1, 0.94, 0.72)], [-168, 56, 34, 22, Color(1, 1, 0.94, 0.55), -0.7], [66, -170, 22, 14, Color(0.50, 0.26, 0.10, 0.55)], [34, -196, 12, 9, Color(0.50, 0.26, 0.10, 0.6)], [90, -128, 13, 10, Color(0.50, 0.26, 0.10, 0.5)], [0, 232 + ba, 150, 30, Color(0.42, 0.12, 0.08, 0.5)]])
	_pecas(Vector2(-158, 120 + ba * 0.4), Vector2(56, 50), 26, Color(0.62, 0.10, 0.08, 0.5))
	_pecas(Vector2(160, 118 + ba * 0.4), Vector2(54, 50), 26, Color(0.62, 0.10, 0.08, 0.5))
	t.rayado(Vector2(0, 40 + ba * 0.6), Vector2(220, 208), 14, 74, 13, 0.12, 3.4, Color(Tinta.NEGRO, 0.72))
	t.contorno(cab, 7.2)
	for s in [-1.0, 1.0]:
		t.linea([Vector2(s * 92, 40), Vector2(s * 150, 72), Vector2(s * 178, 128 + ba * 0.4), Vector2(s * 158, 190 + ba * 0.8)], 1.0, 6.8, 1.0)
	_boca(Vector2(0, 136), 134, {"mandibula": 70.0, "labio": 27.0, "esquinas": -22.0, "tuerce": 8.0, "arco": 4.0, "color": Color(0.70, 0.26, 0.34),
		"arriba": [[-0.70, 22, 24, 6, 3], [-0.47, 26, 30, 0, 0], [-0.23, 28, 34, -3, 3], [0.02, 30, 36, 2, 3], [0.27, 28, 34, 3, 0], [0.50, 25, 30, -4, 3], [0.71, 20, 22, -6, 4]],
		"abajo": [[-0.56, 22, 22, -4, 3], [-0.33, 23, 26, 3, 0], [-0.10, 24, 25, -2, 3], [0.14, 24, 27, 3, 4], [0.38, 23, 24, -4, 3], [0.60, 19, 20, 5, 0]],
		"hilos": [[-0.30, -0.24, 74.0], [0.10, 0.16, 58.0], [0.42, 0.36, 86.0]]})
	t.gota(Vector2(-104, 144 + ba * 0.5), 18, 40 + 70 * q.baba, Color(0.80, 0.24, 0.18, 0.78))
	# un ojo agrandado por el monóculo, el otro entrecerrado
	_ojo(Vector2(-66, -60), Vector2(60, 58), {"iris": Color(0.30, 0.62, 0.42), "r_iris": 0.32, "venas": 16, "sueno": 0.10, "bolsas": 1}, 0)
	_ojo(Vector2(70, -56), Vector2(42, 34), {"iris": Color(0.30, 0.62, 0.42), "r_iris": 0.42, "venas": 9, "sueno": 0.44, "abajo": 0.30, "cae": 0.8, "bolsas": 4}, 1)
	_hocico(Vector2(0, 34), Vector2(80, 54), {"pelos": 7, "arrugas": 3, "color": Color(0.95, 0.54, 0.46)})
	# bigote encerado
	for s in [-1.0, 1.0]:
		t.linea([Vector2(s * 6, 98), Vector2(s * 52, 88), Vector2(s * 104, 100), Vector2(s * 140, 82), Vector2(s * 146, 56), Vector2(s * 128, 54)], 15.0, 13.0, 2.0, Color(0.26, 0.20, 0.19), 7)
		t.linea([Vector2(s * 16, 93), Vector2(s * 54, 84), Vector2(s * 98, 95)], 0.6, 3.0, 0.6, Color(0.80, 0.76, 0.74, 0.7))
	_cejas(-124 - 7.0 * q.ceja, 3.0 + 9.0 * q.ceja, 84.0, 21.0, Color(0.62, 0.56, 0.52), 22.0)
	_arrugas(-142, 72, 3, -4.0 * q.ceja)
	t.verruga(Vector2(124, 4), 12, claro, Color(0.84, 0.44, 0.34), oscuro, 4)
	_pustula(Vector2(-22, 6), 8)
	_pustula(Vector2(112, 212 + ba), 12, 20.0 + 10.0 * sin(q.t * 0.6))
	_sudor([Vector2(-120, -96), Vector2(122, -70), Vector2(-150, 0), Vector2(60, -150)])
	# el puro, que sube y baja con la mandíbula
	var pu := Vector2(98, 132 + ba * 0.42)
	var pd := Vector2(118, 26 + ba * 0.10)
	var pn: Vector2 = pd.normalized().orthogonal() * 15.0
	_forma([pu - pn, pu + pd - pn * 1.15, pu + pd + pn * 1.15, pu + pn], Color(0.46, 0.27, 0.13), Color(0.20, 0.09, 0.04), 4.6, 3)
	t.banda(PackedVector2Array([pu + pd * 0.24 - pn * 1.06, pu + pd * 0.24 + pn * 1.06]), PackedVector2Array([pu + pd * 0.40 - pn * 1.1, pu + pd * 0.40 + pn * 1.1]), Color(0.96, 0.76, 0.24), Color(0.62, 0.10, 0.08))
	var br: float = 0.75 + 0.25 * sin(q.t * 2.3)
	t.mancha(pu + pd * 1.02, Vector2(30, 28), Color(1.0, 0.45, 0.10, 0.55 * br))
	var ce: PackedVector2Array = t.ovalo(pu + pd * 1.03, Vector2(10, 18), pd.angle(), 12, 0.10)
	t.bulto(ce, pu + pd * 1.03, Color(1.0, 0.80, 0.35).lerp(Color(0.8, 0.3, 0.1), 1.0 - br), Color(0.85, 0.28, 0.08), Color(0.30, 0.26, 0.25))
	t.contorno(ce, 2.6)
	_humo(pu + pd * 1.1 + Vector2(0, -12), 260.0, Color(0.86, 0.84, 0.82, 0.42))

	t = frente
	# el monóculo y su cadena
	t.mancha(Vector2(-92, -92), Vector2(26, 14), Color(1, 1, 1, 0.55), -0.7, 0.4)
	t.contorno(t.ovalo(Vector2(-66, -60), Vector2(72, 70), 0.0, 30), 8.6)
	t.contorno(t.ovalo(Vector2(-66, -60), Vector2(72, 70), 0.0, 30), 5.0, Color(0.96, 0.74, 0.22))
	t.linea([Vector2(-134, -40), Vector2(-196, 40), Vector2(-226, 190), Vector2(-190, 330)], 3.0, 4.6, 3.0, Color(0.90, 0.66, 0.18), 8)
	# el pelo que cruza la pelada
	for j in range(9):
		var y: float = -170.0 - j * 6.6
		t.linea([Vector2(-116 + j * 5, -112 - j * 11), Vector2(-62 + j * 2, y - 26), Vector2(20, y - 30 + 4.0 * sin(j * 2.0)), Vector2(94 - j * 3, y + 14 + (j % 3) * 5)], 6.0, 5.0, 1.0, Color(0.18, 0.10, 0.07), 6)
	t.linea([Vector2(-84, -176), Vector2(-26, -212), Vector2(34, -214)], 0.8, 3.6, 0.8, Color(0.72, 0.60, 0.50, 0.75))

func _gerente_cuerpo() -> void:
	_piel(Color(1.0, 0.89, 0.74), Color(0.93, 0.64, 0.50), Color(0.50, 0.19, 0.15))
	t = cuerpo
	_forma([Vector2(-300, 480), Vector2(-292, 372), Vector2(-226, 300), Vector2(-120, 262), Vector2(0, 268), Vector2(124, 262), Vector2(232, 298), Vector2(298, 368), Vector2(306, 480)], Color(0.21, 0.20, 0.23), Color(0.06, 0.055, 0.07), 6.0)
	_forma([Vector2(-104, 270), Vector2(104, 270), Vector2(70, 380), Vector2(40, 480), Vector2(-40, 480), Vector2(-70, 380)], Color(0.95, 0.92, 0.86), Color(0.60, 0.55, 0.52), 4.0)
	for s in [-1.0, 1.0]:
		_forma([Vector2(s * 120, 262), Vector2(s * 196, 330), Vector2(s * 150, 356), Vector2(s * 164, 384), Vector2(s * 52, 480), Vector2(s * 76, 380)], Color(0.29, 0.28, 0.32), Color(0.09, 0.085, 0.10), 5.0)
		t.mancha(Vector2(s * 236, 352), Vector2(60, 50), Color(0.55, 0.55, 0.62, 0.25))
	# la servilleta: estaba cenando
	var sv: PackedVector2Array = _forma([Vector2(-96, 288), Vector2(-30, 306), Vector2(34, 306), Vector2(98, 286), Vector2(116, 368), Vector2(94, 440), Vector2(38, 424), Vector2(-8, 458), Vector2(-52, 426), Vector2(-104, 442), Vector2(-118, 366)], Color(0.99, 0.96, 0.90), Color(0.78, 0.70, 0.62), 5.0)
	t.linea([sv[4], Vector2(-52, 372), Vector2(-58, 420)], 1.0, 3.6, 1.0, Color(Tinta.NEGRO, 0.6))
	t.linea([Vector2(46, 318), Vector2(56, 372), Vector2(44, 416)], 1.0, 3.6, 1.0, Color(Tinta.NEGRO, 0.6))
	t.mancha(Vector2(6, 350), Vector2(66, 44), Color(0.62, 0.05, 0.04, 0.85), 0.2, 0.5)
	for j in range(4):                              # cuatro dedos de sangre
		t.linea([Vector2(-34 + j * 24, 364), Vector2(-40 + j * 26, 392 + 8 * (j % 2)), Vector2(-42 + j * 27, 420 + 6 * (j % 3))], 13.0, 10.0, 4.0, Color(0.56, 0.03, 0.03, 0.92))
	_sangre(Vector2(-84, 318), 12, 40)

func _gerente_mano() -> void:
	_piel(Color(1.0, 0.89, 0.74), Color(0.93, 0.64, 0.50), Color(0.50, 0.19, 0.15))
	t = mano
	_dedos({"gordo": 22.0, "largo": 58.0, "una": Color(0.96, 0.84, 0.66), "anillos": [1, 2], "sucio": Color(0.40, 0.03, 0.03)})

# ---------------------------------------------------------------- Alonso Pezuña, contador
func _contador() -> void:
	_piel(Color(0.93, 0.87, 0.74), Color(0.70, 0.58, 0.48), Color(0.28, 0.18, 0.19))
	var ba: float = 62.0 * q.abre
	t = cabeza
	_oreja([Vector2(-88, -138), Vector2(-138, -152), Vector2(-178, -96), Vector2(-196, -4), Vector2(-182, 62), Vector2(-150, 14), Vector2(-112, -62)], [Vector2(-108, -122), Vector2(-140, -120), Vector2(-164, -70), Vector2(-176, 4), Vector2(-150, -14), Vector2(-122, -70)])
	_oreja([Vector2(88, -140), Vector2(142, -150), Vector2(180, -88), Vector2(192, 6), Vector2(174, 74), Vector2(146, 18), Vector2(112, -60)], [Vector2(110, -122), Vector2(142, -118), Vector2(162, -66), Vector2(170, 12), Vector2(148, -10), Vector2(122, -68)])
	var cab: PackedVector2Array = _craneo([[0, -214, 0], [60, -206, 0], [100, -164, 0], [108, -98, 0], [100, -32, 0], [118, 14, 0.1], [98, 66, 0.3], [82, 128, 0.7], [80, 190, 0.95], [40, 230, 1.0], [0, 238, 1.0],
		[-42, 230, 1.0], [-80, 188, 0.95], [-84, 126, 0.7], [-100, 64, 0.3], [-120, 12, 0.1], [-100, -34, 0], [-108, -98, 0], [-100, -164, 0], [-60, -206, 0]], 62.0, Vector2(0, 0))
	_manchas([[-78, 92 + ba * 0.3, 26, 58, Color(0.20, 0.08, 0.14, 0.72), 0.25], [78, 94 + ba * 0.3, 26, 58, Color(0.20, 0.08, 0.14, 0.72), -0.25], [-30, -172, 40, 20, Color(1, 0.98, 0.90, 0.45)], [0, 214 + ba, 56, 20, Color(0.20, 0.08, 0.10, 0.6)], [0, -60, 112, 78, Color(0.30, 0.12, 0.24, 0.42)]])
	t.rayado(Vector2(0, 20 + ba * 0.5), Vector2(108, 214 + ba * 0.5), 20, 70, 11, 0.20, 3.0, Color(Tinta.NEGRO, 0.72))
	t.contorno(cab, 7.0)
	for s in [-1.0, 1.0]:                          # pómulos y mejillas chupadas
		t.linea([Vector2(s * 108, 20), Vector2(s * 80, 44), Vector2(s * 62, 82 + ba * 0.2), Vector2(s * 62, 140 + ba * 0.6)], 5.0, 4.6, 0.8)
		t.linea([Vector2(s * 96, 74 + ba * 0.3), Vector2(s * 76, 98 + ba * 0.4), Vector2(s * 76, 142 + ba * 0.7)], 1.0, 3.2, 0.6, Color(Tinta.NEGRO, 0.75))
	_boca(Vector2(-2, 138), 72, {"mandibula": 62.0, "labio": 10.0, "esquinas": 13.0, "tuerce": 5.0, "arco": 7.0, "color": Color(0.62, 0.36, 0.38),
		"arriba": [[-0.66, 13, 19, 3, 0], [-0.43, 15, 24, -4, 4], [-0.20, 17, 29, 2, 0], [0.04, 18, 31, -2, 0], [0.28, 16, 26, 4, 2], [0.51, 14, 23, -3, 4], [0.71, 11, 17, 5, 0]],
		"abajo": [[-0.50, 13, 18, -3, 0], [-0.26, 13, 22, 4, 0], [-0.02, 14, 21, -2, 4], [0.22, 13, 23, 3, 0], [0.46, 12, 17, -5, 2]],
		"hilos": [[-0.30, -0.24, 60.0], [0.30, 0.26, 72.0]]})
	t.gota(Vector2(58, 152 + ba * 0.5), 11, 24 + 50 * q.baba, BABA)
	# los ojos, enormes detrás de los lentes
	for s in [-1.0, 1.0]:
		_ojo(Vector2(s * 70, -58 + 4 * s), Vector2(62, 60), {"iris": Color(0.58, 0.66, 0.70), "r_iris": 0.25, "venas": 20, "sueno": 0.03, "abajo": 0.02, "bolsas": 0, "blanco": Color(0.97, 0.84, 0.70)}, 0 if s < 0.0 else 1)
	_hocico(Vector2(0, 62), Vector2(58, 40), {"pelos": 5, "moco": 52.0, "arrugas": 3, "color": Color(0.80, 0.54, 0.50)})
	_arrugas(-196, 60, 2, -5.0 * q.ceja)
	for j in range(4):                              # la cuenta, tajeada en la frente
		t.linea([Vector2(-26 + j * 13, -180 + j), Vector2(-28 + j * 13, -164), Vector2(-25 + j * 13, -148 + j)], 1.0, 5.2, 1.0, Color(0.60, 0.02, 0.03))
	t.linea([Vector2(-38, -154), Vector2(-6, -166), Vector2(26, -176)], 1.0, 5.6, 1.0, Color(0.60, 0.02, 0.03))
	_sangre(Vector2(14, -146), 4, 18)
	t.verruga(Vector2(-92, 34), 8, claro, medio, oscuro, 2)
	_pustula(Vector2(52, 194 + ba), 8)
	_sudor([Vector2(-96, -110), Vector2(98, -96), Vector2(-60, -176)])

	t = frente
	for s in [-1.0, 1.0]:
		var c := Vector2(s * 70, -58 + 4 * s)
		t.mancha(c, Vector2(76, 74), Color(0.70, 0.95, 0.80, 0.20), 0.0, 0.8)
		for j in range(3):                          # las cifras que lo miran, reflejadas
			var k: float = fposmod(q.t * 0.12 + j * 0.333 + 0.2 * s, 1.0)
			_letras(["214", "230", "190"][j] if s < 0.0 else ["3", "11", "900"][j], c + Vector2(-34 + 22 * sin(j * 2.0 + s), 44 - 96 * k), 20, Color(0.10, 0.45, 0.22, 0.85 * sin(PI * k)), 3.2, 0.1 * s)
		t.linea([c + Vector2(-48, -8), c + Vector2(-36, -36), c + Vector2(-10, -52)], 1.0, 8.0, 1.0, Color(1, 1, 1, 0.62))
		t.contorno(t.ovalo(c, Vector2(76, 74), 0.0, 30, 0.02), 11.0)
		t.contorno(t.ovalo(c, Vector2(76, 74), 0.0, 30, 0.02), 6.4, Color(0.44, 0.25, 0.12))
	t.linea([Vector2(-12, -70), Vector2(0, -82), Vector2(12, -66)], 9.0, 9.0, 9.0)
	_forma([Vector2(-17, -92), Vector2(15, -90), Vector2(17, -56), Vector2(-15, -58)], Color(0.94, 0.90, 0.78), Color(0.66, 0.60, 0.48), 3.4, 3)          # cinta que los sostiene
	for s in [-1.0, 1.0]:
		t.linea([Vector2(s * 144, -62), Vector2(s * 128, -76), Vector2(s * 104, -86)], 7.0, 7.0, 7.0, Color(0.30, 0.16, 0.08))
	# la visera verde de contar plata
	_forma([Vector2(-116, -218), Vector2(-60, -236), Vector2(0, -240), Vector2(62, -236), Vector2(118, -220), Vector2(172, -180), Vector2(88, -186), Vector2(0, -188), Vector2(-90, -184), Vector2(-172, -176)], Color(0.20, 0.62, 0.34, 0.80), Color(0.04, 0.26, 0.14, 0.88), 5.0, 6)
	t.linea([Vector2(-118, -208), Vector2(-20, -224), Vector2(60, -222)], 1.0, 7.0, 1.0, Color(0.86, 1.0, 0.90, 0.6))
	_forma([Vector2(-112, -238), Vector2(0, -262), Vector2(112, -240), Vector2(116, -216), Vector2(0, -236), Vector2(-116, -214)], Color(0.24, 0.20, 0.18), Color(0.08, 0.06, 0.06), 4.6)
	# el lápiz en la oreja
	t.linea([Vector2(66, -196), Vector2(150, -124)], 15.0, 15.0, 15.0)
	t.linea([Vector2(68, -194), Vector2(146, -127)], 10.0, 10.0, 10.0, Color(0.94, 0.70, 0.16))
	_forma([Vector2(142, -140), Vector2(156, -124), Vector2(172, -104)], Color(0.94, 0.78, 0.56), Color(0.70, 0.50, 0.32), 3.0, 2)
	for j in range(5):
		t.linea([Vector2(-20 + j * 9, -252), Vector2(-34 + j * 14, -282), Vector2(-60 + j * 26, -294 - (j % 2) * 10)], 3.4, 2.6, 0.4, Color(0.22, 0.16, 0.14))

func _contador_cuerpo() -> void:
	_piel(Color(0.93, 0.87, 0.74), Color(0.70, 0.58, 0.48), Color(0.28, 0.18, 0.19))
	t = cuerpo
	_forma([Vector2(-214, 480), Vector2(-206, 376), Vector2(-150, 318), Vector2(-54, 286), Vector2(56, 286), Vector2(152, 320), Vector2(208, 380), Vector2(218, 480)], Color(0.90, 0.86, 0.70), Color(0.52, 0.45, 0.36), 6.0)
	_forma([Vector2(-60, 296), Vector2(-120, 320), Vector2(-132, 400), Vector2(-122, 480), Vector2(-8, 480), Vector2(-22, 400)], Color(0.20, 0.17, 0.18), Color(0.07, 0.05, 0.06), 5.0)
	_forma([Vector2(60, 296), Vector2(120, 320), Vector2(132, 400), Vector2(122, 480), Vector2(8, 480), Vector2(22, 400)], Color(0.20, 0.17, 0.18), Color(0.07, 0.05, 0.06), 5.0)
	_manchas([[-168, 392, 30, 40, Color(0.72, 0.62, 0.24, 0.45)], [170, 384, 26, 22, Color(0.06, 0.07, 0.20, 0.8)], [178, 430, 14, 12, Color(0.06, 0.07, 0.20, 0.85)]])
	# cuello flaco, con los tendones y la nuez que sube y baja
	_forma([Vector2(-42, 190), Vector2(44, 190), Vector2(40, 262), Vector2(60, 316), Vector2(0, 334), Vector2(-60, 316), Vector2(-40, 262)], medio, oscuro, 5.0)
	for s in [-1.0, 1.0]:
		t.linea([Vector2(s * 30, 216), Vector2(s * 20, 268), Vector2(s * 6, 322)], 2.0, 6.0, 2.0)
	var nz := Vector2(2, 262 - 22.0 * q.traga)
	t.mancha(nz + Vector2(4, 10), Vector2(20, 18), Color(oscuro, 0.7))
	var nq: PackedVector2Array = t.ovalo(nz, Vector2(13, 16), 0.0, 12, 0.08)
	t.bulto(nq, nz, claro, medio, oscuro)
	t.trazo(nq.slice(0, 7), 1.0, 3.4, 1.0)
	for s in [-1.0, 1.0]:                          # moño torcido
		_forma([Vector2(2, 330), Vector2(s * 58, 302 + 6 * s), Vector2(s * 66, 336 + 6 * s), Vector2(s * 56, 366 + 6 * s)], Color(0.50, 0.09, 0.10), Color(0.24, 0.03, 0.05), 4.6)
	_forma([Vector2(-11, 320), Vector2(13, 320), Vector2(13, 346), Vector2(-11, 346)], Color(0.58, 0.12, 0.12), Color(0.28, 0.04, 0.06), 4.0)

func _contador_mano() -> void:
	_piel(Color(0.93, 0.87, 0.74), Color(0.70, 0.58, 0.48), Color(0.28, 0.18, 0.19))
	t = mano
	_dedos({"gordo": 11.5, "largo": 72.0, "una": Color(0.78, 0.70, 0.48), "sucio": Color(0.05, 0.05, 0.18)})
	t.mancha(Vector2(-58, -30), Vector2(16, 13), Color(0.05, 0.06, 0.22, 0.8))

# ---------------------------------------------------------------- Benjamín Pérez, jefe de seguridad
func _seguridad() -> void:
	_piel(Color(0.96, 0.80, 0.76), Color(0.74, 0.47, 0.48), Color(0.26, 0.12, 0.20))
	var ba: float = 60.0 * q.abre
	t = cabeza
	_oreja([Vector2(-126, -92), Vector2(-160, -196), Vector2(-206, -222), Vector2(-238, -170), Vector2(-232, -92), Vector2(-188, -40), Vector2(-134, -36)], [Vector2(-150, -94), Vector2(-174, -168), Vector2(-206, -182), Vector2(-214, -118), Vector2(-184, -66)])
	_oreja([Vector2(128, -94), Vector2(166, -190), Vector2(212, -214), Vector2(240, -162), Vector2(230, -86), Vector2(188, -38), Vector2(136, -38)], [Vector2(152, -94), Vector2(180, -162), Vector2(208, -174), Vector2(214, -114), Vector2(186, -64)])
	t.disco(Vector2(-206, -140), 11.0, Color(0.12, 0.04, 0.05), 12)          # agujero de bala en la oreja
	t.contorno(t.ovalo(Vector2(-206, -140), Vector2(12, 12), 0.0, 12), 3.4, Color(0.45, 0.04, 0.05))
	var cab: PackedVector2Array = _craneo([[0, -196, 0], [84, -194, 0], [138, -168, 0], [152, -96, 0], [150, -10, 0], [170, 60, 0.25], [182, 138, 0.7], [160, 208, 0.95], [84, 240, 1.0], [0, 244, 1.0],
		[-86, 240, 1.0], [-162, 206, 0.95], [-184, 136, 0.7], [-172, 58, 0.25], [-152, -12, 0], [-154, -96, 0], [-138, -168, 0], [-84, -194, 0]], 60.0, Vector2(0, 14))
	_manchas([[-112, 30, 66, 150, Color(0.36, 0.62, 1.0, 0.36)], [-90, -150, 60, 34, Color(0.70, 0.86, 1.0, 0.45)], [118, 112, 66, 50, Color(0.80, 0.16, 0.22, 0.40)], [0, 208 + ba, 130, 34, Color(0.16, 0.06, 0.16, 0.62)], [74, 60, 60, 46, Color(0.30, 0.10, 0.34, 0.55)]])
	t.rayado(Vector2(0, 30 + ba * 0.6), Vector2(178, 206), 10, 74, 14, 0.14, 3.4, Color(Tinta.NEGRO, 0.75))
	t.contorno(cab, 7.4)
	for j in range(46):                             # pelo cortado al ras
		var u: float = j / 45.0
		var x: float = lerpf(-136.0, 136.0, u)
		t.pelo(Vector2(x, -170.0 - 26.0 * (1.0 - pow(absf(u * 2.0 - 1.0), 4.0)) + 9.0 * (j % 3)), -90.0 + 22.0 * (u * 2.0 - 1.0), 17.0 + 4.0 * sin(j * 3.0), 3.4, Color(0.13, 0.08, 0.09), 0.1)
	for s in [-1.0, 1.0]:
		t.linea([Vector2(s * 88, 42), Vector2(s * 134, 76), Vector2(s * 146, 128 + ba * 0.4), Vector2(s * 130, 180 + ba * 0.8)], 1.0, 6.0, 1.0)
	_boca(Vector2(0, 142), 106, {"mandibula": 60.0, "labio": 15.0, "esquinas": 24.0, "tuerce": 6.0, "arco": 12.0, "color": Color(0.70, 0.30, 0.34),
		"arriba": [[-0.72, 18, 22, 3, 0], [-0.50, 20, 27, -3, 0], [-0.27, 22, 30, 2, 0], [-0.03, 23, 31, 0, 0], [0.22, 22, 30, -2, 0], [0.46, 20, 27, 3, 4], [0.69, 18, 22, -3, 0]],
		"abajo": [[-0.60, 17, 21, 2, 0], [-0.38, 18, 24, -2, 0], [-0.15, 19, 25, 2, 4], [0.09, 19, 25, -2, 0], [0.33, 18, 24, 3, 0], [0.56, 17, 20, -3, 0]],
		"hilos": [[-0.20, -0.14, 58.0], [0.34, 0.30, 70.0]]})
	_sangre(Vector2(36, 166 + ba), 6, 26)          # se mordió el labio
	# ojo derecho: un aparato lo mantiene abierto. No puede dejar de mirar.
	_ojo(Vector2(74, -56), Vector2(58, 60), {"iris": Color(0.46, 0.60, 0.72), "r_iris": 0.27, "venas": 24, "sueno": -2.0, "abajo": -2.0, "bolsas": 4, "blanco": Color(0.96, 0.78, 0.66)}, 1)
	for s in [-1.0, 1.0]:
		var y: float = -56.0 + s * 60.0
		t.linea([Vector2(52, y - s * 7), Vector2(74, y - s * 13), Vector2(96, y - s * 7)], 6.0, 8.0, 6.0)
		t.linea([Vector2(52, y - s * 7), Vector2(74, y - s * 13), Vector2(96, y - s * 7)], 3.0, 4.6, 3.0, Color(0.86, 0.88, 0.92))
		for x in [54.0, 94.0]:
			t.linea([Vector2(x, y - s * 7), Vector2(74 + (x - 74) * 0.8, y + s * 26), Vector2(74 + (x - 74) * 0.4, y + s * 48)], 6.4, 6.4, 6.4)
			t.linea([Vector2(x, y - s * 7), Vector2(74 + (x - 74) * 0.8, y + s * 26), Vector2(74 + (x - 74) * 0.4, y + s * 48)], 3.2, 3.2, 3.2, Color(0.72, 0.74, 0.80))
		t.disco(Vector2(74, y + s * 49), 8.0, Tinta.NEGRO, 10)
		t.disco(Vector2(73, y + s * 49 - 1), 5.0, Color(0.78, 0.80, 0.86), 9)
	t.gota(Vector2(110, -6), 13, 44 + 14 * sin(q.t), Color(0.84, 0.93, 1.0, 0.72))
	# ojo izquierdo: la cámara, atornillada en el hueco
	var c := Vector2(-72, -56)
	t.mancha(c, Vector2(108, 102), Color(0.66, 0.08, 0.12, 0.75), 0.0, 0.5)
	var bo: PackedVector2Array = t.ovalo(c, Vector2(79, 76), 0.0, 26, 0.05)
	t.bulto(bo, c, Color(0.72, 0.16, 0.16), Color(0.60, 0.12, 0.14), Color(0.34, 0.03, 0.06))
	t.contorno(bo, 5.0)
	var zo: float = 1.0 + 0.05 * sin(q.t * 1.7)
	var me: PackedVector2Array = t.ovalo(c, Vector2(66, 64), 0.0, 28)
	t.bulto(me, c, Color(0.70, 0.73, 0.80), Color(0.40, 0.42, 0.48), Color(0.12, 0.12, 0.16))
	t.contorno(me, 5.4)
	for j in range(4):
		var a: float = PI / 4.0 + PI / 2.0 * j
		var to: Vector2 = c + Vector2.from_angle(a) * 68.0
		t.disco(to, 9.4, Tinta.NEGRO, 10)
		t.disco(to + Vector2(-1, -1), 6.4, Color(0.80, 0.82, 0.88), 10)
		t.trazo(PackedVector2Array([to + Vector2.from_angle(a + 0.6) * 5.0, to - Vector2.from_angle(a + 0.6) * 5.0]), 2.4, 2.4, 2.4)
		t.linea([to + Vector2.from_angle(a) * 8.0, to + Vector2.from_angle(a + 0.1) * 24.0, to + Vector2(4, 40)], 4.0, 3.4, 1.0, Color(TINTO, 0.9))
	for j in range(3):
		var ra: float = (50.0 - j * 11.0) * zo
		var an: PackedVector2Array = t.ovalo(c + q.mira * (2.0 + 3.0 * j), Vector2(ra, ra), 0.0, 24)
		t.bulto(an, c + q.mira * (2.0 + 3.0 * j), [Color(0.30, 0.32, 0.38), Color(0.14, 0.15, 0.20), Color(0.10, 0.16, 0.34)][j], [Color(0.14, 0.15, 0.19), Color(0.06, 0.07, 0.11), Color(0.05, 0.08, 0.22)][j], Color(0.02, 0.02, 0.05))
		t.contorno(an, 3.6)
	var le: Vector2 = c + q.mira * 10.0
	t.mancha(le + Vector2(6, 8), Vector2(20, 18), Color(0.52, 0.18, 0.72, 0.65))
	t.disco(le, 8.0 - 3.0 * q.abre, Color(0.0, 0.0, 0.01), 12)
	t.linea([le + Vector2(-20, 2), le + Vector2(-15, -14), le + Vector2(0, -21)], 1.0, 6.4, 1.0, Color(0.86, 0.94, 1.0, 0.85))
	var pr: float = 1.0 if fposmod(q.t * 1.1, 1.0) < 0.55 else 0.15
	t.mancha(c + Vector2(44, -46), Vector2(26, 26), Color(1.0, 0.08, 0.05, 0.65 * pr))
	t.disco(c + Vector2(44, -46), 7.6, Tinta.NEGRO, 10)
	t.disco(c + Vector2(44, -46), 5.0, Color(1.0, 0.16, 0.10).lerp(Color(0.30, 0.02, 0.02), 1.0 - pr), 10)
	t.costura([Vector2(-140, -96), Vector2(-150, -50), Vector2(-136, 0)], 5, 11.0)
	_hocico(Vector2(2, 40), Vector2(74, 50), {"pelos": 5, "moco": 26.0, "arrugas": 3, "color": Color(0.84, 0.46, 0.48)})
	# bigote de cepillo
	for j in range(30):
		var u2: float = j / 29.0 * 2.0 - 1.0
		t.pelo(Vector2(u2 * 58, 92 + 6 * absf(u2)), 90.0 - 24.0 * u2 + 7.0 * sin(j * 4.0), 27.0 + 5.0 * sin(j * 2.3), 5.4, Color(0.14, 0.08, 0.08) if j % 3 else Color(0.34, 0.24, 0.22), 0.1)
	for s in [-1.0, 1.0]:
		t.linea([Vector2(s * 18 + 2, -112 - 5 * q.ceja), Vector2(s * 9 + 2, -138), Vector2(s * 12 + 2, -160)], 1.0, 4.4, 1.0)
	t.linea([Vector2(26, -132 - 8 * q.ceja), Vector2(78, -152 - 8 * q.ceja), Vector2(130, -126 - 6 * q.ceja)], 6.0, 16.0, 5.0, Color(0.15, 0.08, 0.08), 6)
	_pustula(Vector2(130, 86 + ba * 0.4), 9)
	_sudor([Vector2(136, -100), Vector2(-20, -150), Vector2(144, 20)])

	t = frente                                      # el auricular y su cable enrulado
	t.disco(Vector2(150, -40), 15.0, Tinta.NEGRO, 14)
	t.disco(Vector2(148, -42), 11.0, Color(0.34, 0.34, 0.38), 14)
	t.disco(Vector2(145, -46), 4.0, Color(0.80, 0.82, 0.90), 9)
	var ca := PackedVector2Array()
	for j in range(56):
		var k: float = j / 55.0
		ca.append(Vector2(156 + 34 * sin(k * 2.6), -26 + 330 * k) + Vector2(cos(k * 75.0) * 9.0, sin(k * 75.0) * 7.0))
	t.trazo(ca, 7.0, 7.0, 7.0)
	t.trazo(ca, 3.6, 3.6, 3.6, Color(0.62, 0.60, 0.58))
	t.linea([Vector2(146, -26), Vector2(150, 40), Vector2(112, 92), Vector2(86, 104)], 7.0, 6.0, 5.0)
	t.linea([Vector2(146, -26), Vector2(150, 40), Vector2(112, 92), Vector2(86, 104)], 3.4, 3.0, 2.6, Color(0.50, 0.50, 0.54))
	t.disco(Vector2(84, 105), 9.0, Tinta.NEGRO, 12)

func _seguridad_cuerpo() -> void:
	_piel(Color(0.96, 0.80, 0.76), Color(0.74, 0.47, 0.48), Color(0.26, 0.12, 0.20))
	t = cuerpo
	_forma([Vector2(-280, 480), Vector2(-270, 352), Vector2(-204, 286), Vector2(-90, 250), Vector2(0, 256), Vector2(94, 250), Vector2(206, 284), Vector2(272, 350), Vector2(284, 480)], Color(0.17, 0.21, 0.34), Color(0.045, 0.06, 0.12), 6.0)
	for s in [-1.0, 1.0]:
		_forma([Vector2(s * 128, 268), Vector2(s * 206, 292), Vector2(s * 252, 336), Vector2(s * 226, 350), Vector2(s * 150, 312)], Color(0.30, 0.36, 0.54), Color(0.10, 0.13, 0.24), 4.6)          # charreteras
		t.disco(Vector2(s * 216, 324), 6.0, Color(0.92, 0.72, 0.28), 9)
		t.linea([Vector2(s * 212, 376), Vector2(s * 190, 412), Vector2(s * 198, 450)], 1.0, 5.0, 1.0, Color(Tinta.NEGRO, 0.8))
	_forma([Vector2(-104, 196), Vector2(104, 196), Vector2(112, 262), Vector2(0, 330), Vector2(-112, 262)], medio, oscuro, 5.0)
	for s in [-1.0, 1.0]:
		_forma([Vector2(s * 108, 236), Vector2(s * 128, 262), Vector2(s * 84, 346), Vector2(s * 12, 322), Vector2(s * 40, 290)], Color(0.86, 0.88, 0.92), Color(0.46, 0.50, 0.60), 5.0)
	_forma([Vector2(-15, 318), Vector2(17, 318), Vector2(22, 344), Vector2(34, 480), Vector2(-30, 480), Vector2(-20, 344)], Color(0.10, 0.09, 0.10), Color(0.03, 0.03, 0.04), 4.6)
	var pl := PackedVector2Array()                  # la placa
	for j in range(10):
		pl.append(Vector2(-128, 386) + Vector2.from_angle(-PI / 2.0 + TAU * j / 10.0) * (30.0 if j % 2 == 0 else 16.0))
	t.plano(pl, Color(1.0, 0.90, 0.55), Color(0.62, 0.40, 0.12))
	t.contorno(pl, 4.0)
	_sangre(Vector2(62, 300), 13, 46)

func _seguridad_mano() -> void:
	_piel(Color(0.96, 0.80, 0.76), Color(0.74, 0.47, 0.48), Color(0.26, 0.12, 0.20))
	t = mano
	_dedos({"gordo": 18.0, "largo": 60.0, "una": Color(0.74, 0.62, 0.52), "sucio": Color(0.45, 0.02, 0.03)})
	for j in range(4):                              # se come las uñas
		_sangre(Vector2([-52, -62, -58, -44][j], -56 + j * 38), 4)

# ---------------------------------------------------------------- Valentino Torres, jefe de mantenimiento
func _mantenimiento() -> void:
	_piel(Color(0.99, 0.78, 0.64), Color(0.82, 0.47, 0.36), Color(0.32, 0.11, 0.08))
	var ba: float = 72.0 * q.abre
	t = cabeza
	_oreja([Vector2(-118, -108), Vector2(-176, -150), Vector2(-244, -132), Vector2(-262, -72), Vector2(-222, -18), Vector2(-170, -10), Vector2(-126, -44)], [Vector2(-146, -96), Vector2(-190, -118), Vector2(-226, -100), Vector2(-226, -58), Vector2(-182, -38)])
	# la otra oreja se quemó: queda el muñón
	_llaga([Vector2(120, -96), Vector2(152, -112), Vector2(172, -88), Vector2(162, -66), Vector2(178, -44), Vector2(152, -26), Vector2(126, -40)], Vector2(146, -70))
	var cab: PackedVector2Array = _craneo([[0, -190, 0], [72, -184, 0], [120, -142, 0], [134, -72, 0], [142, 0, 0.05], [176, 60, 0.3], [188, 130, 0.7], [158, 200, 0.95], [82, 234, 1.0], [0, 242, 1.0],
		[-88, 238, 1.0], [-172, 204, 0.95], [-200, 132, 0.7], [-184, 58, 0.3], [-146, -4, 0.05], [-138, -74, 0], [-122, -142, 0], [-74, -184, 0]], 72.0, Vector2(0, 20))
	_manchas([[-128, 96, 74, 60, Color(0.90, 0.26, 0.14, 0.40)], [92, -40, 100, 120, Color(0.30, 0.03, 0.02, 0.62)], [120, 110, 90, 110, Color(0.34, 0.02, 0.02, 0.75)], [-90, 176 + ba, 70, 34, Color(0.08, 0.05, 0.04, 0.55), 0.3], [-86, -104, 60, 26, Color(0.06, 0.04, 0.03, 0.62)]])
	t.rayado(Vector2(0, 40 + ba * 0.6), Vector2(190, 198), 100, 172, 12, 0.12, 3.2, Color(Tinta.NEGRO, 0.65))
	t.contorno(cab, 7.4)
	t.linea([Vector2(-94, 34), Vector2(-142, 70), Vector2(-158, 122 + ba * 0.4), Vector2(-142, 178 + ba * 0.8)], 1.0, 6.4, 1.0)
	_boca(Vector2(-14, 128), 106, {"mandibula": 72.0, "labio": 17.0, "esquinas": 14.0, "tuerce": 10.0, "arco": 12.0,
		"arriba": [[-0.66, 20, 24, 5, 0], [-0.40, 23, 32, -4, 4], [0.14, 24, 34, 3, 0], [0.40, 23, 30, -3, 0], [0.64, 19, 25, 4, 2]],
		"abajo": [[-0.48, 20, 25, -5, 2], [0.02, 21, 28, 3, 0], [0.28, 20, 26, -4, 4], [0.52, 18, 21, 5, 0]],
		"hilos": [[-0.36, -0.40, 70.0], [0.20, 0.06, 62.0], [0.44, 0.40, 84.0]]})
	t.gota(Vector2(-104, 146 + ba * 0.5), 17, 40 + 70 * q.baba, BABA)
	# media cara en carne viva, con las muelas a la vista
	var ll: PackedVector2Array = _llaga([Vector2(92, 82), Vector2(132, 50), Vector2(168, 78), Vector2(180, 128 + ba * 0.5), Vector2(156, 178 + ba * 0.9), Vector2(112, 184 + ba * 0.9), Vector2(80, 158 + ba * 0.6), Vector2(100, 124 + ba * 0.3)], Vector2(130, 118 + ba * 0.45))
	for j in range(3):
		_diente(Vector2(106 + j * 21, 100 + j * 3), 92.0 + j * 3, 20, 26, [0, 4, 0][j])
		_diente(Vector2(106 + j * 20, 158 + ba * 0.86 - j * 2), -88.0 + j * 4, 19, 24, [4, 0, 2][j])
	for j in range(4):                              # hebras de músculo
		t.linea([Vector2(100 + j * 22, 78 - (j % 2) * 8), Vector2(96 + j * 24, 120 + ba * 0.4), Vector2(98 + j * 20, 176 + ba * 0.85)], 1.4, 5.0 - j * 0.6, 1.4, Color(0.94, 0.44, 0.36, 0.85), 4)
	t.trazo(ll.slice(2, 12), 0.8, 4.4, 0.8, Color(1, 0.86, 0.80, 0.70))
	for x in [[66, -128, 9], [108, -96, 12], [138, -34, 10], [58, -104, 6], [150, 20, 13], [118, 26, 8], [168, 176, 9], [92, 212, 11]]:          # ampollas
		var o := Vector2(x[0], x[1] + (ba if x[1] > 150 else 0.0))
		var am: PackedVector2Array = t.ovalo(o, Vector2(x[2], x[2] * 0.9), 0.0, 11, 0.08)
		t.bulto(am, o, Color(1.0, 0.92, 0.66, 0.95), Color(0.92, 0.50, 0.30), Color(0.52, 0.10, 0.08))
		t.contorno(am, 2.2, Color(0.24, 0.03, 0.03))
		t.disco(o + Vector2(-x[2] * 0.3, -x[2] * 0.35), x[2] * 0.22, Color(1, 1, 1, 0.9), 7)
	for x in [[40, -150, 34], [96, -128, 24], [148, -8, 30], [146, 40, 20]]:          # grietas de carbón
		t.linea([Vector2(x[0], x[1]), Vector2(x[0] + 9, x[1] + x[2] * 0.4), Vector2(x[0] - 2, x[1] + x[2] * 0.7), Vector2(x[0] + 7, x[1] + x[2])], 1.0, 5.0, 1.0, Color(0.05, 0.01, 0.01))
	_ojo(Vector2(-68, -50), Vector2(48, 42), {"iris": Color(0.36, 0.50, 0.66), "r_iris": 0.38, "venas": 11, "sueno": 0.30, "cae": -0.9, "bolsas": 4}, 0)
	# este se quedó sin párpados
	t.mancha(Vector2(72, -44), Vector2(84, 80), Color(0.50, 0.02, 0.02, 0.85), 0.0, 0.5)
	_ojo(Vector2(72, -44), Vector2(54, 55), {"iris": Color(0.36, 0.50, 0.66), "r_iris": 0.28, "venas": 22, "sueno": -2.0, "abajo": -2.0, "bolsas": 0, "blanco": Color(0.98, 0.80, 0.62)}, 1)
	t.contorno(t.ovalo(Vector2(72, -44), Vector2(58, 59), 0.0, 22, 0.05), 5.0, Color(0.62, 0.06, 0.06))
	_hocico(Vector2(0, 32), Vector2(78, 53), {"pelos": 3, "moco": 24.0, "arrugas": 4, "color": Color(0.88, 0.46, 0.38)})
	t.mancha(Vector2(44, 40), Vector2(40, 46), Color(0.16, 0.02, 0.01, 0.68), 0.2, 0.35)
	for s in [-1.0, 1.0]:                          # le sale vapor por la nariz
		_humo(Vector2(s * 40, 40), 150.0, Color(0.92, 0.90, 0.86, 0.34), 0.5, 4)
	t.linea([Vector2(-132, -112 - 6 * q.ceja), Vector2(-84, -126 - 5 * q.ceja), Vector2(-28, -100 + 8 * q.ceja)], 6.0, 18.0, 8.0, Color(0.22, 0.12, 0.08), 6)
	for j in range(12):                             # pelo chamuscado
		t.linea([Vector2(-110 + j * 20, -164 - 14 * sin(PI * j / 11.0)), Vector2(-116 + j * 21, -190 - 10 * (j % 3)), Vector2(-100 + j * 20 + 9 * sin(j * 3.0), -206 - 9 * (j % 2))], 3.6, 3.0, 0.6, Color(0.10, 0.05, 0.04), 3)
	_sudor([Vector2(-140, -60), Vector2(-60, -104), Vector2(-164, 30)])

	t = frente                                      # casco abollado, antiparras y la mugre
	_forma([Vector2(-140, -150), Vector2(-152, -218), Vector2(-116, -282), Vector2(-40, -314), Vector2(44, -312), Vector2(94, -276), Vector2(110, -286), Vector2(146, -230), Vector2(142, -150), Vector2(0, -132)], Color(1.0, 0.82, 0.20), Color(0.62, 0.36, 0.05), 7.0, 6)
	t.mancha(Vector2(-66, -254), Vector2(50, 26), Color(1, 1, 0.86, 0.72), -0.5)
	for s in [-26.0, 26.0]:
		t.linea([Vector2(s * 1.4, -148), Vector2(s * 1.2, -230), Vector2(s * 0.9, -308)], 3.0, 5.0, 2.0, Color(0.44, 0.24, 0.03, 0.9), 5)
	t.linea([Vector2(82, -270), Vector2(100, -238), Vector2(86, -206), Vector2(108, -182)], 1.0, 5.0, 1.0)
	_forma([Vector2(-150, -166), Vector2(0, -148), Vector2(150, -166), Vector2(178, -142), Vector2(0, -116), Vector2(-178, -142)], Color(0.94, 0.70, 0.14), Color(0.50, 0.27, 0.04), 6.0, 6)
	_manchas([[-112, -190, 30, 24, Color(0.05, 0.03, 0.02, 0.72)], [96, -160, 46, 18, Color(0.05, 0.03, 0.02, 0.72)], [40, -276, 26, 18, Color(0.05, 0.03, 0.02, 0.55)]])
	t.linea([Vector2(-150, -196), Vector2(0, -178), Vector2(150, -196)], 15.0, 15.0, 15.0, Color(0.13, 0.10, 0.10), 6)
	for s in [-1.0, 1.0]:
		var g := Vector2(s * 48, -196)
		var an: PackedVector2Array = t.ovalo(g, Vector2(42, 37), 0.12 * s, 22)
		t.bulto(an, g, Color(0.52, 0.48, 0.46), Color(0.30, 0.27, 0.26), Color(0.09, 0.07, 0.07))
		t.contorno(an, 5.4)
		var vi: PackedVector2Array = t.ovalo(g, Vector2(30, 26), 0.12 * s, 20)
		t.bulto(vi, g, Color(0.98, 0.62, 0.16), Color(0.62, 0.22, 0.05), Color(0.13, 0.04, 0.03))
		t.contorno(vi, 3.4)
		t.linea([g + Vector2(-20, 4), g + Vector2(-13, -13), g + Vector2(4, -19)], 1.0, 5.6, 1.0, Color(1, 0.96, 0.86, 0.85))
	t.linea([Vector2(38, -214), Vector2(52, -196), Vector2(44, -184), Vector2(62, -174)], 1.0, 2.8, 0.8, Color(1, 1, 1, 0.8))

func _mantenimiento_cuerpo() -> void:
	_piel(Color(0.99, 0.78, 0.64), Color(0.82, 0.47, 0.36), Color(0.32, 0.11, 0.08))
	t = cuerpo
	_forma([Vector2(-284, 480), Vector2(-272, 356), Vector2(-200, 286), Vector2(-92, 246), Vector2(0, 252), Vector2(96, 246), Vector2(204, 284), Vector2(276, 354), Vector2(290, 480)], Color(0.48, 0.50, 0.40), Color(0.15, 0.16, 0.13), 6.0)
	_forma([Vector2(-116, 188), Vector2(116, 188), Vector2(122, 258), Vector2(0, 322), Vector2(-122, 258)], medio, oscuro, 5.0)
	for s in [-1.0, 1.0]:                          # el mameluco naranja, con sus hebillas
		_forma([Vector2(s * 84, 268), Vector2(s * 128, 262), Vector2(s * 122, 372), Vector2(s * 78, 376)], Color(0.92, 0.46, 0.13), Color(0.46, 0.17, 0.05), 5.0)
		var he: PackedVector2Array = t.ovalo(Vector2(s * 100, 376), Vector2(24, 20), 0.0, 14)
		t.bulto(he, Vector2(s * 100, 376), Color(1, 0.96, 0.82), Color(0.66, 0.60, 0.48), Color(0.24, 0.20, 0.16))
		t.contorno(he, 4.4)
	_forma([Vector2(-126, 384), Vector2(0, 372), Vector2(128, 384), Vector2(150, 480), Vector2(-148, 480)], Color(0.88, 0.42, 0.12), Color(0.42, 0.15, 0.05), 5.0)
	_manchas([[-196, 380, 46, 40, Color(0.05, 0.04, 0.03, 0.8)], [180, 330, 36, 28, Color(0.05, 0.04, 0.03, 0.75)], [30, 430, 54, 26, Color(0.05, 0.04, 0.03, 0.8)], [-60, 410, 24, 20, Color(0.05, 0.04, 0.03, 0.7)]])

func _mantenimiento_mano() -> void:
	_piel(Color(0.99, 0.78, 0.64), Color(0.82, 0.47, 0.36), Color(0.32, 0.11, 0.08))
	t = mano
	_dedos({"gordo": 19.0, "largo": 62.0, "una": Color(0.46, 0.36, 0.26), "sucio": Color(0.04, 0.03, 0.02)})
	_manchas([[-46, -40, 26, 18, Color(0.05, 0.04, 0.03, 0.72)], [-10, 24, 30, 20, Color(0.05, 0.04, 0.03, 0.72)]])

# ---------------------------------------------------------------- Damián Quiroz, secretario
func _secretario() -> void:
	_piel(Color(0.99, 0.91, 0.72), Color(0.85, 0.68, 0.48), Color(0.40, 0.24, 0.16))
	var ba: float = 48.0 * q.abre
	t = cabeza
	# orejas enormes: escucha todo
	_oreja([Vector2(-98, -96), Vector2(-168, -186), Vector2(-256, -206), Vector2(-300, -132), Vector2(-286, -34), Vector2(-226, 34), Vector2(-160, 32), Vector2(-108, -18)], [Vector2(-128, -84), Vector2(-184, -148), Vector2(-250, -160), Vector2(-268, -106), Vector2(-248, -34), Vector2(-200, 0), Vector2(-146, -18)])
	_oreja([Vector2(98, -98), Vector2(170, -184), Vector2(258, -200), Vector2(300, -124), Vector2(284, -28), Vector2(224, 38), Vector2(160, 32), Vector2(108, -20)], [Vector2(128, -86), Vector2(186, -146), Vector2(252, -154), Vector2(268, -100), Vector2(246, -30), Vector2(200, 4), Vector2(146, -20)])
	for s in [-1.0, 1.0]:
		t.vena([Vector2(s * 146, -60), Vector2(s * 196, -86), Vector2(s * 246, -72)], 3.4, Color(0.46, 0.06, 0.12, 0.85))
		t.vena([Vector2(s * 150, -40), Vector2(s * 198, -40), Vector2(s * 236, -24)], 2.8, Color(0.46, 0.06, 0.12, 0.8))
	t.mancha(Vector2(-196, -58), Vector2(20, 18), Color(0.76, 0.56, 0.12, 0.85), 0.0, 0.5)          # cera
	t.gota(Vector2(-194, -48), 12, 40 + 8 * sin(q.t), Color(0.82, 0.62, 0.16, 0.92))
	var cab: PackedVector2Array = _craneo([[0, -210, 0], [62, -200, 0], [104, -156, 0], [116, -88, 0], [114, -20, 0], [142, 44, 0.1], [168, 100, 0.35], [146, 164, 0.75], [92, 208, 1.0], [38, 228, 1.0], [0, 230, 1.0],
		[-40, 228, 1.0], [-94, 208, 1.0], [-150, 164, 0.75], [-172, 98, 0.35], [-146, 42, 0.1], [-116, -22, 0], [-118, -88, 0], [-104, -156, 0], [-62, -200, 0]], 48.0, Vector2(0, 0))
	_manchas([[-120, 92, 58, 42, Color(0.95, 0.36, 0.26, 0.42)], [120, 92, 56, 42, Color(0.95, 0.36, 0.26, 0.42)], [-36, -84, 58, 40, Color(1, 1, 0.92, 0.72), -0.2], [-132, 60, 30, 18, Color(1, 1, 0.92, 0.65), -0.8], [70, 28, 20, 40, Color(1, 1, 0.92, 0.45)], [0, 206 + ba, 90, 22, Color(0.34, 0.16, 0.08, 0.55)]])
	_pecas(Vector2(126, 108 + ba * 0.3), Vector2(36, 40), 16, Color(0.62, 0.16, 0.10, 0.6))
	t.rayado(Vector2(0, 20 + ba * 0.5), Vector2(160, 212), 14, 72, 14, 0.13, 3.0, Color(Tinta.NEGRO, 0.68))
	t.contorno(cab, 7.0)
	for s in [-1.0, 1.0]:                          # la sonrisa le arruga toda la cara
		for j in range(3):
			var x: float = 132.0 + j * 13.0
			t.linea([Vector2(s * (x - 22), 34 + j * 3), Vector2(s * (x + 2), 66), Vector2(s * (x + 4), 104 + ba * 0.2), Vector2(s * (x - 12), 146 + ba * 0.6)], 0.8, 5.6 - j * 1.3, 0.8)
	var ar: Array = []
	var ab: Array = []
	for j in range(15):                             # demasiados dientes
		var u: float = -0.90 + 1.80 * j / 14.0
		ar.append([u, 16.0 - 5.0 * u * u, 25.0 - 9.0 * u * u + 3.0 * sin(j * 2.2), 9.0 * sin(j * 3.1), [0, 0, 1, 0, 4, 0, 0, 2, 0, 0, 1, 0, 3, 0, 0][j]])
	for j in range(13):
		var u: float = -0.82 + 1.64 * j / 12.0
		ab.append([u, 15.0 - 5.0 * u * u, 20.0 - 7.0 * u * u + 2.0 * sin(j * 1.7), 9.0 * sin(j * 2.3), [0, 1, 0, 0, 4, 0, 0, 0, 1, 0, 0, 2, 0][j]])
	_boca(Vector2(0, 118), 142, {"mandibula": 48.0, "labio": 9.0, "esquinas": -58.0, "arco": -10.0, "base": 34.0, "color": Color(0.78, 0.34, 0.32), "arriba": ar, "abajo": ab, "lengua": false, "hilos": [[-0.4, -0.36, 60.0], [0.5, 0.46, 70.0]]})
	# ojos de carnero, mirando para arriba
	_ojo(Vector2(-54, -46), Vector2(43, 50), {"iris": Color(0.50, 0.38, 0.16), "r_iris": 0.40, "venas": 12, "sueno": 0.12, "abajo": 0.34, "bolsas": 3, "pestanas": 3}, 0)
	_ojo(Vector2(56, -42), Vector2(38, 44), {"iris": Color(0.50, 0.38, 0.16), "r_iris": 0.42, "venas": 12, "sueno": 0.20 + 0.35 * q.tic, "abajo": 0.38, "bolsas": 3, "pestanas": 3, "cae": 0.5}, 1)
	_hocico(Vector2(2, 44), Vector2(62, 42), {"pelos": 4, "arrugas": 5, "moco": 18.0, "color": Color(0.90, 0.56, 0.46)})
	t.mancha(Vector2(2, 38), Vector2(54, 34), Color(0.24, 0.11, 0.04, 0.80), 0.0, 0.5)          # la nariz marrón de tanto chupar medias
	_cejas(-116 - 9.0 * q.ceja, -13.0, 58.0, 13.0, Color(0.13, 0.08, 0.07), 24.0)
	t.verruga(Vector2(-88, 8), 9, claro, Color(0.80, 0.50, 0.34), oscuro, 3)
	_pustula(Vector2(84, 192 + ba), 9, 15.0)
	_pustula(Vector2(-108, 18), 6)
	_pustula(Vector2(18, -104), 7)
	_lengua(Vector2(30, 146 + ba * 0.55), 132 + 26 * sin(q.t * 1.1), 25, -0.9, {"sucia": Color(0.06, 0.03, 0.02)})          # con el betún de los zapatos del gerente
	_sudor([Vector2(-96, -92), Vector2(98, -76), Vector2(-20, -112), Vector2(112, -10), Vector2(-126, 20)])

	t = frente                                      # pelo engominado con raya al medio
	for s in [-1.0, 1.0]:
		_forma([Vector2(s * 1, -218), Vector2(s * 54, -222), Vector2(s * 104, -186), Vector2(s * 124, -124), Vector2(s * 120, -72), Vector2(s * 104, -98), Vector2(s * 86, -134), Vector2(s * 44, -168), Vector2(s * 3, -184)], Color(0.19, 0.13, 0.13), Color(0.05, 0.03, 0.035), 5.6)
		for j in range(5):
			t.linea([Vector2(s * 5, -212 + j * 6), Vector2(s * (52 - j * 4), -206 + j * 8), Vector2(s * (94 - j * 3), -166 + j * 9), Vector2(s * (112 - j * 2), -112 + j * 6)], 0.6, 2.8, 0.6, Color(0.62, 0.58, 0.64, 0.62), 5)
		t.linea([Vector2(s * 116, -84), Vector2(s * 126, -60), Vector2(s * 118, -44)], 5.0, 4.0, 0.6)
	# papelitos pegados en la cara
	for x in [[Vector2(18, -168), 0.10, Color(1.0, 0.90, 0.36), "SI"], [Vector2(-148, 78), -0.22, Color(1.0, 0.62, 0.74), "SI SI"], [Vector2(116, 150), 0.26, Color(0.62, 0.90, 0.60), "214"]]:
		var o: Vector2 = x[0] + (Vector2(0, ba * 0.5) if x[0].y > 60.0 else Vector2.ZERO)
		var g: float = x[1] + 0.05 * sin(q.t * 2.1 + x[0].x)
		var e: PackedVector2Array = []
		for v in [Vector2(-31, -28), Vector2(31, -30), Vector2(33, 24), Vector2(22, 36), Vector2(-30, 32)]:
			e.append(o + v.rotated(g))
		t.mancha(o + Vector2(6, 12), Vector2(44, 38), Color(0.05, 0.01, 0.01, 0.42))
		var pa := PackedVector2Array()
		for v in e:
			pa.append(t.mueve(v))
		t.plano(pa, Color(x[2]).lightened(0.18), Color(x[2]).darkened(0.18))
		t.contorno(pa, 3.4)
		t.trazo(PackedVector2Array([e[2], o + Vector2(20, 22).rotated(g), e[3]]), 2.4, 2.4, 2.4)
		var al: float = 24.0 if x[3].length() < 4 else 18.0
		_letras(x[3], o + Vector2(-0.5 * _ancho(x[3], al), -al * 0.55).rotated(g), al, Color(0.10, 0.08, 0.30), 3.4, g)
	# la lapicera en la oreja
	t.linea([Vector2(-206, -118), Vector2(-86, -96)], 15.0, 15.0, 13.0)
	t.linea([Vector2(-204, -118), Vector2(-90, -97)], 9.5, 9.5, 8.0, Color(0.20, 0.36, 0.84))
	t.linea([Vector2(-198, -122), Vector2(-120, -108)], 1.0, 3.0, 1.0, Color(0.82, 0.90, 1.0, 0.85))
	t.linea([Vector2(-88, -96), Vector2(-74, -93)], 7.0, 4.0, 1.0, Color(0.86, 0.70, 0.30))

func _secretario_cuerpo() -> void:
	_piel(Color(0.99, 0.91, 0.72), Color(0.85, 0.68, 0.48), Color(0.40, 0.24, 0.16))
	t = cuerpo
	_forma([Vector2(-222, 480), Vector2(-212, 372), Vector2(-150, 312), Vector2(-60, 280), Vector2(60, 280), Vector2(152, 312), Vector2(214, 374), Vector2(226, 480)], Color(0.45, 0.35, 0.44), Color(0.17, 0.12, 0.18), 6.0)
	_forma([Vector2(-62, 186), Vector2(62, 186), Vector2(58, 258), Vector2(64, 300), Vector2(-64, 300), Vector2(-58, 258)], medio, oscuro, 5.0)
	t.mancha(Vector2(0, 262), Vector2(62, 22), Color(0.62, 0.08, 0.16, 0.62))          # el cuello lo ahorca
	for j in range(3):
		t.linea([Vector2(-52, 214 + j * 15), Vector2(0, 224 + j * 15), Vector2(52, 213 + j * 15)], 0.8, 4.0, 0.8)
	_forma([Vector2(-70, 270), Vector2(0, 282), Vector2(70, 270), Vector2(74, 306), Vector2(0, 322), Vector2(-74, 306)], Color(0.99, 0.97, 0.90), Color(0.70, 0.66, 0.62), 5.0)
	_forma([Vector2(-60, 318), Vector2(0, 326), Vector2(60, 318), Vector2(40, 480), Vector2(-40, 480)], Color(0.96, 0.93, 0.86), Color(0.68, 0.62, 0.60), 4.0)
	_forma([Vector2(-13, 316), Vector2(13, 316), Vector2(9, 340), Vector2(18, 480), Vector2(-16, 480), Vector2(-9, 340)], Color(0.26, 0.42, 0.32), Color(0.08, 0.16, 0.12), 4.4)
	for j in range(3):                              # lapiceras en el bolsillo, una reventada
		var x: float = 104.0 + j * 17.0
		t.linea([Vector2(x, 372), Vector2(x + 2, 424)], 12.0, 12.0, 12.0)
		t.linea([Vector2(x, 372), Vector2(x + 2, 424)], 7.0, 7.0, 7.0, [Color(0.86, 0.16, 0.14), Color(0.20, 0.34, 0.80), Color(0.92, 0.90, 0.84)][j])
	_forma([Vector2(88, 402), Vector2(154, 398), Vector2(158, 480), Vector2(92, 480)], Color(0.40, 0.30, 0.40), Color(0.17, 0.12, 0.18), 4.4, 3)
	t.mancha(Vector2(124, 438), Vector2(38, 42), Color(0.05, 0.07, 0.32, 0.85), 0.0, 0.4)

func _secretario_mano() -> void:
	_piel(Color(0.99, 0.91, 0.72), Color(0.85, 0.68, 0.48), Color(0.40, 0.24, 0.16))
	t = mano
	_dedos({"gordo": 12.5, "largo": 66.0, "una": Color(0.90, 0.80, 0.62), "sucio": Color(0.05, 0.07, 0.32)})
	t.mancha(Vector2(-60, 0), Vector2(15, 12), Color(0.05, 0.07, 0.32, 0.8))

# ---------------------------------------------------------------- Javier Simpape, el operario 47
func _operario() -> void:
	_piel(Color(1.0, 0.82, 0.74), Color(0.90, 0.58, 0.52), Color(0.40, 0.17, 0.20))
	var ba: float = 58.0 * q.abre
	t = cabeza
	_oreja([Vector2(-104, -122), Vector2(-150, -176), Vector2(-216, -164), Vector2(-252, -92), Vector2(-250, -12), Vector2(-218, 28), Vector2(-178, -14), Vector2(-120, -58)], [Vector2(-132, -112), Vector2(-164, -146), Vector2(-206, -134), Vector2(-226, -80), Vector2(-222, -22), Vector2(-182, -44), Vector2(-138, -76)])
	_oreja([Vector2(104, -124), Vector2(152, -174), Vector2(216, -158), Vector2(250, -88), Vector2(246, -6), Vector2(212, 34), Vector2(176, -10), Vector2(120, -60)], [Vector2(132, -112), Vector2(166, -144), Vector2(206, -128), Vector2(224, -74), Vector2(218, -16), Vector2(180, -40), Vector2(138, -76)])
	# la caravana con el número
	var ta: float = 0.16 + 0.10 * sin(q.t * 1.9)
	var e: PackedVector2Array = []
	for v in [Vector2(-15, -6), Vector2(15, -6), Vector2(33, 26), Vector2(33, 78), Vector2(-33, 78), Vector2(-33, 26)]:
		e.append(t.mueve(Vector2(-214, -34) + v.rotated(ta)))
	t.plano(e, Color(1.0, 0.84, 0.24), Color(0.80, 0.52, 0.08))
	t.contorno(e, 5.0)
	t.disco(Vector2(-214, -28), 5.4, Tinta.NEGRO, 9)
	_letras("47", Vector2(-214, -34) + Vector2(-0.5 * _ancho("47", 34), 30).rotated(ta), 34, Color(0.08, 0.04, 0.03), 5.6, ta)
	_sangre(Vector2(-214, -42), 8)
	var cab: PackedVector2Array = _craneo([[0, -200, 0], [72, -192, 0], [116, -148, 0], [130, -80, 0], [138, -8, 0.05], [164, 58, 0.3], [170, 122, 0.65], [138, 186, 0.95], [72, 220, 1.0], [0, 228, 1.0],
		[-74, 220, 1.0], [-142, 186, 0.95], [-174, 120, 0.65], [-166, 56, 0.3], [-140, -10, 0.05], [-132, -80, 0], [-116, -148, 0], [-72, -192, 0]], 58.0, Vector2(0, 10))
	# está hecho de pedazos de otros
	_parche([Vector2(-112, -140), Vector2(-60, -184), Vector2(4, -176), Vector2(-6, -124), Vector2(-52, -112), Vector2(-104, -100)], Vector2(-56, -140), Color(0.92, 0.88, 0.80), Color(0.72, 0.64, 0.58), Color(0.38, 0.28, 0.30))
	_parche([Vector2(96, 44), Vector2(148, 66 + ba * 0.2), Vector2(154, 122 + ba * 0.6), Vector2(122, 168 + ba * 0.9), Vector2(82, 140 + ba * 0.6), Vector2(88, 88 + ba * 0.2)], Vector2(118, 106 + ba * 0.5), Color(0.62, 0.40, 0.34), Color(0.42, 0.23, 0.20), Color(0.18, 0.07, 0.08))
	_parche([Vector2(-120, 142 + ba * 0.7), Vector2(-84, 156 + ba * 0.9), Vector2(-54, 196 + ba), Vector2(-98, 200 + ba), Vector2(-138, 172 + ba * 0.9)], Vector2(-98, 172 + ba * 0.9), Color(0.96, 0.94, 0.72), Color(0.76, 0.72, 0.46), Color(0.40, 0.32, 0.16))
	_manchas([[-128, 82, 54, 44, Color(0.95, 0.24, 0.24, 0.38)], [0, 196 + ba, 110, 24, Color(0.24, 0.05, 0.10, 0.5)], [72, -140, 40, 24, Color(1, 0.94, 0.88, 0.45)]])
	_pecas(Vector2(-126, 84 + ba * 0.3), Vector2(40, 40), 14, Color(0.50, 0.12, 0.12, 0.55))
	t.rayado(Vector2(0, 30 + ba * 0.6), Vector2(166, 196), 16, 74, 13, 0.13, 3.2, Color(Tinta.NEGRO, 0.7))
	t.contorno(cab, 7.0)
	for s in [-1.0, 1.0]:
		t.linea([Vector2(s * 80, 40), Vector2(s * 112, 66), Vector2(s * 122, 104 + ba * 0.4), Vector2(s * 112, 146 + ba * 0.8)], 1.0, 5.2, 1.0)
	_boca(Vector2(-2, 136), 92, {"mandibula": 58.0, "labio": 18.0, "esquinas": 30.0, "tuerce": 5.0, "arco": 15.0, "color": Color(0.84, 0.42, 0.42),
		"arriba": [[-0.52, 19, 22, 5, 0], [-0.24, 25, 32, -3, 0], [0.08, 26, 34, 3, 0], [0.55, 18, 21, -5, 4]],
		"abajo": [[-0.40, 18, 20, -4, 0], [-0.12, 19, 23, 3, 0], [0.16, 19, 24, -2, 2], [0.44, 17, 19, 4, 0]],
		"hilos": [[-0.22, -0.16, 62.0], [0.14, 0.18, 74.0]]})
	t.gota(Vector2(-76, 164 + ba * 0.5), 12, 26 + 46 * q.baba, BABA)
	# ojos enormes, siempre a punto de llorar
	_ojo(Vector2(-68, -44), Vector2(57, 61), {"iris": Color(0.44, 0.27, 0.14), "r_iris": 0.52, "pupila": 0.60, "venas": 12, "sueno": 0.13, "abajo": 0.16, "cae": -0.9, "bolsas": 4, "blanco": Color(0.99, 0.88, 0.80)}, 0)
	_ojo(Vector2(70, -40), Vector2(50, 54), {"iris": Color(0.40, 0.56, 0.72), "r_iris": 0.50, "pupila": 0.58, "venas": 12, "sueno": 0.17, "abajo": 0.18, "cae": 0.9, "bolsas": 4, "blanco": Color(0.99, 0.86, 0.72)}, 1)
	t.costura([Vector2(124, -90), Vector2(132, -46), Vector2(112, 12)], 6, 12.0)          # el ojo derecho tampoco era suyo
	for s in [-1.0, 1.0]:
		var x: float = s * 68.0
		var ag: float = 0.5 + 0.5 * sin(q.t * 1.2 + s)
		t.banda(PackedVector2Array([Vector2(x - 36, 2), Vector2(x - 12, 13), Vector2(x + 14, 13), Vector2(x + 36, 2)]), PackedVector2Array([Vector2(x - 34, 10 + 5 * ag), Vector2(x - 12, 22 + 5 * ag), Vector2(x + 14, 22 + 5 * ag), Vector2(x + 34, 10 + 5 * ag)]), Color(0.86, 0.95, 1.0, 0.80), Color(0.70, 0.86, 0.98, 0.45))
		var k: float = fposmod(q.t * 0.28 + 0.5 * maxf(0.0, s), 1.0)
		t.gota(Vector2(x + s * 20, 14 + 150 * k * k), 15, 36, Color(0.78, 0.90, 1.0, 0.85 * minf(1.0, 4.0 * (1.0 - k))))
		t.linea([Vector2(x + s * 20, 16), Vector2(x + s * 26, 62), Vector2(x + s * 24, 24 + 140 * k * k)], 6.0, 5.0, 4.0, Color(0.84, 0.94, 1.0, 0.45), 4)
	_hocico(Vector2(0, 38), Vector2(72, 49), {"pelos": 4, "arrugas": 3, "moco": 44.0, "color": Color(0.94, 0.56, 0.54)})
	for s in [-1.0, 1.0]:
		t.linea([Vector2(s * 122, -96 + 3 * q.ceja), Vector2(s * 76, -120 - 4 * q.ceja), Vector2(s * 26, -138 - 9 * q.ceja)], 4.0, 13.0, 6.0, Color(0.30, 0.13, 0.12), 6)
	_letras("47", Vector2(30, -186), 34, Color(0.30, 0.03, 0.03), 7.4, 0.10)          # marcado a fuego
	_letras("47", Vector2(30, -186), 34, Color(0.80, 0.26, 0.18), 3.2, 0.10)
	t.verruga(Vector2(-140, 34), 8, claro, medio, oscuro, 2)
	_sudor([Vector2(108, -112), Vector2(-122, -70)])

func _operario_cuerpo() -> void:
	_piel(Color(1.0, 0.82, 0.74), Color(0.90, 0.58, 0.52), Color(0.40, 0.17, 0.20))
	t = cuerpo
	_forma([Vector2(-256, 480), Vector2(-246, 366), Vector2(-182, 296), Vector2(-84, 256), Vector2(0, 262), Vector2(86, 256), Vector2(186, 296), Vector2(250, 366), Vector2(262, 480)], Color(0.50, 0.55, 0.60), Color(0.18, 0.20, 0.25), 6.0)
	_forma([Vector2(-94, 190), Vector2(94, 190), Vector2(98, 262), Vector2(0, 312), Vector2(-98, 262)], medio, oscuro, 5.0)
	t.costura([Vector2(-92, 244), Vector2(-40, 270), Vector2(30, 272), Vector2(94, 240)], 11, 18.0)          # la cabeza, cosida al cuello
	for s in [-1.0, 1.0]:
		_forma([Vector2(s * 78, 268), Vector2(s * 112, 262), Vector2(s * 130, 352), Vector2(s * 104, 360)], Color(0.92, 0.88, 0.80), Color(0.56, 0.50, 0.46), 4.6)
	_forma([Vector2(-138, 350), Vector2(0, 340), Vector2(140, 350), Vector2(168, 480), Vector2(-166, 480)], Color(0.95, 0.91, 0.84), Color(0.62, 0.55, 0.50), 5.4)
	_letras("47", Vector2(-44, 366), 62, Color(0.10, 0.04, 0.05), 11.0)
	_letras("47", Vector2(-44, 366), 62, Color(0.66, 0.05, 0.06), 6.0)
	_sangre(Vector2(-106, 408), 20, 60)
	_sangre(Vector2(98, 380), 13, 50)
	_manchas([[70, 440, 46, 24, Color(0.50, 0.04, 0.04, 0.6)], [-190, 380, 34, 44, Color(0.12, 0.10, 0.12, 0.5)]])

func _operario_mano() -> void:
	_piel(Color(1.0, 0.82, 0.74), Color(0.90, 0.58, 0.52), Color(0.40, 0.17, 0.20))
	t = mano
	_dedos({"gordo": 17.0, "largo": 60.0, "una": Color(0.88, 0.76, 0.60), "sucio": Color(0.42, 0.02, 0.02)})
	t.costura([Vector2(-20, -74), Vector2(-24, -58), Vector2(-20, -44)], 3, 9.0)

# ---------------------------------------------------------------- Kimey Pinto, en todas sus notas: se escribe el nombre encima para no olvidarlo, y lee tirando de los hilos de la boca cosida
func _escritor() -> void:
	_piel(Color(1.0, 1.0, 0.98), Color(0.82, 0.83, 0.84), Color(0.34, 0.33, 0.42))
	var ba: float = 26.0 * q.abre
	var tinta_n := Color(0.02, 0.02, 0.06)
	t = cabeza
	_oreja_h(Vector2(-112, -28), -1.0, 0.90)
	_oreja_h(Vector2(112, -30), 1.0, 0.90)
	var cab: PackedVector2Array = _craneo([[0, -214, 0], [70, -206, 0], [112, -164, 0], [120, -96, 0], [112, -36, 0], [122, 14, 0], [110, 68, 0.15], [96, 124, 0.5], [82, 176, 0.9], [46, 220, 1.0], [0, 236, 1.0],
		[-48, 220, 1.0], [-86, 176, 0.9], [-100, 122, 0.5], [-112, 66, 0.15], [-124, 12, 0], [-114, -38, 0], [-120, -98, 0], [-112, -164, 0], [-70, -206, 0]], 26.0, Vector2(0, -10))
	_manchas([[-86, 88, 30, 56, Color(0.16, 0.16, 0.30, 0.62), 0.2], [86, 90, 30, 56, Color(0.16, 0.16, 0.30, 0.62), -0.2], [0, -34, 116, 66, Color(0.12, 0.10, 0.26, 0.52)], [-30, -150, 50, 26, Color(1, 1, 1, 0.6)], [0, 212 + ba, 60, 18, Color(0.10, 0.10, 0.22, 0.6)]])
	t.rayado(Vector2(0, 10 + ba * 0.5), Vector2(114, 220), 16, 74, 13, 0.18, 3.0, Color(Tinta.NEGRO, 0.7))
	t.contorno(cab, 7.0)
	for x in [[[-112, -66], [-88, -84], [-92, -112], [-66, -132]], [[-104, 40], [-78, 62], [-82, 96], [-60, 120]], [[110, -60], [88, -84], [94, -110], [70, -136]], [[106, 44], [80, 66], [84, 104], [58, 128]], [[-20, -206], [-14, -176], [-28, -150], [-12, -126]]]:          # tinta en las venas
		var k: PackedVector2Array = []
		for v in x:
			k.append(Vector2(v[0], v[1]))
		t.vena(k, 5.4 + 1.6 * sin(q.t * 3.0), Color(0.03, 0.03, 0.12, 0.92))
	for s in [-1.0, 1.0]:
		t.linea([Vector2(s * 100, 30), Vector2(s * 74, 58), Vector2(s * 66, 108), Vector2(s * 72, 146 + ba)], 3.0, 4.8, 0.8)
	# la boca cosida: tira de los hilos y le chorrea tinta
	var b := Vector2(0, 142)
	var om: Dictionary = {"mandibula": 26.0, "labio": 13.0, "esquinas": 12.0, "arco": 6.0, "color": Color(0.42, 0.40, 0.50), "lengua": false, "negra": true}
	t.mancha(b + Vector2(0, 10), Vector2(96, 44), Color(tinta_n, 0.75), 0.0, 0.35)
	_boca(b, 82, om)
	for j in range(9):
		var u: float = -0.84 + 1.68 * j / 8.0
		var a: Vector2 = _labio(b, 82, u, true, om, ba) + Vector2(5.0 * sin(j * 2.0), -15)
		var c: Vector2 = _labio(b, 82, u, false, om, ba) + Vector2(6.0 * sin(j * 3.1), 19)
		for v in [a, c]:
			t.disco(v, 6.0, Color(0.46, 0.05, 0.10), 9)
			t.disco(v, 3.2, tinta_n, 8)
		t.linea([a, a.lerp(c, 0.5) + Vector2(3.0 * sin(j * 1.3), 0), c], 4.6, 3.6, 4.6)
		if j < 8:                                  # la puntada cruza hasta la siguiente
			t.linea([c, _labio(b, 82, u + 0.21, true, om, ba) + Vector2(5.0 * sin((j + 1) * 2.0), -15)], 2.6, 2.2, 2.6)
	for x in [[-46, 14, 60], [8, 18, 96], [42, 10, 44], [60, 8, 30]]:
		t.gota(b + Vector2(x[0], 8 + ba * 0.9), x[1], x[2] * (0.75 + 0.35 * q.baba + 0.10 * sin(q.t * 1.4 + x[0])), Color(tinta_n, 0.95))
	for s in [-1.0, 1.0]:                          # ojos negros, llorando tinta
		var c2 := Vector2(s * 56, -36)
		_ojo(c2, Vector2(46, 44), {"iris": Color(0.90, 0.90, 0.96), "r_iris": 0.20, "pupila": 0.45, "venas": 0, "sueno": 0.06, "abajo": 0.04, "bolsas": 5, "blanco": Color(0.04, 0.04, 0.09), "brillo": Color(0.20, 0.21, 0.34), "borde": Color(0.22, 0.20, 0.38)}, 0 if s < 0.0 else 1)
		for x in [[-22, 9, 74], [4, 14, 130], [25, 8, 60]]:
			t.linea([c2 + Vector2(x[0], 34), c2 + Vector2(x[0] + 5 * s, 34 + x[2] * 0.5), c2 + Vector2(x[0] + 2 * s, 34 + x[2])], x[1] * 0.8, x[1] * 0.62, x[1] * 0.5, Color(tinta_n, 0.94), 4)
			t.gota(c2 + Vector2(x[0] + 2 * s, 30 + x[2] * (0.92 + 0.10 * sin(q.t * 1.1 + x[0]))), x[1], x[1] * 2.2, tinta_n)
	_nariz(Vector2(0, 38), Vector2(30, 56), {"pelos": 0, "color": Color(0.40, 0.40, 0.56)})
	t.gota(Vector2(13, 86), 10, 40 + 8 * sin(q.t), Color(tinta_n, 0.95))
	_cejas(-96 - 5.0 * q.ceja, -9.0, 62.0, 9.0, Color(0.04, 0.03, 0.05), 24.0)
	_letras("SOY KP", Vector2(-50, -166), 22, Color(tinta_n, 0.9), 3.4, -0.04)
	_letras("SOY KP", Vector2(-34, -136), 18, Color(tinta_n, 0.75), 2.8, 0.05)
	# una pluma clavada en la mejilla
	_llaga([Vector2(66, 84), Vector2(82, 78), Vector2(90, 92), Vector2(78, 104), Vector2(64, 98)], Vector2(77, 91))
	t.gota(Vector2(76, 96), 10, 44, Color(0.40, 0.02, 0.06, 0.95))

	t = frente
	t.linea([Vector2(76, 92), Vector2(130, 30), Vector2(206, -70), Vector2(244, -150)], 5.0, 7.0, 3.0, Tinta.NEGRO, 7)
	t.linea([Vector2(76, 92), Vector2(130, 30), Vector2(206, -70), Vector2(244, -150)], 2.0, 3.4, 1.0, Color(0.96, 0.92, 0.82), 7)
	_forma([Vector2(130, 34), Vector2(140, -34), Vector2(186, -104), Vector2(248, -166), Vector2(250, -112), Vector2(222, -48), Vector2(176, 14)], Color(0.96, 0.94, 0.90, 0.95), Color(0.54, 0.52, 0.58, 0.95), 4.6)
	for j in range(8):
		var o: Vector2 = Vector2(140, 18).lerp(Vector2(240, -142), j / 7.0)
		t.linea([o, o + Vector2(16, -26)], 0.8, 2.6, 0.6, Color(Tinta.NEGRO, 0.75), 3)
		t.linea([o, o + Vector2(26, 4)], 0.8, 2.6, 0.6, Color(Tinta.NEGRO, 0.75), 3)
	for s in [-1.0, 1.0]:                          # lentes redondos y chicos, uno trizado
		var c3 := Vector2(s * 56, -34)
		t.mancha(c3, Vector2(48, 46), Color(0.80, 0.88, 1.0, 0.20), 0.0, 0.8)
		t.linea([c3 + Vector2(-32, -6), c3 + Vector2(-24, -25), c3 + Vector2(-6, -35)], 1.0, 7.0, 1.0, Color(1, 1, 1, 0.7))
		t.contorno(t.ovalo(c3, Vector2(50, 48), 0.0, 26), 8.0)
		t.contorno(t.ovalo(c3, Vector2(50, 48), 0.0, 26), 3.8, Color(0.60, 0.58, 0.64))
		t.linea([Vector2(s * 104, -40), Vector2(s * 122, -48)], 6.0, 6.0, 6.0)
	for v in [Vector2(94, -66), Vector2(84, 2), Vector2(34, -72), Vector2(20, -20)]:
		t.linea([Vector2(62, -40), Vector2(62, -40).lerp(v, 0.5) + Vector2(4, -4), v], 2.4, 2.0, 1.0, Color(1, 1, 1, 0.9), 2)
	t.linea([Vector2(-9, -40), Vector2(0, -48), Vector2(9, -40)], 7.0, 7.0, 7.0)
	# pelo negro peinado para atrás
	_forma([Vector2(-122, -86), Vector2(-132, -156), Vector2(-92, -222), Vector2(-20, -244), Vector2(58, -238), Vector2(118, -198), Vector2(134, -132), Vector2(122, -84), Vector2(104, -142), Vector2(52, -184), Vector2(8, -196), Vector2(-50, -186), Vector2(-104, -140)], Color(0.17, 0.16, 0.22), Color(0.03, 0.03, 0.05), 6.0, 6)
	for j in range(8):
		var x: float = -92.0 + j * 26.0
		t.linea([Vector2(x * 0.92, -168 + 0.004 * x * x), Vector2(x * 0.98 + 6, -204 + 0.003 * x * x), Vector2(x * 0.86 + 16, -232 + 0.004 * x * x)], 0.6, 3.0, 0.6, Color(0.60, 0.62, 0.78, 0.62), 5)
	for j in range(3):
		t.linea([Vector2(-26 + j * 16, -190), Vector2(-40 + j * 20, -160), Vector2(-34 + j * 22, -126 + j * 6)], 4.0, 3.0, 0.6)

func _escritor_cuerpo() -> void:
	_piel(Color(1.0, 1.0, 0.98), Color(0.82, 0.83, 0.84), Color(0.34, 0.33, 0.42))
	var tinta_n := Color(0.02, 0.02, 0.06)
	t = cuerpo
	_forma([Vector2(-244, 480), Vector2(-234, 366), Vector2(-164, 300), Vector2(-66, 264), Vector2(66, 264), Vector2(168, 300), Vector2(238, 368), Vector2(248, 480)], Color(0.46, 0.33, 0.22), Color(0.16, 0.10, 0.07), 6.0)
	_forma([Vector2(-46, 184), Vector2(46, 184), Vector2(44, 256), Vector2(62, 330), Vector2(0, 420), Vector2(-62, 330), Vector2(-44, 256)], medio, oscuro, 5.0)
	for s in [-1.0, 1.0]:                          # el cuello del abrigo, levantado
		_forma([Vector2(s * 62, 330), Vector2(s * 68, 222), Vector2(s * 112, 190), Vector2(s * 154, 238), Vector2(s * 138, 336), Vector2(s * 54, 480), Vector2(s * 16, 470)], Color(0.56, 0.40, 0.27), Color(0.20, 0.13, 0.09), 5.6)
		t.linea([Vector2(s * 76, 330), Vector2(s * 82, 240), Vector2(s * 112, 208)], 1.0, 4.0, 1.0, Color(Tinta.NEGRO, 0.7))
	# palabras escritas en la piel, una y otra vez
	for j in range(5):
		_letras("SOY KP", Vector2(-34 + (j % 2) * 8, 272 + j * 24), 15, Color(tinta_n, 0.85), 2.4, 0.05 * sin(j * 2.0))
	t.vena([Vector2(-30, 214), Vector2(-22, 250), Vector2(-34, 290)], 5.0, Color(0.05, 0.05, 0.16, 0.85))
	t.vena([Vector2(32, 210), Vector2(24, 246), Vector2(38, 286)], 5.0, Color(0.05, 0.05, 0.16, 0.85))

func _escritor_mano() -> void:
	_piel(Color(1.0, 1.0, 0.98), Color(0.82, 0.83, 0.84), Color(0.34, 0.33, 0.42))
	var tinta_n := Color(0.02, 0.02, 0.06)
	t = mano
	_dedos({"gordo": 11.0, "largo": 74.0, "una": Color(0.10, 0.10, 0.16), "sucio": tinta_n})
	_manchas([[-56, -40, 24, 13, Color(tinta_n, 0.85)], [-62, 2, 24, 13, Color(tinta_n, 0.85)], [-20, 20, 18, 14, Color(tinta_n, 0.7)]])

# ---------------------------------------------------------------- Gaspar Kerrol, el líder
func _rebelde() -> void:
	_piel(Color(0.98, 0.76, 0.58), Color(0.78, 0.48, 0.34), Color(0.32, 0.14, 0.11))
	var ba: float = 78.0 * q.abre
	t = cabeza
	_oreja_h(Vector2(-124, -34), -1.0, 1.0)
	_oreja_h(Vector2(124, -30), 1.0, 0.96, true)          # le arrancaron un pedazo de un mordisco
	t.linea([Vector2(168, -100), Vector2(166, -82), Vector2(176, -78), Vector2(170, -62), Vector2(182, -56)], 5.0, 9.0, 4.0, Color(0.56, 0.02, 0.03), 4)
	_sangre(Vector2(174, -50), 6, 44)
	var cab: PackedVector2Array = _craneo([[0, -200, 0], [74, -192, 0], [118, -146, 0], [128, -76, 0], [128, -10, 0], [136, 50, 0.15], [140, 116, 0.6], [122, 180, 0.9], [74, 226, 1.0], [30, 244, 1.0], [0, 238, 1.0],
		[-32, 244, 1.0], [-78, 226, 1.0], [-128, 178, 0.9], [-146, 114, 0.6], [-140, 48, 0.15], [-130, -12, 0], [-130, -76, 0], [-118, -146, 0], [-74, -192, 0]], 78.0, Vector2(0, 10))
	_manchas([[-104, 66, 60, 46, Color(0.86, 0.14, 0.10, 0.45)], [96, 60, 60, 46, Color(0.80, 0.12, 0.14, 0.45)], [70, -46, 74, 62, Color(0.36, 0.08, 0.36, 0.72)], [0, 176 + ba, 134, 66, Color(0.16, 0.12, 0.12, 0.62)], [-112, 126 + ba * 0.6, 34, 52, Color(0.16, 0.12, 0.12, 0.55)], [112, 126 + ba * 0.6, 34, 52, Color(0.16, 0.12, 0.12, 0.55)], [-50, -120, 44, 20, Color(1, 0.92, 0.80, 0.4)]])
	t.rayado(Vector2(0, 20 + ba * 0.6), Vector2(136, 208), 12, 74, 14, 0.15, 3.4, Color(Tinta.NEGRO, 0.72))
	t.contorno(cab, 7.4)
	t.linea([Vector2(-3, 226 + ba), Vector2(2, 236 + ba), Vector2(-1, 246 + ba)], 2.0, 5.4, 1.0)
	for s in [-1.0, 1.0]:
		t.linea([Vector2(s * 50, 74), Vector2(s * 92, 96 + ba * 0.1), Vector2(s * 108, 142 + ba * 0.5), Vector2(s * 94, 188 + ba * 0.9)], 2.0, 6.4, 1.0)
	_boca(Vector2(0, 142), 98, {"mandibula": 78.0, "labio": 12.0, "esquinas": 17.0, "tuerce": -8.0, "arco": 13.0, "color": Color(0.68, 0.32, 0.28),
		"arriba": [[-0.68, 18, 25, 4, 0], [-0.44, 20, 31, -3, 4], [0.04, 23, 35, 2, 0], [0.30, 21, 32, -4, 2], [0.72, 16, 23, -5, 0]],
		"abajo": [[-0.56, 17, 23, -4, 0], [-0.32, 18, 27, 3, 0], [-0.07, 19, 27, -3, 2], [0.42, 18, 26, 4, 4], [0.64, 15, 20, -4, 0]],
		"hilos": [[-0.60, -0.54, 76.0], [0.06, -0.06, 60.0], [0.34, 0.40, 90.0]]})
	for j in range(5):                              # escupe cuando grita
		var k: float = fposmod(q.t * 1.5 + j * 0.23, 1.0)
		t.disco(Vector2(-50 + j * 26, 150 + ba * 0.4) + Vector2((j - 2) * 46.0 * k, 70.0 * k * k - 34.0 * k), 5.0 * (1.0 - 0.6 * k), Color(0.92, 0.98, 0.95, 0.85 * q.abre * (1.0 - k)), 8)
	_sangre(Vector2(42, 170 + ba), 7, 34)
	_ojo(Vector2(-60, -42), Vector2(48, 43), {"iris": Color(0.42, 0.62, 0.30), "r_iris": 0.32, "venas": 18, "sueno": 0.12, "abajo": 0.12, "cae": 0.9, "bolsas": 3}, 0)
	# el otro, hinchado de un culatazo: apenas una ranura
	var h := Vector2(66, -38)
	var hi: PackedVector2Array = t.curva([h + Vector2(-54, 4), h + Vector2(-40, -36), h + Vector2(4, -50), h + Vector2(46, -34), h + Vector2(58, 6), h + Vector2(40, 40), h + Vector2(-2, 50), h + Vector2(-44, 36)], true, 5)
	t.bulto(hi, h, Color(0.86, 0.42, 0.50), Color(0.52, 0.16, 0.34), Color(0.20, 0.05, 0.16))
	t.contorno(hi, 5.4)
	var ra: float = 5.0 + 5.0 * q.ceja * (1.0 - q.cierra[1])
	t.plano(t.ovalo(h + Vector2(0, 4), Vector2(38, ra), 0.06, 16), Color(0.98, 0.82, 0.74), Color(0.80, 0.42, 0.36))
	t.disco(h + Vector2(q.mira.x * 20.0, 5), ra * 0.85, Color(0.10, 0.14, 0.05), 10)
	t.linea([h + Vector2(-46, 0), h + Vector2(-16, -7), h + Vector2(16, -6), h + Vector2(48, 4)], 3.0, 9.0, 3.0)
	t.linea([h + Vector2(-40, 8), h + Vector2(0, 13), h + Vector2(42, 9)], 2.0, 5.0, 2.0)
	t.linea([h + Vector2(-34, -24), h + Vector2(0, -34), h + Vector2(36, -20)], 0.8, 3.8, 0.8)
	t.trazo(PackedVector2Array([h + Vector2(-26, -28), h + Vector2(-6, -38), h + Vector2(14, -36)]), 1.0, 7.0, 1.0, Color(1, 0.86, 0.90, 0.6))
	t.gota(h + Vector2(24, 12), 9, 46 + 6 * sin(q.t * 1.2), Color(0.90, 0.82, 0.46, 0.85))
	t.costura([Vector2(36, -122), Vector2(58, -96), Vector2(94, -88)], 6, 13.0)
	_nariz(Vector2(0, 38), Vector2(46, 64), {"pelos": 4, "moco": 0.0, "quebrada": 0.34, "color": Color(0.88, 0.18, 0.14)})
	t.gota(Vector2(-22, 92), 13, 46 + 6 * sin(q.t * 0.9), Color(0.50, 0.02, 0.03, 0.95))
	_forma([Vector2(-34, 14), Vector2(38, 4), Vector2(42, 30), Vector2(-32, 40)], Color(0.94, 0.86, 0.72), Color(0.66, 0.54, 0.42), 3.8, 3)          # cinta sobre la nariz quebrada
	t.mancha(Vector2(6, 24), Vector2(22, 12), Color(0.60, 0.03, 0.03, 0.75))
	_cejas(-98 - 5.0 * q.ceja, 18.0 + 8.0 * q.ceja, 74.0, 21.0, Color(0.16, 0.08, 0.06), 18.0)
	t.linea([Vector2(-10, -98), Vector2(-15, -118), Vector2(-9, -138)], 1.0, 5.4, 1.0)
	t.linea([Vector2(12, -98), Vector2(16, -120), Vector2(9, -138)], 1.0, 5.4, 1.0)
	t.vena([Vector2(-108, -52), Vector2(-120, -86), Vector2(-100, -112), Vector2(-112, -140)], 7.0 + 4.0 * q.abre, Color(0.40, 0.10, 0.24, 0.85))
	for j in range(70):                             # barba de una semana
		var a: float = -0.05 + 3.24 * j / 69.0
		var rr: float = 0.70 + 0.27 * absf(sin(j * 2.7))
		var v := Vector2(cos(a) * 134 * rr, 92 + sin(a) * 144 * rr + ba * clampf(sin(a) + 0.2, 0.0, 1.0))
		if absf(v.x) > 92.0 or v.y > 190.0 + ba:
			t.pelo(v, 90.0 - 40.0 * cos(a) + 18.0 * sin(j * 3.1), 15.0, 2.8, Color(0.13, 0.07, 0.06, 0.92), 0.2)
	t.costura([Vector2(-128, 30), Vector2(-104, 78), Vector2(-112, 124 + ba * 0.4)], 7, 15.0)
	for s in [-1.0, 1.0]:                          # mechones sucios que asoman de la gorra
		for j in range(4):
			t.linea([Vector2(s * (124 - j * 7), -128), Vector2(s * (134 - j * 5), -98 + j * 5), Vector2(s * (124 - j * 9), -64 + j * 4)], 5.0, 4.0, 0.5, Color(0.17, 0.09, 0.07), 4)
	_sudor([Vector2(-120, -70), Vector2(116, -84), Vector2(-90, 10)])

	t = frente                                      # la gorra, con un balazo
	_forma([Vector2(-130, -160), Vector2(-164, -206), Vector2(-150, -262), Vector2(-70, -296), Vector2(30, -300), Vector2(120, -280), Vector2(168, -232), Vector2(146, -168), Vector2(0, -150)], Color(0.24, 0.27, 0.26), Color(0.06, 0.07, 0.07), 7.0, 7)
	t.mancha(Vector2(-56, -262), Vector2(76, 20), Color(0.72, 0.78, 0.74, 0.36), -0.15)
	_forma([Vector2(-136, -186), Vector2(-60, -176), Vector2(10, -174), Vector2(80, -180), Vector2(148, -194), Vector2(146, -156), Vector2(76, -142), Vector2(6, -138), Vector2(-66, -140), Vector2(-134, -150)], Color(0.82, 0.10, 0.08), Color(0.42, 0.03, 0.03), 4.6, 5)
	_forma([Vector2(-140, -152), Vector2(-60, -140), Vector2(10, -138), Vector2(84, -142), Vector2(146, -158), Vector2(196, -128), Vector2(96, -112), Vector2(10, -108), Vector2(-80, -112), Vector2(-166, -120)], Color(0.15, 0.17, 0.16), Color(0.04, 0.045, 0.045), 5.0)
	t.linea([Vector2(-120, -134), Vector2(-40, -124), Vector2(40, -122)], 1.0, 6.0, 1.0, Color(0.82, 0.88, 0.84, 0.5))
	t.disco(Vector2(66, -236), 12.0, Color(0.02, 0.01, 0.01), 12)
	for j in range(7):
		var a: float = TAU * j / 7.0
		t.linea([Vector2(66, -236) + Vector2.from_angle(a) * 11.0, Vector2(66, -236) + Vector2.from_angle(a + 0.2) * (20.0 + 5.0 * sin(j * 2.0))], 3.4, 2.4, 0.5)

func _rebelde_cuerpo() -> void:
	_piel(Color(0.98, 0.76, 0.58), Color(0.78, 0.48, 0.34), Color(0.32, 0.14, 0.11))
	t = cuerpo
	_forma([Vector2(-292, 480), Vector2(-282, 356), Vector2(-214, 284), Vector2(-100, 240), Vector2(0, 246), Vector2(104, 240), Vector2(218, 282), Vector2(286, 354), Vector2(298, 480)], Color(0.38, 0.46, 0.28), Color(0.12, 0.16, 0.09), 6.0)
	_forma([Vector2(-104, 178), Vector2(104, 178), Vector2(118, 256), Vector2(40, 316), Vector2(0, 376), Vector2(-40, 316), Vector2(-118, 256)], medio, oscuro, 5.0)
	for s in [-1.0, 1.0]:                          # los tendones, a punto de cortarse
		t.linea([Vector2(s * 82, 196), Vector2(s * 58, 258), Vector2(s * 14, 330)], 3.0, 7.0 + 3.0 * q.abre, 2.0)
		t.vena([Vector2(s * 100, 200), Vector2(s * 84, 240), Vector2(s * 98, 276)], 6.0 + 4.0 * q.abre, Color(0.30, 0.12, 0.26, 0.85))
		_forma([Vector2(s * 112, 234), Vector2(s * 142, 262), Vector2(s * 88, 350), Vector2(s * 34, 344), Vector2(s * 58, 300)], Color(0.48, 0.56, 0.36), Color(0.18, 0.23, 0.13), 5.0)
	for j in range(14):
		t.pelo(Vector2(-22 + (j * 19) % 44, 296 + (j * 13) % 48), 50.0 + (j * 47) % 80, 20.0, 2.6, Color(0.16, 0.07, 0.05), 0.6 * sin(j * 2.0))
	# canana de cartuchos
	t.banda(PackedVector2Array([Vector2(-238, 288), Vector2(-60, 380), Vector2(96, 482)]), PackedVector2Array([Vector2(-262, 336), Vector2(-92, 424), Vector2(40, 500)]), Color(0.42, 0.24, 0.13), Color(0.18, 0.09, 0.05))
	t.linea([Vector2(-238, 288), Vector2(-60, 380), Vector2(96, 482)], 5.0, 5.0, 5.0)
	t.linea([Vector2(-262, 336), Vector2(-92, 424), Vector2(40, 500)], 5.0, 5.0, 5.0)
	for j in range(7):
		var o: Vector2 = Vector2(-228, 326).lerp(Vector2(30, 470), j / 6.0) + Vector2(0, 8.0 * sin(PI * j / 6.0))
		var g: float = 0.50
		var ca: PackedVector2Array = []
		for v in [Vector2(-11, -38), Vector2(11, -38), Vector2(11, 22), Vector2(-11, 22)]:
			ca.append(t.mueve(o + v.rotated(g)))
		t.plano(ca, Color(0.92, 0.18, 0.12), Color(0.44, 0.03, 0.03))
		t.contorno(ca, 4.0)
		var la: PackedVector2Array = []
		for v in [Vector2(-12, 14), Vector2(12, 14), Vector2(12, 32), Vector2(-12, 32)]:
			la.append(t.mueve(o + v.rotated(g)))
		t.plano(la, Color(1.0, 0.88, 0.48), Color(0.60, 0.38, 0.10))
		t.contorno(la, 3.6)
		t.trazo(PackedVector2Array([o + Vector2(-5, -32).rotated(g), o + Vector2(-5, 8).rotated(g)]), 1.0, 4.0, 1.0, Color(1, 0.72, 0.66, 0.8))
	_sangre(Vector2(180, 356), 22, 70)

func _rebelde_mano() -> void:
	_piel(Color(0.98, 0.76, 0.58), Color(0.78, 0.48, 0.34), Color(0.32, 0.14, 0.11))
	t = mano
	_dedos({"gordo": 19.0, "largo": 64.0, "una": Color(0.62, 0.48, 0.36), "sucio": Color(0.08, 0.03, 0.02)})
	_sangre(Vector2(-22, 18), 8, 26)
	_sangre(Vector2(-44, -34), 6)

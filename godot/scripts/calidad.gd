class_name Calidad
extends Node
## Cuida la fluidez: si la tarjeta gráfica no alcanza, dibuja el 3D a menor resolución (la interfaz queda siempre nítida),
## y la vuelve a subir cuando sobra. En la mayoría de los lugares no se nota.

const META := 14.5            # ms de tarjeta gráfica que caben cómodos en 60 cuadros por segundo
## Lo que cambia con cada calidad de Ajustes: [resolución respecto de la del equipo, suavizado de bordes, lámparas de más]
const NIVELES := {"auto": [1.0, Viewport.MSAA_2X, 0], "patata": [0.55, Viewport.MSAA_DISABLED, -3], "baja": [0.62, Viewport.MSAA_DISABLED, -2], "media": [0.84, Viewport.MSAA_2X, 0], "alta": [1.35, Viewport.MSAA_4X, 2]}
var main: Node
var equipo: float = 1.0       # la resolución que le va bien a este equipo
var luces: int = 5
var fija: bool = false        # el jugador eligió una calidad: no se toca sola
var tope: float = 1.0
var piso: float = 0.62
var vp: Viewport
var espera: float = 3.0
var suma: float = 0.0
var cuadros: int = 0
var tiempo: float = 0.0
var sin_reloj: bool = false   # el equipo no informa cuánto tarda la tarjeta: se usa el tiempo total

func setup(m: Node, maximo: float, minimo: float) -> void:
	main = m
	vp = m.get_viewport()
	equipo = maximo
	piso = minimo
	luces = m.luces_max
	RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), true)
	modo(Ajustes.v.calidad)

func modo(q: String) -> void:
	var n: Array = NIVELES[q]
	fija = q != "auto"
	tope = clampf(equipo * n[0], 0.4, 1.0)
	vp.scaling_3d_scale = tope
	if main.touch_on:
		vp.msaa_3d = Viewport.MSAA_2X if q == "alta" else Viewport.MSAA_DISABLED
	else:
		vp.msaa_3d = n[1]
	main.luces_max = maxi(2, luces + n[2])
	if Patata.activo and not fija:            # se prendió solo: además de las texturas chicas, un poco menos de todo
		vp.msaa_3d = Viewport.MSAA_DISABLED
		main.luces_max = maxi(2, luces - 2)
	espera = 1.5

func _process(delta: float) -> void:
	if vp == null or fija or vp.disable_3d or get_tree().paused:
		return
	if espera > 0.0:                 # recién cambió (o recién empieza): que se asiente
		espera -= delta
		return
	suma += RenderingServer.viewport_get_measured_render_time_gpu(vp.get_viewport_rid())
	tiempo += delta
	cuadros += 1
	if cuadros < 45:
		return
	var gpu: float = suma / cuadros
	var todo: float = tiempo * 1000.0 / cuadros
	suma = 0.0
	tiempo = 0.0
	cuadros = 0
	sin_reloj = gpu < 0.05
	var k: float = vp.scaling_3d_scale
	if sin_reloj:
		if todo > 21.0:
			k -= 0.08
		elif todo < 17.2 and k < tope:
			k += 0.04
	elif gpu > META:
		k *= clampf(sqrt(META / gpu), 0.80, 0.97)          # el costo va con la cantidad de píxeles
	elif gpu < META * 0.72:
		k *= 1.06
	k = clampf(snappedf(k, 0.01), piso, tope)
	if absf(k - vp.scaling_3d_scale) >= 0.03:
		vp.scaling_3d_scale = k
		espera = 1.5
	else:
		espera = 0.5

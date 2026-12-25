class_name Rastro
extends RefCounted
## Por dónde pasó alguien que se mueve en otra pantalla. Se lo dibuja un poco atrasado, entre dos lugares que ya llegaron:
## así camina parejo aunque los avisos lleguen de a uno y a destiempo.

const DE_LARGO := 120        # si se atrasa el aviso siguiente, sigue derecho hasta esto (en milisegundos)

var p: Array = []            # [ms, lugar, giro]

## `cada` es cada cuánto llegan los avisos: si pasó mucho más, estaba quieto y recién ahora empezó a moverse.
func pon(ms: int, lugar: Vector3, giro: float, cada: int) -> void:
	if not p.is_empty():
		var u: Array = p[-1]
		if ms <= u[0]:
			return
		if ms - u[0] > cada * 2:
			p.append([ms - cada, u[1], u[2]])
	p.append([ms, lugar, giro])
	if p.size() > 12:
		p = p.slice(-8)

## [lugar, giro] en ese momento; vacío si no se sabe nada.
func en(ms: float) -> Array:
	var n: int = p.size()
	if n == 0:
		return []
	var u: Array = p[-1]
	if ms >= u[0]:
		if n > 1 and ms - u[0] < DE_LARGO:
			var a: Array = p[-2]
			var dt: int = u[0] - a[0]
			if dt < 250 and (a[1] as Vector3).distance_to(u[1]) < 1.6:
				return [u[1] + (u[1] - a[1]) * (float(ms - u[0]) / dt), u[2]]
		return [u[1], u[2]]
	for i in range(n - 2, -1, -1):
		var a: Array = p[i]
		if ms >= a[0]:
			var b: Array = p[i + 1]
			if (a[1] as Vector3).distance_to(b[1]) > 3.0:        # cambió de piso
				return [b[1], b[2]]
			var k: float = float(ms - a[0]) / (b[0] - a[0])
			return [(a[1] as Vector3).lerp(b[1], k), lerp_angle(a[2], b[2], k)]
	return [p[0][1], p[0][2]]

## A qué velocidad va lo que pasó de `de` a `a`. Se mide con la hora del rastro y no con el paso de física:
## cuando el equipo se traba, la hora salta para alcanzar a las demás pantallas y ese salto no es una carrera.
var _antes: float = 0.0
func velocidad(de: Vector3, a: Vector3, ms: float) -> Vector3:
	var paso: float = (ms - _antes) / 1000.0
	_antes = ms
	return (a - de) / paso if absf(paso) > 0.0005 else Vector3.ZERO

func limpia() -> void:
	p.clear()

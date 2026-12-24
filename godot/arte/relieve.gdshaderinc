// Godot 4.8 en modo compatible entrega mal la tangente de las mallas que se mueven con huesos: sale la misma para todo el hueso, y el relieve
// queda alumbrado desde cualquier lado. Acá se saca de cómo cambian la posición y la uv entre un píxel y el de al lado: es la de cada triángulo.
// Los mapas de relieve de esas mallas están escritos para eso (herramientas/personas/relieve_cara.py).
vec3 con_relieve(vec3 n, vec3 p, vec2 uv, vec2 m) {
	vec3 px = dFdx(p);
	vec3 py = dFdy(p);
	vec2 ux = dFdx(uv);
	vec2 uy = dFdy(uv);
	float lado = ux.x * uy.y - uy.x * ux.y < 0.0 ? -1.0 : 1.0;
	vec3 t = (px * uy.y - py * ux.y) * lado;          // hacia dónde crece u
	vec3 v = (py * ux.x - px * uy.x) * lado;          // y hacia dónde crece v
	t -= n * dot(n, t);
	float l = dot(t, t);
	if (l < 1e-30) {
		return n;
	}
	t *= inversesqrt(l);
	vec3 b = cross(n, t);
	b *= dot(b, v) > 0.0 ? -1.0 : 1.0;
	m = m * 2.0 - 1.0;
	return normalize(t * m.x + b * m.y + n * sqrt(max(0.02, 1.0 - dot(m, m))));
}

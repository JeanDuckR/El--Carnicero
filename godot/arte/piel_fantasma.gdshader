shader_type spatial;
render_mode blend_mix, depth_prepass_alpha;
#include "res://arte/piel.gdshaderinc"

void vertex() {
	lugar = VERTEX;
	// los bordes de abajo flotan como humo
	float suelto = smoothstep(0.75, 0.15, VERTEX.y) * step(0.99, cerca);
	VERTEX.x += sin(TIME * 1.9 + VERTEX.y * 9.0) * 0.012 * suelto;
	VERTEX.z += cos(TIME * 1.5 + VERTEX.y * 7.0) * 0.012 * suelto;
	Z_CLIP_SCALE = cerca;
}

void fragment() {
	vec3 l = texture(luz, UV).rgb;
	vec3 c = texture(color, UV).rgb;
	vec3 o = texture(orm, UV).rgb;
	float borde = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 2.0);
	float onda = 0.5 + 0.5 * sin(lugar.y * 11.0 - TIME * 1.8 + l.g * 6.283);
	ALBEDO = c * claro * 0.75;
	NORMAL = con_relieve(NORMAL, VERTEX, UV, texture(relieve, UV).rg);
	AO = o.r;
	ROUGHNESS = o.g;
	EMISSION = (vec3(0.22, 0.50, 0.72) * borde * 0.85 + vec3(0.40, 0.80, 1.0) * l.r * (0.25 + 0.75 * onda) + c * vec3(0.03, 0.07, 0.10)) * mix(0.6, 1.0, claro);
	ALPHA = clamp(l.b * (0.50 + 0.12 * onda) + borde * 0.55 * smoothstep(0.02, 0.35, l.b), 0.0, 0.96);
}

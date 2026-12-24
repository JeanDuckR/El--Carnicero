shader_type spatial;
#include "res://arte/piel.gdshaderinc"

void vertex() {
	lugar = VERTEX;
	Z_CLIP_SCALE = cerca;
}

void fragment() {
	vec3 l = texture(luz, UV).rgb;
	if (tipo < 6 && l.b < 0.5) {
		discard;
	}
	vec3 c = texture(color, UV).rgb;
	vec3 o = texture(orm, UV).rgb;
	vec3 brilla = vec3(0.0);
	float borde = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 3.0);
	if (tipo == 1) {
		float late = 0.66 + 0.24 * sin(TIME * 1.7 + l.g * 12.566) + 0.10 * sin(TIME * 5.3 + l.g * 31.0);
		brilla = brasa(l.r * l.r * late);
	} else if (tipo == 2) {
		brilla = vec3(0.35, 0.55, 0.05) * l.r;
	} else if (tipo == 3) {
		brilla = vec3(0.16, 0.36, 0.55) * borde * 0.55 + vec3(0.30, 0.66, 0.95) * l.r * 0.42;
		brilla += vec3(0.75, 0.92, 1.0) * destellos(UV, VIEW, 420.0, 0.80) * l.g * 0.9;
	} else if (tipo == 4) {
		SPECULAR = 0.72;
	} else if (tipo == 5) {
		float pasa = fract(lugar.y * 0.42 + lugar.x * 0.22 - TIME * 0.16);          // un reflejo que lo recorre
		brilla = c * l.g * (0.05 + 0.9 * smoothstep(0.05, 0.0, abs(pasa - 0.5)));
		brilla += vec3(1.0, 0.86, 0.50) * destellos(UV, VIEW, 300.0, 0.93) * l.g * 1.6;
	} else if (tipo == 6) {
		float onda = 0.62 + 0.75 * pow(0.5 + 0.5 * sin(lugar.y * 7.0 - TIME * 3.2), 4.0);
		vec3 q = l * l;
		float fuerte = max(q.r, max(q.g, q.b));
		float linea = smoothstep(0.10, 0.30, q.b / max(fuerte, 0.001));             // el sol del delantal conserva sus colores
		vec3 tono = mix(vec3(1.0, 0.03, 0.42), vec3(0.03, 0.56, 1.0), smoothstep(0.25, 0.75, 0.5 + 0.5 * sin(TIME * 0.9 + lugar.y * 4.5 + abs(lugar.x) * 3.0)));
		brilla = mix(q, tono * fuerte, linea) * onda * 2.3;
		brilla += vec3(0.32, 0.10, 0.62) * borde * 0.30;
	}
	ALBEDO = c * claro;
	NORMAL = con_relieve(NORMAL, VERTEX, UV, texture(relieve, UV).rg);
	AO = o.r;
	ROUGHNESS = o.g;
	METALLIC = o.b;
	EMISSION = brilla;
}

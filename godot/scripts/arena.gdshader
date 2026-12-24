shader_type spatial;
// Arena de la playa del final: plana junto a la reposera, dunas atrás, mojada donde llegan las olas y con las sombras ya pintadas.
uniform sampler2D color_t : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relieve_t : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sombra_t : filter_linear_mipmap, repeat_disable;       // rojo = llega el sol, verde = llega la luz del cielo
uniform vec3 donde = vec3(-20.0, -8.0, 40.0);                            // esquina y lado que cubre la sombra
varying vec2 p;
varying vec3 n;

// la misma cuenta está en playa.gd y en herramientas/estructuras/playa_medidas.py
float alto(vec2 q) {
	float y = min(q.y + 4.0, 0.0) * 0.055;
	y += smoothstep(11.0, 34.0, q.y) * (1.9 + 0.9 * sin(q.x * 0.07 + 1.3) * cos(q.y * 0.05) + 0.45 * sin(q.x * 0.19 + q.y * 0.11));
	float lejos = smoothstep(3.5, 8.0, length(q - vec2(0.0, 2.0))) * smoothstep(-4.0, -1.0, q.y);
	return y + lejos * (0.07 * sin(q.x * 0.55 + 0.8) * sin(q.y * 0.47) + 0.035 * sin(q.x * 1.3 - q.y * 0.9));
}
void vertex() {
	p = VERTEX.xz;
	VERTEX.y = alto(p);
	vec2 e = vec2(0.2, 0.0);
	n = normalize(vec3(alto(p - e.xy) - alto(p + e.xy), 2.0 * e.x, alto(p - e.yx) - alto(p + e.yx)));
	NORMAL = n;
}
void fragment() {
	// dos copias de distinto tamaño, una girada, para que no se note que se repite
	vec2 u = p * 0.25, w = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * p * 0.083;
	vec3 c = mix(texture(color_t, u).rgb, texture(color_t, w).rgb, 0.45);
	vec2 m = (texture(relieve_t, u).xy - 0.5) * 1.7 + (texture(relieve_t, w).xy - 0.5) * 1.1;
	float marea = p.y + 0.5 * sin(p.x * 0.35) + 0.3 * sin(p.x * 0.13 + 2.0);
	float mojada = smoothstep(-1.9, -3.6, marea);
	m *= 1.0 - 0.75 * mojada;
	vec2 s = texture(sombra_t, (p - donde.xy) / donde.z).rg;
	c *= mix(vec3(0.42, 0.50, 0.66), vec3(1.0), s.r) * mix(0.5, 1.0, s.g);
	ALBEDO = c * mix(1.0, 0.46, mojada);
	ROUGHNESS = mix(0.95, 0.16, mojada);
	SPECULAR = mix(0.15, 0.5, mojada);
	NORMAL = normalize((VIEW_MATRIX * vec4(n + vec3(m.x, 0.0, -m.y), 0.0)).xyz);
}

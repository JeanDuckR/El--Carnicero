shader_type canvas_item;
// Líquido de los medidores (vida, maná, jefes): superficie que se mece, burbujas y rastro claro de lo que se acaba de perder.
uniform sampler2D nube : repeat_enable, filter_linear;
uniform vec2 lado = vec2(246.0, 34.0);
uniform float nivel = 1.0;
uniform float antes = 1.0;
uniform float agita = 0.0;
uniform vec3 claro : source_color = vec3(0.80, 0.06, 0.04);
uniform vec3 hondo : source_color = vec3(0.22, 0.01, 0.01);
uniform vec3 rastro : source_color = vec3(0.86, 0.66, 0.46);

float azar(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 p = UV * lado;
	float orilla = min(1.0, min(nivel, 1.0 - nivel) * 30.0);
	float onda = (sin(p.y * 0.30 + TIME * 3.1) + sin(p.y * 0.17 - TIME * 2.3)) * (0.9 + 5.0 * agita) * orilla;
	float d = nivel * lado.x + onda + 3.5 * pow(abs(UV.y * 2.0 - 1.0), 3.0) * orilla - p.x;
	float dentro = smoothstep(-0.7, 0.7, d) * step(0.0005, nivel);
	float n = texture(nube, p / vec2(170.0, 70.0) + vec2(TIME * 0.020, TIME * 0.011)).r * 0.65 + texture(nube, p / vec2(60.0, 34.0) - vec2(TIME * 0.031, 0.0)).r * 0.35;
	vec3 c = mix(hondo, claro, clamp(n * 1.35 - 0.10 + 0.30 * (0.5 - UV.y), 0.0, 1.0));
	c += claro * 0.55 * smoothstep(5.0, 0.0, abs(d - 2.0));
	// burbujas que suben
	vec2 g = vec2(p.x, p.y + TIME * 8.0) / 12.0;
	vec2 id = floor(g);
	float r = azar(id);
	vec2 en = fract(g) - vec2(0.3 + 0.4 * azar(id + 7.0), 0.5);
	float b = smoothstep(0.14, 0.10, abs(length(en) - 0.10 * r)) * step(0.78, r);
	c += vec3(0.30, 0.10, 0.08) * b;
	float perdido = smoothstep(-0.7, 0.7, antes * lado.x - p.x) * (1.0 - dentro);
	vec3 fondo = vec3(0.035, 0.022, 0.020) + 0.02 * n;
	COLOR = vec4(mix(mix(fondo, rastro, perdido * 0.75), c, dentro), mix(0.82, 0.97, max(dentro, perdido)) * COLOR.a);
}

shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, specular_schlick_ggx;
// Agua sucia y electrificada del sótano. olas: rg = inclinación, b = altura (se repite sin costura).
uniform sampler2D olas : repeat_enable, filter_linear_mipmap;
uniform vec3 hondo : source_color = vec3(0.10, 0.17, 0.13);
uniform float chispa = 1.0;
varying vec3 w;

float azar(float x) {
	return fract(sin(x * 12.9898) * 43758.5453);
}

void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = w.xz;
	vec3 a = texture(olas, p * 0.21 + vec2(TIME * 0.016, TIME * 0.011)).rgb;
	vec3 b = texture(olas, p * 0.34 + vec2(-TIME * 0.013, TIME * 0.019)).rgb;
	vec2 n = (a.rg + b.rg - 1.0) * 0.55;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(n.x, 1.0, n.y)), 0.0)).xyz);
	ALBEDO = hondo * (0.55 + 0.7 * a.b * b.b);
	ROUGHNESS = 0.07;
	SPECULAR = 0.7;
	// chispas: hilos donde las dos olas miden lo mismo, encendidos a ratos y en distintos lugares
	float q = floor(TIME * 11.0);
	float zona = texture(olas, p * 0.055 + vec2(azar(q), azar(q + 3.0))).b;
	float hilo = smoothstep(0.022, 0.0, abs(a.b - b.b)) * smoothstep(0.56, 0.70, zona);
	EMISSION = vec3(0.30, 0.72, 1.0) * hilo * step(0.45, azar(q + 7.0)) * 1.6 * chispa;
	ALPHA = mix(0.86, 1.0, clamp(hilo * chispa, 0.0, 1.0));
}

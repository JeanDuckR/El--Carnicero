shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;
// Lo que dejan en el piso las pieles de la tienda (scripts/huellas.gd). El dibujo lo hace herramientas/arte/huellas.py:
// R la suela, G cuándo llega la escarcha a cada punto, B la mancha que se desparrama, A el grano.

uniform sampler2D dibujo : filter_linear_mipmap_anisotropic, repeat_disable;
uniform float reloj = 0.0;
uniform vec4 fija = vec4(0.0);      // en la vitrina: una sola, que no se borra

varying flat vec4 d;                // hora en que se pisó, clase, un número al azar, segundos que dura
varying vec2 m;                     // metros desde el centro

void vertex() {
	d = fija.w > 0.0 ? fija : INSTANCE_CUSTOM;
	m = VERTEX.xz * length(MODEL_MATRIX[0].xyz);
}

float azar(vec2 p) {
	return fract(sin(dot(p, vec2(41.31, 289.17))) * 43758.5453);
}

void fragment() {
	float e = mod(reloj - d.x + 64.0, 64.0);
	float q = e / d.w;                                  // 0 recién pisada, 1 ya no queda nada
	int k = int(d.y + 0.5);
	vec4 t = texture(dibujo, UV);
	vec2 us = m / 0.36 + 0.5;                           // la suela mide 31 cm sea cual sea el dibujo
	float s = texture(dibujo, us).r;
	float queda = 1.0 - smoothstep(0.55, 1.0, q);
	float a = 0.0;
	float r = 0.85;
	float mt = 0.0;
	vec3 c = vec3(0.0);
	vec3 b = vec3(0.0);
	vec2 g = floor(m * 170.0);
	float grano = azar(g + d.z * 57.0);
	float chispa = step(0.93, grano) * pow(0.5 + 0.5 * sin(grano * 311.0 + VIEW.x * 21.0 + VIEW.z * 19.0 + e * 2.1), 14.0) * smoothstep(0.5, 0.1, length(fract(m * 170.0) - 0.5));
	if (k == 0) {                                       // hielo: crece desde la suela por las agujas y después se derrite
		float f = (1.0 - exp(-e * 1.5)) * (1.0 - 0.80 * smoothstep(0.60, 1.0, q));
		float llega = smoothstep(f, f - 0.10, t.g);
		float frente = llega * smoothstep(f - 0.34, f - 0.04, t.g);
		float moja = smoothstep(0.60, 0.95, q);
		float aguja = smoothstep(0.22, 0.85, t.a);
		float blanco = clamp(aguja * (1.0 - 0.8 * moja) + frente * 0.30 + s * 0.28 * (1.0 - moja), 0.0, 1.0);
		a = llega * mix(0.40, 0.90, blanco) * queda;
		c = mix(vec3(0.17, 0.36, 0.50), vec3(0.82, 0.93, 1.0), blanco);
		r = mix(0.07, 0.60, blanco * (1.0 - moja));
		b = (vec3(0.06, 0.15, 0.22) * (0.35 + 0.9 * frente) + vec3(0.7, 0.9, 1.0) * chispa * (1.0 - moja)) * llega;
	} else if (k == 1) {                                // carbón: la suela queda al rojo y se apaga en hollín
		float calor = exp(-e * 0.75);
		float n = 0.55 + 0.45 * azar(floor(m * 90.0) + d.z) + 0.25 * sin(e * 7.0 + grano * 6.0) * calor;
		float x = s * clamp(calor * n * 1.35, 0.0, 1.0);
		a = max(t.b * 0.72, s * 0.92) * queda;
		c = mix(vec3(0.020, 0.017, 0.016), vec3(0.22, 0.21, 0.20), step(0.86, grano) * 0.6);
		b = vec3(1.0, 0.20, 0.025) * x * 2.2 + vec3(1.0, 0.62, 0.18) * x * x * x * 2.2 + vec3(1.0, 0.30, 0.05) * chispa * calor * t.b;
	} else if (k == 2) {                                // zombi: baba
		float llega = smoothstep(1.02 - min(e * 1.7, 0.96), 1.0, t.b + 0.001) * smoothstep(1.0, 0.7, q);
		a = clamp(llega, 0.0, 1.0) * 0.86;
		float burbuja = smoothstep(0.40, 0.30, length(fract(m * 24.0 + d.z * 9.0) - 0.5)) * step(0.80, azar(floor(m * 24.0 + d.z * 9.0)));
		c = mix(vec3(0.085, 0.125, 0.018), vec3(0.16, 0.22, 0.036), burbuja * 0.45 + 0.35 * t.a) * (1.0 - 0.35 * s);
		r = 0.10 + 0.4 * smoothstep(0.5, 1.0, q);
		b = vec3(0.075, 0.115, 0.008) * llega;
	} else if (k == 3) {                                // sangre: se seca
		float seca = smoothstep(0.15, 0.80, q);
		a = max(s * 0.95, t.b * 0.70) * queda;
		c = mix(vec3(0.150, 0.004, 0.005), vec3(0.055, 0.010, 0.007), seca);
		r = mix(0.10, 0.70, seca);
	} else if (k == 4) {                                // oro: la suela en hoja de oro y purpurina que queda flotando
		float polvo = step(0.80, grano) * smoothstep(0.30, 0.05, length(m)) * smoothstep(0.55, 0.25, length(fract(m * 170.0) - 0.5));
		a = clamp(s * 0.80 + polvo, 0.0, 1.0) * queda;
		c = vec3(1.0, 0.60, 0.17);
		r = 0.28;
		mt = 0.70;
		b = vec3(1.0, 0.68, 0.22) * (chispa * 1.8 * (s + polvo) + s * 0.13 + polvo * 0.25) * queda;
	} else if (k == 5) {                                // neón: el contorno encendido y una onda que sale de la suela
		float bl = textureLod(dibujo, us, 4.2).r;
		float linea = smoothstep(0.05, 0.13, bl) * smoothstep(0.34, 0.20, bl);
		float onda = smoothstep(0.018, 0.0, abs(length(m) - e * 0.30)) * smoothstep(1.15, 0.2, e);
		float prende = exp(-e * 0.20) * (e < 0.35 ? step(0.35, fract(e * 13.0)) : 1.0);
		vec3 tono = mix(vec3(1.0, 0.05, 0.42), vec3(0.03, 0.55, 1.0), step(0.5, d.z));
		b = tono * (linea * 2.4 + s * 0.40 + bl * 0.45) * prende * queda + tono * onda * 1.3;
		a = clamp((linea * 1.2 + s * 0.6) * prende + onda, 0.0, 1.0) * queda;
	} else {                                            // fantasma: el piso se riza como agua fría
		float x = length(m * vec2(1.25, 1.0));
		float onda = 0.0;
		for (int i = 0; i < 3; i++) {
			float y = e * 0.16 - float(i) * 0.075;
			onda += smoothstep(0.030, 0.0, abs(x - y)) * step(0.0, y) * (1.0 - float(i) * 0.25);
		}
		float bl = textureLod(dibujo, us, 3.5).r;
		b = vec3(0.20, 0.50, 0.72) * (onda * 0.65 + bl * 0.75) * (1.0 - q);
		c = vec3(0.35, 0.60, 0.75);
		a = clamp(onda * 0.55 + bl * 0.60, 0.0, 1.0) * (1.0 - q);
	}
	if (q >= 1.0) {
		a = 0.0;
	}
	ALBEDO = c;
	ROUGHNESS = r;
	METALLIC = mt;
	EMISSION = b;
	ALPHA = a;
}

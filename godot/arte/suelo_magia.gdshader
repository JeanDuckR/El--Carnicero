shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;
// Lo que dejan las magias en el piso (scripts/magia.gd): escarcha, tizne con brasas o losas rotas. El dibujo lo hace herramientas/arte/magia.py:
// R cuándo llega la escarcha a cada punto, G sus agujas, B el tizne, A las grietas. Cuando van muchas juntas, INSTANCE_CUSTOM.x = cuánto tarda cada una.
// También las marcas de luz: la onda de un golpe, los avisos de los jefes y los aros que señalan algo.

uniform sampler2D dibujo : repeat_disable, filter_linear_mipmap_anisotropic;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform int clase = 0;
uniform float edad = 0.0;          // segundos desde que empezó
uniform float dura = 3.0;
uniform vec3 color : source_color = vec3(1.0);
uniform float avance = 1.0;        // avisos: cuánto falta para el golpe, de 0 a 1
varying flat float e;
varying vec2 m;                    // metros

void vertex() {
	e = edad - INSTANCE_CUSTOM.x;
	m = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec4 t = texture(dibujo, UV);
	float s = clamp(e / dura, 0.0, 1.0);
	if (clase == 0) {
		float f = 1.03 * (1.0 - exp(-max(e, 0.0) * 8.0));
		float llega = smoothstep(f, f - 0.13, t.r) * smoothstep(0.0, 0.03, e);
		float frente = llega * smoothstep(f - 0.36, f - 0.05, t.r) * exp(-max(e, 0.0) * 2.0);
		float moja = smoothstep(0.55, 0.95, s);
		float blanco = clamp(smoothstep(0.12, 0.80, t.g) * (1.0 - 0.85 * moja) + frente * 0.6 + 0.16 * (1.0 - moja) * texture(ruido, m * 0.7).r, 0.0, 1.0);
		ALBEDO = mix(vec3(0.13, 0.29, 0.42), vec3(0.80, 0.92, 1.0), blanco);
		ROUGHNESS = mix(0.07, 0.55, blanco * (1.0 - moja));
		EMISSION = vec3(0.05, 0.14, 0.22) * (0.30 + 1.6 * frente) * (1.0 - moja);
		ALPHA = llega * mix(0.42, 0.92, blanco) * (1.0 - smoothstep(0.72, 1.0, s));
	} else if (clase == 1) {
		float brasa = smoothstep(0.62, 0.96, texture(ruido, m * 0.55 + vec2(0.0, e * 0.02)).g) * smoothstep(0.35, 0.9, t.b) * exp(-max(e, 0.0) * 0.9);
		ALBEDO = vec3(0.013, 0.011, 0.010);
		ROUGHNESS = 0.96;
		EMISSION = vec3(1.0, 0.20, 0.02) * brasa * 1.9;
		ALPHA = clamp(t.b * 0.94, 0.0, 1.0) * smoothstep(0.0, 0.07, e) * (1.0 - smoothstep(0.62, 1.0, s));
	} else if (clase == 2) {
		ALBEDO = vec3(0.016, 0.012, 0.010);
		ROUGHNESS = 1.0;
		ALPHA = clamp(t.a * 1.15, 0.0, 1.0) * smoothstep(0.0, 0.05, e) * (1.0 - smoothstep(0.70, 1.0, s));
	} else {
		vec2 q = UV * 2.0 - 1.0;
		float r = length(q);
		float n = texture(ruido, m * 0.45).r;
		float late = 0.5 + 0.5 * sin(TIME * 9.0);
		float k;
		if (clase == 3) {                                                    // onda de un golpe al piso: polvo y luz que corren hacia afuera
			k = smoothstep(0.62, 0.95, r + (n - 0.5) * 0.10) * smoothstep(1.0, 0.95, r) * (0.30 + 0.85 * n) * (1.0 - s) * 0.85;
		} else if (clase == 4) {                                             // aviso redondo: se llena desde el centro; al llegar al borde, golpea
			float filo = smoothstep(0.035, 0.0, abs(r - 0.965)) + 0.55 * smoothstep(0.80, 0.965, r) * step(r, 0.965);
			float lleno = smoothstep(avance + 0.015, avance - 0.015, r) * (0.20 + 0.20 * n + 0.45 * smoothstep(avance - 0.22, avance, r));
			k = max(filo * (0.75 + 0.25 * late), lleno) * smoothstep(1.0, 0.985, r);
		} else if (clase == 5) {                                             // aviso de embestida: flechas que corren hacia adelante
			float flecha = fract((UV.y + abs(q.x) * 0.16) * 4.0 + TIME * 2.6);
			float lados = smoothstep(0.12, 0.0, abs(abs(q.x) - 0.90));
			k = (lados * 0.9 + smoothstep(0.35, 0.55, flecha) * smoothstep(0.95, 0.80, flecha) * smoothstep(0.88, 0.80, abs(q.x)) * 0.8) * smoothstep(0.0, 0.22, UV.y) * smoothstep(1.0, 0.92, UV.y);
		} else {                                                             // aro suave alrededor de algo o de alguien
			k = smoothstep(0.13, 0.0, abs(r - 0.84)) * 0.85 + smoothstep(1.0, 0.2, r) * 0.14;
		}
		ALBEDO = vec3(0.0);
		SPECULAR = 0.0;
		ROUGHNESS = 1.0;
		EMISSION = color * (0.55 + 0.6 * k);
		ALPHA = clamp(k, 0.0, 1.0);
	}
}

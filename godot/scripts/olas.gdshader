shader_type spatial;
// Mar de la playa del final. La orilla está cerca de z = -4; las olas vienen desde el fondo y se deshacen en espuma.
uniform sampler2D relieve_t : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D espuma_t : filter_linear_mipmap_anisotropic, repeat_enable;
varying vec2 p;
varying float hondo;       // metros de agua
varying float cresta;

float fase(vec2 q) {
	return q.y * 0.46 + TIME * 0.95 + sin(q.x * 0.045 + 1.0) * 1.6 + sin(q.x * 0.16 + TIME * 0.12) * 0.45;
}
void vertex() {
	p = VERTEX.xz;
	float afuera = smoothstep(-4.5, -13.0, p.y);
	float f = fase(p);
	cresta = pow(0.5 + 0.5 * sin(f), 4.0);
	float y = -0.03 + 0.045 * sin(TIME * 0.62 + p.x * 0.05) + 0.02 * sin(TIME * 1.3 + p.x * 0.4);
	y += afuera * (cresta * 0.34 - 0.06) * (1.0 - 0.55 * smoothstep(-22.0, -70.0, p.y));
	y += afuera * 0.10 * sin(p.x * 0.22 - p.y * 0.17 + TIME * 0.8);
	y *= 1.0 - smoothstep(-260.0, -700.0, p.y);
	VERTEX.y = y;
	hondo = y - min(p.y + 4.0, 0.0) * 0.055;
}
void fragment() {
	float lejos = smoothstep(-25.0, -260.0, p.y);
	vec2 a = texture(relieve_t, p * 0.17 + vec2(0.012, 0.034) * TIME).xy, b = texture(relieve_t, p.yx * vec2(0.061, -0.058) + vec2(0.016, -0.009) * TIME).xy;
	vec2 m = (a + b - 1.0) * mix(0.85, 0.42, lejos);
	// cara de la ola
	float f = fase(p);
	m.y += cos(f) * pow(0.5 + 0.5 * sin(f), 3.0) * 0.42 * smoothstep(-4.5, -13.0, p.y) * (1.0 - lejos);
	// espuma: borde que lame la arena, estela detrás y cresta que rompe
	float encaje = texture(espuma_t, p * vec2(0.16, 0.24) + vec2(0.010, 0.030) * TIME).r;
	float encaje2 = texture(espuma_t, p * vec2(0.41, 0.52) - vec2(0.02, 0.05) * TIME).r;
	float borde = smoothstep(0.075, 0.012, hondo);
	float estela = smoothstep(0.42, 0.05, hondo) * smoothstep(0.42, 0.85, encaje);
	float rompe = smoothstep(0.50, 0.92, cresta) * smoothstep(-24.0, -10.0, p.y) * smoothstep(0.18, 0.62, encaje * 0.6 + encaje2 * 0.6);
	float e = clamp(borde * smoothstep(0.10, 0.45, encaje2 + 0.30 * encaje) + estela * 0.75 + rompe, 0.0, 1.0);
	vec3 agua = mix(vec3(0.13, 0.44, 0.42), vec3(0.030, 0.20, 0.27), smoothstep(0.15, 1.6, hondo));
	agua = mix(agua, vec3(0.012, 0.085, 0.15), smoothstep(1.2, 5.0, hondo));
	agua += vec3(0.05, 0.15, 0.13) * cresta * (1.0 - lejos) * smoothstep(-40.0, -12.0, p.y);      // la luz pasa por la ola
	ALBEDO = mix(agua, vec3(0.93, 0.95, 0.95), e);
	ROUGHNESS = mix(mix(0.10, 0.24, lejos), 0.9, e);
	SPECULAR = 0.5;
	NORMAL = normalize((VIEW_MATRIX * vec4(vec3(m.x, 1.0, -m.y), 0.0)).xyz);
	ALPHA = clamp(max(smoothstep(0.004, 0.10, hondo) * mix(0.55, 1.0, smoothstep(0.05, 0.55, hondo)), e * smoothstep(0.0, 0.02, hondo)), 0.0, 1.0);
}

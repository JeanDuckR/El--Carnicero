shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
// Tanques de ensayo: líquido verde con burbujas y un cuerpo flotando. El cuerpo es un dibujo parado en el eje del tubo que siempre
// da la cara a quien mira. ser: r = luz, g = cuerpo (1) o líquido (0), b = sombra a su alrededor; a la izquierda uno, a la derecha el otro.
uniform sampler2D ser : repeat_disable, filter_linear_mipmap;
uniform sampler2D olas : repeat_enable, filter_linear_mipmap;
const float RADIO = 0.5;
const float BASE = 0.47;
const float ALTO = 1.59;
varying vec3 w;
varying vec3 eje;

float azar(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 n = mat3(MODEL_MATRIX) * NORMAL;
	eje = w - vec3(normalize(n.xz), 0.0).xzy * RADIO;
}

void fragment() {
	vec2 hacia = normalize(CAMERA_POSITION_WORLD.xz - eje.xz);
	vec2 lado = vec2(hacia.y, -hacia.x);
	float x = dot(w.xz - eje.xz, lado) / RADIO;             // -1 a 1 de borde a borde
	float h = clamp((w.y - BASE) / ALTO, 0.0, 1.0);
	float grueso = sqrt(max(0.0, 1.0 - x * x));             // cuánto líquido se atraviesa
	float otro = step(70.0, eje.x);
	// líquido: lo alumbra un foco desde abajo; los grumos suben despacio
	float g1 = texture(olas, vec2(x * 0.32 + 0.3, h * 0.55 + TIME * 0.018)).b;
	float g2 = texture(olas, vec2(x * 0.21 - TIME * 0.011, h * 0.38 + TIME * 0.031)).b;
	float grumo = 0.55 + 0.9 * g1 * g2 + 0.35 * g1;
	float luz = 0.26 + 0.95 * exp(-h * 2.7) + 0.38 * exp(-(1.0 - h) * 7.0);
	vec3 claro = vec3(0.20, 1.0, 0.52);
	vec3 hondo = vec3(0.004, 0.060, 0.032);
	vec3 col = mix(hondo, claro, clamp(luz * grumo * mix(0.10, 0.62, grueso), 0.0, 1.0));
	// el cuerpo: dónde corta la mirada al plano parado en el eje
	vec3 d = normalize(w - CAMERA_POSITION_WORLD);
	float al = dot(eje.xz - w.xz, hacia) / min(dot(d.xz, hacia), -0.05);
	vec3 p = w + d * clamp(al, 0.0, 1.4);
	float t = TIME + otro * 7.0;
	vec2 q = vec2(dot(p.xz - eje.xz, lado) * 0.86, p.y - BASE - 0.80);
	q += vec2(0.030 * sin(t * 0.37), 0.030 * sin(t * 0.53));
	float gi = 0.07 * sin(t * 0.29);
	q = mat2(vec2(cos(gi), sin(gi)), vec2(-sin(gi), cos(gi))) * q;
	vec2 uv = vec2(q.x / 0.80 + 0.5, 0.5 - q.y / 1.60);
	uv.x += 0.006 * sin(uv.y * 21.0 + t * 1.3);
	vec3 s = texture(ser, vec2((clamp(uv.x, 0.01, 0.99) + otro) * 0.5, clamp(uv.y, 0.002, 0.998))).rgb;
	col *= 1.0 - 0.50 * s.b;
	float baja = clamp((uv.y - 0.10) * 1.1, 0.0, 1.0);        // más abajo, más cerca del foco
	vec3 carne = mix(hondo * 0.55, mix(claro, vec3(0.75, 1.0, 0.70), 0.35), clamp(s.r * (0.30 + 0.75 * baja) * (0.75 + 0.4 * g1), 0.0, 1.0));
	col = mix(col, carne, s.g * 0.94);
	// burbujas: cada columna sube a su velocidad, bamboleándose
	vec2 b = vec2(x * 7.0, h * 22.0);
	float c = floor(b.x);
	b.y -= TIME * (1.6 + 2.6 * azar(vec2(c, 3.0)));
	vec2 id = vec2(c, floor(b.y));
	float r = azar(id);
	float ra = 0.05 + 0.17 * azar(id + 11.0) * azar(id + 5.0);
	vec2 cen = vec2(0.5 + (azar(id + 7.0) - 0.5) * 0.45 + 0.10 * sin(TIME * 5.0 + r * 40.0), 0.5);
	vec2 e = fract(b) - cen;
	float di = length(e);
	float bu = smoothstep(ra, ra * 0.72, di) * (0.22 + 0.78 * smoothstep(ra * 0.45, ra, di));      // más clara en el borde
	bu += 1.3 * smoothstep(ra * 0.34, 0.0, length(e - vec2(-0.32, 0.36) * ra));                       // y con su brillo
	col += vec3(0.50, 1.0, 0.70) * bu * step(0.80, r) * grueso * 0.55;
	// arriba queda un dedo de aire
	float nivel = 0.945 + 0.004 * sin(x * 9.0 + TIME * 1.7);
	col = mix(col, hondo * 1.6, smoothstep(nivel, nivel + 0.004, h) * 0.85);
	col += vec3(0.5, 1.0, 0.7) * 0.5 * smoothstep(0.010, 0.0, abs(h - nivel));
	// brillo del vidrio
	float f1 = exp(-pow((x + 0.64) * 13.0, 2.0)), f2 = exp(-pow((x - 0.77) * 20.0, 2.0));
	col += vec3(0.70, 0.95, 0.85) * (0.20 * f1 + 0.10 * f2) * (0.55 + 0.45 * g2);
	col += vec3(0.10, 0.45, 0.28) * pow(1.0 - grueso, 3.0) * 0.6;
	ALBEDO = col * (0.97 + 0.03 * sin(TIME * 9.0) * step(0.8, azar(vec2(floor(TIME * 3.0), 1.0))));
}

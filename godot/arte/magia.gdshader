shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
// La energía de las magias del Endless (scripts/magia.gd): una bola que siempre mira a la cámara o, con estela = 1, una cola tendida
// hacia atrás del vuelo (el eje Z del nodo). El ruido lo dibuja herramientas/arte/magia.py.

uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 nucleo : source_color = vec3(1.0, 0.86, 0.5);
uniform vec3 borde : source_color = vec3(1.0, 0.26, 0.03);
uniform int forma = 0;             // 0 llamas, 1 frío con rayos, 2 remolino, 3 resplandor liso, 4 rayo (solo estela)
uniform float estela = 0.0;
uniform float azar = 0.0;
uniform float fuerza = 1.0;

varying vec2 q;                    // bola: de -1 a 1 desde el centro. Estela: x de lado a lado, y de 0 en la cabeza a 1 en la punta

void vertex() {
	vec3 en = MODEL_MATRIX[3].xyz;
	float ancho = length(MODEL_MATRIX[0].xyz);
	if (estela > 0.5) {
		vec3 eje = normalize(MODEL_MATRIX[2].xyz);
		vec3 lado = cross(eje, CAMERA_POSITION_WORLD - en);
		lado /= max(length(lado), 0.001);
		vec3 p = en + eje * (VERTEX.y + 0.5) * length(MODEL_MATRIX[2].xyz) + lado * VERTEX.x * ancho;
		VERTEX = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
		q = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y);
	} else {
		VERTEX = (VIEW_MATRIX * vec4(en, 1.0)).xyz + vec3(VERTEX.xy * ancho, 0.0);
		q = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0);
	}
}

void fragment() {
	float t = TIME + azar * 13.0;
	float k;                       // cuánto hay
	float caliente;                // cuánto se acerca al color del núcleo
	if (estela > 0.5 && forma == 4) {                                       // dos hebras que se trenzan alrededor de un hilo
		float n = texture(ruido, vec2(q.y * 0.9 + t * 1.7, azar)).r - 0.5;
		float m = texture(ruido, vec2(q.y * 1.3 + t * 2.2, azar + 0.5)).r - 0.5;
		float v = texture(ruido, vec2(q.y * 1.6 + t * 2.4, q.x * 0.35)).g;
		float suelto = smoothstep(0.0, 0.12, q.y) * smoothstep(1.0, 0.88, q.y);
		float a = abs(q.x + n * 0.75 * suelto);
		float b = abs(q.x - m * 0.95 * suelto);
		k = smoothstep(0.10, 0.02, a) + smoothstep(0.07, 0.01, b) * 0.8 + pow(max(0.0, 1.0 - abs(q.x)), 3.0) * (0.12 + 0.38 * v);
		caliente = smoothstep(0.05, 0.0, a) + smoothstep(0.03, 0.0, b) * 0.6;
	} else if (estela > 0.5) {
		float corre = forma == 2 ? 3.4 : 2.3;
		float n = texture(ruido, vec2(q.x * 0.30 + azar, q.y * 0.80 - t * corre)).g;
		float m = texture(ruido, vec2(q.x * 0.17 - azar, q.y * 0.45 - t * corre * 0.6)).r;
		float x = abs(q.x + (m - 0.5) * 0.9 * q.y) / mix(0.80, 0.30, q.y);
		k = (1.0 - x) * (1.0 - q.y) * 1.25 + (n - 0.55) * 1.1 * smoothstep(0.0, 0.35, q.y) * (1.0 - q.y) - 0.10;
		k = smoothstep(0.0, 0.75, k) * smoothstep(1.0, 0.80, abs(q.x)) * smoothstep(0.0, 0.05, q.y);
		if (forma == 1 || forma == 3) {
			k *= 0.55;
		}
		caliente = smoothstep(0.45, 1.0, k) * (1.0 - q.y);
	} else {
		float r = length(q);
		float a = atan(q.y, q.x) / 6.2831853;
		if (forma == 0) {
			float n = textureLod(ruido, vec2(a * 2.0 + azar, r * 0.42 - t * 0.75), 0.0).g;
			float m = textureLod(ruido, vec2(a * 3.0 - t * 0.17, r * 0.80 - t * 1.25), 0.0).r;
			k = smoothstep(0.02, 0.62, (1.0 - r) * 1.35 + (n * 0.6 + m * 0.4 - 0.58) * 1.25 * smoothstep(0.12, 0.65, r));
			caliente = smoothstep(0.62, 0.06, r + (m - 0.5) * 0.22);
		} else if (forma == 1) {
			float rayos = pow(abs(sin((a + azar) * 6.2831853 * 3.0 + sin(t * 1.7) * 0.2)), 26.0) + 0.5 * pow(abs(sin((a - azar) * 6.2831853 * 2.0 - t * 0.6)), 40.0);
			float b = max(0.0, 1.0 - r);
			k = b * b * b * 0.75 + rayos * b * b * 0.65 + smoothstep(0.24, 0.0, r) * 0.6;
			caliente = smoothstep(0.42, 0.0, r) + rayos * b * 0.6;
		} else if (forma == 2) {
			float n = textureLod(ruido, vec2(a * 2.0 + r * 1.3 - t * 1.9, r * 1.1 + azar), 0.0).a;
			float brazos = 0.5 + 0.5 * sin(6.2831853 * (a * 3.0 + r * 1.55 - t * 2.1));
			k = smoothstep(1.0, 0.62, r) * smoothstep(0.05, 0.42, r) * (0.20 + 0.95 * brazos * smoothstep(0.30, 0.85, n)) + smoothstep(0.35, 0.0, r) * 0.35;
			caliente = brazos * n;
		} else {
			float b = max(0.0, 1.0 - r);
			k = b * b * (0.55 + 0.45 * b);
			caliente = b * b;
		}
		k *= smoothstep(1.0, 0.90, r);
	}
	vec3 c = mix(borde, nucleo, clamp(caliente, 0.0, 1.0));
	ALBEDO = c * clamp(k, 0.0, 1.0) * fuerza;
}

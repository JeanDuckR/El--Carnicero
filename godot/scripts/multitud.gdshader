shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, skip_vertex_transform;
// La gente del fondo en la escena poscréditos: cada persona es un cartel con 8 dibujos que se repiten (herramientas/estructuras/multitud.gd).
// INSTANCE_CUSTOM: x = bloque de la hoja (quién es y qué hace), y = desfase, z = vueltas por segundo, w = brillo.
uniform sampler2D gente : source_color, filter_linear_mipmap, repeat_disable;
uniform vec2 celdas = vec2(16.0, 12.0);
uniform vec3 luz = vec3(1.0);
uniform vec3 llama = vec3(0.0);
uniform float reloj = 0.0;
uniform vec4 foco = vec4(0.0, 0.0, 1.0, 0.0);      // reflector del helicóptero: x, z, radio, fuerza
varying vec2 dib;
varying float brillo;
varying float alza;

void vertex() {
	vec3 en = MODEL_MATRIX[3].xyz;
	float alto = length(MODEL_MATRIX[1].xyz);
	vec3 hacia = CAMERA_POSITION_WORLD - en;
	vec3 der = normalize(vec3(hacia.z, 0.0, -hacia.x) + vec3(0.0001, 0.0, 0.0));
	vec3 p = en + der * VERTEX.x * alto + vec3(0.0, VERTEX.y * alto, 0.0);
	VERTEX = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
	float f = floor(fract(reloj * INSTANCE_CUSTOM.z + INSTANCE_CUSTOM.y) * 7.999);
	float b = floor(INSTANCE_CUSTOM.x + 0.5);
	dib = (UV + vec2(mod(b, 2.0) * 8.0 + f, floor(b / 2.0))) / celdas;
	brillo = INSTANCE_CUSTOM.w * (1.0 + foco.w * smoothstep(foco.z, foco.z * 0.55, distance(en.xz, foco.xy)));
	alza = 1.0 - UV.y;
}

void fragment() {
	vec4 c = texture(gente, dib);
	float arde = smoothstep(0.80, 0.98, c.r) * smoothstep(0.42, 0.70, c.r - c.b);      // las llamas de las antorchas alumbran solas
	vec3 antorcha = vec3(1.7, mix(0.14, 0.92, smoothstep(0.35, 0.98, c.g)), 0.04 + 0.66 * smoothstep(0.30, 0.90, c.b));       // el mismo naranja de fuego.gdshader
	ALBEDO = mix(c.rgb * (luz + llama * (0.35 + 0.65 * (1.0 - alza))) * brillo, antorcha, arde);
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}

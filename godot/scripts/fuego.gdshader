shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled, skip_vertex_transform;
// Fuego de la escena poscréditos: una tira de 64 cuadros sobre un cartel que siempre mira a la cámara (la calcula herramientas/estructuras/fuego.py).
// En la tira: rojo = calor, verde = humo, azul = brasas. Cada fuego arranca en otro momento según dónde esté puesto.
uniform sampler2D tira : filter_linear_mipmap, repeat_disable;
uniform float fuerza = 1.0;
uniform float humo = 0.36;
uniform float ritmo = 26.0;
uniform float semilla = -1.0;     // las llamas pegadas a algo que se mueve: su número fijo (las quietas lo sacan del lugar donde están)
uniform float acerca = 0.0;        // metros hacia la cámara: para que las llamas de alguien que se quema no queden adentro de su cuerpo
uniform vec3 color_humo = vec3(0.055, 0.042, 0.040);
varying flat vec4 celdas;
varying flat float mezcla;

vec2 celda(float n) {
	return vec2(mod(n, 8.0), floor(n / 8.0));
}

void vertex() {
	vec3 en = MODEL_MATRIX[3].xyz;
	vec3 hacia = normalize(CAMERA_POSITION_WORLD - en);
	en += hacia * acerca;
	vec3 der = normalize(vec3(hacia.z, 0.0, -hacia.x) + vec3(0.0001, 0.0, 0.0));
	vec3 arr = normalize(mix(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[1].xyz, 0.5));
	float azar = semilla >= 0.0 ? semilla : fract(sin(dot(floor(en * 7.0), vec3(12.9898, 78.233, 37.719))) * 43758.5453);
	float lado = azar > 0.5 ? 1.0 : -1.0;
	vec3 p = en + der * VERTEX.x * lado * length(MODEL_MATRIX[0].xyz) + arr * VERTEX.y * length(MODEL_MATRIX[1].xyz);
	VERTEX = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
	float f = fract(TIME * ritmo * (0.85 + 0.3 * azar) / 64.0 + azar) * 64.0;
	mezcla = fract(f);
	celdas = vec4(celda(floor(f)), celda(mod(floor(f) + 1.0, 64.0)));
}

void fragment() {
	vec3 v = mix(texture(tira, (UV + celdas.xy) / 8.0).rgb, texture(tira, (UV + celdas.zw) / 8.0).rgb, mezcla);
	// lo que se quiere ver en pantalla (naranja en los bordes, amarillo adentro, casi blanco en la base), pasado a luz
	vec3 c = vec3(smoothstep(0.04, 0.42, v.r) * 1.7, smoothstep(0.22, 1.12, v.r), smoothstep(0.62, 1.10, v.r) * 0.75);
	c.g += c.r * 0.21;
	c = pow(c, vec3(1.6));
	c += v.b * vec3(2.0, 0.85, 0.22);
	const vec3 TOPE = vec3(2.0, 1.40, 0.75);
	c = TOPE * (1.0 - exp(-c / TOPE));
	float s = clamp(v.g * humo, 0.0, 1.0) * (1.0 - smoothstep(0.1, 0.6, v.r));
	float al = clamp(s + max(max(c.r, c.g), c.b), 0.0, 1.0);      // la llama tapa lo de atrás en vez de sumarse: varias juntas quedaban verdosas
	ALBEDO = (c * fuerza + color_humo * s) / max(al, 0.001);
	ALPHA = al;
}

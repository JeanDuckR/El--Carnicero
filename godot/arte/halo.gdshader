shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, world_vertex_coords;
// Bola de luz apoyada en una superficie, para lo que se puede recoger (est.gd, halo). Se apaga sola al llegar a la superficie: un cuadro
// común que mira a la cámara la cruza y deja una línea recta. El cuadro se dibuja un poco más cerca de la cámara, sin verse más grande,
// para que la superficie no lo tape y la luz también se note sobre ella.

uniform vec3 color : source_color = vec3(1.0);
uniform float lado = 0.8;
uniform float suelo = 0.08;        // a cuánto está la superficie, por debajo del centro

const float ACERCA = 0.25;
const float GROSOR = 0.11;

varying vec3 punto;
varying flat vec3 centro;
varying flat float radio;

void vertex() {
	centro = MODEL_MATRIX[3].xyz;
	radio = lado * 0.5 * length(MODEL_MATRIX[0].xyz);
	vec3 a_camara = CAMERA_POSITION_WORLD - centro;
	float lejos = max(length(a_camara), 0.01);
	float corre = min(ACERCA, lejos * 0.4);
	vec2 q = (UV - 0.5) * vec2(2.0, -2.0) * radio * (lejos - corre) / lejos;
	VERTEX = centro + a_camara * (corre / lejos) + INV_VIEW_MATRIX[0].xyz * q.x + INV_VIEW_MATRIX[1].xyz * q.y;
	punto = VERTEX;
}

void fragment() {
	vec3 d = normalize(punto - CAMERA_POSITION_WORLD);
	vec3 c = centro - CAMERA_POSITION_WORLD;
	float medio = dot(c, d);                                                          // donde la mirada pasa más cerca del centro
	float tope = d.y < -0.001 ? (c.y - suelo * radio / (lado * 0.5)) / d.y : 1000.0;    // donde choca con la superficie
	float k = max(0.0, 1.0 - length(c - d * medio) / radio);
	k *= k;
	ALBEDO = color * k * (0.4 + 0.9 * k) / (1.0 + exp(clamp((medio - tope) / GROSOR, -8.0, 8.0) * 1.8));
}

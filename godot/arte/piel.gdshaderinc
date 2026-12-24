// Las pieles de la tienda del Endless. Las viste scripts/pieles.gd y las pinta herramientas/personas/pieles.py.
// La textura "luz" dice qué alumbra (R), su fase o dónde titila (G) y lo que falta, como un delantal quemado (B). En la de neón son los colores tal cual.
#include "res://arte/relieve.gdshaderinc"
uniform sampler2D color : source_color, filter_linear_mipmap;
uniform sampler2D relieve : hint_normal, filter_linear_mipmap;
uniform sampler2D orm : filter_linear_mipmap;
uniform sampler2D luz : filter_linear_mipmap;
uniform int tipo = 0;               // 1 carbón, 2 zombi, 3 hielo, 4 sangre, 5 oro, 6 neón, 7 fantasma
uniform float claro = 1.0;          // los brazos van más oscuros: están muy cerca de la linterna
uniform float cerca = 1.0;          // y se dibujan más cerca de lo que están, para que no se metan en las paredes

varying vec3 lugar;

float azar(vec2 p) {
	return fract(sin(dot(p, vec2(41.31, 289.17))) * 43758.5453);
}

// granos que brillan un momento, según desde dónde se miren
float destellos(vec2 uv, vec3 mira, float cuantos, float raros) {
	vec2 q = uv * cuantos;
	vec2 c = floor(q);
	float a = azar(c);
	float hay = step(raros, azar(c + 3.7));
	float fase = a * 6.283 + mira.x * 23.0 + mira.y * 17.0 + TIME * (0.6 + a);
	return hay * pow(0.5 + 0.5 * sin(fase), 24.0) * smoothstep(0.5, 0.05, length(fract(q) - 0.5));
}

vec3 brasa(float q) {
	return vec3(1.0, 0.20, 0.025) * q * 2.4 + vec3(1.0, 0.62, 0.18) * q * q * q * 2.2;
}

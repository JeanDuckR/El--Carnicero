// Personajes, brazos y armas: todo lo que se mueve con huesos. Lo arma Tipos.gente() (scripts/tipos.gd).
#include "res://arte/relieve.gdshaderinc"
uniform vec4 tinte : source_color = vec4(1.0);
uniform vec4 alumbra : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform sampler2D color : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D relieve : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D orm : filter_linear_mipmap_anisotropic;
uniform float cerca = 1.0;          // los brazos se dibujan más cerca de lo que están, para que no se metan en las paredes

void vertex() {
	Z_CLIP_SCALE = cerca;
}

void fragment() {
	vec3 o = texture(orm, UV).rgb;
	ALBEDO = texture(color, UV).rgb * tinte.rgb;
	AO = o.r;
	ROUGHNESS = o.g;
	METALLIC = o.b;
	EMISSION = alumbra.rgb;
	NORMAL = con_relieve(NORMAL, VERTEX, UV, texture(relieve, UV).rg);
}

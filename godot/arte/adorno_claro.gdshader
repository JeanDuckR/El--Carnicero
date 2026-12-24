shader_type spatial;
render_mode blend_mix, depth_draw_always;
#include "res://arte/adorno.gdshaderinc"

void vertex() {
	lugar = VERTEX;
	Z_CLIP_SCALE = cerca;
}

void fragment() {
	float borde = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 2.0);
	ALBEDO = mix(base, punta, UV.y);
	ROUGHNESS = aspereza;
	SPECULAR = 0.8;
	EMISSION = alumbra * (fuerza * (1.0 - late * (0.5 + 0.5 * sin(TIME * 2.3 + lugar.y * 19.0 + lugar.x * 13.0))) + borde * filo);
	ALPHA = clamp(vidrio + borde * 0.45, 0.0, 1.0);
}

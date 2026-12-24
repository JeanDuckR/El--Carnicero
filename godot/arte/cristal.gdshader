shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back;
// Hielo macizo de las magias (scripts/magia.gd): claro en los filos y en la punta, con grietas y nubes adentro que se corren al mirarlo de costado.
// UV.y va de 0 en la base a 1 en la punta.

uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;

void fragment() {
	vec3 n = normalize(NORMAL);
	float borde = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 2.2);
	vec2 hondo = (n.xy - VIEW.xy) * 0.16;
	float raja = texture(ruido, UV * vec2(0.9, 0.62) + hondo).b;
	float nube = texture(ruido, UV * vec2(0.55, 0.34) + hondo * 1.7 + 0.21).r;
	float claro = clamp(UV.y * 0.55 + raja * 0.55 + nube * 0.45 - 0.22 + borde * 0.35, 0.0, 1.0);
	ALBEDO = mix(vec3(0.055, 0.17, 0.29), vec3(0.80, 0.93, 1.0), claro);
	ROUGHNESS = mix(0.06, 0.30, nube * 0.6 + raja * 0.4);
	SPECULAR = 0.85;
	EMISSION = vec3(0.08, 0.21, 0.32) * (0.18 + borde * 0.9 + raja * 0.35);
	ALPHA = clamp(0.34 + nube * 0.30 + raja * 0.35 + borde * 0.45 + smoothstep(0.55, 1.0, UV.y) * 0.18, 0.0, 0.97);
}

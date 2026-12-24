shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;
// Escarcha sobre el cuerpo de un enemigo frenado o congelado: se dibuja encima de su propia piel y ropa (scripts/magia.gd).

uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform float cuanto = 1.0;        // 0,4 = manchas de escarcha; 1 = helado entero

void vertex() {
	VERTEX += NORMAL * 0.004;
}

void fragment() {
	float n = texture(ruido, UV * 3.0).r * 0.6 + texture(ruido, UV * 8.0 + 0.3).r * 0.4;
	float g = texture(ruido, UV * 6.0).b;
	float borde = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 2.0);
	float k = smoothstep(1.0 - cuanto, 1.32 - cuanto, n);
	ALBEDO = mix(vec3(0.24, 0.48, 0.68), vec3(0.84, 0.94, 1.0), clamp(n * 0.55 + g * 0.35 + borde * 0.4, 0.0, 1.0));
	ROUGHNESS = 0.24;
	EMISSION = vec3(0.07, 0.17, 0.25) * (0.25 + borde) * k;
	ALPHA = clamp(k * (0.52 + 0.30 * g) + borde * (0.30 + 0.45 * cuanto) * k, 0.0, 0.93);
}

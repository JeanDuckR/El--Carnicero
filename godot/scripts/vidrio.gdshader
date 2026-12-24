shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, specular_schlick_ggx, shadows_disabled;
// Vidrio y líquidos de los frascos: casi invisible de frente y marcado en los cantos.
uniform vec4 tinte : source_color = vec4(0.8, 0.96, 0.9, 0.06);
uniform float canto = 0.6;
uniform float luz = 0.0;

void fragment() {
	float f = pow(1.0 - clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0), 2.4);
	ALBEDO = tinte.rgb;
	ALPHA = clamp(tinte.a + f * canto, 0.0, 1.0);
	EMISSION = tinte.rgb * luz;
	ROUGHNESS = 0.06;
	SPECULAR = 0.7;
}

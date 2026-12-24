shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Una pared del torbellino: un embudo sin tapas por donde corren las vetas del viento (scripts/magia.gd). UV.x da la vuelta, UV.y va de 0 abajo a 1 arriba.

uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec3 color : source_color = vec3(0.6, 0.7, 0.66);
uniform vec3 claro : source_color = vec3(0.9, 1.0, 0.96);
uniform float espeso = 1.0;
uniform float rapidez = 1.0;
uniform float mece = 0.16;         // cuánto se dobla
uniform float azar = 0.0;

void vertex() {
	float s = TIME * 2.6 * rapidez + azar * 9.0;
	VERTEX.x += sin(s + UV.y * 3.3) * mece * UV.y;
	VERTEX.z += cos(s * 0.83 + UV.y * 2.5) * mece * UV.y;
}

void fragment() {
	float t = TIME * rapidez + azar;
	float n = texture(ruido, vec2(UV.x + UV.y * 0.75 - t * 1.25, UV.y * 1.55 - t * 0.22)).a;
	float m = texture(ruido, vec2(UV.x * 2.0 + UV.y * 1.10 - t * 1.90, UV.y * 0.60 + t * 0.10)).r;
	float l = texture(ruido, vec2(UV.x * 2.0 + UV.y * 1.60 - t * 2.30, UV.y * 3.10 - t * 0.35)).a;
	float cara = abs(dot(normalize(NORMAL), VIEW));
	float k = smoothstep(0.34, 0.92, n * 0.62 + m * 0.44) * mix(1.0, 0.42, cara);
	float veta = smoothstep(0.80, 0.98, l) * 0.75;
	ALBEDO = mix(color, claro, clamp(veta + k * 0.25, 0.0, 1.0));
	ALPHA = clamp((k + veta * 0.7) * espeso, 0.0, 0.92) * smoothstep(0.0, 0.07, UV.y) * smoothstep(1.0, 0.70, UV.y);
}

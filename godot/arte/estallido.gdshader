shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled, fog_disabled;
// Un globo de fuego que se abolla, se enfría y se deshace en humo (scripts/magia.gd, explosion). La malla es una esfera de radio 1.

uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform float u = 0.0;             // 0 recién nace, 1 ya no queda nada
uniform float azar = 0.0;
varying vec3 d;

float tres(vec3 p, vec3 w) {
	return texture(ruido, p.yz).r * w.x + texture(ruido, p.zx).r * w.y + texture(ruido, p.xy).r * w.z;
}

void vertex() {
	d = normalize(VERTEX);
	vec3 p = d * 0.21 + azar;
	float n = textureLod(ruido, p.xy + p.z * 0.7, 2.0).r * 0.62 + textureLod(ruido, p.yz * 1.9 - p.x + vec2(0.0, -u * 0.22), 2.0).r * 0.38;
	VERTEX = d * (0.66 + 0.52 * n);
}

void fragment() {
	vec3 w = pow(abs(d), vec3(3.0));
	w /= w.x + w.y + w.z;
	vec3 p = d * 0.27 + azar;
	float n = tres(p + vec3(0.0, -u * 0.16, 0.0), w) * 0.6 + tres(p * 2.7 + vec3(u * 0.12, -u * 0.34, 0.0), w) * 0.4;
	float cara = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	float calor = 1.42 - u * 2.15 + (n - 0.5) * 1.55 - (1.0 - cara) * 0.42;
	vec3 c = mix(vec3(0.030, 0.024, 0.022), vec3(0.62, 0.055, 0.006), smoothstep(0.02, 0.34, calor));
	c = mix(c, vec3(1.0, 0.27, 0.02), smoothstep(0.28, 0.66, calor));
	c = mix(c, vec3(1.0, 0.72, 0.22), smoothstep(0.62, 1.04, calor));
	c = mix(c, vec3(1.0, 0.95, 0.80), smoothstep(1.02, 1.50, calor));
	float come = u * 1.34 - 0.24;                         // se abre en jirones
	ALBEDO = c;
	ALPHA = smoothstep(come, come + 0.24, n) * smoothstep(0.10, 0.52, cara + (n - 0.5) * 0.55);     // los bordes se deshilachan
}

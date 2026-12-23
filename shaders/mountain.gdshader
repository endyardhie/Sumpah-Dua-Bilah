shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Punggung gunung berlapis; kaki gunung larut ke kabut.
uniform vec3 peak : source_color = vec3(0.2, 0.26, 0.33);
uniform vec3 haze : source_color = vec3(0.33, 0.405, 0.49);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;

void fragment() {
	float n = texture(noise, UV * vec2(24.0, 2.0)).r;
	float h = clamp(UV.y + (n - 0.5) * 0.25, 0.0, 1.0);
	ALBEDO = mix(haze, peak * (0.85 + 0.3 * n), smoothstep(0.12, 0.95, h));
}

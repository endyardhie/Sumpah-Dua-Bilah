shader_type spatial;
render_mode cull_disabled;
// UV.x: 0 punggung .. 1 mata pedang, UV.y: 0 pangkal .. 1 ujung.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 glint_color : source_color = vec3(1.0);
uniform float glint = 0.0;
uniform float blood = 0.0;

void fragment() {
	float n = texture(noise, UV * vec2(0.6, 2.4)).r;
	float temper = smoothstep(0.60, 0.68, UV.x + (texture(noise, vec2(0.3, UV.y * 1.9)).r - 0.5) * 0.28);
	ALBEDO = mix(vec3(0.46, 0.49, 0.53), vec3(0.80, 0.83, 0.86), temper);
	METALLIC = 0.88;
	ROUGHNESS = mix(0.20, 0.36, temper) + n * 0.08;
	float wet = smoothstep(1.0 - blood * 0.62, 1.05 - blood * 0.55, n * 0.62 + UV.y * 0.42);
	ALBEDO = mix(ALBEDO, vec3(0.16, 0.006, 0.006), wet);
	METALLIC *= 1.0 - wet;
	ALBEDO *= 1.0 - 0.75 * clamp(glint, 0.0, 1.0);
	EMISSION = glint_color * glint * (0.35 + 0.75 * temper);
}

shader_type spatial;
render_mode cull_disabled;
// Lempeng baja kusam di lengan Kaito; goresan bertambah saat terluka.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float scratch = 0.15;

void fragment() {
	float n = texture(noise, UV * vec2(1.2, 0.8)).r;
	float cut = texture(noise, vec2(UV.x * 0.9 + UV.y * 0.35, UV.y * 16.0)).r;
	float line = smoothstep(0.80 - scratch * 0.28, 0.86 - scratch * 0.28, cut) * step(1.0 - scratch * 0.8, n + 0.35);
	ALBEDO = mix(vec3(0.20, 0.215, 0.235) * (0.6 + 0.7 * n), vec3(0.62, 0.64, 0.66), line);
	METALLIC = 0.72;
	ROUGHNESS = mix(0.40 + 0.35 * n, 0.28, line);
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
}

shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(0.74, 0.79, 0.84);
uniform float density = 0.6;
uniform float speed = 0.006;
uniform vec2 tile = vec2(3.0, 1.0);

void fragment() {
	float n = texture(noise, UV * tile + vec2(TIME * speed, 0.0)).r * 0.6
		+ texture(noise, UV * tile * 2.0 - vec2(TIME * speed * 1.7, 0.1)).r * 0.4;
	float edge = smoothstep(0.0, 0.45, UV.y) * smoothstep(1.0, 0.55, UV.y);
	ALBEDO = tint;
	ALPHA = clamp(smoothstep(0.05, 0.85, n) * edge * density, 0.0, 1.0);
}

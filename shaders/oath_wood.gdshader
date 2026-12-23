shader_type spatial;
// Keping kayu sumpah: serat, lingkaran terukir yang terputus, dan sisi yang gosong.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float burnt = 0.0;
varying vec3 p;

void vertex() { p = VERTEX; }

void fragment() {
	float warp = texture(noise, p.xy * vec2(0.35, 0.12)).r;
	float grain = texture(noise, vec2(p.x * 2.6 + warp * 0.5, p.y * 0.10)).r;
	float line = 0.5 + 0.5 * sin((p.x * 9.0 + warp * 7.0) * 6.0);
	vec3 wood = mix(vec3(0.30, 0.150, 0.060), vec3(0.62, 0.36, 0.165), grain * 0.75 + line * 0.25);
	float r = length(p.xy);
	float ring = smoothstep(0.055, 0.035, abs(r - 0.50));
	wood *= 1.0 - 0.80 * ring;
	float edge = texture(noise, p.xy * 0.30 + 0.4).r * 0.9 + texture(noise, p.xy * 1.3).r * 0.25;
	float char = smoothstep(0.10, -0.10, p.y * 0.75 - p.x * 0.35 + edge - 0.42) * burnt;
	ALBEDO = mix(wood, vec3(0.040, 0.031, 0.027) * (0.6 + 0.8 * grain), char * 0.95);
	EMISSION = vec3(1.0, 0.20, 0.03) * smoothstep(0.35, 0.5, char) * smoothstep(0.65, 0.5, char) * 0.16;
	ROUGHNESS = mix(0.6, 1.0, char);
	SPECULAR = mix(0.3, 0.0, char);
}

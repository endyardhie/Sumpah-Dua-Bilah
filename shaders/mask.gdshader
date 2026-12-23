shader_type spatial;
// Topeng arang polos. Hanya satu retakan miring; tidak ada bentuk wajah apa pun.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float crack = 0.5;
varying vec3 p;

float seg(vec2 q, vec2 a, vec2 b) {
	vec2 d = b - a;
	return length(q - a - d * clamp(dot(q - a, d) / dot(d, d), 0.0, 1.0));
}

void vertex() { p = NORMAL; }

void fragment() {
	vec2 q = p.xy + (texture(noise, p.xy * 1.7).r - 0.5) * 0.10;
	float d = seg(q, vec2(0.62, 1.0), vec2(0.40, 0.55));
	d = min(d, seg(q, vec2(0.40, 0.55), vec2(0.52, 0.22)));
	d = min(d, seg(q, vec2(0.52, 0.22), vec2(0.30, -0.10)));
	d = min(d, seg(q, vec2(0.40, 0.55), vec2(0.10, 0.70)) + 0.006);
	d = min(d, mix(1.0, seg(q, vec2(0.30, -0.10), vec2(0.42, -0.75)), step(0.6, crack)));
	float line = 1.0 - smoothstep(0.006, 0.016 + crack * 0.02, d);
	if (p.z > 0.2) line = 0.0;
	float n = texture(noise, p.xy * 0.9 + 0.3).r;
	float grain = texture(noise, p.xy * 5.0).r;
	ALBEDO = mix(vec3(0.085, 0.087, 0.092) * (0.55 + 0.75 * n) * (0.8 + 0.4 * grain), vec3(0.004), line);
	ROUGHNESS = mix(0.42 + 0.3 * n, 1.0, line);
	METALLIC = 0.15;
	RIM = 0.4;
	RIM_TINT = 0.1;
}

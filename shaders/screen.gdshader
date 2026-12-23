shader_type canvas_item;
// Tepi layar menggelap saat HP rendah, semburat saat terkena, dan kilatan saat tangkis sempurna.
uniform float low = 0.0;
uniform float hurt = 0.0;
uniform float flash = 0.0;

void fragment() {
	vec2 q = (UV - 0.5) * vec2(1.05, 1.0);
	float r = length(q) * 1.42;
	float dark = smoothstep(0.62, 1.15, r) * 0.42 + smoothstep(0.80 - low * 0.45, 1.05, r) * low * 0.75;
	float red = smoothstep(0.45, 1.0, r) * hurt * 0.55;
	float white = flash * 0.22;
	float a = max(max(dark, red), white);
	COLOR = vec4(vec3(0.22, 0.01, 0.01) * step(dark, red) * step(white, red) + vec3(0.9, 0.95, 1.0) * step(max(dark, red), white) * step(0.001, white), a);
}

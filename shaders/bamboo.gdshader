shader_type spatial;
varying float tone;
varying float tall;

void vertex() {
	tone = COLOR.r;
	tall = length(MODEL_MATRIX[1].xyz);
}

void fragment() {
	float ring = fract(UV.y * 2.0 * tall / 0.42);
	float node = smoothstep(0.06, 0.0, ring) + smoothstep(0.95, 1.0, ring);
	vec3 green = mix(vec3(0.105, 0.150, 0.075), vec3(0.20, 0.205, 0.105), fract(tone * 7.3));
	ALBEDO = green * tone * (1.0 - 0.55 * node) + vec3(0.09, 0.095, 0.08) * smoothstep(0.10, 0.03, abs(ring - 0.10));
	ROUGHNESS = 0.45;
}

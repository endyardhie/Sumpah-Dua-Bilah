shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// Kain kusam: COLOR.r = seberapa lepas kain itu (0 terpasang, 1 ujung bebas).
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(0.05, 0.053, 0.06);
uniform float sway = 0.05;
uniform float tear : hint_range(0.0, 1.0) = 0.15;
uniform float slit = 0.0;
varying float loose;

void vertex() {
	loose = COLOR.r;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME * 2.6;
	float amp = sway * loose * loose;
	VERTEX.x += (sin(t + w.y * 5.0 + UV.x * 14.0) + 0.5 * sin(t * 2.3 + UV.x * 31.0)) * amp;
	VERTEX.z += (cos(t * 0.8 + w.y * 4.0 + UV.x * 19.0) + 0.6) * amp;
}

void fragment() {
	float n = texture(noise, UV * vec2(3.0, 1.6)).r;
	float fine = texture(noise, UV * vec2(9.0, 2.2)).r;
	// Ujung kain sobek; makin tinggi 'tear' makin banyak yang hilang.
	if (loose > 0.05 && fine * 0.6 + n * 0.4 < tear * loose * 1.05 + 0.12 * step(0.93, loose)) discard;
	float front = abs(UV.x - 0.5);
	if (slit > 0.0 && front < slit * loose * (0.8 + 0.5 * n)) discard;
	float weave = texture(noise, UV * vec2(60.0, 40.0)).r;
	float fold = sin(UV.x * 90.0 + n * 9.0) * 0.5 + 0.5;
	ALBEDO = tint * (0.55 + 0.45 * fold + 0.35 * n) * (0.75 + 0.5 * weave);
	ALBEDO += vec3(0.035, 0.032, 0.028) * smoothstep(0.35, 1.0, loose) * n;
	ROUGHNESS = 0.92;
	SPECULAR = 0.25;
	RIM = 0.25;
	RIM_TINT = 0.2;
	if (!FRONT_FACING) ALBEDO *= 0.35;
}

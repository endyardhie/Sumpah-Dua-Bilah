shader_type sky;
// Jangan pakai TIME di sini: cahaya langit akan dihitung ulang tiap frame dan beban GPU hampir dua kali lipat.
// Langit sebelum fajar: biru dingin, cahaya pucat di cakrawala, bulan tertutup awan tipis.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float moon_edge = 0.99935;
uniform vec3 moon_dir = vec3(-0.35, 0.36, -0.86);

void sky() {
	float h = EYEDIR.y;
	vec3 horizon = vec3(0.33, 0.405, 0.49);
	vec3 mid = vec3(0.125, 0.18, 0.255);
	vec3 top = vec3(0.022, 0.040, 0.075);
	vec3 col = mix(horizon, mid, smoothstep(0.0, 0.28, h));
	col = mix(col, top, smoothstep(0.2, 0.85, h));
	vec2 uv = EYEDIR.xz / (max(h, 0.02) + 0.35);
	float cloud = texture(noise, uv * 0.22).r * 0.65 + texture(noise, uv * 0.61).r * 0.35;
	float veil = smoothstep(0.42, 0.72, cloud) * smoothstep(0.0, 0.2, h);
	float m = dot(EYEDIR, normalize(moon_dir));
	float glow = pow(max(m, 0.0), 40.0) * 0.16 + pow(max(m, 0.0), 420.0) * 0.40;
	float disc = smoothstep(moon_edge - (1.0 - moon_edge) * 0.03 - 0.0001, moon_edge + 0.0001, m) * 1.5;
	disc *= 0.62 + 0.38 * smoothstep(0.30, 0.62, texture(noise, EYEDIR.xy * 1.9 + 0.17).r);
	col = mix(col, vec3(0.22, 0.275, 0.35) * (0.55 + glow), veil * 0.55);
	col += vec3(0.80, 0.88, 1.0) * (glow + disc * (1.0 - veil * 0.7));
	COLOR = mix(col, horizon * 0.92, smoothstep(0.02, -0.10, h));
}

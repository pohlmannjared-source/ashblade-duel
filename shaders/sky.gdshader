shader_type sky;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform vec3 moon_dir = vec3(-0.35, 0.35, -0.86);
uniform vec3 low_col = vec3(0.115, 0.135, 0.175);
uniform vec3 top_col = vec3(0.010, 0.016, 0.034);
uniform vec3 warm = vec3(0.10, 0.045, 0.03);
uniform vec3 halo_col = vec3(0.62, 0.70, 0.85);
uniform vec3 cloud_col = vec3(0.045, 0.055, 0.08);
uniform vec3 cloud_lit = vec3(0.42, 0.46, 0.55);
uniform float cover = 0.0;
uniform float disc = 1.0;        // 1 = moon and stars, 0 = only the glow
void sky() {
	vec3 d = EYEDIR; float h = clamp(d.y, 0.0, 1.0);
	vec3 col = mix(low_col, top_col, pow(h, 0.42));
	col += warm * pow(1.0 - h, 9.0) * clamp(0.6 - d.z, 0.0, 1.0);
	float m = dot(d, normalize(moon_dir));
	vec2 uv = d.xz / (d.y + 0.22);
	float c = texture(noise, uv * 0.055).r * 0.6 + texture(noise, uv * 0.16 + 0.3).g * 0.4;
	c = smoothstep(0.42 - cover, 0.72 - cover * 0.6, c) * smoothstep(0.0, 0.18, d.y);
	float moon = smoothstep(0.99755, 0.99790, m) * disc;
	float cr = texture(noise, d.xy * 6.0).g;
	vec3 mc = vec3(1.0, 0.95, 0.84) * mix(0.62, 1.15, cr) * 1.7;
	float halo = pow(max(m, 0.0), 260.0) * 0.42 + pow(max(m, 0.0), 22.0) * 0.16;
	col += halo_col * halo;
	if (AT_CUBEMAP_PASS) { col += vec3(0.8, 0.85, 1.0) * pow(max(m, 0.0), 60.0) * 1.2; }
	else {
		vec2 sv = floor(d.xz / (d.y + 0.3) * 190.0); float s = fract(sin(dot(sv, vec2(12.98, 78.23))) * 43758.5);
		col += vec3(step(0.9975, s)) * 0.35 * h * (1.0 - moon) * disc;
		col = mix(col, mc, moon);
	}
	vec3 cc = cloud_col + cloud_lit * (pow(max(m, 0.0), 14.0) * 0.55);
	col = mix(col, cc, c * 0.78);
	COLOR = col;
}

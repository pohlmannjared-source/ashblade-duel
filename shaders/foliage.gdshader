shader_type spatial;
// Leaf and needle cards that move with the wind
render_mode cull_disabled, depth_prepass_alpha;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform vec3 col_a : source_color = vec3(0.2, 0.3, 0.08);
uniform vec3 col_b : source_color = vec3(0.1, 0.2, 0.05);
uniform vec3 through : source_color = vec3(0.2, 0.3, 0.05);
uniform float sway = 0.12;
uniform float frost = 0.0;
varying float tint;
void vertex() {
	float h = clamp(VERTEX.y * 0.12, 0.0, 1.4); float ph = VERTEX.x * 0.35 + VERTEX.z * 0.27;
	VERTEX.x += (sin(TIME * 1.1 + ph) + 0.4 * sin(TIME * 3.7 + ph * 5.0)) * sway * h; VERTEX.z += cos(TIME * 0.9 + ph * 1.3) * sway * 0.7 * h; VERTEX.y += sin(TIME * 2.9 + ph * 9.0) * sway * 0.12 * h;
	tint = fract(sin(dot(floor(VERTEX.xz * 1.5), vec2(12.98, 78.23))) * 437.58);
}
void fragment() {
	vec4 t = texture(tex, UV); ALPHA = t.a; ALPHA_SCISSOR_THRESHOLD = 0.42;
	vec3 c = mix(col_a, col_b, tint) * (0.6 + 0.5 * t.r);
	ALBEDO = mix(c, vec3(0.74, 0.79, 0.86), frost * smoothstep(0.35, 0.75, t.g + 0.25 * tint)); ROUGHNESS = 0.7; SPECULAR = 0.3; BACKLIGHT = through;
}

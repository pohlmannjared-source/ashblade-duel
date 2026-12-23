shader_type spatial;
// Backdrop of the select screen: player 1's red against player 2's blue, split by a slanted seam of light
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable;
uniform float lock1 = 0.0;
uniform float lock2 = 0.0;
void fragment() {
	vec2 p = vec2((UV.x - 0.5) * 12.0, (0.5 - UV.y) * 6.4);
	float seam = p.x - p.y * 0.32;
	float side = smoothstep(-0.05, 0.05, seam);
	float n = texture(noise, p * vec2(0.05, 0.10) + vec2(TIME * 0.02, -TIME * 0.035)).r;
	float n2 = texture(noise, p * vec2(0.11, 0.05) - vec2(TIME * 0.03, TIME * 0.012)).r;
	float smoke = smoothstep(0.30, 0.85, n * 0.6 + n2 * 0.5);
	float streak = smoothstep(0.80, 1.0, sin((p.x - p.y * 0.32) * 7.0 + (side * 2.0 - 1.0) * TIME * 0.9) * 0.5 + 0.5) * 0.10;
	vec3 red = mix(vec3(0.050, 0.006, 0.006), vec3(0.62, 0.055, 0.025), smoke) + vec3(0.8, 0.12, 0.05) * streak;
	vec3 blue = mix(vec3(0.005, 0.012, 0.045), vec3(0.03, 0.17, 0.60), smoke) + vec3(0.08, 0.30, 0.9) * streak;
	red *= 1.0 + 1.6 * lock1; blue *= 1.0 + 1.6 * lock2;
	float glow = exp(-abs(length(vec2(abs(p.x) - 1.7, p.y * 0.8))) * 1.1);
	vec3 col = mix(red, blue, side) * (0.16 + 0.50 * glow);
	col += vec3(1.0, 0.82, 0.55) * (0.035 / (abs(seam) + 0.035)) * (0.5 + 0.35 * n2);
	ALBEDO = col;
}

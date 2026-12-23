shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D noise : repeat_enable;
void fragment() {
	// UV.x: 0 = oldest, 1 = newest. UV.y: 0 = hilt, 1 = tip
	float n = texture(noise, vec2(UV.x * 0.9, UV.y * 0.35)).g;
	float edge = smoothstep(0.0, 0.9, UV.y) * (1.0 - smoothstep(0.985, 1.0, UV.y));
	float a = pow(UV.x, 1.6) * mix(edge * 0.35, 1.0, smoothstep(0.88, 0.97, UV.y) * 0.9) * mix(0.5, 1.2, n);
	ALBEDO = COLOR.rgb * a * COLOR.a * 1.7 + vec3(pow(UV.x, 5.0) * smoothstep(0.8, 1.0, UV.y) * 0.5 * COLOR.a);
}

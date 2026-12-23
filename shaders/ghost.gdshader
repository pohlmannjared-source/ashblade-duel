shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, cull_back, shadows_disabled;
uniform vec3 tint : source_color = vec3(0.5, 0.8, 1.0);
uniform float alpha = 0.0;
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	ALBEDO = tint * (0.05 + f * 1.1) * alpha;
}

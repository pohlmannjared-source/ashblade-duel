shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;
// The ground to take: a thin ring that fills up clockwise
uniform float fill = 0.0;
uniform vec4 col : source_color = vec4(1.0);
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float r = length(p); float a = fract(atan(p.x, -p.y) / 6.28318 + 1.0);
	float edge = smoothstep(0.03, 0.0, abs(r - 0.955)); float w = fwidth(r) * 1.5;
	float band = smoothstep(0.86 - w, 0.86, r) * (1.0 - smoothstep(0.93, 0.93 + w, r)) * step(a, fill) * step(0.001, fill);
	float glow = (1.0 - smoothstep(0.93, 0.95, r)) * smoothstep(0.2, 0.95, r) * (0.05 + 0.03 * sin(TIME * 2.5));
	ALBEDO = col.rgb * (edge * 0.8 + band * 1.6 + glow); ALPHA = clamp(edge + band + glow * 3.0, 0.0, 1.0);
}

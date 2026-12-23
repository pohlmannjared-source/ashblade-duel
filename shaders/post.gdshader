shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
uniform float pulse = 0.0;   // veilstep: drains colour, darkens the edges
uniform float hurt = 0.0;
void fragment() {
	vec2 c = SCREEN_UV - 0.5; float r = length(c * vec2(1.0, 0.85));
	vec2 off = c * (0.0012 + 0.010 * pulse) * smoothstep(0.1, 0.7, r) * 2.0;
	vec3 col = vec3(texture(screen, SCREEN_UV + off).r, texture(screen, SCREEN_UV).g, texture(screen, SCREEN_UV - off).b);
	float l = dot(col, vec3(0.3, 0.59, 0.11));
	col = mix(col, vec3(l) * vec3(0.86, 0.95, 1.12), pulse * 0.8);
	col *= 1.0 - smoothstep(0.38, 0.85, r) * (0.50 + 0.4 * pulse);
	col = mix(col, vec3(0.35, 0.0, 0.0), hurt * smoothstep(0.30, 0.75, r) * 0.6);
	COLOR = vec4(col, 1.0);
}

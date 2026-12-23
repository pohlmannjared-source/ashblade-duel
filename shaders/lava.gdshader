shader_type spatial;
// Molten metal: dark crust drifting over a bright flow
render_mode cull_disabled;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform float crust = 0.55;
uniform float glow = 3.0;
uniform vec2 flow = vec2(0.012, 0.02);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz * 0.07 + vec2(wp.y * 0.05);
	vec2 w = vec2(texture(noise, p * 0.6 + TIME * flow).g, texture(noise, p * 0.6 - TIME * flow.yx + 0.4).g) - 0.5;
	float n = texture(noise, p + w * 0.22 + TIME * flow * 0.6).r;
	float f = texture(noise, p * 3.7 + w * 0.3 - TIME * flow).b;
	float hot = 1.0 - smoothstep(0.0, 0.16, abs(n - 0.5) - 0.02 * f);
	hot = max(hot * (0.7 + 0.6 * f), smoothstep(crust, crust + 0.28, n + 0.16 * (f - 0.5)));
	hot = max(hot, 1.0 - clamp(crust * 1.6, 0.0, 1.0));
	vec3 c = mix(vec3(0.55, 0.03, 0.0), vec3(1.0, 0.30, 0.035), smoothstep(0.1, 0.7, hot)); c = mix(c, vec3(1.0, 0.68, 0.22), smoothstep(0.75, 1.25, hot));
	ALBEDO = vec3(0.022, 0.017, 0.016) * (0.5 + f); ROUGHNESS = 0.95; SPECULAR = 0.05;
	EMISSION = c * hot * hot * glow * (0.9 + 0.1 * sin(TIME * 1.3 + wp.x * 0.4 + wp.z * 0.3));
}

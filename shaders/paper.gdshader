shader_type spatial;
// Lu Yan's double: folded out of paper, flat facets, inked edges, a few brush strokes
render_mode cull_disabled;
varying vec3 at;
void vertex() { at = VERTEX; }
void fragment() {
	vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	if (dot(n, VIEW) < 0.0) { n = -n; }
	NORMAL = normalize(mix(NORMAL, n, 0.75));
	float edge = pow(1.0 - clamp(abs(dot(normalize(NORMAL), VIEW)), 0.0, 1.0), 2.5);
	float s = sin(at.y * 38.0 + sin(at.x * 23.0) * 2.0 + sin(at.y * 7.0) * 3.0) * sin(at.x * 31.0 + at.z * 19.0);
	float ink = smoothstep(0.62, 0.74, s) * smoothstep(0.1, 0.5, sin(at.y * 5.0 + at.z * 3.0));
	vec3 c = mix(vec3(0.50, 0.46, 0.37), vec3(0.05, 0.04, 0.05), clamp(edge * 0.9, 0.0, 1.0));
	ALBEDO = mix(c, vec3(0.30, 0.03, 0.02), ink * 0.9);
	ROUGHNESS = 0.95; SPECULAR = 0.1;
}

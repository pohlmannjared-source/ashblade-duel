shader_type spatial;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 emissive : source_color = vec3(0.0);
uniform float emissive_energy = 0.0;
instance uniform float heat = 0.35;
instance uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 0.0);
void fragment() {
	float r = min(length(UV - vec2(0.707, 0.297)), length(UV - vec2(0.293, 0.700)));
	vec3 c = texture(albedo_tex, UV).rgb; float iris = smoothstep(0.118, 0.104, r); float l = dot(c, vec3(0.333));
	ALBEDO = mix(c * 0.72, l * tint * 1.6, iris); ROUGHNESS = 0.06; SPECULAR = 0.6; CLEARCOAT = 1.0; CLEARCOAT_ROUGHNESS = 0.03;
	EMISSION = emissive * emissive_energy * iris * smoothstep(0.030, 0.045, r) * (0.3 + l);
}

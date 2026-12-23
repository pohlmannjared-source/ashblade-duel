shader_type spatial;
render_mode cull_disabled;
// Locks of hair cut out of flat strips. Texture: r light and dark strands, g depth, b root to tip, a cover.
uniform sampler2D strands : filter_linear_mipmap_anisotropic;
uniform vec3 root_color : source_color = vec3(0.01);
uniform vec3 tip_color : source_color = vec3(0.05);
uniform vec3 shine : source_color = vec3(0.3);
uniform float roughness = 0.46;
uniform float cut = 0.36;
uniform bool solid = false;
uniform bool picture = false; // brows and lashes: plain colour, cover from the picture
instance uniform float heat = 0.35;
instance uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 0.0);
void fragment() {
	float ao = clamp((fract(UV2.x) - 0.02) / 0.96, 0.0, 1.0);
	vec4 t = texture(strands, UV);
	float mip = textureQueryLod(strands, UV).x;
	if (picture) { ALBEDO = mix(root_color, tip_color, t.r); ROUGHNESS = 0.7; SPECULAR = 0.2; ALPHA = t.a * 1.15; ALPHA_SCISSOR_THRESHOLD = 0.42; }
	else {
		vec3 c = mix(root_color, tip_color, clamp(t.b * 0.55 + t.r * 0.5, 0.0, 1.0)) * mix(0.45, 1.15, t.g) * mix(0.55, 1.1, t.r);
		ALBEDO = c * mix(0.35, 1.0, ao);
		ROUGHNESS = clamp(roughness + (0.5 - t.r) * 0.25, 0.12, 1.0); SPECULAR = 0.30;
		ANISOTROPY = 0.6; ANISOTROPY_FLOW = vec2(0.0, 1.0);
		float f = pow(1.0 - abs(dot(NORMAL, VIEW)), 3.0);
		ALBEDO += shine * f * 0.10 * t.r;
		BACKLIGHT = tip_color * 0.5;
		if (!solid) { ALPHA = clamp(t.a * (1.0 + max(mip, 0.0) * 0.30), 0.0, 1.0); ALPHA_SCISSOR_THRESHOLD = cut; }
	}
	AO = ao; AO_LIGHT_AFFECT = 0.4;
	EMISSION = flash_color.rgb * flash_color.a * 0.25;
}

shader_type spatial;
// Bare skin: a painted picture of real skin, fine relief, light that bleeds a little through ears, nose and fingers.
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D detail_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D detail_d : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 blood : source_color = vec3(0.55, 0.12, 0.07);
uniform float roughness = 0.46;
uniform float pores = 0.35;
uniform float relief_depth = 1.0;
uniform float saturation = 1.0;
instance uniform float heat = 0.35;
instance uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 0.0);
void fragment() {
	float ao = clamp((fract(UV2.x) - 0.02) / 0.96, 0.0, 1.0);
	vec3 c = texture(albedo_tex, UV).rgb; float l = dot(c, vec3(0.3, 0.55, 0.15));
	c = mix(vec3(l), c, saturation) * tint;
	vec3 d = texture(detail_d, UV * 34.0).rgb;
	c *= mix(vec3(1.0), vec3(0.62, 0.42, 0.38), (1.0 - ao) * 0.8); // creases go red-brown, not grey
	ALBEDO = c * (0.94 + 0.12 * d.b);
	vec3 a = texture(relief, UV).rgb * 2.0 - 1.0; vec3 b = texture(detail_n, UV * 34.0).rgb * 2.0 - 1.0;
	NORMAL_MAP = normalize(vec3(a.xy * relief_depth + b.xy * pores, 1.0)) * 0.5 + 0.5;
	ROUGHNESS = clamp(roughness + (d.g - 0.5) * 0.22 + (1.0 - ao) * 0.2, 0.2, 1.0);
	SPECULAR = 0.36;
	SSS_STRENGTH = 0.16;
	BACKLIGHT = blood * 0.07;
	AO = ao; AO_LIGHT_AFFECT = 0.3;
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	ALBEDO += c * f * 0.2;
	EMISSION = flash_color.rgb * flash_color.a * (0.05 + 1.5 * f);
}

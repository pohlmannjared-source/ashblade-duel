shader_type spatial;
// Shared character surface. UV2.x = trim level (0-20) + baked AO, UV2.y = 1 - edge wear.
uniform vec3 base_color : source_color = vec3(0.2);
uniform vec3 trim_color : source_color = vec3(0.6, 0.45, 0.2);
uniform vec3 wear_color : source_color = vec3(0.6);
uniform vec3 dirt_color : source_color = vec3(0.06, 0.05, 0.04);
uniform sampler2D detail_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D detail_d : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float uv_scale = 6.0;
uniform float normal_strength = 1.0;
uniform float metallic : hint_range(0, 1) = 0.0;
uniform float trim_metal : hint_range(0, 1) = 0.0;
uniform float roughness : hint_range(0, 1) = 0.7;
uniform float rough_var = 0.5;
uniform float wear : hint_range(0, 2) = 0.3;
uniform float variation = 0.35;
uniform float sheen = 0.0;
uniform float transmission = 0.0;
uniform vec3 emissive : source_color = vec3(0.0);
uniform float emissive_energy = 0.0;
uniform bool eye = false;
uniform bool use_pattern = false;
uniform bool use_heat = false;
instance uniform float heat = 0.35; // how hot the burning parts of Hei Yan and Bai He are
instance uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 0.0);

void fragment() {
	vec2 uv = UV * uv_scale;
	vec3 d = texture(detail_d, uv).rgb;
	float ao = clamp((fract(UV2.x) - 0.02) / 0.96, 0.0, 1.0);
	float m = floor(UV2.x) / 20.0;
	float edge = clamp(1.0 - UV2.y, 0.0, 1.0);
	vec3 col = base_color;
	float met = metallic;
	float rgh = roughness + (d.g - 0.5) * rough_var;
	if (eye) {
		vec3 iris = trim_color * (0.5 + 0.5 * m);
		col = m < 0.25 ? base_color : (m < 0.75 ? iris : vec3(0.004));
		rgh = 0.08;
	} else {
		float p = use_pattern ? d.b * m : m;
		col = mix(col, trim_color, p);
		met = mix(met, trim_metal, p);
		col *= 1.0 + (d.b - 0.5) * variation * (use_pattern ? 0.0 : 1.0);
		col *= mix(0.55, 1.08, d.r);
		float w = clamp((edge * 1.7 - 0.25 + (d.b - 0.5) * 0.5) * wear, 0.0, 1.0);
		col = mix(col, wear_color, w);
		rgh = mix(rgh, rgh * 0.7, w);
		float dirt = smoothstep(0.32, 0.02, ao);
		col = mix(col, dirt_color * (0.5 + base_color), dirt * 0.75);
		rgh = mix(rgh, 0.9, dirt * 0.6);
	}
	ALBEDO = col * mix(0.45, 1.0, ao);
	METALLIC = met;
	ROUGHNESS = clamp(rgh, 0.05, 1.0);
	SPECULAR = 0.45;
	NORMAL_MAP = texture(detail_n, uv).rgb;
	NORMAL_MAP_DEPTH = normal_strength;
	AO = ao;
	AO_LIGHT_AFFECT = 0.45;
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	ALBEDO += base_color * f * sheen;
	BACKLIGHT = base_color * transmission;
	EMISSION = emissive * emissive_energy * (use_heat ? heat : 1.0) + flash_color.rgb * flash_color.a * (0.05 + 1.5 * f);
}

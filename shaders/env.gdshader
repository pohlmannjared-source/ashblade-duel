shader_type spatial;
// Arena surfaces. UV in metres, UV2.x = baked AO.
uniform vec3 base_color : source_color = vec3(0.4);
uniform vec3 second_color : source_color = vec3(0.2);
uniform sampler2D detail_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D detail_d : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform float uv_scale = 0.3;
uniform float normal_strength = 1.0;
uniform float metallic = 0.0;
uniform float roughness = 0.8;
uniform float moss = 0.0;
uniform float wet = 0.0;
uniform vec3 moss_color = vec3(0.045, 0.06, 0.028);
uniform float snow = 0.0;       // how much snow lies on what faces up
uniform float heat = 0.0;       // glow from below, for things standing over molten metal
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 uv = UV * uv_scale;
	vec3 d = texture(detail_d, uv).rgb;
	vec3 n = texture(noise, wp.xz * 0.043 + wp.y * 0.03).rgb;
	float ao = clamp((fract(UV2.x) - 0.02) / 0.96, 0.0, 1.0);
	vec3 col = mix(second_color, base_color, clamp(d.b * 1.1 + (n.r - 0.5) * 0.9, 0.0, 1.0)) * mix(0.35, 1.1, d.r);
	float up = clamp((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y, 0.0, 1.0);
	float ms = moss * smoothstep(0.52, 0.72, n.g + (1.0 - d.r) * 0.35 + (1.0 - ao) * 0.2) * up;
	col = mix(col, moss_color * (0.6 + n.b), ms);
	float w = wet * smoothstep(0.42, 0.62, n.r + (0.5 - d.r) * 0.30);
	col *= mix(1.0, 0.45, w);
	float sn = snow > 0.0 ? smoothstep(1.02 - snow, 1.22 - snow, n.g * 0.75 + (1.0 - d.r) * 0.22 + 0.10 * (1.0 - ao)) * smoothstep(0.50, 0.78, up) : 0.0;
	col = mix(col, vec3(0.70, 0.76, 0.84) * (0.9 + 0.2 * n.b), sn); w *= 1.0 - sn;
	ALBEDO = col * mix(0.4, 1.0, ao);
	EMISSION = vec3(1.0, 0.20, 0.03) * heat * smoothstep(1.0, -4.0, wp.y) * (0.3 + 0.7 * d.r);
	METALLIC = metallic * (1.0 - sn);
	ROUGHNESS = clamp(mix(roughness + (d.g - 0.5) * 0.4, 0.10, w * smoothstep(0.25, 0.6, 1.0 - d.g * 0.55)), 0.06, 1.0);
	ROUGHNESS = mix(ROUGHNESS, 0.82, sn);
	NORMAL_MAP = texture(detail_n, uv).rgb;
	NORMAL_MAP_DEPTH = normal_strength * mix(1.0, 0.25, w);
	AO = ao; AO_LIGHT_AFFECT = 0.3;
	SPECULAR = 0.5;
}

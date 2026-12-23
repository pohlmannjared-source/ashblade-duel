class_name Arena extends Node3D
## Moonlit temple court: materials, light, fog, drifting leaves, quality presets.
const T := "res://assets/textures/"
var env: Environment
var sun: DirectionalLight3D
var lamps: Array[OmniLight3D] = []
var leaves: GPUParticles3D
var mist: Array = []
var _t := 0.0

const DEFS := {
	floor = {base = Color(0.27, 0.275, 0.29), second = Color(0.125, 0.13, 0.145), tex = "stone", uv = 0.18, n = 1.1, rough = 0.72, wet = 0.9, moss = 0.25},
	stone = {base = Color(0.38, 0.37, 0.36), second = Color(0.19, 0.19, 0.2), tex = "rock", uv = 0.7, n = 1.0, rough = 0.85, moss = 0.6, wet = 0.2},
	ground = {base = Color(0.12, 0.105, 0.08), second = Color(0.055, 0.05, 0.042), tex = "rock", uv = 0.25, n = 1.3, rough = 0.95, moss = 0.8},
	bronze = {base = Color(0.36, 0.23, 0.11), second = Color(0.10, 0.14, 0.12), tex = "metal", uv = 0.8, n = 0.8, rough = 0.42, met = 0.9},
	gilt = {base = Color(0.6, 0.38, 0.14), second = Color(0.4, 0.22, 0.07), tex = "metal", uv = 1.0, n = 0.5, rough = 0.35, met = 1.0},
	roof = {base = Color(0.085, 0.10, 0.115), second = Color(0.045, 0.05, 0.06), tex = "rock", uv = 0.5, n = 0.6, rough = 0.55, moss = 0.3, wet = 0.4},
	redwood = {base = Color(0.24, 0.05, 0.035), second = Color(0.10, 0.028, 0.022), tex = "wood", uv = 0.6, n = 0.7, rough = 0.55},
	wood = {base = Color(0.12, 0.075, 0.045), second = Color(0.05, 0.032, 0.02), tex = "wood", uv = 0.4, n = 1.0, rough = 0.8},
	banner = {base = Color(0.33, 0.02, 0.02), second = Color(0.16, 0.012, 0.014), tex = "fabric", uv = 1.2, n = 0.6, rough = 0.9},
	rock = {base = Color(0.24, 0.24, 0.245), second = Color(0.10, 0.10, 0.108), tex = "rock", uv = 0.3, n = 1.6, rough = 0.85, moss = 0.8, wet = 0.4},
	peak = {base = Color(0.10, 0.12, 0.15), second = Color(0.05, 0.06, 0.08), tex = "rock", uv = 0.12, n = 1.5, rough = 1.0},
	bark = {base = Color(0.13, 0.095, 0.07), second = Color(0.05, 0.038, 0.03), tex = "wood", uv = 1.4, n = 1.6, rough = 0.95, moss = 0.4},
}

func _ready() -> void:
	var a: Node3D = load("res://assets/models/arena.glb").instantiate(); add_child(a)
	var noise: Texture2D = load(T + "noise.png")
	for mi: MeshInstance3D in a.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var n := mi.mesh.surface_get_material(i).resource_name.get_slice(".", 0); var m: Material
			if DEFS.has(n):
				var d: Dictionary = DEFS[n]; var s := ShaderMaterial.new(); s.shader = load("res://shaders/env.gdshader")
				s.set_shader_parameter("noise", noise); s.set_shader_parameter("detail_n", load(T + d.tex + "_n.png")); s.set_shader_parameter("detail_d", load(T + d.tex + "_d.png"))
				for k in [["base", "base_color"], ["second", "second_color"], ["uv", "uv_scale"], ["n", "normal_strength"], ["rough", "roughness"], ["met", "metallic"], ["moss", "moss"], ["wet", "wet"]]:
					if d.has(k[0]): s.set_shader_parameter(k[1], d[k[0]])
				m = s
			elif n == "leaf":
				var l := StandardMaterial3D.new(); l.albedo_texture = load(T + "fx_leaf.png"); l.albedo_color = Color(0.42, 0.045, 0.02); l.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; l.alpha_scissor_threshold = 0.5; l.cull_mode = BaseMaterial3D.CULL_DISABLED; l.backlight_enabled = true; l.backlight = Color(0.35, 0.05, 0.02); l.roughness = 0.8; m = l
			else:
				var e := StandardMaterial3D.new(); e.emission_enabled = true
				var c: Color = {lamp = Color(1.0, 0.50, 0.17), lamp_red = Color(1.0, 0.16, 0.05), paper = Color(1.0, 0.48, 0.18)}.get(n, Color.WHITE)
				e.albedo_color = c * 0.4; e.emission = c; e.emission_energy_multiplier = {lamp = 5.0, lamp_red = 2.2, paper = 0.9}.get(n, 1.0); m = e
			mi.set_surface_override_material(i, m)
	var moon := Vector3(-0.42, 0.50, -0.76).normalized()
	sun = DirectionalLight3D.new(); add_child(sun); sun.look_at_from_position(moon * 10, Vector3.ZERO)
	sun.light_color = Color(0.66, 0.77, 1.0); sun.light_energy = 2.1; sun.shadow_enabled = true; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 30; sun.directional_shadow_split_1 = 0.28; sun.shadow_blur = 1.3; sun.light_angular_distance = 0.0; sun.shadow_bias = 0.05
	var fill := DirectionalLight3D.new(); add_child(fill); fill.look_at_from_position(Vector3(0.5, 0.45, 0.8) * 10, Vector3.ZERO); fill.light_color = Color(1.0, 0.80, 0.62); fill.light_energy = 0.62; fill.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	for p in [Vector3(9.62, 1.9, 9.62), Vector3(9.62, 1.9, -9.62), Vector3(-9.62, 1.9, -9.62), Vector3(-9.62, 1.9, 9.62), Vector3(0, 3.0, -15.0), Vector3(0, 3.3, 14.6)]:
		var o := OmniLight3D.new(); o.position = p * Vector3(0.95, 1, 0.95); o.light_color = Color(1.0, 0.50, 0.20); o.light_energy = 4.6; o.omni_range = 11.0; o.omni_attenuation = 1.4; add_child(o); lamps.append(o)
	var we := WorldEnvironment.new(); env = Environment.new(); we.environment = env; add_child(we)
	var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/sky.gdshader"); sm.set_shader_parameter("noise", noise); sm.set_shader_parameter("moon_dir", Vector3(-0.30, 0.33, -0.89))
	var sky := Sky.new(); sky.sky_material = sm; sky.radiance_size = Sky.RADIANCE_SIZE_128; sky.process_mode = Sky.PROCESS_MODE_QUALITY
	env.background_mode = Environment.BG_SKY; env.sky = sky; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.40, 0.48, 0.66); env.ambient_light_energy = 0.62; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_exposure = 1.45; env.tonemap_agx_contrast = 1.35
	env.fog_enabled = true; env.fog_light_color = Color(0.16, 0.19, 0.25); env.fog_density = 0.0085; env.fog_sky_affect = 0.0; env.fog_height = -1.0; env.fog_height_density = 0.10; env.fog_aerial_perspective = 0.25
	env.glow_enabled = true; env.glow_intensity = 0.55; env.glow_bloom = 0.04; env.glow_hdr_threshold = 1.1; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.adjustment_enabled = true; env.adjustment_saturation = 1.08; env.adjustment_contrast = 1.05
	env.ssao_radius = 0.9; env.ssao_intensity = 1.8
	var pr := ReflectionProbe.new(); pr.size = Vector3(60, 24, 60); pr.position = Vector3(0, 2.2, 0); pr.update_mode = ReflectionProbe.UPDATE_ONCE; pr.interior = false; pr.cull_mask = 1; pr.ambient_mode = ReflectionProbe.AMBIENT_DISABLED; pr.intensity = 0.9; add_child(pr)
	leaves = GPUParticles3D.new(); leaves.amount = 160; leaves.lifetime = 9.0; leaves.preprocess = 9.0; leaves.visibility_aabb = AABB(Vector3(-20, -8, -20), Vector3(40, 16, 40)); leaves.position = Vector3(0, 6, 0)
	var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents = Vector3(17, 2.5, 17); pm.gravity = Vector3(0.12, -0.12, 0.05); pm.direction = Vector3(1, -0.6, 0.4); pm.initial_velocity_min = 0.3; pm.initial_velocity_max = 0.9; pm.spread = 30
	pm.particle_flag_rotate_y = true; pm.angle_max = 360; pm.angular_velocity_min = -160; pm.angular_velocity_max = 160; pm.scale_min = 0.5; pm.scale_max = 1.1; pm.turbulence_enabled = true; pm.turbulence_noise_strength = 0.5; pm.turbulence_noise_scale = 3.0; leaves.process_material = pm
	var lq := QuadMesh.new(); lq.size = Vector2(0.11, 0.11); var lm := StandardMaterial3D.new(); lm.albedo_texture = load(T + "fx_leaf.png"); lm.albedo_color = Color(0.5, 0.06, 0.02); lm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; lm.cull_mode = BaseMaterial3D.CULL_DISABLED; lm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; lq.material = lm; leaves.draw_pass_1 = lq; leaves.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(leaves)
	var mp := GPUParticles3D.new(); mp.amount = 26; mp.lifetime = 14; mp.preprocess = 14; mp.position = Vector3(0, 0.25, 0); mp.visibility_aabb = AABB(Vector3(-24, -3, -24), Vector3(48, 8, 48)); mp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mm := ParticleProcessMaterial.new(); mm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING; mm.emission_ring_axis = Vector3.UP; mm.emission_ring_radius = 20; mm.emission_ring_inner_radius = 10; mm.emission_ring_height = 0.4; mm.gravity = Vector3.ZERO; mm.direction = Vector3(1, 0, 0.3); mm.initial_velocity_min = 0.2; mm.initial_velocity_max = 0.5; mm.angle_max = 360; mm.scale_min = 0.8; mm.scale_max = 1.8
	var gr := Gradient.new(); gr.offsets = PackedFloat32Array([0, 0.3, 0.7, 1]); gr.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)]); var gt := GradientTexture1D.new(); gt.gradient = gr; mm.color_ramp = gt; mp.process_material = mm
	var mq := QuadMesh.new(); mq.size = Vector2(6, 3); var mmt := StandardMaterial3D.new(); mmt.albedo_texture = load(T + "fx_smoke.png"); mmt.albedo_color = Color(0.30, 0.36, 0.46, 0.13); mmt.vertex_color_use_as_albedo = true; mmt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mmt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mmt.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; mmt.proximity_fade_enabled = true; mmt.proximity_fade_distance = 1.2; mq.material = mmt; mp.draw_pass_1 = mq; add_child(mp); mist.append(mp)

func _process(dt: float) -> void:
	_t += dt
	for i in lamps.size(): lamps[i].light_energy = 4.6 * (1.0 + 0.10 * sin(_t * 9.0 + i * 2.1) + 0.07 * sin(_t * 23.0 + i))

## 0 = Performance, 1 = Balanced, 2 = High
func set_quality(q: int) -> void:
	var vp := get_viewport()
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2 if q < 2 else Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = [0.59, 0.77, 1.0][q]
	vp.use_taa = q == 2
	env.ssao_enabled = q >= 1
	env.volumetric_fog_enabled = q == 2; env.volumetric_fog_density = 0.014; env.volumetric_fog_albedo = Color(0.62, 0.72, 0.9); env.volumetric_fog_length = 48.0; env.volumetric_fog_anisotropy = 0.55; env.volumetric_fog_ambient_inject = 0.15; env.volumetric_fog_sky_affect = 0.0
	vp.mesh_lod_threshold = [2.0, 1.4, 1.0][q]
	RenderingServer.directional_shadow_atlas_set_size([1024, 2048, 3072][q], true)
	leaves.amount_ratio = [0.4, 0.8, 1.0][q]
	for m in mist: m.visible = q >= 1

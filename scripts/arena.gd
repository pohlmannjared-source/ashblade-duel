class_name Arena extends Node3D
## The maps: materials, light, sky, fog, weather and quality presets. Every map has the same flat fighting circle.
const T := "res://assets/textures/"
var env: Environment
var sun: DirectionalLight3D
var lamps: Array = []
var leaves: GPUParticles3D
var mist: Array = []
var at := -1                        ## the map on show
var _built := {}
var _we := WorldEnvironment.new()
var _q := 1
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
	earth = {base = Color(0.20, 0.155, 0.10), second = Color(0.085, 0.07, 0.045), tex = "rock", uv = 0.42, n = 0.9, rough = 0.95, moss = 0.75, wet = 0.45},
	bamboo = {base = Color(0.26, 0.33, 0.10), second = Color(0.14, 0.20, 0.06), tex = "wood", uv = 0.9, n = 0.25, rough = 0.42},
	darkwood = {base = Color(0.13, 0.085, 0.055), second = Color(0.055, 0.038, 0.026), tex = "wood", uv = 0.6, n = 0.9, rough = 0.75, moss = 0.35},
	straw = {base = Color(0.52, 0.42, 0.24), second = Color(0.30, 0.23, 0.12), tex = "fabric", uv = 1.6, n = 1.0, rough = 0.95},
	flag = {base = Color(0.30, 0.31, 0.33), second = Color(0.15, 0.16, 0.18), tex = "stone", uv = 0.18, n = 1.1, rough = 0.8, wet = 0.5, snow = 0.63},
	snow = {base = Color(0.76, 0.81, 0.88), second = Color(0.60, 0.67, 0.78), tex = "rock", uv = 0.22, n = 0.45, rough = 0.85},
	iron = {base = Color(0.17, 0.16, 0.16), second = Color(0.075, 0.07, 0.075), tex = "metal", uv = 0.6, n = 1.0, rough = 0.5, met = 0.85},
	plate = {base = Color(0.19, 0.18, 0.18), second = Color(0.085, 0.08, 0.085), tex = "metal", uv = 0.30, n = 1.2, rough = 0.46, met = 0.75, wet = 0.0},
	cave = {base = Color(0.17, 0.135, 0.125), second = Color(0.065, 0.052, 0.052), tex = "rock", uv = 0.10, n = 1.8, rough = 1.0, heat = 0.42},
	hedge = {base = Color(0.10, 0.15, 0.05), second = Color(0.04, 0.07, 0.025), tex = "rock", uv = 0.5, n = 1.8, rough = 1.0},
	cloth_w = {base = Color(0.62, 0.60, 0.55), second = Color(0.42, 0.40, 0.37), tex = "fabric", uv = 2.0, n = 0.5, rough = 0.9},
	cloth_b = {base = Color(0.07, 0.17, 0.40), second = Color(0.04, 0.09, 0.22), tex = "fabric", uv = 2.0, n = 0.5, rough = 0.9},
	cloth_y = {base = Color(0.62, 0.42, 0.08), second = Color(0.40, 0.25, 0.05), tex = "fabric", uv = 2.0, n = 0.5, rough = 0.9},
}
const DIAG := 9.14
const MAPS := [
	{id = "arena", name = "MOONLIT TEMPLE", text = "The old court, where every blade is tested",
		sun = [Vector3(-0.42, 0.50, -0.76), Color(0.66, 0.77, 1.0), 2.1], fill = [Vector3(0.5, 0.45, 0.8), Color(1.0, 0.80, 0.62), 0.62],
		lamps = [Vector3(DIAG, 1.9, DIAG), Vector3(DIAG, 1.9, -DIAG), Vector3(-DIAG, 1.9, -DIAG), Vector3(-DIAG, 1.9, DIAG), Vector3(0, 3.0, -14.25), Vector3(0, 3.3, 13.87)], lamp = [Color(1.0, 0.50, 0.20), 4.6, 11.0],
		sky = {moon_dir = Vector3(-0.30, 0.33, -0.89)}, ambient = [Color(0.40, 0.48, 0.66), 0.62], fog = [Color(0.16, 0.19, 0.25), 0.0085, 0.10], volume = [0.014, Color(0.62, 0.72, 0.9)], exposure = 1.45,
		air = "leaf", mist = Color(0.30, 0.36, 0.46, 0.13), wind = -20.0},
	{id = "bamboo", name = "WHISPERING BAMBOO", text = "First light in a grove that keeps its secrets",
		sun = [Vector3(-0.50, 0.62, -0.60), Color(1.0, 0.86, 0.60), 2.5], fill = [Vector3(0.5, 0.6, 0.8), Color(0.70, 0.88, 0.72), 0.55],
		lamps = [Vector3(7.7, 1.9, 9.9), Vector3(7.7, 1.9, -9.9), Vector3(-7.7, 1.9, -9.9), Vector3(-7.7, 1.9, 9.9)], lamp = [Color(1.0, 0.62, 0.28), 2.6, 8.0],
		sky = {moon_dir = Vector3(-0.50, 0.40, -0.77), low_col = Vector3(0.52, 0.60, 0.46), top_col = Vector3(0.16, 0.27, 0.30), warm = Vector3(0.45, 0.30, 0.10), halo_col = Vector3(1.6, 1.25, 0.7), cloud_col = Vector3(0.36, 0.42, 0.36), cloud_lit = Vector3(0.9, 0.7, 0.4), cover = 0.12, disc = 0.0},
		ambient = [Color(0.52, 0.64, 0.50), 0.62], fog = [Color(0.40, 0.48, 0.36), 0.020, 0.12], volume = [0.0065, Color(0.80, 0.90, 0.72)], exposure = 1.10,
		air = "blade", mist = Color(0.62, 0.72, 0.55, 0.12), wind = -17.0},
	{id = "summit", name = "FROZEN SUMMIT", text = "Above the clouds, only the sword of a dead king",
		sun = [Vector3(-0.62, 0.42, -0.66), Color(1.0, 0.88, 0.74), 2.3], fill = [Vector3(0.5, 0.6, 0.8), Color(0.62, 0.76, 1.0), 0.60],
		lamps = [Vector3(8.7, 1.9, 8.7), Vector3(8.7, 1.9, -8.7), Vector3(-8.7, 1.9, -8.7), Vector3(-8.7, 1.9, 8.7)], lamp = [Color(1.0, 0.52, 0.20), 3.2, 8.5],
		sky = {moon_dir = Vector3(-0.66, 0.24, -0.71), low_col = Vector3(0.50, 0.56, 0.66), top_col = Vector3(0.10, 0.18, 0.33), warm = Vector3(0.42, 0.22, 0.10), halo_col = Vector3(1.4, 1.05, 0.7), cloud_col = Vector3(0.36, 0.42, 0.52), cloud_lit = Vector3(1.0, 0.72, 0.48), cover = 0.08, disc = 0.0},
		ambient = [Color(0.50, 0.60, 0.80), 0.55], fog = [Color(0.46, 0.53, 0.64), 0.0055, 0.05], volume = [0.0030, Color(0.9, 0.94, 1.0)], exposure = 0.92,
		snow = {stone = 0.60, rock = 0.72, peak = 0.86, bark = 0.35, iron = 0.30, bronze = 0.25, redwood = 0.2, darkwood = 0.3}, air = "snow", mist = Color(0.75, 0.82, 0.92, 0.10), wind = -11.0},
	{id = "crucible", name = "EMBER CRUCIBLE", text = "Where the horned furnace never sleeps",
		sun = [Vector3(-0.30, 0.85, -0.45), Color(0.70, 0.82, 1.0), 2.6], fill = [Vector3(0.35, -0.55, -0.60), Color(1.0, 0.44, 0.16), 1.5],
		lamps = [Vector3(8.2, 1.7, 9.7), Vector3(8.2, 1.7, -9.7), Vector3(-8.2, 1.7, -9.7), Vector3(-8.2, 1.7, 9.7), Vector3(0, 0.6, -20.0), Vector3(17, -1.5, 3), Vector3(-17, -1.5, -3), Vector3(0, -1.0, 17)], lamp = [Color(1.0, 0.42, 0.13), 6.0, 14.0],
		sky = {moon_dir = Vector3(-0.2, 0.8, -0.55), low_col = Vector3(0.20, 0.055, 0.02), top_col = Vector3(0.045, 0.018, 0.016), warm = Vector3(0.20, 0.05, 0.01), halo_col = Vector3(0.5, 0.18, 0.06), cloud_col = Vector3(0.07, 0.03, 0.022), cloud_lit = Vector3(0.5, 0.16, 0.05), cover = 0.10, disc = 0.0},
		ambient = [Color(0.60, 0.50, 0.52), 0.80], fog = [Color(0.15, 0.050, 0.030), 0.0075, 0.05], volume = [0.0020, Color(1.0, 0.72, 0.55)], exposure = 1.75,
		tint = {rock = [Color(0.10, 0.082, 0.078), Color(0.038, 0.031, 0.031)]}, heat = {rock = 0.16, iron = 0.05}, air = "ember", mist = Color(0.55, 0.20, 0.08, 0.10), wind = -26.0},
]
static func count() -> int: return MAPS.size()
## Not among the duelling grounds: the select screen never offers it
const FORTRESS := 100
const FORT := {id = "fortress", name = "ASHEN FORTRESS", text = "It has fallen before. It remembers how",
	sun = [Vector3(0.62, 0.52, 0.60), Color(1.0, 0.70, 0.46), 2.3], fill = [Vector3(-0.5, 0.6, -0.8), Color(0.60, 0.62, 0.86), 0.75],
	lamps = [Vector3(8.3, 1.8, 21.5), Vector3(-8.3, 1.8, 21.5), Vector3(8.3, 1.8, 29), Vector3(-8.3, 1.8, 29), Vector3(0, 3.6, 14.1), Vector3(10.0, 2.6, 9.5), Vector3(-10.0, 2.6, 9.5), Vector3(10.0, 2.6, -8.9), Vector3(-10.0, 2.6, -8.9), Vector3(0, 3.4, -14), Vector3(6.6, 2.0, -22.5), Vector3(-6.6, 2.0, -22.5), Vector3(6.6, 2.0, -27.5), Vector3(-6.6, 2.0, -27.5), Vector3(0, 3.2, -33.8)], lamp = [Color(1.0, 0.50, 0.20), 4.4, 10.0],
	sky = {moon_dir = Vector3(0.62, 0.30, 0.60), low_col = Vector3(0.46, 0.22, 0.11), top_col = Vector3(0.11, 0.10, 0.16), warm = Vector3(0.55, 0.22, 0.07), halo_col = Vector3(1.5, 0.75, 0.32), cloud_col = Vector3(0.20, 0.15, 0.16), cloud_lit = Vector3(0.95, 0.42, 0.18), cover = 0.12, disc = 0.0},
	ambient = [Color(0.62, 0.55, 0.58), 0.62], fog = [Color(0.30, 0.19, 0.15), 0.0075, 0.06], volume = [0.004, Color(1.0, 0.82, 0.68)], exposure = 1.25,
	air = "ash", mist = Color(0.42, 0.30, 0.26, 0.10), wind = -15.0}
static func info(i: int) -> Dictionary: return FORT if i == FORTRESS else MAPS[i]
func root_of(i: int) -> Node3D: build(i); return _built[i].root
## Give a separately built piece the materials of a map
func dress(a: Node3D, i: int) -> void:
	build(i); var mats: Dictionary = _built[i].mats
	for mi: MeshInstance3D in a.find_children("*", "MeshInstance3D", true, false):
		for k in mi.mesh.get_surface_count():
			var n := mi.mesh.surface_get_material(k).resource_name.get_slice(".", 0)
			if not mats.has(n): mats[n] = _material(n, load(T + "noise.png"), info(i))
			mi.set_surface_override_material(k, mats[n])
## Falling ash and mist go where the player goes
func follow(p: Vector3) -> void: leaves.position = Vector3(p.x, 6.0, p.z)

func _ready() -> void:
	add_child(_we); show_map(0)

## Put a map on show. Each is built once and kept, so going back to it is instant.
func show_map(i: int) -> void:
	if i == at: return
	build(i)
	for k in _built: _built[k].root.visible = k == i
	var b: Dictionary = _built[i]; at = i; env = b.env; sun = b.sun; lamps = b.lamps; leaves = b.air; mist = b.mist; _we.environment = env; set_quality(_q)

func _material(n: String, noise: Texture2D, map: Dictionary) -> Material:
	if DEFS.has(n):
		var d: Dictionary = DEFS[n]; var s := ShaderMaterial.new(); s.shader = load("res://shaders/env.gdshader")
		s.set_shader_parameter("noise", noise); s.set_shader_parameter("detail_n", load(T + d.tex + "_n.png")); s.set_shader_parameter("detail_d", load(T + d.tex + "_d.png"))
		for k in [["base", "base_color"], ["second", "second_color"], ["uv", "uv_scale"], ["n", "normal_strength"], ["rough", "roughness"], ["met", "metallic"], ["moss", "moss"], ["wet", "wet"], ["snow", "snow"], ["heat", "heat"]]:
			if d.has(k[0]): s.set_shader_parameter(k[1], d[k[0]])
		if map.id in ["summit", "crucible"]: s.set_shader_parameter("moss", 0.0)
		if map.get("tint", {}).has(n): s.set_shader_parameter("base_color", map.tint[n][0]); s.set_shader_parameter("second_color", map.tint[n][1])
		for k in ["snow", "heat"]: if map.has(k) and map[k].has(n): s.set_shader_parameter(k, map[k][n])
		if map.id == "bamboo" and n in ["earth", "ground", "stone", "rock"]: s.set_shader_parameter("moss_color", Vector3(0.038, 0.066, 0.017)); s.set_shader_parameter("moss", 0.95)
		return s
	if n in ["blade", "needle"]:
		var s := ShaderMaterial.new(); s.shader = load("res://shaders/foliage.gdshader"); s.set_shader_parameter("tex", load(T + "fx_%s.png" % n)); s.set_shader_parameter("noise", noise)
		if n == "needle":
			for k in [["col_a", Color(0.10, 0.16, 0.11)], ["col_b", Color(0.055, 0.10, 0.085)], ["through", Color(0.03, 0.05, 0.03)], ["sway", 0.05], ["frost", 0.75]]: s.set_shader_parameter(k[0], k[1])
		else:
			for k in [["col_a", Color(0.26, 0.37, 0.10)], ["col_b", Color(0.12, 0.23, 0.07)], ["through", Color(0.34, 0.42, 0.08)], ["sway", 0.13]]: s.set_shader_parameter(k[0], k[1])
		return s
	if n in ["lava", "magma", "seam"]:
		var s := ShaderMaterial.new(); s.shader = load("res://shaders/lava.gdshader"); s.set_shader_parameter("noise", noise); s.set_shader_parameter("crust", 0.60 if n == "lava" else 0.12 if n == "magma" else 0.42); s.set_shader_parameter("glow", 1.9 if n == "lava" else 2.2 if n == "magma" else 1.1); return s
	if n == "leaf":
		var l := StandardMaterial3D.new(); l.albedo_texture = load(T + "fx_leaf.png"); l.albedo_color = Color(0.42, 0.045, 0.02); l.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; l.alpha_scissor_threshold = 0.5; l.cull_mode = BaseMaterial3D.CULL_DISABLED; l.backlight_enabled = true; l.backlight = Color(0.35, 0.05, 0.02); l.roughness = 0.8; return l
	var e := StandardMaterial3D.new(); e.emission_enabled = true
	var c: Color = {lamp = Color(1.0, 0.50, 0.17), lamp_red = Color(1.0, 0.16, 0.05), paper = Color(1.0, 0.48, 0.18)}.get(n, Color.WHITE)
	e.albedo_color = c * 0.4; e.emission = c; e.emission_energy_multiplier = {lamp = 5.0, lamp_red = 2.2, paper = 0.9}.get(n, 1.0); return e

## Load and set up a map without showing it yet
func build(i: int) -> void:
	if _built.has(i): return
	var d: Dictionary = info(i); var root := Node3D.new(); root.visible = false; add_child(root)
	var a: Node3D = load("res://assets/models/%s.glb" % d.id).instantiate(); root.add_child(a); var noise: Texture2D = load(T + "noise.png"); var mats := {}
	for mi: MeshInstance3D in a.find_children("*", "MeshInstance3D", true, false):
		for k in mi.mesh.get_surface_count():
			var n := mi.mesh.surface_get_material(k).resource_name.get_slice(".", 0)
			if not mats.has(n): mats[n] = _material(n, noise, d)
			mi.set_surface_override_material(k, mats[n])
	var su := DirectionalLight3D.new(); root.add_child(su); su.look_at_from_position((d.sun[0] as Vector3).normalized() * 10, Vector3.ZERO)
	su.light_color = d.sun[1]; su.light_energy = d.sun[2]; su.shadow_enabled = true; su.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	su.directional_shadow_max_distance = 30; su.directional_shadow_split_1 = 0.28; su.shadow_blur = 1.3; su.light_angular_distance = 0.0; su.shadow_bias = 0.05
	var fill := DirectionalLight3D.new(); root.add_child(fill); fill.look_at_from_position(d.fill[0] * 10, Vector3.ZERO); fill.light_color = d.fill[1]; fill.light_energy = d.fill[2]; fill.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	var ls := []
	for p in d.lamps: var o := OmniLight3D.new(); o.position = p; o.light_color = d.lamp[0]; o.light_energy = d.lamp[1]; o.omni_range = d.lamp[2]; o.omni_attenuation = 1.4; root.add_child(o); ls.append(o)
	var e := Environment.new(); var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/sky.gdshader"); sm.set_shader_parameter("noise", noise)
	for k in d.sky: sm.set_shader_parameter(k, d.sky[k])
	var sky := Sky.new(); sky.sky_material = sm; sky.radiance_size = Sky.RADIANCE_SIZE_128; sky.process_mode = Sky.PROCESS_MODE_QUALITY
	e.background_mode = Environment.BG_SKY; e.sky = sky; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = d.ambient[0]; e.ambient_light_energy = d.ambient[1]; e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.tonemap_exposure = d.exposure; e.tonemap_agx_contrast = 1.35
	e.fog_enabled = true; e.fog_light_color = d.fog[0]; e.fog_density = d.fog[1]; e.fog_sky_affect = 0.0; e.fog_height = -1.0; e.fog_height_density = d.fog[2]; e.fog_aerial_perspective = 0.25
	e.glow_enabled = true; e.glow_intensity = 0.55; e.glow_bloom = 0.04; e.glow_hdr_threshold = 1.1; e.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	e.adjustment_enabled = true; e.adjustment_saturation = 1.08; e.adjustment_contrast = 1.05
	e.ssao_radius = 0.9; e.ssao_intensity = 1.8
	e.volumetric_fog_density = d.volume[0]; e.volumetric_fog_albedo = d.volume[1]; e.volumetric_fog_length = 48.0; e.volumetric_fog_anisotropy = 0.55; e.volumetric_fog_ambient_inject = 0.15; e.volumetric_fog_sky_affect = 0.0
	var pr := ReflectionProbe.new(); pr.size = Vector3(60, 24, 60); pr.position = Vector3(0, 2.2, 0); pr.update_mode = ReflectionProbe.UPDATE_ONCE; pr.interior = false; pr.cull_mask = 1; pr.ambient_mode = ReflectionProbe.AMBIENT_DISABLED; pr.intensity = 0.9; root.add_child(pr)
	var air := _air(d.air); root.add_child(air); var ms := _mist(d.mist); root.add_child(ms)
	_built[i] = {root = root, env = e, sun = su, lamps = ls, air = air, mist = [ms], lamp_e = d.lamp[1], mats = mats}

## What drifts through the air: maple or bamboo leaves, snow, or embers
func _air(kind: String) -> GPUParticles3D:
	var g := GPUParticles3D.new(); g.amount = 160; g.lifetime = 9.0; g.preprocess = 9.0; g.visibility_aabb = AABB(Vector3(-20, -8, -20), Vector3(40, 16, 40)); g.position = Vector3(0, 6, 0)
	var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents = Vector3(17, 2.5, 17); pm.gravity = Vector3(0.12, -0.12, 0.05); pm.direction = Vector3(1, -0.6, 0.4); pm.initial_velocity_min = 0.3; pm.initial_velocity_max = 0.9; pm.spread = 30
	pm.particle_flag_rotate_y = true; pm.angle_max = 360; pm.angular_velocity_min = -160; pm.angular_velocity_max = 160; pm.scale_min = 0.5; pm.scale_max = 1.1; pm.turbulence_enabled = true; pm.turbulence_noise_strength = 0.5; pm.turbulence_noise_scale = 3.0; g.process_material = pm
	var q := QuadMesh.new(); q.size = Vector2(0.11, 0.11); var m := StandardMaterial3D.new(); m.albedo_texture = load(T + "fx_leaf.png"); m.albedo_color = Color(0.5, 0.06, 0.02); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; q.material = m; g.draw_pass_1 = q; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	match kind:
		"blade": g.amount = 130; q.size = Vector2(0.05, 0.16); m.albedo_texture = load(T + "fx_leaf.png"); m.albedo_color = Color(0.46, 0.46, 0.12)
		"snow":
			g.amount = 900; g.lifetime = 7.0; g.preprocess = 7.0; pm.gravity = Vector3(0.25, -0.35, 0.1); pm.initial_velocity_min = 0.6; pm.initial_velocity_max = 1.4; pm.direction = Vector3(1, -0.8, 0.3); pm.scale_min = 0.35; pm.scale_max = 1.0
			q.size = Vector2(0.10, 0.10); m.albedo_texture = load(T + "fx_glow.png"); m.albedo_color = Color(0.92, 0.95, 1.0, 0.95); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		"ash":
			g.amount = 420; g.local_coords = false; pm.gravity = Vector3(0.2, -0.22, 0.1); pm.scale_min = 0.3; pm.scale_max = 0.9; q.size = Vector2(0.07, 0.07); m.albedo_texture = load(T + "fx_glow.png"); m.albedo_color = Color(0.62, 0.56, 0.54, 0.8); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		"ember":
			g.amount = 320; g.lifetime = 6.0; g.preprocess = 6.0; g.position = Vector3(0, -2.5, 0); pm.emission_box_extents = Vector3(19, 0.6, 19); pm.gravity = Vector3(0.05, 0.35, 0.0); pm.direction = Vector3(0.2, 1, 0.1); pm.initial_velocity_min = 0.5; pm.initial_velocity_max = 1.6; pm.turbulence_noise_strength = 1.4; pm.scale_min = 0.3; pm.scale_max = 1.0
			g.visibility_aabb = AABB(Vector3(-22, -3, -22), Vector3(44, 22, 44)); q.size = Vector2(0.085, 0.085); m.albedo_texture = load(T + "fx_glow.png"); m.albedo_color = Color(5.0, 1.5, 0.30); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return g
func _mist(c: Color) -> GPUParticles3D:
	var mp := GPUParticles3D.new(); mp.amount = 26; mp.lifetime = 14; mp.preprocess = 14; mp.position = Vector3(0, 0.25, 0); mp.visibility_aabb = AABB(Vector3(-24, -3, -24), Vector3(48, 8, 48)); mp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mm := ParticleProcessMaterial.new(); mm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING; mm.emission_ring_axis = Vector3.UP; mm.emission_ring_radius = 20; mm.emission_ring_inner_radius = 10; mm.emission_ring_height = 0.4; mm.gravity = Vector3.ZERO; mm.direction = Vector3(1, 0, 0.3); mm.initial_velocity_min = 0.2; mm.initial_velocity_max = 0.5; mm.angle_max = 360; mm.scale_min = 0.8; mm.scale_max = 1.8
	var gr := Gradient.new(); gr.offsets = PackedFloat32Array([0, 0.3, 0.7, 1]); gr.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)]); var gt := GradientTexture1D.new(); gt.gradient = gr; mm.color_ramp = gt; mp.process_material = mm
	var mq := QuadMesh.new(); mq.size = Vector2(6, 3); var mt := StandardMaterial3D.new(); mt.albedo_texture = load(T + "fx_smoke.png"); mt.albedo_color = c; mt.vertex_color_use_as_albedo = true; mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; mt.proximity_fade_enabled = true; mt.proximity_fade_distance = 1.2; mq.material = mt; mp.draw_pass_1 = mq; return mp

func _process(dt: float) -> void:
	_t += dt; var e: float = _built[at].lamp_e
	for i in lamps.size(): lamps[i].light_energy = e * (1.0 + 0.10 * sin(_t * 9.0 + i * 2.1) + 0.07 * sin(_t * 23.0 + i))

## 0 = Performance, 1 = Balanced, 2 = High
func set_quality(q: int) -> void:
	_q = q; var vp := get_viewport()
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2 if q < 2 else Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = [0.59, 0.77, 1.0][q]
	vp.use_taa = q == 2
	env.ssao_enabled = q >= 1
	env.volumetric_fog_enabled = q == 2
	vp.mesh_lod_threshold = [2.0, 1.4, 1.0][q]
	RenderingServer.directional_shadow_atlas_set_size([1024, 2048, 3072][q], true)
	leaves.amount_ratio = [0.4, 0.8, 1.0][q]
	for m in mist: m.visible = q >= 1

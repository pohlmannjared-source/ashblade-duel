class_name Fx extends Node3D
## Pooled combat effects: sparks, ink-blood, dust, flashes, sword trails.
const T := "res://assets/textures/"
var _pools := {}
var _idx := {}
var _trails := {}
var _quads: Array[Dictionary] = []
var _noise: Texture2D

func _ready() -> void:
	_noise = load(T + "noise.png")
	_pool("spark", 8, _spark()); _pool("ink", 10, _ink()); _pool("dust", 4, _dust())
	for i in 14:
		var m := MeshInstance3D.new(); var q := QuadMesh.new(); m.mesh = q; m.visible = false; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mt.albedo_texture = load(T + "fx_glow.png"); mt.cull_mode = BaseMaterial3D.CULL_DISABLED; m.material_override = mt; add_child(m)
		_quads.append({n = m, m = mt, t = 0.0, l = 1.0, s0 = Vector2.ONE, s1 = Vector2.ONE, c = Color.WHITE, e = 1.0, follow = null})

func _pool(n: String, k: int, proto: GPUParticles3D) -> void:
	_pools[n] = []; _idx[n] = 0
	for i in k:
		var p: GPUParticles3D = proto.duplicate(); p.process_material = proto.process_material.duplicate(); p.emitting = false; p.one_shot = true
		p.visibility_aabb = AABB(Vector3(-4, -4, -4), Vector3(8, 8, 8)); p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(p); _pools[n].append(p)
	proto.free() # never in the scene, so nothing else would free it, and that crashed the packaged game on closing

func _bill(tex: String, size: Vector2, add: bool, energy: float) -> QuadMesh:
	var q := QuadMesh.new(); q.size = size
	var m := StandardMaterial3D.new(); m.albedo_texture = load(T + tex); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.vertex_color_use_as_albedo = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if add else BaseMaterial3D.SHADING_MODE_PER_VERTEX
	if add: m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.albedo_color = Color(energy, energy, energy)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.billboard_keep_scale = true; q.material = m; return q

func _curve(a: float, b: float, mid := -1.0) -> CurveTexture:
	var c := Curve.new(); c.max_value = 4.0; c.add_point(Vector2(0, a)); if mid >= 0.0: c.add_point(Vector2(0.25, mid))
	c.add_point(Vector2(1, b)); var t := CurveTexture.new(); t.curve = c; return t

func _grad(cols: Array) -> GradientTexture1D:
	var g := Gradient.new(); g.offsets = PackedFloat32Array(range(cols.size()).map(func(i): return i / (cols.size() - 1.0))); g.colors = PackedColorArray(cols)
	var t := GradientTexture1D.new(); t.gradient = g; return t

func _spark() -> GPUParticles3D:
	var p := GPUParticles3D.new(); p.amount = 46; p.lifetime = 0.5; p.explosiveness = 0.98
	var m := ParticleProcessMaterial.new(); m.spread = 65; m.initial_velocity_min = 2.0; m.initial_velocity_max = 10.0; m.gravity = Vector3(0, -11, 0); m.damping_min = 1; m.damping_max = 4
	m.particle_flag_align_y = true; m.scale_min = 0.4; m.scale_max = 1.2; m.scale_curve = _curve(1, 0); m.color_ramp = _grad([Color(1, 1, 1, 1), Color(1, 0.75, 0.4, 1), Color(0.8, 0.2, 0.05, 0)]); p.process_material = m
	var q := QuadMesh.new(); q.size = Vector2(0.014, 0.17); var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; mt.vertex_color_use_as_albedo = true; mt.albedo_color = Color(4, 4, 4); mt.cull_mode = BaseMaterial3D.CULL_DISABLED; mt.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	mt.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED; q.material = mt; p.draw_pass_1 = q
	var q2: QuadMesh = q.duplicate(); q2.orientation = PlaneMesh.FACE_X; p.draw_passes = 2; p.draw_pass_2 = q2; return p

func _ink() -> GPUParticles3D:
	var p := GPUParticles3D.new(); p.amount = 34; p.lifetime = 0.75; p.explosiveness = 0.95
	var m := ParticleProcessMaterial.new(); m.spread = 38; m.initial_velocity_min = 1.0; m.initial_velocity_max = 6.5; m.gravity = Vector3(0, -7.5, 0); m.damping_min = 2; m.damping_max = 7
	m.angle_min = 0; m.angle_max = 360; m.scale_min = 0.25; m.scale_max = 1.5; m.scale_curve = _curve(0.5, 0.9, 1.3); m.color_ramp = _grad([Color(1, 1, 1, 0.95), Color(1, 1, 1, 0.8), Color(1, 1, 1, 0)]); p.process_material = m
	p.draw_pass_1 = _bill("fx_ink.png", Vector2(0.16, 0.16), false, 1); return p

func _dust() -> GPUParticles3D:
	var p := GPUParticles3D.new(); p.amount = 34; p.lifetime = 1.3; p.explosiveness = 0.95
	var m := ParticleProcessMaterial.new(); m.direction = Vector3(0, 0.25, 0); m.spread = 88; m.flatness = 0.7; m.initial_velocity_min = 1.5; m.initial_velocity_max = 6; m.gravity = Vector3(0, 0.3, 0); m.damping_min = 4; m.damping_max = 7
	m.angle_max = 360; m.scale_min = 0.7; m.scale_max = 2.0; m.scale_curve = _curve(0.5, 1.9); m.color = Color(0.36, 0.36, 0.38, 0.34); m.color_ramp = _grad([Color(1, 1, 1, 1), Color(1, 1, 1, 0.5), Color(1, 1, 1, 0)]); p.process_material = m
	p.draw_pass_1 = _bill("fx_smoke.png", Vector2(0.7, 0.7), false, 1); return p

func _fire(n: String, at: Vector3, dir: Vector3, power: float, col: Color) -> void:
	var p: GPUParticles3D = _pools[n][_idx[n]]; _idx[n] = (_idx[n] + 1) % _pools[n].size()
	var m: ParticleProcessMaterial = p.process_material; m.direction = dir.normalized(); m.color = col; p.position = at; p.amount_ratio = clampf(power * 0.6, 0.15, 1.0); p.speed_scale = 1.0; p.restart()

func sparks(at: Vector3, dir: Vector3, power := 1.0, col := Color(1, 0.8, 0.5)) -> void:
	Net.put("sparks", [at, dir, power, col]); _fire("spark", at, dir + Vector3(0, 0.5, 0), power, col); _flash(at, 0.35 + 0.35 * power, col, 0.09)
func ink(at: Vector3, dir: Vector3, power := 1.0, col := Color(0.2, 0, 0)) -> void: Net.put("ink", [at, dir, power, col]); _fire("ink", at, dir, power, col)
func dust(at: Vector3, power := 1.0) -> void: Net.put("dust", [at, power]); _fire("dust", at, Vector3.UP, power * 1.6, Color(0.36, 0.36, 0.38, 0.34))

func _quad(at: Vector3, s0: Vector2, s1: Vector2, col: Color, life: float, e: float) -> Dictionary:
	var best := _quads[0]
	for q in _quads:
		if q.t < best.t: best = q
	best.merge({t = life, l = life, s0 = s0, s1 = s1, c = col, e = e, follow = null}, true)
	var n: MeshInstance3D = best.n; n.position = at; n.visible = true; best.m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; best.m.billboard_keep_scale = true; n.rotation = Vector3.ZERO; best.m.albedo_texture = load(T + "fx_glow.png"); return best
func flash(at: Vector3, size: float, col: Color, life := 0.16) -> void: Net.put("flash", [at, size, col, life]); _flash(at, size, col, life)
func _flash(at: Vector3, size: float, col: Color, life := 0.16) -> void: _quad(at, Vector2(size, size) * 1.4, Vector2(size, size) * 0.5, col, life, 2.6)
func ring(at: Vector3, r: float, col: Color) -> void:
	Net.put("ring", [at, r, col])
	var q := _quad(at + Vector3(0, 0.06, 0), Vector2(0.6, 0.6), Vector2(r, r) * 2.6, col, 0.45, 2.0); q.m.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED; q.n.rotation = Vector3(-PI / 2, 0, 0)
func slash_mark(at: Vector3, att: Fighter) -> void:
	Net.put("slash", [at])
	var v := att.swing(); var cam := get_viewport().get_camera_3d()
	if v.length() < 0.01 or cam == null: return
	var q := _quad(at, Vector2(0.4, 0.05), Vector2(2.3, 0.012), Color(1, 0.92, 0.85), 0.13, 5.0); q.m.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
	var z := (cam.global_position - at).normalized(); var x := (v - z * v.dot(z)).normalized(); q.n.basis = Basis(x, z.cross(x), z)
func telegraph(f: Fighter, type: String) -> void:
	var c := Color(0.25, 0.62, 1.0) if type == "azure" else Fighter.GOLD if type == "surge" else Color(1.0, 0.08, 0.04)
	for s in [Vector2(3.0, 0.07), Vector2(0.10, 1.5), Vector2(0.9, 0.9)]:
		var q := _quad(f.rig.grip_w, s * 0.4, s, c, 0.42, 4.5); q.follow = f
	f.glow = Color(c.r, c.g, c.b, 1.0)
func fizzle(f: Fighter) -> void: flash(f.rig.chest_w, 0.5, Color(0.5, 0.5, 0.5), 0.2)

func _process(dt: float) -> void:
	for q in _quads:
		if q.t <= 0.0: continue
		q.t -= dt
		var k: float = clampf(1.0 - q.t / q.l, 0, 1); var n: MeshInstance3D = q.n
		if q.t <= 0.0: n.visible = false; continue
		if q.follow: n.position = q.follow.rig.grip_w.lerp(q.follow.rig.tip, 0.25)
		(n.mesh as QuadMesh).size = q.s0.lerp(q.s1, 1.0 - pow(1.0 - k, 3.0)); var a: float = (1.0 - k) * q.e; var c: Color = q.c; q.m.albedo_color = Color(c.r * a, c.g * a, c.b * a, 1.0)

## Forget the ribbons of light left by fighters who are no longer on stage
func clear_trails() -> void:
	for k in _trails: _trails[k].h.clear(); _trails[k].im.clear_surfaces()
## A weapon was changed: its ribbon must not stretch over to the new one
func cut_trail(f: Fighter) -> void: for k in [f, f.rig]: if _trails.has(k): _trails[k].h.clear(); _trails[k].im.clear_surfaces()
func trail(f: Fighter, on: bool, col: Color) -> void:
	_trail(f, f, f.rig.grip_w, f.rig.tip, on, col)
	if f.rig.two: _trail(f, f.rig, f.rig.grip2_w, f.rig.tip2, on, col)
func _trail(f: Fighter, key: Object, grip: Vector3, tip: Vector3, on: bool, col: Color) -> void:
	if not _trails.has(key):
		var mi := MeshInstance3D.new(); var im := ImmediateMesh.new(); mi.mesh = im; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.extra_cull_margin = 100
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/trail.gdshader"); m.set_shader_parameter("noise", _noise); mi.material_override = m; add_child(mi); _trails[key] = {im = im, h = [], time = 0.0}
	var tr: Dictionary = _trails[key]; var h: Array = tr.h
	tr.time += get_process_delta_time()
	if f.stop <= 0.0:
		var b := grip.lerp(tip, 0.35 if not f.rig.chain else 0.72)
		h.append([b, tip, on, 0.0])
		for s in h: s[3] += get_process_delta_time()
	while h.size() > 15 or (h.size() > 0 and h[0][3] > 0.17): h.pop_front()
	var im2: ImmediateMesh = tr.im; im2.clear_surfaces()
	var n := h.size(); if n < 3: return
	var speed := (h[n - 1][1] as Vector3).distance_to(h[0][1])
	if speed < 0.5 or not (h[n - 1][2] or h[0][2]): return
	im2.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in n - 1:
		var a: Array = h[maxi(i - 1, 0)]; var p: Array = h[i]; var q: Array = h[i + 1]; var z: Array = h[mini(i + 2, n - 1)]
		for k in 5:
			if k == 4 and i < n - 2: continue
			var u := k / 4.0; var al: float = lerpf(float(p[2]), float(q[2]), u); var x: float = (i + u) / (n - 1.0)
			im2.surface_set_color(Color(col.r, col.g, col.b, al)); im2.surface_set_uv(Vector2(x, 0)); im2.surface_add_vertex(p[0].cubic_interpolate(q[0], a[0], z[0], u))
			im2.surface_set_color(Color(col.r, col.g, col.b, al)); im2.surface_set_uv(Vector2(x, 1)); im2.surface_add_vertex(p[1].cubic_interpolate(q[1], a[1], z[1], u))
	im2.surface_end()

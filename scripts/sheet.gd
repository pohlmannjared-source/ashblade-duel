extends Node3D
## Dev tool: contact sheet of moves. --scene res://scenes/sheet.tscn -- crane l1,l2 out
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var d: Dictionary = Moves.ROSTER[Moves.ROSTER.find_custom(func(x): return x.model == a[0].trim_suffix("+"))]; var sets := Arms.sets(d); d = sets[1 if a[0].ends_with("+") else 0]
	var we := WorldEnvironment.new(); var e := Environment.new(); we.environment = e; add_child(we)
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.3, 0.32, 0.35); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.8, 0.85, 0.9); e.ambient_light_energy = 1.2; e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.tonemap_exposure = 1.4
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-40, 40, 0); l.light_energy = 2.5; l.shadow_enabled = true; l.directional_shadow_max_distance = 10; add_child(l)
	var fl := MeshInstance3D.new(); fl.mesh = PlaneMesh.new(); fl.mesh.size = Vector2(12, 12); add_child(fl)
	var r := Rig.new(); add_child(r); r.setup(sets[0], sets[1]); r.equip(1 if a[0].ends_with("+") else 0)
	var cam := Camera3D.new(); add_child(cam); cam.fov = 32; cam.position = Vector3(3.6, 1.7, 4.6); cam.look_at(Vector3(0, 1.0, 0.2))
	get_window().size = Vector2i(400, 400)
	var st := Moves.stance_of(d); var names := a[1].split(","); var cols := 8
	var sheet := Image.create(300 * cols, 300 * names.size(), false, Image.FORMAT_RGB8)
	for row in names.size():
		var nm := names[row]
		var pose := PackedFloat32Array(); pose.resize(Rig.N)
		var m: Dictionary; var c: Dictionary
		if nm in ["stance", "guard", "sprint_pose"]: m = {dur = 1.0, keys = [[0.0, {}], [1.0, {}]]}; c = Moves.compile(m, Moves.stance_of(d, nm))
		else: m = d.moves[nm] if d.moves.has(nm) else (d[nm] if d.has(nm) else Moves.REACT[nm]); c = Moves.compile(m, st) if not Moves.REACT.has(nm) else Moves.compile_react(d, nm)
		var span: float = m.get("dur", m["keys"][-1][0])
		if m.get("hits", []).size(): span = minf(m.dur, m.hits[-1][1] + 0.18)
		r.reset_cloth(); var t := 0.0
		for k in cols:
			var tt := span * k / (cols - 1.0)
			if r.prop: r.prop.visible = m.has("prop") and tt >= m.prop[0] and tt <= m.prop[1]
			while t < tt: r.apply_pose(Moves.sample(c, t, pose), Vector3(0, 1.5, 3), 0.0166); t += 0.0166
			r.apply_pose(Moves.sample(c, tt, pose), Vector3(0, 1.5, 3), 0.001)
			for i in 2: await RenderingServer.frame_post_draw
			var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(300, 300)
			sheet.blit_rect(im, Rect2i(0, 0, 300, 300), Vector2i(300 * k, 300 * row))
	sheet.save_png("res://%s.png" % a[2]); get_tree().quit()

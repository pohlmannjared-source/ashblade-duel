extends Node3D
## Dev tool: renders a model from several angles. godot scenes/viewer.tscn -- crane [out_prefix]
const OWNER := {marker = "warden", seg = "viper", coffin = "warden", bell = "warden", fang = "viper", hilt = "viper", needles = "viper", sting = "viper", fan = "crow", parasol = "crow", canopy = "crow", dao = "rakshasa", jian = "crane", yan = "swallow", spear = "immortal", flask = "immortal", kama = "puppeteer", qiang = "crane", axe = "rakshasa", changdao = "swallow", hammer = "ember", willow = "immortal", crescent = "puppeteer"}
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var who := a[0] if a.size() else "crane"
	var out := a[1] if a.size() > 1 else "shots/view"
	var n: Node3D = load("res://assets/models/%s.glb" % who).instantiate()
	add_child(n); Mats.apply(n, OWNER.get(who, who))
	if a.size() > 2: # several weapons side by side, each stood upright and shown whole and close
		for i in range(2, a.size()): var w: Node3D = load("res://assets/models/%s.glb" % a[i]).instantiate(); add_child(w); Mats.apply(w, OWNER[a[i]]); w.position.x = (i - 1) * 0.42; w.rotation.y = 0.35
	var we := WorldEnvironment.new(); var e := Environment.new(); we.environment = e; add_child(we)
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.16, 0.17, 0.19)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.6, 0.68, 0.8); e.ambient_light_energy = 0.7
	var sky := Sky.new(); sky.sky_material = ProceduralSkyMaterial.new(); e.sky = sky; e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.tonemap_exposure = 1.3
	for l in [[Vector3(-35, 35, 0), 2.6, Color(1, 0.93, 0.85)], [Vector3(-20, 200, 0), 1.8, Color(0.6, 0.75, 1)]]:
		var d := DirectionalLight3D.new(); d.rotation_degrees = l[0]; d.light_energy = l[1]; d.light_color = l[2]; d.shadow_enabled = true; d.directional_shadow_max_distance = 12; add_child(d)
	var hy: float = {rakshasa = 0.18, warden = 0.2}.get(who, 0.0)
	var c := Camera3D.new(); add_child(c); c.fov = 28
	get_window().size = Vector2i(1600, 1000); get_viewport().msaa_3d = Viewport.MSAA_4X
	if a.size() > 2:
		var x := (a.size() - 2) * 0.21; var o2 := Image.create(1600, 2000, false, Image.FORMAT_RGB8)
		for k in 2:
			c.position = Vector3(x, 0.40, 4.6) if k == 0 else Vector3(x, 0.95, 2.3); c.look_at(Vector3(x, 0.40 if k == 0 else 0.95, 0))
			for i in 4: await RenderingServer.frame_post_draw
			var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); o2.blit_rect(im, Rect2i(0, 0, 1600, 1000), Vector2i(0, 1000 * k))
		o2.save_png("res://%s.png" % out); get_tree().quit(); return
	for s in [["full", [[0.0, 1.05, 1.05, 5.4], [40.0, 1.05, 1.05, 5.4], [180.0, 1.05, 1.05, 5.4]]], ["close", [[15.0, 1.62, 1.62, 1.25], [60.0, 1.25, 1.2, 2.0], [165.0, 1.5, 1.45, 1.7]]]]:
		var imgs := []
		for v in s[1]:
			var r := deg_to_rad(v[0]); c.position = Vector3(sin(r) * v[3], v[1] + 0.12 + (hy if s[0] == "close" else 0.0), cos(r) * v[3]); c.look_at(Vector3(0, v[2] + (hy if s[0] == "close" else 0.0), 0))
			for i in 4: await RenderingServer.frame_post_draw
			imgs.append(get_viewport().get_texture().get_image())
		var w: int = imgs[0].get_width(); var h: int = imgs[0].get_height(); var cw := int(h * 0.62)
		var o := Image.create(cw * 3, h, false, imgs[0].get_format())
		for i in 3: o.blit_rect(imgs[i], Rect2i((w - cw) / 2, 0, cw, h), Vector2i(cw * i, 0))
		o.save_png("res://%s_%s.png" % [out, s[0]])
	get_tree().quit()

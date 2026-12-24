extends Node3D
## Match flow, camera, projectiles, menu. Dev switches after "--": --sim, --shots, --bench
var arena: Arena
var fx: Fx
var sfx: Sfx
var hud: Hud
var cam: Camera3D
var f1: Fighter
var f2: Fighter
var phase := "menu"
var mode := "cpu"
var training := false
var dummy_mode := "stand"
var round_n := 1
var wind := Vector3.ZERO
var pick := 0
var rival := -1                     ## the opponent: -1 = surprise me
var _cast_of := {}
var net: Net
var selecting := false              ## the select screen is open
var last_ip := ""
var map := 0                        ## the map the player last chose. Arena.count() = random
var map_now := 0                    ## the map of this match
var diff := 1
var quality := 1
var _pt := 0.0
var _slow := 1.0
var _slow_t := 0.0
var _shake := 0.0
var _pulse := 0.0
var _hurt := 0.0
var _post: ShaderMaterial
var _menu: Control
var _time := 0.0
var _cam_pos := Vector3(0, 2, 8)
var _cam_look := Vector3(0, 1.2, 0)
var _exec: Fighter = null
var _exec_t := 0.0
var _exec_side := 1.0
var _proj: Array[Dictionary] = []
var field: Field
var siege: Siege
var teams := false                  ## a siege, not a duel
var fighters: Array[Fighter] = []
var _enemy := {}
var by := {} # damage by move, for balance runs
var _dev := ""
var _winner: Fighter
var _key: DirectionalLight3D
var _cam_yaw := PI
var _side := 1.0
var _cam_pitch := 0.14
const MOUSE_LOOK := 0.0026      ## radians per pixel while not locked on
const STICK_LOOK := 2.9         ## radians per second
var _duo_side := Vector3(1, 0, 0)

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	for a in args: if a in ["--sim", "--shots", "--bench", "--input", "--rebind", "--dash", "--ground", "--lock", "--arms", "--answer", "--reel", "--contact", "--tour", "--net", "--portraits", "--maps", "--select", "--siege", "--crew"]: _dev = a
	net = Net.new(); net.game = self; add_child(net)
	load_settings()
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	arena = Arena.new(); add_child(arena)
	fx = Fx.new(); add_child(fx); sfx = Sfx.new(); add_child(sfx)
	field = Field.new(); field.game = self; add_child(field)
	siege = Siege.new(); siege.game = self; add_child(siege)
	cam = Camera3D.new(); cam.fov = 52; cam.near = 0.08; cam.far = 260; add_child(cam); cam.current = true
	# soft light that follows the camera and touches only the fighters, so their detail reads from behind
	_key = DirectionalLight3D.new(); _key.light_cull_mask = 2; _key.light_color = Color(0.93, 0.92, 1.0); _key.light_energy = 1.15; _key.light_specular = 0.5; _key.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY; add_child(_key)
	var pl := CanvasLayer.new(); pl.layer = 0; add_child(pl); var pr := ColorRect.new(); pr.mouse_filter = Control.MOUSE_FILTER_IGNORE; _post = ShaderMaterial.new(); _post.shader = load("res://shaders/post.gdshader"); pr.material = _post; pl.add_child(pr); pr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cl := CanvasLayer.new(); cl.layer = 1; add_child(cl); hud = Hud.new(); hud.game = self; cl.add_child(hud)
	_menu = load("res://scripts/menu.gd").new(); _menu.game = self; cl.add_child(_menu)
	arena.set_quality(quality)
	_make_fighters(); _title_scene()
	if _dev != "": add_child(load("res://scripts/dev.gd").new())

## Automated checks use their own file, so they never touch the player's settings
func _cfg() -> String: return "user://settings.cfg" if _dev == "" else "user://settings_test.cfg"
func load_settings() -> void:
	var c := ConfigFile.new()
	if _dev == "" and c.load(_cfg()) == OK: quality = c.get_value("v", "quality", 1); diff = c.get_value("v", "diff", 1); pick = clampi(c.get_value("v", "pick", 0), 0, Moves.ROSTER.size() - 1); rival = clampi(c.get_value("v", "rival", -1), -1, Moves.ROSTER.size() - 1); last_ip = c.get_value("v", "last_ip", ""); map = clampi(c.get_value("v", "map", 0), 0, Arena.count()); Binds.read(c)
func save_settings() -> void:
	if _dev in ["--select", "--net", "--crew"]: return # tests leave the player's choices alone
	var c := ConfigFile.new(); c.set_value("v", "quality", quality); c.set_value("v", "diff", diff); c.set_value("v", "pick", pick); c.set_value("v", "rival", rival); c.set_value("v", "last_ip", last_ip); c.set_value("v", "map", map); Binds.write(c); c.save(_cfg())

func _make_fighters() -> void:
	cast(pick, _shown_rival())
func _shown_rival() -> int: return rival if rival >= 0 else (1 if pick == 0 else 0)
func _choose_rival() -> int:
	if rival >= 0 or _dev != "": return _shown_rival()
	return range(Moves.ROSTER.size()).filter(func(i): return i != pick).pick_random()
## Put two fighters on stage. Each is built once per side and kept, so changing back is instant.
func cast(a: int, b: int) -> void:
	for f in _cast_of.values(): f.visible = false; f.puppet = false; f.clear_ghosts()
	for f in _cast_of.values(): f.locked = true; f.lock_t = 9.0; f.rig.detail(1.0)
	fx.clear_trails(); f1 = _actor(0, a); f2 = _actor(1, b); f1.foe = f2; f2.foe = f1; hud.f1 = f1; hud.f2 = f2; teams = false; f1.team = 0; f2.team = 1; fighters.assign([f1, f2])
	Mats.apply(f2.rig, f2.d.model, a == b)
func _actor(side: int, i: int) -> Fighter:
	var k := side * 100 + i
	if not _cast_of.has(k): var n := Fighter.new(); add_child(n); n.setup(Moves.ROSTER[i], self); n.brain = Brain.new(); _cast_of[k] = n
	_cast_of[k].locked = true; _cast_of[k].visible = true; return _cast_of[k]
## Build one fighter that has not been needed yet, so that browsing the select screen never stutters
func warm_up() -> void:
	for side in 2:
		for i in Moves.ROSTER.size(): if not _cast_of.has(side * 100 + i): _actor(side, i).visible = false; return

func _title_scene() -> void:
	field.clear(); arena.show_map(0); phase = "menu"; hud.show_fight = false; training = false; cast(pick, _shown_rival())
	f1.reset(Vector3(-1.05, 0, 3.2), 0.25); f2.reset(Vector3(1.25, 0, 2.6), -0.35); f1.scene_anim("win"); f2.scene_anim("intro"); f1.t = 1.0; f2.t = 1.6

## Everyone this fighter can hit
func enemies(f: Fighter) -> Array: return [f.foe] if not teams else fighters.filter(func(e): return e.team != f.team and siege.up(e))
## Close enough to the player to be felt
func near_eye(p: Vector3) -> bool: return not teams or f1.position.distance_to(p) < 7.0
## Offline: the player and the ally they chose, everyone else is a surprise
func siege_cast(ally: int, per: int) -> Array:
	var pool := range(Moves.ROSTER.size()).filter(func(i): return i != pick and i != ally); pool.shuffle()
	return [pick, ally] + pool.slice(0, per * 2 - 2)
## who: four or six fighters, one team and then the other. me: the player's place. owners: see Siege.begin
func start_siege(who: Array, me := 0, owners: Array = []) -> void:
	for f in _cast_of.values(): f.visible = false; f.puppet = false; f.clear_ghosts(); f.locked = true; f.lock_t = 9.0
	fx.clear_trails(); mode = "siege" if who.size() == 4 else "siege3"; training = false; round_n = 1; map_now = Arena.FORTRESS; arena.show_map(map_now); sfx.wind.volume_db = Arena.FORT.wind; teams = true
	siege.begin(who, me, owners); hud.f1 = f1; hud.f2 = f2
	if _dev == "" or _dev == "--input" or OS.get_cmdline_user_args().has("human=1"): var h := Brain.Human.new(); h.game = self; f1.brain = h
	if DisplayServer.get_name() != "headless" and _dev == "": Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func start_match(m: String, foe := -1) -> void:
	mode = m; training = m == "training"; round_n = 1; if map_now >= Arena.count(): map_now = 0
	arena.show_map(map_now); sfx.wind.volume_db = Arena.MAPS[map_now].wind
	cast(pick, net.foe_pick if m == "online" else (foe if foe >= 0 else _choose_rival()))
	f1.puppet = false; f2.puppet = m == "online"; f1.wins = 0; f2.wins = 0
	var h := Brain.Human.new(); h.game = self; f1.brain = h
	if m == "versus":
		var h2 := Brain.Human.new(); h2.game = self; h2.device = 0 if Input.get_connected_joypads().size() < 2 else 1; f2.brain = h2
		if h2.device == 0: h.device = -2 # keyboard only
	elif m == "online": f2.brain = Brain.new()
	else:
		var c := Brain.Cpu.new(); c.skill = [0.15, 0.5, 0.92][diff]; c.passive = training and dummy_mode != "fight"; c.block = training and dummy_mode == "guard"; f2.brain = c
	begin_round()

func begin_round() -> void:
	_side = -1.0 if net.on and not net.host else 1.0 # online, the guest starts at the far end
	f1.reset(Vector3(0, 0, 3.4 * _side), PI if _side > 0 else 0.0); f2.reset(Vector3(0, 0, -3.4 * _side), 0.0 if _side > 0 else PI)
	f1.scene_anim("intro"); f2.scene_anim("intro"); phase = "intro"; _pt = 0.0; hud.show_fight = true; _winner = null
	for p in _proj: p.n.queue_free()
	_proj.clear(); field.clear(); _cam_pos = Vector3(2.5 * _side, 1.2, 7.5 * _side); _cam_yaw = PI if _side > 0 else 0.0
	hud.banner("TRAINING" if training else "DUEL  %d" % round_n, Color(0.95, 0.9, 0.8), 1.3); sfx.play("gong")
	if DisplayServer.get_name() != "headless" and _dev == "": Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func quit_to_menu(keep_link := false) -> void:
	if not keep_link: net.leave()
	f1.puppet = false; f2.puppet = false
	Engine.time_scale = 1.0; _slow_t = 0; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; get_tree().paused = false; _title_scene(); _menu.open_main()

func on_ko(att: Fighter, dead: Fighter) -> void:
	if teams: siege.fallen(att, dead)
	elif not net.on: do_ko(att)
	elif not dead.puppet: net.died = true # the host has the last word on who won
func do_ko(att: Fighter) -> void:
	if phase != "fight": return
	phase = "ko"; _pt = 0.0; _winner = att; att.wins += 1; slowmo(0.2, 1.1); shake(0.5)
	hud.banner("SLAIN", Color(0.85, 0.12, 0.1), 2.2)

func _process(delta: float) -> void:
	var real := delta / maxf(Engine.time_scale, 0.01)
	if get_tree().paused: return
	_slow_t -= real
	Engine.time_scale = _slow if _slow_t > 0.0 else move_toward(Engine.time_scale, 1.0, real * 5.0)
	_time += delta; _pt += delta
	wind = Vector3(1.0 + 0.8 * sin(_time * 0.7), 0, 0.5 * sin(_time * 0.43 + 1.0)) * (1.6 + sin(_time * 1.9) * 0.9 + sin(_time * 5.1) * 0.5)
	var left := minf(delta, 0.05)
	while left > 0.0001:
		var h := minf(left, 1.0 / 60.0 + 0.0005); left -= h
		_step(h)
	_camera(real)
	_shake = move_toward(_shake, 0.0, real * 1.4); _pulse = move_toward(_pulse, 0.0, real * 1.5)
	_hurt = lerpf(_hurt, clampf(1.0 - f1.hp / (f1.d.hp * 0.3), 0, 1) if hud.show_fight and mode != "versus" and not (teams and f1.st == Fighter.S.DEAD and f1.t > 1.0) else 0.0, 0.06)
	_post.set_shader_parameter("pulse", _pulse); _post.set_shader_parameter("hurt", _hurt)

func _step(dt: float) -> void:
	if teams: _step_teams(dt); return
	f1.tick(dt); f2.tick(dt)
	if phase != "menu" and f1.st != Fighter.S.VEIL and f2.st != Fighter.S.VEIL:
		var v := f2.position - f1.position; v.y = 0; var l := v.length(); var mn: float = f1.d.radius + f2.d.radius + 0.12
		var down := (f1.st == Fighter.S.DEAD or f2.st == Fighter.S.DEAD or f1.airborne_pose() or f2.airborne_pose())
		if l < mn and l > 0.001 and not down and absf(f1.height() - f2.height()) < 0.5:
			var p := v / l * (mn - l) * 0.5; f1.position = clamp_pos(f1.position - p); f2.position = clamp_pos(f2.position + p)
	_projectiles(dt); field.step(dt)
	match phase:
		"intro":
			if _pt > 1.55: phase = "fight"; hud.banner("FIGHT", Color(1, 0.85, 0.5), 0.7); f1._to_move(); f2._to_move()
		"ko":
			if _pt > 1.5 and _winner and not _winner.puppet and _winner.st != Fighter.S.SCENE and _winner.can_act(): _winner.scene_anim("win")
			if _pt > 3.4 and (not net.on or net.host):
				if _winner.wins >= 2:
					if net.on: net.end_match()
					finish_match()
				else:
					round_n += 1
					if net.on: net.next_round()
					begin_round()
		"end":
			if _pt > 4.2 and net.on: if net.host: net.back_to_lobby()
			elif _pt > 4.2 and _dev == "": var m := mode; quit_to_menu(); _menu.open_select(m)
func _step_teams(dt: float) -> void:
	for f in fighters: if f.visible: f.tick(dt)
	for i in fighters.size():
		for j in range(i + 1, fighters.size()): # nobody stands inside anybody else
			var a := fighters[i]; var b := fighters[j]
			if not siege.up(a) or not siege.up(b) or a.tied() or b.tied() or a.airborne_pose() or b.airborne_pose(): continue
			var v := b.position - a.position; v.y = 0; var l := v.length(); var mn: float = a.d.radius + b.d.radius + 0.12
			if l < mn and l > 0.001: var p := v / l * (mn - l) * 0.5; a.position = clamp_pos(a.position - p); b.position = clamp_pos(b.position + p)
	_projectiles(dt); field.step(dt); siege.step(dt)
	if not teams: return # it ended
	f2 = f1.foe; hud.f2 = f2; arena.follow(f1.position)
	for f in fighters: f.rig.detail(1.0 if f == f1 else (0.7 if f == f2 else 0.4))
func finish_match() -> void: phase = "end"; _pt = 0.0; hud.banner("%s  PREVAILS" % _winner.d.name, Color(1, 0.8, 0.45), 4.0)

func clamp_pos(p: Vector3) -> Vector3:
	if teams: return siege.clamp_pos(p)
	p.y = 0; var l := Vector2(p.x, p.z).length()
	return p if l < 10.7 else p * (10.7 / l)
func slowmo(s: float, d: float) -> void:
	Net.put("slowmo", [s, d])
	if teams and net.on: return # with six people time has to run the same for everyone
	_slow = s; _slow_t = d; Engine.time_scale = s
func shake(a: float) -> void: Net.put("shake", [a]); _shake = minf(0.7, maxf(_shake, a))
func post_pulse(a: float) -> void: Net.put("pulse", [a]); _pulse = a
func start_exec_cam(f: Fighter) -> void:
	Net.put("exec", [])
	if teams and f != f1 and f.foe != f1: return
	_exec = f; _exec_t = 0.0; _exec_side = 1.0 if randf() < 0.5 else -1.0
func end_exec_cam() -> void: Net.put("exec_end", []); _exec_t = maxf(_exec_t, 1.2)

func spawn_projectile(f: Fighter, kind: String) -> void:
	var dir := f.aim()
	if kind == "knives":
		for k in 3:
			var n := MeshInstance3D.new(); var m := PrismMesh.new(); m.size = Vector3(0.05, 0.34, 0.012); n.mesh = m; n.material_override = Mats.get_mat("crane", "blade"); add_child(n)
			_proj.append({n = n, p = f.position + Vector3(0, 1.32, 0) + dir * 0.6, dir = dir.rotated(Vector3.UP, (k - 1) * 0.10), v = 17.0, kind = kind, o = f, life = 1.1, r = 0.12, dmg = 24.0, qi = 5.0})
	elif kind == "needles": # a flick of three, one above the other
		for k in 3:
			var n := MeshInstance3D.new(); var m := CylinderMesh.new(); m.top_radius = 0.0; m.bottom_radius = 0.012; m.height = 0.30; m.radial_segments = 6; n.mesh = m; n.material_override = Mats.get_mat("viper", "venom"); add_child(n)
			_proj.append({n = n, p = f.position + Vector3(0, 1.18 + 0.12 * k, 0) + dir * 0.6, dir = dir.rotated(Vector3.UP, (k - 1) * 0.055), v = 19.0, kind = kind, o = f, life = 0.75, r = 0.10, dmg = 17.0, qi = 4.0})
	elif kind == "cross":
		for k in 2: # two crescents, crossed
			var n := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.7, 0.42); n.mesh = q; var m := StandardMaterial3D.new(); m.albedo_texture = load("res://assets/textures/fx_glow.png"); m.albedo_color = Color(0.5, 2.6, 2.3, 1); m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.cull_mode = BaseMaterial3D.CULL_DISABLED; n.material_override = m; add_child(n)
			_proj.append({n = n, p = f.position + Vector3(0, 1.2, 0) + dir * (0.9 - 0.5 * k), dir = dir, v = 14.0, kind = kind, o = f, life = 0.9, r = 0.30, dmg = 30.0, qi = 7.0, roll = 0.65 - 1.3 * k})
	else:
		var n := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.9, 1.5); n.mesh = q; var m := StandardMaterial3D.new(); m.albedo_texture = load("res://assets/textures/fx_smoke.png"); m.albedo_color = Color(3.2, 0.9, 0.25, 1); m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.cull_mode = BaseMaterial3D.CULL_DISABLED; n.material_override = m; add_child(n)
		_proj.append({n = n, p = f.position + dir * 1.4 + Vector3(0, 0.5, 0), dir = dir, v = 10.5, kind = kind, o = f, life = 1.2, r = 0.62, dmg = 80.0, qi = 18.0, d = 0.0})

func _projectiles(dt: float) -> void:
	for i in range(_proj.size() - 1, -1, -1):
		var p := _proj[i]; p.life -= dt; p.p += p.dir * p.v * dt; var n: MeshInstance3D = p.n; n.position = p.p
		if p.kind in ["knives", "needles"]: n.basis = Basis(p.dir.cross(Vector3.UP), p.dir, Vector3.UP)
		elif p.kind == "cross": n.basis = Basis(p.dir.cross(Vector3.UP), Vector3.UP, -p.dir) * Basis(Vector3.BACK, p.roll)
		else:
			n.basis = Basis(p.dir.cross(Vector3.UP), Vector3.UP, -p.dir); p.d -= dt
			if p.d <= 0.0: p.d = 0.09; fx.dust(p.p - Vector3(0, 0.4, 0), 0.5)
		var gone: bool = p.life <= 0.0
		for foe: Fighter in enemies(p.o):
			if Vector2(p.p.x - foe.position.x, p.p.z - foe.position.z).length() < p.r + foe.d.radius and not gone and foe.st != Fighter.S.VEIL:
				if not (foe.st == Fighter.S.DODGE and foe.t < 0.3): foe.take_hit(p.o, p.dmg, p.qi, "heavy" if p.kind == "wave" else "light", "normal", p.p, true); gone = true
			var pd := field.double_of(foe)
			if not gone and not pd.is_empty() and Vector2(p.p.x - pd.p.x, p.p.z - pd.p.z).length() < p.r + 0.36: gone = true; field.burst(pd, p.o)
		if teams and not gone and not siege.inside(p.p, 0.3): # a wall, or the gate
			gone = true; fx.sparks(p.p, -p.dir, 0.5)
			if siege.stage == 0 and siege.attacks(p.o) and absf(p.p.x) < 2.4 and p.p.z < 17.0: siege.hurt_gate(p.dmg, p.p, p.o)
		if gone: n.queue_free(); _proj.remove_at(i)

## The player steers the camera: not locked on, and not sharing the screen
func free_cam() -> bool: return phase in ["intro", "fight"] and mode != "versus" and (not f1.locked or (teams and _eye() != f1)) and not _menu.visible
func _look(by: Vector2) -> void: _cam_yaw = wrapf(_cam_yaw - by.x, -PI, PI); _cam_pitch = clampf(_cam_pitch + by.y, -0.30, 0.85)

## Whom the camera follows in a siege: the player, or the ally while the player is down
func _eye() -> Fighter:
	if siege.up(f1) or f1.t < 2.2: return f1
	for f in siege.friends(): if siege.up(f): return f
	return f1
func _team_cam(dt: float) -> Array:
	var me := _eye(); var s: float = me.rig.s
	if phase in ["turn", "end"]: _cam_yaw += dt * 0.25; var v := Vector3(sin(_cam_yaw), 0, cos(_cam_yaw)); return [me.position - v * 3.6 + Vector3(0, 1.9, 0), me.position + Vector3(0, 1.15, 0), 50.0, 4.0]
	var r := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if not me.locked or me != f1 or not siege.up(me.foe):
		if r.length() > 0.2 and not _menu.visible: _look(r * r.length() * STICK_LOOK * dt * Vector2(1.0, 0.7))
		var to3 := Vector3(sin(_cam_yaw) * cos(_cam_pitch), -sin(_cam_pitch), cos(_cam_yaw) * cos(_cam_pitch))
		var piv := me.position + Vector3(-to3.z, 0, to3.x).normalized() * 0.75 + Vector3(0, 1.50 * s, 0); var w := piv - to3 * 3.7; w.y = maxf(w.y, 0.35)
		return [w, piv + to3, 54.0, 24.0]
	if absf(r.x) > 0.75: siege.cycle(1 if r.x > 0.0 else -1); siege._flick = 0.35 # held over: once
	elif absf(r.x) < 0.3: siege._flick = minf(siege._flick, 0.1)
	_cam_pitch = 0.14; var fd := me.to_foe(); var sep := me.dist()
	_cam_yaw = lerp_angle(_cam_yaw, atan2(fd.x, fd.z), 1.0 - exp(-(6.5 if me.lock_t > 0.5 else 9.0) * dt))
	var to := Vector3(sin(_cam_yaw), 0, cos(_cam_yaw)); var rt := Vector3(-to.z, 0, to.x); var near := smoothstep(4.5, 1.4, sep)
	return [me.position - to * (3.35 + near * 0.35) + rt * (0.70 + near * 1.15) + Vector3(0, 1.95 * (0.5 + 0.5 * s), 0), me.position.lerp(me.foe.position, clampf(0.55 - sep * 0.02, 0.3, 0.6)) + Vector3(0, 1.10, 0), 54.0, 14.0]

func _camera(dt: float) -> void:
	var want: Vector3; var look: Vector3; var fov := 52.0; var k := 9.0
	var mid := (f1.position + f2.position) * 0.5; var sep := f1.dist()
	if selecting:
		want = Vector3(sin(_time * 0.5) * 0.10, 1.34 + 0.03 * sin(_time * 0.7), 7.75); look = Vector3(0, 1.17, 3.0); fov = 26.5; k = 30.0 if _cam_pos.distance_to(want) > 0.6 else 5.0; if k > 20.0: cam.fov = fov
	elif phase == "menu":
		want = Vector3(sin(_time * 0.12) * 0.5 + 0.1, 1.35, 6.9); look = Vector3(-0.75, 1.25, 2.6); fov = 42; k = 3.0
	elif _exec and is_instance_valid(_exec):
		_exec_t += dt; var f := _exec.fwd(); var s := Vector3(f.z, 0, -f.x) * _exec_side
		want = mid + s * (2.9 - 0.25 * _exec_t) - f * (0.9 - 0.8 * _exec_t) + Vector3(0, 1.15, 0); look = mid + Vector3(0, 1.12, 0); fov = 46; k = 12.0
		if _exec.st != Fighter.S.EXEC: _exec = null
	elif teams:
		var c := _team_cam(dt); want = c[0]; look = c[1]; fov = c[2]; k = c[3]
	elif phase == "intro" and _pt < 1.3:
		var a := f1.position; want = a + Vector3((1.6 - _pt * 0.6) * _side, 1.0 + _pt * 0.35, (1.9 + _pt * 0.6) * _side); look = mid + Vector3(0, 1.25, 0); fov = 48; k = 5.0
	elif phase in ["ko", "end"] and _winner:
		var l := _winner.foe; var f2_ := (l.position - _winner.position).normalized(); var s2 := Vector3(f2_.z, 0, -f2_.x)
		if _pt < 1.5: want = mid + s2 * 3.6 + Vector3(0, 1.0, 0); look = mid + Vector3(0, 0.9, 0)
		else: want = _winner.position + f2_ * 2.6 + s2 * (1.1 + 0.15 * _pt) + Vector3(0, 1.25, 0); look = _winner.position + Vector3(0, 1.25 * _winner.rig.s, 0)
		fov = 46; k = 4.0
	elif mode == "versus":
		var ax := (f2.position - f1.position).normalized(); var s3 := Vector3(ax.z, 0, -ax.x)
		if s3.dot(_duo_side) < 0: s3 = -s3
		_duo_side = _duo_side.slerp(s3, 1.0 - exp(-2.5 * dt)).normalized()
		want = mid + _duo_side * (3.4 + sep * 0.72) + Vector3(0, 1.7 + sep * 0.08, 0); look = mid + Vector3(0, 1.0, 0); k = 6.0
	elif not f1.locked:
		var r := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
		if r.length() > 0.2 and free_cam(): _look(r * r.length() * STICK_LOOK * dt * Vector2(1.0, 0.7))
		var to3 := Vector3(sin(_cam_yaw) * cos(_cam_pitch), -sin(_cam_pitch), cos(_cam_yaw) * cos(_cam_pitch))
		var piv := f1.position + Vector3(-to3.z, 0, to3.x).normalized() * 0.80 + Vector3(0, 1.46 * f1.rig.s, 0)
		want = piv - to3 * 3.4; want.y = maxf(want.y, 0.35); look = piv + to3; k = 24.0
	else:
		_cam_pitch = 0.14
		# orbit around the player rather than cutting through when the opponent changes sides
		var fd := f1.to_foe(); _cam_yaw = lerp_angle(_cam_yaw, atan2(fd.x, fd.z), 1.0 - exp(-6.5 * dt))
		var to := Vector3(sin(_cam_yaw), 0, cos(_cam_yaw)); var rt := Vector3(-to.z, 0, to.x)
		var near := smoothstep(4.5, 1.4, sep)
		var back := 2.75 + near * 0.35
		want = f1.position - to * back + rt * (0.70 + near * 1.25) + Vector3(0, 1.72 * (0.5 + 0.5 * f1.rig.s), 0)
		look = f1.position.lerp(f2.position, clampf(0.55 - sep * 0.02, 0.3, 0.6)) + Vector3(0, 1.12, 0)
		fov = 50.0 + clampf(f1.vel.length() - 4.0, 0, 5) * 1.0; k = 14.0
	var l2 := Vector2(want.x, want.z).length()
	if teams: want = siege.cam_fit(Vector3(look.x, want.y, look.z) if _exec else (_eye().position + Vector3(0, want.y, 0)), want)
	elif l2 > 11.6: want.x *= 11.6 / l2; want.z *= 11.6 / l2; want.y += minf(1.2, (l2 - 11.6) * 0.4)
	_cam_pos = _cam_pos.lerp(want, 1.0 - exp(-k * dt)); _cam_look = _cam_look.lerp(look, 1.0 - exp(-(k + 3.0) * dt))
	cam.fov = lerpf(cam.fov, fov, 1.0 - exp(-6.0 * dt))
	var s4 := _shake * _shake * 0.35
	cam.position = _cam_pos + Vector3(sin(_time * 91.0), sin(_time * 77.0 + 2.0), sin(_time * 83.0 + 4.0)) * s4
	if cam.position.distance_to(_cam_look) > 0.1: cam.look_at(_cam_look)
	_key.basis = cam.basis * Basis.from_euler(Vector3(-0.55, 0.75, 0))
	cam.rotation.z += sin(_time * 63.0) * s4 * 0.12

func _unhandled_input(e: InputEvent) -> void:
	if teams and e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and phase == "fight": siege.cycle(1 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1); return
	if e is InputEventMouseMotion:
		if free_cam(): _look(e.relative * MOUSE_LOOK)
		return
	if Binds.hit(e, "debug"): hud.debug = not hud.debug
	if Binds.hit(e, "dummy") and training: dummy_mode = {stand = "guard", guard = "fight", fight = "stand"}[dummy_mode]; f2.brain.passive = dummy_mode != "fight"; f2.brain.block = dummy_mode == "guard"
	if Binds.hit(e, "fullscreen"): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
	if Binds.hit(e, "pause") and phase != "menu": _menu.toggle_pause()

## The material cache would otherwise outlive the renderer and crash the game as it closes
func _exit_tree() -> void: Mats._cache.clear()

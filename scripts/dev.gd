extends Node
## Automated checks. --sim: CPU vs CPU without graphics, prints balance stats. --shots: screenshots of a CPU fight. --bench: frame times.
var g: Node
var n := 0
var ft: Array[float] = []
var gt: Array[float] = []
var res := {}
var t := 0.0
var rounds := 0
var last := ""
var seen := {}
var script_i := 0
var shot_i := 0
var done := {}
func _ready() -> void: g = get_parent(); call_deferred("_go")
func _arg(k: String, dflt: String) -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with(k + "="): return a.split("=")[1]
	return dflt
func _snap(nm: String) -> void:
	if done.has(nm): return
	done[nm] = true; get_viewport().get_texture().get_image().save_png("res://shots/t_%02d_%s.png" % [shot_i, nm]); shot_i += 1
func _key(k: int, on: bool) -> void:
	var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = on; Input.parse_input_event(e)
func _mouse(b: int, on: bool) -> void:
	var e := InputEventMouseButton.new(); e.button_index = b; e.pressed = on; Input.parse_input_event(e)
func _expect(what: String, ok: bool) -> void: print("PASS " if ok else "FAIL ", what)
func _wait(s: float) -> void: await get_tree().create_timer(s, false).timeout
## Drives the real player controls and checks that each one does its job
func _input_test() -> void:
	var L := MOUSE_BUTTON_LEFT; var R := MOUSE_BUTTON_RIGHT
	g._menu.visible = false; g.start_match("training"); await _wait(1.9)
	var p: Fighter = g.f1; var o: Fighter = g.f2
	_expect("fight starts and player is human", g.phase == "fight" and p.brain is Brain.Human)
	if _arg("only", "") == "depth": await _depth_test(p, o); get_tree().quit(); return
	var z := p.position.z; _key(KEY_W, true); await _wait(0.5); _expect("W moves toward the opponent", p.position.z < z - 0.8); await _wait(0.5); _key(KEY_W, false); await _wait(0.2)
	var h := o.hp; _mouse(L, true); await _wait(0.06); _mouse(L, false); _expect("LMB starts light 1", p.move == "l1"); await _wait(0.24); _expect("light 1 connects", o.hp < h)
	_mouse(L, true); await _wait(0.06); _mouse(L, false); await _wait(0.12); _expect("LMB chains into light 2", p.move == "l2"); await _wait(0.2)
	await _wait(0.12); _key(KEY_F, true); await _wait(0.06); _key(KEY_F, false); await _wait(0.12); _expect("F after two lights is the launcher", p.move == "h2"); await _wait(1.6)
	p.position = Vector3(0, 0, 3); o.position = Vector3(0, 0, -3); p.qi = p.d.qi; _mouse(R, true); await _wait(0.1); _key(KEY_F, true); await _wait(0.08); _key(KEY_F, false); _mouse(R, false); _expect("RMB+F is special skill 1", p.move == "azure"); await _wait(2.2)
	p.qi = p.d.qi; _mouse(R, true); await _wait(0.1); _mouse(L, true); await _wait(0.08); _mouse(L, false); _mouse(R, false); _expect("RMB+LMB is special skill 2", p.move == "crimson"); await _wait(2.4)
	p.qi = 5.0; _mouse(R, true); await _wait(0.1); _mouse(L, true); await _wait(0.06); _mouse(L, false); _mouse(R, false); _expect("without Qi the chord is a normal attack", p.move == "l1"); p.qi = p.d.qi; await _wait(1.0)
	_key(KEY_CTRL, true); await _wait(0.08); _key(KEY_CTRL, false); _expect("Ctrl throws Phantom Edges", p.move == "edge"); await _wait(1.4)
	p.essence = 40.0; _key(KEY_Q, true); await _wait(0.08); _key(KEY_Q, false); _expect("Q needs a gold charge", p.st == Fighter.S.MOVE); await _wait(0.4); p.essence = 100.0; _key(KEY_Q, true); await _wait(0.08); _key(KEY_Q, false); _expect("Q releases Power Surge", p.move == "surge" and is_equal_approx(p.essence, 50.0)); await _wait(1.6)
	p.swap_cd = 0.0; _key(KEY_TAB, true); await _wait(0.08); _key(KEY_TAB, false); _expect("Tab changes the weapon", p.slot == 1 and p.d.weapon == "qiang" and p.swap_cd > 8.0); await _wait(0.4); _key(KEY_TAB, true); await _wait(0.08); _key(KEY_TAB, false); _expect("not again at once", p.slot == 1); await _wait(0.3); p.take_up(0); p.swap_cd = 0.0
	_key(KEY_SPACE, true); await _wait(0.08); _key(KEY_SPACE, false); await _wait(0.1); _expect("Space jumps", p.st == Fighter.S.JUMP and p.air > 0.3); _mouse(L, true); await _wait(0.06); _mouse(L, false); _expect("LMB in the air is an aerial slash", p.move == "a1"); await _wait(1.4); _expect("lands again", p.can_act() and p.air == 0.0)
	_key(KEY_SPACE, true); await _wait(0.08); _key(KEY_SPACE, false); await _wait(0.14); _key(KEY_F, true); await _wait(0.06); _key(KEY_F, false); _expect("F in the air is a plunge", p.move == "a2"); await _wait(1.4)
	_key(KEY_A, true); _key(KEY_SHIFT, true); await _wait(0.06); _expect("Shift dodges", p.st == Fighter.S.DODGE); await _wait(0.6); _expect("holding Shift sprints", p.sprinting); _key(KEY_SHIFT, false); _key(KEY_A, false); await _wait(0.4)
	p.position = Vector3(0, 0, 3); o.position = Vector3(0, 0, -3); _mouse(L, true); await _wait(0.05); _mouse(L, false); await _wait(0.24); _key(KEY_SHIFT, true); await _wait(0.06); _key(KEY_SHIFT, false); _expect("a dodge interrupts an attack", p.st == Fighter.S.DODGE); await _wait(0.34); _mouse(L, true); await _wait(0.06); _mouse(L, false); await _wait(0.1); _expect("the combo carries on after the dodge", p.move == "l2"); await _wait(1.2)
	_mouse(L, true); await _wait(0.05); _mouse(L, false); await _wait(0.24); _mouse(R, true); await _wait(0.08); _expect("guard interrupts an attack", p.st == Fighter.S.GUARD); _mouse(R, false); await _wait(1.0)
	p.position = Vector3(0, 0, 1.1); o.position = Vector3(0, 0, -1.1); await _wait(0.3); o.start_move("l1"); await _wait(0.13); p.start_move("l1"); await _wait(0.35); _expect("equal blows clash", p.stats.get("clashes", 0) + o.stats.get("clashes", 0) == 1); await _wait(1.4)
	# parry, block, veilstep against scripted attacks
	p.position = Vector3(0, 0, 1.2); o.position = Vector3(0, 0, -1.0); await _wait(0.4)
	var hp := p.hp; o.start_move("l1"); await _wait(0.20); _mouse(R, true); await _wait(0.25); _expect("tapping RMB late parries", p.stats.parries >= 1 and p.hp == hp); _mouse(R, false); await _wait(1.4)
	p.position = Vector3(0, 0, 1.2); o.position = Vector3(0, 0, -1.0); _mouse(R, true); await _wait(0.5); o.start_move("l1"); await _wait(0.6); _expect("holding RMB blocks", p.stats.blocks == 1); _mouse(R, false); await _wait(1.0)
	p.position = Vector3(0, 0, 1.6); o.position = Vector3(0, 0, -1.6); o.start_move("azure"); while o.threat() > 0.10: await get_tree().process_frame
	_mouse(R, true); await _wait(0.35); _mouse(R, false); _expect("parrying azure gives a Veilstep", p.stats.veils == 1); await _wait(1.6)
	p.position = Vector3(0, 0, 1.6); o.position = Vector3(0, 0, -1.6); o.start_move("crimson"); while o.threat() > 0.15: await get_tree().process_frame
	_key(KEY_SHIFT, true); await _wait(0.1); _key(KEY_SHIFT, false); _expect("perfect dodge of crimson gives a Veilstep", p.stats.veils == 2); await _wait(2.0)
	hp = p.hp; p.position = Vector3(0, 0, 1.6); o.position = Vector3(0, 0, -1.6); _mouse(R, true); await _wait(0.5); o.start_move("crimson"); await _wait(1.3); _expect("crimson goes through a held guard", p.hp < hp); _mouse(R, false); await _wait(1.8)
	p.position = Vector3(0, 0, 1.2); o.position = Vector3(0, 0, -1.0); o._break(p); await _wait(0.5); _key(KEY_E, true); await _wait(0.08); _key(KEY_E, false); _expect("E on a broken opponent executes", p.st == Fighter.S.EXEC); await _wait(3.5); _expect("both recover after the execution", p.can_act() and o.can_act())
	_key(KEY_ESCAPE, true); _key(KEY_ESCAPE, false); await get_tree().process_frame; await get_tree().process_frame; _expect("Esc pauses", get_tree().paused); _key(KEY_ESCAPE, true); _key(KEY_ESCAPE, false); await get_tree().process_frame; await get_tree().process_frame; _expect("Esc resumes", not get_tree().paused)
	g.quit_to_menu(); await _wait(0.2); _expect("menu returns", g.phase == "menu"); g.pick = 1; g.start_match("cpu"); await _wait(0.3); _expect("can play as Tie Luo", g.f1.d.model == "rakshasa"); g.quit_to_menu(); await _wait(0.1); g.start_match("versus"); await _wait(2.0); _expect("versus mode starts with two humans", g.f2.brain is Brain.Human and g.phase == "fight")
	get_tree().quit()
func _place(p: Fighter, o: Fighter, gap: float) -> void:
	_mouse(MOUSE_BUTTON_RIGHT, false); p._to_move(); o._to_move(); p.air = 0.0; o.air = 0.0; p.invuln = 0.0; o.invuln = 0.0; p.hp = p.d.hp; o.hp = o.d.hp; p.qi = p.d.qi; o.qi = o.d.qi; p.vel = Vector3.ZERO; o.vel = Vector3.ZERO
	p.position = Vector3(0, 0, gap / 2); o.position = Vector3(0, 0, -gap / 2); p.yaw = PI; o.yaw = 0.0; await _wait(0.4)
## Grabs, held-back heavies, and one press for every parry
## Takes the first blows of a move, then answers the next one: --answer who=0. Lists every blow that could not be parried or dodged.
class Answer extends Brain:
	var mode := "parry"
	var take := 1              ## blows to take first
	var got := 0
	var tried := false
	func think(f: Fighter, _dt: float) -> Dictionary:
		var out := {mv = Vector3.ZERO, guard = false, sprint = false}; var th := f.foe.threat()
		if got >= take and th < (0.09 if mode == "parry" else 0.12):
			if mode == "parry": out.guard = true; tried = true
			elif not tried: f.press("dodge"); tried = true
			if mode == "dodge": out.mv = Vector3(1, 0, 0)
		return out
## The limits of breaking out of a hit: --answer rules=1
func _break_rules() -> void:
	g._menu.visible = false; g.pick = 0; g.start_match("training"); await _wait(1.8); var p: Fighter = g.f1; var o: Fighter = g.f2; var hb := Hold.new(); p.brain = hb
	var struck := func(kind: String, fresh := true) -> void:
		if fresh: p._breaks = 0; p._hurt_t = 0.0; p.qi = p.d.qi
		hb.on = false; p._to_move(); p.air = 0.0; p.hp = p.d.hp; p._buf = ""; p.position = Vector3(0, 0, 0.9); o.position = Vector3(0, 0, -0.9); p.yaw = PI; await _frames(); await _frames(); p.take_hit(o, 10.0, 2.0, kind, "normal", p.position + Vector3.UP); await _wait(0.12)
	await struck.call("light"); var q := p.qi; hb.on = true; await _wait(0.05); _expect("guard breaks out of a light hit", p.st == Fighter.S.GUARD); var c1 := q - p.qi
	await struck.call("light", false); q = p.qi; hb.on = true; await _wait(0.05); _expect("the second time costs more: %.0f, then %.0f Qi" % [c1, q - p.qi], p.st == Fighter.S.GUARD and q - p.qi > c1 + 1.0)
	await struck.call("light"); q = p.qi; p.press("dodge"); await _wait(0.05); _expect("so does dodge, for %.0f Qi" % (q - p.qi), p.st == Fighter.S.DODGE and q - p.qi > 12.0)
	await struck.call("light"); p.qi = 3.0; hb.on = true; p.press("dodge"); await _wait(0.1); _expect("not without Qi", p.st == Fighter.S.REACT)
	await struck.call("light"); hb.on = true; p.guard_t = 9.0; p._pressed = true; await _wait(0.1); _expect("holding guard is not enough, it takes a new press", p.st == Fighter.S.REACT)
	for k: String in ["launch", "knock"]: await struck.call(k); hb.on = true; p.press("dodge"); await _wait(0.1); _expect("no way out of a %s" % k, p.st == Fighter.S.REACT); await _wait(1.6)
	for r: String in ["broken", "recoil", "veiled"]: await struck.call("light"); p.do_react(r); await _wait(0.1); hb.on = true; p.press("dodge"); await _wait(0.1); _expect("nor out of being %s" % r, p.st == Fighter.S.REACT and p.react == r)
	await struck.call("light"); hb.on = true; await _wait(0.06); hb.on = false; await _wait(1.8); _expect("cheap again after a while", p._breaks == 0)
	get_tree().quit()
## Taps guard as fast as fingers go and nothing else, except to execute: --sim turtle=mash. Should lose.
class Masher extends Brain:
	var c := 0.0
	func think(f: Fighter, dt: float) -> Dictionary:
		c += dt; var out := {mv = Vector3.ZERO, guard = fmod(c, 0.14) < 0.07, sprint = false}
		if f.foe.st == Fighter.S.REACT and f.foe.react == "broken":
			if f.foe.t > 0.2 and f.dist() < 3.2: f.press("execute")
			out.mv = f.to_foe()
		return out
func _answer_test() -> void:
	if _arg("rules", "") != "": _break_rules(); return
	g._menu.visible = false; g.pick = int(_arg("who", "0")); g.start_match("training"); await _wait(1.8); var p: Fighter = g.f1; var o: Fighter = g.f2; var bad := []; var n_ := 0
	var plans := []
	p.take_up(int(_arg("slot", "0")))
	for m: String in (p.d.moves if p.slot == 0 else p.d.own):
		var w: Dictionary = p.d.moves[m]
		if w.hits.size() > 1 and not w.has("back") and not w.has("aerial"): for k in range(1, w.hits.size()): plans.append([m, k])
	for k in range(1, p.d.light.size()): plans.append(["chain", k])
	for pl in plans:
		for mode: String in ["parry", "dodge"]:
			p._to_move(); o._to_move(); p.chain = 0; o.hp = o.d.hp; o.qi = o.d.qi; p.qi = p.d.qi; p.invuln = 0.0; o.invuln = 0.0; o.edge_cd = 0.0; var gap: float = maxf(1.7, float(p.d.get("near", 1.1)) + 0.4); p.position = Vector3(0, 0, gap / 2); o.position = Vector3(0, 0, -gap / 2); p.yaw = PI; o.yaw = 0.0; p.air = 0.0; o.air = 0.0; p.vel = Vector3.ZERO; o.vel = Vector3.ZERO
			var br := Answer.new(); br.mode = mode; br.take = pl[1]; o.brain = br; await _wait(0.5)
			var h0: int = p.stats.hits; var p0: int = o.stats.parries; var chain: bool = pl[0] == "chain"; var res := "?"; var t0 := 0.0; o.guard_gap = 9.0
			if chain: p.press("light")
			else: p.start_move(pl[0])
			while t0 < 2.6 and res == "?":
				await get_tree().process_frame; t0 += get_process_delta_time(); br.got = p.stats.hits - h0
				if chain and p.st == Fighter.S.ATTACK and p._buf == "" and p.t > p.mv.cancel - 0.1 and br.got <= pl[1]: p.press("light")
				if o.stats.parries > p0: res = "parry"
				elif br.got > pl[1]: res = "HIT"
				elif br.tried and o.st == Fighter.S.DODGE and o.t > 0.2: res = "dodge"
				elif t0 > 0.3 and p.st == Fighter.S.MOVE and p._buf == "": break
				elif o.st == Fighter.S.REACT and o.react in ["knock", "launch"]: res = "down"; break
			if res != "?" and res != "down": n_ += 1
			if res == "HIT": bad.append("%s blow %d %s" % [pl[0], pl[1] + 1, mode])
			await _wait(0.9)
	print("ANSWER %s: %d of %d answered. Missed: %s" % [p.d.name, n_ - bad.size(), n_, ", ".join(bad)]); get_tree().quit()
## Pictures of one map: --maps map=1 [card=1 saves the picture for the select screen]
func _maps() -> void:
	g._menu.visible = false; g.start_match("training"); var id: String = Arena.MAPS[g.map_now].id
	if _arg("card", "") != "":
		g.arena.set_quality(2); await _wait(2.4); g.hud.visible = false; g.f1.visible = false; g.f2.visible = false; g.set_process(false); g._post.set_shader_parameter("pulse", 0.0)
		g.cam.fov = 58; g.cam.look_at_from_position(Vector3(2.4, 1.5, 9.6), Vector3(-0.4, 3.1, -10.0)); await get_tree().create_timer(0.8).timeout
		var im := get_viewport().get_texture().get_image(); im.resize(960, 540, Image.INTERPOLATE_LANCZOS); im.save_png("res://assets/textures/map_%s.png" % id); print("PASS card ", id); get_tree().quit(); return
	g.hud.visible = false; await _wait(2.2); _snap(id + "_fight"); g.f1.locked = false
	for k in 3: g._cam_yaw = PI * 0.5 * k - 0.35; await _wait(0.5); _snap(id + "_look%d" % k)
	get_tree().quit()
## Lock on, unlock, and what follows from it: --lock
func _lock_test() -> void:
	g._menu.visible = false; g.pick = int(_arg("who", "0")); g.start_match("training"); await _wait(1.9); var p: Fighter = g.f1; var o: Fighter = g.f2; var sh := _arg("shoot", "") != ""
	var ang := func() -> float: return rad_to_deg(p.fwd().angle_to(p.to_foe()))
	var place := func() -> void: p._to_move(); o._to_move(); p.chain = 0; o.hp = o.d.hp; p.vel = Vector3.ZERO; o.vel = Vector3.ZERO; p.position = Vector3(0, 0, 0.8); o.position = Vector3(0, 0, -0.8); p.yaw = PI; o.yaw = 0.0; g._cam_yaw = PI; await _wait(0.4)
	await place.call(); _expect("a duel starts locked on", p.locked and ang.call() < 5.0); if sh: _snap("lock_on")
	_mouse(MOUSE_BUTTON_MIDDLE, true); await _wait(0.05); _mouse(MOUSE_BUTTON_MIDDLE, false); _expect("middle mouse unlocks", not p.locked); if sh: await _wait(0.4); _snap("lock_off")
	var y0: float = g._cam_yaw; var mm := InputEventMouseMotion.new(); mm.relative = Vector2(400, 0); Input.parse_input_event(mm); await _frames(); _expect("the mouse turns the camera right by %.0f degrees" % rad_to_deg(wrapf(y0 - g._cam_yaw, -PI, PI)), wrapf(y0 - g._cam_yaw, -PI, PI) > 0.5)
	if sh: mm = InputEventMouseMotion.new(); mm.relative = Vector2(300, 0); Input.parse_input_event(mm); await _wait(0.4); _snap("lock_away")
	await place.call(); _key(KEY_S, true); await _wait(0.6); _expect("walking away turns the back on the opponent", ang.call() > 150.0); _key(KEY_S, false); await _wait(0.4); _expect("and it stays turned", ang.call() > 150.0)
	p.position = Vector3(0, 0, 0.8); o.position = Vector3(0, 0, -0.8); p.vel = Vector3.ZERO; var h := o.hp; p.press("light"); await _wait(0.6); _expect("a blow goes where you face, not at the opponent", o.hp == h and ang.call() > 150.0)
	await _wait(0.8); await place.call(); p.yaw = 0.0; h = o.hp; _key(KEY_W, true); await _wait(0.03); p.press("heavy"); await _wait(0.05); _key(KEY_W, false); await _wait(0.9); _expect("pointing at the opponent while striking turns and hits", o.hp < h)
	await _wait(1.6); await place.call(); p.yaw = 0.0; h = p.hp; _mouse(MOUSE_BUTTON_RIGHT, true); await _wait(0.4); o.start_move("l1"); await _wait(0.5); _mouse(MOUSE_BUTTON_RIGHT, false); _expect("guard does not cover the back", p.hp < h - 10.0)
	await _wait(1.0); await place.call(); p.yaw = PI / 2; p.edge_cd = 0.0; h = o.hp; var hz: bool = p.d.moves.edge.has("proj")
	if hz: p.press("edge"); await _wait(0.9); _expect("thrown blades fly where you face", o.hp == h)
	await _wait(1.0); await _tap(KEY_T); _expect("T locks on again", p.locked); await _wait(0.6); _expect("and faces the opponent", ang.call() < 8.0)
	_pad(JOY_BUTTON_RIGHT_STICK, true); await _wait(0.05); _pad(JOY_BUTTON_RIGHT_STICK, false); await _frames(); _expect("R3 on a gamepad unlocks", not p.locked)
	y0 = g._cam_yaw; _axis(JOY_AXIS_RIGHT_X, 1.0); await _wait(0.4); _axis(JOY_AXIS_RIGHT_X, 0.0); _expect("the right stick turns the camera", wrapf(y0 - g._cam_yaw, -PI, PI) > 0.5)
	g.begin_round(); await _wait(1.9); _expect("the choice lasts into the next round", not p.locked); g.start_match("training"); await _wait(0.2); _expect("a new match starts locked on", g.f1.locked)
	var c := ConfigFile.new(); c.set_value("controls", "layout", Binds.LAYOUT); c.set_value("controls", "dodge", ["k%d" % KEY_T, "", ""]); Binds.read(c); _expect("an older settings file keeps its keys", Binds.map.dodge[0] == "k%d" % KEY_T and Binds.map.lock[1] == "" and Binds.map.lock[0] == "m%d" % MOUSE_BUTTON_MIDDLE); Binds.map = Binds.defaults()
	get_tree().quit()
## Getting up and the side roll: --ground
func _ground_test() -> void:
	g._menu.visible = false; g.pick = int(_arg("who", "0")); g.start_match("training"); await _wait(1.8); var p: Fighter = g.f1; var o: Fighter = g.f2; var hb := Hold.new()
	var hit_at := func(at: float) -> bool: # does a blow at this moment of the current reaction connect?
		var s := p.seq; var h := p.hp
		while p.t < at and p.seq == s: await get_tree().process_frame
		p.take_hit(o, 10.0, 2.0, "light", "normal", p.position + Vector3.UP); return p.hp < h
	var down := func(key: int) -> void: # knock the player down, then press dodge on the ground
		p._to_move(); o._to_move(); p.hp = p.d.hp; p.qi = p.d.qi; p.air = 0.0; p.position = Vector3(0, 0, 1.2); o.position = Vector3(0, 0, -1.2); p.yaw = PI; p.vel = Vector3.ZERO; await _wait(0.4); p.do_react("knock")
		if key != 0:
			while p.t < 0.6: await get_tree().process_frame
			if key > 0: _key(key, true)
			_key(KEY_SHIFT, true); await _wait(0.05); _key(KEY_SHIFT, false)
			if key > 0: _key(key, false)
	await down.call(0); _expect("nothing hits a fighter on the ground", not await hit_at.call(0.7)); _expect("still safe while the feet land", not await hit_at.call(1.1)); _expect("but no longer once up", await hit_at.call(1.27))
	for k in [[KEY_A, -1.0], [KEY_D, 1.0], [-1, 0.0]]:
		await down.call(k[0]); _expect("dodge rolls aside", p.rolling()); _expect("safe early in the roll", not await hit_at.call(0.2)); var x := p.position.x
		while p.rolling() and p.t < 0.40: await get_tree().process_frame
		var gone: float = (p.position - Vector3(0, 0, 1.2)).dot(Vector3.RIGHT); _expect("rolled %.1f m to the side pressed" % gone, absf(gone) > 1.8 and (k[1] == 0.0 or signf(gone) == k[1]) and absf(p.position.z - 1.2) < 1.0); _expect("open at the end of the roll", await hit_at.call(0.41))
	await down.call(0)
	while p.t < 1.0: await get_tree().process_frame
	_key(KEY_L, true)
	while p.st == Fighter.S.REACT and p.react == "knock" and p.t < 1.5: await get_tree().process_frame
	await _frames(); _expect("holding guard gets up guarding", p.st == Fighter.S.GUARD and not p.downed()); _key(KEY_L, false); await _wait(0.3)
	await down.call(0); p.qi = 0.0; p.press("dodge"); await _wait(0.8); _expect("no Qi, no roll", not p.rolling())
	get_tree().quit()
## One dash gives one dash attack, however long Shift is held: --dash
func _dash_test() -> void:
	g._menu.visible = false
	for who in ([int(_arg("who", "0"))] if _arg("who", "") != "" else range(Moves.ROSTER.size())):
		g.pick = who; g.start_match("training"); await _wait(1.8); var p: Fighter = g.f1; var o: Fighter = g.f2; var dm: String = p.d.sprint_light
		for btn in (["light", "heavy"] if p.d.heavy.sprint == dm and not dm in [p.d.heavy.neutral, p.d.heavy.early, p.d.heavy.late] else ["light"]):
			var tally := []; var rest := []
			for round_ in 2: # the second time round is a fresh dash
				p._to_move(); o._to_move(); p.position = Vector3(0, 0, 4.5); o.position = Vector3(0, 0, -4.5); p.yaw = PI; p.vel = Vector3.ZERO; p.chain = 0; p.qi = p.d.qi; await _wait(0.3)
				_key(KEY_W, true); _key(KEY_SHIFT, true); await _wait(0.62); var was := p.seq; var cnt := 0; var t0 := Time.get_ticks_msec(); var sprang := p.sprinting
				while Time.get_ticks_msec() - t0 < 3200: # mash, still holding Shift, with a pause long enough to run again
					if p._buf == "" and (Time.get_ticks_msec() - t0 < 1500 or Time.get_ticks_msec() - t0 > 2500): p.press(btn)
					if p.seq != was:
						was = p.seq
						if p.st == Fighter.S.ATTACK: cnt += int(p.move == dm); rest.append(p.move)
					await get_tree().process_frame
				_key(KEY_SHIFT, false); _key(KEY_W, false); tally.append(cnt if sprang else -1); await _wait(0.9)
			_expect("%s: one dash attack per dash with %s, got %s (%s)" % [p.d.name, btn, tally, ",".join(rest)], tally == [1, 1])
	get_tree().quit()
func _depth_test(p: Fighter, o: Fighter) -> void:
	var R := MOUSE_BUTTON_RIGHT
	await _place(p, o, 1.9); o.brain.block = true; await _wait(0.4); _key(KEY_E, true); await _wait(0.08); _key(KEY_E, false); _expect("E starts a grab", p.move == "grab"); await _wait(0.5); _expect("a grab catches a guarding opponent", p.move == "throw" and o.st == Fighter.S.HELD); await _wait(1.0); _expect("the throw hurts and knocks away", o.hp < o.d.hp - 80 and o.react == "knock"); await _wait(1.8); _expect("both recover after the throw", p.can_act() and o.can_act()); o.brain.block = false
	await _place(p, o, 1.9); o.start_move("grab"); await _wait(0.2); _mouse(R, true); await _wait(0.25); _expect("a parry does not stop a grab", p.st == Fighter.S.HELD); _mouse(R, false); await _wait(2.6); _expect("free again after being thrown", p.can_act())
	await _place(p, o, 1.9); o.start_move("grab"); await _wait(0.18); _key(KEY_SHIFT, true); await _wait(0.06); _key(KEY_SHIFT, false); await _wait(0.4); _expect("a dodge beats a grab", p.hp == p.d.hp and p.st != Fighter.S.HELD); await _wait(0.8)
	await _place(p, o, 1.9); o.start_move("grab"); await _wait(0.06); _key(KEY_SPACE, true); await _wait(0.06); _key(KEY_SPACE, false); await _wait(0.35); _expect("a jump beats a grab", p.hp == p.d.hp and p.st == Fighter.S.JUMP); await _wait(1.0)
	await _place(p, o, 1.9); o.start_move("grab"); await _wait(0.1); _mouse(MOUSE_BUTTON_LEFT, true); await _wait(0.06); _mouse(MOUSE_BUTTON_LEFT, false); await _wait(0.35); _expect("an attack beats a grab", o.hp < o.d.hp and p.hp == p.d.hp); await _wait(1.0)
	await _place(p, o, 1.7); p.start_move("grab"); o.start_move("grab"); await _wait(0.5); _expect("two grabs push each other off", p.react == "clash" and o.react == "clash" and p.hp == p.d.hp); await _wait(0.6)
	# a held guard parries once, then blocks
	var pa: int = p.stats.parries; var bl: int = p.stats.blocks
	await _place(p, o, 1.7); o.start_move("h3"); o.chain = 1; while o.threat() > 0.08: await get_tree().process_frame
	_mouse(R, true); await _wait(0.9); _mouse(R, false); print("   held: parries ", p.stats.parries - pa, " blocks ", p.stats.blocks - bl); _expect("holding on after a parry only blocks", p.stats.parries - pa == 1 and p.stats.blocks - bl >= 1); await _wait(0.6)
	pa = p.stats.parries; await _place(p, o, 1.7); o.start_move("h3"); o.chain = 1; while o.threat() > 0.08: await get_tree().process_frame
	_mouse(R, true); while p.stats.parries == pa and o.st == Fighter.S.ATTACK: await get_tree().process_frame
	_mouse(R, false); await _wait(0.05); _mouse(R, true); await _wait(0.5); _mouse(R, false); _expect("a new press parries the next hit too", p.stats.parries - pa == 2); await _wait(0.8)
	# held heavy
	await _place(p, o, 3.4); _key(KEY_F, true); await _wait(0.55); _expect("holding F holds the heavy back", p.move == "h1" and p.holding); _key(KEY_F, false); await _wait(0.12); _expect("letting go releases it", not p.holding and p.t > p.mv.hold + 0.05); await _wait(1.3)
	await _place(p, o, 3.4); _key(KEY_F, true); await _wait(0.95); _expect("it cannot be held forever", not p.holding); _key(KEY_F, false); await _wait(1.3)
	await _place(p, o, 3.4); _key(KEY_F, true); await _wait(0.06); _key(KEY_F, false); await _wait(0.40); _expect("a tap is as fast as before", p.t > 0.40); await _wait(1.3)
	await _place(p, o, 3.4); _key(KEY_F, true); await _wait(0.4); _mouse(R, true); await _wait(0.08); _expect("guard calls off a held heavy", p.st == Fighter.S.GUARD); _mouse(R, false); _key(KEY_F, false); await _wait(0.4)
	pa = o.stats.parries; await _place(p, o, 2.4); var hb := Hold.new(); var ob: Brain = o.brain; o.brain = hb; _key(KEY_F, true); await _wait(0.40); hb.on = true; await _wait(0.12); hb.on = false; await _wait(0.12); _key(KEY_F, false); await _wait(0.6); _expect("a held heavy beats an early parry", o.stats.parries == pa and o.hp < o.d.hp); o.brain = ob; await _wait(1.6)
	await _place(p, o, 2.2)
func _pad(b: int, on: bool) -> void:
	var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = on; Input.parse_input_event(e)
func _axis(a: int, v: float) -> void:
	var e := InputEventJoypadMotion.new(); e.axis = a; e.axis_value = v; Input.parse_input_event(e)
func _tap(k: int) -> void: _key(k, true); await _frames(); _key(k, false); await _frames()
func _frames() -> void: for i in 3: await get_tree().process_frame
## Rebinds through the real controls screen, then checks the new inputs in a fight
func _rebind_test() -> void:
	var m: Control = g._menu; g.pick = 0; m.open_controls(); await _frames(); var c: Control = m.controls
	c.begin("light", 0); await _tap(KEY_F); _expect("light attack rebinds to F", Binds.map.light[0] == "k%d" % KEY_F and not c.capturing())
	c.begin("heavy", 0); _mouse(MOUSE_BUTTON_XBUTTON1, true); await _frames(); _mouse(MOUSE_BUTTON_XBUTTON1, false); await _frames(); _expect("heavy rebinds to a side mouse button", Binds.map.heavy[0] == "m%d" % MOUSE_BUTTON_XBUTTON1)
	c.begin("surge", 0); await _tap(KEY_E); _expect("taking a used key swaps the two", Binds.map.surge[0] == "k%d" % KEY_E and Binds.map.execute[0] == "k%d" % KEY_Q)
	c.begin("forward", 0); await _tap(KEY_UP); _expect("movement rebinds", Binds.map.forward[0] == "k%d" % KEY_UP)
	c.begin("edge", 0); await _tap(KEY_ESCAPE); _expect("Esc cancels a rebind and stays on the screen", Binds.map.edge[0] == "k%d" % KEY_CTRL and not c.capturing() and m.controls != null)
	c.begin("guard", 2); await _tap(KEY_G); _expect("the gamepad column ignores keys", c.capturing()); _axis(JOY_AXIS_TRIGGER_LEFT, 0.9); await _frames(); _axis(JOY_AXIS_TRIGGER_LEFT, 0.0); await _frames(); _expect("guard rebinds to LT", Binds.map.guard[2] == "a%d" % JOY_AXIS_TRIGGER_LEFT)
	c.begin("dodge", 2); _pad(JOY_BUTTON_B, true); await _frames(); _pad(JOY_BUTTON_B, false); await _frames(); _expect("gamepad buttons swap too", Binds.map.dodge[2] == "b1" and Binds.map.execute[2] == "b%d" % JOY_BUTTON_RIGHT_SHOULDER)
	c.begin("pause", 1); await _tap(KEY_P)
	c.slots.edge[2].grab_focus(); await _tap(KEY_DELETE); _expect("Delete clears a slot", Binds.map.edge[2] == "")
	c.slots.sprint[0].grab_focus(); await _tap(KEY_ENTER); _expect("Enter on a slot starts a rebind", c.capturing()); await _tap(KEY_ENTER); await _frames(); _expect("Enter itself can be bound", Binds.map.sprint[0] == "k%d" % KEY_ENTER and not c.capturing())
	var want := Binds.map.duplicate(true); var f := ConfigFile.new(); f.load(g._cfg()); Binds.map = Binds.defaults(); Binds.read(f); _expect("bindings survive a save and load", Binds.map == want)
	f.set_value("controls", "layout", 1); Binds.read(f); _expect("settings from the old layout get the new defaults", Binds.map == Binds.defaults()); f.set_value("controls", "layout", Binds.LAYOUT)
	f.set_value("controls", "light", ["zzz", 5, "k1"]); f.set_value("controls", "heavy", "junk"); Binds.read(f); _expect("a damaged settings file falls back to defaults", Binds.map.light == Binds.defaults().light and Binds.map.heavy == Binds.defaults().heavy); Binds.map = want
	await _tap(KEY_ESCAPE); _expect("Esc leaves the controls screen", m.controls == null)
	m.visible = false; g.start_match("training"); await _wait(1.9); var p: Fighter = g.f1; var z := p.position.z
	_key(KEY_W, true); await _wait(0.3); _expect("the old key W no longer moves", absf(p.position.z - z) < 0.05); _key(KEY_W, false)
	_key(KEY_UP, true); await _wait(0.5); _expect("the new key moves", p.position.z < z - 0.5); _key(KEY_UP, false); await _wait(0.2)
	_mouse(MOUSE_BUTTON_LEFT, true); await _wait(0.06); _mouse(MOUSE_BUTTON_LEFT, false); _expect("old LMB no longer attacks", p.st != Fighter.S.ATTACK)
	_key(KEY_F, true); await _wait(0.06); _key(KEY_F, false); _expect("F attacks", p.move == "l1"); await _wait(1.2)
	_mouse(MOUSE_BUTTON_XBUTTON1, true); await _wait(0.06); _mouse(MOUSE_BUTTON_XBUTTON1, false); _expect("side mouse button is heavy", p.move == "h1"); await _wait(1.8)
	p.essence = 100.0; _key(KEY_E, true); await _wait(0.08); _key(KEY_E, false); _expect("E is now Power Surge", p.move == "surge"); await _wait(1.6)
	p.qi = p.d.qi; _mouse(MOUSE_BUTTON_RIGHT, true); await _wait(0.1); _key(KEY_F, true); await _wait(0.08); _key(KEY_F, false); _mouse(MOUSE_BUTTON_RIGHT, false); _expect("the skill chord follows the new light key", p.move == "crimson"); await _wait(2.4)
	_axis(JOY_AXIS_TRIGGER_LEFT, 1.0); await _wait(0.2); _expect("LT guards", p.st == Fighter.S.GUARD); _axis(JOY_AXIS_TRIGGER_LEFT, 0.0); await _wait(0.4)
	await _tap(KEY_P); _expect("P pauses", get_tree().paused); m.open_controls(); await _frames(); await _tap(KEY_ESCAPE); _expect("Esc goes back to the pause menu", m.controls == null and get_tree().paused); await _tap(KEY_P); _expect("P resumes", not get_tree().paused)
	g.quit_to_menu(); m.open_controls(); await _frames(); m.controls.reset(); _expect("reset restores the defaults", Binds.map == Binds.defaults()); m.close_controls()
	DirAccess.remove_absolute(g._cfg()); get_tree().quit()
## Changing weapons, strings of heavies, Power Surge and backstabs: --arms who=0
func _arms() -> void:
	g._menu.visible = false; g.pick = int(_arg("who", "0")); g.start_match("training"); await _wait(1.8); var p: Fighter = g.f1; var o: Fighter = g.f2; var nm: String = p.d.name; var gap := 1.9; var hb := Hold.new()
	var calm := func() -> void: p.brain = Brain.new(); o.brain = Brain.new(); p.take_up(0); o.take_up(0); p.swap_cd = 0.0; p._chain_t = 0.0; p.chain = 0; p.hstep = 0; p._buf = ""; p._back = false; p.edge_cd = 0.0; p.power = 0.0; await _place(p, o, gap)
	await calm.call(); p.qi = 20.0; p.press("swap"); await _wait(0.1); _expect("%s: calm change gives a third of the Qi (%.0f)" % [nm, p.qi], p.slot == 1 and p._held == 1 and p.can_act() and p.qi > 50.0 and p.qi < 66.0 and p.swap_cd > 8.0)
	p.press("swap"); await _wait(0.1); _expect("not again before it is ready", p.slot == 1); p._buf = ""
	p.start_move("grab" if p.d.model != "ember" else "crimson"); _expect("a skill of the main weapon draws it", p._held == 0); p._to_move(); _expect("and puts it away again", p._held == 1)
	for from in 2:
		await calm.call(); p.take_up(from); o.brain = Brain.new(); p.press("light"); await _wait(0.06); while not p.hit_i.has(0) and p.st == Fighter.S.ATTACK: await get_tree().process_frame
		p.qi = 20.0; p.press("swap"); var t0 := 0.0
		while p.slot == from and t0 < 1.2: p._buf_t = 0.2; await get_tree().process_frame; t0 += get_process_delta_time()
		_expect("in a combo with weapon %d it is an attack and fills the Qi" % (from + 1), p.st == Fighter.S.ATTACK and p.move == p.sets[1 - from].draw and p.qi >= p.d.qi - 0.1 and p._held == 1 - from)
		var h0 := p.stats.hits as int; await _wait(0.6); _expect("which lands", p.stats.hits > h0)
	for sl in 2:
		await calm.call(); p.take_up(sl); var want: Array = p.sets[sl].heavy.string; var got := []; var spent := []; var t1 := 0.0; var sq := p.seq; var q0 := p.qi; var free: float = p.qi
		p.press("heavy")
		while got.size() < want.size() and t1 < 9.0:
			await get_tree().process_frame; t1 += get_process_delta_time(); o.hp = o.d.hp
			if p.st == Fighter.S.ATTACK and p.seq != sq: sq = p.seq; got.append(p.move); spent.append(roundi(free - p.qi))
			if p.st == Fighter.S.ATTACK and p.t > p.mv.cancel - 0.1: p.press("heavy")
			free = p.qi
		_expect("weapon %d heavies run %s for %s Qi" % [sl + 1, got, spent], got == want and spent[-1] > spent[0])
		await calm.call(); p.take_up(sl); p.press("heavy"); await _wait(0.1); p.qi = 4.0; while p.st == Fighter.S.ATTACK and p.t < p.mv.cancel - 0.05: p.qi = 4.0; await get_tree().process_frame
		var was := p.seq; p.press("heavy"); await _wait(0.12); _expect("and stop without Qi", p.seq == was)
	await calm.call(); p.essence = 40.0; p.press("surge"); await _wait(0.1); _expect("no surge without a charge", p.can_act()); p._buf = ""
	await calm.call(); p.essence = 150.0; hb.on = true; o.brain = hb; await _wait(0.4); p.press("surge"); await _wait(0.08); _expect("a surge takes one of three charges", p.move == "surge" and is_equal_approx(p.essence, 100.0)); await _wait(0.75); _expect("and goes through a guard", o.hp < o.d.hp - 60.0)
	await calm.call(); await _wait(0.5); p.essence = 150.0; o.start_move("h1"); await _wait(0.05); p.press("surge"); var cut := false; var t2 := 0.0
	while t2 < 1.2: await get_tree().process_frame; t2 += get_process_delta_time(); if o.st == Fighter.S.REACT and p.move == "surge": cut = true
	_expect("it breaks through an attack already on its way", cut)
	await calm.call(); await _wait(0.5); p.essence = 150.0; p.press("surge"); while p.threat() > 0.10: await get_tree().process_frame
	o.press("dodge"); await _wait(0.5); _expect("but it can be dodged", o.hp == o.d.hp)
	for sl in 2:
		await calm.call(); p.take_up(sl); await _wait(0.5); o.start_move("azure"); while o.threat() > 0.10: await get_tree().process_frame
		var a := Answer.new(); a.take = 0; p.press("dodge"); await _wait(0.12); _expect("a Veilstep", p.st == Fighter.S.VEIL); var ch: float = p.essence
		while p.st == Fighter.S.VEIL and p.move != "stab": p.press("light" if sl == 0 else "heavy"); await get_tree().process_frame
		var h1: int = p.stats.hits; var fw := o.fwd(); _expect("leads to the backstab, with the main weapon", p.move == "stab" and p._held == 0 and (o.position - p.position).normalized().dot(fw) > 0.3); while p.st == Fighter.S.ATTACK: await get_tree().process_frame
		_expect("every blow of it lands (%d), %.0f damage" % [p.stats.hits - h1, o.d.hp - o.hp], p.stats.hits - h1 == p.d.moves.stab.hits.size() if p._held == 0 else p.stats.hits - h1 == p.sets[0].moves.stab.hits.size()); _expect("then the chosen weapon is back", p._held == sl)
	get_tree().quit()
## When does each blow really land, compared with its window in moves.gd? "-" = it missed
func _contact() -> void:
	g._menu.visible = false
	for who in ([int(_arg("who", "0"))] if _arg("who", "") != "" else range(Moves.ROSTER.size())):
		g.pick = who; g.start_match("training"); await _wait(1.8); var p: Fighter = g.f1; var o: Fighter = g.f2; var sl := int(_arg("slot", "0")); p.take_up(sl)
		for m: String in (p.d.moves if sl == 0 else p.d.own):
			var w: Dictionary = p.d.moves[m]
			if w.hits.is_empty(): continue
			var line := "%s/%s " % [p.d.model, m]
			for gap in ([1.5, 2.2, 3.0] if not w.has("type") else [2.0, 3.5, 5.0]):
				p._to_move(); o._to_move(); o.hp = o.d.hp; o.invuln = 0.0; p.position = Vector3(0, 0, gap / 2); o.position = Vector3(0, 0, -gap / 2); p.yaw = PI; o.yaw = 0.0; p.air = 0.0; o.air = 0.0; o.vel = Vector3.ZERO; p.vel = Vector3.ZERO; await _wait(0.35)
				if w.has("aerial") and m.begins_with("a"): p.air = 0.9
				p._back = false; p.start_move(m); var got := {}
				while p.st == Fighter.S.ATTACK:
					for i in w.hits.size(): if p.hit_i.has(i) and not got.has(i): got[i] = p.t
					await get_tree().process_frame
				line += "  @%.1f" % gap
				for i in w.hits.size(): line += (" %+.2f" % (got[i] - w.hits[i][0])) if got.has(i) else " -"
				await _wait(0.9)
			print(line)
	get_tree().quit()
## Contact sheet of real motion in the game: --reel who=crane seq=light,light,light step=3 cols=10 rows=3 out=name [gap=2.2] [foe=azure@0.4]
var _rc: Camera3D
func _reel() -> void:
	seed(3); g.pick = Moves.ROSTER.find_custom(func(x): return x.model == _arg("who", "crane")); if _arg("vs", "") != "": g.rival = int(_arg("vs", "1"))
	g._menu.visible = false; g.hud.visible = false; g.start_match("training"); await _wait(1.8)
	var p: Fighter = g.f1; var o: Fighter = g.f2; var gap := float(_arg("gap", "2.2")); p.position = Vector3(0, 0, gap / 2); o.position = Vector3(0, 0, -gap / 2); p.essence = 150; p.take_up(int(_arg("slot", "0"))); _rc = Camera3D.new(); _rc.fov = 40; g.add_child(_rc); _rc.current = true
	var fill := DirectionalLight3D.new(); fill.light_energy = 1.6; fill.rotation = Vector3(-0.6, 1.2, 0); g.add_child(fill)
	await _wait(0.4)
	var seq := Array(_arg("seq", "light").split(",")); var step := int(_arg("step", "3")); var cols := int(_arg("cols", "10")); var rows := int(_arg("rows", "3")); var W := 240; var H := 220
	var sh := Image.create(W * cols, H * rows, false, Image.FORMAT_RGB8); var k := 0; var fr := 0; var next := 0.0; var mid := Vector3.ZERO
	while k < cols * rows:
		if seq.size() and p._buf == "" and (p.can_act() or p.st == Fighter.S.JUMP or (p.st == Fighter.S.ATTACK and p.t >= p.mv.cancel - 0.05)):
			var a: String = seq[0]
			if a.begins_with("dodge"):
				if p.can_act(): p.dodge_dir = {dodgeb = Vector3(0, 0, 1), dodgel = Vector3(-1, 0, 0), dodgef = Vector3(0, 0, -1)}[a]; p._enter(Fighter.S.DODGE, 0.05); seq.pop_front()
			elif a.begins_with("go:"): var sb := Stroll.new(); sb.way = a.substr(3); p.brain = sb; seq.pop_front()
			elif a.begins_with("hold:"): var hb := Hold.new(); hb.heavy = true; p.brain = hb; p.start_move(a.substr(5)); seq.pop_front()
			elif a == "ground": p.do_react("knock"); p.vel = -p.fwd() * 6.0; get_tree().create_timer(0.62).timeout.connect(func(): p.press("dodge")); seq.pop_front()
			elif a.begins_with("@"): o.do_react(a.substr(1)); o.vel = -o.fwd() * 4.0; seq.pop_front()
			elif not a in ["light", "heavy", "azure", "crimson", "edge", "surge", "jump", "swap"]: p.start_move(a); seq.pop_front()
			elif p.st != Fighter.S.JUMP or p.vy < 1.0: p.press(a); seq.pop_front()
		mid = mid.lerp((p.position + o.position) * 0.5, 0.2) if fr > 0 else (p.position + o.position) * 0.5
		if _arg("solo", "") != "": # only the one, close up
			o.visible = false; p._ghost_next = 9.0; mid = p.position
			_rc.position = mid + Vector3(3.1, 1.3, -1.0); _rc.look_at(mid + Vector3(0, 0.95, 0))
		else: _rc.position = mid + Vector3(4.6, 1.5, 0.9); _rc.look_at(mid + Vector3(0, 0.95, 0))
		if fr % step == 0:
			await RenderingServer.frame_post_draw
			var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); var hh := im.get_height(); var ww := hh * W / H; im = im.get_region(Rect2i((im.get_width() - ww) / 2, 0, ww, hh)); im.resize(W, H, Image.INTERPOLATE_BILINEAR)
			sh.blit_rect(im, Rect2i(0, 0, W, H), Vector2i(W * (k % cols), H * (k / cols))); k += 1
		fr += 1; await get_tree().process_frame
	sh.save_png("res://shots/%s.png" % _arg("out", "reel")); get_tree().quit()
## Frame times while browsing the select screen at 1080p
func _select_fps() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var w := get_window(); w.borderless = true; w.size = Vector2i(1920, 1080); w.position = Vector2i.ZERO; await _wait(1.0)
	var t0 := Time.get_ticks_usec(); g._menu.open_select("cpu"); print("open %.0f ms" % ((Time.get_ticks_usec() - t0) / 1000.0)); var a: Array[float] = []; var last_ := Time.get_ticks_usec(); var worst := []
	for lap in 2:
		a.clear(); var t1 := Time.get_ticks_msec(); var k := 0
		while Time.get_ticks_msec() - t1 < 6000:
			await get_tree().process_frame; var now := Time.get_ticks_usec(); a.append((now - last_) / 1000.0); last_ = now
			if Time.get_ticks_msec() - t1 > 1000 + k * 700: k += 1; g._menu.select.act(0, "right")
		a.sort(); print("lap %d  median %.1f ms (%.0f fps)  99%% %.1f ms  worst %.0f %.0f %.0f %.0f ms  VRAM %.0f MB" % [lap, a[a.size() / 2], 1000.0 / a[a.size() / 2], a[int(a.size() * 0.99)], a[-1], a[-2], a[-3], a[-4], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0])
	get_tree().quit()
## Drives the select screen with real key, mouse and gamepad events
## Shows and chooses every fighter: --select each=1
func _select_each() -> void:
	var m: Control = g._menu; var shoot := _arg("shoot", "") != ""; var s: SelectScreen; await _wait(0.6)
	for w in SelectScreen.RND: # every fighter, shown and chosen
		m.open_select("cpu"); await _wait(0.4); s = m.select; s._move(0, w); await _wait(0.5); s.act(0, "ok"); await _wait(1.2); _expect("%s poses and is chosen" % Moves.ROSTER[w].name, s.locked[0] and g.f1.d.model == Moves.ROSTER[w].model and g.f1.visible)
		if shoot: _snap("sel_f%d" % w)
		m.leave_select()
	get_tree().quit()
func _select_test() -> void:
	var m: Control = g._menu; var shoot := _arg("shoot", "") != ""; g.pick = 0; g.rival = -1; await _wait(0.6)
	m._box.get_child(0).grab_focus(); await _tap(KEY_ENTER); await _wait(0.1); var s: SelectScreen = m.select
	_expect("Duel the CPU opens the select screen", s != null and s.mode == "cpu" and not s.locked[0]); if s == null: get_tree().quit(); return
	if shoot: await _wait(0.35); _snap("sel_enter"); await _wait(1.6); _snap("sel_1")
	await _wait(0.4); await _tap(KEY_D); _expect("D moves the cursor", s.cur[0] == 1 and g.f1.d.model == "rakshasa"); await _tap(KEY_RIGHT); _expect("the right arrow does too", s.cur[0] == 2 and g.f1.d.model == "swallow"); for k in SelectScreen.RND - 2: await _tap(KEY_RIGHT)
	_expect("random hides the fighter", s.cur[0] == SelectScreen.RND and not g.f1.visible); await _tap(KEY_RIGHT); _expect("and it wraps around", s.cur[0] == 0 and g.f1.visible); for k in SelectScreen.RND - 1: await _tap(KEY_A)
	_expect("A moves back", s.cur[0] == 2); await _tap(KEY_S); _expect("S goes down a row", s.cur[0] == 2 + SelectScreen.COLS); await _tap(KEY_UP); _expect("the up arrow goes back", s.cur[0] == 2)
	if shoot: await _wait(0.5); _snap("sel_2a"); await _wait(0.3); _snap("sel_2b"); await _wait(1.0); _snap("sel_2c")
	await _tap(KEY_ENTER); _expect("Enter chooses", s.locked[0] and not s.locked[1] and g.f1.react == "lock"); if shoot: await _wait(0.25); _snap("sel_3")
	await _tap(KEY_ESCAPE); _expect("Esc takes the choice back", not s.locked[0] and m.select == s); await _tap(KEY_ENTER)
	for k in SelectScreen.RND - 2: await _tap(KEY_LEFT)
	_expect("then the opponent is chosen", s.cur[0] == 2 and s.cur[1] == 2 and g.f2.d.model == "swallow")
	if shoot: await _wait(1.6); _snap("sel_mirror")
	await _tap(KEY_LEFT); if shoot: await _wait(1.6); _snap("sel_4")
	await _tap(KEY_ENTER); _expect("both chosen", s.stage == "locked"); await _wait(1.6)
	_expect("then the stage", s.stage == "map" and s.mcur == 0); if shoot: _snap("map_1")
	await _tap(KEY_ESCAPE); _expect("Esc goes back to the opponent", s.stage == "pick" and s.locked[0] and not s.locked[1]); await _tap(KEY_ENTER); await _wait(1.6)
	await _tap(KEY_D); _expect("D moves over the stages", s.mcur == 1); if shoot: await _wait(0.6); _snap("map_2")
	await _tap(KEY_LEFT); await _tap(KEY_LEFT); _expect("and it wraps to random", s.mcur == Arena.count()); if shoot: await _wait(0.6); _snap("map_3")
	await _tap(KEY_LEFT); if shoot: await _wait(0.6); _snap("map_4")
	await _tap(KEY_LEFT); await _tap(KEY_ENTER); _expect("Enter chooses the stage", s.stage == "mapped" and g.map_now == 2); if shoot: await _wait(1.15); _snap("sel_vs1"); await _wait(0.7); _snap("sel_vs2")
	await _wait(3.6); _expect("the duel is on that stage", g.arena.at == 2 and g.arena._built[2].root.visible and not g.arena._built[0].root.visible); if shoot: _snap("map_fight")
	_expect("the duel starts with those two", g.phase in ["intro", "fight"] and g.f1.d.model == "swallow" and g.f2.d.model == "rakshasa" and not m.visible and m.select == null and g.f1.gaze == Vector3.ZERO); _expect("choices are remembered", g.pick == 2 and g.rival == 1)
	await _wait(1.4); await _tap(KEY_ESCAPE); await get_tree().create_timer(0.1).timeout
	for b in m._box.get_children(): if b.text == "Change fighter": b.pressed.emit(); break
	await get_tree().create_timer(0.5).timeout; s = m.select; _expect("Change fighter in the pause menu comes back here", s != null and s.cur[0] == 2 and not get_tree().paused)
	var mv := InputEventMouseMotion.new(); mv.position = get_viewport().get_screen_transform() * (s._tile_pos(0) + SelectScreen.TILE * 0.5); mv.global_position = mv.position; Input.parse_input_event(mv); await _frames(); _expect("the mouse moves the cursor", s.cur[0] == 0)
	for on in [true, false]: var c := InputEventMouseButton.new(); c.button_index = MOUSE_BUTTON_LEFT; c.pressed = on; c.position = mv.position; c.global_position = mv.position; Input.parse_input_event(c); await _frames()
	_expect("a click chooses", s.locked[0]); await _tap(KEY_RIGHT) ; s.cur[1] = SelectScreen.RND; await _tap(KEY_ENTER); await _wait(1.0); _expect("random settles on a fighter", s.locked[1] and s.cur[1] < SelectScreen.RND)
	await _wait(1.6); mv.position = get_viewport().get_screen_transform() * (s._card_pos(Arena.count()) + SelectScreen.CARD * 0.5); mv.global_position = mv.position; Input.parse_input_event(mv); await _frames(); _expect("the mouse moves over the stages", s.mcur == Arena.count()); await _tap(KEY_ENTER); await _wait(1.0); _expect("random settles on a stage", s.stage == "mapped" and g.map_now < Arena.count() and g.map == Arena.count())
	await _wait(1.6); await _tap(KEY_ENTER); await _wait(0.4); _expect("Enter skips the versus splash", g.phase == "intro"); _expect("random stays random next time", g.rival == -1)
	g.quit_to_menu(); await _wait(0.2); m.open_select("training"); await _wait(0.4); await _tap(KEY_ESCAPE); _expect("Esc leaves to the main menu", m.select == null and m._box.visible and m._box.get_child_count() == 9 and g.phase == "menu"); if shoot: await _wait(0.4); _snap("sel_menu")
	m.open_select("versus"); await _wait(0.4); s = m.select; print("   gamepads: ", s._pads()); if s._two():
		var c0: int = s.cur[0]; var c1: int = s.cur[1]; _pad(JOY_BUTTON_DPAD_RIGHT, true); await _frames(); _pad(JOY_BUTTON_DPAD_RIGHT, false); await _frames(); _expect("the gamepad moves player 2 only", s.cur[0] == c0 and s.cur[1] == (c1 + 1) % (SelectScreen.RND + 1))
		_axis(JOY_AXIS_LEFT_X, -1.0); await _frames(); _axis(JOY_AXIS_LEFT_X, -0.9); await _frames(); _axis(JOY_AXIS_LEFT_X, 0.0); await _frames(); _expect("one push of the stick is one step", s.cur[1] == c1)
		s.act(1, "left"); if s.cur[1] == SelectScreen.RND: s.act(1, "left")
		_pad(JOY_BUTTON_A, true); await _frames(); _pad(JOY_BUTTON_A, false); await _frames(); _expect("A chooses for player 2 first", s.locked[1] and not s.locked[0]); await _tap(KEY_D); _expect("player 1 still moves freely", s.cur[0] == (c0 + 1) % (SelectScreen.RND + 1))
		if shoot: await _wait(1.2); _snap("sel_versus")
		_pad(JOY_BUTTON_B, true); await _frames(); _pad(JOY_BUTTON_B, false); await _frames(); _expect("B takes it back", not s.locked[1] and m.select == s)
	else: s.act(0, "ok"); await _wait(0.2); _expect("player 1 then chooses for player 2", s._slot(0) == 1); if shoot: _snap("sel_versus")
	m.leave_select(); g.net.state = "linked"; g.net.host = false; g.net.foe_hover = 1; m.open_online(); await _wait(0.4); s = m.select; _expect("online opens the select screen", s != null and s.mode == "online" and s.cur[1] == 1)
	g.net.foe_hover = 2; m.foe_changed(); _expect("the friend's cursor moves", s.cur[1] == 2 and g.f2.d.model == "swallow"); g.net.foe_locked = true; m.foe_changed(); _expect("and locks", s.locked[1]); if shoot: await _wait(0.6); _snap("sel_online")
	g.net.foe_locked = false; m.foe_changed(); _expect("and unlocks", not s.locked[1]); await _tap(KEY_ESCAPE); _expect("one Esc does not drop the link", m.select != null and g.net.state == "linked"); await _tap(KEY_ESCAPE); _expect("a second one does", m.select == null and g.net.state == "" and m._box.visible)
	get_tree().quit()
## Renders the select screen's portraits into assets/textures. Run again after changing a model: -- --portraits
func _portraits() -> void:
	g._menu.visible = false; g.hud.visible = false; g.selecting = true; var c := Camera3D.new(); c.fov = 24; g.add_child(c); c.current = true; g.set_process(false)
	get_viewport().scaling_3d_scale = 1.0; get_viewport().msaa_3d = Viewport.MSAA_4X; get_window().size = Vector2i(1200, 1000)
	for l in [[Vector3(1.1, 1.9, 5.2), Color(1.0, 0.90, 0.78), 6.0], [Vector3(-1.8, 1.6, 4.6), Color(0.55, 0.70, 1.0), 2.4], [Vector3(-1.2, 2.3, 1.8), Color(1.0, 0.55, 0.30), 3.5], [Vector3(1.3, 2.2, 1.8), Color(0.45, 0.65, 1.0), 3.5]]:
		var o := OmniLight3D.new(); o.position = l[0]; o.light_color = l[1]; o.light_energy = l[2]; o.omni_range = 5.0; o.light_cull_mask = 2; g.add_child(o)
	for i in Moves.ROSTER.size():
		if _arg("who", "") != "" and not Moves.ROSTER[i].model in _arg("who", "").split(","): continue
		g.cast(i, i); g.f2.visible = false; var f: Fighter = g.f1; f.reset(Vector3(0, 0, 3.0), 0.42); f.gaze = Vector3(0.5, 1.6, 9.0); f.scene_anim("lock"); f._snap_to(1.0)
		for k in 40: f.t = 1.0; f._update_pose(1.0 / 60.0); await get_tree().process_frame
		var bd := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(9, 7); bd.mesh = q; bd.position = Vector3(0, 1.6, 0.4); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var gr := Gradient.new(); var tn: Color = [Color(0.34, 0.07, 0.05), Color(0.36, 0.15, 0.04), Color(0.03, 0.25, 0.27), Color(0.38, 0.12, 0.02), Color(0.06, 0.24, 0.09), Color(0.17, 0.05, 0.30), Color(0.05, 0.22, 0.13), Color(0.08, 0.28, 0.04), Color(0.34, 0.05, 0.08)][i]; gr.colors = PackedColorArray([tn, tn * 0.12]); var gt2 := GradientTexture2D.new(); gt2.gradient = gr; gt2.fill = GradientTexture2D.FILL_RADIAL; gt2.fill_from = Vector2(0.5, 0.42); gt2.fill_to = Vector2(0.72, 0.62); m.albedo_texture = gt2; bd.material_override = m; g.add_child(bd)
		var hd := f.rig.head_w; c.position = Vector3(hd.x + 0.12, hd.y - 0.06, hd.z + 2.0 * maxf(1.0, f.rig.s)); c.look_at(Vector3(hd.x - 0.02, hd.y - 0.10, hd.z))
		for k in 8: await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); var hh := im.get_height(); var ww := int(hh * 0.96); im = im.get_region(Rect2i((im.get_width() - ww) / 2, 0, ww, hh)); im.resize(960, 1000, Image.INTERPOLATE_LANCZOS); im.save_png("res://assets/textures/portrait_%s.png" % f.d.model); bd.queue_free()
	get_tree().quit()
## Screenshots of the moments a normal match rarely lines up
func _tour() -> void:
	await _wait(1.2); _snap("menu"); g._menu.open_controls(); await _wait(0.3); _snap("controls"); g._menu.controls.begin("surge", 0); await _wait(0.2); _snap("controls_press"); await _tap(KEY_E); await _wait(0.2); _snap("controls_swap"); g._menu.controls.reset(); g._menu.close_controls()
	if _arg("only", "") == "controls":
		g._menu.visible = false; g.start_match("training"); await _wait(2.0); _snap("training"); g._menu.toggle_pause(); await get_tree().create_timer(0.3).timeout; _snap("pause"); get_tree().quit(); return
	g._menu.visible = false; g.start_match("training"); await _wait(2.0); var p: Fighter = g.f1; var o: Fighter = g.f2
	p.position = Vector3(0, 0, 1.2); o.position = Vector3(0, 0, -1.0); await _wait(0.6); _snap("training"); o._break(p); await _wait(0.45); _snap("broken"); p.press("heavy")
	for x in [[0.45, "exec1"], [0.55, "exec2"], [0.45, "exec3"], [0.25, "exec4"]]: await _wait(x[0]); _snap(x[1])
	await _wait(3.0); p.position = Vector3(0, 0, 2.4); o.position = Vector3(0, 0, -2.4); p.qi = 100; p.start_move("azure"); await _wait(0.2); _snap("azure1"); await _wait(0.33); _snap("azure2"); await _wait(1.8)
	p.start_move("crimson"); await _wait(0.6); _snap("crimson1"); await _wait(0.16); _snap("crimson2"); await _wait(2.4); o.position = Vector3(0, 0, -3); p.position = Vector3(0, 0, 2); o.start_move("crimson"); await _wait(0.8); _snap("rak1"); await _wait(0.2); _snap("rak2"); await _wait(2.2)
	p.start_move("edge"); await _wait(0.26); _snap("knives"); await _wait(1.0); g.training = false; o.hp = 5; o.position = p.position + p.fwd() * 1.4; p.start_move("h1"); await _wait(0.7); _snap("ko1"); await _wait(1.2); _snap("ko2"); await _wait(1.0); _snap("ko3")
	g.quit_to_menu(); g._menu.visible = false; g.start_match("versus"); await _wait(2.2); _snap("versus"); get_tree().quit()
func _online_tour() -> void:
	await _wait(1.0); _snap("menu"); g._menu.open_online(); await _wait(0.3); _snap("on_choose"); g.net._fail("Type the host's Hamachi address, four numbers such as 25.1.2.3"); await _wait(0.2); _snap("on_note")
	g.net.start_host(27890); await _wait(0.3); _snap("on_host"); g.net.leave(); g.net.state = "linked"; g.net.host = true; g._menu.open_online(); await _wait(0.2); _snap("on_lobby"); g.net.host = false; g._menu.open_online(); await _wait(0.2); _snap("on_guest"); get_tree().quit()
func _go() -> void:
	if g._dev == "--input": _input_test(); return
	if g._dev == "--portraits": _portraits(); return
	if g._dev == "--select" and _arg("fps", "") != "": _select_fps(); return
	if g._dev == "--select" and _arg("each", "") != "": _select_each(); return
	if g._dev == "--select": _select_test(); return
	if g._dev == "--net": _net_test(); return
	if g._dev == "--crew": _crew_test(); return
	if g._dev == "--reel": _reel(); return
	if g._dev == "--contact": _contact(); return
	if g._dev == "--answer": _answer_test(); return
	g.map_now = clampi(int(_arg("map", "0")), 0, Arena.count() - 1)
	if g._dev == "--maps": _maps(); return
	if g._dev == "--lock": _lock_test(); return
	if g._dev == "--arms": _arms(); return
	if g._dev == "--ground": _ground_test(); return
	if g._dev == "--dash": _dash_test(); return
	if g._dev == "--rebind": _rebind_test(); return
	if g._dev == "--tour" and _arg("only", "") == "online": _online_tour(); return
	if g._dev == "--tour": _tour(); return
	if g._dev == "--siege" and _arg("test", "") != "": _siege_test(); return
	if g._dev == "--siege" and _arg("tour", "") != "": _fort_tour(); return
	if g._dev == "--siege" and _arg("ui", "") != "": _siege_ui(); return
	if g._dev == "--siege" or _arg("siege", "") != "": _siege_go(); return
	seed(int(_arg("seed", "1"))); g._menu.visible = false; g.pick = int(_arg("a", "0")); g.rival = int(_arg("b", "1")); g.start_match("cpu")
	var c := Brain.Cpu.new(); c.skill = float(_arg("s1", "0.5")); g.f1.brain = c; g.f2.brain.skill = float(_arg("s2", "0.5"))
	if _arg("turtle", "") != "": g.f1.brain = Masher.new() if _arg("turtle", "") == "mash" else Turtle.new()
	if g._dev == "--bench": g.quality = int(_arg("q", "1")); g.arena.set_quality(g.quality); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var w := get_window(); w.borderless = true; w.size = Vector2i(1920, 1080); w.position = Vector2i.ZERO
## --siege seed= who=a,b,c,d s1= s2= [halves=2] [pics=name every=60 count=12 from=0 stage=]  CPU only. test=1: the player's part
func _siege_go() -> void:
	seed(int(_arg("seed", "1"))); g._menu.visible = false; var w := Array(_arg("who", "0,2,1,3").split(",")).map(func(x): return int(x)); g.pick = w[0]; g.start_siege(w)
	for f: Fighter in g.fighters: f.brain.skill = float(_arg("s1" if f.team == 0 else "s2", "0.5"))
	if g._dev == "--bench": g.quality = int(_arg("q", "1")); g.arena.set_quality(g.quality); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var win := get_window(); win.borderless = true; win.size = Vector2i(1920, 1080); win.position = Vector2i.ZERO
	if _arg("stage", "") != "":
		await _wait(1.8); for k in int(_arg("stage", "")): g.siege._advance()
		for f: Fighter in g.fighters: g.siege._place(f)
## Pictures of the way into a siege and out of it: --siege ui=1 human=1 [per=3]
func _siege_ui() -> void:
	await _wait(0.8); _snap("menu"); g._menu.open_controls(); await _wait(0.4); _snap("controls"); g._menu.close_controls(); await _wait(0.2); g._menu.open_siege(); await _wait(0.3); _snap("sizes"); g._menu.open_select("siege" + _arg("per", "")); await _wait(0.8); var s: SelectScreen = g._menu.select; s.act(0, "ok"); await _wait(0.6); s.act(0, "right"); await _wait(0.6); _snap("ally"); s.act(0, "ok"); await _wait(1.9); _snap("splash"); await _wait(2.6)
	_expect("the select screen leads into a siege", g.teams and g.phase in ["intro", "fight"] and g.fighters.size() == (6 if _arg("per", "") == "3" else 4)); _snap("intro"); await _wait(2.2); print("  ", g.fighters.map(func(f): return f.d.model))
	_expect("the player steers their own fighter", g.f1.brain is Brain.Human and g.fighters[1].brain is Brain.Sieger); await _wait(3.0); _snap("alone")
	g._menu.toggle_pause(); await get_tree().create_timer(0.3).timeout; _snap("pause"); g._menu.toggle_pause()
	g.f1.hp = 0.0; g.f1._die(g.f2); await _wait(3.4); _snap("down"); g.siege.gate = 700.0; g.siege.clock = 0.0; await _wait(2.0); _snap("turn"); await _wait(4.6); _snap("defend"); await _wait(2.5); g.siege.clock = 0.0; await _wait(2.0); _snap("end")
	_expect("it ends", g.phase == "end"); get_tree().quit()
var _stuck := {}
var _was_stage := -1
func _siege_watch(dt: float) -> void:
	if _arg("test", "") != "" or _arg("ui", "") != "" or _arg("tour", "") != "" or not g.teams: return
	var s: Siege = g.siege; var tag := "[%d] " % int(_arg("seed", "1"))
	for f: Fighter in g.fighters:
		if not f.position.is_finite() or not f.rig.tip.is_finite(): print(tag, "FAIL NAN ", f.d.name, " ", f.move, " ", f.react); get_tree().quit(1)
		if s.solid(f.position): seen["inside something %s" % f.d.name] = f.position.snappedf(0.1)
		if not s.inside(f.position, 0.35): seen["out %s %s" % [f.d.name, Fighter.S.keys()[f.st]]] = f.position.snappedf(0.1)
		if g.phase == "fight" and s.up(f): # wants to walk, but gets nowhere
			var k: Array = _stuck.get_or_add(f, [f.position, 0.0, 0.0]); k[1] += dt
			if k[1] > 3.0:
				if f._want.length() > 0.5 and f.can_act() and f.position.distance_to(k[0]) < 0.25: k[2] += 1.0
				else: k[2] = 0.0
				if k[2] >= 2.0: seen["stuck %s stage %d" % [f.d.name, s.stage]] = f.position.snappedf(0.1)
				k[0] = f.position; k[1] = 0.0
			var kind: String = Fighter.S.keys()[f.st]; res[kind] = res.get(kind, 0.0) + dt
			if s.may_press(f) == false: res["waits"] = res.get("waits", 0.0) + dt
	if g.phase == "fight" and s.stage != _was_stage: print(tag, "half %d stage %d at %.0f s  hp %s" % [s.half, s.stage, s.used, g.fighters.map(func(f): return int(f.hp))]); _was_stage = s.stage
	if g.phase in ["turn", "end"] and last == "fight": print(tag, "HALF %d  %s  in %.0f s   downs %s" % [s.half, s.told(s.half), s.used, g.fighters.map(func(f): return "%s %d" % [f.d.name, f.wins])]); _was_stage = -1
	last = g.phase
	if _arg("pics", "") != "":
		var every := int(_arg("every", "60")); var from := int(_arg("from", "120"))
		if n > from and (n - from) % every == 0: get_viewport().get_texture().get_image().save_png("res://shots/%s_%02d.png" % [_arg("pics", "s"), (n - from) / every])
		if n >= from + every * int(_arg("count", "12")): get_tree().quit()
	elif g.phase == "end" or (s.half == 1 and _arg("halves", "2") == "1") or n > 60 * 900:
		print(tag, "RESULT won %d  score %s  took %s  share %s  odd %s" % [s.won, s.score, s.took.map(func(x): return int(x)), res.keys().map(func(k): return "%s %d" % [k, res[k]]), seen]); get_tree().quit()
## Online siege with one CPU at every PC: --crew role=host|guest guests=2 per=3 port= lag= jitter= loss= [drop=s] [together=1] [short=1] [pics=1]
func _crew_test() -> void:
	seed(int(_arg("seed", "1"))); var nt: Net = g.net; nt.lag = float(_arg("lag", "0")) / 1000.0; nt.jitter = float(_arg("jitter", "0")) / 1000.0; nt.loss = float(_arg("loss", "0")) / 100.0; nt.ver = int(_arg("ver", "0"))
	var is_host := _arg("role", "host") == "host"; var pt := int(_arg("port", "27800")); var cr: Crew = nt.crew; g.pick = int(_arg("pick", "0")); g._menu.open_online(); var secs := float(_arg("secs", "95")); var ip := Net.hamachi() if Net.hamachi() != "" else "127.0.0.1"
	if is_host:
		print("HOST ", nt.start_host(pt, true)); cr.set_size(int(_arg("per", "2")))
		while cr.people() < 1 + int(_arg("guests", "1")): await get_tree().process_frame
		_expect("nobody can start before all are ready", not cr.can_start())
	else:
		nt.join("%s:%d" % [ip, pt])
		while nt.state == "joining": await get_tree().process_frame
		print("LINK %s %s" % [nt.state, nt.note]); if nt.state != "crew": get_tree().quit(); return
		await _wait(0.6); var i := cr.mine(); if _arg("together", "") != "" and i > 2: cr.change_side(); await _wait(0.8); _expect("a guest changes side", cr.mine() < 3)
		cr.set_pick(int(_arg("pick", "0"))); cr.set_ready(true)
	if is_host:
		while not cr.can_start(): await get_tree().process_frame
		await _wait(0.5)
	_expect("the lobby is on screen", g._menu.lobby != null); if _arg("pics", "") != "": await _wait(0.5); _snap("lobby_%s" % _arg("role", "host"))
	if is_host: cr.start()
	while not nt.on and nt.state == "crew": await get_tree().process_frame
	if _arg("cases", "") != "": await _crew_cases(is_host); nt.leave(); get_tree().quit(); return
	var s: Siege = g.siege; s.cpu(g.f1); g.f1.brain.skill = 0.6; var was := ""; var halves := 0; var apart := 0.0; var cnt := 0; var worst := 0.0; var held := {}; var stall := 0.0; var t0 := Time.get_ticks_msec(); var hits := 0; var stages := []
	_expect("each in their own place", g.f1.owner_id == nt.my_id() and not g.f1.puppet and g.fighters.size() == cr.size * 2); print("ME %s team %d  all %s" % [g.f1.d.model, g.f1.team, g.fighters.map(func(f): return "%s%s" % [f.d.model, "*" if f.puppet else ""])])
	while nt.on:
		var dt := get_process_delta_time()
		if g.phase == "fight":
			if is_host and _arg("short", "1") == "1": s.gate = minf(s.gate, 700.0); s.clock = minf(s.clock, 21.0); if s.stage == 1 and s.held() < 0.5: s.taken = [0.5, 0.5]
			if was != "fight" + str(s.stage): was = "fight" + str(s.stage); stages.append("%d%d" % [s.half, s.stage])
			for f: Fighter in g.fighters:
				if not f.position.is_finite(): print("FAIL NAN"); get_tree().quit(1); return
				if not f.puppet or not s.up(f): held[f] = 0.0; continue
				var o := Vector2(f._npos.x - f.position.x, f._npos.z - f.position.z).length(); apart += o; cnt += 1; worst = maxf(worst, o)
				held[f] = held.get(f, 0.0) + dt if f.get_meta("n", -1) == f.need_state and f.need_state > f.get_meta("ok", 0) else 0.0; f.set_meta("n", f.need_state); stall = maxf(stall, held[f])
		elif g.phase in ["turn", "end"] and was != g.phase:
			was = g.phase; halves += 1; print("HALF %d %s  falls caused %s" % [s.half, s.told(s.half), g.fighters.map(func(f): return f.wins)])
			if was == "end": print("RESULT won %d  %s" % [s.won, s.score.map(func(x): return snappedf(x, 0.01))])
		if _arg("pics", "") != "" and g.phase == "fight" and Engine.get_process_frames() % 300 == 0: get_viewport().get_texture().get_image().save_png("res://shots/net_%s_%02d.png" % [_arg("role", "host"), shot_i]); shot_i += 1
		if _arg("drop", "") != "" and Time.get_ticks_msec() - t0 > 1000.0 * float(_arg("drop", "0")): print("LEAVING"); nt.leave(); get_tree().quit(); return
		if Time.get_ticks_msec() - t0 > 1000.0 * secs: print("TIME UP"); break
		await get_tree().process_frame
	print("STAGES %s  drift avg %.2f max %.2f m  snaps %d  ping %d  parries %d hits %d  owners %s" % [stages, apart / maxi(cnt, 1), worst, nt.snaps, nt.ping(), g.f1.stats.parries, g.f1.stats.hits, g.fighters.map(func(f): return f.owner_id == 1)])
	await get_tree().create_timer(0.8).timeout; print("AFTER state=%s lobby=%s note=%s seats=%s" % [nt.state, g._menu.lobby != null, nt.note, cr.seats.map(func(x): return x.num)])
	await get_tree().create_timer(1.5 if is_host else 0.2).timeout; nt.leave(); get_tree().quit()
## Pictures of the breach in the three against three layout: --siege tour=1
func _fort_tour() -> void:
	g._menu.visible = false; g.start_siege([0, 2, 4, 1, 3, 5]); await _wait(1.8); for f: Fighter in g.fighters: f.brain = Brain.new()
	var c := Camera3D.new(); c.fov = 70; g.add_child(c); c.current = true; g.hud.visible = false
	for k in 2:
		for v in [["field", Vector3(1, 3.2, 27), Vector3(-10, 0.8, 18.5)], ["gap", Vector3(-15.0, 2.4, 20.4), Vector3(-17.6, 1.2, 8)], ["flank", Vector3(-17.6, 2.3, 10), Vector3(-15.5, 1.0, -3)], ["breach", Vector3(-19.0, 2.2, 0.5), Vector3(-5, 1.0, 0)], ["yard", Vector3(4, 5.5, -10), Vector3(-6, 0.2, 2)]]:
			if k == 0 and v[0] != "field": continue
			c.position = v[1]; c.look_at(v[2]); await _wait(0.5); _snap("%s%d" % [v[0], k])
		g.siege._advance(); await _wait(2.0)
	get_tree().quit()
## Every kind of blow between PCs. Fighter 0 is the host, 1 the host's CPU, 2 the first guest, 3 the second, who only watches. All three print what they see.
func _crew_cases(is_host: bool) -> void:
	var f: Array = g.fighters; var me: Fighter = g.f1; var h := Hold.new(); var s: Siege = g.siege; for x: Fighter in f: x.brain = Brain.new()
	me.brain = h; while g.phase != "fight": await get_tree().process_frame
	var t0 := Time.get_ticks_msec(); var at := func(t: float) -> void: while Time.get_ticks_msec() - t0 < t * 1000.0: await get_tree().process_frame
	var put := func(i: int, x: float, z: float, y: float) -> void:
		var q: Fighter = f[i]; if not q.puppet: q._to_move(); q.position = Vector3(x, 0, z); q.yaw = y; q.hp = q.d.hp; q.qi = q.d.qi; q.invuln = 0.0; q.vel = Vector3.ZERO; q.guarding = false; q._buf = ""
	var far := func() -> void: put.call(0, 0, 28.2, PI); put.call(1, -6, 35, PI); put.call(2, 0, 26.8, 0.0); put.call(3, 6, 35, PI); for q: Fighter in f: if not q.puppet: q.locked = true; q.foe = f[2] if q.nid < 2 else f[0]
	var hit := func(i: int, m: String) -> void: if not f[i].puppet: f[i].start_move(m)
	var l: String = f[0].d.light[0]; var l1: String = f[1].d.light[0]; var l2: String = f[2].d.light[0]; var guest: bool = me == f[2]
	await at.call(0.5); far.call(); await at.call(1.5); hit.call(0, l); await at.call(3.0); print("CASE host strikes guest: ", f[2].hp < f[2].d.hp, "  hp ", int(f[2].hp))
	far.call(); put.call(1, 1.3, 26.8, -PI / 2); await at.call(4.0); if is_host: f[1].foe = f[2]
	hit.call(1, l1); await at.call(5.5); print("CASE the host's CPU strikes guest: ", f[2].hp < f[2].d.hp, "  hp ", int(f[2].hp))
	far.call(); await at.call(6.0); if guest: h.on = true
	await at.call(6.6); hit.call(0, l); await at.call(7.05); print("CASE blocked: ", f[2].hp > f[2].d.hp * 0.95 and f[2].hp < f[2].d.hp); await at.call(8.0); h.on = false; await at.call(8.4)
	far.call(); await at.call(9.2); hit.call(0, "h1"); var hurt := 999.0
	while Time.get_ticks_msec() - t0 < 10900:
		if guest and f[0].st == Fighter.S.ATTACK and f[0].threat() < 0.08: h.on = true
		if f[0].st == Fighter.S.REACT: hurt = minf(hurt, f[0].qi)
		await get_tree().process_frame
	h.on = false; print("CASE parried, and it cost the attacker: ", f[2].hp == f[2].d.hp, "  ", hurt < 999.0)
	await at.call(11.5); far.call(); await at.call(12.2); hit.call(2, l2); await at.call(13.7); print("CASE guest strikes host: ", f[0].hp < f[0].d.hp, "  hp ", int(f[0].hp))
	far.call(); put.call(1, 0, 28.2, PI); put.call(0, -6, 35, PI); await at.call(14.4); if guest: me.foe = f[1]
	hit.call(2, l2); await at.call(15.9); print("CASE guest strikes the host's CPU: ", f[1].hp < f[1].d.hp, "  hp ", int(f[1].hp))
	far.call(); await at.call(16.6); hit.call(0, "grab"); await at.call(17.35); print("CASE grabbed: ", f[2].st == Fighter.S.HELD and f[0].st == Fighter.S.EXEC, "  by the right one ", f[2].foe == f[0]); await at.call(20.0); print("CASE thrown: ", f[2].hp < f[2].d.hp, "  hp ", int(f[2].hp), "  both free ", f[0].st != Fighter.S.EXEC and f[2].st != Fighter.S.HELD)
	await at.call(20.6); far.call(); await at.call(21.2); if guest: me._break(f[0])
	await at.call(21.7); if is_host: me.press("execute")
	await at.call(22.3); print("CASE executed: ", f[2].st == Fighter.S.HELD and f[0].st == Fighter.S.EXEC); await at.call(26.0); print("CASE after it: hp ", int(f[2].hp), "  free ", f[0].can_act())
	await at.call(26.5); far.call(); if guest: me.hp = 5.0
	await at.call(27.2); hit.call(0, l); await at.call(28.4); print("CASE fallen: ", f[2].st == Fighter.S.DEAD and s.back.has(f[2]) and f[0].wins == 1, "  gate ", int(s.gate))
	await at.call(29.0); if is_host: me.position = Vector3(0, 0, 18.2); me.yaw = PI
	await at.call(29.7); hit.call(0, l); await at.call(30.6); far.call(); put.call(0, 1.0, 18.2, PI); put.call(3, 0, 18.4, PI) # only the attackers can hurt the gate
	await at.call(31.0); print("CASE the gate was struck: ", s.gate < s.gate_full(), "  ", int(s.gate))
	await at.call(40.5); print("CASE back again: ", s.up(f[2]) and f[2].hp == f[2].d.hp and f[2].rig.visible and f[2].st != Fighter.S.DEAD, "  life ", f[2].life)
	if is_host: s.gate = 0.0
	await at.call(41.5); print("CASE the gate falls: ", s.stage == 1); if is_host: s.taken = [1.0, 1.0]
	await at.call(42.6); print("CASE the keep opens: ", s.stage == 2); put.call(2, 0, -26, PI); await at.call(43.6); print("CASE a guest walks in the keep: ", f[2].position.z < -20.0); print("DONE")
	await get_tree().create_timer(1.0 if is_host else 0.3).timeout
## The player's side of a siege: targets, lock-on, the gate, falling and coming back
func _siege_test() -> void:
	g._menu.visible = false; g.pick = 0; g.start_siege([0, 2, 1, 3]); await _wait(2.0); var s: Siege = g.siege; var p: Fighter = g.f1; var h := Brain.Human.new(); h.game = g; p.brain = h
	for i in range(1, 4): g.fighters[i].brain = Brain.new()
	var al: Fighter = g.fighters[1]; var e1: Fighter = g.fighters[2]; var e2: Fighter = g.fighters[3]
	var put := func(f: Fighter, x: float, z: float, y: float) -> void: f._to_move(); f.position = Vector3(x, 0, z); f.yaw = y; f.hp = f.d.hp; f.qi = f.d.qi; f.invuln = 0.0; f.vel = Vector3.ZERO
	_expect("four fighters, two a side", g.fighters.size() == 4 and g.enemies(p) == [e1, e2] and g.enemies(e1) == [p, al])
	put.call(al, -7, 34, PI); put.call(e1, 0.9, 25, 0); put.call(e2, -0.9, 25, 0); put.call(p, 0, 26.6, PI); await _wait(0.4)
	_expect("locks on by itself when they are close", p.locked and p.foe in [e1, e2])
	var was := p.foe; await _tap(KEY_V); _expect("V switches to the other enemy", p.locked and p.foe != was and p.foe in [e1, e2]); await _wait(0.4)
	_mouse(MOUSE_BUTTON_WHEEL_DOWN, true); _mouse(MOUSE_BUTTON_WHEEL_DOWN, false); await _wait(0.1); _expect("so does the mouse wheel", p.foe == was)
	await _tap(KEY_T); _expect("T lets go", not p.locked); await _wait(0.6); _expect("and it stays let go", not p.locked); await _tap(KEY_T); _expect("T locks on again", p.locked)
	put.call(p, 0, 26.2, PI); put.call(e1, 0.45, 25.1, 0); put.call(e2, -0.45, 25.1, 0); al.position = Vector3(0, 0, 25.0); var both := false
	for m: String in p.d.moves: # some sweep of the many must catch two people standing side by side
		if both or p.d.moves[m].get("hits", []).is_empty() or m in ["a1", "a2", "stab"]: continue
		put.call(p, 0, 26.2, PI); put.call(e1, 0.45, 25.1, 0); put.call(e2, -0.45, 25.1, 0); p.start_move(m); await _wait(1.7); both = e1.hp < e1.d.hp and e2.hp < e2.d.hp
	_expect("one wide blow reaches both enemies", both); _expect("but never a friend", al.hp == al.d.hp)
	al.position = Vector3(-7, 0, 34); put.call(e1, 0, 25, 0); put.call(e2, 0, 28.0, PI); put.call(p, 0, 26.5, 0.0); s._lock(e1); await _wait(0.4); e2.foe = p; p.yaw = 0.0
	put.call(e2, 1.6, 26.5, -PI / 2); p.foe = e1; e2.foe = p; e2.start_move("crimson"); while e2.threat() > 0.15: await get_tree().process_frame
	await _tap(KEY_SHIFT); await _wait(0.1); _expect("a perfect dodge of someone else's red attack steps behind THEM", p.stats.veils == 1 and p.foe == e2 and e2.react == "veiled"); await _wait(1.8)
	put.call(p, 0, 26.5, PI); put.call(e1, 0, 23, 0); put.call(e2, 0.4, 25.0, 0); e2._break(p); s._lock(e1); await _wait(0.5); await _tap(KEY_E); await _wait(0.1); _expect("E executes whoever is broken nearby", p.st == Fighter.S.EXEC and p.foe == e2 and e2.st == Fighter.S.HELD)
	s.cycle(1); _expect("no switching in the middle of it", p.foe == e2); await _wait(3.6); _expect("both get out of it", p.can_act() and (e2.can_act() or not s.up(e2)))
	put.call(e1, 8, 36, 0); put.call(e2, -8, 36, 0); put.call(p, 0, 18.2, PI); await _wait(0.3); if p.locked: await _tap(KEY_T)
	p._aim = Vector3(0, 0, -1); p.yaw = PI; var g0 := s.gate; await _tap(KEY_J); await _wait(0.6); _expect("blows damage the gate", s.gate < g0)
	p.position = Vector3(0, 0, 12); await _wait(0.1); _expect("nobody passes the closed gate", p.position.z > 16.0)
	put.call(e1, 0, 25, 0); put.call(p, 0, 26.4, PI); p.hp = 1.0; e1.foe = p; e1.start_move("l1"); await _wait(1.0); _expect("a fallen player is out of the fight", not s.up(p) and s.back.has(p)); await _wait(2.6); _expect("the camera follows the ally", g._eye() == al)
	await _wait(4.5); _expect("and comes back", s.up(p) and p.hp == p.d.hp and p.position.z > 30.0)
	p.position = Vector3(4.9, 0, 17.0); await _wait(0.1); _expect("the towers are solid", not s.solid(p.position))
	s.gate = 0.0; await _wait(0.3); _expect("a broken gate opens the courtyard", s.stage == 1); p.position = Vector3(0, 0, 14); await _wait(0.1); _expect("and the way through", absf(p.position.z - 14.0) < 0.5)
	put.call(p, 0, 0, PI); await _wait(1.0); _expect("standing in the ring takes it", s.taken[0] > 0.02); var tk: float = s.taken[0]; put.call(e1, 3, 1, 0); await _wait(1.0); _expect("an enemy in it stops that", s.contested[0] and s.taken[0] - tk < 0.02)
	put.call(e1, 9, -9, 0); s.taken[0] = 0.99; await _wait(1.0); _expect("taking it opens the keep", s.stage == 2)
	put.call(p, 0, -24, PI); for e: Fighter in [e1, e2]: put.call(e, 0, -25.2, 0); e.hp = 0.0; e._die(p)
	await _wait(0.4); _expect("both beaten: the fortress falls", s.score[0] == 3.0 and g.phase == "turn"); await _wait(6.8); _expect("then you defend", s.half == 1 and g.phase == "fight" and not s.attacks(p) and p.position.z < 21.0)
	s.clock = 0.0; await _wait(0.3); _expect("time runs out for them: victory", g.phase == "end" and s.won == 0)
	g.quit_to_menu(); g.start_match("cpu"); await _wait(0.2); _expect("duels are duels again", not g.teams and g.enemies(g.f1) == [g.f2] and g.f1.rig._detail == 1.0); get_tree().quit()
## Walks one way: f b l r, or runs: s
class Stroll extends Brain:
	var way := "f"
	func think(f: Fighter, _dt: float) -> Dictionary:
		var a := f.fwd(); var s := Vector3(a.z, 0, -a.x); return {mv = {f = a, b = -a, l = s, r = -s, s = a, x = Vector3.ZERO}[way], guard = false, sprint = way == "s", heavy = false}
class Hold extends Brain:
	var on := false
	var heavy := false
	func think(_f: Fighter, _dt: float) -> Dictionary: return {mv = Vector3.ZERO, guard = on, sprint = false, heavy = heavy}
## Sits still and only parries, with very good timing. Dodges red attacks and executes when a guard breaks. Used to check that this does not win.
class Turtle extends Brain:
	var _last := ""
	var _seen := 0.0
	var _good := false
	var _spot := false
	var _down := 0.0
	var _eta := 99.0
	func think(f: Fighter, dt: float) -> Dictionary:
		var foe := f.foe; var out := {mv = Vector3.ZERO, guard = false, sprint = false}; _down -= dt
		if foe.st == Fighter.S.REACT and foe.react == "broken":
			if foe.t > 0.2 and f.dist() < 3.2: f.press("execute")
			out.mv = f.to_foe(); return out
		if foe.st != Fighter.S.ATTACK: _last = ""; return out
		var key := str(foe.seq) + "/" + str(foe.stats.hits + f.stats.blocks + f.stats.parries)
		if key != _last: _last = key; _seen = 0.0; _good = randf() < 0.88; _spot = randf() < 0.4; _down = 0.0; _eta = 99.0; return out
		_seen += dt; var th := foe.threat(); var grab: bool = foe.mv.has("grab")
		_eta = _eta - dt if foe.get("holding") else minf(_eta, th)
		if f.dist() > foe.threat_reach() + 0.6 or _seen < 0.03: return out
		if foe.attack_type() == "crimson" or grab:
			if th < 0.15 and (_good if not grab else _spot): f.press("dodge")
			return out
		if (th if _spot else _eta) < 0.10 and _good: _down = 0.16; _good = false
		out.guard = _down > 0.0; return out
## Set situations, driven by a shared clock from the start of the fight. The guest attacks, the host receives. Both print what they see.
func _net_cases(is_host: bool) -> void:
	while g.phase != "fight": await get_tree().process_frame
	var me: Fighter = g.f1; var foe: Fighter = g.f2; var br := Brain.Cpu.new(); br.passive = true; me.brain = Hold.new(); foe.brain = Brain.new()
	var z := g._time as float; var seen := {}
	var list := [["away", 0.5], ["away_edge", 3.5], ["facing", 6.5], ["facing_edge", 9.5], ["relock", 12.5]] if _arg("cases", "") == "lock" else [["swap", 0.5], ["surge", 3.0], ["surge_cut", 6.0], ["stab", 9.0], ["second", 13.0]] if _arg("cases", "") == "arms" else [["plant", 0.5], ["ring", 3.5], ["double", 6.5], ["venom", 9.5]] if _arg("cases", "") == "field" else [["break", 0.5], ["break", 3.5], ["break", 6.5]] if _arg("cases", "") == "break" else [["ground", 0.5], ["ground", 4.0], ["ground", 7.5]] if _arg("cases", "") == "ground" else [["elbows", 0.5], ["slam", 4.5], ["heat", 8.5], ["hook", 11.5], ["hook_parry", 14.5]] if _arg("cases", "") == "new" else [["hit", 0.5], ["parry", 3.0], ["block", 6.0], ["veil", 9.0], ["grab", 12.5], ["delay", 16.0], ["execute", 19.5], ["kill", 25.5]]
	for c in list:
		if (c[0] in ["elbows", "slam", "heat"]) != ((foe if is_host else me).d.model == "ember") and _arg("cases", "") == "new": continue
		while g._time - z < c[1]: await get_tree().process_frame
		me.position = Vector3(0, 0, 0.9) if is_host else Vector3(0, 0, -0.9); me.yaw = PI if is_host else 0.0; seen = {}
		me.brain.on = false
		if is_host and c[0] in ["execute", "kill"]: me.do_react("broken")
		if is_host and c[0] == "kill": me.hp = 60.0
		await get_tree().create_timer(0.45).timeout
		if _arg("shoot", "") != "": _snap("net_" + c[0])
		if c[0] == "ground":
			if is_host: me.do_react("knock"); get_tree().create_timer(0.6).timeout.connect(func(): me.press("dodge"))
		elif not is_host:
			me.qi = 100.0
			if c[0] in ["execute", "kill"]: me._buf = ""; me._begin_exec()
			elif c[0] in ["grab", "elbows", "slam"]: me.start_move("grab")
			elif c[0] == "break": me.start_move("l4")
			elif c[0] == "plant": me.start_move("h1")
			elif c[0] == "ring": me.edge_cd = 0.0; me.press("edge")
			elif c[0] == "double": me.edge_cd = 0.0; me.press("edge")
			elif c[0] == "venom": me.power = 95.0; me.start_move("l1")
			elif c[0] == "swap": me.swap_cd = 0.0; me.take_up(0); me.press("light"); get_tree().create_timer(0.35).timeout.connect(func(): me.press("swap"))
			elif c[0].begins_with("surge"): me.essence = 150.0; get_tree().create_timer(0.0 if c[0] == "surge" else 0.12).timeout.connect(func(): me.press("surge"))
			elif c[0] == "stab": pass
			elif c[0] == "second": me.take_up(1); me.start_move("h1")
			elif c[0].begins_with("away") or c[0].begins_with("facing"): me.locked = false; me.edge_cd = 0.0; me.yaw = PI if c[0].begins_with("away") else 0.0; me.start_move("edge" if c[0].ends_with("edge") else "h1")
			elif c[0] == "relock": me.locked = true; me.yaw = PI; me.start_move("h1")
			elif c[0] == "heat": me.power = 100.0; me.press("heavy")
			elif c[0].begins_with("hook"): me.start_move("edge")
			else: me.brain.heavy = c[0] == "delay"; me.start_move("azure" if c[0] == "veil" else "h1")
		var t0: float = g._time
		while g._time - t0 < (4.0 if c[0] in ["execute", "kill"] else 3.0 if c[0] in ["elbows", "slam"] else 1.7):
			if not is_host and me.move == "throw" and c[0] in ["elbows", "slam"]: me.press("light" if c[0] == "elbows" else "heavy")
			for f: Fighter in [me, foe]: if f.move in ["throw_l", "throw_h", "burst"]: seen[f.move] = 1
			me.brain.on = is_host and ((c[0] == "break" and (me.brain.on or (me.st == Fighter.S.REACT and foe.threat() < 0.09))) or c[0] in ["block", "grab"] or (c[0] in ["parry", "delay", "hook_parry"] and (me.brain.on or (foe.st == Fighter.S.ATTACK and foe.threat() < 0.10))))
			if is_host and foe.st == Fighter.S.ATTACK and foe.threat() < 0.10:
				if c[0] == "veil" and me.st != Fighter.S.VEIL and not seen.has("veil"): seen.veil = 1; me._veil()
			if _arg("cases", "") == "field":
				seen["graves %d" % g.field.of(foe if is_host else me).size()] = 1
				if not g.field.double_of(foe if is_host else me).is_empty(): seen["paper double"] = 1
				elif seen.has("paper double"): seen["double gone"] = 1
				if (me if is_host else foe).poison > 0.0: seen["host poisoned"] = 1
				if c[0] == "double" and is_host and g._time - t0 > 0.5 and not seen.has("cut_it"): seen.cut_it = 1; me.start_move("l1")
			if c[0] == "surge_cut" and is_host and not seen.has("cut"): seen.cut = 1; me.start_move("h1")
			if c[0] == "stab" and is_host and not seen.has("az"): seen.az = 1; me.start_move("azure")
			if c[0] == "stab" and not is_host and not seen.has("veil") and foe.st == Fighter.S.ATTACK and foe.threat() < 0.10: seen.veil = 1; me._veil()
			if c[0] == "stab" and me.st == Fighter.S.VEIL and not is_host: me.press("light")
			if c[0] in ["swap", "surge", "surge_cut", "stab", "second"]: seen["guest uses %d %s" % [(foe if is_host else me)._held + 1, (foe if is_host else me).move]] = 1
			if foe.holding or me.holding: seen["held back"] = 1
			for f: Fighter in [me, foe]: if f.st == Fighter.S.REACT or f.st == Fighter.S.HELD or f.st == Fighter.S.DEAD: seen[("host " if (f == me) == is_host else "guest ") + f.react] = 1
			if _arg("shoot", "") != "" and c[0] == "kill" and g._time - t0 > 0.9 and not seen.has("s"): seen.s = 1; _snap("net_exec")
			await get_tree().process_frame
		seen["gap %.1f" % me.dist()] = 1
		if c[0] == "ground": seen["host x %.1f" % (me if is_host else foe).position.x] = 1
		if _arg("cases", "") == "lock": seen["guest locked %s, turned %.0f" % [(foe if is_host else me).locked, rad_to_deg((foe if is_host else me).fwd().angle_to((foe if is_host else me).to_foe()))]] = 1
		var h := me if is_host else foe; var u := foe if is_host else me
		seen.erase("s"); print("CASE %-8s host hp %d qi %d  guest hp %d qi %d  phase %s  saw %s" % [c[0], h.hp, h.qi, u.hp, u.qi, g.phase, seen.keys()])
## Two copies play each other: --net role=host|guest ip= port= lag=ms jitter=ms loss=pct s1=skill rounds=N
func _net_test() -> void:
	seed(int(_arg("seed", "1"))); var nt: Net = g.net; nt.lag = float(_arg("lag", "0")) / 1000.0; nt.jitter = float(_arg("jitter", "0")) / 1000.0; nt.loss = float(_arg("loss", "0")) / 100.0
	nt.ver = int(_arg("ver", "0")); var is_host := _arg("role", "host") == "host"; var pt := int(_arg("port", "27800")); g._menu.open_online(); g.pick = int(_arg("pick", "0")) if is_host else int(_arg("pick2", "1"))
	if is_host: print("HOST ", nt.start_host(pt))
	else: nt.join("%s:%d" % [_arg("ip", Net.hamachi()), pt])
	while nt.state in ["hosting", "joining"]: await get_tree().process_frame
	print("LINK ", nt.state, " ", nt.note); if nt.state != "linked": get_tree().quit(); return
	if _arg("sel", "") != "":
		await get_tree().create_timer(0.8 if is_host else 1.4).timeout; var sc: SelectScreen = g._menu.select; sc.act(0, "right"); await get_tree().create_timer(0.4).timeout; sc.act(0, "ok")
		if not is_host: await get_tree().create_timer(0.02).timeout; sc.act(0, "back"); await get_tree().create_timer(0.5).timeout; if sc.stage == "pick" and not sc.locked[0]: sc.act(0, "ok")
		while sc.stage in ["pick", "locked"] and nt.state == "linked": await get_tree().process_frame
		if is_host:
			await get_tree().create_timer(0.5).timeout; sc.act(0, "right"); await get_tree().create_timer(0.2).timeout; sc.act(0, "right"); await get_tree().create_timer(0.2).timeout
			if _arg("sel", "") == "random": sc.act(0, "right"); sc.act(0, "right")
			sc.act(0, "ok")
		else: sc.act(0, "right"); sc.act(0, "ok"); print("CASE guest cannot choose the stage: ", sc.stage == "map" and sc._mroll <= 0.0)
		while not nt.on and nt.state == "linked": await get_tree().process_frame
		print("CASE select: me %s  friend %s  screen closed %s  stage %s" % [g.f1.d.model, g.f2.d.model, g._menu.select == null, Arena.MAPS[g.arena.at].id])
	elif is_host: await get_tree().create_timer(0.5).timeout; nt.start()
	if _arg("cases", "") != "": await _net_cases(is_host); nt.leave(); get_tree().quit(); return
	var want := int(_arg("rounds", "3")); var rn := 0; var was := ""; var worst := 0.0; var apart := 0.0; var cnt := 0; var matches := 0; var hits := {}; var br: RefCounted = null
	while true:
		if nt.state == "": print("DROPPED ", nt.note, " menu=", g.phase == "menu"); break
		if nt.on:
			if not g.f1.brain is Brain.Cpu: br = Brain.Cpu.new(); br.skill = float(_arg("s1", "0.6")); g.f1.brain = br
			if g.phase == "ko" and was != "ko": rn += 1; var hf: Fighter = g.f1 if is_host else g.f2; print("KO %d won by %s  wins host %d guest %d" % [rn, g._winner.d.model, hf.wins, hf.foe.wins])
			if g.phase == "fight" and was == "intro": g.f1.hp *= float(_arg("hp", "1"))
			if g.phase == "fight": var o: float = (g.f2._npos - g.f2.position).length(); worst = maxf(worst, o); apart += o; cnt += 1; hits[g.f2.st] = hits.get(g.f2.st, 0) + 1
			if _arg("script", "") != "" and g.phase == "fight": # the host keeps offering executions and special attacks
				if is_host:
					br.passive = true; g.f1.hp = g.f1.d.hp; var k := int(Time.get_ticks_msec() / 3500.0)
					if k != shot_i and g.f1.can_act():
						shot_i = k; g.f1.position = g.f2.position + (g.f1.position - g.f2.position).normalized() * 2.0; g.f1.qi = 100.0
						if k % 3 == 0: g.f1.do_react("broken")
						else: g.f1.start_move("azure" if k % 3 == 1 else "crimson")
				else: g.f1.hp = g.f1.d.hp; br.skill = 1.0
			was = g.phase
			if _arg("quit_at", "") != "" and rn >= int(_arg("quit_at", "9")): print("LEAVING"); g.quit_to_menu(); break
		elif was == "end": was = ""; matches += 1; print("LOBBY ", nt.state, " menu ", g._menu.visible); if is_host and rn < want: nt.start()
		if (rn >= want and g.phase == "menu") or Time.get_ticks_msec() > 1000.0 * float(_arg("secs", "50")): break
		await get_tree().process_frame
	print("DONE %s rounds %d snaps %d  drift avg %.2f max %.2f m  ping %d  mine %s  foe states %s" % [_arg("role", "host"), rn, nt.snaps, apart / maxi(cnt, 1), worst, nt.ping(), g.f1.stats, hits])
	await get_tree().create_timer(0.6).timeout; nt.leave(); get_tree().quit()
## --sim table=1: what became of every attack
var _tab := {}
var _cur := {}
func _tally() -> void:
	for f: Fighter in [g.f1, g.f2]:
		var c: Dictionary = _cur.get(f, {})
		if c.size() and (f.seq != c.seq or f.st != Fighter.S.ATTACK):
			var r: Array = _tab.get_or_add(f.d.model + "/" + c.move, [0, 0, 0, 0, 0]); r[0] += 1
			if f.stats.hits > c.hits or f.st == Fighter.S.EXEC: r[1] += 1
			elif f.foe.stats.blocks + f.foe.stats.parries > c.guard: r[2] += 1
			elif f.st in [Fighter.S.REACT, Fighter.S.HELD, Fighter.S.DEAD]: r[3] += 1
			else: r[4] += 1
			_cur.erase(f); c = {}
		if c.is_empty() and f.st == Fighter.S.ATTACK: _cur[f] = {seq = f.seq, move = f.move, hits = f.stats.hits, guard = f.foe.stats.blocks + f.foe.stats.parries}
func _process(dt: float) -> void:
	if g._dev == "--net": return
	var real := dt / maxf(Engine.time_scale, 0.01); t += real; n += 1
	if _arg("table", "") != "": _tally()
	if g._dev == "--siege": _siege_watch(dt); return
	for f: Fighter in [g.f1, g.f2]:
		if f.st == Fighter.S.ATTACK or f.st == Fighter.S.EXEC: seen[f.d.model + "/" + f.move] = true
		elif f.st == Fighter.S.REACT: seen[f.d.model + "/@" + f.react] = true
		if not f.position.is_finite() or not f.rig.tip.is_finite(): print("NAN in ", f.d.name, " ", f.move, " ", f.react); get_tree().quit(1)
	match g._dev:
		"--sim":
			if g.phase == "ko" and last != "ko":
				rounds += 1; var w: Fighter = g._winner; res[w.d.name] = res.get(w.d.name, 0) + 1
				print("round %d: %s wins with %d hp after %.0f s" % [rounds, w.d.name, w.hp, res.get("_t", 0.0)]); res["_t"] = 0.0
			if g.phase == "fight": res["_t"] = res.get("_t", 0.0) + dt
			last = g.phase
			if g.phase == "end": g.f1.wins = 0; g.f2.wins = 0; g.round_n = 1; g.begin_round()
			if rounds >= int(_arg("rounds", "8")) or n > 60 * 60 * 14:
				for k in _tab: print("ROW %-20s used %3d  landed %3d  guarded %3d  stuffed %3d  whiffed %3d" % ([k] + _tab[k]))
				print("RESULT ", res, "\n", g.f1.d.name, " ", g.f1.stats, "\n", g.f2.d.name, " ", g.f2.stats, "\nBY ", g.by, "\nSEEN ", seen.keys().size(), " ", seen.keys()); get_tree().quit()
		"--shots":
			var every := int(_arg("every", "50"))
			if n % every == 0:
				var i := get_viewport().get_texture().get_image(); i.save_png("res://shots/%s_%02d.png" % [_arg("out", "f"), n / every])
			if n >= every * int(_arg("count", "12")): get_tree().quit()
		"--bench":
			if t > 6.0: ft.append(real * 1000.0); gt.append(RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()))
			if t > 6.0 + float(_arg("secs", "20")):
				ft.sort(); gt.sort(); var s := 0.0
				for x in ft: s += x
				print("BENCH q%d %s  avg %.0f fps  median %.1f ms  1%% low %.0f fps  GPU median %.1f ms p99 %.1f  VRAM %.0f MB  draws %d prims %dk" % [g.quality, get_viewport().get_texture().get_image().get_size(), 1000.0 * ft.size() / s, ft[ft.size() / 2], 1000.0 / ft[int(ft.size() * 0.99)], gt[gt.size() / 2], gt[int(gt.size() * 0.99)], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000]); get_tree().quit()

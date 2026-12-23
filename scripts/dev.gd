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
	p.essence = 0.0; _key(KEY_Q, true); await _wait(0.08); _key(KEY_Q, false); _expect("Q needs a full essence bar", p.st == Fighter.S.MOVE and p.surge_t <= 0.0); await _wait(0.4); p.essence = 100.0; _key(KEY_Q, true); await _wait(0.08); _key(KEY_Q, false); _expect("Q releases Power Surge", p.move == "surge" and p.surge_t > 6.0); await _wait(1.2); p.surge_t = 0.0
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
## When does each blow really land, compared with its window in moves.gd? "-" = it missed
func _contact() -> void:
	g._menu.visible = false
	for who in ([int(_arg("who", "0"))] if _arg("who", "") != "" else [0, 1, 2]):
		g.pick = who; g.start_match("training"); await _wait(1.8); var p: Fighter = g.f1; var o: Fighter = g.f2
		for m: String in p.d.moves:
			var w: Dictionary = p.d.moves[m]
			if w.hits.is_empty(): continue
			var line := "%s/%s " % [p.d.model, m]
			for gap in ([1.5, 2.2, 3.0] if not w.has("type") else [2.0, 3.5, 5.0]):
				p._to_move(); o._to_move(); o.hp = o.d.hp; o.invuln = 0.0; p.position = Vector3(0, 0, gap / 2); o.position = Vector3(0, 0, -gap / 2); p.yaw = PI; o.yaw = 0.0; p.air = 0.0; o.air = 0.0; o.vel = Vector3.ZERO; p.vel = Vector3.ZERO; await _wait(0.35)
				if w.has("aerial"): p.air = 0.9
				p.start_move(m); var got := {}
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
	seed(3); g.pick = ["crane", "rakshasa", "swallow"].find(_arg("who", "crane")); if _arg("vs", "") != "": g.rival = int(_arg("vs", "1"))
	g._menu.visible = false; g.hud.visible = false; g.start_match("training"); await _wait(1.8)
	var p: Fighter = g.f1; var o: Fighter = g.f2; var gap := float(_arg("gap", "2.2")); p.position = Vector3(0, 0, gap / 2); o.position = Vector3(0, 0, -gap / 2); p.essence = 100; _rc = Camera3D.new(); _rc.fov = 40; g.add_child(_rc); _rc.current = true
	var fill := DirectionalLight3D.new(); fill.light_energy = 1.6; fill.rotation = Vector3(-0.6, 1.2, 0); g.add_child(fill)
	await _wait(0.4)
	var seq := Array(_arg("seq", "light").split(",")); var step := int(_arg("step", "3")); var cols := int(_arg("cols", "10")); var rows := int(_arg("rows", "3")); var W := 240; var H := 220
	var sh := Image.create(W * cols, H * rows, false, Image.FORMAT_RGB8); var k := 0; var fr := 0; var next := 0.0; var mid := Vector3.ZERO
	while k < cols * rows:
		if seq.size() and p._buf == "" and (p.can_act() or p.st == Fighter.S.JUMP or (p.st == Fighter.S.ATTACK and p.t >= p.mv.cancel - 0.05)):
			var a: String = seq[0]
			if a.begins_with("dodge"):
				if p.can_act(): p.dodge_dir = {dodgeb = Vector3(0, 0, 1), dodgel = Vector3(-1, 0, 0), dodgef = Vector3(0, 0, -1)}[a]; p._enter(Fighter.S.DODGE, 0.05); seq.pop_front()
			elif a.begins_with("hold:"): var hb := Hold.new(); hb.heavy = true; p.brain = hb; p.start_move(a.substr(5)); seq.pop_front()
			elif a.begins_with("@"): o.do_react(a.substr(1)); o.vel = -o.fwd() * 4.0; seq.pop_front()
			elif not a in ["light", "heavy", "azure", "crimson", "edge", "surge", "jump"]: p.start_move(a); seq.pop_front()
			elif p.st != Fighter.S.JUMP or p.vy < 1.0: p.press(a); seq.pop_front()
		mid = mid.lerp((p.position + o.position) * 0.5, 0.2) if fr > 0 else (p.position + o.position) * 0.5
		_rc.position = mid + Vector3(4.6, 1.5, 0.9); _rc.look_at(mid + Vector3(0, 0.95, 0))
		if fr % step == 0:
			await RenderingServer.frame_post_draw
			var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); var hh := im.get_height(); var ww := hh * W / H; im = im.get_region(Rect2i((im.get_width() - ww) / 2, 0, ww, hh)); im.resize(W, H, Image.INTERPOLATE_BILINEAR)
			sh.blit_rect(im, Rect2i(0, 0, W, H), Vector2i(W * (k % cols), H * (k / cols))); k += 1
		fr += 1; await get_tree().process_frame
	sh.save_png("res://shots/%s.png" % _arg("out", "reel")); get_tree().quit()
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
	if g._dev == "--net": _net_test(); return
	if g._dev == "--reel": _reel(); return
	if g._dev == "--contact": _contact(); return
	if g._dev == "--rebind": _rebind_test(); return
	if g._dev == "--tour" and _arg("only", "") == "online": _online_tour(); return
	if g._dev == "--tour": _tour(); return
	seed(int(_arg("seed", "1"))); g._menu.visible = false; g.pick = int(_arg("a", "0")); g.rival = int(_arg("b", "1")); g.start_match("cpu")
	var c := Brain.Cpu.new(); c.skill = float(_arg("s1", "0.5")); g.f1.brain = c; g.f2.brain.skill = float(_arg("s2", "0.5"))
	if _arg("turtle", "") != "": g.f1.brain = Turtle.new()
	if g._dev == "--bench": g.quality = int(_arg("q", "1")); g.arena.set_quality(g.quality); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var w := get_window(); w.borderless = true; w.size = Vector2i(1920, 1080); w.position = Vector2i.ZERO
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
	for c in [["hit", 0.5], ["parry", 3.0], ["block", 6.0], ["veil", 9.0], ["grab", 12.5], ["delay", 16.0], ["execute", 19.5], ["kill", 25.5]]:
		while g._time - z < c[1]: await get_tree().process_frame
		me.position = Vector3(0, 0, 0.9) if is_host else Vector3(0, 0, -0.9); me.yaw = PI if is_host else 0.0; seen = {}
		me.brain.on = false
		if is_host and c[0] in ["execute", "kill"]: me.do_react("broken")
		if is_host and c[0] == "kill": me.hp = 60.0
		await get_tree().create_timer(0.45).timeout
		if _arg("shoot", "") != "": _snap("net_" + c[0])
		if not is_host:
			me.qi = 100.0
			if c[0] in ["execute", "kill"]: me._buf = ""; me._begin_exec()
			elif c[0] == "grab": me.start_move("grab")
			else: me.brain.heavy = c[0] == "delay"; me.start_move("azure" if c[0] == "veil" else "h1")
		var t0: float = g._time
		while g._time - t0 < (4.0 if c[0] in ["execute", "kill"] else 1.7):
			me.brain.on = is_host and (c[0] in ["block", "grab"] or (c[0] in ["parry", "delay"] and (me.brain.on or (foe.st == Fighter.S.ATTACK and foe.threat() < 0.10))))
			if is_host and foe.st == Fighter.S.ATTACK and foe.threat() < 0.10:
				if c[0] == "veil" and me.st != Fighter.S.VEIL and not seen.has("veil"): seen.veil = 1; me._veil()
			if foe.holding or me.holding: seen["held back"] = 1
			for f: Fighter in [me, foe]: if f.st == Fighter.S.REACT or f.st == Fighter.S.HELD or f.st == Fighter.S.DEAD: seen[("host " if (f == me) == is_host else "guest ") + f.react] = 1
			if _arg("shoot", "") != "" and c[0] == "kill" and g._time - t0 > 0.9 and not seen.has("s"): seen.s = 1; _snap("net_exec")
			await get_tree().process_frame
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
	if is_host: await get_tree().create_timer(0.5).timeout; nt.start()
	if _arg("cases", "") != "": await _net_cases(is_host); nt.leave(); get_tree().quit(); return
	var want := int(_arg("rounds", "3")); var rn := 0; var was := ""; var worst := 0.0; var apart := 0.0; var cnt := 0; var matches := 0; var hits := {}; var br: RefCounted = null
	while true:
		if nt.state == "": print("DROPPED ", nt.note, " menu=", g.phase == "menu"); break
		if nt.on:
			if not g.f1.brain is Brain.Cpu: br = Brain.Cpu.new(); br.skill = float(_arg("s1", "0.6")); g.f1.brain = br
			if g.phase == "ko" and was != "ko": rn += 1; print("KO %d won by %s  wins crane %d rakshasa %d" % [rn, g._winner.d.model, (g.f1 if g.f1.d.model == "crane" else g.f2).wins, (g.f1 if g.f1.d.model == "rakshasa" else g.f2).wins])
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
func _process(dt: float) -> void:
	if g._dev == "--net": return
	var real := dt / maxf(Engine.time_scale, 0.01); t += real; n += 1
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
				print("RESULT ", res, "\n", g.f1.d.name, " ", g.f1.stats, "\n", g.f2.d.name, " ", g.f2.stats, "\nSEEN ", seen.keys().size(), " ", seen.keys()); get_tree().quit()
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

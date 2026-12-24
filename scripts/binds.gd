class_name Binds extends RefCounted
## Player controls, laid out by default like Phantom Blade Zero. Every action has three slots: keyboard/mouse, alternative keyboard/mouse, gamepad.
## A slot is "" (empty) or a letter and a code: k = physical key, m = mouse button, b = pad button, a / n = pad axis pushed positive / negative.
const NAMES := {forward = "Move forward", back = "Move back", left = "Move left", right = "Move right", light = "Light attack", heavy = "Heavy attack", guard = "Guard  (tap late = parry)", dodge = "Dodge  (hold = sprint)", sprint = "Sprint only", jump = "Jump", edge = "Phantom Edge", surge = "Power Surge  (one gold charge)", swap = "Change weapon", execute = "Grab  (a broken foe: execute)", lock = "Lock on / unlock", next = "Switch target  (siege)", azure = "Special skill 1  (guard + heavy)", crimson = "Special skill 2  (guard + light)", pause = "Pause", dummy = "Training dummy mode", debug = "Attack timings", fullscreen = "Fullscreen"}
const PRESSES := ["light", "heavy", "dodge", "jump", "azure", "crimson", "edge", "surge", "swap", "execute", "lock", "next"]
const LAYOUT := 2
const ESC := "k%d" % KEY_ESCAPE
## Holding guard turns these attacks into the special skills, whatever they are bound to
const CHORDS := {azure = "heavy", crimson = "light"}
static var map := defaults()
static var _axis_on := {}

static func defaults() -> Dictionary:
	return {
		forward = ["k%d" % KEY_W, "", ""], back = ["k%d" % KEY_S, "", ""], left = ["k%d" % KEY_A, "", ""], right = ["k%d" % KEY_D, "", ""],
		light = ["m%d" % MOUSE_BUTTON_LEFT, "k%d" % KEY_J, "b%d" % JOY_BUTTON_X], heavy = ["k%d" % KEY_F, "k%d" % KEY_K, "b%d" % JOY_BUTTON_Y],
		guard = ["m%d" % MOUSE_BUTTON_RIGHT, "k%d" % KEY_L, "b%d" % JOY_BUTTON_LEFT_SHOULDER], dodge = ["k%d" % KEY_SHIFT, "", "b%d" % JOY_BUTTON_RIGHT_SHOULDER], sprint = ["", "", ""], jump = ["k%d" % KEY_SPACE, "", "b%d" % JOY_BUTTON_A],
		azure = ["", "", ""], crimson = ["", "", ""], edge = ["k%d" % KEY_CTRL, "", "a%d" % JOY_AXIS_TRIGGER_RIGHT],
		surge = ["k%d" % KEY_Q, "", "a%d" % JOY_AXIS_TRIGGER_LEFT], swap = ["k%d" % KEY_TAB, "k%d" % KEY_R, "b%d" % JOY_BUTTON_DPAD_LEFT], execute = ["k%d" % KEY_E, "", "b%d" % JOY_BUTTON_B], lock = ["m%d" % MOUSE_BUTTON_MIDDLE, "k%d" % KEY_T, "b%d" % JOY_BUTTON_RIGHT_STICK], next = ["k%d" % KEY_V, "", "b%d" % JOY_BUTTON_DPAD_RIGHT],
		pause = [ESC, "", "b%d" % JOY_BUTTON_START], dummy = ["k%d" % KEY_F2, "", ""], debug = ["k%d" % KEY_F1, "", ""], fullscreen = ["k%d" % KEY_F11, "", ""]}

## Esc always pauses, so nobody can lock themselves out of the menu
static func fixed(action: String, slot: int) -> bool: return action == "pause" and slot == 0

static func _valid(code: Variant, slot: int) -> bool:
	if not code is String: return false
	return code == "" or (code.length() > 1 and code.substr(1).is_valid_int() and code[0] in (["b", "a", "n"] if slot == 2 else ["k", "m"]))

static func read(c: ConfigFile) -> void:
	map = defaults()
	if c.get_value("controls", "layout", 1) != LAYOUT: return # saved before the default layout changed
	var fresh: PackedStringArray = [] # actions newer than the saved file give way to inputs the player already uses
	for a: String in map:
		var v: Variant = c.get_value("controls", a) if c.has_section_key("controls", a) else null
		if not v is Array or v.size() != 3: fresh.append(a); continue
		for i in 3: if not fixed(a, i) and _valid(v[i], i): map[a][i] = v[i]
	for a in fresh: for i in 3: for b: String in map: if b != a and not b in fresh and map[a][i] != "" and map[a][i] in map[b]: map[a][i] = ""
static func write(c: ConfigFile) -> void:
	c.set_value("controls", "layout", LAYOUT)
	for a: String in map: c.set_value("controls", a, map[a])

## Puts code in a slot. If another slot already used it, the two trade places; returns that action's id, or "".
static func assign(action: String, slot: int, code: String) -> String:
	var old: String = map[action][slot]; var other := ""
	if code != "" and code != old:
		for a: String in map:
			for i in 3: if map[a][i] == code: map[a][i] = old; other = a
	map[action][slot] = code
	return other if other != action else ""

static func _down(code: String, pad: int) -> bool:
	if code == "": return false
	var n := code.substr(1).to_int()
	match code[0]:
		"k": return Input.is_physical_key_pressed(n)
		"m": return Input.is_mouse_button_pressed(n)
		"b": return Input.is_joy_button_pressed(pad, n)
		"a": return Input.get_joy_axis(pad, n) > 0.5
		"n": return Input.get_joy_axis(pad, n) < -0.5
	return false
static func held(action: String, pad: int, keyboard: bool) -> bool:
	var s: Array = map[action]
	return _down(s[2], pad) or (keyboard and (_down(s[0], pad) or _down(s[1], pad)))

## The code for a button-like event, or "" if it is not one that can be bound
static func code_of(e: InputEvent) -> String:
	if e is InputEventKey and e.physical_keycode != 0 and e.physical_keycode != KEY_META: return "k%d" % e.physical_keycode
	if e is InputEventMouseButton and e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_XBUTTON1, MOUSE_BUTTON_XBUTTON2]: return "m%d" % e.button_index
	if e is InputEventJoypadButton: return "b%d" % e.button_index
	if e is InputEventJoypadMotion and e.axis > JOY_AXIS_LEFT_Y: return ("a%d" if e.axis_value >= 0.0 else "n%d") % e.axis
	return ""
## True on the event that presses the action (for pause and the F keys; fighting is polled with held)
static func hit(e: InputEvent, action: String) -> bool:
	if e is InputEventJoypadMotion:
		var s: String = map[action][2]
		if s == "" or not s[0] in ["a", "n"] or s.substr(1).to_int() != e.axis: return false
		var on: bool = (e.axis_value if s[0] == "a" else -e.axis_value) > 0.5; var was: bool = _axis_on.get(action, false)
		_axis_on[action] = on; return on and not was
	return e.is_pressed() and not e.is_echo() and code_of(e) != "" and code_of(e) in map[action]

static func label(code: String) -> String:
	if code == "": return "-"
	var n := code.substr(1).to_int()
	match code[0]:
		"k":
			var k := n
			if DisplayServer.get_name() != "headless":
				var local := DisplayServer.keyboard_get_label_from_physical(n)
				if local != 0: k = local
			return "Esc" if n == KEY_ESCAPE else OS.get_keycode_string(k)
		"m": return {1: "LMB", 2: "RMB", 3: "MMB", 8: "Mouse 4", 9: "Mouse 5"}.get(n, "Mouse %d" % n)
		"b": return {0: "A", 1: "B", 2: "X", 3: "Y", 4: "Back", 5: "Guide", 6: "Start", 7: "L3", 8: "R3", 9: "LB", 10: "RB", 11: "D-pad up", 12: "D-pad down", 13: "D-pad left", 14: "D-pad right"}.get(n, "Button %d" % n)
		"a": return {2: "R-stick right", 3: "R-stick down", 4: "LT", 5: "RT"}.get(n, "Axis %d+" % n)
		"n": return {2: "R-stick left", 3: "R-stick up"}.get(n, "Axis %d-" % n)
	return "-"
## Keyboard/mouse names of an action for on-screen hints, such as "LMB/J"
static func hint(action: String) -> String:
	var s: Array = map[action]; var out: PackedStringArray = []
	for i in 2: if s[i] != "": out.append(label(s[i]))
	var ch: String = CHORDS.get(action, "")
	if out.is_empty() and ch != "": return hint("guard").get_slice("/", 0) + "+" + hint(ch).get_slice("/", 0)
	return "/".join(out) if out.size() else "(unset)"
static func move_hint() -> String:
	var out: PackedStringArray = []
	for a in ["forward", "left", "back", "right"]: out.append(label(map[a][0] if map[a][0] != "" else map[a][1]))
	var short := true
	for s in out: short = short and s.length() == 1
	return ("" if short else "/").join(out)

extends PanelContainer
## The controls screen: one row per action, click a slot and press the new input
signal closed
const HELP := "Select a slot, then press the new key or button.   Right-click, Delete or gamepad Y clears a slot.   Left stick always moves."
var game: Node
var slots := {}
var _wait: Button
var _action := ""
var _slot := 0
var _left := 0.0
var _held_axes := {}
var _note: Label
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; position = Vector2(50, 14)
	var bg := StyleBoxFlat.new(); bg.bg_color = Color(0.02, 0.02, 0.03, 0.9); bg.border_color = Color(0.7, 0.5, 0.25, 0.7); bg.border_width_left = 3; bg.set_content_margin_all(14); bg.content_margin_left = 24; bg.content_margin_right = 24; add_theme_stylebox_override("panel", bg)
	var col := VBoxContainer.new(); col.add_theme_constant_override("separation", 4); add_child(col)
	var head := _lab("CONTROLS", 28, Color(0.95, 0.9, 0.8)); col.add_child(head)
	var grid := GridContainer.new(); grid.columns = 4; grid.add_theme_constant_override("h_separation", 8); grid.add_theme_constant_override("v_separation", 3); col.add_child(grid)
	for s in ["", "Keyboard / mouse", "Alternative", "Gamepad"]: grid.add_child(_lab(s, 16, Color(1.0, 0.62, 0.42)))
	for a: String in Binds.NAMES:
		var l := _lab(Binds.NAMES[a], 15, Color(0.88, 0.84, 0.76)); l.custom_minimum_size.x = 250; grid.add_child(l)
		slots[a] = []
		for i in 3:
			var b := Button.new(); b.custom_minimum_size = Vector2(190, 24); b.add_theme_font_size_override("font_size", 15); b.clip_text = true
			for st in ["normal", "hover", "focus", "pressed", "disabled"]:
				var sb: StyleBoxFlat = get_theme_stylebox(st, "Button").duplicate(); sb.content_margin_top = 0; sb.content_margin_bottom = 0; sb.content_margin_left = 8; sb.content_margin_right = 8
				if st in ["normal", "disabled"]: sb.bg_color = Color(0.13, 0.12, 0.13, 0.9 if st == "normal" else 0.35)
				b.add_theme_stylebox_override(st, sb)
			if Binds.fixed(a, i): b.disabled = true; b.focus_mode = FOCUS_NONE
			else: b.pressed.connect(begin.bind(a, i)); b.gui_input.connect(_slot_input.bind(a, i))
			grid.add_child(b); slots[a].append(b)
	_note = _lab(HELP, 15, Color(0.8, 0.77, 0.7)); col.add_child(_note)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 10); col.add_child(row)
	for x in [["Back", func(): closed.emit()], ["Reset to defaults", reset]]:
		var b := Button.new(); b.text = x[0]; b.add_theme_font_size_override("font_size", 19); b.pressed.connect(x[1]); row.add_child(b)
	refresh()
func _lab(t: String, sz: int, c: Color) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", sz); l.add_theme_color_override("font_color", c); return l
func refresh() -> void:
	for a: String in slots: for i in 3: slots[a][i].text = Binds.label(Binds.map[a][i])
func focus_first() -> void: slots.forward[0].grab_focus()
func reset() -> void: Binds.map = Binds.defaults(); game.save_settings(); refresh(); _note.text = "All controls are back to their defaults."
func begin(a: String, i: int) -> void:
	_action = a; _slot = i; _wait = slots[a][i]; _left = 6.0; _held_axes.clear()
	for p in Input.get_connected_joypads(): for ax in range(JOY_AXIS_RIGHT_X, JOY_AXIS_TRIGGER_RIGHT + 1): if absf(Input.get_joy_axis(p, ax)) > 0.3: _held_axes[ax] = true
	_wait.text = "Press..."; _note.text = "Press a %s for %s.   Esc cancels." % ["gamepad button or trigger" if i == 2 else "key or mouse button", Binds.NAMES[a].get_slice("  (", 0)]
func capturing() -> bool: return _wait != null
func _end(note: String) -> void: _wait = null; refresh(); _note.text = note
func _process(dt: float) -> void:
	if capturing():
		_left -= dt / maxf(Engine.time_scale, 0.05)
		if _left <= 0.0: _end(HELP)
func _slot_input(e: InputEvent, a: String, i: int) -> void:
	if capturing() or not e.is_pressed() or e.is_echo(): return
	if (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_RIGHT) or (e is InputEventKey and e.physical_keycode in [KEY_DELETE, KEY_BACKSPACE]) or (e is InputEventJoypadButton and e.button_index == JOY_BUTTON_Y):
		Binds.assign(a, i, ""); game.save_settings(); _end("%s: slot cleared." % Binds.NAMES[a].get_slice("  (", 0)); accept_event()
## Runs before the interface sees anything, so the captured press never also clicks or pauses
func _input(e: InputEvent) -> void:
	if not capturing(): return
	if e is InputEventMouseMotion: return
	if e is InputEventJoypadMotion:
		get_viewport().set_input_as_handled()
		if absf(e.axis_value) < 0.3: _held_axes.erase(e.axis)
		if absf(e.axis_value) < 0.6 or _held_axes.has(e.axis): return
	elif not e.is_pressed() or e.is_echo(): return
	get_viewport().set_input_as_handled()
	var code := Binds.code_of(e)
	if code == Binds.ESC: _end("Cancelled, nothing changed."); return
	if code == "" or (code[0] in ["k", "m"]) == (_slot == 2): return
	var other := Binds.assign(_action, _slot, code); game.save_settings()
	var nm: String = Binds.NAMES[_action].get_slice("  (", 0); var msg := "%s is now %s." % [nm, Binds.label(code)]
	if other != "": msg += "   It was used by %s, which now has %s." % [Binds.NAMES[other].get_slice("  (", 0), _names(other)]
	_end(msg)
func _names(a: String) -> String:
	var out: PackedStringArray = []
	for c: String in Binds.map[a]: if c != "": out.append(Binds.label(c))
	return ", ".join(out) if out.size() else "nothing set"

class_name Lobby extends Control
## The waiting room of an online siege: who is on which side, who plays whom. The host starts it. Empty places go to the CPU.
const GOLD := Color(1.0, 0.82, 0.45)
const RED := Color(0.62, 0.13, 0.09)
const BLUE := Color(0.13, 0.27, 0.52)
var game: Node
var menu: Control
var crew: Crew
var _cards: Array[Panel] = []
var _tiles: Array[Button] = []
var _row: HBoxContainer
var _sides: Array[Label] = []
var _tip: Label
var _host := false
var _size: Button
var _go: Button
var _swap: Button
var _cpu: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; crew = game.net.crew; _host = game.net.host
	var bg := ColorRect.new(); bg.color = Color(0.015, 0.014, 0.02, 0.86); bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(bg)
	var col := VBoxContainer.new(); col.set_anchors_and_offsets_preset(PRESET_FULL_RECT); col.offset_left = 48; col.offset_right = -48; col.offset_top = 14; col.offset_bottom = -14; col.alignment = BoxContainer.ALIGNMENT_CENTER; col.add_theme_constant_override("separation", 12); add_child(col)
	var t := _lab("SIEGE", 46, Color(0.95, 0.9, 0.8)); col.add_child(t)
	if _host:
		var a := Net.hamachi(); if a == "": a = Net.lan()
		var r := HBoxContainer.new(); r.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_theme_constant_override("separation", 14); col.add_child(r)
		r.add_child(_lab("Your friends join at  %s" % a, 21, Color(1.0, 0.9, 0.7))); var c := _btn("Copy address", func(): DisplayServer.clipboard_set(a)); c.add_theme_font_size_override("font_size", 17); r.add_child(c)
	else: col.add_child(_lab("You are in. The host starts the siege once everyone is ready.", 21, Color(1.0, 0.9, 0.7)))
	var teams := HBoxContainer.new(); teams.alignment = BoxContainer.ALIGNMENT_CENTER; teams.add_theme_constant_override("separation", 44); col.add_child(teams)
	for k in 2:
		var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); teams.add_child(v)
		var l := _lab(["ATTACK FIRST", "DEFEND FIRST"][k], 22, [Color(1.0, 0.52, 0.38), Color(0.55, 0.74, 1.0)][k]); v.add_child(l); _sides.append(l)
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); v.add_child(h)
		for i in 3: var c := _card(k); h.add_child(c); _cards.append(c)
	col.add_child(_lab("Your fighter", 20, Color(0.88, 0.84, 0.76)))
	_row = HBoxContainer.new(); _row.alignment = BoxContainer.ALIGNMENT_CENTER; _row.add_theme_constant_override("separation", 7); col.add_child(_row)
	for i in Moves.ROSTER.size() + 1:
		var b := _btn("" if i < Moves.ROSTER.size() else "?", func(): _choose(i)); b.custom_minimum_size = Vector2(98, 76); b.alignment = HORIZONTAL_ALIGNMENT_CENTER; b.tooltip_text = Moves.ROSTER[i].name if i < Moves.ROSTER.size() else "Surprise me"
		if i < Moves.ROSTER.size(): var p := _pic(i); p.set_anchors_and_offsets_preset(PRESET_FULL_RECT); p.offset_left = 4; p.offset_top = 4; p.offset_right = -4; p.offset_bottom = -4; b.add_child(p)
		_row.add_child(b); _tiles.append(b)
	var acts := HBoxContainer.new(); acts.alignment = BoxContainer.ALIGNMENT_CENTER; acts.add_theme_constant_override("separation", 10); col.add_child(acts)
	_go = _btn("", _press_go); _swap = _btn("Change side", crew.change_side); acts.add_child(_go); acts.add_child(_swap)
	if _host:
		_size = _btn("", func(): crew.set_size(5 - crew.size)); acts.add_child(_size)
		_cpu = _btn("", func(): game.diff = (game.diff + 1) % 3; game.save_settings(); refresh()); acts.add_child(_cpu)
	acts.add_child(_btn("Leave" if not _host else "Close", menu.leave_lobby))
	_tip = _lab("", 18, Color(0.85, 0.82, 0.75)); col.add_child(_tip)
	refresh(); _go.grab_focus.call_deferred()
func _lab(t: String, s: int, c: Color) -> Label:
	var l := Label.new(); l.text = t; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.add_theme_font_size_override("font_size", s); l.add_theme_color_override("font_color", c); l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8)); l.add_theme_constant_override("outline_size", 5); return l
func _btn(t: String, cb: Callable) -> Button:
	var b := Button.new(); b.text = t; b.add_theme_font_size_override("font_size", 20); b.pressed.connect(func(): game.sfx.play("ui", game.cam.position); cb.call()); return b
func _pic(i: int) -> TextureRect:
	var p := TextureRect.new(); p.texture = load("res://assets/textures/portrait_%s.png" % Moves.ROSTER[i].model); p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; p.clip_contents = true; p.mouse_filter = MOUSE_FILTER_IGNORE; return p
func _card(team: int) -> Panel:
	var c := Panel.new(); c.custom_minimum_size = Vector2(160, 212); var s := StyleBoxFlat.new(); s.bg_color = [RED, BLUE][team].darkened(0.45); s.set_border_width_all(2); c.add_theme_stylebox_override("panel", s); c.set_meta("s", s); c.set_meta("team", team)
	var p := TextureRect.new(); p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; p.clip_contents = true; p.position = Vector2(4, 4); p.size = Vector2(152, 122); c.add_child(p); c.set_meta("pic", p)
	var q := _lab("?", 64, Color(1, 1, 1, 0.35)); q.position = Vector2(0, 18); q.size = Vector2(160, 90); c.add_child(q); c.set_meta("q", q)
	for k in 3: var l := _lab("", [18, 17, 15][k], Color(0.95, 0.91, 0.82)); l.position = Vector2(0, 128 + 26 * k); l.size = Vector2(160, 24); c.add_child(l); c.set_meta("l%d" % k, l)
	return c
func _choose(i: int) -> void:
	if i < Moves.ROSTER.size(): game.pick = i; game.save_settings()
	crew.set_pick(i)
func _press_go() -> void:
	if _host: crew.start()
	else: var i := crew.mine(); if i >= 0: crew.set_ready(not crew.seats[i].ready)
## Someone came, went or changed their mind
func refresh() -> void:
	var me := crew.mine(); var others := crew.people() - 1
	for i in 6:
		var c := _cards[i]; var s: Dictionary = crew.seats[i]; c.visible = crew.used(i); var st: StyleBoxFlat = c.get_meta("s"); var known: bool = s.pick < Moves.ROSTER.size()
		st.border_color = GOLD if i == me else Color(1, 1, 1, 0.16); st.set_border_width_all(4 if i == me else 2)
		c.get_meta("pic").texture = load("res://assets/textures/portrait_%s.png" % Moves.ROSTER[s.pick].model) if known else null; c.get_meta("q").visible = not known
		c.get_meta("l0").text = "CPU" if s.id == 0 else ("YOU" if i == me else ("HOST" if s.id == 1 else "PLAYER %d" % s.num)); c.get_meta("l0").add_theme_color_override("font_color", GOLD if i == me else (Color(0.95, 0.91, 0.82) if s.id != 0 else Color(0.6, 0.58, 0.55)))
		c.get_meta("l1").text = Moves.ROSTER[s.pick].name if known else "Surprise"
		c.get_meta("l2").text = "" if s.id == 0 else ("Host" if s.id == 1 else ("Ready" if s.ready else "Choosing ...")); c.get_meta("l2").add_theme_color_override("font_color", Color(0.55, 0.95, 0.55) if s.ready else Color(1.0, 0.75, 0.5))
	for i in _tiles.size(): _tiles[i].modulate = Color.WHITE if me >= 0 and crew.seats[me].pick == i else Color(0.52, 0.52, 0.55)
	if me < 0: return
	_swap.disabled = crew._free(1 - me / 3) < 0
	if _host:
		_size.text = "Size:  %d against %d" % [crew.size, crew.size]; _size.disabled = crew.size == 3 and crew.people() > 4
		_cpu.text = "CPU:  " + ["Disciple", "Duelist", "Master"][game.diff]; _go.text = "Start the siege"; _go.disabled = not crew.can_start()
		_tip.text = "Waiting for your friends. Whatever places stay empty are filled by the CPU." if others == 0 else ("Not everyone is ready yet." if _go.disabled else "Everyone is ready.")
	else: _go.text = "Ready" if not crew.seats[me].ready else "Not ready after all"; _tip.text = "The sides change after the first attack, so everyone gets to do both."
func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_cancel"): get_viewport().set_input_as_handled(); menu.leave_lobby()

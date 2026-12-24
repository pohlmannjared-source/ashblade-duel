extends Control
var game: Node
var _box: VBoxContainer
var _title: Label
var _sub: Label
var _paused := false
var controls: Control
var select: SelectScreen
var _online := false
var lobby: Lobby
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); process_mode = PROCESS_MODE_ALWAYS; mouse_filter = MOUSE_FILTER_IGNORE
	var th := Theme.new(); var f := SystemFont.new(); f.font_names = PackedStringArray(["Palatino Linotype", "Book Antiqua", "Georgia", "serif"]); th.default_font = f; th.default_font_size = 23
	var sb := StyleBoxFlat.new(); sb.bg_color = Color(0.02, 0.02, 0.03, 0.55); sb.border_color = Color(0.7, 0.5, 0.25, 0.0); sb.border_width_left = 3; sb.content_margin_left = 18; sb.content_margin_top = 7; sb.content_margin_bottom = 7; sb.content_margin_right = 18
	var hv := sb.duplicate(); hv.bg_color = Color(0.32, 0.04, 0.03, 0.8); hv.border_color = Color(0.95, 0.72, 0.35, 1)
	for s in ["normal", "disabled"]: th.set_stylebox(s, "Button", sb)
	for s in ["hover", "focus", "pressed"]: th.set_stylebox(s, "Button", hv)
	th.set_color("font_color", "Button", Color(0.88, 0.84, 0.76)); theme = th
	_box = VBoxContainer.new(); _box.position = Vector2(70, 272); _box.custom_minimum_size.x = 370; _box.add_theme_constant_override("separation", 4); add_child(_box)
	_title = Label.new(); _title.position = Vector2(66, 120); _title.add_theme_font_size_override("font_size", 78); _title.add_theme_color_override("font_color", Color(0.95, 0.9, 0.8)); _title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8)); _title.add_theme_constant_override("outline_size", 10); add_child(_title)
	_sub = Label.new(); _sub.position = Vector2(72, 216); _sub.add_theme_font_size_override("font_size", 20); _sub.add_theme_color_override("font_color", Color(1.0, 0.62, 0.42)); _sub.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8)); _sub.add_theme_constant_override("outline_size", 5); add_child(_sub)
	open_main()
func _clear() -> void:
	_box.position.y = 272
	_wipe()
func _wipe() -> void:
	for c in _box.get_children(): _box.remove_child(c); c.queue_free()
	visible = true
func _btn(t: String, cb: Callable) -> Button:
	var b := Button.new(); b.text = t; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.pressed.connect(func(): game.sfx.play("ui", game.cam.position); cb.call()); _box.add_child(b); return b
func _cycle(label: Callable, step: Callable) -> void:
	var b := _btn(label.call(), func(): step.call()); b.pressed.connect(func(): b.text = label.call())
func open_main() -> void:
	_close_select()
	_clear(); _paused = false; _title.text = "ASHBLADE"; _sub.text = "A  DUEL  BENEATH  THE  PALE  MOON"
	_btn("Duel the CPU", func(): open_select("cpu")).grab_focus()
	_btn("Siege", open_siege)
	_btn("Local versus (gamepad for player 2)", func(): open_select("versus"))
	_btn("Online duel or siege (Hamachi)", open_online)
	_btn("Training", func(): open_select("training"))
	_cycle(func(): return "Difficulty:  " + ["Disciple", "Duelist", "Master"][game.diff], func(): game.diff = (game.diff + 1) % 3; game.save_settings())
	_quality(); _btn("Controls", open_controls); _btn("Quit", func(): get_tree().quit())
func open_siege() -> void:
	_clear(); _paused = false; _title.text = "SIEGE"; _sub.text = "Take the fortress, then hold it"
	_btn("Two against two", func(): open_select("siege")).grab_focus()
	_btn("Three against three", func(): open_select("siege3"))
	_btn("Back", open_main)
	_info("The CPU plays everyone but you. To fight beside or against friends, go back and choose Online duel or siege.", Color(0.85, 0.82, 0.75))
## Online: choose, wait, then a lobby both players come back to after each match
func open_online() -> void:
	if game.net.state == "linked": # connected: both players go to the select screen
		if not game.net.changed.is_connected(_online_changed): game.net.changed.connect(_online_changed)
		open_select("online"); return
	var net: Net = game.net
	if net.state == "crew":
		if not net.changed.is_connected(_online_changed): net.changed.connect(_online_changed)
		if lobby != null: lobby.refresh(); return
		_wipe(); _paused = false; _online = true
		for n in [_box, _title, _sub]: n.visible = false
		lobby = Lobby.new(); lobby.game = game; lobby.menu = self; add_child(lobby); return
	_close_select()
	_clear(); _paused = false; _title.text = "ONLINE"
	if not net.changed.is_connected(_online_changed): net.changed.connect(_online_changed)
	_online = true; var h := Net.hamachi()
	match net.state:
		"":
			_sub.text = "Your Hamachi address:  %s" % h if h != "" else "Hamachi is not running. Start it, join a network with your friend, then come back."
			if h != "": _info("Your Hamachi address:  %s" % h, Color(1.0, 0.9, 0.7)); _sub.text = "Everyone on one Hamachi network"
			_btn("Host a duel", func(): net.start_host()).grab_focus(); _btn("Host a siege (up to six players)", func(): net.start_host(Net.PORT, true))
			var le := LineEdit.new(); le.placeholder_text = "Host's Hamachi address"; le.text = game.last_ip; le.max_length = 32; le.select_all_on_focus = true; _box.add_child(le)
			for k in ["normal", "focus"]: # a visible box to type in
				var sb := StyleBoxFlat.new(); sb.bg_color = Color(0.02, 0.02, 0.03, 0.85); sb.set_border_width_all(1); sb.border_color = Color(0.95, 0.7, 0.35, 0.9 if k == "focus" else 0.4); sb.set_content_margin_all(8); sb.content_margin_left = 16; le.add_theme_stylebox_override(k, sb)
			var go := func(): game.last_ip = le.text.strip_edges(); game.save_settings(); net.join(le.text)
			le.text_submitted.connect(func(_t: String): go.call()); _btn("Join", go)
			_btn("Back", func(): _online = false; net.note = ""; open_main())
			if net.note != "": _info(net.note, Color(1.0, 0.72, 0.5))
		"hosting":
			var a := h if h != "" else Net.lan()
			_sub.text = "Waiting for your friend"; _info("Your address:  %s" % a, Color(1.0, 0.9, 0.7))
			_btn("Copy address", func(): DisplayServer.clipboard_set(a)).grab_focus(); _btn("Cancel", func(): net.leave(); open_online())
			_info("Your friend picks Online duel or siege, types this address and presses Join. If Windows asks, allow the game on both private and public networks." if h != "" else "Hamachi is not running, so only players on your own network can join.", Color(0.85, 0.82, 0.75))
		"joining":
			_sub.text = "Connecting to  %s ..." % game.last_ip; _btn("Cancel", func(): net.leave(); open_online()).grab_focus()
func _online_changed() -> void: if _online and visible and not game.net.on: open_online()
func foe_changed() -> void: if select != null: select.foe_moved()
func settle(host_pick: int, my_pick: int) -> void: if select != null: select.settle(host_pick, my_pick)
func map_changed() -> void: if select != null: select.map_moved()
func close_for_duel() -> void: close_controls(); _close_select(); visible = false; _paused = false
func leave_lobby() -> void: _online = true; game.net.leave(); _close_select(); open_online()
func _info(t: String, c: Color) -> Label:
	var l := Label.new(); l.text = t; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 480; l.add_theme_font_size_override("font_size", 18); l.add_theme_color_override("font_color", c); var sb := StyleBoxFlat.new(); sb.bg_color = Color(0.02, 0.02, 0.03, 0.82); sb.set_content_margin_all(12); l.add_theme_stylebox_override("normal", sb); _box.add_child(l); return l
func _quality() -> void:
	_cycle(func(): return "Graphics:  " + ["Performance", "Balanced", "High"][game.quality], func(): game.quality = (game.quality + 1) % 3; game.arena.set_quality(game.quality); game.save_settings())
## The select screen covers the menu, much like the controls screen does
func open_select(m: String) -> void:
	if select != null: return
	_wipe(); _paused = false; _online = m == "online"
	for n in [_box, _title, _sub]: n.visible = false
	select = SelectScreen.new(); select.game = game; select.mode = m; add_child(select)
func _close_select() -> void:
	if lobby != null:
		remove_child(lobby); lobby.queue_free(); lobby = null
		for n in [_box, _title, _sub]: n.visible = true
	if select == null: return
	remove_child(select); select.queue_free(); select = null; game._title_scene()
	for n in [_box, _title, _sub]: n.visible = true
func leave_select() -> void:
	var on: bool = select.mode == "online"; _close_select()
	if on: game.net.leave(); open_online()
	else: open_main()
func launch(m: String, foe: int) -> void:
	_close_select(); visible = false
	if m.begins_with("siege"): game.start_siege(game.siege_cast(foe, 3 if m == "siege3" else 2))
	else: game.start_match(m, foe)
func toggle_pause() -> void:
	_paused = not _paused; get_tree().paused = _paused and not game.net.on
	if not _paused:
		for f: Fighter in game.fighters: if f.brain is Brain.Human: f.brain.forget()
		visible = false; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; _clear(); _title.text = "PAUSED" if not game.net.on else "MENU"; _pause_text()
	_btn("Resume", toggle_pause).grab_focus(); _quality(); _btn("Controls", open_controls)
	if game.net.on: pass
	else: _btn("Change fighter", func(): var m: String = game.mode; game.quit_to_menu(); open_select(m))
	_btn(("Leave the siege" if game.teams else "Leave the duel") + ("" if not game.net.on else (" (ends it for everyone)" if game.teams and game.net.host else " (disconnects)")), func(): game.quit_to_menu())
func open_controls() -> void:
	for n in [_box, _title, _sub]: n.visible = false
	controls = load("res://scripts/controls.gd").new(); controls.game = game; controls.closed.connect(close_controls); add_child(controls); controls.focus_first()
func close_controls() -> void:
	if controls == null: return
	remove_child(controls); controls.queue_free(); controls = null
	for n in [_box, _title, _sub]: n.visible = true
	if _paused: _pause_text()
	for b in _box.get_children(): if b.text == "Controls": b.grab_focus()
func _pause_text() -> void:
	_box.position.y = 304 # below three lines of help
	_sub.text = "%s move   %s light   %s heavy   %s guard/parry\n%s dodge   %s jump   %s edge   %s surge   %s change weapon\n%s skill 1   %s skill 2   %s grab / execute" % [Binds.move_hint(), Binds.hint("light"), Binds.hint("heavy"), Binds.hint("guard"), Binds.hint("dodge"), Binds.hint("jump"), Binds.hint("edge"), Binds.hint("surge"), Binds.hint("swap"), Binds.hint("azure"), Binds.hint("crimson"), Binds.hint("execute")]
func _unhandled_input(e: InputEvent) -> void:
	if controls != null:
		if e.is_action_pressed("ui_cancel") or Binds.hit(e, "pause"): close_controls(); get_viewport().set_input_as_handled()
	elif _paused and Binds.hit(e, "pause"): toggle_pause(); get_viewport().set_input_as_handled()

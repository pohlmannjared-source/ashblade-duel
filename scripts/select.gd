class_name SelectScreen extends Control
## Fighter select: portrait tiles along the bottom, both choices posing large on either side. Then the map, then a versus splash.
## Slot 0 is always the player on this PC (left, red). Slot 1 is player 2, the CPU or the online friend (right, blue).
const RND := 9                      ## the "?" tile. The tiles before it are Moves.ROSTER
const COLS := 5                     ## tiles in a row
const TILE := Vector2(110, 84)
const GAP := 9.0
const SKEW := 18.0
const RED := Color(0.93, 0.16, 0.10)
const BLUE := Color(0.18, 0.48, 1.0)
const GOLD := Color(1.0, 0.82, 0.45)
const LOCK_TIME := 1.0
const VS_TIME := 2.3
const Z := 3.0
var game: Node
var mode := "cpu"                   ## cpu | training | versus | online
var cur := [0, 1]                   ## tile under each cursor
var locked := [false, false]
var stage := "pick"                 ## pick | locked | map | mapped | vs | done
const CARD := Vector2(206, 116)
const CGAP := 14.0
const MAP_TIME := 0.9
var mcur := 0                       ## card under the map cursor. Arena.count() = random
var _mprev := 0
var _mt := 9.0                      ## time since that moved
var _mroll := 0.0
var _mx := 0.0
var _maps: Array[Texture2D] = []
var _roll := [0.0, 0.0]             ## the "?" tile spinning before it settles
var _surprise := false
var _shown := [-1, -1]
var _t := 0.0
var _st := 0.0
var _cx := [Vector2.ZERO, Vector2.ZERO] ## cursor positions, sliding between tiles
var _lt := [9.0, 9.0]               ## time since each choice was made
var _nt := [9.0, 9.0]               ## time since each name changed
var _leave_t := 0.0
var _axis := {}
var _set := Node3D.new()
var _mat: ShaderMaterial
var _big: Font
var _small: Font
var _pics: Array[Texture2D] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	var s := SystemFont.new(); s.font_names = PackedStringArray(["Impact", "Arial Black", "sans-serif"])
	var v := FontVariation.new(); v.base_font = s; v.variation_transform = Transform2D(Vector2(1, 0), Vector2(0.20, 1), Vector2.ZERO); _big = v
	var s2 := SystemFont.new(); s2.font_names = PackedStringArray(["Bahnschrift", "Segoe UI Semibold", "Arial", "sans-serif"]); _small = s2
	for d: Dictionary in Moves.ROSTER: _pics.append(load("res://assets/textures/portrait_%s.png" % d.model))
	cur = [game.pick, game.rival if game.rival >= 0 else RND]
	for m in Arena.MAPS: _maps.append(load("res://assets/textures/map_%s.png" % m.id))
	if mode == "online": cur[1] = game.net.foe_hover
	_build_set(); game.selecting = true; game.hud.show_fight = false
	for i in 2: _show(i); _cx[i] = _tile_pos(cur[i])
	if mode == "online": game.net.set_pick(cur[0], false)
func _exit_tree() -> void:
	game.selecting = false; _set.queue_free()
	for f: Fighter in [game.f1, game.f2]: f.gaze = Vector3.ZERO; f.visible = true
func _build_set() -> void:
	game.add_child(_set); _set.position = Vector3(0, 1.4, Z - 2.4)
	var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(12, 6.4); m.mesh = q; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mat = ShaderMaterial.new(); _mat.shader = load("res://shaders/select.gdshader"); _mat.set_shader_parameter("noise", load("res://assets/textures/noise.png")); m.material_override = _mat; _set.add_child(m)
	# a warm key from the front, and a rim from behind in each player's colour
	for l in [[Vector3(-0.5, 0.9, 5.0), Color(1.0, 0.92, 0.82), 9.0, 7.0], [Vector3(0.7, 0.5, 5.2), Color(0.90, 0.94, 1.0), 8.0, 7.0], [Vector3(-2.9, 0.9, 1.2), Color(1.0, 0.25, 0.12), 7.0, 3.6], [Vector3(2.9, 0.9, 1.2), Color(0.2, 0.5, 1.0), 7.0, 3.6]]:
		var o := OmniLight3D.new(); o.position = l[0]; o.light_color = l[1]; o.light_energy = l[2]; o.omni_range = l[3]; o.light_cull_mask = 2; _set.add_child(o)

# --- who is steering what
func _pads() -> int: return Input.get_connected_joypads().size()
## Player 2 has their own controls only in local versus with a gamepad. Otherwise player 1 chooses for both, one after the other.
func _two() -> bool: return mode == "versus" and _pads() > 0
func _busy(s: int) -> bool: return locked[s] or _roll[s] > 0.0
func _slot(p: int) -> int:
	if mode == "online": return 0
	if _two(): return p
	return 0 if not _busy(0) else 1
func act(p: int, a: String) -> void:
	if _t < 0.25: return
	if stage == "map": _map_act(a); return
	if stage != "pick":
		if stage == "vs" and a == "ok" and mode != "online" and _st > 0.6: _st = VS_TIME
		return
	var s := _slot(p)
	match a:
		"left", "right":
			if not _busy(s): _move(s, posmod(cur[s] + (1 if a == "right" else -1), RND + 1))
		"up", "down":
			if not _busy(s): _move(s, (cur[s] + COLS) % (RND + 1))
		"ok": if not _busy(s): _choose(s)
		"back":
			if _roll[0] > 0.0 or _roll[1] > 0.0: return
			var u := s if locked[s] else (0 if not _two() and mode != "online" and s == 1 else -1)
			if u >= 0: _unlock(u)
			elif mode == "online" and _leave_t <= 0.0: _leave_t = 2.5; game.sfx.play("ui", game.cam.position)
			else: game.sfx.play("ui", game.cam.position); game._menu.leave_select()
func _move(s: int, i: int) -> void:
	if i == cur[s]: return
	cur[s] = i; _nt[s] = 0.0; game.sfx.play("ui", game.cam.position, 1.0 + 0.12 * s); _show(s)
	if mode == "online" and s == 0: game.net.set_pick(i, false)
func _choose(s: int) -> void:
	if cur[s] == RND:
		if s == 1: _surprise = true
		_roll[s] = 0.75; return
	locked[s] = true; _lt[s] = 0.0
	var f: Fighter = [game.f1, game.f2][s]; f.scene_anim("lock"); game.sfx.play("parry", game.cam.position, 0.9 + 0.15 * s); game.sfx.play("swing_heavy", game.cam.position); game.shake(0.22)
	if s == 0: game.pick = cur[0]
	if mode == "online" and s == 0: game.net.set_pick(cur[0], true)
	if locked[0] and locked[1] and (mode != "online" or game.net.host): _both()
func _unlock(s: int) -> void:
	locked[s] = false; _lt[s] = 9.0; game.sfx.play("ui", game.cam.position, 0.8)
	if mode == "online": game.net.set_pick(cur[0], false)
func _both() -> void:
	if mode == "online": game.net.send_set()
	stage = "locked"; _st = 0.0
# --- the map: player 1 or the host chooses, the guest watches
func _open_map() -> void:
	stage = "map"; _st = 0.0; _mroll = 0.0; mcur = game.map; _mprev = mcur; _mt = 9.0; _mx = _card_pos(mcur).x; _leave_t = 0.0; game.sfx.play("swing_heavy", game.cam.position)
	if mode == "online":
		if game.net.host: game.net.set_map(mcur, false)
		elif game.net.map[0] >= 0: map_moved()
func _siege() -> bool: return mode.begins_with("siege")
func _guest() -> bool: return mode == "online" and not game.net.host
func _map_act(a: String) -> void:
	if a == "back":
		if mode == "online":
			if _leave_t <= 0.0: _leave_t = 2.5; game.sfx.play("ui", game.cam.position)
			else: game.sfx.play("ui", game.cam.position); game._menu.leave_select()
		elif _mroll <= 0.0: stage = "pick"; _st = 0.0; _unlock(1); _surprise = false
		return
	if _guest() or _mroll > 0.0 or _st < 0.2: return
	match a:
		"left", "right": _map_move(posmod(mcur + (1 if a == "right" else -1), Arena.count() + 1))
		"ok":
			game.map = mcur
			if mcur == Arena.count(): _mroll = 0.75
			else: _map_choose()
func _map_move(i: int) -> void:
	if i == mcur: return
	_mprev = mcur; mcur = i; _mt = 0.0; game.sfx.play("ui", game.cam.position, 1.1)
	if mode == "online" and game.net.host: game.net.set_map(i, false)
func _map_choose() -> void:
	stage = "mapped"; _st = 0.0; game.map_now = mcur; game.sfx.play("parry", game.cam.position, 0.85); game.sfx.play("gong", game.cam.position, 1.2)
	if mode == "online" and game.net.host: game.net.set_map(mcur, true)
## Online: the host moved over the maps or settled on one
func map_moved() -> void:
	if stage != "map" or game.net.map[0] < 0: return
	_map_move(game.net.map[0])
	if game.net.map[1] and mcur < Arena.count(): _map_choose()
## Online: what the friend is doing
func foe_moved() -> void:
	if stage != "pick": return
	var n: Net = game.net; var was: bool = locked[1]
	if n.foe_hover != cur[1]: cur[1] = n.foe_hover; _nt[1] = 0.0; _show(1)
	if n.foe_locked and not was: _choose(1)
	elif was and not n.foe_locked: locked[1] = false; _lt[1] = 9.0
## Online: the host has settled both choices, whatever was pressed since
func settle(host_pick: int, my_pick: int) -> void:
	for x in [[0, my_pick], [1, host_pick]]:
		var s: int = x[0]; cur[s] = x[1]; _show(s)
		if not locked[s]: locked[s] = true; _lt[s] = 0.0
	game.pick = my_pick; stage = "locked"; _st = 0.0

## Puts the chosen fighter on stage with a flourish
func _show(s: int) -> void:
	var i: int = cur[s]; var fs := [game.f1, game.f2]
	if i == RND: _shown[s] = -1; fs[s].visible = false; return
	if _shown[s] == i: return
	_shown[s] = i
	var a: int = _shown[0] if _shown[0] >= 0 else game.pick; var b: int = _shown[1] if _shown[1] >= 0 else game._shown_rival()
	game.cast(a, b); fs = [game.f1, game.f2]
	for k in 2: if _shown[k] < 0: fs[k].visible = false
	var f: Fighter = fs[s]
	f.reset(Vector3(-1.24 if s == 0 else 1.24, 0, Z), 0.30 if s == 0 else -0.30); f.gaze = Vector3(-0.5 if s == 0 else 0.5, 1.5, Z + 5.0); f.scene_anim("show"); f._snap_to(0.0)
	game.sfx.play("swing%d" % (1 + s), game.cam.position, 0.9)

func _process(dt0: float) -> void:
	var dt := dt0 / maxf(Engine.time_scale, 0.05); _t += dt; _st += dt; _leave_t -= dt
	for s in 2:
		_lt[s] += dt; _nt[s] += dt; _cx[s] = _cx[s].lerp(_tile_pos(cur[s]), 1.0 - exp(-22.0 * dt))
		if _roll[s] > 0.0: # the roulette
			var was: float = _roll[s]; _roll[s] -= dt
			if _roll[s] <= 0.0: _roll[s] = 0.0; cur[s] = randi() % RND; _nt[s] = 0.0; _show(s); _choose(s)
			elif int(was * 16.0) != int(_roll[s] * 16.0): game.sfx.play("ui", game.cam.position, 1.3)
		_mat.set_shader_parameter("lock%d" % (s + 1), exp(-_lt[s] * 3.0) + (0.25 if locked[s] else 0.0))
	if _t > 0.3: game.warm_up() # build the fighters not seen yet, one per frame
	_mt += dt; _mx = lerpf(_mx, _card_pos(mcur).x, 1.0 - exp(-22.0 * dt))
	if _mroll > 0.0:
		var was: float = _mroll; _mroll -= dt
		if _mroll <= 0.0: _mroll = 0.0; _map_move(randi() % Arena.count()); _map_choose()
		elif int(was * 16.0) != int(_mroll * 16.0): game.sfx.play("ui", game.cam.position, 1.3)
	if stage == "locked" and _st > LOCK_TIME:
		if _siege(): stage = "vs"; _st = 0.0; game.arena.build(Arena.FORTRESS); game.sfx.play("gong", game.cam.position); game.shake(0.4)
		else: _open_map()
	elif stage == "mapped" and _st > MAP_TIME: stage = "vs"; _st = 0.0; game.arena.build(game.map_now); game.sfx.play("gong", game.cam.position); game.sfx.play("quake", game.cam.position); game.shake(0.5)
	elif stage == "vs" and _st > VS_TIME: stage = "done"; _go()
	queue_redraw()
func _go() -> void:
	if mode == "online":
		if game.net.host: game.net.start()
		return # the guest waits for the host's word
	game.pick = cur[0]; if not _siege(): game.rival = -1 if _surprise else cur[1]
	game.save_settings(); game._menu.launch(mode, cur[1])

# --- input
func _input(e: InputEvent) -> void:
	if not is_visible_in_tree(): return
	var p := 0; var a := ""
	if e is InputEventJoypadButton or e is InputEventJoypadMotion:
		if _two(): p = 1 if _pads() < 2 or e.device != 0 else 0
		if e is InputEventJoypadButton and e.pressed: a = {JOY_BUTTON_DPAD_LEFT: "left", JOY_BUTTON_DPAD_RIGHT: "right", JOY_BUTTON_DPAD_UP: "up", JOY_BUTTON_DPAD_DOWN: "down", JOY_BUTTON_A: "ok", JOY_BUTTON_X: "ok", JOY_BUTTON_START: "ok", JOY_BUTTON_B: "back"}.get(e.button_index, "")
		elif e is InputEventJoypadMotion and e.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
			var d := signi(int(e.axis_value * 1.8)); var ax: int = e.device * 2 + e.axis; var w: int = _axis.get(ax, 0)
			if absf(e.axis_value) < 0.35: d = 0
			elif d == 0: d = w
			_axis[ax] = d
			if d != w and d != 0: a = (["left", "right"] if e.axis == JOY_AXIS_LEFT_X else ["up", "down"])[int(d > 0)]
	elif e is InputEventKey and e.pressed:
		if e.is_action("ui_left", true) or Binds.code_of(e) in Binds.map.left: a = "left"
		elif e.is_action("ui_right", true) or Binds.code_of(e) in Binds.map.right: a = "right"
		elif e.is_action("ui_up", true) or Binds.code_of(e) in Binds.map.forward: a = "up"
		elif e.is_action("ui_down", true) or Binds.code_of(e) in Binds.map.back: a = "down"
		elif e.is_echo(): return
		elif e.is_action("ui_accept", true) or Binds.code_of(e) in Binds.map.light: a = "ok"
		elif e.physical_keycode in [KEY_ESCAPE, KEY_BACKSPACE]: a = "back"
	elif e is InputEventMouse:
		var on_map := stage == "map"; var hit := _card_at(e.position) if on_map else _tile_at(e.position)
		if e is InputEventMouseMotion: _point(hit)
		elif e is InputEventMouseButton and e.pressed:
			if e.button_index == MOUSE_BUTTON_RIGHT: a = "back"
			elif e.button_index == MOUSE_BUTTON_LEFT and (hit >= 0 or stage == "vs"):
				a = "ok"; _point(hit)
	if a == "": return
	get_viewport().set_input_as_handled(); act(p, a) # last, because this can close the screen
## The mouse is over a tile
func _point(i: int) -> void:
	if stage == "map" and i >= 0 and not _guest() and _mroll <= 0.0: _map_move(i)
	if i < 0 or stage != "pick" or _t < 0.25: return
	var s := _slot(0)
	if not _busy(s): _move(s, i)

# --- drawing
func _card_pos(i: int) -> Vector2:
	var w := (Arena.count() + 1) * CARD.x + Arena.count() * CGAP
	return Vector2(size.x * 0.5 - w * 0.5 + i * (CARD.x + CGAP), size.y - 56.0 - CARD.y)
func _card_at(p: Vector2) -> int:
	for i in Arena.count() + 1: if Rect2(_card_pos(i), CARD).has_point(p): return i
	return -1
func _scenery(i: int, a: float, slide: float) -> void:
	var W := size.x; var H := size.y
	if i == Arena.count(): draw_rect(Rect2(0, 0, W, H), Color(0.05, 0.04, 0.035, a)); _txt(_big, Vector2(0, H * 0.52), "?", 300, Color(GOLD.r, GOLD.g, GOLD.b, a * 0.9), HORIZONTAL_ALIGNMENT_CENTER, W, 14); return
	var z := 1.06 + 0.02 * sin(_t * 0.25); var s := Vector2(W, W * 9.0 / 16.0) * z
	if s.y < H * z: s = Vector2(H * 16.0 / 9.0, H) * z
	draw_texture_rect(_maps[i], Rect2((size - s) * 0.5 + Vector2(slide, 0), s), false, Color(1, 1, 1, a))
func _draw_map() -> void:
	var W := size.x; var H := size.y; var n := Arena.count(); var k := clampf(_mt / 0.28, 0, 1); var intro := 1.0 - pow(1.0 - clampf(_st / 0.35, 0, 1), 3.0) if stage == "map" else 1.0
	var spin := int(_mroll * 16.0) % n if _mroll > 0.0 else -1; var show_ := spin if spin >= 0 else mcur
	draw_rect(Rect2(0, 0, W, H), Color.BLACK)
	if k < 1.0: _scenery(_mprev, 1.0, 0.0)
	_scenery(show_, k, (1.0 - k) * 40.0)
	draw_polygon(PackedVector2Array([Vector2(0, H * 0.45), Vector2(W, H * 0.45), Vector2(W, H), Vector2(0, H)]), PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0.90), Color(0, 0, 0, 0.90)]))
	var top := lerpf(-70.0, 0.0, intro)
	draw_colored_polygon(PackedVector2Array([Vector2(W * 0.5 - 250, top), Vector2(W * 0.5 + 250, top), Vector2(W * 0.5 + 215, top + 50), Vector2(W * 0.5 - 215, top + 50)]), Color(0.03, 0.03, 0.04, 0.88))
	draw_line(Vector2(W * 0.5 - 215, top + 50), Vector2(W * 0.5 + 215, top + 50), GOLD, 2.0, true); _txt(_big, Vector2(0, top + 37), "STAGE  SELECT", 32, Color(0.98, 0.95, 0.88), HORIZONTAL_ALIGNMENT_CENTER, W, 0)
	var nk := 1.0 - pow(1.0 - clampf(_mt / 0.22, 0, 1), 3.0); var x0 := _card_pos(0).x + (1.0 - nk) * -120.0; var y := _card_pos(0).y - 62.0
	_txt(_big, Vector2(x0, y), Arena.MAPS[show_].name if show_ < n else "RANDOM", 60, Color(1, 1, 1, nk), HORIZONTAL_ALIGNMENT_LEFT, W, 10); _txt(_small, Vector2(x0 + 3, y + 30), Arena.MAPS[show_].text if show_ < n else "Let the wind decide", 19, Color(0.95, 0.88, 0.74, nk), HORIZONTAL_ALIGNMENT_LEFT, W, 5)
	for i in n + 1:
		var o := _card_pos(i) + Vector2(0, (1.0 - clampf(_st * 4.5 - i * 0.12, 0, 1)) * 220.0 if stage == "map" else 0.0); var hot := i == mcur or i == spin; var r := Rect2(o, CARD)
		draw_rect(Rect2(o + Vector2(5, 6), CARD), Color(0, 0, 0, 0.5))
		if i < n: draw_texture_rect(_maps[i], r, false, Color(1.1, 1.1, 1.1) if hot else Color(0.48, 0.48, 0.52))
		else: draw_rect(r, Color(0.20, 0.16, 0.10) if hot else Color(0.09, 0.08, 0.08)); _txt(_big, o + Vector2(0, 80), "?", 66, GOLD if hot else Color(0.55, 0.47, 0.32), HORIZONTAL_ALIGNMENT_CENTER, CARD.x)
		draw_rect(Rect2(o + Vector2(0, CARD.y - 24), Vector2(CARD.x, 24)), Color(0, 0, 0, 0.72)); _txt(_big, o + Vector2(0, CARD.y - 7), Arena.MAPS[i].name if i < n else "RANDOM", 15, Color.WHITE if hot else Color(0.68, 0.66, 0.62), HORIZONTAL_ALIGNMENT_CENTER, CARD.x, 0)
		draw_rect(r, Color(1, 1, 1, 0.9) if i == spin else Color(0.55, 0.45, 0.30, 0.8), false, 3.0 if i == spin else 1.5)
	if intro >= 1.0:
		var g := 4.0 + (0.0 if stage != "map" else 2.5 * (0.5 + 0.5 * sin(_t * 7.0))); var c := Rect2(Vector2(_mx, _card_pos(0).y), CARD); draw_rect(c.grow(g + 2.0), Color(GOLD.r, GOLD.g, GOLD.b, 0.3), false, 9.0); draw_rect(c.grow(g), GOLD.lightened(0.3 if stage == "map" else 0.7), false, 3.5)
	var tip := "%s / arrows  move     Enter or click  choose     Esc  back" % ("W A S D" if Binds.map.left[0] == "k%d" % KEY_A and Binds.map.right[0] == "k%d" % KEY_D else "Left/right")
	if mode == "online": tip = "Press Esc again to disconnect" if _leave_t > 0.0 else ("Your friend is the host and picks the stage     Esc  disconnect" if _guest() else tip.replace("back", "disconnect"))
	_txt(_small, Vector2(0, H - 16), tip if stage == "map" else "", 15, Color(0.86, 0.83, 0.76), HORIZONTAL_ALIGNMENT_CENTER, W, 4)
	var fl := 0.6 * clampf(1.0 - _st / 0.3, 0, 1); if stage == "mapped": fl = maxf(fl, clampf((_st - MAP_TIME + 0.15) / 0.15, 0, 1))
	draw_rect(Rect2(0, 0, W, H), Color(1, 0.96, 0.88, fl))

func _tile_pos(i: int) -> Vector2:
	var w := COLS * TILE.x + (COLS - 1) * GAP; var up := 0 if i >= COLS else 1
	return Vector2(size.x * 0.5 - w * 0.5 + (i % COLS) * (TILE.x + GAP) + SKEW * (up - 0.5) * (1.0 + GAP / TILE.y), size.y - 42.0 - TILE.y - up * (TILE.y + GAP))
func _tile_at(p: Vector2) -> int:
	for i in RND + 1:
		var o := _tile_pos(i); var y := (p.y - o.y) / TILE.y; var x := p.x - o.x - SKEW * (0.5 - y)
		if y >= 0.0 and y <= 1.0 and x >= 0.0 and x <= TILE.x: return i
	return -1
func _para(o: Vector2, s: Vector2, k := SKEW, grow := 0.0) -> PackedVector2Array:
	var q := k * 0.5 * (s.y + grow * 2.0) / s.y; o -= Vector2(grow, grow); s += Vector2(grow, grow) * 2.0
	return PackedVector2Array([o + Vector2(q, 0), o + Vector2(s.x + q, 0), o + Vector2(s.x - q, s.y), o + Vector2(-q, s.y)])
func _pic(t: Texture2D, o: Vector2, s: Vector2, c: Color, k := SKEW, zoom := 1.0, at := Vector2(0.5, 0.40), flip := false) -> void:
	var pts := _para(o, s, k); var ts := t.get_size(); var sc := minf(ts.x / (s.x + absf(k)), ts.y / s.y) / zoom; var uv := PackedVector2Array()
	for p in pts:
		var u := (p - o - s * 0.5) * sc / ts
		if flip: u.x = -u.x
		uv.append((u + at).clamp(Vector2.ZERO, Vector2.ONE))
	draw_polygon(pts, PackedColorArray([c, c, c, c]), uv, t)
func _line(pts: PackedVector2Array, c: Color, w: float) -> void:
	var q := pts.duplicate(); q.append(pts[0]); q.append(pts[1]); draw_polyline(q, c, w, true)
func _txt(f: Font, p: Vector2, s: String, sz: int, c: Color, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0, o := 6) -> void:
	if o > 0: draw_string_outline(f, p, s, al, w, sz, o, Color(0, 0, 0, 0.8 * c.a))
	draw_string(f, p, s, al, w, sz, c)
func _who(s: int) -> String:
	if s == 0: return "YOU" if mode == "online" else "1P"
	return {cpu = "CPU", siege = "ALLY", siege3 = "ALLY", training = "DUMMY", versus = "2P", online = "FRIEND"}[mode]

func _draw() -> void:
	if stage in ["vs", "done"]: _draw_vs(); return
	if stage in ["map", "mapped"]: _draw_map(); return
	var W := size.x; var H := size.y; var intro := 1.0 - pow(1.0 - clampf(_t / 0.35, 0, 1), 3.0)
	# darker towards the bottom, so the tiles and names read
	draw_polygon(PackedVector2Array([Vector2(0, H * 0.55), Vector2(W, H * 0.55), Vector2(W, H), Vector2(0, H)]), PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0.85), Color(0, 0, 0, 0.85)]))
	# heading
	var top := lerpf(-70.0, 0.0, intro)
	draw_colored_polygon(PackedVector2Array([Vector2(W * 0.5 - 250, top), Vector2(W * 0.5 + 250, top), Vector2(W * 0.5 + 215, top + 50), Vector2(W * 0.5 - 215, top + 50)]), Color(0.03, 0.03, 0.04, 0.88))
	draw_line(Vector2(W * 0.5 - 215, top + 50), Vector2(W * 0.5 + 215, top + 50), GOLD, 2.0, true)
	_txt(_big, Vector2(0, top + 37), "CHARACTER  SELECT", 32, Color(0.98, 0.95, 0.88), HORIZONTAL_ALIGNMENT_CENTER, W, 0)
	_txt(_small, Vector2(0, top + 72), {cpu = "DUEL THE CPU", siege = "SIEGE, TWO AGAINST TWO", siege3 = "SIEGE, THREE AGAINST THREE", training = "TRAINING", versus = "LOCAL VERSUS", online = "ONLINE DUEL"}[mode], 15, GOLD, HORIZONTAL_ALIGNMENT_CENTER, W, 4)
	for s in 2: _draw_side(s, intro)
	var active := [true, true] if _two() or mode == "online" else [not _busy(0), _busy(0)]
	for i in RND + 1:
		var o := _tile_pos(i) + Vector2(0, (1.0 - clampf(_t * 4.0 - i * 0.10, 0, 1)) * 230.0); var on0: bool = cur[0] == i; var on1: bool = cur[1] == i and (active[1] or locked[1])
		var spin := false
		for s in 2: if _roll[s] > 0.0 and int(_roll[s] * 16.0) % (RND + 1) == i: spin = true
		var hot := on0 or on1 or spin
		draw_colored_polygon(_para(o + Vector2(5, 7), TILE), Color(0, 0, 0, 0.5))
		if i < RND: _pic(_pics[i], o, TILE, Color(1.12, 1.12, 1.12) if hot else Color(0.50, 0.50, 0.54), SKEW, 1.12 if hot else 1.0)
		else:
			draw_colored_polygon(_para(o, TILE), Color(0.20, 0.16, 0.10) if hot else Color(0.09, 0.08, 0.08)); _txt(_big, o + Vector2(0, 58), "?", 54, GOLD if hot else Color(0.55, 0.47, 0.32), HORIZONTAL_ALIGNMENT_CENTER, TILE.x)
		var nb := PackedVector2Array([o + Vector2(-SKEW * 0.5 + 4.2, TILE.y - 20), o + Vector2(TILE.x - SKEW * 0.5 + 4.2, TILE.y - 20), o + Vector2(TILE.x - SKEW * 0.5, TILE.y), o + Vector2(-SKEW * 0.5, TILE.y)])
		draw_colored_polygon(nb, Color(0, 0, 0, 0.72)); _txt(_big, o + Vector2(-7, TILE.y - 4), Moves.ROSTER[i].name if i < RND else "RANDOM", 14 if i < RND and Moves.ROSTER[i].name.length() > 9 else 16, Color(1, 1, 1) if hot else Color(0.66, 0.64, 0.60), HORIZONTAL_ALIGNMENT_CENTER, TILE.x, 0)
		_line(_para(o, TILE), Color(1, 1, 1, 0.9) if spin else Color(0.55, 0.45, 0.30, 0.8), 3.0 if spin else 1.5)
	if intro >= 1.0:
		var same: bool = _cx[0].distance_to(_cx[1]) < 30.0
		for s in [1, 0]:
			if not active[s] and not locked[s]: continue
			var c: Color = [RED, BLUE][s]; var pulse := 0.5 + 0.5 * sin(_t * 7.0); var g := 5.0 + (0.0 if locked[s] else pulse * 3.0) + (5.0 if same and s == 1 else 0.0)
			var o: Vector2 = _cx[s]; _line(_para(o, TILE, SKEW, g + 2.0), Color(c.r, c.g, c.b, 0.35), 10.0); _line(_para(o, TILE, SKEW, g), c.lightened(0.25 + 0.35 * exp(-_lt[s] * 4.0)), 4.0)
			var tw := 30.0 + 11.0 * _who(s).length(); var tp := o + (Vector2(SKEW * 0.5 - g - 4, -g - 26) if s == 0 else Vector2(TILE.x + SKEW * 0.5 + g + 4 - tw, -g - 26))
			draw_colored_polygon(_para(tp, Vector2(tw, 25), 6.0), c); _txt(_big, tp + Vector2(0, 20), _who(s), 19, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, tw, 0)
	var tip := "%s / arrows  move     Enter or click  choose     Esc  back" % ("W A S D" if Binds.map.left[0] == "k%d" % KEY_A and Binds.map.right[0] == "k%d" % KEY_D else "Left/right")
	if mode == "online":
		if locked[0] and not locked[1]: tip = "Waiting for your friend to choose...     Esc  change fighter"
		elif not locked[0]: tip = "Press Esc again to disconnect" if _leave_t > 0.0 else tip.replace("back", "disconnect")
	elif mode == "versus" and _two(): tip = "Player 1: %s     Player 2: gamepad, A to choose, B to go back" % ("gamepad 1 or keyboard" if _pads() > 1 else "keyboard or mouse")
	elif mode == "versus": tip = "No gamepad found, so player 1 chooses for both. Player 2 needs a gamepad to fight."
	elif stage != "pick": tip = ""
	elif _busy(0): tip = ("Now choose your ally" if _siege() else "Now choose your opponent") + "     Esc  change your fighter"
	_txt(_small, Vector2(0, H - 14), tip, 15, Color(0.86, 0.83, 0.76), HORIZONTAL_ALIGNMENT_CENTER, W, 4)
	for s in 2: if _lt[s] < 0.3: draw_rect(Rect2(W * 0.5 * s, 0, W * 0.5, H), Color(1, 0.95, 0.85, 0.5 * (1.0 - _lt[s] / 0.3)))
	if stage == "locked" and _st > LOCK_TIME - 0.15: draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, (_st - LOCK_TIME + 0.15) / 0.15))

## Name, epithet and strengths of one side
func _draw_side(s: int, intro: float) -> void:
	var W := size.x; var H := size.y; var r := s == 1; var c: Color = [RED, BLUE][s]; var i: int = cur[s]
	var idle: bool = s == 1 and not (_two() or mode == "online" or _busy(0)) # the opponent's turn has not come yet
	var k := 1.0 - pow(1.0 - clampf(_nt[s] / 0.22, 0, 1), 3.0); var off := (1.0 - k * intro) * -260.0; var w := 350.0; var y := H - 214.0
	var X := func(x: float) -> float: return W - x if r else x
	var al := HORIZONTAL_ALIGNMENT_RIGHT if r else HORIZONTAL_ALIGNMENT_LEFT
	var bar := PackedVector2Array([Vector2(X.call(0), y), Vector2(X.call(w + off + 26), y), Vector2(X.call(w + off), y + 66), Vector2(X.call(0), y + 66)])
	var a := 0.45 if idle else 1.0
	draw_polygon(bar, PackedColorArray([Color(c.r, c.g, c.b, 0.92 * a), Color(c.r * 0.35, c.g * 0.35, c.b * 0.35, 0.55 * a), Color(c.r * 0.35, c.g * 0.35, c.b * 0.35, 0.55 * a), Color(c.r, c.g, c.b, 0.92 * a)]))
	var tx := 28.0 + off; var x0 := tx if not r else W - tx - w
	_txt(_big, Vector2(x0, y + 54), "RANDOM" if i == RND else Moves.ROSTER[i].name, 52, Color(1, 1, 1, a), al, w, 8)
	_txt(_big, Vector2(x0, y - 9), _who(s), 24, c.lightened(0.35), al, w, 6)
	if i == RND:
		_txt(_big, Vector2(0 if s == 0 else W * 0.62, H * 0.50), "?", 260, Color(GOLD.r, GOLD.g, GOLD.b, 0.85 + 0.15 * sin(_t * 4.0)), HORIZONTAL_ALIGNMENT_CENTER, W * 0.38, 14)
		_txt(_small, Vector2(x0, y + 90), "Leave it to fate", 17, Color(0.9, 0.87, 0.8, a), al, w, 4)
	else:
		var d: Dictionary = Moves.ROSTER[i]; _txt(_small, Vector2(x0, y + 86), d.style, 17, Color(0.95, 0.91, 0.82, a), al, w, 4)
		_txt(_small, Vector2(x0, y + 105), "%s  +  %s" % [Arms.MORE[d.model].weapon_name, Arms.SECOND[d.model].weapon_name], 15, Color(GOLD.r, GOLD.g, GOLD.b, a), al, w, 4)
		var n := 0
		for q: String in ["SPEED", "POWER", "REACH"]:
			var by := y + 116.0 + 21.0 * n; var v: float = d.rate[n] * clampf(_nt[s] * 4.0 - n * 0.4, 0, 1); n += 1
			_txt(_small, Vector2(x0, by + 12), q, 14, Color(0.82, 0.80, 0.74, a), al, w, 3)
			for j in 10:
				var bx: float = X.call(tx + 64.0 + j * 17.0); var sg := -1.0 if r else 1.0
				draw_colored_polygon(PackedVector2Array([Vector2(bx + 3 * sg, by), Vector2(bx + 16 * sg, by), Vector2(bx + 13 * sg, by + 12), Vector2(bx, by + 12)]), (c.lightened(0.2) if j < v * 10.0 else Color(0.2, 0.2, 0.22)) * Color(1, 1, 1, a))
	if locked[s]:
		var z := 1.0 + 1.6 * pow(1.0 - clampf(_lt[s] / 0.16, 0, 1), 2.0)
		draw_set_transform(Vector2(X.call(W * 0.17), H * 0.64), -0.10, Vector2(z, z)); _txt(_big, Vector2(-150, 0), "READY", 62, GOLD, HORIZONTAL_ALIGNMENT_CENTER, 300, 12); draw_set_transform(Vector2.ZERO)

func _draw_vs() -> void:
	var W := size.x; var H := size.y; var k := 1.0 - pow(1.0 - clampf(_st / 0.24, 0, 1), 4.0); var drift := _st * 10.0; var sk := 190.0
	draw_rect(Rect2(0, 0, W, H), Color(0.01, 0.01, 0.015))
	for s in 2:
		var c: Color = [RED, BLUE][s]; var dir := -1.0 if s == 0 else 1.0; var o := Vector2(-sk if s == 0 else W * 0.5 + 4.0, 0) + Vector2(dir * (1.0 - k) * W * 0.6, 0); var sz := Vector2(W * 0.5 + sk - 4.0, H)
		draw_colored_polygon(_para(o, sz, sk), Color(c.r * 0.30, c.g * 0.30, c.b * 0.30))
		var pic: Texture2D = _pics[cur[s]]; var pw := H * 1.02 * pic.get_width() / pic.get_height()
		_pic(pic, o, sz, Color(1.08, 1.08, 1.08).lerp(c, 0.04), sk, 1.0, Vector2(0.5 - dir * (0.10 - drift * 0.0006) * (1.0 if s == 0 else -1.0), 0.36), s == 1)
		var g := _para(o, sz, sk); draw_polygon(g, PackedColorArray([Color(c.r, c.g, c.b, 0.0), Color(c.r, c.g, c.b, 0.0), Color(c.r * 0.4, c.g * 0.4, c.b * 0.4, 0.62), Color(c.r * 0.4, c.g * 0.4, c.b * 0.4, 0.62)]))
		var nk := 1.0 - pow(1.0 - clampf((_st - 0.18) / 0.25, 0, 1), 3.0); var nx := dir * (1.0 - nk) * 600.0
		var al := HORIZONTAL_ALIGNMENT_LEFT if s == 0 else HORIZONTAL_ALIGNMENT_RIGHT
		_txt(_big, Vector2(46 + nx, H - 74 if s == 0 else 104), Moves.ROSTER[cur[s]].name, 88, Color.WHITE, al, W - 92, 14); _txt(_small, Vector2(50 + nx, H - 40 if s == 0 else 138), Moves.ROSTER[cur[s]].title, 24, c.lightened(0.55), al, W - 100, 6)
	_txt(_small, Vector2(0, H - 18), Arena.info(Arena.FORTRESS if _siege() else game.map_now).name, 22, Color(GOLD.r, GOLD.g, GOLD.b, clampf(_st * 3.0 - 1.0, 0, 1)), HORIZONTAL_ALIGNMENT_CENTER, W, 6)
	var top := Vector2(W * 0.5 + sk * 0.5, 0); var bot := Vector2(W * 0.5 - sk * 0.5, H)
	draw_line(top, bot, Color(1.0, 0.75, 0.35, 0.35 * k), 26.0, true); draw_line(top, bot, Color(1.0, 0.95, 0.8, k), 6.0, true)
	var vk := clampf((_st - 0.12) / 0.16, 0, 1); var z := lerpf(4.0, 1.0, 1.0 - pow(1.0 - vk, 3.0)) + 0.02 * _st
	if vk > 0.0: draw_set_transform(Vector2(W * 0.5, H * 0.5), 0.0, Vector2(z, z)); _txt(_big, Vector2(-200, 64), "&" if _siege() else "VS", 190, Color(GOLD.r, GOLD.g, GOLD.b, vk), HORIZONTAL_ALIGNMENT_CENTER, 400, 22); draw_set_transform(Vector2.ZERO)
	var fl := maxf(1.0 - _st / 0.18, exp(-absf(_st - 0.28) * 14.0) * 0.55); fl = maxf(fl, clampf((_st - VS_TIME + 0.12) / 0.12, 0, 1) if mode != "online" else 0.0)
	draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, clampf(fl, 0, 1)))

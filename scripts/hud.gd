class_name Hud extends Control
var game: Node
var f1: Fighter
var f2: Fighter
var _b := ""
var _bc := Color.WHITE
var _bt := 0.0
var _bl := 1.0
var font: Font
var show_fight := false
var debug := false
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	var s := SystemFont.new(); s.font_names = PackedStringArray(["Palatino Linotype", "Book Antiqua", "Georgia", "serif"]); font = s
func banner(t: String, c: Color, life := 1.2) -> void: Net.put("banner", [t, c, life]); _b = t; _bc = c; _bt = life; _bl = life
func _process(dt: float) -> void:
	_bt -= dt / maxf(Engine.time_scale, 0.05); queue_redraw()
func _text(p: Vector2, s: String, sz: int, c: Color, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0) -> void:
	draw_string_outline(font, p, s, al, w, sz, maxi(3, sz / 7), Color(0, 0, 0, c.a * 0.75)); draw_string(font, p, s, al, w, sz, c)
func _bar(x: float, y: float, w: float, h: float, k: float, c: Color, flip: bool, lag := -1.0) -> void:
	var sk := h * 0.8
	var poly := func(a: float, b: float) -> PackedVector2Array:
		var x0 := x + w * a; var x1 := x + w * b
		if flip: x0 = x + w * (1 - b); x1 = x + w * (1 - a)
		var q := -sk if flip else sk
		return PackedVector2Array([Vector2(x0 + maxf(q, 0) , y), Vector2(x1 + maxf(q, 0), y), Vector2(x1 + maxf(-q, 0), y + h), Vector2(x0 + maxf(-q, 0), y + h)])
	draw_colored_polygon(poly.call(-3.0 / w, 1 + 3.0 / w), Color(0, 0, 0, 0.62))
	if lag > k + 0.002: draw_colored_polygon(poly.call(k, clampf(lag, 0, 1)), Color(0.95, 0.85, 0.65, 0.85))
	if k > 0.002: draw_colored_polygon(poly.call(0, clampf(k, 0, 1)), c)
## A small diamond on the opponent while locked on. Unlocked, an arrow at the edge points to one who is out of sight.
func _lock_mark(W: float, H: float) -> void:
	if f1.lock_t < 1.0: _text(Vector2(0, H * 0.72), "LOCKED ON" if f1.locked else "UNLOCKED", 20, Color(0.95, 0.91, 0.82, clampf((1.0 - f1.lock_t) * 3.0, 0, 1)), HORIZONTAL_ALIGNMENT_CENTER, W)
	if not f2.rig.visible or f1.st == Fighter.S.EXEC: return
	var cam: Camera3D = game.cam; var at := f2.rig.chest_w; var behind := cam.is_position_behind(at); var p := cam.unproject_position(at)
	if f1.locked:
		if behind: return
		var g := 9.0 + 26.0 * exp(-f1.lock_t * 11.0); var c := Color(1.0, 0.93, 0.80, 0.85)
		for w in [[Color(0, 0, 0, 0.5), 5.0], [c, 2.0]]: draw_polyline(PackedVector2Array([p + Vector2(0, -g), p + Vector2(g, 0), p + Vector2(0, g), p + Vector2(-g, 0), p + Vector2(0, -g)]), w[0], w[1], true)
		draw_circle(p, 2.0, c)
	else:
		if not behind and Rect2(30, 110, W - 60, H - 150).has_point(p): return
		var l := cam.global_transform.basis.inverse() * (at - cam.global_position); var d := Vector2(-1.0 if l.x < 0.0 else 1.0, 0.0); var e := Vector2(W * 0.5 + d.x * (W * 0.5 - 44.0), H * 0.5); var s := Vector2(0, 1)
		var tri := PackedVector2Array([e + d * 16, e - d * 8 + s * 15, e - d * 8 - s * 15]); draw_colored_polygon(tri, f2.tint if f2.attack_type() == "normal" else Color(1, 0.3, 0.2)); tri.append(tri[0]); draw_polyline(tri, Color(0, 0, 0, 0.7), 2.5, true)
func _draw() -> void:
	var W := size.x; var H := size.y
	if show_fight and f1 and f2:
		var bw := W * 0.36
		for i in 2:
			var f := f1 if i == 0 else f2; var fl := i == 1; var x := W * 0.045 if not fl else W * 0.955 - bw - 14
			_bar(x, 40, bw, 16, f.hp / f.d.hp, Color(0.74, 0.10, 0.08), fl, f.hp_lag / f.d.hp)
			var low: bool = f.qi < f.d.qi * 0.25; var qc := Color(0.40, 0.78, 0.12).lerp(Color(0.16, 0.34, 0.06), 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.01)) if f.poison > 0.0 else Color(0.42, 0.72, 0.95) if not low else Color(1.0, 0.62, 0.2).lerp(Color(1, 0.9, 0.6), 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.015))
			_bar(x + (0.0 if not fl else bw * 0.28), 64, bw * 0.72, 8, f.qi / f.d.qi, qc, fl)
			for k in 3: # Power Surge charges
				var cw := bw * 0.4 / 3.0; var full: bool = f.essence >= (k + 1) * Fighter.SURGE_COST
				_bar((x + cw * k) if not fl else (x + bw - cw * (k + 1)), 77, cw - 5.0, 6, clampf(f.essence / Fighter.SURGE_COST - k, 0, 1), Color(1.0, 0.92, 0.62).lerp(Fighter.GOLD, 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.009 + k)) if full else Color(0.62, 0.48, 0.20), fl)
			var sy := 124.0; var ready := f.swap_cd <= 0.0; var wc := Color(0.95, 0.91, 0.82, 0.95) # the weapon in use and the one on the back
			_text(Vector2(x + 14 if not fl else x, sy), f.sets[f.slot].weapon_name, 16, wc, HORIZONTAL_ALIGNMENT_LEFT if not fl else HORIZONTAL_ALIGNMENT_RIGHT, bw)
			var ww := font.get_string_size(f.sets[f.slot].weapon_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 30.0; var sc := Vector2(x + 14 + ww - 12 if not fl else x + bw - ww + 12, sy - 5)
			draw_circle(sc, 7, Color(0, 0, 0, 0.6)); draw_arc(sc, 5, -PI / 2, -PI / 2 + TAU * (1.0 - f.swap_cd / Fighter.SWAP_TIME), 20, f.tint if ready else Color(0.7, 0.7, 0.7, 0.6), 2.4)
			_text(Vector2(x + 14 + ww + 2 if not fl else x - ww - 2, sy), f.sets[1 - f.slot].weapon_name, 14, Color(0.85, 0.82, 0.75, 0.85 if ready else 0.38), HORIZONTAL_ALIGNMENT_LEFT if not fl else HORIZONTAL_ALIGNMENT_RIGHT, bw)
			var nx := x + 16 if not fl else x; _text(Vector2(nx, 31), f.d.name, 21, Color(0.95, 0.91, 0.82), HORIZONTAL_ALIGNMENT_LEFT if not fl else HORIZONTAL_ALIGNMENT_RIGHT, bw)
			for k in 2:
				var c := Vector2(W * 0.5 + (44 + 22 * k) * (1 if fl else -1), 48); draw_circle(c, 7.5, Color(0, 0, 0, 0.65)); if f.wins > k: draw_circle(c, 5.5, Color(0.95, 0.72, 0.3))
			match f.d.get("power", ""):
				"heat": _bar(x + (0.0 if not fl else bw * 0.6), 87, bw * 0.4, 5, f.power / 100.0, Color(0.95, 0.36, 0.08) if f.power < 100.0 else Color(1.0, 0.45, 0.10).lerp(Color(1, 0.95, 0.7), 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.014)), fl)
				"venom": _bar(x + (0.0 if not fl else bw * 0.6), 87, bw * 0.4, 5, f.power / 100.0, Color(0.42, 0.85, 0.12), fl)
				"drink":
					for k in int(Fighter.DRINK_CHARGES): var gc := Vector2((x + 46 + k * 16) if not fl else (x + bw - 30 - k * 16), 98); draw_circle(gc, 6, Color(0, 0, 0, 0.6)); draw_circle(gc, 4.2, f.tint if f.power > k else Color(0.25, 0.25, 0.25))
			var ec: float = 1.0 - f.edge_cd / 5.0; var ex := x + 22 if not fl else x + bw - 6; draw_circle(Vector2(ex, 98), 8, Color(0, 0, 0, 0.6)); draw_arc(Vector2(ex, 98), 6, -PI / 2, -PI / 2 + TAU * ec, 24, Color(0.9, 0.88, 0.8, 1.0 if ec >= 1.0 else 0.45), 2.5)
			if f.combo > 1: _text(Vector2(W * 0.06 if i == 0 else W * 0.94 - 200, H * 0.42), "%d HITS" % f.combo, 36, Color(1, 0.88, 0.6, clampf(f.combo_t * 2, 0, 1)), HORIZONTAL_ALIGNMENT_LEFT if i == 0 else HORIZONTAL_ALIGNMENT_RIGHT, 200)
		_text(Vector2(W * 0.5 - 40, 56), str(game.round_n) if not game.training else "-", 26, Color(0.95, 0.9, 0.8), HORIZONTAL_ALIGNMENT_CENTER, 80)
		if f2.st == Fighter.S.REACT and f2.react == "broken" and game.mode != "versus": _text(Vector2(0, H * 0.70), "%s   EXECUTE" % Binds.label(Binds.map.execute[0]), 28, Color(1, 0.35, 0.25), HORIZONTAL_ALIGNMENT_CENTER, W)
	if show_fight and f1 and f2 and game.phase == "fight" and game.mode != "versus": _lock_mark(W, H)
	if show_fight and f1 and f1.st == Fighter.S.EXEC and f1.mv.has("follow") and f1.t <= f1.mv.follow[1]: _text(Vector2(0, H * 0.70), "%s   ELBOWS        %s   SLAM" % [Binds.label(Binds.map.light[0]), Binds.label(Binds.map.heavy[0])], 26, f1.tint, HORIZONTAL_ALIGNMENT_CENTER, W)
	if show_fight and game.net.on: _text(Vector2(W * 0.5 - 60, 78), "%d ms" % game.net.ping(), 14, Color(0.8, 0.85, 0.8, 0.7), HORIZONTAL_ALIGNMENT_CENTER, 120)
	if _bt > 0.0:
		var a := clampf(_bt / _bl * 3.0, 0, 1); var gk := 1.0 + 0.25 * pow(clampf(_bt / _bl, 0, 1), 6)
		_text(Vector2(0, H * 0.30), _b, int(58 * gk), Color(_bc.r, _bc.g, _bc.b, a), HORIZONTAL_ALIGNMENT_CENTER, W)
	if game.training and show_fight:
		var y := H - 156.0; var t := ["TRAINING    %s dummy: %s    Esc menu    %s attack timings    %s lock on / unlock" % [Binds.hint("dummy"), game.dummy_mode, Binds.hint("debug"), Binds.hint("lock")], "%s light   %s heavy   %s guard (tap = parry)   %s dodge, hold = sprint" % [Binds.hint("light"), Binds.hint("heavy"), Binds.hint("guard"), Binds.hint("dodge")], "%s special skill 1 (blue)   %s special skill 2 (red)   %s jump   %s phantom edge" % [Binds.hint("azure"), Binds.hint("crimson"), Binds.hint("jump"), Binds.hint("edge")], "%s power surge (one gold charge)   %s change weapon (in a combo: fills your Qi)   %s grab / execute" % [Binds.hint("surge"), Binds.hint("swap"), Binds.hint("execute")], "Blue glint: parry or dodge.   Red glint: dodge only.   Perfect timing = Veilstep", "Grabs beat guard and parry, lose to a dodge, jump or attack.   Hold heavy to delay it.   Every parry needs its own press."]
		for s in t: _text(Vector2(24, y), s, 17, Color(0.92, 0.9, 0.84, 0.92)); y += 24
	if debug and f1 and f2:
		var y := 130.0
		for f: Fighter in [f1, f2]:
			var n: String = Fighter.S.keys()[f.st] + " " + (f.move if f.st in [Fighter.S.ATTACK, Fighter.S.EXEC] else (f.react if f.st == Fighter.S.REACT else ""))
			var extra := ""
			if f.st == Fighter.S.ATTACK and f.mv.hits.size(): extra = "  startup %.2f  active %.2f-%.2f  cancel %.2f  dur %.2f" % [f.mv.hits[0][0], f.mv.hits[0][0], f.mv.hits[0][1], f.mv.cancel, f.mv.dur]
			_text(Vector2(24, y), "%s: %s  t=%.2f  hp %d  qi %d%s" % [f.d.name, n, f.t, f.hp, f.qi, extra], 16, Color(0.7, 1, 0.75)); y += 21
		_text(Vector2(24, y), "distance %.2f m   %d fps   GPU %.1f ms" % [f1.dist(), Engine.get_frames_per_second(), RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid())], 16, Color(0.7, 1, 0.75))

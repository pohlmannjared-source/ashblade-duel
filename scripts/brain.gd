class_name Brain extends RefCounted
## Base: does nothing. think() returns movement (world space) and held buttons; presses go through f.press().
func think(_f: Fighter, _dt: float) -> Dictionary: return {mv = Vector3.ZERO, guard = false, sprint = false}

class Human extends Brain:
	## device -1 = keyboard+mouse and pad 0, otherwise that gamepad only
	var device := -1
	var game: Node
	var _was := {}
	## Buttons held right now (such as the one that pressed Resume) must be let go before they count
	func forget() -> void: _was.clear()
	func think(f: Fighter, _dt: float) -> Dictionary:
		if game.net.on and game._menu.visible: forget(); return {mv = Vector3.ZERO, guard = false, sprint = false} # online the fight goes on behind the menu
		var pad := device if device >= 0 else (0 if device == -1 else 15) # -2 = keyboard only
		var v := Vector2(Input.get_joy_axis(pad, JOY_AXIS_LEFT_X), Input.get_joy_axis(pad, JOY_AXIS_LEFT_Y))
		if v.length() < 0.22: v = Vector2.ZERO
		var kb := device < 0
		v += Vector2(int(Binds.held("right", pad, kb)) - int(Binds.held("left", pad, kb)), int(Binds.held("back", pad, kb)) - int(Binds.held("forward", pad, kb)))
		var guard := Binds.held("guard", pad, kb)
		var sprint := Binds.held("dodge", pad, kb) or Binds.held("sprint", pad, kb)
		for b: String in Binds.PRESSES:
			var on := Binds.held(b, pad, kb)
			if on and not _was.get(b, true):
				var act := b
				if guard: for c: String in Binds.CHORDS: if Binds.CHORDS[c] == b and f.qi >= f.d["cost_" + c]: act = c
				f.press(act)
			_was[b] = on
		var cb: Basis = game.cam.global_transform.basis
		var fw := -cb.z; fw.y = 0; fw = fw.normalized(); var rt := cb.x; rt.y = 0; rt = rt.normalized()
		return {mv = (rt * v.x - fw * v.y).limit_length(1.0), guard = guard, sprint = sprint}

class Cpu extends Brain:
	## skill 0..1
	var skill := 0.5
	var passive := false
	var _seen := -1.0
	var _plan := ""
	var _plan_t := 0.0
	var _guard_t := 0.0
	var _answer := ""
	var _strafe := 1.0
	var _strafe_t := 0.0
	var _combo := 0
	var _last := ""
	func think(f: Fighter, dt: float) -> Dictionary:
		var foe := f.foe
		var out := {mv = Vector3.ZERO, guard = false, sprint = false}
		if passive: return out
		var to := f.to_foe(); var dist := f.dist(); var side := Vector3(to.z, 0, -to.x)
		_guard_t -= dt; _plan_t -= dt; _strafe_t -= dt
		if _strafe_t <= 0.0: _strafe_t = randf_range(0.7, 2.0); _strafe = [-1.0, 1.0, 0.0].pick_random()
		# --- defence: notice an attack after a reaction delay, decide once per attack
		var key := foe.move + str(foe.stats.hits + foe.stats.blocks) if foe.st == Fighter.S.ATTACK else ""
		if key != _last: _last = key; _seen = 0.0; _answer = ""
		if foe.st == Fighter.S.ATTACK:
			_seen += dt
			var th := foe.threat()
			if _seen > lerpf(0.26, 0.07, skill) and _answer == "" and th < 90.0 and dist < foe.threat_reach() + 0.8:
				var r := randf(); var ty := foe.attack_type()
				if ty == "crimson": _answer = "dodge_p" if r < 0.15 + 0.6 * skill else ("dodge" if r < 0.75 else "none")
				elif ty == "azure": _answer = "parry" if r < 0.10 + 0.55 * skill else ("dodge_p" if r < 0.35 + 0.5 * skill else "guard")
				elif r < 0.06 + 0.30 * skill: _answer = "parry"
				elif r < 0.42 + 0.33 * skill: _answer = "guard"
				elif r < 0.60 + 0.30 * skill: _answer = "dodge"
				else: _answer = "none"
			match _answer:
				"guard": _guard_t = 0.25
				"parry":
					if th < 0.10: _guard_t = 0.16; _answer = "done"
				"dodge_p":
					if th < 0.16: f.press("dodge"); _answer = "done"; out.mv = side * _strafe
				"dodge": f.press("dodge"); _answer = "done"; out.mv = (side * (_strafe if _strafe != 0 else 1.0) - to * 0.3).normalized()
		if _guard_t > 0.0: out.guard = true; return out
		# trade blows: answer straight out of a block, parry or clash
		if f.st == Fighter.S.REACT and (f.react.begins_with("parry") or f.react.begins_with("blockstun") or f.react == "clash"):
			if f._buf == "" and f.t > 0.08 and dist < 3.2 and foe.attack_type() != "crimson" and randf() < dt * (3.0 + 9.0 * skill): _combo = randi_range(1, 3); f.press("light" if randf() < 0.75 else "heavy")
			return out
		if f.st == Fighter.S.JUMP:
			if f.vy < 1.5 and f._buf == "" and dist < 3.4: f.press("light" if randf() < 0.5 else "heavy")
			out.mv = to; return out
		# --- offence
		if f.st == Fighter.S.ATTACK:
			if f.t > f.mv.cancel - 0.12 and _combo > 0 and dist < 3.4 and f._buf == "":
				_combo -= 1
				f.press("heavy" if _combo == 0 and randf() < 0.55 else "light")
			return out
		if f.st == Fighter.S.VEIL or (foe.st == Fighter.S.REACT and foe.react in ["veiled", "recoil"] and dist < 3.0):
			if f._buf == "" and f.st != Fighter.S.REACT: _combo = randi_range(2, 4); f.press("light")
			return out
		if foe.st == Fighter.S.REACT and foe.react == "broken":
			if dist < 3.0: f.press("heavy")
			else: out.mv = to; out.sprint = true
			return out
		if not f.can_act(): return out
		if _plan_t <= 0.0:
			_plan_t = randf_range(0.25, 1.0) * lerpf(1.6, 0.6, skill); var r := randf()
			if f.essence >= 100.0 and dist < 5.0 and randf() < 0.2 + 0.5 * skill: f.press("surge"); _plan = "rush"; return out
			if foe.st == Fighter.S.REACT and foe.react == "knock": _plan = "wait"
			elif dist > 5.5 and f.edge_cd <= 0.0 and r < 0.35: _plan = "edge"
			elif f.qi > 62.0 and r < 0.22 + 0.10 * skill: _plan = "azure" if randf() < 0.55 else "crimson"
			elif r < 0.62 + 0.18 * skill: _plan = "rush"
			elif r < 0.87 and dist > 2.0 and dist < 6.0: _plan = "leap"
			elif r < 0.95: _plan = "circle"
			else: _plan = "retreat"
		match _plan:
			"rush":
				if dist < 3.1: _combo = randi_range(0, f.d.light.size() - 1) if randf() < 0.85 else 0; f.press("light" if randf() < 0.75 else "heavy"); _plan = "circle"; _plan_t = randf_range(0.5, 1.4) * lerpf(1.4, 0.6, skill)
				else: out.mv = (to + side * _strafe * 0.25).normalized(); out.sprint = dist > 6.0; _plan_t = maxf(_plan_t, 0.1)
			"azure", "crimson":
				if dist < 6.0: f.press(_plan); _plan = "circle"; _plan_t = 0.8
				else: out.mv = to; _plan_t = maxf(_plan_t, 0.1)
			"edge": f.press("edge"); _plan = "circle"; _plan_t = 0.7
			"leap": f.press("jump"); out.mv = to; _plan = "rush"; _plan_t = 0.9
			"circle": out.mv = side * _strafe * 0.8 + to * clampf(dist - 3.6, -1, 1) * 0.6
			"retreat": out.mv = (-to + side * _strafe * 0.5).normalized() if dist < 6.0 else side * _strafe
			"wait": out.mv = -to * 0.5 if dist < 3.0 else side * _strafe * 0.5
		return out

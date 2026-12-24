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
				if act == "lock": f.toggle_lock()
				elif act == "next":
					if game.teams: game.siege.cycle(1)
				else: f.press(act)
			_was[b] = on
		var cb: Basis = game.cam.global_transform.basis
		var fw := -cb.z; fw.y = 0; fw = fw.normalized(); var rt := cb.x; rt.y = 0; rt = rt.normalized()
		return {mv = (rt * v.x - fw * v.y).limit_length(1.0), guard = guard, sprint = sprint, heavy = Binds.held("heavy", pad, kb), jump = Binds.held("jump", pad, kb)}

class Cpu extends Brain:
	## skill 0..1
	var skill := 0.5
	var passive := false
	var block := false             ## training: stand there and hold guard
	var _pn := 0
	var _eta := 99.0               ## when it expects the blow to land
	var _fooled := false
	var _delay := 0.0
	var _seen := -1.0
	var _plan := ""
	var _plan_t := 0.0
	var _guard_t := 0.0
	var _answer := ""
	var _strafe := 1.0
	var _strafe_t := 0.0
	var _roll_at := 9.0
	var _combo := 0
	var _hv := false               ## this combo is a string of heavies
	var _last := ""
	var _float := 0.0              ## how much longer to stay in the air
	## 0..0.5: how much the opponent just sits there and defends. The CPU answers that with more grabs and held-back heavies.
	func _turtling(foe: Fighter) -> float:
		var d: float = foe.stats.parries + foe.stats.blocks; return clampf((d / (d + foe.stats.hits + 4.0) - 0.25) * 1.6, 0.0, 0.5)
	func _hit(f: Fighter, heavy: bool) -> void:
		_delay = randf_range(0.18, 0.55) if randf() < 0.15 + 0.30 * skill + _turtling(f.foe) else 0.0
		f.press("heavy" if heavy else "light")
	func think(f: Fighter, dt: float) -> Dictionary:
		var foe := f.foe
		var out := {mv = Vector3.ZERO, guard = false, sprint = false}
		out.heavy = f.st == Fighter.S.ATTACK and f._held_t < _delay
		if passive: out.guard = block; return out
		if f.stats.parries != _pn: _pn = f.stats.parries; _guard_t = 0.0 # let go, ready to press again
		var to := f.to_foe(); var dist := f.dist(); var side := Vector3(to.z, 0, -to.x)
		var rng: float = f.d.get("range", 3.1); var er: Array = f.d.get("edge_range", [5.5, 99.0])
		_guard_t -= dt; _plan_t -= dt; _strafe_t -= dt
		if f.st == Fighter.S.EXEC: # carry a throw on
			if f.mv.has("follow") and f._buf == "" and f.t > f.mv.follow[0] + 0.1 and randf() < dt * (4.0 + 8.0 * skill): f.press("light" if randf() < 0.5 else "heavy")
			return out
		if f.st == Fighter.S.REACT and f.react == "knock" and f.t < 1.0: # on the ground: roll away or wait to get up
			if f.t < 0.3: _roll_at = randf_range(0.5, 0.8) if randf() < 0.25 + 0.35 * skill else 9.0
			elif f.t > _roll_at: _roll_at = 9.0; out.mv = side * (_strafe if _strafe != 0.0 else 1.0); f.press("dodge")
			return out
		if _strafe_t <= 0.0: _strafe_t = randf_range(0.7, 2.0); _strafe = [-1.0, 1.0, 0.0].pick_random()
		# --- defence: notice an attack after a reaction delay, decide once per attack
		var key := foe.move + str(foe.seq) + "/" + str(foe.stats.hits + f.stats.blocks + f.stats.parries) if foe.st == Fighter.S.ATTACK else ""
		if key != _last: _last = key; _seen = 0.0; _answer = ""
		if foe.st == Fighter.S.ATTACK:
			_seen += dt
			var th := foe.threat()
			_eta = _eta - dt if foe.holding else minf(_eta, th)
			var due := _eta if _fooled else th # a held-back heavy can bait an early answer
			if _seen > lerpf(0.26, 0.07, skill) and _answer == "" and th < 90.0 and dist < foe.threat_reach() + 0.8:
				var r := randf(); var ty := foe.attack_type(); _eta = th; _fooled = randf() > 0.15 + 0.7 * skill
				if f.essence >= Fighter.SURGE_COST and not ty in ["crimson", "surge"] and th > 0.12 and dist < 3.8 and randf() < 0.05 + 0.13 * skill + (0.15 * skill if ty == "azure" else 0.0): f.press("surge"); _answer = "done" # breaks through the attack
				elif foe.mv.has("grab"):
					_answer = "strike" if r < 0.05 + 0.25 * skill else ("dodge" if r < 0.15 + 0.50 * skill else "none")
				elif f.d.moves.edge.has("double") and f.edge_cd <= 0.0 and f.can_act() and th > 0.10 and r < 0.22 + 0.25 * skill: f.press("edge"); _answer = "done" # let them hit paper
				elif ty in ["crimson", "surge"]: _answer = "dodge_p" if r < 0.15 + 0.6 * skill else ("dodge" if r < 0.75 else "none")
				elif ty == "azure": _answer = "parry" if r < 0.10 + 0.55 * skill else ("dodge_p" if r < 0.35 + 0.5 * skill else "guard")
				elif r < 0.06 + 0.30 * skill: _answer = "parry"
				elif r < 0.42 + 0.33 * skill: _answer = "guard"
				elif r < 0.60 + 0.30 * skill: _answer = "dodge"
				else: _answer = "none"
				if f.st == Fighter.S.REACT and Fighter.BREAK_FROM.has(f.react) and randf() > 0.08 + 0.34 * skill: _answer = "none" # caught in a combo: reacting is harder
			match _answer:
				"guard": _guard_t = 0.25
				"parry":
					if due < 0.10: _guard_t = 0.16; _answer = "done"
				"dodge_p":
					if due < 0.16: f.press("dodge"); _answer = "done"; out.mv = side * _strafe
				"strike": f.press("light"); _answer = "done"
				"dodge": f.press("dodge"); _answer = "done"; out.mv = (side * (_strafe if _strafe != 0 else 1.0) - to * 0.3).normalized()
		if f.game.field.danger(f) < 0.14 and f.can_act() and randf() < dt * (4.0 + 30.0 * skill): f.press("dodge"); out.mv = side * (_strafe if _strafe != 0.0 else 1.0); return out # the ground is about to open
		if _guard_t > 0.0: out.guard = true; return out
		# trade blows: answer straight out of a block, parry or clash
		if f.st == Fighter.S.REACT and (f.react.begins_with("parry") or f.react.begins_with("blockstun") or f.react == "clash"):
			if f._buf == "" and f.t > 0.08 and dist < rng + 0.1 and not foe.attack_type() in ["crimson", "surge"] and randf() < dt * (3.0 + 9.0 * skill): _combo = randi_range(1, 3); f.press("light" if randf() < 0.75 else "heavy")
			return out
		if f.st == Fighter.S.JUMP:
			if f.vy < 1.5 and f._buf == "" and dist < 3.4 and not (f.d.has("glide") and _float > 0.0 and dist > 1.6): f.press("light" if randf() < 0.5 else "heavy")
			out.mv = to
			if f.d.has("glide"): # stays up while it is safe, comes down where it hurts
				out.jump = _float > 0.0 and dist > 1.6; _float -= dt
				if f._air_turn and f.t > 0.2 and f.vy < 0.5 and randf() < dt * 2.5: f.press("jump"); out.mv = (side * (_strafe if _strafe != 0.0 else 1.0) + to * 0.4).normalized()
			return out
		# --- offence
		if f.st == Fighter.S.ATTACK:
			if f.t > f.mv.cancel - 0.12 and _combo > 0 and dist < rng + 0.3 and f._buf == "":
				_combo -= 1
				if f.swap_cd <= 0.0 and randf() < (0.20 if f.qi > f.d.qi * 0.5 else 0.55): _combo = maxi(_combo, 1); f.press("swap"); return out
				if foe.guarding and dist < 2.3 and randf() < 0.12 + 0.22 * skill: _combo = 0; f.press("execute")
				else: _hit(f, (_hv and f.qi > 24.0) or (_combo == 0 and randf() < 0.55))
			return out
		if f.st == Fighter.S.VEIL or (foe.st == Fighter.S.REACT and foe.react in ["veiled", "recoil"] and dist < 3.0):
			if f._buf == "" and f.st != Fighter.S.REACT: _combo = randi_range(2, 4); f.press("light")
			return out
		if foe.st == Fighter.S.REACT and foe.react == "broken":
			if dist < 3.0: f.press("heavy")
			else: out.mv = to; out.sprint = true
			return out
		if not f.can_act():
			if f.st == Fighter.S.REACT and (f.react == "knock" or f.rolling()): out.mv = -to
			return out
		if _plan_t <= 0.0:
			_plan_t = randf_range(0.25, 1.0) * lerpf(1.6, 0.6, skill); var r := randf()
			if f.essence >= Fighter.SURGE_COST and dist < 4.6 and randf() < (0.06 + 0.12 * skill) * (2.2 if foe.st == Fighter.S.GUARD else 1.0) * (f.essence / Fighter.SURGE_COST): f.press("surge"); _plan = "circle"; return out
			if f.swap_cd <= 0.0 and randf() < 0.05: f.press("swap")
			if foe.st == Fighter.S.REACT and foe.react == "knock": _plan = "wait"
			elif dist < 5.0 and randf() < (0.30 + 0.35 * skill if foe.st == Fighter.S.GUARD else 0.07 + (0.4 + skill) * _turtling(foe)): _plan = "grab"
			elif f.edge_cd <= 0.0 and f.game.field.covers(f, foe.position) > 0 and randf() < 0.45 + 0.45 * skill: _plan = "edge"
			elif dist > er[0] and dist < er[1] and f.edge_cd <= 0.0 and r < 0.35 and not (f.power >= 1.0 and f.d.get("power", "") == "drink"): _plan = "edge"
			elif f.qi > 62.0 and r < 0.22 + 0.10 * skill: _plan = "azure" if randf() < 0.55 else "crimson"
			elif r < 0.62 + 0.18 * skill: _plan = "rush"
			elif r < 0.87 and dist > 2.0 and dist < 6.0: _plan = "leap"
			elif r < 0.95: _plan = "circle"
			else: _plan = "retreat"
			if f.rig.chain and dist < 1.9 and _plan in ["rush", "circle"] and randf() < 0.45: _plan = "retreat" # needs room to swing
			if f.power >= 100.0 and f.d.get("power", "") == "heat" and _plan in ["circle", "retreat", "leap"]: _plan = "burst"
		match _plan:
			"rush":
				if dist < rng: _combo = randi_range(0, f.d.light.size() - 1) if randf() < 0.85 else 0; _hv = randf() > 0.70; _hit(f, _hv); _plan = "circle"; _plan_t = randf_range(0.5, 1.4) * lerpf(1.4, 0.6, skill)
				else: out.mv = (to + side * _strafe * 0.25).normalized(); out.sprint = dist > 6.0; _plan_t = maxf(_plan_t, 0.1)
			"burst":
				if dist < rng: f.press("heavy"); _plan = "circle"; _plan_t = 0.7
				else: out.mv = to; _plan_t = maxf(_plan_t, 0.1)
			"grab":
				if dist < 2.3: f.press("execute"); _plan = "circle"; _plan_t = 0.6
				else: out.mv = to; _plan_t = maxf(_plan_t, 0.1)
			"azure", "crimson":
				if dist < 6.0: f.press(_plan); _plan = "circle"; _plan_t = 0.8
				else: out.mv = to; _plan_t = maxf(_plan_t, 0.1)
			"edge": f.press("edge"); _plan = "circle"; _plan_t = 0.7
			"leap": f.press("jump"); out.mv = to; _plan = "rush"; _plan_t = 0.9; _float = randf_range(0.1, 0.9)
			"circle": out.mv = side * _strafe * 0.8 + to * clampf(dist - rng - 0.5, -1, 1) * 0.6
			"retreat": out.mv = (-to + side * _strafe * 0.5).normalized() if dist < 6.0 else side * _strafe
			"wait":
				if foe.st != Fighter.S.REACT or foe.t > 1.0: _plan_t = 0.0 # they are getting up
				out.mv = -to * 0.5 if dist < 3.0 else side * _strafe * 0.5
		return out

## A CPU fighter in a siege: goes where the fight is won, and fights as in a duel once someone is close
class Sieger extends Cpu:
	var siege: Siege
	var _pick_t := 0.0
	var _tap := 0.0
	func think(f: Fighter, dt: float) -> Dictionary:
		var out := {mv = Vector3.ZERO, guard = false, sprint = false}
		if f.game.phase != "fight": return out
		_pick_t -= dt; _tap -= dt
		if not f.tied():
			var m := siege.menace(f)
			if m != null and m != f.foe and f.foe.threat() > 0.8 and f.st != Fighter.S.ATTACK: f.foe = m; _pick_t = 1.0
			elif _pick_t <= 0.0 or not siege.up(f.foe): _pick_t = randf_range(0.5, 0.9); if f.st != Fighter.S.ATTACK: f.foe = siege.choose(f)
		var duty := siege.duty(f); var post: Vector3 = duty[0]; var at := f.position; var foe := f.foe; var d := f.dist()
		var seen: bool = siege.up(foe) and siege.room(foe.position) == siege.room(at)
		var fight: bool = seen and (d < 4.0 or (d < 8.5 and Field._flat(foe.position, post) < duty[1]) or (d < 6.5 and foe.foe == f and foe.threat() < 1.0))
		if f.tied() or f.st == Fighter.S.REACT or f.st == Fighter.S.JUMP or (fight and not (siege.stage == 0 and siege.attacks(f) and _at_gate(f, d))):
			if not f.locked: f.locked = true
			if fight and not siege.may_press(f): _combo = 0; _plan = "circle"; _plan_t = maxf(_plan_t, 0.3)
			var o := super.think(f, dt)
			if o.mv.length() > 0.2 and not f.st in [Fighter.S.ATTACK, Fighter.S.EXEC]: # not into a wall, and not away from the post for long
				var pull := (post - at) * Vector3(1, 0, 1); var far: float = pull.length() - duty[1] - 1.5
				if far > 0.0 and not foe.foe == f: o.mv = (o.mv + pull.normalized() * minf(far, 1.5)).limit_length(1.0)
				if not siege.inside(at + o.mv * 0.6): _strafe = -_strafe if _strafe != 0.0 else 1.0
			return o
		f.locked = false; _combo = 0
		if siege.stage == 0 and siege.attacks(f) and Field._flat(at, post) < 0.9: # hew at the gate
			out.mv = Vector3(0, 0, -1)
			if _tap <= 0.0 and f._buf == "" and (f.can_act() or (f.st == Fighter.S.ATTACK and f.t > f.mv.cancel - 0.12)): _tap = 0.1; f.press("light" if randf() < 0.8 or f.qi < 40.0 else "heavy")
			return out
		if f.st == Fighter.S.ATTACK: return out
		var goal := foe.position if seen and siege.stage == 2 else post
		var far2 := Field._flat(at, goal)
		if far2 > 0.7: out.mv = siege.way(at, goal, siege.flanks(f)) * clampf(far2, 0.4, 1.0); out.sprint = far2 > 3.5
		elif siege.up(foe): f.locked = true # wait, facing where they will come from
		return out
	## At the gate already and nobody is bothering: keep at it
	func _at_gate(f: Fighter, d: float) -> bool: return Field._flat(f.position, Vector3(f.position.x, 0, 17.5)) < 1.2 and absf(f.position.x) < 2.6 and d > 3.6 and f.foe.foe != f

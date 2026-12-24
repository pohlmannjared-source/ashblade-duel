class_name Siege extends Node
## Two against two or three against three for the Ashen Fortress. One side attacks: break the gate, take the courtyard, beat the defenders in the keep.
## Then the sides change. Whoever got further wins, or whoever was faster if both took it.
## Online every PC runs this, but only the host (boss) decides: whatever changes goes through _act, which tells the others.
## The fortress runs along Z: the attackers come from +Z. Walls are simply the edges of the areas below (see tools/fortress.py).
const FIELD := [-9.0, 9.0, 16.75, 37.0]
const PASSAGE := [-2.1, 2.1, 11.0, 17.6]
const YARD := [-11.3, 11.9, -11.0, 11.6]
const DOORWAY := [-1.95, 1.95, -17.4, -10.4]
const HALL := [-7.9, 7.9, -33.0, -16.6]
const POSTS := [Vector3(4.9, 1.78, 16.0), Vector3(-4.9, 1.78, 16.0), Vector3(8.7, 0.45, 21.5), Vector3(-8.7, 0.45, 21.5), Vector3(8.7, 0.45, 29), Vector3(-8.7, 0.45, 29), Vector3(-8.6, 0.95, 33.9), Vector3(8.7, 0.95, 35.3), Vector3(11.5, 0.8, 7.9), Vector3(-11.5, 0.8, 7.7), Vector3(11.5, 0.8, -6.6), Vector3(7.2, 0.42, -22.5), Vector3(-7.2, 0.42, -22.5), Vector3(7.2, 0.42, -27.5), Vector3(-7.2, 0.42, -27.5), Vector3(10.4, 0.95, 9.9), Vector3(-10.4, 0.95, 9.9), Vector3(10.4, 0.95, -9.3), Vector3(-10.4, 0.95, -9.3), Vector3(5.4, 0.62, -20), Vector3(-5.4, 0.62, -20), Vector3(5.4, 0.62, -25), Vector3(-5.4, 0.62, -25), Vector3(5.4, 0.62, -30), Vector3(-5.4, 0.62, -30)] ## x, radius, z
# Three against three: once the gate falls there is a second way in, round the west side and through the breach, and two rings to take
const FLANK := [[-19.3, -8.6, 17.0, 20.9], [-19.3, -15.1, -4.4, 20.9], [-16.0, -10.9, -2.3, 2.3]]
const POSTS3 := [Vector3(-19.7, 0.45, 7.0), Vector3(-19.7, 0.45, -4.6)]
const POINTS := {2: [[Vector3.ZERO, 4.5]], 3: [[Vector3(-6.4, 0, 0), 3.4], [Vector3(6.4, 0, 0), 3.4]]} ## where to stand in the courtyard, and how wide
const GATE_Z := 16.3
const GATE_HP := {2: 1600.0, 3: 1850.0}
const TAKE := {2: 12.0, 3: 10.0} ## seconds for one attacker to take a ring
const LIMIT := [120.0, 110.0, 100.0]
const BACK := [[5.0, 5.0, 6.0], [10.0, 13.0, -1.0]] ## seconds until attackers and defenders come back. Nobody comes back to the keep.
const NAMES := ["BREAK THE GATE", "TAKE THE COURTYARD", "STORM THE KEEP"]
const HOLDS := ["HOLD THE GATE", "HOLD THE COURTYARD", "LAST STAND"]
const RED := Color(1.0, 0.36, 0.22)
const GOLD := Color(1.0, 0.82, 0.45)

var game: Node
var half := 0                    ## the team that attacks. Offline the player is in team 0
var per := 2                     ## fighters on each side
var posts := POSTS
var stage := 0
var gate := 1600.0
var taken := [0.0, 0.0]          ## each ring in the courtyard, 0..1
var contested := [false, false]
var clock := 0.0                 ## time left in this stage
var used := 0.0                  ## time spent on this attack
var score := [-1.0, -1.0]        ## how far each team got as the attackers, 0..3
var took := [0.0, 0.0]
var won := -1                    ## the winning team, 2 = a draw
var back := {}                   ## who is down -> seconds until they return
var auto := true                 ## lock on by itself when an enemy comes close, until the player lets go
var _hot := {}                   ## who attacked last, and when
var _now := 0.0
var _hinge := [null, null]
var _door := 0.0
var _gate_hit := -9.0
var _rings: Array[MeshInstance3D] = []
var _part := {}                  ## the pieces of the map that only one layout has
var _sink := 0.0
var _flick := 0.0
var _creak := 0

func attackers() -> int: return half
func attacks(f: Fighter) -> bool: return f.team == half
func up(f: Fighter) -> bool: return f.st != Fighter.S.DEAD and not back.has(f) and f.visible
func side(team: int) -> Array: return game.fighters.filter(func(f): return f.team == team)
func friends() -> Array: return side(game.f1.team).filter(func(f): return f != game.f1)
func points() -> Array: return POINTS[per]
func held() -> float: return taken[0] if per == 2 else (taken[0] + taken[1]) * 0.5
func gate_full() -> float: return GATE_HP[per]
func boss() -> bool: return not game.net.on or game.net.host
func _act(what: String, args: Array) -> void:
	if game.net.on: game.net.crew.tell(["do", game.net.crew.key, what, args])
	var r: Variant = Net.rec; Net.rec = null; callv(what, args); Net.rec = r # the others do the same, so nothing of it is recorded

# --- where people can go
func _open() -> Array:
	if stage == 0: return [FIELD]
	var a := [YARD, PASSAGE, FIELD]
	if per == 3: a += FLANK
	return a if stage == 1 else [HALL, DOORWAY] + a
static func _in(a: Array, p: Vector3, m := 0.0) -> bool: return p.x >= a[0] - m and p.x <= a[1] + m and p.z >= a[2] - m and p.z <= a[3] + m
func inside(p: Vector3, m := 0.0) -> bool:
	for a: Array in _open(): if _in(a, p, m): return true
	return false
func clamp_pos(p: Vector3) -> Vector3:
	p.y = 0.0
	for q: Vector3 in posts:
		var d := Vector2(p.x - q.x, p.z - q.z); var r := q.y + 0.25
		if d.length() < r: d = (d.normalized() if d.length() > 0.01 else Vector2.RIGHT) * r; p.x = q.x + d.x; p.z = q.z + d.y
	if inside(p): return p
	var best := p; var near := 1e9
	for a: Array in _open():
		var c := Vector3(clampf(p.x, a[0], a[1]), 0, clampf(p.z, a[2], a[3])); var l := c.distance_squared_to(p)
		if l < near: near = l; best = c
	return best
func solid(p: Vector3) -> bool: return posts.any(func(q): return Vector2(p.x - q.x, p.z - q.z).length() < q.y)
## The camera stays on the near side of walls: as far from a towards b as it can go
func cam_fit(a: Vector3, b: Vector3) -> Vector3:
	var out := a
	for i in 14:
		var p := a.lerp(b, (i + 1) / 14.0)
		if not inside(p, 0.25) or posts.any(func(q): return Vector2(p.x - q.x, p.z - q.z).length() < (q.y + 0.25 if q.y > 1.2 else q.y * 0.6 + 0.3)): break
		out = p
	return out
func room(p: Vector3) -> int: return 3 if (p.x < -9.6 and p.z > 14.1) or p.x < -12.2 else 0 if p.z > 14.1 else (1 if p.z > -14.0 else 2)
## The way round the west side: along the wall, through the gap, in at the breach
static func _leg(p: Vector3) -> int: return 0 if p.z > 16.9 and p.x > -16.6 else (2 if absf(p.z) < 2.3 and p.x > -16.6 else 1)
func _round(from: Vector3, to: Vector3) -> Vector3:
	var a := _leg(from); var b := _leg(to) if room(to) == 3 else (0 if to.z > 14.1 else 2)
	if a == b: return to
	if b > a: return Vector3(-17.2, 0, 18.6) if a == 0 else (Vector3(-17.2, 0, 0) if from.z > 1.0 else Vector3(-9.8, 0, 0))
	return Vector3(-17.2, 0, 0) if a == 2 else (Vector3(-17.2, 0, 18.6) if from.z < 18.0 else Vector3(-8.0, 0, 19.0))
## Which way to walk to get there, through the gate and the keep's door, or round the side
func way(from: Vector3, to: Vector3, side_way := false) -> Vector3:
	if per == 3 and stage > 0:
		var r := room(from)
		if r == 3: to = _round(from, to)
		elif side_way and r == 0 and from.z > 17.2: to = Vector3(-10.2, 0, 19.0)
		elif room(to) == 3: to = Vector3(-10.2, 0, 19.0) if r == 0 else (Vector3(-12.6, 0, 0) if r == 1 else Vector3(-10.0, 0, 0))
		if r == 3: return _steer(from, to)
	for w: Array in ([[14.1, 3.6], [-14.0, 3.6]] if from.z > to.z else [[-14.0, 3.6], [14.1, 3.6]]):
		var z: float = w[0]; var in_it: bool = absf(from.z - z) < w[1] and absf(from.x) < 2.2
		if (from.z - z) * (to.z - z) > 0.0 and not in_it: continue
		if in_it and absf(to.z - z) < w[1]: continue
		if in_it and (from.z - z) * (to.z - z) > 0.0 and absf(from.z - z) > 2.6: continue # already through
		var s := signf(to.z - from.z)
		if absf(from.x) > 1.3 and not in_it: to = Vector3(0, 0, z - s * 4.6)
		else: to = Vector3(0, 0, z + s * 4.4)
		break
	return _steer(from, to)
func _steer(from: Vector3, to: Vector3) -> Vector3:
	var d := to - from; d.y = 0.0
	for q: Vector3 in posts: # around the pillars
		var o := Vector3(q.x - from.x, 0, q.z - from.z)
		if o.length() < q.y + 1.1 and o.dot(d) > 0.0 and d.length() > o.length(): var side_ := Vector3(o.z, 0, -o.x).normalized(); return (side_ * (1.0 if side_.dot(d) >= 0.0 else -1.0) + d.normalized() * 0.2).normalized()
	return d.normalized() if d.length() > 0.05 else Vector3.ZERO

# --- the match
## who: indexes into the roster, one team and then the other. me: which of them is the player here. owners: online, whose PC runs each of them
func begin(who: Array, me: int, owners: Array) -> void:
	per = who.size() / 2; posts = POSTS + POSTS3 if per == 3 else POSTS
	won = -1; score = [-1.0, -1.0]; took = [0.0, 0.0]; game.fighters.clear()
	for i in who.size():
		var f: Fighter = game._actor(i, who[i]); f.team = 0 if i < per else 1; f.wins = 0; f.nid = i; f.life = 0; f.link_reset(); f.brain = Brain.new(); game.fighters.append(f)
		f.owner_id = owners[i] if owners.size() else 1; f.puppet = game.net.on and f.owner_id != game.net.my_id()
		Mats.apply(f.rig, f.d.model, who.find(who[i]) < i)
		if not f.puppet and (i != me or (game._dev in ["--siege", "--bench", "--shots"] and not game.net.on)): cpu(f)
	for f: Fighter in game.fighters: f.foe = side(1 - f.team)[0]
	game.f1 = game.fighters[me]; game.f2 = game.f1.foe; _gates()
	if game.net.on: half = 0; stage = 0; back.clear(); gate = gate_full(); game.phase = "wait"; for f: Fighter in game.fighters: _place(f)
	else: start_half(0)
func cpu(f: Fighter) -> void: var c := Brain.Sieger.new(); c.siege = self; c.skill = [0.15, 0.5, 0.92][game.diff]; f.brain = c
func start_half(h: int) -> void: _act("_half", [h])
func _half(h: int) -> void:
	half = h; stage = 0; gate = gate_full(); taken = [0.0, 0.0]; used = 0.0; clock = LIMIT[0]; back.clear(); _hot.clear(); contested = [false, false]; auto = true; _door = 0.0
	for p in game._proj: p.n.queue_free()
	game._proj.clear(); game.field.clear()
	for f: Fighter in game.fighters: _place(f); f.scene_anim("intro")
	for f: Fighter in game.fighters: f.foe = nearest(f)
	game.phase = "intro"; game._pt = 0.0; game._winner = null; game.hud.show_fight = true; game._cam_yaw = PI if attacks(game.f1) else 0.0; game._cam_pitch = 0.14
	game._cam_pos = game.f1.position + Vector3(1.6, 1.4, 3.4 if attacks(game.f1) else -3.4); game.sfx.play("gong", game.f1.position)
	game.hud.banner("ATTACK" if attacks(game.f1) else "DEFEND", GOLD, 1.5)
func _place(f: Fighter) -> void:
	var k: int = side(f.team).find(f); var s: float = [-1.0, 1.0, 0.0][k]; var m := 1.4 if k == 2 else 0.0; var p: Vector3 # the third stands between the two, a step apart
	if attacks(f): p = Vector3(1.3 * s, 0, [34.0, 21.0, 8.5][stage] + m)
	else: p = [Vector3(1.6 * s, 0, 19.2 + m) if game.phase != "fight" else Vector3(7.4 * s if k < 2 else 7.6, 0, 17.3 + m), Vector3(1.5 * s, 0, -9.6 + m), Vector3(2.0 * s, 0, -30.5 + m)][stage]
	f.life = (f.life + 1) % 256
	f.visible = true; f.reset(p, PI if attacks(f) else 0.0); f.locked = f != game.f1; f.lock_t = 9.0; f.invuln = 1.4
	for e: Fighter in game.fighters: if e.team != f.team and not e.tied() and not up(e.foe) and not e.locked: e.foe = f
func fallen(att: Fighter, f: Fighter) -> void:
	if game.phase != "fight" or f.puppet: return # its own PC says so
	if boss(): _down(att, f)
	else: game.net.crew.to_host(["fell", game.net.crew.key, f.nid, att.nid])
func _down(att: Fighter, f: Fighter) -> void:
	if back.has(f): return
	var b: float = BACK[0 if attacks(f) else 1][stage]
	for o in back: if o.team == f.team and back[o] > 2.5 and b > 0.0: b = back[o] # whoever is down returns together
	_act("_fell", [f.nid, att.nid, b if b > 0.0 else 999.0])
func _fell(i: int, j: int, b: float) -> void:
	var f: Fighter = game.fighters[i]; var att: Fighter = game.fighters[j]
	back[f] = b; f.hp = 0.0; f.hp_lag = 0.0; att.wins += 1
	if f.puppet and f.st != Fighter.S.DEAD: f.react = "death"; f._enter(Fighter.S.DEAD, 0.06)
	if f == game.f1: game.hud.banner("SLAIN", Color(0.85, 0.12, 0.1), 1.6); game.slowmo(0.3, 0.7)
	elif att == game.f1: game.hud.banner("%s  FALLS" % f.d.name, GOLD, 1.2); game.slowmo(0.35, 0.45); game.shake(0.3)
	elif f.team == game.f1.team: game.hud.banner("YOUR ALLY FALLS" if per == 2 else "%s  FALLS" % f.d.name, RED, 1.0)
func _return(f: Fighter) -> void: _act("_come_back", [f.nid])
func _come_back(i: int) -> void:
	var f: Fighter = game.fighters[i]; back.erase(f); _place(f); f.foe = nearest(f); game.fx.dust(f.position + Vector3(0, 0.1, 0), 0.6); game.fx.flash(f.position + Vector3(0, 1.1, 0), 1.6, f.tint); game.sfx.play("veil", f.position, 0.9)
	if f == game.f1: auto = true; game._cam_yaw = f.yaw

func step(dt: float) -> void:
	_now += dt; _flick = maxf(0.0, _flick - dt); _swing(dt)
	for f in back.keys():
		var gone: float = f.t
		if f.visible and gone > 2.6: f.visible = false; f.clear_ghosts(); game.fx.ink(f.position + Vector3(0, 0.3, 0), Vector3.UP, 0.7, Color(0.03, 0.03, 0.04))
	match game.phase:
		"intro":
			if game._pt > 1.55:
				game.phase = "fight"; game.hud.banner(NAMES[0] if attacks(game.f1) else HOLDS[0], GOLD, 1.8)
				for f: Fighter in game.fighters: f._to_move()
		"fight": _fight(dt)
		"turn": if game._pt > 4.6 and boss(): start_half(1)
		"end":
			if game._pt > 6.0 and game.net.on: if boss(): game.net.crew.back_to_lobby()
			elif game._pt > 6.0 and game._dev == "": var m: String = game.mode; game.quit_to_menu(); game._menu.open_select(m)
func _fight(dt: float) -> void:
	for f: Fighter in game.fighters: if f.st == Fighter.S.ATTACK: _hot[f] = _now
	for f in back.keys():
		if back[f] < 900.0:
			back[f] = maxf(back[f] - dt, 0.0)
			if back[f] <= 0.0 and boss(): _return(f)
	_aim_player(); clock -= dt; used += dt; _ring_show()
	if not boss(): return
	match stage:
		0: if gate <= 0.0: _advance()
		1:
			for i in points().size():
				if taken[i] >= 1.0: contested[i] = false; continue # taken for good
				var a := _on(half, i); var b := _on(1 - half, i); contested[i] = a > 0 and b > 0
				if a > 0 and b == 0: taken[i] = minf(1.0, taken[i] + dt / TAKE[per] * [0.0, 1.0, 1.4, 1.6][a])
				elif a == 0: taken[i] = maxf(0.0, taken[i] - dt / TAKE[per] * (0.5 if b > 0 else 0.15))
			if held() >= 1.0: _advance()
		2: if side(1 - half).all(func(f): return not up(f)): _advance()
	if clock <= 0.0 and game.phase == "fight" and not (stage == 1 and contested.has(true) and clock > -12.0): _over() # a fight for the ground is seen out
func _on(team: int, i: int) -> int:
	var n := 0; var q: Array = points()[i]
	for f: Fighter in side(team): if up(f) and Field._flat(f.position, q[0]) < q[1]: n += 1
	return n
func progress() -> float:
	match stage:
		0: return clampf(1.0 - gate / gate_full(), 0.0, 1.0)
		1: return 1.0 + held()
		2:
			var s := 0.0
			for f: Fighter in side(1 - half): s += clampf(f.hp / f.d.hp, 0.0, 1.0) if up(f) else 0.0
			return 3.0 - s / per
	return 3.0
func _advance() -> void:
	if stage == 2: _over(true); return
	_act("_next", [stage + 1])
	if stage == 2:
		for f: Fighter in side(1 - half): if back.has(f): _return(f)
func _next(s: int) -> void:
	stage = s; clock = LIMIT[stage]; game.shake(0.6); game.sfx.play("quake", game.f1.position); game.sfx.play("gong", game.f1.position, 0.8)
	for f: Fighter in side(1 - half):
		if up(f) and not f.puppet: f.hp = minf(f.d.hp, f.hp + f.d.hp * 0.35) # they gather themselves behind the next wall
	if stage == 1 and per == 3: game.fx.dust(Vector3(-9.7, 0.3, 19), 1.6)
	for x in [-1.0, 1.0]: game.fx.dust(Vector3(x, 0.3, GATE_Z if stage == 1 else -12.0), 1.6)
	game.hud.banner(NAMES[stage] if attacks(game.f1) else HOLDS[stage], GOLD if attacks(game.f1) else RED, 2.4)
func _over(all := false) -> void:
	_act("_ends", [all, 3.0 if all else minf(progress(), 2.99), used])
func _ends(all: bool, far: float, time: float) -> void:
	var us: int = game.f1.team; used = time; score[half] = far; took[half] = time; game._pt = 0.0; game.slowmo(0.3, 0.8); game.f1.locked = false
	var t := ["at the gate", "in the courtyard", "in the keep"]; var mine := attacks(game.f1)
	if half == 0:
		game.phase = "turn"; game.hud.banner("THE FORTRESS FALLS" if all else "THE ATTACK ENDS", GOLD if all == mine else RED, 4.2); game.hud.note = "%s   Now you %s." % [("Taken in %s." % clock_text(used)) if all else "Stopped %s." % t[stage], "defend" if mine else "attack"]; return
	game.phase = "end"; var d: float = score[0] - score[1]
	if score[0] >= 3.0 and score[1] >= 3.0: d = took[1] - took[0]
	won = 2 if absf(d) < 0.01 else (0 if d > 0.0 else 1)
	var r := 2 if won == 2 else int(won != us); game.hud.banner(["VICTORY", "DEFEAT", "STALEMATE"][r], [GOLD, RED, Color(0.9, 0.88, 0.8)][r], 6.0); game.hud.note = "You: %s      They: %s" % [told(us), told(1 - us)]; game.sfx.play("gong", game.f1.position)
	for f: Fighter in side(won) if won < 2 else []: if up(f) and f.can_act() and not f.puppet: f.scene_anim("win")
func told(i: int) -> String:
	if score[i] < 0.0: return "-"
	return "fortress taken in %s" % clock_text(took[i]) if score[i] >= 3.0 else ["gate %d%% broken", "courtyard %d%% taken", "keep %d%% beaten"][int(score[i])] % int(fmod(score[i], 1.0) * 100.0)
static func clock_text(s: float) -> String: s = maxf(0.0, s); return "%d:%02d" % [int(s) / 60, int(s) % 60]

# --- the gate
func _piece(id: String) -> Node3D:
	var n: Node3D = load("res://assets/models/%s.glb" % id).instantiate(); game.arena.root_of(Arena.FORTRESS).add_child(n); game.arena.dress(n, Arena.FORTRESS); return n
func _gates() -> void:
	if not _part.has(per): _part[per] = _piece("fort_%d" % per)
	for k in _part: _part[k].visible = k == per
	if per == 3 and not _part[3].has_meta("block"):
		var b := _piece("fort_block"); b.reparent(_part[3], false); b.position = Vector3(-9.7, 0, 16.95); _part[3].set_meta("block", b)
		for z in [7.0, -4.6]: var o := OmniLight3D.new(); o.position = Vector3(-19.2, 1.8, z); o.light_color = Arena.FORT.lamp[0]; o.light_energy = Arena.FORT.lamp[1]; o.omni_range = 9.0; o.omni_attenuation = 1.4; _part[3].add_child(o)
	for i in 2: if i < _rings.size(): _place_ring(i)
	if _hinge[0] != null: return
	var root: Node3D = game.arena.root_of(Arena.FORTRESS)
	for i in 2:
		var n: Node3D = load("res://assets/models/fort_leaf.glb").instantiate(); root.add_child(n); game.arena.dress(n, Arena.FORTRESS); n.position = Vector3(-2.36 if i == 0 else 2.36, 0, 15.9); n.rotation.y = 0.0 if i == 0 else PI; _hinge[i] = n
	for i in 2:
		var n: Node3D = load("res://assets/models/fort_leaf.glb").instantiate(); root.add_child(n); game.arena.dress(n, Arena.FORTRESS); n.position = Vector3(-2.2 if i == 0 else 2.2, 0, -12.1); n.scale = Vector3(0.93, 0.84, 1); n.rotation.y = 0.0 if i == 0 else PI; _hinge.append(n)
	for i in 2:
		var r := MeshInstance3D.new(); var q := QuadMesh.new(); q.orientation = PlaneMesh.FACE_Y; r.mesh = q; r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(r); _rings.append(r)
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/ground_ring.gdshader"); r.material_override = m; _place_ring(i)
func _place_ring(i: int) -> void:
	_rings[i].visible = false
	if i < points().size(): var q: Array = points()[i]; _rings[i].position = q[0] + Vector3(0, 0.05, 0); (_rings[i].mesh as QuadMesh).size = Vector2(q[1], q[1]) * 2.0
func _ring_show() -> void:
	for i in 2:
		_rings[i].visible = stage == 1 and i < points().size(); var m: ShaderMaterial = _rings[i].material_override
		m.set_shader_parameter("fill", taken[i]); m.set_shader_parameter("col", Color(1, 1, 1) if contested[i] else (GOLD if attacks(game.f1) else RED))
func _swing(dt: float) -> void:
	if _hinge[0] == null: return
	if per == 3: _sink = move_toward(_sink, 1.0, dt * 0.9) if stage > 0 else 0.0; var b: Node3D = _part[3].get_meta("block"); b.position.y = -2.6 * _sink * _sink; b.visible = _sink < 1.0
	for i in 4:
		var open: bool = stage > (0 if i < 2 else 1); var n: Node3D = _hinge[i]; var s := 1.0 if i % 2 == 0 else -1.0; var rest := 0.0 if s > 0 else PI
		var k: float = n.get_meta("k", 0.0); k = move_toward(k, 1.0 if open else 0.0, dt * (2.6 if open else 99.0)); n.set_meta("k", k)
		var sh := exp(-(_now - _gate_hit) * 9.0) * 0.035 if i < 2 and not open else 0.0
		n.rotation.y = rest + s * (deg_to_rad(86.0) * (1.0 - pow(1.0 - k, 3.0)) + sh * sin(_now * 60.0)); n.rotation.z = -0.05 * k if i < 2 else 0.0
## A blow of an attacker's move against the closed gate
func strike(f: Fighter) -> void:
	if stage != 0 or not attacks(f) or game.phase != "fight" or f.fwd().z > -0.5 or absf(f.position.x) > 3.0: return
	var r: float = f.mv.get("reach", f.d.get("reach", f.d.blade[1])) + 0.9 * f.rig.s
	if f.position.z - GATE_Z > r: return
	for i in f.mv.hits.size():
		var h: Array = f.mv.hits[i]; var key := "gate%d" % i
		if f.t >= h[0] and f.t <= h[1] + 0.02 and not f.hit_i.has(key): f.hit_i[key] = true; hurt_gate(h[2], Vector3(clampf(f.rig.tip.x, -2.2, 2.2), clampf(f.rig.tip.y, 0.5, 2.6), GATE_Z + 0.1), f); f.gain(3.0)
	if f.mv.has("surge") and f.hit_i.has("surge") and not f.hit_i.has("gs"): f.hit_i["gs"] = true; hurt_gate(f.mv.burst[1] * 1.5, f.rig.chest_w, f)
## Everyone sees a blow on the gate, the PC of whoever struck it reports it, the host counts
func hurt_gate(dmg: float, at: Vector3, f: Fighter) -> void:
	if stage != 0 or gate <= 0.0: return
	if f.puppet: pass
	elif boss(): gate = maxf(0.0, gate - dmg)
	else: game.net.crew.to_host(["gate", game.net.crew.key, dmg])
	_gate_hit = _now; _creak = (_creak + 1) % 3
	game.sfx.play("thud", at, 0.75 + 0.1 * _creak); game.fx.sparks(at, Vector3(0, 0.3, 1), 0.6, Color(1.0, 0.7, 0.35)); game.fx.dust(at, 0.3)
	if f == game.f1: game.shake(0.12)

# --- who fights whom
func flat(a: Fighter, b: Fighter) -> float: return Vector2(a.position.x - b.position.x, a.position.z - b.position.z).length()
func nearest(f: Fighter) -> Fighter:
	var best: Fighter = null; var d := 1e9
	for e: Fighter in game.fighters:
		if e.team == f.team: continue
		var l := flat(f, e) + (0.0 if up(e) else 1000.0)
		if l < d: d = l; best = e
	return best
## A CPU fighter's pick: close by, after them, and not already taken care of by their partner
func choose(f: Fighter) -> Fighter:
	var best := nearest(f); var s := 1e9
	for e: Fighter in game.enemies(f):
		var v := flat(f, e) + (6.0 if room(e.position) != room(f.position) else 0.0) - (1.5 if e.foe == f else 0.0) - (1.5 if e == f.foe else 0.0)
		for o: Fighter in side(f.team): if o != f and up(o) and o.foe == e: v += 3.5
		if stage == 0 and attacks(e) and e.position.z < 19.5: v -= 2.5 # at the gate
		if v < s: s = v; best = e
	return best
## Someone whose blow is about to land on this fighter
func menace(f: Fighter) -> Fighter:
	for e: Fighter in game.enemies(f): if e.foe == f and e.threat() < 0.8 and flat(e, f) < e.threat_reach() + 0.8: return e
	return null
## Only one of a side presses the same enemy at a time. The other keeps moving and waits for an opening.
func may_press(f: Fighter) -> bool:
	for o: Fighter in side(f.team): if o != f and up(o) and o.foe == f.foe and (o.st == Fighter.S.EXEC or _now - _hot.get(o, -9.0) < 0.8) and _hot.get(f, -9.0) < _hot.get(o, -9.0): return false
	return true
## Where a CPU fighter has to be: [place, how far from it they will chase someone]
func duty(f: Fighter) -> Array:
	var k := side(f.team).find(f); var s: float = [-1.0, 1.0, 0.0][k]; var a := attacks(f)
	if per == 3 and stage == 1: return _ring_duty(k, s, a)
	var m := 1.4 if k == 2 else 0.0
	if a: return [[Vector3((1.0 if per == 2 else 1.3) * s, 0, 17.5), 5.0], [Vector3(1.6 * s, 0, 0.6), 7.0], [Vector3(1.5 * s, 0, -27 + m), 60.0]][stage]
	return [[Vector3(1.6 * s, 0, 19.6 + m), 9.5], [Vector3(1.8 * s, 0, -1.0), 9.5], [Vector3(2.0 * s, 0, -29 + m), 9.0]][stage]
## Two rings: two attackers go for the east one through the gate, the third comes in at the breach. One defender keeps each and the last helps where it is needed.
func _ring_duty(k: int, s: float, a: bool) -> Array:
	var i: int = [1, 1, 0][k] if a else [1, 0, 0][k]
	if taken[0] >= 1.0: i = 1
	elif taken[1] >= 1.0: i = 0
	elif not a and k == 2: i = 1 if _on(half, 1) > _on(half, 0) else 0
	var q: Vector3 = points()[i][0]; return [q + (Vector3(1.1 * s, 0, 0.5) if a else Vector3(0.9 * s, 0, -0.8)), 6.0 if a else 7.5]
## The attacker who goes round to the breach
func flanks(f: Fighter) -> bool: return per == 3 and stage == 1 and attacks(f) and side(f.team).find(f) == 2 and taken[0] < 1.0

# --- the player's lock-on
func _to_player(e: Fighter) -> float: # how far from the middle of the view, to the right
	var c: Basis = game.cam.global_transform.basis; var v: Vector3 = e.position - game.cam.global_position; return atan2(v.dot(c.x), v.dot(-c.z))
func _aim_player() -> void:
	var p: Fighter = game.f1
	if not up(p) or p.tied() or p.puppet: return
	if p.locked:
		if up(p.foe) and flat(p, p.foe) < 17.0: return
		var n := nearest(p)
		if up(n) and flat(p, n) < 10.0 and room(n.position) == room(p.position): _lock(n)
		else: p.locked = false; p._aim = p.fwd(); game._cam_yaw = p.yaw
	if not p.locked:
		var best := nearest(p); var s := 1e9
		for e: Fighter in game.enemies(p): var v := flat(p, e) + absf(_to_player(e)) * 4.0; if v < s: s = v; best = e
		if p.st != Fighter.S.ATTACK or not up(p.foe): p.foe = best
		if auto and up(best) and flat(p, best) < 6.0 and not p.st in [Fighter.S.ATTACK, Fighter.S.EXEC] and room(best.position) == room(p.position): _lock(best)
func _lock(e: Fighter) -> void: var p: Fighter = game.f1; p.foe = e; p.locked = true; p.lock_t = 0.0
func lock_pressed() -> void:
	var p: Fighter = game.f1
	if p.tied(): return
	if p.locked: p.locked = false; p.lock_t = 0.0; p._aim = p.fwd(); auto = false; game.sfx.play("dodge", p.position, 1.2)
	elif up(p.foe) and flat(p, p.foe) < 17.0: _lock(p.foe); auto = true; game.sfx.play("dodge", p.position, 1.5)
	else: game.fx.fizzle(p)
## On to the next enemy to the right (1) or left (-1)
func cycle(dir: int) -> void:
	var p: Fighter = game.f1
	if _flick > 0.0 or game.phase != "fight" or not up(p) or p.tied(): return
	var es: Array = game.enemies(p).filter(func(e): return flat(p, e) < 17.0)
	if es.is_empty(): return
	_flick = 0.22; es.sort_custom(func(a, b): return _to_player(a) < _to_player(b))
	var i := es.find(p.foe); var n: Fighter = es[posmod(i + dir, es.size())] if i >= 0 and p.locked else es[0]
	if n != p.foe or not p.locked: _lock(n); auto = true; game.sfx.play("ui", p.position, 1.4)

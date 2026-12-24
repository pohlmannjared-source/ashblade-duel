class_name Fighter extends Node3D
## One duelist: state machine, combat rules and pose blending. Numbers for attacks live in moves.gd.

enum S {MOVE, ATTACK, GUARD, REACT, DODGE, VEIL, EXEC, HELD, DEAD, SCENE, JUMP}

# --- global feel knobs -------------------------------------------------------
const PARRY_WINDOW := 0.17      ## seconds after pressing guard that count as a parry
const PARRY_FLOW := 0.23        ## the window for the next parry shortly after a successful one
const PARRY_FLOW_TIME := 0.8    ## how long that lasts
const VOLLEY := 0.2             ## things thrown together count as one blow
const PARRY_COOLDOWN := 0.32    ## re-pressing guard faster than this cannot parry (stops mashing)
const HOLD_MAX := 0.55          ## longest a heavy attack can be held back
const HOLD_RATE := 0.06         ## how far it still creeps forward meanwhile
const DODGE_TIME := 0.38
const DODGE_IFRAMES := [0.0, 0.28]
const DODGE_DIST := 3.1
const DODGE_COST := 6.0
const PERFECT_DODGE := 0.26     ## a dodge this close before impact is perfect
## Struck, but not beaten: from these moments on, a new press of guard or dodge breaks out of the reaction, so the next blow can be answered.
## It costs Qi, and more for every time within one combo. Without the Qi the combo goes through.
const BREAK_FROM := {hit_l = 0.04, hit_r = 0.04, hit_heavy = 0.14, hooked = 0.30}
const BREAK_GUARD := 6.0
const BREAK_DODGE := 14.0
const BREAK_RISE := 0.5         ## each further one costs this much more of the first
const BREAK_PLAIN := 0.5        ## a parry this soon after breaking out only saves you: no Qi, no stagger
const BREAK_MEMORY := 1.4       ## seconds without being hit until it is cheap again
## Knocked down: nothing can hit a fighter on the ground until KNOCK_SAFE, just after the feet land
const KNOCK_SAFE := 1.22
const KNOCK_ACT := 1.12         ## from here any input gets up at once
const ROLL_FROM := [0.45, 0.98] ## dodge in this span rolls aside instead
const ROLL_TIME := 0.42
const ROLL_DIST := 2.9
const ROLL_SAFE := 0.34         ## protected this long into the roll
const ROLL_ACT := 0.46
const BUFFER := 0.28            ## how long an early button press is remembered
const QI_REGEN := 11.0
const HEAVY_COST := 6.0         ## Qi spent by a heavy attack (landing it earns more back)
const CHAIN_MEMORY := 0.75      ## a combo carries on through a dodge, block or parry this long
const LUNGE_BONUS := 1.7        ## extra metres an opening attack may travel to reach the opponent
const JUMP_SPEED := 5.4
const GRAVITY := 15.0
const HEAVY_RISE := 0.5         ## each further step of a string of heavies costs this much more of the first
const SURGE_COST := 50.0        ## one charge. Up to ESSENCE_MAX / SURGE_COST of them can be saved
const ESSENCE_MAX := 150.0
const SURGE_GUARD := 0.6        ## damage taken while a Power Surge is on its way. Only crimson blows and other surges stop it
const SWAP_TIME := 9.0          ## until the weapon can be changed again
const SWAP_CALM := 0.35         ## share of all Qi that comes back when changing outside a combo. Within one it is everything
const DRINK_CHARGES := 4.0      ## blows strengthened by one drink, and by how much
const DRINK_BONUS := 1.3
const SWAY_TOP := 0.5           ## top of the body while ducking under a high swing
const CLOSE := 1.55             ## a chain or a coffin has no force nearer than this
const CLOSE_LOSS := 0.7
const VENOM_LIGHT := 15.0       ## how much a clean blow of a venomous weapon adds. At 100 it takes hold
const VENOM_HEAVY := 25.0
const VENOM_TIME := 4.5         ## that long no Qi comes back by itself
const AIR_TURN := 3.1           ## upward speed of a second jump in the air
const HITSTOP_FLOW := 0.12      ## speed during hit-stop; above 0 so motion never fully freezes

# --- weight and flow: how tightly each part of the body follows its key poses (higher = stiffer), and its bounce (1 = none)
const BODY := [24.0, 0.62]      ## hips and chest settle with a little overshoot
const FREE_ARM := [19.0, 0.5]
const SWORD := [46.0, 0.82]
const FEET := [48.0, 1.0]
const WHOLE := [55.0, 1.0]

const GOLD := Color(1.0, 0.78, 0.28)

var game: Node
var foe: Fighter                ## the opponent, or in a team fight the enemy this fighter is after right now
var team := 0
var _hit_on := {}               ## team fights: which blows of this move have reached whom
var _share := 1.0               ## how much of a blow someone takes who only stood in its way
var d: Dictionary
var rig: Rig
var brain: RefCounted
var hp := 1000.0
var hp_lag := 1000.0
var qi := 100.0
var yaw := 0.0
var vel := Vector3.ZERO
var st: S = S.MOVE
var t := 0.0
var stop := 0.0
var move := ""
var mv: Dictionary = {}
var hit_i := {}
var chain := 0
var wins := 0
var edge_cd := 0.0
var combo := 0
var combo_t := 0.0
var react := ""
var guard_t := 99.0
var guard_gap := 9.0
var guarding := false
var _pressed := false          ## the guard button itself, so that a parry needs a new press every time
var _flow := 0.0
var locked := true                ## follows the opponent. Unlocked, it faces and strikes where the player points
var lock_t := 9.0                 ## time since that last changed
var _aim := Vector3.FORWARD
var _want := Vector3.ZERO
var _breaks := 0
var _hurt_t := 0.0
var _plain_t := 0.0
var _volley := 0.0
var holding := false           ## a heavy attack is being held back right now
var _held_t := 0.0
var gaze := Vector3.ZERO       ## look here instead of at the opponent (select screen)
var _let_go := false
var _npt := 0.0                ## online: how far the other PC says the move has got
var exposed := 0.0
var perfect := false
var dodge_dir := Vector3.ZERO
var sprinting := false
var _dash := false                 ## a dash attack is ready. Each new dash gives one, holding the button does not
var _dash_held := false
var invuln := 0.0
var stats := {hits = 0, blocks = 0, parries = 0, veils = 0, breaks = 0, execs = 0, dmg = 0.0}
var tint := Color(0.6, 0.8, 1.0)
var glow := Color(1, 1, 1, 0)

var _buf := ""
var _buf_t := 0.0
var _pose: PackedFloat32Array
var _vel_p: PackedFloat32Array
var _prev: PackedFloat32Array
var _out: PackedFloat32Array
var _w: PackedFloat32Array
var _z: PackedFloat32Array
var _cont := false
var _feet_s := [{}, {}]
var air := 0.0
var nid := 0               ## place in a siege
var life := 0              ## goes up with every return, so news from before it is ignored
var owner_id := 1          ## online sieges: whose PC runs this fighter
var acks := [0, 0, 0, 0, 0, 0] ## the last change made to it by each of the others
var sent := 0              ## changes made to it here, and which of them its owner has to know of before their news counts
var need_state := 0
var need_res := 0
func link_reset() -> void: acks = [0, 0, 0, 0, 0, 0]; sent = 0; need_state = 0; need_res = 0
var puppet := false        ## online: the other player's fighter, driven by what their PC sends
var seq := 0
var clashed := -9.0
var hurt_by: Fighter
var _rseq := -1
var _npos := Vector3.ZERO
var _nvel := Vector3.ZERO
var _nyaw := 0.0
var _nair := 0.0
var vy := 0.0
var essence := 0.0
var sets: Array = []           ## [main weapon, second weapon], each a complete move list. d is the one in hand
var slot := 0                  ## the weapon chosen. A skill of the main weapon draws that one for as long as it takes
var swap_cd := 0.0
var hstep := 0                 ## how far a string of heavy attacks has got
var _held := 0
var _kits: Array[Dictionary] = []
var _back := false             ## came out of a Veilstep: the next attack is the backstab
var power := 0.0               ## Hei Yan's heat (0..100) or the charges left from Bai He's gourd
var _cool := 0.0
var poison := 0.0              ## seconds left of someone's venom
var gliding := false
var _air_turn := true          ## may still change direction in mid-air
var _drip := 0.0
var _chain_t := 0.0
var _go_d := 0.0
var _pf := [Vector3.ZERO, Vector3.ZERO]
var _pk := [Vector3.ZERO, Vector3.ZERO]
var _pv := Vector3.ZERO
var _acc := Vector2.ZERO
var _jump_flip := 0.0
var _parry_i := 0
var _goal: PackedFloat32Array
var _blend := 0.0
var _blend_len := 0.0
var _curves := {}
var _stance: PackedFloat32Array
var _guard: PackedFloat32Array
var _sprint: PackedFloat32Array
var _phase := 0.0
var _lv := Vector2.ZERO
var _gw := 0.0
var _sw := 0.0
var _pt := Vector3.ZERO
var _pb := Vector3.ZERO
var _pt2 := Vector3.ZERO
var _pb2 := Vector3.ZERO
var left := false              ## the last blow came from the left-hand blade
var _idle := 0.0
var _swung := false
var _ghosts: Array[Node3D] = []
var _ghost_t: Array[float] = []
var _ghost_i := 0
var _ghost_next := 0.0

## Remember where the blades are, to sweep from here next step
func _mark() -> void: _pt = rig.tip; _pb = rig.base; _pt2 = rig.tip2; _pb2 = rig.base2

func setup(data: Dictionary, g: Node) -> void:
	sets = Arms.sets(data); d = sets[0]; game = g
	rig = Rig.new(); add_child(rig); rig.setup(sets[0], sets[1])
	for i in 2: _kits.append(_prepare(i))
	_hold(0)
	_curves = _kits[0].curves; _pose = _stance.duplicate(); _goal = _stance.duplicate(); _prev = _stance.duplicate(); _out = _stance.duplicate()
	_vel_p = PackedFloat32Array(); _vel_p.resize(Rig.N)
	tint = d.tint
## Curves, stances and stiffness for one of the two weapons
func _prepare(i: int) -> Dictionary:
	var e: Dictionary = sets[i]; rig.equip(i); var c := {}; var k0 := {stance = Moves.stance_of(e), guard = Moves.stance_of(e, "guard"), sprint = Moves.stance_of(e, "sprint_pose"), curves = c}
	for k in e.moves: c[k] = Moves.live(e, k, k0.stance) if i == 0 or e.own.has(k) else _kits[0].curves[k]
	for k in ["show", "lock"]: c["@" + k] = Moves.live(e, k, k0.stance) if i == 0 else _kits[0].curves["@" + k]
	for k in Moves.REACT: c["@" + k] = Moves.live(e, k, k0.stance)
	var w := PackedFloat32Array(); w.resize(Rig.N); var z := w.duplicate()
	for i2 in Rig.N:
		var g2: Array = BODY
		if i2 in [Rig.RAZ, Rig.RR, Rig.RH, Rig.BAZ, Rig.BEL, Rig.L2H, Rig.LBAZ, Rig.LBEL] or (rig.two and i2 in [Rig.LAZ, Rig.LR, Rig.LH]): g2 = SWORD
		elif i2 in [Rig.LAZ, Rig.LR, Rig.LH]: g2 = FREE_ARM
		elif (i2 >= Rig.LFX and i2 <= Rig.RFY) or i2 in [Rig.LFP, Rig.RFP]: g2 = FEET
		elif i2 in [Rig.SPIN, Rig.AIR, Rig.FLIP, Rig.TILT, Rig.LOOK, Rig.LEN]: g2 = WHOLE
		w[i2] = g2[0] * (1.0 if d.nimble or g2 == WHOLE else 0.88); z[i2] = g2[1] * (d.get("loose", 1.0) if g2 == BODY or g2 == FREE_ARM else 1.0)
	k0.w = w; k0.z = z; return k0
func _hold(i: int) -> void:
	_held = i; d = sets[i]; rig.equip(i); var k := _kits[i]; _curves = k.curves; _stance = k.stance; _guard = k.guard; _sprint = k.sprint; _w = k.w; _z = k.z
## Have this weapon in hand from now on
func _wield(i: int) -> void:
	if i == _held: return
	_hold(i); game.fx.cut_trail(self)
	if rig.visible and game.phase == "fight": game.fx.flash(rig.grip_w, 0.45, tint, 0.14)
## The weapon a move is done with
func _for(n: String) -> int: return 1 if n in sets[1].get("always", []) else slot if sets[slot].own.has(n) else 0
func take_up(i: int) -> void: slot = i; _wield(i)

func reset(p: Vector3, y: float) -> void:
	slot = 0; _hold(0); swap_cd = 0.0; hstep = 0; _back = false
	_rseq = -1; _npos = p; _nyaw = y; _nvel = Vector3.ZERO; _nair = 0.0; clashed = -9.0
	position = p; yaw = y; hp = d.hp; hp_lag = hp; qi = d.qi; st = S.MOVE; t = 0; vel = Vector3.ZERO; stop = 0; invuln = 0; chain = 0
	combo = 0; edge_cd = 0; exposed = 0; _breaks = 0; _hurt_t = 0.0; _plain_t = 0.0; _buf = ""; guard_t = 99; guarding = false; rig.visible = true; glow.a = 0; _blend_len = 0; sprinting = false; _dash = false; move = ""; mv = {}
	air = 0; vy = 0; essence = 0; power = 0; poison = 0.0; gliding = false; _air_turn = true; _pv = Vector3.ZERO; _snap_pose(); rig.reset_cloth(); _update_pose(0.016)
	_mark()

# --- online: what is sent about this fighter, and how the other PC shows it
func net_state() -> Array:
	return [seq, st, t, move if st == S.ATTACK or st == S.EXEC else react, position, yaw, vel, air, vy, hp, qi, essence, slot, edge_cd, guarding, sprinting, dodge_dir, _go_d, rig.visible, _jump_flip, chain, holding, power, locked, swap_cd, poison, gliding]
func net_take(p: Array, take_state: bool, take_res: bool) -> void:
	if p.size() < 27 or not (p[4] is Vector3) or not (p[4] as Vector3).is_finite(): return
	if take_res: hp = p[9]; qi = p[10]; essence = p[11]; power = p[22]; poison = p[25]
	if not take_state: return
	if p[1] == S.ATTACK: _npt = p[2]
	locked = p[23]; swap_cd = p[24]; slot = 1 if p[12] is int and p[12] == 1 else 0; edge_cd = p[13]; guarding = p[14]; sprinting = p[15]; dodge_dir = p[16]; chain = p[20]; holding = p[21]; gliding = p[26]
	_npos = p[4]; _nyaw = p[5]; _nvel = p[6]; _nair = p[7]; vy = p[8]
	if not st in [S.ATTACK, S.EXEC]: _wield(slot)
	var s2: S = p[1]; var pt: float = p[2]; var nm: String = p[3]
	if p[18] != rig.visible: # Veilstep: gone, then there
		rig.visible = p[18]
		if rig.visible: position = _npos; yaw = _nyaw; rotation.y = yaw; _snap_pose(); rig.reset_cloth(); game.fx.ink(position + Vector3(0, 1.1, 0), Vector3.UP, 0.8, Color(0.03, 0.04, 0.06)); _update_pose(0.0); _mark()
	if p[0] != _rseq:
		_rseq = p[0]; var turns := st != s2
		match s2:
			S.ATTACK:
				if not sets[_for(nm)].moves.has(nm): return # it may be a move of the weapon they are only now drawing
				start_move(nm); _go_d = p[17]; holding = p[21]
				if nm == "surge": _banner("POWER SURGE", GOLD, 0.7)
			S.EXEC:
				var ds: Dictionary = sets[_for(nm)]
				if not ds.moves.has(nm) or not ds.moves[nm].has("exec"): return
				_wield(_for(nm)); move = nm; mv = d.moves[nm]; hit_i = {}; _hit_on = {}; _enter(S.EXEC, 0.1)
			S.REACT, S.HELD, S.DEAD, S.SCENE:
				if not Moves.REACT.has(nm): return
				if turns or react != nm or pt < t:
					react = nm; _enter(s2, 0.05)
					if rolling(): _roll_fx()
			S.DODGE: _enter(S.DODGE, 0.05); game.sfx.play("dodge", position)
			S.JUMP: _jump_flip = p[19]; _enter(S.JUMP, 0.06); game.sfx.play("dodge", position, 0.85)
			_: _enter(s2, 0.2)
		t = pt; vel = _nvel
	elif st == S.MOVE or st == S.GUARD:
		if s2 == S.MOVE or s2 == S.GUARD: st = s2
		else: _rseq = -1 # we missed how this began: take it up with the next news
	elif st == s2 and holding: t = lerpf(t, pt, 0.3)
	elif st == s2: t = pt if absf(pt - t) > 0.12 else t + (pt - t) * 0.15
func _tick_remote(dt: float) -> void:
	hp_lag = move_toward(hp_lag, hp, dt * 260.0) if combo_t <= 0.0 else hp_lag
	combo_t -= dt; if combo_t <= 0.0: combo = 0
	if stop > 0.0: stop -= dt; dt *= HITSTOP_FLOW
	if holding: _held_t += dt
	t += dt * (HOLD_RATE if holding else 1.0)
	if st == S.ATTACK and mv.has("hold") and (_npt < mv.hold or holding): t = minf(t, mv.hold + 0.06) # they may be holding it back: wait until they say
	edge_cd = maxf(0, edge_cd - dt); swap_cd = maxf(0, swap_cd - dt); glow.a = move_toward(glow.a, 0.0, dt * 3.0)
	match st:
		S.ATTACK: _tick_attack(dt, Vector3.ZERO)
		S.DODGE: vel = dodge_dir * (DODGE_DIST / DODGE_TIME) * maxf(0.0, 1.9 - 1.8 * clampf(t / DODGE_TIME, 0, 1)) if t < DODGE_TIME else Vector3.ZERO
		S.MOVE, S.GUARD, S.JUMP: vel = vel.move_toward(_nvel, dt * 45.0)
		S.EXEC, S.VEIL, S.HELD: vel = Vector3.ZERO
		_: vel = _roll_vel() if rolling() else vel.move_toward(Vector3.ZERO, dt * 16.0)
	position += vel * dt; _npos += vel * dt
	var off := _npos - position
	if off.length() > 2.2: position = _npos; game.net.snaps += 1
	else: position += off * (1.0 - exp(-12.0 * dt))
	if _carried(dt): _npos = position; _nyaw = yaw; _nair = air
	position = game.clamp_pos(position); air = maxf(0.0, lerpf(air, _nair, 1.0 - exp(-28.0 * dt))); yaw = lerp_angle(yaw, _nyaw, 1.0 - exp(-16.0 * dt)); rotation.y = yaw
	_update_pose(dt)
	if st == S.ATTACK: _sweep()
	_mark()
	for i in 2: _pf[i] = rig.foot_w[i]; _pk[i] = rig.knee_w[i]
	_ghost_tick(dt)

# --- more than one opponent. In a duel all of this comes down to the one foe.
func _landed(i: int) -> bool: return _hit_on.get(foe, {}).has(i) if game.teams else hit_i.has(i)
func _land(i: int) -> void:
	hit_i[i] = true
	if game.teams: _hit_on.get_or_add(foe, {})[i] = true
## Bound to one particular opponent until this is over
func tied() -> bool: return st in [S.HELD, S.EXEC, S.VEIL] or (st == S.REACT and react == "veiled")
func _broken() -> bool: return st == S.REACT and react == "broken"
## Someone within reach whose guard is broken comes before the current target
func _find_broken() -> void:
	if not game.teams or (foe._broken() and dist() < 3.4): return
	for e: Fighter in game.enemies(self): if e._broken() and Vector2(e.position.x - position.x, e.position.z - position.z).length() < 3.4: foe = e; return
## Only what concerns the player slows time, shakes the camera or fills the screen
func _mine() -> bool: return not game.teams or self == game.f1 or foe == game.f1
func _slowmo(s: float, d_: float) -> void:
	if _mine(): game.slowmo(s, d_)
	else: Net.put("slowmo", [s, d_]) # someone else's PC may want it
func _shake(a: float) -> void:
	if _mine(): game.shake(a)
	else: Net.put("shake", [a])
func _pulse(a: float) -> void:
	if _mine(): game.post_pulse(a)
	else: Net.put("pulse", [a])
func _banner(s: String, c: Color, l := 1.2) -> void:
	if _mine(): game.hud.banner(s, c, l)
	else: Net.put("banner", [s, c, l])

func fwd() -> Vector3: return Vector3(sin(yaw), 0, cos(yaw))
func dist() -> float: return Vector2(foe.position.x - position.x, foe.position.z - position.z).length()
func alive() -> bool: return st != S.DEAD
func can_act() -> bool: return st == S.MOVE or st == S.GUARD
func height() -> float: return air + _pose[Rig.AIR] + maxf(0.0, _pose[Rig.HY])
func airborne_pose() -> bool: return height() > 0.2

## Seconds until this fighter's next hit lands, or 99
func threat() -> float:
	if st != S.ATTACK: return 99.0
	if mv.has("grab"): return maxf(0.0, mv.grab[0] - t) if not hit_i.has("grab") and t <= mv.grab[1] else 99.0
	for i in mv.hits.size():
		if not hit_i.has(i) and t <= mv.hits[i][1]: return maxf(0.0, mv.hits[i][0] - t)
	if mv.has("area") and not hit_i.has("area"): return maxf(0.0, mv.area[0] - t)
	if mv.has("surge") and not hit_i.has("surge"): return maxf(0.0, mv.surge - t)
	return 99.0
func threat_reach() -> float:
	if st != S.ATTACK: return 0.0
	var go := 0.0
	if mv.has("go"): go = mv.go[2] * clampf((mv.go[1] - t) / (mv.go[1] - mv.go[0]), 0.0, 1.0)
	if mv.has("grab"): return go + mv.grab[2]
	if mv.has("burst"): return go + mv.burst[0] - 0.5
	return go + mv.get("reach", d.get("reach", d.blade[1])) + 1.1 * rig.s
func attack_type() -> String: return mv.get("type", "normal") if st == S.ATTACK else ""

func press(b: String) -> void: _buf = b; _buf_t = BUFFER

func _start_blend(len_: float) -> void:
	_blend = 0.0; _blend_len = len_; _cont = false

func _enter(s2: S, blend := 0.09) -> void:
	if s2 != S.ATTACK and s2 != S.EXEC: _wield(slot)
	st = s2; holding = false; gliding = false; t = 0.0; seq += 1; _start_blend(blend)

func start_move(n: String) -> void:
	_wield(_for(n)); move = n; mv = d.moves[n]; hit_i = {}; _hit_on = {}; _swung = false; _chain_t = CHAIN_MEMORY; holding = false; _held_t = 0.0; _let_go = false; _npt = 0.0
	_go_d = mv.go[2] if mv.has("go") else 0.0
	if not locked and not puppet: _aim = _want.normalized() if _want.length() > 0.3 else fwd()
	if _go_d > 0.0 and to_foe().dot(aim()) > 0.6 and mv.get("type", "") == "" and not mv.has("grab"): # openers reach for a distant opponent instead of cutting air
		var gap := dist() - (float(d.get("near", 1.12)) + 0.38) * rig.s
		if gap > _go_d and gap < _go_d + 2.4: _go_d = minf(gap, _go_d + LUNGE_BONUS)
	if mv.has("aerial") and not mv.has("rise"): vy = mv.aerial
	sprinting = false; _enter(S.ATTACK, 0.07)
	if mv.has("grab"): game.fx.flash(rig.chest_w + fwd() * 0.35, 0.7, Color(1.0, 0.82, 0.4)); game.sfx.play("dodge", position, 0.75)
	if mv.get("type", "") != "":
		game.fx.telegraph(self, mv.type); game.sfx.play(mv.type if mv.type != "surge" else "azure", position, 1.0 if mv.type != "surge" else 0.72)

func do_react(n: String, extra := 0.0) -> void:
	react = n; _enter(S.REACT, 0.04); exposed = extra; guarding = false
	if not (n.begins_with("parry") or n.begins_with("blockstun") or n == "clash"): chain = 0; hstep = 0
	else: _chain_t = CHAIN_MEMORY

func _face(dir: Vector3, rate: float, dt: float) -> void:
	if dir.length_squared() < 0.0001: return
	yaw = rotate_toward(yaw, atan2(dir.x, dir.z), rate * dt)

func to_foe() -> Vector3:
	var v := foe.position - position; v.y = 0
	return v.normalized() if v.length() > 0.01 else fwd()

func tick(dt: float) -> void:
	if puppet: _tick_remote(dt); return
	hp_lag = move_toward(hp_lag, hp, dt * 260.0) if combo_t <= 0.0 else hp_lag
	combo_t -= dt
	if combo_t <= 0.0: combo = 0
	var inp: Dictionary = brain.think(self, dt) if st != S.DEAD and st != S.SCENE else {mv = Vector3.ZERO, guard = false, sprint = false}
	if stop > 0.0:
		stop -= dt; dt *= HITSTOP_FLOW
	holding = st == S.ATTACK and mv.has("hold") and not _let_go and t >= mv.hold and _held_t < HOLD_MAX and inp.get("heavy", false)
	if holding: _held_t += dt
	elif st == S.ATTACK and mv.has("hold") and t >= mv.hold and not _let_go:
		_let_go = true
		if _held_t > 0.08: _swung = false
	t += dt * (HOLD_RATE if holding else 1.0); _chain_t -= dt
	if _chain_t <= 0.0 and st != S.ATTACK: chain = 0; hstep = 0
	if _back and st != S.VEIL and not (foe.st == S.REACT and foe.react == "veiled"): _back = false
	_buf_t -= dt; invuln -= dt; edge_cd = maxf(0, edge_cd - dt); swap_cd = maxf(0, swap_cd - dt); guard_gap += dt; exposed -= dt; poison = maxf(0.0, poison - dt); _hurt_t -= dt; _plain_t -= dt
	if _hurt_t <= 0.0: _breaks = 0
	glow.a = move_toward(glow.a, 0.0, dt * 3.0)
	if _buf_t <= 0.0: _buf = ""
	var want: Vector3 = inp.mv
	_want = want; lock_t += dt
	if inp.sprint and not _dash_held: _dash = true
	_dash_held = inp.sprint
	var g: bool = inp.guard
	if g and not _pressed:
		guard_t = 0.0 if guard_gap > PARRY_COOLDOWN else 0.5
		guard_gap = 0.0
	_pressed = g; guarding = g; guard_t += dt; _flow -= dt; _volley -= dt
	var target := Vector3.ZERO
	match st:
		S.MOVE, S.GUARD:
			if poison <= 0.0: qi = minf(d.qi, qi + QI_REGEN * dt * (0.25 if st == S.GUARD else 1.0))
			if g and st == S.MOVE: st = S.GUARD
			elif not g and st == S.GUARD: st = S.MOVE
			sprinting = inp.sprint and want.length() > 0.3 and st == S.MOVE
			var sp: float = d.run
			if st == S.GUARD: sp = d.walk * 0.7
			elif sprinting: sp = d.sprint
			else:
				var fc := want.normalized().dot(to_foe()) if locked else 1.0
				sp = lerpf(d.walk * 1.15, d.run, clampf(fc, 0, 1))
			target = want.limit_length(1.0) * sp
			if sprinting: _face(want, 9.0, dt)
			else: _turn(want, 9.0, dt)
			_try_action(want)
		S.ATTACK: _tick_attack(dt, want)
		S.REACT:
			var dur: float = Moves.REACT[react].dur
			if BREAK_FROM.has(react) and t >= BREAK_FROM[react] and air <= 0.0 and not (foe.st == S.ATTACK and foe.mv.has("back")): _break_out(want, g)
			elif react.begins_with("parry") and t > 0.08 and _buf != "": _try_action(want)
			elif react == "clash" and t > 0.12 and _buf != "": _try_action(want)
			elif react.begins_with("blockstun") and _buf != "" and t > (0.05 if _buf == "dodge" else 0.17): _try_action(want)
			elif react == "knock":
				if _buf == "dodge" and t >= ROLL_FROM[0] and t <= ROLL_FROM[1] and air <= 0.0 and qi >= DODGE_COST * 0.5: _ground_roll(want); dur = 9.0
				elif t >= KNOCK_ACT and (g or _buf != "" or want.length() > 0.3): _to_move()
			elif rolling():
				vel = _roll_vel(); if locked: _face(to_foe(), 5.0, dt)
				if t >= ROLL_ACT and (g or _buf != "" or want.length() > 0.3): _to_move()
			if st == S.REACT and t >= dur - (0.0 if react != "broken" else 0.0):
				if react == "broken": qi = d.qi * 0.55
				_to_move()
		S.DODGE:
			var k := clampf(t / DODGE_TIME, 0, 1)
			vel = dodge_dir * (DODGE_DIST / DODGE_TIME) * (1.9 - 1.8 * k)
			if locked: _face(to_foe(), 14.0, dt)
			if t > 0.21 and _buf in ["light", "heavy", "azure", "crimson", "jump", "execute", "surge", "swap"]: _try_action(want)
			elif t >= DODGE_TIME: _to_move()
		S.VEIL:
			if t > 0.13 and not rig.visible:
				var f := foe.fwd()
				var side := 1.0 if randf() < 0.5 else -1.0
				position = game.clamp_pos(foe.position - f * 1.75 + Vector3(f.z, 0, -f.x) * 0.35 * side)
				yaw = atan2(foe.position.x - position.x, foe.position.z - position.z)
				rig.visible = true; _snap_pose(); rig.reset_cloth(); game.fx.ink(position + Vector3(0, 1.1, 0), Vector3.UP, 0.8, Color(0.03, 0.04, 0.06)); _start_blend(0.0)
				_update_pose(0.0); _mark()
			if t > 0.2: _try_action(want)
			if t > 0.38 and st == S.VEIL: _to_move()
		S.EXEC: _tick_exec(dt)
		S.JUMP:
			vel = vel.move_toward(want * d.run, dt * 7.0); _turn(want, 8.0, dt)
			if d.has("glide"):
				if _buf == "jump" and _air_turn and t > 0.10: # beats the air once and goes another way
					_buf = ""; _air_turn = false; vel = want.limit_length(1.0) * d.run * 1.35; vy = maxf(vy, AIR_TURN); _enter(S.JUMP, 0.08)
					_jump_flip = 0.0 if want.length() < 0.3 else (-1.0 if want.dot(fwd()) < -0.4 else 1.0); game.sfx.play("dodge", position, 1.15); game.fx.ink(rig.chest_w, Vector3.UP, 0.5, Color(0.03, 0.03, 0.04))
				gliding = inp.get("jump", false) and vy < 0.3
			if t > 0.10 and _buf in ["light", "heavy"] and air > 0.35:
				var n2 := "a1" if _buf == "light" else "a2"
				_buf = ""; start_move(n2)
	if st == S.MOVE or st == S.GUARD:
		vel = vel.move_toward(target, dt * (32.0 if target.length() > 0.1 else 40.0))
	elif not st in [S.DODGE, S.ATTACK, S.EXEC, S.JUMP]:
		vel = vel.move_toward(Vector3.ZERO, dt * 16.0)
	if air > 0.0 or vy > 0.0:
		var gv := GRAVITY
		if st == S.ATTACK and mv.has("plunge") and t >= mv.plunge: vy = -13.0
		elif st == S.ATTACK and mv.has("aerial"): gv = 8.0
		vy -= gv * dt; air += vy * dt
		if gliding: vy = maxf(vy, -float(d.glide))
		if air <= 0.0:
			air = 0.0; vy = 0.0; _air_turn = true; game.sfx.play("step%d" % randi_range(1, 3), position); game.fx.dust(position + Vector3(0, 0.04, 0), 0.22)
			if st == S.JUMP or (st == S.ATTACK and mv.has("aerial") and not mv.has("plunge")): 
				if d.has("glide"): do_react("land") # all that flying is paid for on the ground
				else: chain = maxi(chain, 1); _chain_t = CHAIN_MEMORY; _to_move()
	position += vel * dt
	position = game.clamp_pos(position)
	if not _carried(dt) and st == S.HELD and t > 1.2 and foe.st != S.EXEC: _to_move() # the hold never came to anything (a bad connection)
	rotation.y = yaw
	_update_pose(dt)
	if st == S.ATTACK: _sweep()
	_mark()
	for i in 2: _pf[i] = rig.foot_w[i]; _pk[i] = rig.knee_w[i]
	_ghost_tick(dt)

## Jump straight to a point in the current scene animation
func _snap_to(at: float) -> void:
	t = at; _goal = Moves.sample(_curves["@" + react], t, _goal)
	for i in Rig.N: _pose[i] = _goal[i]; _prev[i] = _goal[i]; _vel_p[i] = 0.0
	_blend_len = 0.0; _cont = false; _feet_s = [{}, {}]; _update_pose(0.0); rig.reset_cloth(); _mark()

## Guard or dodge in the middle of being hit
func break_cost(base_: float) -> float: return base_ * (1.0 + BREAK_RISE * _breaks)
func _break_out(want: Vector3, g: bool) -> void:
	var dodge := _buf == "dodge"
	if not dodge and not (g and guard_t < t + 0.10): return # guard has to be pressed anew, holding it does nothing
	var cost := break_cost(BREAK_DODGE if dodge else BREAK_GUARD)
	if qi < cost: return
	qi -= cost; _breaks += 1; _plain_t = BREAK_PLAIN; stats.breakouts = stats.get("breakouts", 0) + 1; game.fx.flash(rig.chest_w, 0.5, tint)
	if dodge: _buf = ""; qi += DODGE_COST; _dodge(want, false)
	else: yaw = atan2(to_foe().x, to_foe().z); _enter(S.GUARD, 0.05)
func _dodge(want: Vector3, can_perfect := true) -> void:
	qi = maxf(0, qi - DODGE_COST)
	dodge_dir = want.normalized() if want.length() > 0.3 else -(to_foe() if locked else fwd())
	perfect = can_perfect and foe.threat() <= PERFECT_DODGE and dist() < foe.threat_reach() + 0.5
	var was := foe
	if game.teams and can_perfect and not perfect: # the blow may come from someone else
		for e: Fighter in game.enemies(self):
			foe = e; perfect = e.foe == self and e.threat() <= PERFECT_DODGE and dist() < e.threat_reach() + 0.5
			if perfect: break
		if not perfect: foe = was
	_enter(S.DODGE, 0.05); game.sfx.play("dodge", position)
	if perfect: _perfect_dodge()
	if game.teams and not tied(): foe = was

## Lock on to the opponent, or let go
func toggle_lock() -> void:
	if game.teams: game.siege.lock_pressed(); return
	locked = not locked; lock_t = 0.0; _aim = fwd(); game.sfx.play("dodge", position, 1.5 if locked else 1.2)
## Where this fighter's blows, dodges and shots go
func aim() -> Vector3: return to_foe() if locked else (fwd() if puppet else _aim)
## Turn with the stick while unlocked, towards the opponent otherwise. The other PC sends its own fighter's heading.
func _turn(want: Vector3, rate: float, dt: float) -> void:
	if locked: _face(to_foe(), rate, dt)
	elif want.length() > 0.3: _face(want, rate * 1.4, dt); _aim = want.normalized()

## On the ground and out of reach
func downed() -> bool: return st == S.REACT and ((react == "knock" and t > 0.25 and t < KNOCK_SAFE) or (rolling() and t < ROLL_SAFE))
func rolling() -> bool: return st == S.REACT and react.begins_with("roll")
func _roll_vel() -> Vector3: return dodge_dir * (ROLL_DIST / ROLL_TIME) * maxf(0.0, 1.7 - 1.4 * t / ROLL_TIME) if t < ROLL_TIME else Vector3.ZERO
## Always to one side of the way we face. Without a direction it goes where there is more room.
func _ground_roll(want: Vector3) -> void:
	_buf = ""; qi = maxf(0.0, qi - DODGE_COST)
	var left_ := Vector3(fwd().z, 0, -fwd().x); var w := want.dot(left_)
	var sg := signf(w) if absf(w) > 0.25 else (1.0 if position.dot(left_) < 0.0 else -1.0)
	dodge_dir = left_ * sg; do_react("roll_l" if sg > 0.0 else "roll_r"); _roll_fx()
func _roll_fx() -> void: game.sfx.play("dodge", position, 0.9); game.fx.dust(position + Vector3(0, 0.04, 0), 0.35)

## Right after a Veilstep, light and heavy both mean the same thing
func _stab() -> bool:
	if not _back or dist() > 3.0: return false
	_back = false; chain = 0; hstep = 0; start_move("stab"); _banner("BACKSTAB", tint, 0.7); return true

func _to_move() -> void:
	_enter(S.JUMP if air > 0.05 else S.MOVE, 0.2); _jump_flip = 0.0; move = ""; mv = {}

func _try_action(want: Vector3) -> void:
	if _buf == "": return
	var b := _buf
	match b:
		"dodge":
			if qi < DODGE_COST * 0.5: return
			_buf = ""; _dodge(want)
		"light":
			_buf = ""; hstep = 0
			if _stab(): return
			if sprinting and _dash: _dash = false; chain = 1; start_move(d.sprint_light); return
			var list: Array = d.light
			start_move(list[chain % list.size()]); chain = (chain + 1) % list.size() if chain + 1 < list.size() else 0
		"heavy":
			_buf = ""; _find_broken()
			if foe.st == S.REACT and foe.react == "broken" and dist() < 3.4 and foe.t > 0.12: _begin_exec(); return
			if d.get("power", "") == "heat" and power >= 100.0: power = 0.0; chain = 0; start_move("burst"); _banner("EMBER BURST", tint, 0.7); return
			if _stab(): return
			var h: Dictionary = d.heavy; var str_: Array = h.string; var n: String; var cost := HEAVY_COST
			if sprinting and _dash: n = h.sprint; hstep = 1
			elif hstep > 0: # press on: every further blow asks for more
				cost *= 1.0 + HEAVY_RISE * hstep; n = str_[hstep]
				if qi < cost: hstep = 0; game.fx.fizzle(self); return
				hstep = (hstep + 1) % str_.size()
			elif chain == 0: n = str_[0]; hstep = 1
			elif chain <= (2 if d.light.size() > 3 else 1): n = h.early; hstep = 2
			else: n = h.late
			if sprinting: _dash = false
			chain = 0; qi = maxf(1.0, qi - cost); start_move(n)
		"azure", "crimson":
			_buf = ""
			if qi < d["cost_" + b]: game.fx.fizzle(self); return
			qi -= d["cost_" + b]; chain = 0; hstep = 0; start_move(b)
		"edge":
			_buf = ""
			if edge_cd > 0.0: return
			edge_cd = 5.0; start_move("edge")
		"execute": # beside a broken opponent this executes, otherwise it grabs
			_find_broken()
			if foe.st == S.REACT and foe.react == "broken":
				if dist() < 3.4 and foe.t > 0.12: _buf = ""; _begin_exec()
			else: _buf = ""; chain = 0; hstep = 0; start_move("grab")
		"surge":
			_buf = ""
			if essence < SURGE_COST: game.fx.fizzle(self); return
			essence -= SURGE_COST; chain = 0; hstep = 0; start_move("surge"); _banner("POWER SURGE", GOLD, 0.7)
		"swap":
			_buf = ""
			if swap_cd > 0.0: game.fx.fizzle(self); return
			var combo_ := st == S.ATTACK or ((chain > 0 or hstep > 0) and _chain_t > 0.0)
			swap_cd = SWAP_TIME; slot = 1 - slot; hstep = 0; stats.swaps = stats.get("swaps", 0) + 1
			qi = minf(d.qi, qi + d.qi * (1.0 if combo_ else SWAP_CALM))
			game.sfx.play("veil", position, 1.7); game.fx.flash(rig.chest_w, 1.1, tint); leave_ghost(0.3)
			if combo_: # the change is an attack of its own, and the string goes on from there
				var e: Dictionary = sets[slot]; start_move(e.draw); chain = (e.light.find(e.draw) + 1) % e.light.size()
			else:
				_wield(slot); _start_blend(0.16)
				if not can_act(): _to_move()
		"jump":
			_buf = ""; vy = JUMP_SPEED; air = 0.01; vel = want.limit_length(1.0) * d.run * 1.05
			_jump_flip = 1.0 if d.nimble and want.length() > 0.3 else 0.0
			if _jump_flip > 0.0 and want.dot(fwd()) < -0.4: _jump_flip = -1.0
			_enter(S.JUMP, 0.06); game.sfx.play("dodge", position, 0.85)

func _tick_attack(dt: float, want: Vector3) -> void:
	var first: float = mv.hits[0][0] if mv.hits.size() else 0.2
	var track: float = mv.get("track", first)
	if puppet and not locked: pass
	elif holding: _face(aim(), 6.0, dt)
	elif t < track: _face(aim(), 11.0 if t < first * 0.7 else 5.0, dt)
	if not _swung and not holding and t > first - 0.05:
		_swung = true; game.sfx.play(mv.sfx, position, randf_range(0.93, 1.08) * d.voice)
	vel = Vector3.ZERO
	if mv.has("go") and t >= mv.go[0] and t <= mv.go[1]:
		var sp: float = _go_d / (mv.go[1] - mv.go[0]) * (HOLD_RATE if holding else 1.0)
		var gap: float = dist() - (float(mv.get("near", d.get("near", 1.12))) + d.radius + foe.d.radius - 0.6)
		if to_foe().dot(fwd()) > 0.3 and foe.st != S.VEIL: sp = minf(sp, maxf(0.0, gap) / maxf(dt, 0.001))
		if rig.chain and gap < 0.0 and float(mv.get("near", d.near)) > 2.0: sp = maxf(-3.2, gap * 6.0) # makes room to swing
		vel = fwd() * sp
	if mv.has("side") and t >= mv.side[0] and t <= mv.side[1]: vel += Vector3(fwd().z, 0, -fwd().x) * (mv.side[2] / (mv.side[1] - mv.side[0]))
	if mv.has("grab") and t >= mv.grab[0] and t <= mv.grab[1] and not hit_i.has("grab") and dist() < mv.grab[2] * maxf(1.0, rig.s) and to_foe().dot(fwd()) > 0.5:
		foe.be_grabbed(self)
		if st != S.ATTACK: return
	if mv.has("surge") and t >= mv.surge and not hit_i.has("surge"):
		var bu: Array = mv.burst; var was := foe
		hit_i["surge"] = true; game.fx.ring(position + fwd() * 0.7, bu[0], GOLD); game.fx.flash(rig.tip, 1.6, GOLD); game.fx.dust(position, 0.8); game.fx.flash(rig.chest_w, 2.0, tint); game.sfx.play("quake", position); _shake(0.35); _pulse(0.6); leave_ghost(0.5)
		for e: Fighter in game.enemies(self):
			foe = e
			if to_foe().dot(fwd()) > -0.2 and dist() < bu[0] and foe.height() < 1.3: foe.take_hit(self, bu[1], bu[2], bu[3], "surge", foe.rig.chest_w)
		foe = was
	if mv.has("drink") and t >= mv.drink and not hit_i.has("drink"):
		hit_i["drink"] = true; game.fx.flash(rig.head_w, 0.9, tint); game.sfx.play("veil", position, 1.3)
		if not puppet: power = DRINK_CHARGES; qi = minf(d.qi, qi + 24.0)
	if mv.has("boom") and t >= mv.boom and not hit_i.has("boom"):
		hit_i["boom"] = true; var bp := rig.tip; game.fx.flash(bp, 3.2, Color(1.0, 0.42, 0.10), 0.3); game.fx.ring(position + fwd() * 0.9, 2.2, Color(1.0, 0.32, 0.06)); game.fx.sparks(bp, fwd(), 2.4, Color(1.0, 0.55, 0.18)); game.fx.dust(position + fwd() * 0.9, 0.8); game.sfx.play("quake", position, 1.2); _shake(0.45); _pulse(0.5)
	if mv.has("proj") and t >= mv.proj[0] and not hit_i.has("proj"):
		hit_i["proj"] = true; game.spawn_projectile(self, mv.proj[1])
	if mv.has("quake") and mv.hits.size() and t > mv.hits[-1][0] + 0.06 and not hit_i.has("q"):
		hit_i["q"] = true; _shake(mv.quake)
		if mv.quake >= 0.28: game.fx.dust(Vector3(rig.tip.x, 0.05, rig.tip.z), mv.quake); game.sfx.play("quake", position)
	if mv.has("area") and t >= mv.area[0] and not hit_i.has("area"):
		hit_i["area"] = true
		var c := position + fwd() * 1.3
		game.fx.ring(c, mv.area[1], Color(1.0, 0.25, 0.08)); game.fx.dust(c, 1.0)
		var was := foe
		for e: Fighter in game.enemies(self):
			foe = e
			if Vector2(foe.position.x - c.x, foe.position.z - c.z).length() < mv.area[1] and not _landed(0): foe.take_hit(self, mv.area[2], mv.area[3], "knock", mv.get("type", "normal"), foe.position + Vector3(0, 0.5, 0))
		foe = was
	if mv.has("rise") and t >= mv.rise and not hit_i.has("rise"): hit_i["rise"] = true; vy = mv.aerial
	if mv.has("mark") and t >= mv.mark[0] and not hit_i.has("mark"): hit_i["mark"] = true; game.field.plant(self, position + fwd() * mv.mark[1])
	if mv.has("ring") and t >= mv.ring and not hit_i.has("ring"): hit_i["ring"] = true; game.field.toll(self)
	if mv.has("double") and t >= mv.double and not hit_i.has("double"): hit_i["double"] = true; game.field.leave(self)
	if puppet: return # its owner decides what comes next
	if t >= mv.cancel and _buf != "" and air <= 0.0: _try_action(want)
	elif _buf == "surge" and essence >= SURGE_COST and air <= 0.0 and not mv.has("surge") and t > 0.05 and not _cutting(): _try_action(want)
	elif _buf == "swap" and swap_cd <= 0.0 and air <= 0.0 and mv.get("type", "") == "" and mv.hits.size() and t > mv.hits[-1][1] + 0.05: _try_action(want) # changing weapons skips the recovery
	elif t >= mv.cancel and air > 0.3 and _buf == "heavy" and move == "a1": _buf = ""; start_move("a2")
	elif air <= 0.0 and mv.get("type", "") == "" and t > 0.05 and _open_to_defend(first): # defence interrupts an attack at any point but the blow itself
		if _buf == "dodge": _try_action(want)
		elif guarding and guard_t < 0.3: chain = maxi(chain, 0); _enter(S.GUARD, 0.07)
	if st == S.ATTACK and t >= mv.dur: _to_move()

## How far the blade that struck has moved since the last step
func swing() -> Vector3: return rig.tip2 - _pt2 if left else rig.tip - _pt

func _blow() -> String:
	for h: Array in mv.hits: if t <= h[1]: return h[4]
	return ""
func _open_to_defend(first: float) -> bool:
	if holding: return true
	if mv.has("grab") or mv.has("drink"): return false # these are a commitment
	if mv.hits.is_empty(): return t > 0.3
	if t < first - 0.06: return not mv.get("armor", false) or t < first * 0.5
	for h: Array in mv.hits:
		if t >= h[0] - 0.06 and t <= h[1] + 0.02: return false
	return true

func _cutting() -> bool:
	if st != S.ATTACK: return false
	for i in mv.hits.size():
		if not hit_i.has(i) and t >= mv.hits[i][0] - 0.05 and t <= mv.hits[i][1]: return true
	return false

## Two blows of the same weight that meet at the same moment ring off each other, and both fighters flow on
func _clash(i: int, h: Array) -> void:
	clashed = Time.get_ticks_usec() / 1e6; foe.clashed = clashed
	game.net.begin(self); _do_clash(i, h); game.net.commit(self, foe)
func _do_clash(i: int, h: Array) -> void:
	_land(i)
	var his: Fighter = foe.foe; foe.foe = self
	for k in foe.mv.hits.size(): if foe.t >= foe.mv.hits[k][0] - 0.05 and foe.t <= foe.mv.hits[k][1]: foe._land(k)
	foe.foe = his
	var at := rig.tip.lerp(foe.rig.tip, 0.5); var n := -to_foe()
	game.sfx.play("clash%d" % randi_range(1, 3), at); game.fx.sparks(at, Vector3.UP, 1.5, Color(1.0, 0.85, 0.55)); game.fx.flash(at, 1.1, Color(1.0, 0.9, 0.7)); _shake(0.16); _pulse(0.25)
	qi = maxf(1.0, qi - 3.0); foe.qi = maxf(1.0, foe.qi - 3.0); stats.clashes = stats.get("clashes", 0) + 1; _hitstop(foe, 0.10)
	if h[4] != "light" or i == mv.hits.size() - 1: do_react("clash"); foe.do_react("clash"); vel = n * 3.5; foe.vel = -n * 3.5

## Bending under a high swing right now
func ducking() -> bool: return st == S.ATTACK and mv.has("low") and t >= mv.low[0] and t <= mv.low[1]

## Swept blade (or kicking leg) against the opponent's body capsule
func _sweep() -> void:
	if not game.teams: _sweep_foe(); return
	var was := foe; var m := move
	for e: Fighter in game.enemies(self):
		foe = e; _share = 1.0 if e == was else 0.6; _sweep_foe()
		if st != S.ATTACK or move != m: break # parried
	foe = was; _share = 1.0
	if st == S.ATTACK: game.siege.strike(self)
func _sweep_foe() -> void:
	for i in mv.hits.size():
		var h: Array = mv.hits[i]
		if t < h[0] or t > h[1] + 0.02 or _landed(i): continue
		var up := foe.height()
		var lo := foe.position + Vector3(0, 0.15 + up, 0)
		var hi := foe.position + Vector3(0, (SWAY_TOP if foe.ducking() else 1.72 * foe.rig.s) + up, 0)
		var limb: String = h[5] if h.size() > 5 else "r"
		for part: String in (["r", "l"] if limb == "b" else [limb]): if _sweep_part(i, h, part, lo, hi): break
func _sweep_part(i: int, h: Array, part: String, lo: Vector3, hi: Vector3) -> bool:
		var leg := {lf = 0, rf = 1}.get(part, -1) as int; var l2 := part == "l"; var body := part == "body"
		var b0: Vector3 = (_pb2 if l2 else _pb) if leg < 0 else _pk[leg]; var b1: Vector3 = (rig.base2 if l2 else rig.base) if leg < 0 else rig.knee_w[leg]
		var t0: Vector3 = (_pt2 if l2 else _pt) if leg < 0 else _pf[leg]; var t1: Vector3 = (rig.tip2 if l2 else rig.tip) if leg < 0 else rig.foot_w[leg]
		if body: b0 = position + Vector3(0, 0.95 * rig.s, 0); b1 = b0 + fwd() * 0.35; t0 = rig.chest_w; t1 = t0 + fwd() * 0.35
		if foe.downed(): return true
		var thick := 0.26 if leg >= 0 or body else (0.16 if rig.fists else 0.10 + float(d.get("girth", 0.0)))
		for k in 5:
			var f := k / 4.0
			var pts := Geometry3D.get_closest_points_between_segments(b0.lerp(b1, f), t0.lerp(t1, f), lo, hi)
			if pts[0].distance_to(pts[1]) < foe.d.radius + thick:
				left = l2
				if foe.puppet: hit_i[i] = true; return true # their PC decides whether this landed
				if h[4] != "launch" and mv.get("type", "") == "" and foe.attack_type() == "normal" and foe._cutting() and (h[4] == "light") == (foe._blow() == "light") and foe.fwd().dot(-to_foe()) > 0.3: _clash(i, h); return true
				_land(i)
				foe.take_hit(self, h[2] * _share * (CLOSE_LOSS if rig.chain and leg < 0 and dist() < CLOSE else 0.82 if d.get("crowded", false) and leg < 0 and dist() < CLOSE else 1.0), h[3], h[4], mv.get("type", "normal"), pts[0].lerp(pts[1], 0.4))
				return true
		var pd: Dictionary = game.field.double_of(foe)
		if not pd.is_empty():
			for k in 3:
				var f := k / 2.0; var pts := Geometry3D.get_closest_points_between_segments(b0.lerp(b1, f), t0.lerp(t1, f), pd.p + Vector3(0, 0.15, 0), pd.p + Vector3(0, 1.72 * pd.s, 0))
				if pts[0].distance_to(pts[1]) < 0.36 + thick: _land(i); game.field.burst(pd, self); return true
		return false

## A grab goes through guard and parry. Anyone dodging, in the air or in the middle of an attack slips it.
func be_grabbed(att: Fighter) -> void:
	var was := foe; foe = att; _be_grabbed(att)
	if game.teams and not tied(): foe = was
func _be_grabbed(att: Fighter) -> void:
	if puppet or invuln > 0.0 or game.phase != "fight" or air > 0.2: return
	if st == S.ATTACK and mv.has("grab") and t <= mv.grab[1]: # both reached at once: they shove each other off
		clashed = Time.get_ticks_usec() / 1e6; att.clashed = clashed; game.net.begin(att); game.sfx.play("thud", position); _shake(0.12)
		var n := -to_foe(); do_react("clash"); att.do_react("clash"); vel = n * 4.0; att.vel = -n * 4.0; game.net.commit(att, self); return
	var open := st == S.MOVE or st == S.GUARD or (st == S.ATTACK and threat() > 90.0 and not mv.has("surge")) or (st == S.REACT and (react.begins_with("parry") or react.begins_with("blockstun") or react in ["clash", "land"]))
	if not open: return
	game.net.begin(att); att.hit_i["grab"] = true; att.stats.grabs = att.stats.get("grabs", 0) + 1; react = "grabbed"; _enter(S.HELD, 0.08); vel = Vector3.ZERO; chain = 0; _buf = ""; guarding = false; holding = false
	game.sfx.play("thud", position, 1.15); game.fx.flash(rig.chest_w, 0.9, Color(1.0, 0.82, 0.4)); _shake(0.15); _banner("GRABBED", Color(1.0, 0.82, 0.4), 0.7)
	att.enter_throw(); game.net.commit(att, self)
func enter_throw() -> void:
	_wield(_for("throw")); move = "throw"; mv = d.moves.throw; hit_i = {}; _hit_on = {}; holding = false; vel = Vector3.ZERO; _buf = ""; gain(9.0); _enter(S.EXEC, 0.08)
	yaw = atan2(foe.position.x - position.x, foe.position.z - position.z)
## While being thrown, the victim is swung around by whoever holds them
func _carried(dt: float) -> bool:
	if st != S.HELD or foe.st != S.EXEC or not foe.mv.has("carry"): return false
	var m: Dictionary = foe.mv; vel = Vector3.ZERO; vy = 0.0
	position = game.clamp_pos(position.lerp(foe.position + foe.fwd() * (m.carry * maxf(1.0, foe.rig.s)), 1.0 - exp(-24.0 * dt))); yaw = foe.yaw + PI
	if m.has("lift"):
		for i in m.lift.size() - 1:
			var a: Array = m.lift[i]; var b: Array = m.lift[i + 1]
			if foe.t >= a[0] and foe.t <= b[0]: air = lerpf(a[1], b[1], smoothstep(0.0, 1.0, (foe.t - a[0]) / (b[0] - a[0])))
	return true

func take_hit(att: Fighter, dmg: float, qd: float, kind: String, type: String, at: Vector3, ranged := false) -> void:
	if puppet: return
	if st == S.DEAD or st == S.VEIL or st == S.HELD or st == S.EXEC or invuln > 0.0 or downed() or game.phase != "fight": return
	var was := foe; foe = att; hurt_by = att
	game.net.begin(att); _take_hit(att, dmg, qd, kind, type, at, ranged); game.net.commit(att, self)
	if game.teams and not tied(): foe = was
func _take_hit(att: Fighter, dmg: float, qd: float, kind: String, type: String, at: Vector3, ranged: bool) -> void:
	if st == S.DODGE and t >= DODGE_IFRAMES[0] and t <= DODGE_IFRAMES[1]: return
	if not ranged and att.d.get("power", "") == "drink" and att.power >= 1.0: att.power -= 1.0; dmg *= DRINK_BONUS; qd *= DRINK_BONUS; game.fx.flash(at, 0.8, att.tint)
	var toxic: bool = att.d.get("power", "") == "venom"
	var front := fwd().dot((att.position - position).normalized()) > 0.05
	var n := (position - att.position).normalized()
	if guarding and front and (st == S.GUARD or (st == S.REACT and (react.begins_with("blockstun") or react.begins_with("parry") or react == "clash"))) and not type in ["crimson", "surge"]:
		if guard_t <= (PARRY_FLOW if _flow > 0.0 else PARRY_WINDOW) or (ranged and _volley > 0.0):
			if toxic: att.power = 0.0
			var plain := _plain_t > 0.0; _plain_t = 0.0
			stats.parries += 1; gain(16.0 if not plain else 4.0); _parry_i = (_parry_i + 1) % 3; var pn: String = ["parry", "parry_b", "parry_c"][_parry_i]; qi = minf(d.qi, qi + (14.0 if not plain else 0.0)); guard_t = 99.0; guard_gap = 9.0; _flow = PARRY_FLOW_TIME # that press is spent: the next blow needs its own
			game.sfx.play("parry", at); game.fx.sparks(at, n, 1.6, Color(0.65, 0.85, 1.0)); game.fx.flash(at, 1.3, Color(0.7, 0.88, 1.0)); _shake(0.12)
			if ranged: _volley = VOLLEY; do_react(pn); return
			if not plain: att.qi -= 16.0 if type == "normal" else 34.0
			else: att.qi = maxf(1.0, att.qi - 6.0)
			if type == "azure": _veil(); return
			do_react(pn); vel = n * 1.6; _hitstop(att, 0.09)
			if att.qi <= 0.0: att._break(self)
			elif kind == "hook": att.do_react("hooked"); att.vel = n * pull_speed(); vel = Vector3.ZERO; _banner("PULLED IN", tint, 0.7) # the chain works both ways
			elif not plain and (kind != "light" or att.chain == 0): att.do_react("recoil")
			return
		stats.blocks += 1; att.heat_up(4.0); guard_gap = 9.0 # the next press counts, however soon
		if toxic: att.power = 0.0
		qi -= qd * (1.9 if type == "azure" else 1.0) * float(d.get("shield", 1.0)); hp = maxf(1.0, hp - dmg * 0.06)
		game.sfx.play("clash%d" % randi_range(1, 3), at, randf_range(0.92, 1.1)); game.fx.sparks(at, n, 0.8, Color(1.0, 0.72, 0.35))
		vel = n * (3.6 if kind == "light" else 6.0)
		if qi <= 0.0: _break(att); return
		do_react("hit_heavy" if type == "azure" else ["blockstun", "blockstun_b", "blockstun_c"].pick_random()); guarding = type != "azure"
		_hitstop(att, 0.05); return
	# clean hit
	guard_gap = 9.0; _hurt_t = BREAK_MEMORY
	if st == S.ATTACK and mv.has("surge") and t < mv.surge + 0.10 and not type in ["crimson", "surge"]: # nothing ordinary stops a surge
		dmg *= SURGE_GUARD; hp -= dmg; game.fx.sparks(at, n, 0.9, GOLD); game.sfx.play("clash1", at, 0.8); _hitstop(att, 0.04); _after_damage(att, dmg); return
	if kind == "light" and d.armor and st == S.ATTACK and mv.get("armor", false) and not ranged and not holding and not (d.get("crowded", false) and dist() < CLOSE): # Shi Gu has no room to brace up close
		dmg *= 0.75; hp -= dmg; game.fx.sparks(at, n, 0.7, Color(1, 0.6, 0.3)); game.sfx.play("clash1", at, 0.7); _hitstop(att, 0.04); _after_damage(att, dmg); return
	var mult := 1.0
	if (st == S.REACT and react in ["veiled", "recoil"]) or att.mv.has("back"): mult = 1.25
	mult *= maxf(0.55, 1.0 - 0.06 * att.combo)
	dmg *= mult; hp -= dmg; qi = maxf(0.0, qi - qd * 0.35); att.qi = minf(att.d.qi, att.qi + qd * 0.55)
	var heavy := kind != "light"; att.gain(5.0 if not heavy else 9.0); gain(2.0)
	if toxic and poison <= 0.0:
		att.power = minf(100.0, att.power + (VENOM_HEAVY if heavy else VENOM_LIGHT))
		if att.power >= 100.0: att.power = 0.0; poison = VENOM_TIME; _banner("VENOM TAKES HOLD", att.tint, 0.9); game.fx.flash(rig.chest_w, 1.8, att.tint); game.sfx.play("veil", at, 0.7)
	game.sfx.play("hit_heavy" if heavy else "hit%d" % randi_range(1, 3), at, randf_range(0.93, 1.07))
	game.fx.ink(at, n + Vector3(0, 0.3, 0), 1.3 if heavy else 0.8, Color(0.22, 0.004, 0.006)); game.fx.sparks(at, n, 0.35, Color(1, 0.8, 0.5)); game.fx.slash_mark(at, att)
	_shake(0.28 if heavy else 0.1); _hitstop(att, 0.13 if heavy else 0.065)
	glow = Color(1.0, 0.75, 0.62, 0.28)
	if air > 0.3 and kind == "light": kind = "launch"
	vel = n * ({light = 2.2 * float(att.d.get("push", 1.0)), heavy = 5.0, launch = 2.6, knock = 7.5, hook = -pull_speed()}[kind]); att.heat_up(8.0 if not heavy else 13.0)
	yaw = lerp_angle(yaw, atan2(-n.x, -n.z), 0.6)
	var cut_ := att.swing(); var side := cut_.x * att.fwd().z - cut_.z * att.fwd().x
	if type == "crimson": _slowmo(0.35, 0.35)
	do_react({light = "hit_l" if side < 0 else "hit_r", heavy = "hit_heavy", launch = "launch", knock = "knock", hook = "hooked"}[kind])
	_after_damage(att, dmg)

## Speed that carries someone on a chain up to arm's length of the other
func pull_speed() -> float: return sqrt(32.0 * maxf(0.2, dist() - 1.45))
func heat_up(a: float) -> void: if d.get("power", "") == "heat": power = minf(100.0, power + a); _cool = 3.5

## Essence fills by fighting well and pays for a Power Surge
func gain(a: float) -> void: essence = minf(ESSENCE_MAX, essence + a)

func _after_damage(att: Fighter, dmg: float) -> void:
	att.combo += 1; att.combo_t = 1.4; att.stats.hits += 1; att.stats.dmg += dmg; combo_t = 0.5
	if game._dev == "--sim": var by: Dictionary = game.by.get_or_add(att.d.name, {}); var key := "%d %s" % [att._held + 1, att.move]; by[key] = by.get(key, 0) + roundi(dmg)
	if game.training and hp < d.hp * 0.05: hp = d.hp
	if hp <= 0.0: _die(att)

func _die(att: Fighter) -> void:
	hp = 0.0; react = "death"; _enter(S.DEAD, 0.06); vel = -to_foe() * 2.0
	game.sfx.play("gong", position); game.on_ko(att, self)

func _break(att: Fighter) -> void:
	qi = 0.0; att.stats.breaks += 1; do_react("broken"); game.sfx.play("guard_break", position); game.fx.flash(rig.chest_w, 2.2, Color(1.0, 0.75, 0.3)); game.fx.sparks(rig.chest_w, -to_foe(), 2.0, Color(1, 0.8, 0.4))
	_shake(0.35); _slowmo(0.35, 0.4); _banner("GUARD BROKEN", Color(1.0, 0.78, 0.35), 1.1); vel = -to_foe() * 4.0

func _hitstop(o: Fighter, s: float) -> void: stop = s; o.stop = s

func _perfect_dodge() -> void:
	game.net.begin(foe); _do_perfect_dodge(); game.net.commit(foe, self)
func _do_perfect_dodge() -> void:
	var ty := foe.attack_type()
	if ty == "azure" or ty == "crimson": _veil()
	else:
		qi = minf(d.qi, qi + 12.0); _slowmo(0.4, 0.22); game.fx.flash(rig.chest_w, 0.9, tint); leave_ghost(0.4)

## Veilstep: vanish, reappear behind the attacker while they are wide open
func _veil() -> void:
	game.net.begin(foe); _do_veil(); game.net.commit(foe, self)
func _do_veil() -> void:
	stats.veils += 1; gain(30.0); air = 0.0; vy = 0.0; leave_ghost(0.7); game.fx.ink(rig.chest_w, Vector3.UP, 1.0, Color(0.03, 0.04, 0.06)); game.sfx.play("veil", position)
	rig.visible = false; _back = true; _enter(S.VEIL, 0.0); chain = 0; hstep = 0; qi = minf(d.qi, qi + 25.0); _buf = ""; vel = Vector3.ZERO
	foe.do_react("veiled"); foe.stop = 0.0
	_slowmo(0.28, 0.55); _banner("VEILSTEP", tint, 0.8); _pulse(1.0)

func clear_ghosts() -> void:
	for k in _ghosts.size(): _ghosts[k].visible = false; _ghost_t[k] = 0.0
func leave_ghost(life: float) -> void:
	if _ghosts.size() < 3 and _ghosts.size() <= _ghost_i:
		var g: Node3D = load("res://assets/models/%s.glb" % d.model).instantiate(); game.add_child(g)
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/ghost.gdshader"); m.set_shader_parameter("tint", tint)
		for mi: MeshInstance3D in g.find_children("*", "MeshInstance3D", true, false):
			mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.lod_bias = 0.35; mi.extra_cull_margin = 1.0
		_ghosts.append(g); _ghost_t.append(0.0); g.set_meta("mat", m); g.set_meta("sk", g.find_children("*", "Skeleton3D", true, false)[0])
	var k := _ghost_i % _ghosts.size(); _ghost_i = (_ghost_i + 1) % 3
	var gh := _ghosts[k]; var s2: Skeleton3D = gh.get_meta("sk")
	for i in rig.sk.get_bone_count(): s2.set_bone_pose(i, rig.sk.get_bone_pose(i))
	gh.global_transform = rig.model.global_transform; gh.visible = true; _ghost_t[k] = life; gh.set_meta("life", life)

func _ghost_tick(dt: float) -> void:
	for k in _ghosts.size():
		if _ghost_t[k] > 0.0:
			_ghost_t[k] -= dt; (_ghosts[k].get_meta("mat") as ShaderMaterial).set_shader_parameter("alpha", clampf(_ghost_t[k] / float(_ghosts[k].get_meta("life")), 0, 1))
			if _ghost_t[k] <= 0.0: _ghosts[k].visible = false
	_ghost_next -= dt
	if _ghost_next <= 0.0 and ((st == S.DODGE and t < 0.2) or (st == S.ATTACK and mv.get("type", "") != "" and vel.length() > 3.0)):
		_ghost_next = 0.075; leave_ghost(0.28)

func _begin_exec() -> void:
	game.net.begin(foe); stats.execs += 1; _wield(_for("execute")); move = "execute"; mv = d.moves.execute; hit_i = {}; _hit_on = {}; _enter(S.EXEC, 0.1)
	foe.foe = self; foe.react = "held"; foe._enter(S.HELD, 0.12); foe.vel = Vector3.ZERO; foe.holding = false
	yaw = atan2(foe.position.x - position.x, foe.position.z - position.z); foe.yaw = yaw + PI
	game.start_exec_cam(self); _banner("EXECUTION", Color(0.95, 0.2, 0.15), 1.2); game.net.commit(foe, self)

func _tick_exec(dt: float) -> void:
	vel = Vector3.ZERO
	var want := foe.position - to_foe() * 1.55 * maxf(1.0, rig.s)
	if mv.has("turn") and t >= mv.turn[0] and t <= mv.turn[1]: yaw = wrapf(yaw + deg_to_rad(mv.turn[2]) * dt / (mv.turn[1] - mv.turn[0]), -PI, PI)
	var thrown := move.begins_with("throw")
	if mv.has("follow") and not puppet and t >= mv.follow[0] and t <= mv.follow[1] and _buf in ["light", "heavy"]: # keep hold and carry on
		move = "throw_l" if _buf == "light" else "throw_h"; mv = d.moves[move]; hit_i = {}; _hit_on = {}; _buf = ""; _enter(S.EXEC, 0.08); return
	if not thrown and t < mv.exec[0][0]: position = position.lerp(want, 1.0 - pow(0.0005, dt))
	for i in mv.exec.size():
		var e: Array = mv.exec[i]
		if t >= e[0] and not hit_i.has(i):
			game.net.begin(foe); hit_i[i] = true; game.sfx.play("swing_heavy", position)
			var at := foe.rig.chest_w; var n := -foe.to_foe()
			foe.hp -= e[1]; stats.dmg += e[1]; heat_up(7.0); combo += 1; combo_t = 2.0
			game.sfx.play("hit_heavy", at); game.fx.ink(at, n + Vector3(0, 0.4, 0), 0.6 if thrown else 1.6, Color(0.24, 0.004, 0.006)); game.fx.sparks(at, n, 0.8, Color(1, 0.8, 0.5)); foe.glow = Color(1, 0.75, 0.62, 0.35)
			_shake(0.3); stop = 0.05 if thrown else 0.12; foe.stop = stop
			if i == mv.exec.size() - 1:
				if thrown:
					foe.air = 0.0; foe.qi = maxf(1.0, foe.qi - 18.0); game.fx.dust(foe.position + Vector3(0, 0.05, 0), 0.5); game.sfx.play("thud", foe.position)
					if mv.has("quake"): _shake(mv.quake); game.sfx.play("quake", foe.position)
				else: _slowmo(0.25, 0.5); game.end_exec_cam()
				if foe.hp <= 0.0 and not game.training: foe._die(self)
				else: foe.hp = maxf(foe.hp, 1.0); foe.qi = foe.qi if thrown else foe.d.qi * 0.6; foe.vel = n * 7.0; foe.do_react("knock")
			else: foe._start_blend(0.05); foe.t = 0.0; foe._vel_p[Rig.CPIT] -= 260.0; foe._vel_p[Rig.CYAW] += 300.0 * (1.0 if i % 2 == 0 else -1.0)
			game.net.commit(foe, self)
	if t >= mv.dur: _to_move()

# --- animation -----------------------------------------------------------------
func _snap_pose() -> void:
	for i in Rig.N: _goal[i] = _stance[i]; _pose[i] = _stance[i]; _prev[i] = _stance[i]; _out[i] = _stance[i]; _vel_p[i] = 0.0
	_cont = false; _blend_len = 0.0; _feet_s = [{}, {}]

## Every channel is pulled along by a spring, so momentum carries from one move into the next and stops settle instead of freezing
func _springs(dt: float) -> void:
	if dt <= 0.0: return
	var k := 1.0
	if _blend_len > 0.0:
		_blend += dt; k = clampf(_blend / _blend_len, 0, 1)
		if k >= 1.0: _blend_len = 0.0
	var soft := 4.2 / maxf(_blend_len, 0.02); var h := dt * 0.5
	for i in Rig.N:
		var g := _goal[i]; var y := _pose[i]; var turn := i in Rig.ANGLES
		if turn: y = g + wrapf(y - g, -180.0, 180.0)
		var td := 0.0
		if _cont: td = (wrapf(g - _prev[i], -180.0, 180.0) if turn else g - _prev[i]) / dt
		var w := lerpf(minf(soft, _w[i]), _w[i], k) if k < 1.0 else _w[i]
		w = minf(w, 0.9 / h)
		var v := _vel_p[i]
		for n in 2:
			v += (w * w * (g - y) + 2.0 * _z[i] * w * (td - v)) * h
			y += v * h
		_pose[i] = y; _vel_p[i] = v; _prev[i] = g
	_cont = true

## Feet stay where they are planted and take a real step when the body has moved on
func _feet(dt: float) -> void:
	for i in Rig.N: _out[i] = _pose[i]
	_out[Rig.AIR] = maxf(0.0, _pose[Rig.AIR]); _out[Rig.L2H] = clampf(_pose[Rig.L2H], 0, 1)
	var rot := yaw + deg_to_rad(_pose[Rig.SPIN]); var b := Basis(Vector3.UP, rot); var s: float = rig.s
	var loose := _pose[Rig.AIR] + air > 0.04 or absf(wrapf(_pose[Rig.FLIP], -180, 180)) > 15.0 or absf(wrapf(_pose[Rig.TILT], -180, 180)) > 30.0 or _pose[Rig.HPIT] < -30.0 or _pose[Rig.HPIT] > 40.0 or st == S.DODGE or ((st == S.MOVE or st == S.GUARD) and vel.length() > 0.7)
	for i in 2:
		var o := Rig.LFX if i == 0 else Rig.RFX
		var want := position + b * Vector3(_pose[o] * s, 0, _pose[o + 1] * s); var wy := rot + deg_to_rad(_pose[o + 3])
		var f: Dictionary = _feet_s[i]
		if f.is_empty(): f.merge({off = Vector3.ZERO, yo = 0.0, u = 1.0, from = Vector3.ZERO, yf = 0.0, at = want, ya = wy})
		var lift := maxf(0.0, _pose[o + 2])
		if loose or lift > 0.05:
			f.off *= exp(-15.0 * dt); f.yo *= exp(-15.0 * dt); f.u = 1.0
		elif f.u < 1.0:
			f.u = minf(1.0, f.u + dt / 0.14); var e := 1.0 - smoothstep(0.0, 1.0, f.u)
			f.off = f.from * e; f.yo = f.yf * e; lift += sin(f.u * PI) * (0.05 + 0.13 * (f.from as Vector3).length())
			if f.u >= 1.0 and st != S.SCENE: game.sfx.play("step%d" % randi_range(1, 3), position, randf_range(0.95, 1.15) * d.voice)
		else:
			f.off = f.at - want; f.off.y = 0.0; f.yo = wrapf(f.ya - wy, -PI, PI)
			var l: float = (f.off as Vector3).length(); var other: Dictionary = _feet_s[1 - i]
			if ((l > 0.15 or absf(f.yo) > 0.55) and (other.is_empty() or other.u >= 1.0)) or l > 0.42:
				f.off = (f.off as Vector3).limit_length(0.6); f.from = f.off; f.yf = f.yo; f.u = 0.0
		f.at = want + f.off; f.ya = wy + f.yo
		var lo: Vector3 = b.inverse() * (f.off as Vector3) / s
		_out[o] += lo.x; _out[o + 1] += lo.z; _out[o + 2] = lift; _out[o + 3] += rad_to_deg(f.yo)

func _update_pose(dt: float) -> void:
	_idle += dt
	var look := foe.rig.head_w if foe and foe.rig else position + fwd() * 3 + Vector3(0, 1.5, 0)
	if not locked and st != S.EXEC: look = position + fwd() * 4.0 + Vector3(0, 1.5 * rig.s, 0)
	if gaze != Vector3.ZERO: look = gaze
	match st:
		S.MOVE, S.GUARD: _locomotion(dt)
		S.ATTACK, S.EXEC:
			Moves.sample(_curves[move], t, _goal)
			if holding: # coil deeper, straining to let go
				var c := smoothstep(0.0, HOLD_MAX, _held_t); var q := sin(_held_t * 46.0) * (0.4 + c)
				_goal[Rig.HY] -= 0.09 * c; _goal[Rig.HZ] -= 0.10 * c; _goal[Rig.CPIT] += 7.0 * c; _goal[Rig.CYAW] -= 12.0 * c; _goal[Rig.CROL] += q * 1.3; _goal[Rig.RH] += q * 0.006; _goal[Rig.BEL] += q * 1.6 + 8.0 * c; _goal[Rig.LBEL] += 8.0 * c - q * 1.6
		S.REACT, S.HELD, S.DEAD, S.SCENE:
			_goal = Moves.sample(_curves["@" + react], t, _goal)
			if rig.canopy and (react.begins_with("blockstun") or react.begins_with("parry")): _goal[Rig.LEN] = 1.0; _goal[Rig.BAZ] = 4.0; _goal[Rig.BEL] = 12.0; _goal[Rig.RAZ] = -14.0
			if st == S.SCENE and gaze != Vector3.ZERO: # never stands frozen while on show
				var q := smoothstep(0.3, 1.6, t); var a := _idle * 1.9
				if rig.chain and react == "show": _goal[Rig.BEL] += maxf(0.0, t - 1.6) * 330.0
				_goal[Rig.HX] += sin(a * 0.5) * 0.03 * q; _goal[Rig.HY] -= (0.5 + 0.5 * sin(a)) * 0.022 * q; _goal[Rig.CYAW] += sin(a * 0.5 + 0.6) * 5.0 * q; _goal[Rig.CPIT] += sin(a) * 1.8 * q; _goal[Rig.RH] += sin(a + 0.5) * 0.018 * q; _goal[Rig.LH] += sin(a + 0.9) * 0.018 * q; _goal[Rig.BEL] += sin(a * 0.5) * 5.0 * q; _goal[Rig.BAZ] += cos(a * 0.5) * 5.0 * q; _goal[Rig.LBEL] += sin(a * 0.5 + 1.0) * 5.0 * q
		S.DODGE: _dodge_pose(); _fit_pose()
		S.JUMP: _jump_pose(); _fit_pose()
		S.VEIL:
			for i in Rig.N: _goal[i] = _stance[i]
			_goal[Rig.HY] = -0.35; _goal[Rig.CPIT] = 24
	_springs(dt); _feet(dt); _voice(dt)
	rig.wind = game.wind
	var shake_ := Vector3.ZERO
	if stop > 0.0 and st == S.REACT: shake_ = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * 0.018
	rig.offset = shake_ + Vector3(0, air, 0)
	rig.apply_pose(_out, look, dt)
	if rig.visible: game.fx.trail(self, st == S.ATTACK or st == S.EXEC or (st == S.SCENE and gaze != Vector3.ZERO and t < 1.15), _trail_heat())
	rig.set_flash(glow)
	if d.has("power"):
		if not puppet and d.power == "heat": _cool -= dt; if _cool < 0.0 and power < 100.0: power = maxf(0.0, power - 5.0 * dt)
		rig.set_heat(0.30 + power * 0.013 + (0.35 * sin(_idle * 9.0) + 0.35 if power >= 100.0 else 0.0) if d.power == "heat" else (0.35 + power * 0.011 if d.power == "venom" else 0.4 + power * 0.4))
	if poison > 0.0 and dt > 0.0:
		_drip -= dt
		if _drip <= 0.0: _drip = 0.22; game.fx.ink(rig.chest_w + Vector3(randf_range(-0.2, 0.2), randf_range(-0.5, 0.4), randf_range(-0.2, 0.2)), Vector3.UP, 0.35, Color(0.10, 0.34, 0.03))
	if rig.prop: rig.prop.visible = st in [S.ATTACK, S.SCENE] and _prop_shown()

## Mouths open to shout into a heavy blow, and when one lands
func _voice(dt: float) -> void:
	var j := 0.0
	match st:
		S.ATTACK, S.EXEC:
			for h in mv.get("hits", []):
				if h[4] != "light" or mv.has("back"): j = maxf(j, smoothstep(h[0] - 0.12, h[0], t) * (1.0 - smoothstep(h[1], h[1] + 0.25, t)) * (1.0 if mv.get("type", "normal") != "normal" else 0.7))
			if mv.has("surge"): j = 1.0 - smoothstep(mv.surge + 0.1, mv.surge + 0.6, t)
		S.REACT, S.HELD: if react.begins_with("hit") or react in ["launch", "knock", "hooked", "grabbed", "broken"]: j = 0.9 * (1.0 - smoothstep(0.05, 0.5, t))
		S.DEAD: j = 0.45
	rig.jaw = lerpf(rig.jaw, j, 1.0 - exp(-22.0 * dt))

## The flask is in the left hand only while a move says so
func _prop_shown() -> bool:
	var m: Dictionary = mv if st == S.ATTACK else d.get(react, {})
	return m.has("prop") and t >= m.prop[0] and t <= m.prop[1]

func _trail_heat() -> Color:
	var ty: String = mv.get("type", "")
	if ty == "surge" or mv.has("back"): return GOLD * 1.5 if ty == "surge" else tint * 1.6
	if ty == "azure": return Color(0.25, 0.6, 1.0)
	if ty == "crimson": return Color(1.0, 0.12, 0.05)
	if power >= 1.0 and d.get("power", "") == "drink": return tint * 1.3
	return d.trail

func _locomotion(dt: float) -> void:
	var lf := fwd(); var ls := Vector3(lf.z, 0, -lf.x)
	_lv = _lv.lerp(Vector2(vel.dot(ls), vel.dot(lf)), 1.0 - exp(-14.0 * dt))
	_gw = move_toward(_gw, 1.0 if st == S.GUARD else 0.0, dt / 0.06)
	_sw = move_toward(_sw, 1.0 if sprinting else 0.0, dt / 0.18)
	var sp := _lv.length()
	var w := smoothstep(0.15, 1.6, sp)
	var g := smoothstep(0, 1, _gw)
	var a3 := (vel - _pv) / maxf(dt, 0.001) if dt > 0.0 else Vector3.ZERO; _pv = vel
	_acc = _acc.lerp(Vector2(a3.dot(ls), a3.dot(lf)).limit_length(30.0), 1.0 - exp(-12.0 * dt))
	var run := maxf(_sw, 0.42 * w * clampf(_lv.y / maxf(sp, 0.01), 0, 1) * (1.0 - g))
	for i in Rig.N: _goal[i] = lerpf(lerpf(_stance[i], _guard[i], g), _sprint[i], run)
	var s: float = rig.s
	# the feet follow a recorded walk that turns into a recorded run; one cycle covers exactly the ground a planted foot passes over
	var jog := smoothstep(2.2, 4.6, sp); var stride := minf(0.24 + sp * 0.066, 0.66)
	var back := -1.0 if _lv.y < -0.35 * sp else 1.0
	var old := _phase
	_phase += dt * TAU * sp / (2.0 * stride * s / lerpf(0.60, 0.40, jog)) * back
	if sp > 0.6 and floori(old / PI) != floori(_phase / PI): game.sfx.play("step%d" % randi_range(1, 3), position, randf_range(0.9, 1.1) * d.voice)
	var dir := _lv / maxf(sp, 0.01); var along := absf(dir.y)
	var G := func(k: String, ph := 0.0) -> float: return lerpf(Motion.gait("walk", k, _phase + ph), Motion.gait("jog", k, _phase + ph), jog)
	for side in 2:
		var k := "l" if side == 0 else "r"; var o := Rig.LFX if side == 0 else Rig.RFX
		var bx: float = (0.11 if side == 0 else -0.11) * d.radius / 0.36
		var fz: float = G.call(k + "fz"); var up: float = G.call(k + "fl")
		_goal[o] = lerpf(_goal[o], bx * lerpf(1.5, 0.8, along) + dir.x * stride * fz * 0.62, w)
		_goal[o + 1] = lerpf(_goal[o + 1], along * stride * (fz - 0.18 * jog * back) + (0.13 if side == 0 else -0.13) * (1.0 - _sw) * (1.0 - 0.7 * along), w)
		_goal[o + 2] = w * up * lerpf(1.7, 1.15 + 0.6 * _sw, jog) * lerpf(1.2, 1.0, along)
		_goal[Rig.LFP if side == 0 else Rig.RFP] = w * along * G.call(k + "fp") * (0.8 if back > 0.0 else 0.35)
		_goal[o + 3] = lerpf(_goal[o + 3], (_goal[o + 3] * 0.45) * (1.0 - _sw) + dir.x * 20.0 * dir.y, w)
	_goal[Rig.HX] += w * G.call("hx") * (1.0 - _sw * 0.5) * 1.3
	_goal[Rig.HY] += w * (-0.045 + 1.15 * G.call("hy"))
	_goal[Rig.HPIT] += dir.y * minf(sp, 5.0) * 2.0 * w + w * G.call("hpit")
	_goal[Rig.CPIT] += dir.y * minf(sp, 5.0) * 2.6 * w + w * G.call("cpit") * 1.4
	_goal[Rig.HROL] += -dir.x * minf(sp, 4.0) * 1.6 * w + w * G.call("hrol") * 1.5; _goal[Rig.CROL] += w * G.call("crol") * 1.4
	_goal[Rig.HYAW] += w * along * 1.25 * G.call("hyaw"); _goal[Rig.CYAW] += w * along * 1.0 * G.call("cyaw")
	# the free arm swings against the leg, the armed one a little
	var free := 1.0 - _goal[Rig.L2H]; var sw_l: float = G.call("lsw") * lerpf(1.3, 2.4, jog) * w * along * free; var sw_r: float = G.call("rsw") * lerpf(0.5, 1.1, jog) * w * along
	_swing_hand(Rig.LAZ, sw_l); _swing_hand(Rig.RAZ, sw_r)
	_goal[Rig.LH] += absf(sw_l) * 0.35; _goal[Rig.BEL] += w * 26.0 * G.call("hy") * 4.0
	var br := sin(_idle * 2.1) * (1.0 - w)
	_goal[Rig.HY] += br * 0.007; _goal[Rig.CPIT] += br * 1.1; _goal[Rig.RH] += br * 0.008; _goal[Rig.LH] += br * 0.010; _goal[Rig.BEL] += br * 1.5
	# at rest: weight rolls between the feet and the blade never stops drifting
	var q := 1.0 - w; var a := _idle * 1.7
	_goal[Rig.HX] += sin(a) * 0.035 * q; _goal[Rig.HZ] += sin(a * 0.5 + 0.7) * 0.03 * q; _goal[Rig.HY] += -0.02 * absf(cos(a)) * q; _goal[Rig.HYAW] += sin(a + 0.6) * 4.0 * q; _goal[Rig.CYAW] += sin(a) * 5.0 * q; _goal[Rig.CROL] += sin(a + 0.4) * 2.5 * q
	_goal[Rig.LBAZ] += sin(a + 2.6) * 10.0 * q * (1.0 - g); _goal[Rig.LBEL] += cos(a + 2.2) * 8.0 * q * (1.0 - g); _goal[Rig.BAZ] += sin(a + 1.0) * 9.0 * q * (1.0 - g); _goal[Rig.BEL] += cos(a + 1.0) * 7.0 * q * (1.0 - g); _goal[Rig.RAZ] += sin(a + 0.5) * 5.0 * q; _goal[Rig.LAZ] += sin(a + 2.0) * 7.0 * q; _goal[Rig.LH] += cos(a * 1.0) * 0.02 * q
	match d.get("gait", ""):
		"drunk": # never quite upright: the weight rolls in slow loops and every few steps goes the wrong way
			var u := _idle * 1.25; var v := 1.0 - 0.45 * g
			_goal[Rig.HX] += (sin(u) * 0.09 + sin(u * 2.3 + 1.0) * 0.03) * v; _goal[Rig.HZ] += sin(u * 0.7 + 2.0) * 0.06 * v; _goal[Rig.HY] -= (0.5 + 0.5 * sin(u * 2.0)) * 0.05 * v
			_goal[Rig.HROL] += sin(u + 0.4) * 6.0 * v; _goal[Rig.CROL] += sin(u + 1.3) * 11.0 * v; _goal[Rig.CPIT] += cos(u * 0.7) * 7.0 * v; _goal[Rig.CYAW] += sin(u * 0.6) * 9.0 * v; _goal[Rig.LOOK] *= 0.75 + 0.25 * sin(u)
			_goal[Rig.HX] += w * sin(_phase * 0.5) * 0.10; _goal[Rig.TILT] += w * sin(_phase * 0.5 + 0.5) * 7.0
		"lurch": # drags a weight along: every step falls onto the leg and hauls itself up again
			_goal[Rig.HX] += w * 0.06 * sin(_phase); _goal[Rig.HY] -= w * 0.05 * absf(sin(_phase)); _goal[Rig.CROL] += w * 8.0 * sin(_phase + 0.5); _goal[Rig.CPIT] += w * 6.0 * absf(cos(_phase)) + 3.0 * sin(_idle * 1.3) * (1.0 - w); _goal[Rig.HY] -= 0.02 * (1.0 + sin(_idle * 1.3)) * (1.0 - w)
		"sway": # weaves like a snake that has seen something
			var u := _idle * 1.9; var v := (1.0 - 0.7 * g) * (1.0 - 0.6 * w)
			_goal[Rig.HX] += sin(u) * 0.075 * v; _goal[Rig.HROL] -= sin(u + 0.3) * 6.0 * v; _goal[Rig.CROL] += sin(u + 0.9) * 10.0 * v; _goal[Rig.CYAW] += sin(u + 1.4) * 7.0 * v; _goal[Rig.HY] -= 0.03 * absf(cos(u)) * v; _goal[Rig.LH] += sin(u + 2.0) * 0.06 * v; _goal[Rig.LAZ] += cos(u) * 9.0 * v
		"puppet": # held up by strings: hangs still, then a string twitches and a part snaps to a new place
			var k := floori(_idle * 1.7); var v := 1.0 - 0.6 * g; var r := func(i: int) -> float: return (absi(hash(k * 13 + i)) % 1000) / 500.0 - 1.0
			_goal[Rig.CROL] += r.call(1) * 9.0 * v; _goal[Rig.CYAW] += r.call(2) * 9.0 * v; _goal[Rig.HX] += r.call(3) * 0.05 * v; _goal[Rig.HY] -= absf(r.call(4)) * 0.07 * v; _goal[Rig.CPIT] += r.call(5) * 7.0 * v; _goal[Rig.LH] += r.call(6) * 0.13 * v; _goal[Rig.LAZ] += r.call(7) * 16.0 * v; _goal[Rig.HROL] += r.call(8) * 5.0 * v
			_goal[Rig.HY] += w * 0.03 * absf(sin(_phase)); _goal[Rig.CROL] += w * 10.0 * sin(_phase); _goal[Rig.LH] += w * 0.14 * sin(_phase + 1.0)
	if rig.chain: _goal[Rig.BEL] += _idle * 430.0 * (1.0 - g); _goal[Rig.BEL] = fposmod(_goal[Rig.BEL], 360.0) # the sickle never stops turning
	# lean into starts, stops and turns
	_goal[Rig.HPIT] += clampf(_acc.y * 0.55, -12, 12); _goal[Rig.CPIT] += clampf(_acc.y * 0.5, -12, 12); _goal[Rig.HROL] -= clampf(_acc.x * 0.5, -12, 12); _goal[Rig.CROL] -= clampf(_acc.x * 0.4, -10, 10)

## Carries a hand forwards (+) or back by so many metres, whatever way its arm is pointing
func _swing_hand(az: int, m: float) -> void:
	var a := deg_to_rad(_goal[az]); var p := Vector2(sin(a), cos(a)) * _goal[az + 1]; p.y += m
	var r := p.length(); if r < 0.12: return
	_goal[az] += rad_to_deg(wrapf(atan2(p.x, p.y) - a, -PI, PI)); _goal[az + 1] = clampf(r, 0.2, 0.62)

## The shared dodge and jump poses are written for a blade
func _fit_pose() -> void:
	if rig.fists: for c: int in [Rig.BAZ, Rig.LBAZ, Rig.BEL, Rig.LBEL]: _goal[c] = _stance[c]
	if rig.chain: _goal[Rig.LEN] = 0.55; _goal[Rig.BEL] = fposmod(_idle * 700.0, 360.0); _goal[Rig.BAZ] = -20.0

func _dodge_pose() -> void:
	var k := clampf(t / DODGE_TIME, 0, 1); var a := sin(k * PI)
	var lf := fwd(); var lx := dodge_dir.dot(Vector3(lf.z, 0, -lf.x)); var lz := dodge_dir.dot(lf)
	for i in Rig.N: _goal[i] = _stance[i]
	_goal[Rig.HY] = -0.07 - 0.26 * a; _goal[Rig.HPIT] = lz * 24 * a; _goal[Rig.CPIT] = 6 + lz * 26 * a + 10 * a; _goal[Rig.HROL] = -lx * 24 * a; _goal[Rig.CROL] = -lx * 18 * a
	_goal[Rig.LFX] = 0.12 + lx * 0.42 * a; _goal[Rig.RFX] = -0.14 + lx * 0.20 * a - lx * 0.2 * a
	_goal[Rig.LFZ] = 0.22 + lz * 0.34 * a; _goal[Rig.RFZ] = -0.24 - lz * 0.18 * a
	_goal[Rig.LFL] = 0.16 * maxf(0, sin(k * PI * 1.6)); _goal[Rig.RFL] = 0.18 * maxf(0, sin(k * PI * 1.6 - 1.4))
	_goal[Rig.RAZ] = _stance[Rig.RAZ] - 40 * a; _goal[Rig.BAZ] = _stance[Rig.BAZ] - 70 * a; _goal[Rig.LAZ] = 75 * a + 22; _goal[Rig.LR] = 0.36 + 0.2 * a; _goal[Rig.L2H] = 0.0; _goal[Rig.LBAZ] = _stance[Rig.LBAZ] + 80 * a
	var e := smoothstep(0.0, 0.92, k); var way: String = d.get("evade", "whirl")
	if lz < -0.6: # away: the recorded backflip, or a heavy hop in armour
		if d.nimble: _recorded("backflip", lerpf(0.36, 0.90, k), 1.55, false, 0.55)
		else: _goal[Rig.AIR] = 0.22 * a; _goal[Rig.LFL] = 0.30 * a; _goal[Rig.RFL] = 0.12 * a; _goal[Rig.LFZ] = 0.45; _goal[Rig.CPIT] = 26.0 * a; _goal[Rig.HZ] = -0.16 * a; _goal[Rig.LAZ] = 60.0; _goal[Rig.LH] = 1.3
	elif absf(lx) > 0.5: # sideways
		match way:
			"wheel": _recorded("cartwheel", lerpf(0.20, 0.86, k), 1.0, lx < 0.0, 0.8) # hands to the ground and over
			"shoulder": # sinks under the blow and drives through it, shoulder first
				_goal[Rig.HY] = -0.10 - 0.30 * a; _goal[Rig.TILT] = -lx * 16.0 * a; _goal[Rig.HROL] = -lx * 20.0 * a; _goal[Rig.CROL] = -lx * 30.0 * a; _goal[Rig.CYAW] = -lx * 50.0 * a; _goal[Rig.HYAW] = -lx * 26.0 * a; _goal[Rig.CPIT] = 28.0 * a
				_goal[Rig.LFX if lx > 0 else Rig.RFX] = lx * (0.16 + 0.46 * a); _goal[Rig.LFL if lx > 0 else Rig.RFL] = 0.16 * sin(minf(1.0, k * 1.7) * PI); _goal[Rig.RFX if lx > 0 else Rig.LFX] = -lx * (0.14 + 0.34 * a)
			"reel": # a stumble that happens to miss everything
				_goal[Rig.HY] = -0.12 - 0.12 * a; _goal[Rig.TILT] = -lx * 34.0 * sin(k * PI * 0.9); _goal[Rig.CROL] = lx * 34.0 * a; _goal[Rig.HROL] = -lx * 14.0 * a; _goal[Rig.CPIT] = -26.0 * a; _goal[Rig.HYAW] = lx * 40.0 * a; _goal[Rig.CYAW] = lx * 70.0 * a; _goal[Rig.LAZ] = 100.0; _goal[Rig.LH] = 1.3 + 0.35 * a; _goal[Rig.LR] = 0.55
				var far := Rig.RFX if lx > 0 else Rig.LFX; _goal[far] = lx * 0.34 * a - lx * 0.12; _goal[far + 1] = 0.20 * a; _goal[far + 2] = 0.34 * a; _goal[Rig.LFP] = 20.0 * a
			_: # whirl around the blow, leading leg swept out
				_goal[Rig.SPIN] = (360.0 if lx > 0 else -360.0) * e; _goal[Rig.AIR] = 0.20 * a; _goal[Rig.HPIT] = 0; _goal[Rig.HROL] = lx * 10.0 * a; _goal[Rig.CROL] = -lx * 14.0 * a; _goal[Rig.TILT] = -lx * 26.0 * a; _goal[Rig.LFX] = 0.14; _goal[Rig.RFX] = -0.14; _goal[Rig.RFZ] = -0.20 - 0.34 * a; _goal[Rig.RFL] = 0.34 * a; _goal[Rig.LFZ] = 0.10; _goal[Rig.LFL] = 0.10 * a; _goal[Rig.RFP] = 30.0 * a
	else: # forwards: low slide past the guard
		_goal[Rig.HY] = -0.10 - 0.46 * a; _goal[Rig.HZ] = -0.10 * a; _goal[Rig.LFZ] = 0.22 + 0.52 * a; _goal[Rig.RFZ] = -0.24 - 0.30 * a; _goal[Rig.HYAW] = -40.0 * a; _goal[Rig.CYAW] = -56.0 * a; _goal[Rig.LFP] = -22.0 * a; _goal[Rig.CROL] = 12.0 * a

## A recorded whole-body piece in place of the pose; u through it, hop = how much higher than the person, arms = how far theirs count
func _recorded(n: String, u: float, hop: float, mirror: bool, arms: float) -> void:
	var c: Dictionary = Motion.data().clips[n].ch
	for ch: int in c:
		var from := ch; var sg := 1.0
		if mirror:
			if ch >= Rig.LFX and ch <= Rig.LFY: from = ch + 4
			elif ch >= Rig.RFX and ch <= Rig.RFY: from = ch - 4
			elif ch in [Rig.LFP, Rig.RFP]: from = Rig.RFP if ch == Rig.LFP else Rig.LFP
			elif ch in [Rig.LAZ, Rig.LR, Rig.LH]: from = ch - Rig.LAZ + Rig.RAZ
			elif ch in [Rig.RAZ, Rig.RR, Rig.RH]: from = ch - Rig.RAZ + Rig.LAZ
			if ch in [Rig.HX, Rig.HYAW, Rig.HROL, Rig.CYAW, Rig.CROL, Rig.TILT, Rig.LFX, Rig.RFX, Rig.LFY, Rig.RFY, Rig.LAZ, Rig.RAZ]: sg = -1.0
		var v := Motion.clip(n, from, u) * sg
		if ch in [Rig.RAZ, Rig.RR, Rig.RH, Rig.LAZ, Rig.LR, Rig.LH]: v = lerpf(_goal[ch], v if not ch in [Rig.RAZ, Rig.LAZ] else _goal[ch] + wrapf(v - _goal[ch], -180.0, 180.0), arms)
		_goal[ch] = v
	_goal[Rig.AIR] *= hop; _goal[Rig.LOOK] = 0.2

func _jump_pose() -> void:
	for i in Rig.N: _goal[i] = _stance[i]
	var up := clampf(vy / JUMP_SPEED, -1, 1); var tuck := 1.0 - absf(up)
	_goal[Rig.HY] = 0.02; _goal[Rig.LFL] = 0.10 + 0.34 * tuck; _goal[Rig.RFL] = 0.18 + 0.42 * tuck; _goal[Rig.LFZ] = 0.12 + 0.16 * tuck; _goal[Rig.RFZ] = -0.26 + 0.14 * tuck
	_goal[Rig.CPIT] = 10.0 + 14.0 * tuck; _goal[Rig.RAZ] = -88; _goal[Rig.BAZ] = -130 if d.nimble else -40; _goal[Rig.RR] = 0.5; _goal[Rig.RH] = 1.3; _goal[Rig.LAZ] = 86; _goal[Rig.LR] = 0.52; _goal[Rig.LH] = 1.35 + 0.2 * up; _goal[Rig.L2H] = 0; _goal[Rig.LBAZ] = 120; _goal[Rig.LBEL] = 10
	if gliding:
		var q := sin(_idle * 5.0); var u := rig.canopy != null
		_goal[Rig.HY] = 0.05; _goal[Rig.HPIT] = 12.0; _goal[Rig.CPIT] = 4.0 if u else 20.0; _goal[Rig.LFL] = 0.10 + 0.03 * q; _goal[Rig.RFL] = 0.30; _goal[Rig.LFZ] = -0.10; _goal[Rig.RFZ] = -0.38; _goal[Rig.LFP] = 45.0; _goal[Rig.RFP] = 50.0; _goal[Rig.CROL] = q * 3.0
		if u: _goal[Rig.LEN] = 1.0; _goal[Rig.RAZ] = -18.0; _goal[Rig.RR] = 0.34; _goal[Rig.RH] = 1.92; _goal[Rig.BAZ] = 0.0; _goal[Rig.BEL] = 84.0; _goal[Rig.LAZ] = 82.0; _goal[Rig.LR] = 0.56; _goal[Rig.LH] = 1.42 + 0.05 * q
		else: _goal[Rig.RAZ] = -92.0; _goal[Rig.LAZ] = 92.0; _goal[Rig.RR] = 0.60; _goal[Rig.LR] = 0.60; _goal[Rig.RH] = 1.52 + 0.07 * q; _goal[Rig.LH] = 1.52 + 0.07 * q; _goal[Rig.BAZ] = -96.0; _goal[Rig.LBAZ] = 96.0; _goal[Rig.BEL] = 8.0; _goal[Rig.LBEL] = 8.0
	if _jump_flip != 0.0 and not gliding: _goal[Rig.FLIP] = 360.0 * _jump_flip * smoothstep(0.10, 0.60, t)

func scene_anim(n: String) -> void:
	react = n; _enter(S.SCENE, 0.25); vel = Vector3.ZERO; guarding = false

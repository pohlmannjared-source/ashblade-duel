class_name Rig extends Node3D
## Procedural animation rig. A pose is a list of numbers (see CH); this solves IK for arms and legs,
## then simulates coat, hair, scarf and cape. Space: root at the feet, +Z forward, +X = the fighter's left.
## Angles in degrees, azimuth 0 = straight ahead, + = to the left. Lengths in metres at scale 1.

enum {HX, HY, HZ, HYAW, HPIT, HROL, CYAW, CPIT, CROL, RAZ, RR, RH, BAZ, BEL, LAZ, LR, LH, L2H, LFX, LFZ, LFL, LFY, RFX, RFZ, RFL, RFY, SPIN, LOOK, AIR, FLIP, TILT, LBAZ, LBEL, LEN, ELB, LELB, LFP, RFP, N}
const CH := {
	hx = HX, hy = HY, hz = HZ, hyaw = HYAW, hpit = HPIT, hrol = HROL, # hip offset and rotation
	cyaw = CYAW, cpit = CPIT, crol = CROL,                            # chest rotation
	raz = RAZ, rr = RR, rh = RH, baz = BAZ, bel = BEL,                # sword hand (azimuth, radius, height) and blade direction
	laz = LAZ, lr = LR, lh = LH, l2h = L2H,                           # free hand; l2h = 1 puts it on the hilt
	lfx = LFX, lfz = LFZ, lfl = LFL, lfy = LFY, rfx = RFX, rfz = RFZ, rfl = RFL, rfy = RFY, # feet: x, z, lift, yaw
	spin = SPIN, look = LOOK, lfp = LFP, rfp = RFP,                    # foot pitch in degrees (+ = heel up, toes down)
	lbaz = LBAZ, lbel = LBEL,                                         # direction of the second blade, in the left hand. Bare fists: baz/lbaz roll the forearm (0 = thumb up, 90 / -90 = palm down), bel/lbel bend the wrist back
	len = LEN,                                                        # chain weapons: metres of chain between the hand and the head
	elb = ELB, lelb = LELB,                                           # 1 = that elbow points forwards, for elbow strikes
	air = AIR, flip = FLIP, tilt = TILT}                              # whole body: height off the ground, somersault (+ = forwards) and cartwheel around the hips
const ANGLES := [HYAW, CYAW, RAZ, BAZ, BEL, LAZ, LFY, RFY, SPIN, FLIP, TILT, LBAZ, LBEL]
const DL := Vector3(0.72, -0.69, 0.0)

var sk: Skeleton3D
var model: Node3D
var weapon: Node3D
var kits: Array[Dictionary] = [] ## both weapons; the one not in use hangs on the back
var held := 0
var weapon2: Node3D         ## the left-hand blade, for fighters who carry two
var prop: Node3D            ## something held in the left hand now and then
var fists := false          ## fights bare-handed: both arms strike, no weapon model
var chain: ChainLinks       ## the weapon hangs on a chain of changing length
var whip: WhipBlade         ## a blade of many pieces that can be let out. "len" is its length
var canopy: Node3D          ## an umbrella. "len" is how far it is open, 0..1
var two := false            ## both hands strike
var s := 1.0
var grip_gap := 0.1
var blade_from := 0.1
var blade_to := 0.9
var tip := Vector3.ZERO
var base := Vector3.ZERO
var grip_w := Vector3.ZERO
var tip2 := Vector3.ZERO
var base2 := Vector3.ZERO
var grip2_w := Vector3.ZERO
var chest_w := Vector3.ZERO
var head_w := Vector3.ZERO
var wind := Vector3.ZERO
var offset := Vector3.ZERO  ## extra shift of the whole body: jump height and hit shake
var foot_w := [Vector3.ZERO, Vector3.ZERO]
var knee_w := [Vector3.ZERO, Vector3.ZERO]

var _b := {}
var _g0: Array[Transform3D] = []
var _loc0: Array[Transform3D] = []
var _g: Array[Transform3D] = []
var _par: PackedInt32Array
var _j := {}
var _chains: Array[Dictionary] = []
var _prev_h := {R = Vector3(0, 0, 1), L = Vector3(0, 0, 1)}
var _wide := 1.0
var _fresh := true

func setup(d: Dictionary, other := {}) -> void:
	var who: String = d.model
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/models/%s.json" % who))
	model = load("res://assets/models/%s.glb" % who).instantiate()
	add_child(model)
	Mats.apply(model, who)
	sk = model.find_children("*", "Skeleton3D", true, false)[0]
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mi.extra_cull_margin = 1.5
		mi.lod_bias = 0.55 if d.model == "crow" else 1.0; mi.layers = 3
	for e: Dictionary in ([d, other] if not other.is_empty() else [d]): kits.append(_kit(e, who))
	if d.has("prop"): prop = _part(d.prop, who); prop.visible = false
	equip(0)
	for i in sk.get_bone_count():
		_g0.append(sk.get_bone_global_rest(i)); _loc0.append(sk.get_bone_rest(i)); _par.append(sk.get_bone_parent(i))
		_b[sk.get_bone_name(i).replace("_L", ".L").replace("_R", ".R") if not sk.get_bone_name(i).contains(".") else sk.get_bone_name(i)] = i
	_g = _g0.duplicate()
	for n in meta.joints: _j[n] = Vector3(meta.joints[n][0], meta.joints[n][1], meta.joints[n][2])
	pass
	s = J("hips").y
	_wide = J("uparm.L").x / (0.178 * s)
	for c in meta.chains:
		var ids: Array[int] = []
		for n in c.bones: ids.append(_b[n])
		var pts: Array[Vector3] = []
		for n in c.bones: pts.append(_j[n])
		pts.append(_v(c.tip))
		var len_: Array[float] = []
		for i in ids.size(): len_.append(pts[i].distance_to(pts[i + 1]))
		_chains.append({ids = ids, rest = pts, len = len_, parent = _b[c.parent], kind = c.kind, stiff = float(c.stiff), p = pts.duplicate(), q = pts.duplicate()})

## Fewer triangles for whoever is not the centre of attention
var _detail := 1.0
func detail(k: float) -> void:
	if k == _detail: return
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false): mi.lod_bias *= k / _detail
	_detail = k

func _kit(d: Dictionary, who: String) -> Dictionary:
	var k := {fists = d.get("fists", false), dual = d.get("dual", false), gap = d.gap, blade = d.blade, a = null, b = null, chain = null, whip = null, canopy = null, file = d.weapon}
	if not k.fists: k.a = _part(d.weapon, who)
	if k.dual:
		if d.has("off"): k.b = _part(d.off, who)
		else: k.b = k.a.duplicate(); add_child(k.b)
	if d.get("whip", false): var w := WhipBlade.new(); add_child(w); w.setup(who); k.whip = w
	if d.get("umbrella", false): k.canopy = _part("canopy", who); k.canopy.reparent(k.a, false); _open(k.canopy, 0.0)
	if d.get("chain", false): var c := ChainLinks.new(); add_child(c); c.setup(who); k.chain = c
	return k
## Take one weapon in hand and put the other on the back
func equip(i: int) -> void:
	held = i; var k: Dictionary = kits[i]
	weapon = k.a; weapon2 = k.b; fists = k.fists; two = k.dual or k.fists; chain = k.chain; whip = k.whip; canopy = k.canopy; grip_gap = k.gap; blade_from = k.blade[0]; blade_to = k.blade[1]
	for o in kits: if o.chain: o.chain.visible = o == k; o.chain.fresh = true
## Fold or spread the umbrella. Its ribs keep their length, so it gets shorter as it gets wider
func _open(c: Node3D, o: float) -> void: var r := lerpf(0.050, 0.60, clampf(o, 0.0, 1.0)); c.transform = Transform3D(Basis.from_scale(Vector3(r, sqrt(0.66 * 0.66 - r * r), r)), Vector3(0, 0.80, 0))
## Where the hilt sits on the back (x to the left, y up, z behind), which way the weapon points, and how much of it is on show
const STOWED := {jian = [0.16, 0.20, -0.17, -0.46, -0.88], qiang = [0.02, -0.18, -0.21, -0.40, 0.92], dao = [0.24, 0.26, -0.24, -0.50, -0.86], axe = [0.24, -0.10, -0.24, -0.62, 0.78], yan = [0.20, 0.14, -0.17, -0.60, -0.80], changdao = [0.24, 0.30, -0.19, -0.52, -0.85],
	hammer = [0.16, -0.26, -0.22, -0.42, 0.90], spear = [0.10, -0.24, -0.22, -0.40, 0.92], willow = [0.18, 0.18, -0.20, -0.52, -0.85], kama = [0.06, -0.02, -0.18, -0.55, 0.83], crescent = [0.15, 0.10, -0.18, -0.62, -0.78],
	coffin = [0.0, 0.40, -0.40, 0.10, -0.99], bell = [-0.14, -0.42, -0.30, 0.62, 0.78], hilt = [0.17, 0.18, -0.19, -0.52, -0.85], sting = [0.13, -0.12, -0.17, -0.80, -0.60], fan = [0.13, -0.10, -0.24, -0.35, 0.94], parasol = [0.20, -0.22, -0.27, -0.52, 0.85]}
func _stow(chest: Vector3, cb: Basis, spin: Basis) -> void:
	for i in kits.size():
		if i == held or kits[i].a == null: continue
		var w: Array = STOWED[kits[i].file]
		for side in 2:
			var n: Node3D = kits[i].a if side == 0 else kits[i].b
			if n == null: continue
			var m := 1.0 if side == 0 else -1.0
			var y := (cb * Vector3(w[3] * m, w[4], 0.0)).normalized(); var z := cb * Vector3.BACK * -1.0; var x := y.cross(z).normalized()
			n.transform = Transform3D(spin * Basis(x, y, x.cross(y)), spin * (chest + cb * (Vector3(w[0] * m, w[1], w[2] - 0.03 * side) * s)))
			if kits[i].whip and side == 0: kits[i].whip.fresh = true; kits[i].whip.update(sk.global_transform * n.transform, 0.80, 0.0)
			if kits[i].canopy: _open(kits[i].canopy, 0.0)

func _part(file: String, who: String) -> Node3D:
	var n: Node3D = load("res://assets/models/%s.glb" % file).instantiate(); add_child(n); Mats.apply(n, who)
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false): mi.layers = 3
	return n

func _v(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])

func J(n: String) -> Vector3: return _j[n]

func reset_cloth() -> void:
	_fresh = true
	if chain: chain.fresh = true
	if whip: whip.fresh = true

static func _frame(x: Vector3, y: Vector3) -> Basis:
	x = x.normalized()
	y = (y - x * x.dot(y))
	y = y.normalized() if y.length_squared() > 1e-8 else x.cross(Vector3(0.31, 0.2, 0.9)).normalized()
	return Basis(x, y, x.cross(y))

static func _euler(yaw: float, pit: float, rol: float) -> Basis:
	return Basis(Vector3.UP, deg_to_rad(yaw)) * Basis(Vector3.RIGHT, deg_to_rad(pit)) * Basis(Vector3.BACK, deg_to_rad(rol))

func _put(name_: String, delta: Basis, pos: Vector3) -> void:
	var i: int = _b[name_]
	_g[i] = Transform3D(delta * _g0[i].basis, pos)

static func _elbow(a: Vector3, t: Vector3, la: float, lb: float, pole: Vector3) -> Vector3:
	var d := t - a
	var l := clampf(d.length(), absf(la - lb) + 0.01, (la + lb) * 0.998)
	var u := d.normalized()
	var x := (la * la - lb * lb + l * l) / (2.0 * l)
	var h := sqrt(maxf(la * la - x * x, 0.0))
	var p := pole - u * pole.dot(u)
	return a + u * x + p.normalized() * h

func apply_pose(p: PackedFloat32Array, look_at_w: Vector3, dt: float) -> void:
	var piv := Vector3(p[HX], 1.0 + minf(p[HY], 0.1), p[HZ]) * s
	var whole := Basis(Vector3.RIGHT, deg_to_rad(p[FLIP])) * Basis(Vector3.BACK, deg_to_rad(p[TILT]))
	transform = Transform3D(whole, piv - whole * piv + Vector3(0, p[AIR], 0) + offset)
	var inv := sk.global_transform.affine_inverse()
	var spin := Basis(Vector3.UP, deg_to_rad(p[SPIN]))
	# legs decide how low the hips must sit
	var hb := _euler(p[HYAW], p[HPIT], p[HROL])
	var hip := Vector3(p[HX], 1.0 + p[HY], p[HZ]) * s
	var ank := []; var heel := [0.0, 0.0]
	for side in 2:
		var o := LFX if side == 0 else RFX
		var an0 := Vector3(p[o], J("foot.L").y / s + p[o + 2], p[o + 1]) * s
		# a foot left behind rolls up onto its toes, and the ankle rises with it
		var fy0 := deg_to_rad(p[o + 3]); var fd := Vector3(sin(fy0), 0, cos(fy0)); var down := 1.0 - smoothstep(0.0, 0.10, p[o + 2])
		var behind := (hip - an0).dot(fd) / s
		var pit: float = p[LFP if side == 0 else RFP] + down * 40.0 * smoothstep(0.14, 0.55, behind) + (1.0 - down) * minf(p[o + 2] * 130.0, 48.0)
		pit = clampf(pit, -35.0, 62.0); heel[side] = deg_to_rad(pit)
		var tv := (J("toe.L") - J("foot.L")) * (Vector3(1, 1, 1) if side == 0 else Vector3(-1, 1, 1)); tv = Basis(Vector3.UP, fy0) * tv
		if pit > 0.0: an0 += (tv - Basis(fd.cross(Vector3.DOWN).normalized(), heel[side]) * tv) * down
		ank.append(an0)
	var la: float = J("thigh.L").distance_to(J("shin.L"))
	var lb: float = J("shin.L").distance_to(J("foot.L"))
	for k in 2:
		for side in 2:
			var off: Vector3 = J("thigh.L") - J("hips")
			if side == 1: off.x = -off.x
			var th := hip + hb * off
			var d: Vector3 = ank[side] - th
			var flat := Vector2(d.x, d.z).length()
			var mx := (la + lb) * 0.985
			if flat < mx * 0.98:
				var over := -d.y - sqrt(mx * mx - flat * flat)
				if over > 0.0: hip.y -= over
	var cb := _euler(p[CYAW], p[CPIT], p[CROL])
	var mid := Basis(hb.get_rotation_quaternion().slerp(cb.get_rotation_quaternion(), 0.5))
	_put("hips", spin * hb, spin * hip)
	var spine := hip + hb * (J("spine") - J("hips"))
	_put("spine", spin * mid, spin * spine)
	var chest := spine + mid * (J("chest") - J("spine"))
	_put("chest", spin * cb, spin * chest)
	# head looks at the opponent
	var neck := chest + cb * (J("neck") - J("chest"))
	var head_est := spin * (neck + Vector3(0, 0.15 * s, 0))
	var ld := (inv * look_at_w - head_est)
	var lb_ := cb
	if p[LOOK] > 0.01 and ld.length() > 0.3:
		ld = spin.inverse() * ld.normalized()
		var rel := cb.inverse() * ld
		var yaw := clampf(atan2(rel.x, rel.z), -1.25, 1.25)
		var pit := clampf(-asin(clampf(rel.y, -1, 1)), -0.6, 0.6)
		lb_ = cb * Basis(Vector3.UP, yaw * p[LOOK]) * Basis(Vector3.RIGHT, pit * p[LOOK])
	var nb := Basis(cb.get_rotation_quaternion().slerp(lb_.get_rotation_quaternion(), 0.4))
	_put("neck", spin * nb, spin * neck)
	var head := neck + nb * (J("head") - J("neck"))
	_put("head", spin * lb_, spin * head)
	# --- arms
	var axis := Vector3(chest.x, 0, chest.z)
	var az := deg_to_rad(p[RAZ])
	var grip := axis + Vector3(sin(az) * p[RR], p[RH], cos(az) * p[RR]) * Vector3(s, s, s)
	var ba := deg_to_rad(p[BAZ]); var be := deg_to_rad(p[BEL])
	var blade := Vector3(sin(ba) * cos(be), sin(be), cos(ba) * cos(be))
	var laz := deg_to_rad(p[LAZ])
	var lgrip := axis + Vector3(sin(laz) * p[LR], p[LH], cos(laz) * p[LR]) * s
	lgrip = lgrip.lerp(grip - blade * grip_gap, p[L2H])
	var hand_dir := Vector3.ZERO
	if fists:
		var fr := _fist("R", -1.0, grip, p[BAZ], p[BEL], p[ELB], chest, cb, spin); var fl := _fist("L", 1.0, lgrip, p[LBAZ], p[LBEL], p[LELB], chest, cb, spin)
		var gw := sk.global_transform * Transform3D(spin, Vector3.ZERO)
		base = gw * fr[0]; tip = gw * fr[1]; base2 = gw * fl[0]; tip2 = gw * fl[1]; grip_w = base; grip2_w = base2
	else: hand_dir = _arm("R", -1.0, grip, blade, 1.0, chest, cb, spin)
	var blade2 := blade; var hold2 := p[L2H]
	var holding: bool = prop != null and prop.visible
	if weapon2 or holding:
		var a2 := deg_to_rad(p[LBAZ]); var e2 := deg_to_rad(p[LBEL])
		blade2 = Vector3(sin(a2) * cos(e2), sin(e2), cos(a2) * cos(e2)); hold2 = 1.0
	var hand_dir2 := Vector3.ZERO
	if not fists: hand_dir2 = _arm("L", 1.0, lgrip, blade2, hold2, chest, cb, spin)
	# --- legs
	for side in 2:
		var sfx := "L" if side == 0 else "R"
		var sg := 1.0 if side == 0 else -1.0
		var m := Vector3(sg, 1, 1)
		var o := LFX if side == 0 else RFX
		var th := hip + hb * ((J("thigh.L") - J("hips")) * m)
		var fy := deg_to_rad(p[o + 3])
		var an: Vector3 = ank[side]
		var fwd := (Vector3(sin(fy), 0, cos(fy)) + hb.z * 0.7).normalized()
		var kn := _elbow(th, an, la, lb, fwd + Vector3(sg * 0.12, 0, 0))
		var dn := an - kn
		an = kn + dn.normalized() * lb
		var r1: Vector3 = (J("shin.L") - J("thigh.L")) * m
		var r2: Vector3 = (J("foot.L") - J("shin.L")) * m
		var pole := fwd
		_put("thigh." + sfx, spin * _frame(kn - th, pole) * _frame(r1, Vector3.BACK).transposed(), spin * th)
		_put("shin." + sfx, spin * _frame(an - kn, pole) * _frame(r2, Vector3.BACK).transposed(), spin * kn)
		var lift: float = heel[side]
		var fb := Basis(Vector3.UP, fy) * Basis(Vector3.RIGHT, lift)
		_put("foot." + sfx, spin * fb, spin * an)
		_put("toe." + sfx, spin * fb * Basis(Vector3.RIGHT, -maxf(lift, 0.0) * lerpf(0.35, 0.95, 1.0 - smoothstep(0.0, 0.10, p[o + 2]))), spin * (an + fb * ((J("toe.L") - J("foot.L")) * m)))
	if fists: grips = [lerpf(1.2, 0.05, clampf(p[LBEL] / 45.0, 0.0, 1.0)), lerpf(1.2, 0.05, clampf(p[BEL] / 45.0, 0.0, 1.0))]
	else: grips = [1.0 if weapon2 or holding or p[L2H] > 0.6 else 0.28, 1.0]
	_details(inv, look_at_w)
	# --- write bones (body), then cloth
	for n: String in _b:
		var i: int = _b[n]
		if n.contains("_"): continue
		var pi := _par[i]
		sk.set_bone_pose(i, (_g[pi].affine_inverse() * _g[i]) if pi >= 0 else _g[i])
	var gt := sk.global_transform
	if not fists:
		var wx := spin * _frame(blade, hand_dir); var head_at := grip
		if chain: head_at = grip + blade * p[LEN]; head_at.y = maxf(head_at.y, 0.07 - p[AIR]); blade = (head_at - grip).normalized() if p[LEN] > 0.05 else blade
		weapon.transform = Transform3D(Basis(wx.y, wx.x, -wx.z), spin * head_at)
		grip_w = gt * (spin * grip); tip = gt * (spin * (head_at + blade * blade_to)); base = gt * (spin * (grip + blade * (p[LEN] * blade_from if chain else blade_from)))
		if whip: tip = gt * (spin * (grip + blade * p[LEN])); base = gt * (spin * (grip + blade * (p[LEN] * blade_from))); whip.update(gt * weapon.transform, p[LEN], dt)
		if canopy: _open(canopy, p[LEN])
		if chain: chain.update(grip_w, gt * (spin * head_at), gt * (spin * lgrip), wind, get_parent_node_3d().global_position.y + 0.02, dt)
	if holding:
		var w3 := spin * _frame(blade2, hand_dir2); prop.transform = Transform3D(Basis(w3.y, w3.x, -w3.z), spin * lgrip)
	_stow(chest, cb, spin)
	if weapon2:
		var w2 := spin * _frame(blade2, hand_dir2)
		weapon2.transform = Transform3D(Basis(w2.y, w2.x, -w2.z), spin * lgrip)
		tip2 = gt * (spin * (lgrip + blade2 * blade_to)); base2 = gt * (spin * (lgrip + blade2 * blade_from)); grip2_w = gt * (spin * lgrip)
	for i in 2: foot_w[i] = gt * _g[_b["foot.L" if i == 0 else "foot.R"]].origin; knee_w[i] = gt * _g[_b["shin.L" if i == 0 else "shin.R"]].origin
	chest_w = gt * (spin * (chest + cb * Vector3(0, 0.12 * s, 0))); head_w = gt * (spin * (head + Vector3(0, 0.1 * s, 0)))
	_cloth(dt)

var jaw := 0.0              ## 0 = mouth closed, 1 = shouting
var grips := [1.0, 1.0]     ## how tightly the left and right hand are closed: 0 = open palm, 1 = around a hilt, 1.25 = fist
var _curl := [0.4, 1.0]
func _turned(n: String) -> Basis: var i: int = _b[n]; return _g[i].basis * _g0[i].basis.inverse()
func _child(n: String, par: String, own: Basis) -> void:
	var i: int = _b[n]; var p: int = _b[par]; var pd := _turned(par)
	_g[i] = Transform3D(own * _g0[i].basis, _g[p].origin + pd * (_g0[i].origin - _g0[p].origin))
## What the pose does not spell out: half-twists in the arms, fingers, eyes and jaw
func _details(inv: Transform3D, look_w: Vector3) -> void:
	if not _b.has("uptw.L"): return
	for side in 2:
		var x := ".L" if side == 0 else ".R"; var m := Vector3(1, 1, 1) if side == 0 else Vector3(-1, 1, 1)
		var du := _turned("uparm" + x).orthonormalized(); var dc := _turned("clav" + x).orthonormalized(); var ru := ((J("foarm.L") - J("uparm.L")) * m).normalized()
		var sw := Basis(Quaternion((dc * ru).normalized(), (du * ru).normalized())) * dc
		_g[_b["uptw" + x]] = Transform3D(Basis(sw.get_rotation_quaternion().slerp(du.get_rotation_quaternion(), 0.5)) * _g0[_b["uptw" + x]].basis, _g[_b["uparm" + x]].origin)
		var df := _turned("foarm" + x).orthonormalized(); var dh := _turned("hand" + x).orthonormalized(); var rf := ((J("hand.L") - J("foarm.L")) * m).normalized()
		var tw := Basis(Quaternion((dh * rf).normalized(), (df * rf).normalized())) * dh
		_child("fotw" + x, "foarm" + x, Basis(df.get_rotation_quaternion().slerp(tw.get_rotation_quaternion(), 0.62)))
		_curl[side] = lerpf(_curl[side], grips[side], 0.25); var g: float = _curl[side]
		var ax := Vector3(0, 0, -1) if side == 0 else Vector3(0, 0, 1); var al := DL * m
		var a := Basis(ax, deg_to_rad(lerpf(6.0, 58.0, g))); var b := Basis(ax, deg_to_rad(lerpf(14.0, 72.0, g))); var c := Basis(ax, deg_to_rad(lerpf(10.0, 42.0, g)))
		_child("finga" + x, "hand" + x, dh * a); _child("fingb" + x, "finga" + x, dh * a * b); _child("fingc" + x, "fingb" + x, dh * a * b * c)
		var ta := Basis(al.normalized(), deg_to_rad(lerpf(4.0, 34.0, g)) * (-1.0 if side == 0 else 1.0)) * Basis(ax, deg_to_rad(lerpf(0.0, 18.0, g)))
		_child("thumba" + x, "hand" + x, dh * ta); _child("thumbb" + x, "thumba" + x, dh * ta * Basis(ax, deg_to_rad(lerpf(4.0, 46.0, g))))
	var hd := _turned("head"); _child("jaw", "head", hd * Basis(Vector3.RIGHT, deg_to_rad(17.0) * jaw))
	var l := (inv * look_w - _g[_b["eye.L"]].origin); l = (hd.inverse() * l).normalized() if l.length() > 0.2 else Vector3.BACK
	var e := Basis(Vector3.UP, clampf(atan2(l.x, maxf(l.z, 0.05)), -0.5, 0.5)) * Basis(Vector3.RIGHT, clampf(-asin(clampf(l.y, -1, 1)), -0.3, 0.3))
	for n in ["eye.L", "eye.R"]: _child(n, "head", hd * e)

func _arm(sfx: String, sg: float, grip: Vector3, blade: Vector3, hold: float, chest: Vector3, cb: Basis, spin: Basis) -> Vector3:
	var m := Vector3(sg, 1, 1)
	var jr := func(n: String) -> Vector3: return _j[n + ".L"] * m
	var cl: Vector3 = chest + cb * (jr.call("clav") - J("chest"))
	var r_cl: Vector3 = jr.call("uparm") - jr.call("clav")
	var sh := cl + cb * r_cl
	var nd := (cb * r_cl.normalized() + (grip - sh).normalized() * 0.30 + Vector3(0, maxf(0.0, grip.y - sh.y) * 0.5, 0)).normalized()
	var cd := Basis(Quaternion((cb * r_cl).normalized(), nd)) * cb
	_put("clav." + sfx, spin * cd, spin * cl)
	sh = cl + cd * r_cl
	var la: float = J("uparm.L").distance_to(J("foarm.L"))
	var lb: float = J("foarm.L").distance_to(J("hand.L"))
	var over := clampf((grip.y - sh.y) / (0.4 * s), 0.0, 1.0)
	var pole := cb * Vector3(sg * (0.55 + 0.5 * over), -0.8 + 0.7 * over, -0.45 + 0.4 * over)
	var rd := DL * m
	var gl := (DL * 0.078 + Vector3(0.69, 0.72, 0) * -0.026) * m * s
	var rest_hand := _frame(rd, Vector3.BACK)
	var wr := grip - (grip - sh).normalized() * 0.09 * s
	var el := Vector3.ZERO
	var hd := Basis.IDENTITY
	var fd := Vector3.ZERO
	for k in 3:
		el = _elbow(sh, wr, la, lb, pole)
		fd = (wr - el).normalized() if k > 0 else (grip - el).normalized()
		# blade (or relaxed thumb) direction seen from this wrist, limited to what a wrist can do
		var up := (cb * Vector3(-sg * 0.35, 0.75, 0.45)).lerp(blade, hold).normalized()
		var h := up.cross(fd).cross(up)
		h = h.normalized() if h.length() > 0.12 else fd
		var ang := fd.angle_to(h)
		if ang > 0.8: h = fd.slerp(h, 0.8 / ang)
		hd = _frame(h, up) * rest_hand.transposed()
		wr = grip - hd * gl
	el = _elbow(sh, wr, la, lb, pole)
	var w2 := el + (wr - el).normalized() * lb
	var bend := pole - (w2 - sh).normalized() * pole.dot((w2 - sh).normalized())
	var ru: Vector3 = jr.call("foarm") - jr.call("uparm")
	var rf: Vector3 = jr.call("hand") - jr.call("foarm")
	_put("uparm." + sfx, spin * _frame(el - sh, bend) * _frame(ru, Vector3.FORWARD).transposed(), spin * sh)
	var thumb := hd * Vector3.BACK
	var tw := bend.normalized().lerp(-thumb, 0.55)
	_put("foarm." + sfx, spin * _frame(w2 - el, tw) * _frame(rf, Vector3.FORWARD).transposed(), spin * el)
	_put("hand." + sfx, spin * hd, spin * w2)
	var out := hd * rd
	out = out - blade * out.dot(blade)
	if out.length() > 0.15: _prev_h[sfx] = out.normalized()
	return _prev_h[sfx]

## An arm that ends in a bare hand. The hand follows the forearm; roll turns it and bend tips it back for a palm strike.
## Returns the elbow and the knuckles, which is what strikes.
func _fist(sfx: String, sg: float, grip: Vector3, roll: float, bend: float, elbow_out: float, chest: Vector3, cb: Basis, spin: Basis) -> Array[Vector3]:
	var m := Vector3(sg, 1, 1)
	var j_cl := J("clav.L") * m; var j_ua := J("uparm.L") * m; var j_fo := J("foarm.L") * m; var j_ha := J("hand.L") * m
	var cl := chest + cb * (j_cl - J("chest")); var r_cl := j_ua - j_cl; var sh := cl + cb * r_cl
	var nd := (cb * r_cl.normalized() + (grip - sh).normalized() * 0.42 + Vector3(0, maxf(0.0, grip.y - sh.y) * 0.5, 0)).normalized()
	var cd := Basis(Quaternion((cb * r_cl).normalized(), nd)) * cb
	_put("clav." + sfx, spin * cd, spin * cl); sh = cl + cd * r_cl
	var la: float = J("uparm.L").distance_to(J("foarm.L")); var lb: float = J("foarm.L").distance_to(J("hand.L"))
	var over := clampf((grip.y - sh.y) / (0.4 * s), 0.0, 1.0)
	var pole := cb * Vector3(sg * (0.55 + 0.5 * over), -0.8 + 0.7 * over, -0.45 + 0.4 * over).lerp(Vector3(sg * 0.45, 0.10, 1.1), elbow_out)
	var wr := grip - (grip - sh).normalized() * 0.09 * s
	var el := _elbow(sh, wr, la, lb, pole)
	wr = grip - (grip - el).normalized() * 0.09 * s; el = _elbow(sh, wr, la, lb, pole)
	var w2 := el + (wr - el).normalized() * lb; var fd := (w2 - el).normalized()
	var ref := Vector3.UP * (1.0 - absf(fd.y)) - cb.z * fd.y
	var thumb := (ref - fd * ref.dot(fd)).normalized().rotated(fd, -deg_to_rad(roll)); var back := fd.cross(thumb) * -sg
	var h := fd * cos(deg_to_rad(bend)) + back * sin(deg_to_rad(bend))
	var side := pole - (w2 - sh).normalized() * pole.dot((w2 - sh).normalized())
	_put("uparm." + sfx, spin * _frame(el - sh, side) * _frame(j_fo - j_ua, Vector3.FORWARD).transposed(), spin * sh)
	_put("foarm." + sfx, spin * _frame(fd, side.normalized().lerp(-thumb, 0.55)) * _frame(j_ha - j_fo, Vector3.FORWARD).transposed(), spin * el)
	_put("hand." + sfx, spin * _frame(h, thumb) * _frame(DL * m, Vector3.BACK).transposed(), spin * w2)
	return [el - fd * 0.05 * s, w2 + fd * 0.17 * s]

func _cloth(dt: float) -> void:
	var gt := sk.global_transform
	var gi := gt.affine_inverse()
	dt = clampf(dt, 0.0, 0.034)
	var caps: Array = []
	for sfx in ["L", "R"]:
		caps.append([gt * _g[_b["thigh." + sfx]].origin, gt * _g[_b["shin." + sfx]].origin, (0.108 if _wide < 1.1 else 0.128) * s])
		caps.append([gt * _g[_b["shin." + sfx]].origin, gt * _g[_b["foot." + sfx]].origin, (0.088 if _wide < 1.1 else 0.10) * s])
	var tor := [gt * (_g[_b["hips"]].origin), gt * (_g[_b["neck"]].origin), (0.150 if _wide < 1.1 else 0.215) * s]
	var hd: Transform3D = gt * _g[_b["head"]]
	var headc := gt * (_g[_b["head"]].origin) + (hd.basis * _g0[_b["head"]].basis.inverse()) * Vector3(0, 0.10, 0) * s
	var floor_y := get_parent_node_3d().global_position.y + 0.03
	for c in _chains:
		var pi: int = c.parent
		var rot := (gt.basis * _g[pi].basis * _g0[pi].basis.inverse()).orthonormalized()
		var po := gt * _g[pi].origin
		var rest: Array[Vector3] = c.rest; var P: Array[Vector3] = c.p; var Q: Array[Vector3] = c.q
		var ids: Array[int] = c.ids; var ln: Array[float] = c.len
		var skirt: bool = c.kind == "skirt"
		var n := ids.size()
		var anchor := po + rot * (rest[0] - _g0[pi].origin)
		if _fresh or P[0].distance_squared_to(anchor) > 1.5:
			for i in n + 1:
				P[i] = po + rot * (rest[i] - _g0[pi].origin); Q[i] = P[i]
		P[0] = anchor; Q[0] = anchor
		var r := rot
		var damp := pow(0.004 if skirt else 0.008, dt)
		var grav := (Vector3(0, -9.0, 0) + wind * (0.6 if skirt else 1.6)) * dt * dt
		var st := 1.0 - pow(1.0 - float(c.stiff), dt * 60.0)
		var parent_g := _g[pi]
		for i in n:
			var a := P[i]
			var cur := P[i + 1]
			var np := cur + (cur - Q[i + 1]) * damp + grav
			Q[i + 1] = cur
			var rd := r * (rest[i + 1] - rest[i])
			np = np.lerp(a + rd, st * (1.0 if i == 0 or not skirt else 0.55))
			if skirt:
				for cp: Array in caps: np = _push(np, cp[0], cp[1], cp[2])
			else:
				np = _push(np, tor[0], tor[1], tor[2])
				var hv := np - headc
				var hr := 0.125 * s
				if c.kind == "hair" and i > 0 and hv.length() < hr: np = headc + hv.normalized() * hr
			np.y = maxf(np.y, floor_y)
			var dir := np - a
			dir = dir.normalized() if dir.length_squared() > 1e-9 else rd.normalized()
			if c.kind == "hair" and dir.y > 0.35: dir.y = 0.35; dir = dir.normalized() # hair whips out, but never stands on end
			np = a + dir * ln[i]
			# a hard cap on speed keeps teleports and 720 spins from exploding the cloth
			if np.distance_squared_to(Q[i + 1]) > 0.36: Q[i + 1] = np - (np - Q[i + 1]).limit_length(0.1)
			P[i + 1] = np
			r = Basis(Quaternion(rd.normalized(), dir)) * r
			var b := ids[i]
			_g[b] = Transform3D((gi.basis * r) * _g0[b].basis, gi * a)
			sk.set_bone_pose(b, parent_g.affine_inverse() * _g[b])
			parent_g = _g[b]
	_fresh = false

static func _push(p: Vector3, a: Vector3, b: Vector3, r: float) -> Vector3:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
	var c := a + ab * t
	var d := p - c
	var l := d.length()
	if l < r and l > 1e-5: return c + d * (r / l)
	return p

var _flash := Color(0, 0, 0, 0)
var _meshes: Array = []
func set_flash(c: Color) -> void:
	if c == _flash: return
	_flash = c
	if _meshes.is_empty(): _meshes = model.find_children("*", "MeshInstance3D", true, false)
	for m: MeshInstance3D in _meshes: m.set_instance_shader_parameter("flash_color", c)
var _heat := -1.0
## How brightly the burning parts glow
func set_heat(h: float) -> void:
	if absf(h - _heat) < 0.01: return
	_heat = h
	for n: Node3D in [model, prop]: if n: for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false): m.set_instance_shader_parameter("heat", h)

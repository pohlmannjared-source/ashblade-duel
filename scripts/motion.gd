class_name Motion
## Movement measured from recorded people (assets/motion/clips.json, made by tools/bake_motion.py), and what it teaches the hand-made attacks:
## hips start before the chest and the chest before the hand, weight drops into a blow, kicks travel the way a real leg does.
const FPS := 60.0
const HIP_LEAD := 0.060      ## seconds the hips run ahead of the weapon hand (0.18 in the recorded punch, squeezed to sword speed)
const CHEST_LEAD := 0.022
const ARM_LAG := 0.030       ## the free arm trails behind
const TWIST := 1.22          ## torso rotation compared with the key poses
const MAX_COIL := 68.0       ## most the chest can turn against the hips
static var _d := {}
static var _done := {}

static func data() -> Dictionary:
	if _d.is_empty():
		var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/motion/clips.json"))
		_d = {clips = {}, gait = {}}
		for n in j.clips:
			var c: Dictionary = j.clips[n]; var o := {n = int(c.n), peak = float(c.peak), ch = {}}
			for k in c.ch: o.ch[Rig.CH[k]] = PackedFloat32Array(c.ch[k])
			_d.clips[n] = o
		for n in j.gait:
			var o := {}
			for k in j.gait[n]: o[k] = PackedFloat32Array(j.gait[n][k]) if j.gait[n][k] is Array else j.gait[n][k]
			_d.gait[n] = o
	return _d

static func _at(a: PackedFloat32Array, f: float) -> float:
	f = clampf(f, 0.0, a.size() - 1.001); var i := int(f); return lerpf(a[i], a[i + 1], f - i)
## Value of a recorded piece, u from 0 to 1 through it
static func clip(n: String, ch: int, u: float) -> float: var c: Dictionary = data().clips[n]; return _at(c.ch[ch], u * (c.n - 1))
## Value in a walking or jogging cycle; ph in radians, left foot furthest forward at 0
static func gait(n: String, k: String, ph: float) -> float:
	var a: PackedFloat32Array = data().gait[n][k]; var f := fposmod(ph / TAU, 1.0) * 32.0; var i := int(f) % 32; return lerpf(a[i], a[(i + 1) % 32], f - floorf(f))

## The curves of one move, 60 to the second. cache: a name that is the same for the same move, stance and weapon
static func bake(c: Dictionary, m: Dictionary, stance: PackedFloat32Array, cache := "", limp := false) -> Dictionary:
	if cache != "" and _done.has(cache): return _done[cache]
	var ts: PackedFloat32Array = c.t; var end := ts[ts.size() - 1]; var n := maxi(2, int(ceilf(end * FPS)) + 1); var fr: Array[PackedFloat32Array] = []; var raw: Array[PackedFloat32Array] = []
	for f in n + 8:
		var o := PackedFloat32Array(); o.resize(Rig.N); raw.append(Moves.sample(c, minf(f / FPS, end), o).duplicate())
	var hits: Array = m.get("hits", [])
	var ex := []
	for h in hits: ex.append([lerpf(h[0], h[1], 0.35), 1.0 if h[4] != "light" else 0.5, h[5] if h.size() > 5 else "", h[0], h[1]])
	for h in m.get("exec", []): ex.append([h[0], 1.0 if h[2] != "light" else 0.5, "", h[0] - 0.05, h[0] + 0.05])
	var acts := not ex.is_empty() or m.has("grab") or m.has("proj")
	for f in n:
		var t := f / FPS; var o := raw[f].duplicate()
		if acts:
			# leads fade in from the first frame so a move still starts where its first pose says
			var g := smoothstep(0.0, 0.10, t); var k1 := f + HIP_LEAD * FPS * g; var k2 := f + CHEST_LEAD * FPS * g; var k3 := maxf(0.0, f - ARM_LAG * FPS * g)
			for ch: int in [Rig.HYAW, Rig.HPIT, Rig.HROL, Rig.HX, Rig.HZ]: o[ch] = _mix(raw, k1, ch)
			for ch: int in [Rig.CYAW, Rig.CROL]: o[ch] = _mix(raw, k2, ch)
			if stance[Rig.L2H] < 0.5 and not _uses_left(m):
				for ch: int in [Rig.LAZ, Rig.LR, Rig.LH]: o[ch] = _mix(raw, k3, ch)
			o[Rig.CYAW] *= TWIST; o[Rig.HYAW] = o[Rig.HYAW] * 1.12 + (o[Rig.CYAW] - o[Rig.HYAW]) * 0.10
			o[Rig.CROL] *= 1.25; o[Rig.HROL] = o[Rig.HROL] * 1.2 - o[Rig.CROL] * 0.22
			var coil := o[Rig.CYAW] - o[Rig.HYAW]
			if absf(coil) > MAX_COIL: o[Rig.HYAW] = o[Rig.CYAW] - signf(coil) * MAX_COIL
			for e in ex:
				var d: float = t - e[0]; var w: float = e[1]
				var grounded := clampf(1.0 - o[Rig.AIR] * 6.0, 0.0, 1.0)
				# gather and rise before, sink into it, spring back
				o[Rig.HY] += w * grounded * (0.045 * _bell(d + 0.11, 0.05) - 0.10 * _bell(d - 0.045, 0.06) + 0.02 * _bell(d - 0.20, 0.07))
				o[Rig.HZ] += w * grounded * (-0.05 * _bell(d + 0.12, 0.06) + 0.07 * _bell(d - 0.03, 0.07))
				o[Rig.HPIT] += w * grounded * 7.0 * _bell(d - 0.05, 0.08)
				if e[2] == "lf" or e[2] == "rf": _kick(o, raw, e, t, e[2] == "lf")
		if limp: o[Rig.CYAW] *= 1.12; o[Rig.CROL] *= 1.35; o[Rig.HROL] *= 1.3
		fr.append(o)
	# nothing may end anywhere but where the key poses end
	if acts:
		var last := raw[n - 1]
		for b in 10:
			var i := n - 1 - b
			if i > 0: for ch in Rig.N: fr[i][ch] = lerpf(last[ch], fr[i][ch], smoothstep(0.0, 10.0, float(b)))
	var out := {f = fr, n = n, t = ts}
	if cache != "": _done[cache] = out
	return out

static func _uses_left(m: Dictionary) -> bool:
	if m.has("prop") or m.has("grab"): return true
	for h in m.get("hits", []): if h.size() > 5 and h[5] in ["l", "b"]: return true
	for k in m["keys"]: if k[1].has("both") or k[1].has("lbaz") or k[1].has("lbel"): return true
	return false
static func _bell(d: float, w: float) -> float: return exp(-0.5 * d * d / (w * w))
static func _mix(r: Array[PackedFloat32Array], f: float, ch: int) -> float:
	f = clampf(f, 0.0, r.size() - 1.001); var i := int(f); return lerpf(r[i][ch], r[i + 1][ch], f - i)

## A recorded leg: chamber, whip, snap back. Scaled so the foot arrives exactly where and when the key poses want it
static func _kick(o: PackedFloat32Array, raw: Array[PackedFloat32Array], e: Array, t: float, left: bool) -> void:
	var a := 0.24; var b := 0.26; var d: float = t - e[0]
	if d < -a or d > b: return
	var w := smoothstep(-a, -a * 0.45, d) * (1.0 - smoothstep(b * 0.4, b, d)); var F := Rig.LFX if left else Rig.RFX; var sg := -1.0 if left else 1.0
	var pk := raw[clampi(roundi(e[0] * FPS), 0, raw.size() - 1)]; var top := pk[F + 2]
	var nm := "front" if top > 0.62 else ("snap" if top > 0.30 else "swing"); var c: Dictionary = data().clips[nm]; var pf: float = c.peak * FPS
	var f := pf + d * FPS * 1.5; var ch: Dictionary = c.ch; var R := Rig.RFX # all recorded with the right leg
	var z0 := _at(ch[R + 1], pf); var l0 := maxf(0.1, _at(ch[R + 2], pf))
	var z := _at(ch[R + 1], f) * pk[F + 1] / maxf(z0, 0.3); var l := _at(ch[R + 2], f) * top / l0
	# only the path between the poses is borrowed; near the blow the authored spot wins
	var k := w * 0.8
	o[F + 1] = lerpf(o[F + 1], z, k); o[F + 2] = maxf(0.0, lerpf(o[F + 2], l, k)); o[Rig.LFP if left else Rig.RFP] = lerpf(0.0, _at(ch[Rig.RFP], f), w)
	o[Rig.HPIT] += (_at(ch[Rig.HPIT], f) - 6.0 - 16.0 * clampf(top, 0.0, 1.0) * _bell(d, 0.09)) * 0.6 * w; o[Rig.CPIT] += (_at(ch[Rig.CPIT], f) - 9.0 * _bell(d, 0.10)) * 0.5 * w
	o[Rig.HROL] += (_at(ch[Rig.HROL], f) * sg + 9.0 * sg * _bell(d, 0.09)) * 0.7 * w; o[Rig.HYAW] += sg * 18.0 * _bell(d - 0.02, 0.09) * w

static func sample(c: Dictionary, t: float, out: PackedFloat32Array) -> PackedFloat32Array:
	var f := clampf(t * FPS, 0.0, c.n - 1.0); var i := mini(int(f), c.n - 2); var u := f - i; var a: PackedFloat32Array = c.f[i]; var b: PackedFloat32Array = c.f[i + 1]
	for k in Rig.N: out[k] = a[k] + (b[k] - a[k]) * u
	return out

## The recorded way up from the ground, laid over the shared fall for those who do not flip to their feet
static func heavy_rise(c: Dictionary, from: float, to: float) -> void:
	for i in c.n:
		var t: float = i / FPS; if t < from - 0.10: continue
		var o: PackedFloat32Array = c.f[i]; var w := smoothstep(from - 0.10, from + 0.10, t) * (1.0 - smoothstep(to - 0.22, to, t)); var u := clampf((t - from) / (to - from), 0.0, 1.0) * 0.86
		if t > from: for ch: int in [Rig.FLIP, Rig.AIR, Rig.LFL, Rig.RFL]: o[ch] = 0.0 if ch != Rig.FLIP else -360.0
		for ch: int in data().clips.getup.ch:
			if ch in [Rig.RAZ, Rig.RR, Rig.RH, Rig.FLIP, Rig.TILT, Rig.AIR, Rig.LFP, Rig.RFP]: continue
			o[ch] = lerpf(o[ch], clip("getup", ch, u), w)
		o[Rig.RH] = lerpf(o[Rig.RH], clampf(clip("getup", Rig.LH, u) + 0.12, 0.2, 1.1), w)

class_name ChainLinks extends MultiMeshInstance3D
## The chain of a chain weapon: one stretch from the hand to the sickle, pulled as long as the pose asks, and a slack one between the hands.
## Both are strings of points with weight, pinned at their ends. Links are laid along them at an even spacing.
const STEP := 0.047
const MOST := 170
const SLACK := 1.05
var fresh := true
var _a := {n = 20, p = PackedVector3Array(), q = PackedVector3Array()}
var _b := {n = 13, p = PackedVector3Array(), q = PackedVector3Array()}

func setup(who: String) -> void:
	top_level = true; layers = 3; custom_aabb = AABB(Vector3(-20, -2, -20), Vector3(40, 12, 40))
	var t := TorusMesh.new(); t.inner_radius = 0.0095; t.outer_radius = 0.0190; t.rings = 10; t.ring_segments = 6; t.material = Mats.get_mat(who, "iron")
	multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.mesh = t; multimesh.instance_count = MOST

func update(hand: Vector3, head: Vector3, left: Vector3, wind: Vector3, floor_y: float, dt: float) -> void:
	global_transform = Transform3D.IDENTITY; dt = clampf(dt, 0.0, 0.034)
	if not fresh and (_a.p[0] as Vector3).distance_squared_to(hand) > 2.0: fresh = true
	var l := hand.distance_to(head)
	_run(_a, hand, head, l * 1.035 + 0.03, 12, wind, floor_y, dt); _run(_b, hand, left, maxf(SLACK, hand.distance_to(left) * 1.02), 9, wind, floor_y, dt)
	fresh = false
	var k := _lay(_b.p, _lay(_a.p, 0)); multimesh.visible_instance_count = k

func _run(c: Dictionary, a: Vector3, b: Vector3, length: float, loops: int, wind: Vector3, floor_y: float, dt: float) -> void:
	var n: int = c.n; var p: PackedVector3Array = c.p; var q: PackedVector3Array = c.q
	if fresh or p.is_empty():
		p.resize(n)
		for i in n: p[i] = a.lerp(b, i / (n - 1.0))
		q = p.duplicate()
	var g := (Vector3(0, -11.0, 0) + wind * 0.2) * dt * dt; var damp := pow(0.05, dt); var seg := length / (n - 1)
	for i in range(1, n - 1):
		var was := p[i]; p[i] = was + ((was - q[i]) * damp).limit_length(0.35) + g; q[i] = was
	for k in loops:
		p[0] = a; p[n - 1] = b
		for i in n - 1:
			var v := p[i + 1] - p[i]; var e := v.length()
			if e < 1e-6: continue
			v *= (e - seg) / e * (0.5 if e > seg else 0.12)
			p[i] += v; p[i + 1] -= v
	p[0] = a; p[n - 1] = b; q[0] = a; q[n - 1] = b
	for i in range(1, n - 1): p[i].y = maxf(p[i].y, floor_y)
	c.p = p; c.q = q

func _lay(p: PackedVector3Array, k: int) -> int:
	var need := STEP * 0.5; var up := Vector3(0.3, 0.9, 0.2)
	for i in p.size() - 1:
		var v := p[i + 1] - p[i]; var l := v.length()
		if l < 1e-5: continue
		var x := v / l
		up = up - x * x.dot(up); up = up.normalized() if up.length_squared() > 1e-5 else x.cross(Vector3(0.7, 0.1, 0.7)).normalized()
		while need < l and k < MOST:
			var y := up if k % 2 == 0 else x.cross(up)
			multimesh.set_instance_transform(k, Transform3D(Basis(x * 1.65, y, x.cross(y)), p[i] + x * need)); k += 1; need += STEP
		need -= l
	return k

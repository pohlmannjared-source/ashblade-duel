class_name WhipBlade extends Node3D
## A sword cut into pieces on a cord. Short, it lies straight as a blade; let out, the pieces slide apart and trail behind the hand.
const N := 14
const HILT := 0.105             ## where the first piece starts above the hand
const FANG := 0.165             ## length of the point
var fresh := true
var _seg := MultiMeshInstance3D.new()
var _cord := MultiMeshInstance3D.new()
var _fang: Node3D
var _mid := Vector3.ZERO
var _mid2 := Vector3.ZERO

func setup(who: String) -> void:
	top_level = true
	var src: Node3D = load("res://assets/models/seg.glb").instantiate(); var mi: MeshInstance3D = src.find_children("*", "MeshInstance3D", true, false)[0]; var mesh: Mesh = mi.mesh.duplicate()
	for i in mesh.get_surface_count(): mesh.surface_set_material(i, Mats.get_mat(who, mesh.surface_get_material(i).resource_name.get_slice(".", 0)))
	src.free(); var c := CylinderMesh.new(); c.top_radius = 0.0042; c.bottom_radius = 0.0042; c.height = 1.0; c.radial_segments = 6; c.rings = 1; c.material = Mats.get_mat(who, "cord")
	for e in [[_seg, mesh, N], [_cord, c, N + 1]]:
		var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = e[1]; m.instance_count = e[2]; e[0].multimesh = m; e[0].layers = 3; e[0].custom_aabb = AABB(Vector3(-20, -2, -20), Vector3(40, 12, 40)); add_child(e[0])
	_fang = load("res://assets/models/fang.glb").instantiate(); add_child(_fang); Mats.apply(_fang, who)
	for q: MeshInstance3D in _fang.find_children("*", "MeshInstance3D", true, false): q.layers = 3

## hand: where and how the hilt is held (y along the blade). len_: from the hand to the very tip
func update(hand: Transform3D, len_: float, dt: float) -> void:
	global_transform = Transform3D.IDENTITY; dt = clampf(dt, 0.0, 0.034)
	var y := hand.basis.y.normalized(); var a := hand.origin + y * HILT; var end := hand.origin + y * (len_ - FANG)
	var loose := smoothstep(0.92, 1.45, len_); var m1 := a.lerp(end, 0.36); var m2 := a.lerp(end, 0.74)
	if fresh or _mid.distance_squared_to(m1) > 6.0: _mid = m1; _mid2 = m2; fresh = false
	_mid = _mid.lerp(m1, 1.0 - exp(-26.0 * dt)); _mid2 = _mid2.lerp(m2, 1.0 - exp(-15.0 * dt))
	var c1 := m1.lerp(_mid, loose); var c2 := m2.lerp(_mid2, loose); var z := hand.basis.z.normalized(); var prev := a; var last := y
	for i in N + 1:
		var u := (i + 1.0) / (N + 1.0); var v := 1.0 - u; var p := a * (v * v * v) + c1 * (3.0 * v * v * u) + c2 * (3.0 * v * u * u) + end * (u * u * u)
		p.y = maxf(p.y, 0.03); var d := p - prev; var l := d.length()
		if l > 1e-5: last = d / l
		var x := last.cross(z); x = x.normalized() if x.length_squared() > 1e-5 else last.cross(Vector3(0.3, 0.1, 0.9)).normalized()
		var b := Basis(x, last, x.cross(last)); _cord.multimesh.set_instance_transform(i, Transform3D(Basis(b.x, b.y * maxf(l, 0.001), b.z), prev + d * 0.5))
		if i < N: var k := 1.32 * (1.0 - 0.018 * i); _seg.multimesh.set_instance_transform(i, Transform3D(Basis(b.x * k, b.y * 1.1, b.z * k), p))
		else: _fang.transform = Transform3D(b, p)
		prev = p

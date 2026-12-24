class_name Field extends Node3D
## Things left standing in the arena: Shi Gu's grave markers and Lu Yan's paper double.
## Both are put there by a move, so they stand on both PCs in an online duel, and whoever they strike decides on their own PC.
const MOST := 3                 ## markers per fighter. A fourth replaces the oldest
const LIFE := 15.0
const BLAST := 1.75             ## how far a marker reaches when the bell calls it
const BLAST_HIT := [54.0, 11.0]
const DOUBLE_LIFE := 4.5
const BURST := 2.0              ## how far the paper double bursts
const BURST_HIT := [62.0, 12.0]
const SOUL := Color(0.30, 1.0, 0.42)
const PAPER := Color(0.95, 0.92, 0.84)
var game: Node
var marks: Array[Dictionary] = []
var doubles: Array[Dictionary] = []
var _pool := {}                 ## paper copies, one for each fighter who has needed one

func clear() -> void:
	for m in marks: m.n.queue_free()
	marks.clear()
	for d in doubles: d.n.visible = false
	doubles.clear()

# --- grave markers
func of(f: Fighter) -> Array: return marks.filter(func(m): return m.o == f)
## Is anyone standing where one of this fighter's markers would strike?
func covers(f: Fighter, p: Vector3) -> int:
	var n := 0
	for m in marks: if m.o == f and _flat(m.p, p) < BLAST: n += 1
	return n
## Seconds until something goes off under this fighter, or 99
func danger(f: Fighter) -> float:
	var s := 99.0
	for m in marks: if m.o.team != f.team and m.fuse > 0.0 and _flat(m.p, f.position) < BLAST + f.d.radius: s = minf(s, m.fuse)
	return s
static func _flat(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()
func plant(f: Fighter, at: Vector3) -> void:
	at = game.clamp_pos(at); var mine := of(f)
	for m in mine: if _flat(m.p, at) < 0.7: _drop(m) # one grave, one stone
	mine = of(f); if mine.size() >= MOST: _drop(mine[0])
	var n: Node3D = load("res://assets/models/marker.glb").instantiate(); add_child(n); Mats.apply(n, "warden")
	n.position = at + Vector3(0, -1.0, 0); n.rotation = Vector3(randf_range(-0.10, 0.10), f.yaw + randf_range(-0.4, 0.4), randf_range(-0.12, 0.12))
	marks.append({n = n, p = at, o = f, life = LIFE, fuse = -1.0, t = 0.0}); game.fx.dust(at + Vector3(0, 0.05, 0), 0.5); game.fx.flash(at + Vector3(0, 0.3, 0), 0.9, SOUL)
func _drop(m: Dictionary) -> void: marks.erase(m); m.n.queue_free()
## The bell: every marker answers, the nearest first
func toll(f: Fighter) -> void:
	game.sfx.play("gong", f.position, 1.35); game.fx.ring(f.position + Vector3(0, 0.1, 0), 1.6, SOUL); game.fx.flash(f.rig.tip, 1.4, SOUL)
	for m in marks: if m.o == f and m.fuse < 0.0: m.fuse = 0.16 + 0.05 * _flat(m.p, f.position)

# --- the paper double
func leave(f: Fighter) -> void:
	for d in doubles.filter(func(x): return x.o == f): doubles.erase(d); d.n.visible = false
	if not _pool.has(f):
		var g: Node3D = load("res://assets/models/%s.glb" % f.d.model).instantiate(); add_child(g); var mt := ShaderMaterial.new(); mt.shader = load("res://shaders/paper.gdshader")
		for mi: MeshInstance3D in g.find_children("*", "MeshInstance3D", true, false): mi.material_override = mt; mi.lod_bias = 0.30; mi.extra_cull_margin = 1.0; mi.layers = 3
		_pool[f] = g; g.set_meta("sk", g.find_children("*", "Skeleton3D", true, false)[0])
	var n: Node3D = _pool[f]; var sk: Skeleton3D = n.get_meta("sk")
	for i in f.rig.sk.get_bone_count(): sk.set_bone_pose(i, f.rig.sk.get_bone_pose(i))
	n.global_transform = f.rig.model.global_transform; n.visible = true
	doubles.append({n = n, p = f.position, o = f, life = DOUBLE_LIFE, s = f.rig.s, x = n.global_transform}); game.fx.flash(f.rig.chest_w, 0.8, PAPER)
## The double of this fighter, if one is standing
func double_of(f: Fighter) -> Dictionary:
	for d in doubles: if d.o == f: return d
	return {}
## Struck: it takes the blow and bursts in the face of whoever struck it
func burst(d: Dictionary, by: Fighter) -> void:
	if game.net.on and by: # whoever cut it says so, and both PCs see it burst
		if by.puppet: return
		game.net.paper(d.o)
	doubles.erase(d); d.n.visible = false; var at: Vector3 = d.p + Vector3(0, 1.1, 0)
	for k in 3: game.fx.ink(at + Vector3(0, 0.35 * (k - 1), 0), Vector3.UP, 1.2, Color(0.80, 0.77, 0.68))
	game.fx.ring(d.p + Vector3(0, 0.1, 0), BURST, PAPER); game.fx.flash(at, 2.0, Color(1.0, 0.75, 0.45)); game.sfx.play("veil", at, 1.4); game.sfx.play("thud", at, 1.3); game.shake(0.18)
	if by and _flat(by.position, d.p) < BURST + by.d.radius and by.height() < 1.4: by.take_hit(d.o, BURST_HIT[0], BURST_HIT[1], "heavy", "normal", by.rig.chest_w, true)

func step(dt: float) -> void:
	for i in range(marks.size() - 1, -1, -1):
		var m := marks[i]; m.t += dt; m.life -= dt; var up := smoothstep(0.0, 0.16, m.t) * smoothstep(0.0, 0.5, m.life)
		m.n.position.y = -1.0 + up
		if m.fuse > 0.0:
			m.fuse -= dt; m.n.position.y += 0.05 * sin(m.fuse * 90.0)
			if m.fuse <= 0.0: _erupt(m); continue
		if m.life <= 0.0: _drop(m)
	for i in range(doubles.size() - 1, -1, -1):
		var d := doubles[i]; d.life -= dt; var k := smoothstep(0.0, 0.5, d.life); var x: Transform3D = d.x
		d.n.global_transform = Transform3D(Basis(Vector3.UP, 0.03 * sin(d.life * 7.0)) * x.basis * Basis.from_scale(Vector3(1.0, 0.15 + 0.85 * k, 1.0)), x.origin)
		if d.life <= 0.0: d.n.visible = false; game.fx.ink(d.p + Vector3(0, 0.4, 0), Vector3.UP, 0.6, Color(0.80, 0.77, 0.68)); doubles.remove_at(i)
func _erupt(m: Dictionary) -> void:
	var at: Vector3 = m.p; _drop(m)
	game.fx.ring(at + Vector3(0, 0.08, 0), BLAST, SOUL); game.fx.flash(at + Vector3(0, 0.9, 0), 2.6, SOUL, 0.28); game.fx.sparks(at + Vector3(0, 0.4, 0), Vector3.UP, 2.0, SOUL); game.fx.dust(at + Vector3(0, 0.1, 0), 0.9); game.sfx.play("quake", at, 1.25); if game.near_eye(at): game.shake(0.22)
	for foe: Fighter in game.enemies(m.o): if game.phase == "fight" and _flat(foe.position, at) < BLAST + foe.d.radius * 0.5 and foe.height() < 1.0: foe.take_hit(m.o, BLAST_HIT[0], BLAST_HIT[1], "heavy", "normal", foe.rig.chest_w, true)

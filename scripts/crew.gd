class_name Crew extends RefCounted
## Online sieges: up to six PCs, all linked through the host (star shaped, so only the host's address is needed).
## Every PC runs its own fighter and shows the rest as puppets. Whoever is attacked decides the blow on their own PC, as in a duel.
## The host also runs the CPU fighters, the siege itself, and passes on what one guest has to tell the others.
const EVERY := 0.025                ## seconds between two snapshots
const LEN := 59                     ## bytes for one fighter
const HEAD := 0xA5
const RND := 9
var net: Net
var game: Node
var size := 2
var seats: Array = []               ## six places: 0-2 one team, 3-5 the other. {id = 0 for the CPU, pick, ready, num}
var running := false
var key := 0                        ## goes up with every siege, so late packets from the last one are ignored
var _num := 1
var _next := 0.0
var _world := 0.0
var _fresh := {}                    ## host: the newest snapshot of each guest's fighter that has not been passed on yet
var _waiting := {}                  ## host: guests still loading
var _wait_t := 0.0
var _depth := 0
var _was := {}
static var _names: Array = []       ## every move and reaction, so that a snapshot can name one in two bytes
static var _where := {}

static func names() -> Array:
	if _names.is_empty():
		var all := {}
		for d: Dictionary in Moves.ROSTER:
			for e: Dictionary in Arms.sets(d):
				for k in e.moves: all[k] = true
		for k in Moves.REACT: all[k] = true
		all[""] = true; _names = all.keys(); _names.sort()
		for i in _names.size(): _where[_names[i]] = i
	return _names

# --- the lobby. The host keeps the list, guests ask for changes
func open(host: bool) -> void:
	size = 2; seats.clear(); running = false; _num = 1; key = 0; _fresh.clear(); _waiting.clear(); _depth = 0; names()
	for i in 6: seats.append(_cpu())
	if host: seats[0] = {id = 1, pick = game.pick, ready = true, num = 1}
static func _cpu() -> Dictionary: return {id = 0, pick = RND, ready = true, num = 0}
func used(i: int) -> bool: return i % 3 < size
func seat_of(id: int) -> int:
	for i in seats.size(): if seats[i].id == id: return i
	return -1
func mine() -> int: return seat_of(net.my_id())
func people() -> int: return seats.filter(func(s): return s.id != 0).size()
func all_ready() -> bool: return seats.all(func(s): return s.ready)
func _free(team: int) -> int:
	for k in size: if seats[team * 3 + k].id == 0: return team * 3 + k
	return -1
func _humans(team: int) -> int: return range(3).filter(func(k): return seats[team * 3 + k].id != 0).size()
func hello(id: int, pick: int) -> String:
	if running: return "busy"
	var t := 0 if _humans(0) < _humans(1) else 1; var i := _free(t)
	if i < 0: i = _free(1 - t)
	if i < 0: return "full"
	_num += 1; seats[i] = {id = id, pick = clampi(pick, 0, RND), ready = false, num = _num}; return ""
func publish() -> void:
	if not net.host: return
	tell(["crew", size, seats]); net.changed.emit()
## The player here: another place, another fighter, ready or not
func ask(seat: int, pick: int, ready: bool) -> void:
	if net.host: _want(1, seat, pick, true)
	else: to_host(["want", seat, pick, ready])
func change_side() -> void:
	var i := mine()
	if i < 0: return
	var t := 1 - i / 3; ask(t * 3, seats[i].pick, false if not net.host else true)
func set_pick(p: int) -> void: var i := mine(); if i >= 0: ask(i, p, seats[i].ready and net.host)
func set_ready(on: bool) -> void: var i := mine(); if i >= 0: ask(i, seats[i].pick, on)
func _want(id: int, seat: int, pick: int, ready: bool) -> void:
	var i := seat_of(id)
	if i < 0 or running: return
	var s: Dictionary = seats[i]; s.pick = clampi(pick, 0, RND); s.ready = ready
	if seat / 3 != i / 3 and seat >= 0 and seat < 6:
		var j := _free(seat / 3)
		if j >= 0: seats[j] = s; seats[i] = _cpu()
	publish()
func set_size(n: int) -> bool:
	if not net.host or running: return false
	if n == 2:
		if people() > 4: return false
		size = 2
		for t in 2:
			var i := t * 3 + 2
			if seats[i].id != 0:
				var j := _free(t) if _free(t) >= 0 else _free(1 - t); seats[j] = seats[i]; seats[i] = _cpu()
	else: size = 3
	publish(); return true
func can_start() -> bool: return net.host and not running and all_ready()

# --- into the siege
func start() -> void:
	if not can_start(): return
	var who := []; var own := []
	var at := []
	for i in 6:
		if used(i): who.append(seats[i].pick); own.append(maxi(1, seats[i].id)); at.append(seats[i].id)
	var pool := range(Moves.ROSTER.size()).filter(func(p): return not p in who); pool.shuffle()
	for i in who.size(): if who[i] == RND: who[i] = pool.pop_back() if pool.size() else randi() % Moves.ROSTER.size()
	key += 1
	tell(["siege", key, who, own, at]); _waiting.clear()
	for id in net.crowd: _waiting[id] = true
	_begin(who, own, at); _wait_t = net._now() + 20.0
func _begin(who: Array, own: Array, at: Array) -> void:
	running = true; net.on = true; _fresh.clear(); _depth = 0; Net.rec = null; game._menu.close_for_duel(); game.start_siege(who, maxi(0, at.find(net.my_id())), own)
	if not net.host: to_host(["built", key])
func _me() -> int: return game.fighters.find(game.f1)
func back_to_lobby() -> void: tell(["lobby"]); _to_lobby()
func _to_lobby() -> void:
	running = false; net.on = false; Net.rec = null
	for s in seats: if s.id > 1: s.ready = false
	game.quit_to_menu(true); game._menu.open_online(); publish()
## Host: a guest has gone. In the middle of a siege the CPU takes over their fighter.
func left(id: int) -> void:
	var i := seat_of(id); _waiting.erase(id)
	if i >= 0: seats[i] = _cpu()
	if running:
		for f: Fighter in game.fighters: if f.owner_id == id: tell(["own", key, f.nid]); _take_over(f)
	publish()
func _take_over(f: Fighter) -> void:
	f.owner_id = 1; f.link_reset(); _fresh.erase(f.nid); f.puppet = not net.host
	if game.phase == "fight" and game.siege.up(f): game.hud.banner("%s: THE CPU TAKES OVER" % f.d.name, Color(0.9, 0.88, 0.8), 1.4)
	if not net.host: return
	game.siege.cpu(f)
	if f.st == Fighter.S.DEAD:
		if not game.siege.back.has(f): game.siege._down(f.foe, f)
	elif f.st != Fighter.S.HELD: f.rig.visible = true; f._to_move()

# --- sending
func tell(m: Array, but := 0) -> void:
	for id in net.crowd: if id != but: net._send(m, true, id)
func to_host(m: Array) -> void: net._send(m, true, 1)
func step() -> void:
	if not running: return
	if game.phase == "wait":
		if net.host and (_waiting.is_empty() or net._now() > _wait_t): game.siege.start_half(0)
		return
	if not game.phase in ["fight", "turn", "end"]: return
	var now: float = net._now()
	if now >= _next:
		_next = now + EVERY; var own := {}
		for f: Fighter in game.fighters: if not f.puppet: own[f.nid] = pack(f)
		if net.host:
			for id in net.crowd:
				var b := _head()
				for i in own: b.append_array(own[i])
				for i in _fresh: if game.fighters[i].owner_id != id: b.append_array(_fresh[i])
				net._send_raw(b, id)
			_fresh.clear()
		else:
			var b := _head()
			for i in own: b.append_array(own[i])
			net._send_raw(b, 1)
	if net.host and now >= _world and game.phase == "fight":
		_world = now + 0.1; var s: Siege = game.siege
		for id in net.crowd: net._send(["w", key, s.half, s.stage, s.clock, s.used, s.gate, s.taken, s.contested], false, id)
func _head() -> PackedByteArray: return PackedByteArray([HEAD, key % 256])

# --- one fighter in 59 bytes
static func _ang(a: float) -> int: return int(wrapf(a, -PI, PI) / PI * 32767.0)
static func _u16(v: float) -> int: return clampi(roundi(v), 0, 65535)
static func _s16(v: float) -> int: return clampi(roundi(v), -32768, 32767)
func pack(f: Fighter) -> PackedByteArray:
	var p := f.net_state(); var b := PackedByteArray(); b.resize(LEN)
	b[0] = f.nid; b[1] = f.life; b[2] = f.foe.nid; b.encode_u16(3, p[0] & 0xffff); b[5] = p[1]; b.encode_u16(6, _u16(p[2] * 1000.0)); b.encode_u16(8, _where.get(p[3], 0))
	b.encode_s16(10, _s16(p[4].x * 500.0)); b.encode_s16(12, _s16(p[4].z * 500.0)); b.encode_s16(14, _ang(p[5])); b.encode_s16(16, _s16(p[6].x * 500.0)); b.encode_s16(18, _s16(p[6].z * 500.0))
	b.encode_u16(20, _u16(p[7] * 1000.0)); b.encode_s16(22, _s16(p[8] * 500.0)); b.encode_u16(24, _u16(p[9] * 20.0)); b.encode_u16(26, _u16(p[10] * 100.0)); b.encode_u16(28, _u16(p[11] * 100.0)); b.encode_u16(30, _u16(p[13] * 1000.0))
	b[32] = int(p[12] == 1) | int(p[14]) << 1 | int(p[15]) << 2 | int(p[18]) << 3 | int(p[21]) << 4 | int(p[23]) << 5 | int(p[26]) << 6
	b.encode_s16(33, _ang(atan2(p[16].x, p[16].z))); b.encode_u16(35, _u16(p[17] * 1000.0)); b.encode_s8(37, clampi(roundi(p[19] * 100.0), -127, 127)); b[38] = clampi(p[20], 0, 255)
	b.encode_u16(39, _u16(p[22] * 100.0)); b.encode_u16(41, _u16(p[24] * 1000.0)); b.encode_u16(43, _u16(p[25] * 1000.0)); b[45] = 0; b[46] = 0
	for i in 6: b.encode_u16(47 + 2 * i, f.acks[i])
	return b
static func unpack(b: PackedByteArray) -> Array:
	var g := b[32]; var a := b.decode_s16(33) / 32767.0 * PI; var n := b.decode_u16(8)
	return [b.decode_u16(3), b[5], b.decode_u16(6) / 1000.0, _names[n] if n < _names.size() else "", Vector3(b.decode_s16(10) / 500.0, 0, b.decode_s16(12) / 500.0), b.decode_s16(14) / 32767.0 * PI, Vector3(b.decode_s16(16) / 500.0, 0, b.decode_s16(18) / 500.0),
		b.decode_u16(20) / 1000.0, b.decode_s16(22) / 500.0, b.decode_u16(24) / 20.0, b.decode_u16(26) / 100.0, b.decode_u16(28) / 100.0, g & 1, b.decode_u16(30) / 1000.0, bool(g & 2), bool(g & 4), Vector3(sin(a), 0, cos(a)), b.decode_u16(35) / 1000.0, bool(g & 8), b.decode_s8(37) / 100.0, b[38], bool(g & 16), b.decode_u16(39) / 100.0, bool(g & 32), b.decode_u16(41) / 1000.0, b.decode_u16(43) / 1000.0, bool(g & 64)]
func got_raw(b: PackedByteArray, from: int) -> void:
	if not running or b.size() < 2 or b[1] != key % 256 or not game.phase in ["fight", "turn", "end"]: return
	for o in range(2, b.size() - LEN + 1, LEN):
		var e := b.slice(o, o + LEN)
		if e[0] >= game.fighters.size() or e[2] >= game.fighters.size() or e[5] >= Fighter.S.size(): continue
		var f: Fighter = game.fighters[e[0]]
		if not f.puppet or (net.host and f.owner_id != from): continue
		if net.host: _fresh[f.nid] = e
		if e[1] != f.life: continue # from before they fell, or about a return we have not heard of yet
		var a := e.decode_u16(47 + 2 * _me()); var settled: bool = a >= f.need_state
		if settled and game.fighters[e[2]].team != f.team: f.foe = game.fighters[e[2]]
		f.net_take(unpack(e), settled, a >= f.need_res)

# --- receiving. True if it was one of ours
func got(m: Array, from: int) -> bool:
	match m[0]:
		"crew":
			if net.host or m.size() < 3 or not m[2] is Array or m[2].size() != 6: return true
			if net.state == "joining": open(false); net.state = "crew"
			size = 3 if m[1] == 3 else 2; seats = m[2]; if not running: net.changed.emit()
		"want": if net.host and m.size() > 3: _want(from, int(m[1]), int(m[2]), bool(m[3]))
		"siege": if not net.host and not running: key = m[1]; _begin(m[2], m[3], m[4])
		"built": if net.host and m[1] == key: _waiting.erase(from)
		"lobby": if not net.host and running: _to_lobby()
		"do": if not net.host and running and m[1] == key and m[2] in ["_half", "_next", "_fell", "_come_back", "_ends"]: var r: Variant = Net.rec; Net.rec = null; game.siege.callv(m[2], m[3]); Net.rec = r
		"own": if not net.host and running and m[1] == key: _take_over(game.fighters[m[2]])
		"w":
			var s: Siege = game.siege
			if running and m[1] == key and game.phase == "fight" and s.half == m[2] and s.stage == m[3]: s.clock = m[4]; s.used = m[5]; s.gate = m[6]; s.taken = m[7]; s.contested = m[8]
		"fell":
			if net.host and running and m[1] == key and _theirs(m[2], from) and _who(m[3]) and game.phase == "fight": game.siege._down(game.fighters[m[3]], game.fighters[m[2]])
		"gate":
			if net.host and running and m[1] == key and game.siege.stage == 0: game.siege.gate = maxf(0.0, game.siege.gate - clampf(m[2], 0.0, 400.0))
		"torn":
			if running and m[1] == key and _who(m[2]):
				var d: Dictionary = game.field.double_of(game.fighters[m[2]])
				if not d.is_empty(): game.field.burst(d, null)
				if net.host: tell(m, from)
		"hit":
			if running and m[1] == key and _who(m[2]) and _who(m[3]) and (not net.host or _theirs(m[3], from)): _apply(game.fighters[m[2]], game.fighters[m[3]], m)
			if net.host and running: tell(m, from)
		_: return false
	return true
func _who(i: Variant) -> bool: return i is int and i >= 0 and i < game.fighters.size()
func _theirs(i: Variant, id: int) -> bool: return _who(i) and game.fighters[i].owner_id == id

# --- a blow. p is whoever it changes besides the one deciding it (by), see Net.begin
func paper(o: Fighter) -> void:
	var m := ["torn", key, o.nid]
	if net.host: tell(m)
	else: to_host(m)
func begin(p: Fighter) -> void:
	_depth += 1
	if _depth > 1: return
	Net.rec = []; _was = {qi = p.qi, es = p.essence, hp = p.hp, sq = p.seq, cb = p.combo, pw = p.power}
	if p.puppet: p.stop = 0.0
func commit(p: Fighter, by: Fighter) -> void:
	if _depth == 0: return
	_depth -= 1
	if _depth > 0: return
	var e := {fx = Net.rec, stop = p.stop}; Net.rec = null; var n := 0
	if p.puppet:
		e.merge({dq = p.qi - _was.qi, de = p.essence - _was.es, dh = p.hp - _was.hp, dp = p.power - _was.pw, cb = p.combo - _was.cb, ct = p.combo_t, hits = p.hit_i.keys().filter(func(k): return k is int), move = p.move})
		p.sent += 1; n = p.sent; p.need_res = n
		if p.seq != _was.sq: e.st = p.st; e.react = p.react; e.vel = p.vel; e.yaw = p.yaw; p.need_state = n
	elif e.fx.is_empty(): return
	var m := ["hit", key, p.nid, by.nid, p.life, n, _me(), e]
	if net.host: tell(m)
	else: to_host(m)
func _apply(p: Fighter, by: Fighter, m: Array) -> void:
	var e: Dictionary = m[7]; var about: bool = game.f1 in [p, by]
	for x: Array in e.fx: _replay(x[0], x[1], p, by, about)
	if p.puppet:
		if e.stop > 0.0: p.stop = e.stop; by.stop = e.stop
		return
	if m[5] == 0: return
	p.acks[clampi(m[6], 0, 5)] = m[5]
	if m[4] == p.life: net.take_blow(p, by, e)
func _replay(n: String, a: Array, p: Fighter, by: Fighter, about: bool) -> void:
	match n:
		"shake", "slowmo", "pulse", "banner": if about: net._replay(n, a)
		"slash": game.fx.slash_mark(a[0], p)
		"exec": if about: game.start_exec_cam(by)
		"exec_end": if about: game.end_exec_cam()
		_: net._replay(n, a)

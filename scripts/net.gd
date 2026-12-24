class_name Net extends Node
## Online: a direct link between PCs. Duels are handled here, sieges for up to six in crew.gd, which uses the same link.
## Duels: a direct link between two PCs, made for Hamachi (any address one PC can reach works).
## Each PC runs its own fighter and shows the other as a puppet fed about 60 times a second. Whoever is being attacked decides
## what happened, on their own screen, so a parry that looks right is right whatever the lag. The result goes back as an event.
signal changed
const PORT := 27800
const PROTO := 12
const JOIN_TIMEOUT := 8.0
static var rec: Variant = null      ## while a blow is being decided: the effects to replay on the other PC

var game: Node
var on := false                     ## an online duel is running
var host := false
var state := ""                     ## "" | hosting | joining | linked (a duel) | crew (the lobby of a siege, or the siege itself)
var crew := Crew.new()
var crowd: Array[int] = []          ## crew host: the guests who are in
var note := ""                      ## what went wrong, for the menu
var died := false
var foe_pick := 0                   ## the fighter the other player chose
var map := [-1, false]              ## guest: the host's cursor on the map screen, and whether it is settled
var foe_hover := 0                  ## the tile their cursor is on, which can also be the random one
var foe_locked := false
var port := PORT
var lag := 0.0                      ## testing only: one-way delay, jitter (seconds) and loss (0..1) added to what we send
var jitter := 0.0
var loss := 0.0
var snaps := 0
var ver := 0                        ## testing only: pretend to be another version
var _peer: ENetMultiplayerPeer
var _other := 0
var _gone := false
var _left: Array[int] = []
var _there := {}                    ## who is connected, let in or not
var _key := 0                       ## goes up every round, so late packets from the last one are ignored
var _out: Array = []
var _last_rel := 0.0
var _sent := 0
var _need_state := 0
var _need_res := 0
var _ack := 0
var _depth := 0
var _before := {}
var _next_send := 0.0
var _t0 := 0.0

func my_id() -> int: return 1 if _peer == null or host else _peer.get_unique_id()
func _ready() -> void: crew.net = self; crew.game = game; process_mode = PROCESS_MODE_ALWAYS; process_priority = 10
func _now() -> float: return Time.get_ticks_usec() / 1e6
## Both sides need the same moves, or the duel would drift apart
static func build() -> int: return hash([PROTO, Moves.ROSTER, Moves.REACT, Arms.MORE, Arms.SECOND, Arena.count(), Siege.GATE_HP, Siege.TAKE, Siege.LIMIT, Siege.BACK])

## This PC's Hamachi address, or "" if Hamachi is not running
static func hamachi() -> String:
	for i in IP.get_local_interfaces():
		if String(i.friendly).containsn("hamachi"):
			for a: String in i.addresses: if a.is_valid_ip_address() and a.contains(".") and not a.begins_with("169.254"): return a
	return ""
static func lan() -> String:
	for a in IP.get_local_addresses(): if a.begins_with("192.168.") or a.begins_with("10."): return a
	return ""

func start_host(p := PORT, siege := false) -> bool:
	leave(); port = p; _peer = ENetMultiplayerPeer.new()
	var h := hamachi()
	if h != "": _peer.set_bind_ip(h) # listen on Hamachi only, not on every network this PC is part of
	if _peer.create_server(port, 8 if siege else 1) != OK: return _fail("Port %d is busy. Is another copy of the game already hosting?" % port)
	host = true; state = "crew" if siege else "hosting"; note = ""; if siege: crew.open(true)
	_wire(); changed.emit(); return true
func join(address: String) -> bool:
	leave(); var a := address.strip_edges(); var p := PORT
	if a.count(":") == 1: p = a.get_slice(":", 1).to_int(); a = a.get_slice(":", 0)
	if not a.is_valid_ip_address() or p <= 0: return _fail("Type the host's Hamachi address, four numbers such as 25.1.2.3")
	_peer = ENetMultiplayerPeer.new()
	if _peer.create_client(a, p) != OK: return _fail("Could not start a connection to %s." % a)
	host = false; state = "joining"; note = ""; _t0 = _now(); _wire(); changed.emit(); return true
func _wire() -> void:
	_peer.peer_connected.connect(func(id: int):
		_there[id] = true; var e := _peer.get_peer(id)
		if e: e.set_timeout(32, 3000 if state == "hosting" else 6000, 7000 if state == "hosting" else 14000) # sieges take longer to load
		if state == "crew": return
		_other = id
		if not host: _send(["hi", build() + ver, game.pick], true))
	_peer.peer_disconnected.connect(func(id: int):
		_there.erase(id)
		if state == "crew" and host: _left.append(id)
		else: _gone = true) # dealt with after poll(): the link must not be torn down inside it
func _fail(m: String) -> bool: leave(); note = m; changed.emit(); return false
func _lost(m: String) -> void:
	if state == "": return
	var was := on; leave(); note = m
	if was: game.quit_to_menu(); game._menu.open_online()
	else: changed.emit()
func leave() -> void:
	var p := _peer; var o := _other; var was := state; var gone := _gone; var cr := crowd.duplicate(); crowd.clear(); _left.clear(); _there.clear(); crew.running = false
	_peer = null; _other = 0; _gone = false; on = false; state = "" # first, because closing reports a disconnect back to us
	if p and p.get_connection_status() != MultiplayerPeer.CONNECTION_DISCONNECTED:
		for id in cr if was == "crew" and host else []:
			if p.get_peer(id): p.get_peer(id).peer_disconnect_now()
		if o != 0 and was in ["linked", "crew"] and not gone and p.get_peer(o): p.get_peer(o).peer_disconnect_now()
		p.close()
	host = false; _out.clear(); _last_rel = 0.0; died = false; rec = null; _depth = 0; _key = 0; _sent = 0; _ack = 0; _need_state = 0; _need_res = 0
func ping() -> int:
	if state == "crew" and host: return crowd.map(func(id): return int(_peer.get_peer(id).get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME)) if _peer.get_peer(id) else 0).reduce(func(a, b): return maxi(a, b), 0)
	var e := _peer.get_peer(_other) if _peer and _other != 0 else null
	return int(e.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME)) if e else 0

func _send(m: Array, reliable: bool, to := 0) -> void: _post(var_to_bytes(m), reliable, to if to != 0 else _other)
func _send_raw(b: PackedByteArray, to: int) -> void: _post(b, false, to)
func _post(b: PackedByteArray, reliable: bool, to: int) -> void:
	if _peer == null or to == 0: return
	if not reliable and loss > 0.0 and randf() < loss: return
	if lag <= 0.0: _put(b, reliable, to); return
	var at := _now() + lag + randf() * jitter
	if reliable: at = maxf(at, _last_rel); _last_rel = at
	_out.append([at, b, reliable, to])
func _put(b: PackedByteArray, reliable: bool, to: int) -> void:
	if host and not _there.has(to): return # gone in the meantime
	_peer.set_target_peer(to); _peer.transfer_channel = 1 if reliable else 2
	_peer.transfer_mode = MultiplayerPeer.TRANSFER_MODE_RELIABLE if reliable else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE_ORDERED
	_peer.put_packet(b)

func _process(_dt: float) -> void:
	if _peer == null: return
	_peer.poll()
	if _gone:
		if state == "hosting": _gone = false; _other = 0 # someone tried and left: keep waiting
		elif state == "linked": _lost("The other player left or the connection dropped."); return
		elif state == "crew": _lost("The host closed the siege or the connection dropped."); return
	while _left.size():
		var id: int = _left.pop_back()
		if id in crowd: crowd.erase(id); crew.left(id)
	if state == "joining" and (_now() - _t0 > JOIN_TIMEOUT or _peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED):
		_fail("No answer. Check that the host is on the waiting screen, that you share a Hamachi network, and that Windows Firewall on the host's PC allows the game."); return
	while _peer and _peer.get_available_packet_count() > 0:
		var from := _peer.get_packet_peer(); var raw := _peer.get_packet()
		if raw.size() > 0 and raw[0] == Crew.HEAD: crew.got_raw(raw, from); continue
		var m: Variant = bytes_to_var(raw)
		if m is Array and m.size() > 0 and m[0] is String:
			if not (state in ["crew", "joining"] and _crew_got(m, from)): _got(m)
	if _peer == null: return
	var i := 0
	while i < _out.size():
		if _out[i][0] <= _now(): var q: Array = _out[i]; _out.remove_at(i); _put(q[1], q[2], q[3])
		else: i += 1
	if not on: return
	if state == "crew": crew.step(); return
	if died:
		died = false
		if host: _ko(false)
		else: _send(["dead", _key], true)
	if game.phase in ["fight", "ko", "end"] and _now() >= _next_send:
		_next_send = _now() + 0.0155; _send(["s", _key, _ack, game.f1.net_state()], false)

func _crew_got(m: Array, from: int) -> bool:
	if host and not from in crowd: # not in yet: all they can do is introduce themselves
		if m[0] == "hi" and m.size() > 2:
			var no := "no" if m[1] != build() else crew.hello(from, int(m[2]))
			if no != "": _send([no], true, from); _peer.poll()
			else: crowd.append(from); crew.publish()
		return true
	return crew.got(m, from)
func _got(m: Array) -> void:
	match m[0]:
		"hi":
			if not host or state != "hosting": return
			if m.size() < 3 or m[1] != build(): _send(["no"], true); _peer.poll(); return
			state = "linked"; _foe(m[2]); _send(["ok", game.pick], true); changed.emit()
		"no": _lost("You and the host have different versions of the game. Use the same copy on both PCs.")
		"busy": _lost("They are in the middle of a siege. Try again when it is over.")
		"full": _lost("Every place in that siege is taken.")
		"ok": state = "linked"; _foe(m[1]); changed.emit()
		"pick":
			if on: return
			foe_hover = clampi(int(m[1]), 0, SelectScreen.RND); foe_locked = bool(m[2])
			if foe_hover < Moves.ROSTER.size(): foe_pick = foe_hover
			else: foe_locked = false
			game._menu.foe_changed()
		"set":
			if not host and not on: map = [-1, false]; _foe(m[1]); game._menu.settle(foe_pick, clampi(int(m[2]), 0, Moves.ROSTER.size() - 1))
		"map":
			if not host and not on: map = [clampi(int(m[1]), 0, Arena.count()), bool(m[2])]; game._menu.map_changed()
		"go":
			if not host: game.map_now = clampi(int(m[4]), 0, Arena.count() - 1); _key = m[1]; _foe(m[2]); game.pick = clampi(int(m[3]), 0, Moves.ROSTER.size() - 1); on = true; game._menu.close_for_duel(); game.start_match("online")
		"round":
			if on and not host: _key = m[1]; game.round_n = m[2]; game.begin_round()
		"ko":
			if on and not host and m[1] == _key: game.do_ko(game.f2 if m[2] else game.f1)
		"end":
			if on and not host: game.finish_match()
		"paper":
			if on and game.f1: var d: Dictionary = game.field.double_of(game.f1); if not d.is_empty(): game.field.burst(d, null)
		"lobby":
			if on and not host: _to_lobby()
		"dead":
			if on and host and m[1] == _key: _ko(true)
		"s":
			if on and m[1] == _key and game.phase in ["fight", "ko", "end"]: game.f2.net_take(m[3], int(m[2]) >= _need_state, int(m[2]) >= _need_res)
		"e":
			if on: _ack = m[1]; if m[2] == _key: _apply(m[3])

# --- match flow: the host decides when rounds start and who won them
func start() -> void:
	if not host or state != "linked": return
	_key += 1; on = true; _send(["go", _key, game.pick, foe_pick, game.map_now], true); game._menu.close_for_duel(); game.start_match("online")
## Where our cursor is on the select screen, and whether we have chosen
func set_pick(tile: int, locked: bool) -> void: if state == "linked": _send(["pick", tile, locked], true)
## Both have chosen: the host fixes the picks before the versus splash, so a late change of mind cannot split the two PCs
func send_set() -> void: map = [-1, false]; _send(["set", game.pick, foe_pick], true)
func _foe(i: Variant) -> void: foe_pick = clampi(int(i), 0, Moves.ROSTER.size() - 1); foe_hover = foe_pick; foe_locked = false
## The host moves over the maps, then settles on one
func set_map(i: int, chosen: bool) -> void: if state == "linked" and host: _send(["map", i, chosen], true)
func paper(o: Fighter) -> void:
	if state == "crew": crew.paper(o)
	else: _send(["paper"], true)
func next_round() -> void: _key += 1; _send(["round", _key, game.round_n], true)
func end_match() -> void: _send(["end"], true)
func back_to_lobby() -> void: _send(["lobby"], true); _to_lobby()
func _to_lobby() -> void: on = false; foe_hover = foe_pick; foe_locked = false; game.quit_to_menu(true); game._menu.open_online()
func _ko(host_won: bool) -> void:
	if game.phase != "fight": return
	_send(["ko", _key, host_won], true); game.do_ko(game.f1 if host_won else game.f2)

# --- deciding a blow. begin() and commit() wrap anything on this PC that changes the opponent; what changed is sent to its owner.
static func put(n: String, a: Array) -> void: if rec != null: rec.append([n, a])
func begin(p: Fighter) -> void:
	if not on: return
	if state == "crew": crew.begin(p); return
	_depth += 1
	if _depth > 1: return
	rec = []; _before = {qi = p.qi, es = p.essence, hp = p.hp, sq = p.seq, cb = p.combo, pw = p.power}; p.stop = 0.0
func commit(p: Fighter, by: Fighter) -> void:
	if on and state == "crew": crew.commit(p, by); return
	if not on or _depth == 0: return
	_depth -= 1
	if _depth > 0: return
	var e := {fx = rec, dq = p.qi - _before.qi, de = p.essence - _before.es, dh = p.hp - _before.hp, dp = p.power - _before.pw, stop = p.stop, cb = p.combo - _before.cb, ct = p.combo_t, hits = p.hit_i.keys().filter(func(k): return k is int), move = p.move}
	rec = null; _sent += 1; _need_res = _sent
	if p.seq != _before.sq: e.st = p.st; e.react = p.react; e.vel = p.vel; e.yaw = p.yaw; e.pos = p.position; _need_state = _sent
	_send(["e", _sent, _key, e], true)
func _apply(e: Dictionary) -> void:
	for x: Array in e.fx: _replay(x[0], x[1])
	take_blow(game.f1, game.f2, e)
## What the other PC decided about one of our fighters
func take_blow(me: Fighter, foe: Fighter, e: Dictionary) -> void:
	if me.st == Fighter.S.DEAD: return
	me.qi = clampf(me.qi + e.dq, 0.0, me.d.qi); me.essence = clampf(me.essence + e.de, 0.0, Fighter.ESSENCE_MAX); me.hp += e.dh; me.power = clampf(me.power + e.dp, 0.0, 100.0)
	if e.dp > 0.0: me._cool = 3.5
	if e.cb != 0: me.combo += e.cb; me.combo_t = e.ct
	if me.st == Fighter.S.ATTACK and me.move == e.move: for k in e.hits: me.hit_i[k] = true; me._hit_on.get_or_add(foe, {})[k] = true
	if e.dh < 0.0: me.glow = Color(1, 0.75, 0.62, 0.35); me.combo_t = 0.5
	if e.stop > 0.0: me.stop = e.stop; foe.stop = e.stop
	if not e.has("st"): return
	if e.st == Fighter.S.DEAD: me._die(foe); return
	if e.st == Fighter.S.EXEC: # our grab caught them
		if me.st != Fighter.S.HELD: me.foe = foe; me.enter_throw()
		return
	if me.st in [Fighter.S.VEIL, Fighter.S.EXEC]: return
	if e.react == "clash" and _now() - me.clashed < 0.35: return
	if e.st == Fighter.S.HELD: me.foe = foe; me.react = "held"; me._enter(Fighter.S.HELD, 0.12); me.vel = Vector3.ZERO; me.yaw = e.yaw; me.air = 0.0; me.vy = 0.0
	elif e.st == Fighter.S.REACT and Moves.REACT.has(e.react):
		me.do_react(e.react); me.vel = e.vel
		if e.react == "broken": me.qi = 0.0
	me._buf = ""
func _replay(n: String, a: Array) -> void:
	match n:
		"sfx": game.sfx.play(a[0], a[1], a[2])
		"sparks": game.fx.sparks(a[0], a[1], a[2], a[3])
		"ink": game.fx.ink(a[0], a[1], a[2], a[3])
		"dust": game.fx.dust(a[0], a[1])
		"flash": game.fx.flash(a[0], a[1], a[2], a[3])
		"ring": game.fx.ring(a[0], a[1], a[2])
		"slash": game.fx.slash_mark(a[0], game.f1)
		"shake": game.shake(a[0])
		"slowmo": game.slowmo(a[0], a[1])
		"pulse": game.post_pulse(a[0])
		"banner": game.hud.banner(a[0], a[1], a[2])
		"exec": game.start_exec_cam(game.f2)
		"exec_end": game.end_exec_cam()

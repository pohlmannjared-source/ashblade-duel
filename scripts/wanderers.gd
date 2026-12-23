class_name Wanderers
## The last three to arrive: Shi Gu, Qing Luo and Lu Yan. Same format as moves.gd; the second weapons and extra strings are here too.

# ================================================================== Shi Gu
## The coffin is dragged behind and swung from there. Slams plant grave markers, and the bell calls them up. Nobody is slower.
const WARDEN := {
	name = "SHI GU", full = "Shi Gu, the Grave Warden", title = "The Grave Warden", model = "warden", weapon = "coffin", nimble = false, evade = "shoulder", voice = 0.68, tint = Color(0.36, 1.0, 0.46), trail = Color(0.55, 0.95, 0.58), loose = 0.85, push = 1.3, crowded = true, gait = "lurch", girth = 0.09,
	hp = 1170.0, qi = 118.0, run = 3.5, walk = 2.1, sprint = 5.3, blade = [0.24, 1.42], reach = 1.35, near = 1.34, range = 3.2, edge_range = [0.0, 0.0], gap = 0.17, radius = 0.46, armor = true, cost_azure = 25.0, cost_crimson = 40.0,
	stance = {hy = -0.24, hyaw = -16, hpit = 12, cyaw = -22, cpit = 30, crol = -8, raz = -78, rr = 0.46, rh = 0.98, baz = -152, bel = -30, l2h = 0, laz = 26, lr = 0.50, lh = 1.02, lfx = 0.23, lfz = 0.28, lfy = 14, rfx = -0.26, rfz = -0.28, rfy = -50, look = 1.0},
	guard = {hy = -0.22, hyaw = -6, hpit = 8, cyaw = -4, cpit = 22, crol = 0, raz = -6, rr = 0.50, rh = 1.66, baz = 0, bel = -82, l2h = 1, lfx = 0.20, lfz = 0.24, rfx = -0.22, rfz = -0.32, rfy = -40},
	sprint_pose = {hy = -0.18, hpit = 18, cpit = 38, cyaw = -14, hyaw = -6, crol = 0, raz = -116, rr = 0.46, rh = 0.94, baz = -170, bel = -26, l2h = 0, laz = 60, lr = 0.50, lh = 0.90},
	style = "Coffin and bell.  Rules the ground", rate = [0.2, 1.0, 0.9],
	show = {keys = [ # heaves the coffin over, stands it up and lays an arm across it
		[0.0, {raz = -70, rr = 0.46, rh = 1.0, baz = -165, bel = -28, cyaw = -50, hyaw = -30, cpit = 34, hy = -0.34, l2h = 1, look = 0}],
		[0.34, {raz = -20, rr = 0.36, rh = 1.86, baz = -20, bel = 118, cyaw = 0, hyaw = 0, cpit = -16, hy = -0.02, lfl = 0.12, lfz = 0.3}],
		[0.62, {raz = -2, rr = 0.60, rh = 1.10, baz = 2, bel = -30, cpit = 44, hy = -0.44, lfl = 0, lfz = 0.50, rfz = -0.36, look = 0.6}],
		[0.90, {hy = -0.45, cpit = 42}],
		[1.55, {raz = -36, rr = 0.52, rh = 1.62, baz = -30, bel = -82, l2h = 0, laz = 14, lr = 0.40, lh = 1.34, cpit = 20, cyaw = -14, hyaw = -10, hy = -0.14, lfz = 0.20, rfz = -0.24, look = 0.95}]]},
	lock = {keys = [
		[0.0, {raz = -40, rr = 0.42, rh = 1.4, baz = -60, bel = 60, cyaw = -30, cpit = 16, hy = -0.24, l2h = 1}],
		[0.20, {raz = -16, rr = 0.34, rh = 1.9, baz = 0, bel = 120, cpit = -14, hy = -0.06, lfl = 0.12}],
		[0.42, {raz = 0, rr = 0.60, rh = 1.02, bel = -30, cpit = 46, hy = -0.46, lfl = 0, lfz = 0.5}],
		[0.78, {hy = -0.40, cpit = 30, raz = -30, rh = 1.2, bel = -50}],
		[1.0, {raz = -76, rr = 0.50, rh = 1.20, baz = -100, bel = 74, l2h = 0, laz = 30, lr = 0.44, lh = 1.16, cyaw = -14, cpit = 24, hy = -0.26}]]},
	light = ["l1", "l2", "l3"], sprint_light = "l5", heavy = {neutral = "h1", early = "h2", late = "h3", sprint = "h2"},
	moves = {
		# hauls it round from behind; the coffin pulls the body after it
		l1 = {dur = 1.06, cancel = 0.54, hits = [[0.28, 0.44, 79, 10, "light"]], go = [0.10, 0.40, 1.7], sfx = "swing_heavy", keys = [
			[0.0, {raz = -74, rr = 0.44, rh = 1.0, baz = -150, bel = -22, cyaw = -60, hyaw = -34, hy = -0.28, l2h = 1, spin = 0}],
			[0.18, {baz = -170, bel = -14, cyaw = -88, hyaw = -54, hy = -0.40, hz = -0.12, crol = 14, cpit = 32, lfl = 0.12, lfz = 0.4}],
			[0.35, {raz = -6, rr = 0.54, rh = 1.10, baz = -6, bel = -2, cyaw = 0, hyaw = -2, hy = -0.34, hz = 0.2, crol = 0, cpit = 22, lfl = 0, lfz = 0.64}],
			[0.46, {raz = 40, rr = 0.46, rh = 1.14, baz = 108, bel = 2, cyaw = 64, hyaw = 36, crol = -16, rfl = 0.12, rfz = 0.05}],
			[0.62, {raz = 34, baz = 152, bel = 16, rh = 1.3, cyaw = 48, rfl = 0, hy = -0.22, crol = -6}],
			[1.06, {rest = 1}]]},
		# lets it swing back the other way, lower
		l2 = {dur = 1.16, cancel = 0.62, hits = [[0.32, 0.48, 83, 11, "light"]], go = [0.10, 0.42, 1.6], sfx = "swing_heavy", keys = [
			[0.0, {raz = 34, rr = 0.46, rh = 1.2, baz = 140, bel = 10, cyaw = 56, hyaw = 32, hy = -0.26, l2h = 1, spin = 0}],
			[0.20, {raz = 44, baz = 172, bel = -14, rh = 0.96, cyaw = 84, hyaw = 50, hy = -0.42, crol = -16, cpit = 34, rfl = 0.14, rfz = 0.1}],
			[0.39, {raz = -2, rr = 0.55, rh = 1.04, baz = 6, bel = 0, cyaw = 0, hyaw = 0, rfl = 0, rfz = 0.56, lfz = -0.32, hy = -0.34, hz = 0.2, crol = 0, cpit = 22}],
			[0.50, {raz = -54, rr = 0.46, baz = -110, bel = 4, cyaw = -62, hyaw = -34, crol = 14}],
			[0.68, {raz = -50, baz = -150, bel = 26, rh = 1.3, cyaw = -44, hy = -0.2}],
			[1.16, {rest = 1}]]},
		# up over the hump, and down: the first grave
		l3 = {dur = 1.52, cancel = 1.02, armor = true, hits = [[0.52, 0.68, 111, 15, "knock"]], mark = [0.64, 1.45], go = [0.16, 0.58, 2.0], sfx = "swing_heavy", quake = 0.46, keys = [
			[0.0, {raz = -50, rr = 0.44, rh = 1.1, baz = -130, bel = 30, cyaw = -40, hyaw = -24, hy = -0.32, l2h = 1, spin = 0}],
			[0.26, {raz = -24, rr = 0.36, rh = 1.70, baz = -30, bel = 124, cyaw = -20, hyaw = -10, hy = -0.10, cpit = 4, lfl = 0.1}],
			[0.42, {raz = -8, rr = 0.34, rh = 1.94, baz = 0, bel = 128, cyaw = 0, hyaw = 0, cpit = -24, hy = 0.0, lfl = 0.24, lfz = 0.3}],
			[0.60, {raz = 0, rr = 0.62, rh = 1.10, baz = 2, bel = -22, cpit = 48, hy = -0.46, hz = 0.14, lfl = 0, lfz = 0.62, rfz = -0.40}],
			[0.70, {rh = 1.02, bel = -30, hy = -0.50}],
			[1.00, {hy = -0.48}],
			[1.52, {rest = 1}]]},
		# from a sprint: gets behind the coffin and rams
		l5 = {dur = 1.22, cancel = 0.76, armor = true, hits = [[0.20, 0.44, 93, 13, "heavy"]], go = [0.02, 0.42, 3.6], sfx = "swing_heavy", quake = 0.14, near = 1.4, keys = [
			[0.0, {raz = -40, rr = 0.40, rh = 1.16, baz = -10, bel = 20, cyaw = -40, hyaw = -20, hy = -0.26, cpit = 34, l2h = 1, spin = 0}],
			[0.22, {raz = -10, rr = 0.58, rh = 1.14, baz = 0, bel = 0, cyaw = -10, hyaw = -6, hy = -0.36, hz = 0.22, cpit = 38, lfz = 0.62, rfz = -0.46}],
			[0.44, {rr = 0.62, bel = 8, hy = -0.32}],
			[0.68, {cpit = 14, hz = 0.0, hy = -0.22, rr = 0.46, bel = 30}],
			[1.22, {rest = 1}]]},
		# the big one, straight down
		h1 = {dur = 1.62, cancel = 1.10, hold = 0.42, armor = true, hits = [[0.58, 0.74, 166, 25, "heavy"]], mark = [0.70, 1.5], go = [0.40, 0.64, 2.6], sfx = "swing_heavy", quake = 0.5, keys = [
			[0.0, {raz = -60, rr = 0.44, rh = 1.1, baz = -140, bel = 0, cyaw = -56, hyaw = -34, hy = -0.30, l2h = 1, spin = 0}],
			[0.24, {raz = -34, rr = 0.36, rh = 1.76, baz = -50, bel = 120, cyaw = -30, hyaw = -16, hy = -0.14, crol = 10, cpit = 0}],
			[0.42, {raz = -14, rr = 0.32, rh = 1.98, baz = -4, bel = 142, cyaw = -6, hyaw = -2, hy = -0.20, hz = -0.14, crol = 0, cpit = -30, rfl = 0.04}],
			[0.54, {rfl = 0.22, rfz = 0.3, hz = 0.1, hy = 0.0, bel = 100}],
			[0.67, {raz = 0, rr = 0.62, rh = 1.08, baz = 2, bel = -24, cpit = 52, hy = -0.50, hz = 0.2, rfl = 0, rfz = 0.66, lfz = -0.38}],
			[0.76, {rh = 1.0, bel = -30, hy = -0.54}],
			[1.08, {hy = -0.52}],
			[1.62, {rest = 1}]]},
		# scoops the earth away under them
		h2 = {dur = 1.36, cancel = 0.88, hold = 0.18, armor = true, hits = [[0.35, 0.52, 115, 17, "launch"]], go = [0.10, 0.46, 1.9], sfx = "swing_heavy", quake = 0.2, keys = [
			[0.0, {raz = -66, rr = 0.44, rh = 0.92, baz = -140, bel = -26, cyaw = -60, hyaw = -36, hy = -0.38, cpit = 36, l2h = 1, spin = 0}],
			[0.22, {baz = -164, bel = -22, cyaw = -84, hyaw = -50, hy = -0.50, crol = 14}],
			[0.41, {raz = -6, rr = 0.56, rh = 1.02, baz = -4, bel = 2, cyaw = 2, hyaw = 0, hy = -0.30, hz = 0.18, cpit = 14, crol = -4, rfz = 0.4, rfl = 0.08}],
			[0.55, {raz = 20, rr = 0.42, rh = 1.86, baz = 30, bel = 78, cyaw = 40, hyaw = 22, hy = 0.0, cpit = -22, rfl = 0}],
			[0.80, {bel = 100, hy = -0.10}],
			[1.36, {rest = 1}]]},
		# spins until the coffin nearly flies, then buries it
		h3 = {dur = 1.82, cancel = 1.30, hold = 0.62, armor = true, hits = [[0.22, 0.36, 42, 7, "light"], [0.48, 0.62, 46, 7, "light"], [0.86, 1.02, 123, 18, "knock"]], mark = [0.98, 1.5], go = [0.08, 0.94, 3.6], sfx = "swing_heavy", quake = 0.55, keys = [
			[0.0, {spin = 0, raz = -66, rr = 0.48, rh = 1.1, baz = -140, bel = -6, cyaw = -56, hyaw = -32, hy = -0.30, l2h = 1}],
			[0.29, {spin = 20, raz = -10, rr = 0.58, rh = 1.12, baz = -10, bel = 0, cyaw = 0, hyaw = 0, crol = 12, lfl = 0.1}],
			[0.55, {spin = 380, crol = -10, rh = 1.16, lfl = 0, rfl = 0.1, hy = -0.34}],
			[0.76, {spin = 660, raz = -10, rr = 0.34, rh = 1.96, baz = 0, bel = 128, cpit = -26, crol = 0, air = 0.16, lfl = 0.2, rfl = 0.2, hy = 0.0}],
			[0.94, {spin = 720, air = 0, raz = 0, rr = 0.62, rh = 1.08, baz = 2, bel = -24, cpit = 50, hy = -0.50, lfl = 0, rfl = 0, lfz = 0.62, rfz = -0.42, hz = 0.14}],
			[1.28, {rh = 1.0, bel = -30, hy = -0.52}],
			[1.82, {rest = 1}]]},
		# hides behind it, and falls on them with all of it
		azure = {dur = 1.70, cancel = 1.24, type = "azure", armor = true, hits = [[0.76, 0.94, 144, 22, "knock"]], mark = [0.90, 1.5], go = [0.54, 0.84, 5.4], sfx = "swing_heavy", glint = 0.05, track = 0.64, quake = 0.55, keys = [
			[0.0, {raz = -10, rr = 0.48, rh = 1.64, baz = 0, bel = -70, l2h = 1, cyaw = 0, hyaw = 0, hy = -0.26, spin = 0}],
			[0.34, {hy = -0.50, cpit = 40, bel = -84, rh = 1.50, look = 0.4}],
			[0.52, {hy = -0.52}],
			[0.68, {air = 0.62, hy = 0.0, raz = -10, rr = 0.34, rh = 1.98, bel = 118, cpit = -28, lfl = 0.36, rfl = 0.40, look = 1.0}],
			[0.84, {air = 0, raz = 0, rr = 0.62, rh = 1.08, bel = -24, cpit = 50, hy = -0.52, lfl = 0, rfl = 0, lfz = 0.62, rfz = -0.44, hz = 0.16}],
			[1.20, {rh = 1.0, bel = -30}],
			[1.70, {rest = 1}]]},
		# lifts the coffin overhead, the lid cracks, and the whole yard is a grave
		crimson = {dur = 2.05, cancel = 1.56, type = "crimson", armor = true, hits = [[0.92, 1.06, 189, 31, "knock"]], area = [1.02, 2.7, 116, 28], mark = [1.04, 1.4], go = [0.62, 0.96, 4.4], sfx = "swing_heavy", glint = 0.05, track = 0.76, quake = 0.7, keys = [
			[0.0, {raz = -50, rr = 0.42, rh = 1.2, baz = -120, bel = 40, l2h = 1, cyaw = -40, hyaw = -24, hy = -0.30, spin = 0}],
			[0.36, {raz = -10, rr = 0.28, rh = 2.04, baz = 0, bel = 88, cyaw = 0, hyaw = 0, cpit = -14, hy = -0.06}],
			[0.62, {rh = 2.08, bel = 96, crol = 6, cpit = -22, hy = -0.12, look = 0.3}],
			[0.80, {air = 0.80, crol = 0, bel = 132, cpit = -34, lfl = 0.4, rfl = 0.45, hy = 0.02, look = 1.0}],
			[0.98, {air = 0, raz = 0, rr = 0.64, rh = 1.06, bel = -26, cpit = 54, hy = -0.56, lfl = 0, rfl = 0, lfz = 0.64, rfz = -0.46, hz = 0.18}],
			[1.52, {rh = 0.98, bel = -32}],
			[2.05, {rest = 1}]]},
		a1 = {dur = 0.86, cancel = 0.56, aerial = 1.8, hits = [[0.20, 0.36, 83, 11, "light"]], go = [0.0, 0.32, 1.4], sfx = "swing_heavy", keys = [
			[0.0, {raz = -60, rr = 0.46, rh = 1.3, baz = -140, bel = 20, l2h = 1, cyaw = -56, hyaw = -28, lfl = 0.3, rfl = 0.4, spin = 0}],
			[0.27, {raz = -6, rr = 0.56, rh = 1.1, baz = -6, bel = -14, cyaw = 4, cpit = 28, hyaw = 0}],
			[0.40, {raz = 36, baz = 100, cyaw = 54}],
			[0.86, {rest = 1}]]},
		# drops out of the air like a stone, and leaves one
		a2 = {dur = 1.44, cancel = 1.0, aerial = 2.4, plunge = 0.32, armor = true, hits = [[0.36, 0.60, 132, 19, "knock"]], mark = [0.60, 1.3], go = [0.0, 0.44, 1.8], sfx = "swing_heavy", quake = 0.5, near = 1.3, keys = [
			[0.0, {raz = -30, rr = 0.36, rh = 1.8, baz = -20, bel = 110, l2h = 1, lfl = 0.4, rfl = 0.4, cyaw = 0, hyaw = 0, spin = 0}],
			[0.28, {raz = -8, rr = 0.32, rh = 2.0, baz = 0, bel = 134, cpit = -30, lfl = 0.5, rfl = 0.55}],
			[0.46, {raz = 0, rr = 0.62, rh = 1.10, bel = -20, cpit = 50, hy = -0.46, lfl = 0, rfl = 0, lfz = 0.56, rfz = -0.42}],
			[0.62, {rh = 1.0, bel = -30, hy = -0.52}],
			[0.98, {hy = -0.50}],
			[1.44, {rest = 1}]]},
		grab = {dur = 1.16, cancel = 1.08, grab = [0.35, 0.48, 1.80], hits = [], go = [0.12, 0.40, 1.4], track = 0.30, near = 0.95, sfx = "swing_heavy", keys = [
			[0.0, {l2h = 0, laz = 80, lr = 0.44, lh = 1.0, cyaw = 34, hyaw = 20, hy = -0.26, spin = 0}],
			[0.22, {laz = 104, lr = 0.56, lh = 1.3, cyaw = 60, hyaw = 34, hy = -0.36, crol = -12, lfl = 0.12, lfz = 0.4}],
			[0.38, {laz = 0, lr = 0.78, lh = 1.42, cyaw = -34, hyaw = -20, hz = 0.22, crol = 6, cpit = 26, lfl = 0, lfz = 0.62, rfz = -0.4}],
			[0.52, {laz = -30, lr = 0.5, lh = 1.1, hy = -0.38}],
			[1.16, {rest = 1}]]},
		# holds them up by the throat, knocks with the coffin, and lays them down
		throw = {dur = 1.72, cancel = 1.50, exec = [[0.40, 34, "light"], [1.04, 92, "knock"]], carry = 1.05, lift = [[0.0, 0.0], [0.34, 0.40], [0.80, 0.55], [1.04, 0.0]], mark = [1.06, 1.3], quake = 0.45, hits = [], sfx = "swing_heavy", keys = [
			[0.0, {l2h = 0, laz = 0, lr = 0.68, lh = 1.45, cyaw = -20, hyaw = -10, hy = -0.24, cpit = 14, spin = 0}],
			[0.30, {lh = 1.72, lr = 0.66, raz = -90, rr = 0.50, rh = 1.1, baz = -120, bel = 0, hy = -0.10, cpit = 4, cyaw = -34}],
			[0.42, {raz = -10, rr = 0.52, baz = 10, bel = 10, cyaw = 14}],
			[0.76, {raz = -40, rr = 0.36, rh = 1.9, baz = -20, bel = 110, cyaw = -20, cpit = -18, lh = 1.9, hy = -0.02}],
			[1.04, {l2h = 1, raz = 0, rr = 0.60, rh = 1.10, baz = 0, bel = -24, cyaw = 0, hyaw = 0, cpit = 50, hy = -0.50, lfz = 0.5, rfz = -0.4}],
			[1.72, {rest = 1}]]},
		execute = {dur = 2.60, cancel = 2.55, exec = [[0.50, 80, "light"], [1.12, 90, "launch"], [1.88, 270, "knock"]], hits = [], sfx = "swing_heavy", quake = 0.8, keys = [
			[0.0, {raz = -70, rr = 0.46, rh = 1.1, baz = -150, bel = -10, l2h = 1, cyaw = -60, hyaw = -36, hy = -0.32, spin = 0}],
			[0.50, {raz = -4, rr = 0.52, rh = 1.12, baz = -4, bel = 0, cyaw = 6, hyaw = 2, hz = 0.1}],
			[0.66, {raz = 36, baz = 110, cyaw = 60, hyaw = 34}],
			[0.96, {raz = 30, rh = 0.94, baz = 130, bel = -26, hy = -0.50, cpit = 34, cyaw = 66}],
			[1.12, {raz = 0, rr = 0.56, rh = 1.2, baz = 0, bel = 30, cyaw = 0, hyaw = 0, hy = -0.2, cpit = 4}],
			[1.30, {raz = -20, rr = 0.36, rh = 1.9, baz = -10, bel = 100, cpit = -16, hy = 0.0}],
			[1.66, {rh = 2.04, bel = 140, cpit = -34, hz = -0.1}],
			[1.88, {raz = 0, rr = 0.60, rh = 1.08, baz = 0, bel = -26, cpit = 54, hy = -0.54, hz = 0.1, lfz = 0.5, rfz = -0.42}],
			[2.60, {}]]},
	}}
const WARDEN_MORE := {weapon_name = "Rusted Coffin", draw = "l2", string = ["h1", "k2", "k3", "h3"], moves = {
	# rips it out of the ground and round
	k2 = {dur = 1.38, cancel = 0.86, hold = 0.12, armor = true, hits = [[0.36, 0.52, 118, 18, "heavy"]], go = [0.10, 0.46, 1.9], sfx = "swing_heavy", keys = [
		[0.0, {raz = 0, rr = 0.52, rh = 1.0, baz = 4, bel = -26, l2h = 1, cyaw = 0, hyaw = 0, hy = -0.46, cpit = 40}],
		[0.20, {raz = 44, rr = 0.44, baz = 160, bel = -10, cyaw = 80, hyaw = 48, hy = -0.40, crol = -16, cpit = 28, rfl = 0.12, rfz = 0.2}],
		[0.44, {raz = -4, rr = 0.56, rh = 1.10, baz = 2, bel = 2, cyaw = -4, hyaw = -2, crol = 0, hy = -0.32, hz = 0.2, rfl = 0, rfz = 0.56, lfz = -0.34}],
		[0.56, {raz = -56, rr = 0.46, baz = -120, bel = 14, cyaw = -66, hyaw = -36, crol = 14}],
		[1.38, {rest = 1}]]},
	# foot on the lid, then the lid in the face
	k3 = {dur = 1.58, cancel = 1.08, hold = 0.44, armor = true, hits = [[0.20, 0.34, 46, 8, "light", "rf"], [0.64, 0.80, 110, 17, "heavy"]], mark = [0.78, 1.4], go = [0.06, 0.70, 2.6], sfx = "swing_heavy", quake = 0.4, keys = [
		[0.0, {raz = -50, rr = 0.42, rh = 1.3, baz = -100, bel = 60, l2h = 1, cyaw = -40, hyaw = -20, hy = -0.22, rfl = 0.2, rfz = 0.1}],
		[0.26, {rfl = 0.60, rfz = 0.84, rfx = -0.04, hpit = -14, cpit = -10, hyaw = 16, hz = 0.04}],
		[0.50, {rfl = 0.1, rfz = 0.4, hpit = 6, hyaw = 0, cyaw = 0, raz = -10, rr = 0.33, rh = 1.96, baz = 0, bel = 130, cpit = -26, hy = -0.04}],
		[0.72, {rfl = 0, rfz = 0.62, lfz = -0.38, raz = 0, rr = 0.62, rh = 1.08, bel = -22, cpit = 50, hy = -0.50, hz = 0.18}],
		[1.04, {rh = 1.0, bel = -30}],
		[1.58, {rest = 1}]]},
	surge = {type = "surge", dur = 1.36, cancel = 0.96, hits = [], surge = 0.50, burst = [4.0, 104, 28, "knock"], mark = [0.54, 1.3], go = [0.24, 0.46, 1.4], track = 0.42, sfx = "swing_heavy", quake = 0.6, keys = [
		[0.0, {raz = -30, rr = 0.40, rh = 1.5, baz = -20, bel = -60, l2h = 1, cyaw = -10, hyaw = -6, hy = -0.30}],
		[0.30, {raz = -8, rr = 0.36, rh = 2.05, baz = 0, bel = -80, cpit = -16, hy = 0.0, cyaw = 0, hyaw = 0, lfl = 0.24, lfz = 0.3}],
		[0.50, {rr = 0.52, rh = 1.44, bel = -86, cpit = 34, hy = -0.44, lfl = 0, lfz = 0.44, rfz = -0.4}],
		[0.90, {hy = -0.42}],
		[1.36, {rest = 1}]]},
	stab = {back = 1, dur = 1.50, cancel = 1.06, hits = [[0.14, 0.28, 58, 8, "light", "body"], [0.60, 0.78, 111, 17, "knock"]], mark = [0.76, 1.4], go = [0.03, 0.66, 2.0], sfx = "swing_heavy", quake = 0.4, near = 1.0, keys = [
		[0.0, {raz = -60, rr = 0.44, rh = 1.1, baz = -130, bel = 10, l2h = 1, cyaw = 40, hyaw = 26, hy = -0.36, cpit = 34}],
		[0.20, {cyaw = 66, hyaw = 44, hz = 0.24, hy = -0.34, lfz = 0.6, crol = 10}],
		[0.44, {raz = -10, rr = 0.34, rh = 1.96, baz = 0, bel = 130, cyaw = 0, hyaw = 0, crol = 0, cpit = -26, hy = 0.0, hz = 0}],
		[0.68, {raz = 0, rr = 0.62, rh = 1.08, bel = -22, cpit = 50, hy = -0.50, hz = 0.16, rfz = 0.5, lfz = -0.3}],
		[1.02, {rh = 1.0, bel = -30}],
		[1.50, {rest = 1}]]}}}
## The bell on its pole: lighter and longer, plants nothing by itself, but wakes whatever stands
const WARDEN_SECOND := {weapon_name = "Temple Bell", weapon = "bell", gap = 0.36, girth = 0.05, blade = [0.74, 1.42], reach = 1.42, near = 1.46, range = 3.3, edge_range = [0.0, 0.0], armor = true, draw = "l3", note = "Reach. Its toll wakes the graves", always = ["edge"],
	borrow = {},
	stance = {hy = -0.22, hyaw = -30, hpit = 8, cyaw = -34, cpit = 26, crol = 4, raz = -40, rr = 0.40, rh = 1.10, baz = -20, bel = 62, l2h = 1, laz = 20, lr = 0.4, lh = 1.0, lfx = 0.21, lfz = 0.32, lfy = 10, rfx = -0.23, rfz = -0.32, rfy = -54, look = 1.0},
	guard = {hy = -0.20, hyaw = -16, cyaw = -18, cpit = 18, raz = -20, rr = 0.46, rh = 1.12, baz = 78, bel = 36, l2h = 1, lfx = 0.19, lfz = 0.28, rfx = -0.21, rfz = -0.28, rfy = -45},
	sprint_pose = {hy = -0.18, hpit = 16, cpit = 36, cyaw = -28, hyaw = -10, raz = -96, rr = 0.42, rh = 0.98, baz = -164, bel = 6, l2h = 0, laz = 60, lr = 0.46, lh = 0.95},
	light = ["l1", "l2", "l3"], sprint_light = "l5", heavy = {neutral = "h1", early = "h2", late = "h3", sprint = "h1"}, string = ["h1", "h2", "h3"],
	moves = {
		l1 = {dur = 0.94, cancel = 0.46, hits = [[0.22, 0.36, 62, 9, "light"]], go = [0.06, 0.32, 1.6], sfx = "swing_heavy", keys = [
			[0.0, {raz = -56, rr = 0.42, rh = 1.2, baz = -120, bel = 20, cyaw = -54, hyaw = -32, hy = -0.22}],
			[0.15, {raz = -66, baz = -150, bel = 4, cyaw = -78, hyaw = -48, hy = -0.34, hz = -0.10, crol = 12, lfl = 0.12, lfz = 0.4}],
			[0.28, {raz = -4, rr = 0.54, rh = 1.12, baz = -4, bel = 0, cyaw = 2, hyaw = 0, hy = -0.32, hz = 0.18, lfl = 0, lfz = 0.58, crol = 0}],
			[0.38, {raz = 38, rr = 0.44, baz = 104, bel = 8, cyaw = 58, hyaw = 32, crol = -12}],
			[0.54, {raz = 30, rh = 1.5, baz = 170, bel = 38, cyaw = 38, crol = 0, hy = -0.14}],
			[0.94, {rest = 1}]]},
		# butt of the pole, then the bell
		l2 = {dur = 1.08, cancel = 0.60, hits = [[0.13, 0.25, 28, 5, "light", "body"], [0.38, 0.52, 55, 8, "light"]], go = [0.04, 0.46, 1.7], near = 1.1, sfx = "swing_heavy", keys = [
			[0.0, {raz = 28, rr = 0.38, rh = 1.25, baz = 150, bel = 24, cyaw = 44, hyaw = 26, hy = -0.24}],
			[0.18, {raz = 0, rr = 0.50, rh = 1.10, baz = 170, bel = 14, cyaw = -28, hyaw = -16, hz = 0.2, hy = -0.32, rfz = 0.5, lfz = -0.3}],
			[0.30, {raz = 44, rr = 0.42, baz = 140, bel = 4, cyaw = 62, hyaw = 36, lfl = 0.12, lfz = 0.1, hz = 0.02}],
			[0.45, {raz = -2, rr = 0.56, rh = 1.12, baz = 2, bel = 0, cyaw = -4, hyaw = 0, lfl = 0, lfz = 0.56, rfz = -0.34, hz = 0.18}],
			[0.55, {raz = -50, rr = 0.46, baz = -106, bel = 12, cyaw = -58, hyaw = -30, crol = 10}],
			[1.08, {rest = 1}]]},
		# overhead, and it tolls
		l3 = {dur = 1.32, cancel = 0.88, hits = [[0.44, 0.58, 87, 13, "heavy"]], ring = 0.52, go = [0.12, 0.50, 2.0], sfx = "swing_heavy", quake = 0.3, keys = [
			[0.0, {raz = -44, rr = 0.42, rh = 1.3, baz = -90, bel = 60, cyaw = -36, hyaw = -20, hy = -0.22}],
			[0.30, {raz = -10, rr = 0.34, rh = 1.94, baz = 0, bel = 124, cyaw = 0, hyaw = 0, cpit = -20, hy = -0.02, lfl = 0.2, lfz = 0.3}],
			[0.50, {raz = 0, rr = 0.60, rh = 1.06, baz = 2, bel = -14, cpit = 44, hy = -0.44, hz = 0.14, lfl = 0, lfz = 0.6, rfz = -0.38}],
			[0.60, {rh = 0.96, bel = -20}],
			[0.86, {hy = -0.42}],
			[1.32, {rest = 1}]]},
		# hurled forward off the hip, then a drag back
		l5 = {dur = 1.06, cancel = 0.66, hits = [[0.18, 0.38, 83, 11, "heavy"]], go = [0.02, 0.36, 3.4], sfx = "swing_heavy", keys = [
			[0.0, {raz = -70, rr = 0.36, rh = 1.05, baz = -10, bel = 4, cyaw = -56, hyaw = -34, hy = -0.28, cpit = 28, l2h = 1}],
			[0.24, {raz = -4, rr = 0.66, rh = 1.16, baz = 0, bel = 2, cyaw = 20, hyaw = 10, hy = -0.36, hz = 0.26, lfz = 0.66, rfz = -0.46}],
			[0.40, {rr = 0.62, bel = 6}],
			[1.06, {rest = 1}]]},
		# a wide circle at the end of the pole
		h1 = {dur = 1.40, cancel = 0.92, hold = 0.26, armor = true, hits = [[0.47, 0.62, 132, 19, "heavy"]], ring = 0.56, go = [0.26, 0.54, 2.6], sfx = "swing_heavy", quake = 0.2, keys = [
			[0.0, {spin = 0, raz = -60, rr = 0.42, rh = 1.2, baz = -130, bel = 10, cyaw = -60, hyaw = -36, hy = -0.26}],
			[0.27, {raz = -72, rr = 0.46, baz = -164, bel = -2, cyaw = -90, hyaw = -54, hy = -0.42, hz = -0.12, crol = 14}],
			[0.41, {spin = 170, raz = -40, rr = 0.52, baz = -90, bel = 0, cyaw = -40, hyaw = -20, lfl = 0.12, hy = -0.28, crol = 8}],
			[0.54, {spin = 360, raz = -4, rr = 0.58, rh = 1.14, baz = -4, bel = 2, cyaw = 4, hyaw = 2, lfl = 0, lfz = 0.62, rfz = -0.42, hz = 0.18, hy = -0.34, crol = 0}],
			[0.67, {raz = 40, rr = 0.46, baz = 118, bel = 12, cyaw = 62, hyaw = 34, crol = -12}],
			[0.90, {baz = 168, bel = 36, rh = 1.45, cyaw = 40, crol = 0}],
			[1.40, {rest = 1}]]},
		h2 = {dur = 1.22, cancel = 0.76, hold = 0.14, armor = true, hits = [[0.30, 0.46, 100, 15, "launch"]], go = [0.08, 0.40, 1.9], sfx = "swing_heavy", keys = [
			[0.0, {raz = -50, rr = 0.42, rh = 0.90, baz = -120, bel = -14, cyaw = -54, hyaw = -32, hy = -0.36, cpit = 32}],
			[0.18, {raz = -64, baz = -150, bel = -24, rh = 0.82, hy = -0.48, crol = 14, cyaw = -72}],
			[0.36, {raz = -4, rr = 0.56, rh = 1.0, baz = -2, bel = 6, cyaw = 4, hyaw = 0, hy = -0.26, hz = 0.18, cpit = 10, crol = -4, rfl = 0.1, rfz = 0.4}],
			[0.50, {raz = 22, rr = 0.42, rh = 1.90, baz = 36, bel = 80, cyaw = 42, hyaw = 24, hy = 0.0, cpit = -22, rfl = 0}],
			[1.22, {rest = 1}]]},
		# twice round low, then the toll that ends the service
		h3 = {dur = 1.64, cancel = 1.14, hold = 0.54, armor = true, hits = [[0.18, 0.32, 37, 6, "light"], [0.42, 0.55, 40, 6, "light"], [0.74, 0.90, 110, 17, "knock"]], ring = 0.84, go = [0.06, 0.82, 3.6], sfx = "swing_heavy", quake = 0.5, keys = [
			[0.0, {spin = 0, raz = -66, rr = 0.48, rh = 1.1, baz = -130, bel = 0, cyaw = -50, hyaw = -30, hy = -0.30, cpit = 20}],
			[0.25, {spin = 14, raz = -10, rr = 0.58, rh = 1.06, baz = -12, bel = 0, cyaw = 0, hyaw = 0, crol = 10, lfl = 0.1}],
			[0.48, {spin = 372, crol = -10, rh = 1.14, lfl = 0, rfl = 0.1}],
			[0.65, {spin = 640, raz = -10, rr = 0.34, rh = 1.96, baz = 0, bel = 124, cpit = -24, crol = 0, air = 0.20, lfl = 0.24, rfl = 0.26, hy = 0.0}],
			[0.82, {spin = 720, air = 0, raz = 0, rr = 0.60, rh = 1.0, baz = 2, bel = -16, cpit = 46, hy = -0.48, lfl = 0, rfl = 0, lfz = 0.60, rfz = -0.42, hz = 0.14}],
			[1.12, {hy = -0.46}],
			[1.64, {rest = 1}]]},
		# walks behind the bell as it swings, one, two, and lets it go
		azure = {dur = 1.58, cancel = 1.12, type = "azure", armor = true, hits = [[0.68, 0.84, 132, 21, "knock"]], ring = 0.78, go = [0.44, 0.76, 5.4], sfx = "swing_heavy", glint = 0.05, track = 0.58, quake = 0.4, keys = [
			[0.0, {spin = 0, raz = -40, rr = 0.40, rh = 1.3, baz = -60, bel = -20, cyaw = -30, hyaw = -18, hy = -0.24}],
			[0.24, {raz = 20, baz = 60, bel = -20, crol = -14, cyaw = 34}],
			[0.46, {raz = -64, rr = 0.44, rh = 1.1, baz = -160, bel = -6, cyaw = -86, hyaw = -52, crol = 14, hy = -0.46, cpit = 34}],
			[0.75, {spin = 360, raz = -2, rr = 0.62, rh = 1.14, baz = -2, bel = 0, cyaw = 10, hyaw = 4, crol = 0, hy = -0.36, hz = 0.24, lfz = 0.68, rfz = -0.46, cpit = 20}],
			[0.88, {raz = 42, rr = 0.46, baz = 116, bel = 14, cyaw = 64, hyaw = 34}],
			[1.58, {rest = 1}]]},
		# Phantom Edge, whichever weapon is in hand: strikes the ground with the bell and every grave opens
		edge = {dur = 1.14, cancel = 0.74, armor = true, hits = [[0.36, 0.48, 55, 10, "heavy"]], ring = 0.40, go = [0.10, 0.36, 0.8], sfx = "swing_heavy", quake = 0.3, keys = [
			[0.0, {raz = -30, rr = 0.38, rh = 1.5, baz = -40, bel = 90, l2h = 1, cyaw = -20, hyaw = -12, hy = -0.20, spin = 0}],
			[0.22, {raz = -8, rr = 0.34, rh = 1.96, baz = 0, bel = 122, cyaw = 0, hyaw = 0, cpit = -20, hy = -0.02, crol = 6}],
			[0.40, {raz = 0, rr = 0.58, rh = 1.0, bel = -18, cpit = 44, hy = -0.44, crol = 0, lfz = 0.5, rfz = -0.36}],
			[0.70, {hy = -0.42}],
			[1.14, {rest = 1}]]}}}

# ================================================================== Qing Luo
## A blade that is sword and whip by turns. "len" is its length: 0.80 held stiff, up to 3 metres let out.
const VIPER := {
	name = "QING LUO", full = "Qing Luo, the Jade Viper", title = "The Jade Viper", model = "viper", weapon = "hilt", whip = true, nimble = true, power = "venom", voice = 1.04, tint = Color(0.42, 1.0, 0.30), trail = Color(0.60, 0.95, 0.55), loose = 0.72, gait = "sway",
	hp = 1035.0, qi = 100.0, run = 4.7, walk = 3.0, sprint = 6.8, blade = [0.15, 0.80], reach = 0.9, near = 1.10, range = 3.0, edge_range = [2.6, 5.0], gap = 0.09, radius = 0.35, armor = false, cost_azure = 25.0, cost_crimson = 40.0,
	stance = {hy = -0.22, hyaw = -34, hpit = 4, cyaw = -40, cpit = 10, crol = 8, raz = -84, rr = 0.46, rh = 1.44, baz = 6, bel = -10, len = 0.80, laz = 22, lr = 0.54, lh = 1.16, lfx = 0.10, lfz = 0.38, lfy = 6, rfx = -0.14, rfz = -0.30, rfy = -58, look = 1.0},
	guard = {hy = -0.16, hyaw = -18, cyaw = -18, cpit = 6, crol = 0, raz = -10, rr = 0.46, rh = 1.24, baz = 64, bel = 40, len = 0.80, laz = 26, lr = 0.40, lh = 1.40, lfx = 0.12, lfz = 0.28, rfx = -0.14, rfz = -0.26, rfy = -45},
	sprint_pose = {hy = -0.14, hpit = 18, cpit = 38, cyaw = -8, hyaw = 0, crol = 0, raz = -128, rr = 0.46, rh = 1.0, baz = -168, bel = 4, len = 0.80, laz = 128, lr = 0.50, lh = 1.05},
	style = "Whip sword.  Venom, two ranges", rate = [0.7, 0.5, 0.9],
	show = {keys = [ # the whip draws a ring round the body, snaps back into a sword, and the snake is offered a hand
		[0.0, {spin = -300, raz = -60, rr = 0.56, rh = 1.2, baz = -60, bel = 4, len = 1.9, cyaw = -20, hy = -0.30, look = 0, laz = 80, lr = 0.52, lh = 1.4}],
		[0.40, {spin = 0, raz = -10, baz = 10, len = 2.1, cyaw = 20, hyaw = 10, hy = -0.24}],
		[0.64, {raz = 20, rr = 0.46, rh = 1.7, baz = 120, bel = 40, len = 1.5, cyaw = 34, crol = -10, cpit = -8}],
		[0.90, {raz = -30, baz = 250, bel = 60, len = 0.9, rh = 1.6, cyaw = 0}],
		[1.50, {raz = -78, rr = 0.44, rh = 1.30, baz = 340, bel = -24, len = 0.80, laz = 18, lr = 0.40, lh = 1.52, cyaw = -26, hyaw = -16, crol = 8, cpit = 2, hy = -0.10, lfz = 0.24, rfz = -0.20, look = 0.8}]]},
	lock = {keys = [
		[0.0, {raz = -84, rr = 0.46, rh = 1.3, baz = -140, bel = 6, len = 1.0, cyaw = -60, hyaw = -34, hy = -0.26}],
		[0.24, {raz = -4, rr = 0.66, rh = 1.30, baz = 0, bel = 4, len = 2.3, cyaw = 26, hyaw = 14, hy = -0.32, lfz = 0.56}],
		[0.46, {raz = 30, baz = 110, len = 1.4, rh = 1.6, cyaw = 44}],
		[1.0, {rest = 1, raz = -20, rr = 0.44, rh = 1.42, baz = 70, bel = 50}]]},
	light = ["l1", "l2", "l3", "l4"], sprint_light = "l5", heavy = {neutral = "h1", early = "h2", late = "h3", sprint = "h1"},
	moves = {
		# sword: a flick from the hip
		l1 = {dur = 0.66, cancel = 0.29, hits = [[0.10, 0.21, 43, 7, "light"]], go = [0.02, 0.19, 1.3], sfx = "swing1", keys = [
			[0.0, {raz = -90, rr = 0.46, rh = 1.10, baz = -130, bel = -14, len = 0.80, cyaw = -58, hyaw = -32, hy = -0.24, crol = 10, spin = 0}],
			[0.07, {cyaw = -66, lfl = 0.10, lfz = 0.44}],
			[0.15, {raz = -6, rr = 0.62, rh = 1.24, baz = 0, bel = 4, cyaw = 8, hyaw = 2, hz = 0.16, lfl = 0, lfz = 0.58, crol = -4, laz = 96, lr = 0.52, lh = 1.4}],
			[0.23, {raz = 44, rr = 0.48, rh = 1.44, baz = 100, bel = 24, cyaw = 50, hyaw = 26, crol = -14}],
			[0.38, {raz = 34, baz = 170, bel = 40, rh = 1.6, cyaw = 38}],
			[0.66, {rest = 1}]]},
		# whip: the same cut coming back, three times as long
		l2 = {dur = 0.74, cancel = 0.41, reach = 2.3, near = 1.65, hits = [[0.17, 0.28, 44, 7, "light"]], go = [0.03, 0.22, 1.2], sfx = "swing2", keys = [
			[0.0, {raz = 40, rr = 0.48, rh = 1.44, baz = 130, bel = 24, len = 0.95, cyaw = 48, hyaw = 26, hy = -0.20, crol = -12, spin = 0}],
			[0.09, {baz = 100, len = 1.5, cyaw = 54, crol = -18, hy = -0.26}],
			[0.19, {raz = -6, rr = 0.64, rh = 1.16, baz = 4, bel = 0, len = 2.15, cyaw = -8, hyaw = -4, crol = 10, hz = 0.10, rfl = 0.06, rfz = -0.1}],
			[0.28, {raz = -60, rr = 0.54, baz = -100, bel = 6, len = 1.9, cyaw = -52, hyaw = -28, crol = 14, rfl = 0}],
			[0.42, {raz = -66, baz = -160, bel = 24, len = 0.95, rh = 1.4, crol = 4}],
			[0.74, {rest = 1}]]},
		# sword: slips in under it, two cuts
		l3 = {dur = 0.88, cancel = 0.52, hits = [[0.14, 0.23, 31, 5, "light"], [0.32, 0.43, 36, 6, "light"]], go = [0.02, 0.38, 2.1], sfx = "swing2", keys = [
			[0.0, {raz = -70, rr = 0.42, rh = 1.0, baz = -120, bel = -20, len = 0.80, cyaw = -48, hyaw = -28, hy = -0.32, cpit = 20, spin = 0}],
			[0.18, {raz = -4, rr = 0.62, rh = 1.0, baz = 0, bel = 2, cyaw = 12, hyaw = 6, hy = -0.42, hz = 0.18, cpit = 26, rfz = 0.56, lfz = -0.30}],
			[0.27, {raz = 40, rr = 0.46, rh = 1.3, baz = 110, bel = 20, cyaw = 50, hyaw = 28, hy = -0.26, crol = -10}],
			[0.37, {spin = -200, raz = -6, rr = 0.60, rh = 1.34, baz = 4, bel = 6, cyaw = 0, hyaw = 0, hy = -0.12, cpit = 4, crol = 8, lfl = 0.10}],
			[0.50, {spin = -360, raz = -58, baz = -100, bel = 14, cyaw = -46, hyaw = -24, lfl = 0, lfz = 0.4, rfz = -0.2}],
			[0.88, {rest = 1}]]},
		# whip: a turn on the heel, and the whole length of it
		l4 = {dur = 1.16, cancel = 0.78, reach = 2.5, near = 1.7, hits = [[0.18, 0.28, 30, 5, "light"], [0.50, 0.63, 76, 14, "knock"]], go = [0.05, 0.52, 1.8], sfx = "swing_heavy", keys = [
			[0.0, {spin = 0, raz = -70, rr = 0.50, rh = 1.2, baz = -130, bel = 6, len = 0.95, cyaw = -44, hyaw = -24, hy = -0.20}],
			[0.22, {spin = 20, raz = -10, rr = 0.62, rh = 1.10, baz = -4, bel = 0, len = 2.0, cyaw = 8, hyaw = 4, crol = 10, laz = 90, lr = 0.54, lh = 1.5}],
			[0.38, {spin = 220, raz = -30, baz = -50, len = 1.8, crol = -12, rh = 1.4, lfl = 0.12, air = 0.08, cyaw = 0, hyaw = 0}],
			[0.54, {spin = 360, raz = -4, rr = 0.66, baz = -4, len = 2.4, rh = 1.14, crol = 8, air = 0, lfl = 0, hy = -0.32, lfz = 0.5, rfz = -0.38}],
			[0.66, {raz = 38, rr = 0.50, baz = 112, len = 1.9, cyaw = 54, hyaw = 28, crol = -16}],
			[0.84, {baz = 170, bel = 30, len = 0.9, rh = 1.5, crol = 0}],
			[1.16, {rest = 1}]]},
		# from a sprint: a long low lunge, blade stiff
		l5 = {dur = 0.94, cancel = 0.55, hits = [[0.15, 0.32, 60, 10, "light"]], go = [0.02, 0.30, 3.7], sfx = "swing1", keys = [
			[0.0, {raz = -80, rr = 0.34, rh = 1.05, baz = 0, bel = 0, len = 0.80, cyaw = -60, hyaw = -36, hy = -0.24, cpit = 20, spin = 0}],
			[0.18, {raz = -2, rr = 0.72, rh = 1.10, baz = 0, bel = 4, len = 0.95, cyaw = 22, hyaw = 12, hy = -0.46, hz = 0.28, cpit = 24, lfz = 0.74, rfz = -0.56, laz = 160, lr = 0.5, lh = 1.2}],
			[0.34, {rr = 0.68}],
			[0.52, {raz = 24, rr = 0.46, baz = 60, bel = 30, len = 0.80, hz = 0.1, hy = -0.28}],
			[0.94, {rest = 1}]]},
		# coils it overhead and cracks it
		h1 = {dur = 1.16, cancel = 0.76, hold = 0.27, reach = 2.7, near = 1.6, hits = [[0.41, 0.53, 112, 21, "heavy"]], go = [0.26, 0.48, 2.4], sfx = "swing_heavy", keys = [
			[0.0, {spin = 0, raz = -50, rr = 0.42, rh = 1.6, baz = -90, bel = 20, len = 0.95, cyaw = -30, hyaw = -16, hy = -0.16}],
			[0.14, {raz = -30, rr = 0.36, rh = 1.92, baz = -260, bel = 16, len = 1.3, crol = 8, cpit = -8}],
			[0.27, {raz = -76, rr = 0.44, rh = 1.60, baz = -380, bel = 140, len = 1.2, cyaw = -66, hyaw = -40, hy = -0.32, hz = -0.12, crol = 12}],
			[0.44, {raz = -2, rr = 0.68, rh = 1.24, baz = -360, bel = 4, len = 2.7, cyaw = 24, hyaw = 12, hy = -0.34, hz = 0.2, crol = 0, cpit = 18, lfz = 0.62, laz = 140, lr = 0.5, lh = 1.3}],
			[0.53, {rh = 1.1, bel = -6, len = 2.8}],
			[0.72, {raz = -30, rr = 0.44, rh = 1.4, bel = 40, len = 0.95, cyaw = -10, hyaw = -6, hz = 0, cpit = 4}],
			[1.16, {rest = 1}]]},
		# from the grass, upwards
		h2 = {dur = 1.02, cancel = 0.64, hold = 0.12, hits = [[0.24, 0.38, 92, 18, "launch"]], go = [0.05, 0.32, 1.8], sfx = "swing_heavy", keys = [
			[0.0, {raz = -84, rr = 0.46, rh = 0.90, baz = -140, bel = -30, len = 0.80, cyaw = -56, hyaw = -34, hy = -0.40, cpit = 28, spin = 0}],
			[0.14, {hy = -0.52, cpit = 36, crol = 12, bel = -40}],
			[0.29, {raz = -4, rr = 0.64, rh = 1.10, baz = 0, bel = 20, len = 1.1, cyaw = 10, hyaw = 6, hy = -0.20, hz = 0.2, cpit = 2, lfz = 0.5}],
			[0.40, {raz = 4, rr = 0.46, rh = 1.94, bel = 84, len = 1.3, hy = 0.05, air = 0.20, cpit = -26, lfl = 0.12, rfl = 0.26, crol = -6}],
			[0.60, {air = 0, hy = -0.16, lfl = 0, rfl = 0, bel = 120, len = 0.80, cpit = 0}],
			[1.02, {rest = 1}]]},
		# bites, bites, and lets go
		h3 = {dur = 1.34, cancel = 0.95, hold = 0.52, reach = 1.6, hits = [[0.10, 0.18, 26, 5, "light"], [0.24, 0.32, 26, 5, "light"], [0.64, 0.78, 96, 20, "knock"]], go = [0.02, 0.70, 3.4], sfx = "swing2", keys = [
			[0.0, {raz = -60, rr = 0.36, rh = 1.2, baz = 0, bel = 0, len = 0.80, cyaw = -40, hyaw = -22, hy = -0.28, spin = 0}],
			[0.13, {raz = -4, rr = 0.68, rh = 1.24, cyaw = 18, hyaw = 10, hz = 0.16, lfz = 0.54}],
			[0.20, {raz = -40, rr = 0.40, rh = 1.1, cyaw = -26, hz = 0.06}],
			[0.27, {raz = -2, rr = 0.68, rh = 1.04, bel = -4, cyaw = 22, hz = 0.2, rfz = 0.1}],
			[0.50, {raz = -80, rr = 0.48, rh = 1.30, baz = -160, bel = 10, len = 1.1, cyaw = -70, hyaw = -42, hy = -0.40, hz = -0.08, crol = 14, lfl = 0.08}],
			[0.71, {spin = 360, raz = -2, rr = 0.66, rh = 1.16, baz = -2, bel = 0, len = 2.3, cyaw = 14, hyaw = 8, hy = -0.30, hz = 0.2, crol = -6, lfl = 0, lfz = 0.64, rfz = -0.4}],
			[0.82, {raz = 38, rr = 0.50, baz = 110, len = 1.8, cyaw = 54, hyaw = 28, crol = -14}],
			[1.02, {baz = 165, bel = 34, len = 0.80, rh = 1.5}],
			[1.34, {rest = 1}]]},
		# rises like a snake from a basket, and strikes the length of the yard
		azure = {dur = 1.38, cancel = 1.02, type = "azure", reach = 2.6, hits = [[0.58, 0.74, 126, 28, "heavy"]], go = [0.42, 0.66, 5.0], sfx = "swing_heavy", glint = 0.05, track = 0.52, keys = [
			[0.0, {raz = -50, rr = 0.38, rh = 1.1, baz = -20, bel = 30, len = 0.80, cyaw = -30, hyaw = -16, hy = -0.40, cpit = 26, spin = 0}],
			[0.20, {hy = -0.10, cpit = -14, crol = 16, raz = -40, rh = 1.7, bel = 70}],
			[0.40, {hy = -0.42, cpit = 24, crol = -10, raz = -88, rr = 0.36, rh = 1.2, baz = 0, bel = 4, cyaw = -76, hyaw = -46, hz = -0.14}],
			[0.62, {raz = 0, rr = 0.74, rh = 1.20, bel = 2, len = 2.6, cyaw = 32, hyaw = 18, crol = 0, hy = -0.42, hz = 0.28, cpit = 22, lfz = 0.74, rfz = -0.54, laz = 160, lr = 0.52, lh = 1.3}],
			[0.74, {len = 2.7}],
			[0.94, {raz = -20, rr = 0.46, rh = 1.4, bel = 40, len = 0.80, hz = 0.04, hy = -0.26}],
			[1.38, {rest = 1}]]},
		# a cage of blades round the body, then all of it down
		crimson = {dur = 1.66, cancel = 1.24, type = "crimson", reach = 2.7, hits = [[0.74, 0.88, 160, 40, "knock"]], area = [0.92, 2.4, 70, 20], go = [0.40, 0.76, 4.2], sfx = "swing_heavy", glint = 0.05, track = 0.62, quake = 0.4, keys = [
			[0.0, {spin = 0, raz = -60, rr = 0.50, rh = 1.3, baz = -100, bel = 6, len = 1.2, cyaw = -30, hyaw = -16, hy = -0.24}],
			[0.36, {spin = 400, raz = -40, rr = 0.58, baz = -70, bel = 14, len = 1.9, cyaw = 0, hyaw = 0, crol = 10, hy = -0.36}],
			[0.60, {spin = 720, air = 0.80, raz = -16, rr = 0.36, rh = 2.02, baz = 0, bel = 104, len = 1.8, crol = 0, cpit = -30, lfl = 0.35, rfl = 0.45, hy = 0.04}],
			[0.80, {air = 0.0, raz = -2, rr = 0.66, rh = 1.24, bel = 0, len = 2.6, cpit = 40, hy = -0.42, lfl = 0, rfl = 0, lfz = 0.56, rfz = -0.42}],
			[0.90, {rh = 0.94, bel = -14, hy = -0.48}],
			[1.18, {len = 1.2, hy = -0.36, cpit = 26}],
			[1.66, {rest = 1}]]},
		# slides back out of reach and leaves the tip behind
		edge = {dur = 1.00, cancel = 0.62, reach = 3.1, near = 0.5, hits = [[0.26, 0.40, 62, 13, "heavy"]], go = [0.02, 0.24, -1.5], track = 0.26, sfx = "swing_heavy", keys = [
			[0.0, {spin = 0, raz = -80, rr = 0.42, rh = 1.3, baz = -40, bel = 60, len = 0.95, cyaw = -50, hyaw = -30, hy = -0.30, hz = -0.06, lfl = 0.08}],
			[0.18, {raz = -86, bel = 130, rh = 1.55, len = 1.3, cyaw = -66, hy = -0.40, crol = 10, lfl = 0}],
			[0.31, {raz = -2, rr = 0.70, rh = 1.20, baz = 0, bel = 2, len = 3.1, cyaw = 30, hyaw = 16, crol = 0, hy = -0.38, hz = 0.1, cpit = 16, lfz = 0.6}],
			[0.40, {len = 3.2}],
			[0.60, {raz = -50, rr = 0.44, rh = 1.4, bel = 30, len = 0.9, cyaw = -30, hyaw = -16, hz = 0}],
			[1.00, {rest = 1}]]},
		a1 = {dur = 0.70, cancel = 0.40, aerial = 2.2, reach = 1.9, hits = [[0.10, 0.24, 60, 10, "light"]], go = [0.0, 0.22, 1.4], sfx = "swing2", keys = [
			[0.0, {raz = -76, rr = 0.48, rh = 1.4, baz = -140, bel = 0, len = 1.0, cyaw = -50, hyaw = -24, lfl = 0.35, rfl = 0.45, spin = 0}],
			[0.17, {raz = -6, rr = 0.62, rh = 1.16, baz = -4, bel = -16, len = 1.7, cyaw = 14, cpit = 24, crol = -10}],
			[0.28, {raz = 38, baz = 100, len = 1.4, cyaw = 52}],
			[0.44, {spin = 200, baz = 160, len = 0.80, cpit = 0}],
			[0.70, {rest = 1, spin = 360}]]},
		a2 = {dur = 1.10, cancel = 0.74, aerial = 2.8, plunge = 0.27, hits = [[0.29, 0.48, 98, 19, "knock"]], go = [0.0, 0.36, 2.2], sfx = "swing_heavy", quake = 0.2, keys = [
			[0.0, {raz = -30, rr = 0.40, rh = 1.7, baz = 0, bel = 100, len = 0.80, lfl = 0.45, rfl = 0.4, cyaw = 0, hyaw = 0, spin = 0}],
			[0.22, {flip = 0, raz = -16, rr = 0.34, rh = 1.96, bel = 126, cpit = -30, lfl = 0.55, rfl = 0.6, crol = 8}],
			[0.36, {raz = -2, rr = 0.64, rh = 1.10, bel = -8, len = 1.1, cpit = 40, hy = -0.40, lfl = 0, rfl = 0, lfz = 0.52, rfz = -0.40, crol = 0}],
			[0.50, {rh = 0.90, bel = -14, hy = -0.48}],
			[0.72, {len = 0.80, hy = -0.42}],
			[1.10, {rest = 1}]]},
		# offers the arm with the snake on it
		grab = {dur = 1.00, cancel = 0.94, grab = [0.29, 0.41, 1.75], hits = [], go = [0.08, 0.34, 1.6], track = 0.24, near = 0.9, sfx = "swing2", keys = [
			[0.0, {raz = -96, rr = 0.46, rh = 1.1, baz = -130, bel = 0, len = 0.80, laz = 70, lr = 0.40, lh = 1.4, cyaw = 34, hyaw = 20, hy = -0.22, spin = 0}],
			[0.17, {laz = 94, lr = 0.50, lh = 1.6, cyaw = 54, hyaw = 30, crol = -10, lfl = 0.12, lfz = 0.4}],
			[0.31, {laz = 0, lr = 0.78, lh = 1.46, cyaw = -36, hyaw = -22, hz = 0.22, crol = 6, lfl = 0, lfz = 0.62, rfz = -0.4, hy = -0.26}],
			[0.44, {laz = -28, lr = 0.5, lh = 1.1}],
			[1.00, {rest = 1}]]},
		# wound up in the blade, spun out of it
		throw = {dur = 1.40, cancel = 1.22, exec = [[0.22, 14, "light"], [0.46, 18, "light"], [0.82, 60, "knock"]], carry = 1.05, turn = [0.40, 0.80, 200], hits = [], sfx = "swing2", keys = [
			[0.0, {laz = 0, lr = 0.68, lh = 1.45, raz = -70, rr = 0.46, rh = 1.2, baz = -80, bel = 0, len = 0.80, cyaw = -24, hyaw = -14, hy = -0.24, spin = 0}],
			[0.22, {lh = 1.50, crol = 10, cyaw = -6, raz = -80}],
			[0.46, {raz = 14, rr = 0.56, rh = 1.3, baz = 70, bel = 4, len = 1.3, cyaw = 20, laz = 40, lr = 0.5}],
			[0.70, {raz = 40, baz = 130, len = 1.6, cyaw = 50, hyaw = 28, crol = -10}],
			[0.84, {raz = -60, rr = 0.52, baz = -100, len = 0.95, cyaw = -54, hyaw = -30, hy = -0.32, crol = 8, lfz = 0.4}],
			[1.40, {rest = 1}]]},
		execute = {dur = 2.30, cancel = 2.25, exec = [[0.42, 60, "light"], [0.72, 60, "light"], [1.10, 80, "launch"], [1.66, 230, "knock"]], hits = [], sfx = "swing_heavy", quake = 0.4, keys = [
			[0.0, {raz = -80, rr = 0.46, rh = 1.2, baz = -130, bel = 0, len = 0.80, cyaw = -56, hyaw = -34, hy = -0.26, spin = 0}],
			[0.42, {raz = -4, rr = 0.58, baz = 0, cyaw = 14, hyaw = 6}],
			[0.56, {raz = 40, baz = 110, cyaw = 50, hyaw = 28}],
			[0.72, {raz = 0, rr = 0.58, rh = 1.0, baz = 0, cyaw = -8, hyaw = -4}],
			[0.88, {raz = -56, baz = -120, bel = -20, cyaw = -50, hy = -0.44, rh = 0.9}],
			[1.10, {raz = -2, rr = 0.56, rh = 1.5, baz = 0, bel = 40, cyaw = 0, hyaw = 0, hy = -0.06, cpit = -10}],
			[1.40, {spin = 360, raz = -70, rr = 0.36, rh = 1.3, bel = 0, len = 0.80, cyaw = -70, hyaw = -40, hy = -0.36, cpit = 14}],
			[1.66, {raz = 0, rr = 0.74, rh = 1.24, bel = 2, len = 1.5, cyaw = 34, hyaw = 18, hz = 0.2, lfz = 0.62, rfz = -0.44}],
			[2.30, {}]]},
	}}
const VIPER_MORE := {weapon_name = "Whip Sword", draw = "l2", string = ["h1", "k2", "k3", "h3"], moves = {
	# drags it back past them and cuts on the way
	k2 = {dur = 1.02, cancel = 0.62, hold = 0.08, hits = [[0.16, 0.26, 36, 7, "light"], [0.38, 0.50, 66, 14, "heavy"]], go = [0.04, 0.44, 2.2], sfx = "swing2", keys = [
		[0.0, {raz = 30, rr = 0.46, rh = 1.5, baz = 140, bel = 20, len = 0.95, cyaw = 46, hyaw = 26, hy = -0.20, crol = -12}],
		[0.20, {raz = -8, rr = 0.62, rh = 1.16, baz = 0, bel = 0, len = 1.4, cyaw = -10, hyaw = -6, crol = 10, rfz = 0.3}],
		[0.30, {spin = 90, raz = -60, baz = -120, bel = 10, len = 0.80, cyaw = -50, hyaw = -30, hy = -0.36, crol = 0}],
		[0.44, {spin = 360, raz = -4, rr = 0.62, rh = 1.08, baz = -4, bel = 0, cyaw = 8, hyaw = 4, hz = 0.2, lfz = 0.56, hy = -0.32}],
		[0.56, {raz = 40, baz = 112, bel = 20, cyaw = 54, hyaw = 30, crol = -12}],
		[1.02, {rest = 1}]]},
	k3 = {dur = 1.22, cancel = 0.82, hold = 0.38, reach = 2.2, near = 1.4, hits = [[0.12, 0.22, 32, 6, "light"], [0.52, 0.66, 80, 17, "heavy"]], go = [0.04, 0.56, 2.2], sfx = "swing_heavy", quake = 0.12, keys = [
		[0.0, {raz = -70, rr = 0.46, rh = 1.0, baz = -130, bel = -12, len = 0.80, cyaw = -50, hyaw = -28, hy = -0.32}],
		[0.16, {raz = -4, rr = 0.62, rh = 1.10, baz = 0, bel = 0, cyaw = 12, hyaw = 6, hz = 0.12, lfz = 0.48}],
		[0.26, {raz = 34, baz = 100, bel = 30, rh = 1.5, cyaw = 44, hyaw = 24}],
		[0.42, {raz = -16, rr = 0.36, rh = 1.98, baz = 0, bel = 116, len = 1.3, cyaw = 0, hyaw = 0, air = 0.30, cpit = -26, lfl = 0.2, rfl = 0.3, hy = 0.02}],
		[0.59, {air = 0, raz = 0, rr = 0.64, rh = 1.14, bel = -4, len = 2.2, cpit = 38, hy = -0.40, lfl = 0, rfl = 0, lfz = 0.54, rfz = -0.38}],
		[0.80, {len = 0.9, bel = 10, hy = -0.30, cpit = 16}],
		[1.22, {rest = 1}]]},
	surge = {type = "surge", dur = 1.10, cancel = 0.74, hits = [], surge = 0.42, burst = [4.0, 84, 24, "knock"], go = [0.20, 0.40, 1.6], track = 0.36, sfx = "swing_heavy", quake = 0.3, keys = [
		[0.0, {spin = 0, raz = -70, rr = 0.50, rh = 1.3, baz = -120, bel = 6, len = 1.2, cyaw = -44, hyaw = -24, hy = -0.30}],
		[0.24, {spin = 200, raz = -40, rr = 0.58, baz = -70, len = 2.0, crol = 12, cyaw = 0, hyaw = 0}],
		[0.42, {spin = 540, raz = -20, rr = 0.64, rh = 1.2, baz = -20, len = 2.9, crol = 0, hy = -0.36}],
		[0.60, {spin = 720, raz = 20, baz = 60, len = 1.6, rh = 1.5}],
		[1.10, {rest = 1}]]},
	stab = {back = 1, dur = 1.24, cancel = 0.86, hits = [[0.12, 0.22, 54, 9, "light"], [0.48, 0.64, 88, 16, "knock"]], go = [0.02, 0.56, 1.8], sfx = "swing2", keys = [
		[0.0, {raz = -76, rr = 0.36, rh = 1.2, baz = 0, bel = 0, len = 0.80, cyaw = -58, hyaw = -34, hy = -0.30}],
		[0.16, {raz = 0, rr = 0.72, rh = 1.24, cyaw = 26, hyaw = 14, hz = 0.22, lfz = 0.6}],
		[0.36, {raz = -60, rr = 0.46, rh = 1.3, baz = -140, bel = 10, len = 0.95, cyaw = -60, hyaw = -34, hz = 0.0, hy = -0.38}],
		[0.56, {spin = 360, raz = -4, rr = 0.64, rh = 1.14, baz = -2, bel = 0, len = 1.4, cyaw = 12, hyaw = 6, hz = 0.18, lfz = 0.6, rfz = -0.4}],
		[0.70, {raz = 40, baz = 110, len = 0.9, cyaw = 54, hyaw = 30}],
		[1.24, {rest = 1}]]}}}
## Close work: a wavy dagger, and needles between the fingers of the other hand
const VIPER_SECOND := {weapon_name = "Fang and Needles", weapon = "sting", off = "needles", dual = true, gap = 0.09, blade = [0.05, 0.44], reach = 0.75, near = 0.84, range = 2.4, edge_range = [2.6, 5.0], armor = false, draw = "l2", note = "Close. Heavies throw needles",
	borrow = {a1 = ["swallow", "a1", 1.0, 0.95], a2 = ["swallow", "a2", 1.0, 0.95], dash = ["swallow", "l6", 1.0, 0.92]},
	stance = {hy = -0.24, hyaw = -26, cyaw = -30, cpit = 16, crol = 6, raz = -60, rr = 0.44, rh = 1.30, baz = 16, bel = -16, laz = 24, lr = 0.52, lh = 1.24, lbaz = 10, lbel = 30, lfx = 0.10, lfz = 0.32, lfy = 6, rfx = -0.13, rfz = -0.28, rfy = -50, look = 0.95},
	guard = {hy = -0.18, hyaw = 0, cyaw = 0, cpit = 8, raz = 12, rr = 0.42, rh = 1.24, baz = 50, bel = 46, laz = -12, lr = 0.36, lh = 1.32, lbaz = -50, lbel = 50, lfx = 0.12, lfz = 0.24, rfx = -0.14, rfz = -0.24},
	sprint_pose = {hy = -0.14, hpit = 18, cpit = 42, cyaw = 0, hyaw = 0, raz = -130, rr = 0.50, rh = 1.05, baz = -166, bel = 10, laz = 130, lr = 0.50, lh = 1.05, lbaz = 166, lbel = 10},
	light = ["l1", "l2", "l3", "l4"], sprint_light = "dash", heavy = {neutral = "h1", early = "h2", late = "h3", sprint = "dash"}, string = ["h2", "h1", "h3"],
	moves = {
		l1 = {dur = 0.62, cancel = 0.30, hits = [[0.08, 0.16, 26, 4, "light"], [0.20, 0.28, 24, 4, "light", "l"]], go = [0.02, 0.26, 1.7], sfx = "swing1", keys = [
			[0.0, {raz = -60, rr = 0.36, rh = 1.2, baz = 0, bel = 0, cyaw = -44, hyaw = -24, hy = -0.24}],
			[0.12, {raz = 0, rr = 0.74, rh = 1.26, cyaw = 30, hyaw = 16, hz = 0.16, lfz = 0.54, laz = 50, lr = 0.34, lh = 1.2, lbaz = 0, lbel = 0}],
			[0.24, {laz = 0, lr = 0.76, lh = 1.34, cyaw = -34, hyaw = -18, raz = -50, rr = 0.40, hz = 0.2}],
			[0.34, {laz = -20, lbaz = -50, lr = 0.5}],
			[0.62, {rest = 1}]]},
		# under the arm, and out the other side
		l2 = {dur = 0.80, cancel = 0.45, hits = [[0.12, 0.22, 30, 5, "light"], [0.30, 0.40, 34, 6, "light"]], go = [0.02, 0.34, 1.7], side = [0.04, 0.3, 0.5], sfx = "swing2", keys = [
			[0.0, {raz = 40, rr = 0.44, rh = 1.1, baz = 130, bel = 0, cyaw = 48, hyaw = 28, hy = -0.36, cpit = 24}],
			[0.17, {raz = -2, rr = 0.64, rh = 1.10, baz = 4, bel = 0, cyaw = -6, hyaw = -4, crol = 12, lfz = 0.5, laz = 90, lr = 0.5, lh = 1.4}],
			[0.24, {raz = -60, rr = 0.50, baz = -100, cyaw = -50, hyaw = -28}],
			[0.35, {spin = 360, raz = -4, rr = 0.66, rh = 1.30, baz = 0, bel = 6, cyaw = 10, hyaw = 6, crol = -6, hy = -0.14}],
			[0.46, {raz = 40, baz = 100, bel = 30, cyaw = 48, hyaw = 26}],
			[0.80, {rest = 1}]]},
		# a kick to make room, a stab to use it
		l3 = {dur = 0.94, cancel = 0.56, hits = [[0.14, 0.26, 34, 6, "light", "rf"], [0.36, 0.47, 40, 7, "light", "b"]], go = [0.03, 0.42, 1.9], sfx = "swing1", keys = [
			[0.0, {raz = -70, rr = 0.44, rh = 1.3, baz = -60, bel = 20, both = 1, cyaw = 0, hyaw = 0, hy = -0.16, rfl = 0.2}],
			[0.20, {rfl = 0.80, rfz = 0.84, rfx = -0.02, hpit = -18, cpit = -22, hyaw = 20, hz = 0.02}],
			[0.32, {rfl = 0.1, rfz = 0.5, hpit = 0, hyaw = 0, raz = -60, rr = 0.34, baz = 0, bel = 0, both = 1, cpit = 10, hy = -0.30}],
			[0.41, {raz = -6, rr = 0.72, rh = 1.2, baz = 4, both = 1, rfl = 0, rfz = 0.60, lfz = -0.36, hz = 0.22, cpit = 24}],
			[0.56, {raz = -40, rr = 0.46, baz = -40, both = 1, hz = 0.06}],
			[0.94, {rest = 1}]]},
		# round, round, and up on the toes with both
		l4 = {dur = 1.14, cancel = 0.78, hits = [[0.10, 0.20, 24, 4, "light", "b"], [0.26, 0.36, 24, 4, "light", "b"], [0.54, 0.66, 66, 13, "knock", "b"]], go = [0.02, 0.60, 2.4], sfx = "swing2", keys = [
			[0.0, {spin = 0, raz = -80, rr = 0.56, rh = 1.2, baz = -80, bel = 0, both = 1, cyaw = 0, hyaw = 0, hy = -0.26}],
			[0.15, {spin = 200, air = 0.06, crol = 10}],
			[0.31, {spin = 500, crol = -10, rh = 1.36, both = 1}],
			[0.46, {spin = 700, raz = -60, rr = 0.44, rh = 1.7, baz = -40, bel = 40, both = 1, air = 0.24, crol = 0, cpit = -18, lfl = 0.2, rfl = 0.2}],
			[0.60, {spin = 720, air = 0, raz = 0, rr = 0.66, rh = 1.10, baz = 6, bel = -10, both = 1, cpit = 34, hy = -0.38, lfl = 0, rfl = 0, lfz = 0.54, rfz = -0.36, hz = 0.16}],
			[1.14, {rest = 1}]]},
		# three needles, and the dagger right behind them
		h1 = {dur = 1.12, cancel = 0.72, hold = 0.20, proj = [0.30, "needles"], hits = [[0.48, 0.60, 72, 15, "heavy"]], go = [0.34, 0.54, 3.0], sfx = "swing_heavy", keys = [
			[0.0, {laz = 60, lr = 0.40, lh = 1.4, lbaz = 90, lbel = 40, cyaw = 40, hyaw = 22, hy = -0.26, raz = -50, rr = 0.42, rh = 1.1}],
			[0.20, {laz = 100, lr = 0.50, lh = 1.6, lbaz = 130, cyaw = 62, hyaw = 36, crol = -10, hy = -0.34}],
			[0.31, {laz = -6, lr = 0.72, lh = 1.40, lbaz = 0, lbel = 0, cyaw = -46, hyaw = -28, crol = 8, hz = 0.1, lfz = 0.46, raz = -80, rr = 0.36, baz = 0, bel = 0}],
			[0.54, {raz = 0, rr = 0.76, rh = 1.20, cyaw = 34, hyaw = 18, laz = 90, lr = 0.5, lh = 1.3, lbaz = 90, crol = 0, hy = -0.40, hz = 0.26, rfz = 0.66, lfz = -0.44, cpit = 20}],
			[0.70, {rr = 0.6, hz = 0.1}],
			[1.12, {rest = 1}]]},
		h2 = {dur = 0.98, cancel = 0.62, hold = 0.10, hits = [[0.22, 0.36, 80, 16, "launch", "b"]], go = [0.04, 0.32, 1.9], sfx = "swing_heavy", keys = [
			[0.0, {raz = -30, rr = 0.42, rh = 0.80, baz = -10, bel = -30, both = 1, cyaw = 0, hyaw = 0, cpit = 38, hy = -0.46}],
			[0.13, {hy = -0.54}],
			[0.27, {raz = -4, rr = 0.64, rh = 1.20, baz = 0, bel = 30, both = 1, hy = -0.12, cpit = 0, hz = 0.2, lfz = 0.4}],
			[0.38, {raz = -14, rr = 0.42, rh = 1.94, bel = 80, both = 1, hy = 0.06, air = 0.22, cpit = -22, lfl = 0.1, rfl = 0.26}],
			[0.58, {air = 0, hy = -0.20, lfl = 0, rfl = 0, rh = 1.3, bel = 10, both = 1, cpit = 6}],
			[0.98, {rest = 1}]]},
		# cuts, and flips away over a last handful
		h3 = {dur = 1.40, cancel = 1.00, hold = 0.06, proj = [0.76, "needles"], hits = [[0.14, 0.24, 36, 7, "light", "b"], [0.34, 0.46, 74, 15, "heavy", "b"]], go = [0.02, 0.42, 2.4], sfx = "swing2", keys = [
			[0.0, {raz = -70, rr = 0.52, rh = 1.4, baz = -90, bel = 10, both = 1, cyaw = 0, hyaw = 0, hy = -0.20}],
			[0.19, {raz = 0, rr = 0.62, rh = 1.24, baz = 10, bel = 0, both = 1, hz = 0.12, lfz = 0.46, cpit = 18}],
			[0.28, {raz = 40, rr = 0.42, baz = 80, both = 1, hy = -0.34}],
			[0.40, {raz = -20, rr = 0.66, rh = 1.14, baz = -20, bel = 0, both = 1, hz = 0.2, hy = -0.36, rfz = 0.4}],
			[0.52, {raz = -90, rr = 0.52, rh = 1.4, both = 1, hz = 0.0, hy = -0.44, cpit = 16}],
			[0.74, {flip = -200, air = 0.66, hz = -0.7, lfl = 0.36, rfl = 0.36, laz = 60, lr = 0.5, lh = 1.5, lbaz = 60, hy = 0}],
			[0.92, {flip = -360, air = 0, hz = -1.0, lfl = 0, rfl = 0, laz = 0, lr = 0.72, lh = 1.35, lbaz = 0, lbel = 0, hy = -0.40, cpit = 24, lfz = 0.4, rfz = -0.4}],
			[1.06, {hz = -0.6}],
			[1.40, {rest = 1}]]},
		# sinks to the ground and comes along it
		azure = {dur = 1.36, cancel = 1.00, type = "azure", hits = [[0.56, 0.74, 122, 28, "heavy", "b"]], go = [0.44, 0.70, 6.0], sfx = "swing_heavy", glint = 0.05, track = 0.52, keys = [
			[0.0, {raz = -50, rr = 0.46, rh = 1.3, baz = -20, bel = 10, both = 1, cyaw = 0, hyaw = 0, hy = -0.24, crol = 12}],
			[0.24, {crol = -14, hy = -0.50, cpit = 44, raz = -60, rh = 0.8, both = 1}],
			[0.42, {crol = 0, raz = -110, rr = 0.52, rh = 1.0, baz = -140, bel = 6, both = 1, cpit = 48, hy = -0.54}],
			[0.63, {spin = 360, raz = -4, rr = 0.70, rh = 1.16, baz = 2, bel = 0, both = 1, cpit = 22, hy = -0.38, hz = 0.28, lfz = 0.72, rfz = -0.52}],
			[0.78, {raz = 40, rr = 0.46, baz = 80, both = 1}],
			[1.36, {rest = 1}]]}}}

# ================================================================== Lu Yan
## Two iron fans, or an umbrella. Lives in the air: jump again to turn there, hold jump to glide, heavy to dive. Hits softly and lands badly.
const CROW := {
	name = "LU YAN", full = "Lu Yan, the Paper Crow", title = "The Paper Crow", model = "crow", weapon = "fan", dual = true, nimble = true, glide = 1.9, voice = 1.10, tint = Color(1.0, 0.86, 0.66), trail = Color(0.92, 0.88, 0.82), loose = 0.68, gait = "",
	hp = 1045.0, qi = 100.0, run = 4.9, walk = 3.1, sprint = 7.1, blade = [0.08, 0.47], reach = 0.8, near = 0.88, range = 2.7, edge_range = [0.0, 2.6], gap = 0.09, radius = 0.35, armor = false, cost_azure = 25.0, cost_crimson = 40.0,
	stance = {hy = -0.12, hyaw = -30, cyaw = -34, cpit = 6, crol = 6, raz = -72, rr = 0.44, rh = 1.56, baz = -10, bel = 44, laz = 18, lr = 0.50, lh = 1.12, lbaz = 14, lbel = 12, lfx = 0.08, lfz = 0.22, lfy = 4, rfx = -0.09, rfz = -0.18, rfy = -58, rfp = 14, look = 1.0},
	guard = {hy = -0.14, hyaw = -6, cyaw = -4, cpit = 6, raz = 6, rr = 0.42, rh = 1.42, baz = 26, bel = 62, laz = -4, lr = 0.40, lh = 1.10, lbaz = -30, lbel = 50, lfx = 0.10, lfz = 0.22, rfx = -0.12, rfz = -0.24, rfp = 0},
	sprint_pose = {hy = -0.08, hpit = 16, cpit = 36, cyaw = 0, hyaw = 0, crol = 0, raz = -118, rr = 0.56, rh = 1.24, baz = -150, bel = 14, laz = 118, lr = 0.56, lh = 1.24, lbaz = 150, lbel = 14, rfp = 0},
	style = "War fans.  Fights from the air", rate = [0.9, 0.3, 0.6],
	show = {keys = [ # drifts down, turns once, and hides the mask behind a fan
		[0.0, {spin = -360, air = 0.85, raz = -92, rr = 0.60, rh = 1.60, baz = -96, bel = 8, both = 1, cyaw = 0, hyaw = 0, hy = 0.04, cpit = 14, lfl = 0.14, rfl = 0.34, rfz = -0.36, look = 0.3}],
		[0.46, {spin = -120, air = 0.30, rh = 1.50, both = 1}],
		[0.74, {spin = 0, air = 0, hy = -0.34, lfl = 0, rfl = 0, lfz = 0.34, rfz = -0.38, cpit = 24, raz = -70, rh = 1.1, bel = -10, both = 1}],
		[1.02, {raz = 20, rr = 0.44, rh = 1.5, baz = 70, bel = 30, laz = 70, lr = 0.54, lh = 1.5, lbaz = 70, cyaw = 20, hy = -0.12, cpit = 2}],
		[1.55, {raz = 2, rr = 0.36, rh = 1.62, baz = 30, bel = 74, laz = 74, lr = 0.40, lh = 0.98, lbaz = 120, lbel = -20, cyaw = -20, hyaw = -14, crol = 8, hy = -0.06, lfz = 0.14, rfz = -0.14, rfp = 24, look = 0.9}]]},
	lock = {keys = [
		[0.0, {raz = -84, rr = 0.56, rh = 1.3, baz = -90, bel = 0, both = 1, cyaw = 0, hyaw = 0, hy = -0.2}],
		[0.22, {spin = 200, air = 0.22, lfl = 0.1, rfl = 0.2}],
		[0.44, {spin = 360, air = 0, lfl = 0, rfl = 0, raz = -10, rr = 0.60, rh = 1.24, baz = 0, bel = 10, laz = 80, lr = 0.54, lh = 1.5, lbaz = 90, hy = -0.28, lfz = 0.5, cyaw = 14}],
		[1.0, {rest = 1}]]},
	light = ["l1", "l2", "l3", "l4"], sprint_light = "l5", heavy = {neutral = "h1", early = "h2", late = "h3", sprint = "l5"},
	moves = {
		# one fan opens the way, the other follows
		l1 = {dur = 0.62, cancel = 0.29, hits = [[0.08, 0.17, 26, 4, "light"], [0.20, 0.29, 26, 4, "light", "l"]], go = [0.02, 0.26, 1.7], sfx = "swing1", keys = [
			[0.0, {spin = 0, raz = -84, rr = 0.50, rh = 1.44, baz = -100, bel = 16, cyaw = -46, hyaw = -26, hy = -0.14}],
			[0.13, {raz = 0, rr = 0.64, rh = 1.26, baz = 6, bel = 0, cyaw = 20, hyaw = 10, hz = 0.14, lfl = 0, lfz = 0.48, laz = 84, lr = 0.50, lh = 1.4, lbaz = 100}],
			[0.24, {raz = 40, rr = 0.46, baz = 90, bel = 20, laz = 0, lr = 0.64, lh = 1.20, lbaz = -6, lbel = 0, cyaw = -24, hyaw = -12, crol = 8, rfl = 0.08, rfz = 0.2}],
			[0.34, {laz = -40, lr = 0.46, lbaz = -90, cyaw = -40}],
			[0.62, {rest = 1}]]},
		# a pirouette with both open
		l2 = {dur = 0.78, cancel = 0.44, hits = [[0.12, 0.23, 29, 4, "light", "b"], [0.30, 0.40, 29, 4, "light", "b"]], go = [0.02, 0.36, 1.7], sfx = "swing2", keys = [
			[0.0, {spin = 0, raz = -84, rr = 0.58, rh = 1.3, baz = -86, bel = 6, both = 1, cyaw = 0, hyaw = 0, hy = -0.10, crol = 10}],
			[0.17, {spin = 190, air = 0.10, rfl = 0.24, rfz = 0.1, crol = -8}],
			[0.35, {spin = 500, air = 0.05, crol = 8, rh = 1.18, both = 1}],
			[0.48, {spin = 720, air = 0, rfl = 0, crol = 0, raz = -50, baz = -50, both = 1}],
			[0.78, {rest = 1, spin = 720}]]},
		# steps up onto the wind, heel first, fans after
		l3 = {dur = 0.92, cancel = 0.56, hits = [[0.14, 0.27, 37, 5, "light", "rf"], [0.36, 0.48, 42, 6, "light", "b"]], go = [0.03, 0.44, 2.0], sfx = "swing1", keys = [
			[0.0, {spin = 0, raz = -80, rr = 0.54, rh = 1.4, baz = -90, bel = 10, both = 1, cyaw = 0, hyaw = 0, hy = -0.16}],
			[0.20, {spin = 180, air = 0.26, tilt = -14, rfl = 0.86, rfz = -0.82, hpit = 14, cpit = 26, lfl = 0.1}],
			[0.34, {spin = 360, air = 0.12, tilt = 0, rfl = 0.2, rfz = 0.2, hpit = 0, cpit = 0, rh = 1.5, both = 1}],
			[0.42, {air = 0, raz = -4, rr = 0.64, rh = 1.18, baz = 6, bel = -6, both = 1, cpit = 24, hy = -0.28, hz = 0.16, rfl = 0, lfl = 0, rfz = 0.5, lfz = -0.32}],
			[0.56, {raz = 34, baz = 60, both = 1}],
			[0.92, {rest = 1, spin = 360}]]},
		# folds up, bursts open
		l4 = {dur = 1.10, cancel = 0.74, hits = [[0.10, 0.19, 22, 3, "light", "b"], [0.24, 0.33, 22, 3, "light", "b"], [0.50, 0.63, 66, 12, "knock", "b"]], go = [0.02, 0.56, 2.3], sfx = "swing2", keys = [
			[0.0, {spin = 0, raz = 10, rr = 0.40, rh = 1.3, baz = 40, bel = 20, both = 1, cyaw = 0, hyaw = 0, hy = -0.22, cpit = 20}],
			[0.14, {raz = -30, rr = 0.62, baz = -30, bel = 0, both = 1, hz = 0.12, lfz = 0.4}],
			[0.28, {raz = 0, rr = 0.62, rh = 1.16, baz = 10, both = 1, rfz = 0.3, lfz = 0.0}],
			[0.42, {raz = 20, rr = 0.34, rh = 1.3, baz = 80, bel = 30, both = 1, hy = -0.40, cpit = 30, hz = 0}],
			[0.56, {raz = -50, rr = 0.64, rh = 1.36, baz = -30, bel = 6, both = 1, hy = -0.12, cpit = -8, hz = 0.22, lfz = 0.5, rfz = -0.36}],
			[0.68, {raz = -80, baz = -70, both = 1}],
			[1.10, {rest = 1}]]},
		# from a sprint: flies flat, turning like a drill
		l5 = {dur = 0.92, cancel = 0.55, hits = [[0.12, 0.34, 66, 10, "light", "b"]], go = [0.02, 0.34, 4.0], sfx = "swing2", keys = [
			[0.0, {spin = 0, tilt = 0, raz = -60, rr = 0.50, rh = 1.4, baz = -40, bel = 0, both = 1, cyaw = 0, hyaw = 0, hy = -0.16, cpit = 30}],
			[0.14, {air = 0.46, tilt = 120, raz = -10, rr = 0.64, rh = 1.5, baz = -4, bel = 0, both = 1, cpit = 50, hpit = 30, lfl = 0.3, rfl = 0.4, lfz = -0.2, rfz = -0.4}],
			[0.30, {tilt = 330, air = 0.36}],
			[0.46, {tilt = 360, air = 0, hy = -0.42, cpit = 26, hpit = 6, lfl = 0, rfl = 0, lfz = 0.44, rfz = -0.40, raz = -60, rh = 1.1, baz = -70, both = 1}],
			[0.92, {rest = 1, tilt = 360}]]},
		# up, over, and both fans down
		h1 = {dur = 1.08, cancel = 0.70, hold = 0.22, hits = [[0.39, 0.52, 113, 19, "heavy", "b"]], go = [0.24, 0.48, 3.0], sfx = "swing_heavy", quake = 0.1, keys = [
			[0.0, {flip = 0, spin = 0, raz = -60, rr = 0.46, rh = 1.2, baz = -60, bel = 10, both = 1, cyaw = 0, hyaw = 0, hy = -0.28, cpit = 20}],
			[0.22, {raz = -100, rr = 0.54, rh = 1.1, baz = -120, both = 1, hy = -0.42, cpit = 32}],
			[0.35, {flip = 190, air = 0.72, raz = -40, rr = 0.44, rh = 1.8, bel = 60, baz = -20, both = 1, lfl = 0.36, rfl = 0.36, hy = 0.0}],
			[0.47, {flip = 360, air = 0, raz = -2, rr = 0.66, rh = 1.10, baz = 4, bel = -12, both = 1, cpit = 38, hy = -0.40, hz = 0.16, lfl = 0, rfl = 0, lfz = 0.56, rfz = -0.38}],
			[0.70, {hy = -0.36}],
			[1.08, {rest = 1, flip = 360}]]},
		# rides the updraught, taking them along, and stays up there
		h2 = {dur = 0.82, cancel = 0.50, hold = 0.08, aerial = 4.3, rise = 0.23, hits = [[0.14, 0.32, 96, 16, "launch", "b"]], go = [0.02, 0.30, 1.6], sfx = "swing2", keys = [
			[0.0, {spin = 0, raz = -50, rr = 0.50, rh = 0.9, baz = -50, bel = -20, both = 1, cyaw = 0, hyaw = 0, hy = -0.36, cpit = 26}],
			[0.15, {spin = 120, raz = -20, rr = 0.62, rh = 1.2, baz = -20, bel = 14, both = 1, hy = -0.06, cpit = 0}],
			[0.32, {spin = 460, raz = -40, rr = 0.50, rh = 1.8, bel = 50, both = 1, hy = 0.05, cpit = -14, lfl = 0.1, rfl = 0.26}],
			[0.56, {spin = 720, raz = -88, rr = 0.58, rh = 1.55, baz = -92, bel = 10, both = 1, lfl = 0.1, rfl = 0.3, rfz = -0.3}],
			[0.82, {rest = 1, spin = 720}]]},
		# a flurry too quick to count, a breath, and a gale
		h3 = {dur = 1.32, cancel = 0.92, hold = 0.54, hits = [[0.08, 0.15, 21, 3, "light"], [0.19, 0.26, 21, 3, "light", "l"], [0.30, 0.37, 21, 3, "light"], [0.66, 0.80, 93, 18, "knock", "b"]], go = [0.02, 0.72, 3.4], sfx = "swing2", keys = [
			[0.0, {spin = 0, raz = -50, rr = 0.40, rh = 1.4, baz = -40, bel = 10, laz = 50, lr = 0.40, lh = 1.3, lbaz = 40, cyaw = -30, hyaw = -16, hy = -0.20}],
			[0.11, {raz = 0, rr = 0.66, rh = 1.30, baz = 6, bel = 0, cyaw = 28, hyaw = 14, hz = 0.12, lfz = 0.42}],
			[0.22, {raz = -50, rr = 0.42, laz = 0, lr = 0.66, lh = 1.24, lbaz = -6, lbel = 0, cyaw = -28, hyaw = -14, rfz = 0.36, lfz = 0.0}],
			[0.33, {laz = 50, lr = 0.42, raz = 0, rr = 0.66, rh = 1.18, cyaw = 28, hyaw = 14, lfz = 0.44, rfz = -0.2}],
			[0.54, {raz = -96, rr = 0.56, rh = 1.5, baz = -130, bel = 20, both = 1, cyaw = 0, hyaw = 0, hy = -0.36, hz = -0.1, cpit = -10}],
			[0.73, {raz = 0, rr = 0.66, rh = 1.24, baz = 10, bel = 0, both = 1, cpit = 22, hz = 0.26, hy = -0.30, rfz = 0.62, lfz = -0.42}],
			[0.88, {raz = 40, baz = 80, both = 1}],
			[1.32, {rest = 1}]]},
		# walks up the air and comes down it
		azure = {dur = 1.34, cancel = 0.96, type = "azure", hits = [[0.58, 0.76, 138, 26, "heavy", "b"]], go = [0.44, 0.72, 5.8], sfx = "swing_heavy", glint = 0.05, track = 0.54, keys = [
			[0.0, {spin = 0, flip = 0, raz = -80, rr = 0.56, rh = 1.3, baz = -90, bel = 10, both = 1, cyaw = 0, hyaw = 0, hy = -0.32, cpit = 20}],
			[0.24, {air = 0.70, rh = 1.7, bel = 30, both = 1, hy = 0.04, cpit = -10, lfl = 0.34, lfz = 0.1, rfl = 0.10, rfz = -0.3}],
			[0.44, {air = 1.0, raz = -110, rr = 0.56, rh = 1.6, baz = -130, both = 1, cpit = 20, rfl = 0.36, lfl = 0.14}],
			[0.66, {spin = 360, air = 0.0, raz = -2, rr = 0.68, rh = 1.18, baz = 4, bel = -4, both = 1, cpit = 26, hy = -0.36, hz = 0.24, lfl = 0, rfl = 0, lfz = 0.66, rfz = -0.46}],
			[0.80, {raz = 40, rr = 0.46, baz = 80, both = 1}],
			[1.34, {rest = 1, spin = 360}]]},
		# every charm on the cloak at once
		crimson = {dur = 1.56, cancel = 1.16, type = "crimson", hits = [[0.72, 0.88, 180, 38, "knock", "b"]], area = [0.88, 2.1, 70, 20], go = [0.46, 0.80, 5.0], sfx = "swing_heavy", glint = 0.05, track = 0.62, quake = 0.3, keys = [
			[0.0, {spin = 0, raz = 10, rr = 0.38, rh = 1.5, baz = 40, bel = 60, both = 1, cyaw = 0, hyaw = 0, hy = -0.20}],
			[0.30, {hy = -0.42, cpit = 26, rh = 1.3, both = 1, look = 0.3}],
			[0.60, {spin = 700, air = 1.25, raz = -92, rr = 0.60, rh = 1.6, baz = -96, bel = 8, both = 1, hy = 0.04, cpit = -8, lfl = 0.1, rfl = 0.3, look = 1.0}],
			[0.68, {air = 1.2}],
			[0.82, {spin = 1080, air = 0.0, raz = 0, rr = 0.66, rh = 1.05, baz = 4, bel = -14, both = 1, cpit = 40, hy = -0.44, lfl = 0, rfl = 0, lfz = 0.60, rfz = -0.44}],
			[1.14, {hy = -0.40}],
			[1.56, {rest = 1, spin = 1080}]]},
		# Phantom Edge: leaves a paper double standing and is already in the air behind it
		edge = {dur = 0.62, cancel = 0.36, aerial = 4.2, double = 0.03, hits = [], go = [0.02, 0.40, -3.0], sfx = "swing2", keys = [
			[0.0, {spin = 0, flip = 0, hy = -0.26, cpit = 16, cyaw = 0, hyaw = 0, raz = -60, rh = 1.3, baz = -60, both = 1}],
			[0.24, {flip = -190, lfl = 0.36, rfl = 0.36, hy = 0.0, cpit = 10}],
			[0.44, {flip = -360, lfl = 0.14, rfl = 0.30, rfz = -0.3, raz = -90, rr = 0.58, rh = 1.5, baz = -94, bel = 8, both = 1, cpit = 12}],
			[0.62, {rest = 1, flip = -360}]]},
		a1 = {dur = 0.60, cancel = 0.34, aerial = 2.4, hits = [[0.08, 0.18, 32, 5, "light", "b"], [0.24, 0.34, 35, 5, "light", "b"]], go = [0.0, 0.30, 1.8], sfx = "swing2", keys = [
			[0.0, {spin = 0, raz = -80, rr = 0.58, rh = 1.3, baz = -84, bel = 0, both = 1, cyaw = 0, hyaw = 0, lfl = 0.2, rfl = 0.34}],
			[0.13, {spin = 180, crol = 12, cpit = 16}],
			[0.29, {spin = 500, crol = -12, rh = 1.15, both = 1}],
			[0.60, {rest = 1, spin = 720}]]},
		# the dive
		a2 = {dur = 1.08, cancel = 0.76, aerial = 1.6, plunge = 0.20, hits = [[0.22, 0.46, 110, 18, "knock", "b"]], go = [0.0, 0.32, 3.0], sfx = "swing_heavy", quake = 0.2, keys = [
			[0.0, {spin = 0, raz = -96, rr = 0.56, rh = 1.6, baz = -120, bel = 20, both = 1, cyaw = 0, hyaw = 0, lfl = 0.3, rfl = 0.4}],
			[0.18, {spin = 180, cpit = 40, hpit = 20, raz = -40, rr = 0.52, rh = 1.7, baz = -20, both = 1, rfz = -0.4, lfz = -0.2}],
			[0.32, {spin = 360, raz = -2, rr = 0.66, rh = 1.05, baz = 4, bel = -14, both = 1, cpit = 40, hpit = 8, hy = -0.44, lfl = 0, rfl = 0, lfz = 0.52, rfz = -0.42}],
			[0.72, {hy = -0.46}],
			[1.08, {rest = 1, spin = 360}]]},
		grab = {dur = 0.98, cancel = 0.92, grab = [0.28, 0.40, 1.70], hits = [], go = [0.08, 0.33, 1.7], track = 0.24, near = 0.9, sfx = "swing1", keys = [
			[0.0, {raz = -80, rr = 0.46, rh = 1.2, baz = -110, laz = 70, lr = 0.42, lh = 1.3, lbaz = 90, lbel = 40, cyaw = 34, hyaw = 20, hy = -0.16, spin = 0}],
			[0.16, {laz = 96, lr = 0.54, lh = 1.6, cyaw = 56, hyaw = 30, crol = -10, lfl = 0.14, lfz = 0.36}],
			[0.30, {laz = 0, lr = 0.76, lh = 1.46, lbaz = 0, lbel = 80, cyaw = -38, hyaw = -22, hz = 0.2, crol = 6, lfl = 0, lfz = 0.6, rfz = -0.38, hy = -0.20}],
			[0.42, {laz = -30, lr = 0.5, lh = 1.1}],
			[0.98, {rest = 1}]]},
		# carried up like a leaf and let fall
		throw = {dur = 1.48, cancel = 1.30, exec = [[0.24, 14, "light"], [0.92, 66, "knock"]], carry = 1.0, lift = [[0.0, 0.0], [0.22, 0.1], [0.62, 1.5], [0.72, 1.5], [0.92, 0.0]], quake = 0.25, hits = [], sfx = "swing2", keys = [
			[0.0, {spin = 0, laz = 0, lr = 0.66, lh = 1.45, lbel = 70, raz = -70, rr = 0.50, rh = 1.2, baz = -60, bel = 0, cyaw = -26, hyaw = -14, hy = -0.26}],
			[0.24, {raz = 0, rr = 0.60, baz = 0, bel = 20, cyaw = 10, hyaw = 4, hy = -0.34}],
			[0.62, {air = 1.35, raz = -20, rr = 0.56, rh = 1.6, bel = 40, both = 1, cyaw = 0, hyaw = 0, hy = 0.04, cpit = -8, lfl = 0.2, rfl = 0.34}],
			[0.74, {air = 1.35, rh = 1.9, bel = 70, both = 1, cpit = -20}],
			[0.92, {air = 0.5, rr = 0.66, rh = 1.0, bel = -30, both = 1, cpit = 44}],
			[1.06, {air = 0, hy = -0.44, lfl = 0, rfl = 0, lfz = 0.4, rfz = -0.4, cpit = 28}],
			[1.48, {rest = 1}]]},
		execute = {dur = 2.30, cancel = 2.25, exec = [[0.36, 40, "light"], [0.56, 40, "light"], [0.92, 80, "launch"], [1.66, 250, "knock"]], hits = [], sfx = "swing2", quake = 0.4, keys = [
			[0.0, {spin = 0, raz = -70, rr = 0.48, rh = 1.3, baz = -80, bel = 10, laz = 40, lr = 0.40, lh = 1.3, cyaw = -30, hyaw = -16, hy = -0.20}],
			[0.36, {raz = 0, rr = 0.62, baz = 0, bel = 0, cyaw = 26, hyaw = 12}],
			[0.56, {raz = -50, rr = 0.42, laz = 0, lr = 0.62, lh = 1.24, lbaz = 0, lbel = 0, cyaw = -26, hyaw = -12}],
			[0.76, {raz = -30, rr = 0.44, rh = 0.9, baz = -20, bel = -20, both = 1, cyaw = 0, hyaw = 0, hy = -0.44, cpit = 32}],
			[0.92, {raz = -4, rr = 0.60, rh = 1.5, bel = 40, both = 1, hy = -0.06, cpit = -6}],
			[1.24, {spin = 360, air = 1.1, raz = -92, rr = 0.58, rh = 1.6, baz = -96, bel = 8, both = 1, hy = 0.04, lfl = 0.14, rfl = 0.34}],
			[1.50, {air = 1.1, spin = 540, rh = 1.9, bel = 60, baz = -40, both = 1, cpit = -20}],
			[1.66, {spin = 720, air = 0, raz = 0, rr = 0.62, rh = 1.0, baz = 4, bel = -20, both = 1, cpit = 44, hy = -0.46, lfl = 0, rfl = 0, lfz = 0.46, rfz = -0.4}],
			[2.30, {spin = 720}]]},
	}}
const CROW_MORE := {weapon_name = "Iron Fans", draw = "l2", string = ["h1", "k2", "k3", "h3"], moves = {
	k2 = {dur = 0.98, cancel = 0.60, hold = 0.06, hits = [[0.14, 0.24, 35, 6, "light", "b"], [0.36, 0.48, 71, 13, "heavy", "b"]], go = [0.03, 0.44, 2.2], sfx = "swing2", keys = [
		[0.0, {raz = 30, rr = 0.44, rh = 1.1, baz = 70, bel = -6, both = 1, cyaw = 0, hyaw = 0, hy = -0.32, cpit = 26}],
		[0.19, {raz = -20, rr = 0.64, rh = 1.24, baz = -20, bel = 4, both = 1, cpit = 6, hz = 0.12, rfz = 0.36}],
		[0.29, {spin = 60, raz = -84, baz = -90, both = 1, hy = -0.20, air = 0.06}],
		[0.42, {spin = 360, raz = -10, rr = 0.66, rh = 1.16, baz = -8, bel = 0, both = 1, air = 0, hz = 0.18, lfz = 0.52, cpit = 16}],
		[0.56, {raz = 30, baz = 50, both = 1}],
		[0.98, {rest = 1}]]},
	# a handstand in the middle of a fight
	k3 = {dur = 1.20, cancel = 0.80, hold = 0.34, hits = [[0.14, 0.30, 42, 7, "light", "lf"], [0.54, 0.68, 81, 15, "heavy", "b"]], go = [0.03, 0.62, 2.6], sfx = "swing2", keys = [
		[0.0, {tilt = 0, raz = -80, rr = 0.56, rh = 1.3, baz = -86, bel = 0, both = 1, cyaw = 0, hyaw = 0, hy = -0.14}],
		[0.20, {tilt = 170, air = 0.30, lfl = 0.30, lfz = 0.50, rfl = 0.2, lfx = 0.3}],
		[0.36, {tilt = 360, air = 0, lfl = 0, rfl = 0, lfx = 0.1, lfz = 0.3, hy = -0.36, raz = -96, rh = 1.4, baz = -120, bel = 16, both = 1}],
		[0.61, {raz = -2, rr = 0.66, rh = 1.22, baz = 6, bel = 0, both = 1, hz = 0.24, hy = -0.28, cpit = 20, lfz = 0.62, rfz = -0.4}],
		[0.76, {raz = 36, baz = 70, both = 1}],
		[1.20, {rest = 1, tilt = 360}]]},
	surge = {type = "surge", dur = 1.08, cancel = 0.72, hits = [], surge = 0.40, burst = [4.0, 80, 23, "knock"], go = [0.18, 0.38, 1.6], track = 0.34, sfx = "swing_heavy", quake = 0.3, keys = [
		[0.0, {spin = 0, raz = 20, rr = 0.36, rh = 1.3, baz = 60, bel = 30, both = 1, cyaw = 0, hyaw = 0, hy = -0.38, cpit = 26}],
		[0.24, {spin = 200, air = 0.26, raz = -20, rh = 1.7, both = 1, hy = 0.0}],
		[0.40, {spin = 360, air = 0, raz = -70, rr = 0.66, rh = 1.36, baz = -60, bel = 6, both = 1, cpit = -8, hy = -0.26, lfz = 0.4, rfz = -0.36}],
		[0.68, {raz = -84, both = 1}],
		[1.08, {rest = 1, spin = 360}]]},
	stab = {back = 1, dur = 1.18, cancel = 0.82, hits = [[0.10, 0.18, 32, 5, "light"], [0.22, 0.30, 32, 5, "light", "l"], [0.48, 0.62, 91, 14, "knock", "b"]], go = [0.02, 0.56, 1.8], sfx = "swing2", keys = [
		[0.0, {raz = -60, rr = 0.40, rh = 1.4, baz = -30, bel = 0, laz = 50, lr = 0.40, lh = 1.3, cyaw = -34, hyaw = -18, hy = -0.18}],
		[0.14, {raz = 0, rr = 0.66, baz = 4, cyaw = 28, hyaw = 14, hz = 0.14, lfz = 0.44}],
		[0.26, {raz = -50, rr = 0.42, laz = 0, lr = 0.66, lh = 1.24, lbaz = -4, lbel = 0, cyaw = -28, hyaw = -14}],
		[0.40, {raz = -90, rr = 0.56, rh = 1.6, baz = -110, bel = 20, both = 1, cyaw = 0, hyaw = 0, air = 0.24, lfl = 0.2, rfl = 0.2, hy = 0}],
		[0.55, {air = 0, spin = 360, raz = 0, rr = 0.66, rh = 1.12, baz = 6, bel = -8, both = 1, cpit = 30, hy = -0.36, hz = 0.16, lfl = 0, rfl = 0, rfz = 0.4, lfz = -0.3}],
		[1.18, {rest = 1, spin = 360}]]}}}
## The umbrella. Closed it is a thrusting sword; open it is a shield and a wing. "len" is how far it is open, 0..1
const CROW_SECOND := {weapon_name = "Bladed Umbrella", weapon = "parasol", dual = false, umbrella = true, shield = 0.62, glide = 1.05, gap = 0.09, blade = [0.30, 1.16], reach = 1.15, near = 1.24, range = 3.0, edge_range = [0.0, 2.6], armor = false, draw = "l3", note = "Opens as a shield, glides far",
	borrow = {},
	stance = {hy = -0.12, hyaw = -34, cyaw = -40, cpit = 4, crol = 4, raz = -70, rr = 0.42, rh = 1.06, baz = -10, bel = -24, len = 0, laz = 20, lr = 0.44, lh = 1.40, lfx = 0.08, lfz = 0.26, lfy = 4, rfx = -0.11, rfz = -0.20, rfy = -60, look = 1.0},
	guard = {hy = -0.20, hyaw = -20, cyaw = -20, cpit = 10, crol = 0, raz = -16, rr = 0.42, rh = 1.20, baz = 2, bel = 10, len = 1, laz = 60, lr = 0.40, lh = 1.2, lfx = 0.12, lfz = 0.30, rfx = -0.14, rfz = -0.28, rfy = -45},
	sprint_pose = {hy = -0.10, hpit = 16, cpit = 34, cyaw = -10, hyaw = 0, raz = -126, rr = 0.44, rh = 0.98, baz = -168, bel = 6, len = 0, laz = 124, lr = 0.50, lh = 1.1},
	light = ["l1", "l2", "l3", "l4"], sprint_light = "l5", heavy = {neutral = "h1", early = "h2", late = "h3", sprint = "l5"}, string = ["h1", "h3", "h2"],
	moves = {
		# a fencer's thrust
		l1 = {dur = 0.64, cancel = 0.30, hits = [[0.11, 0.22, 50, 7, "light"]], go = [0.02, 0.20, 1.5], sfx = "swing1", keys = [
			[0.0, {raz = -70, rr = 0.32, rh = 1.14, baz = 0, bel = 2, len = 0, cyaw = -54, hyaw = -32, hy = -0.18, spin = 0}],
			[0.16, {raz = -2, rr = 0.72, rh = 1.24, cyaw = 26, hyaw = 14, hz = 0.22, hy = -0.26, lfz = 0.62, laz = 150, lr = 0.5, lh = 1.3}],
			[0.24, {rr = 0.68}],
			[0.36, {raz = -40, rr = 0.42, cyaw = -20, hyaw = -12, hz = 0.06}],
			[0.64, {rest = 1}]]},
		# across and back, wrist only
		l2 = {dur = 0.78, cancel = 0.43, hits = [[0.10, 0.19, 35, 5, "light"], [0.28, 0.38, 37, 5, "light"]], go = [0.02, 0.32, 1.6], sfx = "swing2", keys = [
			[0.0, {raz = -76, rr = 0.46, rh = 1.3, baz = -110, bel = 10, cyaw = -48, hyaw = -28, hy = -0.16, spin = 0}],
			[0.14, {raz = -4, rr = 0.60, rh = 1.24, baz = 0, bel = 2, cyaw = 10, hyaw = 4, hz = 0.12, lfz = 0.46}],
			[0.21, {raz = 38, rr = 0.46, baz = 100, bel = 14, cyaw = 46, hyaw = 26}],
			[0.33, {raz = -4, rr = 0.60, rh = 1.10, baz = 2, bel = 0, cyaw = -6, hyaw = -4, crol = 10, rfl = 0.08, rfz = 0.3}],
			[0.43, {raz = -56, baz = -100, bel = 12, cyaw = -46, hyaw = -26, rfl = 0}],
			[0.78, {rest = 1}]]},
		# opens it in their face
		l3 = {dur = 0.90, cancel = 0.54, reach = 0.9, near = 1.0, hits = [[0.16, 0.30, 66, 12, "heavy"]], go = [0.04, 0.26, 1.9], sfx = "swing_heavy", keys = [
			[0.0, {raz = -40, rr = 0.34, rh = 1.24, baz = 0, bel = 6, len = 0, cyaw = -30, hyaw = -18, hy = -0.26, cpit = 14, spin = 0}],
			[0.13, {len = 0.1, hy = -0.32}],
			[0.21, {raz = -6, rr = 0.62, rh = 1.28, len = 1, cyaw = 14, hyaw = 8, hz = 0.18, hy = -0.22, cpit = 10, lfz = 0.54, laz = 40, lr = 0.5, lh = 1.3}],
			[0.36, {len = 1}],
			[0.52, {len = 0, rr = 0.44, raz = -30, hz = 0.04}],
			[0.90, {rest = 1}]]},
		# twirls it open round the body, and shuts it on the last step
		l4 = {dur = 1.16, cancel = 0.78, hits = [[0.14, 0.26, 32, 5, "light"], [0.50, 0.63, 81, 13, "knock"]], go = [0.03, 0.56, 2.5], sfx = "swing2", keys = [
			[0.0, {spin = 0, raz = -70, rr = 0.50, rh = 1.3, baz = -100, bel = 6, len = 0.2, cyaw = -30, hyaw = -16, hy = -0.14}],
			[0.20, {spin = 160, raz = -20, rr = 0.60, baz = -20, bel = 0, len = 0.9, cyaw = 0, hyaw = 0, crol = 10, lfl = 0.10}],
			[0.40, {spin = 360, raz = -76, rr = 0.34, rh = 1.2, baz = 0, bel = 0, len = 0, cyaw = -58, hyaw = -34, crol = 0, lfl = 0, hy = -0.30}],
			[0.55, {raz = 0, rr = 0.74, rh = 1.22, cyaw = 30, hyaw = 16, hz = 0.28, hy = -0.34, lfz = 0.70, rfz = -0.46, laz = 160, lr = 0.5, lh = 1.3}],
			[0.70, {rr = 0.64, hz = 0.14}],
			[1.16, {rest = 1, spin = 360}]]},
		l5 = {dur = 0.94, cancel = 0.56, hits = [[0.14, 0.34, 69, 10, "light"]], go = [0.02, 0.34, 4.0], sfx = "swing1", keys = [
			[0.0, {raz = -66, rr = 0.34, rh = 1.2, baz = 0, bel = 0, len = 0.3, cyaw = -50, hyaw = -30, hy = -0.16, cpit = 20, spin = 0}],
			[0.17, {raz = 0, rr = 0.74, rh = 1.30, len = 0, air = 0.20, cyaw = 28, hyaw = 16, hz = 0.2, cpit = 30, hpit = 16, rfl = 0.36, rfz = -0.5, lfl = 0.16, lfz = 0.2, laz = 160, lr = 0.5, lh = 1.4}],
			[0.36, {air = 0, rfl = 0, lfl = 0, lfz = 0.64, rfz = -0.46, hpit = 4, hy = -0.36, cpit = 18}],
			[0.94, {rest = 1}]]},
		# a long wind-up behind the open umbrella: nobody sees when it closes
		h1 = {dur = 1.10, cancel = 0.71, hold = 0.26, hits = [[0.40, 0.53, 118, 20, "heavy"]], go = [0.27, 0.49, 3.2], sfx = "swing_heavy", keys = [
			[0.0, {raz = -20, rr = 0.42, rh = 1.24, baz = 0, bel = 8, len = 0.6, cyaw = -24, hyaw = -14, hy = -0.24, spin = 0}],
			[0.26, {raz = -60, rr = 0.30, rh = 1.18, bel = 2, len = 1, cyaw = -64, hyaw = -40, hy = -0.36, hz = -0.12, cpit = 14, lfl = 0.06}],
			[0.34, {len = 0.2}],
			[0.45, {raz = 0, rr = 0.76, rh = 1.24, bel = 0, len = 0, cyaw = 36, hyaw = 20, hz = 0.30, hy = -0.38, lfl = 0, lfz = 0.74, rfz = -0.52, laz = 160, lr = 0.52, lh = 1.3}],
			[0.60, {rr = 0.66}],
			[1.10, {rest = 1}]]},
		# hooks them up and opens on the way: carried off by the wind
		h2 = {dur = 0.86, cancel = 0.52, hold = 0.08, aerial = 4.4, rise = 0.23, hits = [[0.15, 0.32, 93, 16, "launch"]], go = [0.02, 0.30, 1.6], sfx = "swing_heavy", keys = [
			[0.0, {raz = -60, rr = 0.46, rh = 0.9, baz = -60, bel = -30, len = 0, cyaw = -40, hyaw = -24, hy = -0.38, cpit = 26, spin = 0}],
			[0.17, {raz = -4, rr = 0.62, rh = 1.14, baz = 0, bel = 20, cyaw = 8, hyaw = 4, hy = -0.10, cpit = 0}],
			[0.32, {raz = 0, rr = 0.44, rh = 1.86, bel = 80, len = 0.4, hy = 0.05, cpit = -14, cyaw = 10, lfl = 0.12, rfl = 0.3, rfz = -0.3}],
			[0.50, {len = 1, bel = 84, rh = 1.92}],
			[0.86, {raz = -18, rr = 0.34, bel = 84, baz = 0, cyaw = 0, hyaw = 0}]]},
		# three thrusts through a flicker of black silk
		h3 = {dur = 1.36, cancel = 0.96, hold = 0.54, hits = [[0.09, 0.17, 24, 4, "light"], [0.24, 0.32, 27, 4, "light"], [0.66, 0.80, 103, 19, "knock"]], go = [0.02, 0.74, 3.8], sfx = "swing2", keys = [
			[0.0, {spin = 0, raz = -60, rr = 0.34, rh = 1.3, baz = 0, bel = 0, len = 0, cyaw = -44, hyaw = -26, hy = -0.20}],
			[0.13, {raz = 0, rr = 0.70, cyaw = 22, hyaw = 12, hz = 0.16, lfz = 0.5}],
			[0.20, {raz = -44, rr = 0.38, rh = 1.1, cyaw = -30, len = 0.4}],
			[0.28, {raz = 0, rr = 0.70, rh = 1.08, cyaw = 24, len = 0, hz = 0.2, rfz = 0.2}],
			[0.52, {spin = 300, raz = -60, rr = 0.34, rh = 1.2, len = 1, cyaw = -50, hyaw = -30, hy = -0.36, hz = -0.06}],
			[0.72, {spin = 360, raz = 0, rr = 0.76, rh = 1.22, len = 0, cyaw = 34, hyaw = 18, hz = 0.30, hy = -0.34, lfz = 0.72, rfz = -0.5}],
			[0.90, {rr = 0.62, hz = 0.14}],
			[1.36, {rest = 1, spin = 360}]]},
		# rises under it, folds it, falls as a spear
		azure = {dur = 1.40, cancel = 1.00, type = "azure", hits = [[0.62, 0.80, 143, 27, "heavy"]], go = [0.48, 0.74, 5.8], sfx = "swing_heavy", glint = 0.05, track = 0.58, quake = 0.12, keys = [
			[0.0, {raz = -20, rr = 0.36, rh = 1.6, baz = 0, bel = 70, len = 0.4, cyaw = 0, hyaw = 0, hy = -0.34, spin = 0}],
			[0.26, {air = 0.95, rh = 1.92, bel = 84, len = 1, hy = 0.04, lfl = 0.12, rfl = 0.32, rfz = -0.3}],
			[0.50, {air = 1.1, raz = -50, rr = 0.36, rh = 1.5, bel = 10, len = 0.2, cyaw = -50, hyaw = -28, cpit = 20}],
			[0.70, {air = 0.10, raz = 0, rr = 0.74, rh = 1.24, bel = -12, len = 0, cyaw = 32, hyaw = 18, hy = -0.36, hz = 0.26, cpit = 30, lfl = 0, rfl = 0.1, lfz = 0.70, rfz = -0.50, laz = 160, lr = 0.5, lh = 1.5}],
			[0.80, {air = 0, rfl = 0}],
			[1.40, {rest = 1}]]},
		edge = {dur = 0.66, cancel = 0.36, aerial = 4.4, double = 0.03, hits = [], go = [0.02, 0.42, -3.2], sfx = "swing2", keys = [
			[0.0, {raz = -30, rr = 0.40, rh = 1.3, baz = 0, bel = 30, len = 0.5, cyaw = 0, hyaw = 0, hy = -0.30, cpit = 16, spin = 0}],
			[0.20, {rh = 1.7, bel = 70, len = 1, hy = 0.0, lfl = 0.16, rfl = 0.34, cpit = -6}],
			[0.40, {raz = -18, rr = 0.34, rh = 1.92, bel = 84, rfz = -0.36, laz = 82, lr = 0.56, lh = 1.42}],
			[0.66, {}]]},
		a1 = {dur = 0.62, cancel = 0.36, aerial = 2.4, hits = [[0.10, 0.24, 66, 10, "light"]], go = [0.0, 0.24, 1.8], sfx = "swing1", keys = [
			[0.0, {raz = -60, rr = 0.36, rh = 1.4, baz = 0, bel = -6, len = 0, cyaw = -46, hyaw = -26, lfl = 0.2, rfl = 0.36, spin = 0}],
			[0.16, {raz = 0, rr = 0.72, rh = 1.24, bel = -22, cyaw = 26, hyaw = 14, cpit = 24}],
			[0.28, {rr = 0.6}],
			[0.62, {rest = 1}]]},
		# folds the wing and drops on the point
		a2 = {dur = 1.12, cancel = 0.78, aerial = 1.6, plunge = 0.20, hits = [[0.22, 0.46, 116, 19, "knock"]], go = [0.0, 0.32, 3.0], sfx = "swing_heavy", quake = 0.22, keys = [
			[0.0, {raz = -20, rr = 0.36, rh = 1.8, baz = 0, bel = 70, len = 0.6, cyaw = 0, hyaw = 0, lfl = 0.3, rfl = 0.4, spin = 0}],
			[0.18, {raz = -20, rr = 0.40, rh = 1.7, bel = -30, len = 0, cpit = 30, hpit = 16, rfz = -0.4, lfz = -0.1}],
			[0.32, {raz = -2, rr = 0.62, rh = 1.20, bel = -40, cpit = 40, hpit = 6, hy = -0.42, lfl = 0, rfl = 0, lfz = 0.52, rfz = -0.44}],
			[0.76, {hy = -0.44}],
			[1.12, {rest = 1}]]}}}

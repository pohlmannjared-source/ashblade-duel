class_name Masters
## The second three fighters. Same format as moves.gd, which explains every key.

## Hei Yan: bare hands and bronze. Short steps, whole-body turns, elbows, shoulders and palms, and the best grab in the game.
## Blows that land heat the gauntlets. At full heat the next heavy attack is "burst".
const EMBER := {
	name = "HEI YAN", full = "Hei Yan, the Ember Fist", title = "The Ember Fist", model = "ember", weapon = "", fists = true, nimble = false, voice = 0.86, tint = Color(1.0, 0.48, 0.14), trail = Color(1.0, 0.50, 0.18),
	hp = 1040.0, qi = 110.0, run = 4.7, walk = 2.9, sprint = 6.7, blade = [0.0, 0.62], reach = 0.55, near = 0.86, range = 2.3, edge_range = [3.0, 6.0], gap = 0.09, radius = 0.40, armor = true, cost_azure = 25.0, cost_crimson = 40.0, power = "heat",
	stance = {hy = -0.17, hyaw = -30, cyaw = -32, cpit = 8, raz = -38, rr = 0.36, rh = 1.12, baz = 10, laz = 6, lr = 0.52, lh = 1.34, lbaz = -8, lbel = 42, lfx = 0.18, lfz = 0.27, lfy = 6, rfx = -0.20, rfz = -0.27, rfy = -50, look = 0.9},
	guard = {hy = -0.22, hyaw = -8, cyaw = -6, cpit = 12, raz = -8, rr = 0.36, rh = 1.42, baz = 0, laz = 10, lr = 0.42, lh = 1.36, lbaz = 0, lbel = 20, lfx = 0.18, lfz = 0.27, rfx = -0.20, rfz = -0.24, rfy = -40},
	sprint_pose = {hy = -0.15, hpit = 16, cpit = 32, cyaw = 0, hyaw = 0, raz = -70, rr = 0.36, rh = 1.05, laz = 70, lr = 0.38, lh = 1.05, lbel = 0},
	style = "Gauntlets.  Grabs and pressure", rate = [0.8, 0.8, 0.2],
	show = {keys = [ # stamps the ground, elbow, a full turn, fist into palm
		[0.0, {rfl = 0.55, rfz = 0.30, hy = -0.02, cpit = -12, raz = -80, rr = 0.55, rh = 1.55, laz = 80, lr = 0.55, lh = 1.55, cyaw = -20, look = 0}],
		[0.22, {rfl = 0, rfz = 0.35, lfz = -0.35, hy = -0.44, cpit = 26, raz = 24, rr = 0.26, rh = 1.40, elb = 1, cyaw = 74, hyaw = 40, laz = 70, lr = 0.30, lh = 1.2}],
		[0.44, {hy = -0.42}],
		[0.72, {spin = 360, elb = 0, raz = -4, rr = 0.66, rh = 1.30, baz = 80, cyaw = 26, hyaw = 10, hy = -0.34, cpit = 10, lfz = 0.45, rfz = -0.38, laz = 80, lr = 0.40, lh = 1.1, look = 0.6}],
		[1.0, {hy = -0.30}],
		[1.6, {raz = 3, rr = 0.42, rh = 1.26, baz = 70, laz = 16, lr = 0.46, lh = 1.27, lbaz = 0, lbel = 0, cyaw = 0, hyaw = -10, hy = -0.10, cpit = 0, lfz = 0.18, rfz = -0.18, look = 0.9}]]},
	lock = {keys = [
		[0.0, {raz = -60, rr = 0.32, rh = 1.05, cyaw = -60, hyaw = -36, hy = -0.32, cpit = 12, laz = 6, lr = 0.55, lh = 1.4}],
		[0.14, {lfl = 0.16, lfz = 0.4, cyaw = -74}],
		[0.30, {raz = -2, rr = 0.76, rh = 1.36, baz = 85, cyaw = 52, hyaw = 30, hy = -0.36, hz = 0.12, lfl = 0, lfz = 0.62, laz = 70, lr = 0.32, lh = 1.1}],
		[0.58, {rr = 0.75}],
		[1.0, {rest = 1}]]},
	light = ["l1", "l2", "l3", "l4"], sprint_light = "l5", heavy = {neutral = "h1", early = "h2", late = "h3", sprint = "h2"},
	moves = {
		# straight punch off the back foot
		l1 = {dur = 0.68, cancel = 0.30, hits = [[0.12, 0.23, 36, 10, "light"]], go = [0.02, 0.20, 1.6], sfx = "swing1", keys = [
			[0.0, {raz = -62, rr = 0.32, rh = 1.10, cyaw = -56, hyaw = -36, hy = -0.24, laz = 6, lr = 0.52, lh = 1.36, spin = 0}],
			[0.07, {lfl = 0.12, lfz = 0.44, cyaw = -62}],
			[0.16, {raz = -3, rr = 0.76, rh = 1.33, baz = 80, cyaw = 50, hyaw = 30, hz = 0.18, hy = -0.32, lfz = 0.64, lfl = 0, laz = 74, lr = 0.32, lh = 1.12, cpit = 12, rfz = -0.36, rfy = -20}],
			[0.24, {raz = 6, rr = 0.68}],
			[0.68, {rest = 1}]]},
		# steps through and drives the other palm up under the chin
		l2 = {dur = 0.72, cancel = 0.34, hits = [[0.13, 0.26, 38, 10, "light", "l"]], go = [0.02, 0.24, 1.4], sfx = "swing2", keys = [
			[0.0, {laz = 60, lr = 0.36, lh = 0.88, lbel = 60, cyaw = 52, hyaw = 28, hy = -0.36, raz = 0, rr = 0.62, rh = 1.3, baz = 70, spin = 0}],
			[0.08, {rfl = 0.14, rfz = 0.15, hy = -0.40, cpit = 18}],
			[0.19, {laz = 2, lr = 0.68, lh = 1.52, lbel = 82, lbaz = 10, cyaw = -50, hyaw = -28, rfz = 0.55, rfl = 0, lfz = -0.32, hz = 0.18, hy = -0.14, cpit = -10, raz = -74, rr = 0.34, rh = 1.05}],
			[0.27, {lh = 1.62, lr = 0.60}],
			[0.72, {rest = 1}]]},
		# folds the arm and falls in behind the point of the elbow, foot stamping
		l3 = {dur = 0.84, cancel = 0.42, hits = [[0.16, 0.30, 45, 13, "light"]], go = [0.04, 0.26, 1.8], sfx = "swing1", quake = 0.12, near = 0.70, keys = [
			[0.0, {raz = -80, rr = 0.42, rh = 1.2, cyaw = -60, hyaw = -34, hy = -0.20, laz = 20, lr = 0.5, lh = 1.3, spin = 0, elb = 0}],
			[0.09, {rfl = 0.24, rfz = 0.2, hy = -0.10, elb = 0.5}],
			[0.21, {raz = 34, rr = 0.25, rh = 1.38, elb = 1, baz = 80, cyaw = 82, hyaw = 52, rfl = 0, rfz = 0.62, rfy = 0, lfz = -0.38, hz = 0.24, hy = -0.36, cpit = 14, laz = 30, lr = 0.28, lh = 1.30, lbel = 10}],
			[0.32, {hy = -0.38}],
			[0.84, {rest = 1}]]},
		# spins off the elbow, shoulder first, then both palms
		l4 = {dur = 1.22, cancel = 0.80, armor = true, hits = [[0.16, 0.28, 23, 8, "light", "body"], [0.46, 0.60, 64, 20, "knock", "b"]], go = [0.06, 0.54, 2.4], sfx = "swing_heavy", quake = 0.22, near = 0.72, keys = [
			[0.0, {raz = 30, rr = 0.30, rh = 1.2, cyaw = 60, hyaw = 34, hy = -0.32, laz = 40, lr = 0.34, lh = 1.1, spin = 0, elb = 0}],
			[0.12, {spin = 100, lfl = 0.16, lfz = 0.2, hy = -0.20, crol = 10}],
			[0.24, {spin = 262, cyaw = 10, hyaw = 6, lfl = 0, lfz = 0.40, hy = -0.36, cpit = 12, crol = -14, raz = -20, rr = 0.30, rh = 1.0, laz = 24, lh = 1.0}],
			[0.38, {spin = 360, raz = -34, rr = 0.30, rh = 1.14, both = 1, baz = 40, bel = 60, cyaw = 0, hyaw = 0, crol = 0, hy = -0.42, hz = -0.08, rfl = 0.14, rfz = 0.1}],
			[0.50, {raz = -9, rr = 0.72, rh = 1.28, baz = 30, bel = 84, both = 1, hz = 0.26, hy = -0.30, cpit = 16, rfl = 0, rfz = 0.60, lfz = -0.42}],
			[0.68, {rr = 0.70}],
			[1.22, {rest = 1}]]},
		# from a sprint: flying knee
		l5 = {dur = 0.86, cancel = 0.50, hits = [[0.10, 0.34, 47, 13, "light", "rf"]], go = [0.02, 0.32, 3.4], sfx = "swing1", near = 0.72, keys = [
			[0.0, {hy = -0.14, cpit = 14, raz = -50, laz = 40, lr = 0.5, spin = 0}],
			[0.14, {air = 0.34, rfl = 0.62, rfz = 0.34, rfx = -0.05, lfl = 0.12, lfz = -0.35, hz = 0.14, hpit = -14, cpit = -4, hyaw = 20, cyaw = 6, laz = 16, lr = 0.55, lh = 1.5}],
			[0.30, {air = 0.30, rfl = 0.70, rfz = 0.36}],
			[0.46, {air = 0, rfl = 0, rfz = 0.50, lfl = 0, lfz = -0.36, hy = -0.36, cpit = 22, hpit = 6, raz = -20, rr = 0.45}],
			[0.86, {rest = 1}]]},
		# cannon punch: a long breath, then everything behind one fist
		h1 = {dur = 1.30, cancel = 0.86, hold = 0.32, armor = true, hits = [[0.44, 0.58, 102, 30, "knock"]], go = [0.32, 0.54, 3.0], sfx = "swing_heavy", quake = 0.32, keys = [
			[0.0, {raz = -50, rr = 0.36, rh = 1.2, cyaw = -44, hyaw = -30, hy = -0.20, laz = 4, lr = 0.56, lh = 1.40, spin = 0}],
			[0.30, {raz = -104, rr = 0.40, rh = 1.05, cyaw = -98, hyaw = -62, hy = -0.46, hz = -0.18, cpit = 14, crol = 10, lfz = 0.36, rfz = -0.44, laz = -14, lr = 0.62, lh = 1.42, baz = 0}],
			[0.40, {lfl = 0.20, lfz = 0.5, hy = -0.40, cyaw = -90}],
			[0.50, {raz = 0, rr = 0.78, rh = 1.26, baz = 100, cyaw = 64, hyaw = 38, hz = 0.28, hy = -0.42, lfl = 0, lfz = 0.74, rfz = -0.44, cpit = 18, crol = -6, laz = 104, lr = 0.40, lh = 1.05, lbel = 20}],
			[0.66, {rr = 0.76, hy = -0.44}],
			[0.94, {raz = 20, rr = 0.50, cyaw = 30, hyaw = 14, hz = 0.1, hy = -0.28}],
			[1.30, {rest = 1}]]},
		# knee, then a rising uppercut that leaves the ground
		h2 = {dur = 1.12, cancel = 0.70, hold = 0.10, hits = [[0.18, 0.30, 28, 9, "light", "rf"], [0.40, 0.54, 64, 18, "launch"]], go = [0.06, 0.46, 2.3], sfx = "swing_heavy", near = 0.72, keys = [
			[0.0, {raz = -60, rr = 0.36, rh = 1.0, cyaw = -44, hyaw = -26, hy = -0.32, cpit = 20, laz = 10, lr = 0.62, lh = 1.45, lbel = 0, spin = 0}],
			[0.10, {hy = -0.38}],
			[0.23, {rfl = 0.66, rfz = 0.40, rfx = -0.04, hy = 0.0, hyaw = 20, cpit = -8, hpit = -10, hz = 0.12, laz = 14, lr = 0.36, lh = 1.10}],
			[0.35, {rfl = 0, rfz = 0.46, hy = -0.44, cpit = 24, hpit = 6, raz = -44, rr = 0.36, rh = 0.72, baz = -60, cyaw = -30}],
			[0.46, {raz = -2, rr = 0.58, rh = 1.55, baz = -90, cyaw = 44, hyaw = 26, hy = -0.04, cpit = -12, hpit = 0, hz = 0.18, laz = 80, lr = 0.34, lh = 0.95}],
			[0.58, {rh = 2.02, rr = 0.36, air = 0.30, lfl = 0.24, rfl = 0.10, cpit = -24, spin = 60}],
			[0.80, {air = 0, spin = 360, hy = -0.36, cpit = 18, lfl = 0, rfl = 0, rh = 1.2, rr = 0.46, raz = -30, baz = 0, cyaw = -20, hyaw = -12}],
			[1.12, {rest = 1}]]},
		# spinning back elbow, elbow, hammer
		h3 = {dur = 1.40, cancel = 0.96, hold = 0.06, armor = true, hits = [[0.16, 0.30, 27, 8, "light", "l"], [0.36, 0.50, 28, 9, "light"], [0.70, 0.86, 76, 22, "knock"]], go = [0.06, 0.78, 3.0], sfx = "swing_heavy", quake = 0.3, near = 0.72, keys = [
			[0.0, {spin = 0, cyaw = 50, hyaw = 28, hy = -0.28, raz = 10, rr = 0.36, rh = 1.2, laz = 30, lr = 0.32, lh = 1.3, elb = 0, lelb = 0}],
			[0.10, {spin = -120, lfl = 0.12, lelb = 0.6, laz = -20, lr = 0.24, lh = 1.40}],
			[0.24, {spin = -350, lelb = 1, laz = -34, lr = 0.25, lh = 1.42, lbaz = -80, cyaw = -78, hyaw = -44, lfl = 0, lfz = 0.52, rfz = -0.36, hz = 0.2, hy = -0.32, raz = -80, rr = 0.4}],
			[0.42, {spin = -360, lelb = 0, laz = 60, lr = 0.36, lh = 1.2, raz = 34, rr = 0.25, rh = 1.40, baz = 80, elb = 1, cyaw = 80, hyaw = 50, rfl = 0, rfz = 0.58, lfz = -0.34, hz = 0.24, hy = -0.32}],
			[0.60, {elb = 0, raz = -20, rr = 0.34, rh = 1.98, baz = 0, cyaw = -20, hyaw = -10, cpit = -22, hy = 0.0, air = 0.34, lfl = 0.36, rfl = 0.24, lfz = 0.1, rfz = 0.0, hz = 0.05}],
			[0.76, {air = 0, raz = 0, rr = 0.70, rh = 0.98, cyaw = 20, cpit = 40, hpit = 12, hy = -0.44, lfl = 0, rfl = 0, lfz = 0.62, rfz = -0.40, hz = 0.2}],
			[0.88, {rh = 0.72, hy = -0.50}],
			[1.40, {rest = 1}]]},
		# full heat: everything stored goes out through one open hand
		burst = {dur = 1.46, cancel = 1.04, armor = true, reach = 1.4, hits = [[0.44, 0.60, 175, 46, "knock", "b"]], boom = 0.46, go = [0.26, 0.52, 4.2], sfx = "swing_heavy", quake = 0.6, track = 0.42, keys = [
			[0.0, {raz = -50, rr = 0.36, rh = 1.1, both = 1, cyaw = -20, hyaw = -10, hy = -0.26, spin = 0, elb = 0, lelb = 0}],
			[0.20, {raz = -76, rr = 0.34, rh = 0.96, bel = 50, both = 1, cyaw = -30, hyaw = -20, hy = -0.50, hz = -0.16, cpit = 24, rfl = 0.0}],
			[0.36, {hy = -0.40, lfl = 0.22, lfz = 0.4, hz = 0}],
			[0.47, {raz = -7, rr = 0.75, rh = 1.24, baz = 40, bel = 88, both = 1, cyaw = 0, hyaw = 0, hz = 0.30, hy = -0.44, lfl = 0, lfz = 0.72, rfz = -0.46, cpit = 14}],
			[0.80, {rr = 0.74, hy = -0.46}],
			[1.10, {raz = -40, rr = 0.50, both = 1, bel = 30, hz = 0.05, hy = -0.26}],
			[1.46, {rest = 1}]]},
		azure = {dur = 1.38, cancel = 1.0, type = "azure", armor = true, hits = [[0.60, 0.80, 113, 30, "heavy"]], go = [0.44, 0.72, 5.8], sfx = "swing_heavy", glint = 0.06, track = 0.54, quake = 0.3, near = 0.70, keys = [
			[0.0, {raz = -40, rr = 0.36, rh = 1.1, cyaw = -40, hyaw = -24, hy = -0.26, spin = 0, elb = 0}],
			[0.30, {raz = -70, rr = 0.34, rh = 1.0, laz = -10, lr = 0.50, lh = 1.10, cyaw = -84, hyaw = -56, hy = -0.52, hz = -0.14, cpit = 26, lfz = 0.4, rfz = -0.42}],
			[0.44, {hy = -0.54}],
			[0.54, {rfl = 0.22, rfz = 0.3, hy = -0.30, hz = 0.12, elb = 0.6}],
			[0.66, {raz = 34, rr = 0.25, rh = 1.34, baz = 80, elb = 1, cyaw = 88, hyaw = 58, rfl = 0, rfz = 0.72, rfy = 0, lfz = -0.44, hz = 0.30, hy = -0.46, cpit = 16, laz = 100, lr = 0.50, lh = 1.2}],
			[0.86, {hy = -0.48}],
			[1.38, {rest = 1}]]},
		crimson = {dur = 1.84, cancel = 1.38, type = "crimson", armor = true, hits = [[0.82, 0.94, 146, 44, "knock", "b"]], area = [0.88, 2.4, 110, 28], go = [0.42, 0.84, 4.8], sfx = "swing_heavy", glint = 0.06, track = 0.68, quake = 0.9, keys = [
			[0.0, {hy = -0.24, cpit = 12, raz = -40, rr = 0.4, rh = 1.2, both = 1, spin = 0, elb = 0}],
			[0.34, {hy = -0.56, cpit = 30, hpit = 6, raz = -90, rr = 0.44, rh = 0.72, both = 1, cyaw = 0, hyaw = 0, lfz = 0.24, rfz = -0.24}],
			[0.44, {hy = -0.58}],
			[0.60, {air = 1.05, flip = 0, hy = 0.05, lfl = 0.5, rfl = 0.5, lfz = 0.1, rfz = -0.2, raz = -14, rr = 0.30, rh = 2.0, both = 1, cpit = -26, hpit = -8}],
			[0.76, {air = 0.98, flip = 0, rh = 2.02, cpit = -32}],
			[0.88, {air = 0, raz = -6, rr = 0.62, rh = 0.72, both = 1, cpit = 48, hpit = 16, hy = -0.46, lfl = 0, rfl = 0, lfz = 0.48, rfz = -0.40, lfx = 0.24, rfx = -0.24}],
			[1.0, {rh = 0.40, hy = -0.58, cpit = 56}],
			[1.36, {hy = -0.52, cpit = 46, rh = 0.55, both = 1}],
			[1.84, {rest = 1}]]},
		# shoulder charge that shrugs off light blows
		edge = {dur = 1.06, cancel = 0.70, armor = true, hits = [[0.24, 0.50, 50, 24, "heavy", "body"]], go = [0.18, 0.46, 5.0], track = 0.24, reach = 0.4, sfx = "swing_heavy", quake = 0.24, near = 0.64, keys = [
			[0.0, {hy = -0.28, cyaw = -40, hyaw = -24, raz = -60, rr = 0.36, rh = 1.0, laz = 30, lr = 0.36, lh = 1.0, spin = 0, elb = 0}],
			[0.16, {hy = -0.44, hz = -0.14, cyaw = -60, hyaw = -40, cpit = 20, rfz = -0.44}],
			[0.28, {cyaw = -96, hyaw = -76, hy = -0.34, hz = 0.22, crol = 0, cpit = 10, laz = -20, lr = 0.24, lh = 1.0, raz = -120, rr = 0.46, rh = 1.0, lfl = 0.08, lfz = 0.62, rfz = -0.52}],
			[0.46, {lfl = 0, lfz = 0.66, hy = -0.40, crol = 6}],
			[0.60, {hy = -0.42}],
			[1.06, {rest = 1}]]},
		a1 = {dur = 0.76, cancel = 0.44, aerial = 2.0, hits = [[0.10, 0.22, 27, 8, "light", "lf"], [0.26, 0.40, 32, 9, "light", "rf"]], go = [0.0, 0.36, 2.0], sfx = "swing1", near = 0.8, keys = [
			[0.0, {lfl = 0.40, rfl = 0.45, cpit = 4, spin = 0, raz = -50, laz = 50, lr = 0.5}],
			[0.15, {lfl = 0.66, lfz = 0.52, lfx = 0.05, hpit = -14, cpit = -10, rfl = 0.3, rfz = -0.3, hyaw = -16}],
			[0.32, {rfl = 0.74, rfz = 0.84, rfx = -0.05, lfl = 0.24, lfz = -0.1, hyaw = 22, cyaw = -10, cpit = -20, hpit = -18}],
			[0.52, {rfl = 0.2, rfz = 0.3, lfl = 0.1, hpit = 0, cpit = 6}],
			[0.76, {rest = 1}]]},
		a2 = {dur = 1.16, cancel = 0.78, aerial = 2.6, plunge = 0.24, hits = [[0.26, 0.52, 91, 24, "knock"]], go = [0.0, 0.40, 2.2], sfx = "swing_heavy", quake = 0.5, keys = [
			[0.0, {raz = -30, rr = 0.40, rh = 1.7, cyaw = -30, lfl = 0.45, rfl = 0.4, spin = 0}],
			[0.22, {raz = -60, rr = 0.36, rh = 1.92, cyaw = -54, hyaw = -26, cpit = -24, laz = 6, lr = 0.6, lh = 1.4, lfl = 0.55, rfl = 0.6, rfz = -0.4}],
			[0.37, {raz = 0, rr = 0.72, rh = 0.92, baz = 90, cyaw = 40, hyaw = 20, cpit = 42, hpit = 14, hy = -0.42, lfl = 0, rfl = 0, lfz = 0.52, rfz = -0.40, laz = 90, lr = 0.5}],
			[0.48, {rh = 0.42, hy = -0.56, cpit = 50}],
			[0.76, {hy = -0.50, cpit = 40}],
			[1.16, {rest = 1}]]},
		surge = {dur = 0.86, cancel = 0.66, armor = true, hits = [], surge = 0.36, sfx = "swing_heavy", quake = 0.6, keys = [
			[0.0, {hy = -0.24, cpit = 14}],
			[0.20, {raz = -16, rr = 0.32, rh = 1.42, both = 1, hy = -0.10, rfl = 0.4, rfz = 0.1, cyaw = 0, hyaw = 0, cpit = 20}],
			[0.35, {raz = -84, rr = 0.62, rh = 1.30, both = 1, rfl = 0, rfz = -0.26, hy = -0.48, cpit = -14}],
			[0.56, {hy = -0.40, cpit = -20}],
			[0.86, {rest = 1}]]},
		# quicker and longer than anyone else's
		grab = {dur = 0.88, cancel = 0.82, grab = [0.22, 0.36, 1.95], hits = [], go = [0.05, 0.30, 2.0], track = 0.22, sfx = "swing2", near = 0.70, keys = [
			[0.0, {raz = -50, rr = 0.42, rh = 1.2, both = 1, cyaw = 0, hyaw = 0, hy = -0.26, cpit = 14, spin = 0, elb = 0}],
			[0.12, {raz = -64, rr = 0.56, rh = 1.35, both = 1, hy = -0.34, lfl = 0.14, lfz = 0.4}],
			[0.25, {raz = -12, rr = 0.74, rh = 1.40, both = 1, hy = -0.28, hz = 0.24, cpit = 22, lfl = 0, lfz = 0.68, rfz = -0.42}],
			[0.38, {raz = 16, rr = 0.40, rh = 1.15, both = 1, cpit = 28, hy = -0.36}],
			[0.88, {rest = 1}]]},
		# left alone: a headbutt and a shove. Pressing light or heavy in time turns it into one of the two below
		throw = {dur = 1.20, cancel = 1.05, exec = [[0.18, 22, "light"], [0.72, 62, "knock"]], follow = [0.10, 0.62], carry = 0.86, hits = [], sfx = "swing_heavy", keys = [
			[0.0, {raz = -10, rr = 0.62, rh = 1.40, both = 1, cyaw = 0, hyaw = 0, hy = -0.22, cpit = -14, hz = -0.05, lfz = 0.4, rfz = -0.36}],
			[0.17, {rr = 0.46, both = 1, cpit = 40, hz = 0.16, look = 0.2}],
			[0.32, {cpit = 4, hz = 0, look = 0.9}],
			[0.58, {raz = -30, rr = 0.36, rh = 1.2, both = 1, hy = -0.40, cpit = 14, hz = -0.12, bel = 70}],
			[0.72, {raz = -9, rr = 0.75, rh = 1.30, bel = 85, both = 1, hz = 0.24, hy = -0.32, lfz = 0.64}],
			[1.20, {rest = 1}]]},
		throw_l = {dur = 1.36, cancel = 1.20, exec = [[0.14, 22, "light"], [0.30, 22, "light"], [0.46, 24, "light"], [0.80, 74, "knock"]], carry = 0.84, hits = [], sfx = "swing_heavy", quake = 0.3, keys = [
			[0.0, {laz = 10, lr = 0.60, lh = 1.40, raz = -70, rr = 0.40, rh = 1.3, cyaw = -50, hyaw = -24, hy = -0.24, elb = 0, lelb = 0}],
			[0.14, {raz = 34, rr = 0.25, rh = 1.42, elb = 1, cyaw = 70, hyaw = 34, hz = 0.10, crol = -8}],
			[0.30, {elb = 0, raz = -60, rr = 0.40, laz = -34, lr = 0.25, lh = 1.40, lelb = 1, cyaw = -70, hyaw = -34, crol = 8}],
			[0.46, {lelb = 0, laz = 40, lr = 0.4, raz = 34, rr = 0.25, rh = 1.30, elb = 1, cyaw = 74, hyaw = 38, crol = -8}],
			[0.64, {elb = 0.3, spin = -180, raz = -40, rr = 0.36, rh = 1.2, cyaw = -30, hyaw = -20, hy = -0.44, crol = 0, rfl = 0.16}],
			[0.80, {spin = -360, elb = 1, raz = 34, rr = 0.25, rh = 1.42, cyaw = 86, hyaw = 54, rfl = 0, rfz = 0.62, lfz = -0.36, hz = 0.26, hy = -0.34}],
			[0.96, {hy = -0.38}],
			[1.36, {rest = 1}]]},
		throw_h = {dur = 1.56, cancel = 1.40, exec = [[0.12, 20, "light"], [0.86, 122, "knock"]], carry = 0.92, lift = [[0.0, 0.0], [0.24, 0.0], [0.52, 1.15], [0.70, 1.20], [0.86, 0.0]], quake = 0.6, hits = [], sfx = "swing_heavy", keys = [
			[0.0, {raz = -10, rr = 0.56, rh = 1.2, both = 1, cyaw = 0, hyaw = 0, hy = -0.34, cpit = 22, lfz = 0.36, rfz = -0.30}],
			[0.22, {rh = 0.86, both = 1, hy = -0.52, cpit = 34}],
			[0.50, {rh = 2.02, rr = 0.40, both = 1, hy = 0.0, cpit = -22, lfz = 0.2, rfz = -0.2}],
			[0.70, {rh = 2.08, rr = 0.30, both = 1, cpit = -30, air = 0.20, lfl = 0.2, rfl = 0.2}],
			[0.86, {air = 0, rh = 0.52, rr = 0.68, both = 1, cpit = 52, hpit = 14, hy = -0.54, lfl = 0, rfl = 0, lfz = 0.52, rfz = -0.40}],
			[1.10, {rh = 0.46, both = 1, hy = -0.56}],
			[1.56, {rest = 1}]]},
		execute = {dur = 2.30, cancel = 2.25, exec = [[0.42, 80, "light"], [0.72, 80, "light"], [1.02, 80, "launch"], [1.62, 260, "knock"]], hits = [], sfx = "swing_heavy", quake = 1.0, keys = [
			[0.0, {raz = -60, rr = 0.34, rh = 1.1, cyaw = -60, hyaw = -36, hy = -0.28, elb = 0, lelb = 0}],
			[0.32, {raz = -80, cyaw = -78, hy = -0.36}],
			[0.42, {raz = -2, rr = 0.76, rh = 1.15, baz = 80, cyaw = 50, hyaw = 28, lfz = 0.5}],
			[0.58, {laz = 60, lr = 0.36, lh = 1.0, raz = -20, rr = 0.5}],
			[0.72, {laz = 2, lr = 0.72, lh = 1.40, lbel = 80, cyaw = -48, hyaw = -26, raz = -60, rr = 0.36}],
			[0.90, {hy = -0.46, raz = -40, rh = 0.75, rr = 0.36}],
			[1.02, {raz = 0, rr = 0.52, rh = 1.70, baz = -90, cyaw = 40, hyaw = 24, hy = -0.04, cpit = -14}],
			[1.40, {raz = -90, rr = 0.36, rh = 1.05, baz = 0, cyaw = -92, hyaw = -58, hy = -0.50, hz = -0.14, cpit = 14, laz = 0, lr = 0.6, lh = 1.3}],
			[1.62, {raz = 0, rr = 0.78, rh = 1.24, baz = 90, bel = 80, cyaw = 66, hyaw = 40, hz = 0.28, hy = -0.42, lfz = 0.70, rfz = -0.44, laz = 100, lr = 0.4}],
			[2.30, {}]]},
	}}

## Bai He: a spear carried like a walking stick. Falls into every blow and out of the way of high ones.
## "edge" is a drink: slow and wide open, then the next blows hit harder.
const IMMORTAL := {
	name = "BAI HE", full = "Bai He, the Drunken Immortal", title = "The Drunken Immortal", model = "immortal", weapon = "spear", prop = "flask", nimble = true, voice = 0.92, tint = Color(0.50, 1.0, 0.45), trail = Color(0.72, 0.95, 0.72), loose = 0.78, gait = "drunk",
	hp = 1010.0, qi = 100.0, run = 4.6, walk = 2.8, sprint = 6.6, blade = [0.30, 1.50], near = 1.42, range = 3.4, edge_range = [3.8, 99.0], gap = -0.36, radius = 0.36, armor = false, cost_azure = 25.0, cost_crimson = 40.0, power = "drink",
	stance = {hy = -0.12, hyaw = -40, cyaw = -50, cpit = 4, raz = -98, rr = 0.36, rh = 1.02, baz = 14, bel = 10, l2h = 1, laz = 30, lr = 0.44, lh = 1.15, lfx = 0.13, lfz = 0.27, lfy = 10, rfx = -0.16, rfz = -0.27, rfy = -60, look = 0.9},
	guard = {hy = -0.17, hyaw = -20, cyaw = -20, cpit = 4, raz = -46, rr = 0.42, rh = 1.05, baz = 78, bel = 30, l2h = 1, lfx = 0.14, lfz = 0.28, rfx = -0.16, rfz = -0.26, rfy = -50},
	sprint_pose = {hy = -0.12, hpit = 12, cpit = 28, cyaw = -20, hyaw = -6, l2h = 0, raz = -100, rr = 0.42, rh = 0.98, baz = -172, bel = 14, laz = 80, lr = 0.50, lh = 1.10},
	style = "Spear and gourd.  Sways low", rate = [0.6, 0.6, 1.0],
	show = {prop = [0.95, 9.0], keys = [ # tumbles in, spins the spear, leans back for a drink
		[0.0, {spin = -200, flip = -300, air = 0.5, l2h = 0, raz = -80, rr = 0.55, rh = 1.3, baz = -90, bel = 0, laz = 80, lr = 0.5, lh = 1.3, lfl = 0.4, rfl = 0.4, cyaw = 0, hyaw = 0, look = 0}],
		[0.34, {spin = -20, flip = 0, air = 0, lfl = 0, rfl = 0, hy = -0.44, cpit = 24, lfz = 0.34, rfz = -0.34, hx = 0.12, crol = 14}],
		[0.62, {spin = 0, raz = -40, rr = 0.55, rh = 1.35, baz = 90, bel = 10, hy = -0.16, cpit = -8, hx = -0.10, crol = -16, cyaw = 20}],
		[0.90, {baz = 268, raz = -76, rr = 0.46, rh = 1.05, bel = -10, hx = 0.08, crol = 8, cyaw = 0, laz = 60, lr = 0.36, lh = 1.0, lbaz = 0, lbel = 80}],
		[1.25, {baz = 330, bel = 60, raz = -74, rr = 0.48, rh = 1.0, laz = 14, lr = 0.30, lh = 1.62, lbaz = 200, lbel = -18, cpit = -26, hpit = -8, hz = -0.04, look = 0, hx = 0.0, crol = -6}],
		[1.9, {cpit = -22, laz = 20, lr = 0.40, lh = 1.50, lbaz = 180, lbel = 30, look = 0.5}],
		[2.3, {cpit = -4, hpit = 0, laz = 34, lr = 0.46, lh = 1.28, lbaz = 20, lbel = 78, crol = 4, look = 0.9}]]},
	lock = {keys = [
		[0.0, {l2h = 1, raz = -120, rr = 0.42, rh = 1.0, baz = 0, bel = 6, cyaw = -80, hyaw = -50, hy = -0.30, cpit = 8}],
		[0.16, {hy = -0.40, hz = -0.12, lfl = 0.14}],
		[0.32, {l2h = 0, raz = -14, rr = 0.66, rh = 1.24, baz = 4, bel = 4, cyaw = 40, hyaw = 20, hy = -0.38, hz = 0.2, lfl = 0, lfz = 0.62, laz = 120, lr = 0.55, lh = 1.4, crol = -10}],
		[0.56, {}],
		[1.0, {rest = 1}]]},
	light = ["l1", "l2", "l3", "l4"], sprint_light = "l5", heavy = {neutral = "h1", early = "h2", late = "h3", sprint = "h1"},
	moves = {
		# trips forwards and the point happens to arrive first
		l1 = {dur = 0.73, cancel = 0.34, hits = [[0.14, 0.25, 53, 9, "light"]], go = [0.04, 0.23, 1.6], sfx = "swing1", keys = [
			[0.00, {l2h = 1, raz = -110, rr = 0.42, rh = 1.05, baz = 6, bel = 6, cyaw = -66, hyaw = -42, hy = -0.18, crol = 8, spin = 0, flip = 0}],
			[0.08, {hx = 0.10, crol = 16, hy = -0.24, lfl = 0.14, lfz = 0.4}],
			[0.18, {l2h = 0.2, raz = -16, rr = 0.64, rh = 1.18, baz = 2, bel = 3, cyaw = 30, hyaw = 14, hz = 0.18, hx = -0.06, crol = -12, hy = -0.32, lfl = 0, lfz = 0.62, cpit = 16, laz = 100, lr = 0.5, lh = 1.3}],
			[0.26, {rr = 0.60, l2h = 0}],
			[0.41, {raz = -50, rr = 0.50, baz = 30, bel = 14, cyaw = -6, hx = 0.05, crol = 6, hy = -0.20}],
			[0.73, {rest = 1}]]},
		# sinks away under the answer and sweeps the legs round
		l2 = {dur = 0.71, cancel = 0.38, low = [0.02, 0.25], hits = [[0.17, 0.30, 57, 9, "light"]], go = [0.07, 0.28, 1.2], sfx = "swing2", keys = [
			[0.00, {l2h = 0, raz = -70, rr = 0.50, rh = 0.98, baz = -80, bel = 0, cyaw = -20, hyaw = -14, hy = -0.36, crol = -22, hx = -0.10, laz = 90, lr = 0.5, lh = 1.0, spin = 0}],
			[0.10, {hy = -0.54, cpit = 34, hpit = 10, crol = -28, baz = -122, rh = 0.80, hx = -0.14, raz = -84}],
			[0.22, {raz = -14, rr = 0.62, rh = 0.80, baz = -4, bel = -4, cyaw = 26, hyaw = 12, crol = 10, hx = 0.06, hy = -0.46, cpit = 24, rfl = 0.06, rfz = 0.1}],
			[0.30, {raz = 24, rr = 0.52, baz = 84, bel = 4, rh = 1.0, cyaw = 58, hyaw = 30, hy = -0.32, rfl = 0, rfz = 0.24, crol = 16, hx = 0.12, hpit = 0}],
			[0.44, {raz = 10, baz = 150, rh = 1.35, bel = 20, hy = -0.16, crol = 0, hx = 0.0, cpit = 0}],
			[0.71, {rest = 1}]]},
		# the spear goes round, then the foot, both by accident
		l3 = {dur = 0.82, cancel = 0.49, hits = [[0.20, 0.30, 44, 7, "light"], [0.33, 0.44, 51, 10, "light", "rf"]], go = [0.03, 0.38, 1.8], sfx = "swing2", near = 1.0, keys = [
			[0.00, {spin = 0, l2h = 0, raz = 20, rr = 0.50, rh = 1.3, baz = 130, bel = 10, cyaw = 44, hyaw = 24, hy = -0.16, crol = 10, laz = 90, lr = 0.5, lh = 1.3}],
			[0.08, {spin = -70, baz = 100, hy = -0.22}],
			[0.20, {spin = -250, raz = -10, rr = 0.60, rh = 1.18, baz = -10, bel = 0, cyaw = 0, hyaw = 0, crol = -14, lfl = 0.08, hx = 0.08}],
			[0.30, {spin = -340, raz = -80, baz = -110, rh = 1.1, rfl = 0.4, rfz = 0.2, lfl = 0, hy = -0.10, cpit = -14}],
			[0.38, {spin = -360, rfl = 0.80, rfz = 0.88, rfx = -0.04, hpit = -26, cpit = -46, hz = -0.04, hyaw = 20, crol = 0, hx = 0, laz = 110, lh = 1.5, look = 0.7}],
			[0.49, {rfl = 0.2, rfz = 0.5, hpit = -4, cpit = -4}],
			[0.59, {rfl = 0, rfz = 0.36, lfz = -0.2, hy = -0.30, cpit = 16, hpit = 4}],
			[0.82, {rest = 1}]]},
		# leaps, falls, and the whole weight comes down behind the point
		l4 = {dur = 1.26, cancel = 0.86, hits = [[0.20, 0.32, 31, 6, "light"], [0.52, 0.66, 108, 18, "knock"]], go = [0.06, 0.60, 2.6], sfx = "swing_heavy", quake = 0.2, keys = [
			[0.0, {l2h = 1, raz = -90, rr = 0.42, rh = 1.0, baz = -30, bel = 0, cyaw = -50, hyaw = -30, hy = -0.26, spin = 0, flip = 0}],
			[0.14, {baz = -50, bel = -14, hy = -0.36, crol = 10}],
			[0.27, {l2h = 0, raz = -20, rr = 0.56, rh = 1.25, baz = 14, bel = 30, cyaw = 20, hy = -0.08, crol = -8, laz = 90, lr = 0.5, lh = 1.3}],
			[0.42, {air = 0.55, spin = 150, raz = -40, rr = 0.40, rh = 1.75, baz = 10, bel = 90, cyaw = 0, hyaw = 0, cpit = -20, lfl = 0.4, rfl = 0.5, hy = 0.02}],
			[0.58, {air = 0, spin = 360, raz = -8, rr = 0.62, rh = 1.05, baz = 2, bel = -8, l2h = 0.0, cpit = 36, hpit = 12, hy = -0.44, lfl = 0, rfl = 0, lfz = 0.60, rfz = -0.44, hz = 0.16}],
			[0.72, {bel = -14, hy = -0.50, crol = 10}],
			[0.92, {hx = 0.10, crol = 14, hy = -0.36, raz = -40, baz = 30, bel = 10, cpit = 14}],
			[1.26, {rest = 1}]]},
		# from a sprint: stumbles into a long low lunge
		l5 = {dur = 0.94, cancel = 0.56, low = [0.06, 0.36], hits = [[0.16, 0.36, 77, 13, "light"]], go = [0.02, 0.34, 3.4], sfx = "swing1", keys = [
			[0.0, {l2h = 0, raz = -100, rr = 0.42, rh = 0.90, baz = -20, bel = 0, cyaw = -50, hy = -0.24, cpit = 24, spin = 0}],
			[0.10, {hy = -0.46, cpit = 44, hpit = 14, crol = 14}],
			[0.22, {raz = -14, rr = 0.68, rh = 0.88, baz = 0, bel = 2, cyaw = 34, hyaw = 16, hy = -0.50, hz = 0.2, lfz = 0.74, rfz = -0.55, laz = 140, lr = 0.6, lh = 1.1, crol = -10}],
			[0.38, {rr = 0.66}],
			[0.60, {hy = -0.28, raz = -40, rr = 0.5, rh = 1.05, baz = 24, bel = 16, cpit = 8, hpit = 0, hz = 0.05}],
			[0.94, {rest = 1}]]},
		# plants the butt, vaults over it feet first, and lands swinging
		h1 = {dur = 1.31, cancel = 0.90, hold = 0.22, hits = [[0.40, 0.55, 63, 12, "light", "rf"], [0.70, 0.85, 123, 22, "heavy"]], go = [0.24, 0.77, 3.6], sfx = "swing_heavy", quake = 0.24, near = 1.05, keys = [
			[0.00, {l2h = 1, raz = -80, rr = 0.42, rh = 1.05, baz = -10, bel = 40, cyaw = -50, hyaw = -30, hy = -0.22, spin = 0, flip = 0}],
			[0.20, {raz = -60, rr = 0.46, rh = 1.10, baz = -20, bel = 84, hy = -0.46, cpit = 14, crol = 14, hx = 0.12, hz = -0.1, l2h = 0, laz = 60, lr = 0.5}],
			[0.33, {air = 0.50, raz = -34, rr = 0.46, rh = 1.10, bel = 92, hy = 0.0, hx = 0.10, tilt = 24, lfl = 0.45, rfl = 0.55, rfz = 0.3, lfz = 0.1, crol = 0, hz = 0.05}],
			[0.46, {air = 0.62, tilt = 20, rfl = 0.70, rfz = 0.92, rfx = -0.04, lfl = 0.55, lfz = 0.70, hpit = -30, cpit = -40, look = 0.6}],
			[0.61, {air = 0.24, tilt = 0, hpit = 0, cpit = -14, rfl = 0.2, rfz = 0.3, lfl = 0.25, lfz = 0.1, raz = -30, rr = 0.42, rh = 1.8, baz = -10, bel = 110, hx = 0, spin = 0}],
			[0.75, {air = 0, raz = -4, rr = 0.62, rh = 1.0, baz = 4, bel = -4, cpit = 36, hpit = 10, hy = -0.42, rfl = 0, lfl = 0, lfz = 0.56, rfz = -0.40, hz = 0.12}],
			[0.86, {bel = -14, rh = 0.80, hy = -0.48}],
			[1.31, {rest = 1}]]},
		# scoops the butt up and lets the point follow it into the sky
		h2 = {dur = 1.12, cancel = 0.72, hold = 0.10, low = [0.02, 0.24], hits = [[0.28, 0.46, 114, 20, "launch"]], go = [0.06, 0.40, 1.8], sfx = "swing_heavy", keys = [
			[0.0, {l2h = 0, raz = -80, rr = 0.46, rh = 0.80, baz = -60, bel = -16, cyaw = -40, hyaw = -24, hy = -0.40, crol = 20, hx = 0.10, laz = 80, lr = 0.5, lh = 0.9, spin = 0}],
			[0.18, {baz = -40, bel = -26, rh = 0.66, hy = -0.56, cpit = 34, hpit = 8, crol = 26}],
			[0.34, {raz = -10, rr = 0.62, rh = 1.05, baz = 0, bel = 12, cyaw = 20, hyaw = 10, hy = -0.22, cpit = 6, crol = -6, hx = -0.04, hpit = 0, lfz = 0.5}],
			[0.45, {rr = 0.44, rh = 1.62, bel = 84, hy = 0.02, cpit = -24, crol = -12, air = 0.10, rfl = 0.3, laz = 100, lh = 1.4}],
			[0.66, {air = 0, spin = 200, bel = 160, rfl = 0, hy = -0.24, cpit = 8, crol = 10}],
			[0.84, {spin = 360, bel = 370, raz = -60, rh = 1.05, hy = -0.18, crol = 4}],
			[1.12, {rest = 1}]]},
		# three circles that wander sideways, each lower than the last
		h3 = {dur = 1.38, cancel = 0.98, hold = 0.06, low = [0.31, 0.57], hits = [[0.12, 0.26, 42, 7, "light"], [0.39, 0.53, 44, 8, "light"], [0.66, 0.83, 118, 20, "knock"]], go = [0.06, 0.75, 3.0], side = [0.09, 0.74, 0.5], sfx = "swing_heavy", quake = 0.24, keys = [
			[0.00, {spin = 0, l2h = 0, raz = -40, rr = 0.52, rh = 1.35, baz = -140, bel = 8, cyaw = -30, hyaw = -16, hy = -0.18, laz = 90, lr = 0.5, lh = 1.4, crol = 10}],
			[0.22, {spin = 100, raz = -10, rr = 0.60, baz = -20, cyaw = 0, hyaw = 0, crol = -14, hx = 0.12, lfl = 0.10}],
			[0.33, {spin = 230, baz = -10, rh = 1.0, hy = -0.44, cpit = 24, lfl = 0}],
			[0.46, {spin = 440, baz = 0, rh = 0.74, bel = -4, hy = -0.54, cpit = 34, crol = 16, hx = -0.12, rfl = 0.05}],
			[0.63, {spin = 690, raz = -30, rr = 0.44, rh = 1.75, baz = 0, bel = 100, hy = -0.02, cpit = -18, crol = 0, hx = 0, air = 0.20, lfl = 0.3, rfl = 0.2}],
			[0.74, {spin = 720, air = 0, raz = -4, rr = 0.64, rh = 0.98, baz = 2, bel = -6, hy = -0.44, cpit = 38, hpit = 10, lfl = 0, rfl = 0, lfz = 0.60, rfz = -0.42, hz = 0.14}],
			[0.86, {bel = -16, rh = 0.8, hy = -0.50}],
			[1.38, {rest = 1}]]},
		azure = {dur = 1.42, cancel = 1.04, type = "azure", low = [0.10, 0.58], hits = [[0.62, 0.82, 172, 30, "heavy"]], go = [0.50, 0.78, 6.0], sfx = "swing_heavy", glint = 0.06, track = 0.56, keys = [
			[0.0, {l2h = 1, raz = -100, rr = 0.40, rh = 1.0, baz = 10, bel = 0, cyaw = -60, hyaw = -40, hy = -0.26, spin = 0, crol = 8}],
			[0.24, {raz = -130, rr = 0.46, rh = 0.84, bel = 2, baz = 6, cyaw = -96, hyaw = -64, hy = -0.50, hz = -0.30, cpit = -20, crol = 24, hx = 0.12, lfz = 0.56, rfz = -0.36}],
			[0.50, {hz = -0.34, hy = -0.54, crol = 20, hx = -0.06}],
			[0.66, {l2h = 0, raz = -12, rr = 0.70, rh = 1.12, baz = 2, bel = 2, cyaw = 42, hyaw = 24, hz = 0.28, hx = 0, crol = -10, hy = -0.42, cpit = 24, hpit = 6, lfz = 0.78, rfz = -0.55, laz = 140, lr = 0.6, lh = 1.4}],
			[0.84, {rr = 0.68}],
			[1.06, {raz = -50, rr = 0.48, baz = 60, bel = 20, cyaw = 0, hyaw = 0, hz = 0.05, hy = -0.26, cpit = 4, hpit = 0, crol = 8}],
			[1.42, {rest = 1}]]},
		crimson = {dur = 1.72, cancel = 1.28, type = "crimson", hits = [[0.82, 0.96, 225, 42, "knock"]], area = [0.90, 2.0, 90, 24], go = [0.40, 0.86, 5.4], sfx = "swing_heavy", glint = 0.06, track = 0.70, quake = 0.6, keys = [
			[0.0, {l2h = 1, raz = -90, rr = 0.40, rh = 1.0, baz = 0, bel = 40, cyaw = -50, hyaw = -30, hy = -0.26, spin = 0, flip = 0}],
			[0.30, {raz = -60, rr = 0.44, rh = 0.95, bel = 80, hy = -0.56, cpit = 24, crol = 12, l2h = 0, laz = 60, lr = 0.5}],
			[0.40, {hy = -0.58}],
			[0.58, {air = 1.35, flip = 200, hy = 0.04, lfl = 0.5, rfl = 0.5, raz = -30, rr = 0.40, rh = 1.6, bel = 100, cpit = 10, crol = 0, look = 0}],
			[0.76, {air = 1.35, flip = 360, raz = -30, rr = 0.34, rh = 1.85, bel = 130, cpit = -28, hpit = -8, look = 0.9}],
			[0.90, {air = 0, raz = -4, rr = 0.62, rh = 0.90, baz = 0, bel = -20, cpit = 46, hpit = 14, hy = -0.46, lfl = 0, rfl = 0, lfz = 0.52, rfz = -0.44}],
			[1.02, {rh = 0.72, hy = -0.56, bel = -24}],
			[1.30, {hy = -0.40, crol = 12, hx = 0.08}],
			[1.72, {rest = 1}]]},
		# a long drink. Anyone near enough gets a free blow
		edge = {dur = 1.20, cancel = 0.92, hits = [], drink = 0.60, prop = [0.10, 0.98], sfx = "swing1", keys = [
			[0.0, {l2h = 0, laz = 70, lr = 0.34, lh = 0.92, lbaz = 20, lbel = 80, raz = -84, rr = 0.46, rh = 1.0, baz = -30, bel = 74, cyaw = 0, hyaw = -10, hy = -0.10, spin = 0}],
			[0.22, {laz = 30, lr = 0.40, lh = 1.35, lbaz = 40, lbel = 60, cpit = -4, hx = 0.06}],
			[0.40, {laz = 13, lr = 0.29, lh = 1.63, lbaz = 196, lbel = -20, cpit = -28, hpit = -10, hz = -0.05, look = 0, hx = -0.06, crol = 6}],
			[0.72, {cpit = -34, lh = 1.62, lbel = -34, hx = 0.08, crol = -8, hy = -0.16, rfz = -0.36}],
			[0.94, {laz = 60, lr = 0.50, lh = 1.3, lbaz = 90, lbel = 40, cpit = 10, hpit = 0, hz = 0, look = 0.9, crol = 12, hx = 0.12}],
			[1.20, {rest = 1}]]},
		a1 = {dur = 0.80, cancel = 0.46, aerial = 2.0, hits = [[0.18, 0.34, 82, 13, "light"]], go = [0.0, 0.32, 1.6], sfx = "swing2", keys = [
			[0.0, {l2h = 0, raz = -60, rr = 0.46, rh = 1.4, baz = -120, bel = 10, cyaw = -40, hyaw = -20, spin = 0, lfl = 0.4, rfl = 0.45, laz = 80, lr = 0.5, lh = 1.4}],
			[0.10, {baz = -140, tilt = 14}],
			[0.24, {raz = -6, rr = 0.62, rh = 1.1, baz = 6, bel = -16, cyaw = 16, spin = 40, tilt = -10, cpit = 20}],
			[0.36, {raz = 24, baz = 110, spin = 200, tilt = 0}],
			[0.60, {spin = 360, baz = 200, rh = 1.3, bel = 20, lfl = 0.2, rfl = 0.2}],
			[0.80, {rest = 1}]]},
		a2 = {dur = 1.14, cancel = 0.78, aerial = 2.8, plunge = 0.26, hits = [[0.28, 0.54, 133, 22, "knock"]], go = [0.0, 0.42, 1.8], sfx = "swing_heavy", quake = 0.3, keys = [
			[0.0, {l2h = 0, raz = -40, rr = 0.42, rh = 1.7, baz = 0, bel = 60, lfl = 0.45, rfl = 0.4, spin = 0, laz = 70, lr = 0.5, lh = 1.4}],
			[0.24, {raz = -20, rr = 0.40, rh = 1.85, baz = 0, bel = -34, cpit = -10, lfl = 0.6, rfl = 0.65, rfz = -0.4, flip = 10}],
			[0.40, {raz = -6, rr = 0.52, rh = 1.10, bel = -40, cpit = 34, hpit = 10, hy = -0.36, flip = 0, lfl = 0, rfl = 0, lfz = 0.50, rfz = -0.42}],
			[0.50, {hy = -0.50, rh = 0.95}],
			[0.78, {hx = 0.10, crol = 14, hy = -0.38, bel = -10}],
			[1.14, {rest = 1}]]},
		surge = {dur = 0.90, cancel = 0.70, hits = [], surge = 0.38, sfx = "swing_heavy", quake = 0.4, keys = [
			[0.0, {l2h = 0, hy = -0.2, raz = -60, rr = 0.46, rh = 1.2, baz = 0, bel = 80, spin = 0}],
			[0.20, {spin = 180, rh = 1.55, bel = 84, hy = 0.0, rfl = 0.3, laz = 90, lr = 0.5, lh = 1.5, cpit = -10}],
			[0.37, {spin = 360, rh = 0.98, bel = 88, rfl = 0, hy = -0.36, cpit = 14, hx = 0.06}],
			[0.60, {hy = -0.28, crol = 10, cpit = -12, lh = 1.6}],
			[0.90, {rest = 1}]]},
		grab = {dur = 1.0, cancel = 0.94, grab = [0.30, 0.42, 1.70], hits = [], go = [0.10, 0.36, 1.5], track = 0.26, near = 0.9, sfx = "swing2", keys = [
			[0.0, {l2h = 0, raz = -96, rr = 0.42, rh = 0.98, baz = 170, bel = 20, laz = 60, lr = 0.42, lh = 1.2, cyaw = 26, hyaw = 14, hy = -0.2, spin = 0}],
			[0.16, {laz = 96, lr = 0.55, lh = 1.4, cyaw = 50, hyaw = 26, crol = 16, hx = 0.10, lfl = 0.14, lfz = 0.4}],
			[0.32, {laz = 2, lr = 0.72, lh = 1.40, cyaw = -34, hyaw = -20, hz = 0.2, hx = -0.04, crol = -8, cpit = 20, lfl = 0, lfz = 0.68, rfz = -0.4, hy = -0.26}],
			[0.46, {laz = -30, lr = 0.5, lh = 1.1, hy = -0.34, cpit = 26}],
			[1.0, {rest = 1}]]},
		# hangs an arm round the neck, spins as if dancing, and lets go over an outstretched leg
		throw = {dur = 1.44, cancel = 1.28, exec = [[0.22, 18, "light"], [0.88, 82, "knock"]], carry = 0.92, turn = [0.26, 0.80, 360], lift = [[0.0, 0.0], [0.60, 0.0], [0.76, 0.40], [0.88, 0.0]], quake = 0.3, hits = [], sfx = "swing_heavy", keys = [
			[0.0, {l2h = 0, laz = 0, lr = 0.62, lh = 1.45, raz = -90, rr = 0.46, rh = 1.0, baz = 180, bel = 30, cyaw = -30, hyaw = -16, hy = -0.20, cpit = 10}],
			[0.20, {lr = 0.44, lh = 1.45, crol = 14, hx = 0.08, hy = -0.12, cpit = 24}],
			[0.42, {crol = -16, hx = -0.10, rfl = 0.2, hy = -0.06, cpit = -6}],
			[0.62, {crol = 14, hx = 0.08, rfl = 0, lfl = 0.2, raz = -70, bel = 60}],
			[0.80, {lfl = 0, rfz = 0.50, rfl = 0.10, lh = 1.1, lr = 0.66, cpit = 34, hy = -0.40, crol = -8, hx = 0}],
			[0.90, {lh = 0.70, cpit = 44, rfl = 0, hy = -0.46}],
			[1.44, {rest = 1}]]},
		execute = {dur = 2.35, cancel = 2.3, exec = [[0.44, 90, "light"], [1.0, 90, "launch"], [1.66, 260, "knock"]], hits = [], sfx = "swing_heavy", quake = 0.7, keys = [
			[0.0, {l2h = 1, raz = -120, rr = 0.44, rh = 1.0, baz = 4, bel = 6, cyaw = -84, hyaw = -54, hy = -0.26, spin = 0}],
			[0.34, {hy = -0.36, hz = -0.12}],
			[0.44, {l2h = 0, raz = -60, rr = 0.50, rh = 1.15, baz = 2, bel = 2, cyaw = -10, hyaw = 0, hz = 0.1, laz = 100, lr = 0.5, lh = 1.3}],
			[0.70, {spin = -200, baz = -20, hy = -0.2, crol = 10}],
			[1.0, {spin = -360, raz = -50, rr = 0.46, rh = 1.25, bel = 30, crol = -8, hy = -0.10, cpit = -10}],
			[1.36, {raz = -40, rr = 0.36, rh = 1.8, bel = 110, cpit = -24, air = 0.3, lfl = 0.4, rfl = 0.3}],
			[1.66, {air = 0, raz = -30, rr = 0.50, rh = 1.05, bel = -10, cpit = 40, hpit = 12, hy = -0.42, lfl = 0, rfl = 0, lfz = 0.5, rfz = -0.4}],
			[1.80, {bel = -20, hy = -0.50}],
			[2.35, {}]]},
	}}

## Mo Lian: a sickle on a chain. "len" is how much chain is out. Rules everything two to four metres away and is weak up close.
## "edge" throws the hook: caught, the opponent is dragged in; parried, Mo Lian is.
const PUPPETEER := {
	name = "MO LIAN", full = "Mo Lian, the Hollow Puppeteer", title = "The Hollow Puppeteer", model = "puppeteer", weapon = "kama", chain = true, nimble = true, voice = 1.06, tint = Color(0.72, 0.34, 1.0), trail = Color(0.70, 0.52, 0.95), loose = 0.62, push = 1.9, gait = "puppet",
	hp = 1050.0, qi = 100.0, run = 4.4, walk = 2.9, sprint = 6.6, blade = [0.30, 0.26], reach = 2.5, near = 2.1, range = 3.9, edge_range = [2.6, 5.2], gap = 0.09, radius = 0.36, armor = false, cost_azure = 25.0, cost_crimson = 40.0,
	stance = {hy = -0.05, hyaw = -16, cyaw = -20, cpit = 2, raz = -74, rr = 0.46, rh = 1.20, baz = -14, bel = 0, len = 0.52, laz = 34, lr = 0.46, lh = 1.34, lfx = 0.10, lfz = 0.17, lfy = 8, rfx = -0.12, rfz = -0.19, rfy = -36, look = 1.0},
	guard = {hy = -0.13, hyaw = -10, cyaw = -8, cpit = 4, raz = -36, rr = 0.50, rh = 1.02, baz = -60, bel = -30, len = 0.35, laz = 34, lr = 0.50, lh = 1.56, lfx = 0.12, lfz = 0.24, rfx = -0.14, rfz = -0.24},
	sprint_pose = {hy = -0.10, hpit = 14, cpit = 36, cyaw = 0, hyaw = 0, raz = -130, rr = 0.50, rh = 1.10, baz = -170, bel = 0, len = 0.75, laz = 130, lr = 0.52, lh = 1.10},
	style = "Chain sickle.  Owns the space", rate = [0.5, 0.6, 1.0],
	show = {keys = [ # hangs in a heap, is pulled upright by nothing, and throws the sickle round
		[0.0, {hy = -0.52, cpit = 74, hpit = 26, crol = 14, raz = -40, rr = 0.42, rh = 0.42, baz = -30, bel = -60, len = 0.2, laz = 40, lr = 0.42, lh = 0.45, look = 0, cyaw = 0, hyaw = 0}],
		[0.30, {crol = 10}],
		[0.42, {hy = 0.04, air = 0.12, cpit = -22, hpit = -8, crol = -10, raz = -70, rr = 0.55, rh = 1.75, laz = 70, lr = 0.55, lh = 1.85, lfl = 0.1, rfl = 0.05, bel = 40}],
		[0.62, {air = 0, lfl = 0, rfl = 0, hy = -0.10, cpit = 4, hpit = 0, crol = 0, raz = -40, rh = 1.5, baz = -90, bel = 10, len = 0.8, look = 0.5}],
		[0.90, {raz = -10, rr = 0.55, rh = 1.55, baz = 90, bel = 24, len = 1.1, cyaw = 10}],
		[1.14, {baz = 268, raz = -50, bel = 20, len = 0.9}],
		[1.40, {baz = 346, len = 0.55, bel = 0, raz = -74, rr = 0.46, rh = 1.20, crol = 16, look = 1.0}],
		[1.6, {crol = 14, laz = 30, lr = 0.5, lh = 1.5, cyaw = -14}]]},
	lock = {keys = [
		[0.0, {raz = -90, rr = 0.5, rh = 1.3, baz = -140, bel = 6, len = 0.7, cyaw = -60, hyaw = -34, hy = -0.12}],
		[0.16, {crol = 16, cyaw = -76, baz = -170}],
		[0.40, {raz = 20, rr = 0.60, rh = 1.35, baz = 80, bel = 8, len = 1.1, cyaw = 40, hyaw = 20, crol = -16, hy = -0.22, lfz = 0.4}],
		[0.62, {raz = 10, baz = 200, len = 0.8, rh = 1.6}],
		[1.0, {rest = 1, crol = 14}]]},
	light = ["l1", "l2", "l3", "l4"], sprint_light = "l5", heavy = {neutral = "h1", early = "h2", late = "h3", sprint = "h1"},
	moves = {
		# a wide loop from the right
		l1 = {dur = 0.62, cancel = 0.31, reach = 2.7, hits = [[0.17, 0.26, 61, 9, "light"]], go = [0.04, 0.20, 1.2], sfx = "swing1", keys = [
			[0.00, {raz = -84, rr = 0.50, rh = 1.35, baz = -150, bel = 4, len = 0.8, cyaw = -50, hyaw = -28, hy = -0.10, spin = 0, crol = 8}],
			[0.08, {baz = -118, len = 1.5, cyaw = -58, crol = 14, lfl = 0.10, lfz = 0.3, hy = -0.16}],
			[0.18, {raz = -14, rr = 0.64, rh = 1.18, baz = -6, bel = 0, len = 2.3, cyaw = 14, hyaw = 6, crol = -10, lfl = 0, lfz = 0.44, hy = -0.20, laz = 70, lr = 0.52, lh = 1.4}],
			[0.26, {raz = 30, rr = 0.52, baz = 96, len = 2.0, cyaw = 52, hyaw = 28, crol = -18}],
			[0.38, {raz = 10, baz = 196, bel = 14, len = 1.0, rh = 1.55, cyaw = 26, hyaw = 12, crol = 4, hy = -0.04}],
			[0.62, {rest = 1}]]},
		# lets it come back across, low, folding at the waist
		l2 = {dur = 0.65, cancel = 0.34, reach = 2.7, hits = [[0.17, 0.27, 61, 9, "light"]], go = [0.04, 0.21, 1.0], sfx = "swing2", keys = [
			[0.00, {raz = 30, rr = 0.50, rh = 1.2, baz = 150, bel = 0, len = 0.9, cyaw = 52, hyaw = 28, hy = -0.12, spin = 0, crol = -10}],
			[0.08, {baz = 116, len = 1.6, rh = 1.0, cpit = 26, hy = -0.26, crol = -18}],
			[0.19, {raz = -8, rr = 0.62, rh = 0.92, baz = 4, bel = 0, len = 2.3, cyaw = -8, hyaw = -4, crol = 12, cpit = 34, hy = -0.32, rfl = 0.05, rfz = -0.05}],
			[0.27, {raz = -60, rr = 0.55, baz = -100, len = 2.0, cyaw = -54, hyaw = -28, cpit = 10, rh = 1.15, rfl = 0}],
			[0.39, {baz = -196, bel = 16, len = 0.9, rh = 1.5, cpit = -10, hy = -0.02, crol = -8}],
			[0.65, {rest = 1}]]},
		# jerked upright, arm over the top, the sickle drops straight down
		l3 = {dur = 0.82, cancel = 0.47, reach = 2.7, hits = [[0.22, 0.34, 75, 12, "light"]], go = [0.07, 0.29, 1.2], sfx = "swing1", quake = 0.12, keys = [
			[0.00, {raz = -60, rr = 0.46, rh = 1.2, baz = -8, bel = 200, len = 0.8, cyaw = -30, hyaw = -16, hy = -0.20, cpit = 16, spin = 0}],
			[0.13, {raz = -20, rr = 0.36, rh = 1.98, baz = 0, bel = 112, len = 1.6, hy = 0.04, air = 0.08, cpit = -26, crol = 12, lfl = 0.14, laz = 60, lr = 0.5, lh = 1.0, cyaw = 0, hyaw = 0}],
			[0.25, {raz = -4, rr = 0.62, rh = 1.50, bel = 16, len = 2.3, air = 0, cpit = 26, crol = -6, lfl = 0, lfz = 0.42, hy = -0.22}],
			[0.33, {rh = 1.05, bel = -12, len = 2.35, cpit = 40, hy = -0.32}],
			[0.50, {raz = -30, rr = 0.44, rh = 1.3, bel = -60, len = 0.9, cpit = 6, hy = -0.10}],
			[0.82, {rest = 1}]]},
		# spins like a top with the chain running out, twice round
		l4 = {dur = 1.13, cancel = 0.77, reach = 2.8, hits = [[0.15, 0.30, 41, 6, "light"], [0.54, 0.66, 113, 17, "knock"]], go = [0.07, 0.54, 1.8], sfx = "swing_heavy", keys = [
			[0.00, {spin = 0, raz = -70, rr = 0.52, rh = 1.3, baz = -130, bel = 4, len = 0.9, cyaw = -30, hyaw = -16, hy = -0.12}],
			[0.12, {spin = 40, baz = -100, len = 1.8}],
			[0.24, {spin = 190, raz = -30, rr = 0.62, rh = 1.15, baz = -30, bel = -2, len = 2.2, cyaw = 0, hyaw = 0, crol = 14, laz = 90, lr = 0.55, lh = 1.5, lfl = 0.08}],
			[0.39, {spin = 430, raz = -40, baz = -60, len = 1.9, crol = -14, rh = 1.35, rfl = 0.1, lfl = 0, air = 0.12}],
			[0.55, {spin = 712, raz = -10, rr = 0.64, baz = -10, len = 2.6, rh = 1.18, crol = 10, air = 0, rfl = 0, hy = -0.26, lfz = 0.4, rfz = -0.36}],
			[0.67, {spin = 720, raz = 30, baz = 110, len = 2.1, cyaw = 50, hyaw = 26, crol = -16}],
			[0.84, {baz = 200, len = 0.9, rh = 1.55, cyaw = 20, hyaw = 10, crol = 0, hy = -0.08}],
			[1.13, {rest = 1}]]},
		# from a sprint: throws the body feet first, no arms needed
		l5 = {dur = 0.96, cancel = 0.56, hits = [[0.14, 0.36, 79, 12, "light", "rf"]], go = [0.02, 0.34, 3.6], sfx = "swing1", near = 1.0, keys = [
			[0.0, {hy = -0.12, cpit = 20, spin = 0, len = 0.5}],
			[0.16, {air = 0.35, rfl = 0.72, rfz = 0.80, rfx = -0.05, lfl = 0.40, lfz = 0.3, hpit = -34, cpit = -48, raz = -110, rr = 0.55, rh = 1.2, laz = 110, lr = 0.55, lh = 1.3, look = 0.6}],
			[0.34, {air = 0.32, rfz = 0.90}],
			[0.52, {air = 0, rfl = 0, rfz = 0.3, lfl = 0, lfz = -0.24, hpit = 10, cpit = 50, crol = 14, hy = -0.44}],
			[0.72, {cpit = -8, hy = 0.0, crol = -8, hpit = 0}],
			[0.96, {rest = 1}]]},
		# winds it overhead, then a circle that fills the yard
		h1 = {dur = 1.19, cancel = 0.79, hold = 0.29, reach = 3.1, hits = [[0.45, 0.57, 163, 25, "heavy"]], go = [0.30, 0.51, 1.8], sfx = "swing_heavy", quake = 0.12, keys = [
			[0.00, {raz = -60, rr = 0.42, rh = 1.6, baz = -90, bel = 10, len = 0.7, cyaw = -30, hyaw = -16, hy = -0.08, spin = 0}],
			[0.14, {raz = -30, rr = 0.34, rh = 1.92, baz = -270, len = 0.9, crol = 8, cpit = -10}],
			[0.29, {raz = -80, rr = 0.50, rh = 1.45, baz = -500, bel = 4, len = 1.2, cyaw = -70, hyaw = -40, hy = -0.30, cpit = 14, crol = 16, hz = -0.1}],
			[0.37, {baz = -460, len = 2.0, lfl = 0.12, lfz = 0.4}],
			[0.48, {raz = -8, rr = 0.66, rh = 1.15, baz = -364, bel = 0, len = 2.8, cyaw = 16, hyaw = 8, crol = -10, hz = 0.12, lfl = 0, lfz = 0.52, hy = -0.30, laz = 100, lr = 0.55, lh = 1.5}],
			[0.58, {raz = 40, rr = 0.50, baz = -250, len = 2.4, cyaw = 64, hyaw = 34, crol = -20}],
			[0.76, {raz = 10, baz = -160, rh = 1.6, bel = 20, len = 1.0, cyaw = 24, hyaw = 10, hy = -0.08, crol = 6}],
			[1.19, {rest = 1}]]},
		# drags it along the ground and up
		h2 = {dur = 0.98, cancel = 0.63, hold = 0.10, reach = 2.7, hits = [[0.24, 0.37, 121, 19, "launch"]], go = [0.06, 0.30, 1.4], sfx = "swing_heavy", keys = [
			[0.00, {raz = -100, rr = 0.50, rh = 0.90, baz = -160, bel = -20, len = 0.9, cyaw = -60, hyaw = -34, hy = -0.32, cpit = 30, spin = 0}],
			[0.17, {baz = -4, raz = -60, bel = -34, len = 1.5, rh = 0.80, hy = -0.44, cpit = 40, crol = 14}],
			[0.29, {raz = -6, rr = 0.62, rh = 1.0, bel = 0, len = 2.3, cyaw = 10, hyaw = 4, hy = -0.24, cpit = 14, crol = -6, lfz = 0.4}],
			[0.37, {rr = 0.46, rh = 1.80, bel = 62, len = 2.2, hy = 0.04, air = 0.14, cpit = -28, lfl = 0.12, laz = 80, lr = 0.5, lh = 0.9}],
			[0.52, {air = 0, bel = 170, len = 1.1, rh = 1.7, hy = -0.10, lfl = 0, cpit = -6}],
			[0.71, {bel = 330, len = 0.7, rh = 1.3, raz = -60}],
			[0.98, {rest = 1}]]},
		# a cage of loops
		h3 = {dur = 1.28, cancel = 0.91, hold = 0.05, reach = 2.7, hits = [[0.17, 0.26, 39, 6, "light"], [0.34, 0.43, 39, 6, "light"], [0.50, 0.60, 39, 6, "light"], [0.74, 0.86, 111, 17, "knock"]], go = [0.05, 0.77, 2.6], sfx = "swing2", quake = 0.16, keys = [
			[0.00, {spin = 0, raz = -50, rr = 0.52, rh = 1.3, baz = -120, bel = 10, len = 1.2, cyaw = -30, hyaw = -14, hy = -0.10}],
			[0.19, {raz = -10, rr = 0.60, baz = 0, bel = 4, len = 2.2, cyaw = 20, hyaw = 10, crol = -14}],
			[0.28, {baz = 110, raz = 20, len = 1.8, rh = 1.5, cyaw = 40, crol = 0}],
			[0.36, {baz = 6, raz = -6, len = 2.2, rh = 1.0, bel = -4, cyaw = -8, hyaw = -4, crol = 16, cpit = 20, hy = -0.26}],
			[0.45, {baz = -110, raz = -40, len = 1.8, rh = 1.4, cyaw = -40, cpit = 0}],
			[0.53, {baz = -4, raz = -10, len = 2.2, rh = 1.2, cyaw = 16, crol = -14, hy = -0.12}],
			[0.64, {raz = -20, rr = 0.36, rh = 2.0, baz = 0, bel = 110, len = 1.7, cyaw = 0, hyaw = 0, cpit = -28, crol = 0, air = 0.26, lfl = 0.26, rfl = 0.2, hy = 0.04}],
			[0.77, {air = 0, rr = 0.64, rh = 1.30, raz = -2, bel = 8, len = 2.4, cpit = 34, hy = -0.36, lfl = 0, rfl = 0, lfz = 0.46, rfz = -0.38}],
			[0.86, {rh = 0.92, bel = -14, hy = -0.44, cpit = 46}],
			[1.28, {rest = 1}]]},
		azure = {dur = 1.38, cancel = 1.01, type = "azure", reach = 2.9, hits = [[0.65, 0.79, 185, 29, "heavy"]], go = [0.44, 0.70, 4.6], sfx = "swing_heavy", glint = 0.06, track = 0.55, keys = [
			[0.00, {raz = -50, rr = 0.46, rh = 1.2, baz = -60, bel = 0, len = 0.6, cyaw = -20, hy = -0.14, spin = 0}],
			[0.18, {hy = -0.54, cpit = 70, hpit = 22, crol = 10, raz = -50, rh = 0.55, laz = 50, lh = 0.5, bel = -30, len = 0.3, look = 0}],
			[0.39, {hy = -0.56}],
			[0.50, {hy = 0.04, cpit = -20, hpit = -4, crol = -10, raz = -96, rr = 0.55, rh = 1.55, baz = -150, bel = 14, len = 1.6, cyaw = -60, hyaw = -34, laz = 80, lr = 0.55, lh = 1.6, look = 1.0, air = 0.16, lfl = 0.2}],
			[0.68, {air = 0, lfl = 0, raz = -6, rr = 0.66, rh = 1.18, baz = -4, bel = 0, len = 2.6, cyaw = 18, hyaw = 8, hy = -0.32, hz = 0.12, cpit = 16, hpit = 0, crol = 0, lfz = 0.56, rfz = -0.42}],
			[0.79, {raz = 36, rr = 0.52, baz = 104, len = 2.2, cyaw = 60, hyaw = 32, crol = -16}],
			[0.99, {baz = 200, len = 0.9, rh = 1.6, cyaw = 20, hyaw = 8, crol = 4, hy = -0.08, cpit = 0}],
			[1.38, {rest = 1}]]},
		crimson = {dur = 1.56, cancel = 1.18, type = "crimson", reach = 3.2, hits = [[0.76, 0.87, 246, 42, "knock"]], area = [0.98, 2.2, 90, 24], go = [0.37, 0.72, 3.4], sfx = "swing_heavy", glint = 0.06, track = 0.60, quake = 0.5, keys = [
			[0.00, {raz = -60, rr = 0.46, rh = 1.3, baz = -90, bel = 10, len = 0.8, spin = 0, hy = -0.14}],
			[0.25, {hy = -0.50, cpit = 40, hpit = 10, raz = -90, rh = 0.9, laz = 90, lh = 0.8, len = 0.6, crol = -14}],
			[0.35, {hy = -0.52}],
			[0.52, {air = 1.30, spin = 300, hy = 0.05, cpit = -20, hpit = 0, crol = 0, raz = -40, rr = 0.45, rh = 1.95, baz = 0, bel = 70, len = 1.6, laz = 80, lr = 0.55, lh = 1.8, lfl = 0.15, rfl = 0.3, look = 0.4}],
			[0.67, {air = 1.25, spin = 360, raz = -16, rr = 0.36, rh = 2.02, bel = 104, len = 2.0, cpit = -30, look = 1.0}],
			[0.79, {air = 0.2, raz = -2, rr = 0.64, rh = 1.35, bel = 0, len = 2.7, cpit = 34, hy = -0.36, lfl = 0, rfl = 0, lfz = 0.46, rfz = -0.40}],
			[0.86, {air = 0, rh = 0.92, bel = -16, len = 2.7, hy = -0.48, cpit = 48}],
			[1.18, {len = 1.6, hy = -0.36, cpit = 30}],
			[1.56, {rest = 1}]]},
		# the hook
		edge = {dur = 1.14, cancel = 0.74, reach = 4.8, near = 3.0, hits = [[0.29, 0.46, 66, 16, "hook"]], go = [0.15, 0.28, 0.5], track = 0.28, sfx = "swing_heavy", keys = [
			[0.00, {raz = -80, rr = 0.50, rh = 1.40, baz = -12, bel = 180, len = 0.7, cyaw = -44, hyaw = -24, hy = -0.12, spin = 0}],
			[0.22, {raz = -96, rr = 0.50, rh = 1.45, baz = -2, bel = 372, len = 0.8, cyaw = -70, hyaw = -40, hy = -0.22, crol = 14, lfl = 0.10, lfz = 0.4}],
			[0.39, {raz = -2, rr = 0.68, rh = 1.28, baz = 0, bel = 360, len = 4.3, cyaw = 40, hyaw = 20, hz = 0.16, hy = -0.28, lfl = 0, lfz = 0.56, cpit = 16, crol = -6, laz = 90, lr = 0.5, lh = 1.3}],
			[0.46, {len = 4.4}],
			[0.66, {raz = -80, rr = 0.52, rh = 1.10, len = 1.5, cyaw = -60, hyaw = -36, hz = -0.12, cpit = -16, hy = -0.34, laz = 10, lr = 0.55, lh = 1.2, crol = 10}],
			[0.83, {len = 0.7, bel = 420}],
			[1.14, {rest = 1}]]},
		a1 = {dur = 0.71, cancel = 0.42, aerial = 2.2, reach = 2.5, hits = [[0.13, 0.29, 87, 12, "light"]], go = [0.00, 0.25, 1.0], sfx = "swing2", keys = [
			[0.00, {raz = -70, rr = 0.50, rh = 1.4, baz = -140, bel = -6, len = 1.0, cyaw = -40, hyaw = -20, lfl = 0.35, rfl = 0.45, spin = 0}],
			[0.20, {raz = -10, rr = 0.62, rh = 1.1, baz = -4, bel = -20, len = 2.2, cyaw = 14, cpit = 24, spin = 30, crol = -10}],
			[0.30, {raz = 30, baz = 110, len = 1.9, cyaw = 50, spin = 140}],
			[0.50, {baz = 220, len = 0.8, spin = 360, bel = 10, cpit = 0, lfl = 0.2, rfl = 0.2}],
			[0.71, {rest = 1}]]},
		a2 = {dur = 1.20, cancel = 0.82, aerial = 2.8, plunge = 0.28, reach = 2.3, hits = [[0.35, 0.54, 144, 21, "knock"]], go = [0.0, 0.40, 1.6], sfx = "swing_heavy", quake = 0.3, near = 1.5, keys = [
			[0.0, {raz = -40, rr = 0.42, rh = 1.7, baz = 0, bel = 150, len = 1.0, lfl = 0.45, rfl = 0.4, spin = 0}],
			[0.24, {raz = -20, rr = 0.34, rh = 1.98, bel = 100, len = 1.7, cpit = -28, lfl = 0.55, rfl = 0.6}],
			[0.40, {raz = -2, rr = 0.62, rh = 1.35, bel = 4, len = 2.1, cpit = 34, hpit = 10, hy = -0.36, lfl = 0, rfl = 0, lfz = 0.46, rfz = -0.40}],
			[0.50, {rh = 0.90, bel = -18, hy = -0.50, cpit = 46}],
			[0.80, {len = 1.0, hy = -0.36}],
			[1.20, {rest = 1}]]},
		surge = {dur = 0.90, cancel = 0.70, hits = [], surge = 0.38, sfx = "swing_heavy", quake = 0.4, keys = [
			[0.0, {hy = -0.2, cpit = 20, len = 0.6, spin = 0}],
			[0.18, {hy = -0.50, cpit = 60, hpit = 20, raz = -50, rh = 0.6, laz = 50, lh = 0.6, bel = -40, look = 0}],
			[0.36, {hy = 0.05, air = 0.22, cpit = -30, hpit = -8, raz = -84, rr = 0.6, rh = 1.7, baz = -90, bel = 20, len = 1.2, laz = 84, lr = 0.6, lh = 1.8, lfl = 0.1, rfl = 0.16, look = 1.0}],
			[0.62, {air = 0.18, baz = 180, crol = 10}],
			[0.90, {rest = 1}]]},
		# the wooden hand
		grab = {dur = 1.02, cancel = 0.96, grab = [0.31, 0.43, 1.75], hits = [], go = [0.10, 0.36, 1.5], track = 0.26, near = 0.9, sfx = "swing2", keys = [
			[0.0, {len = 0.4, bel = -60, raz = -90, rr = 0.46, rh = 1.0, laz = 70, lr = 0.42, lh = 1.2, cyaw = 30, hyaw = 16, hy = -0.14, spin = 0}],
			[0.18, {laz = 100, lr = 0.56, lh = 1.6, cyaw = 58, hyaw = 30, crol = -14, lfl = 0.14, lfz = 0.36}],
			[0.33, {laz = 2, lr = 0.76, lh = 1.45, cyaw = -40, hyaw = -24, hz = 0.2, crol = 8, cpit = 18, lfl = 0, lfz = 0.62, rfz = -0.38, hy = -0.22}],
			[0.46, {laz = -34, lr = 0.5, lh = 1.1, hy = -0.32}],
			[1.02, {rest = 1}]]},
		# strings them up, lifts, and cuts the strings
		throw = {dur = 1.50, cancel = 1.34, exec = [[0.24, 16, "light"], [0.56, 16, "light"], [0.94, 70, "knock"]], carry = 1.05, lift = [[0.0, 0.0], [0.24, 0.0], [0.50, 0.75], [0.80, 0.95], [0.94, 0.0]], quake = 0.3, hits = [], sfx = "swing_heavy", keys = [
			[0.0, {laz = 0, lr = 0.68, lh = 1.45, raz = -80, rr = 0.50, rh = 1.1, baz = -60, bel = 0, len = 0.7, cyaw = -30, hyaw = -16, hy = -0.20, cpit = 10}],
			[0.24, {raz = 10, rr = 0.58, baz = 30, len = 0.9, cyaw = 10, bel = 0}],
			[0.50, {laz = 24, lr = 0.52, lh = 2.0, raz = -24, rr = 0.52, rh = 2.0, baz = 10, bel = -10, len = 0.6, cpit = -18, hy = 0.02, cyaw = 0, hyaw = 0}],
			[0.80, {lh = 2.1, rh = 2.05, crol = 12, baz = 0}],
			[0.94, {lh = 0.7, rh = 0.7, rr = 0.6, lr = 0.6, bel = -30, cpit = 46, hpit = 8, hy = -0.46, crol = 0, lfz = 0.4, rfz = -0.36}],
			[1.50, {rest = 1}]]},
		execute = {dur = 2.35, cancel = 2.3, exec = [[0.46, 90, "light"], [1.04, 90, "launch"], [1.70, 260, "knock"]], hits = [], sfx = "swing_heavy", quake = 0.6, keys = [
			[0.0, {raz = -80, rr = 0.50, rh = 1.35, baz = -140, bel = 4, len = 0.8, cyaw = -56, hyaw = -30, hy = -0.14, spin = 0}],
			[0.36, {baz = -120, len = 1.0}],
			[0.46, {raz = -10, rr = 0.55, baz = 0, len = 1.0, cyaw = 14, hyaw = 6}],
			[0.60, {raz = 30, baz = 110, cyaw = 50, hyaw = 24}],
			[0.86, {spin = -200, baz = 90, crol = 12}],
			[1.04, {spin = -360, raz = -10, baz = 0, bel = 20, len = 1.0, cyaw = 0, hyaw = 0, crol = 0, rh = 1.4}],
			[1.40, {raz = -20, rr = 0.36, rh = 2.0, bel = 110, len = 1.3, cpit = -28, air = 0.3, lfl = 0.1, rfl = 0.2}],
			[1.70, {air = 0, raz = -2, rr = 0.56, rh = 1.2, bel = -20, len = 1.1, cpit = 40, hy = -0.40, lfl = 0, rfl = 0, lfz = 0.4, rfz = -0.36}],
			[2.35, {}]]},
	}}

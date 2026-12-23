class_name Moves
## THE TUNING FILE. Every attack, its timing, damage and key poses.
## keys: [time, {channel: value}] - channels are described in rig.gd; anything left out carries over from the key before.
##       {rest = 1} returns every channel to the stance, going the short way round. Give every move one, so nothing ends frozen.
## hits: [start, end, damage, qi_damage, kind, limb]   kind: light | heavy | launch | knock   | hook (pulls in)   limb: leave out for the blade or right fist, "lf" / "rf" for a kick or knee, "body" for a shoulder,
##       "l" for the left-hand blade, "b" for whichever of the two arrives first
## both = 1 in a key mirrors the right arm and blade onto the left
## side: [start, end, metres] sideways travel (+ = own left).  aerial: upward speed when used in the air.  plunge: when an aerial move drops
## go:   [start, end, metres] forward travel.  cancel: when the next chained move may start.  type: normal | azure | crimson
## azure = must be parried or dodged, crimson = can only be dodged. Doing it perfectly triggers a Veilstep.
## low: [start, end] ducks under high swings.  drink: when the gourd takes effect.  prop: [start, end] when the left hand holds it.  boom: when a blast goes off
## near: how close the move carries its user (default: the fighter's own).  follow: [start, end] when a throw can be continued with light or heavy
## surge = when the Power Surge bursts.  show / lock: poses for the select screen. style and rate (speed, power, reach) are shown there too.
## hold: where a heavy attack waits while the button stays down.  grab: [start, end, reach], ignores guard and parry; success plays "throw":
## exec = its blows, carry = how far in front the victim is held, turn: [start, end, degrees], lift: [time, height] points for the victim

const CRANE := {
	name = "WEI SHAN", full = "Wei Shan, the Ash Crane", nimble = true, voice = 1.0, tint = Color(0.55, 0.78, 1.0), trail = Color(0.75, 0.88, 1.0), title = "The Ash Crane", model = "crane", weapon = "jian", hp = 1040.0, qi = 100.0, run = 4.7, walk = 2.9, sprint = 6.8,
	blade = [0.12, 0.92], gap = 0.09, radius = 0.36, armor = false, cost_azure = 25.0, cost_crimson = 40.0,
	stance = {hy = -0.07, hyaw = -28, cyaw = -34, cpit = 4, raz = -52, rr = 0.40, rh = 1.02, baz = 6, bel = 10, laz = 22, lr = 0.34, lh = 1.27, lfx = 0.12, lfz = 0.24, lfy = 6, rfx = -0.15, rfz = -0.24, rfy = -48, look = 0.9},
	guard = {hy = -0.13, hyaw = -18, cyaw = -20, cpit = 6, raz = -8, rr = 0.46, rh = 1.22, baz = 62, bel = 42, laz = 30, lr = 0.40, lh = 1.36, lfx = 0.13, lfz = 0.28, rfx = -0.15, rfz = -0.26, rfy = -45},
	sprint_pose = {hy = -0.10, hpit = 16, cpit = 34, cyaw = -10, hyaw = 0, raz = -128, rr = 0.42, rh = 0.92, baz = -168, bel = -8, laz = 120, lr = 0.40, lh = 0.95},
	style = "Long sword.  Reach and kicks", rate = [0.7, 0.6, 0.9],
	show = {keys = [ # on the select screen: a turning leap, a figure eight, blade low and sword fingers raised
		[0.0, {spin = -330, air = 0.42, raz = -84, rr = 0.56, rh = 1.3, baz = -92, bel = 8, laz = 84, lr = 0.52, lh = 1.4, cyaw = 0, hyaw = 0, hy = 0.02, lfl = 0.35, rfl = 0.45, lfz = -0.1, look = 0}],
		[0.40, {spin = 0, air = 0, lfl = 0, rfl = 0, hy = -0.36, cpit = 16, raz = -100, rh = 1.0, baz = -140, bel = -12, lfz = 0.36, rfz = -0.36, cyaw = -30}],
		[0.62, {raz = -6, rr = 0.60, rh = 1.28, baz = 8, bel = 16, cyaw = 12, hy = -0.20, cpit = 4, look = 0.6}],
		[0.84, {raz = 40, rr = 0.42, rh = 1.55, baz = 130, bel = 46, cyaw = 36, crol = -8}],
		[1.08, {raz = -20, rr = 0.42, rh = 1.62, baz = 236, bel = 44, cyaw = 4, crol = 0}],
		[1.55, {raz = -60, rr = 0.46, rh = 0.98, baz = 292, bel = -24, cyaw = -24, hyaw = -14, hy = -0.07, cpit = -2, laz = 8, lr = 0.44, lh = 1.44, lfz = 0.20, rfz = -0.20, look = 0.9}]]},
	lock = {keys = [
		[0.0, {raz = -84, rr = 0.42, rh = 1.1, baz = -60, bel = 0, cyaw = -58, hyaw = -34, hy = -0.26, cpit = 10}],
		[0.12, {raz = -92, cyaw = -70, hy = -0.32, lfl = 0.1, lfz = 0.4}],
		[0.28, {raz = -2, rr = 0.72, rh = 1.36, baz = 12, bel = 10, cyaw = 26, hyaw = 14, hy = -0.26, hz = 0.12, cpit = 8, lfl = 0, lfz = 0.56, laz = 140, lr = 0.5, lh = 1.3}],
		[0.55, {raz = -4, rr = 0.68}],
		[0.95, {raz = -14, rr = 0.46, rh = 1.36, baz = 70, bel = 52, cyaw = -8, hyaw = -6, hy = -0.16, hz = 0, laz = 26, lr = 0.40, lh = 1.40, lfz = 0.3}]]},
	light = ["l1", "l2", "l3", "l4"], sprint_light = "l5", heavy = {neutral = "h1", early = "h2", late = "h3", sprint = "l5"},
	moves = {
		l1 = {dur = 0.66, cancel = 0.27, hits = [[0.10, 0.23, 45, 7, "light"]], go = [0.02, 0.2, 1.2], sfx = "swing1", keys = [
			[0.0, {raz = -96, rr = 0.44, rh = 0.94, baz = -160, bel = -26, cyaw = -62, cpit = 14, crol = 8, hyaw = -40, hy = -0.20, hz = -0.06, laz = 35, lr = 0.45, lh = 1.3, lfz = 0.30, rfz = -0.30}],
			[0.07, {cyaw = -70, lfl = 0.12, lfz = 0.42}],
			[0.16, {raz = -6, rr = 0.61, rh = 1.26, baz = 0, bel = 8, cyaw = 6, cpit = 6, crol = 0, hyaw = -6, hy = -0.18, hz = 0.16, lfz = 0.56, lfl = 0, laz = 90, lr = 0.5}],
			[0.23, {raz = 48, rr = 0.48, rh = 1.60, baz = 95, bel = 40, cyaw = 50, cpit = -12, crol = -12, hyaw = 24, hy = -0.04, hz = 0.1, laz = 130, lh = 1.05}],
			[0.33, {raz = 34, rr = 0.36, rh = 1.76, baz = 180, bel = 26, cyaw = 42, rfz = 0.05, rfl = 0.1, hy = -0.03}],
			[0.46, {raz = -34, rr = 0.42, rh = 1.55, baz = 285, bel = 14, cyaw = -8, cpit = 2, crol = 0, hyaw = -10, rfz = -0.1, rfl = 0, lfz = 0.4, laz = 60, lh = 1.3}],
			[0.66, {rest = 1}]]},
		l2 = {dur = 0.86, cancel = 0.46, hits = [[0.10, 0.20, 38, 6, "light"], [0.31, 0.41, 38, 6, "light"]], go = [0.02, 0.36, 1.5], sfx = "swing2", keys = [
			[0.0, {raz = 40, rr = 0.44, rh = 1.66, baz = 140, bel = 38, cyaw = 52, cpit = -8, crol = -8, hyaw = 26, hy = -0.06, lfz = 0.15, rfz = -0.2, laz = 110, lr = 0.42, lh = 1.1}],
			[0.06, {rfl = 0.12, rfz = 0.2}],
			[0.15, {raz = -4, rr = 0.61, rh = 1.2, baz = 0, bel = -4, cyaw = 0, cpit = 18, crol = 0, hy = -0.26, hz = 0.16, rfz = 0.55, rfl = 0, rfy = -8, lfz = -0.28, lfy = 40, hyaw = 0}],
			[0.21, {raz = -72, rr = 0.5, rh = 0.80, baz = -105, bel = -30, cyaw = -54, cpit = 30, crol = 14, hyaw = -28, hy = -0.36, laz = 60}],
			[0.28, {raz = -88, baz = -150, bel = -18, cyaw = -64, hy = -0.30, cpit = 20}],
			[0.36, {raz = -6, rr = 0.61, rh = 1.24, baz = -4, bel = 8, cyaw = 4, cpit = 6, crol = 0, hyaw = 0, hy = -0.2, lfz = 0.05, lfl = 0.12, lfy = 20}],
			[0.42, {raz = 52, rr = 0.48, rh = 1.42, baz = 110, bel = 22, cyaw = 54, cpit = -8, crol = -10, hyaw = 24, hy = -0.10, lfz = 0.4, lfl = 0, lfy = 6, rfz = 0.0, laz = 125}],
			[0.58, {raz = 30, rr = 0.38, baz = 215, rh = 1.55, bel = 34, cyaw = 26, hy = -0.05}],
			[0.86, {rest = 1}]]},
		l3 = {dur = 1.0, cancel = 0.62, hits = [[0.24, 0.33, 40, 7, "light"], [0.40, 0.52, 48, 9, "light", "lf"]], go = [0.04, 0.46, 1.6], side = [0.05, 0.4, 0.5], sfx = "swing_heavy", keys = [
			[0.0, {raz = 48, rr = 0.46, rh = 1.25, baz = 120, bel = 4, cyaw = 48, hyaw = 24, hy = -0.20, spin = 0, laz = 100, lr = 0.45, lh = 1.15, lfz = 0.2, rfz = -0.2, cpit = 10}],
			[0.09, {spin = -60, raz = 20, rr = 0.58, baz = 50, hy = -0.12, rfl = 0.14, rfz = 0.1}],
			[0.21, {spin = -230, raz = -30, rr = 0.6, baz = -40, cyaw = -20, hyaw = -10, air = 0.12, lfl = 0.18, rfl = 0.05, cpit = 4, hrol = 8}],
			[0.33, {spin = -335, raz = -62, rr = 0.52, baz = -90, cyaw = -44, hyaw = -30, lfl = 0.5, lfz = 0.35, lfx = 0.35, cpit = -8}],
			[0.43, {spin = -365, hyaw = -56, hpit = -14, cpit = -26, crol = 14, hy = 0.0, air = 0.06, lfx = 0.05, lfz = 0.84, lfl = 0.95, rfx = -0.05, rfz = -0.06, rfl = 0, raz = -90, rr = 0.52, baz = -130, laz = 40, lr = 0.5}],
			[0.52, {spin = -395, lfx = -0.4, lfz = 0.62, lfl = 0.72, air = 0.0}],
			[0.66, {spin = -372, hyaw = -40, lfx = 0.0, lfz = 0.42, lfl = 0.0, hpit = 0, cpit = 10, crol = 0, hrol = 0, hy = -0.24, raz = -80, baz = -165, bel = 20, rh = 1.35, rfz = -0.3}],
			[1.0, {rest = 1}]]},
		l4 = {dur = 1.32, cancel = 0.92, hits = [[0.18, 0.35, 54, 11, "light"], [0.62, 0.75, 80, 16, "knock"]], go = [0.08, 0.62, 2.4], sfx = "swing_heavy", quake = 0.12, keys = [
			[0.0, {raz = -70, rr = 0.45, rh = 1.1, baz = -120, bel = -10, cyaw = -44, hyaw = -24, hy = -0.26, cpit = 24, spin = 0, laz = 80, lr = 0.5}],
			[0.11, {hy = -0.40, cpit = 38, raz = -92, baz = -150, lfz = 0.42, crol = 12}],
			[0.26, {air = 0.38, flip = 52, spin = 120, hy = 0.05, lfx = 0.28, lfz = -0.3, lfl = 0.35, rfx = -0.28, rfz = -0.45, rfl = 0.5, raz = -30, rr = 0.6, rh = 1.25, baz = -20, bel = 0, cyaw = -10, hyaw = 0, cpit = 6, crol = 0, laz = 90, lr = 0.55, look = 0.2}],
			[0.40, {air = 0.48, flip = 50, spin = 270, lfl = 0.55, rfl = 0.3, baz = 0, raz = -10}],
			[0.54, {air = 0.28, flip = 14, spin = 352, raz = -46, rr = 0.46, rh = 1.7, baz = -50, bel = 70, cyaw = -30, cpit = -6, lfx = 0.12, lfl = 0.24, rfl = 0.12, lfz = 0.25, rfx = -0.15, rfz = -0.2, look = 0.9}],
			[0.67, {air = 0, flip = 0, spin = 360, raz = 6, rr = 0.62, rh = 0.95, baz = 14, bel = -14, cpit = 32, cyaw = 20, hyaw = 6, hy = -0.38, lfz = 0.54, lfl = 0, rfz = -0.46, rfl = 0, hz = 0.12}],
			[0.75, {raz = 50, rr = 0.5, rh = 0.78, baz = 112, bel = -26, cyaw = 54, crol = -10}],
			[0.98, {raz = 36, rr = 0.4, baz = 200, rh = 1.35, bel = 14, cyaw = 30, hy = -0.20, cpit = 8, rfz = -0.15, crol = 0}],
			[1.32, {rest = 1}]]},
		l5 = {dur = 0.92, cancel = 0.54, hits = [[0.14, 0.30, 52, 10, "light"], [0.40, 0.50, 36, 7, "light"]], go = [0.04, 0.27, 3.2], sfx = "swing1", keys = [
			[0.0, {raz = -64, rr = 0.30, rh = 1.05, baz = 6, bel = 4, cyaw = -62, hyaw = -40, hy = -0.32, laz = 12, lr = 0.52, lh = 1.2, cpit = 28, rfz = -0.2, lfz = 0.25}],
			[0.09, {raz = -78, rfl = 0.10, rfz = 0.2, hy = -0.44}],
			[0.19, {raz = -7, rr = 0.80, rh = 1.05, baz = 0, bel = 8, cyaw = 48, hyaw = 34, cpit = 32, hy = -0.52, hz = 0.2, rfz = 0.78, rfl = 0, rfy = 0, lfz = -0.5, lfy = 55, laz = 165, lh = 1.3}],
			[0.32, {rr = 0.74, bel = -6, hy = -0.46, lfz = -0.2, lfl = 0.08}],
			[0.46, {raz = 30, rr = 0.46, rh = 1.78, baz = 50, bel = 80, cyaw = 30, cpit = -12, hyaw = 12, hy = 0.0, lfz = 0.3, lfl = 0, lfy = 6, rfz = 0.1}],
			[0.62, {raz = 10, baz = 60, bel = 160, rh = 1.7, rr = 0.36, hy = -0.04, laz = 70}],
			[0.92, {rest = 1}]]},
		h1 = {dur = 1.12, cancel = 0.70, hold = 0.17, hits = [[0.41, 0.56, 108, 21, "heavy"]], go = [0.16, 0.48, 2.7], sfx = "swing_heavy", quake = 0.12, keys = [
			[0.0, {raz = -80, rr = 0.42, rh = 1.3, baz = -130, bel = 30, cyaw = -50, hyaw = -34, hy = -0.16, laz = 10, lr = 0.5, lh = 1.3, spin = 0}],
			[0.16, {raz = -104, baz = -165, rh = 1.0, cyaw = -82, hyaw = -52, hy = -0.40, cpit = 24, lfz = 0.35, rfz = -0.35, crol = 8}],
			[0.28, {air = 0.38, hy = 0.05, spin = 140, cyaw = -50, hyaw = -20, rh = 1.5, bel = 40, rfl = 0.4, lfl = 0.2, lfz = 0.1, rfz = -0.1, cpit = 0, crol = 0, look = 0.3}],
			[0.38, {air = 0.44, spin = 290, rh = 1.9, raz = -30, rr = 0.34, bel = 110, baz = -20, cyaw = -20, cpit = -16, l2h = 1}],
			[0.49, {air = 0, spin = 360, raz = 4, rr = 0.62, rh = 1.0, baz = 6, bel = -8, cyaw = 10, hyaw = 0, cpit = 36, hy = -0.36, lfz = 0.6, lfl = 0, rfz = -0.42, rfl = 0, hz = 0.12, look = 0.9}],
			[0.57, {rh = 0.74, bel = -26, raz = 20, baz = 30, cpit = 42, hy = -0.42}],
			[0.80, {raz = 46, rr = 0.44, baz = 130, bel = 6, rh = 1.2, l2h = 0, hy = -0.24, cpit = 14, cyaw = 44, hyaw = 20, rfz = -0.2}],
			[1.12, {rest = 1}]]},
		h2 = {dur = 1.08, cancel = 0.66, hold = 0.11, hits = [[0.24, 0.36, 30, 7, "light", "rf"], [0.38, 0.51, 82, 15, "launch"]], go = [0.05, 0.46, 1.5], sfx = "swing_heavy", keys = [
			[0.0, {raz = 40, rr = 0.4, rh = 1.1, baz = 130, bel = 0, cyaw = 40, hyaw = 20, hy = -0.24, spin = 0, cpit = 16, lfz = 0.2, rfz = -0.2}],
			[0.11, {hy = -0.54, cpit = 28, spin = -50, cyaw = 20, laz = 100, lr = 0.5, lh = 0.8}],
			[0.21, {hy = -0.56, spin = -200, rfx = -0.25, rfz = 0.72, rfl = 0.06, hpit = -10, raz = -60, baz = -100, rh = 0.9}],
			[0.32, {spin = -345, rfx = -0.05, rfz = 0.78, hy = -0.46, raz = -84, rh = 0.74, baz = -150, bel = -34, cyaw = -50, hpit = 0, cpit = 24}],
			[0.42, {spin = -360, raz = -2, rr = 0.62, rh = 1.15, baz = 4, bel = 20, cyaw = 4, hyaw = 0, hy = -0.12, cpit = 0, hz = 0.12, lfz = 0.42, rfz = -0.05, rfl = 0.05}],
			[0.50, {raz = 22, rr = 0.42, rh = 1.95, baz = 30, bel = 98, cyaw = 30, cpit = -20, air = 0.42, hy = 0.05, rfx = -0.12, rfl = 0.5, rfz = 0.25, lfl = 0.08, lfz = -0.05, laz = 140, lh = 0.95}],
			[0.63, {air = 0.36, bel = 165, rh = 1.8, spin = -400}],
			[0.79, {air = 0, spin = -360, hy = -0.24, rfl = 0, lfl = 0, rfx = -0.15, rfz = -0.24, lfz = 0.28, bel = 270, rr = 0.46, rh = 1.05, cpit = 14, cyaw = -10, raz = -40}],
			[1.08, {rest = 1}]]},
		h3 = {dur = 1.34, cancel = 0.94, hold = 0.47, hits = [[0.06, 0.13, 26, 5, "light"], [0.20, 0.27, 26, 5, "light"], [0.34, 0.41, 26, 5, "light"], [0.63, 0.80, 94, 17, "knock", "rf"]], go = [0.02, 0.76, 4.2], sfx = "swing2", keys = [
			[0.0, {raz = -50, rr = 0.36, rh = 1.25, baz = 0, bel = 2, cyaw = -56, hyaw = -34, hy = -0.16, laz = 10, lr = 0.5, lh = 1.3, lfz = 0.3, rfz = -0.28}],
			[0.10, {raz = -8, rr = 0.8, cyaw = 42, hyaw = 26, cpit = 14, hy = -0.26, rfz = 0.48, laz = 150}],
			[0.17, {raz = -40, rr = 0.42, rh = 1.4, cyaw = -30, hyaw = -10, lfz = 0.1, lfl = 0.08, cpit = 2, hy = -0.12, laz = 60}],
			[0.24, {raz = -8, rr = 0.8, rh = 1.44, cyaw = 44, hyaw = 22, lfz = 0.52, lfl = 0, rfz = -0.1, bel = 6, cpit = 8, laz = 150}],
			[0.31, {raz = -40, rr = 0.42, rh = 1.0, cyaw = -34, hyaw = -12, hy = -0.34, rfl = 0.08, laz = 60}],
			[0.38, {raz = -6, rr = 0.8, rh = 1.02, cyaw = 46, hyaw = 28, rfz = 0.55, rfl = 0, lfz = -0.3, bel = -4, cpit = 24, hy = -0.36, laz = 150}],
			[0.48, {spin = 0, raz = 30, rr = 0.45, baz = 60, rh = 1.2, cyaw = 50, hyaw = 20, hy = -0.24, cpit = 10}],
			[0.60, {spin = -210, hy = -0.02, cpit = 6, air = 0.12, rfl = 0.45, rfz = 0.25, rfx = -0.2, lfz = 0, cyaw = 10}],
			[0.70, {spin = -345, hyaw = -72, hpit = -12, cpit = -30, crol = 10, rfx = -0.05, rfz = 0.86, rfl = 0.88, lfx = 0.05, lfz = -0.1, air = 0.12, raz = -88, rr = 0.55, baz = -130, laz = 90, lr = 0.55}],
			[0.80, {spin = -360, rfz = 0.72, rfl = 0.62, air = 0.03}],
			[0.95, {rfl = 0, rfx = -0.12, rfz = 0.36, lfz = -0.2, hy = -0.26, air = 0, hyaw = -20, hpit = 0, cpit = 14, crol = 0, baz = -200, bel = 24, rh = 1.3}],
			[1.34, {rest = 1}]]},
		azure = {dur = 1.28, cancel = 0.94, type = "azure", hits = [[0.50, 0.70, 120, 26, "heavy"]], go = [0.46, 0.72, 5.6], sfx = "swing_heavy", glint = 0.05, track = 0.48, keys = [
			[0.0, {raz = -70, rr = 0.34, rh = 1.3, baz = 0, bel = 6, cyaw = -60, hyaw = -40, hy = -0.2, laz = 6, lr = 0.56, lh = 1.34, spin = 0}],
			[0.24, {raz = -84, rr = 0.42, rh = 1.2, bel = -2, cyaw = -80, hyaw = -56, hy = -0.44, hz = -0.12, cpit = 18, crol = 10, lfz = 0.42, rfz = -0.42, laz = 4, lr = 0.60}],
			[0.42, {raz = -90, hy = -0.50, cyaw = -86}],
			[0.53, {air = 0.38, flip = 66, spin = 200, hy = 0.05, hz = 0, raz = -20, rr = 0.18, rh = 1.98, baz = 0, bel = 84, cyaw = 0, hyaw = 0, cpit = 0, crol = 0, lfx = 0.08, lfz = -0.08, lfl = 0.06, rfx = -0.08, rfz = -0.25, rfl = 0.3, laz = 150, lr = 0.32, lh = 0.95, look = 0.0}],
			[0.68, {air = 0.38, flip = 74, spin = 600}],
			[0.79, {air = 0.14, flip = 22, spin = 715, rr = 0.5, rh = 1.4, bel = 20, lfz = 0.4, rfz = -0.3, lfl = 0.05, rfl = 0.05}],
			[0.90, {air = 0, flip = 0, spin = 720, hy = -0.40, lfl = 0, rfl = 0, lfz = 0.5, rfz = -0.4, raz = 34, rr = 0.52, rh = 0.95, baz = 100, bel = -12, cyaw = 46, hyaw = 18, cpit = 24, laz = 130, lr = 0.5, lh = 1.2, look = 0.9}],
			[1.28, {rest = 1}]]},
		crimson = {dur = 1.5, cancel = 1.12, type = "crimson", hits = [[0.70, 0.85, 165, 40, "knock"]], go = [0.34, 0.76, 5.0], sfx = "swing_heavy", glint = 0.05, track = 0.60, quake = 0.35, keys = [
			[0.0, {raz = -60, rr = 0.4, rh = 1.1, baz = -120, bel = -10, cyaw = -50, hyaw = -30, hy = -0.3, cpit = 16}],
			[0.30, {raz = -110, rr = 0.46, rh = 0.95, baz = -165, bel = -14, cyaw = -84, hyaw = -56, hy = -0.50, cpit = 30, lfz = 0.36, rfz = -0.36, flip = 0}],
			[0.46, {air = 0.95, flip = 80, hy = 0.05, lfl = 0.5, rfl = 0.45, lfz = 0.12, rfz = 0.02, raz = -20, rr = 0.32, rh = 1.9, baz = -10, bel = 120, cyaw = -10, hyaw = 0, cpit = 14, l2h = 1, look = 0.1}],
			[0.60, {air = 1.2, flip = 240}],
			[0.71, {air = 0.45, flip = 342, bel = 60, rr = 0.5, rh = 1.6, lfl = 0.15, rfl = 0.1, lfz = 0.3, rfz = -0.2, cpit = 10}],
			[0.78, {air = 0, flip = 360, raz = 2, rr = 0.62, rh = 0.98, baz = 4, bel = -14, cyaw = 10, cpit = 38, hpit = 10, hy = -0.38, lfl = 0, rfl = 0, lfz = 0.56, rfz = -0.44, look = 0.9}],
			[0.87, {rh = 0.68, bel = -32, hy = -0.48, cpit = 44}],
			[1.12, {raz = 34, rr = 0.46, baz = 110, bel = -6, rh = 1.0, l2h = 0, cyaw = 40, hy = -0.32, cpit = 20, hpit = 0}],
			[1.5, {rest = 1}]]},
		edge = {dur = 0.66, cancel = 0.40, hits = [], proj = [0.15, "knives"], go = [0.03, 0.36, -1.6], sfx = "swing1", keys = [
			[0.0, {laz = -38, lr = 0.32, lh = 1.45, cyaw = -46, hyaw = -24, hy = -0.22, spin = 0}],
			[0.08, {laz = -50, lh = 1.5, cyaw = -60}],
			[0.17, {air = 0.32, hy = 0.0, laz = 20, lr = 0.66, lh = 1.42, cyaw = 40, hyaw = 20, cpit = 12, lfl = 0.25, lfz = 0.35, rfl = 0.4, rfz = -0.35, spin = 40}],
			[0.30, {air = 0.28, spin = 230, laz = 60, cyaw = 10}],
			[0.42, {air = 0, spin = 360, hy = -0.32, lfl = 0, rfl = 0, lfz = 0.36, rfz = -0.36, cpit = 16, cyaw = -30}],
			[0.66, {rest = 1}]]},
		a1 = {dur = 0.62, cancel = 0.36, aerial = 2.4, hits = [[0.08, 0.20, 34, 6, "light"], [0.23, 0.36, 34, 6, "light"]], go = [0.0, 0.34, 1.6], sfx = "swing1", keys = [
			[0.0, {raz = -80, rr = 0.5, rh = 1.4, baz = -120, bel = 10, cyaw = -40, hyaw = -20, spin = 0, lfl = 0.3, rfl = 0.45, lfz = 0.2, rfz = -0.2, cpit = 10, flip = 10, laz = 90, lr = 0.55}],
			[0.09, {spin = 60, flip = 22}],
			[0.22, {spin = 250, raz = -20, rr = 0.61, baz = -20, bel = -12, cyaw = 0, flip = 32, crol = 14}],
			[0.34, {spin = 372, raz = 30, rr = 0.58, baz = 70, bel = -20, cyaw = 30, flip = 14, crol = 0}],
			[0.46, {spin = 360, raz = 52, baz = 130, bel = 20, cyaw = 46, flip = 0, rfl = 0.3}],
			[0.62, {raz = 30, baz = 210}]]},
		a2 = {dur = 1.0, cancel = 0.66, aerial = 3.0, plunge = 0.17, hits = [[0.22, 0.44, 92, 19, "knock"]], go = [0.0, 0.34, 2.0], sfx = "swing_heavy", quake = 0.3, keys = [
			[0.0, {raz = -10, rr = 0.3, rh = 1.95, baz = 0, bel = 130, l2h = 1, cpit = -14, lfl = 0.4, rfl = 0.3, flip = 0}],
			[0.13, {flip = 110, lfl = 0.55, rfl = 0.5, cpit = 20}],
			[0.26, {flip = 335, bel = 70, rr = 0.5, rh = 1.6, lfl = 0.1, rfl = 0.1}],
			[0.34, {flip = 360, raz = 0, rr = 0.6, rh = 1.0, bel = -16, cpit = 38, hy = -0.36, lfl = 0, rfl = 0, lfz = 0.54, rfz = -0.42}],
			[0.42, {rh = 0.74, bel = -28, hy = -0.44, cpit = 44}],
			[0.66, {raz = 30, baz = 70, l2h = 0, bel = -10, rh = 0.95, hy = -0.30, cpit = 22, cyaw = 30}],
			[1.0, {rest = 1}]]},
		surge = {dur = 0.74, cancel = 0.56, hits = [], surge = 0.30, sfx = "swing_heavy", quake = 0.4, keys = [
			[0.0, {raz = 10, rr = 0.4, rh = 1.2, baz = 120, bel = 20, cyaw = 30, hy = -0.24, spin = 0}],
			[0.17, {raz = 30, rr = 0.36, rh = 1.0, baz = 170, bel = 0, cyaw = 50, hyaw = 26, hy = -0.50, cpit = 34, laz = 10, lr = 0.36, lh = 1.0}],
			[0.31, {spin = -360, air = 0.30, hy = 0.05, raz = -76, rr = 0.6, rh = 1.7, baz = -84, bel = 40, cyaw = -30, hyaw = -10, cpit = -24, laz = 84, lr = 0.6, lh = 1.7, lfl = 0.15, rfl = 0.35, rfz = -0.2}],
			[0.44, {air = 0, hy = -0.28, lfl = 0, rfl = 0, lfz = 0.35, rfz = -0.35, cpit = 6}],
			[0.74, {rest = 1}]]},
		grab = {dur = 0.96, cancel = 0.90, grab = [0.29, 0.40, 1.65], hits = [], go = [0.10, 0.34, 1.3], track = 0.24, sfx = "swing1", keys = [
			[0.0, {raz = -92, rr = 0.46, rh = 1.0, baz = -150, bel = -16, l2h = 0, laz = 60, lr = 0.32, lh = 1.15, cyaw = 34, hyaw = 16, hy = -0.20, cpit = 6}],
			[0.15, {laz = 84, lr = 0.36, lh = 1.05, cyaw = 48, hyaw = 26, hy = -0.32, cpit = 14, lfl = 0.12, lfz = 0.36, rfz = -0.3}],
			[0.30, {laz = 4, lr = 0.72, lh = 1.38, cyaw = -42, hyaw = -26, hy = -0.22, hz = 0.18, cpit = 12, lfl = 0, lfz = 0.64, rfz = -0.36}],
			[0.42, {laz = -24, lr = 0.52, lh = 1.24, cyaw = -58, hy = -0.30}],
			[0.60, {laz = -50, lr = 0.36, lh = 1.0, cyaw = -46, cpit = 24, hy = -0.34, rfz = 0.1, rfl = 0.06}],
			[0.96, {rest = 1}]]},
		throw = {dur = 1.22, cancel = 1.08, exec = [[0.20, 25, "light"], [0.70, 70, "knock"]], carry = 1.02, turn = [0.26, 0.68, 340], hits = [], sfx = "swing_heavy", keys = [
			[0.0, {laz = -4, lr = 0.66, lh = 1.36, raz = -95, rr = 0.50, rh = 1.05, baz = -150, bel = -10, l2h = 0, cyaw = -34, hyaw = -20, hy = -0.20, cpit = 8, lfz = 0.4, rfz = -0.3}],
			[0.11, {lr = 0.46, lh = 1.30, cyaw = -8, hyaw = 4, hy = -0.12, rfl = 0.3, rfz = 0.05}],
			[0.20, {rfl = 0.72, rfz = 0.46, hy = -0.04, cpit = -10, lr = 0.40}],
			[0.32, {rfl = 0.05, rfz = 0.18, hy = -0.32, cpit = 14, lr = 0.62, laz = 8, cyaw = 14, raz = -110, rr = 0.60, rh = 1.2, crol = -10}],
			[0.54, {hy = -0.26, crol = -16, cpit = 4, lfl = 0.10, raz = -104, baz = -120, bel = 10}],
			[0.70, {laz = -34, lr = 0.72, lh = 1.15, cyaw = -58, hyaw = -30, hy = -0.42, cpit = 30, crol = 8, lfl = 0, lfz = 0.62, rfz = -0.4}],
			[0.84, {laz = -96, lr = 0.60, lh = 0.95, cyaw = -76, raz = -140, baz = -190, bel = 24}],
			[1.22, {rest = 1}]]},
		execute = {dur = 2.05, cancel = 2.0, exec = [[0.36, 90, "light"], [0.80, 90, "light"], [1.32, 260, "knock"]], hits = [], go = [0.2, 0.36, 0.5], sfx = "swing_heavy", keys = [
			[0.0, {raz = -84, rr = 0.36, rh = 1.25, baz = 2, bel = 2, cyaw = -70, hyaw = -46, hy = -0.25}],
			[0.26, {raz = -90, hz = -0.1}],
			[0.34, {raz = -6, rr = 0.78, rh = 1.18, cyaw = 48, hyaw = 34, hy = -0.26, cpit = 14, hz = 0.14, rfz = 0.6, rfy = 0, lfz = -0.4, lfy = 55, laz = 165, lr = 0.5}],
			[0.58, {}],
			[0.70, {raz = -100, rr = 0.46, rh = 1.35, baz = -150, bel = 20, cyaw = -64, hyaw = -40, hz = 0, hy = -0.12, rfz = -0.2, lfz = 0.3, lfy = 6, rfy = -45, spin = 0}],
			[0.82, {spin = 230, raz = 20, rr = 0.6, rh = 1.3, baz = 50, bel = 0, cyaw = 30, hyaw = 10, rfl = 0.12}],
			[0.96, {spin = 360, rfl = 0, raz = 70, rr = 0.36, rh = 1.05, baz = 170, bel = -6, cyaw = 58, hyaw = 34, hy = -0.32, cpit = 20, laz = 50, lr = 0.35, lh = 1.05}],
			[1.24, {hy = -0.38}],
			[1.34, {raz = -40, rr = 0.62, rh = 1.55, baz = -50, bel = 22, cyaw = -30, hyaw = -10, hy = -0.16, cpit = -2, rfz = 0.5, rfy = -5, lfz = -0.35, lfy = 40}],
			[1.44, {raz = -92, rr = 0.56, rh = 1.62, baz = -118, bel = 30, cyaw = -58}],
			[2.05, {raz = -94, rh = 1.55, bel = 24}]]},
	}}

const RAKSHASA := {
	name = "TIE LUO", full = "Tie Luo, the Iron Rakshasa", nimble = false, voice = 0.78, tint = Color(1.0, 0.42, 0.18), trail = Color(1.0, 0.62, 0.32), title = "The Iron Rakshasa", model = "rakshasa", weapon = "dao", hp = 1200.0, qi = 115.0, run = 3.9, walk = 2.3, sprint = 5.7,
	blade = [0.25, 1.24], gap = 0.24, radius = 0.44, armor = true, cost_azure = 25.0, cost_crimson = 40.0,
	stance = {hy = -0.08, hyaw = -22, cyaw = -26, cpit = 8, raz = -30, rr = 0.40, rh = 1.12, baz = -8, bel = 118, l2h = 1, laz = 20, lr = 0.4, lh = 1.0, lfx = 0.19, lfz = 0.24, lfy = 12, rfx = -0.21, rfz = -0.24, rfy = -48, look = 0.9},
	guard = {hy = -0.17, hyaw = -16, cyaw = -22, cpit = 10, raz = -22, rr = 0.46, rh = 1.12, baz = 80, bel = 38, l2h = 1, lfx = 0.2, lfz = 0.30, rfx = -0.22, rfz = -0.28, rfy = -45},
	sprint_pose = {hy = -0.14, hpit = 14, cpit = 28, cyaw = -30, hyaw = -10, raz = -92, rr = 0.42, rh = 0.88, baz = -160, bel = -12, l2h = 0, laz = 60, lr = 0.42, lh = 1.15},
	style = "Great blade.  Slow and heavy", rate = [0.4, 1.0, 0.8],
	show = {keys = [ # a full turn with the great blade, a slam, then up onto the shoulder
		[0.0, {spin = -350, raz = -40, rr = 0.55, rh = 1.15, baz = -60, bel = 4, cyaw = -40, hyaw = -20, hy = -0.24, cpit = 12, l2h = 1, look = 0}],
		[0.36, {spin = -90, raz = -10, baz = -10, cyaw = 0, hyaw = 0, hy = -0.12, crol = 10, lfl = 0.14}],
		[0.58, {spin = 0, raz = -20, rr = 0.36, rh = 1.85, baz = -10, bel = 120, cpit = -20, crol = 0, hy = 0.0, lfl = 0.12, lfz = 0.2}],
		[0.80, {raz = -4, rr = 0.60, rh = 0.95, baz = 4, bel = -14, cpit = 36, hy = -0.42, lfl = 0, lfz = 0.52, rfz = -0.38, look = 0.6}],
		[1.02, {hy = -0.44, cpit = 34}],
		[1.60, {raz = -26, rr = 0.42, rh = 1.16, baz = -14, bel = 112, cpit = -4, hy = -0.06, cyaw = -20, hyaw = -14, lfz = 0.26, rfz = -0.24, look = 0.9}]]},
	lock = {keys = [
		[0.0, {raz = -70, rr = 0.42, rh = 1.2, baz = -130, bel = 20, cyaw = -64, hyaw = -36, hy = -0.30, cpit = 14, l2h = 1}],
		[0.16, {raz = -78, baz = -160, cyaw = -84, hy = -0.40, lfl = 0.16, lfz = 0.4}],
		[0.36, {raz = 2, rr = 0.56, rh = 1.18, baz = 30, bel = 12, cyaw = 22, hyaw = 10, hy = -0.34, hz = 0.12, cpit = 16, lfl = 0, lfz = 0.60}],
		[0.60, {raz = 6, baz = 36}],
		[1.0, {raz = -16, rr = 0.46, rh = 1.18, baz = 74, bel = 44, cyaw = -12, hyaw = -10, hy = -0.20, hz = 0, cpit = 8, lfz = 0.32}]]},
	light = ["l1", "l2", "l3"], sprint_light = "h2", heavy = {neutral = "h1", early = "h2", late = "h3", sprint = "h2"},
	moves = {
		l1 = {dur = 1.0, cancel = 0.48, hits = [[0.23, 0.40, 72, 14, "light"]], go = [0.1, 0.36, 1.7], sfx = "swing_heavy", keys = [
			[0.0, {raz = -48, rr = 0.38, rh = 1.3, baz = -118, bel = 34, cyaw = -54, hyaw = -34, hy = -0.12, cpit = 4}],
			[0.17, {raz = -60, rr = 0.40, baz = -158, bel = 8, cyaw = -82, hyaw = -52, hy = -0.30, hz = -0.12, cpit = 18, crol = 12, lfl = 0.16, lfz = 0.4}],
			[0.30, {raz = -4, rr = 0.52, rh = 1.1, baz = -2, bel = -2, cyaw = 2, hyaw = -2, hy = -0.32, hz = 0.2, lfz = 0.66, lfl = 0, cpit = 20, crol = 0}],
			[0.39, {raz = 38, rr = 0.44, rh = 1.15, baz = 115, bel = 4, cyaw = 64, hyaw = 36, crol = -14, rfl = 0.14, rfz = 0.05}],
			[0.56, {raz = 28, rr = 0.36, rh = 1.62, baz = 215, bel = 45, cyaw = 36, hyaw = 20, cpit = -8, crol = 0, hy = -0.08, hz = 0.05, rfl = 0, rfz = 0.1, lfz = 0.4}],
			[1.0, {rest = 1}]]},
		l2 = {dur = 1.12, cancel = 0.60, armor = true, hits = [[0.35, 0.50, 78, 15, "light"]], go = [0.1, 0.42, 1.7], side = [0.1, 0.4, -0.4], sfx = "swing_heavy", keys = [
			[0.0, {raz = 34, rr = 0.42, rh = 1.2, baz = 135, bel = 8, cyaw = 54, hyaw = 30, hy = -0.18, spin = 0}],
			[0.13, {raz = 40, baz = 158, hy = -0.34, cpit = 20, crol = -10, rfl = 0.14, cyaw = 70, hyaw = 40}],
			[0.27, {spin = -150, raz = 10, rr = 0.53, rh = 1.15, baz = 40, bel = 0, rfl = 0.2, rfz = 0.2, lfl = 0.04, hy = -0.08, cyaw = 20, hyaw = 10, crol = 0, cpit = 8}],
			[0.39, {spin = -325, raz = -10, baz = -10, cyaw = -8, hyaw = 0, hy = -0.30, rfl = 0, rfz = 0.55, lfz = -0.3, lfl = 0, cpit = 18}],
			[0.49, {spin = -360, raz = -54, rr = 0.46, rh = 1.3, baz = -112, bel = 16, cyaw = -60, hyaw = -30, crol = 12, hy = -0.22}],
			[0.68, {raz = -46, rr = 0.38, baz = -185, rh = 1.55, bel = 55, crol = 0, cpit = -4, rfz = 0.2, lfz = 0.1}],
			[1.12, {rest = 1}]]},
		l3 = {dur = 1.42, cancel = 0.92, armor = true, hits = [[0.20, 0.33, 44, 10, "light", "rf"], [0.56, 0.70, 112, 23, "knock"]], go = [0.1, 0.62, 2.1], sfx = "swing_heavy", quake = 0.3, keys = [
			[0.0, {raz = -30, rr = 0.36, rh = 1.35, baz = -30, bel = 100, cyaw = -30, hyaw = -18, hy = -0.14}],
			[0.15, {rfl = 0.55, rfz = 0.25, hy = -0.02, cpit = 8, hz = 0.05, cyaw = -20}],
			[0.26, {rfz = 0.86, rfl = 0.66, rfx = -0.06, hyaw = 12, hpit = -14, cpit = -24, hz = 0.14}],
			[0.37, {rfl = 0.06, rfz = 0.5, hy = -0.26, cpit = 12, hpit = 0}],
			[0.50, {raz = -8, rr = 0.26, rh = 1.92, baz = 0, bel = 152, cyaw = -4, hyaw = 0, cpit = -24, air = 0.42, rfx = -0.2, rfl = 0.2, lfl = 0.42, lfz = 0.15, rfz = -0.1, hy = 0.02}],
			[0.63, {air = 0, raz = 0, rr = 0.54, rh = 1.0, bel = -8, cpit = 40, hpit = 12, hy = -0.38, lfz = 0.6, lfl = 0, rfz = -0.38, rfl = 0, hz = 0.12}],
			[0.71, {rh = 0.74, bel = -24, cpit = 48, hy = -0.46}],
			[0.98, {rh = 1.0, bel = 10, raz = 24, baz = 80, cpit = 22, hpit = 4, hy = -0.28, cyaw = 34, hyaw = 14}],
			[1.42, {rest = 1}]]},
		h1 = {dur = 1.55, cancel = 1.06, hold = 0.36, armor = true, hits = [[0.50, 0.66, 135, 30, "heavy"], [0.78, 0.92, 50, 10, "light"]], go = [0.38, 0.84, 3.2], sfx = "swing_heavy", quake = 0.3, keys = [
			[0.0, {raz = -50, rr = 0.38, rh = 1.2, baz = -100, bel = 20, cyaw = -50, hyaw = -34, hy = -0.14, spin = 0}],
			[0.34, {raz = -78, rr = 0.42, rh = 0.98, baz = -170, bel = -6, cyaw = -92, hyaw = -62, hy = -0.44, hz = -0.16, cpit = 26, crol = 14, lfz = 0.4, rfz = -0.4}],
			[0.46, {raz = -82, hy = -0.46, lfl = 0.14, lfz = 0.5}],
			[0.57, {raz = -4, rr = 0.55, rh = 1.12, baz = 4, bel = 2, cyaw = 10, hyaw = 0, hy = -0.34, hz = 0.2, lfz = 0.68, lfl = 0, cpit = 20, crol = 0}],
			[0.67, {spin = 60, raz = 34, rr = 0.5, rh = 1.2, baz = 90, bel = 6, cyaw = 56, hyaw = 30, rfl = 0.2, rfz = 0.1, hy = -0.14}],
			[0.84, {spin = 330, raz = 20, rr = 0.54, baz = 50, bel = 10, cyaw = 30, rfl = 0.05, rfz = 0.3, lfl = 0.12, lfz = 0.1}],
			[0.96, {spin = 360, raz = 40, rr = 0.42, rh = 1.5, baz = 140, bel = 40, cyaw = 50, hyaw = 24, hy = -0.26, lfl = 0, lfz = 0.45, rfz = -0.3, rfl = 0}],
			[1.18, {raz = 20, baz = 240, bel = 60, rh = 1.55, cyaw = 14, hy = -0.12}],
			[1.55, {rest = 1}]]},
		h2 = {dur = 1.22, cancel = 0.78, hold = 0.15, armor = true, hits = [[0.26, 0.43, 105, 22, "launch"]], go = [0.08, 0.36, 2.0], sfx = "swing_heavy", keys = [
			[0.0, {raz = -60, rr = 0.42, rh = 0.88, baz = -150, bel = -22, cyaw = -60, hyaw = -38, hy = -0.3, cpit = 24}],
			[0.20, {raz = -66, rh = 0.80, bel = -26, hy = -0.46, cyaw = -78, hyaw = -48, cpit = 34, crol = 12, lfl = 0.1, lfz = 0.4}],
			[0.33, {raz = -4, rr = 0.55, rh = 1.12, baz = 2, bel = 20, cyaw = 4, hyaw = 0, hy = -0.16, cpit = 4, crol = 0, lfz = 0.58, lfl = 0, hz = 0.18}],
			[0.43, {raz = 10, rr = 0.36, rh = 1.88, baz = 14, bel = 108, cyaw = 30, hyaw = 16, air = 0.36, hy = 0.02, cpit = -24, rfl = 0.45, rfz = 0.1, lfl = 0.1, lfz = 0.1}],
			[0.58, {air = 0.30, bel = 165, rh = 1.8}],
			[0.76, {air = 0, hy = -0.32, cpit = 20, rfl = 0, lfl = 0, lfz = 0.4, rfz = -0.36, bel = 270, rr = 0.46, rh = 1.05, raz = -20, cyaw = -16, hyaw = -10}],
			[1.22, {rest = 1}]]},
		h3 = {dur = 1.6, cancel = 1.10, hold = 0.08, armor = true, hits = [[0.18, 0.34, 50, 10, "light"], [0.42, 0.56, 50, 10, "light"], [0.66, 0.84, 115, 24, "knock"]], go = [0.1, 0.76, 3.4], sfx = "swing_heavy", quake = 0.3, keys = [
			[0.0, {raz = -50, rr = 0.42, rh = 1.15, baz = -120, bel = 6, cyaw = -54, hyaw = -30, hy = -0.22, spin = 0, cpit = 10}],
			[0.15, {raz = -44, rr = 0.52, baz = -90, spin = 15, lfl = 0.12, hy = -0.32, cpit = 20}],
			[0.36, {raz = -10, rr = 0.55, rh = 1.0, baz = -10, bel = -8, spin = 270, cyaw = -10, hyaw = -6, hy = -0.20, crol = 12, rfl = 0.16, lfl = 0, cpit = 10, look = 0.3}],
			[0.58, {spin = 560, raz = -14, baz = -20, rh = 1.35, bel = 14, crol = -10, rfl = 0.06, lfl = 0.2, air = 0.16, hy = -0.04}],
			[0.76, {spin = 720, air = 0, raz = 8, rr = 0.55, rh = 1.05, baz = 20, bel = -10, cyaw = 20, hyaw = 6, hy = -0.38, crol = 0, lfl = 0, rfl = 0, lfz = 0.6, rfz = -0.42, hz = 0.16, cpit = 26, look = 0.9}],
			[0.88, {raz = 42, rr = 0.44, baz = 130, rh = 1.1, cyaw = 70, hyaw = 34, crol = -12}],
			[1.14, {raz = 24, rr = 0.36, baz = 225, rh = 1.55, bel = 50, cyaw = 26, hyaw = 12, cpit = 0, crol = 0, hy = -0.16, rfz = -0.1}],
			[1.6, {rest = 1}]]},
		azure = {dur = 1.62, cancel = 1.16, type = "azure", armor = true, hits = [[0.73, 0.90, 140, 30, "launch"]], go = [0.50, 0.80, 5.6], sfx = "swing_heavy", glint = 0.08, track = 0.62, keys = [
			[0.0, {raz = -60, rr = 0.42, rh = 0.95, baz = -140, bel = -10, cyaw = -56, hyaw = -34, hy = -0.22, l2h = 1, spin = 0}],
			[0.34, {raz = -88, rr = 0.46, rh = 0.80, baz = -168, bel = -22, cyaw = -90, hyaw = -56, hy = -0.50, cpit = 36, hpit = 8, crol = 12, lfz = 0.42, rfz = -0.4, l2h = 0, laz = 14, lr = 0.55, lh = 1.1}],
			[0.49, {hy = -0.54, hz = -0.12}],
			[0.58, {raz = -86, bel = -26, hy = -0.36, hz = 0.2, rfz = 0.55, rfl = 0.1, lfz = -0.4, cpit = 40}],
			[0.68, {raz = -80, lfz = 0.6, lfl = 0.08, rfz = -0.45, rfl = 0, l2h = 0.6}],
			[0.77, {raz = -4, rr = 0.55, rh = 1.10, baz = 2, bel = 14, cyaw = 6, hyaw = 0, hy = -0.2, cpit = 6, hpit = 0, crol = 0, l2h = 1, lfl = 0, hz = 0.14}],
			[0.89, {raz = 12, rr = 0.36, rh = 1.9, baz = 14, bel = 112, cyaw = 30, hyaw = 16, cpit = -26, air = 0.5, hy = 0.03, rfl = 0.5, rfz = 0.1, lfl = 0.12, lfz = 0}],
			[1.02, {air = 0.42, spin = 200, bel = 160}],
			[1.16, {air = 0, spin = 360, hy = -0.36, cpit = 22, rfl = 0, lfl = 0, lfz = 0.42, rfz = -0.38, bel = 250, rr = 0.46, rh = 1.1, raz = -20, cyaw = -20}],
			[1.62, {rest = 1}]]},
		crimson = {dur = 2.0, cancel = 1.5, type = "crimson", armor = true, hits = [[0.86, 0.98, 190, 45, "knock"]], area = [0.95, 2.5, 120, 30], go = [0.50, 0.92, 5.0], sfx = "swing_heavy", glint = 0.08, track = 0.76, quake = 0.9, keys = [
			[0.0, {raz = -30, rr = 0.36, rh = 1.4, baz = 0, bel = 100, cyaw = -20, hyaw = -14, hy = -0.2, l2h = 1, spin = 0}],
			[0.40, {raz = -50, rr = 0.36, rh = 1.1, baz = -140, bel = 30, cyaw = -70, hyaw = -40, hy = -0.54, cpit = 30, hpit = 6, crol = 10, lfz = 0.32, rfz = -0.32}],
			[0.50, {hy = -0.56}],
			[0.66, {air = 1.15, spin = 230, hy = 0.05, lfl = 0.4, rfl = 0.6, lfz = 0.15, rfz = -0.25, raz = -14, baz = 0, rh = 1.9, rr = 0.26, bel = 120, cyaw = -10, hyaw = 0, cpit = -14, crol = 0, look = 0.2}],
			[0.82, {air = 1.10, spin = 360, rh = 1.98, bel = 162, cpit = -32, hpit = -12, rfl = 0.75, rfz = -0.45, look = 0.9}],
			[0.95, {air = 0, hy = -0.38, lfl = 0, rfl = 0, raz = 0, rr = 0.54, rh = 0.92, bel = -12, cpit = 44, hpit = 14, lfz = 0.56, rfz = -0.44}],
			[1.05, {hy = -0.54, rh = 0.64, bel = -24, cpit = 54}],
			[1.45, {rh = 0.8, bel = -10, hy = -0.44, cpit = 40, raz = 10, baz = 30}],
			[2.0, {rest = 1}]]},
		edge = {dur = 1.2, cancel = 0.80, hits = [], proj = [0.46, "wave"], sfx = "swing_heavy", quake = 0.4, keys = [
			[0.0, {raz = -50, rr = 0.42, rh = 1.3, baz = -60, bel = 100, cyaw = -44, hyaw = -24, hy = -0.2, spin = 0}],
			[0.20, {spin = 100, raz = -40, rh = 1.2, baz = -120, bel = 30, hy = -0.3, rfl = 0.15, cpit = 14}],
			[0.35, {spin = 330, raz = -20, rr = 0.34, rh = 1.86, baz = -20, bel = 125, cyaw = -30, cpit = -18, hy = -0.02, rfl = 0.05, lfl = 0.25}],
			[0.47, {spin = 360, raz = 6, rr = 0.54, rh = 0.82, baz = 10, bel = -22, cyaw = 14, hyaw = 2, cpit = 42, hpit = 8, hy = -0.42, lfl = 0, rfl = 0, lfz = 0.55, rfz = -0.38}],
			[0.78, {rh = 0.95, bel = 0, raz = 24, baz = 80, hy = -0.3, cpit = 24}],
			[1.2, {rest = 1}]]},
		a1 = {dur = 0.8, cancel = 0.50, aerial = 1.6, hits = [[0.18, 0.36, 78, 15, "light"]], go = [0.0, 0.34, 1.6], sfx = "swing_heavy", keys = [
			[0.0, {raz = -50, rr = 0.42, rh = 1.4, baz = -140, bel = 20, cyaw = -60, hyaw = -30, spin = 0, lfl = 0.35, rfl = 0.45, lfz = 0.2, rfz = -0.2, cpit = 10}],
			[0.14, {raz = -58, baz = -165, cyaw = -80, flip = 10}],
			[0.28, {raz = 0, rr = 0.54, rh = 1.1, baz = 10, bel = -20, cyaw = 14, hyaw = 6, cpit = 28, flip = 20, spin = 30}],
			[0.40, {raz = 38, rr = 0.44, baz = 125, bel = -10, cyaw = 60, hyaw = 28, spin = 10, flip = 4}],
			[0.8, {raz = 24, baz = 215, rh = 1.5, bel = 40, flip = 0, spin = 0, cyaw = 30}]]},
		a2 = {dur = 1.25, cancel = 0.86, aerial = 2.6, plunge = 0.24, hits = [[0.28, 0.54, 125, 26, "knock"]], go = [0.0, 0.40, 2.0], sfx = "swing_heavy", quake = 0.6, keys = [
			[0.0, {raz = -14, rr = 0.28, rh = 1.8, baz = 0, bel = 130, cpit = -14, lfl = 0.45, rfl = 0.4, lfz = 0.15, rfz = -0.2}],
			[0.22, {rh = 1.96, bel = 160, cpit = -28, hpit = -10, lfl = 0.55, rfl = 0.6, rfz = -0.4}],
			[0.38, {raz = 0, rr = 0.54, rh = 1.0, bel = -10, cpit = 42, hpit = 14, hy = -0.36, lfl = 0, rfl = 0, lfz = 0.55, rfz = -0.42}],
			[0.48, {rh = 0.68, bel = -24, hy = -0.50, cpit = 50}],
			[0.84, {rh = 0.95, bel = 0, raz = 20, baz = 60, hy = -0.34, cpit = 28, hpit = 4}],
			[1.25, {rest = 1}]]},
		surge = {dur = 0.9, cancel = 0.70, armor = true, hits = [], surge = 0.38, sfx = "swing_heavy", quake = 0.6, keys = [
			[0.0, {hy = -0.2, cpit = 10}],
			[0.22, {rfl = 0.5, rfz = 0.3, hy = 0.0, raz = -20, rr = 0.34, rh = 1.5, baz = 0, bel = 100, cpit = -16, crol = 10}],
			[0.37, {rfl = 0, rfz = 0.3, lfz = -0.2, hy = -0.46, cpit = 34, rh = 1.0, crol = 0, l2h = 0, raz = -80, rr = 0.5, baz = -90, bel = 10, laz = 80, lr = 0.6, lh = 1.0}],
			[0.52, {cpit = -20, hy = -0.30, rh = 1.3, lh = 1.4, bel = 30}],
			[0.9, {rest = 1}]]},
		grab = {dur = 1.04, cancel = 0.98, grab = [0.33, 0.45, 1.75], hits = [], go = [0.12, 0.38, 1.4], track = 0.28, sfx = "swing_heavy", keys = [
			[0.0, {l2h = 0, raz = -96, rr = 0.46, rh = 0.95, baz = -150, bel = -8, laz = 70, lr = 0.40, lh = 1.2, cyaw = 30, hyaw = 16, hy = -0.2, cpit = 8}],
			[0.18, {laz = 110, lr = 0.56, lh = 1.45, cyaw = 62, hyaw = 34, hy = -0.36, cpit = 12, crol = -8, lfl = 0.16, lfz = 0.4}],
			[0.34, {laz = 6, lr = 0.74, lh = 1.40, cyaw = -36, hyaw = -22, hy = -0.26, hz = 0.2, cpit = 18, crol = 6, lfl = 0, lfz = 0.70, rfz = -0.4}],
			[0.47, {laz = -34, lr = 0.56, lh = 1.10, cyaw = -62, hy = -0.36, cpit = 26}],
			[0.68, {laz = -60, lr = 0.44, lh = 0.95, hy = -0.38}],
			[1.04, {rest = 1}]]},
		throw = {dur = 1.50, cancel = 1.34, exec = [[0.24, 20, "light"], [0.80, 90, "knock"]], carry = 1.0, turn = [0.34, 0.68, 180], lift = [[0.0, 0.0], [0.20, 0.0], [0.46, 0.85], [0.62, 0.95], [0.80, 0.0]], quake = 0.4, hits = [], sfx = "swing_heavy", keys = [
			[0.0, {l2h = 0, laz = 0, lr = 0.66, lh = 1.38, raz = -96, rr = 0.50, rh = 0.95, baz = -150, bel = -8, cyaw = -30, hyaw = -16, hy = -0.24, cpit = 12, lfz = 0.5, rfz = -0.36}],
			[0.16, {lr = 0.48, lh = 1.10, hy = -0.44, cpit = 26, cyaw = -20}],
			[0.46, {lr = 0.50, lh = 2.05, hy = 0.0, cpit = -22, cyaw = 8, hyaw = 4, lfz = 0.24, rfz = -0.24, raz = -110, rh = 1.2, bel = 10}],
			[0.64, {lh = 2.12, lr = 0.40, cpit = -30, hy = 0.02, lfl = 0.2, lfz = 0.3}],
			[0.80, {lh = 0.70, lr = 0.74, laz = -4, cpit = 48, hpit = 10, hy = -0.50, cyaw = -30, lfl = 0, lfz = 0.68, rfz = -0.44}],
			[0.98, {lh = 0.60, hy = -0.54}],
			[1.50, {rest = 1}]]},
		execute = {dur = 2.35, cancel = 2.3, exec = [[0.46, 90, "light"], [1.02, 90, "launch"], [1.66, 260, "knock"]], hits = [], go = [0.3, 0.46, 0.4], sfx = "swing_heavy", quake = 1.0, keys = [
			[0.0, {raz = -50, rr = 0.40, rh = 1.25, baz = -120, bel = 24, cyaw = -58, hyaw = -36, hy = -0.16}],
			[0.36, {raz = -62, baz = -156, cyaw = -78, hy = -0.24}],
			[0.48, {raz = -2, rr = 0.52, rh = 1.12, baz = 2, bel = 0, cyaw = 6, hyaw = 0, lfz = 0.5}],
			[0.58, {raz = 40, rr = 0.42, baz = 126, bel = -8, cyaw = 58, hyaw = 28}],
			[0.84, {raz = -20, rr = 0.46, rh = 0.82, baz = -20, bel = -40, cyaw = -10, hyaw = -6, cpit = 26, hy = -0.32}],
			[1.02, {raz = 0, rr = 0.52, rh = 1.15, baz = 0, bel = 24, cyaw = 0, cpit = 0, hy = -0.1}],
			[1.14, {raz = 4, rr = 0.30, rh = 1.92, bel = 130, cpit = -16, hy = 0.02}],
			[1.52, {rh = 1.98, bel = 150, cpit = -20}],
			[1.66, {raz = 0, rr = 0.54, rh = 0.9, bel = -12, cpit = 44, hpit = 14, hy = -0.38, lfz = 0.55, rfz = -0.4}],
			[1.74, {rh = 0.66, bel = -22, hy = -0.46}],
			[2.35, {}]]},
	}}

## Two short blades: less reach and lighter blows than the others, but the fastest hands and the longest strings.
## Spins carry the blades around with the arms held wide, so left and right strike in turn.
const SWALLOW := {
	name = "YAN SHUANG", full = "Yan Shuang, the Frost Swallow", title = "The Frost Swallow", model = "swallow", weapon = "yan", dual = true, nimble = true, voice = 1.12, tint = Color(0.35, 1.0, 0.92), trail = Color(0.38, 0.80, 0.77),
	hp = 890.0, qi = 100.0, run = 5.0, walk = 3.1, sprint = 7.2, blade = [0.09, 0.75], gap = 0.09, radius = 0.34, armor = false, cost_azure = 25.0, cost_crimson = 40.0,
	stance = {hy = -0.13, hyaw = 26, cyaw = 30, cpit = 9, raz = -6, rr = 0.45, rh = 1.10, baz = 8, bel = 12, laz = 84, lr = 0.40, lh = 1.50, lbaz = 24, lbel = 34, lfx = 0.14, lfz = -0.24, lfy = 46, rfx = -0.12, rfz = 0.27, rfy = -6, look = 0.9},
	guard = {hy = -0.17, hyaw = 6, cyaw = 4, cpit = 8, raz = 8, rr = 0.44, rh = 1.18, baz = 48, bel = 46, laz = -8, lr = 0.38, lh = 1.24, lbaz = -48, lbel = 46, lfx = 0.14, lfz = -0.24, rfx = -0.13, rfz = 0.28},
	sprint_pose = {hy = -0.14, hpit = 18, cpit = 38, cyaw = 0, hyaw = 0, raz = -132, rr = 0.46, rh = 0.98, baz = -165, bel = 6, laz = 132, lr = 0.46, lh = 0.98, lbaz = 165, lbel = 6},
	style = "Twin sabers.  Fast, short reach", rate = [1.0, 0.5, 0.45],
	show = {keys = [ # drops in spinning with both blades out, crosses them, opens like wings
		[0.0, {spin = -700, air = 0.60, raz = -84, rr = 0.58, rh = 1.35, baz = -88, bel = 6, both = 1, cyaw = 0, hyaw = 0, hy = 0.04, lfl = 0.4, rfl = 0.45, lfz = 0.05, rfz = -0.1, look = 0}],
		[0.46, {spin = 0, air = 0, lfl = 0, rfl = 0, hy = -0.48, cpit = 26, raz = -100, rr = 0.56, rh = 1.05, baz = -136, bel = 18, both = 1, lfx = 0.2, lfz = -0.40, rfz = 0.44}],
		[0.72, {raz = 14, rr = 0.50, rh = 1.34, baz = 40, bel = 44, both = 1, hy = -0.26, cpit = 8, look = 0.6}],
		[0.98, {raz = -76, rr = 0.55, rh = 1.44, baz = -100, bel = 30, both = 1, cpit = -14, hy = -0.10}],
		[1.55, {raz = -26, rr = 0.46, rh = 1.04, baz = -30, bel = -28, laz = 78, lr = 0.44, lh = 1.52, lbaz = 30, lbel = 40, cyaw = 16, hyaw = 14, hy = -0.12, cpit = 2, lfz = -0.20, rfz = 0.24, look = 0.9}]]},
	lock = {keys = [
		[0.0, {raz = -88, rr = 0.50, rh = 1.5, baz = -120, bel = 34, both = 1, cyaw = 0, hyaw = 0, cpit = -12, hy = -0.12}],
		[0.12, {raz = -96, both = 1, hy = -0.30, rfl = 0.1, rfz = 0.36}],
		[0.28, {raz = 12, rr = 0.58, rh = 1.30, baz = 34, bel = 30, both = 1, cpit = 16, hy = -0.32, hz = 0.12, rfl = 0, rfz = 0.54}],
		[0.55, {raz = 14, baz = 38, both = 1}],
		[0.95, {raz = 4, rr = 0.44, rh = 1.26, baz = 40, bel = 52, both = 1, cpit = 4, hy = -0.18, hz = 0, rfz = 0.32}]]},
	light = ["l1", "l2", "l3", "l4", "l5"], sprint_light = "l6", heavy = {neutral = "h1", early = "h2", late = "h3", sprint = "l6"},
	moves = {
		l1 = {dur = 0.66, cancel = 0.31, hits = [[0.08, 0.18, 23, 5, "light"], [0.20, 0.31, 23, 5, "light", "l"]], go = [0.02, 0.26, 1.4], sfx = "swing1", keys = [
			[0.0, {raz = -74, rr = 0.42, rh = 1.58, baz = -125, bel = 42, cyaw = -34, hyaw = -20, cpit = 2, crol = -8, hy = -0.12, laz = 74, lr = 0.40, lh = 1.40, lbaz = 110, lbel = 30, spin = 0}],
			[0.06, {cyaw = -40, rfl = 0.10, rfz = 0.36}],
			[0.13, {raz = -2, rr = 0.61, rh = 1.18, baz = 2, bel = -4, cyaw = 14, hyaw = 8, cpit = 18, crol = 0, hy = -0.24, hz = 0.14, rfz = 0.54, rfl = 0, lfz = -0.30, laz = 86, lh = 1.52, lbaz = 135, lbel = 34}],
			[0.19, {raz = 46, rr = 0.46, rh = 0.90, baz = 108, bel = -24, cyaw = 48, hyaw = 24, crol = 10, laz = 70, lbaz = 90}],
			[0.25, {raz = 40, rr = 0.36, rh = 1.10, baz = 165, bel = 10, laz = 4, lr = 0.61, lh = 1.20, lbaz = 0, lbel = -2, cyaw = 0, hyaw = -4, crol = 0, hz = 0.18, lfl = 0.10, lfz = 0.0}],
			[0.32, {raz = 0, rr = 0.36, rh = 1.50, baz = 225, bel = 40, laz = -46, lr = 0.46, lh = 0.92, lbaz = -106, lbel = -22, cyaw = -44, hyaw = -24, crol = -10, lfl = 0, lfz = 0.12}],
			[0.44, {raz = -50, rr = 0.42, baz = 285, laz = -20, lr = 0.36, lh = 1.35, lbaz = -200, lbel = 30, cyaw = -20, crol = 0}],
			[0.66, {rest = 1}]]},
		l2 = {dur = 0.70, cancel = 0.38, hits = [[0.10, 0.21, 25, 5, "light"], [0.24, 0.36, 25, 5, "light", "l"]], go = [0.02, 0.32, 1.4], sfx = "swing2", keys = [
			[0.0, {spin = -20, raz = -84, rr = 0.50, rh = 1.05, baz = -100, bel = -6, laz = 84, lr = 0.50, lh = 1.35, lbaz = 100, lbel = 10, cyaw = -16, hyaw = -10, hy = -0.30, cpit = 14, crol = 6}],
			[0.08, {spin = 36, hy = -0.34, lfl = 0.10}],
			[0.16, {spin = 100, raz = -82, rr = 0.60, baz = -88, bel = 0, laz = 82, lr = 0.60, lbaz = 88, lbel = 4, hy = -0.20, cpit = 8, lfl = 0.12, rfl = 0.02}],
			[0.30, {spin = 292, rh = 1.28, lh = 1.18, hy = -0.12, lfl = 0.02, rfl = 0.12, crol = -8}],
			[0.40, {spin = 372, raz = -70, rr = 0.50, baz = -120, bel = 24, laz = 60, lr = 0.48, lbaz = 60, hy = -0.22, rfl = 0, lfl = 0, crol = 0}],
			[0.70, {rest = 1}]]},
		l3 = {dur = 0.80, cancel = 0.50, hits = [[0.11, 0.23, 28, 6, "light", "b"], [0.33, 0.45, 32, 7, "light", "b"]], go = [0.02, 0.40, 1.5], sfx = "swing2", keys = [
			[0.0, {raz = -92, rr = 0.48, rh = 1.60, baz = -130, bel = 36, both = 1, cyaw = 0, hyaw = 0, cpit = -14, hy = -0.04, spin = 0, lfz = -0.16, rfz = 0.16}],
			[0.08, {cpit = -18, hy = -0.02, lfl = 0.12, lfz = 0.2}],
			[0.17, {raz = 0, rr = 0.58, rh = 1.14, baz = 4, bel = -4, both = 1, cpit = 26, hy = -0.30, hz = 0.18, lfl = 0, lfz = 0.52, rfz = -0.34, lfy = 0, rfy = -40}],
			[0.24, {raz = 30, rr = 0.44, rh = 0.98, baz = 74, bel = -16, both = 1, cpit = 34, hy = -0.36}],
			[0.31, {raz = 26, rr = 0.48, rh = 1.08, baz = 60, bel = 0, both = 1, rfl = 0.1}],
			[0.38, {raz = -8, rr = 0.61, rh = 1.24, baz = -4, bel = 6, both = 1, cpit = 6, hy = -0.16, rfz = 0.30, hz = 0.2}],
			[0.46, {raz = -84, rr = 0.55, rh = 1.42, baz = -104, bel = 18, both = 1, cpit = -20, hy = -0.08, rfl = 0, rfz = 0.46, lfz = -0.1, lfy = 40}],
			[0.80, {rest = 1}]]},
		l4 = {dur = 0.98, cancel = 0.66, hits = [[0.14, 0.28, 27, 6, "light", "b"], [0.44, 0.60, 46, 10, "light", "b"]], go = [0.06, 0.52, 2.2], sfx = "swing_heavy", keys = [
			[0.0, {raz = -34, rr = 0.42, rh = 1.62, baz = -20, bel = 110, both = 1, cyaw = 0, hyaw = 0, cpit = -14, hy = -0.26, flip = 0, spin = 0}],
			[0.10, {hy = -0.36, cpit = 4, bel = 90}],
			[0.21, {air = 0.40, flip = 60, hy = 0.05, raz = -14, rr = 0.60, rh = 1.25, baz = -6, bel = 0, both = 1, cpit = 18, lfx = 0.12, lfz = 0.1, lfl = 0.35, rfx = -0.12, rfz = 0.0, rfl = 0.45, look = 0.1}],
			[0.34, {air = 0.58, flip = 205, raz = -40, baz = -50, bel = 50, rh = 1.55, both = 1, lfl = 0.5, rfl = 0.5}],
			[0.46, {air = 0.24, flip = 326, raz = -16, rr = 0.52, rh = 1.62, baz = -8, bel = 60, both = 1, lfl = 0.15, rfl = 0.1, rfz = 0.3, lfz = -0.1}],
			[0.55, {air = 0, flip = 360, raz = -4, rr = 0.61, rh = 1.0, baz = 0, bel = -12, both = 1, cpit = 34, hy = -0.36, rfz = 0.54, rfl = 0, lfz = -0.4, lfl = 0, hz = 0.12, look = 0.9}],
			[0.63, {raz = 24, rr = 0.46, rh = 0.80, baz = 60, bel = -30, both = 1, cpit = 40, hy = -0.42}],
			[0.98, {rest = 1}]]},
		l5 = {dur = 1.30, cancel = 0.92, hits = [[0.07, 0.14, 15, 3, "light"], [0.17, 0.24, 15, 3, "light", "l"], [0.27, 0.34, 15, 3, "light"], [0.37, 0.44, 15, 3, "light", "l"], [0.62, 0.78, 74, 15, "knock", "b"]], go = [0.02, 0.70, 2.6], sfx = "swing2", quake = 0.12, keys = [
			[0.0, {raz = -40, rr = 0.34, rh = 1.30, baz = 0, bel = 4, laz = 40, lr = 0.36, lh = 1.40, lbaz = 0, lbel = 4, cyaw = -30, hyaw = -14, cpit = 10, hy = -0.18, spin = 0}],
			[0.10, {raz = -5, rr = 0.76, cyaw = 34, hyaw = 16, rfz = 0.46, rfl = 0, laz = 44, lr = 0.34}],
			[0.20, {raz = -40, rr = 0.36, rh = 1.05, laz = 5, lr = 0.76, lh = 1.34, cyaw = -36, hyaw = -16, lfz = 0.10, lfl = 0.06, hy = -0.22}],
			[0.30, {raz = -5, rr = 0.76, rh = 1.12, laz = 40, lr = 0.34, lh = 1.10, cyaw = 36, hyaw = 16, lfz = 0.44, lfl = 0, rfz = 0.05, hy = -0.26, cpit = 16}],
			[0.40, {raz = -46, rr = 0.38, rh = 1.30, laz = 5, lr = 0.76, lh = 1.14, cyaw = -36, hyaw = -16, rfz = 0.4, lfz = 0.0}],
			[0.50, {raz = -78, rr = 0.48, rh = 1.10, baz = -90, bel = -8, both = 1, cyaw = -20, hyaw = -14, spin = -30, hy = -0.42, cpit = 24}],
			[0.62, {spin = 170, air = 0.34, hy = 0.04, raz = -80, rr = 0.60, rh = 1.30, baz = -86, bel = 6, both = 1, cyaw = 0, hyaw = 0, cpit = 4, crol = 10, lfl = 0.35, rfl = 0.45, lfz = -0.1, rfz = -0.2, look = 0.3}],
			[0.76, {spin = 560, air = 0.20, crol = -6, lfl = 0.2, rfl = 0.2}],
			[0.88, {spin = 720, air = 0, hy = -0.44, cpit = 24, crol = 0, lfl = 0, rfl = 0, rfz = 0.5, lfz = -0.44, lfx = 0.2, raz = -96, rr = 0.54, rh = 1.05, baz = -126, bel = 20, both = 1, look = 0.9}],
			[1.30, {rest = 1}]]},
		l6 = {dur = 0.94, cancel = 0.58, hits = [[0.14, 0.32, 40, 8, "light", "b"], [0.40, 0.52, 40, 8, "light", "l"]], go = [0.03, 0.30, 3.5], sfx = "swing1", keys = [
			[0.0, {raz = -110, rr = 0.46, rh = 0.95, baz = -150, bel = 0, both = 1, cpit = 40, hpit = 14, cyaw = 0, hyaw = 0, hy = -0.34, spin = 0}],
			[0.10, {raz = -80, baz = -80, both = 1, hy = -0.50, rfz = 0.5, lfz = -0.3}],
			[0.21, {raz = 6, rr = 0.60, rh = 0.98, baz = 10, bel = 4, both = 1, hy = -0.56, cpit = 28, hpit = 0, rfz = 0.80, lfz = -0.44, lfy = 60, hz = 0.12}],
			[0.31, {raz = 44, rr = 0.44, baz = 96, both = 1, spin = 20, hy = -0.44}],
			[0.40, {spin = 200, raz = -70, rr = 0.48, rh = 1.2, baz = -100, laz = 78, lr = 0.56, lh = 1.30, lbaz = 84, lbel = 6, hy = -0.10, air = 0.10, lfl = 0.2, lfz = 0, rfz = 0.1, lfy = 20, cpit = 6}],
			[0.52, {spin = 340, lh = 1.45, lbel = 20, air = 0.0, lfl = 0, lfz = -0.2, rfz = 0.3, hy = -0.16}],
			[0.62, {spin = 372, laz = 40, lbaz = 20}],
			[0.94, {rest = 1}]]},
		h1 = {dur = 1.04, cancel = 0.66, hold = 0.12, hits = [[0.36, 0.51, 104, 23, "heavy", "b"]], go = [0.12, 0.44, 2.8], sfx = "swing_heavy", quake = 0.14, keys = [
			[0.0, {raz = -50, rr = 0.44, rh = 0.95, baz = -140, bel = -20, both = 1, cyaw = 0, hyaw = 0, cpit = 20, hy = -0.34, spin = 0}],
			[0.12, {raz = -64, rh = 0.88, baz = -165, both = 1, hy = -0.46, cpit = 30, lfz = -0.3, rfz = 0.3}],
			[0.24, {air = 0.62, spin = 220, hy = 0.06, raz = -60, rr = 0.50, rh = 1.60, baz = -70, bel = 50, both = 1, cpit = -10, lfl = 0.45, rfl = 0.3, lfz = -0.15, rfz = 0.1, look = 0.3}],
			[0.35, {air = 0.50, spin = 360, raz = -26, rr = 0.36, rh = 1.90, baz = -10, bel = 125, both = 1, cpit = -26, hpit = -8, rfl = 0.5, look = 0.9}],
			[0.45, {air = 0, raz = -4, rr = 0.61, rh = 1.02, baz = 0, bel = -8, both = 1, cpit = 38, hpit = 8, hy = -0.40, rfz = 0.60, rfl = 0, lfz = -0.42, lfl = 0, hz = 0.12}],
			[0.53, {raz = 28, rr = 0.46, rh = 0.76, baz = 66, bel = -26, both = 1, cpit = 44, hy = -0.46}],
			[0.72, {raz = 20, rh = 1.0, baz = 100, bel = 10, both = 1, cpit = 22, hpit = 0, hy = -0.30}],
			[1.04, {rest = 1}]]},
		h2 = {dur = 1.06, cancel = 0.64, hold = 0.07, hits = [[0.15, 0.29, 26, 6, "light"], [0.36, 0.49, 66, 14, "launch", "b"]], go = [0.04, 0.44, 1.6], sfx = "swing_heavy", keys = [
			[0.0, {spin = -30, raz = -84, rr = 0.52, rh = 0.80, baz = -96, bel = -10, laz = 84, lr = 0.50, lh = 0.90, lbaz = 110, lbel = -6, cyaw = -10, hyaw = -10, hy = -0.44, cpit = 24}],
			[0.10, {spin = 20, hy = -0.56, lfz = -0.1, lfx = 0.3}],
			[0.21, {spin = 92, rr = 0.60, rh = 0.66, baz = -88, bel = -10, hy = -0.58}],
			[0.33, {spin = 330, raz = -30, rr = 0.46, rh = 0.66, baz = -30, bel = -40, both = 1, cyaw = 0, hyaw = 0, hy = -0.50, cpit = 34, lfx = 0.14, lfz = -0.3, rfz = 0.45}],
			[0.41, {spin = 360, raz = -8, rr = 0.61, rh = 1.10, baz = -4, bel = 14, both = 1, hy = -0.14, cpit = 0, hz = 0.12}],
			[0.50, {raz = -26, rr = 0.40, rh = 1.92, baz = -30, bel = 96, both = 1, cpit = -26, air = 0.46, hy = 0.05, rfl = 0.45, lfl = 0.12, lfz = -0.15, rfz = 0.2}],
			[0.62, {air = 0.40, bel = 150, both = 1, flip = -40}],
			[0.80, {air = 0, flip = -360, hy = -0.34, cpit = 22, rfl = 0, lfl = 0, rfz = 0.32, lfz = -0.3, raz = -60, rr = 0.46, rh = 1.05, baz = -100, bel = 10, both = 1}],
			[1.06, {rest = 1}]]},
		h3 = {dur = 1.36, cancel = 0.96, hold = 0.55, hits = [[0.12, 0.27, 28, 6, "light", "b"], [0.32, 0.47, 28, 6, "light", "b"], [0.66, 0.82, 94, 19, "knock", "b"]], go = [0.04, 0.78, 4.0], sfx = "swing2", quake = 0.14, keys = [
			[0.0, {spin = -20, raz = -80, rr = 0.50, rh = 1.10, baz = -96, bel = 0, both = 1, cyaw = 0, hyaw = 0, hy = -0.36, cpit = 16, tilt = 0}],
			[0.12, {spin = 40, tilt = 30, air = 0.14, rr = 0.60, baz = -88, both = 1, hy = -0.04, lfl = 0.3, rfl = 0.1, look = 0.2}],
			[0.28, {spin = 250, tilt = 62, air = 0.46, hpit = 0, lfl = 0.55, lfx = 0.40, rfl = 0.40, rfx = -0.35, lfz = -0.2, rfz = -0.2, rh = 1.3, both = 1, cpit = 4}],
			[0.46, {spin = 480, tilt = 20, air = 0.24, lfl = 0.2, rfl = 0.25, lfx = 0.14, rfx = -0.13, both = 1}],
			[0.55, {spin = 540, tilt = 0, air = 0, hy = -0.44, lfl = 0, rfl = 0, raz = -56, rr = 0.42, rh = 1.55, baz = -60, bel = 60, both = 1, cpit = 6}],
			[0.65, {spin = 660, air = 0.30, hy = 0.05, raz = -30, rr = 0.44, rh = 1.80, baz = -20, bel = 100, both = 1, cpit = -18, rfl = 0.4, lfl = 0.2, look = 0.9}],
			[0.76, {spin = 720, air = 0, raz = 0, rr = 0.61, rh = 1.02, baz = 4, bel = -8, both = 1, cpit = 34, hy = -0.40, rfz = 0.60, rfl = 0, lfz = -0.44, lfl = 0, hz = 0.14}],
			[0.84, {raz = 34, rr = 0.46, rh = 0.80, baz = 80, bel = -24, both = 1, cpit = 40}],
			[1.02, {raz = 24, baz = 110, rh = 1.1, bel = 14, both = 1, cpit = 18, hy = -0.28}],
			[1.36, {rest = 1}]]},
		azure = {dur = 1.34, cancel = 0.98, type = "azure", hits = [[0.52, 0.74, 130, 29, "heavy", "b"]], go = [0.48, 0.76, 5.8], sfx = "swing_heavy", glint = 0.05, track = 0.50, keys = [
			[0.0, {raz = 20, rr = 0.40, rh = 1.30, baz = 60, bel = 30, both = 1, cyaw = 0, hyaw = 0, cpit = 4, hy = -0.2, spin = 0}],
			[0.24, {raz = 34, rr = 0.36, rh = 1.12, baz = 120, bel = 6, both = 1, cyaw = -30, hyaw = -30, hy = -0.52, hz = -0.12, cpit = 32, rfz = 0.40, lfz = -0.42, lfx = 0.18}],
			[0.42, {hy = -0.56, spin = -40, cyaw = -40}],
			[0.54, {spin = 160, air = 0.18, hy = -0.10, hz = 0, raz = -80, rr = 0.60, rh = 1.22, baz = -90, bel = 0, both = 1, cyaw = 0, hyaw = 0, cpit = 12, tilt = 10, lfl = 0.14, rfl = 0.22, lfz = -0.1, rfz = 0.05, lfx = 0.10, look = 0.0}],
			[0.72, {spin = 860, air = 0.30, tilt = -10, rh = 1.34, both = 1}],
			[0.82, {spin = 1050, air = 0.10, tilt = 0}],
			[0.92, {spin = 1080, air = 0, hy = -0.50, cpit = 26, lfl = 0, rfl = 0, rfz = 0.5, lfz = -0.46, lfx = 0.22, raz = -100, rr = 0.55, rh = 1.10, baz = -140, bel = 26, both = 1, look = 0.9}],
			[1.34, {rest = 1}]]},
		crimson = {dur = 1.52, cancel = 1.14, type = "crimson", hits = [[0.72, 0.87, 175, 42, "knock", "b"]], go = [0.34, 0.78, 5.0], sfx = "swing_heavy", glint = 0.05, track = 0.60, quake = 0.3, keys = [
			[0.0, {raz = -40, rr = 0.42, rh = 1.0, baz = -120, bel = -10, both = 1, cyaw = 0, hyaw = 0, hy = -0.3, cpit = 18, flip = 0}],
			[0.30, {raz = -70, rr = 0.50, rh = 0.80, baz = -150, bel = -14, both = 1, hy = -0.58, cpit = 42, rfz = 0.32, lfz = -0.32}],
			[0.46, {air = 1.15, flip = -60, hy = 0.05, lfl = 0.45, rfl = 0.5, lfz = 0.0, rfz = 0.1, raz = -84, rr = 0.55, rh = 1.60, baz = -90, bel = 40, both = 1, cpit = -14, look = 0.1}],
			[0.60, {air = 1.45, flip = -270, raz = -50, rr = 0.40, rh = 1.80, bel = 90, both = 1}],
			[0.70, {air = 0.85, flip = -360, raz = -24, rr = 0.34, rh = 1.95, baz = -10, bel = 130, both = 1, cpit = -24, hpit = -10, look = 0.9}],
			[0.80, {air = 0, raz = -4, rr = 0.61, rh = 0.98, baz = 0, bel = -12, both = 1, cpit = 44, hpit = 12, hy = -0.44, lfl = 0, rfl = 0, rfz = 0.60, lfz = -0.44}],
			[0.90, {raz = -60, rr = 0.55, rh = 0.80, baz = -80, bel = -20, both = 1, hy = -0.54, cpit = 50}],
			[1.16, {raz = -80, rh = 0.95, baz = -120, bel = 10, both = 1, cpit = 30, hpit = 4, hy = -0.42}],
			[1.52, {rest = 1}]]},
		edge = {dur = 0.86, cancel = 0.54, hits = [], proj = [0.30, "cross"], sfx = "swing1", keys = [
			[0.0, {raz = 30, rr = 0.40, rh = 1.35, baz = 110, bel = 40, both = 1, cyaw = 0, hyaw = 0, hy = -0.2, cpit = 14, spin = 0}],
			[0.17, {raz = 38, rr = 0.36, baz = 140, bel = 30, both = 1, hy = -0.32, cpit = 24}],
			[0.30, {raz = -20, rr = 0.61, rh = 1.25, baz = -14, bel = 4, both = 1, hy = -0.12, cpit = -4, rfz = 0.48, hz = 0.12}],
			[0.40, {raz = -92, rr = 0.55, rh = 1.35, baz = -115, bel = 14, both = 1, cpit = -18, hy = -0.08}],
			[0.86, {rest = 1}]]},
		a1 = {dur = 0.74, cancel = 0.40, aerial = 2.0, hits = [[0.08, 0.20, 32, 6, "light"], [0.24, 0.38, 36, 7, "light", "l"]], go = [0.0, 0.34, 1.6], sfx = "swing2", keys = [
			[0.0, {spin = -20, raz = -84, rr = 0.54, rh = 1.15, baz = -96, bel = -14, laz = 84, lr = 0.54, lh = 1.20, lbaz = 96, lbel = -14, cyaw = 0, hyaw = 0, lfl = 0.35, rfl = 0.45, lfz = -0.1, rfz = 0.1, cpit = 14}],
			[0.14, {spin = 96, rr = 0.61, lr = 0.61, flip = 14}],
			[0.32, {spin = 290, flip = 18, rfl = 0.3}],
			[0.42, {spin = 366, flip = 0, laz = 50, lbaz = 40}],
			[0.74, {raz = -50, rr = 0.46, rh = 1.4, baz = -110, bel = 20, laz = 60, lbaz = 90}]]},
		a2 = {dur = 1.10, cancel = 0.74, aerial = 2.8, plunge = 0.24, hits = [[0.26, 0.52, 96, 19, "knock", "b"]], go = [0.0, 0.40, 2.2], sfx = "swing_heavy", quake = 0.3, keys = [
			[0.0, {flip = 0, raz = -40, rr = 0.40, rh = 1.7, baz = -20, bel = 110, both = 1, cpit = -10, lfl = 0.45, rfl = 0.5, lfz = -0.1, rfz = 0.1}],
			[0.22, {flip = 300, raz = -30, rh = 1.9, bel = 120, both = 1, cpit = -20}],
			[0.36, {flip = 360, raz = -4, rr = 0.61, rh = 1.0, baz = 0, bel = -10, both = 1, cpit = 40, hpit = 12, hy = -0.38, lfl = 0, rfl = 0, rfz = 0.56, lfz = -0.42}],
			[0.46, {raz = 20, rr = 0.50, rh = 0.74, baz = 50, bel = -28, both = 1, hy = -0.50, cpit = 48}],
			[0.76, {raz = 10, rh = 1.0, baz = 70, bel = 10, both = 1, hy = -0.34, cpit = 26, hpit = 4}],
			[1.10, {rest = 1}]]},
		surge = {dur = 0.86, cancel = 0.66, armor = true, hits = [], surge = 0.36, sfx = "swing_heavy", quake = 0.4, keys = [
			[0.0, {raz = 30, rr = 0.36, rh = 1.2, baz = 100, bel = 40, both = 1, cyaw = 0, hyaw = 0, hy = -0.30, cpit = 24, spin = 0}],
			[0.22, {spin = 200, raz = -30, rr = 0.40, rh = 1.75, baz = -30, bel = 80, both = 1, hy = 0.0, air = 0.16, cpit = -10, lfl = 0.2, rfl = 0.1}],
			[0.36, {spin = 360, air = 0, raz = -92, rr = 0.60, rh = 1.25, baz = -100, bel = 6, both = 1, hy = -0.44, cpit = 16, lfl = 0, rfl = 0, rfz = 0.4, lfz = -0.4}],
			[0.50, {rh = 1.35, bel = 24, both = 1, cpit = -16, hy = -0.30}],
			[0.86, {rest = 1}]]},
		grab = {dur = 0.92, cancel = 0.86, grab = [0.27, 0.38, 1.62], hits = [], go = [0.08, 0.32, 1.35], track = 0.22, sfx = "swing2", keys = [
			[0.0, {raz = -70, rr = 0.46, rh = 1.2, baz = -80, bel = 0, both = 1, cyaw = 0, hyaw = 0, hy = -0.24, cpit = 10, spin = 0}],
			[0.14, {raz = -98, rr = 0.58, rh = 1.35, baz = -70, bel = 6, both = 1, hy = -0.36, cpit = -4, rfl = 0.12, rfz = 0.36}],
			[0.28, {raz = -14, rr = 0.62, rh = 1.34, baz = 34, bel = 4, both = 1, hy = -0.20, hz = 0.18, cpit = 16, rfl = 0, rfz = 0.62, lfz = -0.36}],
			[0.40, {raz = 14, rr = 0.46, rh = 1.2, baz = 80, both = 1, hy = -0.30, cpit = 24}],
			[0.58, {raz = 26, baz = 110, rh = 1.0, both = 1, hy = -0.34}],
			[0.92, {rest = 1}]]},
		throw = {dur = 1.24, cancel = 1.10, exec = [[0.16, 18, "light"], [0.40, 18, "light"], [0.78, 55, "knock"]], carry = 1.0, turn = [0.18, 0.66, 540], hits = [], sfx = "swing_heavy", keys = [
			[0.0, {raz = -16, rr = 0.60, rh = 1.34, baz = 36, bel = 4, both = 1, cyaw = 0, hyaw = 0, hy = -0.22, cpit = 12, rfz = 0.4, lfz = -0.3}],
			[0.14, {rr = 0.42, rh = 1.25, both = 1, hy = -0.36, cpit = 20}],
			[0.30, {rr = 0.60, rh = 1.40, both = 1, hy = -0.10, cpit = -12, crol = 14, lfl = 0.14, lfz = -0.1}],
			[0.50, {crol = -14, cpit = -16, lfl = 0.02, rfl = 0.14, rfz = 0.2}],
			[0.66, {crol = 0, rfl = 0.45, rfz = 0.05, hy = -0.12, raz = -40, rr = 0.50, baz = -20, both = 1, cpit = 4}],
			[0.78, {rfl = 0.92, rfz = 0.84, rfx = -0.04, hpit = -14, cpit = -28, hy = 0.0, raz = -86, rr = 0.58, rh = 1.3, baz = -110, bel = 14, both = 1}],
			[0.92, {rfl = 0.3, rfz = 0.5, rfx = -0.12, hpit = 0, cpit = 6, hy = -0.26}],
			[1.24, {rest = 1}]]},
		execute = {dur = 2.25, cancel = 2.2, exec = [[0.40, 45, "light"], [0.58, 45, "light"], [0.92, 80, "launch"], [1.62, 260, "knock"]], hits = [], go = [0.3, 0.46, 0.4], sfx = "swing_heavy", quake = 0.7, keys = [
			[0.0, {raz = -50, rr = 0.40, rh = 1.30, baz = -60, bel = 30, laz = 50, lr = 0.40, lh = 1.40, lbaz = 60, lbel = 30, cyaw = 0, hyaw = 0, hy = -0.20, spin = 0}],
			[0.30, {raz = -60, rr = 0.34, baz = 0, bel = 0, cyaw = -36, hyaw = -16}],
			[0.40, {raz = -4, rr = 0.72, rh = 1.10, cyaw = 34, hyaw = 14, laz = 56, lr = 0.34, lbaz = 0, lbel = 0, rfz = 0.46}],
			[0.58, {raz = -50, rr = 0.36, laz = 4, lr = 0.72, lh = 1.15, cyaw = -34, hyaw = -14}],
			[0.76, {raz = 24, rr = 0.44, rh = 0.76, baz = 40, bel = -30, both = 1, cyaw = 0, hyaw = 0, hy = -0.44, cpit = 34}],
			[0.92, {raz = -30, rr = 0.58, rh = 1.30, baz = -30, bel = 24, both = 1, hy = -0.08, cpit = -10}],
			[1.04, {raz = -76, rr = 0.52, rh = 1.60, baz = -90, bel = 40, both = 1, cpit = -20}],
			[1.24, {spin = 0, air = 0, hy = -0.46, cpit = 20, raz = -70, rh = 1.1, both = 1}],
			[1.44, {spin = 360, air = 0.55, hy = 0.05, raz = -30, rr = 0.40, rh = 1.88, baz = -10, bel = 120, both = 1, cpit = -26, lfl = 0.45, rfl = 0.3}],
			[1.62, {air = 0, raz = -2, rr = 0.60, rh = 0.96, baz = 2, bel = -12, both = 1, cpit = 44, hpit = 12, hy = -0.42, lfl = 0, rfl = 0, rfz = 0.56, lfz = -0.42}],
			[1.74, {raz = -70, rr = 0.56, rh = 0.85, baz = -96, bel = -10, both = 1, hy = -0.50}],
			[2.25, {}]]},
	}}

const ROSTER := [CRANE, RAKSHASA, SWALLOW, Masters.EMBER, Masters.IMMORTAL, Masters.PUPPETEER]

## Reactions shared by all fighters (played over each one's own stance; a second blade mirrors the first)
const REACT := {
	hit_l = {dur = 0.44, keys = [[0.0, {}], [0.05, {cyaw = 44, hyaw = 16, crol = 20, cpit = -18, hrol = 8, hz = -0.14, hy = -0.16, laz = 95, lr = 0.55, lh = 1.45}], [0.16, {cyaw = 36, cpit = 8, crol = 10, hz = -0.16, hy = -0.24, lh = 1.1, rfz = -0.42}], [0.44, {rest = 1}]]},
	hit_r = {dur = 0.44, keys = [[0.0, {}], [0.05, {cyaw = -86, hyaw = -50, crol = -20, cpit = -18, hrol = -8, hz = -0.14, hy = -0.16, laz = 40, lr = 0.55, lh = 1.45}], [0.16, {cyaw = -74, cpit = 8, crol = -10, hz = -0.16, hy = -0.24, lh = 1.1, rfz = -0.42}], [0.44, {rest = 1}]]},
	hit_heavy = {dur = 0.78, keys = [[0.0, {}], [0.06, {cyaw = -10, cpit = 48, hpit = 18, hz = -0.26, hy = -0.24, rh = 0.9, laz = 40, lr = 0.55, lh = 0.95, lfz = 0.34}], [0.20, {cpit = 20, cyaw = 26, hyaw = 10, hy = -0.34, rfz = -0.5, crol = 12}], [0.42, {cpit = 28, cyaw = -30, hy = -0.26, crol = -4, laz = 70, lh = 1.2}], [0.78, {rest = 1}]]},
	launch = {dur = 1.0, keys = [[0.0, {}], [0.07, {air = 0.25, cpit = -40, hpit = -16, laz = 95, lr = 0.6, lh = 1.6, lfl = 0.15, rfl = 0.1, look = 0.2}], [0.24, {air = 0.85, flip = -34, spin = 60, lfl = 0.45, rfl = 0.3, lfz = 0.35, cpit = -46}], [0.42, {air = 0.80, flip = -20, spin = 200, lfl = 0.4, rfl = 0.5, cpit = -10}], [0.62, {air = 0, flip = 0, spin = 360, hy = -0.48, cpit = 34, hpit = 10, lfl = 0, rfl = 0, laz = 40, lh = 0.6, rfz = -0.4, look = 0.9}], [1.0, {rest = 1}]]},
	knock = {dur = 1.60, keys = [[0.0, {}], [0.08, {air = 0.30, cpit = -34, hpit = -20, laz = 90, lr = 0.6, lh = 1.5, lfl = 0.3, rfl = 0.2, l2h = 0, look = 0.2}], [0.24, {air = 0.42, flip = -20, spin = 200, cpit = -30, hpit = -40, lfl = 0.5, rfl = 0.4, look = 0.0}], [0.40, {air = 0.08, flip = 0, spin = 360, cpit = -80, hpit = -78, hy = -0.74, hz = -0.2, lfl = 0.34, rfl = 0.2, lfz = 0.48, rfz = 0.38, rh = 0.4, lh = 0.4, rr = 0.55, bel = 0}], [0.50, {air = 0, cpit = -86, hpit = -86, hy = -0.83, lfl = 0.14, rfl = 0.05, rh = 0.18, lh = 0.16, bel = -4}], [0.78, {lfl = 0.3, rfl = 0.35}], [0.98, {flip = -170, air = 0.25, cpit = 10, hpit = 0, hy = -0.4, lfl = 0.5, rfl = 0.45, lfz = 0.2, rfz = 0.0, rh = 0.8, lh = 0.8, laz = 70}], [1.18, {flip = -360, air = 0, hy = -0.50, cpit = 34, hpit = 10, hz = 0, lfl = 0, rfl = 0, lfz = 0.4, rfz = -0.36, lh = 0.6, look = 0.8}], [1.60, {rest = 1}]]},
	roll_l = {dur = 0.62, keys = [[0.0, {tilt = 0, flip = 0, spin = 0, air = 0.04, cpit = -80, hpit = -82, hy = -0.80, hz = -0.1, lfl = 0.20, rfl = 0.16, lfz = 0.44, rfz = 0.36, l2h = 0, laz = 60, lr = 0.35, lh = 0.4, rr = 0.4, rh = 0.4, look = 0.0}], [0.11, {tilt = -80, air = 0.16, cpit = -46, hpit = -66, hy = -0.72, lfl = 0.36, rfl = 0.32, lfz = 0.30, rfz = 0.20, lh = 0.75, rh = 0.75, laz = 30, lr = 0.28, rr = 0.34, bel = 0}], [0.24, {tilt = -215, air = 0.24, cpit = -20, hpit = -40, hy = -0.64}], [0.37, {tilt = -345, air = 0.06, cpit = 26, hpit = 6, hz = 0, hy = -0.54, lfl = 0.04, rfl = 0.06, lfx = 0.30, rfx = -0.30, lfz = 0.30, rfz = -0.30, laz = 60, lr = 0.42, lh = 0.45, look = 0.5}], [0.45, {tilt = -360, air = 0, hy = -0.48, cpit = 32, hpit = 10, lfl = 0, rfl = 0, look = 0.9}], [0.62, {rest = 1}]]},
	roll_r = {dur = 0.62, keys = [[0.0, {tilt = 0, flip = 0, spin = 0, air = 0.04, cpit = -80, hpit = -82, hy = -0.80, hz = -0.1, lfl = 0.20, rfl = 0.16, lfz = 0.44, rfz = 0.36, l2h = 0, laz = 60, lr = 0.35, lh = 0.4, rr = 0.4, rh = 0.4, look = 0.0}], [0.11, {tilt = 80, air = 0.16, cpit = -46, hpit = -66, hy = -0.72, lfl = 0.36, rfl = 0.32, lfz = 0.30, rfz = 0.20, lh = 0.75, rh = 0.75, laz = 30, lr = 0.28, rr = 0.34, bel = 0}], [0.24, {tilt = 215, air = 0.24, cpit = -20, hpit = -40, hy = -0.64}], [0.37, {tilt = 345, air = 0.06, cpit = 26, hpit = 6, hz = 0, hy = -0.54, lfl = 0.04, rfl = 0.06, lfx = 0.30, rfx = -0.30, lfz = 0.30, rfz = -0.30, laz = 60, lr = 0.42, lh = 0.45, look = 0.5}], [0.45, {tilt = 360, air = 0, hy = -0.48, cpit = 32, hpit = 10, lfl = 0, rfl = 0, look = 0.9}], [0.62, {rest = 1}]]},
	death = {dur = 2.6, keys = [[0.0, {}], [0.16, {cpit = 20, hpit = 6, hy = -0.2, hz = -0.1, l2h = 0, laz = 20, lr = 0.3, lh = 1.0}], [0.60, {cpit = 34, hpit = 12, hy = -0.50, lfz = 0.24, rfz = -0.36, rh = 0.55, bel = -30, look = 0.2}], [1.10, {cpit = 40, hy = -0.54, look = 0.0}], [1.55, {cpit = 78, hpit = 74, hy = -0.74, hz = 0.1, rfz = -0.62, lfz = -0.45, rh = 0.18, lh = 0.16, laz = 60, lr = 0.55, bel = -2, raz = -40, rr = 0.55}], [1.75, {cpit = 86, hpit = 86, hy = -0.86}], [2.6, {}]]},
	recoil = {dur = 0.62, keys = [[0.0, {}], [0.06, {raz = -80, rr = 0.5, rh = 1.75, baz = -70, bel = 80, cyaw = -52, cpit = -18, hz = -0.12, hy = -0.06, laz = 70, lr = 0.55, l2h = 0}], [0.24, {rh = 1.7, cpit = -14, rfz = -0.42}], [0.62, {rh = 1.15, cpit = 4, hz = 0, cyaw = -34}]]},
	parry = {dur = 0.34, keys = [[0.0, {raz = -14, rr = 0.46, rh = 1.2, baz = 40, bel = 40, cyaw = -34, hy = -0.20}], [0.06, {raz = 34, rr = 0.55, rh = 1.55, baz = 80, bel = 60, cyaw = 34, hyaw = 14, cpit = -10, crol = -8, hy = -0.08, hz = 0.08}], [0.18, {raz = 30, baz = 150, bel = 40, rh = 1.6, rr = 0.4}], [0.34, {raz = 0, baz = 230, cyaw = 0, rh = 1.4}]]},
	blockstun = {dur = 0.30, keys = [[0.0, {raz = -8, rr = 0.46, rh = 1.25, baz = 62, bel = 42}], [0.05, {hz = -0.16, cpit = -12, hy = -0.26, rh = 1.42, rr = 0.36, raz = 6, cyaw = 0, rfz = -0.44, crol = -8}], [0.30, {hz = 0, cpit = 8, crol = 0, rh = 1.25, rr = 0.46, hy = -0.16}]]},
	broken = {dur = 2.3, keys = [[0.0, {}], [0.08, {raz = -100, rr = 0.55, rh = 1.5, baz = -110, bel = 30, cyaw = -40, cpit = -24, hz = -0.14, laz = 90, lr = 0.6, lh = 1.4, l2h = 0}], [0.40, {raz = -70, rr = 0.42, rh = 0.70, baz = -30, bel = -48, cyaw = -10, cpit = 36, hpit = 12, hy = -0.44, hz = -0.05, laz = 30, lr = 0.34, lh = 0.75, rfz = -0.4, look = 0.3}], [1.0, {cpit = 30, hy = -0.42}], [1.9, {cpit = 36, hy = -0.44}], [2.3, {cpit = 6, hpit = 0, hy = -0.1, rh = 1.0, bel = 10, look = 0.9}]]},
	veiled = {dur = 1.05, keys = [[0.0, {}], [0.12, {cpit = 30, hpit = 10, hz = 0.12, hy = -0.22, cyaw = 14, lfz = 0.44, look = 0.0}], [0.6, {cpit = 22}], [1.05, {cpit = 6, hpit = 0, hz = 0, hy = -0.08, look = 0.9}]]},
	held = {dur = 3.0, keys = [[0.0, {}], [0.2, {cpit = 30, hpit = 10, hy = -0.36, rh = 0.72, bel = -40, raz = -70, l2h = 0, laz = 30, lr = 0.35, lh = 0.8, look = 0.3}], [3.0, {}]]},
	grabbed = {dur = 3.0, keys = [[0.0, {}], [0.10, {cpit = -16, hpit = -8, hy = -0.04, hyaw = 0, cyaw = 0, laz = 34, lr = 0.50, lh = 1.40, l2h = 0, raz = -88, rr = 0.55, rh = 1.2, baz = -110, bel = -20, lfl = 0.10, lfz = 0.26, rfz = 0.20, look = 0.2}], [0.30, {crol = 16, cyaw = 18, laz = 70, lh = 1.6, rfl = 0.24, rfz = -0.05, raz = -70}], [0.52, {crol = -14, cyaw = -20, laz = 30, rfl = 0.04, lfl = 0.28, lfz = 0.4, raz = -110, rh = 1.45}], [0.80, {crol = 8, cyaw = 10, lfl = 0.08}], [3.0, {}]]},
	hooked = {dur = 0.74, keys = [[0.0, {}], [0.07, {cpit = 44, hpit = 14, hz = 0.24, hy = -0.12, raz = -96, rr = 0.52, rh = 1.35, baz = -130, bel = 20, laz = 100, lr = 0.55, lh = 1.45, l2h = 0, lfl = 0.12, rfl = 0.16, lfz = -0.1, rfz = -0.45, cyaw = 0, hyaw = 0, look = 0.2}], [0.32, {cpit = 30, hz = 0.16, crol = 14, lfl = 0.02, rfl = 0.20, lfz = 0.35, laz = 70, lh = 1.1}], [0.50, {cpit = 34, hy = -0.36, hz = 0.05, crol = -6, lfl = 0, rfl = 0, rfz = -0.40, lfz = 0.36, lh = 0.8, rh = 0.9, look = 0.7}], [0.74, {rest = 1}]]},
	parry_b = {dur = 0.34, keys = [[0.0, {raz = 30, rr = 0.46, rh = 1.3, baz = 110, bel = 10, cyaw = 34, hyaw = 14, hy = -0.16}], [0.06, {raz = -60, rr = 0.56, rh = 1.15, baz = -50, bel = 40, cyaw = -44, hyaw = -24, cpit = 12, crol = 10, hy = -0.28, hz = 0.08}], [0.18, {raz = -80, baz = -130, bel = 20, rh = 1.1}], [0.34, {baz = -180, bel = 10}]]},
	parry_c = {dur = 0.40, keys = [[0.0, {spin = 0, raz = 20, rr = 0.4, rh = 1.3, baz = 100, bel = 60, cyaw = 30, hy = -0.14}], [0.07, {spin = -70, raz = -30, rr = 0.52, rh = 1.6, baz = 30, bel = 70, cyaw = 0, hy = -0.06, cpit = -6, rfl = 0.12}], [0.22, {spin = -300, raz = -60, baz = -60, bel = 20, rh = 1.3, laz = 100, lr = 0.55, hy = -0.16, rfl = 0}], [0.40, {spin = -360, raz = -88, baz = -140, cyaw = -50, hyaw = -28, hy = -0.22}]]},
	blockstun_b = {dur = 0.30, keys = [[0.0, {raz = -34, rr = 0.46, rh = 1.05, baz = 30, bel = 60}], [0.05, {hz = -0.16, cpit = 8, hy = -0.36, raz = -56, rh = 1.0, rr = 0.4, cyaw = -46, hyaw = -30, crol = 12, rfz = -0.44}], [0.30, {hz = 0, cpit = 8, crol = 0, raz = -20, rh = 1.2, rr = 0.46, hy = -0.16, cyaw = -26}]]},
	blockstun_c = {dur = 0.30, keys = [[0.0, {raz = 14, rr = 0.42, rh = 1.55, baz = 80, bel = 14}], [0.05, {hz = -0.12, cpit = -16, hy = -0.32, rh = 1.62, rr = 0.34, cyaw = 14, lfz = 0.36, rfz = -0.44}], [0.30, {hz = 0, cpit = 6, rh = 1.3, rr = 0.46, hy = -0.16, cyaw = -14}]]},
	clash = {dur = 0.30, keys = [[0.0, {}], [0.06, {raz = -70, rr = 0.52, rh = 1.6, baz = -80, bel = 50, cyaw = -50, hyaw = -26, cpit = -16, hz = -0.14, hy = -0.12, rfz = -0.44, laz = 90, lr = 0.55}], [0.30, {raz = -90, baz = -140, bel = 20, cpit = 6, hz = 0, hy = -0.2}]]},
	win = {dur = 3.0, keys = [[0.0, {}], [0.4, {raz = -60, rr = 0.5, rh = 1.2, baz = -60, bel = -30, cyaw = -20, hy = -0.02, cpit = -2, hyaw = -12, laz = 40, lr = 0.24, lh = 1.0, lfz = 0.1, rfz = -0.12, look = 0.3}], [3.0, {}]]},
	intro = {dur = 1.6, keys = [[0.0, {raz = -40, rr = 0.42, rh = 0.88, baz = -20, bel = -40, hy = -0.02, cyaw = -10, hyaw = -8, cpit = 6, lfz = 0.08, rfz = -0.08}], [0.7, {}], [1.0, {raz = -90, rr = 0.55, rh = 1.35, baz = -100, bel = 20, cyaw = -50}], [1.25, {raz = -20, rr = 0.55, rh = 1.3, baz = 30, bel = 30, cyaw = -10}], [1.6, {}]]},
}

static func stance_of(d: Dictionary, key := "stance") -> PackedFloat32Array:
	var p := PackedFloat32Array(); p.resize(Rig.N)
	for k in d.stance: p[Rig.CH[k]] = d.stance[k]
	if key != "stance":
		for k in d[key]: p[Rig.CH[k]] = d[key][k]
	return p

## A shared reaction played by one fighter: bare hands have no blade to turn, and a spear is let go with the front hand
static func compile_react(d: Dictionary, n: String) -> Dictionary:
	var st := stance_of(d); var m: Dictionary = REACT[n]
	if d.gap < 0.0: st[Rig.L2H] = 0.0
	if d.get("fists", false):
		m = {keys = []}
		for k in REACT[n]["keys"]: var e: Dictionary = k[1].duplicate(); e.erase("baz"); e.erase("bel"); m["keys"].append([k[0], e])
	return compile(m, st, d.get("dual", false))

## Turns key poses into smooth curves (monotone cubic, so nothing overshoots its keys)
static func compile(m: Dictionary, stance: PackedFloat32Array, mirror := false) -> Dictionary:
	var ks: Array = m["keys"]
	var t := PackedFloat32Array(); var v: Array[PackedFloat32Array] = []; var g: Array[PackedFloat32Array] = []
	var cur := stance.duplicate()
	for k in ks:
		for c in k[1]:
			if c == "both": continue
			if c != "rest": cur[Rig.CH[c]] = k[1][c]; continue
			for j in Rig.N: cur[j] = stance[j] + (360.0 * roundf((cur[j] - stance[j]) / 360.0) if j in Rig.ANGLES else 0.0)
		if k[1].has("both"): cur[Rig.LAZ] = -cur[Rig.RAZ]; cur[Rig.LR] = cur[Rig.RR]; cur[Rig.LH] = cur[Rig.RH]; cur[Rig.LBAZ] = -cur[Rig.BAZ]; cur[Rig.LBEL] = cur[Rig.BEL]
		elif mirror:
			if k[1].has("baz"): cur[Rig.LBAZ] = -cur[Rig.BAZ]
			if k[1].has("bel"): cur[Rig.LBEL] = cur[Rig.BEL]
		t.append(k[0]); v.append(cur.duplicate())
		var z := PackedFloat32Array(); z.resize(Rig.N); g.append(z)
	for i in range(1, t.size() - 1):
		for c in Rig.N:
			var a := (v[i][c] - v[i - 1][c]) / maxf(t[i] - t[i - 1], 0.001)
			var b := (v[i + 1][c] - v[i][c]) / maxf(t[i + 1] - t[i], 0.001)
			if a * b > 0.0: g[i][c] = 2.0 * a * b / (a + b)
	return {t = t, v = v, g = g}

static func sample(c: Dictionary, t: float, out: PackedFloat32Array) -> PackedFloat32Array:
	var ts: PackedFloat32Array = c.t
	var n := ts.size()
	if t >= ts[n - 1]: return c.v[n - 1].duplicate()
	var i := 0
	while i < n - 2 and t >= ts[i + 1]: i += 1
	var h := ts[i + 1] - ts[i]
	var u := clampf((t - ts[i]) / h, 0.0, 1.0)
	var u2 := u * u; var u3 := u2 * u
	var a := 2 * u3 - 3 * u2 + 1; var b := (u3 - 2 * u2 + u) * h; var d := -2 * u3 + 3 * u2; var e := (u3 - u2) * h
	var v0: PackedFloat32Array = c.v[i]; var v1: PackedFloat32Array = c.v[i + 1]; var g0: PackedFloat32Array = c.g[i]; var g1: PackedFloat32Array = c.g[i + 1]
	for k in Rig.N: out[k] = v0[k] * a + g0[k] * b + v1[k] * d + g1[k] * e
	return out

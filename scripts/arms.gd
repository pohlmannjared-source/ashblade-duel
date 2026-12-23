class_name Arms
## Everything a fighter does beyond the first move list in moves.gd / masters.gd (same format, same tuning rules).
## MORE:   what the main weapon adds. k2 and k3 carry a string of heavy attacks on, surge is the Power Surge strike, stab the blow after a Veilstep.
## SECOND: the other weapon. Moves it does not list are borrowed: borrow = {name = [fighter, their move, speed, power]}; whatever is left (skills, grabs, executions)
##         is done with the main weapon, which is drawn for just that long.
## burst = [radius, damage, qi_damage, kind] of a surge.  back: a backstab, nobody breaks out of it.  draw = the attack that comes with changing to this weapon in a combo.

const MORE := {
	warden = Wanderers.WARDEN_MORE, viper = Wanderers.VIPER_MORE, crow = Wanderers.CROW_MORE,
	crane = {weapon_name = "Crane Sword", draw = "l2", string = ["h1", "k2", "k3", "h3"], moves = {
		# lets the thrust carry it past, whirls low and cuts back up through the same line
		k2 = {dur = 1.06, cancel = 0.62, hold = 0.09, hits = [[0.18, 0.30, 34, 7, "light"], [0.38, 0.52, 74, 15, "heavy"]], go = [0.04, 0.46, 1.9], side = [0.05, 0.40, -0.4], sfx = "swing_heavy", keys = [
			[0.0, {raz = 46, rr = 0.46, rh = 1.10, baz = 120, bel = 0, cyaw = 52, hyaw = 28, hy = -0.30, cpit = 16, laz = 100, lr = 0.48, lh = 1.2}],
			[0.10, {spin = -70, hy = -0.44, cpit = 24, rfl = 0.10, rfz = 0.1}],
			[0.23, {spin = -290, raz = -10, rr = 0.62, rh = 0.74, baz = -6, bel = -8, cyaw = 0, hyaw = 0, hy = -0.48, lfl = 0.06}],
			[0.32, {spin = -360, raz = -58, rr = 0.50, rh = 0.70, baz = -84, bel = -30, cyaw = -48, hyaw = -26, hy = -0.46, lfl = 0, crol = 14}],
			[0.44, {raz = 0, rr = 0.60, rh = 1.44, baz = 6, bel = 44, cyaw = 18, hyaw = 8, hy = -0.10, hz = 0.18, cpit = -6, crol = -8, rfz = 0.46, lfz = -0.24, laz = 80}],
			[0.56, {raz = 44, rr = 0.48, rh = 1.86, baz = 100, bel = 60, cyaw = 50, hyaw = 24, cpit = -20, air = 0.05}],
			[1.06, {rest = 1}]]},
		# three strides, three cuts, each wider than the last
		k3 = {dur = 1.22, cancel = 0.82, hold = 0.42, hits = [[0.09, 0.18, 28, 6, "light"], [0.26, 0.35, 28, 6, "light"], [0.56, 0.70, 78, 16, "heavy"]], go = [0.02, 0.62, 3.2], sfx = "swing2", quake = 0.12, keys = [
			[0.0, {raz = 40, rr = 0.46, rh = 1.62, baz = 130, bel = 40, cyaw = 48, hyaw = 26, hy = -0.10, laz = 100, lr = 0.48, lh = 1.1}],
			[0.13, {raz = -6, rr = 0.62, rh = 1.16, baz = -2, bel = 0, cyaw = -6, hyaw = -4, hy = -0.28, hz = 0.12, rfl = 0.08, rfz = 0.50, cpit = 14}],
			[0.20, {raz = -66, rr = 0.50, rh = 0.92, baz = -105, bel = -20, cyaw = -52, hyaw = -28, rfl = 0}],
			[0.30, {raz = -4, rr = 0.62, rh = 1.24, baz = 2, bel = 10, cyaw = 10, hyaw = 6, lfl = 0.10, lfz = 0.52, rfz = -0.26, hy = -0.22}],
			[0.38, {spin = -40, raz = 46, rr = 0.50, rh = 1.6, baz = 105, bel = 30, cyaw = 52, hyaw = 28, lfl = 0, hy = -0.14, cpit = -8}],
			[0.50, {spin = -220, air = 0.34, raz = -20, rr = 0.56, rh = 1.72, baz = -40, bel = 60, lfl = 0.36, rfl = 0.30, cyaw = -20, hyaw = -10}],
			[0.62, {spin = -360, air = 0, raz = -4, rr = 0.62, rh = 1.02, baz = 2, bel = -14, lfl = 0, rfl = 0, rfz = 0.58, lfz = -0.38, hy = -0.42, cpit = 30, hz = 0.18, cyaw = 0, hyaw = 0}],
			[0.76, {raz = 24, rr = 0.52, rh = 0.80, baz = 50, bel = -26, hy = -0.44}],
			[1.22, {rest = 1}]]},
		# one step, one thrust, and the light goes on past the point
		surge = {type = "surge", dur = 1.02, cancel = 0.68, hits = [], surge = 0.40, burst = [3.3, 92, 24, "launch"], go = [0.24, 0.44, 4.2], track = 0.34, sfx = "swing_heavy", quake = 0.35, keys = [
			[0.0, {raz = -100, rr = 0.42, rh = 1.44, baz = 0, bel = 4, cyaw = -70, hyaw = -44, hy = -0.20, laz = 4, lr = 0.52, lh = 1.40}],
			[0.24, {raz = -128, rr = 0.46, rh = 1.48, cyaw = -92, hyaw = -56, hy = -0.36, hz = -0.14, lfl = 0.12, lfz = 0.36, cpit = 6}],
			[0.40, {raz = -10, rr = 0.68, rh = 1.24, baz = 0, bel = 0, cyaw = 34, hyaw = 20, hy = -0.36, hz = 0.24, lfl = 0, lfz = 0.72, rfz = -0.52, laz = 140, lr = 0.56, lh = 1.3, cpit = 14}],
			[0.58, {rr = 0.66}],
			[0.72, {raz = 40, rr = 0.48, rh = 1.5, baz = 110, bel = 30, cyaw = 44, hyaw = 22, hy = -0.16, cpit = -6}],
			[1.02, {rest = 1}]]},
		# through the back without a sound, held there for a breath, and out again in a full turn
		stab = {back = 1, dur = 1.16, cancel = 0.78, hits = [[0.10, 0.22, 78, 14, "heavy"], [0.52, 0.66, 66, 12, "knock"]], go = [0.02, 0.18, 1.3], near = 0.8, sfx = "swing1", keys = [
			[0.0, {raz = -110, rr = 0.42, rh = 1.24, baz = 0, bel = 2, cyaw = -66, hyaw = -40, hy = -0.24, laz = 20, lr = 0.5, lh = 1.4}],
			[0.13, {raz = -8, rr = 0.66, rh = 1.26, baz = 0, bel = 4, cyaw = 30, hyaw = 16, hz = 0.22, hy = -0.26, lfz = 0.62, rfz = -0.40, laz = 34, lr = 0.62, lh = 1.42, cpit = 10}],
			[0.36, {hz = 0.24, crol = -8, bel = 10}],
			[0.44, {spin = 30, raz = -40, rr = 0.40, rh = 1.1, baz = -60, bel = 0, cyaw = -30, laz = 90, hz = 0.02, hy = -0.34}],
			[0.58, {spin = 330, raz = -10, rr = 0.62, rh = 1.2, baz = -20, bel = 8, cyaw = 10, hyaw = 0, rfl = 0.10, rfz = 0.3, hy = -0.20, crol = 0}],
			[0.70, {spin = 360, raz = 50, rr = 0.48, rh = 0.96, baz = 120, bel = -24, cyaw = 54, hyaw = 30, rfl = 0, hy = -0.30, cpit = 14}],
			[1.16, {rest = 1}]]}}},
	rakshasa = {weapon_name = "Nine-Ring Dao", draw = "l2", string = ["h1", "k2", "k3", "h3"], moves = {
		# drags it up out of the floor, hips first
		k2 = {dur = 1.30, cancel = 0.80, hold = 0.18, armor = true, hits = [[0.34, 0.50, 104, 22, "heavy"]], go = [0.12, 0.44, 2.0], sfx = "swing_heavy", quake = 0.2, keys = [
			[0.0, {raz = 10, rr = 0.50, rh = 0.86, baz = 30, bel = -20, cyaw = 20, hyaw = 10, hy = -0.36, cpit = 26}],
			[0.20, {raz = -64, rr = 0.44, rh = 0.76, baz = -130, bel = -26, cyaw = -78, hyaw = -48, hy = -0.44, cpit = 30, crol = 14, rfl = 0.10, rfz = 0.0}],
			[0.40, {raz = -6, rr = 0.56, rh = 1.10, baz = -6, bel = 10, cyaw = 4, hyaw = 0, hy = -0.22, hz = 0.2, rfl = 0, rfz = 0.56, lfz = -0.34, cpit = 8, crol = -4}],
			[0.52, {raz = 34, rr = 0.42, rh = 1.86, baz = 80, bel = 70, cyaw = 54, hyaw = 30, hy = 0.0, cpit = -22, crol = -14}],
			[0.70, {raz = 10, rh = 1.7, baz = 60, bel = 100, cyaw = 26, hy = -0.10}],
			[1.30, {rest = 1}]]},
		# shoulder, then everything
		k3 = {dur = 1.56, cancel = 1.06, hold = 0.46, armor = true, hits = [[0.18, 0.32, 48, 12, "light", "body"], [0.64, 0.80, 118, 26, "heavy"]], go = [0.06, 0.72, 3.4], sfx = "swing_heavy", quake = 0.34, near = 0.9, keys = [
			[0.0, {raz = -44, rr = 0.36, rh = 1.3, baz = -40, bel = 110, cyaw = -30, hyaw = -20, hy = -0.26, cpit = 16}],
			[0.22, {cyaw = 60, hyaw = 44, hy = -0.36, hz = 0.28, cpit = 20, crol = -18, lfz = 0.62, rfz = -0.42, raz = -20, rh = 1.2}],
			[0.38, {spin = 60, cyaw = 40, raz = 20, rh = 1.35, baz = 100, bel = 40, hy = -0.20, rfl = 0.14, rfz = 0.1, crol = 0}],
			[0.54, {spin = 250, raz = -14, rr = 0.38, rh = 1.92, baz = -10, bel = 110, cyaw = -10, hyaw = -6, cpit = -18, hy = 0.02, rfl = 0, air = 0.14, lfl = 0.2}],
			[0.71, {spin = 360, raz = -4, rr = 0.60, rh = 0.98, baz = 4, bel = -14, air = 0, lfl = 0, lfz = 0.58, rfz = -0.42, hy = -0.44, cpit = 36, hz = 0.16}],
			[0.96, {hy = -0.46, cpit = 34}],
			[1.56, {rest = 1}]]},
		# buries the blade and the ground gives way in a ring
		surge = {type = "surge", dur = 1.26, cancel = 0.86, armor = true, hits = [], surge = 0.48, burst = [3.9, 86, 24, "knock"], go = [0.22, 0.46, 3.0], track = 0.36, sfx = "swing_heavy", quake = 0.6, keys = [
			[0.0, {raz = -20, rr = 0.36, rh = 1.7, baz = -20, bel = 100, cyaw = -20, hyaw = -10, hy = -0.12, cpit = -8}],
			[0.26, {raz = -10, rr = 0.30, rh = 2.02, baz = 0, bel = 140, cpit = -30, hy = 0.04, air = 0.34, lfl = 0.3, rfl = 0.34, cyaw = 0, hyaw = 0}],
			[0.47, {raz = 0, rr = 0.60, rh = 0.80, baz = 0, bel = -34, air = 0, cpit = 46, hpit = 12, hy = -0.52, lfl = 0, rfl = 0, lfz = 0.56, rfz = -0.44, hz = 0.12}],
			[0.76, {hy = -0.54}],
			[1.26, {rest = 1}]]},
		# a boot to the back of the knee, then the executioner's cut
		stab = {back = 1, dur = 1.44, cancel = 1.04, armor = true, hits = [[0.12, 0.26, 40, 10, "light", "rf"], [0.52, 0.68, 122, 24, "knock"]], go = [0.02, 0.56, 1.5], near = 0.9, sfx = "swing_heavy", quake = 0.36, keys = [
			[0.0, {raz = -34, rr = 0.36, rh = 1.5, baz = -40, bel = 110, cyaw = -20, hyaw = -10, hy = -0.10, rfl = 0.2, rfz = 0.1}],
			[0.17, {rfl = 0.34, rfz = 0.84, rfx = -0.04, hpit = -14, cpit = -18, hz = 0.04, hyaw = 20}],
			[0.32, {rfl = 0, rfz = 0.42, hpit = 0, cpit = -26, raz = -16, rr = 0.32, rh = 2.0, baz = -10, bel = 140, hy = 0.0, hyaw = 0, cyaw = -8}],
			[0.42, {cpit = -30, hy = 0.03}],
			[0.58, {raz = 0, rr = 0.60, rh = 0.96, baz = 2, bel = -18, cpit = 42, hy = -0.46, hz = 0.18, lfz = -0.34, rfz = 0.58}],
			[0.86, {hy = -0.48}],
			[1.44, {rest = 1}]]}}},
	swallow = {weapon_name = "Swallow Sabers", draw = "l3", string = ["h1", "k2", "k3", "h3"], moves = {
		# rolls over the opponent's line sideways, blades trailing like a wheel
		k2 = {dur = 1.00, cancel = 0.60, hold = 0.08, hits = [[0.16, 0.28, 34, 8, "light", "b"], [0.34, 0.48, 64, 14, "heavy", "b"]], go = [0.03, 0.42, 2.0], side = [0.03, 0.40, 0.5], sfx = "swing2", keys = [
			[0.0, {raz = -60, rr = 0.52, rh = 1.5, baz = -90, bel = 40, both = 1, cyaw = 0, hyaw = 0, hy = -0.20, cpit = 10}],
			[0.10, {tilt = -40, air = 0.16, rfl = 0.3, hy = -0.10}],
			[0.24, {tilt = -190, air = 0.42, raz = -10, rr = 0.60, rh = 1.3, baz = -8, bel = 10, both = 1, lfl = 0.3, rfl = 0.3}],
			[0.40, {tilt = -360, air = 0.0, raz = 6, rr = 0.60, rh = 1.10, baz = 14, bel = -10, both = 1, lfl = 0, rfl = 0, rfz = 0.54, lfz = -0.32, hy = -0.34, cpit = 24, hz = 0.16}],
			[0.54, {raz = 40, rr = 0.46, rh = 0.90, baz = 80, bel = -20, both = 1, cpit = 28}],
			[1.00, {rest = 1}]]},
		# both blades open the guard from inside, then she is above it
		k3 = {dur = 1.24, cancel = 0.84, hold = 0.40, hits = [[0.10, 0.20, 26, 6, "light"], [0.22, 0.32, 26, 6, "light", "l"], [0.56, 0.72, 78, 16, "heavy", "b"]], go = [0.02, 0.64, 3.0], sfx = "swing2", quake = 0.12, keys = [
			[0.0, {raz = 34, rr = 0.42, rh = 1.1, baz = 60, bel = 10, both = 1, cyaw = 0, hyaw = 0, hy = -0.30, cpit = 18}],
			[0.14, {raz = -14, rr = 0.62, rh = 1.3, baz = -10, bel = 6, cyaw = -26, hyaw = -14, rfl = 0.1, rfz = 0.5, hz = 0.14, laz = 30, lr = 0.42, lh = 1.0, lbaz = -30, lbel = 0}],
			[0.26, {raz = -80, rr = 0.52, rh = 1.5, baz = -110, bel = 24, laz = 12, lr = 0.62, lh = 1.3, lbaz = 10, lbel = 6, cyaw = 26, hyaw = 14, rfl = 0, lfl = 0.1, lfz = 0.3}],
			[0.38, {raz = -80, rr = 0.52, rh = 1.7, baz = -120, bel = 50, both = 1, cyaw = 0, hyaw = 0, hy = -0.40, lfl = 0, cpit = 10}],
			[0.50, {flip = 170, air = 0.72, hy = 0.0, lfl = 0.4, rfl = 0.4, raz = -30, rh = 1.8, both = 1, baz = -40, bel = 70}],
			[0.64, {flip = 360, air = 0, raz = -4, rr = 0.60, rh = 0.98, baz = 4, bel = -20, both = 1, hy = -0.46, cpit = 34, lfl = 0, rfl = 0, rfz = 0.50, lfz = -0.40, hz = 0.12}],
			[0.80, {hy = -0.46}],
			[1.24, {rest = 1}]]},
		# crosses the blades and passes, and the cold follows
		surge = {type = "surge", dur = 0.98, cancel = 0.64, hits = [], surge = 0.36, burst = [3.2, 88, 24, "heavy"], go = [0.20, 0.42, 4.6], track = 0.30, sfx = "swing2", quake = 0.3, keys = [
			[0.0, {raz = 30, rr = 0.36, rh = 1.3, baz = 60, bel = 50, both = 1, cyaw = 0, hyaw = 0, hy = -0.30, cpit = 14}],
			[0.20, {raz = 40, rr = 0.34, baz = 70, both = 1, hy = -0.50, cpit = 34, rfl = 0.08, rfz = 0.3}],
			[0.37, {raz = -40, rr = 0.64, rh = 1.24, baz = -46, bel = 4, both = 1, hy = -0.26, hz = 0.24, cpit = 10, rfl = 0, rfz = 0.66, lfz = -0.46}],
			[0.48, {raz = -88, rr = 0.60, rh = 1.44, baz = -110, bel = 16, both = 1, cpit = -14}],
			[0.98, {rest = 1}]]},
		# climbs the spine with five quick stabs and somersaults off the shoulders
		stab = {back = 1, dur = 1.30, cancel = 0.92, hits = [[0.07, 0.14, 21, 3, "light"], [0.16, 0.23, 21, 3, "light", "l"], [0.25, 0.32, 21, 3, "light"], [0.34, 0.41, 21, 3, "light", "l"], [0.56, 0.72, 70, 14, "knock", "b"]], go = [0.02, 0.60, 1.8], near = 0.7, sfx = "swing2", keys = [
			[0.0, {raz = -40, rr = 0.34, rh = 1.2, baz = 0, bel = 0, laz = 40, lr = 0.34, lh = 1.2, lbaz = 0, lbel = 0, cyaw = -30, hyaw = -14, hy = -0.30, cpit = 16}],
			[0.10, {raz = -4, rr = 0.64, rh = 1.10, bel = 8, cyaw = 26, laz = 50, lr = 0.32, hz = 0.14, rfz = 0.5}],
			[0.19, {raz = -44, rr = 0.34, rh = 1.2, laz = 4, lr = 0.64, lh = 1.20, lbel = 8, cyaw = -26, hy = -0.22}],
			[0.28, {raz = -4, rr = 0.64, rh = 1.34, laz = 46, lr = 0.34, lh = 1.3, cyaw = 26, hy = -0.12}],
			[0.37, {raz = -44, rr = 0.36, rh = 1.4, laz = 4, lr = 0.64, lh = 1.48, cyaw = -26, hy = -0.04, lfl = 0.3, lfz = 0.4}],
			[0.48, {flip = -90, air = 0.60, raz = -60, rr = 0.5, rh = 1.6, baz = -80, bel = 30, both = 1, cyaw = 0, hyaw = 0, lfl = 0.4, rfl = 0.4, cpit = -10}],
			[0.66, {flip = -360, air = 0.12, raz = -2, rr = 0.62, rh = 1.12, baz = 4, bel = 0, both = 1, cpit = 26, lfl = 0.05, rfl = 0.1, hy = -0.22, hz = 0.10}],
			[0.78, {air = 0, hy = -0.44, raz = 30, baz = 60, bel = -16, both = 1, lfl = 0, rfl = 0, rfz = 0.46}],
			[1.30, {rest = 1}]]}}},
	ember = {weapon_name = "Ember Fists", draw = "l3", string = ["h1", "k2", "k3", "h3"], moves = {
		# hooks to the ribs from below, first one side and then the other
		k2 = {dur = 1.06, cancel = 0.64, hold = 0.08, armor = true, hits = [[0.16, 0.28, 34, 10, "light", "l"], [0.36, 0.50, 58, 18, "heavy"]], go = [0.04, 0.44, 1.7], near = 0.72, sfx = "swing_heavy", keys = [
			[0.0, {laz = 90, lr = 0.46, lh = 0.86, cyaw = 58, hyaw = 34, hy = -0.36, raz = -20, rr = 0.36, rh = 1.4, cpit = 18}],
			[0.21, {laz = 4, lr = 0.58, lh = 1.12, lbel = -20, cyaw = -34, hyaw = -22, hy = -0.24, hz = 0.16, lfz = 0.54, crol = 14, cpit = 8}],
			[0.30, {laz = -20, lr = 0.40, lh = 1.40, lbel = 20, raz = -88, rr = 0.46, rh = 0.80, cyaw = -62, hyaw = -36, hy = -0.40, crol = 16, rfl = 0.08, rfz = 0.1}],
			[0.42, {raz = -2, rr = 0.60, rh = 1.18, baz = 0, bel = -20, cyaw = 40, hyaw = 26, hy = -0.16, rfl = 0, rfz = 0.56, lfz = -0.30, crol = -14, hz = 0.2, laz = 60, lr = 0.36}],
			[0.54, {rh = 1.5, raz = 20, rr = 0.5, cyaw = 56, hy = -0.08, bel = 0}],
			[1.06, {rest = 1}]]},
		# stamp, elbow, and a wheel kick that brings the heel down like an axe
		k3 = {dur = 1.34, cancel = 0.92, hold = 0.36, armor = true, hits = [[0.14, 0.28, 38, 12, "light"], [0.56, 0.72, 72, 20, "heavy", "rf"]], go = [0.04, 0.62, 2.6], near = 0.76, sfx = "swing_heavy", quake = 0.28, keys = [
			[0.0, {raz = -80, rr = 0.40, rh = 1.2, cyaw = -56, hyaw = -32, hy = -0.20, laz = 20, lr = 0.5, lh = 1.3, rfl = 0.2, rfz = 0.2}],
			[0.19, {raz = 30, rr = 0.26, rh = 1.36, elb = 1, baz = 80, cyaw = 78, hyaw = 50, rfl = 0, rfz = 0.60, lfz = -0.36, hz = 0.22, hy = -0.36, cpit = 14}],
			[0.34, {elb = 0, spin = 60, raz = -40, rr = 0.42, cyaw = 20, hyaw = 10, hy = -0.28, lfl = 0.1, lfz = 0.2}],
			[0.50, {spin = 270, rfl = 1.10, rfz = 0.40, rfx = -0.10, hpit = -24, cpit = -20, hy = -0.02, lfl = 0, air = 0.10, cyaw = 0, hyaw = 0, laz = 80, lr = 0.5}],
			[0.64, {spin = 360, rfl = 0.62, rfz = 0.88, rfx = 0, hpit = -10, cpit = -4, air = 0, hz = 0.06}],
			[0.76, {rfl = 0, rfz = 0.60, hpit = 6, cpit = 24, hy = -0.38, lfz = -0.34}],
			[1.34, {rest = 1}]]},
		# one palm, one inch, and the furnace door opens
		surge = {type = "surge", dur = 1.14, cancel = 0.76, armor = true, hits = [], surge = 0.42, burst = [3.1, 78, 22, "knock"], boom = 0.42, go = [0.18, 0.42, 3.8], track = 0.34, near = 0.72, sfx = "swing_heavy", quake = 0.5, keys = [
			[0.0, {raz = -70, rr = 0.30, rh = 1.0, bel = 60, cyaw = -50, hyaw = -34, hy = -0.36, laz = 10, lr = 0.5, lh = 1.3, cpit = 14}],
			[0.24, {raz = -84, rr = 0.40, cyaw = -80, hyaw = -50, hy = -0.46, rfl = 0.18, rfz = 0.2}],
			[0.41, {raz = 0, rr = 0.74, rh = 1.26, baz = 0, bel = 84, cyaw = 48, hyaw = 32, hz = 0.28, hy = -0.36, rfl = 0, rfz = 0.70, lfz = -0.46, laz = 100, lr = 0.5, lh = 1.1, cpit = 14}],
			[0.62, {rr = 0.72}],
			[1.14, {rest = 1}]]},
		# both palms on the spine, very gently, and then not gently at all
		stab = {back = 1, dur = 1.34, cancel = 0.94, armor = true, hits = [[0.10, 0.22, 30, 6, "light", "b"], [0.46, 0.60, 106, 24, "knock", "b"]], boom = 0.47, go = [0.02, 0.50, 1.6], near = 0.66, sfx = "swing_heavy", quake = 0.3, keys = [
			[0.0, {raz = -30, rr = 0.34, rh = 1.2, baz = 0, bel = 70, both = 1, cyaw = 0, hyaw = 0, hy = -0.26, cpit = 10}],
			[0.14, {raz = -9, rr = 0.66, rh = 1.24, both = 1, bel = 84, hz = 0.12, lfz = 0.50, hy = -0.26}],
			[0.36, {raz = -14, rr = 0.42, rh = 1.10, both = 1, hz = -0.12, hy = -0.44, cpit = 24, lfl = 0.12}],
			[0.50, {raz = -8, rr = 0.76, rh = 1.26, both = 1, hz = 0.30, hy = -0.34, cpit = 16, lfl = 0, lfz = 0.66, rfz = -0.46}],
			[0.74, {rr = 0.74}],
			[1.34, {rest = 1}]]}}},
	immortal = {weapon_name = "Bamboo Spear", draw = "l3", string = ["h1", "k2", "k3", "h3"], moves = {
		# loses hold of the shaft, catches it behind the back, and that turns out to be a blow
		k2 = {dur = 1.10, cancel = 0.68, hold = 0.10, hits = [[0.18, 0.32, 44, 8, "light"], [0.40, 0.55, 80, 15, "heavy"]], go = [0.04, 0.48, 1.8], sfx = "swing2", keys = [
			[0.0, {l2h = 0, raz = 20, rr = 0.46, rh = 1.2, baz = 140, bel = 6, cyaw = 40, hyaw = 20, hy = -0.20, crol = 16, laz = 90, lr = 0.5, lh = 1.3}],
			[0.10, {spin = -80, hx = 0.12, crol = 24, hy = -0.30}],
			[0.24, {spin = -270, raz = -14, rr = 0.60, rh = 1.0, baz = -10, bel = -4, cyaw = 0, hyaw = 0, crol = -16, hx = -0.08, lfl = 0.08}],
			[0.34, {spin = -360, raz = -96, rr = 0.42, rh = 1.05, baz = -30, bel = 0, l2h = 1, cyaw = -56, hyaw = -34, lfl = 0, hy = -0.40, crol = 10}],
			[0.46, {raz = -14, rr = 0.64, rh = 1.30, baz = 2, bel = 12, l2h = 0.2, cyaw = 30, hyaw = 16, hz = 0.22, hy = -0.22, lfz = 0.64, crol = -14, laz = 100}],
			[0.60, {rr = 0.58, crol = 8, hx = 0.08}],
			[1.10, {rest = 1}]]},
		# falls flat on his back, almost, and the spear stirs the air on the way up
		k3 = {dur = 1.36, cancel = 0.94, hold = 0.44, low = [0.22, 0.46], hits = [[0.12, 0.24, 40, 8, "light"], [0.58, 0.74, 102, 19, "heavy"]], go = [0.04, 0.66, 2.8], sfx = "swing_heavy", quake = 0.2, keys = [
			[0.0, {l2h = 0.4, raz = -80, rr = 0.42, rh = 1.1, baz = -90, bel = 4, cyaw = -46, hyaw = -26, hy = -0.20, crol = -12}],
			[0.18, {l2h = 0, raz = -4, rr = 0.62, rh = 1.12, baz = 8, bel = 0, cyaw = 26, hyaw = 12, hz = 0.10, laz = 100, lr = 0.5, lh = 1.2}],
			[0.32, {raz = 30, baz = 90, rh = 1.0, hy = -0.56, hpit = -34, cpit = -44, crol = 20, hz = -0.10, lfz = 0.44, look = 0.5}],
			[0.46, {spin = 160, raz = -20, rr = 0.46, rh = 1.7, baz = -20, bel = 80, hpit = 0, cpit = -10, hy = -0.10, crol = 0, air = 0.20, rfl = 0.3}],
			[0.65, {spin = 360, air = 0, raz = -6, rr = 0.62, rh = 1.0, baz = 2, bel = -14, hy = -0.44, cpit = 34, rfl = 0, rfz = 0.54, lfz = -0.36, hz = 0.18, look = 0.8}],
			[0.82, {hy = -0.42, crol = -10}],
			[1.36, {rest = 1}]]},
		# breathes out. The gale is only the hiccup
		surge = {type = "surge", dur = 1.10, cancel = 0.74, hits = [], surge = 0.42, burst = [3.6, 98, 24, "launch"], go = [0.24, 0.44, 3.6], track = 0.34, sfx = "swing_heavy", quake = 0.35, keys = [
			[0.0, {l2h = 0, raz = -70, rr = 0.50, rh = 1.3, baz = -120, bel = 20, cyaw = -40, hyaw = -24, crol = -20, hx = -0.10, hy = -0.20, laz = 40, lr = 0.4, lh = 1.3}],
			[0.22, {spin = 60, crol = -30, hy = -0.46, baz = -160, rh = 0.90, cpit = 20}],
			[0.42, {spin = 360, raz = -8, rr = 0.64, rh = 1.24, baz = 4, bel = 14, cyaw = 22, hyaw = 10, crol = 14, hx = 0.08, hy = -0.22, hz = 0.2, lfz = 0.62, rfz = -0.4, cpit = 4, laz = 110, lr = 0.55, lh = 1.5}],
			[0.56, {raz = 40, baz = 100, bel = 34, rh = 1.7, cpit = -16}],
			[1.10, {rest = 1}]]},
		# takes the legs away and is somehow already lying underneath
		stab = {back = 1, dur = 1.40, cancel = 0.98, hits = [[0.14, 0.28, 48, 9, "launch"], [0.58, 0.74, 108, 16, "knock"]], go = [0.03, 0.60, 1.5], low = [0.02, 0.40], sfx = "swing2", quake = 0.2, keys = [
			[0.0, {l2h = 0, raz = -80, rr = 0.50, rh = 0.70, baz = -120, bel = -4, cyaw = -40, hyaw = -24, hy = -0.50, cpit = 30, laz = 90, lr = 0.5, lh = 0.9, crol = -14}],
			[0.20, {raz = 0, rr = 0.60, rh = 0.60, baz = 10, bel = -8, cyaw = 26, hyaw = 14, hy = -0.56, crol = 10}],
			[0.34, {raz = 30, baz = 110, rr = 0.46, rh = 0.80, cyaw = 50, hyaw = 26, hy = -0.46}],
			[0.46, {spin = 180, raz = -40, rr = 0.40, rh = 1.1, baz = -20, bel = 50, cyaw = -20, hyaw = -10, crol = 0, hy = -0.36, l2h = 1}],
			[0.64, {spin = 360, raz = -14, rr = 0.58, rh = 1.62, baz = 0, bel = 34, cyaw = 16, hyaw = 8, hy = -0.10, hz = 0.16, cpit = -8, l2h = 0.4, lfz = 0.5}],
			[0.80, {rh = 1.5, crol = 8}],
			[1.40, {rest = 1}]]}}},
	puppeteer = {weapon_name = "Chain Sickle", draw = "l2", string = ["h1", "k2", "k3", "h3"], moves = {
		# strings cross over: the arm goes one way and the sickle the other
		k2 = {dur = 1.02, cancel = 0.64, hold = 0.07, reach = 2.7, hits = [[0.18, 0.28, 44, 7, "light"], [0.40, 0.52, 92, 16, "heavy"]], go = [0.04, 0.44, 1.4], sfx = "swing2", keys = [
			[0.0, {raz = 30, rr = 0.48, rh = 1.5, baz = 150, bel = 10, len = 0.9, cyaw = 44, hyaw = 24, hy = -0.10, crol = -14}],
			[0.10, {baz = 110, len = 1.6, crol = -20, hy = -0.22}],
			[0.21, {raz = -10, rr = 0.62, rh = 1.20, baz = 0, bel = 0, len = 2.3, cyaw = -10, hyaw = -6, crol = 10, lfl = 0.08}],
			[0.30, {raz = -70, rr = 0.56, baz = -120, len = 1.7, rh = 1.5, cyaw = -50, hyaw = -28, lfl = 0, cpit = -10, hy = 0.02}],
			[0.38, {baz = -90, bel = 10, len = 1.8, rh = 1.0, cpit = 20, hy = -0.34}],
			[0.46, {raz = -4, rr = 0.64, rh = 1.06, baz = 4, bel = 0, len = 2.4, cyaw = 20, hyaw = 10, lfz = 0.46, cpit = 14}],
			[0.56, {raz = 40, baz = 120, len = 1.9, cyaw = 54, hyaw = 28}],
			[1.02, {rest = 1}]]},
		# hoisted off the floor and let drop, the sickle first
		k3 = {dur = 1.28, cancel = 0.86, hold = 0.36, reach = 2.7, hits = [[0.14, 0.26, 40, 7, "light"], [0.58, 0.72, 116, 19, "heavy"]], go = [0.05, 0.62, 2.2], sfx = "swing_heavy", quake = 0.24, keys = [
			[0.0, {raz = -50, rr = 0.50, rh = 1.0, baz = -120, bel = -6, len = 1.0, cyaw = -40, hyaw = -20, hy = -0.26, crol = 16}],
			[0.17, {raz = -8, rr = 0.62, rh = 1.12, baz = -2, bel = 0, len = 2.3, cyaw = 10, hyaw = 6, crol = -8, lfz = 0.4}],
			[0.28, {raz = 20, baz = 90, len = 1.5, rh = 1.5, cyaw = 40, hyaw = 20}],
			[0.46, {spin = 200, raz = -20, rr = 0.36, rh = 2.0, baz = 0, bel = 110, len = 1.6, air = 0.66, hy = 0.04, cpit = -30, cyaw = 0, hyaw = 0, crol = 0, laz = 70, lr = 0.5, lh = 0.9, lfl = 0.1, rfl = 0.26}],
			[0.64, {spin = 360, raz = 0, rr = 0.62, rh = 1.20, bel = -8, len = 2.4, air = 0, cpit = 40, hy = -0.42, lfl = 0, rfl = 0, lfz = 0.5, rfz = -0.34}],
			[0.82, {rh = 0.95, bel = -14}],
			[1.28, {rest = 1}]]},
		# every string pulled at once
		surge = {type = "surge", dur = 1.10, cancel = 0.74, hits = [], surge = 0.42, burst = [4.2, 88, 24, "hook"], go = [0.20, 0.40, 1.6], track = 0.36, sfx = "swing_heavy", quake = 0.3, keys = [
			[0.0, {raz = -90, rr = 0.50, rh = 1.5, baz = -140, bel = 10, len = 1.0, cyaw = -50, hyaw = -28, hy = -0.10, crol = 18, laz = 70, lr = 0.5, lh = 1.0}],
			[0.22, {spin = 80, air = 0.16, len = 1.8, crol = -20, hy = 0.02, laz = 90, lh = 1.7}],
			[0.42, {spin = 360, air = 0, raz = -6, rr = 0.66, rh = 1.20, baz = -4, bel = 0, len = 3.0, cyaw = 14, hyaw = 8, crol = 0, hy = -0.32, lfz = 0.54, rfz = -0.4, laz = 60, lh = 1.4}],
			[0.60, {raz = -80, rr = 0.44, rh = 1.10, baz = -20, len = 1.2, cyaw = -60, hyaw = -34, hz = -0.10, cpit = -10}],
			[1.10, {rest = 1}]]},
		# a loop of chain, a jerk back, and a knee waiting where they land
		stab = {back = 1, dur = 1.34, cancel = 0.96, reach = 2.4, hits = [[0.13, 0.24, 62, 9, "light"], [0.56, 0.74, 92, 16, "knock", "rf"]], go = [0.30, 0.60, 1.6], near = 0.86, sfx = "swing2", keys = [
			[0.0, {raz = -60, rr = 0.52, rh = 1.6, baz = -90, bel = 6, len = 1.2, cyaw = -40, hyaw = -20, hy = -0.10}],
			[0.17, {raz = 0, rr = 0.62, rh = 1.46, baz = 0, bel = 0, len = 1.7, cyaw = 16, hyaw = 8, laz = 30, lr = 0.5, lh = 1.4, lfz = 0.4}],
			[0.34, {raz = -50, rr = 0.36, rh = 1.2, baz = 10, len = 0.9, cyaw = -44, hyaw = -24, hz = -0.12, cpit = -14, laz = 20, lr = 0.36, hy = -0.22}],
			[0.50, {rfl = 0.50, rfz = 0.3, hy = 0.0, hz = 0.06, cpit = -10, hyaw = 20}],
			[0.64, {rfl = 0.84, rfz = 0.86, rfx = 0, hpit = -18, cpit = -26, crol = 10, raz = -90, rr = 0.5, laz = 90, lr = 0.5}],
			[0.80, {rfl = 0, rfz = 0.4, hpit = 0, cpit = 10, hy = -0.24, crol = 0}],
			[1.34, {rest = 1}]]}}}}

const SECOND := {
	warden = Wanderers.WARDEN_SECOND, viper = Wanderers.VIPER_SECOND, crow = Wanderers.CROW_SECOND,
	# reach the sword does not have
	crane = {weapon_name = "Heron Spear", weapon = "qiang", dual = false, gap = -0.36, blade = [0.40, 1.52], near = 1.42, range = 3.4, armor = false, draw = "l3", note = "Long reach, fewer cuts",
		borrow = {a1 = ["immortal", "a1", 1.05, 0.90], a2 = ["immortal", "a2", 1.05, 0.88], dash = ["immortal", "l5", 1.0, 0.85]},
		stance = {hy = -0.17, hyaw = -43, cyaw = -52, cpit = 7, raz = -90, rr = 0.36, rh = 1.00, baz = 8, bel = 9, l2h = 1, laz = 30, lr = 0.44, lh = 1.15, lfx = 0.13, lfz = 0.36, lfy = 6, rfx = -0.15, rfz = -0.36, rfy = -62, look = 0.9},
		guard = {hy = -0.16, hyaw = -20, cyaw = -20, cpit = 4, raz = -46, rr = 0.42, rh = 1.05, baz = 78, bel = 30, l2h = 1, lfx = 0.14, lfz = 0.28, rfx = -0.16, rfz = -0.26, rfy = -50},
		sprint_pose = {hy = -0.11, hpit = 14, cpit = 32, cyaw = -20, hyaw = -6, l2h = 0, raz = -104, rr = 0.42, rh = 0.98, baz = -174, bel = 12, laz = 80, lr = 0.46, lh = 1.10},
		light = ["l1", "l2", "l3", "l4"], sprint_light = "dash", heavy = {neutral = "h1", early = "h2", late = "h3", sprint = "h1"}, string = ["h1", "h2", "h3"],
		moves = {
			# a single straight line
			l1 = {dur = 0.68, cancel = 0.32, hits = [[0.12, 0.23, 46, 7, "light"]], go = [0.02, 0.20, 1.3], sfx = "swing1", keys = [
				[0.0, {raz = -112, rr = 0.44, rh = 1.00, baz = 4, bel = 3, cyaw = -70, hyaw = -46, hy = -0.18}],
				[0.07, {lfl = 0.12, lfz = 0.44}],
				[0.16, {raz = -18, rr = 0.64, rh = 1.18, baz = 1, bel = 1, l2h = 0.3, cyaw = 28, hyaw = 14, hz = 0.18, hy = -0.26, lfl = 0, lfz = 0.64, cpit = 12, laz = 110, lr = 0.5, lh = 1.25}],
				[0.24, {rr = 0.60}],
				[0.40, {raz = -64, rr = 0.42, l2h = 1, cyaw = -24, hyaw = -16}],
				[0.68, {rest = 1}]]},
			# down at the shin and up at the throat
			l2 = {dur = 0.82, cancel = 0.44, hits = [[0.09, 0.18, 32, 5, "light"], [0.27, 0.38, 36, 6, "light"]], go = [0.02, 0.34, 1.6], sfx = "swing1", keys = [
				[0.0, {raz = -100, rr = 0.42, rh = 1.10, baz = 2, bel = -16, cyaw = -58, hyaw = -36, hy = -0.36, cpit = 20}],
				[0.13, {raz = -20, rr = 0.62, rh = 0.88, bel = -16, cyaw = 22, hyaw = 10, hz = 0.12, lfz = 0.56, l2h = 0.6}],
				[0.21, {raz = -88, rr = 0.42, rh = 1.05, bel = 14, l2h = 1, cyaw = -56, hyaw = -36, rfl = 0.10, rfz = 0.1, cpit = 6}],
				[0.32, {raz = -16, rr = 0.64, rh = 1.42, bel = 16, l2h = 0.4, cyaw = 30, hyaw = 16, rfl = 0, rfz = 0.54, lfz = -0.30, hy = -0.12, hz = 0.20, cpit = -4}],
				[0.46, {raz = -60, rr = 0.42, rh = 1.2, l2h = 1, cyaw = -14}],
				[0.82, {rest = 1}]]},
			# the whole shaft goes round, passed from hand to hand behind the back
			l3 = {dur = 0.96, cancel = 0.56, hits = [[0.12, 0.24, 30, 6, "light"], [0.36, 0.48, 40, 8, "light"]], go = [0.03, 0.44, 1.7], sfx = "swing2", keys = [
				[0.0, {l2h = 0, raz = -70, rr = 0.52, rh = 1.3, baz = -110, bel = 6, cyaw = -44, hyaw = -24, hy = -0.16, laz = 80, lr = 0.5, lh = 1.4}],
				[0.17, {spin = 40, raz = -8, rr = 0.62, rh = 1.24, baz = -30, bel = 2, cyaw = 14, hyaw = 6, rfl = 0.10, rfz = 0.2}],
				[0.29, {spin = 200, raz = -40, baz = -70, rh = 1.10, crol = 12, air = 0.12, lfl = 0.12, cyaw = 0, hyaw = 0}],
				[0.42, {spin = 372, raz = -10, rr = 0.64, rh = 0.98, baz = -12, bel = -4, air = 0, lfl = 0, rfl = 0, hy = -0.36, cpit = 16, crol = 0, rfz = 0.44, lfz = -0.30}],
				[0.52, {spin = 360, raz = 40, baz = 110, rr = 0.5, cyaw = 50, hyaw = 26}],
				[0.96, {rest = 1}]]},
			# plants the point and runs round it on the air, both feet landing
			l4 = {dur = 1.28, cancel = 0.88, hits = [[0.26, 0.38, 42, 8, "light", "lf"], [0.44, 0.58, 72, 15, "knock", "rf"]], go = [0.06, 0.54, 2.4], near = 1.0, sfx = "swing2", keys = [
				[0.0, {raz = -30, rr = 0.46, rh = 1.35, baz = 0, bel = 40, cyaw = -20, hyaw = -10, hy = -0.20}],
				[0.16, {raz = -20, rr = 0.50, rh = 1.50, baz = 10, bel = -58, l2h = 0.8, hy = -0.10, cpit = 14, rfl = 0.2, rfz = 0.2}],
				[0.31, {air = 0.40, spin = -10, lfl = 0.62, lfz = 0.92, lfx = 0.0, rfl = 0.4, hpit = -26, cpit = -30, tilt = 14, l2h = 0}],
				[0.40, {lfz = 0.3, lfl = 0.4, spin = -20}],
				[0.50, {air = 0.40, spin = -20, rfl = 0.70, rfz = 0.90, rfx = 0, hpit = -34, cpit = -40, tilt = -10, laz = 100, lr = 0.5, lh = 1.4}],
				[0.68, {air = 0, spin = 0, tilt = 0, rfl = 0, rfz = 0.4, lfl = 0, lfz = -0.2, hpit = 0, cpit = 14, hy = -0.36, bel = 10}],
				[1.28, {rest = 1}]]},
			# up over the shoulder, all the way down
			h1 = {dur = 1.18, cancel = 0.76, hold = 0.20, hits = [[0.40, 0.54, 112, 21, "heavy"]], go = [0.18, 0.48, 2.6], sfx = "swing_heavy", quake = 0.16, keys = [
				[0.0, {raz = -60, rr = 0.42, rh = 1.3, baz = -30, bel = 60, cyaw = -40, hyaw = -24, hy = -0.12}],
				[0.22, {raz = -20, rr = 0.34, rh = 1.92, baz = 0, bel = 116, cpit = -24, hy = 0.02, cyaw = -16, hyaw = -8, lfl = 0.24, lfz = 0.3}],
				[0.45, {raz = -6, rr = 0.60, rh = 1.12, baz = 0, bel = -4, cpit = 32, hy = -0.40, hz = 0.18, lfl = 0, lfz = 0.62, rfz = -0.44, cyaw = 6, hyaw = 2}],
				[0.60, {rh = 1.0, bel = -10}],
				[1.18, {rest = 1}]]},
			# the beak catches under the arm and lifts
			h2 = {dur = 1.06, cancel = 0.66, hold = 0.10, hits = [[0.26, 0.42, 90, 17, "launch"]], go = [0.06, 0.36, 1.8], sfx = "swing_heavy", keys = [
				[0.0, {raz = -70, rr = 0.46, rh = 0.86, baz = -60, bel = -14, cyaw = -50, hyaw = -30, hy = -0.36, cpit = 26}],
				[0.14, {baz = -80, bel = -18, hy = -0.46, cyaw = -62, crol = 12}],
				[0.32, {raz = -6, rr = 0.60, rh = 1.06, baz = -2, bel = 14, l2h = 0.6, cyaw = 14, hyaw = 6, hy = -0.20, hz = 0.18, rfl = 0.1, rfz = 0.4}],
				[0.45, {raz = 14, rr = 0.46, rh = 1.86, baz = 20, bel = 74, cyaw = 34, hyaw = 16, hy = 0.03, cpit = -24, rfl = 0, crol = -8}],
				[1.06, {rest = 1}]]},
			# three pecks and then the whole bird
			h3 = {dur = 1.42, cancel = 1.0, hold = 0.52, hits = [[0.08, 0.15, 24, 5, "light"], [0.21, 0.28, 24, 5, "light"], [0.34, 0.41, 24, 5, "light"], [0.66, 0.82, 98, 18, "knock"]], go = [0.02, 0.76, 4.2], sfx = "swing1", keys = [
				[0.0, {raz = -96, rr = 0.42, rh = 1.1, baz = 2, bel = 6, cyaw = -54, hyaw = -34, hy = -0.18}],
				[0.11, {raz = -18, rr = 0.62, rh = 1.3, bel = 6, cyaw = 20, hyaw = 8, l2h = 0.6, lfz = 0.5}],
				[0.18, {raz = -80, rr = 0.42, cyaw = -40, l2h = 1}],
				[0.24, {raz = -18, rr = 0.62, rh = 0.96, bel = -8, cyaw = 22, l2h = 0.6, hy = -0.30, rfl = 0.1, rfz = 0.3}],
				[0.31, {raz = -80, rr = 0.42, cyaw = -40, l2h = 1, rfl = 0}],
				[0.37, {raz = -16, rr = 0.64, rh = 1.24, bel = 2, cyaw = 26, l2h = 0.6}],
				[0.56, {spin = 180, raz = -108, rr = 0.46, rh = 1.1, baz = 0, bel = 0, l2h = 1, cyaw = -76, hyaw = -48, hy = -0.44, lfl = 0.12, lfz = 0.3, rfz = -0.3}],
				[0.73, {spin = 360, raz = -14, rr = 0.68, rh = 1.18, l2h = 0, cyaw = 36, hyaw = 22, hz = 0.26, hy = -0.36, lfl = 0, lfz = 0.74, rfz = -0.54, cpit = 16, laz = 150, lr = 0.56, lh = 1.3}],
				[0.92, {rr = 0.64}],
				[1.42, {rest = 1}]]},
			# rests the shaft along the arm, and crosses the whole court behind it
			azure = {dur = 1.36, cancel = 1.0, type = "azure", hits = [[0.54, 0.74, 122, 27, "heavy"]], go = [0.48, 0.76, 6.4], sfx = "swing_heavy", glint = 0.05, track = 0.52, keys = [
				[0.0, {raz = -80, rr = 0.42, rh = 1.2, baz = 0, bel = 4, cyaw = -50, hyaw = -30, hy = -0.16}],
				[0.30, {raz = -124, rr = 0.48, rh = 1.42, baz = 0, bel = -2, cyaw = -92, hyaw = -56, hy = -0.44, hz = -0.12, cpit = 8, lfz = 0.40}],
				[0.48, {hy = -0.48}],
				[0.60, {raz = -14, rr = 0.68, rh = 1.24, l2h = 0, cyaw = 36, hyaw = 22, hz = 0.26, hy = -0.34, lfz = 0.74, rfz = -0.54, cpit = 18, laz = 150, lr = 0.56, lh = 1.35}],
				[0.80, {rr = 0.66}],
				[1.36, {rest = 1}]]}}},
	# speed the great blade does not have
	rakshasa = {weapon_name = "Tiger Axes", weapon = "axe", dual = true, gap = 0.09, blade = [0.30, 0.72], near = 1.06, range = 2.8, armor = true, draw = "l2", note = "Quick, relentless, short",
		borrow = {a1 = ["swallow", "a1", 0.86, 1.45], a2 = ["swallow", "a2", 0.90, 1.25], dash = ["swallow", "l6", 0.86, 1.25]},
		stance = {hy = -0.20, hyaw = -17, cyaw = -19, cpit = 15, raz = -40, rr = 0.42, rh = 1.10, baz = -6, bel = 40, laz = 34, lr = 0.46, lh = 1.28, lbaz = -10, lbel = 46, lfx = 0.21, lfz = 0.33, lfy = 12, rfx = -0.21, rfz = -0.33, rfy = -53, look = 0.9},
		guard = {hy = -0.19, hyaw = -4, cyaw = -4, cpit = 12, raz = 10, rr = 0.42, rh = 1.18, baz = 44, bel = 50, laz = -10, lr = 0.38, lh = 1.26, lbaz = -44, lbel = 50, lfx = 0.20, lfz = 0.28, rfx = -0.22, rfz = -0.28, rfy = -45},
		sprint_pose = {hy = -0.16, hpit = 16, cpit = 34, cyaw = 0, hyaw = 0, raz = -112, rr = 0.46, rh = 0.90, baz = -150, bel = 0, laz = 112, lr = 0.46, lh = 0.90, lbaz = 150, lbel = 0},
		light = ["l1", "l2", "l3", "l4"], sprint_light = "dash", heavy = {neutral = "h1", early = "h2", late = "h3", sprint = "h1"}, string = ["h1", "h2", "h3"],
		moves = {
			# one, two, like splitting wood
			l1 = {dur = 0.84, cancel = 0.42, hits = [[0.12, 0.24, 30, 7, "light"], [0.28, 0.40, 30, 7, "light", "l"]], go = [0.03, 0.34, 1.6], sfx = "swing1", keys = [
				[0.0, {raz = -50, rr = 0.42, rh = 1.7, baz = -40, bel = 90, cyaw = -46, hyaw = -26, hy = -0.10, laz = 50, lr = 0.42, lh = 1.4}],
				[0.17, {raz = 6, rr = 0.58, rh = 1.10, baz = 16, bel = -6, cyaw = 34, hyaw = 18, hy = -0.28, hz = 0.14, lfz = 0.56, cpit = 22, crol = -10, laz = 60, lr = 0.42, lh = 1.75, lbaz = 40, lbel = 95}],
				[0.33, {raz = 0, rr = 0.40, rh = 0.90, baz = 50, laz = -6, lr = 0.58, lh = 1.08, lbaz = -16, lbel = -8, cyaw = -34, hyaw = -18, rfl = 0.08, rfz = 0.2, crol = 10, cpit = 26}],
				[0.46, {laz = -30, lr = 0.44, lh = 0.90, rfl = 0, cyaw = -44}],
				[0.84, {rest = 1}]]},
			# opens both arms and turns a whole circle through the opponent
			l2 = {dur = 0.94, cancel = 0.54, armor = true, hits = [[0.16, 0.28, 30, 7, "light", "b"], [0.34, 0.46, 30, 7, "light", "b"]], go = [0.04, 0.42, 1.8], sfx = "swing_heavy", keys = [
				[0.0, {raz = -96, rr = 0.52, rh = 1.2, baz = -120, bel = 0, both = 1, cyaw = -20, hyaw = -12, hy = -0.30, cpit = 16}],
				[0.10, {spin = 40, rfl = 0.12, rfz = 0.2}],
				[0.22, {spin = 190, raz = -78, rr = 0.62, rh = 1.18, baz = -82, bel = 2, both = 1, cyaw = 0, hyaw = 0, hy = -0.20, lfl = 0.1}],
				[0.40, {spin = 360, raz = -4, rr = 0.60, rh = 1.10, baz = 2, bel = -4, both = 1, lfl = 0, rfl = 0, hy = -0.32, hz = 0.18, lfz = 0.52, cpit = 22}],
				[0.52, {raz = 34, rr = 0.46, baz = 60, both = 1}],
				[0.94, {rest = 1}]]},
			# hooks the guard down with one, hacks over it with the other
			l3 = {dur = 1.00, cancel = 0.60, hits = [[0.14, 0.26, 26, 7, "light", "l"], [0.38, 0.52, 46, 11, "light"]], go = [0.04, 0.46, 1.7], sfx = "swing1", quake = 0.12, keys = [
				[0.0, {laz = 70, lr = 0.46, lh = 1.5, lbaz = 90, lbel = 30, raz = -60, rr = 0.42, rh = 1.3, cyaw = 40, hyaw = 22, hy = -0.16}],
				[0.19, {laz = 0, lr = 0.60, lh = 1.10, lbaz = -10, lbel = 0, cyaw = -30, hyaw = -16, hy = -0.32, hz = 0.12, lfz = 0.52, raz = -70, rh = 1.8, bel = 100, baz = -60}],
				[0.30, {laz = -10, lr = 0.36, lh = 0.90, lbaz = -30, cyaw = -50, hyaw = -28, raz = -40, rr = 0.40, rh = 1.95, baz = -30, bel = 120, rfl = 0.16, rfz = 0.1, hy = -0.10}],
				[0.45, {raz = 2, rr = 0.60, rh = 1.0, baz = 8, bel = -16, cyaw = 34, hyaw = 20, rfl = 0, rfz = 0.58, lfz = -0.32, hy = -0.38, cpit = 28, hz = 0.18}],
				[0.60, {raz = 20, rh = 0.84, bel = -26}],
				[1.00, {rest = 1}]]},
			# leaves the ground, comes down with both
			l4 = {dur = 1.36, cancel = 0.92, armor = true, hits = [[0.18, 0.30, 33, 8, "light", "body"], [0.58, 0.74, 81, 18, "knock", "b"]], go = [0.05, 0.66, 2.6], near = 0.9, sfx = "swing_heavy", quake = 0.34, keys = [
				[0.0, {raz = -30, rr = 0.36, rh = 1.1, baz = 20, bel = 60, both = 1, cyaw = -20, hyaw = -14, hy = -0.30, cpit = 20}],
				[0.22, {cyaw = 50, hyaw = 36, hz = 0.28, hy = -0.36, lfz = 0.60, rfz = -0.40, crol = -14}],
				[0.46, {air = 0.44, cyaw = 0, hyaw = 0, crol = 0, raz = -26, rr = 0.34, rh = 1.96, baz = -14, bel = 124, both = 1, cpit = -28, hy = 0.04, lfl = 0.4, rfl = 0.46}],
				[0.65, {air = 0, raz = -6, rr = 0.60, rh = 0.92, baz = 6, bel = -24, both = 1, cpit = 44, hpit = 10, hy = -0.50, lfl = 0, rfl = 0, lfz = 0.48, rfz = -0.36}],
				[0.90, {hy = -0.50}],
				[1.36, {rest = 1}]]},
			# both axes drawn back behind the hips, and thrown forward like a gate closing
			h1 = {dur = 1.22, cancel = 0.78, hold = 0.22, armor = true, hits = [[0.40, 0.54, 99, 22, "heavy", "b"]], go = [0.20, 0.48, 2.8], sfx = "swing_heavy", quake = 0.18, keys = [
				[0.0, {raz = -80, rr = 0.50, rh = 1.2, baz = -110, bel = 10, both = 1, cyaw = 0, hyaw = 0, hy = -0.24, cpit = 14}],
				[0.24, {raz = -112, rr = 0.52, rh = 1.24, baz = -160, bel = 14, both = 1, hy = -0.44, cpit = 26, hz = -0.12, lfl = 0.1, lfz = 0.3}],
				[0.45, {raz = 0, rr = 0.58, rh = 1.12, baz = 10, bel = 0, both = 1, cpit = 24, hz = 0.24, hy = -0.32, lfl = 0, lfz = 0.66, rfz = -0.46}],
				[0.58, {raz = 34, rr = 0.42, rh = 1.06, baz = 70, both = 1}],
				[1.22, {rest = 1}]]},
			# the horn side comes up under the chin
			h2 = {dur = 1.10, cancel = 0.70, hold = 0.12, armor = true, hits = [[0.28, 0.44, 84, 18, "launch", "b"]], go = [0.08, 0.38, 1.9], sfx = "swing_heavy", keys = [
				[0.0, {raz = -50, rr = 0.44, rh = 0.80, baz = -70, bel = -30, both = 1, cyaw = 0, hyaw = 0, hy = -0.44, cpit = 34}],
				[0.17, {raz = -70, baz = -110, both = 1, hy = -0.50}],
				[0.34, {raz = -8, rr = 0.60, rh = 1.20, baz = -4, bel = 20, both = 1, hy = -0.16, cpit = 6, hz = 0.18, rfl = 0.08, rfz = 0.4}],
				[0.47, {raz = -20, rr = 0.46, rh = 1.96, baz = -10, bel = 80, both = 1, cpit = -28, hy = 0.05, air = 0.08, rfl = 0}],
				[1.10, {rest = 1}]]},
			# a drumbeat, ending on the big drum
			h3 = {dur = 1.50, cancel = 1.04, hold = 0.54, armor = true, hits = [[0.10, 0.19, 23, 5, "light"], [0.22, 0.31, 23, 5, "light", "l"], [0.34, 0.43, 23, 5, "light"], [0.68, 0.84, 92, 21, "knock", "b"]], go = [0.03, 0.76, 3.6], sfx = "swing_heavy", quake = 0.32, keys = [
				[0.0, {raz = -50, rr = 0.42, rh = 1.7, baz = -50, bel = 80, laz = 20, lr = 0.4, lh = 1.2, cyaw = -40, hyaw = -20, hy = -0.18, cpit = 10}],
				[0.14, {raz = 6, rr = 0.58, rh = 1.06, baz = 20, bel = -8, laz = 50, lh = 1.75, lbaz = 40, lbel = 90, cyaw = 30, hyaw = 16, cpit = 22, lfz = 0.5}],
				[0.26, {laz = -6, lr = 0.58, lh = 1.06, lbaz = -20, lbel = -8, raz = -50, rr = 0.42, rh = 1.75, baz = -40, bel = 90, cyaw = -30, hyaw = -16, rfl = 0.1, rfz = 0.4}],
				[0.38, {raz = 6, rr = 0.58, rh = 1.06, baz = 20, bel = -8, laz = 50, lr = 0.42, lh = 1.5, cyaw = 30, hyaw = 16, rfl = 0}],
				[0.58, {spin = 200, raz = -90, rr = 0.52, rh = 1.6, baz = -120, bel = 40, both = 1, cyaw = 0, hyaw = 0, hy = -0.20, cpit = -8, lfl = 0.2, air = 0.10}],
				[0.75, {spin = 360, raz = -4, rr = 0.62, rh = 1.0, baz = 6, bel = -10, both = 1, hy = -0.44, cpit = 34, lfl = 0, air = 0, lfz = 0.62, rfz = -0.42, hz = 0.2}],
				[0.94, {raz = 20, baz = 40, both = 1}],
				[1.50, {rest = 1}]]},
			# runs with the axes dragging sparks, and does not stop
			azure = {dur = 1.46, cancel = 1.06, type = "azure", armor = true, hits = [[0.60, 0.80, 116, 27, "launch", "b"]], go = [0.44, 0.76, 6.0], sfx = "swing_heavy", glint = 0.05, track = 0.56, quake = 0.2, keys = [
				[0.0, {raz = -70, rr = 0.50, rh = 1.0, baz = -120, bel = -20, both = 1, cyaw = 0, hyaw = 0, hy = -0.24, cpit = 20}],
				[0.36, {raz = -104, rr = 0.54, rh = 0.74, baz = -150, bel = -24, both = 1, hy = -0.50, cpit = 40, hz = -0.10}],
				[0.54, {rfl = 0.16, rfz = 0.4, hy = -0.46}],
				[0.67, {raz = -6, rr = 0.62, rh = 1.10, baz = -2, bel = 10, both = 1, hy = -0.24, cpit = 14, hz = 0.24, rfl = 0, rfz = 0.66, lfz = -0.46}],
				[0.80, {raz = -24, rh = 1.9, bel = 74, baz = -20, both = 1, cpit = -24, hy = 0.0}],
				[1.46, {rest = 1}]]}}},
	# reach the sabers do not have
	swallow = {weapon_name = "Frost Fang", weapon = "changdao", dual = false, gap = 0.21, blade = [0.16, 1.33], near = 1.40, range = 3.3, armor = false, draw = "l3", note = "Long, clean, unhurried",
		borrow = {a1 = ["rakshasa", "a1", 1.16, 0.92], a2 = ["rakshasa", "a2", 1.10, 0.84], dash = ["rakshasa", "h2", 1.20, 0.72]},
		stance = {hy = -0.19, hyaw = -41, cyaw = -47, cpit = 8, raz = -64, rr = 0.36, rh = 1.10, baz = -18, bel = 58, l2h = 1, laz = 20, lr = 0.4, lh = 1.0, lfx = 0.13, lfz = 0.34, lfy = 6, rfx = -0.14, rfz = -0.34, rfy = -60, look = 0.9},
		guard = {hy = -0.16, hyaw = -16, cyaw = -20, cpit = 6, raz = -18, rr = 0.44, rh = 1.18, baz = 74, bel = 34, l2h = 1, lfx = 0.14, lfz = 0.28, rfx = -0.15, rfz = -0.27, rfy = -45},
		sprint_pose = {hy = -0.13, hpit = 16, cpit = 34, cyaw = -26, hyaw = -8, raz = -100, rr = 0.42, rh = 0.92, baz = -166, bel = 0, l2h = 0, laz = 80, lr = 0.42, lh = 1.10},
		light = ["l1", "l2", "l3", "l4"], sprint_light = "dash", heavy = {neutral = "h1", early = "h2", late = "h3", sprint = "h1"}, string = ["h1", "h2", "h3"],
		moves = {
			# drawn from the hip, as if from a sheath
			l1 = {dur = 0.82, cancel = 0.38, hits = [[0.15, 0.28, 66, 10, "light"]], go = [0.03, 0.24, 1.6], sfx = "swing1", keys = [
				[0.0, {raz = 62, rr = 0.36, rh = 0.92, baz = 168, bel = -4, cyaw = 52, hyaw = 30, hy = -0.26, cpit = 14}],
				[0.08, {cyaw = 60, rfl = 0.12, rfz = 0.2}],
				[0.20, {raz = -4, rr = 0.60, rh = 1.20, baz = 4, bel = 4, cyaw = -6, hyaw = -4, l2h = 0, laz = 80, lr = 0.40, lh = 1.0, rfl = 0, rfz = 0.58, lfz = -0.32, hy = -0.28, hz = 0.18}],
				[0.29, {raz = -66, rr = 0.52, rh = 1.42, baz = -100, bel = 16, cyaw = -54, hyaw = -30, crol = 8}],
				[0.44, {raz = -76, baz = -150, bel = 30, rh = 1.5, hy = -0.12, laz = 60}],
				[0.82, {rest = 1}]]},
			# the same line drawn back, higher
			l2 = {dur = 0.86, cancel = 0.42, hits = [[0.17, 0.30, 66, 10, "light"]], go = [0.04, 0.26, 1.5], sfx = "swing2", keys = [
				[0.0, {l2h = 1, raz = -74, rr = 0.42, rh = 1.42, baz = -150, bel = 20, cyaw = -58, hyaw = -34, hy = -0.14}],
				[0.10, {lfl = 0.12, lfz = 0.2, cyaw = -70, hy = -0.24}],
				[0.22, {raz = -4, rr = 0.54, rh = 1.22, baz = -4, bel = 0, cyaw = 4, hyaw = 0, lfl = 0, lfz = 0.60, rfz = -0.36, hy = -0.30, hz = 0.18, cpit = 14}],
				[0.32, {raz = 40, rr = 0.44, rh = 1.10, baz = 110, bel = -8, cyaw = 56, hyaw = 30, crol = -10}],
				[0.48, {raz = 30, rh = 1.4, baz = 170, bel = 24, cyaw = 40, hy = -0.12, crol = 0}],
				[0.86, {rest = 1}]]},
			# turns with the blade held out and still, and the turn does the cutting
			l3 = {dur = 1.02, cancel = 0.60, hits = [[0.16, 0.30, 41, 6, "light"], [0.38, 0.52, 50, 9, "light"]], go = [0.04, 0.48, 1.9], sfx = "swing2", keys = [
				[0.0, {l2h = 0, raz = 50, rr = 0.50, rh = 1.2, baz = 130, bel = 0, cyaw = 48, hyaw = 26, hy = -0.20, laz = 100, lr = 0.5, lh = 1.4}],
				[0.10, {spin = -50, lfl = 0.1}],
				[0.21, {spin = -20, raz = 8, rr = 0.62, rh = 1.18, baz = 12, bel = 0, cyaw = 0, hyaw = 0, hy = -0.12, lfz = 0.4}],
				[0.32, {spin = -190, raz = 0, baz = 0, rh = 1.10, air = 0.12, crol = -8, lfl = 0.12}],
				[0.44, {spin = -360, raz = -2, baz = -4, rh = 0.96, crol = 0, hy = -0.38, air = 0, lfl = 0, rfl = 0.08, cpit = 16}],
				[0.58, {raz = -64, baz = -120, rh = 1.1, cyaw = -50, hyaw = -26, rfl = 0, rfz = 0.3}],
				[1.02, {rest = 1}]]},
			# lets it fall behind her head, and follows it over
			l4 = {dur = 1.34, cancel = 0.94, hits = [[0.18, 0.30, 38, 6, "light"], [0.58, 0.74, 99, 18, "knock"]], go = [0.05, 0.66, 2.8], sfx = "swing_heavy", quake = 0.18, keys = [
				[0.0, {raz = -50, rr = 0.40, rh = 1.0, baz = -90, bel = -10, cyaw = -40, hyaw = -22, hy = -0.34, cpit = 20}],
				[0.23, {raz = 0, rr = 0.56, rh = 1.3, baz = 0, bel = 24, cyaw = 14, hyaw = 8, hy = -0.14, hz = 0.14, cpit = 0, lfz = 0.5}],
				[0.36, {raz = 0, rr = 0.34, rh = 1.9, baz = 10, bel = 100, cyaw = 0, hyaw = 0, hy = -0.20, rfl = 0.2}],
				[0.50, {flip = 150, air = 0.74, hy = 0.0, lfl = 0.36, rfl = 0.40, rh = 1.8, bel = 120}],
				[0.66, {flip = 360, air = 0, raz = 0, rr = 0.60, rh = 1.0, baz = 0, bel = -10, cpit = 36, hy = -0.46, lfl = 0, rfl = 0, lfz = 0.54, rfz = -0.44, hz = 0.12}],
				[0.88, {hy = -0.46}],
				[1.34, {rest = 1}]]},
			# crouches until the blade is hidden, and is past before it shows
			h1 = {dur = 1.20, cancel = 0.78, hold = 0.22, hits = [[0.40, 0.55, 133, 25, "heavy"]], go = [0.30, 0.50, 3.4], sfx = "swing_heavy", keys = [
				[0.0, {raz = 58, rr = 0.36, rh = 0.90, baz = 160, bel = -4, cyaw = 48, hyaw = 28, hy = -0.32, cpit = 20}],
				[0.28, {raz = 70, rr = 0.34, rh = 0.84, baz = 178, cyaw = 74, hyaw = 44, hy = -0.52, cpit = 32, hz = -0.10, rfz = 0.36, lfz = -0.34}],
				[0.46, {raz = -4, rr = 0.64, rh = 1.18, baz = 2, bel = 2, l2h = 0, laz = 130, lr = 0.5, lh = 1.0, cyaw = -10, hyaw = -6, hy = -0.32, hz = 0.24, rfz = 0.74, lfz = -0.52, cpit = 14}],
				[0.58, {raz = -76, rr = 0.56, rh = 1.36, baz = -112, bel = 10, cyaw = -60, hyaw = -34, cpit = 4}],
				[0.78, {baz = -140}],
				[1.20, {rest = 1}]]},
			# a half moon, from the heel to the sky
			h2 = {dur = 1.08, cancel = 0.68, hold = 0.12, hits = [[0.27, 0.43, 104, 18, "launch"]], go = [0.07, 0.37, 1.9], sfx = "swing_heavy", keys = [
				[0.0, {raz = -70, rr = 0.44, rh = 0.80, baz = -130, bel = -20, cyaw = -60, hyaw = -36, hy = -0.40, cpit = 28}],
				[0.16, {baz = -150, bel = -24, hy = -0.50, crol = 14, rfl = 0.08, rfz = 0.0}],
				[0.33, {raz = -4, rr = 0.58, rh = 1.10, baz = -2, bel = 10, cyaw = 8, hyaw = 4, hy = -0.20, hz = 0.18, rfl = 0, rfz = 0.54, lfz = -0.32, cpit = 4, crol = -4}],
				[0.46, {raz = 26, rr = 0.44, rh = 1.92, baz = 60, bel = 74, cyaw = 44, hyaw = 24, hy = 0.04, cpit = -24, air = 0.06}],
				[1.08, {rest = 1}]]},
			# snow, falling: two slow turns and one that is not
			h3 = {dur = 1.46, cancel = 1.02, hold = 0.50, hits = [[0.12, 0.26, 41, 8, "light"], [0.34, 0.48, 41, 8, "light"], [0.66, 0.84, 118, 22, "knock"]], go = [0.04, 0.78, 3.8], sfx = "swing2", quake = 0.16, keys = [
				[0.0, {l2h = 0, raz = -70, rr = 0.52, rh = 1.3, baz = -110, bel = 6, cyaw = -44, hyaw = -24, hy = -0.16, laz = 90, lr = 0.5, lh = 1.4}],
				[0.19, {spin = 14, raz = -10, rr = 0.62, rh = 1.2, baz = -14, bel = 0, cyaw = 0, hyaw = 0, rfl = 0.1, crol = 8}],
				[0.30, {spin = 190, rh = 1.1, rfl = 0, lfl = 0.1}],
				[0.41, {spin = 370, rh = 1.0, crol = -8, hy = -0.32}],
				[0.56, {spin = 560, raz = -40, rr = 0.42, rh = 1.86, baz = -40, bel = 90, l2h = 1, air = 0.30, lfl = 0.3, rfl = 0.36, cpit = -16, crol = 0}],
				[0.74, {spin = 720, raz = 0, rr = 0.60, rh = 1.04, baz = 4, bel = -8, air = 0, lfl = 0, rfl = 0, lfz = 0.62, rfz = -0.46, hy = -0.44, cpit = 34, hz = 0.18}],
				[0.94, {raz = 14, bel = -16}],
				[1.46, {rest = 1}]]},
			# the blade goes home before the opponent feels it
			azure = {dur = 1.40, cancel = 1.04, type = "azure", hits = [[0.54, 0.74, 151, 31, "heavy"]], go = [0.48, 0.76, 6.6], sfx = "swing_heavy", glint = 0.05, track = 0.52, keys = [
				[0.0, {raz = 60, rr = 0.36, rh = 0.94, baz = 165, bel = -2, cyaw = 50, hyaw = 30, hy = -0.24}],
				[0.40, {raz = 74, rr = 0.34, rh = 0.84, baz = 180, cyaw = 78, hyaw = 46, hy = -0.54, cpit = 34, hz = -0.12, rfz = 0.34, lfz = -0.36}],
				[0.61, {raz = -2, rr = 0.66, rh = 1.20, baz = 0, bel = 0, l2h = 0, laz = 140, lr = 0.52, lh = 1.0, cyaw = -10, hyaw = -6, hy = -0.32, hz = 0.26, rfz = 0.76, lfz = -0.54, cpit = 12}],
				[0.76, {raz = -80, rr = 0.56, rh = 1.44, baz = -120, bel = 14, cyaw = -60, hyaw = -34}],
				[1.02, {baz = -150, hy = -0.20}],
				[1.40, {rest = 1}]]}}},
	# weight and reach the fists do not have
	ember = {weapon_name = "Furnace Hammer", weapon = "hammer", fists = false, dual = false, gap = 0.30, blade = [0.70, 1.02], reach = 1.0, near = 1.18, range = 3.0, armor = true, draw = "l2", note = "Slow, crushing, armored",
		borrow = {a1 = ["rakshasa", "a1", 0.96, 0.90], a2 = ["rakshasa", "a2", 1.0, 0.86], dash = ["rakshasa", "h2", 1.04, 0.82]},
		stance = {hy = -0.20, hyaw = -31, cyaw = -35, cpit = 12, raz = -36, rr = 0.38, rh = 1.10, baz = -14, bel = 108, l2h = 1, laz = 20, lr = 0.4, lh = 1.0, lfx = 0.19, lfz = 0.34, lfy = 8, rfx = -0.20, rfz = -0.34, rfy = -55, look = 0.9},
		guard = {hy = -0.18, hyaw = -16, cyaw = -20, cpit = 10, raz = -22, rr = 0.44, rh = 1.12, baz = 76, bel = 34, l2h = 1, lfx = 0.19, lfz = 0.29, rfx = -0.21, rfz = -0.27, rfy = -45},
		sprint_pose = {hy = -0.15, hpit = 14, cpit = 30, cyaw = -28, hyaw = -10, raz = -94, rr = 0.42, rh = 0.90, baz = -160, bel = -10, l2h = 0, laz = 64, lr = 0.40, lh = 1.10},
		light = ["l1", "l2", "l3"], sprint_light = "dash", heavy = {neutral = "h1", early = "h2", late = "h3", sprint = "h1"}, string = ["h1", "h2", "h3"],
		moves = {
			# a short swing from the hip, the weight doing the rest
			l1 = {dur = 0.94, cancel = 0.46, armor = true, hits = [[0.21, 0.35, 50, 12, "light"]], go = [0.06, 0.32, 1.7], sfx = "swing_heavy", keys = [
				[0.0, {raz = -56, rr = 0.40, rh = 1.24, baz = -120, bel = 24, cyaw = -56, hyaw = -34, hy = -0.16}],
				[0.14, {raz = -66, baz = -152, bel = 6, cyaw = -80, hyaw = -50, hy = -0.32, hz = -0.10, crol = 12, lfl = 0.14, lfz = 0.4}],
				[0.27, {raz = -4, rr = 0.54, rh = 1.16, baz = -4, bel = 0, cyaw = 2, hyaw = 0, hy = -0.32, hz = 0.2, lfl = 0, lfz = 0.62, cpit = 18, crol = 0}],
				[0.37, {raz = 38, rr = 0.44, rh = 1.2, baz = 110, bel = 6, cyaw = 60, hyaw = 34, crol = -14, rfl = 0.12, rfz = 0.05}],
				[0.52, {raz = 30, rh = 1.55, baz = 180, bel = 40, cyaw = 40, crol = 0, rfl = 0, hy = -0.10}],
				[0.94, {rest = 1}]]},
			# the butt of the shaft in the stomach, then the head arrives
			l2 = {dur = 1.08, cancel = 0.60, armor = true, hits = [[0.12, 0.24, 22, 7, "light", "body"], [0.38, 0.52, 46, 11, "light"]], go = [0.04, 0.46, 1.8], near = 1.0, sfx = "swing_heavy", keys = [
				[0.0, {raz = 30, rr = 0.36, rh = 1.3, baz = 150, bel = 30, cyaw = 46, hyaw = 26, hy = -0.20}],
				[0.17, {raz = 0, rr = 0.50, rh = 1.10, baz = 172, bel = 16, cyaw = -30, hyaw = -18, hz = 0.22, hy = -0.32, rfz = 0.50, lfz = -0.30, cpit = 16}],
				[0.29, {raz = 44, rr = 0.42, rh = 1.2, baz = 150, bel = 10, cyaw = 62, hyaw = 36, lfl = 0.12, lfz = 0.1, hy = -0.24, hz = 0.04}],
				[0.44, {raz = 0, rr = 0.56, rh = 1.14, baz = 4, bel = 0, cyaw = -4, hyaw = 0, lfl = 0, lfz = 0.58, rfz = -0.36, hy = -0.32, hz = 0.18}],
				[0.55, {raz = -50, rr = 0.46, baz = -110, bel = 14, cyaw = -58, hyaw = -30, crol = 10}],
				[0.72, {raz = -44, rh = 1.5, baz = -170, bel = 50, crol = 0, cyaw = -40}],
				[1.08, {rest = 1}]]},
			# steps up on nothing and drives it through the floor
			l3 = {dur = 1.42, cancel = 0.94, armor = true, hits = [[0.18, 0.32, 29, 8, "light", "rf"], [0.56, 0.72, 79, 20, "knock"]], go = [0.06, 0.64, 2.4], sfx = "swing_heavy", quake = 0.42, keys = [
				[0.0, {raz = -40, rr = 0.36, rh = 1.4, baz = -60, bel = 80, cyaw = -30, hyaw = -16, hy = -0.20, rfl = 0.2, rfz = 0.1}],
				[0.23, {rfl = 0.60, rfz = 0.82, rfx = -0.02, hpit = -18, cpit = -16, hyaw = 20, hz = 0.04}],
				[0.42, {rfl = 0.2, rfz = 0.3, hpit = 0, hyaw = 0, cyaw = 0, raz = -10, rr = 0.32, rh = 1.98, baz = 0, bel = 128, cpit = -28, air = 0.26, lfl = 0.3, hy = 0.02}],
				[0.63, {air = 0, rfl = 0, lfl = 0, rfz = 0.60, lfz = -0.38, raz = 0, rr = 0.60, rh = 0.94, baz = 2, bel = -12, cpit = 42, hy = -0.48, hz = 0.16}],
				[0.90, {hy = -0.48}],
				[1.42, {rest = 1}]]},
			# round once to wake it, and round again
			h1 = {dur = 1.42, cancel = 0.94, hold = 0.26, armor = true, hits = [[0.48, 0.64, 107, 26, "heavy"]], go = [0.24, 0.56, 3.0], sfx = "swing_heavy", quake = 0.24, keys = [
				[0.0, {raz = -60, rr = 0.42, rh = 1.2, baz = -130, bel = 10, cyaw = -60, hyaw = -36, hy = -0.24}],
				[0.28, {raz = -72, rr = 0.46, baz = -164, bel = -4, cyaw = -90, hyaw = -56, hy = -0.44, hz = -0.12, crol = 14, cpit = 16}],
				[0.42, {spin = 170, raz = -40, rr = 0.52, baz = -90, bel = 0, cyaw = -40, hyaw = -20, lfl = 0.12, hy = -0.26, crol = 8}],
				[0.55, {spin = 360, raz = -4, rr = 0.58, rh = 1.18, baz = -4, bel = 4, cyaw = 4, hyaw = 2, lfl = 0, lfz = 0.64, rfz = -0.42, hz = 0.2, hy = -0.34, cpit = 18, crol = 0}],
				[0.68, {raz = 40, rr = 0.46, baz = 120, bel = 14, cyaw = 64, hyaw = 36, crol = -12}],
				[0.90, {baz = 170, bel = 40, rh = 1.5, cyaw = 40, crol = 0}],
				[1.42, {rest = 1}]]},
			# scoops the ground
			h2 = {dur = 1.26, cancel = 0.80, hold = 0.16, armor = true, hits = [[0.32, 0.48, 84, 21, "launch"]], go = [0.10, 0.42, 1.9], sfx = "swing_heavy", quake = 0.2, keys = [
				[0.0, {raz = -50, rr = 0.42, rh = 0.90, baz = -120, bel = -14, cyaw = -56, hyaw = -34, hy = -0.36, cpit = 24}],
				[0.20, {raz = -66, baz = -150, bel = -26, rh = 0.80, hy = -0.50, crol = 14, cyaw = -74}],
				[0.38, {raz = -4, rr = 0.56, rh = 0.96, baz = -2, bel = 6, cyaw = 4, hyaw = 0, hy = -0.24, hz = 0.18, cpit = 8, crol = -4, rfl = 0.1, rfz = 0.4}],
				[0.52, {raz = 24, rr = 0.42, rh = 1.92, baz = 40, bel = 84, cyaw = 44, hyaw = 24, hy = 0.03, cpit = -26, rfl = 0}],
				[1.26, {rest = 1}]]},
			# lets go of balance altogether: two full turns, then down
			h3 = {dur = 1.70, cancel = 1.16, hold = 0.56, armor = true, hits = [[0.18, 0.32, 34, 10, "light"], [0.42, 0.56, 34, 10, "light"], [0.76, 0.92, 86, 23, "knock"]], go = [0.06, 0.84, 3.8], sfx = "swing_heavy", quake = 0.5, keys = [
				[0.0, {raz = -70, rr = 0.48, rh = 1.2, baz = -130, bel = 4, cyaw = -50, hyaw = -30, hy = -0.26, cpit = 12}],
				[0.25, {spin = 16, raz = -12, rr = 0.58, rh = 1.14, baz = -14, bel = 0, cyaw = 0, hyaw = 0, crol = 10, lfl = 0.1, hz = -0.04}],
				[0.49, {spin = 374, crol = -10, rh = 1.2, lfl = 0, rfl = 0.1, hy = -0.32}],
				[0.66, {spin = 640, raz = -10, rr = 0.34, rh = 1.96, baz = 0, bel = 126, cpit = -26, crol = 0, air = 0.26, lfl = 0.3, rfl = 0.3, hy = 0.02, hz = 0}],
				[0.83, {spin = 720, air = 0, raz = 0, rr = 0.60, rh = 0.90, baz = 2, bel = -14, cpit = 44, hy = -0.50, lfl = 0, rfl = 0, lfz = 0.60, rfz = -0.42, hz = 0.14}],
				[1.12, {hy = -0.50}],
				[1.70, {rest = 1}]]},
			# the shutters open, the whole head burns
			azure = {dur = 1.64, cancel = 1.18, type = "azure", armor = true, hits = [[0.70, 0.88, 117, 28, "knock"]], boom = 0.76, go = [0.50, 0.80, 5.6], sfx = "swing_heavy", glint = 0.05, track = 0.60, quake = 0.5, keys = [
				[0.0, {raz = -40, rr = 0.38, rh = 1.5, baz = -60, bel = 80, cyaw = -30, hyaw = -18, hy = -0.16}],
				[0.40, {raz = -30, rr = 0.34, rh = 1.86, baz = -30, bel = 138, cyaw = -30, hyaw = -16, hy = -0.36, cpit = -20, hz = -0.12}],
				[0.60, {air = 0.60, hy = 0.0, rh = 2.0, lfl = 0.4, rfl = 0.4, cpit = -30, cyaw = 0, hyaw = 0}],
				[0.77, {air = 0, raz = 0, rr = 0.60, rh = 0.92, baz = 0, bel = -14, cpit = 46, hy = -0.52, lfl = 0, rfl = 0, lfz = 0.62, rfz = -0.44, hz = 0.16}],
				[1.10, {hy = -0.52}],
				[1.64, {rest = 1}]]}}},
	# quickness up close, where the spear is only a stick
	immortal = {weapon_name = "Willow Sword", weapon = "willow", dual = false, gap = 0.09, blade = [0.11, 0.95], near = 1.10, range = 2.8, armor = false, draw = "l2", note = "Close, quick, hard to hit",
		borrow = {a1 = ["crane", "a1", 1.0, 1.05], a2 = ["crane", "a2", 1.0, 1.05], dash = ["crane", "l5", 1.0, 0.95]},
		stance = {hy = -0.21, hyaw = -26, cyaw = -33, cpit = -1, raz = -66, rr = 0.46, rh = 1.18, baz = 20, bel = 24, laz = 40, lr = 0.44, lh = 1.42, lfx = 0.15, lfz = 0.30, lfy = 14, rfx = -0.16, rfz = -0.28, rfy = -67, look = 0.9},
		guard = {hy = -0.18, hyaw = -14, cyaw = -18, cpit = -2, raz = -10, rr = 0.46, rh = 1.20, baz = 66, bel = 44, laz = 60, lr = 0.42, lh = 1.3, lfx = 0.14, lfz = 0.27, rfx = -0.16, rfz = -0.25, rfy = -50},
		sprint_pose = {hy = -0.12, hpit = 12, cpit = 28, cyaw = -10, hyaw = 0, raz = -126, rr = 0.44, rh = 1.0, baz = -160, bel = 10, laz = 100, lr = 0.50, lh = 1.10},
		light = ["l1", "l2", "l3", "l4"], sprint_light = "dash", heavy = {neutral = "h1", early = "h2", late = "h3", sprint = "h1"}, string = ["h1", "h2", "h3"],
		moves = {
			# waves the sword about as if talking, and it says two things
			l1 = {dur = 0.72, cancel = 0.36, hits = [[0.09, 0.18, 28, 5, "light"], [0.22, 0.33, 30, 5, "light"]], go = [0.02, 0.28, 1.4], sfx = "swing1", keys = [
				[0.0, {raz = -84, rr = 0.46, rh = 1.3, baz = -120, bel = 10, cyaw = -44, hyaw = -26, crol = 14, hx = 0.06, hy = -0.18}],
				[0.13, {raz = -4, rr = 0.62, rh = 1.24, baz = 2, bel = 4, cyaw = 10, hyaw = 4, crol = -10, hx = -0.06, hz = 0.12, lfz = 0.5}],
				[0.20, {raz = 36, rr = 0.50, rh = 1.34, baz = 90, bel = 14, cyaw = 40, hyaw = 20, crol = -18}],
				[0.27, {raz = 0, rr = 0.62, rh = 1.10, baz = -4, bel = 0, cyaw = -10, hyaw = -6, crol = 8, hx = 0.06, rfl = 0.08, rfz = 0.1}],
				[0.36, {raz = -60, rr = 0.50, baz = -100, bel = -6, cyaw = -46, hyaw = -24, crol = 18, rfl = 0}],
				[0.72, {rest = 1}]]},
			# leans back out of the way of nothing, blade trailing round at the knees
			l2 = {dur = 0.80, cancel = 0.44, low = [0.02, 0.28], hits = [[0.20, 0.34, 56, 9, "light"]], go = [0.06, 0.30, 1.5], sfx = "swing2", keys = [
				[0.0, {raz = -70, rr = 0.50, rh = 1.0, baz = -100, bel = 0, cyaw = -30, hyaw = -18, hy = -0.40, hpit = -20, cpit = -36, crol = -10, laz = 100, lr = 0.5, lh = 1.0}],
				[0.12, {spin = 60, hy = -0.52, cpit = -40, hpit = -28}],
				[0.27, {spin = 340, raz = -8, rr = 0.62, rh = 0.90, baz = -6, bel = -8, cyaw = 14, hyaw = 6, hpit = 4, cpit = 20, hy = -0.46, crol = 8, lfz = 0.48}],
				[0.38, {spin = 360, raz = 44, baz = 110, rr = 0.48, rh = 1.1, cyaw = 50, hyaw = 26, hy = -0.26, crol = 14, hx = 0.08}],
				[0.80, {rest = 1}]]},
			# a toast: up with the pommel, over with the point
			l3 = {dur = 0.90, cancel = 0.54, hits = [[0.12, 0.23, 28, 6, "light", "lf"], [0.32, 0.45, 42, 7, "light"]], go = [0.03, 0.40, 1.8], near = 0.96, sfx = "swing1", keys = [
				[0.0, {raz = 20, rr = 0.42, rh = 1.6, baz = 110, bel = 40, cyaw = 34, hyaw = 18, hy = -0.10, crol = 10, lfl = 0.2, lfz = 0.2}],
				[0.17, {lfl = 0.56, lfz = 0.84, lfx = 0.04, hpit = -16, cpit = -22, hyaw = -14, rh = 1.7, hx = -0.04}],
				[0.26, {lfl = 0.1, lfz = 0.5, raz = -70, rr = 0.46, rh = 1.5, baz = 0, bel = 10, cyaw = -50, hyaw = -30, hpit = 0, cpit = 6}],
				[0.38, {lfl = 0, lfz = 0.62, raz = -8, rr = 0.66, rh = 1.26, baz = 0, bel = 2, cyaw = 30, hyaw = 16, hz = 0.20, hy = -0.28, cpit = 12, crol = -10, laz = 120, lr = 0.5}],
				[0.52, {rr = 0.58, crol = 10, hx = 0.08}],
				[0.90, {rest = 1}]]},
			# trips over the last blow into a cartwheel and lands behind the sword
			l4 = {dur = 1.24, cancel = 0.86, hits = [[0.20, 0.32, 32, 6, "light"], [0.50, 0.65, 80, 15, "knock"]], go = [0.05, 0.58, 2.6], side = [0.10, 0.50, 0.4], sfx = "swing2", keys = [
				[0.0, {raz = -80, rr = 0.48, rh = 1.3, baz = -110, bel = 12, cyaw = -40, hyaw = -22, hy = -0.22, crol = -10}],
				[0.25, {raz = -4, rr = 0.62, rh = 1.16, baz = 4, bel = 0, cyaw = 16, hyaw = 8, crol = 14, hx = 0.10, hy = -0.30, laz = 90}],
				[0.40, {tilt = 180, air = 0.40, raz = 10, rr = 0.56, rh = 1.7, baz = 30, bel = 60, cyaw = 0, hyaw = 0, lfl = 0.3, rfl = 0.3, crol = 0, hx = 0, hy = -0.10}],
				[0.57, {tilt = 360, air = 0, raz = -4, rr = 0.64, rh = 1.04, baz = 0, bel = -6, lfl = 0, rfl = 0, rfz = 0.56, lfz = -0.38, hy = -0.40, cpit = 26, hz = 0.18}],
				[0.72, {raz = 20, rh = 0.90, baz = 40, crol = -10}],
				[1.24, {rest = 1}]]},
			# sways, sways, falls forward the whole length of the hall
			h1 = {dur = 1.14, cancel = 0.72, hold = 0.24, low = [0.10, 0.30], hits = [[0.38, 0.53, 114, 21, "heavy"]], go = [0.26, 0.48, 3.0], sfx = "swing_heavy", keys = [
				[0.0, {raz = -80, rr = 0.42, rh = 1.2, baz = 10, bel = 10, cyaw = -40, hyaw = -24, crol = 18, hx = 0.12, hy = -0.20}],
				[0.14, {crol = -20, hx = -0.12, hy = -0.36, cpit = -20}],
				[0.27, {crol = 10, hx = 0.06, raz = -118, rr = 0.46, rh = 1.1, baz = 0, bel = 0, cyaw = -76, hyaw = -46, hy = -0.50, cpit = 20, lfl = 0.1}],
				[0.44, {raz = -8, rr = 0.68, rh = 1.20, cyaw = 34, hyaw = 20, crol = -6, hx = 0, hz = 0.26, hy = -0.36, lfl = 0, lfz = 0.70, rfz = -0.52, laz = 140, lr = 0.54, lh = 1.3, cpit = 18}],
				[0.62, {rr = 0.62, crol = 10}],
				[1.14, {rest = 1}]]},
			# picks up something from the floor, sharply
			h2 = {dur = 1.06, cancel = 0.66, hold = 0.12, low = [0.02, 0.26], hits = [[0.27, 0.42, 92, 17, "launch"]], go = [0.06, 0.36, 1.8], sfx = "swing_heavy", keys = [
				[0.0, {raz = -50, rr = 0.50, rh = 0.80, baz = -80, bel = -20, cyaw = -40, hyaw = -22, hy = -0.48, cpit = 40, crol = 14, laz = 80, lr = 0.5, lh = 0.9}],
				[0.16, {baz = -110, hy = -0.56, cyaw = -56}],
				[0.32, {raz = -2, rr = 0.62, rh = 1.14, baz = 0, bel = 18, cyaw = 12, hyaw = 6, hy = -0.18, cpit = 0, hz = 0.18, rfl = 0.1, rfz = 0.36, crol = -6}],
				[0.45, {spin = 90, raz = 20, rr = 0.48, rh = 1.94, baz = 40, bel = 74, cyaw = 34, hy = 0.04, cpit = -24, air = 0.08}],
				[0.70, {spin = 360, air = 0, hy = -0.20, rfl = 0, rh = 1.4, bel = 40, cpit = 0, cyaw = 0}],
				[1.06, {rest = 1}]]},
			# the dance goes wrong in every direction at once
			h3 = {dur = 1.40, cancel = 0.98, hold = 0.48, hits = [[0.08, 0.17, 18, 4, "light"], [0.22, 0.31, 18, 4, "light"], [0.36, 0.45, 18, 4, "light"], [0.64, 0.80, 76, 15, "knock"]], go = [0.02, 0.74, 3.6], side = [0.05, 0.60, -0.5], sfx = "swing2", keys = [
				[0.0, {raz = -80, rr = 0.48, rh = 1.4, baz = -110, bel = 20, cyaw = -40, hyaw = -20, crol = 12, hy = -0.16}],
				[0.12, {raz = 0, rr = 0.62, rh = 1.2, baz = 10, bel = 0, cyaw = 14, hyaw = 6, crol = -14, hx = -0.08, lfz = 0.5}],
				[0.26, {spin = -345, raz = -4, baz = 0, rh = 0.96, hy = -0.36, crol = 12, hx = 0.08, cyaw = 0, hyaw = 0, rfl = 0.1}],
				[0.40, {spin = -705, raz = 0, rh = 1.30, bel = 6, hy = -0.10, crol = -12, hx = -0.06, rfl = 0, lfl = 0.1}],
				[0.54, {spin = -870, raz = -90, rr = 0.48, rh = 1.6, baz = -130, bel = 40, crol = 0, hx = 0, hy = -0.36, cpit = -14, lfl = 0}],
				[0.71, {spin = -1080, raz = -4, rr = 0.66, rh = 1.08, baz = 2, bel = -6, hy = -0.42, cpit = 28, hz = 0.22, rfz = 0.64, lfz = -0.44, laz = 120, lr = 0.5}],
				[0.88, {raz = 30, baz = 60, crol = -14}],
				[1.40, {rest = 1}]]},
			# closes both eyes
			azure = {dur = 1.36, cancel = 1.0, type = "azure", low = [0.10, 0.50], hits = [[0.54, 0.74, 126, 27, "heavy"]], go = [0.46, 0.74, 6.0], sfx = "swing_heavy", glint = 0.05, track = 0.52, keys = [
				[0.0, {raz = -60, rr = 0.46, rh = 1.3, baz = -60, bel = 40, crol = 16, hx = 0.10, cyaw = -30, hyaw = -18, hy = -0.20}],
				[0.24, {crol = -20, hx = -0.12, hpit = -20, cpit = -34, hy = -0.46, raz = -90, baz = -120, look = 0.3}],
				[0.44, {crol = 0, hx = 0, hpit = 0, cpit = 24, raz = -112, rr = 0.48, baz = -150, bel = 0, rh = 1.0, cyaw = -78, hyaw = -48, hy = -0.52}],
				[0.60, {spin = 0, raz = -4, rr = 0.66, rh = 1.16, baz = 0, bel = 0, cyaw = 8, hyaw = 4, hz = 0.26, hy = -0.34, lfz = 0.72, rfz = -0.52, look = 0.9, laz = 130, lr = 0.54, lh = 1.3}],
				[0.76, {spin = 180, raz = 50, rr = 0.52, rh = 1.4, baz = 120, bel = 14, cyaw = 50, hyaw = 28, hy = -0.20}],
				[0.98, {spin = 360, rh = 1.2, baz = 180}],
				[1.36, {rest = 1}]]}}},
	# teeth for anyone who gets inside the chain
	puppeteer = {weapon_name = "Widow Crescents", weapon = "crescent", chain = false, dual = true, gap = 0.09, blade = [0.06, 0.54], reach = 0.9, near = 0.86, range = 2.3, edge_range = [2.6, 5.2], armor = false, draw = "l2", note = "Claws for the clinch",
		borrow = {a1 = ["swallow", "a1", 1.0, 1.25], a2 = ["swallow", "a2", 1.0, 1.15], dash = ["swallow", "l6", 1.0, 1.05]},
		stance = {hy = -0.17, hyaw = -10, cyaw = -12, cpit = 13, raz = -50, rr = 0.48, rh = 1.34, baz = 20, bel = -20, laz = 40, lr = 0.50, lh = 1.10, lbaz = -10, lbel = 10, lfx = 0.11, lfz = 0.25, lfy = 8, rfx = -0.12, rfz = -0.25, rfy = -41, look = 0.9},
		guard = {hy = -0.15, hyaw = 0, cyaw = 0, cpit = 6, raz = 14, rr = 0.40, rh = 1.24, baz = 50, bel = 50, laz = -14, lr = 0.36, lh = 1.30, lbaz = -50, lbel = 50, lfx = 0.12, lfz = 0.24, rfx = -0.14, rfz = -0.24},
		sprint_pose = {hy = -0.12, hpit = 16, cpit = 40, cyaw = 0, hyaw = 0, raz = -134, rr = 0.52, rh = 1.10, baz = -168, bel = 14, laz = 134, lr = 0.52, lh = 1.10, lbaz = 168, lbel = 14},
		light = ["l1", "l2", "l3", "l4"], sprint_light = "dash", heavy = {neutral = "h1", early = "h2", late = "h3", sprint = "h1"}, string = ["h1", "h2", "h3"],
		moves = {
			# the left hand is pulled, then the right, then the left
			l1 = {dur = 0.72, cancel = 0.38, hits = [[0.08, 0.16, 29, 4, "light", "l"], [0.19, 0.27, 29, 4, "light"], [0.29, 0.38, 29, 4, "light", "l"]], go = [0.02, 0.34, 1.7], sfx = "swing2", keys = [
				[0.0, {laz = 80, lr = 0.52, lh = 1.6, lbaz = 90, lbel = 30, raz = -60, rr = 0.50, rh = 1.4, cyaw = 30, hyaw = 16, crol = -12, hy = -0.12}],
				[0.12, {laz = 0, lr = 0.62, lh = 1.24, lbaz = -10, lbel = 0, cyaw = -26, hyaw = -14, crol = 10, hz = 0.12, lfz = 0.44, raz = -84, rh = 1.7, baz = -90, bel = 30}],
				[0.23, {raz = 0, rr = 0.62, rh = 1.20, baz = 10, bel = 0, laz = 70, lr = 0.50, lh = 1.0, lbaz = 90, lbel = -10, cyaw = 26, hyaw = 14, crol = -14, rfl = 0.10, rfz = 0.3}],
				[0.33, {laz = 0, lr = 0.62, lh = 1.10, lbaz = -10, lbel = 10, raz = -60, rr = 0.46, rh = 1.0, cyaw = -30, hyaw = -16, crol = 12, rfl = 0}],
				[0.42, {laz = -30, lh = 1.4, lbaz = -80}],
				[0.72, {rest = 1}]]},
			# somebody turns the whole doll over sideways
			l2 = {dur = 0.86, cancel = 0.50, hits = [[0.14, 0.26, 41, 6, "light", "b"], [0.32, 0.44, 45, 7, "light", "b"]], go = [0.03, 0.40, 1.7], sfx = "swing2", keys = [
				[0.0, {raz = -70, rr = 0.56, rh = 1.4, baz = -80, bel = 10, both = 1, cyaw = 0, hyaw = 0, hy = -0.10, crol = 14}],
				[0.10, {tilt = 50, air = 0.20, rfl = 0.2}],
				[0.21, {tilt = 170, air = 0.44, raz = -16, rr = 0.62, rh = 1.3, baz = -14, bel = 0, both = 1, lfl = 0.24, rfl = 0.24, crol = 0}],
				[0.38, {tilt = 360, air = 0, raz = -4, rr = 0.62, rh = 1.14, baz = 4, bel = -4, both = 1, lfl = 0, rfl = 0, lfz = 0.46, rfz = -0.30, hy = -0.30, cpit = 22, hz = 0.14}],
				[0.52, {raz = 36, rr = 0.46, rh = 1.0, baz = 70, both = 1}],
				[0.86, {rest = 1}]]},
			# scissors
			l3 = {dur = 0.82, cancel = 0.48, hits = [[0.16, 0.30, 80, 13, "light", "b"]], go = [0.04, 0.26, 1.7], sfx = "swing1", keys = [
				[0.0, {raz = -84, rr = 0.58, rh = 1.44, baz = -80, bel = 10, both = 1, cyaw = 0, hyaw = 0, cpit = -20, hy = -0.02, air = 0.06}],
				[0.12, {raz = -92, both = 1, cpit = -24, lfl = 0.14, lfz = 0.3}],
				[0.22, {raz = 4, rr = 0.60, rh = 1.24, baz = 12, bel = 0, both = 1, cpit = 26, hy = -0.26, hz = 0.18, air = 0, lfl = 0, lfz = 0.56, rfz = -0.36}],
				[0.32, {raz = 46, rr = 0.44, baz = 90, both = 1, cpit = 30}],
				[0.48, {raz = -20, rr = 0.42, baz = 0, both = 1, cpit = 8}],
				[0.82, {rest = 1}]]},
			# spun like a top and let go
			l4 = {dur = 1.20, cancel = 0.82, hits = [[0.10, 0.20, 28, 4, "light", "b"], [0.24, 0.34, 28, 4, "light", "b"], [0.54, 0.68, 91, 16, "knock", "b"]], go = [0.03, 0.60, 2.6], sfx = "swing2", keys = [
				[0.0, {raz = -84, rr = 0.58, rh = 1.3, baz = -84, bel = 0, both = 1, cyaw = 0, hyaw = 0, hy = -0.16}],
				[0.15, {spin = 200, air = 0.10, lfl = 0.08}],
				[0.29, {spin = 480, rfl = 0.10, lfl = 0, crol = 12}],
				[0.44, {spin = 640, raz = -60, rh = 1.9, bel = 60, baz = -50, both = 1, air = 0.42, crol = 0, cpit = -22, lfl = 0.2, rfl = 0.3}],
				[0.61, {spin = 720, air = 0, raz = 0, rr = 0.62, rh = 1.04, baz = 10, bel = -16, both = 1, cpit = 40, hy = -0.44, lfl = 0, rfl = 0, lfz = 0.52, rfz = -0.36, hz = 0.12}],
				[0.80, {raz = 30, baz = 50, both = 1}],
				[1.20, {rest = 1}]]},
			# the strings go slack, then all of them pull
			h1 = {dur = 1.12, cancel = 0.72, hold = 0.24, hits = [[0.38, 0.52, 149, 24, "heavy", "b"]], go = [0.26, 0.46, 3.2], sfx = "swing_heavy", keys = [
				[0.0, {raz = -40, rr = 0.40, rh = 0.90, baz = 0, bel = -50, both = 1, cyaw = 0, hyaw = 0, cpit = 40, hy = -0.36, crol = 10, look = 0.3}],
				[0.27, {raz = -110, rr = 0.54, rh = 1.2, baz = -130, bel = 10, both = 1, cpit = 44, hy = -0.48, crol = 0, hz = -0.12, rfl = 0.1}],
				[0.43, {raz = -2, rr = 0.64, rh = 1.24, baz = 6, bel = 0, both = 1, cpit = 16, hy = -0.26, hz = 0.26, rfl = 0, rfz = 0.66, lfz = -0.46, look = 0.9}],
				[0.56, {raz = 40, rr = 0.46, baz = 80, both = 1}],
				[1.12, {rest = 1}]]},
			# yanked straight up by the wrists
			h2 = {dur = 1.00, cancel = 0.64, hold = 0.10, hits = [[0.24, 0.39, 121, 19, "launch", "b"]], go = [0.05, 0.34, 1.8], sfx = "swing_heavy", keys = [
				[0.0, {raz = -30, rr = 0.44, rh = 0.74, baz = -20, bel = -40, both = 1, cyaw = 0, hyaw = 0, cpit = 40, hy = -0.46}],
				[0.14, {hy = -0.54, raz = -44, both = 1}],
				[0.30, {raz = -4, rr = 0.60, rh = 1.24, baz = 0, bel = 30, both = 1, hy = -0.10, cpit = 0, hz = 0.18, lfz = 0.3}],
				[0.42, {raz = -14, rr = 0.42, rh = 2.0, baz = 0, bel = 84, both = 1, hy = 0.06, air = 0.26, cpit = -22, lfl = 0.12, rfl = 0.24}],
				[0.64, {air = 0, hy = -0.20, lfl = 0, rfl = 0, rh = 1.4, bel = 20, both = 1, cpit = 6}],
				[1.00, {rest = 1}]]},
			# thrown, caught, thrown again
			h3 = {dur = 1.34, cancel = 0.94, hold = 0.46, hits = [[0.10, 0.20, 35, 5, "light", "b"], [0.26, 0.36, 35, 5, "light", "b"], [0.62, 0.78, 125, 21, "knock", "b"]], go = [0.02, 0.72, 3.8], sfx = "swing2", quake = 0.14, keys = [
				[0.0, {raz = -80, rr = 0.56, rh = 1.3, baz = -90, bel = 10, both = 1, cyaw = 0, hyaw = 0, hy = -0.20, cpit = 14}],
				[0.15, {spin = -190, raz = -30, rr = 0.62, baz = -30, both = 1, air = 0.12, crol = 14}],
				[0.31, {spin = -540, crol = -14, air = 0.10}],
				[0.48, {spin = -720, raz = -100, rr = 0.52, rh = 1.7, baz = -120, bel = 50, both = 1, air = 0, crol = 0, hy = -0.44, cpit = 10, lfl = 0.1}],
				[0.59, {flip = 170, air = 0.62, lfl = 0.36, rfl = 0.36}],
				[0.69, {flip = 360, rfl = 0, raz = 0, rr = 0.62, rh = 1.10, baz = 8, bel = -10, both = 1, lfl = 0, lfz = 0.60, rfz = -0.40, hy = -0.38, cpit = 32, hz = 0.2, air = 0}],
				[0.86, {raz = 34, baz = 60, both = 1}],
				[1.34, {rest = 1}]]},
			# falls down in pieces, and stands up somewhere else
			azure = {dur = 1.38, cancel = 1.0, type = "azure", hits = [[0.58, 0.78, 168, 30, "heavy", "b"]], go = [0.48, 0.76, 5.8], sfx = "swing_heavy", glint = 0.05, track = 0.54, keys = [
				[0.0, {raz = -60, rr = 0.50, rh = 1.5, baz = -40, bel = 20, both = 1, cyaw = 0, hyaw = 0, crol = 18, hy = -0.10}],
				[0.26, {crol = -26, hy = -0.56, cpit = 50, raz = -60, rh = 0.70, bel = -20, both = 1, look = 0.0}],
				[0.46, {crol = 0, raz = -120, rr = 0.56, rh = 1.1, baz = -150, bel = 10, both = 1, cpit = 46, hy = -0.50, look = 0.9}],
				[0.65, {spin = 360, raz = -2, rr = 0.64, rh = 1.20, baz = 6, bel = 0, both = 1, cpit = 14, hy = -0.28, hz = 0.26, lfz = 0.68, rfz = -0.48}],
				[0.80, {raz = 46, rr = 0.46, baz = 90, both = 1}],
				[1.38, {rest = 1}]]}}}}

static var _made := {}

## Both sets of a fighter as complete move lists: [main weapon, second weapon]
static func sets(d: Dictionary) -> Array:
	if _made.has(d.model): return _made[d.model]
	var a: Dictionary = d.duplicate(); var more: Dictionary = MORE[d.model]; a.moves = d.moves.merged(more.moves, true); a.heavy = d.heavy.merged({string = more.string}); a.weapon_name = more.weapon_name; a.draw = more.draw; a.own = {}
	var two: Dictionary = SECOND[d.model]; var b: Dictionary = a.duplicate()
	for k: String in ["chain", "fists", "dual", "reach", "prop", "whip", "off", "umbrella", "shield", "girth"]: b.erase(k)
	b.merge(two, true); b.heavy = two.heavy.merged({string = two.string}); b.moves = a.moves.duplicate(); b.own = {}
	for n: String in two.moves: b.moves[n] = two.moves[n]; b.own[n] = true
	for n: String in two.borrow:
		var w: Array = two.borrow[n]; b.moves[n] = _paced(Moves.ROSTER[Moves.ROSTER.find_custom(func(x): return x.model == w[0])].moves[w[1]], w[2], w[3]); b.own[n] = true
	for n: String in two.get("always", []): a.moves[n] = two.moves[n] # done with the second weapon whichever is in hand
	_made[d.model] = [a, b]
	return _made[d.model]

## A move at another speed and strength
static func _paced(m: Dictionary, speed: float, power: float) -> Dictionary:
	var o := m.duplicate(true); var k := 1.0 / speed
	for n: String in ["dur", "cancel", "hold", "track", "plunge", "glint"]: if o.has(n): o[n] *= k
	for n: String in ["go", "side", "low"]: if o.has(n): o[n][0] *= k; o[n][1] *= k
	for h: Array in o.hits: h[0] *= k; h[1] *= k; h[2] = roundf(h[2] * power); h[3] = roundf(h[3] * power)
	for e: Array in o["keys"]: e[0] *= k
	return o

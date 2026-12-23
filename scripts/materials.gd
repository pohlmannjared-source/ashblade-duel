class_name Mats
## Turns the material names baked into the models into real surfaces. Tune the look here.
const T := "res://assets/textures/"
static var _cache := {}

const DEFS := {
	"crane": {
		"skin": {base = Color(0.62, 0.42, 0.33), tex = "leather", uv = 9.0, n = 0.18, rough = 0.52, rv = 0.25, wear = 0.0, vary = 0.12, trans = 0.25},
		"eye": {base = Color(0.5, 0.45, 0.42), trim = Color(0.22, 0.09, 0.03), eye = true},
		"hair": {base = Color(0.022, 0.02, 0.024), tex = "metal", uv = 1.5, n = 0.0, rough = 0.42, wear = 0.10, wcol = Color(0.12, 0.1, 0.1), sheen = 1.5},
		"cloth_dark": {base = Color(0.042, 0.046, 0.058), tex = "fabric", uv = 9.0, n = 0.8, rough = 0.86, wear = 0.10, wcol = Color(0.16, 0.16, 0.18), sheen = 1.6},
		"cloth_mid": {base = Color(0.085, 0.082, 0.09), tex = "fabric", uv = 9.0, n = 0.8, rough = 0.88, wear = 0.12, wcol = Color(0.2, 0.2, 0.2), sheen = 1.2},
		"cloth_light": {base = Color(0.42, 0.37, 0.29), tex = "fabric", uv = 9.0, n = 1.0, rough = 0.9, wear = 0.1, wcol = Color(0.6, 0.55, 0.45)},
		"cloth_red": {base = Color(0.30, 0.018, 0.02), tex = "fabric", uv = 9.0, n = 0.8, rough = 0.76, wear = 0.10, wcol = Color(0.5, 0.08, 0.06), sheen = 1.5, trans = 0.15},
		"trim": {base = Color(0.035, 0.022, 0.026), trim = Color(0.72, 0.47, 0.17), tex = "brocade", uv = 9.0, n = 0.8, rough = 0.5, tmet = 0.85, wear = 0.05, pattern = true},
		"leather": {base = Color(0.075, 0.042, 0.027), tex = "leather", uv = 5.0, n = 0.9, rough = 0.55, wear = 0.45, wcol = Color(0.22, 0.13, 0.08)},
		"lacquer": {base = Color(0.012, 0.012, 0.014), tex = "metal", uv = 3.0, n = 0.25, rough = 0.22, rv = 0.3, wear = 0.3, wcol = Color(0.22, 0.05, 0.04)},
		"steel": {base = Color(0.20, 0.21, 0.235), tex = "metal", uv = 3.0, n = 0.8, rough = 0.38, met = 1.0, wear = 0.8, wcol = Color(0.72, 0.74, 0.78)},
		"gold": {base = Color(0.55, 0.35, 0.13), tex = "metal", uv = 4.0, n = 0.6, rough = 0.36, met = 1.0, wear = 0.7, wcol = Color(1.0, 0.78, 0.42), trim = Color(0.55, 0.35, 0.13), tmet = 1.0},
		"jade": {base = Color(0.05, 0.32, 0.2), tex = "metal", uv = 2.0, n = 0.1, rough = 0.15, wear = 0.2, wcol = Color(0.3, 0.7, 0.5), trans = 0.6},
		"blade": {base = Color(0.55, 0.57, 0.6), tex = "metal", uv = 2.0, n = 0.35, rough = 0.2, rv = 0.35, met = 1.0, wear = 0.9, wcol = Color(0.95, 0.97, 1.0), trim = Color(0.55, 0.35, 0.13), tmet = 1.0},
	},
	"swallow": {
		"skin": {base = Color(0.60, 0.43, 0.36), tex = "leather", uv = 9.0, n = 0.15, rough = 0.5, rv = 0.25, wear = 0.0, vary = 0.10, trans = 0.25},
		"eye": {base = Color(0.02, 0.03, 0.035), tex = "metal", uv = 1.0, n = 0.0, rough = 0.2, wear = 0.0},
		"glow": {base = Color(0.0, 0.05, 0.05), emit = Color(0.05, 0.85, 0.80), energy = 1.5},
		"hair": {base = Color(0.60, 0.62, 0.66), tex = "metal", uv = 1.5, n = 0.0, rough = 0.45, wear = 0.10, wcol = Color(0.85, 0.87, 0.9), sheen = 0.8},
		"cloth_dark": {base = Color(0.012, 0.085, 0.115), tex = "fabric", uv = 9.0, n = 0.8, rough = 0.84, wear = 0.08, wcol = Color(0.05, 0.22, 0.26), sheen = 0.7},
		"cloth_mid": {base = Color(0.060, 0.070, 0.082), tex = "fabric", uv = 9.0, n = 0.8, rough = 0.88, wear = 0.12, wcol = Color(0.18, 0.2, 0.22), sheen = 1.2},
		"cloth_light": {base = Color(0.50, 0.52, 0.51), tex = "fabric", uv = 9.0, n = 0.8, rough = 0.85, wear = 0.05, wcol = Color(0.7, 0.72, 0.7), sheen = 0.8, trans = 0.2},
		"cloth_teal": {base = Color(0.010, 0.30, 0.31), tex = "fabric", uv = 9.0, n = 0.8, rough = 0.74, wear = 0.10, wcol = Color(0.08, 0.45, 0.45), sheen = 1.5, trans = 0.15},
		"trim": {base = Color(0.016, 0.05, 0.06), trim = Color(0.62, 0.64, 0.66), tex = "brocade", uv = 9.0, n = 0.8, rough = 0.45, tmet = 0.9, wear = 0.05, pattern = true},
		"leather": {base = Color(0.035, 0.036, 0.042), tex = "leather", uv = 5.0, n = 0.9, rough = 0.5, wear = 0.4, wcol = Color(0.15, 0.15, 0.17)},
		"lacquer": {base = Color(0.010, 0.013, 0.018), tex = "metal", uv = 3.0, n = 0.15, rough = 0.16, rv = 0.25, wear = 0.2, wcol = Color(0.10, 0.16, 0.18)},
		"paint": {base = Color(0.02, 0.42, 0.42), tex = "metal", uv = 2.0, n = 0.1, rough = 0.3, wear = 0.2, wcol = Color(0.2, 0.7, 0.7)},
		"steel": {base = Color(0.27, 0.30, 0.34), tex = "metal", uv = 3.0, n = 0.7, rough = 0.32, met = 1.0, wear = 0.8, wcol = Color(0.82, 0.86, 0.9)},
		"feather": {base = Color(0.10, 0.30, 0.36), tex = "metal", uv = 4.0, n = 0.4, rough = 0.36, rv = 0.3, met = 0.9, wear = 0.55, wcol = Color(0.62, 0.80, 0.85)},
		"scale": {base = Color(0.055, 0.10, 0.125), tex = "metal", uv = 4.0, n = 0.5, rough = 0.36, rv = 0.3, met = 0.9, wear = 0.5, wcol = Color(0.42, 0.55, 0.60)},
		"cord": {base = Color(0.10, 0.12, 0.13), tex = "fabric", uv = 8.0, n = 0.8, rough = 0.8, wear = 0.0},
		"gold": {base = Color(0.55, 0.40, 0.19), tex = "metal", uv = 4.0, n = 0.6, rough = 0.32, met = 1.0, wear = 0.7, wcol = Color(1.0, 0.86, 0.56)},
		"jade": {base = Color(0.03, 0.36, 0.33), tex = "metal", uv = 2.0, n = 0.1, rough = 0.12, wear = 0.2, wcol = Color(0.3, 0.8, 0.7), trans = 0.6},
		"blade": {base = Color(0.52, 0.58, 0.62), tex = "metal", uv = 2.0, n = 0.35, rough = 0.18, rv = 0.35, met = 1.0, wear = 0.9, wcol = Color(0.93, 1.0, 1.0)},
	},
	"ember": {
		"skin": {base = Color(0.40, 0.225, 0.150), tex = "leather", uv = 8.0, n = 0.35, rough = 0.60, rv = 0.35, wear = 0.10, wcol = Color(0.55, 0.33, 0.23), vary = 0.18, trans = 0.18},
		"scar": {base = Color(0.52, 0.27, 0.21), tex = "leather", uv = 9.0, n = 0.15, rough = 0.40, wear = 0.0, trans = 0.2},
		"char": {base = Color(0.030, 0.022, 0.020), tex = "leather", uv = 6.0, n = 0.9, rough = 0.62, wear = 0.25, wcol = Color(0.14, 0.08, 0.06)},
		"eye": {base = Color(0.10, 0.05, 0.03), trim = Color(0.9, 0.3, 0.05), eye = true},
		"glow": {base = Color(0.12, 0.02, 0.0), emit = Color(1.0, 0.13, 0.008), energy = 5.0, heat = true},
		"hair": {base = Color(0.022, 0.018, 0.016), tex = "metal", uv = 1.5, n = 0.0, rough = 0.5, wear = 0.1, wcol = Color(0.1, 0.08, 0.07), sheen = 1.0},
		"cloth_dark": {base = Color(0.060, 0.030, 0.024), tex = "fabric", uv = 8.0, n = 1.0, rough = 0.9, wear = 0.14, wcol = Color(0.2, 0.11, 0.08), sheen = 1.0},
		"cloth_mid": {base = Color(0.075, 0.062, 0.056), tex = "fabric", uv = 8.0, n = 1.0, rough = 0.92, wear = 0.14, wcol = Color(0.2, 0.17, 0.15), sheen = 1.0},
		"cloth_light": {base = Color(0.40, 0.31, 0.20), tex = "fabric", uv = 8.0, n = 1.0, rough = 0.9, wear = 0.1, wcol = Color(0.55, 0.45, 0.32)},
		"cloth_saffron": {base = Color(0.66, 0.24, 0.022), tex = "fabric", uv = 8.0, n = 0.9, rough = 0.82, wear = 0.12, wcol = Color(0.85, 0.42, 0.10), sheen = 0.9, trans = 0.2},
		"trim": {base = Color(0.20, 0.045, 0.012), trim = Color(0.72, 0.42, 0.13), tex = "brocade", uv = 8.0, n = 0.8, rough = 0.55, tmet = 0.8, wear = 0.05, pattern = true},
		"leather": {base = Color(0.070, 0.036, 0.022), tex = "leather", uv = 5.0, n = 1.0, rough = 0.6, wear = 0.5, wcol = Color(0.22, 0.13, 0.08)},
		"bronze": {base = Color(0.27, 0.150, 0.060), tex = "metal", uv = 3.0, n = 0.9, rough = 0.38, rv = 0.5, met = 1.0, wear = 1.0, wcol = Color(0.95, 0.64, 0.32)},
		"iron": {base = Color(0.12, 0.115, 0.12), tex = "metal", uv = 3.0, n = 1.0, rough = 0.46, met = 1.0, wear = 0.9, wcol = Color(0.55, 0.52, 0.50)},
		"gold": {base = Color(0.55, 0.36, 0.13), tex = "metal", uv = 4.0, n = 0.6, rough = 0.34, met = 1.0, wear = 0.7, wcol = Color(1.0, 0.78, 0.42)},
	},
	"immortal": {
		"skin": {base = Color(0.52, 0.33, 0.235), tex = "leather", uv = 7.0, n = 0.45, rough = 0.55, rv = 0.25, wear = 0.05, wcol = Color(0.62, 0.38, 0.3), vary = 0.2, trans = 0.22},
		"eye": {base = Color(0.5, 0.45, 0.40), trim = Color(0.14, 0.20, 0.10), eye = true},
		"glow": {base = Color(0.05, 0.10, 0.02), emit = Color(0.55, 1.0, 0.30), energy = 3.0, heat = true},
		"hair": {base = Color(0.66, 0.64, 0.60), tex = "metal", uv = 1.5, n = 0.0, rough = 0.55, wear = 0.10, wcol = Color(0.85, 0.83, 0.8), sheen = 0.6},
		"cloth_dark": {base = Color(0.032, 0.120, 0.072), tex = "fabric", uv = 8.0, n = 1.0, rough = 0.88, wear = 0.16, wcol = Color(0.14, 0.27, 0.19), sheen = 0.9},
		"cloth_mid": {base = Color(0.105, 0.095, 0.075), tex = "fabric", uv = 8.0, n = 1.0, rough = 0.92, wear = 0.14, wcol = Color(0.24, 0.22, 0.18), sheen = 0.8},
		"cloth_light": {base = Color(0.50, 0.45, 0.34), tex = "fabric", uv = 8.0, n = 1.0, rough = 0.9, wear = 0.1, wcol = Color(0.66, 0.6, 0.48)},
		"cloth_jade": {base = Color(0.075, 0.200, 0.135), tex = "fabric", uv = 8.0, n = 0.9, rough = 0.82, wear = 0.12, wcol = Color(0.24, 0.38, 0.29), sheen = 0.8, trans = 0.12},
		"cloth_red": {base = Color(0.38, 0.035, 0.022), tex = "fabric", uv = 8.0, n = 0.9, rough = 0.8, wear = 0.1, wcol = Color(0.55, 0.12, 0.08), sheen = 0.9},
		"patch_a": {base = Color(0.17, 0.14, 0.085), tex = "fabric", uv = 11.0, n = 1.2, rough = 0.95, wear = 0.2, wcol = Color(0.34, 0.29, 0.2)},
		"patch_b": {base = Color(0.045, 0.10, 0.125), tex = "fabric", uv = 11.0, n = 1.2, rough = 0.95, wear = 0.2, wcol = Color(0.14, 0.22, 0.25)},
		"trim": {base = Color(0.022, 0.075, 0.050), trim = Color(0.46, 0.38, 0.20), tex = "brocade", uv = 8.0, n = 0.8, rough = 0.7, tmet = 0.4, wear = 0.10, pattern = true},
		"cord": {base = Color(0.55, 0.47, 0.33), tex = "fabric", uv = 8.0, n = 0.8, rough = 0.9, wear = 0.0},
		"straw": {base = Color(0.46, 0.33, 0.145), tex = "wood", uv = 7.0, n = 1.0, rough = 0.85, wear = 0.35, wcol = Color(0.70, 0.55, 0.30)},
		"rope": {base = Color(0.36, 0.27, 0.15), tex = "fabric", uv = 8.0, n = 1.2, rough = 0.95, wear = 0.0},
		"wood": {base = Color(0.16, 0.060, 0.026), tex = "wood", uv = 4.0, n = 0.6, rough = 0.34, wear = 0.5, wcol = Color(0.40, 0.19, 0.09)},
		"gourd": {base = Color(0.40, 0.165, 0.040), tex = "wood", uv = 2.2, n = 0.35, rough = 0.24, rv = 0.4, wear = 0.45, wcol = Color(0.62, 0.34, 0.13)},
		"paper": {base = Color(0.60, 0.50, 0.27), tex = "fabric", uv = 6.0, n = 0.3, rough = 0.95, wear = 0.0},
		"ink": {base = Color(0.02, 0.015, 0.015), tex = "metal", uv = 1.0, n = 0.0, rough = 0.6, wear = 0.0},
		"leather": {base = Color(0.085, 0.050, 0.030), tex = "leather", uv = 5.0, n = 1.0, rough = 0.62, wear = 0.5, wcol = Color(0.24, 0.15, 0.09)},
		"gold": {base = Color(0.40, 0.28, 0.12), tex = "metal", uv = 4.0, n = 0.8, rough = 0.42, met = 1.0, wear = 0.8, wcol = Color(0.88, 0.70, 0.40)},
		"jade": {base = Color(0.05, 0.36, 0.20), tex = "metal", uv = 2.0, n = 0.1, rough = 0.14, wear = 0.2, wcol = Color(0.3, 0.75, 0.5), trans = 0.6},
		"bamboo": {base = Color(0.25, 0.205, 0.075), tex = "wood", uv = 3.0, n = 0.5, rough = 0.42, wear = 0.6, wcol = Color(0.50, 0.42, 0.20)},
		"blade": {base = Color(0.50, 0.53, 0.54), tex = "metal", uv = 2.0, n = 0.5, rough = 0.24, rv = 0.4, met = 1.0, wear = 0.9, wcol = Color(0.93, 0.97, 0.96)},
	},
	"puppeteer": {
		"skin": {base = Color(0.40, 0.33, 0.34), tex = "leather", uv = 9.0, n = 0.15, rough = 0.5, wear = 0.0, trans = 0.2},
		"porcelain": {base = Color(0.36, 0.35, 0.335), tex = "metal", uv = 2.0, n = 0.06, rough = 0.24, rv = 0.12, wear = 0.05, wcol = Color(0.85, 0.83, 0.8), vary = 0.06, trans = 0.15},
		"void": {base = Color(0.010, 0.007, 0.014), tex = "metal", uv = 1.0, n = 0.0, rough = 0.7, wear = 0.0},
		"eye": {base = Color(0.02, 0.015, 0.03), tex = "metal", uv = 1.0, n = 0.0, rough = 0.2, wear = 0.0},
		"glow": {base = Color(0.05, 0.0, 0.08), emit = Color(0.62, 0.16, 1.0), energy = 4.0},
		"paint": {base = Color(0.23, 0.018, 0.14), tex = "metal", uv = 2.0, n = 0.05, rough = 0.2, wear = 0.05, wcol = Color(0.4, 0.1, 0.3)},
		"hair": {base = Color(0.016, 0.013, 0.021), tex = "metal", uv = 1.5, n = 0.0, rough = 0.36, wear = 0.10, wcol = Color(0.12, 0.09, 0.16), sheen = 1.8},
		"cloth_dark": {base = Color(0.022, 0.017, 0.029), tex = "fabric", uv = 9.0, n = 0.8, rough = 0.84, wear = 0.10, wcol = Color(0.12, 0.09, 0.15), sheen = 1.8},
		"cloth_mid": {base = Color(0.065, 0.055, 0.078), tex = "fabric", uv = 9.0, n = 0.8, rough = 0.88, wear = 0.12, wcol = Color(0.18, 0.16, 0.2), sheen = 1.2},
		"cloth_light": {base = Color(0.42, 0.37, 0.44), tex = "fabric", uv = 9.0, n = 0.8, rough = 0.85, wear = 0.05, wcol = Color(0.6, 0.55, 0.62), trans = 0.2},
		"cloth_violet": {base = Color(0.145, 0.030, 0.255), tex = "fabric", uv = 9.0, n = 0.8, rough = 0.72, wear = 0.10, wcol = Color(0.30, 0.13, 0.44), sheen = 1.6, trans = 0.15},
		"trim": {base = Color(0.035, 0.016, 0.055), trim = Color(0.58, 0.50, 0.62), tex = "brocade", uv = 9.0, n = 0.8, rough = 0.42, tmet = 0.9, wear = 0.05, pattern = true},
		"wood": {base = Color(0.105, 0.036, 0.020), tex = "wood", uv = 4.0, n = 0.45, rough = 0.20, rv = 0.3, wear = 0.55, wcol = Color(0.36, 0.16, 0.08)},
		"leather": {base = Color(0.030, 0.024, 0.034), tex = "leather", uv = 5.0, n = 0.9, rough = 0.5, wear = 0.4, wcol = Color(0.15, 0.12, 0.17)},
		"lacquer": {base = Color(0.012, 0.009, 0.016), tex = "metal", uv = 3.0, n = 0.2, rough = 0.18, rv = 0.3, wear = 0.3, wcol = Color(0.16, 0.10, 0.2)},
		"iron": {base = Color(0.155, 0.150, 0.170), tex = "metal", uv = 3.0, n = 0.8, rough = 0.34, met = 1.0, wear = 0.9, wcol = Color(0.70, 0.68, 0.74)},
		"cord": {base = Color(0.36, 0.30, 0.38), tex = "fabric", uv = 8.0, n = 0.8, rough = 0.9, wear = 0.0},
		"paper": {base = Color(0.52, 0.46, 0.36), tex = "fabric", uv = 6.0, n = 0.3, rough = 0.95, wear = 0.0},
		"ink": {base = Color(0.02, 0.012, 0.02), tex = "metal", uv = 1.0, n = 0.0, rough = 0.6, wear = 0.0},
		"gold": {base = Color(0.40, 0.33, 0.30), tex = "metal", uv = 4.0, n = 0.6, rough = 0.30, met = 1.0, wear = 0.7, wcol = Color(0.90, 0.80, 0.76)},
		"jade": {base = Color(0.20, 0.04, 0.36), tex = "metal", uv = 2.0, n = 0.1, rough = 0.12, wear = 0.2, wcol = Color(0.55, 0.3, 0.8), trans = 0.6},
		"blade": {base = Color(0.46, 0.45, 0.52), tex = "metal", uv = 2.0, n = 0.4, rough = 0.18, rv = 0.35, met = 1.0, wear = 0.9, wcol = Color(0.96, 0.94, 1.0)},
	},
	"rakshasa": {
		"cloth_dark": {base = Color(0.05, 0.03, 0.028), tex = "fabric", uv = 8.0, n = 1.0, rough = 0.92, wear = 0.15, wcol = Color(0.2, 0.13, 0.1), sheen = 1.0},
		"cloth_red": {base = Color(0.17, 0.028, 0.016), tex = "fabric", uv = 8.0, n = 1.0, rough = 0.88, wear = 0.15, wcol = Color(0.36, 0.1, 0.06), sheen = 1.0, trans = 0.12},
		"plate": {base = Color(0.085, 0.08, 0.085), tex = "metal", uv = 3.0, n = 1.0, rough = 0.42, met = 0.9, wear = 1.0, wcol = Color(0.55, 0.5, 0.46), trim = Color(0.50, 0.30, 0.12), tmet = 1.0},
		"lacquer": {base = Color(0.22, 0.022, 0.014), tex = "metal", uv = 3.0, n = 0.6, rough = 0.34, rv = 0.4, wear = 0.9, wcol = Color(0.27, 0.06, 0.04), trim = Color(0.5, 0.3, 0.12), tmet = 1.0},
		"gold": {base = Color(0.42, 0.26, 0.10), tex = "metal", uv = 4.0, n = 0.8, rough = 0.42, met = 1.0, wear = 0.8, wcol = Color(0.95, 0.7, 0.36)},
		"bone": {base = Color(0.55, 0.46, 0.33), tex = "leather", uv = 3.0, n = 0.5, rough = 0.5, wear = 0.3, wcol = Color(0.75, 0.68, 0.55)},
		"horn": {base = Color(0.055, 0.045, 0.04), tex = "wood", uv = 4.0, n = 0.6, rough = 0.4, wear = 0.5, wcol = Color(0.4, 0.33, 0.25)},
		"leather": {base = Color(0.06, 0.036, 0.024), tex = "leather", uv = 5.0, n = 1.0, rough = 0.6, wear = 0.5, wcol = Color(0.2, 0.12, 0.07)},
		"cord": {base = Color(0.36, 0.13, 0.05), tex = "fabric", uv = 8.0, n = 0.8, rough = 0.8, wear = 0.0},
		"rope": {base = Color(0.36, 0.28, 0.17), tex = "fabric", uv = 8.0, n = 1.2, rough = 0.95, wear = 0.0},
		"hair": {base = Color(0.30, 0.05, 0.025), tex = "metal", uv = 1.5, n = 0.0, rough = 0.6, wear = 0.2, wcol = Color(0.5, 0.12, 0.06), sheen = 1.0},
		"glow": {base = Color(0.1, 0.02, 0.0), emit = Color(1.0, 0.28, 0.06), energy = 7.0},
		"trim": {base = Color(0.05, 0.02, 0.018), trim = Color(0.5, 0.3, 0.12), tex = "brocade", uv = 6.0, n = 0.8, rough = 0.6, tmet = 0.85, pattern = true},
		"blade": {base = Color(0.17, 0.165, 0.17), tex = "metal", uv = 1.6, n = 0.9, rough = 0.34, met = 1.0, wear = 1.0, wcol = Color(0.85, 0.82, 0.8), trim = Color(0.5, 0.3, 0.12), tmet = 1.0},
	},
	"warden": {
		"stone": {base = Color(0.115, 0.118, 0.110), tex = "rock", uv = 1.6, n = 1.2, rough = 0.88, wear = 0.6, wcol = Color(0.26, 0.27, 0.24)},
		"void": {base = Color(0.008, 0.010, 0.008), tex = "metal", uv = 1.0, n = 0.0, rough = 0.8, wear = 0.0},
		"glow": {base = Color(0.02, 0.10, 0.04), emit = Color(0.22, 1.0, 0.36), energy = 4.2, heat = true},
		"cloth_light": {base = Color(0.40, 0.355, 0.265), tex = "fabric", uv = 7.0, n = 1.3, rough = 0.95, wear = 0.25, wcol = Color(0.20, 0.155, 0.10), vary = 0.3},
		"cloth_mid": {base = Color(0.215, 0.180, 0.130), tex = "fabric", uv = 7.0, n = 1.3, rough = 0.95, wear = 0.25, wcol = Color(0.36, 0.30, 0.22), vary = 0.3},
		"cloth_dark": {base = Color(0.050, 0.052, 0.045), tex = "fabric", uv = 7.0, n = 1.2, rough = 0.95, wear = 0.2, wcol = Color(0.17, 0.165, 0.13), sheen = 0.7},
		"cloth_red": {base = Color(0.20, 0.030, 0.022), tex = "fabric", uv = 8.0, n = 1.0, rough = 0.9, wear = 0.2, wcol = Color(0.34, 0.12, 0.08)},
		"trim": {base = Color(0.060, 0.058, 0.040), trim = Color(0.32, 0.38, 0.24), tex = "brocade", uv = 6.0, n = 0.8, rough = 0.75, tmet = 0.5, pattern = true},
		"leather": {base = Color(0.066, 0.043, 0.028), tex = "leather", uv = 5.0, n = 1.1, rough = 0.7, wear = 0.55, wcol = Color(0.20, 0.13, 0.08)},
		"iron": {base = Color(0.165, 0.072, 0.034), tex = "metal", uv = 3.0, n = 1.2, rough = 0.68, rv = 0.4, met = 0.65, wear = 0.9, wcol = Color(0.40, 0.30, 0.24)},
		"gold": {base = Color(0.155, 0.185, 0.115), tex = "metal", uv = 3.0, n = 0.9, rough = 0.48, rv = 0.4, met = 0.85, wear = 0.8, wcol = Color(0.62, 0.48, 0.24)},
		"wood": {base = Color(0.085, 0.040, 0.022), tex = "wood", uv = 2.4, n = 1.0, rough = 0.55, wear = 0.7, wcol = Color(0.28, 0.17, 0.10)},
		"lacquer": {base = Color(0.040, 0.011, 0.009), tex = "leather", uv = 1.1, n = 0.30, rough = 0.58, rv = 0.3, wear = 0.8, wcol = Color(0.17, 0.075, 0.045)},
		"bone": {base = Color(0.46, 0.40, 0.29), tex = "leather", uv = 3.0, n = 0.5, rough = 0.55, wear = 0.3, wcol = Color(0.68, 0.62, 0.48)},
		"rope": {base = Color(0.30, 0.235, 0.14), tex = "fabric", uv = 8.0, n = 1.2, rough = 0.95, wear = 0.0},
		"cord": {base = Color(0.24, 0.05, 0.03), tex = "fabric", uv = 8.0, n = 0.8, rough = 0.9, wear = 0.0},
		"paper": {base = Color(0.55, 0.42, 0.14), tex = "fabric", uv = 6.0, n = 0.3, rough = 0.95, wear = 0.15, wcol = Color(0.36, 0.26, 0.10)},
		"ink": {base = Color(0.20, 0.012, 0.010), tex = "metal", uv = 1.0, n = 0.0, rough = 0.6, wear = 0.0},
	},
	"viper": {
		"glow": {base = Color(0.02, 0.08, 0.01), emit = Color(0.45, 1.0, 0.10), energy = 3.2, heat = true},
		"venom": {base = Color(0.10, 0.30, 0.03), emit = Color(0.30, 0.85, 0.05), energy = 0.5, tex = "metal", uv = 1.0, n = 0.0, rough = 0.08, wear = 0.0},
		"cloth_dark": {base = Color(0.012, 0.050, 0.036), tex = "fabric", uv = 9.0, n = 0.8, rough = 0.72, wear = 0.08, wcol = Color(0.06, 0.17, 0.12), sheen = 1.4},
		"cloth_mid": {base = Color(0.045, 0.062, 0.050), tex = "fabric", uv = 9.0, n = 0.8, rough = 0.84, wear = 0.1, wcol = Color(0.15, 0.19, 0.15), sheen = 1.1},
		"cloth_light": {base = Color(0.44, 0.47, 0.36), tex = "fabric", uv = 9.0, n = 0.8, rough = 0.82, wear = 0.05, wcol = Color(0.6, 0.63, 0.5), trans = 0.2},
		"cloth_jade": {base = Color(0.013, 0.120, 0.074), tex = "fabric", uv = 9.0, n = 0.7, rough = 0.58, wear = 0.08, wcol = Color(0.07, 0.27, 0.17), sheen = 1.9, trans = 0.18},
		"trim": {base = Color(0.014, 0.060, 0.034), trim = Color(0.46, 0.38, 0.19), tex = "brocade", uv = 9.0, n = 0.8, rough = 0.42, tmet = 0.9, wear = 0.05, pattern = true},
		"scale": {base = Color(0.012, 0.066, 0.040), tex = "metal", uv = 4.0, n = 0.45, rough = 0.26, rv = 0.3, met = 0.55, wear = 0.55, wcol = Color(0.17, 0.36, 0.20)},
		"scale_dark": {base = Color(0.007, 0.024, 0.020), tex = "metal", uv = 4.0, n = 0.45, rough = 0.28, rv = 0.3, met = 0.55, wear = 0.5, wcol = Color(0.14, 0.30, 0.17)},
		"belly": {base = Color(0.46, 0.48, 0.26), tex = "leather", uv = 5.0, n = 0.4, rough = 0.38, wear = 0.1, wcol = Color(0.62, 0.62, 0.40)},
		"leather": {base = Color(0.030, 0.034, 0.028), tex = "leather", uv = 5.0, n = 0.9, rough = 0.46, wear = 0.4, wcol = Color(0.13, 0.15, 0.11)},
		"lacquer": {base = Color(0.008, 0.016, 0.012), tex = "metal", uv = 3.0, n = 0.15, rough = 0.16, wear = 0.2, wcol = Color(0.08, 0.16, 0.11)},
		"jade": {base = Color(0.155, 0.325, 0.215), tex = "metal", uv = 1.6, n = 0.08, rough = 0.13, rv = 0.15, wear = 0.15, wcol = Color(0.38, 0.72, 0.50), vary = 0.25, trans = 0.6},
		"steel": {base = Color(0.24, 0.28, 0.27), tex = "metal", uv = 3.0, n = 0.7, rough = 0.32, met = 1.0, wear = 0.8, wcol = Color(0.78, 0.86, 0.80)},
		"iron": {base = Color(0.10, 0.12, 0.115), tex = "metal", uv = 3.0, n = 0.8, rough = 0.36, met = 1.0, wear = 0.8, wcol = Color(0.5, 0.58, 0.54)},
		"gold": {base = Color(0.55, 0.39, 0.14), tex = "metal", uv = 4.0, n = 0.6, rough = 0.30, met = 1.0, wear = 0.7, wcol = Color(1.0, 0.82, 0.45)},
		"bone": {base = Color(0.60, 0.56, 0.44), tex = "metal", uv = 2.0, n = 0.1, rough = 0.25, wear = 0.1, wcol = Color(0.8, 0.77, 0.66)},
		"cord": {base = Color(0.055, 0.075, 0.055), tex = "fabric", uv = 8.0, n = 0.8, rough = 0.8, wear = 0.0},
		"blade": {base = Color(0.46, 0.54, 0.50), tex = "metal", uv = 2.0, n = 0.35, rough = 0.17, rv = 0.35, met = 1.0, wear = 0.9, wcol = Color(0.93, 1.0, 0.95)},
	},
	"crow": {
		"mask": {base = Color(0.66, 0.63, 0.565), tex = "fabric", uv = 5.0, n = 0.35, rough = 0.88, wear = 0.10, wcol = Color(0.50, 0.44, 0.34), vary = 0.12},
		"glow": {base = Color(0.10, 0.02, 0.01), emit = Color(1.0, 0.16, 0.06), energy = 3.4},
		"void": {base = Color(0.006, 0.006, 0.008), tex = "metal", uv = 1.0, n = 0.0, rough = 0.5, wear = 0.0},
		"feather": {base = Color(0.013, 0.014, 0.020), tex = "wood", uv = 9.0, n = 0.5, rough = 0.36, rv = 0.35, met = 0.15, wear = 0.35, wcol = Color(0.070, 0.085, 0.14), sheen = 2.2},
		"cloth_dark": {base = Color(0.022, 0.022, 0.028), tex = "fabric", uv = 9.0, n = 0.8, rough = 0.85, wear = 0.10, wcol = Color(0.11, 0.11, 0.13), sheen = 1.5},
		"cloth_mid": {trim = Color(0.082, 0.080, 0.086), base = Color(0.082, 0.080, 0.086), tex = "fabric", uv = 9.0, n = 0.8, rough = 0.88, wear = 0.12, wcol = Color(0.2, 0.19, 0.19), sheen = 1.1},
		"cloth_light": {trim = Color(0.52, 0.495, 0.435), base = Color(0.52, 0.495, 0.435), tex = "fabric", uv = 9.0, n = 0.8, rough = 0.88, wear = 0.05, wcol = Color(0.66, 0.63, 0.55), trans = 0.2},
		"cloth_red": {base = Color(0.36, 0.022, 0.018), tex = "fabric", uv = 9.0, n = 0.8, rough = 0.74, wear = 0.10, wcol = Color(0.55, 0.10, 0.07), sheen = 1.4, trans = 0.15},
		"trim": {base = Color(0.024, 0.024, 0.030), trim = Color(0.50, 0.48, 0.44), tex = "brocade", uv = 9.0, n = 0.8, rough = 0.5, tmet = 0.7, wear = 0.05, pattern = true},
		"leather": {base = Color(0.034, 0.031, 0.031), tex = "leather", uv = 5.0, n = 0.9, rough = 0.5, wear = 0.4, wcol = Color(0.15, 0.13, 0.12)},
		"lacquer": {base = Color(0.012, 0.012, 0.014), tex = "metal", uv = 3.0, n = 0.2, rough = 0.18, rv = 0.3, wear = 0.3, wcol = Color(0.16, 0.14, 0.14)},
		"stain": {base = Color(0.012, 0.012, 0.018), tex = "leather", uv = 7.0, n = 0.4, rough = 0.32, wear = 0.10, wcol = Color(0.20, 0.13, 0.11)},
		"paper": {base = Color(0.60, 0.565, 0.47), tex = "fabric", uv = 6.0, n = 0.35, rough = 0.95, wear = 0.05, wcol = Color(0.45, 0.39, 0.28), trans = 0.3},
		"ink": {base = Color(0.014, 0.013, 0.017), tex = "metal", uv = 1.0, n = 0.0, rough = 0.55, wear = 0.0},
		"iron": {base = Color(0.115, 0.115, 0.125), tex = "metal", uv = 3.0, n = 0.8, rough = 0.32, met = 1.0, wear = 0.9, wcol = Color(0.62, 0.62, 0.66)},
		"gold": {base = Color(0.42, 0.33, 0.19), tex = "metal", uv = 4.0, n = 0.6, rough = 0.36, met = 1.0, wear = 0.7, wcol = Color(0.90, 0.76, 0.50)},
		"jade": {base = Color(0.42, 0.03, 0.02), tex = "metal", uv = 2.0, n = 0.1, rough = 0.14, wear = 0.2, wcol = Color(0.8, 0.3, 0.2), trans = 0.6},
		"cord": {base = Color(0.34, 0.025, 0.020), tex = "fabric", uv = 8.0, n = 0.8, rough = 0.85, wear = 0.0},
		"bamboo": {base = Color(0.060, 0.046, 0.030), tex = "wood", uv = 3.0, n = 0.5, rough = 0.38, wear = 0.6, wcol = Color(0.26, 0.20, 0.12)},
		"blade": {base = Color(0.50, 0.51, 0.55), tex = "metal", uv = 2.0, n = 0.35, rough = 0.18, rv = 0.35, met = 1.0, wear = 0.9, wcol = Color(0.96, 0.97, 1.0)},
	},
}

## People: skin picture, eye colour, brows, hair colours. Used for the materials skin, eye, brow, lash, locks (strips of strands) and scalp
const BODY := {
	"crane": {rough = 0.47, tint = Color(0.80, 0.70, 0.62), eye = "grey", eyec = Color(0.40, 0.23, 0.12), brow = "001", root = Color(0.010, 0.009, 0.010), tip = Color(0.050, 0.042, 0.040), shine = Color(0.42, 0.44, 0.5)},
	"rakshasa": {rough = 0.52, eye = "grey", eyec = Color(0.55, 0.20, 0.05), glare = Color(1.0, 0.36, 0.05), glow = 1.6, brow = "010", tint = Color(0.86, 0.78, 0.74), root = Color(0.13, 0.016, 0.008), tip = Color(0.36, 0.060, 0.028), shine = Color(0.6, 0.25, 0.15)},
	"swallow": {rough = 0.42, tint = Color(0.86, 0.79, 0.75), eye = "ice", brow = "009", root = Color(0.30, 0.31, 0.34), tip = Color(0.72, 0.74, 0.79), shine = Color(0.8, 0.85, 0.95), browc = Color(0.22, 0.22, 0.25)},
	"ember": {rough = 0.52, tint = Color(0.86, 0.76, 0.69), eye = "grey", eyec = Color(0.50, 0.20, 0.06), glare = Color(1.0, 0.30, 0.04), glow = 1.2, brow = "010", root = Color(0.012, 0.010, 0.009), tip = Color(0.04, 0.03, 0.025), shine = Color(0.4, 0.3, 0.25)},
	"immortal": {rough = 0.54, sat = 0.78, tint = Color(0.76, 0.69, 0.63), eye = "green", brow = "010", root = Color(0.40, 0.385, 0.36), tip = Color(0.80, 0.78, 0.74), shine = Color(0.8, 0.8, 0.78), browc = Color(0.62, 0.60, 0.57)},
	"puppeteer": {rough = 0.40, eye = "grey", brow = "009", tint = Color(0.80, 0.76, 0.80), sat = 0.72, root = Color(0.007, 0.006, 0.010), tip = Color(0.035, 0.027, 0.050), shine = Color(0.45, 0.38, 0.6)},
	"warden": {rough = 0.62, sat = 0.35, tint = Color(0.50, 0.56, 0.48), eye = "ice", eyec = Color(0.3, 0.9, 0.4), glare = Color(0.22, 1.0, 0.36), glow = 5.0, brow = "010", root = Color(0.05, 0.05, 0.045), tip = Color(0.22, 0.21, 0.18), shine = Color(0.4, 0.42, 0.38)},
	"viper": {rough = 0.40, sat = 0.88, tint = Color(0.80, 0.77, 0.70), eye = "green", eyec = Color(0.65, 1.0, 0.20), glare = Color(0.45, 1.0, 0.10), glow = 0.7, brow = "009", root = Color(0.006, 0.013, 0.010), tip = Color(0.022, 0.060, 0.042), shine = Color(0.35, 0.60, 0.48)},
	"crow": {rough = 0.46, sat = 0.8, tint = Color(0.82, 0.77, 0.74), eye = "grey", eyec = Color(0.25, 0.05, 0.04), glare = Color(1.0, 0.16, 0.06), glow = 1.0, brow = "009", root = Color(0.007, 0.007, 0.010), tip = Color(0.035, 0.036, 0.048), shine = Color(0.42, 0.46, 0.62)},
}
static func _body_mat(who: String, name: String) -> ShaderMaterial:
	var b: Dictionary = BODY[who]; var m := ShaderMaterial.new(); var set_all := func(e: Dictionary) -> void: for k in e: m.set_shader_parameter(k, e[k])
	match name:
		"skin":
			m.shader = load("res://shaders/skin.gdshader")
			set_all.call({albedo_tex = load(T + "skin_%s.png" % who), relief = load(T + "skin_%s_n.png" % who), detail_n = load(T + "leather_n.png"), detail_d = load(T + "leather_d.png"), roughness = b.rough, tint = b.get("tint", Color.WHITE), saturation = b.get("sat", 1.0)})
		"eye":
			m.shader = load("res://shaders/eye.gdshader"); set_all.call({albedo_tex = load(T + "eye_%s.png" % b.eye), tint = b.get("eyec", {brown = Color(0.22, 0.30, 0.34), ice = Color(0.75, 0.85, 0.9), green = Color(0.5, 0.55, 0.45), grey = Color(0.55, 0.45, 0.68)}[b.eye]), emissive = b.get("glare", Color.BLACK), emissive_energy = b.get("glow", 0.0)})
		"brow", "lash":
			m.shader = load("res://shaders/hair.gdshader"); var c: Color = b.get("browc", Color(0.030, 0.024, 0.021)) if name == "brow" else Color(0.012, 0.010, 0.010)
			set_all.call({picture = true, strands = load(T + ("brow_%s.png" % b.brow if name == "brow" else "lash.png")), root_color = c, tip_color = c})
		_:
			m.shader = load("res://shaders/hair.gdshader"); set_all.call({solid = name == "scalp", strands = load(T + "hair_d.png"), root_color = b.root, tip_color = b.tip, shine = b.shine})
	return m

## alt: other colours for the cloth and lacquer, worn by the second fighter when both pick the same one
static func get_mat(who: String, name: String, alt := false) -> ShaderMaterial:
	var key := who + "/" + name + ("#2" if alt else "")
	if _cache.has(key): return _cache[key]
	if BODY.has(who) and name in ["skin", "eye", "brow", "lash", "locks", "scalp"]: _cache[key] = _body_mat(who, name); return _cache[key]
	var d: Dictionary = DEFS[who].get(name, {})
	if d.is_empty(): push_warning("no material " + key)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/character.gdshader")
	var tex: String = d.get("tex", "metal")
	m.set_shader_parameter("detail_n", load(T + tex + "_n.png"))
	m.set_shader_parameter("detail_d", load(T + tex + "_d.png"))
	var map := {base = "base_color", trim = "trim_color", wcol = "wear_color", uv = "uv_scale", n = "normal_strength", met = "metallic", tmet = "trim_metal", rough = "roughness", rv = "rough_var", wear = "wear", vary = "variation", sheen = "sheen", trans = "transmission", emit = "emissive", energy = "emissive_energy", eye = "eye", pattern = "use_pattern", heat = "use_heat"}
	for k in d:
		if map.has(k): m.set_shader_parameter(map[k], d[k])
	if alt and (name.begins_with("cloth") or name in ["lacquer", "feather", "scale", "cord", "paint", "glow", "patch_a", "patch_b", "porcelain", "gourd", "scale_dark", "venom"]):
		var turn: float = {crane = 0.60, rakshasa = 0.42, swallow = 0.47, ember = 0.55, immortal = 0.62, puppeteer = 0.36, warden = 0.55, viper = 0.45, crow = 0.60}[who]
		for k in ["base", "wcol", "emit"]: if d.has(k): var c: Color = d[k]; m.set_shader_parameter(map[k], Color.from_hsv(fposmod(c.h + turn, 1.0), minf(1.0, c.s * 1.15), c.v))
	_cache[key] = m
	return m

static func apply(root: Node, who: String, alt := false) -> void:
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i)
			mi.set_surface_override_material(i, get_mat(who, src.resource_name.get_slice(".", 0) if src else "steel", alt))

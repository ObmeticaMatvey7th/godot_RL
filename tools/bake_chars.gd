extends RefCounted
## Части тел: персонажи, враги, боссы, торговцы. Кости смотрят в -Z, правая сторона +X.
static func mt(c: Color, metal := 0.0, rough := 0.85, b := 0.0, em := 0.0, id := 0) -> Array: return [c, metal, rough, b, em, id]
static func c(h: String) -> Color: return Color.html(h)
## em < 0 => подповерхностное рассеяние (кожа, плоть)
static func outfits() -> Dictionary:
	return {
	"archer": {skin="c99a78", a="3f5a2c", b="5b4026", m="8f8a78", t="b08a3c", chest="leather", arms="leather", legs="leather", head="hood", pauld=0.55, bulk=0.95},
	"crossbow": {skin="b98a6a", a="4a3a2c", b="2e2a28", m="8a7c62", t="a8742c", chest="coat", arms="cloth", legs="leather", head="hat", pauld=0.6, bulk=1.05},
	"dagger": {skin="d0a487", a="2b2732", b="4c1f2a", m="6d6a74", t="8a2c3a", chest="leather", arms="cloth", legs="leather", head="mask", pauld=0.35, bulk=0.88},
	"great": {skin="c0906e", a="3a3430", b="6a1f1c", m="9aa0a6", t="b8924a", chest="plate", arms="plate", legs="plate", head="greathelm", pauld=1.25, bulk=1.22},
	"dual": {skin="c58a63", a="5a3c26", b="7a4a2a", m="7d756a", t="a03020", chest="bare", arms="bare", legs="fur", head="wild", pauld=0.0, bulk=1.16, fur=true},
	"katana": {skin="d3aa88", a="7a1c20", b="24222a", m="35343c", t="c09a48", chest="samurai", arms="samurai", legs="samurai", head="kasa", pauld=0.9, bulk=1.0},
	"staff": {skin="cfa588", a="27386a", b="6b5a94", m="b0a070", t="d0b060", chest="robe", arms="robe", legs="cloth", head="wizard", pauld=0.4, bulk=0.95},
	"battle": {skin="c99a78", a="1f4a6a", b="d8d0b8", m="b4b8c0", t="d8b45a", chest="tabard", arms="plate", legs="plate", head="barbute", pauld=1.0, bulk=1.1},
	"summon": {skin="a8a08c", a="241f2a", b="3c4a3a", m="cfc6a8", t="6fd08a", chest="robe", arms="robe", legs="cloth", head="skullcrown", pauld=0.7, bulk=0.95, bonep=true},
	"peasant": {skin="8a8a62", a="6a5234", b="4a4630", m="6a5a48", t="5a4a30", chest="rags", arms="bare", legs="cloth", head="sack", pauld=0.0, bulk=1.0, hunch=0.3},
	"thorn": {skin="5c5a38", a="3a4a22", b="4a3a22", m="6a5a38", t="8a9a3a", chest="bark", arms="bark", legs="bark", head="thorn", pauld=0.6, bulk=0.9},
	"brute": {skin="7a7a58", a="4a4a2c", b="4a3420", m="6a6458", t="7a8a3a", chest="bark", arms="bark", legs="bark", head="brute", pauld=1.5, bulk=1.7, hunch=0.5},
	"soldier": {skin="a08068", a="6a1a18", b="34302c", m="7c7c7e", t="8a6a3a", chest="tabard", arms="plate", legs="leather", head="kettle", pauld=0.8, bulk=1.05},
	"spear": {skin="a08068", a="3c2c28", b="7a2018", m="6c6a68", t="8a6a3a", chest="leather", arms="leather", legs="leather", head="spangen", pauld=0.6, bulk=1.0},
	"pyro": {skin="8a6a58", a="3a1614", b="1e1816", m="8a5a2a", t="ff7a20", chest="robe", arms="robe", legs="cloth", head="pyro", pauld=0.4, bulk=0.95},
	"exec": {skin="9a7a68", a="2a2220", b="5a1512", m="5c5a5c", t="7a2a1a", chest="bare", arms="bare", legs="plate", head="exec", pauld=1.2, bulk=1.6, gut=true},
	"skel": {skin="c8bc9c", a="3a342c", b="2c2826", m="5c564c", t="8a7a4a", chest="bone", arms="bone", legs="bone", head="skull", pauld=0.5, bulk=0.9},
	"plague": {skin="c8b89a", a="1e1c20", b="3a2e24", m="7a6a48", t="8a6a3a", chest="coat", arms="robe", legs="leather", head="plague", pauld=0.4, bulk=1.0},
	"ghoul": {skin="8a8078", a="4a3a34", b="5a1a18", m="5a5048", t="6a2a24", chest="flesh", arms="bare", legs="bare", head="ghoul", pauld=0.0, bulk=0.88, hunch=0.8},
	"wraith": {skin="9ac0c8", a="7a98a8", b="5a7888", m="a0b8c0", t="b8e8f8", chest="robe", arms="robe", legs="cloth", head="wraith", pauld=0.2, bulk=0.9},
	"goblin": {skin="6a8a3a", a="5a3a20", b="7a2a1a", m="a08030", t="d8a830", chest="rags", arms="bare", legs="bare", head="goblin", pauld=0.0, bulk=1.15},
	"boss1": {skin="6a5a40", a="3a4a20", b="4a3420", m="8c8a78", t="d8a83a", chest="plate", arms="bark", legs="plate", head="antler", pauld=1.7, bulk=1.5},
	"boss2": {skin="a88068", a="8a1410", b="2a1614", m="6a6058", t="d8a040", chest="plate", arms="plate", legs="plate", head="crown", pauld=1.5, bulk=1.25},
	"boss3": {skin="b0a89c", a="bcb4a0", b="6a1814", m="5a6468", t="70d0b0", chest="apron", arms="robe", legs="cloth", head="surgeon", pauld=0.7, bulk=1.3, gut=true},
	"trader": {skin="c08a64", a="7a4a20", b="2c4a4a", m="b08a40", t="d8a83a", chest="coat", arms="cloth", legs="cloth", head="turban", pauld=0.5, bulk=1.35, gut=true},
	"mystic": {skin="b8a8b8", a="3a2050", b="7a5aa0", m="c8b0e0", t="b880ff", chest="robe", arms="robe", legs="cloth", head="veil", pauld=0.5, bulk=0.95},
	}
## Номера материалов (Mats.L): [a, b, m, t, кожа]
const IDS := {"archer":[9,8,1,4,18],"crossbow":[8,8,1,4,18],"dagger":[9,8,2,3,18],"great":[9,9,1,3,18],"dual":[10,10,1,4,18],"katana":[8,9,1,3,18],"staff":[9,9,4,3,18],"battle":[9,9,1,3,18],"summon":[9,9,16,4,18],"peasant":[11,11,7,4,18],"thorn":[19,13,7,4,13],"brute":[19,13,7,4,18],"soldier":[9,9,6,4,18],"spear":[9,8,6,4,18],"pyro":[9,9,4,3,18],"exec":[8,9,7,7,18],"skel":[12,12,7,4,15],"plague":[8,8,4,4,8],"ghoul":[12,17,7,7,18],"wraith":[12,12,6,3,18],"goblin":[11,8,4,3,14],"boss1":[19,13,4,3,13],"boss2":[9,8,1,3,18],"boss3":[12,17,2,4,18],"trader":[9,9,4,3,18],"mystic":[9,9,4,3,18]}
static func re(m: Array, id: int, metal := -1.0) -> Array: var q := m.duplicate(); q[5] = id; q[1] = metal if metal >= 0.0 else m[1]; return q
const PARTS := ["hips", "chest", "head", "uarm", "farm", "hand", "thigh", "shin", "foot"]
static func part(name: String, p: String) -> SdfSculpt:
	var o: Dictionary = outfits()[name]
	var s := SdfSculpt.new(0.004, 14.0, hash(name) % 1000); var w: float = o.bulk
	s.ids = true; var D5: Array = IDS[name]
	var skin := mt(c(o.skin), 0.0, 0.62, 0.0, -0.8, D5[4]); var A := mt(c(o.a), 0.0, 0.9, 0.0, 0.0, D5[0]); var B := mt(c(o.b), 0.0, 0.8, 0.0, 0.0, D5[1]); var M := mt(c(o.m), 1.0 if D5[2] != 16 else 0.0, 0.38 if D5[2] != 16 else 0.65, 0.0, 0.0, D5[2]); var T := mt(c(o.t), 0.85, 0.35, 0.0, 0.0, D5[3])
	var D := mt(c(o.b).darkened(0.45), 0.0, 0.75, 0.0, 0.0, 8); var bone := mt(c(o.skin), 0.0, 0.7, 0.0, -0.4, 15); var glow := mt(c(o.t), 0.0, 0.5, 0.0, 1.0); var dark := mt(Color(0.02,0.02,0.025), 0.0, 1.0)
	s.k = 0.02
	match p:
		"hips": _hips(s, o, w, skin, A, B, M, T, D, bone)
		"chest": _chest(s, o, w, skin, A, B, M, T, D, bone, dark)
		"head": _head(s, o, skin, A, B, M, T, D, bone, glow, dark)
		"uarm": _uarm(s, o, w, skin, A, B, M, T, D, bone)
		"farm": s.set_meta("cut", "a"); _farm(s, o, w, skin, A, B, M, T, D, bone)
		"hand": s.set_meta("cut", "b"); s.xf = Transform3D(Basis(), Vector3(0, 0.30, 0)); _farm(s, o, w, skin, A, B, M, T, D, bone)
		"thigh": _thigh(s, o, w, skin, A, B, M, T, D, bone)
		"shin": s.set_meta("cut", "a"); _shin(s, o, w, skin, A, B, M, T, D, bone)
		"foot": s.set_meta("cut", "b"); s.xf = Transform3D(Basis(), Vector3(0, 0.42, 0)); _shin(s, o, w, skin, A, B, M, T, D, bone)
	return s
static func _hips(s: SdfSculpt, o: Dictionary, w: float, skin: Array, A: Array, B: Array, M: Array, T: Array, D: Array, bone: Array) -> void:
	if o.legs == "bone":
		s.ell(Vector3(0,0,0), Vector3(0.13,0.07,0.08), bone); s.cap(Vector3(0,0,0.02), Vector3(0,0.15,0.03), 0.035, 0.03, bone); s.tor(Vector3(0,0.02,0), 0.115, 0.022, D); s.box(Vector3(0,-0.1,-0.07), Vector3(0.07,0.12,0.012), 0.01, A, Vector3(6,0,0)); return
	s.ell(Vector3(0,0.0,0), Vector3(0.165*w,0.13,0.125*w), B if o.legs != "bare" else A)
	s.tor(Vector3(0,0.075,0), 0.135*w, 0.032, D); s.box(Vector3(0,0.075,-0.155*w), Vector3(0.038,0.034,0.014), 0.008, T)
	for x in [-1.0, 1.0]:
		s.box(Vector3(x*0.15*w,0.02,-0.04), Vector3(0.035,0.055,0.04), 0.015, D, Vector3(0,0,x*8))
	if o.legs == "plate" or o.legs == "samurai":
		var Q: Array = M if o.legs == "plate" else A
		for x in [-1.0, 1.0]:
			for r in 3:
				s.box(Vector3(x*(0.135+0.012*r)*w, 0.02-0.07*r, -0.03), Vector3(0.075,0.045,0.125*w), 0.012, Q, Vector3(0,0,x*(12+r*4)))
		s.box(Vector3(0,-0.1,-0.13*w), Vector3(0.075,0.14,0.012), 0.01, A, Vector3(5,0,0))
	elif o.legs == "fur":
		for i in 12:
			s.cap(Vector3(sin(i*0.52)*0.14*w,0.03,cos(i*0.52)*0.12*w), Vector3(sin(i*0.52)*0.21*w,-0.14-0.04*(i%3),cos(i*0.52)*0.19*w), 0.05, 0.012, A if i%2 else B)
	elif o.legs == "bark":
		for i in 9:
			s.cap(Vector3(sin(i*0.7)*0.13*w,0.03,cos(i*0.7)*0.11*w), Vector3(sin(i*0.7)*0.19*w,-0.2-0.05*(i%3),cos(i*0.7)*0.17*w), 0.04, 0.01, A if i%3 else B)
	else: s.box(Vector3(0,-0.11,-0.12*w), Vector3(0.08,0.12,0.012), 0.01, A, Vector3(6,0,0)); s.box(Vector3(0,-0.11,0.12*w), Vector3(0.09,0.13,0.012), 0.01, A, Vector3(-6,0,0))
static func _chest(s: SdfSculpt, o: Dictionary, w: float, skin: Array, A: Array, B: Array, M: Array, T: Array, D: Array, bone: Array, dark: Array) -> void:
	var hb: float = o.get("hunch", 0.0) * 0.12
	if o.chest == "bone":
		s.k = 0.01; s.cap(Vector3(0,0,0.03), Vector3(0,0.46,0.04), 0.03, 0.028, bone)
		for r in 5:
			s.tor(Vector3(0,0.15+0.065*r,-0.015), 0.105+0.018*sin(r*0.9), 0.017, bone, Vector3(12,0,0))
		s.box(Vector3(0,0.3,-0.12), Vector3(0.022,0.12,0.012), 0.01, bone); s.cap(Vector3(-0.19,0.41,0), Vector3(0.19,0.41,0), 0.024, 0.024, bone)
		s.box(Vector3(0.02,0.32,-0.135), Vector3(0.13,0.035,0.012), 0.008, D, Vector3(0,0,40)); s.ell(Vector3(-0.17,0.41,0), Vector3(0.09,0.06,0.09), M); return
	var body: Array = {"plate": M, "leather": B, "coat": A, "bare": skin, "rags": A, "samurai": B, "robe": A, "tabard": re(M, 5), "bark": B, "flesh": re(skin, 17), "apron": A}[o.chest]
	s.k = 0.06
	s.ell(Vector3(0,0.09,0), Vector3(0.145*w,0.15,0.112*w), body); s.ell(Vector3(0,0.29,hb*0.6), Vector3(0.195*w,0.17,0.14*w+hb*0.5), body); s.cap(Vector3(-0.15*w,0.385,hb), Vector3(0.15*w,0.385,hb), 0.07, 0.07, body); s.cap(Vector3(0,0.38,hb*0.5), Vector3(0,0.5,0), 0.06, 0.05, skin)
	if o.has("gut"): s.ell(Vector3(0,0.11,-0.08), Vector3(0.21*w,0.18,0.16*w), body)
	if hb > 0.03: s.ell(Vector3(0,0.37,0.08+hb), Vector3(0.15*w,0.12,0.12), body)
	s.k = 0.008
	match o.chest:
		"plate":
			s.box(Vector3(0,0.26,-0.135*w), Vector3(0.012,0.14,0.02), 0.008, T); s.tor(Vector3(0,0.46,0), 0.085, 0.028, M)
			for r in 3:
				s.tor(Vector3(0,0.02+0.05*r,0), (0.128+0.006*r)*w, 0.026, M)
			for x in [-1.0,1.0]:
				s.cap(Vector3(x*0.05,0.43,-0.11*w), Vector3(x*0.17*w,0.2,-0.1*w), 0.011, 0.011, T)
		"tabard":
			s.box(Vector3(0,0.17,-0.142*w), Vector3(0.115*w,0.21,0.014), 0.01, A, Vector3(4,0,0)); s.box(Vector3(0,0.2,0.135*w), Vector3(0.115*w,0.2,0.014), 0.01, A); s.box(Vector3(0,0.24,-0.158*w), Vector3(0.014,0.11,0.01), 0.006, T); s.box(Vector3(0,0.28,-0.158*w), Vector3(0.06,0.014,0.01), 0.006, T); s.tor(Vector3(0,0.46,0), 0.085, 0.024, M)
		"leather":
			s.box(Vector3(0,0.25,-0.138*w), Vector3(0.026,0.27,0.016), 0.008, D, Vector3(2,0,38)); s.box(Vector3(0,0.25,0.14*w), Vector3(0.026,0.27,0.016), 0.008, D, Vector3(0,0,38)); s.box(Vector3(0.03,0.28,-0.158*w), Vector3(0.026,0.026,0.01), 0.006, T, Vector3(0,0,38))
			s.ell(Vector3(0,0.42,-0.02), Vector3(0.15,0.07,0.13), A)
			for x in [-1.0,1.0]:
				s.box(Vector3(x*0.09,0.13,-0.12*w), Vector3(0.05,0.045,0.018), 0.01, D)
		"coat":
			for x in [-1.0,1.0]:
				s.box(Vector3(x*0.07,0.27,-0.135*w), Vector3(0.05,0.2,0.016), 0.01, B, Vector3(3,x*-14,x*-9))
				s.box(Vector3(x*0.10,0.47,0.0), Vector3(0.022,0.085,0.09), 0.014, A, Vector3(0,0,x*-14))
			for r in 4:
				s.ell(Vector3(0.02,0.1+0.08*r,-0.15*w), Vector3(0.014,0.014,0.01), T)
			s.box(Vector3(0,0.22,-0.14*w), Vector3(0.022,0.28,0.018), 0.008, D, Vector3(2,0,-36))
		"bare":
			for x in [-1.0,1.0]:
				s.k = 0.03
				s.ell(Vector3(x*0.085*w,0.315,-0.095*w), Vector3(0.09*w,0.07,0.05), skin)
			s.k = 0.008
			s.box(Vector3(0,0.25,-0.14*w), Vector3(0.024,0.28,0.018), 0.008, D, Vector3(2,0,36)); s.box(Vector3(0,0.25,0.13*w), Vector3(0.024,0.28,0.018), 0.008, D, Vector3(0,0,36))
			if o.has("fur"):
				for i in 16:
					s.cap(Vector3(sin(i*0.393)*0.13*w,0.44,cos(i*0.393)*0.1), Vector3(sin(i*0.393)*0.27*w,0.36-0.03*(i%3),cos(i*0.393)*0.2), 0.055, 0.012, B if i%2 else A)
		"rags":
			for i in 7:
				s.box(Vector3(sin(i*0.9)*0.12*w,0.1,cos(i*0.9)*0.1*w), Vector3(0.05,0.13,0.014), 0.01, B if i%2 else A, Vector3(cos(i*0.9)*8,rad_to_deg(i*0.9),sin(i*3.0)*14))
		"samurai":
			for r in 4:
				s.box(Vector3(0,0.08+0.085*r,-0.128*w), Vector3(0.13*w,0.038,0.022), 0.01, A, Vector3(6,0,0))
				s.box(Vector3(0,0.08+0.085*r,0.12*w), Vector3(0.13*w,0.038,0.022), 0.01, A, Vector3(-6,0,0))
				s.box(Vector3(0,0.045+0.085*r,-0.15*w), Vector3(0.125*w,0.006,0.008), 0.004, T)
			s.tor(Vector3(0,0.02,0), 0.14*w, 0.03, T)
		"robe":
			s.box(Vector3(0,0.2,-0.145*w), Vector3(0.045,0.24,0.014), 0.01, B, Vector3(4,0,0)); s.ell(Vector3(0,0.42,0), Vector3(0.2*w,0.075,0.15), B); s.ell(Vector3(0,0.39,-0.15), Vector3(0.028,0.034,0.018), T)
			if o.has("bonep"):
				for i in 6:
					s.cap(Vector3(sin(i*0.5-1.25)*0.12,0.42,-0.13), Vector3(sin(i*0.5-1.25)*0.13,0.33,-0.17), 0.014, 0.006, M)
		"bark":
			for i in 14:
				s.cap(Vector3(sin(i*0.45)*0.13*w,0.0,cos(i*0.45)*0.1*w), Vector3(sin(i*0.45+0.5)*0.18*w,0.42,cos(i*0.45+0.5)*0.13*w+hb), 0.024, 0.03, A if i%4==0 else B)
		"flesh":
			for r in 4:
				s.tor(Vector3(0,0.16+0.055*r,0), 0.13*w, 0.016, B if r%2 else skin, Vector3(14,0,0))
		"apron":
			s.box(Vector3(0,0.1,-0.225*w), Vector3(0.17,0.24,0.014), 0.01, B, Vector3(8,0,0))
			s.box(Vector3(0,0.35,-0.15*w), Vector3(0.1,0.12,0.014), 0.01, A, Vector3(-14,0,0))
			for i in 5:
				s.cap(Vector3(-0.12+0.06*i,-0.03,-0.24*w), Vector3(-0.12+0.06*i,0.1,-0.25*w), 0.009, 0.013, M)
static func _head(s: SdfSculpt, o: Dictionary, skin: Array, A: Array, B: Array, M: Array, T: Array, D: Array, bone: Array, glow: Array, dark: Array) -> void:
	s.k = 0.02; var hd := Vector3(0, 0.13, -0.01)
	var face := func(eyes: bool) -> void:
		s.ell(hd, Vector3(0.088,0.115,0.1), skin); s.ell(hd + Vector3(0,-0.06,-0.035), Vector3(0.06,0.05,0.06), skin); s.cap(hd + Vector3(0,0.0,-0.1), hd + Vector3(0,-0.03,-0.122), 0.012, 0.016, skin)
		s.k = 0.004
		if eyes:
			for x in [-1.0,1.0]:
				s.ell(hd + Vector3(x*0.036,0.008,-0.09), Vector3(0.017,0.011,0.012), dark)
	match o.head:
		"hood", "mask":
			face.call(true)
			if o.head == "mask": s.ell(hd + Vector3(0,-0.045,-0.035), Vector3(0.082,0.06,0.09), B)
			s.k = 0.02; s.ell(hd + Vector3(0,0.02,0.025), Vector3(0.125,0.145,0.13), A); s.cap(hd + Vector3(0,0.09,0.06), hd + Vector3(0,0.07,0.17), 0.07, 0.02, A); s.ell(hd + Vector3(0,-0.12,0.02), Vector3(0.15,0.07,0.135), A)
			s.op = 1; s.k = 0.012; s.ell(hd + Vector3(0,-0.005,-0.115), Vector3(0.075,0.105,0.1), A); s.op = 0; s.k = 0.004; face.call(true)
			if o.head == "mask": s.ell(hd + Vector3(0,-0.05,-0.035), Vector3(0.08,0.055,0.088), B)
		"hat":
			face.call(true); s.k = 0.01; s.cyl(hd + Vector3(0,0.07,0), 0.25, 0.012, 0.008, A, Vector3(4,0,3)); s.cyl(hd + Vector3(0,0.14,0), 0.105, 0.075, 0.03, A, Vector3(4,0,3), 0.085); s.tor(hd + Vector3(0,0.085,0), 0.103, 0.014, T, Vector3(4,0,3)); s.ell(hd + Vector3(0,-0.1,0), Vector3(0.125,0.06,0.12), B); s.ell(hd + Vector3(0,-0.055,-0.04), Vector3(0.08,0.04,0.08), B)
		"greathelm":
			s.cyl(hd, 0.118, 0.14, 0.03, M, Vector3.ZERO, 0.108); s.k = 0.004; s.box(hd + Vector3(0,0.02,-0.114), Vector3(0.085,0.011,0.012), 0.004, dark); s.box(hd + Vector3(0,-0.02,-0.118), Vector3(0.012,0.12,0.012), 0.005, T); s.box(hd + Vector3(0,0.045,-0.112), Vector3(0.09,0.01,0.012), 0.004, T)
			for i in 6:
				s.ell(hd + Vector3(0.04 if i%2 else 0.06,-0.04-0.02*i,-0.112), Vector3(0.006,0.006,0.01), dark)
			for i in 7:
				s.box(hd + Vector3(0,0.17+0.02*sin(i*0.6),0.1-0.035*i), Vector3(0.014,0.05,0.024), 0.008, B, Vector3(i*10-30,0,0))
		"wild":
			face.call(true); s.k = 0.012
			for i in 18:
				var a := i*0.35-3.1
				s.cap(hd + Vector3(sin(a)*0.06,0.08,cos(a)*0.05+0.02), hd + Vector3(sin(a)*0.12,-0.08-0.05*(i%3),absf(cos(a))*0.11+0.03), 0.045, 0.012, B)
			for i in 7:
				s.cap(hd + Vector3(-0.05+0.017*i,-0.06,-0.08), hd + Vector3(-0.04+0.013*i,-0.18-0.02*(i%2),-0.1), 0.026, 0.008, B)
			s.tor(hd + Vector3(0,0.05,0), 0.1, 0.013, M, Vector3(6,0,0))
			for x in [-1.0,1.0]:
				s.box(hd + Vector3(x*0.045,-0.01,-0.098), Vector3(0.008,0.045,0.006), 0.004, T, Vector3(0,0,x*8))
		"kasa":
			face.call(true)
			s.k = 0.006
			s.cyl(hd + Vector3(0,0.1,0), 0.27, 0.075, 0.008, mt(c("b89a5c"),0.0,0.9,0.0,0.0,11), Vector3(5,0,0), 0.02)
			for i in 3:
				s.tor(hd + Vector3(0,0.045+0.05*i,0.004*i), 0.245-0.09*i, 0.008, B, Vector3(5,0,0))
			s.ell(hd + Vector3(0,-0.055,-0.03), Vector3(0.082,0.05,0.085), A)
			s.cap(hd + Vector3(0,0.02,0.09), hd + Vector3(0,-0.17,0.14), 0.035, 0.01, dark)
		"wizard":
			face.call(true)
			s.k = 0.02
			s.cyl(hd + Vector3(0,0.065,0.0), 0.225, 0.012, 0.008, A, Vector3(5,0,-4))
			s.cap(hd + Vector3(0,0.07,0.01), hd + Vector3(0.01,0.23,0.05), 0.105, 0.06, A)
			s.cap(hd + Vector3(0.01,0.23,0.05), hd + Vector3(0.05,0.33,0.14), 0.058, 0.016, A)
			s.tor(hd + Vector3(0,0.09,0), 0.108, 0.014, T, Vector3(5,0,-4))
			s.k = 0.01
			for i in 7:
				s.cap(hd + Vector3(-0.045+0.015*i,-0.06,-0.08), hd + Vector3(-0.02+0.007*i,-0.26+0.02*absf(i-3),-0.12), 0.026, 0.008, mt(c("c8c4bc"),0.0,0.9,0.0,0.0,10))
		"barbute":
			s.ell(hd + Vector3(0,0.01,0), Vector3(0.115,0.14,0.125), M)
			s.cyl(hd + Vector3(0,-0.07,0), 0.112, 0.07, 0.02, M)
			s.k = 0.004
			s.box(hd + Vector3(0,0.005,-0.118), Vector3(0.068,0.014,0.02), 0.004, dark)
			s.box(hd + Vector3(0,-0.07,-0.118), Vector3(0.011,0.07,0.02), 0.004, dark)
			s.box(hd + Vector3(0,0.12,-0.02), Vector3(0.012,0.04,0.12), 0.01, T)
			s.k = 0.02
			for i in 8:
				s.cap(hd + Vector3(0,0.14,-0.05+0.02*i), hd + Vector3(0,0.2-0.022*i,0.03+0.035*i), 0.03, 0.014, A)
		"skullcrown":
			s.ell(hd + Vector3(0,0.02,0.02), Vector3(0.125,0.14,0.13), A); s.k = 0.01; s.ell(hd + Vector3(0,0.045,-0.05), Vector3(0.095,0.09,0.1), M); s.box(hd + Vector3(0,-0.035,-0.1), Vector3(0.045,0.04,0.035), 0.02, M); s.k = 0.003
			for x in [-1.0,1.0]:
				s.ell(hd + Vector3(x*0.038,0.03,-0.135), Vector3(0.023,0.023,0.02), dark); s.ell(hd + Vector3(x*0.038,0.03,-0.142), Vector3(0.011,0.011,0.012), glow); s.k = 0.01
				s.cap(hd + Vector3(x*0.07,0.1,-0.02), hd + Vector3(x*0.19,0.2,0.02), 0.024, 0.017, M); s.cap(hd + Vector3(x*0.19,0.2,0.02), hd + Vector3(x*0.17,0.35,0.0), 0.017, 0.006, M); s.cap(hd + Vector3(x*0.17,0.18,0.02), hd + Vector3(x*0.28,0.25,-0.03), 0.014, 0.005, M)
			for i in 5:
				s.box(hd + Vector3(-0.03+0.015*i,-0.075,-0.128), Vector3(0.005,0.013,0.006), 0.003, M)
		"sack":
			s.ell(hd, Vector3(0.105,0.13,0.11), A)
			s.ell(hd + Vector3(0.02,0.1,0.03), Vector3(0.06,0.06,0.06), A)
			s.tor(hd + Vector3(0,-0.105,0), 0.075, 0.016, D)
			s.k = 0.004
			for x in [-1.0,1.0]:
				s.ell(hd + Vector3(x*0.042,0.015,-0.1), Vector3(0.02,0.016,0.014), dark)
		"thorn":
			s.ell(hd, Vector3(0.085,0.13,0.095), B)
			s.k = 0.01
			for i in 11:
				var a := i*0.571
				s.cap(hd + Vector3(sin(a)*0.05,0.08,cos(a)*0.05), hd + Vector3(sin(a)*0.15,0.2+0.06*(i%3),cos(a)*0.13+0.05), 0.022, 0.004, A if i%2 else B)
			for x in [-1.0,1.0]:
				s.ell(hd + Vector3(x*0.035,0.01,-0.09), Vector3(0.016,0.01,0.012), glow)
		"brute":
			s.ell(hd + Vector3(0,-0.02,-0.03), Vector3(0.12,0.11,0.12), skin); s.box(hd + Vector3(0,-0.08,-0.09), Vector3(0.08,0.035,0.06), 0.025, skin); s.box(hd + Vector3(0,0.03,-0.12), Vector3(0.09,0.02,0.03), 0.015, skin); s.k = 0.006
			for x in [-1.0,1.0]:
				s.cap(hd + Vector3(x*0.05,-0.07,-0.14), hd + Vector3(x*0.065,0.02,-0.17), 0.017, 0.005, mt(c("d8caa0"),0.0,0.6))
				s.ell(hd + Vector3(x*0.045,0.0,-0.142), Vector3(0.014,0.01,0.01), glow)
				s.cap(hd + Vector3(x*0.09,0.05,0), hd + Vector3(x*0.2,0.13,0.05), 0.03, 0.008, B)
			for i in 8:
				s.cap(hd + Vector3(sin(i*0.8)*0.07,0.06,cos(i*0.8)*0.07), hd + Vector3(sin(i*0.8)*0.11,0.13,cos(i*0.8)*0.11+0.04), 0.03, 0.008, A)
		"kettle": face.call(true); s.k = 0.006; s.ell(hd + Vector3(0,0.07,0), Vector3(0.118,0.09,0.122), M); s.cyl(hd + Vector3(0,0.05,0), 0.185, 0.01, 0.007, M, Vector3(3,0,0)); s.ell(hd + Vector3(0,-0.07,0.01), Vector3(0.115,0.075,0.11), D); s.ell(hd + Vector3(0,-0.02,-0.05), Vector3(0.07,0.07,0.07), skin)
		"spangen": face.call(true); s.k = 0.006; s.cap(hd + Vector3(0,0.05,0), hd + Vector3(0,0.16,0), 0.113, 0.03, M); s.tor(hd + Vector3(0,0.045,0), 0.108, 0.014, T); s.box(hd + Vector3(0,-0.0,-0.116), Vector3(0.013,0.05,0.01), 0.005, M); s.ell(hd + Vector3(0,-0.09,0.02), Vector3(0.12,0.07,0.11), D)
		"pyro":
			s.ell(hd + Vector3(0,0.02,0.02), Vector3(0.12,0.15,0.13), A)
			s.cap(hd + Vector3(0,0.1,0.02), hd + Vector3(0,0.3,0.08), 0.08, 0.015, A)
			s.k = 0.006
			s.ell(hd + Vector3(0,-0.005,-0.06), Vector3(0.078,0.1,0.07), M)
			for x in [-1.0,1.0]:
				s.box(hd + Vector3(x*0.035,0.015,-0.125), Vector3(0.02,0.007,0.012), 0.004, glow, Vector3(0,0,x*14))
		"exec":
			s.ell(hd + Vector3(0,0.01,0), Vector3(0.115,0.135,0.12), A)
			s.cap(hd + Vector3(0,0.08,0), hd + Vector3(0,0.24,0.03), 0.08, 0.02, A)
			s.ell(hd + Vector3(0,-0.11,0), Vector3(0.14,0.06,0.13), A)
			s.k = 0.004
			for x in [-1.0,1.0]:
				s.ell(hd + Vector3(x*0.04,0.015,-0.11), Vector3(0.021,0.012,0.014), dark)
				s.ell(hd + Vector3(x*0.04,0.015,-0.118), Vector3(0.008,0.006,0.01), mt(c("ff4020"),0.0,0.5,0.0,1.0))
		"skull", "ghoul":
			var m: Array = bone if o.head == "skull" else skin
			s.ell(hd + Vector3(0,0.03,0.005), Vector3(0.09,0.095,0.108), m)
			s.box(hd + Vector3(0,-0.055,-0.05), Vector3(0.045,0.04,0.045), 0.02, m)
			s.op = 1
			s.k = 0.006
			for x in [-1.0,1.0]:
				s.ell(hd + Vector3(x*0.037,0.005,-0.1), Vector3(0.024,0.022,0.035), dark)
			s.ell(hd + Vector3(0,-0.03,-0.105), Vector3(0.011,0.018,0.02), dark); s.op = 0; s.k = 0.004
			var eye := mt(c("70e0ff") if o.head == "skull" else c("ffd070"), 0.0, 0.5, 0.0, 1.0)
			for x in [-1.0,1.0]:
				s.ell(hd + Vector3(x*0.037,0.005,-0.082), Vector3(0.011,0.011,0.01), eye)
			for i in 6:
				s.box(hd + Vector3(-0.032+0.013*i,-0.085,-0.094), Vector3(0.0045,0.016,0.006), 0.003, mt(c("e0d4b0"),0.0,0.6))
			if o.head == "ghoul":
				s.k = 0.02
				s.box(hd + Vector3(0,-0.115,-0.06), Vector3(0.05,0.02,0.05), 0.015, m, Vector3(-18,0,0))
				for x in [-1.0,1.0]:
					s.cap(hd + Vector3(x*0.08,0.01,0.01), hd + Vector3(x*0.14,0.06,0.05), 0.02, 0.005, m)
			else: s.k = 0.006; s.ell(hd + Vector3(0,0.075,0.015), Vector3(0.1,0.075,0.115), M)
		"plague":
			s.ell(hd + Vector3(0,0.01,0.02), Vector3(0.12,0.145,0.125), A)
			s.k = 0.01
			s.ell(hd + Vector3(0,0,-0.04), Vector3(0.08,0.095,0.08), skin)
			s.cap(hd + Vector3(0,-0.005,-0.09), hd + Vector3(0,-0.07,-0.27), 0.05, 0.01, skin)
			s.k = 0.004
			for x in [-1.0,1.0]:
				s.tor(hd + Vector3(x*0.042,0.03,-0.105), 0.024, 0.008, T, Vector3(90,x*-12,0))
				s.ell(hd + Vector3(x*0.042,0.03,-0.104), Vector3(0.02,0.02,0.012), mt(c("90ff70"),0.0,0.2,0.0,0.7))
			s.cyl(hd + Vector3(0,0.12,0), 0.21, 0.01, 0.007, A, Vector3(3,0,0)); s.cyl(hd + Vector3(0,0.18,0), 0.1, 0.065, 0.02, A)
		"wraith":
			s.ell(hd + Vector3(0,0.02,0.02), Vector3(0.12,0.15,0.13), A)
			s.cap(hd + Vector3(0,0.08,0.05), hd + Vector3(0,0.02,0.25), 0.09, 0.015, A)
			s.op = 1
			s.k = 0.012
			s.ell(hd + Vector3(0,-0.01,-0.12), Vector3(0.075,0.11,0.1), A)
			s.op = 0
			s.k = 0.004
			s.ell(hd + Vector3(0,0,-0.02), Vector3(0.072,0.1,0.07), dark)
			for x in [-1.0,1.0]:
				s.ell(hd + Vector3(x*0.032,0.02,-0.085), Vector3(0.014,0.02,0.012), glow)
		"goblin":
			s.ell(hd, Vector3(0.125,0.11,0.115), skin); s.k = 0.012; s.cap(hd + Vector3(0,0.0,-0.1), hd + Vector3(0,-0.035,-0.2), 0.028, 0.017, skin); s.box(hd + Vector3(0,-0.065,-0.06), Vector3(0.075,0.025,0.055), 0.02, skin)
			for x in [-1.0,1.0]:
				s.cap(hd + Vector3(x*0.1,0.02,0), hd + Vector3(x*0.3,0.09,0.06), 0.045, 0.008, skin)
				s.k = 0.004
				s.ell(hd + Vector3(x*0.05,0.03,-0.095), Vector3(0.026,0.026,0.02), mt(c("ffe060"),0.0,0.3,0.0,0.8))
				s.ell(hd + Vector3(x*0.05,0.03,-0.115), Vector3(0.008,0.014,0.006), dark)
			s.k = 0.012
			s.ell(hd + Vector3(0,0.075,0.02), Vector3(0.1,0.06,0.1), B); s.cap(hd + Vector3(0,0.1,0.03), hd + Vector3(0.05,0.2,0.12), 0.05, 0.015, B)
		"antler":
			s.ell(hd + Vector3(0,0.01,0), Vector3(0.12,0.145,0.13), M); s.cyl(hd + Vector3(0,-0.08,0), 0.115, 0.07, 0.02, M); s.k = 0.004; s.box(hd + Vector3(0,0.01,-0.122), Vector3(0.075,0.012,0.02), 0.004, mt(c("ffc040"),0.0,0.5,0.0,1.0)); s.k = 0.014
			for x in [-1.0,1.0]:
				var p0 := hd + Vector3(x*0.08,0.1,0); var p1 := hd + Vector3(x*0.25,0.24,0.03); var p2 := hd + Vector3(x*0.36,0.44,-0.02); s.cap(p0, p1, 0.035, 0.026, B); s.cap(p1, p2, 0.026, 0.01, B); s.cap(p1, hd + Vector3(x*0.2,0.44,-0.03), 0.02, 0.007, B); s.cap(p1.lerp(p2,0.5), hd + Vector3(x*0.46,0.36,0.06), 0.018, 0.006, B); s.cap(p1, hd + Vector3(x*0.4,0.2,-0.08), 0.02, 0.006, B)
			for i in 9:
				s.ell(hd + Vector3(sin(i*0.7)*0.1,0.1+0.01*(i%2),cos(i*0.7)*0.1), Vector3(0.035,0.022,0.035), A)
		"crown":
			face.call(false)
			s.k = 0.004
			for x in [-1.0,1.0]:
				s.ell(hd + Vector3(x*0.036,0.008,-0.092), Vector3(0.016,0.009,0.01), mt(c("ffb030"),0.0,0.5,0.0,1.0))
			s.k = 0.012
			for i in 14:
				var a := i*0.33-2.15
				s.cap(hd + Vector3(sin(a)*0.05,0.07,cos(a)*0.05+0.02), hd + Vector3(sin(a)*0.13,-0.22-0.04*(i%3),absf(cos(a))*0.13+0.04), 0.045, 0.012, mt(c("8a2a14"),0.0,0.8,0.0,0.0,10))
			s.k = 0.006
			s.tor(hd + Vector3(0,0.065,0), 0.102, 0.018, T, Vector3(6,0,0))
			for i in 11:
				var a := i*0.571
				s.cap(hd + Vector3(sin(a)*0.1,0.07,cos(a)*0.1), hd + Vector3(sin(a)*0.15,0.2+0.08*(i%2),cos(a)*0.15), 0.014, 0.004, T)
			for x in [-1.0,1.0]:
				for i in 4:
					s.cap(hd + Vector3(x*0.1,0.05,0.02), hd + Vector3(x*(0.27-0.03*i),0.04+0.075*i,0.1), 0.02, 0.006, T)
		"surgeon":
			s.ell(hd, Vector3(0.1,0.125,0.11), skin); s.ell(hd + Vector3(0,-0.05,-0.035), Vector3(0.09,0.065,0.09), A); s.k = 0.01; s.cyl(hd + Vector3(0,0.15,0.01), 0.1, 0.1, 0.02, A, Vector3(-6,0,0), 0.12); s.box(hd + Vector3(0,0.17,-0.115), Vector3(0.012,0.055,0.012), 0.005, B); s.box(hd + Vector3(0,0.18,-0.115), Vector3(0.04,0.012,0.012), 0.005, B); s.k = 0.004
			for q in [Vector3(-0.045,0.025,-0.1),Vector3(0.045,0.025,-0.1),Vector3(0.02,0.07,-0.1),Vector3(-0.06,0.075,-0.085)]:
				s.cyl(hd + q, 0.027, 0.02, 0.006, M, Vector3(90,0,0))
				s.ell(hd + q + Vector3(0,0,-0.02), Vector3(0.019,0.019,0.009), glow)
		"turban":
			face.call(true)
			s.k = 0.012
			for i in 4:
				s.tor(hd + Vector3(0,0.06+0.032*i,0), 0.095-0.017*i, 0.042, A if i%2 else B, Vector3(8-6*i,0,10-8*i))
			s.ell(hd + Vector3(0,0.09,-0.13), Vector3(0.024,0.03,0.014), T)
			for i in 7:
				s.cap(hd + Vector3(-0.05+0.017*i,-0.06,-0.08), hd + Vector3(-0.03+0.01*i,-0.17,-0.11), 0.026, 0.01, dark)
		"veil":
			s.ell(hd + Vector3(0,0.02,0.02), Vector3(0.12,0.15,0.13), A)
			s.ell(hd + Vector3(0,-0.12,0.01), Vector3(0.16,0.09,0.14), A)
			s.op = 1
			s.k = 0.01
			s.ell(hd + Vector3(0,-0.005,-0.12), Vector3(0.075,0.105,0.1), A)
			s.op = 0
			s.k = 0.004
			s.ell(hd + Vector3(0,0,-0.02), Vector3(0.075,0.1,0.075), B)
			for x in [-1.0,1.0]:
				s.ell(hd + Vector3(x*0.032,0.02,-0.09), Vector3(0.018,0.008,0.01), glow)
			s.tor(hd + Vector3(0,0.1,0.13), 0.2, 0.01, T, Vector3(80,0,0))
			for i in 12:
				var a := i*0.5236
				s.cap(hd + Vector3(sin(a)*0.2,0.1+cos(a)*0.197,0.13-cos(a)*0.03), hd + Vector3(sin(a)*0.26,0.1+cos(a)*0.256,0.13-cos(a)*0.04), 0.008, 0.003, T)
static func _uarm(s: SdfSculpt, o: Dictionary, w: float, skin: Array, A: Array, B: Array, M: Array, T: Array, D: Array, bone: Array) -> void:
	var th := 0.058 * lerpf(1.0, w, 0.9); var L := 0.28
	match o.arms:
		"bone": s.cap(Vector3.ZERO, Vector3(0,-L,0), 0.028, 0.024, bone); s.ell(Vector3.ZERO, Vector3(0.04,0.04,0.04), bone)
		"bark":
			for i in 5:
				s.cap(Vector3(sin(i*1.25)*th*0.5,0.02,cos(i*1.25)*th*0.5), Vector3(sin(i*1.25+0.8)*th*0.5,-L,cos(i*1.25+0.8)*th*0.5), th*0.55, th*0.5, B if i%3 else A)
		"bare": s.cap(Vector3.ZERO, Vector3(0,-L,0), th, th*0.78, skin); s.ell(Vector3(0,-0.11,-0.012), Vector3(th*1.02,0.09,th*1.05), skin)
		"robe": s.cap(Vector3(0,0.02,0), Vector3(0,-L,0), th*1.05, th*1.35, A)
		"cloth": s.cap(Vector3.ZERO, Vector3(0,-L,0), th*1.1, th*0.95, A)
		_: s.cap(Vector3.ZERO, Vector3(0,-L,0), th, th*0.85, B if o.arms != "plate" else re(M, 5))
	var pz: float = o.pauld
	if pz > 0.0:
		var P: Array = M if o.arms == "plate" or o.arms == "bone" else (A if o.arms == "samurai" or o.arms == "bark" or o.arms == "leather" else B); s.k = 0.006
		if o.arms == "samurai":
			for r in 4:
				s.box(Vector3(0.05+0.012*r,0.03-0.05*r,0), Vector3(0.018,0.034,0.1), 0.01, A, Vector3(0,0,14))
				s.box(Vector3(0.066+0.012*r,0.008-0.05*r,0), Vector3(0.008,0.006,0.1), 0.004, T, Vector3(0,0,14))
		else:
			for r in 3:
				s.ell(Vector3(0.02*pz,0.045-0.05*r*pz,0), Vector3((0.105-0.012*r)*pz,0.06*pz,(0.11-0.01*r)*pz), P, Vector3(0,0,-14))
			if pz >= 1.0: s.tor(Vector3(0.02*pz,0.015,0), 0.1*pz, 0.012, T, Vector3(0,0,-14))
			if pz >= 1.45:
				for i in 3:
					s.cap(Vector3(0.05*pz,0.08*pz,-0.05+0.05*i), Vector3(0.12*pz,0.2*pz,-0.07+0.07*i), 0.025, 0.004, T if o.arms != "bark" else B)
## cut a — только предплечье/голень, b — только кисть/стопа (отдельный сустав)
static func _cut(s: SdfSculpt) -> bool:
	if s.get_meta("cut", "") == "a": return true
	if s.get_meta("cut", "") == "b": s.prims.clear(); s.extra.clear(); s.lo = Vector3.INF; s.hi = -Vector3.INF
	return false
static func _farm(s: SdfSculpt, o: Dictionary, w: float, skin: Array, A: Array, B: Array, M: Array, T: Array, D: Array, bone: Array) -> void:
	var th := 0.046 * lerpf(1.0, w, 0.9); var L := 0.25; var hs := 1.0 + (w - 1.0) * 0.8; var hand: Array = skin
	match o.arms:
		"bone": s.k = 0.004; s.cap(Vector3(0.014,0,0), Vector3(0.012,-L,0), 0.017, 0.014, bone); s.cap(Vector3(-0.014,0,0), Vector3(-0.012,-L,0), 0.017, 0.014, bone); hand = bone
		"bark":
			hand = B
			for i in 5:
				s.cap(Vector3(sin(i*1.25)*th*0.5,0.02,cos(i*1.25)*th*0.5), Vector3(sin(i*1.25+0.9)*th*0.8,-L,cos(i*1.25+0.9)*th*0.8), th*0.55, th*0.62, B if i%3 else A)
		"bare": s.cap(Vector3.ZERO, Vector3(0,-L,0), th*1.05, th*0.7, skin); s.ell(Vector3(0,-0.07,0), Vector3(th*1.15,0.08,th*1.1), skin); s.k = 0.006; s.cyl(Vector3(0,-0.17,0), th*1.02, 0.05, 0.01, D)
		"robe": s.cap(Vector3.ZERO, Vector3(0,-L*0.85,0), th*1.3, th*1.9, A); s.k = 0.006; s.tor(Vector3(0,-L*0.92,0), th*1.75, 0.012, T)
		"plate": hand = M; s.cap(Vector3.ZERO, Vector3(0,-L,0), th*1.15, th*0.95, M); s.k = 0.006; s.ell(Vector3(0,0.0,0.02), Vector3(th*1.3,0.05,th*1.4), M); s.cyl(Vector3(0,-0.17,0), th*1.1, 0.05, 0.01, M, Vector3.ZERO, th*0.95); s.tor(Vector3(0,-0.12,0), th*1.12, 0.007, T)
		"samurai":
			hand = B
			s.cap(Vector3.ZERO, Vector3(0,-L,0), th*1.1, th*0.85, B)
			s.k = 0.005
			for i in 4:
				s.box(Vector3(0.03,-0.06-0.045*i,-0.02), Vector3(0.022,0.018,0.035), 0.008, A)
		_: s.cap(Vector3.ZERO, Vector3(0,-L,0), th*1.05, th*0.8, A if o.arms == "cloth" else B); s.k = 0.006; s.cyl(Vector3(0,-0.15,0), th*1.12, 0.07, 0.012, D); hand = D
	if _cut(s): return
	s.k = 0.01; s.ell(Vector3(0,-L-0.005,0), Vector3(0.024,0.03,0.028)*hs, hand); s.box(Vector3(0,-L-0.045,0), Vector3(0.026,0.042,0.038)*hs, 0.018, hand)
	for i in 4:
		s.cap(Vector3(0.012,-L-0.075*hs,-0.03*hs+0.02*i*hs), Vector3(-0.022,-L-0.085*hs,-0.03*hs+0.02*i*hs), 0.0125*hs, 0.011*hs, hand)
	s.cap(Vector3(-0.01,-L-0.03,-0.036*hs), Vector3(-0.03,-L-0.065*hs,-0.045*hs), 0.0135*hs, 0.011*hs, hand)
static func _thigh(s: SdfSculpt, o: Dictionary, w: float, skin: Array, A: Array, B: Array, M: Array, T: Array, D: Array, bone: Array) -> void:
	var th := 0.078 * lerpf(1.0, w, 0.8); var L := 0.43
	match o.legs:
		"bone": s.cap(Vector3.ZERO, Vector3(0,-L,0), 0.032, 0.028, bone); s.ell(Vector3(0,-L,0), Vector3(0.042,0.042,0.042), bone)
		"bark":
			for i in 5:
				s.cap(Vector3(sin(i*1.25)*th*0.5,0.02,cos(i*1.25)*th*0.5), Vector3(sin(i*1.25+0.8)*th*0.45,-L,cos(i*1.25+0.8)*th*0.45), th*0.6, th*0.5, B if i%3 else A)
		"bare": s.cap(Vector3.ZERO, Vector3(0,-L,0), th, th*0.7, skin)
		"plate": s.cap(Vector3.ZERO, Vector3(0,-L,0), th, th*0.78, re(M, 5)); s.k = 0.006; s.ell(Vector3(0,-0.2,-0.02), Vector3(th*1.12,0.17,th*1.1), M); s.ell(Vector3(0,-L,-0.02), Vector3(th*0.95,0.06,th*1.05), M); s.tor(Vector3(0,-0.33,0), th*0.86, 0.01, T)
		"samurai":
			s.cap(Vector3.ZERO, Vector3(0,-L,0), th*1.25, th*1.3, B)
			s.k = 0.006
			for i in 3:
				s.box(Vector3(0,-0.08-0.075*i,-th*1.25), Vector3(0.06,0.032,0.014), 0.008, A)
		_: s.cap(Vector3.ZERO, Vector3(0,-L,0), th*1.02, th*0.82, B); s.k = 0.006; if o.legs == "leather": s.box(Vector3(0.0,-0.16,0), Vector3(th*1.05,0.018,th*1.05), 0.012, D)
static func _shin(s: SdfSculpt, o: Dictionary, w: float, skin: Array, A: Array, B: Array, M: Array, T: Array, D: Array, bone: Array) -> void:
	var th := 0.058 * lerpf(1.0, w, 0.8); var L := 0.42; var foot: Array = D
	match o.legs:
		"bone": s.k = 0.004; s.cap(Vector3.ZERO, Vector3(0,-L,0), 0.026, 0.02, bone); foot = bone
		"bark":
			foot = B
			for i in 5:
				s.cap(Vector3(sin(i*1.25)*th*0.5,0.02,cos(i*1.25)*th*0.5), Vector3(sin(i*1.25+0.8)*th*0.9,-L,cos(i*1.25+0.8)*th*0.9), th*0.6, th*0.6, B if i%3 else A)
		"bare": foot = skin; s.cap(Vector3.ZERO, Vector3(0,-L,0), th, th*0.6, skin); s.ell(Vector3(0,-0.12,0.02), Vector3(th*1.05,0.12,th*1.15), skin)
		"plate": foot = M; s.cap(Vector3.ZERO, Vector3(0,-L,0), th*1.15, th*0.85, M); s.k = 0.006; s.box(Vector3(0,-0.2,-th*1.05), Vector3(0.012,0.17,0.016), 0.008, T)
		"fur":
			s.cap(Vector3.ZERO, Vector3(0,-L,0), th*1.1, th*0.9, D)
			for i in 9:
				s.cap(Vector3(sin(i*0.7)*th,-0.09,cos(i*0.7)*th), Vector3(sin(i*0.7)*th*1.7,-0.2-0.02*(i%2),cos(i*0.7)*th*1.7), 0.03, 0.008, A)
		"samurai": s.cap(Vector3.ZERO, Vector3(0,-L,0), th*1.25, th*0.85, B); s.k = 0.006; s.box(Vector3(0,-0.2,-th*0.95), Vector3(0.045,0.14,0.018), 0.012, A)
		_: s.cap(Vector3.ZERO, Vector3(0,-L,0), th*1.08, th*0.85, D); s.k = 0.006; s.tor(Vector3(0,-0.08,0), th*1.1, 0.018, A)
	if _cut(s): return
	s.k = 0.02; s.ell(Vector3(0,-L-0.03,-0.055), Vector3(0.05*lerpf(1.0,w,0.6),0.045,0.115*lerpf(1.0,w,0.5)), foot); s.ell(Vector3(0,-L-0.03,0.035), Vector3(0.043*lerpf(1.0,w,0.6),0.045,0.05), foot); s.ell(Vector3(0,-L,0.005), Vector3(0.042*lerpf(1.0,w,0.6),0.045,0.045), foot)
static func jobs() -> Array:
	var r := []
	for n in outfits():
		for p in PARTS:
			var v := 0.0125 if p == "head" else 0.0145
			r.append(["ch_%s_%s" % [n, p], part.bind(n, p), v * (1.15 if outfits()[n].bulk > 1.4 and p != "head" else 1.0)])
	# волк
	r.append(["wolf_body", wolf.bind("body"), 0.02]); r.append(["wolf_head", wolf.bind("head"), 0.013]); r.append(["wolf_leg", wolf.bind("leg"), 0.013]); r.append(["wolf_shin", wolf.bind("shin"), 0.012]); r.append(["wolf_tail", wolf.bind("tail"), 0.015])
	return r
static func wolf(p: String) -> SdfSculpt:
	var s := SdfSculpt.new(0.012, 16.0, 5); s.k = 0.05; s.ids = true
	var F := mt(c("4a4640"), 0.0, 0.95, 0.0, 0.0, 10); var G := mt(c("6a5e4c"), 0.0, 0.95, 0.0, 0.0, 10); var K := mt(c("201c1a"), 0.0, 0.7); var E := mt(c("ffb040"), 0.0, 0.5, 0.0, 1.0)
	match p:
		"body":
			s.ell(Vector3(0,0,-0.28), Vector3(0.17,0.21,0.26), F); s.ell(Vector3(0,-0.01,0.2), Vector3(0.13,0.155,0.27), F); s.k = 0.02
			for i in 16:
				s.cap(Vector3(sin(i*2.1)*0.05,0.13,-0.45+i*0.055), Vector3(sin(i*2.1)*0.08,0.25-0.008*i,-0.34+i*0.06), 0.05, 0.008, G if i%2 else F)
			for i in 12:
				var a := i*0.52
				s.cap(Vector3(sin(a)*0.1,cos(a)*0.12,-0.42), Vector3(sin(a)*0.2,cos(a)*0.22,-0.28), 0.06, 0.01, G if i%2 else F)
		"head":
			s.ell(Vector3(0,0,-0.06), Vector3(0.095,0.09,0.13), F); s.cap(Vector3(0,-0.02,-0.14), Vector3(0,-0.045,-0.31), 0.055, 0.032, G); s.cap(Vector3(0,-0.075,-0.12), Vector3(0,-0.1,-0.27), 0.03, 0.02, F); s.ell(Vector3(0,-0.035,-0.335), Vector3(0.022,0.018,0.02), K); s.k = 0.006
			for x in [-1.0,1.0]:
				s.cap(Vector3(x*0.055,0.06,-0.02), Vector3(x*0.085,0.2,0.02), 0.035, 0.005, F)
				s.ell(Vector3(x*0.05,0.025,-0.155), Vector3(0.015,0.011,0.013), E)
				s.cap(Vector3(x*0.022,-0.06,-0.29), Vector3(x*0.022,-0.1,-0.295), 0.008, 0.002, mt(c("e8dcc0")))
		"leg": s.cap(Vector3.ZERO, Vector3(0,-0.3,0.03), 0.08, 0.042, F)
		"shin": s.cap(Vector3.ZERO, Vector3(0,-0.3,-0.03), 0.042, 0.027, F); s.ell(Vector3(0,-0.31,-0.06), Vector3(0.04,0.03,0.065), K)
		"tail": s.cap(Vector3.ZERO, Vector3(0,-0.12,0.3), 0.05, 0.07, G); s.cap(Vector3(0,-0.12,0.3), Vector3(0,-0.16,0.5), 0.07, 0.01, F)
	return s

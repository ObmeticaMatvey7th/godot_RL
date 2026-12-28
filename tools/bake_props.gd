extends RefCounted
## Оружие, реквизит локаций, растительность
static func mt(c: Color, metal := 0.0, rough := 0.85, b := 0.0, em := 0.0, id := 0) -> Array: return [c, metal, rough, b, em, id]
static func c(h: String) -> Color: return Color.html(h)
static var ST := mt(c("b8bcc4"), 1.0, 0.24, 0.0, 0.0, 2)
static var IR := mt(c("5a5856"), 1.0, 0.45, 0.0, 0.0, 6)
static var GD := mt(c("c89a48"), 1.0, 0.3, 0.0, 0.0, 4)
static var LE := mt(c("3a2418"), 0.0, 0.8, 0.0, 0.0, 8)
static var WD := mt(c("6a4628"), 0.0, 0.75, 0.0, 0.0, 20)
static var EM := mt(Color(1,1,1), 0.0, 0.3, 0.0, 1.0)
static var W1 := mt(Color(1,1,1), 0.0, 0.9) # материал A
static var W2 := mt(Color(1,1,1), 0.0, 0.8, 1.0) # материал B
static var MB := mt(Color(0.7,0.7,0.72), 1.0, 0.45, 1.0)
static func jit(h: String, a: float, rng: RandomNumberGenerator) -> Array: var v := 1.0 + rng.randf_range(-a, a); return mt(Color(c(h).r * v, c(h).g * v, c(h).b * v))

static func weapon(n: String) -> SdfSculpt:
	var s := SdfSculpt.new(); s.k = 0.006; s.ids = true
	match n:
		"sword": s.blade([[0.1,-0.027,0.027],[0.72,-0.021,0.021],[0.86,-0.001,0.001]], 0.008, ST); s.cap(Vector3(0,-0.1,0), Vector3(0,0.08,0), 0.014, 0.014, LE); s.box(Vector3(0,0.09,0), Vector3(0.014,0.014,0.1), 0.008, GD); s.ell(Vector3(0,-0.12,0), Vector3(0.024,0.024,0.024), GD)
		"sword2": s.blade([[0.1,-0.03,0.03],[0.3,-0.022,0.022],[0.6,-0.032,0.032],[0.88,-0.001,0.001]], 0.009, ST); s.cap(Vector3(0,-0.1,0), Vector3(0,0.08,0), 0.014, 0.014, LE); s.cap(Vector3(0,0.09,-0.1), Vector3(0,0.07,0), 0.01, 0.016, GD); s.cap(Vector3(0,0.09,0.1), Vector3(0,0.07,0), 0.01, 0.016, GD); s.ell(Vector3(0,0.09,0), Vector3(0.022,0.028,0.028), EM)
		"great": s.blade([[0.26,-0.055,0.055],[0.32,-0.075,0.075],[1.25,-0.062,0.062],[1.5,-0.001,0.001]], 0.018, ST); s.blade([[0.3,-0.018,0.018],[1.15,-0.012,0.012]], 0.024, IR); s.cap(Vector3(0,-0.24,0), Vector3(0,0.22,0), 0.019, 0.019, LE); s.box(Vector3(0,0.24,0), Vector3(0.024,0.022,0.19), 0.012, GD); s.ell(Vector3(0,-0.27,0), Vector3(0.036,0.036,0.036), GD)
		"great2": s.blade([[0.22,-0.06,0.05],[0.4,-0.13,0.06],[0.75,-0.1,0.055],[1.1,-0.15,0.06],[1.42,-0.02,0.05],[1.48,0.03,0.045]], 0.022, IR); s.cap(Vector3(0,-0.26,0), Vector3(0,0.22,0), 0.021, 0.021, LE); s.tor(Vector3(0,-0.29,0), 0.035, 0.01, IR, Vector3(90,0,0)); s.ell(Vector3(0,0.24,0), Vector3(0.03,0.04,0.07), IR)
		"katana":
			s.blade([[0.06,-0.018,0.014],[0.3,-0.012,0.018],[0.6,0.004,0.032],[0.86,0.03,0.054],[0.95,0.055,0.058]], 0.006, ST)
			s.cap(Vector3(0,-0.2,-0.004), Vector3(0,0.04,0), 0.014, 0.014, LE)
			s.cyl(Vector3(0,0.05,0), 0.045, 0.006, 0.004, GD)
			for i in 5:
				s.ell(Vector3(0.011,-0.17+0.045*i,0), Vector3(0.007,0.012,0.009), GD)
		"dual": s.blade([[0.08,-0.024,0.024],[0.35,-0.034,0.02],[0.6,-0.05,0.004],[0.74,-0.075,-0.07]], 0.008, ST); s.cap(Vector3(0,-0.08,0), Vector3(0,0.06,0), 0.014, 0.014, LE); s.box(Vector3(0,0.07,0), Vector3(0.013,0.011,0.055), 0.007, IR); s.ell(Vector3(0,-0.1,0), Vector3(0.02,0.02,0.02), IR)
		"axe": s.cap(Vector3(0,-0.15,0), Vector3(0,0.5,0), 0.015, 0.017, WD); s.blade([[0.3,-0.19,-0.02],[0.4,-0.17,0.0],[0.5,-0.21,-0.02]], 0.014, ST); s.ell(Vector3(0,0.42,0), Vector3(0.024,0.05,0.035), IR)
		"dagger": s.blade([[0.04,-0.018,0.018],[0.2,-0.014,0.014],[0.33,-0.001,0.001]], 0.007, ST); s.cap(Vector3(0,-0.09,0), Vector3(0,0.03,0), 0.011, 0.012, LE); s.box(Vector3(0,0.035,0), Vector3(0.01,0.008,0.045), 0.005, GD); s.ell(Vector3(0,-0.1,0), Vector3(0.015,0.015,0.015), GD)
		"bow":
			var p := [Vector3(0,-0.72,0.12), Vector3(0,-0.55,-0.02), Vector3(0,-0.2,-0.06), Vector3(0,0.2,-0.06), Vector3(0,0.55,-0.02), Vector3(0,0.72,0.12)]
			for i in 5:
				s.cap(p[i], p[i+1], [0.009,0.015,0.02,0.02,0.015][i], [0.015,0.02,0.02,0.015,0.009][i], WD)
			s.cap(Vector3(0,-0.09,-0.06), Vector3(0,0.09,-0.06), 0.025, 0.025, LE); s.ell(Vector3(0,0.24,-0.06), Vector3(0.026,0.026,0.026), GD); s.ell(Vector3(0,-0.24,-0.06), Vector3(0.026,0.026,0.026), GD)
			s.blade([[-0.72,0.118,0.122],[0.72,0.118,0.122]], 0.002, mt(c("d8d0c0")))
		"crossbow":
			s.box(Vector3(0,0,-0.12), Vector3(0.024,0.032,0.34), 0.012, WD); s.box(Vector3(0,-0.05,0.17), Vector3(0.02,0.055,0.06), 0.014, WD); s.cap(Vector3(-0.32,0.03,-0.3), Vector3(0,0.03,-0.42), 0.012, 0.022, IR); s.cap(Vector3(0.32,0.03,-0.3), Vector3(0,0.03,-0.42), 0.012, 0.022, IR); s.box(Vector3(0,0.036,-0.1), Vector3(0.01,0.008,0.28), 0.004, ST); s.tor(Vector3(0,0,-0.5), 0.045, 0.009, IR, Vector3(90,0,0)); s.cap(Vector3(-0.31,0.03,-0.3), Vector3(0,0.035,-0.1), 0.006, 0.006, mt(c("d8d0c0"))); s.cap(Vector3(0.31,0.03,-0.3), Vector3(0,0.035,-0.1), 0.006, 0.006, mt(c("d8d0c0")))
		"arrow":
			s.cap(Vector3(0,0,0.35), Vector3(0,0,-0.3), 0.009, 0.009, WD)
			s.cap(Vector3(0,0,-0.3), Vector3(0,0,-0.42), 0.022, 0.002, ST)
			for a in 3:
				s.box(Vector3(sin(a*2.09)*0.022,cos(a*2.09)*0.022,0.28), Vector3(0.005,0.022,0.06), 0.004, mt(c("c8b090")), Vector3(0,0,-a*120))
		"staff":
			s.cap(Vector3(0,-0.75,0), Vector3(0,0.7,0), 0.017, 0.022, WD)
			for i in 5:
				var a := i*1.2566
				s.cap(Vector3(0,0.68,0), Vector3(sin(a)*0.09,0.82,cos(a)*0.09), 0.018, 0.013, GD)
				s.cap(Vector3(sin(a)*0.09,0.82,cos(a)*0.09), Vector3(sin(a)*0.035,0.97,cos(a)*0.035), 0.013, 0.004, GD)
		"staff_gem": s.ell(Vector3(0,0.84,0), Vector3(0.05,0.075,0.05), EM)
		"staff2":
			s.cap(Vector3(0,-0.75,0), Vector3(0.0,0.6,0), 0.016, 0.02, mt(c("2c2420"),0.0,0.85,0.0,0.0,20))
			s.tor(Vector3(0,0.78,0), 0.14, 0.018, GD, Vector3(90,0,0))
			s.ell(Vector3(0,0.78,0), Vector3(0.05,0.05,0.05), EM)
			for i in 8:
				var a := i*0.7854
				s.cap(Vector3(sin(a)*0.14,0.78+cos(a)*0.14,0), Vector3(sin(a)*0.22,0.78+cos(a)*0.22,0), 0.012, 0.002, GD)
		"skullstaff":
			s.cap(Vector3(0,-0.75,0), Vector3(0,0.66,0), 0.016, 0.022, mt(c("c8bc9c"),0.0,0.7,0.0,0.0,16))
			s.ell(Vector3(0,0.78,0), Vector3(0.075,0.085,0.09), mt(c("d8ccac"),0.0,0.7,0.0,0.0,16))
			s.box(Vector3(0,0.7,-0.05), Vector3(0.036,0.03,0.035), 0.014, mt(c("d8ccac"),0.0,0.7,0.0,0.0,16))
			for x in [-1.0,1.0]:
				s.ell(Vector3(x*0.032,0.79,-0.075), Vector3(0.018,0.018,0.014), EM)
				s.cap(Vector3(x*0.05,0.84,0), Vector3(x*0.17,0.98,0.02), 0.022, 0.005, mt(c("4a4034")))
		"mace":
			s.cap(Vector3(0,-0.14,0), Vector3(0,0.46,0), 0.015, 0.018, WD)
			s.ell(Vector3(0,0.55,0), Vector3(0.068,0.085,0.068), IR)
			for i in 7:
				var a := i*0.8976
				s.box(Vector3(sin(a)*0.075,0.55,cos(a)*0.075), Vector3(0.009,0.075,0.034), 0.006, ST, Vector3(0,rad_to_deg(a),0))
			s.cap(Vector3(0,0.62,0), Vector3(0,0.72,0), 0.024, 0.003, ST)
		"shield":
			s.k = 0.01
			s.ell(Vector3(0,0.02,0), Vector3(0.25,0.33,0.05), mt(c("1f4a6a"),0.0,0.6,0.0,0.0,20))
			s.op = 1
			s.box(Vector3(0,0,0.075), Vector3(0.4,0.5,0.06), 0.01, ST)
			s.op = 0
			s.k = 0.004
			for i in 24:
				var a := i*0.2618
				s.cap(Vector3(sin(a)*0.235,0.02+cos(a)*0.315,-0.004), Vector3(sin(a+0.27)*0.235,0.02+cos(a+0.27)*0.315,-0.004), 0.019, 0.019, ST)
			s.box(Vector3(0,0.02,-0.045), Vector3(0.018,0.28,0.012), 0.006, GD); s.box(Vector3(0,0.07,-0.045), Vector3(0.2,0.018,0.012), 0.006, GD); s.ell(Vector3(0,0.07,-0.05), Vector3(0.055,0.055,0.032), GD)
		"shield2": s.k = 0.006; s.cyl(Vector3.ZERO, 0.27, 0.018, 0.012, WD, Vector3(90,0,0)); s.tor(Vector3.ZERO, 0.265, 0.018, IR, Vector3(90,0,0)); s.ell(Vector3(0,0,-0.02), Vector3(0.075,0.075,0.05), IR)
		"spear": s.cap(Vector3(0,-0.9,0), Vector3(0,0.95,0), 0.015, 0.015, WD); s.blade([[0.95,-0.018,0.018],[1.05,-0.042,0.042],[1.32,-0.001,0.001]], 0.01, ST); s.cyl(Vector3(0,0.94,0), 0.022, 0.05, 0.008, IR)
		"pitch":
			s.cap(Vector3(0,-0.6,0), Vector3(0,0.75,0), 0.015, 0.015, WD)
			for x in [-1.0,0.0,1.0]:
				s.cap(Vector3(0,0.78,x*0.08), Vector3(0,1.05,x*0.09), 0.011, 0.003, IR)
			s.cap(Vector3(0,0.78,-0.08), Vector3(0,0.78,0.08), 0.012, 0.012, IR)
		"hammer":
			s.cap(Vector3(0,-0.5,0), Vector3(0,0.95,0), 0.026, 0.03, WD)
			s.k = 0.02
			s.namp = 0.02
			s.noise.frequency = 6.0
			s.box(Vector3(0,1.1,0), Vector3(0.15,0.17,0.3), 0.04, mt(c("6a665c")))
			s.namp = 0.006
			for z in [-1.0,1.0]:
				s.tor(Vector3(0,1.1,z*0.2), 0.19, 0.022, GD, Vector3(90,0,0))
			s.k = 0.006
			for i in 6:
				s.cap(Vector3(0.1,1.2,-0.2+0.08*i), Vector3(0.02,0.5-0.05*i,0.02), 0.014, 0.008, mt(c("4a5a24"),0.0,0.85,0.0,0.0,19))
		"saw":
			s.cap(Vector3(0,-0.45,0), Vector3(0,0.6,0), 0.02, 0.022, WD)
			s.box(Vector3(0,0.62,0), Vector3(0.024,0.06,0.05), 0.012, IR)
			var pr := [[0.6,-0.1,0.04]]
			for i in 9:
				pr.append([0.68+0.1*i, -0.15 if i%2 else -0.09, 0.05])
			pr.append([1.62,0.03,0.04])
			s.blade(pr, 0.012, ST)
		"execaxe": s.cap(Vector3(0,-0.4,0), Vector3(0,0.9,0), 0.022, 0.024, WD); s.blade([[0.55,-0.36,-0.02],[0.62,-0.33,0.0],[0.78,-0.27,0.02],[0.94,-0.33,0.0],[1.02,-0.38,-0.02]], 0.02, ST); s.blade([[0.7,0.0,0.03],[0.78,0.0,0.2],[0.86,0.0,0.03]], 0.018, IR); s.box(Vector3(0,0.78,0), Vector3(0.032,0.14,0.04), 0.014, IR)
		"bossspear":
			s.cap(Vector3(0,-1.2,0), Vector3(0,1.1,0), 0.024, 0.024, mt(c("2a1a14"),0.4,0.5,0.0,0.0,20))
			s.blade([[1.1,-0.04,0.04],[1.25,-0.1,0.1],[1.45,-0.05,0.05],[1.95,-0.001,0.001]], 0.018, mt(c("d8a860"),1.0,0.25,0.0,0.0,3))
			for i in 5:
				s.tor(Vector3(0,0.9-0.12*i,0), 0.034, 0.012, GD, Vector3(18,i*40,0))
			for x in [-1.0,1.0]:
				s.cap(Vector3(0,1.1,0), Vector3(0,1.3,x*0.17), 0.022, 0.004, GD)
		"lantern":
			s.k = 0.004
			s.cyl(Vector3(0,-0.1,0), 0.065, 0.012, 0.006, GD)
			s.cyl(Vector3(0,-0.28,0), 0.07, 0.016, 0.006, GD)
			s.cap(Vector3(0,-0.09,0), Vector3(0,-0.03,0), 0.045, 0.01, GD)
			s.tor(Vector3(0,0,0), 0.03, 0.006, GD, Vector3(90,0,0))
			for i in 4:
				s.cap(Vector3(sin(i*1.57)*0.058,-0.1,cos(i*1.57)*0.058), Vector3(sin(i*1.57)*0.058,-0.28,cos(i*1.57)*0.058), 0.007, 0.007, GD)
			s.ell(Vector3(0,-0.2,0), Vector3(0.035,0.05,0.035), EM)
		"sack":
			s.namp = 0.02
			s.noise.frequency = 5.0
			s.k = 0.05
			s.ell(Vector3(0,0.02,0), Vector3(0.21,0.24,0.2), mt(c("7a5a38"),0.0,0.85,0.0,0.0,11))
			s.cap(Vector3(0,0.2,0), Vector3(0.03,0.33,0), 0.09, 0.06, mt(c("7a5a38"),0.0,0.85,0.0,0.0,11))
			s.k = 0.005
			s.tor(Vector3(0,0.25,0), 0.07, 0.016, LE)
			for i in 5:
				s.cyl(Vector3(-0.05+0.03*i,0.33+0.01*(i%2),0.02*(i%3)-0.02), 0.03, 0.006, 0.003, GD, Vector3(i*25,0,i*31))
		"pack":
			s.namp = 0.012
			s.noise.frequency = 5.0
			s.k = 0.03
			s.box(Vector3(0,0.2,0), Vector3(0.28,0.33,0.17), 0.08, mt(c("6a4426"),0.0,0.85,0.0,0.0,8))
			s.k = 0.01
			s.cyl(Vector3(0,0.6,0), 0.11, 0.33, 0.04, mt(c("8a3020"),0.0,0.85,0.0,0.0,9), Vector3(0,0,90))
			s.cyl(Vector3(0,-0.17,0.02), 0.1, 0.3, 0.04, mt(c("40566a"),0.0,0.85,0.0,0.0,9), Vector3(0,0,90))
			for x in [-1.0,1.0]:
				s.box(Vector3(x*0.15,0.22,0), Vector3(0.02,0.36,0.18), 0.01, LE)
				s.box(Vector3(x*0.32,0.05,0), Vector3(0.07,0.12,0.1), 0.04, mt(c("5a4a30"),0.0,0.85,0.0,0.0,8))
			s.cap(Vector3(0.25,0.3,0.1), Vector3(0.42,1.0,0.14), 0.015, 0.012, IR)
			s.cap(Vector3(-0.22,0.3,0.1), Vector3(-0.36,0.95,0.12), 0.02, 0.02, WD)
			s.ell(Vector3(-0.37,0.98,0.12), Vector3(0.04,0.06,0.04), GD)
		"coin": var GD := mt(c("c89a48"), 1.0, 0.3, 0.0, 0.0, 3); s.k = 0.0; s.cyl(Vector3.ZERO, 0.09, 0.016, 0.006, GD); s.tor(Vector3.ZERO, 0.08, 0.012, GD); s.box(Vector3(0,0,0), Vector3(0.028,0.022,0.028), 0.004, GD, Vector3(0,45,0))
	return s
const WEAPONS := ["sword","sword2","great","great2","katana","dual","axe","dagger","bow","crossbow","arrow","staff","staff_gem","staff2","skullstaff","mace","shield","shield2","spear","pitch","hammer","saw","execaxe","bossspear","lantern","sack","pack","coin"]

static func prop(n: String, v := 0) -> SdfSculpt:
	var r := RandomNumberGenerator.new(); r.seed = hash(n) + v * 77
	var s := SdfSculpt.new(); s.k = 0.02
	match n:
		"rock":
			s.namp = 0.10; s.noise.frequency = 0.9; s.noise.seed = v * 9 + 3; s.k = 0.12
			for i in 4:
				s.box(Vector3(r.randf_range(-0.5,0.5),0.25+r.randf()*0.4,r.randf_range(-0.4,0.4)), Vector3(r.randf_range(0.4,0.75),r.randf_range(0.35,0.7),r.randf_range(0.4,0.65)), 0.16, jit("ffffff",0.12,r), Vector3(r.randf_range(-25,25),r.randf()*360,r.randf_range(-25,25)))
		"cliff":
			s.namp = 0.22; s.noise.frequency = 0.4; s.noise.seed = v * 9 + 1; s.k = 0.15
			for i in 9:
				s.box(Vector3(r.randf_range(-1.8,1.8),r.randf_range(0.2,2.4),r.randf_range(-0.8,0.8)), Vector3(r.randf_range(0.6,1.2),r.randf_range(0.8,1.7),r.randf_range(0.6,1.0)), 0.2, jit("f4f0ea",0.14,r), Vector3(r.randf_range(-12,12),r.randf()*360,r.randf_range(-12,12)))
		"debstone": s.namp = 0.03; s.noise.frequency = 3.0; s.noise.seed = v; s.box(Vector3.ZERO, Vector3(0.13,0.10,0.12)*r.randf_range(0.8,1.3), 0.03, W1, Vector3(r.randf()*90,r.randf()*90,20))
		"debwood": s.namp = 0.012; s.noise.frequency = 6.0; s.noise.seed = v; s.box(Vector3.ZERO, Vector3(0.05,0.28 - 0.05*v,0.018), 0.008, W1); s.op = 1; s.box(Vector3(0.03,0.27,0), Vector3(0.05,0.09,0.05), 0.0, W1, Vector3(0,0,35))
		"debclay": s.k = 0.0; s.ell(Vector3.ZERO, Vector3(0.16,0.16,0.16), W1); s.op = 1; s.ell(Vector3.ZERO, Vector3(0.135,0.135,0.135), W1); s.box(Vector3(0,-0.1,0), Vector3(0.3,0.19,0.3), 0.0, W1, Vector3(20*v,0,24)); s.box(Vector3(0.18,0,0), Vector3(0.12,0.3,0.3), 0.0, W1, Vector3(0,40,20))
		"trunk", "deadtree", "goldtrunk":
			s.namp = 0.05; s.noise.frequency = 1.6; s.noise.seed = v; s.k = 0.18
			for b in branches(n, v):
				s.cap(b[0], b[1], b[2], b[3], W1)
			for i in 6:
				var a := i * 1.047 + r.randf()
				var R: float = branches(n, v)[0][2]
				s.cap(Vector3(0,0.35,0), Vector3(sin(a)*R*2.7,-0.12,cos(a)*R*2.7), R*0.6, R*0.22, W1)
		"log": s.namp = 0.04; s.noise.frequency = 2.0; s.cap(Vector3(-1.3,0.26,0), Vector3(1.3,0.24,0.1), 0.27, 0.23, W1); s.cap(Vector3(0.4,0.3,0), Vector3(0.7,0.75,0.35), 0.1, 0.06, W1)
		"stump":
			s.namp = 0.04
			s.noise.frequency = 2.0
			s.k = 0.12
			s.cyl(Vector3(0,0.25,0), 0.36, 0.3, 0.03, W1, Vector3.ZERO, 0.3)
			for i in 6:
				s.cap(Vector3(0,0.2,0), Vector3(sin(i*1.05)*0.75,-0.08,cos(i*1.05)*0.75), 0.18, 0.06, W1)
		"colbase", "coldrum", "colcap":
			s.namp = 0.035; s.noise.frequency = 1.8; s.noise.seed = v; s.k = 0.015
			if n == "colbase": s.box(Vector3(0,0.14,0), Vector3(0.62,0.16,0.62), 0.04, W1); s.cyl(Vector3(0,0.37,0), 0.54, 0.09, 0.07, W1)
			elif n == "colcap":
				s.cyl(Vector3(0,0.1,0), 0.42, 0.13, 0.03, W1, Vector3.ZERO, 0.56)
				s.box(Vector3(0,0.31,0), Vector3(0.64,0.1,0.64), 0.03, W1)
				for q in 4:
					s.tor(Vector3([-0.5,0.5,-0.5,0.5][q],0.12,[-0.5,-0.5,0.5,0.5][q]), 0.09, 0.045, W1, Vector3(90,45 if q%3==0 else -45,0))
			else:
				s.cyl(Vector3(0,0.45,0), 0.43, 0.46, 0.03, W1)
				s.op = 1
				for i in 14:
					var a := i*0.4488
					s.cyl(Vector3(sin(a)*0.46,0.45,cos(a)*0.46), 0.075, 0.6, 0.0, W1)
			if n == "coldrum" and v > 0: s.box(Vector3(0.3,0.95,0.2), Vector3(0.4,0.25,0.4), 0.05, W1, Vector3(20,30,38))
		"wall":
			s.namp = 0.03; s.noise.frequency = 2.2; s.noise.seed = v; s.k = 0.0; var hgt: Array = [[5,4,4,2],[3,3,2,1],[6,6,5,5]][v]
			for col in 4:
				for row in hgt[col]:
					if v < 2 and row == hgt[col] - 1 and r.randf() < 0.35: continue
					var sh := 0.18 if row % 2 else -0.18
					s.box(Vector3(-1.2+0.8*col+sh+r.randf_range(-0.03,0.03),0.24+0.47*row,r.randf_range(-0.05,0.05)), Vector3(0.40,0.235,0.3), 0.055, jit("ffffff",0.16,r), Vector3(r.randf_range(-3,3),r.randf_range(-4,4),r.randf_range(-2.5,2.5)))
			for i in 4:
				s.box(Vector3(r.randf_range(-1.6,1.6),0.08,r.randf_range(0.4,0.7)*(1 if i%2 else -1)), Vector3(0.2,0.14,0.17), 0.05, W1, Vector3(r.randf()*40,r.randf()*90,r.randf()*40))
		"gothwall":
			s.namp = 0.025; s.noise.frequency = 2.0; s.k = 0.01; s.box(Vector3(0,2.1,0), Vector3(2.0,2.2,0.28), 0.05, W1); s.op = 1; s.box(Vector3(0,1.9,0), Vector3(0.55,0.95,0.6), 0.02, W1); s.cyl(Vector3(-0.35,2.8,0), 0.9, 0.6, 0.0, W1, Vector3(90,0,0)); s.op = 0
			s.prims.remove_at(s.prims.size()-1); s.op = 1; s.cyl(Vector3(0,2.85,0), 0.55, 0.6, 0.0, W1, Vector3(90,0,0)); s.op = 0
			for x in [-1.0,1.0]:
				s.box(Vector3(x*1.9,1.6,0), Vector3(0.24,1.75,0.45), 0.05, W1)
				s.box(Vector3(x*0.66,1.9,0), Vector3(0.09,1.0,0.36), 0.03, W1)
				s.cap(Vector3(x*1.9,3.3,0), Vector3(x*1.9,4.2,0), 0.2, 0.03, W1)
			s.box(Vector3(0,4.25,0), Vector3(2.1,0.12,0.38), 0.04, W1)
			s.box(Vector3(0,0.3,0), Vector3(2.1,0.32,0.4), 0.05, W1)
			for i in 3:
				s.box(Vector3(-0.36+0.36*i,2.0,0), Vector3(0.02,1.4,0.02), 0.01, mt(Color(0.25,0.25,0.27),0.9,0.5))
		"arch":
			s.namp = 0.035; s.noise.frequency = 1.6; s.noise.seed = v; s.k = 0.0
			for x in [-1.0,1.0]:
				for q in 6:
					s.box(Vector3(x*1.75+r.randf_range(-0.03,0.03),0.27+0.52*q,0), Vector3(0.42,0.265,0.46), 0.055, jit("ffffff",0.12,r), Vector3(0,r.randf_range(-4,4),0))
			for q in 11:
				var a := -1.5708 + q * 0.31416
				s.box(Vector3(sin(a)*1.75,3.15+cos(a)*1.75,0), Vector3(0.27,0.42,0.46), 0.05, jit("ffffff",0.12,r), Vector3(0,0,-rad_to_deg(a)))
		"statue":
			s.namp = 0.015; s.noise.frequency = 4.0; s.k = 0.04; s.box(Vector3(0,0.22,0), Vector3(0.6,0.24,0.6), 0.05, W1); s.box(Vector3(0,0.52,0), Vector3(0.48,0.09,0.48), 0.04, W1); s.cap(Vector3(0,0.65,0), Vector3(0,1.8,0), 0.40, 0.22, W1); s.ell(Vector3(0,2.05,0), Vector3(0.33,0.28,0.24), W1); s.ell(Vector3(0,2.45,-0.03), Vector3(0.16,0.2,0.18), W1); s.cap(Vector3(0,2.5,0.05), Vector3(0,2.4,0.2), 0.14, 0.05, W1)
			s.op = 1
			s.ell(Vector3(0,2.42,-0.2), Vector3(0.1,0.14,0.12), W1)
			s.op = 0
			for x in [-1.0,1.0]:
				s.cap(Vector3(x*0.32,2.05,0), Vector3(x*0.33,1.65,-0.18), 0.11, 0.09, W1)
				s.cap(Vector3(x*0.33,1.65,-0.18), Vector3(x*0.05,1.6,-0.42), 0.09, 0.07, W1)
			s.k = 0.01
			s.box(Vector3(0,1.1,-0.46), Vector3(0.055,0.55,0.02), 0.01, W1)
			s.box(Vector3(0,1.66,-0.46), Vector3(0.22,0.035,0.035), 0.015, W1)
			s.cap(Vector3(0,1.68,-0.46), Vector3(0,1.88,-0.46), 0.035, 0.03, W1)
			for i in 12:
				var a := i*0.5236
				s.cap(Vector3(sin(a)*0.41,0.62,cos(a)*0.41), Vector3(sin(a)*0.25,1.7,cos(a)*0.2), 0.04, 0.02, W1)
		"crate":
			s.namp = 0.008; s.noise.frequency = 5.0; s.k = 0.0; s.box(Vector3(0,0.42,0), Vector3(0.36,0.36,0.36), 0.01, mt(Color(0.55,0.55,0.55)))
			for f in 4:
				var b := Basis(Vector3.UP, f*PI/2)
				for i in 4:
					s.box(b*Vector3(-0.3+0.2*i,0.42,0.38), Vector3(0.09,0.38,0.022), 0.012, jit("ffffff",0.15,r), Vector3(0,f*90,r.randf_range(-2,2)))
					s.box(b*Vector3(0,0.76 if i%2 else 0.09,0.41), Vector3(0.42,0.055,0.025), 0.012, W1, Vector3(0,f*90,0))
				s.box(b*Vector3(0,0.42,0.405), Vector3(0.05,0.43,0.018), 0.01, W1, Vector3(0,f*90,45))
			for i in 4:
				s.box(Vector3(-0.31+0.207*i,0.80,0), Vector3(0.094,0.022,0.41), 0.012, jit("ffffff",0.15,r))
		"barrel":
			s.namp = 0.006; s.noise.frequency = 5.0; s.k = 0.0
			for i in 14:
				var a := i*0.4488
				s.ell(Vector3(sin(a)*0.25,0.5,cos(a)*0.25), Vector3(0.085,0.78,0.13), jit("ffffff",0.16,r), Vector3(0,rad_to_deg(a),0))
			s.op = 1; s.box(Vector3(0,1.32,0), Vector3(0.6,0.35,0.6), 0.0, W1); s.box(Vector3(0,-0.35,0), Vector3(0.6,0.35,0.6), 0.0, W1); s.cyl(Vector3(0,1.0,0), 0.27, 0.08, 0.0, W1); s.op = 0; s.cyl(Vector3(0,0.48,0), 0.27, 0.42, 0.01, mt(Color(0.6,0.6,0.6)))
			for y in [0.14,0.34,0.66,0.86]:
				s.cyl(Vector3(0,y,0), 0.385 if absf(y-0.5)<0.2 else 0.352, 0.03, 0.008, MB)
		"urn":
			s.k = 0.05
			s.ell(Vector3(0,0.3,0), Vector3(0.24,0.28,0.24), W1)
			s.cyl(Vector3(0,0.05,0), 0.14, 0.05, 0.02, W1)
			s.cyl(Vector3(0,0.6,0), 0.11, 0.09, 0.02, W1, Vector3.ZERO, 0.15)
			s.op = 1
			s.k = 0.01
			s.cyl(Vector3(0,0.7,0), 0.09, 0.16, 0.0, W1)
			s.op = 0
			for y in [0.36,0.42]:
				s.tor(Vector3(0,y,0), 0.235, 0.012, mt(Color(0.5,0.4,0.35)))
		"cart":
			s.namp = 0.008
			s.noise.frequency = 4.0
			s.k = 0.0
			for i in 6:
				s.box(Vector3(-0.55+0.22*i,0.75,0), Vector3(0.1,0.03,1.1), 0.015, jit("ffffff",0.15,r))
			for x in [-1.0,1.0]:
				for q in 2:
					s.box(Vector3(x*0.68,0.9+0.2*q,0), Vector3(0.025,0.085,1.12), 0.012, jit("ffffff",0.15,r), Vector3(0,0,x*-8))
				s.box(Vector3(x*0.45,0.72,1.7), Vector3(0.045,0.045,0.7), 0.02, W1, Vector3(9,x*8,0))
				var cw := Vector3(x*0.84,0.55,-0.25)
				s.tor(cw, 0.48, 0.045, W1, Vector3(0,0,90))
				s.tor(cw, 0.525, 0.02, MB, Vector3(0,0,90))
				s.cyl(cw, 0.1, 0.1, 0.02, W1, Vector3(0,0,90))
				for q in 8:
					var a := q*0.7854
					s.cap(cw, cw+Vector3(0,cos(a),sin(a))*0.46, 0.028, 0.024, W1)
			s.cyl(Vector3(0,0.55,-0.25), 0.045, 0.85, 0.01, W1, Vector3(0,0,90)); s.box(Vector3(0,0.98,-1.12), Vector3(0.66,0.18,0.025), 0.012, W1)
		"stall":
			s.namp = 0.008
			s.noise.frequency = 4.0
			s.k = 0.0
			for x in [-1.0,1.0]:
				s.box(Vector3(x*1.3,1.15,-0.8), Vector3(0.055,1.2,0.055), 0.015, W1, Vector3(0,0,x*1.5))
				s.box(Vector3(x*1.3,1.3,0.8), Vector3(0.055,1.35,0.055), 0.015, W1)
			for i in 5:
				s.box(Vector3(0,0.92,-0.75+0.17*i), Vector3(1.38,0.028,0.08), 0.012, jit("ffffff",0.15,r))
			for i in 9:
				s.box(Vector3(-1.2+0.3*i,0.45,-0.8), Vector3(0.135,0.44,0.022), 0.012, jit("ffffff",0.18,r), Vector3(0,0,r.randf_range(-3,3)))
			s.box(Vector3(0,2.32,-0.8), Vector3(1.4,0.045,0.045), 0.015, W1); s.box(Vector3(0,2.6,0.8), Vector3(1.4,0.045,0.045), 0.015, W1)
			for i in 12:
				s.ell(Vector3(-0.95+0.17*i,1.0,-0.5+0.14*(i%3)), Vector3(0.075,0.07,0.075), mt([c("d86a30"),c("a8b040"),c("c03028")][i%3]))
		"house":
			s.namp = 0.05; s.noise.frequency = 0.8; s.noise.seed = v; s.k = 0.0; var hh := 2.6 if v == 0 else 2.2
			s.box(Vector3(0,hh,0), Vector3(3.0,hh,2.4), 0.06, W1)
			s.op = 1
			s.box(Vector3(0,hh+0.4,0), Vector3(2.7,hh,2.1), 0.05, W1)
			s.box(Vector3(-1.2,1.0,-2.4), Vector3(0.6,1.05,0.6), 0.02, W1)
			for x in [0.9,2.0]:
				s.box(Vector3(x*0.95,1.5,-2.4), Vector3(0.36,0.5,0.6), 0.02, W1)
			for x in [-1.9,0.0,1.9]:
				s.box(Vector3(x,3.7,-2.4), Vector3(0.38,0.5,0.6), 0.02, W1)
			for x in [-1.0,1.0]:
				s.box(Vector3(x*3.0,3.6,0), Vector3(0.6,0.5,0.45), 0.02, W1)
			if v == 1: s.namp = 0.09; s.box(Vector3(2.6,4.4,-1.6), Vector3(2.2,1.6,2.0), 0.1, W1, Vector3(12,20,33)); s.box(Vector3(-2.9,4.9,1.2), Vector3(1.6,1.0,2.0), 0.1, W1, Vector3(-15,10,-28))
			s.op = 0; s.box(Vector3(0,0.2,0), Vector3(3.12,0.3,2.52), 0.06, mt(Color(0.62,0.6,0.58)))
			var tw := mt(Color(0.75,0.7,0.65), 0.0, 0.85, 1.0); var top := hh * 2.0 if v == 0 else 3.0
			for z in [-1.0,1.0]:
				for x in [-3.0,-0.35,3.0]:
					s.box(Vector3(x,top*0.5,z*2.4), Vector3(0.13,top*0.5,0.13), 0.03, tw)
				s.box(Vector3(0,2.65,z*2.43), Vector3(3.1,0.13,0.12), 0.03, tw); if v == 0: s.box(Vector3(0,5.1,z*2.43), Vector3(3.1,0.13,0.12), 0.03, tw)
				if v == 0:
					for q in [[-1.7,38],[1.9,-38]]:
						s.box(Vector3(q[0]*1.0,3.85,z*2.42), Vector3(0.09,1.55,0.08), 0.03, tw, Vector3(0,0,q[1]))
			for x in [-1.0,1.0]:
				s.box(Vector3(x*3.03,2.65,0), Vector3(0.12,0.13,2.4), 0.03, tw)
				s.box(Vector3(x*0.6-1.2,1.0,-2.42), Vector3(0.09,1.1,0.12), 0.03, tw)
			s.box(Vector3(-1.2,2.1,-2.42), Vector3(0.75,0.1,0.14), 0.03, tw)
			if v == 0:
				for z in [-1.0,1.0]:
					pass
		"roof":
			s.namp = 0.05
			s.noise.frequency = 1.0
			s.k = 0.0
			for z in [-1.0,1.0]:
				s.box(Vector3(0,6.35,z*1.42), Vector3(3.5,0.09,1.95), 0.04, W1, Vector3(z*38,0,0))
			for x in [-1.0,1.0]:
				for q in 5:
					s.box(Vector3(x*2.95,5.35+0.42*q,0), Vector3(0.1,0.22,2.3-0.5*q), 0.03, mt(Color(1.0,0.95,0.85),0,0.9,1.0))
			s.box(Vector3(0,7.62,0), Vector3(3.55,0.09,0.14), 0.04, W1); s.box(Vector3(1.7,7.4,0.7), Vector3(0.4,0.9,0.4), 0.05, mt(Color(0.7,0.66,0.62),0,0.9,1.0)); s.op = 1; s.ell(Vector3(-1.6,6.4,-1.5), Vector3(1.0,1.0,0.9), W1)
		"fountain":
			s.namp = 0.02
			s.noise.frequency = 2.5
			s.k = 0.02
			s.cyl(Vector3(0,0.3,0), 1.75, 0.34, 0.06, W1)
			s.op = 1
			s.cyl(Vector3(0,0.55,0), 1.45, 0.34, 0.04, W1)
			s.op = 0
			for i in 12:
				s.box(Vector3(sin(i*0.5236)*1.62,0.62,cos(i*0.5236)*1.62), Vector3(0.4,0.07,0.2), 0.03, jit("ffffff",0.12,r), Vector3(0,i*30,0))
			s.cyl(Vector3(0,0.9,0), 0.26, 0.75, 0.04, W1, Vector3.ZERO, 0.2); s.cyl(Vector3(0,1.7,0), 0.3, 0.1, 0.04, W1, Vector3.ZERO, 0.75); s.cap(Vector3(0,1.75,0), Vector3(0,2.3,0), 0.17, 0.12, W1); s.ell(Vector3(0,2.45,0), Vector3(0.18,0.2,0.18), W1)
		"brazier":
			s.namp = 0.004
			s.k = 0.006
			for i in 3:
				var a := i*2.094
				s.cap(Vector3(sin(a)*0.3,0,cos(a)*0.3), Vector3(sin(a)*0.1,0.7,cos(a)*0.1), 0.022, 0.022, W1)
			s.tor(Vector3(0,0.42,0), 0.17, 0.014, W1)
			s.cyl(Vector3(0,0.86,0), 0.17, 0.14, 0.03, W1, Vector3.ZERO, 0.32)
			s.op = 1
			s.cyl(Vector3(0,0.95,0), 0.13, 0.14, 0.02, W1, Vector3.ZERO, 0.28)
			s.op = 0
			for i in 8:
				s.ell(Vector3(sin(i*2.4)*0.14,0.95,cos(i*2.4)*0.14), Vector3(0.07,0.055,0.07), mt(Color(0.9,0.28,0.06),0.0,0.9,0.0,0.8 if i%2 else 0.15))
		"spikes":
			s.namp = 0.015
			s.noise.frequency = 3.0
			s.k = 0.01
			s.cap(Vector3(-1.4,0.62,0), Vector3(1.4,0.62,0), 0.1, 0.1, W1)
			for i in 8:
				var z := 1.0 if i%2 else -1.0
				s.cap(Vector3(-1.2+0.34*i,0.0,-z*0.6), Vector3(-1.2+0.34*i,1.28,z*0.62), 0.062, 0.008, jit("ffffff",0.15,r))
		"gallows": s.namp = 0.015; s.noise.frequency = 2.0; s.k = 0.0; s.box(Vector3(0,2.0,0), Vector3(0.11,2.1,0.11), 0.03, W1); s.box(Vector3(0.8,3.95,0), Vector3(1.0,0.1,0.1), 0.03, W1); s.box(Vector3(0.42,3.5,0), Vector3(0.06,0.6,0.06), 0.02, W1, Vector3(0,0,-45)); s.box(Vector3(0,0.1,0), Vector3(0.7,0.12,0.12), 0.03, W1); s.box(Vector3(0,0.1,0), Vector3(0.12,0.12,0.7), 0.03, W1); s.cap(Vector3(1.55,3.9,0), Vector3(1.55,2.9,0), 0.022, 0.022, mt(Color(1.4,1.2,0.9))); s.tor(Vector3(1.55,2.72,0), 0.15, 0.022, mt(Color(1.4,1.2,0.9)), Vector3(90,0,0))
		"pole": s.namp = 0.01; s.k = 0.0; s.cap(Vector3(0,0,0), Vector3(0.06,3.6,0), 0.045, 0.035, W1); s.cap(Vector3(-0.55,3.25,0), Vector3(0.65,3.3,0), 0.03, 0.03, W1); s.cap(Vector3(0.06,3.6,0), Vector3(0.06,3.9,0), 0.04, 0.004, MB)
		"grave":
			s.namp = 0.025; s.noise.frequency = 3.0; s.noise.seed = v; s.k = 0.01; var tl := Vector3(r.randf_range(-7,7),0,r.randf_range(-7,7))
			if v == 0: s.box(Vector3(0,0.45,0), Vector3(0.32,0.5,0.09), 0.03, W1, tl); s.cyl(Vector3(0,0.92,0), 0.32, 0.09, 0.03, W1, tl + Vector3(90,0,0)); s.op = 1; s.box(Vector3(0,0.75,-0.1), Vector3(0.03,0.2,0.03), 0.0, W1, tl); s.box(Vector3(0,0.82,-0.1), Vector3(0.12,0.03,0.03), 0.0, W1, tl); s.op = 0
			elif v == 1: s.box(Vector3(0,0.75,0), Vector3(0.085,0.8,0.085), 0.025, W1, tl); s.box(Vector3(0,1.1,0), Vector3(0.36,0.085,0.085), 0.025, W1, tl); s.tor(Vector3(0,1.1,0), 0.22, 0.04, W1, tl + Vector3(90,0,0))
			else: s.box(Vector3(0,0.35,0), Vector3(0.38,0.4,0.1), 0.03, W1, tl); s.op = 1; s.box(Vector3(0.25,0.75,0), Vector3(0.35,0.2,0.3), 0.0, W1, Vector3(0,0,28)); s.op = 0; s.box(Vector3(0.35,0.06,-0.4), Vector3(0.18,0.07,0.14), 0.03, W1, Vector3(8,30,5))
			s.box(Vector3(0,0.04,0), Vector3(0.45,0.09,0.2), 0.03, W1)
		"sarc":
			s.namp = 0.015
			s.noise.frequency = 3.0
			s.k = 0.0
			s.box(Vector3(0,0.4,0), Vector3(0.55,0.36,1.15), 0.03, W1)
			s.box(Vector3(0,0.07,0), Vector3(0.66,0.09,1.26), 0.03, W1)
			s.box(Vector3(0,0.73,0), Vector3(0.62,0.06,1.22), 0.03, W1)
			s.op = 1
			s.box(Vector3(0,0.65,0), Vector3(0.42,0.4,1.0), 0.02, W1)
			s.op = 0
			for x in [-1.0,1.0]:
				for i in 4:
					s.box(Vector3(x*0.56,0.4,-0.84+0.56*i), Vector3(0.035,0.3,0.05), 0.02, W1)
		"sarclid": s.namp = 0.015; s.noise.frequency = 3.0; s.k = 0.03; s.box(Vector3(0,0.06,0), Vector3(0.63,0.08,1.23), 0.03, W1); s.cap(Vector3(0,0.13,-0.35), Vector3(0,0.12,0.85), 0.2, 0.12, W1); s.ell(Vector3(0,0.2,-0.72), Vector3(0.13,0.12,0.16), W1); s.box(Vector3(0,0.12,-0.75), Vector3(0.24,0.06,0.2), 0.04, W1); s.box(Vector3(0,0.33,0.15), Vector3(0.03,0.02,0.5), 0.01, W1)
		"coffin":
			s.namp = 0.008
			s.noise.frequency = 4.0
			s.k = 0.0
			for x in [-1.0,1.0]:
				s.box(Vector3(x*0.31,0.22,-0.35), Vector3(0.025,0.2,0.55), 0.01, W1, Vector3(0,x*-6,0))
				s.box(Vector3(x*0.27,0.22,0.5), Vector3(0.025,0.2,0.42), 0.01, W1, Vector3(0,x*9,0))
			s.box(Vector3(0,0.03,0), Vector3(0.3,0.025,0.9), 0.01, W1)
			s.box(Vector3(0,0.22,-0.9), Vector3(0.27,0.2,0.025), 0.01, W1)
			s.box(Vector3(0,0.22,0.92), Vector3(0.2,0.2,0.025), 0.01, W1)
			s.box(Vector3(0.38,0.3,0.1), Vector3(0.28,0.025,0.9), 0.01, W1, Vector3(0,8,-52))
		"bed":
			s.namp = 0.02
			s.noise.frequency = 3.0
			s.k = 0.0
			for x in [-1.0,1.0]:
				for z in [-1.0,1.0]:
					s.cap(Vector3(x*0.42,0,z*0.95), Vector3(x*0.42,1.0 if z<0 else 0.75,z*0.95), 0.03, 0.03, MB)
			for z in [-1.0,1.0]:
				for y in [0.55,0.9 if z<0 else 0.7]:
					s.cap(Vector3(-0.42,y,z*0.95), Vector3(0.42,y,z*0.95), 0.02, 0.02, MB)
			s.k = 0.03; s.box(Vector3(0,0.46,0), Vector3(0.44,0.1,0.95), 0.05, mt(Color(1.0,0.94,0.80))); s.ell(Vector3(0,0.6,-0.7), Vector3(0.28,0.09,0.17), mt(Color(1.1,1.05,0.95))); s.box(Vector3(0.06,0.52,0.3), Vector3(0.47,0.09,0.55), 0.06, mt(Color(0.55,0.60,0.55))); s.ell(Vector3(0.05,0.585,-0.12), Vector3(0.26,0.03,0.3), mt(Color(0.42,0.06,0.05)))
		"optable":
			s.namp = 0.008
			s.k = 0.0
			s.box(Vector3(0,0.85,0), Vector3(0.5,0.05,1.05), 0.02, W1)
			for x in [-1.0,1.0]:
				for z in [-1.0,1.0]:
					s.box(Vector3(x*0.4,0.42,z*0.9), Vector3(0.05,0.42,0.05), 0.015, W1)
			for z in [-0.6,0.0,0.6]:
				s.box(Vector3(0,0.915,z), Vector3(0.52,0.015,0.045), 0.01, mt(Color(0.35,0.22,0.15)))
			s.ell(Vector3(0.1,0.9,0.1), Vector3(0.36,0.022,0.6), mt(Color(0.36,0.03,0.03),0.0,0.25))
			s.ell(Vector3(0.45,0.7,0.3), Vector3(0.07,0.22,0.12), mt(Color(0.36,0.03,0.03),0.0,0.25))
		"candles":
			s.k = 0.01; var q := [[0,0,0.34],[0.13,0.05,0.2],[-0.11,0.08,0.26],[0.04,-0.13,0.15],[-0.08,-0.1,0.10],[0.17,-0.09,0.11]]
			for i in q.size():
				var p := Vector3(q[i][0],0,q[i][1])
				s.cap(p, p+Vector3(0,q[i][2],0), 0.045, 0.036, mt(Color(0.95,0.88,0.68),0.0,0.5,0.0,-1.0))
				s.ell(p+Vector3(0,0.0,0), Vector3(0.075,0.022,0.075), mt(Color(0.95,0.88,0.68),0.0,0.5,0.0,-1.0))
				s.cap(p+Vector3(0.036,q[i][2],0), p+Vector3(0.045,q[i][2]*0.4,0), 0.014, 0.012, mt(Color(0.95,0.88,0.68),0.0,0.5,0.0,-1.0))
		"bones":
			s.k = 0.006; s.ids = true
			var bn := mt(c("cabd98"),0.0,0.7,0.0,-0.4,15)
			for i in 16:
				var p := Vector3(r.randf_range(-0.45,0.45),0.05+0.1*r.randf(),r.randf_range(-0.45,0.45))
				var d := Vector3(r.randf_range(-1,1),r.randf_range(-0.2,0.2),r.randf_range(-1,1)).normalized()*0.18
				s.cap(p-d,p+d,0.02,0.02,bn)
				s.ell(p-d,Vector3(0.034,0.028,0.034),bn)
				s.ell(p+d,Vector3(0.034,0.028,0.034),bn)
			for i in 4:
				var p := Vector3(cos(i*1.7)*0.24,0.17,sin(i*1.7)*0.24)
				s.ell(p,Vector3(0.095,0.1,0.11),bn)
				s.box(p+Vector3(0,-0.08,-0.05),Vector3(0.045,0.035,0.04),0.015,bn)
				for x in [-1.0,1.0]:
					s.ell(p+Vector3(x*0.036,-0.005,-0.093),Vector3(0.024,0.022,0.022),mt(Color(0.03,0.03,0.03)))
		"cage":
			s.k = 0.0
			for y in [0.0,0.7,1.4]:
				s.tor(Vector3(0,y,0), 0.42, 0.022, W1)
				for i in 10:
					var a := i*0.6283
					s.cap(Vector3(sin(a)*0.42,0,cos(a)*0.42), Vector3(sin(a)*0.42,1.4,cos(a)*0.42), 0.017, 0.017, W1)
					s.cap(Vector3(sin(a)*0.42,1.4,cos(a)*0.42), Vector3(0,1.75,0), 0.017, 0.017, W1)
			s.cyl(Vector3(0,0.0,0), 0.41, 0.02, 0.01, W1)
			s.cap(Vector3(0,1.75,0), Vector3(0,4.2,0), 0.022, 0.022, W1)
		"ironfence":
			s.k = 0.0
			for i in 7:
				s.cap(Vector3(-0.9+0.3*i,0,0), Vector3(-0.9+0.3*i,1.3,0), 0.022, 0.02, W1)
				s.cap(Vector3(-0.9+0.3*i,1.3,0), Vector3(-0.9+0.3*i,1.5,0), 0.04, 0.003, W1)
			for y in [0.25,1.1]:
				s.box(Vector3(0,y,0), Vector3(1.05,0.022,0.018), 0.008, W1)
		"chest":
			s.namp = 0.005
			s.k = 0.0
			s.box(Vector3(0,0.24,0), Vector3(0.5,0.25,0.32), 0.03, W1)
			s.op = 1
			s.box(Vector3(0,0.4,0), Vector3(0.43,0.25,0.25), 0.01, W1)
			s.op = 0
			for x in [-0.42,0.0,0.42]:
				s.box(Vector3(x,0.24,0), Vector3(0.045,0.262,0.335), 0.012, mt(Color(1.1,0.8,0.4),1.0,0.35,1.0))
			s.box(Vector3(0,0.46,0), Vector3(0.515,0.03,0.335), 0.01, mt(Color(1.1,0.8,0.4),1.0,0.35,1.0))
			s.op = 1
			s.box(Vector3(0,0.45,0), Vector3(0.43,0.2,0.25), 0.01, W1)
		"chestlid":
			s.namp = 0.005
			s.k = 0.0
			s.cyl(Vector3(0,0,-0.32), 0.33, 0.5, 0.02, W1, Vector3(0,0,90))
			for x in [-0.42,0.0,0.42]:
				s.cyl(Vector3(x,0,-0.32), 0.345, 0.045, 0.01, mt(Color(1.1,0.8,0.4),1.0,0.35,1.0), Vector3(0,0,90))
			s.box(Vector3(0,0.02,-0.65), Vector3(0.07,0.08,0.03), 0.01, mt(Color(1.1,0.8,0.4),1.0,0.35,1.0))
			s.op = 1
			s.box(Vector3(0,-0.3,-0.32), Vector3(0.7,0.3,0.6), 0.0, W1)
			s.cyl(Vector3(0,0,-0.32), 0.27, 0.43, 0.0, W1, Vector3(0,0,90))
		"obelisk":
			s.namp = 0.02
			s.noise.frequency = 2.5
			s.k = 0.0
			s.box(Vector3(0,0.15,0), Vector3(0.7,0.17,0.7), 0.05, W1)
			s.box(Vector3(0,0.4,0), Vector3(0.5,0.12,0.5), 0.04, W1)
			s.cyl(Vector3(0,1.6,0), 0.42, 1.15, 0.03, W1, Vector3(0,45,0), 0.27)
			s.cap(Vector3(0,2.7,0), Vector3(0,3.2,0), 0.24, 0.02, W1)
			s.op = 1
			for f in 4:
				for y in 4:
					s.box(Basis(Vector3.UP,f*PI/2)*Vector3(0,0.95+0.42*y,0.40-0.035*y), Vector3(0.09,0.12,0.05), 0.0, W1, Vector3(0,f*90,45*(y%2)))
		"plank": s.k = 0.0; s.box(Vector3.ZERO, Vector3(0.8,0.03,0.12), 0.012, W1)
	return s
static func branches(n: String, v: int) -> Array:
	var r := RandomNumberGenerator.new(); r.seed = 100 + v * 13 + hash(n) % 97; var out := []
	var R := 0.3 if n != "goldtrunk" else 0.5; var H := 2.6 if n == "trunk" else (2.2 if n == "deadtree" else 2.9)
	var top := Vector3(r.randf_range(-0.4,0.4), H, r.randf_range(-0.4,0.4)); out.append([Vector3(0,-0.2,0), top * 0.5 + Vector3(r.randf_range(-0.15,0.15),0,r.randf_range(-0.15,0.15)), R, R*0.78]); out.append([out[0][1], top, R*0.78, R*0.62])
	var nb := 5 if n != "goldtrunk" else 7
	for i in nb:
		var a := TAU * i / nb + r.randf_range(-0.4,0.4); var sp := r.randf_range(0.9,1.5) * (1.45 if n == "goldtrunk" else 1.0); var p0: Vector3 = (out[1][0] as Vector3).lerp(top, r.randf_range(0.5,1.0))
		var p1 := p0 + Vector3(sin(a)*sp, r.randf_range(0.6,1.3), cos(a)*sp); var p2 := p1 + Vector3(sin(a+r.randf_range(-0.7,0.7))*sp*0.8, r.randf_range(0.3,1.1), cos(a+r.randf_range(-0.7,0.7))*sp*0.8)
		out.append([p0, p1, R*0.45, R*0.27]); out.append([p1, p2, R*0.27, R*0.09]); out.append([p1, p1 + Vector3(sin(a-0.9)*sp*0.6, r.randf_range(0.2,0.9), cos(a-0.9)*sp*0.6), R*0.2, R*0.07])
	return out
## Листва из отдельных изогнутых листьев. UV.y — вес раскачивания, COLOR.a — AO
class Fol:
	var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var U := PackedVector2Array(); var U2 := PackedVector2Array(); var I := PackedInt32Array()
	func leaf(p: Vector3, dir: Vector3, side: Vector3, L: float, W: float, nrm: Vector3, col: Color, sway: float, droop := 0.25) -> void:
		var b := V.size(); var up := side.cross(dir).normalized(); var tip := col.lightened(0.18); tip.a = col.a
		for q in [[0.0,0.0,0.0],[0.45,-0.5,0.06],[0.45,0.5,0.06],[1.0,0.0,-droop]]:
			V.append(p + dir*L*q[0] + side*W*q[1] + up*L*q[2]); N.append(nrm); C.append(col if q[0] < 0.9 else tip); U.append(Vector2(q[0], sway)); U2.append(Vector2(q[1], 0))
		I.append_array(PackedInt32Array([b,b+1,b+2,b+1,b+3,b+2]))
	func arr() -> Array:
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX]=V; a[Mesh.ARRAY_NORMAL]=N; a[Mesh.ARRAY_COLOR]=C; a[Mesh.ARRAY_TEX_UV]=U; a[Mesh.ARRAY_TEX_UV2]=U2; a[Mesh.ARRAY_INDEX]=I; return a
static func rv(r: RandomNumberGenerator) -> Vector3: return Vector3(r.randfn(), r.randfn(), r.randfn()).normalized()
static func foliage(n: String, v: int) -> Array:
	var f := Fol.new(); var r := RandomNumberGenerator.new(); r.seed = 7 + v * 31 + hash(n) % 1000
	match n:
		"leaves", "goldleaves":
			var bl := []
			for b in branches("trunk" if n == "leaves" else "goldtrunk", v):
				if b[3] < 0.16:
					bl.append([b[1], r.randf_range(0.85,1.35) * (1.0 if n == "leaves" else 1.25)])
			var cen := Vector3.ZERO
			for b in bl:
				cen += b[0]
			cen /= bl.size()
			for b in bl:
				for i in (130 if n == "leaves" else 150):
					var d := rv(r); d.y = absf(d.y) * 0.9 - 0.25; var rad: float = b[1] * pow(r.randf(), 0.45); var p: Vector3 = b[0] + d * rad * Vector3(1,0.7,1)
					var out := (p - cen).normalized(); var dir := (rv(r) * 0.8 + out * 0.7 + Vector3(0,-0.25,0)).normalized(); var side := dir.cross(rv(r)).normalized()
					var ao := clampf(0.35 + 0.65 * (rad / b[1]) * (0.6 + 0.4 * d.y) + (p.y - cen.y) * 0.18, 0.18, 1.0)
					var hue := r.randf(); var base := Color(0.17,0.27,0.06).lerp(Color(0.40,0.46,0.11), hue) if n == "leaves" else Color(0.80,0.47,0.07).lerp(Color(1.0,0.78,0.22), hue)
					base.a = ao; f.leaf(p, dir, side, r.randf_range(0.20,0.34), r.randf_range(0.13,0.2), (out*0.75 + d*0.5 + Vector3(0,0.3,0)).normalized(), base, 0.4 + rad*0.4)
		"bush":
			for i in 420:
				var d := rv(r)
				d.y = absf(d.y)
				var rad := pow(r.randf(), 0.4)
				var p := d * rad * Vector3(0.75,0.6,0.75) + Vector3(0,0.08,0)
				var dir := (d + rv(r)*0.7).normalized()
				var base := ([Color(0.14,0.23,0.06),Color(0.22,0.30,0.08),Color(0.62,0.40,0.08)][v] as Color).lerp([Color(0.34,0.44,0.12),Color(0.44,0.46,0.14),Color(0.95,0.68,0.18)][v], r.randf())
				base.a = clampf(0.2+0.8*rad*(0.5+0.5*d.y),0.15,1.0)
				f.leaf(p, dir, dir.cross(rv(r)).normalized(), r.randf_range(0.12,0.22), r.randf_range(0.07,0.12), (d+Vector3(0,0.4,0)).normalized(), base, 0.3*rad)
		"fern":
			for k in 11:
				var a := k*0.571+r.randf()*0.3
				var o := Vector3(sin(a),0,cos(a))
				var L := r.randf_range(0.6,0.95)
				for i in 13:
					var t := (i+1)/14.0
					var p := o*L*t + Vector3(0,0.75*L*sin(t*2.3)*0.8,0)
					var sd := o.cross(Vector3.UP)
					for q in [-1.0,1.0]:
						var dir: Vector3 = (sd*q + o*0.5 + Vector3(0,-0.1,0)).normalized()
						var col := Color(0.16,0.28,0.07).lerp(Color(0.36,0.48,0.13), t)
						col.a = 0.3+0.7*t
						f.leaf(p, dir, o, 0.24*(1.0-t*0.75), 0.065, (Vector3.UP+o*0.4).normalized(), col, t*0.6)
		"sunflower":
			var H := r.randf_range(1.15,1.6); var lean := Vector3(r.randf_range(-0.12,0.12),0,r.randf_range(-0.12,0.12)); var top := Vector3(0,H,0)+lean
			for q in 3:
				var a := q*1.047
				var s := Vector3(sin(a),0,cos(a))
				f.leaf(Vector3.ZERO, top.normalized(), s, H, 0.07, Vector3(s.z,0.3,-s.x).normalized(), Color(0.20,0.30,0.08,0.7), 0.6, 0.0)
			for i in 7:
				var a := i*2.4
				var o := Vector3(sin(a),0.25,cos(a)).normalized()
				var t := 0.15+0.11*i
				f.leaf(top*t, o, o.cross(Vector3.UP).normalized(), 0.42-0.02*i, 0.26, (Vector3.UP+o*0.3).normalized(), Color(0.17,0.29,0.07,0.4+0.08*i).lerp(Color(0.3,0.42,0.12,0.9), r.randf()), t*0.6, 0.3)
			var fc := Vector3(r.randf_range(-0.5,0.5),0.85,r.randf_range(-0.2,0.7)).normalized(); var sx := fc.cross(Vector3.RIGHT).normalized(); var sy := fc.cross(sx)
			for ring in 2:
				for i in 15:
					var a := i*TAU/15.0+ring*0.2
					var o := (sx*sin(a)+sy*cos(a))
					f.leaf(top+o*0.085+fc*0.015*ring, (o+fc*(0.18+0.25*ring)).normalized(), o.cross(fc).normalized(), 0.20-0.03*ring, 0.085, (fc+o*0.3).normalized(), Color(0.95,0.55,0.05).lerp(Color(1.0,0.78,0.12), r.randf()), 0.8, 0.12)
			for i in 26:
				var a := i*2.4
				var rd := 0.022*sqrt(float(i))
				var o := (sx*sin(a)+sy*cos(a))
				f.leaf(top+o*rd+fc*(0.045-rd*0.2), (o*0.6+fc).normalized(), o.cross(fc).normalized() if o.length()>0.1 else sx, 0.05, 0.05, (fc+o*0.5).normalized(), Color(0.13,0.06,0.02).lerp(Color(0.36,0.18,0.05), rd/0.11), 0.8)
		"flower":
			for k in 5:
				var b0 := Vector3(r.randf_range(-0.25,0.25),0,r.randf_range(-0.25,0.25))
				var tp := b0+Vector3(r.randf_range(-0.06,0.06),r.randf_range(0.3,0.5),0)
				f.leaf(b0,(tp-b0).normalized(),Vector3.RIGHT,(tp-b0).length(),0.025,Vector3.UP,Color(0.2,0.32,0.08,0.7),0.4,0.0)
				for i in 7:
					var a := i*0.8976
					var o := Vector3(sin(a),0.35,cos(a)).normalized()
					f.leaf(tp,o,o.cross(Vector3.UP).normalized(),0.075,0.05,Vector3.UP,[Color(0.95,0.94,0.88),Color(0.72,0.55,0.95),Color(0.9,0.3,0.2)][v],0.5)
		"grass":
			_grass(f, r)
	return f.arr()
static func jobs() -> Array:
	var r := []
	for w in WEAPONS:
		r.append(["w_" + w, weapon.bind(w), 0.022 if w in ["hammer","sack","pack","bossspear","spear","pitch","saw","execaxe"] else 0.0135])
	for q in [["rock",4,0.085],["cliff",2,0.17],["debstone",3,0.03],["debwood",3,0.016],["debclay",2,0.02],["trunk",3,0.10],["deadtree",2,0.085],["goldtrunk",2,0.12],["log",1,0.06],["stump",1,0.05],["colbase",1,0.055],["coldrum",3,0.05],["colcap",1,0.05],["wall",3,0.06],["gothwall",1,0.075],["arch",1,0.08],["statue",1,0.05],["crate",1,0.03],["barrel",1,0.028],["urn",1,0.026],["cart",1,0.045],["stall",1,0.042],["house",2,0.11],["roof",1,0.09],["fountain",1,0.065],["brazier",1,0.024],["spikes",1,0.045],["gallows",1,0.05],["pole",1,0.035],["grave",3,0.036],["sarc",1,0.045],["sarclid",1,0.04],["coffin",1,0.028],["bed",1,0.032],["optable",1,0.034],["candles",1,0.016],["bones",1,0.022],["cage",1,0.028],["ironfence",1,0.026],["chest",1,0.028],["chestlid",1,0.028],["obelisk",1,0.05],["plank",1,0.02]]:
		for v in q[1]:
			r.append(["p_%s%d" % [q[0], v], prop.bind(q[0], v), q[2]])
	return r
static func foliage_jobs() -> Array:
	var r := []
	for q in [["leaves",3],["goldleaves",2],["bush",3],["fern",2],["sunflower",3],["flower",3],["grass",3]]:
		for v in q[1]:
			r.append(["f_%s%d" % [q[0], v], foliage.bind(q[0], v)])
	return r
static func _grass(f: Fol, r: RandomNumberGenerator) -> void:
	for k in 9:
		var a := r.randf() * TAU; var rd := 0.24 * sqrt(r.randf()); var p := Vector3(sin(a) * rd, 0, cos(a) * rd)
		var fa := r.randf() * TAU; var o := Vector3(sin(fa), 0, cos(fa)); var sd := Vector3(o.z, 0, -o.x)
		var H := r.randf_range(0.34, 0.62); var W := r.randf_range(0.028, 0.045); var ln := r.randf_range(0.12, 0.3); var b := f.V.size(); var tone := r.randf()
		for q in 4:
			var t := q / 3.0; var w2 := W * (1.0 - t * t); var pc := p + o * ln * t * t + Vector3(0, H * t * (1.0 - 0.12 * t), 0); var cl := Color(tone, tone, tone, 0.25 + 0.75 * t)
			for s in ([-1.0, 1.0] if q < 3 else [0.0]):
				f.V.append(pc + sd * w2 * s); f.N.append((Vector3.UP + sd * 0.3 * s).normalized()); f.C.append(cl); f.U.append(Vector2(s * 0.5 + 0.5, t)); f.U2.append(Vector2(p.x, p.z))
		f.I.append_array(PackedInt32Array([b, b+1, b+2, b+1, b+3, b+2, b+2, b+3, b+4, b+3, b+5, b+4, b+4, b+5, b+6]))

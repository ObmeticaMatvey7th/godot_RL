class_name SdfSculpt
extends RefCounted
## Скульптинг через поля расстояний -> полигональная сетка (surface nets).
## Формат вершин: COLOR.rgb = тон, COLOR.a = AO, UV = (металл, шероховатость), UV2 = (вес второго материала, свечение/SSS)
class Prim:
	var t := 0
	var inv := Transform3D()
	var a := Vector3.ZERO
	var r := 0.0
	var r2 := 0.0
	var h := 0.0
	var k := 0.0
	var op := 0
	var m: Array
	var c := Vector3.ZERO
	var br := 0.0
var prims: Array[Prim] = []
var k := 0.02
var op := 0
var xf := Transform3D()
var noise := FastNoiseLite.new()
var namp := 0.0
var lo := Vector3.INF
var hi := -Vector3.INF
var extra: Array = [] # готовые куски геометрии (лезвия)
var ids := false # true: UV2.x хранит номер материала (Mats.L), а не вес материала B
func _u2(m: Array) -> Vector2: return Vector2((float(m[5]) if m.size() > 5 else 0.0) if ids else m[3], m[4])

func _init(amp := 0.0, freq := 3.0, sd := 1) -> void:
	namp = amp; noise.frequency = freq; noise.seed = sd; noise.fractal_octaves = 3
func _add(t: int, x: Transform3D, br: float, m: Array) -> Prim:
	var p := Prim.new(); p.t = t; x = xf * x; p.inv = x.affine_inverse(); p.k = k; p.op = op; p.m = m
	p.c = x.origin; p.br = br; prims.append(p)
	if op == 0:
		var e := Vector3.ONE * (br + namp)
		lo = lo.min(p.c - e); hi = hi.max(p.c + e)
	return p
func _rot(deg: Vector3) -> Basis: return Basis.from_euler(deg * PI / 180.0)
func ell(c: Vector3, r: Vector3, m: Array, rot := Vector3.ZERO) -> SdfSculpt:
	var p := _add(0, Transform3D(_rot(rot), c), maxf(r.x, maxf(r.y, r.z)), m); p.a = r; return self
func cap(a: Vector3, b: Vector3, r1: float, r2: float, m: Array) -> SdfSculpt:
	var d := b - a; var h := maxf(d.length(), 0.0001); var y := d / h
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	var p := _add(1, Transform3D(Basis(x, y, x.cross(y)), a), 0.0, m); p.r = r1; p.r2 = r2; p.h = h
	p.c = xf * ((a + b) * 0.5); p.br = h * 0.5 + maxf(r1, r2)
	if op == 0:
		for q in [[a, r1], [b, r2]]:
			var e: Vector3 = Vector3.ONE * (q[1] + namp); lo = lo.min(xf * q[0] - e); hi = hi.max(xf * q[0] + e)
	return self
func box(c: Vector3, half: Vector3, r: float, m: Array, rot := Vector3.ZERO) -> SdfSculpt:
	var keep_lo := lo; var keep_hi := hi
	var x := Transform3D(_rot(rot), c); var p := _add(2, x, half.length(), m); p.a = half - Vector3.ONE * r; p.r = r
	if op == 0:
		var bb := (xf * x) * AABB(-half, half * 2.0); lo = keep_lo.min(bb.position - Vector3.ONE * namp); hi = keep_hi.max(bb.end + Vector3.ONE * namp)
	return self
func cyl(c: Vector3, r: float, hh: float, rnd: float, m: Array, rot := Vector3.ZERO, r_top := -1.0) -> SdfSculpt:
	var keep_lo := lo; var keep_hi := hi; var rm := maxf(r, r_top)
	var x := Transform3D(_rot(rot), c); var p := _add(3, x, Vector2(rm, hh).length(), m); p.r = r; p.h = hh; p.r2 = rnd; p.a.x = r if r_top < 0.0 else r_top
	if op == 0:
		var bb := (xf * x) * AABB(-Vector3(rm, hh, rm), Vector3(rm, hh, rm) * 2.0); lo = keep_lo.min(bb.position - Vector3.ONE * namp); hi = keep_hi.max(bb.end + Vector3.ONE * namp)
	return self
func tor(c: Vector3, R: float, r: float, m: Array, rot := Vector3.ZERO) -> SdfSculpt:
	var p := _add(4, Transform3D(_rot(rot), c), R + r, m); p.r = R; p.r2 = r; return self

func _d(p: Prim, w: Vector3) -> float:
	var q := p.inv * w
	match p.t:
		0:
			var r := p.a; var k0 := (q / r).length(); var k1 := (q / (r * r)).length()
			return k0 * (k0 - 1.0) / maxf(k1, 0.0001)
		1:
			var x := Vector2(q.x, q.z).length(); var b := (p.r - p.r2) / p.h
			if absf(b) >= 1.0: return minf(q.length() - p.r, (q - Vector3(0, p.h, 0)).length() - p.r2)
			var a := sqrt(1.0 - b * b); var kk := -b * x + a * q.y
			if kk < 0.0: return Vector2(x, q.y).length() - p.r
			if kk > a * p.h: return Vector2(x, q.y - p.h).length() - p.r2
			return x * a + q.y * b - p.r
		2:
			var d := q.abs() - p.a
			return d.max(Vector3.ZERO).length() + minf(maxf(d.x, maxf(d.y, d.z)), 0.0) - p.r
		3:
			var rr := lerpf(p.r, p.a.x, clampf(q.y / p.h * 0.5 + 0.5, 0.0, 1.0))
			var dx := Vector2(q.x, q.z).length() - rr + p.r2; var dy := absf(q.y) - p.h + p.r2
			return Vector2(maxf(dx, 0.0), maxf(dy, 0.0)).length() + minf(maxf(dx, dy), 0.0) - p.r2
		_:
			return Vector2(Vector2(q.x, q.z).length() - p.r, q.y).length() - p.r2
func sd(w: Vector3) -> float:
	var d := 1e3
	for p in prims:
		if p.op == 0:
			var lb := w.distance_to(p.c) - p.br
			if lb > d + p.k: continue
			var e := _d(p, w)
			if p.k > 0.0:
				var hh := maxf(p.k - absf(d - e), 0.0) / p.k; d = minf(d, e) - hh * hh * p.k * 0.25
			else: d = minf(d, e)
		else:
			if w.distance_to(p.c) - p.br > -d + p.k: continue
			var e := -_d(p, w)
			if p.k > 0.0:
				var hh := maxf(p.k - absf(d - e), 0.0) / p.k; d = maxf(d, e) + hh * hh * p.k * 0.25
			else: d = maxf(d, e)
	if namp > 0.0 and absf(d) < namp * 4.0 + 0.3: d += noise.get_noise_3dv(w) * namp
	return d
func mat_at(w: Vector3) -> Array:
	var best := 1e9; var m: Array = prims[0].m
	for p in prims:
		if p.op != 0: continue
		var e := _d(p, w)
		if e < best: best = e; m = p.m
	return m
## Возвращает массивы поверхности
func build(vx: float) -> Array:
	var l := lo - Vector3.ONE * vx * 2.0; var sz := hi - lo + Vector3.ONE * vx * 4.0
	var nx := int(ceil(sz.x / vx)) + 1; var ny := int(ceil(sz.y / vx)) + 1; var nz := int(ceil(sz.z / vx)) + 1
	var g := PackedFloat32Array(); g.resize(nx * ny * nz)
	var i := 0
	for z in nz:
		for y in ny:
			var x := 0
			while x < nx:
				var v := sd(l + Vector3(x, y, z) * vx); g[i] = v; i += 1; x += 1
				# пропуск заведомо пустых/полных ячеек
				var skip := int((absf(v) - namp) / vx * 0.55) - 1
				while skip > 0 and x < nx: g[i] = v; i += 1; x += 1; skip -= 1
	var vi := PackedInt32Array(); vi.resize(nx * ny * nz); vi.fill(-1)
	var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var U := PackedVector2Array(); var U2 := PackedVector2Array(); var I := PackedInt32Array()
	var sx := 1; var sy := nx; var sz2 := nx * ny
	var off := [0, sx, sy, sx + sy, sz2, sx + sz2, sy + sz2, sx + sy + sz2]
	var edges := [[0,1],[2,3],[4,5],[6,7],[0,2],[1,3],[4,6],[5,7],[0,4],[1,5],[2,6],[3,7]]
	var cp := [Vector3(0,0,0),Vector3(1,0,0),Vector3(0,1,0),Vector3(1,1,0),Vector3(0,0,1),Vector3(1,0,1),Vector3(0,1,1),Vector3(1,1,1)]
	for z in nz - 1:
		for y in ny - 1:
			for x in nx - 1:
				var b := x + y * sy + z * sz2; var s0 := g[b] < 0.0; var mixed := false
				for j in range(1, 8):
					if (g[b + off[j]] < 0.0) != s0: mixed = true; break
				if not mixed: continue
				var sum := Vector3.ZERO; var n := 0
				for e in edges:
					var a0 := g[b + off[e[0]]]; var a1 := g[b + off[e[1]]]
					if (a0 < 0.0) != (a1 < 0.0):
						sum += (cp[e[0]] as Vector3).lerp(cp[e[1]], a0 / (a0 - a1)); n += 1
				var pos := l + (Vector3(x, y, z) + sum / n) * vx
				vi[b] = V.size(); V.append(pos)
				var ep := vx * 0.6
				var k1 := Vector3(1,-1,-1); var k2 := Vector3(-1,-1,1); var k3 := Vector3(-1,1,-1); var k4 := Vector3(1,1,1)
				var nn := (k1 * sd(pos + k1 * ep) + k2 * sd(pos + k2 * ep) + k3 * sd(pos + k3 * ep) + k4 * sd(pos + k4 * ep)).normalized()
				N.append(nn)
				var occ := 0.0; var sc := vx * 3.0
				for q in 3:
					var hh := sc * (1 << q); occ += clampf((hh - sd(pos + nn * hh)) / hh, 0.0, 1.0) * [0.45, 0.35, 0.2][q]
				var m := mat_at(pos); var col: Color = m[0]; col.a = clampf(1.0 - occ * 0.95, 0.08, 1.0)
				C.append(col); U.append(Vector2(m[1], m[2])); U2.append(_u2(m))
	for z in range(1, nz - 1):
		for y in range(1, ny - 1):
			for x in range(1, nx - 1):
				var b := x + y * sy + z * sz2; var s := g[b] < 0.0
				if s != (g[b + sx] < 0.0): _quad(I, V, N, vi[b], vi[b - sy], vi[b - sy - sz2], vi[b - sz2])
				if s != (g[b + sy] < 0.0): _quad(I, V, N, vi[b], vi[b - sx], vi[b - sx - sz2], vi[b - sz2])
				if s != (g[b + sz2] < 0.0): _quad(I, V, N, vi[b], vi[b - sx], vi[b - sx - sy], vi[b - sy])
	for e in extra:
		var base := V.size(); V.append_array(e[0]); N.append_array(e[1]); C.append_array(e[2]); U.append_array(e[3]); U2.append_array(e[4])
		for q in e[5]: I.append(q + base)
	var arr := []; arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V; arr[Mesh.ARRAY_NORMAL] = N; arr[Mesh.ARRAY_COLOR] = C; arr[Mesh.ARRAY_TEX_UV] = U; arr[Mesh.ARRAY_TEX_UV2] = U2; arr[Mesh.ARRAY_INDEX] = I
	return arr
func _quad(I: PackedInt32Array, V: PackedVector3Array, N: PackedVector3Array, a: int, b: int, c: int, d: int) -> void:
	if a < 0 or b < 0 or c < 0 or d < 0: return
	var gn := (V[b] - V[a]).cross(V[c] - V[a]) + (V[c] - V[a]).cross(V[d] - V[a])
	if gn.dot(N[a] + N[b] + N[c] + N[d]) > 0.0: I.append_array(PackedInt32Array([a, c, b, a, d, c]))
	else: I.append_array(PackedInt32Array([a, b, c, a, c, d]))
## Плоскогранное лезвие. prof: [[y, zмин, zмакс], ...], ромбическое сечение толщиной th
func blade(prof: Array, th: float, m: Array, x := Transform3D()) -> SdfSculpt:
	var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var U := PackedVector2Array(); var U2 := PackedVector2Array(); var I: Array = []
	for i in prof.size() - 1:
		var p0: Array = prof[i]; var p1: Array = prof[i + 1]
		for s in [-1.0, 1.0]:
			var t0: float = th * minf(1.0, (p0[2] - p0[1]) / 0.03); var t1: float = th * minf(1.0, (p1[2] - p1[1]) / 0.03)
			var m0 := Vector3(s * t0, p0[0], (p0[1] + p0[2]) * 0.5); var m1 := Vector3(s * t1, p1[0], (p1[1] + p1[2]) * 0.5)
			for e in [1, 2]:
				var q := [x * Vector3(0, p0[0], p0[e]), x * Vector3(0, p1[0], p1[e]), x * m1, x * m0]
				var n: Vector3 = (q[1] - q[0]).cross(q[3] - q[0]); if n.length() < 1e-9: n = (q[2] - q[1]).cross(q[3] - q[1])
				n = n.normalized(); var outw := x.basis * Vector3(s, 0, 0)
				var flip := n.dot(outw) < 0.0
				if flip: n = -n
				var b := V.size()
				for v in q: V.append(v); N.append(n); C.append(Color(m[0].r, m[0].g, m[0].b, 1.0)); U.append(Vector2(m[1], m[2])); U2.append(_u2(m))
				I.append_array([b, b+1, b+2, b, b+2, b+3] if flip else [b, b+2, b+1, b, b+3, b+2])
	extra.append([V, N, C, U, U2, I]); return self

class_name Kit
# Small modelling kit. Every face knows its size in metres, so the shader can cut lines and edges into it.
var layers := {}          # name -> Array of quads
var shapes := {}          # name -> Array of [Shape3D, Transform3D]
var lamps := []           # [pos, radius, Color]
var L := "base"           # layer receiving faces
var S := "base"           # body receiving shapes
var solid := true
const FIT := {1: Vector2(2.8, 3.6), 8: Vector2(5, 4), 9: Vector2(2.6, 4), 10: Vector2(3, 5)}

func q(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, pat: int, o := {}) -> void:
	if not layers.has(L): layers[L] = []
	var w := (b - a).length(); var h := (d - a).length()
	var w2 := (c - d).length()
	if maxf(w, w2) < .01 or h < .01: return
	var n: Array = o.get("n", [])
	if n.is_empty():
		var nn := (c - a).cross(d - b).normalized()
		n = [nn, nn, nn, nn]
	layers[L].append({a = a, b = b, c = c, d = d, w = maxf(w, w2), h = h, n = n, col = col, pat = pat,
		u0 = o.get("u0", 0.0), v0 = o.get("v0", 0.0), us = o.get("us", 1.0), vs = o.get("vs", 1.0), e = o.get("e", [1, 1, 1, 1])})

func shape(s: Shape3D, xf := Transform3D()) -> void:
	if not solid: return
	if not shapes.has(S): shapes[S] = []
	shapes[S].append([s, xf])

func obox(xf: Transform3D, s: Vector3, col: Color, pat := 0, top = null, tpat := -1) -> void:
	var h := s * .5
	var P := func(x, y, z): return xf * Vector3(x * h.x, y * h.y, z * h.z)
	var tc: Color = col if top == null else top
	var tp := pat if tpat < 0 else tpat
	if tpat < 0 and FIT.has(pat): tp = 0
	var fx := {}; var fz := {}
	if FIT.has(pat):
		var f: Vector2 = FIT[pat]
		var ny := maxf(1, roundf(s.y / f.y)) * f.y / s.y
		fx = {us = maxf(1, roundf(s.x / f.x)) * f.x / s.x, vs = ny}
		fz = {us = maxf(1, roundf(s.z / f.x)) * f.x / s.z, vs = ny}
	q(P.call(-1, -1, 1), P.call(1, -1, 1), P.call(1, 1, 1), P.call(-1, 1, 1), col, pat, fx)
	q(P.call(1, -1, -1), P.call(-1, -1, -1), P.call(-1, 1, -1), P.call(1, 1, -1), col, pat, fx)
	q(P.call(1, -1, 1), P.call(1, -1, -1), P.call(1, 1, -1), P.call(1, 1, 1), col, pat, fz)
	q(P.call(-1, -1, -1), P.call(-1, -1, 1), P.call(-1, 1, 1), P.call(-1, 1, -1), col, pat, fz)
	q(P.call(-1, 1, 1), P.call(1, 1, 1), P.call(1, 1, -1), P.call(-1, 1, -1), tc, tp)
	if (xf * Vector3(0, -h.y, 0)).y > .05 or (xf * Vector3(0, -h.y, 0)).y < -1.0:
		q(P.call(-1, -1, -1), P.call(1, -1, -1), P.call(1, -1, 1), P.call(-1, -1, 1), col, 0)
	var b := BoxShape3D.new(); b.size = s * xf.basis.get_scale()
	shape(b, xf.orthonormalized())

func box(x: float, y: float, z: float, sx: float, sy: float, sz: float, col: Color, pat := 0, top = null, tpat := -1, yaw := 0.0) -> void:
	obox(Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y + sy * .5, z)), Vector3(sx, sy, sz), col, pat, top, tpat)

func ramp(a: Vector3, b: Vector3, w: float, th: float, col: Color, pat := 0) -> void: # a,b on the walking surface
	var d := b - a; var f := d.normalized(); var r := Vector3.UP.cross(f).normalized(); var u := f.cross(r)
	obox(Transform3D(Basis(r, u, f), (a + b) * .5 - u * th * .5), Vector3(w, th, d.length()), col, pat)

func cyl(x: float, y: float, z: float, r0: float, r1: float, h: float, n: int, col: Color, pat := 0, top = null, tpat := -1, under := false) -> void:
	var pts := PackedVector3Array(); var c := Vector3(x, y, z)
	var us := 1.0
	if FIT.has(pat): us = maxf(1, roundf(TAU * maxf(r0, r1) / FIT[pat].x)) * FIT[pat].x / (TAU * maxf(r0, r1))
	var tc: Color = col if top == null else top
	var tp := tpat if tpat >= 0 else (0 if FIT.has(pat) else pat)
	var arc := TAU * maxf(r0, r1) / n
	for i in n:
		var a0 := TAU * i / n; var a1 := TAU * (i + 1) / n
		var d0 := Vector3(cos(a0), 0, sin(a0)); var d1 := Vector3(cos(a1), 0, sin(a1))
		pts.append(c + d0 * r0); pts.append(c + d0 * r1 + Vector3.UP * h)
		var k := (r0 - r1) / h
		var n0 := (d0 + Vector3.UP * k).normalized(); var n1 := (d1 + Vector3.UP * k).normalized()
		if n < 10: n0 = ((d0 + d1) * .5 + Vector3.UP * k).normalized(); n1 = n0
		var sharp := 1 if n < 10 else 0
		q(c + d1 * r0, c + d0 * r0, c + d0 * r1 + Vector3.UP * h, c + d1 * r1 + Vector3.UP * h, col, pat, {u0 = -arc * (i + 1), us = us, e = [sharp, 1, sharp, 1], n = [n1, n0, n0, n1]})
		if r1 > .02: _fan(c + Vector3.UP * h, d0 * r1, d1 * r1, tc, tp, false)
		if under and r0 > .02: _fan(c, d0 * r0, d1 * r0, col, 0, true)
	var s := ConvexPolygonShape3D.new(); s.points = pts
	shape(s)

func _fan(c: Vector3, p0: Vector3, p1: Vector3, col: Color, pat: int, down: bool) -> void:
	if not layers.has(L): layers[L] = []
	layers[L].append({fan = 1, a = c, b = c + p0, c = c + p1, down = down, col = col, pat = pat, r = p0.length()})

func lathe(c: Vector3, prof: Array, n: int, col: Color, pat := 0, o := {}) -> void: # prof: [Vector2(r, y)...] going up
	var inn: bool = o.get("inside", false); var skip = o.get("skip"); var sc: Vector3 = o.get("scale", Vector3.ONE)
	var faces := PackedVector3Array(); var us := 1.0; var rm := 0.0
	for p in prof: rm = maxf(rm, p.x)
	if FIT.has(pat): us = maxf(1, roundf(TAU * rm / FIT[pat].x)) * FIT[pat].x / (TAU * rm)
	var v := 0.0
	for j in prof.size() - 1:
		var p0: Vector2 = prof[j]; var p1: Vector2 = prof[j + 1]
		var h := p0.distance_to(p1); var sl := Vector2(p1.y - p0.y, p0.x - p1.x).normalized()
		for i in n:
			var a0 := TAU * i / n; var a1 := TAU * (i + 1) / n
			if skip != null and skip.call((a0 + a1) * .5, (p0.y + p1.y) * .5): continue
			var d0 := Vector3(cos(a0), 0, sin(a0)); var d1 := Vector3(cos(a1), 0, sin(a1))
			var A := c + (d1 * p0.x + Vector3.UP * p0.y) * sc; var B := c + (d0 * p0.x + Vector3.UP * p0.y) * sc
			var C := c + (d0 * p1.x + Vector3.UP * p1.y) * sc; var D := c + (d1 * p1.x + Vector3.UP * p1.y) * sc
			var n0 := ((d0 * sl.x + Vector3.UP * sl.y) / sc).normalized(); var n1 := ((d1 * sl.x + Vector3.UP * sl.y) / sc).normalized()
			var opt := {u0 = -TAU * rm * (i + 1) / n, v0 = v, us = us, e = [0, 0, 0, 0], n = [n1, n0, n0, n1]}
			if inn:
				opt.n = [-n0, -n1, -n1, -n0]; q(B, A, D, C, col, pat, opt)
			else: q(A, B, C, D, col, pat, opt)
			faces.append_array([A, C, B, A, D, C])
		v += h
	if solid and not o.get("ghost", false):
		var s := ConcavePolygonShape3D.new(); s.backface_collision = true; s.set_faces(faces); shape(s)

func ball(c: Vector3, r: Vector3, col: Color, pat := 0, n := 16, o := {}) -> void:
	var p := []; var m := n / 2
	for j in m + 1: var a := PI * j / m - PI / 2; p.append(Vector2(cos(a), sin(a)))
	o = o.duplicate(); o.scale = r
	lathe(c, p, n, col, pat, o)

func tube(pts: Array, r: float, col: Color, pat := 0, n := 8, closed := false) -> void:
	var rings := []; var m := pts.size(); var len := 0.0; var faces := PackedVector3Array(); var lens := [0.0]
	var ref := Vector3.UP
	for i in m:
		var a: Vector3 = pts[(i - 1 + m) % m] if closed or i > 0 else pts[0]
		var b: Vector3 = pts[(i + 1) % m] if closed or i < m - 1 else pts[m - 1]
		var t := (b - a).normalized()
		if absf(t.dot(ref)) > .95: ref = Vector3.RIGHT if absf(t.x) < .8 else Vector3.FORWARD
		var s := t.cross(ref).normalized(); ref = s.cross(t).normalized()
		var ring := []
		for k in n: var an := TAU * k / n; ring.append(s * cos(an) + ref * sin(an))
		rings.append(ring)
	for i in (m if closed else m - 1):
		var j := (i + 1) % m; var p0: Vector3 = pts[i]; var p1: Vector3 = pts[j]; var l := p0.distance_to(p1)
		for k in n:
			var k1 := (k + 1) % n
			var n0: Vector3 = rings[i][k]; var n1: Vector3 = rings[i][k1]; var n2: Vector3 = rings[j][k1]; var n3: Vector3 = rings[j][k]
			var A := p0 + n0 * r; var B := p0 + n1 * r; var C := p1 + n2 * r; var D := p1 + n3 * r
			if (B - A).cross(D - A).dot(n0 + n1) < 0:
				q(B, A, D, C, col, pat, {u0 = -r * TAU * (k + 1) / n, v0 = len, e = [0, 0, 0, 0], n = [n1, n0, n3, n2]})
			else: q(A, B, C, D, col, pat, {u0 = r * TAU * k / n, v0 = len, e = [0, 0, 0, 0], n = [n0, n1, n2, n3]})
			faces.append_array([A, C, B, A, D, C])
		len += l
	var s := ConcavePolygonShape3D.new(); s.backface_collision = true; s.set_faces(faces); shape(s)

# a flat plate with rectangular holes; local x = u, y = v, z = thickness
func panel(xf: Transform3D, u0: float, v0: float, u1: float, v1: float, t: float, holes: Array, col: Color, pat := 0, o := {}) -> void:
	var us: Array = [u0, u1] + o.get("cu", []); var vs: Array = [v0, v1] + o.get("cv", [])
	for h in holes: us += [h[0], h[2]]; vs += [h[1], h[3]]
	var clean := func(a: Array, lo: float, hi: float) -> Array:
		a.sort(); var r := []
		for x in a: if x >= lo - .001 and x <= hi + .001 and (r.is_empty() or x - r[-1] > .01): r.append(x)
		return r
	us = clean.call(us, u0, u1); vs = clean.call(vs, v0, v1)
	var nu := us.size() - 1; var nv := vs.size() - 1
	var full := func(i: int, j: int) -> bool:
		if i < 0 or j < 0 or i >= nu or j >= nv: return false
		var x: float = (us[i] + us[i + 1]) * .5; var y: float = (vs[j] + vs[j + 1]) * .5
		for h in holes: if x > h[0] and x < h[2] and y > h[1] and y < h[3]: return false
		return true
	var fn = o.get("colfn"); var bc: Color = o.get("bcol", col); var bp: int = o.get("bpat", pat); var z := t * .5
	for i in nu: for j in nv:
		if not full.call(i, j): continue
		var a: float = us[i]; var b: float = us[i + 1]; var c: float = vs[j]; var d: float = vs[j + 1]
		var cl := col; var pt := pat
		if fn != null: var r = fn.call((a + b) * .5, (c + d) * .5); cl = r[0]; pt = r[1]
		var L_: bool = full.call(i - 1, j); var R_: bool = full.call(i + 1, j); var D_: bool = full.call(i, j - 1); var U_: bool = full.call(i, j + 1)
		var e := [0 if L_ else 1, 0 if D_ else 1, 0 if R_ else 1, 0 if U_ else 1]
		q(xf * Vector3(a, c, z), xf * Vector3(b, c, z), xf * Vector3(b, d, z), xf * Vector3(a, d, z), cl, pt, {u0 = a, v0 = c, e = e})
		if not o.get("noback", false):
			q(xf * Vector3(b, c, -z), xf * Vector3(a, c, -z), xf * Vector3(a, d, -z), xf * Vector3(b, d, -z), bc if fn == null else cl, bp, {u0 = -b, v0 = c, e = [e[2], e[1], e[0], e[3]]})
		if not L_: q(xf * Vector3(a, c, -z), xf * Vector3(a, c, z), xf * Vector3(a, d, z), xf * Vector3(a, d, -z), cl, 0)
		if not R_: q(xf * Vector3(b, c, z), xf * Vector3(b, c, -z), xf * Vector3(b, d, -z), xf * Vector3(b, d, z), cl, 0)
		if not U_: q(xf * Vector3(a, d, z), xf * Vector3(b, d, z), xf * Vector3(b, d, -z), xf * Vector3(a, d, -z), cl, 0)
		if not D_: q(xf * Vector3(a, c, -z), xf * Vector3(b, c, -z), xf * Vector3(b, c, z), xf * Vector3(a, c, z), cl, 0)
		var s := BoxShape3D.new(); s.size = Vector3(b - a, d - c, t); shape(s, xf * Transform3D(Basis(), Vector3((a + b) * .5, (c + d) * .5, 0)))

func wall(x0: float, z0: float, x1: float, z1: float, y: float, h: float, t: float, holes: Array, col: Color, pat := 0, o := {}) -> void: # outside is on the right of x0,z0 -> x1,z1
	var d := Vector3(x1 - x0, 0, z1 - z0); var l := d.length(); d /= l
	panel(Transform3D(Basis(d, Vector3.UP, d.cross(Vector3.UP)), Vector3(x0, y, z0)), 0, 0, l, h, t, holes, col, pat, o)

func slab(x0: float, z0: float, x1: float, z1: float, y: float, t: float, holes: Array, col: Color, pat := 4, o := {}) -> void: # y = top, holes [x0,z0,x1,z1]
	var hs := []
	for h in holes: hs.append([h[0], -h[3], h[2], -h[1]])
	if o.has("cv"): o.cv = o.cv.map(func(v): return -v)
	panel(Transform3D(Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), Vector3(0, y - t * .5, 0)), x0, -z1, x1, -z0, t, hs, col, pat, o)

func wedge(c: Vector3, r0: float, r1: float, a0: float, a1: float, y0: float, y1: float, th: float, col: Color, pat := 0, joined := false) -> void: # walking surface piece of a spiral
	var d0 := Vector3(cos(a0), 0, sin(a0)); var d1 := Vector3(cos(a1), 0, sin(a1)); var Y := Vector3.UP
	var a := c + d0 * r0 + Y * y0; var b := c + d0 * r1 + Y * y0; var e := c + d1 * r1 + Y * y1; var f := c + d1 * r0 + Y * y1; var T := Y * th
	var j := 0 if joined else 1
	var um := (r0 + r1) * .5
	q(b, a, f, e, col, pat, {e = [1, j, 1, j], v0 = um * a0, us = 1.0})
	q(a - T, b - T, e - T, f - T, col, 0, {e = [1, j, 1, j]})
	q(e - T, b - T, b, e, col, 0, {e = [j, 1, j, 1]}); q(a - T, f - T, f, a, col, 0, {e = [j, 1, j, 1]})
	if not joined: q(b - T, a - T, a, b, col, 0); q(f - T, e - T, e, f, col, 0)
	var s := ConvexPolygonShape3D.new(); s.points = PackedVector3Array([a, b, e, f, a - T, b - T, e - T, f - T]); shape(s)

# ---- meshes ----
static func half4(b: PackedFloat32Array, x: float, y: float, z: float, w: float) -> void:
	b.append(x); b.append(y); b.append(z); b.append(w)

static func mesh(quads: Array, sub: float, light = null, prune := false) -> ArrayMesh: # light: Callable(pos, normal) -> [sun, ao, Color]
	var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var U := PackedVector2Array(); var U2 := PackedVector2Array()
	var K0 := PackedByteArray(); var K1 := PackedFloat32Array(); var I := PackedInt32Array()
	for f in quads:
		var col: Color = f.col; col.a = (f.pat + .02) / 31.0
		if f.has("fan"):
			var nn := Vector3.DOWN if f.down else Vector3.UP
			var rings := maxi(1, int(ceil(f.r / sub))); var base := V.size()
			for j in rings + 1:
				var t := float(j) / rings
				for k in 2:
					var p: Vector3 = f.a.lerp(f.b if k == 0 else f.c, t)
					var lp: Vector3 = f.a.lerp(f.b if k == 0 else f.c, minf(t, 1 - .06 / f.r))
					V.append(p); N.append(nn); C.append(col); U.append(Vector2(p.x - f.a.x, p.z - f.a.z)); half4(K1, 99, 99, 99, maxf(0, f.r * (1 - t)))
					_l(light, lp, nn, U2, K0)
			for j in rings:
				var i := base + j * 2
				if f.down: I.append_array([i, i + 3, i + 2] + ([i, i + 1, i + 3] if j > 0 else []))
				else: I.append_array([i, i + 2, i + 3] + ([i, i + 3, i + 1] if j > 0 else []))
			continue
		var nx := clampi(int(ceil(f.w / sub)), 1, 100); var ny := clampi(int(ceil(f.h / sub)), 1, 100)
		var b0 := V.size(); var sum := 0.0
		for j in ny + 1: for i in nx + 1:
			var s := float(i) / nx; var t := float(j) / ny
			var p: Vector3 = f.a.lerp(f.b, s).lerp(f.d.lerp(f.c, s), t)
			var n: Vector3 = f.n[0].lerp(f.n[1], s).lerp(f.n[3].lerp(f.n[2], s), t).normalized()
			var s2 := clampf(s, .07 / f.w, 1 - .07 / f.w); var t2 := clampf(t, .07 / f.h, 1 - .07 / f.h)
			var lp: Vector3 = f.a.lerp(f.b, s2).lerp(f.d.lerp(f.c, s2), t2)
			V.append(p); N.append(n); C.append(col); U.append(Vector2((f.u0 + s * f.w) * f.us, (f.v0 + t * f.h) * f.vs))
			half4(K1, s * f.w if f.e[0] else 99.0, t * f.h if f.e[1] else 99.0, (1 - s) * f.w if f.e[2] else 99.0, (1 - t) * f.h if f.e[3] else 99.0)
			sum += _l(light, lp, n, U2, K0)
		if prune and sum <= .001 * (nx + 1) * (ny + 1): # buried inside something, never seen
			V.resize(b0); N.resize(b0); C.resize(b0); U.resize(b0); U2.resize(b0); K0.resize(b0 * 4); K1.resize(b0 * 4); continue
		for j in ny: for i in nx:
			var a := b0 + j * (nx + 1) + i; var d := a + nx + 1
			I.append_array([a, d, d + 1, a, d + 1, a + 1])
	if I.is_empty(): return null
	var arr := []; arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V; arr[Mesh.ARRAY_NORMAL] = N; arr[Mesh.ARRAY_COLOR] = C; arr[Mesh.ARRAY_TEX_UV] = U; arr[Mesh.ARRAY_TEX_UV2] = U2
	arr[Mesh.ARRAY_CUSTOM0] = K0; arr[Mesh.ARRAY_CUSTOM1] = K1; arr[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	return m

static func _l(light, p: Vector3, n: Vector3, U2: PackedVector2Array, K0: PackedByteArray) -> float:
	var r: Array = light.call(p, n) if light != null else [clampf(n.dot(Vector3(.45, .72, .53)) * 1.2, 0, 1), .8, Color(0, 0, 0)]
	U2.append(Vector2(r[0], r[1])); K0.append_array([int(clampf(r[2].r, 0, 1) * 255), int(clampf(r[2].g, 0, 1) * 255), int(clampf(r[2].b, 0, 1) * 255), 255])
	return r[1]

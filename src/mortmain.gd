class_name Mortmain
extends Kit
# The city. Units are metres, y is up, north is -z. Everything placed by hand; ents are things that move, talk or vanish.
var ents := []
const MINT := Color(.42, .93, .70); const SALMON := Color(1, .52, .44); const GOLD := Color(1, .76, .14); const UV := Color(.42, .20, .92)
const TEAL := Color(.05, .58, .58); const PINK := Color(1, .38, .68); const LILAC := Color(.78, .62, 1); const LIME := Color(.74, .95, .22)
const CREAM := Color(.98, .92, .74); const ORANGE := Color(1, .55, .10); const SKY := Color(.36, .76, 1); const WINE := Color(.55, .10, .36)
const RED := Color(.97, .03, .07); const NAVY := Color(.16, .14, .42); const BONE := Color(.93, .86, .70); const PLUM := Color(.36, .10, .42)

func E(t: String, p: Vector3, o := {}) -> void: o.t = t; o.p = p; ents.append(o)
func coins(a: Vector3, b: Vector3, n: int, arc := 0.0) -> void:
	for i in n: var t := i / maxf(1, n - 1); E("coin", a.lerp(b, t) + Vector3.UP * arc * sin(t * PI))
func ring(c: Vector3, r: float, n: int) -> void:
	for i in n: E("coin", c + Vector3(cos(TAU * i / n), 0, sin(TAU * i / n)) * r)
func on(layer: String, f: Callable) -> void:
	var a := L; var b := S; L = layer; S = layer; f.call(); L = a; S = b
func rope(p: Vector3, h: float, r := .32) -> void: # anything striped gold and teal can be climbed
	var b := S; S = "climb"; cyl(p.x, p.y, p.z, r, r, h, 8, GOLD, 12, GOLD, 0); S = b
	solid = false; cyl(p.x, p.y + h, p.z, r * 1.7, r * 1.2, .3, 8, WINE, 0, null, -1, true); solid = true; E("rope", p, {h = h, r = r})
func lamp(x: float, y: float, z: float, c := GOLD, h := 5.0) -> void:
	cyl(x, y, z, .16, .10, h, 6, NAVY); solid = false
	ball(Vector3(x, y + h + .35, z), Vector3(.5, .5, .5), c, 14, 12); solid = true
	lamps.append([Vector3(x, y + h, z), 13.0, c])
func glow(p: Vector3, r: float, c: Color) -> void: lamps.append([p, r, c])
func sgn(p: Vector3, yaw: float, text: String, s := 1.0, c := CREAM, f := 0) -> void: E("sign", p, {yaw = yaw, text = text, s = s, c = c, f = f})
func bldg(x: float, z: float, w: float, d: float, h: float, col: Color, pat: int, trim: Color) -> void:
	box(x, 0, z, w + .7, 1.1, d + .7, trim, 3)
	box(x, 1.1, z, w, h - 1.8, d, col, pat)
	box(x, h - .7, z, w + 1.0, .7, d + 1.0, trim, 0, trim.lerp(CREAM, .3), 4)
func awn(x: float, y: float, z: float, w: float, d: float, yaw := 0.0) -> void: # red awnings throw you
	on("redbounce", func(): obox(Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, .12), Vector3(x, y, z)), Vector3(w, .35, d), RED, 11))
func tape(xf: Transform3D, w: float, h: float) -> void: on("red", func(): obox(xf, Vector3(w, h, .25), RED, 6))

# ---- things the bailiffs have already taken, left on the roofs ----
func chair(x: float, y: float, z: float, s: float, col: Color, yaw := 0.0) -> void:
	var b := Basis(Vector3.UP, yaw); var P := func(v: Vector3): return Vector3(x, y, z) + b * (v * s)
	for i in 4:
		var o: Vector3 = P.call(Vector3(-1 if i % 2 else 1, 1, -1 if i < 2 else 1))
		obox(Transform3D(b, o), Vector3(.3, 2, .3) * s, col, 15)
	obox(Transform3D(b, P.call(Vector3(0, 2.15, 0))), Vector3(2.6, .3, 2.6) * s, col.lerp(CREAM, .4), 11)
	for k in [-1.1, 0, 1.1]: obox(Transform3D(b, P.call(Vector3(k, 3.5, -1.15))), Vector3(.3, 2.5, .25) * s, col)
	obox(Transform3D(b, P.call(Vector3(0, 4.9, -1.15))), Vector3(2.8, .5, .35) * s, col)
func teacup(x: float, y: float, z: float, s: float, col: Color) -> void:
	cyl(x, y, z, 3.1 * s, 3.4 * s, .3 * s, 20, CREAM, 5)
	var p := []
	for i in 9: var t := i / 8.0; p.append(Vector2((1.0 + 1.2 * pow(t, .55)) * s, (.3 + 2.2 * t) * s))
	lathe(Vector3(x, y, z), p, 20, col, 5); lathe(Vector3(x, y, z), p.map(func(v): return Vector2(v.x - .16 * s, v.y)), 20, CREAM, 0, {inside = true})
	cyl(x, y + .3 * s, z, 1.9 * s, 1.95 * s, 1.1 * s, 20, Color(.5, .25, .08), 5)
	var h := []
	for i in 9: var a := -1.3 + 2.6 * i / 8.0; h.append(Vector3(x + (2.0 + cos(a) * .95) * s, y + (1.5 + sin(a) * .75) * s, z))
	tube(h, .17 * s, col)
func dice(x: float, y: float, z: float, s: float, yaw := .5) -> void: box(x, y, z, s, s, s, CREAM, 2, CREAM, 2, yaw)
func bigkey(x: float, y: float, z: float, s: float, col: Color) -> void:
	var h := []
	for i in 16: h.append(Vector3(x + cos(TAU * i / 16) * 1.5 * s, y + (6.6 + sin(TAU * i / 16) * 1.5) * s, z))
	tube(h, .35 * s, col, 0, 8, true); cyl(x, y, z, .38 * s, .38 * s, 5.2 * s, 10, col)
	box(x + .9 * s, y + .3 * s, z, 1.6 * s, .6 * s, .5 * s, col); box(x + .8 * s, y + 1.5 * s, z, 1.3 * s, .6 * s, .5 * s, col)
func bath(x: float, y: float, z: float, s: float, col: Color) -> void:
	var p := [Vector2(.5, .4), Vector2(1.3, .5), Vector2(1.6, 1.1), Vector2(1.75, 2.0)]
	lathe(Vector3(x, y, z), p.map(func(v): return v * s), 18, col, 0, {scale = Vector3(1.6, 1, 1)})
	lathe(Vector3(x, y, z), p.map(func(v): return Vector2(v.x - .1, v.y) * s), 18, CREAM, 0, {scale = Vector3(1.6, 1, 1), inside = true})
	solid = false
	for i in 4: ball(Vector3(x + (-1.4 if i % 2 else 1.4) * s, y + .3 * s, z + (-.7 if i < 2 else .7) * s), Vector3.ONE * .35 * s, GOLD, 0, 8)
	solid = true; cyl(x, y + .5 * s, z, 1.5 * s, 1.5 * s, .75 * s, 16, SKY, 5)
func tooth(x: float, y: float, z: float, s: float) -> void:
	lathe(Vector3(x, y, z), [Vector2(1.3, 0), Vector2(1.25, 1.2), Vector2(1.55, 2.2), Vector2(1.6, 3.0), Vector2(1.2, 3.6), Vector2(.4, 3.4), Vector2(0, 3.3)].map(func(v): return v * s), 14, CREAM)
func lampshade(x: float, y: float, z: float, s: float, col: Color) -> void:
	cyl(x, y, z, 1.2 * s, 1.0 * s, .4 * s, 14, GOLD); cyl(x, y + .4 * s, z, .18 * s, .18 * s, 3 * s, 8, GOLD)
	cyl(x, y + 3 * s, z, 2.1 * s, 1.2 * s, 2.2 * s, 16, col, 11, CREAM, 14, true); glow(Vector3(x, y + 2.6 * s, z), 12 * s, col)
func telephone(x: float, y: float, z: float, s: float, col: Color) -> void:
	box(x, y, z, 3.4 * s, .9 * s, 2.6 * s, col); box(x, y + .9 * s, z, 2.4 * s, .8 * s, 1.8 * s, col, 0, CREAM, 2)
	box(x, y + 2.0 * s, z, 4.4 * s, .6 * s, .8 * s, NAVY); box(x - 1.7 * s, y + 1.55 * s, z, 1.0 * s, .6 * s, 1.1 * s, NAVY); box(x + 1.7 * s, y + 1.55 * s, z, 1.0 * s, .6 * s, 1.1 * s, NAVY)
	box(x, y + 1.6 * s, z, .5 * s, .5 * s, .6 * s, col)

func build() -> void:
	ground(); plaza(); blocks(); tram(); ministry(); registry(); head(); bank(); tenements(); harbour(); carpark(); farm(); street(); edges(); clamber(); beyond(); people(); lots(); races()

func ground() -> void:
	var fn := func(x: float, mz: float) -> Array:
		var z := -mz
		if absf(x) < 6 or absf(z) < 6: return [LILAC.lerp(NAVY, .35), 4]
		if x > 64 and z > 64: return [LIME.lerp(TEAL, .25), 5]
		if x < -64 and z > 64: return [ORANGE.lerp(PLUM, .45), 4]
		if x < -64 and z < -64: return [PINK.lerp(PLUM, .4), 4]
		if x > 64 and z < -64: return [TEAL.lerp(MINT, .3), 4]
		if absf(x) > 58 or absf(z) > 58: return [PLUM.lerp(LILAC, .3), 4]
		if x > 0 and z < 0: return [MINT.lerp(TEAL, .45), 4]
		if x < 0 and z < 0: return [SALMON.lerp(PLUM, .3), 4]
		return [GOLD.lerp(WINE, .3) if x < 0 else SKY.lerp(UV, .35), 4]
	slab(-120, -120, 120, 120, 0, 1.5, [[-46, 68, 46, 112], [94, 6, 98, 10], [36, 28, 40, 32]], CREAM, 4, {colfn = fn, bpat = 3, cu = [-64.0, -58.0, -6.0, 6.0, 58.0, 64.0], cv = [-64.0, -58.0, -6.0, 6.0, 58.0, 64.0]})
	# the city stands on its own unpaid bills
	solid = false
	var y := -1.5; var k := 0
	for i in 9:
		var h: float = [3.0, 5.0, 2.0, 7.0, 4.0, 9.0, 3.0, 12.0, 20.0][i]; var off := sin(i * 2.4) * 3.0
		var c: Color = [CREAM, MINT, SALMON, BONE, LILAC, CREAM, GOLD, MINT, BONE][i]; y -= h
		if i >= 3: box(off, y, -off, 238 - i * 5, h, 238 - i * 5, c, 11, null, 0, sin(i * 1.7) * .02)
		else:
			for s in 4: var w: Array = [[0, -119, 238, 1], [0, 119, 238, 1], [-119, 0, 1, 238], [119, 0, 1, 238]][s]; box(w[0], y, w[1], w[2], h, w[3], c, 11)
	solid = true
	# parapet with gaps
	for s in 4: for i in 10:
		var p := -108.0 + i * 24.0; var a := [Vector2(p, -119.4), Vector2(119.4, p), Vector2(p, 119.4), Vector2(-119.4, p)][s] as Vector2
		box(a.x, 0, a.y, 1.0 if s % 2 else 19.0, 1.3, 19.0 if s % 2 else 1.0, WINE, 3, GOLD, 0)
	# sewer: harbour -> manhole -> ministry
	var sc := MINT.lerp(TEAL, .35)
	slab(33, 27, 41, 68, -5.2, 1, [], sc, 3); slab(41, 27, 99, 35, -5.2, 1, [], sc, 3); slab(91, 4, 99, 27, -5.2, 1, [], sc, 3)
	var H := 3.7; var Y := -5.2
	wall(33.5, 27, 33.5, 68, Y, H, 1, [], sc, 3); wall(40.5, 68, 40.5, 34.5, Y, H, 1, [], sc, 3); wall(40.5, 34.5, 98.5, 34.5, Y, H, 1, [], sc, 3)
	wall(33, 27.5, 91.5, 27.5, Y, H, 1, [], sc, 3); wall(98.5, 35, 98.5, 4, Y, H, 1, [], sc, 3); wall(91.5, 27.5, 91.5, 4, Y, H, 1, [], sc, 3); wall(91, 4.5, 99, 4.5, Y, H, 1, [], sc, 3)
	rope(Vector3(38, -5.2, 28.7), 6.4); rope(Vector3(96, -5.2, 6.6), 6.4)
	for p in [Vector3(37, -3, 58), Vector3(37, -3, 42), Vector3(52, -3, 31), Vector3(72, -3, 31), Vector3(95, -3, 20)]:
		glow(p, 19, LIME); glow(p + Vector3(0, -1, 0), 15, MINT); solid = false; ball(p + Vector3.UP * 1.0, Vector3.ONE * .4, LIME, 14, 12); solid = true
	coins(Vector3(37, -4.2, 62), Vector3(37, -4.2, 38), 5); coins(Vector3(48, -4.2, 31), Vector3(86, -4.2, 31), 6)
	sgn(Vector3(38, .06, 34.5), 0, "ACCOUNTS\nDRAINABLE", .8, CREAM, 1)

func plaza() -> void:
	cyl(0, 0, 0, 26, 26, .25, 40, CREAM, 2, CREAM, 2)
	cyl(0, .25, 0, 8, 8, .8, 24, LILAC, 5, CREAM, 4); cyl(0, 1.05, 0, 5, 4.4, 3.4, 12, WINE, 3, GOLD, 4)
	# The Debtor
	lathe(Vector3(0, 4.45, 0), [Vector2(3.0, 0), Vector2(2.5, 1.5), Vector2(2.1, 4.0), Vector2(1.6, 5.4), Vector2(2.1, 6.3), Vector2(1.6, 7.4), Vector2(.7, 7.9), Vector2(.7, 8.4)], 16, MINT, 5)
	ball(Vector3(0, 13.6, 0), Vector3(1.0, 1.25, 1.0), MINT, 0, 14)
	for s in [-1, 1]: tube([Vector3(1.6 * s, 11, 0), Vector3(2.8 * s, 12.0, .2), Vector3(2.7 * s, 14.4, 0), Vector3(2.0 * s, 16.2, 0)], .42, MINT, 5)
	cyl(0, 16.2, 0, 3.9, 3.9, .7, 26, GOLD, 5, GOLD, 2, true)
	rope(Vector3(0, 4.4, 3.5), 11.8); ring(Vector3(0, 17.8, 0), 2.5, 6)
	sgn(Vector3(0, 2.8, 4.95), 0, "THE DEBTOR", .8, CREAM); sgn(Vector3(0, 2.0, 5.0), 0, "HE STILL OWES", .45, GOLD, 1)
	for i in 8:
		var a := TAU * (i + .5) / 8; lamp(cos(a) * 22, .25, sin(a) * 22, [GOLD, PINK, MINT, ORANGE][i % 4])
	for i in 4:
		var a := TAU * i / 4 + .22; box(cos(a) * 15, .25, sin(a) * 15, 4, .9, 1.2, TEAL, 11, null, -1, -a + PI / 2)
	ring(Vector3(0, 1.3, 0), 13, 8)
	# your office: an in-tray
	E("tray", Vector3(0, .25, 19), {id = "plaza"})
	for i in 4: box(-10 + i * .15, .25 + i * .32, 14 - i * .1, 4, .3, 5.4, [CREAM, MINT, SALMON, BONE][i], 11, [CREAM, MINT, SALMON, BONE][i], 2, i * .07)

func blocks() -> void:
	var B := [
		[18, -36, 14, 16, 14, TEAL, 1, GOLD], [36, -16, 16, 12, 10, PINK, 9, CREAM], [40, -40, 14, 14, 20, UV, 1, MINT], [52, -27, 8, 16, 26, SALMON, 8, NAVY], [27, -52, 14, 8, 17, LIME, 1, PLUM],
		[-18, -38, 16, 14, 12, GOLD, 10, WINE], [-38, -17, 14, 14, 16, LILAC, 1, WINE], [-40, -38, 16, 14, 9, MINT, 9, NAVY], [-26, -53, 12, 6, 22, ORANGE, 8, PLUM], [-52, -15, 8, 12, 24, SKY, 1, WINE],
		[18, 38, 14, 14, 9, SKY, 9, WINE], [36, 17, 14, 14, 13, ORANGE, 1, TEAL], [51, 18, 8, 16, 19, WINE, 1, GOLD], [27, 53, 14, 6, 14, CREAM, 8, TEAL],
		[-18, 38, 16, 14, 11, PINK, 1, NAVY], [-38, 17, 14, 14, 15, TEAL, 8, SALMON], [-38, 39, 14, 12, 20, GOLD, 1, UV], [-52, 28, 8, 14, 10, MINT, 10, PLUM], [-20, 54, 14, 6, 16, LILAC, 9, ORANGE]]
	for i in B.size():
		var b: Array = B[i]
		if i in [0, 1, 5, 6, 10, 11, 14, 15]: shop(b[0], b[1], b[2], b[3], b[4], b[5], b[6], b[7], 1 if b[1] < 0 else -1, i)
		else: bldg(b[0], b[1], b[2], b[3], b[4], b[5], b[6], b[7])
	teacup(18, 14, -36, 1.7, PINK); chair(40, 20, -40, 1.9, ORANGE, .4); telephone(36, 10, -16, 1.6, LIME); bigkey(27, 17, -52, 1.2, GOLD); dice(52, 26, -31, 3.2)
	bath(-18, 12, -38, 2.2, SKY); lampshade(-38, 16, -17, 1.6, PINK); tooth(-43, 9, -39, 1.7); tooth(-37, 9, -36, 1.2); chair(-26, 22, -53, 1.3, MINT, -.3); teacup(-52, 24, -15, 1.0, GOLD)
	telephone(18, 9, 38, 1.5, PINK); teacup(36, 13, 17, 1.6, MINT); bigkey(51, 19, 20, 1.3, SKY); dice(24, 14, 53, 2.6); dice(29, 14, 53, 1.8, 1.1)
	chair(-18, 11, 38, 1.8, TEAL, 2.4); bath(-38, 15, 17, 1.9, PINK); lampshade(-38, 20, 39, 1.7, MINT); tooth(-52, 10, 28, 1.6); bigkey(-20, 16, 54, 1.0, CREAM)
	# ways up
	rope(Vector3(11, 0, -28.6), 7.4); rope(Vector3(32.4, 0, -40), 20.6); rope(Vector3(-46, 0, -17), 16.6); rope(Vector3(-30.4, 0, 44), 20.6); rope(Vector3(51, 0, 9.4), 19.6); rope(Vector3(-33, 0, -53), 22.6)
	box(12, 0, 29, 3, 3, 3, CREAM, 11, null, 0, .3); box(14.5, 0, 28, 2.4, 5.6, 2.4, SALMON, 11, null, 0, -.2)
	box(-9.2, 0, 34, 2, 2.6, 4, MINT, 11, null, 0); box(-9.2, 0, 40, 2, 5.4, 4, GOLD, 11, null, 0)
	box(27, 0, -11, 2.4, 3.0, 3, LIME, 11, null, 0); box(26, 0, -15, 2.4, 6.2, 3, LILAC, 11, null, 0)
	box(-29.5, 0, -40, 2.6, 3.0, 4, SKY, 11, null, 0); box(-29.5, 0, -36, 2.6, 5.8, 3, PINK, 11, null, 0)
	awn(18, 5, -26.6, 8, 3.4); awn(-38, 6, -8.8, 8, 3.2); awn(-18, 4.4, 29.6, 8, 3.4, PI); awn(36, 5, 25.2, 8, 3); awn(-52, 4, 20, 6, 3, PI); awn(36, 4, -8.6, 9, 3)
	on("red", func():
		ramp(Vector3(-38, 16, -10), Vector3(-38, 15, 10), 2.4, .5, RED, 11); ramp(Vector3(26, 14, -36), Vector3(32.6, 19.9, -38), 2.4, .5, RED, 11)
		ramp(Vector3(43.6, 13, 17), Vector3(46.6, 19, 17), 2.4, .5, RED, 11); ramp(Vector3(-26.5, 11, 38), Vector3(-30.8, 19.9, 39), 2.4, .5, RED, 11))
	coins(Vector3(-38, 17.2, -8), Vector3(-38, 16.2, 8), 6); ring(Vector3(18, 17.6, -36), 2.2, 4); ring(Vector3(40, 25.6, -40), 1.4, 4); ring(Vector3(-18, 17, -38), 2.2, 4)
	ring(Vector3(36, 16.8, 17), 2, 4); ring(Vector3(-38, 18.4, 17), 2, 4); coins(Vector3(52, 30.6, -31), Vector3(52, 30.6, -31), 1); coins(Vector3(-26, 29, -53), Vector3(-26, 29, -53), 1)
	ring(Vector3(-18, 16.4, 38), 1.4, 4); coins(Vector3(18, 7, -25), Vector3(18, 11, -26), 3); coins(Vector3(-18, 7, 28), Vector3(-18, 10, 29), 3)
	E("wire", Vector3(49, 30, -27), {b = Vector3(3.5, 19.5, -2)}); box(49, 26, -27, .4, 4.4, .4, NAVY)
	for l in [[9, 32, MINT], [-9, 32, PINK], [9, -32, ORANGE], [-9, -32, GOLD], [32, 9, PINK], [32, -9, GOLD], [-32, 9, MINT], [-32, -9, ORANGE], [9, 54, GOLD], [-9, 54, GOLD], [56, 9, LIME], [56, -9, LIME], [-56, 9, SKY], [-56, -9, SKY], [9, -56, PINK], [-9, -56, PINK], [45, 30, MINT], [-45, 28, ORANGE], [28, -28, MINT], [-28, -28, SKY], [28, 28, GOLD], [-28, 28, PINK]]: lamp(l[0], 0, l[1], l[2])
	var sg := [[18, 3.4, -27.4, 0, "PAWN", MINT], [36, 7.6, -9.8, 0, "DOORS\n(USED)", CREAM], [-18, 6.6, -30.8, 0, "DENTIST &\nLOANS", UV], [-38, 10.6, -9.8, 0, "MOTHERS\nREFINANCED", GOLD], [18, 6.6, 30.8, PI, "TELEPHONES\nTHAT KNOW", GOLD], [36, 9, 9.8, PI, "TEA ON CREDIT", CREAM], [-18, 7.4, 30.8, PI, "CHAIRS BY\nTHE HOUR", CREAM], [-38, 10.4, 9.8, PI, "BATHS\n(WITNESSED)", PINK]]
	for s in sg: sgn(Vector3(s[0], s[1], s[2]), s[3], s[4], 1.1, s[5])
	for p in [[14, -8], [-14, 9], [30, -24], [-30, -8.5], [-27, 30], [30, 8.4], [8.6, 46], [-9, -46], [46, -9], [-46, 9.4], [9, 60], [-58, -30], [58, 30], [-58, 50], [58, -50], [30, -60]]: E("pig", Vector3(p[0], 0, p[1]))

func shop(x: float, z: float, w: float, d: float, h: float, col: Color, pat: int, trim: Color, f: int, id: int) -> void: # an ordinary building you can walk into; f = which way the door faces
	var y1 := minf(h - 1.0, 8.0); var zf := z + f * (d * .5 - .3); var zb := z - f * (d * .5 - .3); var inn: Color = [ORANGE, CREAM, LIME, PINK, LILAC, SALMON, SKY, MINT][id % 8]; var o := {bcol = inn, bpat = 5}
	var door := [[w * .5 - 1.8, 0, w * .5 + 1.8, 4.6]]; var win := [[w * .5 - 1.3, 4.2, w * .5 + 1.3, 6.8]]
	if f > 0: wall(x - w * .5, zf, x + w * .5, zf, 0, y1, .6, door, col, pat, o); wall(x + w * .5, zb, x - w * .5, zb, 0, y1, .6, win, col, pat, o)
	else: wall(x + w * .5, zf, x - w * .5, zf, 0, y1, .6, door, col, pat, o); wall(x - w * .5, zb, x + w * .5, zb, 0, y1, .6, win, col, pat, o)
	wall(x + w * .5 - .3, z + d * .5, x + w * .5 - .3, z - d * .5, 0, y1, .6, [], col, pat, o); wall(x - w * .5 + .3, z - d * .5, x - w * .5 + .3, z + d * .5, 0, y1, .6, [], col, pat, o)
	box(x, y1, z, w, h - .7 - y1, d, col, pat, inn); box(x, h - .7, z, w + 1.0, .7, d + 1.0, trim, 0, trim.lerp(CREAM, .3), 4)
	slab(x - w * .5 + .6, z - d * .5 + .6, x + w * .5 - .6, z + d * .5 - .6, .12, .12, [], trim, 2); box(x, 4.7, zf + f * .5, 5, .4, 1.2, trim); box(x, 3.7, zb - f * .8, 3.4, .4, 1.6, trim)
	var hw := w * .5 - .6; var hd := d * .5 - .6; var Z := func(k: float) -> float: return z - f * hd * k # -1 at the door, 1 at the back
	for s in [-1, 1]: glow(Vector3(x + s * hw * .5, 6.4, z), 19, GOLD if s < 0 else CREAM); solid = false; cyl(x + s * hw * .5, 6.9, z, .8, .8, .15, 12, GOLD if s < 0 else inn, 14, null, -1, true); solid = true
	match id:
		0: # pawn
			box(x, .1, Z.call(.2), w * .55, 1.4, 1.2, WINE, 15)
			for k in 3: box(x - hw + .7, .1 + k * 1.7, Z.call(.35), 1.3, .3, hd * 1.1, NAVY); box(x - hw + .8, .4 + k * 1.7, Z.call(.1 + k * .2), .9, 1.0, .9, [PINK, GOLD, MINT][k], 2, null, -1, k * .5)
			chair(x + hw - 1.8, .1, Z.call(.75), .9, PINK, .3); bigkey(x + hw - 3.6, .1, Z.call(.8), .7, GOLD); box(x, .1, Z.call(.85), 3, 2.4, 1.6, TEAL, 11)
		1: # used doors, standing about
			for k in 9: box(x + sin(k * 2.3) * hw * .8, .1, Z.call(-.35 + k * .15), 2.2, 3.6, .3, [RED.lerp(ORANGE, .6), TEAL, GOLD, UV, PINK][k % 5], 9, null, -1, k * .9)
			box(x + 3, .1, Z.call(.88), 3, 2.2, 1.4, WINE, 11)
		5: # dentist
			chair(x, .1, Z.call(.3), 1.3, TEAL, 0.0 if f > 0 else PI); lampshade(x + 3, .1, Z.call(.4), .8, CREAM)
			for k in 6: tooth(x - hw + 1.2 + k * (hw * 2 - 2.4) / 5, .1 if k in [2, 3] else .1, Z.call(.85), .5 + (k % 3) * .16)
		6: # mothers, refinanced
			for k in 4: box(x + (-1.5 + k) * hw * .55, 2.4, Z.call(.96), 2.2, 2.8, .25, GOLD, 8); 
			for k in 3: chair(x + (-1 + k) * hw * .6, .1, Z.call(.35 + (k % 2) * .25), .8, [PINK, LILAC, MINT][k], .4 - k * .4)
			box(x, .1, Z.call(.82), 3.4, 2.3, 1.6, PINK, 5)
		10: # telephones that know
			for k in 5: telephone(x + (-1 if k % 2 else 1) * hw * .55, .1, Z.call(-.4 + k * .3), .75 + k * .12, [PINK, GOLD, LIME, SKY, ORANGE][k])
			box(x, .1, Z.call(.86), 3, 2.2, 1.6, UV, 11)
		11: # tea on credit
			for k in 4: cyl(x + (-1 if k % 2 else 1) * hw * .5, .1, Z.call(-.2 + k * .25), .3, .3, 1.5, 8, NAVY); cyl(x + (-1 if k % 2 else 1) * hw * .5, 1.6, Z.call(-.2 + k * .25), 1.5, 1.5, .2, 16, CREAM, 2, null, -1, true); teacup(x + (-1 if k % 2 else 1) * hw * .5, 1.8, Z.call(-.2 + k * .25), .32, [PINK, MINT, GOLD, SKY][k])
			box(x, .1, Z.call(.86), 3, 2.2, 1.6, WINE, 15)
		14: # chairs, by the hour
			for k in 6: chair(x + (-1 + (k % 3)) * hw * .6, .1, Z.call(-.1 + (k / 3) * .55), .62 + (k % 2) * .25, [TEAL, PINK, GOLD, LIME, UV, ORANGE][k], k * .8)
			box(x, .1, Z.call(.9), 3, 2.3, 1.2, GOLD, 11)
		15: # baths, witnessed
			bath(x - hw * .45, .1, Z.call(.2), 1.2, PINK); bath(x + hw * .45, .1, Z.call(.4), 1.2, SKY)
			for k in 5: box(x + (-2 + k) * 1.6, 1.6, Z.call(.97), 1.2, 1.2, .2, CREAM, 8)
			box(x, .1, Z.call(.86), 3, 2.2, 1.4, TEAL, 7)

# ---- ground worth crossing: every district leaves its own things lying about ----
func book(x: float, z: float, s: float, c: Color, yaw: float, y := 0.0) -> void:
	box(x, y, z, 4 * s, .18 * s, 2.8 * s, c, 0, null, -1, yaw); box(x, y + .18 * s, z, 3.8 * s, .7 * s, 2.6 * s, CREAM, 11, null, 11, yaw); box(x, y + .88 * s, z, 4 * s, .18 * s, 2.8 * s, c, 5, null, -1, yaw)
func pencil(a: Vector3, b: Vector3, r: float, c: Color) -> void: # a pencil you can run up
	ramp(a, b, r * 2, r * 1.6, c, 11); var d := (b - a).normalized(); tube([b, b + d * r * 2.4], r * .7, CREAM, 0, 6); tube([b + d * r * 2.4, b + d * r * 3.4], r * .3, NAVY, 0, 6)
func coinpile(x: float, z: float, n: int, r := 2.2) -> void:
	for i in n: cyl(x + sin(i * 2.2) * .35, i * .55, z + cos(i * 1.7) * .35, r, r, .55, 18, GOLD if i % 2 else ORANGE.lerp(GOLD, .5), 11, GOLD, 2)
func spool(x: float, z: float, s: float, c: Color, y := 0.0) -> void:
	cyl(x, y, z, 1.8 * s, 1.8 * s, .4 * s, 16, CREAM); cyl(x, y + .4 * s, z, 1.2 * s, 1.2 * s, 2.0 * s, 16, c, 11); cyl(x, y + 2.4 * s, z, 1.8 * s, 1.8 * s, .4 * s, 16, CREAM, 0, CREAM, 2, true)
func cone(x: float, z: float, s: float) -> void: box(x, 0, z, 2 * s, .25 * s, 2 * s, ORANGE); cyl(x, .25 * s, z, .8 * s, .16 * s, 2.6 * s, 12, ORANGE, 11)
func shoe(x: float, z: float, s: float, yaw: float, c: Color) -> void:
	var b := Basis(Vector3.UP, yaw); var P := Vector3(x, 0, z)
	obox(Transform3D(b, P + Vector3.UP * .3 * s), Vector3(3, .6, 8.4) * s, WINE); obox(Transform3D(b, P + b * Vector3(0, 1.2, 1.6) * s), Vector3(2.8, 1.2, 4.6) * s, c, 5); ball(P + b * Vector3(0, 1.2, 3.8) * s, Vector3(1.5, 1.1, 1.4) * s, c, 5, 14); obox(Transform3D(b, P + b * Vector3(0, 2.0, -2.2) * s), Vector3(2.8, 3.0, 3.4) * s, c, 5)
	for k in 3: obox(Transform3D(b, P + b * Vector3(0, 1.95, .4 + k * 1.0) * s), Vector3(1.8, .25, .3) * s, CREAM)
func clamber() -> void:
	# ministry side: dominoes about to go, and the keys to nothing
	for k in 7: box(65.5 + sin(k * .5) * 1.2, 0, 22 + k * 3.1, 2.6, 1.6 + k * .95, .7, CREAM, 2, CREAM, 0, sin(k * .5) * .4)
	coins(Vector3(65.5, 4, 22), Vector3(66.2, 9.4, 40.6), 5); bigkey(108, 0, -14, 1.5, GOLD); book(106, -4, 1.4, UV, .4); box(108, 0, 12, 5, 2.8, 5, PINK, 9, null, 0, .5); box(110, 0, 17, 4, 5.4, 4, MINT, 9, null, 0, -.2)
	# census side: books left open, pencils leaning
	for k in 5: book(-109 + sin(k * 1.9) * 1.2, -52 + k * 1.2, 1.25, [PINK, TEAL, GOLD, UV, ORANGE][k], .2 * k, k * 1.33)
	pencil(Vector3(-62, .1, -34), Vector3(-66, 5.4, -24.5), 1.0, GOLD); book(-67, -21, 1.5, WINE, .2, 4.0); box(-67, 0, -21, 4, 4, 3, NAVY, 15); pencil(Vector3(-106, .1, 18), Vector3(-104.6, 6.6, 8), .9, PINK); book(-64, 34, 1.7, MINT, .8)
	# bank side: money, in heaps
	for v in [[24, -70, 3], [28.5, -72, 6], [33, -69.5, 9], [-25, -70, 4], [-29.5, -73, 7], [-20, -112, 5], [18, -112, 8], [44, -92, 6]]: coinpile(v[0], v[1], v[2])
	coins(Vector3(24, 3, -70), Vector3(33, 6.6, -69.5), 4)
	# tenements: sewing box
	for v in [[70, -96, 1.0, PINK], [66, -100, 1.5, SKY], [71, -108, 2.0, LIME], [78, -114, 1.4, ORANGE], [112, -86, 1.6, PINK]]: spool(v[0], v[1], v[2], v[3])
	spool(66, -100, .9, GOLD, 4.2); coins(Vector3(66, 8.2, -100), Vector3(71, 7.4, -108), 3)
	for k in 5: cyl(98 + k * 3.4, 0, -114 + sin(k) * 2, 1.5, 1.5, .5 + k * .8, 16, [GOLD, PINK, MINT, SKY, CREAM][k], 5, null, 2)
	# the Mayor's things
	shoe(-104, -58, 1.15, 2.4, NAVY); shoe(-50, -106, 1.15, .7, NAVY); cyl(-108, 0, -100, 3.4, 3.2, 1, 20, GOLD, 5, GOLD, 2); cyl(-108, 1, -100, 2.4, 2.2, 1.2, 20, WINE, 5, CREAM, 2); coins(Vector3(-104, 6.0, -58), Vector3(-104, 6.0, -58), 1); coins(Vector3(-50, 6.0, -106), Vector3(-50, 6.0, -106), 1)
	# long stay: cones and tyres
	for v in [[-60, 74, 1.0], [-60, 80, 1.3], [-61, 88, 1.0], [-107, 104, 1.6], [-100, 110, 1.2], [-90, 112, 1.0], [-108, 92, 1.3]]: cone(v[0], v[1], v[2])
	for k in 4: lathe(Vector3(-76, k * 1.15, 110), [Vector2(1.2, .1), Vector2(2.2, 0), Vector2(2.4, .55), Vector2(2.2, 1.1), Vector2(1.2, 1.0), Vector2(1.2, .1)], 16, NAVY.lerp(LILAC, .15 * (k % 2)), 11)
	# quay: buoys and a dropped anchor
	for v in [[-32, 63.5, PINK], [32, 63.5, ORANGE], [50, 88, MINT], [-52, 100, GOLD]]: cyl(v[0], 0, v[1], 1.6, 1.5, .9, 14, NAVY); lathe(Vector3(v[0], .9, v[1]), [Vector2(1.5, 0), Vector2(1.4, 1), Vector2(.5, 2.6), Vector2(.4, 3.4), Vector2(0, 3.5)], 14, v[2], 11)
	tube([Vector3(53, .6, 60), Vector3(53, 6, 60)], .5, TEAL); tube([Vector3(49.6, 2.6, 60), Vector3(50.6, .8, 60), Vector3(53, .4, 60), Vector3(55.4, .8, 60), Vector3(56.4, 2.6, 60)], .5, TEAL); box(53, 5, 60, 4, .6, .6, TEAL)
	# farm: sacks that have started to sprout
	for v in [[70, 84, 1.2], [72.5, 87.5, .9], [104, 70, 1.3], [66, 76, 1.0], [112, 110, 1.5]]: ball(Vector3(v[0], 1.1 * v[2], v[1]), Vector3(1.5, 1.3, 1.3) * v[2], CREAM, 11, 12); cyl(v[0], 2.2 * v[2], v[1], .4, .7, .5, 10, CREAM); tube([Vector3(v[0], 2.6 * v[2], v[1]), Vector3(v[0] + .6, 3.8 * v[2], v[1])], .12, TEAL, 0, 5); cyl(v[0] + .6, 3.8 * v[2], v[1], .7, .7, .15, 14, GOLD, 2, null, -1, true)

func lots() -> void: # forty things nobody claimed, each somewhere you had to want to go
	var P := [Vector3(14.4, 1.3, -42.8), Vector3(42.4, 1.3, -20.4), Vector3(-24.6, 1.3, -38), Vector3(-43.4, 1.3, -22), Vector3(12.8, 1.3, 33.2), Vector3(41, 1.3, 22), Vector3(-24, 1.3, 43), Vector3(-43, 1.3, 22), # inside the shops
		Vector3(96, -4, 32.6), Vector3(34.6, -4, 29), Vector3(40, 26, -40), Vector3(57.5, 1.3, -57.5), Vector3(-57.5, 1.3, -57.5), Vector3(6.6, 1.3, 96), Vector3(-44, -22.7, 70), Vector3(43, -22.7, 109),
		Vector3(43, -10.7, 101), Vector3(-20, -10.0, 104), Vector3(99.4, 1.4, -15), Vector3(72.6, 9.4, -15.6), Vector3(72.6, 17.4, 15.6), Vector3(99.6, 17.4, 15.6), Vector3(100, 26, -16), Vector3(-99, 1.4, 0),
		Vector3(-86, 42.0, 14), Vector3(-104.8, 28.5, 2), Vector3(-96, 22.4, -90), Vector3(-108, 3.6, -100), Vector3(18, 1.4, -106), Vector3(-19, 13.5, -103), Vector3(8, 49.6, -98), Vector3(-5.6, 61.6, -95.6),
		Vector3(92, 50.6, -80), Vector3(117, 1.3, -117), Vector3(-101, 1.3, 100), Vector3(-88, 34.8, 77), Vector3(88, 29, 88), Vector3(110, 16.5, 82), Vector3(118, 1.3, 118), Vector3(-30, 8.6, -115.6)]
	for i in P.size(): E("lot", P[i], {i = i})
func races() -> void:
	E("race", Vector3(-86, 0, 66.6), {id = "stay", n = "LONG STAY, SHORT TIME", par = 34.0, gold = 26.0, yaw = PI, pts = [Vector3(-101, 3.6, 86), Vector3(-86, 7.6, 100), Vector3(-71, 10.6, 86), Vector3(-86, 14.6, 100), Vector3(-101, 17.6, 86), Vector3(-86, 21.6, 100), Vector3(-71, 24.6, 86), Vector3(-86, 28.6, 98), Vector3(-80, 28.6, 82)]})
	var c := []; for d in [28, 118, 208, 298, 388, 478, 568, 658, 748, 838, 928, 1018, 1090]: c.append(Vector3(-86 + cos(deg_to_rad(d)) * 13.5, minf(33, (d - 20) / 1080.0 * 33) + .6, sin(deg_to_rad(d)) * 13.5))
	E("race", Vector3(-64, 0, -7), {id = "census", n = "CENSUS RUSH", par = 40.0, gold = 31.0, yaw = -PI / 2, pts = c})
	E("race", Vector3(-78, 28, 84), {id = "wire", n = "WIRE TRANSFER", par = 13.0, gold = 8.5, yaw = PI / 2, pts = [Vector3(-60, 29.4, 86.4), Vector3(-36, 25.0, 87.5), Vector3(-4.6, 19.2, 89.6)]})
	var t := []; for v in [[0, 80.0, 1.0], [0, 96.0, 12.5], [0, 111.0, 21.6]]: t.append(Vector3(-v[1] * .7071 + 0.0, v[2], -v[1] * .7071))
	for k in [2, 7, 12, 17]: var a: float = PI / 4 + 1.2 + k * .22; t.append(Vector3(-86 + cos(a) * 12.9, 21.6 + k * .75, -86 + sin(a) * 12.9))
	E("race", Vector3(-54, 0, -66), {id = "tongue", n = "TONGUE TWISTER", par = 24.0, gold = 16.5, yaw = PI / 4, pts = t})

func tram() -> void:
	var P := [Vector2(62, -38), Vector2(62, 38), Vector2(38, 62), Vector2(-38, 62), Vector2(-62, 38), Vector2(-62, -38), Vector2(-38, -62), Vector2(38, -62)]
	for i in 8:
		var a: Vector2 = P[i]; var b: Vector2 = P[(i + 1) % 8]; var d := (b - a).normalized(); var n := Vector2(-d.y, d.x)
		for s in [-1.1, 1.1]: ramp(Vector3(a.x + n.x * s, 11.4, a.y + n.y * s), Vector3(b.x + n.x * s, 11.4, b.y + n.y * s), .5, .6, NAVY, 0)
		var m := int((b - a).length() / 15)
		for k in m + 1:
			var c := a.lerp(b, float(k) / maxi(m, 1)); var road := absf(c.x) < 6 or absf(c.y) < 6
			if k == m or road or absf(c.x) < 15 or absf(c.y) < 15: continue
			lathe(Vector3(c.x, 0, c.y), [Vector2(1.3, 0), Vector2(.75, 1.4), Vector2(.55, 7), Vector2(.7, 9.4), Vector2(1.7, 10.8)], 10, SALMON if k % 2 else GOLD, 5)
	for i in 4: E("tram", Vector3.ZERO, {phase = i / 4.0, path = P})
	# stops you can climb to
	for s in [[57.4, 10.0, 0.0], [-57.4, 10.0, 0.0], [10, 57.0, PI / 2], [-10, -57.4, PI / 2]]:
		var yaw: float = s[2]; box(s[0], 0, s[1], 3.6, 11.4, 3.6, MINT, 1, CREAM, 4); box(s[0], 14.6, s[1], 5, .4, 5, WINE, 11)
		for k in 4: box(s[0] + (-1.6 if k % 2 else 1.6), 11.4, s[1] + (-1.6 if k < 2 else 1.6), .2, 3.2, .2, GOLD)
	for r in [Vector3(55.2, 0, 10), Vector3(-55.2, 0, 10), Vector3(10, 0, 54.8), Vector3(-10, 0, -55.2)]: rope(r, 11.9)
	sgn(Vector3(57.4, 15.4, 10), PI / 2, "TRAM (NEVER ARRIVES, ONLY PASSES)", .7, GOLD); sgn(Vector3(-57.4, 15.4, 10), -PI / 2, "TRAM (NEVER ARRIVES, ONLY PASSES)", .7, GOLD)

func ministry() -> void: # x 70..102, z -18..18, three floors
	var c := UV; var i := LILAC
	var o := {bcol = i, bpat = 9}
	wall(70.5, 18, 70.5, -18, 0, 24, 1, [[16, 0, 20, 5], [6, 8.4, 10, 13]], c, 9, o)
	wall(101.5, -18, 101.5, 18, 0, 24, 1, [], c, 9, o); wall(70, -17.5, 102, -17.5, 0, 24, 1, [[14, 8.4, 18, 12.6]], c, 9, o); wall(102, 17.5, 70, 17.5, 0, 24, 1, [], c, 9, o)
	slab(71, -17, 101, 17, 8, .6, [[73, 11, 91, 16.9]], GOLD, 4, {bpat = 2}); slab(71, -17, 101, 17, 16, .6, [[79, -16.9, 97, -11]], MINT, 4, {bpat = 2})
	slab(69, -19, 103, 19, 24.6, .8, [[90, -11, 97, -4]], WINE, 4, {bpat = 5})
	ramp(Vector3(90.5, 0, 14), Vector3(73.2, 8, 14), 5, .6, PINK, 11); ramp(Vector3(79.4, 8, -14), Vector3(96.6, 16, -14), 5, .6, PINK, 11)
	for s in [[-19, 18.6, 34], [19, -18.6, 34]]: box(86, 24.6, s[0] * .97, 34, 1.0, .8, GOLD, 11)
	E("door", Vector3(70.5, 0, 0), {yaw = PI / 2, size = Vector3(4, 5, .5), code = "4172", id = "min"})
	E("crack", Vector3(93.5, 24.4, -7.5), {size = Vector3(7, .5, 7)})
	# lobby
	for z in [-9.0, 3.0]: for x in [78.0, 88.0]: cyl(x, 0, z, 1.1, .8, 7.4, 10, CREAM, 5)
	wall(92, -17, 92, 11, 0, 7.4, .6, [[4, 0, 7, 4.4], [18, 0, 21, 4.4]], TEAL, 9)
	E("door", Vector3(92, 0, 2.5), {yaw = PI / 2, size = Vector3(3, 4.4, .4), code = "", id = "minb"})
	box(80, 0, -3, 2, 1.3, 9, WINE, 15); sgn(Vector3(81.05, 3.2, -3), PI / 2, "TAKE A DOOR", .7, GOLD)
	# floor two: filing
	wall(80, 11, 80, -11, 8, 7.4, .5, [[3, 0, 6, 4], [16, 0, 19, 4]], SALMON, 9); wall(92, -11, 92, 11, 8, 7.4, .5, [[9, 0, 13, 4]], SALMON, 9)
	for z in [-6.0, 0.0, 6.0]: box(86, 8, z, 6, 3.4, 1.4, ORANGE, 15)
	on("red", func(): ramp(Vector3(70, 8.4, 10), Vector3(66, 8.4, 10), 5, .5, RED, 11))
	tape(Transform3D(Basis(Vector3.UP, PI / 2), Vector3(70.5, 10.7, 10)), 4, 4.6)
	box(86, 7.4, -20, 5, .6, 4, GOLD, 4); rope(Vector3(82.6, 0, -19.4), 9.6); rope(Vector3(91, 8, -18.6), 17.2); box(91, 7.4, -19.6, 5, .6, 3, GOLD, 4)
	# floor three: the vault of thresholds
	wall(84, -11, 84, 17, 16, 7.6, .6, [[10, 0, 14, 5]], PINK, 9); tape(Transform3D(Basis(Vector3.UP, PI / 2), Vector3(84, 18.5, 1)), 4, 5)
	wall(84, 8, 101, 8, 16, 7.6, .6, [[7, 0, 10, 4.4]], PINK, 9)
	cyl(93.5, 16, 0, 3.4, 2.8, 1.2, 14, GOLD, 5, CREAM, 2); E("item", Vector3(93.5, 18.4, 0), {id = "doors"})
	for k in 6: var a := TAU * k / 6; box(93.5 + cos(a) * 6, 16, sin(a) * 5.6, .5, 4.4, 2.4, [RED, MINT, GOLD, SKY, PINK, LIME][k] if k else ORANGE, 9, null, 0, -a)
	for p in [[Vector3(76, 6, 0), GOLD], [Vector3(84, 6, -8), PINK], [Vector3(97, 6, 0), LIME], [Vector3(76, 14, 0), MINT], [Vector3(86, 14.6, 3), SKY], [Vector3(97, 14, 0), PINK], [Vector3(93, 22, 0), GOLD], [Vector3(77, 22, 0), MINT], [Vector3(93, 22, 12), PINK]]:
		glow(p[0], 13, p[1]); solid = false; cyl(p[0].x, p[0].y + 1.2, p[0].z, .9, .9, .2, 12, p[1], 14, null, -1, true); solid = true
	sgn(Vector3(69.9, 7.2, 0), -PI / 2, "MINISTRY OF THRESHOLDS", 1.5, GOLD); sgn(Vector3(69.9, 5.7, 0), -PI / 2, "PLEASE KNOCK FOREVER", .7, CREAM, 1)
	E("warden", Vector3(75, 0, -14), {path = [Vector3(75, 0, -14), Vector3(75, 0, 8), Vector3(84, 0, 8), Vector3(84, 0, -14)]})
	E("warden", Vector3(75, 8, -8), {path = [Vector3(75, 8, -14), Vector3(75, 8, 9)]}); E("warden", Vector3(97, 8, 8), {path = [Vector3(97, 8, 8), Vector3(97, 8, -8), Vector3(83, 8, -9)]})
	E("warden", Vector3(78, 16, 0), {path = [Vector3(74, 16, 12), Vector3(81, 16, 12), Vector3(81, 16, -8), Vector3(74, 16, -8)]})
	E("warden", Vector3(74, 24.6, 0), {path = [Vector3(74, 24.6, -14), Vector3(74, 24.6, 14), Vector3(84, 24.6, 14), Vector3(84, 24.6, -14)]})
	E("poster", Vector3(69.8, 3.6, 6.5), {yaw = -PI / 2}); E("poster", Vector3(100.7, 12, -4), {yaw = -PI / 2})
	coins(Vector3(83, 9.2, -3), Vector3(89, 9.2, -3), 4); coins(Vector3(83, 9.2, 3), Vector3(89, 9.2, 3), 4); ring(Vector3(97, 1.2, -12), 2, 4); ring(Vector3(77, 26, 0), 3, 5)
	E("tray", Vector3(66, 0, -12), {id = "ministry"}); telephone(80, 24.6, -10, 1.3, ORANGE)
	E("wire", Vector3(82, 29, 17), {b = Vector3(92, 20.6, 60)}); box(82, 24.6, 17, .4, 4.8, .4, NAVY)
	E("npc", Vector3(97, 0, 13), {id = "clerk", yaw = -2.2})
	cyl(74, 0, 21.5, 1.0, .8, 8, 8, SKY, 11); cyl(98, 0, -21.5, 1.4, 1.0, 14, 8, MINT, 11)

func registry() -> void: # round tower, one long ramp
	var C := Vector3(-86, 0, 0); var R := 17.0; var hw := R * tan(PI / 24)
	for i in 24:
		var a := TAU * i / 24; var d := Vector3(cos(a), 0, sin(a)); var holes := []
		if i == 0: holes = [[-1.7, 0, 1.7, 6], [-1.7, 10.8, 1.7, 16]]
		if i == 12: holes = [[-1.7, 27.2, 1.7, 32]]
		if i == 6 or i == 18: holes = [[-1.2, 20, 1.2, 24]]
		panel(Transform3D(Basis(Vector3.UP.cross(d), Vector3.UP, d), C + d * R), -hw - .06, 0, hw + .06, 40, .8, holes, SALMON if i % 2 else CREAM, 8 if i % 2 else 3, {bcol = PLUM, bpat = 15})
	cyl(C.x, 0, 0, 16.6, 16.6, .2, 24, MINT, 2, MINT, 2)
	for k in 72: wedge(C, 10.5, 16.6, deg_to_rad(20 + k * 15), deg_to_rad(35 + k * 15), k * 33.0 / 72, (k + 1) * 33.0 / 72, .5, GOLD if (k / 3) % 2 else ORANGE, 11, true)
	for k in 5: wedge(C, 10.5, 16.6, deg_to_rad(20 + k * 15 + 1080), deg_to_rad(35 + k * 15 + 1080), 33, 33, .5, WINE, 4, true)
	cyl(C.x, 0, 0, 4.2, 3.2, 32, 16, NAVY, 15); cyl(C.x, 32, 0, 5.4, 5.6, 1, 20, GOLD, 5, CREAM, 2, true)
	E("item", C + Vector3(0, 35.2, 0), {id = "names"})
	for i in 24: wedge(C, 5, 18, TAU * i / 24, TAU * (i + 1) / 24, 40.6, 40.6, .7, TEAL, 11, true)
	for i in 12: var a := TAU * i / 12; box(C.x + cos(a) * 17, 40.6, sin(a) * 17, 1.4, 1.8, 2.6, CREAM, 0, null, 0, -a)
	for k in 9: var a := deg_to_rad(k * 125.0); var p := C + Vector3(cos(a) * 9, 3.5 + k * 3.9, sin(a) * 9); glow(p, 13, [PINK, MINT, GOLD][k % 3]); solid = false; ball(p, Vector3.ONE * .55, [PINK, MINT, GOLD][k % 3], 14, 8); solid = true
	rope(Vector3(-86 - 17.9, 0, 0), 29); box(-104.8, 26.6, 0, 3.4, .5, 5, GOLD, 4)
	sgn(Vector3(-68.4, 8.2, 0), PI / 2, "CENSUS", 2.2, WINE); sgn(Vector3(-68.4, 6.7, 0), PI / 2, "WE KNOW WHO YOU ARE", .7, NAVY, 1)
	var rp := func(deg: float) -> Vector3: return C + Vector3(cos(deg_to_rad(deg)) * 13.5, (deg - 20) / 1080 * 33, sin(deg_to_rad(deg)) * 13.5)
	for s in [[60, 200], [330, 480], [560, 720], [820, 960]]:
		var path := []; var a: float = s[0]
		while a <= s[1]: path.append(rp.call(a)); a += 20
		E("warden", path[0], {path = path})
	E("warden", Vector3(-60, 0, -4), {path = [Vector3(-60, 0, -14), Vector3(-60, 0, 14)]}); E("warden", C + Vector3(12, 40.6, 0), {path = [C + Vector3(11, 40.6, 0), C + Vector3(0, 40.6, 11), C + Vector3(-11, 40.6, 0), C + Vector3(0, 40.6, -11)]})
	E("poster", Vector3(-68.2, 3.6, -5), {yaw = PI / 2 + .3})
	for k in 14: E("coin", rp.call(80 + k * 70.0) + Vector3.UP * 1.2)
	E("tray", Vector3(-65, 0, 9), {id = "census"}); E("npc", C + Vector3(3, .2, 7), {id = "census", yaw = 1.2})
	E("wire", Vector3(-80, 45, 14), {b = Vector3(-84, 32.6, 74)}); box(-80, 40.6, 14, .4, 4.8, .4, NAVY)
	E("wire", Vector3(-70, 45, -6), {b = Vector3(-52, 27.5, -14)}); box(-71, 40.6, -6, .4, 4.8, .4, NAVY)
	for s in [[-108, 26, 3, MINT], [-112, -24, 4, PINK], [-74, 32, 2.6, SKY], [-72, -34, 3, LIME]]: lathe(Vector3(s[0], 0, s[1]), [Vector2(1, 0), Vector2(.5, 3), Vector2(.4, 6), Vector2(s[2], 7), Vector2(s[2] * .8, 8.6), Vector2(0, 9.4)], 12, s[3], 5)

func head() -> void: # the Mayor. Facing the plaza.
	var C := Vector3(-86, 0, -86); var fa := PI / 4; var F := Vector3(cos(fa), 0, sin(fa)); var R := Vector3(sin(fa), 0, -cos(fa)) # R = his left ear side
	var skin := SALMON.lerp(PINK, .35)
	cyl(C.x, 0, C.z, 25, 15, 12, 20, NAVY, 11, NAVY, 0); cyl(C.x, 12, C.z, 13, 11, 5, 20, CREAM, 0); cyl(C.x, 17, C.z, 10, 13.4, 3.4, 20, skin, 0)
	for s in [-1, 1]: obox(Transform3D(Basis(Vector3.UP, -fa + PI / 2 + s * .5), C + F * 15.5 + R * 4.0 * s + Vector3.UP * 13), Vector3(8, 3, 2), CREAM)
	obox(Transform3D(Basis(Vector3.UP, -fa + PI / 2) * Basis(Vector3.RIGHT, -.62), C + F * 21 + Vector3.UP * 7), Vector3(4, 13, 1), LIME, 11)
	var prof := []
	for j in 21: var y := -13.0 + 30.5 * j / 20; prof.append(Vector2(17 * sqrt(maxf(0, 1 - y * y / 361.0)), 32 + y))
	var skip := func(a: float, y: float) -> bool:
		var d := wrapf(a - fa, -PI, PI)
		if absf(d) < .42 and y > 20.6 and y < 27.4: return true
		return absf(absf(d) - PI / 2) < .2 and y > 36 and y < 42
	lathe(C, prof, 32, skin, 5, {skip = skip}); lathe(C, prof.map(func(v): return Vector2(v.x - .9, v.y)), 32, WINE, 5, {skip = skip, inside = true})
	cyl(C.x, 20, C.z, 13.2, 13.4, 1, 24, PINK, 5, PINK, 2)
	var at := func(ang: float, r: float, y: float) -> Vector3: return C + Vector3(cos(fa + ang) * r, y, sin(fa + ang) * r)
	# the face itself: lips, nose, brows. All of it leaves with the deed.
	on("face", func():
		var lips := []
		for i in 24: var t := TAU * i / 24; var y := 24.0 + sin(t) * 3.7; lips.append(at.call(cos(t) * .50, 17 * sqrt(1 - (y - 32) * (y - 32) / 361) + .1, y))
		tube(lips, .95, WINE.lerp(PINK, .4), 5, 10, true)
		ball(at.call(0, 17.6, 33.0), Vector3(2.3, 3.6, 2.3), skin, 5, 14); ball(at.call(0, 18.8, 30.8), Vector3(2.9, 1.9, 2.9), PINK, 5, 14)
		for s in [-1, 1]:
			obox(Transform3D(Basis(Vector3.UP, -(fa + s * .38) + PI / 2) * Basis(Vector3.BACK, -s * .25), at.call(s * .38, 15.6, 43.4)), Vector3(8, 1.3, 2.4), PLUM, 11)
			tube([at.call(s * .1, 18.6, 28.9), at.call(s * .3, 18.4, 29.6), at.call(s * .55, 17.8, 28.6), at.call(s * .7, 17.6, 30)], .8, PLUM, 11))
	for s in [-1, 1]:
		E("eye", at.call(s * .38, 14.2, 38.6), {r = 3.6})
		var ear := []
		for i in 14: var t := TAU * i / 14; ear.append(C + R * (17.4 * s) + F * (cos(t) * 4.0) + Vector3.UP * (39 + sin(t) * 4.4))
		tube(ear, 1.0, skin, 5, 8, true)
		for k in 5: ball(at.call(s * (1.9 + k * .22), 15.6, 34 + k * 2.4), Vector3(2.6, 2.8, 2.6), GOLD, 5, 10)
	E("crack", C + Vector3(0, 49.6, 0), {cyl = 6.9, size = Vector3(13.8, .5, 13.8)})
	# tongue
	var tb := Vector3(-F.x * 82, .1, -F.z * 82); var tt := C + F * 15 + Vector3.UP * 21.5
	on("red", func():
		ramp(tb, tt, 6.4, .9, RED, 11); ramp(tt - F * .15, C + F * 11 + Vector3.UP * 21.05, 5.6, .5, RED, 11); cyl(tb.x, 0, tb.z, 3.4, 3.0, .22, 18, RED, 11))
	E("poster", tb + R * 6 + Vector3.UP * 3, {yaw = -fa + PI / 2, post = true})
	# inside his head
	for k in 20: wedge(C, 10.5, 15.4 if k > 3 else 14.6, fa + 1.2 + k * .22, fa + 1.2 + (k + 1) * .22, 21 + k * .75, 21 + (k + 1) * .75, .5, GOLD if k % 2 else MINT, 11, true)
	for k in 20:
		var a := fa + 1.2 + 4.4 + k * .22
		if k * .22 > 4.4: break
		if k * .22 > 3.0: continue
		wedge(C, 8.6, 15.7, a, a + .22, 36, 36, .6, PINK, 4, true)
	cyl(C.x, 21, C.z, 3.4, 2.4, 13, 14, PINK, 5); ball(C + Vector3(0, 34.2, 0), Vector3(4.4, 1.9, 4.4), PINK.lerp(CREAM, .3), 5, 16); cyl(C.x, 35.2, C.z, 2.6, 2.6, .9, 16, GOLD, 5, CREAM, 2)
	E("item", C + Vector3(0, 38.3, 0), {id = "face"})
	box(C.x + F.x * -7, 21, C.z + F.z * -7, 5, 1.6, 2.6, WINE, 15, null, 0, -fa + PI / 2); sgn(C + F * -9.5 + Vector3.UP * 26, -fa + PI / 2, "THINK OF\nTHE CITY", 1.0, GOLD)
	for p in [[0, 8, 25, GOLD], [2.4, 9, 27, MINT], [4.2, 9, 32, PINK], [1, 6, 42, GOLD], [3.4, 6, 43, SKY]]: var v: Vector3 = at.call(p[0], p[1], p[2]); glow(v, 14, p[3]); solid = false; ball(v, Vector3.ONE * .5, p[3], 14, 8); solid = true
	E("warden", at.call(0, 9, 21), {path = [at.call(.5, 9, 21), at.call(2.2, 8, 21), at.call(4.4, 8, 21), at.call(5.8, 8, 21)]}); E("warden", at.call(0, 12, 36), {path = [at.call(-.5, 12, 36), at.call(.6, 12, 36), at.call(1.9, 12, 36)]})
	E("warden", tb + F * 6, {path = [tb + R * 12, tb - R * 12]})
	# scaffolding on the ear: they are restoring his hearing
	var sc := C + R * 25.5
	for k in 12:
		var a := -fa + k * PI / 2; var p := sc + Vector3(cos(a), 0, sin(a)) * 4.3
		box(p.x, 2.4 + k * 3.0, p.z, 4.6, .4, 4.6, ORANGE if k % 2 else GOLD, 11)
	for k in 4: var a := -fa + (k + .5) * PI / 2; cyl(sc.x + cos(a) * 5.4, 0, sc.z + sin(a) * 5.4, .18, .18, 38, 6, NAVY)
	coins(sc + Vector3(0, 6, 0), sc + Vector3(0, 33, 0), 7)
	ramp(sc - R * 2.4 + Vector3.UP * 36.2, C + R * 15.6 + Vector3.UP * 36.2, 3, .4, ORANGE, 11)
	coins(tb + Vector3.UP * 3 , tt + Vector3.UP * 1.2, 7); ring(C + Vector3(0, 52.0, 0), 4, 6)
	E("wire", Vector3(-86, 53.4, -76), {b = Vector3(-86, 45, -14)}); box(-86, 48.4, -77.4, .4, 5.4, .4, NAVY)
	E("tray", tb - F * 5 + R * 7, {id = "mayor"}); E("npc", tb - F * 3 - R * 7, {id = "tour", yaw = -fa + PI / 2})
	# the way to the other ear is taped off
	rope(C - R * 23 + Vector3(0, 0, 0), 38); ramp(C - R * 22.6 + Vector3.UP * 36.4, C - R * 15.4 + Vector3.UP * 36.4, 3, .4, GOLD, 11); tape(Transform3D(Basis(Vector3.UP, -fa), C - R * 19 + Vector3.UP * 39), 4, 5.2)

func bank() -> void: # First & Last National
	var W := [22.0, 18.0, 14.0, 10.0, 6.5]; var D := [18.0, 15.0, 12.0, 9.0, 6.5]; var z0 := -90.0
	var cs := [CREAM, MINT, GOLD, SALMON, LILAC]
	for i in 5:
		var w: float = W[i]; var d: float = D[i]; var y := i * 12.0; var p := 3 if i % 2 else 1; var o := {bcol = NAVY, bpat = 15 if i == 0 else 0}
		wall(-w, z0 + d - .4, w, z0 + d - .4, y, 12, .8, [[w - 2, 0, w + 2, 5]] if i == 0 else [], cs[i], p, o)
		wall(w, z0 - d + .4, -w, z0 - d + .4, y, 12, .8, [], cs[i], p, o)
		wall(w - .4, z0 + d, w - .4, z0 - d, y, 12, .8, [[d - 2, 6.4, d + 2, 10.4]] if i == 0 else [], cs[i], p, o); wall(-w + .4, z0 - d, -w + .4, z0 + d, y, 12, .8, [], cs[i], p, o)
		slab(-w - .4, z0 - d - .4, w + .4, z0 + d + .4, y + 12.1, .8, [[-3, z0 - 3, 3, z0 + 3]], WINE if i % 2 else TEAL, 4, {bpat = 2, bcol = GOLD})
	slab(-22, z0 - 18, 22, z0 + 18, .15, .15, [], NAVY, 2)
	for s in 4: # the pneumatic tube
		var a: Array = [[-3.3, z0 + 3.3, 3.3, z0 + 3.3], [3.3, z0 + 3.3, 3.3, z0 - 3.3], [3.3, z0 - 3.3, -3.3, z0 - 3.3], [-3.3, z0 - 3.3, -3.3, z0 + 3.3]][s]
		wall(a[0], a[1], a[2], a[3], 0, 60, .5, [[1.0, 0, 5.6, 5.5]] if s == 0 else [], SKY, 5, {bcol = MINT, bpat = 5})
	E("draft", Vector3(0, 0, z0), {r = 2.9, h = 64.5, v = 17.0})
	E("door", Vector3(0, 0, -72.4), {yaw = 0.0, size = Vector3(4, 5, .5), code = "1929", id = "bank"})
	rope(Vector3(23.0, 0, -86.4), 8.6); box(23.6, 5.9, -90, 3, .5, 5, GOLD, 4); tape(Transform3D(Basis(Vector3.UP, PI / 2), Vector3(21.6, 8.4, -90)), 4, 4)
	for i in 4: # filing drawers, always being looked through
		var z: float = z0 + D[i]; var s := -1 if i % 2 else 1
		for k in 3: E("drawer", Vector3(s * (-W[i] + 5 + k * (W[i] * .62)), i * 12.0 + 2.6 + k * 3.0, z - 1.2), {size = Vector3(5.4, .9, 4.6), dir = Vector3(0, 0, 1), amp = 3.4, per = 5.0 + i * .4, ph = k * .28})
	for x in [-14.0, 14.0]: for z in [-80.0, -100.0]: cyl(x, .15, z, 1.6, 1.2, 11.2, 12, GOLD, 5)
	for x in [-11.0, 11.0]: box(x, .15, -78, 9, 1.4, 1.6, WINE, 15)
	for p in [[Vector3(-12, 9, -84), GOLD], [Vector3(12, 9, -84), GOLD], [Vector3(-12, 9, -98), MINT], [Vector3(12, 9, -98), MINT], [Vector3(0, 8, -78), PINK]]: glow(p[0], 16, p[1]); solid = false; ball(p[0], Vector3.ONE * .7, p[1], 14, 10); solid = true
	for k in 5: var p := Vector3(-16 + k * 1.2, .15, -101 + (k % 2) * 1.6); cyl(p.x, p.y, p.z, .9, .9, .5 + (k * 7 % 5) * .5, 12, GOLD, 11)
	E("warden", Vector3(-8, .15, -75), {path = [Vector3(-17, .15, -75), Vector3(17, .15, -75)]}); E("warden", Vector3(8, .15, -100), {path = [Vector3(17, .15, -103), Vector3(-17, .15, -103), Vector3(-17, .15, -84)]})
	E("warden", Vector3(0, 24.1, -74), {path = [Vector3(-16, 12.1, -73.6), Vector3(16, 12.1, -73.6)]}); E("warden", Vector3(0, 36.1, -79), {path = [Vector3(-12, 36.1, -79.5), Vector3(12, 36.1, -79.5)]})
	E("poster", Vector3(-8, 4, -71.6), {yaw = 0.0}); E("poster", Vector3(0, 41, -80.8), {yaw = 0.0})
	sgn(Vector3(0, 8.4, -71.6), 0, "FIRST & LAST NATIONAL", 2.0, WINE); sgn(Vector3(0, 6.6, -71.6), 0, "NOT LEGAL TENDER", .8, NAVY, 1)
	# the moon is parked here
	rope(Vector3(4.9, 60.1, -85.2), 25.4); cyl(1.3, 84, -88.4, 2.2, 3.4, .8, 18, GOLD, 5, CREAM, 2, true); tube([Vector3(1.3, 84.8, -91.4), Vector3(1.3, 90, -91.8)], .3, GOLD)
	E("moon", Vector3(1, 101, -92), {r = 13.0}); E("item", Vector3(1.0, 86.6, -88.6), {id = "moon"})
	for i in 4: coins(Vector3(-W[i + 1] - 1.6, i * 12.0 + 13.3, z0 + 5), Vector3(-W[i + 1] - 1.6, i * 12.0 + 13.3, z0 - 5), 3)
	for i in 3: coins(Vector3(0, 14 + i * 14.0, z0), Vector3(0, 20 + i * 14.0, z0), 2)
	E("tray", Vector3(9, 0, -67.5), {id = "bank"}); E("npc", Vector3(-9, 0, -67.5), {id = "banker", yaw = .4})
	for x in [-30.0, 30.0]: lathe(Vector3(x, 0, -76), [Vector2(3, 0), Vector2(1.2, 2), Vector2(1, 9), Vector2(2.6, 11), Vector2(2.6, 11.5), Vector2(0, 11.6)], 14, GOLD, 5); ball(Vector3(x, 14, -76), Vector3(2.4, 2.4, 2.4), PINK, 2, 14)
	for s in [[-34, -98, 10, 12, 18, WINE, 1, GOLD], [34, -100, 10, 12, 15, ORANGE, 10, NAVY], [-46, -108, 10, 10, 26, TEAL, 8, CREAM], [48, -108, 10, 10, 24, SKY, 1, PLUM]]: bldg(s[0], s[1], s[2], s[3], s[4], s[5], s[6], s[7])

func tenements() -> void: # houses stacked until somebody complains
	var C := Vector3(86, 0, -86); var cols := [PINK, GOLD, MINT, SKY, ORANGE, LILAC, LIME, SALMON, CREAM, TEAL, PINK, GOLD, UV]
	box(C.x, 0, C.z, 11, 48, 11, PLUM, 1); 
	for i in 13:
		var a := i * 1.31 - .7; var r := 10.6; var yaw := -a + sin(i * 4.3) * .16; var y := i * 3.4; var tilt := sin(i * 2.9) * .035
		var c := C + Vector3(cos(a) * r, y + 3.4, sin(a) * r); var b := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, tilt)
		obox(Transform3D(b, c), Vector3(10, 6.8, 8.6), cols[i], [1, 9, 1, 8, 1, 10][i % 6]); obox(Transform3D(b, c + Vector3.UP * 3.5), Vector3(11, .5, 9.6), cols[(i + 5) % 13], 7)
		if i % 3 == 1: obox(Transform3D(b, c + b * Vector3(-2.6, 4.9, 2)), Vector3(1.4, 2.6, 1.4), WINE, 3)
		E("coin", c + Vector3(cos(a), 0, sin(a)) * 1.5 + Vector3.UP * 5.2)
		if i % 4 == 2: glow(c + Vector3(cos(a) * 7, 0, sin(a) * 7), 12, cols[(i + 3) % 13])
	for a in [[86, 4, -70.6, 7, 0.0], [70, 6, -90, 7, PI / 2], [99, 15, -100, 6, 2.3], [72, 24, -74, 6, .8], [100, 30, -74, 6, -.8]]: awn(a[0], a[1], a[2], a[3], 4, a[4])
	slab(77, -95, 95, -77, 49, 1, [], CREAM, 2, {bpat = 5})
	for s in [-1, 1]: for t in [-1, 1]: tube([C + Vector3(8 * s, 49, 8 * t), C + Vector3(8 * s, 54, 8 * t), C + Vector3(0, 59, 0)], .3, LIME)
	tube([C + Vector3(-8, 54, -8), C + Vector3(8, 54, -8), C + Vector3(8, 54, 8), C + Vector3(-8, 54, 8)], .25, LIME, 0, 8, true)
	cyl(C.x, 49, C.z, 3.2, 2.6, 1.3, 14, WINE, 5, CREAM, 2); E("item", C + Vector3(0, 52.4, 0), {id = "red"})
	for k in 6: var a := TAU * (k + .5) / 6; lathe(C + Vector3(cos(a) * 6, 49, sin(a) * 6), [Vector2(.7, 0), Vector2(.9, .9), Vector2(.15, 1), Vector2(.15, 2.2), Vector2(1.0, 2.6), Vector2(0, 3.4)], 8, LIME)
	glow(C + Vector3(0, 53, 0), 14, PINK)
	E("lift", Vector3(104.5, .4, -86), {b = Vector3(104.5, 47.6, -86), size = Vector3(5, .5, 5), per = 26.0}); for z in [-88.9, -83.1]: cyl(107.4, 0, z, .2, .2, 52, 6, NAVY)
	ramp(Vector3(102, 48.0, -86), Vector3(95, 49, -86), 3, .4, ORANGE, 11)
	E("warden", Vector3(108, 0, -78), {path = [Vector3(110, 0, -76), Vector3(110, 0, -98), Vector3(104, 0, -102)]}); E("warden", C + Vector3(6, 49, 6), {path = [C + Vector3(7, 49, 7), C + Vector3(-7, 49, 7), C + Vector3(-7, 49, -7), C + Vector3(7, 49, -7)]})
	E("poster", Vector3(103, 4, -80), {yaw = PI / 2, post = true})
	E("wire", Vector3(77, 53, -88), {b = Vector3(12, 39.8, -86)}); box(78, 49, -88, .4, 4.8, .4, NAVY)
	E("tray", Vector3(70, 0, -68), {id = "stack"}); E("npc", Vector3(76, 0, -66.5), {id = "tenant", yaw = -.6}); E("npc", C + Vector3(-6.5, 49, -4), {id = "gardener", yaw = .5})
	box(99.6, 0, -97.4, 3.4, 3.2, 3.4, LIME, 11, null, 0, .7); box(76, 0, -66, .5, 7, .5, NAVY); box(96, 0, -66, .5, 7, .5, NAVY); box(86, 5.2, -66, 21, 2.4, .5, WINE, 0); sgn(Vector3(86, 6.4, -65.7), 0, "ROOMS ON ROOMS", 1.35, GOLD); glow(Vector3(86, 6, -63), 13, GOLD)
	for l in [[70, -72, PINK], [104, -70, MINT], [70, -104, GOLD]]: lamp(l[0], 0, l[1], l[2], 6)
	dice(112, 0, -112, 5, .3); chair(108, 0, -68, 2.0, SKY, .7)

func harbour() -> void:
	var st := TEAL.lerp(SKY, .3)
	wall(-46, 67.6, 46, 67.6, -24, 22.6, .8, [[79.9, 18.8, 86, 22.6]], st, 3); wall(46, 112.4, -46, 112.4, -24, 22.6, .8, [], st, 3); wall(46.4, 68, 46.4, 112, -24, 22.6, .8, [], st, 3); wall(-46.4, 112, -46.4, 68, -24, 22.6, .8, [], st, 3)
	slab(-47, 67, 47, 113, -24, 1.5, [], MINT.lerp(NAVY, .45), 5)
	for x in range(-42, 43, 12): if absi(x) > 7: cyl(x, 0, 66.6, .5, .7, 1.1, 10, WINE, 0, GOLD, 0)
	# island and lighthouse
	cyl(0, -24, 90, 14, 10, 24, 20, PLUM.lerp(SKY, .25), 3, CREAM, 2)
	lathe(Vector3(0, 0, 90), [Vector2(4.6, 0), Vector2(4.0, 4), Vector2(3.5, 11), Vector2(3.4, 18)], 18, CREAM, 11); cyl(0, 17.6, 90, 4.4, 6.6, .9, 20, WINE, 0, GOLD, 4, true)
	for k in 14: if not k in [4, 9]: var a := .4 + k * .62; wedge(Vector3(0, 0, 90), 3.6, 7.4, a, a + .56, 1.2 + k * 1.24, 1.2 + k * 1.24, .5, ORANGE if k % 2 else MINT, 4)
	for k in 4: var a := TAU * k / 4 + .4; cyl(cos(a) * 3.2, 18.5, 90 + sin(a) * 3.2, .2, .2, 5, 6, NAVY)
	cyl(0, 23.5, 90, 4.6, .3, 3, 18, PINK, 7, null, -1, true); cyl(0, 18.5, 90, 1.7, 1.3, 1, 14, GOLD, 5, CREAM, 2); E("item", Vector3(0, 21.2, 90), {id = "sea"}); glow(Vector3(0, 21, 90), 18, SKY)
	on("red", func(): ramp(Vector3(0, .1, 67), Vector3(0, .1, 81.5), 4, .6, RED, 11); box(-2.2, .1, 74, .3, 1.1, 14, RED); box(2.2, .1, 74, .3, 1.1, 14, RED))
	rope(Vector3(10.6, -9, 91), 9.6); rope(Vector3(-6.4, 0, 94), 18.8)
	E("warden", Vector3(6, 0, 86), {path = [Vector3(7.5, 0, 87), Vector3(6, 0, 96), Vector3(-6, 0, 97), Vector3(-7.8, 0, 88), Vector3(0, 0, 82)]}); E("warden", Vector3(0, 0, 64), {path = [Vector3(-10, 0, 65.4), Vector3(10, 0, 65.4)]})
	E("poster", Vector3(4.4, 3.4, 66.4), {yaw = PI, post = true}); sgn(Vector3(0, 5.6, 66.8), PI, "THE SEA\nMEMBERS ONLY", 1.0, GOLD)
	E("tray", Vector3(-16, 0, 64.8), {id = "quay"}); E("npc", Vector3(18, 0, 64.8), {id = "angler", yaw = 0.2})
	# stairs out of the basin
	ramp(Vector3(-43.6, -24, 107), Vector3(-43.6, -12, 73), 4.4, .8, GOLD, 11); slab(-46, 68, -36.4, 73.2, -12, .8, [], GOLD, 4); ramp(Vector3(-39, -12, 73), Vector3(-39, 0, 107), 4.4, .8, GOLD, 11); slab(-46, 107, -36.6, 112.2, 0, .8, [], GOLD, 4)
	rope(Vector3(30, -24, 68.6), 25.4); rope(Vector3(20, -24, 111.4), 25.4); rope(Vector3(36.6, -24, 69.0), 19)
	for b in [[-20, 80, .4, PINK], [16, 102, -.6, ORANGE], [32, 80, 1.1, LIME], [-24, 100, -.3, SKY], [8, 74, .2, GOLD]]: E("boat", Vector3(b[0], -5.6, b[1]), {yaw = b[2], c = b[3]})
	# the drowned street
	for h in [[-26, 78, 11, 9, 9, PINK, 1, NAVY], [-20, 104, 12, 9, 12, GOLD, 9, TEAL], [18, 76, 9, 9, 7, LILAC, 1, ORANGE], [8, 109, 10, 5, 9, SALMON, 10, UV]]:
		box(h[0], -24, h[1], h[2], h[4], h[3], h[5], h[6]); box(h[0], -24 + h[4], h[1], h[2] + 1, .7, h[3] + 1, h[7], 7)
	for t in [[-10, 74], [12, 84], [-33, 92], [-12, 98]]: lamp(t[0], -24, t[1], MINT, 4)
	wall(22, 82, 22, 104, -24, 12, .8, [[8, 0, 14, 6]], WINE, 8, {bcol = PLUM, bpat = 5}); wall(22, 104, 45, 104, -24, 12, .8, [], WINE, 11, {bcol = PLUM, bpat = 5}); wall(45, 104, 45, 82, -24, 12, .8, [], WINE, 11, {bcol = PLUM, bpat = 5}); wall(45, 82, 22, 82, -24, 12, .8, [], WINE, 11, {bcol = PLUM, bpat = 5})
	slab(21, 81, 46, 105, -12, .8, [[30, 90, 36, 96]], GOLD, 7); E("crack", Vector3(33, -12.2, 93), {size = Vector3(6, .5, 6)})
	for r in 4: for k in 3: box(27.5 + r * 3, -24, 87 + k * 6, 1.3, 1.6, 4, [PINK, TEAL][r % 2], 11)
	slab(39.5, 83, 44.6, 103, -22.6, 1.4, [], ORANGE, 15); box(44.2, -21, 93, .4, 7, 14, CREAM, 2); E("item", Vector3(41.6, -20.4, 93), {id = "night"})
	glow(Vector3(41, -18, 93), 15, SKY); glow(Vector3(27, -17, 93), 12, PINK)
	sgn(Vector3(21.5, -15.4, 93), -PI / 2, "THE ODEON", 1.7, GOLD); sgn(Vector3(21.5, -17.2, 93), -PI / 2, "TONIGHT: TONIGHT", .8, MINT, 1)
	E("warden", Vector3(26, -24, 85), {path = [Vector3(25, -24, 84), Vector3(25, -24, 102), Vector3(38, -24, 102), Vector3(38, -24, 84)]}); E("warden", Vector3(-4, -24, 104), {path = [Vector3(-4, -24, 106), Vector3(-14, -24, 90), Vector3(-14, -24, 76), Vector3(12, -24, 72)]})
	coins(Vector3(-34, -22.8, 98), Vector3(-34, -22.8, 80), 5); coins(Vector3(-26, -13, 76), Vector3(-26, -13, 80), 3); coins(Vector3(14, -22.8, 98), Vector3(19, -22.8, 90), 4); ring(Vector3(0, 1.3, 90), 8.6, 6); E("npc", Vector3(-28, -24, 86), {id = "drowned", yaw = .9})

func carpark() -> void: # x -104..-68, z 70..102
	var X0 := -104.0; var X1 := -68.0
	for d in 4:
		var y := 7.0 * (d + 1); var w: bool = d % 2 == 0; var x0 := X0 if w else X1 - 6
		slab(X0, 70, X1, 102, y, .7, [[x0 + .1 if w else x0, 74, x0 + 6 if w else X1 - .1, 97.6]], [ORANGE, PINK, MINT, CREAM][d], 4, {bpat = 6, bcol = GOLD})
		ramp(Vector3(x0 + 3, y - 7, 74), Vector3(x0 + 3, y, 98), 5.6, .6, GOLD, 11)
		for s in 2: box(-86, y, [70.3, 101.7][s], 36, 1.0, .6, WINE, 6)
		box(X0 + .3, y, 86, .6, 1.0, 31, WINE, 6)
		if d != 1: box(X1 - .3, y, 86, .6, 1.0, 31, WINE, 6)
	for d in 4: for x in [-97.0, -86.0, -75.0]: for z in [72.0, 100.4]: cyl(x, 7.0 * d, z, .9, .7, 6.4, 8, TEAL, 11)
	for k in 13:
		var d := k % 4; var x := -93.0 + (k * 5 % 4) * 4.6; var z: float = [77.0, 94.0][k % 2]; car(x, 7.0 * d, z, [PINK, SKY, LIME, GOLD, LILAC, MINT][k % 6], PI * (k % 2))
	for d in 4: for x in [-92.0, -80.0]: glow(Vector3(x, 7.0 * d + 5, 86), 14, [GOLD, MINT, PINK, SKY][d]); solid = false; box(x, 7.0 * d + 6.0, 86, 5, .2, .5, [GOLD, MINT, PINK, SKY][d], 14); solid = true
	E("wire", Vector3(-70, 32.6, 86), {b = Vector3(-7.2, 21.6, 89)}); box(-71, 28, 86, .4, 5, .4, NAVY)
	E("npc", Vector3(-88, 28, 79), {id = "fitter", yaw = 0.0}); box(-88, 28, 76, 8, 5, 4, TEAL, 9); box(-88, 33, 77, 9, .5, 7, PINK, 11); sgn(Vector3(-88, 31.9, 78.1), 0, "GLOVE FITTER", 1.1, GOLD); glow(Vector3(-88, 31, 80), 12, GOLD)
	E("tray", Vector3(-78, 28, 90), {id = "park"}); E("npc", Vector3(-64.5, 0, 72), {id = "driver", yaw = 1.2})
	E("warden", Vector3(-90, 7, 86), {path = [Vector3(-94, 7, 86), Vector3(-76, 7, 86)]}); E("warden", Vector3(-80, 14, 86), {path = [Vector3(-94, 14, 86), Vector3(-78, 14, 86)]})
	for d in 3: coins(Vector3(-92, 7.0 * d + 8.2, 86), Vector3(-80, 7.0 * d + 8.2, 86), 5)
	sgn(Vector3(-67.6, 17.8, 86), PI / 2, "LONG STAY", 2.6, CREAM); sgn(Vector3(-67.6, 24.6, 86), PI / 2, "FIRST 40 YEARS FREE", 1.1, GOLD, 1)
	# lift for people who hate ramps
	E("lift", Vector3(-65, .3, 98), {b = Vector3(-65, 27.8, 98), size = Vector3(4.4, .5, 4.4), per = 18.0})
	sunflowers(Vector3(-66, 0, 52), 5)
	tooth(-112, 0, 110, 2.6); dice(-110, 0, 76, 4)

func car(x: float, y: float, z: float, c: Color, yaw: float) -> void:
	var b := Basis(Vector3.UP, yaw); var P := Vector3(x, y, z)
	obox(Transform3D(b, P + Vector3.UP * .95), Vector3(2.2, .9, 4.6), c); obox(Transform3D(b, P + Vector3.UP * 1.75 + b * Vector3(0, 0, -.3)), Vector3(1.9, .8, 2.4), NAVY, 0, c)
	for i in 4: obox(Transform3D(b, P + Vector3.UP * .45 + b * Vector3(-1 if i % 2 else 1, 0, -1.4 if i < 2 else 1.4)), Vector3(.4, .9, .9), PLUM)

func sunflowers(c: Vector3, n: int, y0 := 4.0, st := 3.6) -> void: # only open by day
	on("day", func():
		for i in n:
			var a := i * 1.5; var p := c + Vector3(cos(a), 0, sin(a)) * 4.2; var h := y0 + i * st
			tube([p, p + Vector3(.5, h * .5, 0), p + Vector3(0, h, 0)], .28, LIME, 0, 6); cyl(p.x, h + c.y, p.z, 1.4, 2.9, .5, 14, GOLD, 11, ORANGE, 2, true))
	for i in n: var a := i * 1.5; E("coin", c + Vector3(cos(a) * 4.2, y0 + i * st + 1.8, sin(a) * 4.2), {day = true})

func farm() -> void: # interest is grown here
	cyl(88, 0, 88, 24, 23, 1.6, 28, LIME, 5, LIME.lerp(TEAL, .3), 5); cyl(88, 1.6, 88, 16, 15, 1.6, 24, MINT, 5, LIME, 5); cyl(88, 3.2, 88, 8.4, 7.6, 1.6, 20, GOLD, 5, CREAM, 2)
	lathe(Vector3(88, 4.8, 88), [Vector2(4.4, 0), Vector2(3.4, 6), Vector2(2.8, 14), Vector2(2.6, 18)], 12, PINK, 1); cyl(88, 22.8, 88, 3.6, 3.6, .6, 14, WINE, 0, GOLD, 4, true); cyl(88, 23.4, 88, 2.6, .2, 4, 12, UV, 7)
	E("wheel", Vector3(88, 15, 93.2), {r = 9.5, n = 5, per = 22.0})
	for k in 8: # coin plants, climbable rung by rung
		var a := k * .74 + 2.6; var p := Vector3(88 + cos(a) * (12.0 + (k % 2) * 3), 0, 88 + sin(a) * (12.0 + (k % 2) * 3)); var h := 5.0 + k * 1.9
		tube([p, p + Vector3(.6, h * .5, .3), p + Vector3(0, h, 0)], .32, TEAL, 0, 7); cyl(p.x, h, p.z, 2.3, 2.5, .5, 16, GOLD if k % 2 else CREAM, 5, GOLD, 2, true); E("coin", p + Vector3.UP * (h + 1.8))
	for s in [[108, 104, 5, 22, MINT], [110, 82, 4, 15, SALMON], [98, 66, 4.4, 19, LILAC]]: cyl(s[0], 0, s[1], s[2], s[2], s[3], 18, s[4], 11, CREAM, 4); ring(Vector3(s[0], s[3] + 1.3, s[1]), 2, 4)
	rope(Vector3(108, 0, 98.6), 22.6); rope(Vector3(105.6, 0, 82), 15.6)
	E("draft", Vector3(70, 0, 104), {r = 2.6, h = 26, v = 15.0}); E("draft", Vector3(74, 0, 72), {r = 2.6, h = 18, v = 14.0}); for p in [[70, 104], [74, 72]]: cyl(p[0], 0, p[1], 3.2, 2.9, .5, 16, NAVY, 0, SKY, 6)
	E("wire", Vector3(85, 25.8, 88), {b = Vector3(7, 21.6, 91)}); 
	E("tray", Vector3(68, 0, 68), {id = "farm"}); E("npc", Vector3(76, 1.6, 86), {id = "farmer", yaw = -1.2}); E("npc", Vector3(104, 0, 112), {id = "scare", yaw = -2.4})
	E("warden", Vector3(88, 1.6, 68), {path = [Vector3(88, 1.6, 69), Vector3(106, 1.6, 88), Vector3(88, 1.6, 107), Vector3(72, 1.6, 92)]})
	for l in [[68, 84, MINT], [84, 66, GOLD], [114, 94, PINK], [90, 114, ORANGE]]: lamp(l[0], 0, l[1], l[2], 6)
	sunflowers(Vector3(114, 0, 66), 6, 4.0, 4.0); sunflowers(Vector3(-14, 0, -64), 6, 4.0, 3.8); sunflowers(Vector3(64, 0, -56), 5)
	sgn(Vector3(67, 4, 72), -2.4, "INTEREST FARM\nDO NOT FEED", 1.2, GOLD)
	for i in 7: box(66, 0, 90 + i * 4, .4, 2, .4, WINE); 
	box(66, 1.2, 102, .2, .3, 26, WINE)

# ---- street furniture ----
func postbox(x: float, z: float, yaw := 0.0) -> void: # it has teeth
	cyl(x, 0, z, .8, .8, .3, 12, NAVY); cyl(x, .3, z, .65, .65, 1.8, 12, TEAL, 5); ball(Vector3(x, 2.1, z), Vector3(.72, .5, .72), TEAL, 0, 12); solid = false
	for k in 4: box(x + sin(yaw) * .62 + cos(yaw) * (-.3 + k * .2), 1.5, z + cos(yaw) * .62 - sin(yaw) * (-.3 + k * .2), .14, .26, .12, CREAM, 0, null, -1, yaw)
	solid = true
func bench(x: float, z: float, yaw := 0.0, c := ORANGE) -> void:
	box(x, .55, z, 3.4, .18, 1.0, c, 11, null, -1, yaw); box(x - sin(yaw) * .45, .9, z - cos(yaw) * .45, 3.4, .9, .15, c, 11, null, -1, yaw)
	for s in [-1, 1]: ball(Vector3(x + cos(yaw) * s * 1.3, .3, z - sin(yaw) * s * 1.3), Vector3(.22, .34, .5), CREAM, 0, 8)
func booth(x: float, z: float, yaw := 0.0) -> void: # red, so it goes too
	on("red", func(): box(x, 0, z, 1.9, .3, 1.9, RED, 0, null, -1, yaw); box(x, .3, z, 1.6, 2.9, 1.6, RED, 9, null, -1, yaw); box(x, 3.2, z, 2.0, .4, 2.0, RED, 0, null, -1, yaw); ball(Vector3(x, 3.6, z), Vector3(.8, .4, .8), RED, 0, 10))
func kiosk(x: float, z: float, c: Color, t: String, yaw := 0.0) -> void:
	cyl(x, 0, z, 2.2, 2.0, 2.6, 8, c, 9); cyl(x, 2.6, z, 3.1, .4, 1.7, 8, CREAM, 11, null, -1, true); ball(Vector3(x, 4.7, z), Vector3(.5, .7, .5), GOLD, 0, 10); sgn(Vector3(x + sin(yaw) * 2.35, 2.2, z + cos(yaw) * 2.35), yaw, t, .5, CREAM)
func shrub(x: float, z: float, s: float, c := LIME) -> void: # topiary, clipped into hands
	cyl(x, 0, z, 1.1 * s, 1.3 * s, .9 * s, 10, WINE, 3); ball(Vector3(x, 1.7 * s, z), Vector3(1.1, 1.0, .6) * s, c, 5, 12)
	for k in 4: tube([Vector3(x + (-.75 + k * .5) * s, 2.2 * s, z), Vector3(x + (-.95 + k * .63) * s, (3.4 - absf(k - 1.5) * .25) * s, z)], .24 * s, c, 5, 7)
	tube([Vector3(x + .9 * s, 1.5 * s, z), Vector3(x + 1.7 * s, 2.2 * s, z)], .24 * s, c, 5, 7)
func stack(x: float, z: float, n: int, w := 2.4) -> void: # unopened post
	for i in n: box(x + sin(i * 3.7) * .25, i * .5, z + cos(i * 2.9) * .25, w, .48, w * .7, [CREAM, MINT, SALMON, BONE, LILAC, SKY][i % 6], 11, null, 0, sin(i * 5.1) * .3)
func piano(x: float, y: float, z: float, s: float) -> void:
	box(x, y, z, 7 * s, 2.2 * s, 3 * s, NAVY, 0, PLUM, 5); box(x, y + 2.2 * s, z - 1.0 * s, 7 * s, 2.0 * s, 1.0 * s, NAVY, 5); box(x, y + 1.7 * s, z + 2.0 * s, 7 * s, .4 * s, 1.4 * s, NAVY)
	for k in 12: box(x + (-3.2 + k * .58) * s, y + 2.1 * s, z + 2.0 * s, .52 * s, .22 * s, 1.4 * s, CREAM)
	for k in 11: if not k in [2, 6, 9]: box(x + (-2.9 + k * .58) * s, y + 2.32 * s, z + 1.7 * s, .3 * s, .2 * s, .8 * s, PLUM)
func umbrella(p: Vector3, r: float, c: Color) -> void:
	cyl(p.x, p.y, p.z, .16, .16, r * 1.5, 6, NAVY); lathe(p + Vector3.UP * r * 1.25, [Vector2(r, 0), Vector2(r * .8, r * .25), Vector2(r * .45, r * .42), Vector2(.05, r * .5)], 10, c, 11)

func street() -> void:
	for b in [[8, 12, 26, 0.0], [-20, 6, 26, 1.57], [20, -7.2, 0, 0.0], [-20, -7.4, 0, 0.0], [7.4, 38, 0, 1.57], [-7.4, 26, 0, -1.57], [7.4, -30, 0, 1.57], [-7.4, -30, 0, -1.57], [44, 7.4, 0, PI], [-46, 7.2, 0, PI], [54, 45, 0, .8], [-54, -44, 0, -2.3]]: bench(b[0], b[1], b[3], [ORANGE, MINT, PINK, SKY][absi(int(b[0])) % 4])
	for b in [[7.6, 30, 1.6], [-7.6, -44, -1.6], [30, 7.6, 0.0], [-28, 7.6, 0.0], [59, -20, -1.6], [-59, 24, 1.6], [22, 59, PI]]: postbox(b[0], b[1], b[2])
	for b in [[7.6, 33, 0.0], [-7.8, 48, 0.0], [31, -8, 0.0], [-46, -26, .3], [58.6, 30, 0.0], [-24, -59.5, 0.0], [66, -30, .2]]: booth(b[0], b[1], b[2])
	kiosk(-21, 21, PINK, "YESTERDAY'S NEWS", .8); kiosk(23, 21, TEAL, "USED HATS", -.8); kiosk(-22, -21, ORANGE, "KEYS CUT, FINGERS EXTRA", 2.3); kiosk(56, -49, LILAC, "SOUP (ONE)", -.8); kiosk(-54, 51, SKY, "SORRY WE'RE OPEN", 2.4)
	for b in [[12, -20, 1.0], [-13, -20, 1.0], [47, 28, 1.3], [-28, 28, 1.1], [27, 29.5, .8], [-46, 7.5, .0], [58, -8.4, 1.2], [58, 6.0, .0], [-58, -8.4, 1.2], [70, -22, 1.4], [70, 24, 1.4], [-66, -20, 1.4], [-66, 22, 1.4]]: if b[2] > 0: shrub(b[0], b[1], b[2], [LIME, MINT, TEAL][absi(int(b[1])) % 3])
	for b in [[24, -27, 5], [-28, -29.5, 9], [28, 43, 7], [-26, 47, 6], [45, -8, 4], [-45, -8, 6], [66, 40, 8], [-68, -40, 7], [40, -57, 5], [-42, 57, 8], [20, 65, 6]]: stack(b[0], b[1], b[2])
	for l in [[Vector3(24, 11.4, 53), Vector3(20, 9, 44)], [Vector3(-25, 9, 31), Vector3(-32, 12.6, 24)], [Vector3(26, 13, -44), Vector3(27, 15, -47)], [Vector3(-26, 11, -38), Vector3(-32.4, 8.6, -38)]]: # washing, mostly gloves
		solid = false; tube([l[0], l[0].lerp(l[1], .5) - Vector3.UP * .5, l[1]], .05, CREAM, 0, 5); solid = true
func edges() -> void:
	piano(-30, 0, -114, 1.6); coins(Vector3(-34, 8.4, -115.6), Vector3(-26, 8.4, -115.6), 4)
	telephone(112, 0, -30, 2.8, PINK); ring(Vector3(112, 9, -30), 1.6, 4); chair(112, 0, 40, 3.0, TEAL, -1.4); coins(Vector3(112, 8.6, 38.5), Vector3(112, 8.6, 41.5), 3)
	teacup(-111, 0, -40, 2.2, SKY); ring(Vector3(-111, 6.0, -40), 3, 5); bigkey(-113, 0, 54, 2.0, PINK); lampshade(24, 0, -113, 2.2, LIME); bath(112, 0, 4, 2.4, MINT)
	tooth(60, 0, -115, 3.2); tooth(66, 0, -112, 2.2); dice(-112, 0, 28, 4.4, .3); dice(-110, 4.4, 28.6, 2.6, .9); coins(Vector3(-110, 8.4, 28.6), Vector3(-110, 8.4, 28.6), 1)
	for u in [[Vector3(-54, 0, 114), 5.0, PINK], [Vector3(-60, 0, 108), 4.0, GOLD], [Vector3(54, 0, 114), 5.0, SKY], [Vector3(52, 0, 70), 4.0, ORANGE], [Vector3(-52, 0, 72), 4.5, MINT]]: umbrella(u[0], u[1], u[2]); E("coin", u[0] + Vector3.UP * (u[1] * 1.75 + 1.4))
	for b in [[-112, -62, 10, 12, 14, GOLD, 9, WINE], [112, -52, 9, 12, 12, LILAC, 8, TEAL], [111, 58, 8, 9, 9, PINK, 1, NAVY], [-60, -112, 10, 9, 12, MINT, 1, PLUM], [-112, 60, 9, 10, 16, TEAL, 8, GOLD], [-60, 60, .1, .1, .1, GOLD, 0, GOLD]]: if b[2] > 1: bldg(b[0], b[1], b[2], b[3], b[4], b[5], b[6], b[7])
	rope(Vector3(-106.4, 0, -62), 14.6); rope(Vector3(107, 0, -52), 12.6); ring(Vector3(-112, 15.4, -62), 2.4, 5); ring(Vector3(112, 13.4, -52), 2.2, 4)
	for l in [[110, -16, GOLD], [110, 22, PINK], [-110, -20, MINT], [-110, 12, ORANGE], [46, -114, SKY], [-46, -90, GOLD], [-14, -113, MINT], [58, 80, GOLD], [58, 100, MINT], [-58, 80, PINK], [-58, 96, SKY], [66, 14, GOLD], [66, -7, PINK]]: lamp(l[0], 0, l[1], l[2], 6)
	for b in [[-112, -8, 7], [113, -10, 9], [110, 30, 6], [-50, -114, 12], [10, -112, 8], [-112, -76, 10], [114, 78, 7], [-66, 113, 9]]: stack(b[0], b[1], b[2], 3.2)
	sgn(Vector3(-30, 9.2, -110.8), 0, "RECOVERED", 1.0, GOLD); sgn(Vector3(-110, .06, 6), 0, "EDGE OF TOWN", 1.0, CREAM, 1)

func beyond() -> void: # other cities, also in arrears
	solid = false
	for i in 26:
		var a := TAU * i / 26 + sin(i * 7.1) * .1; var r := 260.0 + (i * 37 % 90); var h := 60.0 + (i * 53 % 110); var w := 12.0 + (i * 29 % 20)
		var c: Color = [UV, PINK, TEAL, ORANGE, WINE, MINT][i % 6]; var x := cos(a) * r; var z := sin(a) * r
		cyl(x, -70, z, w * 1.3, w, 70, 12, c.lerp(NAVY, .4), 11)
		match i % 4:
			0: box(x, 0, z, w * 1.4, h, w * 1.4, c, 8, null, -1, a)
			1: cyl(x, 0, z, w, w * .5, h, 10, c, 1)
			2: for k in 4: cyl(x, h * k / 4, z, w * (1 - k * .2), w * (.9 - k * .2), h / 4 - 1, 14, c if k % 2 else GOLD, 5)
			3: ball(Vector3(x, h * .6, z), Vector3(w, h * .4, w), c, 8, 14); cyl(x, 0, z, w * .3, w * .3, h * .4, 8, c, 3)
	solid = true

func people() -> void:
	E("npc", Vector3(5, .25, 15), {id = "tray", yaw = .3}); E("npc", Vector3(-15, .25, -9), {id = "pensioner", yaw = 1.0}); E("npc", Vector3(27, 0, -8.6), {id = "doorman", yaw = .4}); E("npc", Vector3(-30, 0, 30), {id = "widow", yaw = 1.4})
	E("npc", Vector3(3, 0, 47), {id = "kid", yaw = -.4})
	E("tray", Vector3(46, 0, 10.5), {id = "east"})

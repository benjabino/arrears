extends Control
# Drawn like a banknote. Every tappable thing registers itself while drawing.
var g; var D: Font; var B: Font; var hot := []; var over := ""; var t0 := 0.0; var combo := 0; var combo_t := 0.0; var notes := []; var ripple := 0.0; var coin_p := 0.0; var hitstop := 0.0
var who := ""; var lines := []; var li := 0; var lt := 0.0; var kd: Dictionary; var typed := ""; var did := ""; var st := {}; var page := 0; var wipe_ask := false; var lotn := 0; var lott := 0.0; var lotsel := 0
var stick_id := -9; var stick0 := Vector2.ZERO; var stick := Vector2.ZERO; var look_id := -9; var btn := {}; var pressed := {}; var S := 1.0; var W := 1280.0; var H := 590.0; var sl := 0.0; var sr := 0.0
const INK := Color(.075, .02, .20); const PAPER := Color(.98, .92, .74); const MINT := Color(.42, .93, .70); const PINK := Color(1, .30, .58); const GOLD := Color(1, .76, .14); const TEAL := Color(.05, .55, .55)
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; D = load("res://font/diplomata-sc-latin-400-normal.woff2"); B = load("res://font/courier-prime-latin-700-normal.woff2")
func _process(dt: float) -> void:
	size = get_viewport_rect().size; W = size.x; H = size.y; combo_t -= dt; if combo_t <= 0: combo = 0
	ripple = maxf(0, ripple - dt * 2.5); coin_p = maxf(0, coin_p - dt * 4); lt += dt
	lott -= dt; for n in notes: n[1] -= dt
	notes = notes.filter(func(n): return n[1] > 0); if not st.is_empty(): st.t += dt; if st.t > 1.5: st = {}
	if DisplayServer.is_touchscreen_available():
		var a := DisplayServer.get_display_safe_area(); var w := DisplayServer.window_get_size(); if w.x > 0: sl = a.position.x * W / w.x; sr = (w.x - a.end.x) * W / w.x
	var p = g.pl
	if g.testing or g.film: return
	if g.mode == "play" and over == "":
		var k := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down")); for q in [[KEY_A, Vector2.LEFT], [KEY_D, Vector2.RIGHT], [KEY_W, Vector2.UP], [KEY_S, Vector2.DOWN]]: if Input.is_physical_key_pressed(q[0]): k += q[1]
		p.stick = stick if stick_id != -9 else k.limit_length(1); p.jump_held = pressed.values().has("jump") or Input.is_physical_key_pressed(KEY_SPACE); p.fist_held = pressed.values().has("fist") or Input.is_physical_key_pressed(KEY_SHIFT)
	else: p.stick = Vector2.ZERO; p.jump_held = false; p.fist_held = false
	queue_redraw()
func note(s: String) -> void: notes.append([s, 3.2]); if notes.size() > 3: notes.pop_front()
func coin(n: int) -> void: combo += n; combo_t = 1.6; coin_p = 1
func hit() -> void: pass
func stamp(a: String, b: String) -> void: st = {a = a, b = b, t = 0.0}
func lot(i: int) -> void: lotn = i; lott = 5.0
func freeze(o: String) -> void: over = o; t0 = g.T; stick_id = -9; stick = Vector2.ZERO; pressed = {}; look_id = -9; g.pl.lock = true
func thaw() -> void: over = ""; g.pl.lock = false; g.store()
func talk(w: String, l: Array) -> void:
	if g.testing: return
	who = w; lines = l; li = 0; lt = 0; freeze("talk"); g.sfx("blip")
func keypad(d: Dictionary) -> void:
	if g.testing: return
	kd = d; typed = ""; freeze("pad")
func shop() -> void:
	if g.testing: return
	freeze("shop")
func deed(id: String) -> void:
	if g.testing: g.get_tree().create_timer(1.6).timeout.connect(g.deed_done); return
	did = id; over = "deed"; t0 = g.T; stick_id = -9; pressed = {}

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed: down(e.index, e.position)
		else: up(e.index)
	elif e is InputEventScreenDrag: drag(e.index, e.position, e.relative)
	elif not DisplayServer.is_touchscreen_available():
		if e is InputEventMouseButton and e.button_index == 1:
			if e.pressed: down(50, e.position)
			else: up(50)
		elif e is InputEventMouseMotion and e.button_mask: drag(50, e.position, e.relative)
		elif e is InputEventKey and e.pressed and not e.echo:
			if g.mode == "play" and over == "":
				match e.physical_keycode:
					KEY_SPACE: g.pl.press_jump()
					KEY_SHIFT: g.pl.press_fist()
					KEY_E: g.pl.press_act()
					KEY_ESCAPE, KEY_TAB: page = 0; freeze("docket")
			elif e.physical_keycode in [KEY_SPACE, KEY_E, KEY_ENTER, KEY_ESCAPE]: down(51, Vector2(W * .5, H * .5)); up(51)
func down(id: int, p: Vector2) -> void:
	for i in range(hot.size() - 1, -1, -1): if hot[i][0].has_point(p): hot[i][1].call(); return
	if g.mode != "play" or over != "": return
	for k in btn: if p.distance_to(btn[k][0]) < btn[k][1] * 1.18:
		pressed[id] = k
		match k:
			"jump": g.pl.press_jump()
			"fist": g.pl.press_fist()
			"act": g.pl.press_act()
		return
	if p.x < W * .45 and stick_id == -9: stick_id = id; stick0 = p; stick = Vector2.ZERO
	else: look_id = id
func drag(id: int, p: Vector2, r: Vector2) -> void:
	if id == stick_id: var v := p - stick0; if v.length() > 92: stick0 = p - v.normalized() * 92; v = p - stick0
	if id == stick_id: var v := (p - stick0) / 72.0; stick = v.limit_length(1) if v.length() > .14 else Vector2.ZERO
	elif id == look_id: g.cam_yaw -= r.x * .0056 * g.save.sens; g.cam_pitch = clampf(g.cam_pitch - r.y * .0042 * g.save.sens, -1.25, .75); g.cam_idle = 0
func up(id: int) -> void:
	pressed.erase(id); if id == stick_id: stick_id = -9; stick = Vector2.ZERO
	if id == look_id: look_id = -9

# ---- drawing ----
func tx(f: Font, s: String, p: Vector2, z: int, c: Color, al := 0, w := -1.0) -> void: # al 0 left 1 mid 2 right
	var l := f.get_string_size(s, 0, -1, z).x; if w > 0 and l > w: z = int(z * w / l); l = f.get_string_size(s, 0, -1, z).x
	draw_string(f, p - Vector2(l * al * .5, 0), s, 0, -1, z, c)
func txo(f: Font, s: String, p: Vector2, z: int, c: Color, al := 0, o := INK, ow := 10) -> void:
	var l := f.get_string_size(s, 0, -1, z).x; p -= Vector2(l * al * .5, 0); draw_string_outline(f, p, s, 0, -1, z, ow, o); draw_string(f, p, s, 0, -1, z, c)
func para(s: String, p: Vector2, w: float, z: int, c: Color) -> float:
	draw_multiline_string(B, p + Vector2(0, z), s, 0, w, z, -1, c); return B.get_multiline_string_size(s, 0, w, z).y
func rosette(p: Vector2, r: float, n: int, amp: float, c: Color, w := 1.5, ph := 0.0, k := 3) -> void:
	for j in k:
		var a := PackedVector2Array(); for i in 97: var t := TAU * i / 96; a.append(p + Vector2(cos(t), sin(t)) * r * (1 - amp + amp * sin(t * n + ph + j * TAU / k)))
		draw_polyline(a, c, w, true)
func plate(r: Rect2, c := PAPER, ed := INK) -> void: # a certificate
	draw_rect(r, INK); draw_rect(r.grow(-3), c); draw_rect(r.grow(-9), ed, false, 1.5)
	for j in 3:
		for s in 2:
			var a := PackedVector2Array(); var n := int(r.size.x / 5); for i in n + 1: a.append(Vector2(r.position.x + 12 + (r.size.x - 24) * i / n, (r.position.y + 15 if s == 0 else r.end.y - 15) + sin(i * .55 + j * 2.1) * 4))
			draw_polyline(a, [TEAL, PINK, Color(.45, .25, .9)][j], 1.3, true)
func button(r: Rect2, s: String, f: Callable, c := INK, tc := PAPER, z := 22) -> void:
	draw_rect(r, INK); draw_rect(r.grow(-3), c); draw_rect(r.grow(-6), tc, false, 1.2); tx(D, s, r.get_center() + Vector2(0, z * .36), z, tc, 1, r.size.x - 20); hot.append([r.grow(5), f])
func wax(p: Vector2, id: String, got: bool, r := 15.0) -> void: # one seal per item
	draw_circle(p, r + 3, INK)
	if got: draw_circle(p, r, GOLD); rosette(p, r * .95, 10, .1, PINK, 1.2, 0, 2)
	else: draw_circle(p, r, Color(.2, .1, .42))
	var c := INK if got else Color(.75, .65, .95); var q := r * .5
	match id:
		"moon": draw_arc(p, q, .9, 5.4, 16, c, q * .6, true)
		"sea": for j in 2: draw_polyline(PackedVector2Array([p + Vector2(-q, -3 + j * 6), p + Vector2(-q * .5, -6 + j * 6), p + Vector2(0, -3 + j * 6), p + Vector2(q * .5, -6 + j * 6), p + Vector2(q, -3 + j * 6)]), c, 2.2, true)
		"doors": draw_rect(Rect2(p - Vector2(q * .6, q), Vector2(q * 1.2, q * 2)), c, false, 2.2); draw_circle(p + Vector2(q * .25, 0), 1.6, c)
		"red": draw_circle(p, q * .85, Color(1, .05, .1) if not got else c)
		"names": draw_rect(Rect2(p - Vector2(q, q * .7), Vector2(q * 2, q * 1.4)), c, false, 2.2); draw_line(p + Vector2(-q * .5, q * .2), p + Vector2(q * .5, q * .2), c, 2)
		"face": draw_circle(p + Vector2(-q * .5, -q * .3), 2, c); draw_circle(p + Vector2(q * .5, -q * .3), 2, c); draw_arc(p + Vector2(0, q * .1), q * .6, .3, PI - .3, 10, c, 2.2, true)
		"night": for j in 3: draw_line(p - Vector2(cos(j * PI / 3), sin(j * PI / 3)) * q, p + Vector2(cos(j * PI / 3), sin(j * PI / 3)) * q, c, 2.2, true)
func _draw() -> void:
	hot = []; btn = {}
	match g.mode:
		"title": title(); return
		"end": if over == "end": the_end()
		_: if over == "": play()
	match over:
		"talk": talkbox()
		"pad": pad()
		"shop": shopbox()
		"docket": docket()
		"deed": deedbox()
	if not st.is_empty(): stampbox()
func shade(a := .55) -> void: draw_rect(Rect2(0, 0, W, H), Color(.05, .0, .14, a))

func thing(i: int, c: Vector2, k: float) -> void: # a found object, drawn flat from its own shapes
	var a: Array = Lots.L[i][2].duplicate(); a.sort_custom(func(x, y): return x[3] < y[3])
	for pass_ in 2:
		for q in a:
			var col := INK if pass_ == 0 else Color(Lots.C[q[7]]); var g2 := 2.0 if pass_ == 0 else 0.0; var p := c + Vector2(q[1], -q[2]) * k; var pts := PackedVector2Array()
			match q[0]:
				"s": for j in 20: pts.append(p + Vector2(cos(TAU * j / 20) * (q[4] * k + g2), sin(TAU * j / 20) * (q[5] * k + g2)))
				"b": var h := Vector2(q[4], q[5]) * k * .5 + Vector2(g2, g2); draw_rect(Rect2(p - h, h * 2), col); continue
				"c": var h: float = q[6] * k * .5 + g2; if h <= 2.0: continue
				"k": draw_line(p - Vector2(0, q[5] * k * .5 + g2), p + Vector2(0, q[5] * k * .5 + g2), col, q[4] * k * 2 + g2 * 2); continue
			if q[0] == "c": var h: float = q[6] * k * .5 + g2; pts = PackedVector2Array([p + Vector2(-q[4] * k - g2, -h), p + Vector2(q[4] * k + g2, -h), p + Vector2(q[5] * k + g2, h), p + Vector2(-q[5] * k - g2, h)])
			draw_colored_polygon(pts, col)
func title() -> void:
	var t: float = g.T; draw_rect(Rect2(0, H - 178, W, 178), INK); draw_rect(Rect2(0, H - 178, W, 5), GOLD)
	for j in 6:
		var a := PackedVector2Array(); for i in 161: a.append(Vector2(W * i / 160, H - 158 + sin(i * .16 + j * 1.05 + t * .5) * 12))
		draw_polyline(a, [TEAL, PINK, GOLD][j % 3], 1.6, true)
	var x := maxf(sl, 40.0); txo(D, "ARREARS", Vector2(x, H - 62), 88, PAPER, 0, INK, 26); tx(B, "You are a glove. Repossess the moon.", Vector2(x + 6, H - 24), 23, MINT)
	var nw: bool = g.save.time < 3 and g.count() == 0; button(Rect2(W - sr - 330, H - 116, 290, 78), "BEGIN" if nw else "CONTINUE", func(): g.mode = "play"; g.sfx("stamp"); g.snap_cam(); g.cam_yaw = 0.0; first(), PINK, PAPER, 30)
func first() -> void: if g.save.visits.get("tray", 0) == 0 and g.count() == 0: g.save.visits.tray = 1; talk("IN-TRAY", Words.say("tray", g.gone, 0, 0))
func play() -> void:
	var t: float = g.T; var p = g.pl; var x := maxf(sl, 22.0); var rx := W - maxf(sr, 22.0)
	# purse
	var c := Vector2(x + 24, 42); draw_circle(c, 24 + coin_p * 5, INK); draw_circle(c, 20 + coin_p * 5, GOLD); rosette(c, 17, 9, .16, Color(.7, .3, .0), 1.3, t, 2); txo(D, str(g.save.coins), Vector2(x + 58, 54), 34, PAPER)
	if combo > 2: txo(B, "+%d" % combo, Vector2(x + 60, 84), 22, MINT)
	if g.save.lien != "":
		var r := Rect2(x, 78, 214, 40); draw_rect(r, INK); draw_rect(r.grow(-2), PINK, false, 2); tx(B, {glide = "NO GLIDE", leap = "NO LONG JUMP", flick = "NO FLICK"}[g.save.lien] + "  %d" % int(61 - g.unseen), r.position + Vector2(107, 27), 20, PINK, 1)
	if not g.run.is_empty(): txo(D, "%.1f" % g.run.t, Vector2(W * .5, 104), 38, GOLD if g.run.t < g.run.e.gold else (PAPER if g.run.t < g.run.e.par else PINK), 1); var s2: Vector2 = g.cam.unproject_position(g.ringn.position); if g.cam.is_position_behind(g.ringn.position): s2 = Vector2(W - s2.x, H * .7)
	if not g.run.is_empty() and g.ringn: var q2: Vector2 = g.cam.unproject_position(g.ringn.position); if g.cam.is_position_behind(g.ringn.position) or not Rect2(60, 90, W - 120, H - 180).has_point(q2): var c2 := Vector2(W * .5, H * .5); var dv := (q2 - c2).normalized() * (-1 if g.cam.is_position_behind(g.ringn.position) else 1); var e2 := (c2 + dv * W).clamp(Vector2(sl + 60, 130), Vector2(W - sr - 60, H - 200)); draw_circle(e2, 17, INK); draw_circle(e2, 13, GOLD)
	if lott > 0:
		var a := clampf(lott * 2, 0, 1); var w := minf(W - 560, 620.0); var r := Rect2((W - w) * .5, H - 116 + (1 - a) * 130, w, 96); plate(r); thing(lotn, r.position + Vector2(62, 48), 42.0); tx(D, "LOT %d: %s" % [lotn + 1, Lots.L[lotn][0]], r.position + Vector2(w * .5 + 34, 44), 20, PINK, 1, w - 150); tx(B, Lots.L[lotn][1], r.position + Vector2(w * .5 + 34, 73), 19, INK, 1, w - 150)
	for i in 7: wax(Vector2(W * .5 + (i - 3) * 50, 36), Words.ORDER[i], g.save.taken.has(Words.ORDER[i]), 19.0)
	button(Rect2(rx - 150, 16, 150, 56), "DOCKET", func(): page = 0; freeze("docket"), INK, GOLD, 21)
	# stick
	if stick_id != -9: draw_arc(stick0, 72, 0, TAU, 48, Color(PAPER, .5), 3, true); rosette(stick0, 70, 12, .06, Color(PAPER, .3), 1.2, 0, 2); draw_circle(stick0 + stick * 72, 32, INK); draw_circle(stick0 + stick * 72, 28, GOLD)
	else: var s := Vector2(x + 110, H - 118); draw_arc(s, 72, 0, TAU, 48, Color(PAPER, .22), 3, true); draw_circle(s, 26, Color(PAPER, .16))
	# hands
	var tg: Dictionary = g.target(); var f: Vector3 = p.global_position + Vector3.UP * .8; var al: String = tg.l if not tg.is_empty() else ("FLICK" if g.flick_target(f, p.facing) else "SNAP")
	var jl := "LET GO" if p.st in ["climb", "wire"] else ("GLIDE" if not p.was_floor and not p.swimming and p.wall_t > .2 and not p.used_glide else "JUMP")
	if p.st == "climb": jl = "LEAP"
	btn = {jump = [Vector2(rx - 82, H - 92), 74.0, jl, GOLD], fist = [Vector2(rx - 236, H - 72), 62.0, "SLAM" if not p.was_floor and p.st == "move" else "FIST", MINT], act = [Vector2(rx - 206, H - 212), 62.0, al, PINK if al != "SNAP" else PAPER]}
	for k in btn:
		var b: Array = btn[k]; var on: bool = pressed.values().has(k); var r: float = b[1] * (.92 if on else 1.0); draw_circle(b[0], r, Color(INK, .82)); draw_arc(b[0], r - 3, 0, TAU, 48, b[3], 3, true); rosette(b[0], r * .88, 14, .08, Color(b[3], .55 if not on else 1.0), 1.3, t * .4, 2); if on: draw_circle(b[0], r * .7, Color(b[3], .3))
		tx(D, b[2], b[0] + Vector2(0, 7), 26 if k == "jump" else 23, PAPER, 1, r * 1.6)
	if p.gliding: draw_arc(btn.jump[0], 82, -PI / 2, -PI / 2 + TAU * p.glide_t / p.glide_max(), 40, MINT, 7, true)
	if ripple > 0: pass
	# pinned item
	if g.save.pin != "" and not g.save.taken.has(g.save.pin):
		var q: Vector3 = Words.ITEM[g.save.pin].at; for it in g.items: if it.id == g.save.pin: q = it.p
		var d := int(q.distance_to(p.global_position)); var s: Vector2 = g.cam.unproject_position(q); if g.cam.is_position_behind(q): s = Vector2(W - s.x, H * .8)
		s = s.clamp(Vector2(sl + 60, 96), Vector2(W - sr - 60, H - 170)); wax(s, g.save.pin, true, 17); txo(B, "%dm" % d, s + Vector2(0, 42), 20, PAPER, 1)
	for i in notes.size(): var a := minf(1, notes[i][1] * 2); txo(B, notes[i][0], Vector2(W * .5, 92 + i * 30), 24, Color(PAPER, a), 1, Color(INK, a))
func talkbox() -> void:
	var w := minf(W - sl - sr - 60, 900.0); var r := Rect2((W - w) * .5, H - 198, w, 176); plate(r); draw_rect(Rect2(r.position + Vector2(24, -20), Vector2(D.get_string_size(who, 0, -1, 22).x + 36, 42)), INK); tx(D, who, r.position + Vector2(42, 9), 22, GOLD)
	var s: String = lines[li]; var n := int(lt * 55); para(s.left(n), r.position + Vector2(38, 36), w - 76, 27, INK); if n < s.length() and int(lt * 14) != int((lt - .017) * 14): g.sfx("blip", .8 + (who.hash() % 10) * .07, -12)
	if n >= s.length(): tx(D, "NEXT" if li < lines.size() - 1 else "LEAVE", r.end - Vector2(34, 28), 18, PINK, 2)
	hot.append([Rect2(0, 0, W, H), next])
func next() -> void:
	if int(lt * 55) < lines[li].length(): lt = 99.0
	elif li < lines.size() - 1: li += 1; lt = 0
	else: thaw()
func pad() -> void:
	shade(); hot.append([Rect2(0, 0, W, H), thaw]); var r := Rect2(W * .5 - 170, H * .5 - 245, 340, 490); plate(r); hot.append([r, func(): pass]); tx(D, "STATE YOUR\u00a0CODE", r.position + Vector2(170, 58), 22, INK, 1, 290); draw_rect(Rect2(r.position + Vector2(40, 74), Vector2(260, 54)), INK)
	for i in 4: tx(B, typed[i] if i < typed.length() else "_", r.position + Vector2(85 + i * 57, 113), 38, MINT, 1)
	for i in 12:
		var k: String = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "X", "0", "<"][i]; button(Rect2(r.position + Vector2(40 + (i % 3) * 90, 144 + (i / 3) * 78), Vector2(80, 68)), k, func(): press(k), INK if i % 2 else TEAL, PAPER, 28)
func press(k: String) -> void:
	g.sfx("key", .8 + k.hash() % 9 * .06)
	if k == "X": thaw(); return
	if k == "<": typed = typed.left(-1); return
	typed += k
	if typed.length() < 4: return
	if typed == kd.e.code: g.sfx("yes"); g.open_door(kd); thaw(); note("Do come in.")
	else: g.sfx("no"); typed = ""
func shopbox() -> void:
	shade(); hot.append([Rect2(0, 0, W, H), func(): pass]); var w := minf(W - sl - sr - 50, 960.0); var r := Rect2((W - w) * .5, 40, w, H - 80); plate(r); tx(D, "GLOVE FITTER", r.position + Vector2(36, 66), 32, INK); tx(D, "%d COINS" % g.save.coins, Vector2(r.end.x - 40, r.position.y + 64), 24, PINK, 2)
	for i in 4:
		var u: Array = Words.UP[i]; var y := r.position.y + 90 + i * 78; draw_line(Vector2(r.position.x + 34, y), Vector2(r.end.x - 34, y), Color(INK, .5), 1.5); tx(D, u[1], Vector2(r.position.x + 36, y + 36), 22, INK); tx(B, u[2], Vector2(r.position.x + 36, y + 64), 21, TEAL.darkened(.3))
		var own: bool = g.up(u[0]); var can: bool = g.save.coins >= u[3]; button(Rect2(r.end.x - 194, y + 13, 158, 54), "WORN" if own else str(u[3]), buy.bind(u), TEAL if own else (PINK if can else Color(.5, .42, .5)), PAPER, 22)
	button(Rect2(W * .5 - 90, r.end.y - 76, 180, 52), "LEAVE", thaw, INK, GOLD, 20)
func buy(u: Array) -> void:
	if g.up(u[0]): return
	if g.save.coins >= u[3]: g.save.coins -= u[3]; g.save.up[u[0]] = 1; g.sfx("yes"); g.store()
	else: g.sfx("no")
func song() -> void:
	g.save.music = not g.save.music
	if g.save.music: g.music.play()
	else: g.music.stop()
func restart() -> void:
	if wipe_ask: g.wipe()
	else: wipe_ask = true
func docket() -> void:
	shade(.7); hot.append([Rect2(0, 0, W, H), func(): pass]); var x0 := maxf(sl, 24.0); var r := Rect2(x0, 18, W - maxf(sr, 24.0) - x0, H - 36); plate(r); tx(D, "DOCKET", r.position + Vector2(34, 64), 30, INK, 0, 235); var y0 := r.position.y
	button(Rect2(r.end.x - 158, y0 + 26, 128, 50), "CLOSE", thaw, PINK, PAPER, 20)
	for i in 4: button(Rect2(r.position.x + 286 + i * (r.size.x - 470) / 4, y0 + 26, (r.size.x - 470) / 4 - 10, 50), ["ITEMS", "LOTS", "MOVES", "SETTINGS"][i], func(): page = i; wipe_ask = false, INK if page == i else TEAL, GOLD if page == i else PAPER, 17)
	if page == 0:
		var wx := r.size.x * .43
		for i in 7:
			var id: String = Words.ORDER[i]; var y := y0 + 96 + i * 60; var got: bool = g.save.taken.has(id); var sel: bool = did == id; if sel: draw_rect(Rect2(r.position.x + 20, y - 3, wx - 10, 56), GOLD)
			wax(Vector2(r.position.x + 52, y + 25), id, got, 19); tx(D, Words.ITEM[id].n, Vector2(r.position.x + 86, y + 33), 20, Color(INK, .5) if got else INK, 0, wx - 100); if got: draw_line(Vector2(r.position.x + 84, y + 26), Vector2(r.position.x + wx - 30, y + 26), PINK, 3)
			hot.append([Rect2(r.position.x + 20, y - 3, wx - 10, 58), func(): did = id; g.sfx("blip")])
		if did == "": did = "moon"
		var it: Dictionary = Words.ITEM[did]; var px := r.position.x + wx + 34; var pw := r.end.x - px - 40; var gt: bool = g.save.taken.has(did); draw_line(Vector2(px - 18, y0 + 96), Vector2(px - 18, r.end.y - 34), Color(INK, .5), 1.5)
		tx(D, it.n, Vector2(px, y0 + 126), 27, PINK, 0, pw); var h := para(it.w, Vector2(px, y0 + 146), pw, 23, INK); para(it.d if gt else it.c, Vector2(px, y0 + 162 + h), pw, 23, TEAL.darkened(.35))
		if not gt: button(Rect2(px, r.end.y - 98, 220, 58), "UNPIN" if g.save.pin == did else "PIN THIS", func(): g.save.pin = "" if g.save.pin == did else did; g.sfx("stamp", 1.4), PINK, PAPER, 22)
		elif g.save.end != "": button(Rect2(px, r.end.y - 98, 260, 58), "TAKE AGAIN" if g.save.off.has(did) else "GIVE IT BACK", func(): g.toggle(did); g.apply(did, false); g.sfx("stamp", 1.4), TEAL, PAPER, 20)
	elif page == 1:
		var cw := (r.size.x * .56) / 8
		for i in 40:
			var q := Rect2(r.position.x + 30 + (i % 8) * cw, y0 + 98 + (i / 8) * 60, cw - 6, 54); var have: bool = g.save.lots.has(str(i)); draw_rect(q, GOLD if i == lotsel else (TEAL if have else Color(INK, .16))); draw_rect(q, INK, false, 2); if have: thing(i, q.get_center(), 26.0)
			else: tx(D, "?", q.get_center() + Vector2(0, 8), 20, INK, 1)
			hot.append([q, func(): lotsel = i; g.sfx("blip")])
		var px := r.position.x + r.size.x * .56 + 56; var pw := r.end.x - px - 40; var hv: bool = g.save.lots.has(str(lotsel)); tx(D, Lots.L[lotsel][0] if hv else "UNCLAIMED", Vector2(px, y0 + 128), 26, PINK, 0, pw); para(Lots.L[lotsel][1] if hv else "Still out there somewhere. Look where there's no reason to look.", Vector2(px, y0 + 146), pw, 22, INK)
		tx(B, "%d of 40 found. 3 coins each." % g.save.lots.size(), Vector2(px, y0 + 268), 20, TEAL.darkened(.35)); tx(D, "CUFFS", Vector2(px, y0 + 312), 20, INK)
		for i in 5: var ok: bool = g.save.lots.size() >= i * 10; var q := Rect2(px + i * (pw / 5), y0 + 326, pw / 5 - 8, 56); draw_rect(q, INK); draw_rect(q.grow(-3), Glove.CUFF[i][0] if ok else Color(.6, .55, .6)); tx(D, "ON" if g.save.cuff == i else ("" if ok else str(i * 10)), q.get_center() + Vector2(0, 7), 17, PAPER, 1); hot.append([q, func(): if ok: g.save.cuff = i; g.pl.dress(); g.sfx("yes")])
		var rn := 0
		for e in g.races: var md: int = g.save.races.get(e.id + "_m", -1); tx(B, e.n + ("  %.1f %s" % [g.save.races[e.id], ["", "PAR", "GOLD"][md]] if g.save.races.has(e.id) else "  not run"), Vector2(r.position.x + 32 + (rn % 2) * r.size.x * .29, y0 + 426 + (rn / 2) * 28), 18, INK, 0, r.size.x * .28); rn += 1
	elif page == 2:
		var m := [["JUMP, JUMP, JUMP", "Three in a row at a run. The third is huge."], ["FIST, THEN JUMP", "Running: a long jump. Standing: a high one."], ["JUMP IN THE AIR", "Open your palm and hold it to glide."], ["FIST IN THE AIR", "Slam. Jump as you land to go higher still."], ["JUMP AT A WALL", "Kick off it. Then kick off the next one."], ["HOLD FIST", "Creep. Guards see half as far."], ["SNAP / FLICK", "Lure a guard. Then send him into the air."], ["ROPES AND WIRES", "Run into rope to climb. Jump at a wire to ride it."]]
		for i in 8: var q := Vector2(r.position.x + 40 + (i % 2) * (r.size.x * .5 - 20), y0 + 130 + (i / 2) * 100); tx(D, m[i][0], q, 20, PINK); para(m[i][1], q + Vector2(0, 8), r.size.x * .5 - 80, 21, INK)
	else:
		var q := Vector2(r.position.x + 40, y0 + 110)
		button(Rect2(q, Vector2(300, 60)), "MUSIC " + ("ON" if g.save.music else "OFF"), song, TEAL if g.save.music else INK, PAPER, 20); button(Rect2(q + Vector2(320, 0), Vector2(300, 60)), "SOUND " + ("ON" if g.save.sound else "OFF"), func(): g.save.sound = not g.save.sound; g.sfx("blip"), TEAL if g.save.sound else INK, PAPER, 20)
		tx(D, "CAMERA SPEED", q + Vector2(0, 118), 22, INK); for i in 5: var v := .5 + i * .25; button(Rect2(q + Vector2(i * 98, 136), Vector2(88, 58)), str(i + 1), func(): g.save.sens = v; g.sfx("blip"), PINK if absf(g.save.sens - v) < .05 else INK, PAPER, 22)
		var tm := int(g.save.time); tx(B, "%d coins found.  Stamped %d times.  %d:%02d on the clock." % [g.save.got.size(), g.save.stamps, tm / 60, tm % 60], q + Vector2(0, 248), 22, TEAL.darkened(.35)); button(Rect2(q + Vector2(0, 280), Vector2(420, 58)), "REALLY START OVER?" if wipe_ask else "START OVER", restart, PINK if wipe_ask else INK, PAPER, 20)
		tx(B, "Stuck somewhere?", q + Vector2(640, 118), 22, INK); button(Rect2(q + Vector2(640, 136), Vector2(300, 58)), "BACK TO PLAZA", func(): thaw(); g.pl.warp(g.tray_pos("plaza")), INK, PAPER, 18)
func deedbox() -> void:
	var t: float = g.T - t0; var it: Dictionary = Words.ITEM[did]; if t < .35: return
	var k := clampf((t - .35) * 6, 0, 1); var z := lerpf(2.2, 1.0, k * k); var c := Vector2(W * .5, 120); draw_set_transform(c, -.04, Vector2(z, z)); txo(D, "REPOSSESSED", Vector2(0, 0), 62, PINK, 1, INK, 26); draw_set_transform(Vector2.ZERO)
	if t > 1.0:
		var w := minf(W - 120, 820.0); var r := Rect2((W - w) * .5, H - 184, w, 156); plate(r); tx(D, it.n, Vector2(W * .5, r.position.y + 66), 34, INK, 1, w - 60); tx(B, it.d, Vector2(W * .5, r.position.y + 108), 24, TEAL.darkened(.35), 1, w - 60)
		if t > 2.2: hot.append([Rect2(0, 0, W, H), func(): over = ""; g.deed_done()])
func stampbox() -> void:
	var k := clampf(st.t * 7, 0, 1); var z := lerpf(3.0, 1.0, k * k); draw_rect(Rect2(0, 0, W, H), Color(PINK, .30 * (1 - clampf(st.t, 0, 1)))); draw_set_transform(Vector2(W * .5, H * .46), -.16, Vector2(z, z)); var l := D.get_string_size(st.a, 0, -1, 92).x; draw_rect(Rect2(-l * .5 - 30, -86, l + 60, 122), PINK, false, 9); txo(D, st.a, Vector2(0, 8), 92, PINK, 1, INK, 22); draw_set_transform(Vector2.ZERO); txo(B, st.b, Vector2(W * .5, H * .46 + 110), 26, PAPER, 1)
func the_end() -> void:
	var f: bool = g.save.end == "FORECLOSE"; var w := minf(W - 100, 900.0); var r := Rect2((W - w) * .5, H * .5 - 200, w, 400); plate(r); tx(D, "ACCOUNT CLOSED" if f else "DEBT FORGIVEN", Vector2(W * .5, r.position.y + 92), 44, PINK if f else TEAL, 1, w - 70)
	para("You repossessed the city of Mortmain. There is a clean sheet of paper where it was, and on it there is a glove. The head office is very pleased. The head office asks when you can start on the next one." if f else "Everything goes back where it was: the sea, the doors, the tomatoes. Nobody thanks you, because nobody can prove it was you. That evening, for the first time in years, the night comes in on time.", r.position + Vector2(56, 122), w - 112, 26, INK)
	var tm := int(g.save.time); tx(B, "%d coins   %d:%02d   stamped %d times" % [g.save.got.size(), tm / 60, tm % 60, g.save.stamps], Vector2(W * .5, r.end.y - 104), 22, TEAL.darkened(.35), 1); button(Rect2(W * .5 - 150, r.end.y - 86, 300, 56), "BACK TO WORK", func(): g.end_done(), INK, GOLD, 22)

extends SceneTree
# Plays the real game with the real controller. godot --headless --fixed-fps 60 -s tools/bot.gd -- bot [route ...]
var g; var pl
const T := .7071
func R() -> Dictionary:
	var r := {}
	r.sea_swim = ["sea", "quay", [[-16, 0, 66, ""], [-16, -6, 74, "j"], [-14, -6, 104, "s"], [12, -6, 104, "s"], [14.2, -6, 92, "s"], [10.6, .6, 91, "c"], [7, 0, 93, ""], [0, 0, 97.5, ""], [-5, 0, 97, ""], [-6.4, 18, 94, "c"], [0, 18.5, 91, ""]]]
	r.sea_wire = ["sea", "park", [[-74, 28, 88, ""], [-70, 30, 87.2, "j"], [-40, 26, 88, "w"], [-4, 18, 90, "w"], [0, 18, 90, ""]]]
	r.night = ["night", "quay", [[-16, -24, 74, ""], [-17, -24, 90, ""], [-13, -24, 101, ""], [-4, -24, 107, ""], [1, -24, 105, ""], [16, -24, 102, ""], [18, -24, 93, ""], [25, -24, 93, ""], [36, -24, 96, ""], [41, -22.6, 93, "j"]]]
	r.doors_drain = ["doors", "east", [[38, 0, 24, ""], [38, -5, 30, ""], [38, -5, 32, ""], [44, -5, 31, ""], [95, -5, 31, ""], [95.5, -5, 10, ""], [96, 0, 6.6, "c"], [97, 0, 3.6, "x"], [99.5, 0, 6, ""], [99.5, 0, 12, ""], [92.5, 0, 14, ""], [74, 8, 14, ""], [74.6, 8, 9, ""], [77, 8, 0, ""], [77, 8, -14, ""], [97, 16, -14, ""], [98.5, 16, -8, ""], [96, 16, -3, ""], [93.5, 17, 0, "j"]]]
	r.doors_roof = ["doors", "ministry", [[66, 0, -23, ""], [82.6, 0, -23, ""], [82.6, 9, -19.4, "c"], [86, 8, -20, ""], [91, 8, -20.6, ""], [91, 24.6, -18.6, "c"], [90, 24.6, -14, ""], [93.5, 16, -7.5, "j!"], [93.5, 17, -1, ""]]]
	r.red_climb = ["red", "stack", [[70, 0, -104, ""], [96, 0, -106, ""], [101.5, 0, -100, ""], [99.6, 3.2, -97.4, "j"], [94.6, 7, -93.2, "j"]]]
	for i in range(1, 13): var a := i * 1.31 - .7; r.red_climb[2].append([86 + cos(a) * 12.4, 7.1 + i * 3.4, -86 + sin(a) * 12.4, "j"])
	r.red_climb[2] += [[86, 49, -86, "j"]]
	r.red_lift = ["red", "stack", [[70, 0, -104, ""], [96, 0, -106, ""], [110, 0, -104, ""], [111, 0, -92, ""], [106.6, .4, -90.5, ""], [104.5, 47.6, -86, "L"], [94, 49, -86, ""], [88, 50, -86, "j"]]]
	r.names_ramp = ["names", "census", [[-66, 0, 0, ""], [-72, .2, 0, ""], [-73.6, .2, 3, ""]]]
	for k in range(0, 38): var d := deg_to_rad(28 + k * 30.0); if 28 + k * 30 < 1160: r.names_ramp[2].append([-86 + cos(d) * 13.5, minf(33, (k * 30 + 8) / 1080.0 * 33), sin(d) * 13.5, ""])
	r.names_ramp[2] += [[-84, 33, 1, "j"]]
	r.face_scaffold = ["face", "mayor", [[-50, 0, -66, ""], [-56, 0, -100, ""]]]
	var sc := Vector3(-86 + T * 25.5, 0, -86 - T * 25.5)
	for k in 12: var a := -PI / 4 + k * PI / 2; r.face_scaffold[2].append([sc.x + cos(a) * 4.3, 2.8 + k * 3, sc.z + sin(a) * 4.3, "j"])
	r.face_scaffold[2] += [[sc.x - T * 2.6, 36.2, sc.z + T * 2.6, "j"], [-86 + cos(PI / 4 + 5.0) * 12.9, 34, -86 + sin(PI / 4 + 5.0) * 12.9, ""], [-86 + cos(PI / 4 + 5.7) * 12, 36, -86 + sin(PI / 4 + 5.7) * 12, ""], [-86, 36.1, -86, "j"]]
	r.face_tongue = ["face", "mayor", [[-58, .5, -58, ""], [-77.2, 21, -77.2, ""], [-80, 21, -80, ""]]]
	for k in range(0, 20): var a := PI / 4 + 1.2 + (k + .5) * .22; r.face_tongue[2].append([-86 + cos(a) * 12.9, 21 + k * .75, -86 + sin(a) * 12.9, ""])
	r.face_tongue[2] += [[-86 + cos(PI / 4 + 5.7) * 12, 36, -86 + sin(PI / 4 + 5.7) * 12, ""], [-86, 36.1, -86, "j"]]
	r.moon_tube = ["moon", "bank", [[5, 0, -67, ""], [0, 0, -70, "O"], [0, .2, -80, ""], [0, .2, -88, ""], [0, 58, -90, "u"], [2.2, 60, -85.3, "j"], [4.9, 84, -85.2, "c"], [1.3, 84.8, -88, ""]]]
	return r
func at(p: Array) -> Vector3: return Vector3(p[0], p[1], p[2])
func _initialize() -> void: run()
func run() -> void:
	g = load("res://main.tscn").instantiate(); root.add_child(g); await process_frame; await physics_frame; pl = g.pl; g.ghost = true
	if film: g.save.sound = true; g.music.play(); g.testing = false; g.hud.set_process(true); g.film = true
	var rs := R(); var want := OS.get_cmdline_user_args().slice(1); var bad := 0
	for n in rs:
		if (not want.is_empty() and not want.has(n)) or rs[n][2].size() < 2: continue
		var ok: bool = await go(n, rs[n]); if not ok: bad += 1
	if OS.has_environment("PROF"): await story(); quit(); return
	if OS.has_environment("PRE") or film: quit(); return
	await guards()
	if want.is_empty() or want.has("extras"): bad += await extras()
	if want.is_empty():
		g.ghost = true; pre = ["red"]; print("with red already gone:")
		for n in ["sea_swim", "face_scaffold", "red_climb"]: if n != "red_climb": var ok2: bool = await go(n, rs[n]); if not ok2: bad += 1
		pre = ["moon", "red", "sea"]; print("with moon, red and sea gone:"); for n in ["names_ramp", "night"]: var ok3: bool = await go(n, rs[n]); if not ok3: bad += 1
		await story()
	print("BOT DONE, failures: ", bad); quit()
func reset(ids: Array) -> void:
	for id in Words.ORDER: g.save.taken.erase(id)
	shots = 0
	for id in ids: g.save.taken[id] = 1
	for id in Words.ORDER: g.apply(id, true)
	for it in g.items: it.n.queue_free()
	g.items = []
	for e in g.ents: if e.t == "item": g.make_item(e)
	await physics_frame
var shot := OS.get_environment("SHOTDIR"); var shots := 0
func photo(n: String) -> void: # draws only the frames that are kept
	RenderingServer.render_loop_enabled = true; await process_frame; await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s/play_%s_%02d.jpg" % [shot, n, shots], .9); shots += 1; RenderingServer.render_loop_enabled = false
var film := OS.has_environment("FILM")
var pre := Array(OS.get_environment("PRE").split(",", false))
func go(n: String, r: Array) -> bool:
	pl.warp(Vector3(0, 1, 24)); await physics_frame
	await reset((["sea"] if r[0] == "night" else []) + pre)
	if r[0] == "night": for k in 8: await physics_frame
	pl.warp(g.tray_pos(r[1])); pl.lock = false; g.mode = "play"; var t0 := 0; pl.jump_held = true
	for i in 10: await physics_frame
	for w in r[2]:
		var p := at(w); var f: String = w[3]; var k := 0; var jumped := false; var last := pl.global_position as Vector3; var still := 0
		if f == "O": for d in g.doors.duplicate(): if d.e.id == "bank": g.open_door(d)
		while true:
			if pl.st == "wire" and f == "j": break
			if g.save.taken.has(r[0]): break
			var d: Vector3 = p - pl.global_position; var h := Vector2(d.x, d.z).length()
			if f == "L":
				if absf(d.y) < 1.0: break
				g.bot_dir = Vector3.ZERO if h < .6 else Vector3(d.x, 0, d.z).normalized() * .6
			elif f == "w":
				g.bot_dir = Vector3(d.x, 0, d.z).normalized()
				if d.x < 0 or (pl.st != "wire" and k > 5): break
			elif h < (1.0 if f in ["", "x"] else 1.3) and d.y < 2.4 and d.y > (-6.0 if f == "j" else -2.4) and (f in ["s", "u"] or pl.st != "climb") and (pl.is_on_floor() or pl.swimming or f in ["s", "u", "w", "x"]): break
			elif f == "u" and h < 1.5 and d.y > 0: g.bot_dir = Vector3(.001, 0, 0)
			else: g.bot_dir = Vector3(d.x, 0, d.z).normalized() * (1.0 if h > 1.2 else clampf(h * .7, .1, 1))
			if f.begins_with("j"):
				if pl.is_on_floor() and (not jumped or still > 12): pl.press_jump(); jumped = true; still = 0
				elif jumped and pl.st == "move" and pl.velocity.y < -3 and h > 2.2 and not pl.gliding and not pl.used_glide and pl.wall_t > .2: pl.press_jump()
				if f == "j!" and h < 1.6 and not pl.is_on_floor(): pl.press_fist()
			elif f == "" and still > 25 and pl.is_on_floor(): pl.press_jump(); still = 0
			if film: g.cam_yaw = lerp_angle(g.cam_yaw, atan2(-pl.facing.x, -pl.facing.z), .035)
			if shot != "" and t0 % 45 == 0: await photo(n)
			await physics_frame; k += 1; t0 += 1; still = still + 1 if pl.global_position.distance_to(last) < .03 else 0; last = pl.global_position
			if OS.has_environment("TR") and k % 6 == 0 and w[3] == "": print("  t ", k, pl.global_position, pl.velocity, g.bot_dir, pl.is_on_floor(), pl.lock, pl.gliding, " ", pl.st)
			if k > (60 * 60 if f == "L" else 60 * 9): print("  FAIL ", n, " at ", pl.global_position.snapped(Vector3.ONE * .1), " heading ", w, " state ", pl.st); g.bot_dir = Vector3.ZERO; return false
		if g.save.taken.has(r[0]): break
	g.bot_dir = Vector3.ZERO
	for i in 60: await physics_frame; if g.save.taken.has(r[0]): break
	var got: bool = g.save.taken.has(r[0]); print("  ", "ok   " if got else "MISS ", n, "  ", snappedf(t0 / 60.0, .1), "s", "" if got else "  ended at %s" % pl.global_position)
	for i in (210 if film else 110): await physics_frame
	if film: g.hud.over = ""; if g.mode == "deed": g.deed_done()
	return got
func guards() -> void:
	await reset([]); g.ghost = false; g.mode = "play"; pl.lock = false; var w = g.wardens[0]; g.save.coins = 25
	pl.warp(w.p + Vector3(sin(w.yaw), 0.05, cos(w.yaw)) * 5); var c := 0
	while g.save.stamps == 0 and c < 600: await physics_frame; c += 1
	print("  guard stamped me after ", c / 60.0, "s, coins ", g.save.coins); for i in 90: await physics_frame
	await reset(["names"]); pl.warp(w.p + Vector3(sin(w.yaw), 0.05, cos(w.yaw)) * 4); var s0: int = g.save.stamps; for i in 300: await physics_frame
	print("  without names: ", "ignored" if g.save.stamps == s0 else "STILL CAUGHT")
	pl.warp(w.p - Vector3(sin(w.yaw), 0, cos(w.yaw)) * 2); pl.facing = Vector3(sin(w.yaw), 0, cos(w.yaw)); pl.press_act(); print("  flick: ", w.st)
	for i in 120: await physics_frame
	print("  then: ", w.st, " at ", w.p)

func extras() -> int:
	var bad := 0; await reset([]); g.ghost = true; var sp: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	for l in g.lots: # floating in the open, with something to stand on under it
		var q := PhysicsShapeQueryParameters3D.new(); var s := SphereShape3D.new(); s.radius = .45; q.shape = s; q.transform.origin = l.p; q.collision_mask = 1
		var under: float = l.p.y - g.ground(l.p - Vector3.UP * 1.0)
		var up := sp.intersect_ray(PhysicsRayQueryParameters3D.create(l.p, l.p + Vector3.UP * 1.0, 1))
		if not sp.intersect_shape(q).is_empty() or under > 3.2 or under < .5 or not up.is_empty(): bad += 1; print("  LOT ", l.i, " BLOCKED at ", l.p, " floor ", snappedf(under, .1), " in ", sp.intersect_shape(q).size())
	var paths := {stay = [[-101, 0, 72, ""], [-101, 7, 99.6, ""], [-86, 7, 100, ""], [-71, 7, 72.4, ""], [-71, 14, 99.4, ""], [-86, 14, 100, ""], [-101, 14, 72, ""], [-101, 21, 99.6, ""], [-86, 21, 100, ""], [-71, 21, 72.4, ""], [-71, 28, 99.4, ""], [-86, 28, 98, ""], [-80, 28, 82, ""]], wire = [[-74, 28, 88, ""], [-70, 30, 87.2, "j"], [-40, 26, 88, "w"], [-4, 18, 90, "w"], [-2, 18, 90, ""]]}
	var all := R(); paths.census = all.names_ramp[2].slice(0, -1); paths.tongue = all.face_tongue[2].slice(0, 22)
	for e in g.races:
		pl.warp(e.p + Vector3(0, .3, 0)); for i in 12: await physics_frame
		g.start_race(e); var fine := true
		for w in paths[e.id]:
			var k := 0; var p := at(w); var f: String = w[3]
			while not g.run.is_empty():
				var d: Vector3 = p - pl.global_position; var h := Vector2(d.x, d.z).length(); g.bot_dir = Vector3(d.x, 0, d.z).normalized()
				if f == "w":
					if d.x < 0 or (pl.st != "wire" and k > 5): break
				elif f == "j" and pl.st == "wire": break
				elif h < 1.2 and pl.is_on_floor(): break
				if f == "j" and k == 0: pl.press_jump()
				await physics_frame; k += 1
				if k > 900: fine = false; break
			if not fine: break
		for i in 40: await physics_frame
		g.bot_dir = Vector3.ZERO; var m: int = g.save.races.get(e.id + "_m", -1)
		print("  race ", e.id, " ", snappedf(g.save.races.get(e.id, -1.0), .1), "s  par ", e.par, " gold ", e.gold, " medal ", m); if m < 1: bad += 1
		if not g.run.is_empty(): print("    stuck before ring ", g.run.i, " at ", pl.global_position); g.run = {}
	for k in 3:
		g.save.stamps = k; g.save.lien = ""; g.save.coins = 12; pl.lock = false; g.caught(g.wardens[0]); for i in 110: await physics_frame
		var was: String = g.save.lien; var t: Dictionary = g.target(); g.context(); print("  seized ", was, ", tray offers ", t.get("l", "nothing"), ", then lien '", g.save.lien, "' coins ", g.save.coins)
	return bad
func story() -> void:
	if OS.has_environment("PROF"):
		await reset([]); g.ghost = true; pl.warp(Vector3(0, 1, 24)); var W = g.wardens; var M = g.movers; var Q = g.posters; var C = g.coins
		for m in ["all", "no wardens", "no movers", "no coins", "no posters", "no player"]:
			if m == "no wardens": g.wardens = []
			if m == "no movers": g.movers = []
			if m == "no coins": g.coins = []
			if m == "no posters": g.posters = []
			if m == "no player": pl.set_physics_process(false)
			var t := 0.0; var u0 := Time.get_ticks_usec(); for i in 200: await physics_frame
			t = (Time.get_ticks_usec() - u0) / 200000.0 / 10
			print("  ", m, " %.2f" % (t * 10))
		return
	g.hud.kd = g.doors.filter(func(d): return d.e.id == "min")[0] if g.doors.any(func(d): return d.e.id == "min") else {}
	if not g.hud.kd.is_empty():
		for k in "4171": g.hud.press(k)
		var no: bool = not g.save.open.has("min"); for k in "4172": g.hud.press(k)
		print("  keypad: wrong code ", "refused" if no else "ACCEPTED", ", right code ", "opened" if g.save.open.has("min") else "FAILED")
	g.save.coins = 50; g.hud.buy(Words.UP[0]); g.hud.buy(Words.UP[3]); print("  shop: ", g.save.up, " left ", g.save.coins)
	for n in g.npcs: for v in 2: for s in [[], Words.ORDER]: if Words.say(n.id, func(i): return s.has(i), s.size(), v).size() < 1: print("  EMPTY LINE ", n.id)
	for e in ["FORECLOSE", "FORGIVE"]:
		g.save.end = ""; for t in Words.ORDER: g.save.taken[t] = 1; g.save.off.erase(t); g.apply(t, true)
		g.stamps(true); pl.warp(g.ending[0 if e == "FORECLOSE" else 1].p + Vector3(0, .3, 3)); for i in 20: await physics_frame
		var t: Dictionary = g.target(); print("  ending offered: ", t.get("l", "NONE")); g.context()
		for i in 60 * 16: await physics_frame
		print("  ", e, " -> card ", g.hud.over, ", items returned ", g.save.off.size()); g.end_done(); for i in 20: await physics_frame
		print("  back in play: ", g.mode, " locked ", pl.lock)
	g.save.off = {}; g.save.end = ""
	pl.warp(Vector3(130, 2, 0)); for i in 240: await physics_frame
	print("  fell off the edge, returned to ", pl.global_position.snapped(Vector3.ONE))
	# cost of the scripts alone, busiest spot
	await reset([]); g.ghost = true; pl.warp(Vector3(0, 1, 24)); var a := 0.0; var b := 0.0
	for i in 240: await physics_frame; a += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS); b += Performance.get_monitor(Performance.TIME_PROCESS)
	print("  script cost per frame: physics %.2f ms, draw logic %.2f ms" % [a / 240 * 1000, b / 240 * 1000])

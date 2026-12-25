extends SceneTree
# Real touch events, from title screen to walking, jumping, docket and reload.
var g
func tap(p: Vector2, id := 1) -> void: touch(p, true, id); await frames(4); touch(p, false, id); await frames(4)
func touch(p: Vector2, on: bool, id: int) -> void: var e := InputEventScreenTouch.new(); e.index = id; e.position = p; e.pressed = on; g.hud._input(e)
func frames(n: int) -> void: for i in n: await physics_frame; await process_frame
func _initialize() -> void: run()
func run() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://arrears.json"))
	g = load("res://main.tscn").instantiate(); root.add_child(g); await frames(5); var W: float = g.hud.W; var H: float = g.hud.H
	await tap(Vector2(W - 180, H - 80)); print("begin: ", g.mode, " / ", g.hud.over)
	var n := 0; while g.hud.over == "talk" and n < 40: await tap(Vector2(W / 2, H / 2)); n += 1
	print("dialogue closed after ", n, " taps, locked ", g.pl.lock)
	var a: Vector3 = g.pl.global_position; touch(Vector2(150, 450), true, 2)
	var d := InputEventScreenDrag.new(); d.index = 2; d.position = Vector2(150, 360); d.relative = Vector2(0, -90); g.hud._input(d); await frames(40); print("stick moved glove ", snappedf(a.distance_to(g.pl.global_position), .1), " m")
	touch(g.hud.btn.jump[0], true, 3); for q in 4: await frames(4); print("   y ", snappedf(g.pl.global_position.y, .01), " v ", g.pl.velocity.snapped(Vector3.ONE * .1), " ", g.hud.pressed, " ", g.pl.st); touch(Vector2.ZERO, false, 3); await frames(4)
	touch(g.hud.btn.jump[0], true, 3); await frames(6); print("palm open: ", g.pl.gliding); touch(Vector2.ZERO, false, 3); touch(g.hud.btn.fist[0], true, 4); await frames(3); print("slam: ", g.pl.st); touch(Vector2.ZERO, false, 4); touch(Vector2.ZERO, false, 2); await frames(60)
	var y: float = g.cam_yaw; touch(Vector2(700, 250), true, 5); d.index = 5; d.position = Vector2(800, 250); d.relative = Vector2(100, 0); g.hud._input(d); touch(Vector2.ZERO, false, 5); print("camera turned ", snappedf(y - g.cam_yaw, .01))
	await tap(Vector2(W - 80, 40)); print("docket: ", g.hud.over); await tap(Vector2(W - 24 - 90, 18 + 50)); print("closed: '", g.hud.over, "'")
	g.save.taken["moon"] = 1; g.save.coins = 12; g.store(); g.queue_free(); await frames(3)
	g = load("res://main.tscn").instantiate(); root.add_child(g); await frames(5); print("reload: moon gone ", g.gone("moon"), ", coins ", g.save.coins, ", items left ", g.items.size()); DirAccess.remove_absolute(ProjectSettings.globalize_path("user://arrears.json")); quit()

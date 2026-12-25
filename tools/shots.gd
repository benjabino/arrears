extends SceneTree
# shots.gd -- <file of steps>: each line "mode|px,py,pz|yaw,pitch|taken,ids|hud|seconds"
func _initialize() -> void:
	var g = load("res://main.tscn").instantiate(); root.add_child(g); await process_frame; g.save.sound = false; g.music.stop()
	var i := 0
	for l in FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0]).split("\n", false):
		var a := l.split("|"); g.save.taken = {}; g.save.off = {}; for t in a[3].split(",", false): g.save.taken[t] = 1
		for t in Words.ORDER: g.apply(t, true)
		g.mode = a[0]; g.hud.over = ""; g.pl.lock = false
		if a.size() > 6: g.ghost = true; g.hud.visible = a[6] != "city"
		var v := a[1].split_floats(","); var c := a[2].split_floats(","); g.pl.warp(Vector3(v[0], v[1], v[2])); g.cam_yaw = c[0]; g.cam_pitch = c[1]; g.pl.facing = Vector3(-sin(c[0] + .6), 0, -cos(c[0] + .6))
		if a[4] == "paper": g.mode = "end"; g.save.end = "FORECLOSE"; g.cine = {p = Vector3(0, 6, 0), t = 5.0, wide = true}; RenderingServer.global_shader_parameter_set("paper", .42)
		elif a[4] == "talk": g.hud.talk("IN-TRAY", Words.say("tray", g.gone, 0, 0)); g.hud.lt = 9
		elif a[4] == "deed": g.hud.deed("sea"); g.hud.t0 = g.T - 5; g.mode = "deed"
		elif a[4] == "stamp": g.hud.stamp("DENIED", "They've taken your glide."); g.hud.st.t = .4
		elif a[4] == "pad": g.hud.keypad(g.doors[0])
		elif a[4] == "end": g.save.end = "FORGIVE"; g.hud.over = "end"
		elif a[4] == "lots": g.hud.page = 1; for k in 23: g.save.lots[str(k)] = 1
		if a[4] == "lots": g.hud.lotsel = 7; g.hud.freeze("docket")
		elif a[4].begins_with("docket"): g.hud.page = int(a[4].right(1)); g.hud.freeze("docket"); g.hud.did = "moon"
		elif a[4] != "": g.hud.freeze(a[4])
		var n := int(float(a[5]) * 10)
		for k in maxi(3, n): await process_frame
		g.cam_idle = 0; await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg((OS.get_cmdline_user_args()[1] if OS.get_cmdline_user_args().size() > 1 else "/tmp/s") + "%02d.jpg" % i, .92); i += 1
	quit()

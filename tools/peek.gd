extends SceneTree
func _initialize() -> void:
	var c = load("res://city/city.scn").instantiate(); root.add_child(c)
	var w := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_SKY; e.sky = Sky.new(); var m := ShaderMaterial.new(); m.shader = load("res://src/sky.gdshader"); e.sky.sky_material = m; w.environment = e; root.add_child(w)
	var cam := Camera3D.new(); cam.fov = 68; cam.far = 900; root.add_child(cam); cam.current = true
	var a := OS.get_cmdline_user_args(); var day := float(a[0]); RenderingServer.global_shader_parameter_set("day", day)
	for n in c.get_children(): if n.get_meta("k", "") == "day": n.visible = day > .5
	var i := 0
	for s in a.slice(1):
		var v := s.split_floats(","); cam.look_at_from_position(Vector3(v[0], v[1], v[2]), Vector3(v[3], v[4], v[5]))
		for k in 3: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("/tmp/s%d.jpg" % i, .9); i += 1
	quit()

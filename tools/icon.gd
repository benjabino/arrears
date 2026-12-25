extends SceneTree
func _initialize() -> void:
	var g = load("res://main.tscn").instantiate(); root.add_child(g); await process_frame; g.music.stop(); g.hud.visible = false; g.city.visible = false; g.set_process(false); g.set_physics_process(false)
	for c in g.get_children(): if c is Node3D and not c in [g.pl, g.cam, g.dome, g.moon]: c.visible = false
	var p = g.pl; p.set_physics_process(false); p.global_position = Vector3(0, 200, 0); p.reset_physics_interpolation(); p.blob.visible = false
	var f := Vector3(0, .30, -1).normalized(); var c0 := Vector3(0, 200, 0) + Vector3(.05, .98, 0) - f * 3.1; g.cam.fov = 50; g.cam.look_at_from_position(c0, c0 + f); g.dome.position = c0; g.moon.position = c0 + f * 33 + Vector3(0, 2.0, 0); g.moon.look_at(c0, Vector3.UP, true)
	p.body.rotation.y = .35; p.tilt.rotation = Vector3(-.1, 0, -.10); p.palm.position.y = -.05
	var P := [[.25, -.55, .25], [.35, -.16, .2], [.1, .14, .2], [.25, .55, .25], [1.5, 0, .1]]
	for i in 5: p.fingers[i][0].rotation = Vector3(-P[i][0], 0, P[i][1]) if i < 4 else Vector3(-.2, 0, 1.75); p.fingers[i][1].rotation = Vector3(P[i][2], 0, 0) if i < 4 else Vector3(0, 0, .35)
	for k in 6: await process_frame
	await RenderingServer.frame_post_draw; var im := root.get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.save_png("res://icon.png"); quit()

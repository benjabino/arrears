extends SceneTree
# Builds the city once: geometry, collision, hand-computed light. Run after changing src/mortmain.gd
const SUN := Vector3(.45, .72, .53)
var sp: PhysicsDirectSpaceState3D
var rq := PhysicsRayQueryParameters3D.new()
var lamps := []; var dirs := []
func _initialize() -> void:
	var t0 := Time.get_ticks_msec()
	var c := Mortmain.new(); c.build(); lamps = c.lamps
	var w := Node3D.new(); root.add_child(w)
	var city := Node3D.new(); city.name = "City"
	for g in c.shapes:
		var b := StaticBody3D.new(); b.name = "B_" + g; city.add_child(b); b.owner = city; b.set_meta("k", g)
		for s in c.shapes[g]:
			var n := CollisionShape3D.new(); n.shape = s[0]; n.transform = s[1]; b.add_child(n); n.owner = city
			if g == "day": n.disabled = false
	w.add_child(city)
	await physics_frame; await physics_frame; await physics_frame
	sp = root.world_3d.direct_space_state
	for g in ["day"]: if city.has_node("B_" + g): for n in city.get_node("B_" + g).get_children(): n.disabled = true
	await physics_frame; await physics_frame
	for i in 12:
		var y := (i + .5) / 12; var r := sqrt(1 - y * y); dirs.append(Vector3(cos(i * 2.4) * r, y, sin(i * 2.4) * r))
	var mat := ShaderMaterial.new(); mat.shader = load("res://src/world.gdshader"); var tot := 0
	for g in c.layers:
		var cells := {}
		for f in c.layers[g]:
			var m: Vector3 = (f.a + f.c) * .5; var far := maxf(absf(m.x), absf(m.z)) > 130 or m.y < -26
			var k := "far" if far else "%d_%d" % [int(floor((m.x + 125) / 50)), int(floor((m.z + 125) / 50))]
			if not cells.has(k): cells[k] = []
			cells[k].append(f)
		for k in cells:
			var m: ArrayMesh = Kit.mesh(cells[k], 60.0 if k == "far" else 2.6, null if k == "far" else light, k != "far")
			if m == null: continue
			var n := MeshInstance3D.new(); n.mesh = m; n.material_override = mat; n.name = "M_%s_%s" % [g, k]; n.set_meta("k", g); n.cast_shadow = 0
			city.add_child(n); n.owner = city; tot += m.surface_get_array_len(0)
	ResourceSaver.save(mat, "res://city/world.tres"); mat.take_over_path("res://city/world.tres")
	var ps := PackedScene.new(); ps.pack(city); ResourceSaver.save(ps, "res://city/city.scn", ResourceSaver.FLAG_COMPRESS)
	var f := FileAccess.open("res://city/ents.bin", FileAccess.WRITE); f.store_var(c.ents); f.close()
	var kinds := {}
	for e in c.ents: kinds[e.t] = kinds.get(e.t, 0) + 1
	print("BAKED verts ", tot, " shapes ", c.shapes.base.size(), " ents ", kinds, " ", (Time.get_ticks_msec() - t0) / 1000.0, "s"); quit()
func ray(a: Vector3, b: Vector3) -> float: # 1 clear, 0 blocked
	rq.from = a; rq.to = b; var h := sp.intersect_ray(rq)
	return 1.0 if h.is_empty() else a.distance_to(h.position) / a.distance_to(b) * .7
func light(p: Vector3, n: Vector3) -> Array:
	var o := p + n * .06; var nl := n.dot(SUN); var sun := 0.0
	if nl > 0:
		for j in 3: sun += 1.0 if ray(o, o + (SUN + Vector3(sin(j * 2.1), 0, cos(j * 2.1)) * .035) * 130) == 1.0 else 0.0
		sun *= minf(1, nl * 1.5) / 3
	var ao := 0.0; var ws := 0.0; var t := n.cross(Vector3.UP if absf(n.y) < .9 else Vector3.RIGHT).normalized(); var b := n.cross(t)
	for d in dirs: var v: Vector3 = t * d.x + n * d.y + b * d.z; ao += ray(o, o + v * 11) * d.y; ws += d.y
	ao /= ws
	var c := Color(0, 0, 0)
	for l in lamps:
		var dv: Vector3 = l[0] - o; var dd := dv.length()
		if dd > l[1]: continue
		var k := pow(1 - dd / l[1], 2) * (maxf(0, n.dot(dv / dd)) * .85 + .15)
		if k < .01: continue
		if ray(o, o + dv * maxf(0, 1 - 1.4 / maxf(dd, 1.41))) < 1.0: k *= .12
		c += Color(l[2].r, l[2].g, l[2].b) * k * 1.3
	return [sun, 0.0 if ao < .035 and c.r + c.g + c.b < .01 and sun == 0 else maxf(ao, .02), c]

extends SceneTree
func _initialize() -> void:
	var c := Mortmain.new(); c.build(); var n := {}; var lo := 0.0; var hi := 0.0; var ex := 0.0
	for e in c.ents: n[e.t] = n.get(e.t, 0) + 1
	for s in c.shapes.base: var p: Vector3 = s[1].origin; lo = minf(lo, p.y); hi = maxf(hi, p.y); if p.y > -26: ex = maxf(ex, maxf(absf(p.x), absf(p.z)))
	print("  walkable square about %d m on a side, from %d m below street to %d m above" % [ex * 2, -lo, hi])
	print("  running speed 11 m/s, single jump 2.8 m, triple jump 6.6 m")
	print("  solid pieces %d, light sources %d" % [c.shapes.base.size(), c.lamps.size()]); print("  placed things: ", n)
	quit()

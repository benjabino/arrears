class_name Glove
extends CharacterBody3D
# A rubber glove that walks on two fingers.
var g # game
var stick := Vector2.ZERO; var jump_held := false; var fist_held := false
var jbuf := 0.0; var coyote := 0.0; var chain := 0; var chain_t := 0.0; var glide_t := 0.0; var gliding := false; var used_glide := false
var st := "move"; var st_t := 0.0; var facing := Vector3(0, 0, -1); var safe := Vector3.ZERO; var safe_t := 0.0; var spawn := Vector3.ZERO
var fist_t := 9.0; var slam_t := 9.0; var act_t := 9.0; var snapped := false; var wall_n := Vector3.ZERO; var wall_t := 9.0; var cool := 0.0
var rope; var wire; var wire_s := 0.0; var wire_v := 0.0; var m0 := Vector3.ZERO; var m1 := Vector3.ZERO; var was_floor := true; var step := 0.0; var fallv := 0.0
var speed := 0.0; var swimming := false; var crouch := false; var spin := 0.0; var lock := false; var drafted := false
var body: Node3D; var tilt: Node3D; var fingers := []; var pose := []; var palm: Node3D; var cuff: Node3D; var blob: MeshInstance3D; var squash := 1.0
const G := 32.0
const CUFF := [[Color(.10, .08, .35), Color(.35, .22, .8)], [Color(.75, .1, .4), Color(1, .75, .15)], [Color(.02, .45, .42), Color(.75, .95, .2)], [Color(1, .93, .75), Color(.1, .08, .3)], [Color(1, .7, .05), Color(1, .3, .55)]]
var sleeve: MeshInstance3D
func dress() -> void: sleeve.material_override = g.mat(CUFF[g.save.cuff][0], 2, CUFF[g.save.cuff][1], true)
# finger poses: [pitch, spread, curl] for index, middle, ring, little, thumb
const P := {
	stand = [[.15, -.25, 1.6], [0, 0, .1], [0, 0, .1], [.15, .25, 1.6], [.9, 0, .5]], fist = [[-1.5, 0, 2.0], [-1.5, 0, 2.0], [-1.5, 0, 2.0], [-1.5, 0, 2.0], [1.2, 0, 1.2]],
	up = [[.5, -.7, .2], [.9, -.1, .5], [-.7, .1, .7], [.5, .7, .2], [1.4, 0, .1]], open = [[0, -.42, .05], [0, -.14, .05], [0, .14, .05], [0, .42, .05], [1.0, 0, .0]],
	climb = [[-1.0, -.2, 1.3], [-1.0, 0, 1.3], [-1.0, 0, 1.3], [-1.0, .2, 1.3], [1.4, 0, 1.0]], flick = [[-1.8, -.1, .0], [0, 0, .1], [0, 0, .1], [.3, .3, 1.8], [1.0, 0, .8]], snap = [[.2, -.3, 1.6], [-2.2, 0, .5], [0, 0, .1], [.2, .3, 1.7], [2.4, 0, .3]],
	low = [[.9, -.5, .6], [1.1, -.1, .5], [-1.1, .1, -.3], [-.9, .5, -.3], [1.3, 0, .2]]}

func _ready() -> void:
	var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = .5; s.height = 1.7; c.shape = s; c.position.y = .85; add_child(c)
	floor_max_angle = deg_to_rad(52); floor_snap_length = .45; collision_mask = 1; platform_floor_layers = 1; safe_margin = .02
	body = Node3D.new(); add_child(body); tilt = Node3D.new(); tilt.position.y = .85; body.add_child(tilt)
	var Y := Color(1, .80, .02); var Y2 := Color(1, .52, .05); var W := Color(.98, .95, .86); var N := Color(.10, .08, .35)
	palm = Node3D.new(); tilt.add_child(palm)
	var pm := BoxMesh.new(); pm.size = Vector3(.86, .66, .34)
	g.part(palm, g.rbox(Vector3(.92, .74, .40), .17), Vector3(0, .32, 0), Y, true, 6)
	cuff = Node3D.new(); cuff.position.y = .68; palm.add_child(cuff)
	g.part(cuff, g.cylm(.30, .36, .16), Vector3(0, .06, 0), Y2, true, 6); g.part(cuff, g.cylm(.40, .44, .34), Vector3(0, .28, 0), W, true, 6); sleeve = g.part(cuff, g.cylm(.47, .43, .42), Vector3(0, .62, 0), N, true, 2, Color(.35, .22, .8)); dress(); g.part(cuff, g.cylm(.34, .34, .05), Vector3(0, .84, 0), Color(.03, .01, .06))
	g.part(cuff, g.sph(.10), Vector3(.40, .28, .10), Color(1, .75, .1), true)
	for k in 3: g.part(palm, g.caps(.035, .34), Vector3(-.2 + k * .2, .34, .20), Y2)
	for i in 5:
		var th := i == 4; var f := Node3D.new(); f.position = Vector3(-.33 + i * .22, .02, 0) if not th else Vector3(.40, .30, .06); palm.add_child(f)
		var l1 := .44 if not th else .34; var l2 := .40 if not th else .3; var r := .125 if not th else .13
		g.part(f, g.caps(r, l1 + r * 2), Vector3(0, -l1 * .5, 0), Y, true, 6); var k := Node3D.new(); k.position.y = -l1; f.add_child(k)
		g.part(k, g.caps(r * .96, l2 + r * 2), Vector3(0, -l2 * .5, 0), Y, true, 6); g.part(k, g.sph(r * 1.06), Vector3(0, -l2, 0), Y2, true, 6)
		fingers.append([f, k]); pose.append(Vector3.ZERO)
	blob = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.7, 1.7); q.orientation = PlaneMesh.FACE_Y; blob.mesh = q; blob.top_level = true; blob.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var m := ShaderMaterial.new(); var sh := Shader.new(); sh.code = "shader_type spatial; render_mode unshaded,shadows_disabled; void fragment(){ float r=length(UV-.5)*2.; float a=atan(UV.y-.5,UV.x-.5); float o=smoothstep(1.,.94,r)*(1.-smoothstep(.80,.74,r)*.45); ALBEDO=vec3(.02,.0,.07); ALPHA=o*.8*step(.35,fract(a*1.2732+TIME*.3)+step(r,.76)); }"; m.shader = sh; blob.material_override = m; add_child(blob)

func high() -> float: return 1.09 if g.up("jump") else 1.0
func grav() -> float: return .42 if g.gone("moon") else 1.0
func leap(v: float) -> void: velocity.y = v * high() * (sqrt(grav()) * 1.32 if g.gone("moon") else 1.0); jbuf = 0; coyote = 0; was_floor = false; floor_snap_length = 0; used_glide = false; squash = 1.35
func press_jump() -> void: jbuf = .13
func press_fist() -> void:
	fist_t = 0
	if st == "move" and not is_on_floor() and not swimming and coyote <= 0: st = "slam"; st_t = 0; velocity = Vector3(0, 6, 0); gliding = false; g.sfx("wind")
	elif st in ["climb", "wire"]: st = "move"; cool = .5
func press_act() -> void:
	if lock or st in ["slam", "mantle"]: return
	if g.context(): return
	if act_t < .3: return
	if g.save.lien == "flick": act_t = 0; g.sfx("no"); g.hud.note("Your flick has been seized."); return
	act_t = 0; snapped = not g.flick_target(global_position, facing); g.flick(global_position + Vector3.UP * .8, facing, snapped)

func _physics_process(dt: float) -> void:
	st_t += dt; fist_t += dt; slam_t += dt; act_t += dt; wall_t += dt; cool -= dt; jbuf -= dt; coyote -= dt; chain_t -= dt
	if lock: velocity.x = 0; velocity.z = 0; stick = Vector2.ZERO; jbuf = 0
	var yaw: float = g.cam_yaw; var wish := Vector3(stick.x, 0, stick.y).rotated(Vector3.UP, yaw)
	if g.bot_dir != Vector3.ZERO: wish = g.bot_dir
	if st == "mantle":
		var t := st_t / .24; velocity = Vector3.ZERO
		global_position = Vector3(m0.x, lerpf(m0.y, m1.y, minf(1, t * 1.5)), m0.z).lerp(m1, clampf(t * 1.6 - .6, 0, 1))
		if t >= 1: st = "move"; coyote = .1; was_floor = true
		return
	if st == "climb": climb(dt, wish); return
	if st == "wire": ride(dt); return
	if st == "slam":
		if st_t < .16: velocity = Vector3(0, 2, 0); spin = st_t / .16 * TAU
		else: velocity = Vector3(0, -40, 0); spin = 0
		fallv = -40; move_and_slide()
		if is_on_floor(): st = "move"; slam_t = 0; squash = .55; velocity = Vector3.ZERO; was_floor = true; glide_t = glide_max(); g.slam(self)
		checks(dt); return
	var fl := is_on_floor(); swimming = g.wet(global_position)
	if fl: coyote = .10; glide_t = glide_max(); used_glide = false; floor_snap_length = .45
	crouch = fist_held and fl
	# steering
	var hv := Vector3(velocity.x, 0, velocity.z); var top := 11.0
	if swimming: top = 7.5
	if crouch: top = 4.6
	var acc := (75.0 if wish.length() > .1 else 60.0) if fl else 30.0
	if crouch and hv.length() > 4.7: acc = 15.0
	if not fl and hv.length() > 11.2: acc = 14.0 if hv.dot(wish) > 0 else 26.0; top = maxf(11.0, hv.length() - 4 * dt)
	if slam_t < .22 and fl: top = 0
	hv = hv.move_toward(wish.limit_length(1) * top, acc * dt); velocity.x = hv.x; velocity.z = hv.z; speed = hv.length()
	if wish.length() > .15: var a := lerp_angle(atan2(facing.x, facing.z), atan2(wish.x, wish.z), minf(1, dt * (14.0 if fl else 6.0))); facing = Vector3(sin(a), 0, cos(a))
	# falling, gliding, floating
	if swimming:
		var tgt: float = g.sea_y - .75; velocity.y = lerpf(velocity.y, (tgt - global_position.y) * 6.0, minf(1, dt * 7)); glide_t = glide_max(); used_glide = false
		if jbuf > 0: leap(14.0); swimming = false; g.sfx("splash")
	else:
		var gr := G * grav(); if velocity.y > 0 and not jump_held and g.bot_dir == Vector3.ZERO: gr *= 1.55
		if not fl: velocity.y = maxf(velocity.y - gr * dt, -36.0)
		drafted = false
		for d in g.drafts:
			var o: Vector3 = global_position - d.p
			if Vector2(o.x, o.z).length() < d.r and o.y > -1 and o.y < d.h: velocity.y = move_toward(velocity.y, d.v * clampf((d.h - o.y) / 3.0, .1, 1), 90 * dt); glide_t = glide_max(); used_glide = false; drafted = true; floor_snap_length = 0
		if gliding:
			glide_t -= dt; velocity.y = maxf(velocity.y, -2.6)
			if not jump_held or glide_t <= 0 or fl: gliding = false
	# jumping
	if jbuf > 0 and not swimming:
		if coyote > 0:
			if slam_t < .32: leap(23.0); chain = 0; g.sfx("boing", 1.2)
			elif fist_held and speed > 5.0 and g.save.lien != "leap": leap(12.0); var d := (wish.normalized() if wish.length() > .1 else facing); velocity.x = d.x * 19; velocity.z = d.z * 19; chain = 0; spin = -.01; g.sfx("jump", .8)
			elif fist_held: leap(20.0); velocity -= facing * 3; chain = 0; spin = .01; g.sfx("jump", 1.3)
			else:
				chain = chain + 1 if chain_t > 0 and speed > 5 and chain < 3 else 1
				leap([13.6, 16.4, 21.0][chain - 1]); if chain == 3: spin = .01
				g.sfx("jump", [1.0, 1.15, 1.35][chain - 1])
		elif wall_t < .16:
			leap(15.5); velocity.x = wall_n.x * 11; velocity.z = wall_n.z * 11; facing = Vector3(wall_n.x, 0, wall_n.z).normalized(); wall_t = 9; chain = 0; g.sfx("jump", 1.1); g.puff(global_position + Vector3.UP * .6 - wall_n * .5, 5)
		elif not used_glide and glide_t > 0 and jump_held and g.save.lien != "glide": gliding = true; used_glide = true; jbuf = 0; velocity.y = maxf(velocity.y, 1.5); g.sfx("flap")
	fallv = velocity.y; var before := velocity
	move_and_slide()
	fl = is_on_floor()
	if is_on_wall():
		var n := get_wall_normal()
		if absf(n.y) < .3: wall_n = n; wall_t = 0; if not is_on_floor(): try_mantle(wish)
		if st == "mantle": return
		elif speed > 9 and velocity.length() < 3 and act_t > .4 and wish.length() < .1: pass
	if fl and not was_floor:
		chain_t = .20; squash = .72 if fallv < -14 else .88; g.sfx("step", .7); g.puff(global_position, 4 if fallv < -12 else 2); spin = 0; gliding = false
		if chain == 3: chain = 0
	if fl:
		for i in get_slide_collision_count():
			var c := get_slide_collision(i).get_collider()
			if c and c.get_meta("k", "") == "redbounce" and fallv <= 0.5: position.y += .1; leap(26.0); chain = 0; spin = .01; g.sfx("boing"); break
	was_floor = fl
	checks(dt)

func glide_max() -> float: return 2.8 if g.up("glide") else 1.2
func try_mantle(wish: Vector3) -> void:
	if velocity.y > 7 or wish.dot(-wall_n) < .35 or cool > 0: return
	var sp := get_world_3d().direct_space_state; var into := Vector3(-wall_n.x, 0, -wall_n.z).normalized(); var top := global_position + into * 1.0 + Vector3.UP * 2.35
	var r := sp.intersect_ray(PhysicsRayQueryParameters3D.create(top, top + Vector3.DOWN * 2.1, 1, [get_rid()]))
	if r.is_empty() or r.normal.y < .75 or not sp.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * .5, global_position + Vector3.UP * 2.3, 1, [get_rid()])).is_empty(): return
	if not sp.intersect_ray(PhysicsRayQueryParameters3D.create(r.position + Vector3.UP * .1, r.position + Vector3.UP * 1.6, 1, [get_rid()])).is_empty(): return
	m0 = global_position; m1 = r.position + Vector3.UP * .03; st = "mantle"; st_t = 0; facing = into; gliding = false; g.sfx("grab"); used_glide = false; glide_t = glide_max()

func climb(dt: float, wish: Vector3) -> void:
	var up := -stick.y; if g.bot_dir != Vector3.ZERO: up = 1.0
	var c: Vector3 = rope.p; var off := Vector3(global_position.x - c.x, 0, global_position.z - c.z).normalized()
	off = off.rotated(Vector3.UP, stick.x * dt * 2.6); velocity = Vector3.ZERO
	var y := global_position.y + up * 8.5 * dt; step += absf(up) * dt * 3; if step > 1: step = 0; g.sfx("grab", 1.3)
	facing = -off
	if y > c.y + rope.h - .6: # over the top, in the direction you're pushing
		st = "move"; cool = .55; global_position.y = c.y + rope.h - .5; var d := wish.normalized() if wish.length() > .2 else facing; leap(13.0); velocity.x = d.x * 7; velocity.z = d.z * 7; facing = d; g.sfx("jump"); return
	if y < c.y + .05: st = "move"; cool = .3; return
	global_position = global_position.lerp(Vector3(c.x, y, c.z) + off * (rope.r + .56), .4); global_position.y = y
	if jbuf > 0:
		st = "move"; cool = .45; var d := wish.normalized() if wish.length() > .3 and wish.dot(facing) < .5 else off; leap(14.0); velocity.x = d.x * 10; velocity.z = d.z * 10; facing = d; g.sfx("jump")
	checks(dt)

func ride(dt: float) -> void:
	var a: Vector3 = wire.p; var b: Vector3 = wire.b; var d := b - a; var l := d.length(); d /= l
	wire_v = move_toward(wire_v, 23.0, dt * 16); wire_s += wire_v * dt; global_position = a + d * wire_s - Vector3.UP * 1.75; velocity = Vector3.ZERO; facing = Vector3(d.x, 0, d.z).normalized()
	if jbuf > 0 or wire_s > l - .6: st = "move"; cool = .5; leap(13.0 if jbuf > 0 else 8.0); velocity.x = d.x * 13; velocity.z = d.z * 13; g.stop_zip(); g.sfx("jump")
	checks(dt)

func checks(dt: float) -> void:
	if st == "move" and cool <= 0 and not lock:
		for r in g.ropes:
			var o: Vector3 = global_position - r.p
			if absf(o.x) < 1.6 and absf(o.z) < 1.6 and o.y > -.3 and o.y < r.h - .7:
				var h := Vector2(o.x, o.z).length(); var w: Vector3 = Vector3(stick.x, 0, stick.y).rotated(Vector3.UP, g.cam_yaw) if g.bot_dir == Vector3.ZERO else g.bot_dir
				if h < r.r + 1.0 and (w.dot(-Vector3(o.x, 0, o.z).normalized()) > .3): rope = r; st = "climb"; gliding = false; chain = 0; used_glide = false; glide_t = glide_max(); g.sfx("grab"); return
		for w in g.wires:
			var a: Vector3 = w.p; var d: Vector3 = w.b - a; var h := global_position + Vector3.UP * 1.75; var t := clampf((h - a).dot(d) / d.length_squared(), 0, .93)
			if not is_on_floor() and h.distance_to(a + d * t) < 1.75: wire = w; wire_s = t * d.length(); wire_v = maxf(6, velocity.dot(d.normalized())); st = "wire"; gliding = false; used_glide = false; glide_t = glide_max(); g.sfx("grab"); g.start_zip(); return
	if is_on_floor() and st == "move":
		safe_t += dt; var c = get_last_slide_collision()
		if safe_t > .4 and c and c.get_collider() is StaticBody3D and not c.get_collider() is AnimatableBody3D: safe_t = 0; safe = global_position
	if global_position.y < -42 or global_position.length() > 420: g.lost()

func warp(p: Vector3) -> void:
	global_position = p; velocity = Vector3.ZERO; st = "move"; gliding = false; safe = p; reset_physics_interpolation(); g.snap_cam()

func animate(dt: float, t: float) -> void: # called every drawn frame
	var fl := was_floor; var name := "stand"; var lean := 0.0; var roll := 0.0
	var want_pitch := 0.0
	if st == "slam" or (not fl and fist_held and st == "move"): name = "fist"
	elif st == "climb" or st == "wire" or st == "mantle": name = "climb"
	elif gliding or drafted or swimming: name = "open"; want_pitch = 1.35
	elif not fl: name = "up"
	elif crouch: name = "low"
	if act_t < .28: name = "snap" if snapped else "flick"
	var tgt: Array = P[name]; var w := minf(1, dt * 18); var run := clampf(speed / 11, 0, 1); var ph := g.stride as float
	for i in 5:
		var v := Vector3(tgt[i][0], tgt[i][1], tgt[i][2])
		if name == "stand":
			var s := sin(ph + (PI if i == 2 else 0.0)); 
			if i == 1 or i == 2: v.x += s * 1.05 * run; v.z += maxf(0, cos(ph + (PI if i == 2 else 0.0))) * 1.2 * run
			elif i != 4: v.x += sin(ph + (0.0 if i == 0 else PI)) * .6 * run
			else: v.x += sin(t * 2) * .08
		if name == "low" and speed > .5: v.x += sin(ph * 1.3 + i) * .25
		if name == "open" and swimming: v.x += sin(t * 9 + i * .7) * .5
		if name == "open" and gliding: v.x += sin(t * 20 + i) * .05
		pose[i] = pose[i].lerp(v, w); var p: Vector3 = pose[i]
		if i == 4: fingers[i][0].rotation = Vector3(-.25, 0, .35 + p.x * .45); fingers[i][1].rotation = Vector3(-.15, 0, -.1 - p.z * .5)
		else: fingers[i][0].rotation = Vector3(-p.x, 0, p.y); fingers[i][1].rotation = Vector3(p.z, 0, 0)
	if spin != 0.0 and st != "slam": spin += dt * 9 * signf(spin); if absf(spin) > TAU: spin = 0.0
	lean = run * .22 if fl and not crouch else 0.0
	if crouch: lean = .5
	tilt.rotation.x = lerp_angle(tilt.rotation.x, lean - want_pitch, minf(1, dt * 12)); squash = lerpf(squash, 1.0, minf(1, dt * 11)); body.rotation = Vector3(0, atan2(facing.x, facing.z) + 0.0, 0)
	palm.rotation.x = spin * (1.0 if st != "slam" else 1.0); palm.position.y = -.85 + .90 + (absf(sin(ph)) * .12 * run if fl else sin(t * 2.2) * .015)
	if crouch: palm.position.y = -.25
	tilt.scale = Vector3(1 / sqrt(squash), squash, 1 / sqrt(squash)); palm.rotation.z = sin(ph) * .10 * run if fl else 0.0; cuff.rotation = Vector3(-velocity.y * .008 - run * .15, 0, sin(ph + .6) * .12 * run)
	var pos := get_global_transform_interpolated().origin; var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(pos + Vector3.UP * .6, pos + Vector3.DOWN * 60, 1, [get_rid()]))
	blob.visible = not r.is_empty()
	if blob.visible:
		var n: Vector3 = r.normal; var k := clampf(1.15 - pos.distance_to(r.position) * .02, .55, 1.15); var x := n.cross(Vector3.BACK if absf(n.z) < .9 else Vector3.UP).normalized()
		blob.global_transform = Transform3D(Basis(x, n, x.cross(n)).orthonormalized().scaled(Vector3.ONE * k), r.position + n * .06)

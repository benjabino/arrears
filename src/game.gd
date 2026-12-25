extends Node3D
const PM := preload("res://src/actor.gdshader"); const OL := preload("res://src/outline.gdshader")
var ents: Array; var city: Node3D; var pl: Glove; var cam: Camera3D; var hud; var mats := {}; var olm: ShaderMaterial
var save := {taken = {}, off = {}, coins = 0, got = {}, up = {}, open = {}, crack = {}, tray = "plaza", end = "", visits = {}, time = 0.0, music = true, sound = true, sens = 1.0, pin = "", stamps = 0, lots = {}, races = {}, lien = "", cuff = 0}
var ropes := []; var wires := []; var drafts := []; var wardens := []; var npcs := []; var doors := []; var cracks := []; var pigs := []; var items := []; var posters := []; var trays := []; var signs := []; var lots := []; var races := []; var run := {}; var ringn: MeshInstance3D; var unseen := 0.0; var movers := []; var eyes := []; var boats := []; var moon: Node3D; var spins := []
var coins := []; var coin_mm: MultiMesh; var coin_day := []
var cam_yaw := PI; var cam_pitch := -.28; var cam_d := 7.6; var cam_idle := 9.0; var cam_look := Vector3.ZERO; var stride := 0.0; var T := 0.0
var bot_dir := Vector3.ZERO; var sea: MeshInstance3D; var sea_y := -5.6; var sounds := {}; var pool := []; var pool_i := 0; var music: AudioStreamPlayer; var zip: AudioStreamPlayer
var mode := "title"; var cine := {}; var ending := []; var shake := 0.0; var gone_vis := {}; var day_now := 0.0; var dome: MeshInstance3D; var over := 0.0; var eye: PhysicsShapeQueryParameters3D; var res := 1.0; var slow := 0.0; var quick := 0.0; var testing := false; var ghost := false; var film := false; var redbod := []
const PATH := "user://arrears.json"

# ---------- small parts ----------
func mat(c: Color, kind := 0, c2 := Color.WHITE, ol := false) -> ShaderMaterial:
	var k := "%s%d%s%s" % [c.to_html(), kind, c2.to_html(), ol]
	if not mats.has(k):
		var m := ShaderMaterial.new(); m.shader = PM; m.set_shader_parameter("col", c); m.set_shader_parameter("col2", c2); m.set_shader_parameter("kind", kind)
		if ol: m.next_pass = olm
		mats[k] = m
	return mats[k]
func part(par: Node3D, mesh: Mesh, pos: Vector3, c: Color, ol := false, kind := 0, c2 := Color.WHITE) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = mesh; n.position = pos; n.material_override = mat(c, kind, c2, ol); n.cast_shadow = 0; par.add_child(n); return n
func caps(r: float, h: float) -> CapsuleMesh: var m := CapsuleMesh.new(); m.radius = r; m.height = maxf(h, r * 2.01); m.radial_segments = 12; m.rings = 4; return m
func sph(r: float, n := 14) -> SphereMesh: var m := SphereMesh.new(); m.radius = r; m.height = r * 2; m.radial_segments = n; m.rings = n / 2; return m
func cylm(r1: float, r0: float, h: float, n := 16) -> CylinderMesh: var m := CylinderMesh.new(); m.top_radius = r1; m.bottom_radius = r0; m.height = h; m.radial_segments = n; m.rings = 1; return m
func boxm(s: Vector3) -> BoxMesh: var m := BoxMesh.new(); m.size = s; return m
func rbox(s: Vector3, r: float) -> ArrayMesh:
	var b := BoxMesh.new(); b.size = s; b.subdivide_width = 5; b.subdivide_height = 5; b.subdivide_depth = 5
	var a := b.surface_get_arrays(0); var h := s * .5 - Vector3.ONE * r
	for i in a[0].size():
		var p: Vector3 = a[0][i]; var q := p.clamp(-h, h); var n := (p - q).normalized(); a[0][i] = q + n * r; a[1][i] = n
	a[Mesh.ARRAY_TANGENT] = null; a[Mesh.ARRAY_TEX_UV] = null
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
func built(f: Callable, solid := true, moving := false) -> Node3D: # one-off piece made with the city kit
	var k := Mortmain.new(); k.solid = solid; f.call(k); var b: Node3D = (AnimatableBody3D.new() if moving else StaticBody3D.new()) if solid else Node3D.new()
	if moving: b.sync_to_physics = false
	for l in k.layers: var n := MeshInstance3D.new(); n.mesh = Kit.mesh(k.layers[l], 4.0); n.material_override = load("res://city/world.tres"); n.cast_shadow = 0; b.add_child(n)
	if solid:
		for g in k.shapes: for s in k.shapes[g]: var c := CollisionShape3D.new(); c.shape = s[0]; c.transform = s[1]; b.add_child(c)
	add_child(b); return b
func puff(p: Vector3, n: int, c := Color(1, .93, .75), v := 4.0, s := .16) -> void:
	var e := CPUParticles3D.new(); e.one_shot = true; e.explosiveness = 1; e.amount = n; e.lifetime = .7; var m := boxm(Vector3.ONE * s); m.material = mat(c); e.mesh = m; e.direction = Vector3.UP; e.spread = 75; e.initial_velocity_min = v * .5; e.initial_velocity_max = v; e.gravity = Vector3(0, -14, 0); e.angular_velocity_max = 400
	var cv := Curve.new(); cv.add_point(Vector2(0, 1)); cv.add_point(Vector2(1, 0)); e.scale_amount_curve = cv; add_child(e); e.global_position = p; e.emitting = true; get_tree().create_timer(1.2).timeout.connect(e.queue_free)
func sfx(n: String, pitch := 1.0, vol := 0.0) -> void:
	if not save.sound or testing or mode == "title" and n != "stamp": return
	var a: AudioStreamPlayer = pool[pool_i]; pool_i = (pool_i + 1) % pool.size(); a.stream = sounds[n]; a.pitch_scale = pitch * randf_range(.96, 1.04); a.volume_db = vol; a.play()
func sfx_at(n: String, p: Vector3, pitch := 1.0) -> void:
	var d := p.distance_to(cam.global_position); if d < 60: sfx(n, pitch, -d * .45)
func start_zip() -> void: if save.sound and not testing: zip.play()
func stop_zip() -> void: zip.stop()

# ---------- facts ----------
func gone(id: String) -> bool: return save.taken.has(id) and not save.off.has(id)
func up(id: String) -> bool: return save.up.has(id)
func count() -> int: return save.taken.size()
func wet(p: Vector3) -> bool: return sea_y > -20 and p.y < sea_y - .2 and p.y > -23 and absf(p.x) < 46 and p.z > 68 and p.z < 112

func _ready() -> void:
	testing = OS.get_cmdline_user_args().has("bot")
	Engine.max_fps = 0; process_priority = 1
	if not testing: load_save()
	olm = ShaderMaterial.new(); olm.shader = OL
	for f in ["step", "jump", "flap", "grab", "wind", "slam", "snap", "flick", "hit", "coin", "boing", "splash", "blip", "key", "no", "yes", "door", "crack", "alert", "stamp", "deed", "zip"]: sounds[f] = load("res://sfx/%s.wav" % f)
	for i in 10: var a := AudioStreamPlayer.new(); add_child(a); pool.append(a)
	music = AudioStreamPlayer.new(); music.stream = load("res://sfx/lounge.ogg"); music.stream.loop = true; music.volume_db = -11; add_child(music)
	zip = AudioStreamPlayer.new(); var z: AudioStreamWAV = sounds.zip.duplicate(); z.loop_mode = AudioStreamWAV.LOOP_FORWARD; z.loop_end = int(z.get_length() * z.mix_rate); zip.stream = z; zip.volume_db = -8; add_child(zip)
	city = load("res://city/city.scn").instantiate(); add_child(city)
	var f := FileAccess.open("res://city/ents.bin", FileAccess.READ); ents = f.get_var(); f.close()
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.1, .02, .2); e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED; e.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED; we.environment = e; add_child(we)
	dome = MeshInstance3D.new(); dome.mesh = sph(640, 48); var sm := ShaderMaterial.new(); sm.shader = load("res://src/sky.gdshader"); sm.render_priority = -100; dome.material_override = sm; dome.cast_shadow = 0; dome.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; dome.extra_cull_margin = 9999; add_child(dome)
	cam = Camera3D.new(); cam.fov = 66; cam.far = 700; cam.near = .12; cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(cam)
	sea = MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(92, 44); pm.subdivide_width = 46; pm.subdivide_depth = 22; sea.mesh = pm; var wm := ShaderMaterial.new(); wm.shader = load("res://src/sea.gdshader"); sea.material_override = wm; sea.position = Vector3(0, sea_y, 90); add_child(sea)
	for i in ents.size(): spawn(i, ents[i])
	make_coins()
	pl = Glove.new(); pl.g = self; add_child(pl); pl.warp(tray_pos(save.tray))
	var l := CanvasLayer.new(); add_child(l); hud = load("res://src/hud.gd").new(); hud.g = self; l.add_child(hud)
	for id in Words.ORDER: apply(id, true)
	if save.end != "" : stamps(false)
	elif count() >= 7: stamps(true)
	if testing: mode = "play"
	else: if save.music: music.play()
	refresh_music()

func tray_pos(id: String) -> Vector3:
	for t in trays: if t.id == id: return t.p + Vector3.UP * .6
	return Vector3(0, 1, 19)

func spawn(i: int, e: Dictionary) -> void:
	var p: Vector3 = e.p
	match e.t:
		"rope": ropes.append(e)
		"wire":
			wires.append(e); var n := MeshInstance3D.new(); var l := p.distance_to(e.b); n.mesh = cylm(.07, .07, l, 6); n.material_override = mat(Color(1, .8, .2), 1, Color(.1, .5, .5)); add_child(n); n.look_at_from_position((p + e.b) * .5, e.b); n.rotate_object_local(Vector3.RIGHT, PI / 2)
			part(self, sph(.35), p, Color(1, .4, .1), true); part(self, sph(.35), e.b, Color(.1, .7, .6), true)
		"draft":
			drafts.append(e)
			var c := CPUParticles3D.new(); c.amount = 26; c.lifetime = 1.6; c.preprocess = 2; var m := boxm(Vector3(.06, 1.4, .06)); m.material = mat(Color(.75, 1, .9)); c.mesh = m; c.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; c.emission_box_extents = Vector3(e.r * .7, 1, e.r * .7); c.gravity = Vector3.ZERO; c.direction = Vector3.UP; c.spread = 0; c.initial_velocity_min = e.h / 1.7; c.initial_velocity_max = e.h / 1.5; add_child(c); c.position = p + Vector3.UP
		"sign":
			var l := Label3D.new(); l.text = e.text; l.font = load("res://font/courier-prime-latin-700-normal.woff2" if e.f else "res://font/diplomata-sc-latin-400-normal.woff2"); l.font_size = 72; l.pixel_size = .0125 * e.s; l.modulate = e.c; l.outline_modulate = Color(.05, .01, .15); l.outline_size = 22; l.double_sided = false; l.line_spacing = -14; add_child(l); l.position = p; l.rotation.y = e.yaw
			if p.y < .1 and p.z < 60: l.rotation.x = -PI / 2
			l.visibility_range_begin = 5.0; signs.append([l, e.text])
		"tray":
			trays.append({id = e.id, p = p}); var n := built(func(k): k.shape(tray_shape(), Transform3D(Basis(), Vector3(0, .48, 0))); k.solid = false; for s in 3: k.box(0, s * .42, 0, 2.6, .10, 2.0, [k.MINT, k.CREAM, k.GOLD][s], 11); if s: for c in 4: k.box(-1.2 if c % 2 else 1.2, 0, -.9 if c < 2 else .9, .1, .95, .1, k.NAVY))
			n.position = p + Vector3(-4, 0, -1.5) if e.id == "plaza" else p + (Vector3(-p.x, 0, -p.z).normalized() * -2.4 if p.length() > 1 else Vector3.ZERO)
		"door":
			if save.open.has(e.id): return
			var s: Vector3 = e.size; var n := built(func(k): k.box(0, 0, 0, s.x, s.y, s.z, k.GOLD, 9); k.solid = false; k.box(0, s.y * .42, 0, s.x * .3, .5, s.z + .2, k.WINE); k.box(s.x * .33, s.y * .45, 0, .3, .3, s.z + .5, k.CREAM, 2))
			n.position = p; n.rotation.y = e.yaw; doors.append({n = n, e = e, p = p})
		"crack":
			if save.crack.has(str(i)): return
			var s: Vector3 = e.size; var fc := func(k): k.cyl(0, -.25, 0, e.cyl, e.cyl, .5, 20, k.CREAM, 13, k.CREAM, 13, true)
			if not e.has("cyl"): fc = func(k): k.box(0, -s.y / 2, 0, s.x, s.y, s.z, k.CREAM, 13)
			var n := built(fc)
			n.position = p; n.set_meta("k", "crack"); n.set_meta("i", i); cracks.append(n)
		"item": make_item(e)
		"moon":
			moon = Node3D.new(); add_child(moon); moon.position = p; part(moon, sph(e.r, 40), Vector3.ZERO, Color(1, .93, .62), true, 5)
			for s in [-1, 1]: var ey := part(moon, sph(2.4, 20), Vector3(s * 4.2, 1.5, e.r * .86), Color(1, .97, .85), true, 3, Color(.9, .3, .5)); ey.scale = Vector3(1, .62, .6)
			part(moon, sph(1.6), Vector3(0, -1.6, e.r * .97), Color(1, .85, .5), true); var mo := part(moon, caps(.5, 6), Vector3(0, -5.6, e.r * .84), Color(.5, .1, .35), true); mo.rotation.z = PI / 2 + .12
			part(moon, cylm(.4, .4, 9), Vector3(3.6, -e.r - 1.5, 5), Color(1, .75, .1), true)
		"eye": var n := part(self, sph(e.r, 24), p, Color(1, .96, .84), true, 3, Color(.1, .75, .6)); eyes.append(n)
		"boat":
			var n := built(func(k): k.cyl(0, -.8, 0, 1.6, 2.6, 1.6, 12, e.c, 11, k.CREAM, 15, true); k.box(0, .8, 0, .25, 4, .25, k.WINE); k.solid = false; k.box(.9, 2.2, 0, 1.7, 2.2, .1, k.CREAM, 2), true, true)
			n.position = p; n.rotation.y = e.yaw; boats.append({n = n, p = p})
		"drawer":
			var s: Vector3 = e.size; var n := built(func(k): k.box(0, 0, 0, s.x, s.y, s.z, k.ORANGE, 15, k.CREAM, 11); k.solid = false; k.box(0, s.y * .4, s.z / 2 + .1, 1.4, .3, .25, k.GOLD), true, true)
			n.position = p; movers.append({t = "drawer", n = n, e = e})
		"lift": var s: Vector3 = e.size; var n := built(func(k): k.box(0, -s.y, 0, s.x, s.y, s.z, k.MINT, 6, k.GOLD, 11); k.solid = false; for c in 4: k.box((-.47 if c % 2 else .47) * s.x, 0, (-.47 if c < 2 else .47) * s.z, .12, .9, .12, k.NAVY), true, true); n.position = p; movers.append({t = "lift", n = n, e = e})
		"tram":
			var n := built(tram_mesh.bind(e.phase), true, true)
			var len := 0.0; var P: Array = e.path; for j in P.size(): len += P[j].distance_to(P[(j + 1) % P.size()])
			movers.append({t = "tram", n = n, e = e, len = len})
		"wheel":
			var hub := Node3D.new(); add_child(hub); hub.position = p; for j in e.n: var b := part(hub, boxm(Vector3(.5, e.r, .3)), Vector3.ZERO, Color(1, .55, .1), true); b.rotation.z = TAU * j / e.n; b.position = b.basis * Vector3(0, e.r / 2, 0)
			part(hub, sph(1.1), Vector3.ZERO, Color(.4, .2, .9), true); var w := cylm(.4, .4, 4); var ax := part(self, w, p + Vector3(0, 0, -2), Color(.2, .1, .4)); ax.rotation.x = PI / 2
			for j in e.n: var n := built(func(k): k.box(0, -.4, 0, 4, .4, 4, k.LIME if j % 2 else k.GOLD, 11, k.CREAM, 2), true, true); movers.append({t = "wheel", n = n, e = e, j = j, hub = hub})
		"pig": if not save.crack.has("p%d" % i): make_pig(i, p)
		"poster": make_poster(e)
		"lot": make_lot(e)
		"race": make_race(e)
		"warden": make_warden(e)
		"npc": make_npc(e)

func tray_shape() -> BoxShape3D: var b := BoxShape3D.new(); b.size = Vector3(2.6, .94, 2); return b
func tram_mesh(k, ph: float) -> void:
	k.box(0, -.5, 0, 3.6, .5, 8, k.PINK if ph in [0.0, .5] else k.MINT, 11, k.CREAM, 4)
	for c in 4: k.box(-1.65 if c % 2 else 1.65, 0, -3.8 if c < 2 else 3.8, .16, 3.4, .16, k.GOLD)
	k.box(0, 3.4, 0, 4.0, .35, 8.6, k.UV, 11, k.PINK, 7); k.solid = false; k.box(0, -1.0, 0, 2.6, .5, 6, k.NAVY)
	for s in [-1, 1]: k.ball(Vector3(s, .2, 4.3), Vector3(.45, .45, .3), k.CREAM, 14, 10)

# ---------- forty lots, four rush jobs ----------
func make_lot(e: Dictionary) -> void:
	if save.lots.has(str(e.i)): return
	var n := Node3D.new(); add_child(n); n.position = e.p; lot_shape(n, e.i); lots.append({n = n, i = e.i, p = e.p})
func lot_shape(n: Node3D, i: int) -> void:
	for s in Lots.L[i][2]:
		var c := Color(Lots.C[s[7]]); var at := Vector3(s[1], s[2], s[3])
		match s[0]:
			"s": part(n, sph(1.0), at, c, true, 6).scale = Vector3(s[4], s[5], s[6])
			"b": part(n, boxm(Vector3(s[4], s[5], s[6])), at, c, true, 6)
			"c": if s[6] > .01: part(n, cylm(s[4], s[5], s[6]), at, c, true, 6)
			"k": part(n, caps(s[4], s[5]), at, c, true, 6)
func take_lot(l: Dictionary) -> void:
	lots.erase(l); save.lots[str(l.i)] = 1; l.n.queue_free(); sfx("yes", 1.2); puff(l.p, 14, Color(1, .3, .6), 6, .18); save.coins += 3; hud.lot(l.i); store()
	if save.lots.size() in [10, 20, 30, 40]: hud.note("A new cuff. See LOTS in the docket.")
func make_race(e: Dictionary) -> void:
	var n := Node3D.new(); add_child(n); n.position = e.p; n.rotation.y = e.yaw; part(n, cylm(.12, .16, 2.6), Vector3(0, 1.3, 0), Color(.1, .06, .3), true); part(n, rbox(Vector3(1.8, 1.8, .3), .1), Vector3(0, 3.1, 0), Color(1, .95, .8), true, 4, Color(1, .3, .55)); part(n, caps(.07, .8), Vector3(0, 3.4, .2), Color(.1, .06, .3)); part(n, caps(.07, .6), Vector3(.2, 3.1, .2), Color(.1, .06, .3)).rotation.z = PI / 2
	var l := Label3D.new(); l.text = "RUSH JOB"; l.font = load("res://font/diplomata-sc-latin-400-normal.woff2"); l.font_size = 64; l.pixel_size = .006; l.outline_size = 20; l.outline_modulate = Color(.05, .01, .15); l.modulate = Color(1, .85, .3); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.position.y = 4.5; l.visibility_range_begin = 8.0; n.add_child(l); races.append(e)
func start_race(e: Dictionary) -> void:
	run = {e = e, i = 0, t = 0.0}; sfx("snap"); hud.note("%s  par %d, gold %.1f" % [e.n, e.par, e.gold])
	if not ringn: ringn = MeshInstance3D.new(); var m := TorusMesh.new(); m.inner_radius = 1.75; m.outer_radius = 2.15; m.rings = 28; m.ring_segments = 8; ringn.mesh = m; ringn.material_override = mat(Color(1, .8, .15), 2, Color(1, .3, .55), true); ringn.rotation.x = PI / 2; add_child(ringn)
func race_step(dt: float) -> void:
	if ringn: ringn.visible = not run.is_empty()
	if run.is_empty(): return
	run.t += dt; var q: Vector3 = run.e.pts[run.i]; ringn.position = q + Vector3.UP; ringn.rotation.y += dt * 2.5
	if (pl.global_position + Vector3.UP - ringn.position).length() < 3.0:
		run.i += 1; sfx("coin", .9 + run.i * .05); puff(ringn.position, 8, Color(1, .8, .15), 6)
		if run.i >= run.e.pts.size():
			var t: float = run.t; var id: String = run.e.id; var had: int = save.races.get(id + "_m", 0); var md: int = 2 if t <= run.e.gold else 1 if t <= run.e.par else 0; var pay: int = maxi(0, md - had) * 20
			save.races[id] = minf(t, save.races.get(id, 999.0)); save.races[id + "_m"] = maxi(had, md); save.coins += pay; sfx("deed" if md == 2 else "yes", 1.3); hud.stamp(["LATE", "ON TIME", "EARLY"][md], "%.1f seconds" % t + (",  %d coins" % pay if pay else "")); run = {}; store()
	elif run.t > run.e.par * 2.5: run = {}; hud.note("Rush job expired.")

# ---------- people ----------
func make_warden(e: Dictionary) -> void: # a rubber stamp with one eye
	var n := Node3D.new(); add_child(n); var b := Node3D.new(); n.add_child(b); var w := Color(.9, .05, .3); var y := Color(.035, .02, .06)
	part(b, rbox(Vector3(1.7, .55, 1.15), .12), Vector3(0, .5, 0), y, true, 0, y); part(b, rbox(Vector3(1.6, .24, 1.05), .05), Vector3(0, .16, 0), w, true, 0, y); part(b, cylm(.24, .5, .9), Vector3(0, 1.2, 0), y, true, 0, y); part(b, sph(.62), Vector3(0, 2.05, 0), y, true, 0, y)
	var ey := part(b, sph(.44), Vector3(0, 2.1, .34), Color(1, .96, .84), true, 3, Color(.95, .25, .45)); part(b, cylm(.46, .52, .22), Vector3(0, 2.62, -.03), Color(.12, .08, .35), true); part(b, boxm(Vector3(.9, .08, .5)), Vector3(0, 2.52, .38), Color(.12, .08, .35), true)
	for m2 in b.get_children(): m2.material_override = guard_mat(m2.material_override)
	var cone := MeshInstance3D.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 12: for v in [Vector2(0, 0), Vector2(1, k), Vector2(1, k + 1)]: var a: float = (v.y / 12 - .5) * deg_to_rad(76); st.set_uv(Vector2(v.x, v.y / 12)); st.add_vertex(Vector3(sin(a), 0, cos(a)) * v.x * 13)
	cone.mesh = st.commit(); var m := ShaderMaterial.new(); m.shader = cone_shader(); cone.material_override = m; cone.position.y = .22; n.add_child(cone)
	var bub := Label3D.new(); bub.billboard = BaseMaterial3D.BILLBOARD_ENABLED; bub.font = load("res://font/diplomata-sc-latin-400-normal.woff2"); bub.font_size = 96; bub.pixel_size = .012; bub.outline_size = 30; bub.outline_modulate = Color(.05, .01, .15); bub.position.y = 3.7; bub.text = ""; n.add_child(bub)
	var d := {n = n, b = b, ey = ey, cone = cone, cm = m, bub = bub, path = e.path, i = 0, dir = 1, p = e.path[0], home = e.path[0], st = "walk", t = randf() * 2, see = 0.0, yaw = 0.0, v = Vector3.ZERO, hop = randf(), night = wardens.size() % 2 == 1, look = Vector3.ZERO, loop = e.path.size() > 2 and e.path[0].distance_to(e.path[-1]) < 24 and absf(e.path[0].y - e.path[-1].y) < .5}
	n.position = d.p; wardens.append(d)
var gm := {}
func guard_mat(m: ShaderMaterial) -> ShaderMaterial: # black with a white edge: nothing else in the city looks like this
	if not gm.has(m):
		var d := m.duplicate(); var o := ShaderMaterial.new(); o.shader = OL; o.set_shader_parameter("col", Color(1, .95, .85, 1)); o.set_shader_parameter("w", .05); d.next_pass = o; gm[m] = d
	return gm[m]
var _cone: Shader
func cone_shader() -> Shader:
	if not _cone: _cone = Shader.new(); _cone.code = "shader_type spatial; render_mode unshaded,cull_disabled,shadows_disabled,depth_draw_never; uniform float see=0.; void fragment(){ float s=step(.5,fract(UV.x*13.-TIME*1.2)); ALBEDO=mix(vec3(1.,.75,.1),vec3(1.,.1,.35),step(UV.x,see)); ALPHA=(s*.32+.10+step(UV.x,see)*.3)*(1.-smoothstep(.75,1.,UV.x)); }"
	return _cone

func warden_step(w: Dictionary, dt: float) -> void:
	var off: bool = (gone("night") and w.night) or save.end == "done"; w.n.visible = not off and w.p.distance_to(cam.global_position) < 95
	if not w.n.visible: w.see = 0; return
	var near: bool = w.p.distance_to(pl.global_position) < 60
	if not near: return
	w.t -= dt; w.bub.text = ""
	var P := pl.global_position; var to: Vector3 = P - w.p; var flat := Vector3(to.x, 0, to.z); var blind := gone("names") or mode != "play" or pl.lock or ghost
	if w.st == "fly":
		w.v.y -= 30 * dt; w.p += w.v * dt; w.b.rotation.x += dt * 11; var gy := ground(w.p)
		if w.v.y < 0 and w.p.y <= gy: w.p.y = gy; w.st = "stun"; w.t = 6.0; sfx_at("step", w.p, .6); puff(w.p, 6)
		for x in wardens: if x != w and x.n.visible and x.st != "fly" and x.p.distance_to(w.p) < 2.0: launch(x, Vector3(w.v.x, 0, w.v.z).normalized(), .8); hud.note("Two for one.")
		for c in cracks.duplicate(): if c.position.distance_to(w.p) < 3.6: crack_open(c)
		for q in pigs.duplicate(): if q.p.distance_to(w.p) < 2.2: smash_pig(q)
		if w.p.y < -40: w.p = w.home; w.st = "stun"; w.t = 8
	elif w.st == "stun":
		w.b.rotation.x = lerp_angle(w.b.rotation.x, PI / 2, .2); w.b.position.y = .5; w.bub.text = "z z"; w.cone.visible = false
		if w.t <= 0: w.st = "back"; w.b.rotation.x = 0; w.b.position.y = 0; w.see = 0
	else:
		var fw := Vector3(sin(w.yaw), 0, cos(w.yaw)); var rng := 7.5 if pl.crouch else 13.0; var seen := false
		if not blind and flat.length() < rng and absf(to.y) < 3.2 and (fw.dot(flat.normalized()) > .78 or flat.length() < 1.8):
			var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(w.p + Vector3.UP * 2, P + Vector3.UP * .9, 1, [pl.get_rid()])); seen = r.is_empty()
		w.see = clampf(w.see + (dt * (1.0 if up("velvet") else 1.9) * (1.6 - flat.length() / rng) if seen else -dt * .7), 0, 1); w.cone.visible = not blind or w.st == "chase"; w.cm.set_shader_parameter("see", w.see)
		if w.see >= 1 and w.st != "chase" and not blind: w.st = "chase"; w.t = 3.0; sfx_at("alert", w.p)
		var goal: Vector3; var sp := 2.8
		match w.st:
			"walk": goal = w.path[w.i]; if w.t > 0: sp = 0
			"look": goal = w.look; sp = 5.0; w.bub.text = "?"; if w.t <= 0: w.st = "back"
			"back": goal = w.home; sp = 4.0
			"chase":
				goal = P; sp = 9.2; w.bub.text = "!"; if seen: w.t = 2.4
				if w.t <= 0 or blind or w.p.distance_to(w.home) > 34: w.st = "back"; w.see = 0
				if to.length() < 1.75 and not blind: caught(w); return
		var g2 := Vector3(goal.x - w.p.x, 0, goal.z - w.p.z)
		if g2.length() < .5:
			if w.st == "walk":
				if not w.loop: if w.i + w.dir < 0 or w.i + w.dir >= w.path.size(): w.dir = -w.dir; w.t = 1.6
				w.i = (w.i + w.dir + w.path.size()) % w.path.size(); if w.path.size() < 9 and w.t <= 0: w.t = .7
			elif w.st == "back": w.st = "walk"; w.i = 0; w.dir = 1
		elif sp > 0:
			var mv := g2.normalized() * sp * dt; var nx: Vector3 = w.p + mv; var gy := ground(nx)
			if absf(gy - w.p.y) < 1.3: w.p = Vector3(nx.x, lerpf(w.p.y, gy, .5), nx.z)
			elif w.st == "back": w.p = w.home
			w.yaw = lerp_angle(w.yaw, atan2(g2.x, g2.z), minf(1, dt * 7)); var h0: float = w.hop; w.hop = fmod(w.hop + dt * (1.5 + sp * .22), 1.0); if w.hop < h0 and flat.length() < 22: sfx_at("step", w.p, .55)
		w.b.position.y = absf(sin(w.hop * PI)) * (.35 if sp < 5 else .6) if sp > 0 else 0.0; var q := 1.0 - .16 * (1 - minf(1, w.b.position.y * 6)) * (1 if sp > 0 else 0); w.b.scale = Vector3(1 / sqrt(q), q, 1 / sqrt(q))
	w.n.position = w.n.position.lerp(w.p, .7); w.n.rotation.y = w.yaw
func ground(p: Vector3) -> float:
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.6, p + Vector3.DOWN * 40, 1, [pl.get_rid()])); return r.position.y if r else -60.0
func caught(w: Dictionary) -> void:
	var ks := ["glide", "leap", "flick"]; var lost_: String = ks[save.stamps % 3]; save.stamps += 1; save.lien = lost_; unseen = 0; run = {}; sfx("stamp"); shake = .6; pl.lock = true; hud.stamp("SEIZED", {glide = "They've taken your glide.", leap = "They've taken your long jump.", flick = "They've taken your flick."}[lost_] + " Pay 10 at an in-tray, or lie low."); w.st = "back"; w.see = 0
	for x in wardens: if x.st == "chase": x.st = "back"; x.see = 0
	await get_tree().create_timer(1.5).timeout; pl.warp(nearest_tray()); pl.lock = false; store()
func nearest_tray() -> Vector3:
	var b := Vector3(0, 1, 19); var d := 1e9; for t in trays: if t.p.distance_to(pl.global_position) < d: d = t.p.distance_to(pl.global_position); b = t.p + Vector3.UP * .6
	return b
func lost() -> void:
	sfx("wind", .6); var q := pl.safe; pl.warp(q + Vector3.UP * .5 if ground(q) > q.y - 3 else tray_pos(save.tray)); hud.note("Returned to sender.")

func make_poster(e: Dictionary) -> void:
	var n := Node3D.new(); add_child(n); n.position = e.p; n.rotation.y = e.yaw; part(n, boxm(Vector3(2.6, 3.6, .12)), Vector3(0, 0, 0), Color(1, .9, .6), true); part(n, boxm(Vector3(2.2, 2.5, .05)), Vector3(0, .35, .07), Color(.1, .62, .58), false, 4, Color(1, .8, .2))
	var f := Node3D.new(); n.add_child(f); part(f, sph(.8), Vector3(0, .25, .1), Color(1, .5, .5), true).scale = Vector3(1, 1.15, .35); var ey := []
	for s in [-1, 1]: ey.append(part(f, sph(.24), Vector3(s * .33, .42, .36), Color(1, .97, .85), true, 3, Color(.1, .4, .9)))
	part(f, sph(.16), Vector3(0, .12, .42), Color(1, .4, .5), true); var mo := part(f, caps(.09, .8), Vector3(0, -.14, .38), Color(.35, .1, .4), true); mo.rotation.z = PI / 2
	var l := Label3D.new(); l.text = "HE CARES"; l.font = load("res://font/diplomata-sc-latin-400-normal.woff2"); l.font_size = 64; l.pixel_size = .0036; l.modulate = Color(.4, .05, .3); l.position = Vector3(0, -1.35, .09); n.add_child(l); signs.append([l, "HE CARES"])
	if e.get("post", false): part(n, cylm(.1, .1, e.p.y + 1), Vector3(0, -e.p.y * .5 - .5, -.12), Color(.15, .1, .4))
	posters.append({n = n, f = f, ey = ey, see = 0.0, cool = 0.0})
func poster_step(p: Dictionary, dt: float) -> void:
	var v: Vector3 = pl.global_position + Vector3.UP - p.n.global_position; p.f.visible = not gone("face"); if gone("face") or v.length() > 40: return
	for e in p.ey: e.look_at(pl.global_position + Vector3.UP, Vector3.UP, true)
	p.cool -= dt; var seen: bool = v.length() < 11 and v.normalized().dot(p.n.global_basis.z) > .55 and not pl.crouch and not gone("names") and mode == "play"
	p.see = clampf(p.see + (dt * .9 if seen else -dt), 0, 1)
	if p.see >= 1 and p.cool <= 0:
		p.cool = 8; sfx_at("alert", p.n.global_position, .7); hud.note("The poster has seen you.")
		for w in wardens: if w.p.distance_to(pl.global_position) < 34 and w.st in ["walk", "back"] and absf(w.p.y - pl.global_position.y) < 6: w.st = "look"; w.look = pl.global_position; w.t = 6

func make_npc(e: Dictionary) -> void:
	var n := Node3D.new(); add_child(n); n.position = e.p; n.rotation.y = e.yaw; var b := Node3D.new(); n.add_child(b); var h: int = Words.WHO.keys().find(e.id); var C := [Color(1, .4, .68), Color(.42, .93, .7), Color(.45, .25, .95), Color(1, .72, .14), Color(.36, .76, 1), Color(1, .55, .1), Color(.05, .6, .58), Color(.78, .62, 1)]
	var c: Color = C[h % 8]; var c2: Color = C[(h * 3 + 2) % 8]; var big := .7 if e.id == "kid" else 1.0
	part(b, cylm(.26, .62, 1.5), Vector3(0, .85, 0), c, true, 2 if h % 3 == 0 else 1 if h % 3 == 1 else 0, c2); part(b, cylm(.34, .28, .18), Vector3(0, 1.62, 0), Color(1, .95, .8), true)
	for s in [-1, 1]: var a := part(b, caps(.11, .95), Vector3(s * .52, 1.12, .06), c, true); a.rotation.z = s * .42; part(b, sph(.14), Vector3(s * .70, .72, .08), Color(1, .95, .8), true); part(b, rbox(Vector3(.34, .2, .55), .08), Vector3(s * .24, .1, .1), Color(.12, .07, .3), true)
	var hd := Node3D.new(); hd.position.y = 2.1; b.add_child(hd); var eyes_y := .05; var ez := .46
	match h % 9: # everyone's head is something they still owe on
		0: for k in 3: part(hd, rbox(Vector3(1.3, .1, .95), .04), Vector3(0, -.3 + k * .32, 0), C[k], true)
		1: part(hd, sph(.5), Vector3.ZERO, Color(.98, .93, .8), true); part(hd, cylm(.1, .16, .5), Vector3(.58, .12, 0), Color(.98, .93, .8), true).rotation.z = -1.0; part(hd, cylm(.3, .34, .1), Vector3(0, .5, 0), c2, true); part(hd, sph(.1), Vector3(0, .62, 0), c2, true)
		2: part(hd, boxm(Vector3(.85, 1.35, .22)), Vector3(0, .2, 0), c2, true); part(hd, sph(.08), Vector3(.3, .1, .18), Color(1, .8, .1), true); ez = .18; eyes_y = .5
		3: part(hd, sph(.52), Vector3.ZERO, Color(.9, .95, 1), true); part(hd, cylm(.24, .28, .4), Vector3(0, -.45, 0), Color(1, .75, .1), true, 1, Color(.3, .2, .5)); part(hd, cylm(.75, .85, .12), Vector3(0, .45, 0), Color(.12, .07, .3), true)
		4: part(hd, cylm(.62, .62, .2, 24), Vector3.ZERO, Color(1, .55, .15), true, 0).rotation.x = PI / 2; ez = .16
		5: part(hd, rbox(Vector3(.95, .95, .95), .12), Vector3(0, .05, 0), Color(1, .95, .82), true); for k in [[-.3, .3], [.3, -.25], [-.3, -.25]]: part(hd, sph(.08), Vector3(k[0], k[1], .46), Color(.1, .05, .3)); ez = .47
		6: part(hd, cylm(.42, .55, .9), Vector3.ZERO, c2, true); part(hd, cylm(.58, .5, .12), Vector3(0, .48, 0), Color(.98, .93, .8), true); for k in 3: part(hd, caps(.05, .7), Vector3(-.2 + k * .2, .75, 0), C[(h + k) % 8], true).rotation.z = .3 - k * .3
		7: part(hd, sph(.6), Vector3(0, .1, 0), Color(.98, .93, .8), true).scale = Vector3(1, .85, .85); for s in [-1, 1]: part(hd, caps(.17, .6), Vector3(s * .25, -.35, 0), Color(.98, .93, .8), true)
		8: part(hd, cylm(.05, .7, 1.0), Vector3(0, .15, 0), Color(1, .75, .15), true, 1, c); eyes_y = -.12; ez = .5
	for s in [-1, 1]: part(hd, sph(.17), Vector3(s * .21, eyes_y, ez), Color(1, .97, .86), true, 3, c2)
	n.scale = Vector3.ONE * big
	var sb := StaticBody3D.new(); var cs := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = .5; s.height = 2.2; cs.shape = s; cs.position.y = 1.1; sb.add_child(cs); n.add_child(sb)
	npcs.append({n = n, b = b, hd = hd, id = e.id, yaw = e.yaw, ph = randf() * 9})

func make_pig(i: int, p: Vector3) -> void:
	var n := Node3D.new(); add_child(n); n.position = p; var c := Color(1, .45, .7); n.rotation.y = i * 1.7
	part(n, sph(.7), Vector3(0, .95, 0), c, true).scale = Vector3(.9, .85, 1.15); part(n, cylm(.24, .26, .25), Vector3(0, .95, .85), Color(1, .3, .55), true).rotation.x = PI / 2; part(n, boxm(Vector3(.1, .06, .45)), Vector3(0, 1.55, 0), Color(.15, .05, .3))
	for s in 4: part(n, cylm(.15, .13, .4), Vector3(-.35 if s % 2 else .35, .2, -.4 if s < 2 else .4), c, true)
	for s in [-1, 1]: part(n, sph(.13), Vector3(s * .28, 1.25, .62), Color(1, .97, .86), true, 3, Color(.1, .5, .5)); part(n, cylm(0, .16, .3), Vector3(s * .36, 1.62, .3), c, true)
	pigs.append({n = n, i = i, p = p})

func make_item(e: Dictionary) -> void:
	if save.taken.has(e.id): return
	var n := Node3D.new(); add_child(n); n.position = e.p; var o := Node3D.new(); n.add_child(o); var G := Color(1, .78, .15)
	match e.id:
		"moon": part(o, sph(.8, 24), Vector3.ZERO, Color(1, .95, .7), true, 5); part(o, sph(.2), Vector3(.3, .2, .7), Color(.9, .8, .5)); part(o, sph(.3), Vector3(-.4, -.3, .55), Color(.9, .8, .5))
		"sea": part(o, cylm(.75, .5, .6), Vector3(0, -.3, 0), Color(.12, .1, .35), true); part(o, cylm(.95, .95, .15), Vector3(0, .05, 0), Color(.2, .75, 1), true); for k in 5: part(o, sph(.13), Vector3(0, .25 + k * .22, 0), G, true)
		"doors": part(o, boxm(Vector3(1.1, 1.9, .16)), Vector3.ZERO, Color(.1, .7, .6), true); part(o, sph(.13), Vector3(.38, -.1, .14), G, true); part(o, boxm(Vector3(.7, .6, .1)), Vector3(0, .45, .06), Color(1, .5, .3), true)
		"red": part(o, sph(.85, 22), Vector3.ZERO, Color(1, .01, .04), true).scale = Vector3(1, .86, 1); part(o, cylm(0, .4, .25, 5), Vector3(0, .75, 0), Color(.4, .9, .2), true)
		"names": part(o, rbox(Vector3(1.9, 1.15, .14), .06), Vector3.ZERO, Color(1, .96, .85), true); part(o, boxm(Vector3(1.8, .3, .17)), Vector3(0, .38, 0), Color(.4, .2, .9)); part(o, boxm(Vector3(1.3, .08, .17)), Vector3(0, -.15, 0), Color(.1, .05, .3))
		"face": part(o, sph(.8, 20), Vector3.ZERO, Color(1, .5, .52), true).scale = Vector3(.85, 1.1, .45); for s in [-1, 1]: part(o, sph(.17), Vector3(s * .27, .22, .3), Color(1, .97, .86), true, 3, Color(.1, .7, .5)); part(o, sph(.17), Vector3(0, -.05, .4), Color(1, .35, .5), true); part(o, caps(.09, .75), Vector3(0, -.33, .33), Color(.35, .1, .4), true).rotation.z = PI / 2
		"night": part(o, sph(.85, 24), Vector3.ZERO, Color(.09, .04, .3), true); for k in 9: part(o, sph(.09, 8), Vector3(sin(k * 2.4) * .8, cos(k * 1.7) * .6, cos(k * 2.4) * .8).normalized() * .86, Color(1, .93, .5))
	var halo := part(n, cylm(1.9, 1.9, .03, 40), Vector3.ZERO, G, false, 4, Color(.95, .2, .5)); var hm := ShaderMaterial.new(); hm.shader = halo_shader(); halo.material_override = hm
	halo.mesh = QuadMesh.new(); halo.mesh.size = Vector2(5, 5)
	var beam := part(n, cylm(.25, .25, 60, 8), Vector3(0, 32, 0), G); var bm := ShaderMaterial.new(); bm.shader = beam_shader(); beam.material_override = bm
	items.append({n = n, o = o, halo = halo, beam = beam, id = e.id, p = e.p})
func halo_shader() -> Shader: var s := Shader.new(); s.code = "shader_type spatial; render_mode unshaded,cull_disabled,shadows_disabled,depth_draw_never; void vertex(){ MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]); } void fragment(){ vec2 p=(UV-.5)*2.; float r=length(p),a=atan(p.y,p.x); float g=0.; for(int i=0;i<3;i++){float q=float(i); g=max(g,1.-smoothstep(.03,.09,abs(r-(.62+.17*sin(a*(7.+q*2.)+TIME*(.7+q*.4)+q*2.)))));} ALBEDO=mix(vec3(1.,.75,.12),vec3(1.,.15,.45),step(.62,r)); ALPHA=g; }"; return s
func beam_shader() -> Shader: var s := Shader.new(); s.code = "shader_type spatial; render_mode unshaded,cull_disabled,shadows_disabled,depth_draw_never; void fragment(){ ALBEDO=vec3(1.,.8,.2); ALPHA=step(.5,fract(UV.y*18.+UV.x*2.-TIME*.8))*.75*smoothstep(0.,.3,UV.y); }"; return s

func make_coins() -> void:
	coin_mm = MultiMesh.new(); coin_mm.transform_format = MultiMesh.TRANSFORM_3D; var c := cylm(.42, .42, .12, 18); coin_mm.mesh = c
	for i in ents.size(): if ents[i].t == "coin": coins.append({p = ents[i].p, k = str(i), day = ents[i].get("day", false), on = not save.got.has(str(i))})
	coin_mm.instance_count = coins.size(); var n := MultiMeshInstance3D.new(); n.multimesh = coin_mm; n.cast_shadow = 0
	var m := ShaderMaterial.new(); var s := Shader.new(); s.code = "shader_type spatial; render_mode unshaded,shadows_disabled; varying vec3 o; varying vec3 n; void vertex(){ vec3 v=vec3(VERTEX.x,VERTEX.z,VERTEX.y); float a=TIME*2.6+MODEL_MATRIX[3].x*.4+MODEL_MATRIX[3].z*.4; mat2 r=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a))); o=v; v.xz=r*v.xz; vec3 q=vec3(NORMAL.x,NORMAL.z,NORMAL.y); q.xz=r*q.xz; n=q; NORMAL=q; v*=smoothstep(1.4,3.4,length((MODELVIEW_MATRIX*vec4(0.,0.,0.,1.)).xyz)); VERTEX=v+vec3(0.,sin(TIME*2.+MODEL_MATRIX[3].x)*.08,0.); } void fragment(){ float r=length(o.xy); vec3 c=mix(vec3(1.,.70,.04),vec3(1.,.93,.45),step(.5,fract(r*7.+.2*sin(atan(o.y,o.x)*8.)))); c=mix(c,vec3(.12,.02,.12),step(.36,r)); c=mix(c,vec3(1.,.55,.03),step(.405,r)); ALBEDO=c*(.55+.55*smoothstep(-.3,.7,n.x+n.y*.6)); }"
	s.code = s.code.replace("render_mode unshaded,", "render_mode unshaded,cull_disabled,"); m.shader = s; n.material_override = m; add_child(n); coin_vis()
func coin_vis() -> void:
	for i in coins.size(): var c = coins[i]; coin_mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * (1.25 if c.on and (not c.day or gone("night")) else .0001)), c.p))
func gain(n: int, p: Vector3) -> void: save.coins += n; sfx("coin", 1.0 + minf(.5, hud.combo * .04)); hud.coin(n); puff(p, 5, Color(1, .8, .15), 4, .12)

# ---------- things you can do ----------
func flick_target(p: Vector3, f: Vector3) -> bool:
	for w in wardens: if w.n.visible and w.st != "fly" and w.p.distance_to(p) < 3.6 and (w.p - p).normalized().dot(f) > .1: return true
	for q in pigs: if q.p.distance_to(p) < 3.0: return true
	return false
func flick(p: Vector3, f: Vector3, snap: bool) -> void:
	if snap:
		sfx("snap"); hud.ripple = 1.0; ring_fx(p + f * .7)
		for w in wardens: if w.n.visible and w.p.distance_to(p) < 24 and w.st in ["walk", "back", "look"]: w.st = "look"; w.look = p; w.t = 7
		return
	sfx("flick")
	for w in wardens: if w.n.visible and w.st != "fly" and w.p.distance_to(p) < 3.8 and (w.p - p).normalized().dot(f) > .1: launch(w, f, 1.0)
	for q in pigs.duplicate(): if q.p.distance_to(p) < 3.2: smash_pig(q)
func launch(w: Dictionary, f: Vector3, k: float) -> void: w.st = "fly"; w.v = f * 17 * k + Vector3.UP * 13 * k; w.cone.visible = false; w.see = 0; sfx("hit"); shake = .35; puff(w.p + Vector3.UP * 1.5, 10, Color(1, .4, .6), 7); hud.hit()
func smash_pig(q: Dictionary) -> void: pigs.erase(q); save.crack["p%d" % q.i] = 1; q.n.queue_free(); sfx("crack", 1.4); puff(q.p + Vector3.UP, 14, Color(1, .45, .7), 7, .25); gain(3, q.p + Vector3.UP); shake = .2
func ring_fx(p: Vector3, s := 9.0) -> void:
	var n := MeshInstance3D.new(); var m := TorusMesh.new(); m.inner_radius = .9; m.outer_radius = 1.0; m.rings = 32; m.ring_segments = 4; n.mesh = m; n.material_override = mat(Color(1, .9, .4)); add_child(n); n.position = p; var t := create_tween(); t.tween_property(n, "scale", Vector3(s, .2, s), .45).from(Vector3.ONE * .2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); t.tween_callback(n.queue_free)
func slam(p: Glove) -> void:
	shake = .5; sfx("slam"); var r := 9.0 if up("lead") else 4.6; ring_fx(p.global_position + Vector3.UP * .2, r); puff(p.global_position, 12, Color(1, .93, .75), 8, .2)
	for w in wardens: if w.n.visible and w.p.distance_to(p.global_position) < r: launch(w, (w.p - p.global_position).normalized() * Vector3(1, 0, 1), .8)
	for w in wardens: if w.n.visible and w.p.distance_to(p.global_position) < 26 and w.st in ["walk", "back"]: w.st = "look"; w.look = p.global_position; w.t = 6 # everybody hears a slam
	for q in pigs.duplicate(): if q.p.distance_to(p.global_position) < r * .7: smash_pig(q)
	for i in p.get_slide_collision_count():
		var c = p.get_slide_collision(i).get_collider()
		if c and is_instance_valid(c) and c.get_meta("k", "") == "crack" and not c.is_queued_for_deletion():
			crack_open(c)
func crack_open(c: Node3D) -> void:
	sfx("crack"); shake = .8; save.crack[str(c.get_meta("i"))] = 1; for k in 5: puff(c.position + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3)), 10, Color(1, .93, .75), 9, .5)
	cracks.erase(c); c.collision_layer = 0; c.queue_free(); hud.note("It gave way."); store()

func target() -> Dictionary: # what the action button would do
	var P := pl.global_position
	if pl.st != "move" or pl.lock: return {}
	for t in ending: if t.p.distance_to(P) < 4.6: return {k = "end", l = t.w, o = t}
	for n in npcs: if n.n.position.distance_to(P) < 3.4: return {k = "npc", l = "FIT" if n.id == "fitter" else "ASK", o = n}
	if save.lien != "": for t in trays: if t.p.distance_to(P) < 5.0: return {k = "pay", l = "PAY 10", o = t}
	for r in races: if run.is_empty() and r.p.distance_to(P) < 3.4: return {k = "race", l = "RUSH", o = r}
	for d in doors: if d.p.distance_to(P) < 4.4: return {k = "door", l = "KNOCK", o = d}
	return {}
func context() -> bool:
	var t := target(); if t.is_empty(): return false
	match t.k:
		"npc":
			var v: int = save.visits.get(t.o.id, 0); var l := Words.say(t.o.id, gone, count(), v)
			if t.o.id == "fitter": hud.shop(); return true
			save.visits[t.o.id] = v + 1; hud.talk(Words.who(t.o.id, gone), l)
			if v == 0 and t.o.id == "doorman" and not gone("doors"): hud.note("Noted: MINISTRY 4172")
			if v == 0 and t.o.id == "pensioner" and not gone("moon"): hud.note("Noted: BANK 1929")
		"door":
			if t.o.e.code == "": open_door(t.o)
			else: hud.keypad(t.o)
		"end": finale(t.o.w)
		"race": start_race(t.o)
		"pay":
			if save.coins < 10: sfx("no"); hud.note("You need 10 coins.")
			else: save.coins -= 10; save.lien = ""; sfx("yes"); hud.note("Paid. You may have it back."); store()
	return true
func open_door(d: Dictionary) -> void:
	doors.erase(d); save.open[d.e.id] = 1; sfx("door"); store(); var n: Node3D = d.n; for c in n.get_children(): if c is CollisionShape3D: c.disabled = true
	var t := create_tween(); t.tween_property(n, "position:y", n.position.y - d.e.size.y - .2, .9).set_trans(Tween.TRANS_CUBIC); t.tween_callback(n.queue_free)

func take(it: Dictionary) -> void:
	items.erase(it); pl.lock = true; mode = "deed"; save.taken[it.id] = 1; stop_zip(); sfx("deed"); shake = .5; ring_fx(it.p, 14); puff(it.p, 30, Color(1, .8, .15), 11, .25); if save.pin == it.id: save.pin = ""
	cine = {p = it.p, t = 0.0}; var t := create_tween(); t.tween_property(it.o, "scale", Vector3.ONE * 2.2, .5).set_trans(Tween.TRANS_BACK); t.tween_property(it.n, "scale", Vector3.ONE * .01, .35); t.tween_callback(it.n.queue_free)
	hud.deed(it.id); store()
	await get_tree().create_timer(1.1).timeout; apply(it.id, false)
func deed_done() -> void:
	mode = "play"; pl.lock = false; cine = {}; snap_cam()
	if count() == 3: hud.note("The city has noticed.")
	if count() >= 7 and save.end == "": stamps(true); hud.note("All seven. Go back to the plaza.")

# ---------- the city changes ----------
func layer(k: String, on: bool) -> void:
	for n in city.get_children(): if n.get_meta("k", "") == k:
		if n is MeshInstance3D: n.visible = on
		else: n.collision_layer = 1 if on else 0
func apply(id: String, quick: bool) -> void:
	var on := gone(id); if gone_vis.get(id, false) == on and not (quick and id == "night"): return
	gone_vis[id] = on; var d := .01 if quick else 2.4
	match id:
		"moon": var t := create_tween(); t.tween_property(moon, "scale", Vector3.ONE * (.001 if on else 1.0), d).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		"sea":
			var t := create_tween(); t.tween_method(func(y): sea_y = y; sea.position.y = y, sea_y, -24.6 if on else -5.6, d * 1.5).set_trans(Tween.TRANS_SINE); t.tween_callback(func(): sea.visible = not on); sea.visible = true
		"doors":
			glob("nodoor", 1.0 if on else 0.0, d)
			if on: for x in doors.duplicate(): x.n.collision_layer = 0; x.n.visible = false
			else: for x in doors: x.n.collision_layer = 1; x.n.visible = true
		"red": glob("nored", 1.0 if on else 0.0, d); layer("red", not on); layer("redbounce", not on); if on and not quick: for i in 30: puff(pl.global_position + Vector3(randf_range(-20, 20), randf_range(-3, 12), randf_range(-20, 20)), 3, Color(.6, .6, .6), 3)
		"names": for s in signs: s[0].text = "- - -" if on else s[1]
		"face": glob("noface", 1.0 if on else 0.0, d); layer("face", not on); for e in eyes: e.visible = not on
		"night": glob("day", 1.0 if on else 0.0, d); layer("day", on); coin_vis()
	refresh_music()
func glob(k: String, v: float, d: float) -> void:
	if d < .1: RenderingServer.global_shader_parameter_set(k, v); return
	create_tween().tween_method(func(x): RenderingServer.global_shader_parameter_set(k, x), 1.0 - v, v, d)
func refresh_music() -> void:
	if music: music.pitch_scale = (.92 if gone("moon") else 1.0) * (1.08 if gone("night") else 1.0)
func stamps(live: bool) -> void:
	for t in ending: t.n.queue_free()
	ending = []; if not live: return
	for i in 2:
		var w: String = ["FORECLOSE", "FORGIVE"][i]; var p := Vector3(-6.0 + i * 12, .25, 11); var c: Color = [Color(.95, .2, .45), Color(.1, .75, .55)][i]; var n := Node3D.new(); add_child(n); n.position = p
		part(n, rbox(Vector3(3.4, 1.4, 2.4), .2), Vector3(0, .7, 0), Color(.15, .08, .4), true); part(n, rbox(Vector3(2.2, .6, 1.4), .12), Vector3(0, 1.8, 0), c, true); part(n, cylm(.3, .6, 1.3), Vector3(0, 2.6, 0), c, true); part(n, sph(.8), Vector3(0, 3.7, 0), c, true, 4, Color(1, .9, .6))
		var l := Label3D.new(); l.text = w; l.font = load("res://font/diplomata-sc-latin-400-normal.woff2"); l.font_size = 96; l.pixel_size = .009; l.outline_size = 30; l.outline_modulate = Color(.05, .01, .15); l.modulate = Color(1, .93, .75); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.position.y = 5.6; n.add_child(l); ending.append({n = n, p = p, w = w})
func finale(w: String) -> void:
	pl.lock = true; mode = "end"; sfx("deed", .7); shake = 1.0; save.end = w; stamps(false); cine = {p = Vector3(0, 6, 0), t = 0.0, wide = true}
	if w == "FORECLOSE": create_tween().tween_method(func(x): RenderingServer.global_shader_parameter_set("paper", x), 0.0, 1.0, 7.0); for n in npcs: n.n.visible = false
	else: await get_tree().create_timer(1.0).timeout; for id in Words.ORDER: save.off[id] = 1; apply(id, false); await get_tree().create_timer(.55).timeout
	store(); await get_tree().create_timer(3.5 if w == "FORGIVE" else 6.5).timeout; hud.over = "end"; hud.t0 = T
func end_done() -> void:
	RenderingServer.global_shader_parameter_set("paper", 0.0); for n in npcs: n.n.visible = true
	mode = "play"; pl.lock = false; cine = {}; hud.over = ""; pl.warp(tray_pos("plaza")); hud.note("The docket now lets you give things back, or take them again."); store()
func toggle(id: String) -> void:
	if save.off.has(id): save.off.erase(id)
	else: save.off[id] = 1

# ---------- every frame ----------
func _physics_process(dt: float) -> void:
	if mode in ["play", "deed", "title", "end"]:
		save.time += dt if mode == "play" else 0.0
		for m in movers: move_it(m)
		for b in boats: var y := maxf(sea_y + .25 + sin(T * 1.2 + b.p.x) * .12, -23.0); b.n.position.y = y
	if mode == "play":
		for w in wardens: warden_step(w, dt)
		for p in posters: poster_step(p, dt)
		var P := pl.global_position + Vector3.UP * .8
		for i in coins.size():
			var c = coins[i]
			if c.on and absf(c.p.x - P.x) < 1.6 and absf(c.p.z - P.z) < 1.6 and absf(c.p.y - P.y) < 1.9 and (not c.day or gone("night")): c.on = false; save.got[c.k] = 1; coin_mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * .0001), c.p)); gain(1, c.p)
		race_step(dt)
		for l in lots: if l.p.distance_to(P) < 1.9: take_lot(l); break
		if save.lien != "":
			unseen += dt; for w in wardens: if w.st == "chase" or w.see > .05: unseen = 0
			if unseen > 60: save.lien = ""; sfx("yes"); hud.note("They've forgotten about it. So should you."); store()
		for it in items: if it.p.distance_to(P) < 2.8 and not pl.lock: take(it); break
		for t in trays: if save.tray != t.id and t.p.distance_to(pl.global_position) < 5: save.tray = t.id; sfx("blip"); hud.note("Forwarding address updated."); store()
func move_it(m: Dictionary) -> void:
	var e: Dictionary = m.e; var n: Node3D = m.n
	match m.t:
		"drawer": var k := smoothstep(.0, .22, fposmod(T / e.per + e.ph, 1.0)) - smoothstep(.62, .84, fposmod(T / e.per + e.ph, 1.0)); n.position = e.p + e.dir * k * e.amp
		"lift":
			var u := fposmod(T / e.per, 1.0)
			n.position = e.p.lerp(e.b, smoothstep(.08, .46, u) - smoothstep(.58, .96, u))
			var d: Vector3 = pl.global_position - n.position; if absf(d.x) < e.size.x * .5 + .4 and absf(d.z) < e.size.z * .5 + .4 and d.y < -.4 and d.y > -2.6 and u > .5: pl.warp(n.position + Vector3.UP * .2) # nobody gets squashed
		"wheel": var a: float = T / e.per * TAU + TAU * m.j / e.n; n.position = e.p + Vector3(-sin(a), cos(a), 0) * e.r + Vector3(0, .2, 1.8); if m.j == 0: m.hub.rotation.z = a
		"tram":
			var s: float = fposmod(T * 7.0 / m.len + e.phase, 1.0) * m.len; var P: Array = e.path
			for j in P.size():
				var a: Vector2 = P[j]; var b: Vector2 = P[(j + 1) % P.size()]; var l := a.distance_to(b)
				if s <= l: var q := a.lerp(b, s / l); n.position = Vector3(q.x, 12.6, q.y); var d := (b - a).normalized(); n.rotation.y = lerp_angle(n.rotation.y, atan2(d.x, d.y), .08); break
				s -= l
func snap_cam() -> void: cam_look = pl.global_position + Vector3.UP * 1.7
func _process(dt: float) -> void:
	dt = minf(dt, .05); T += dt
	var pp := pl.get_global_transform_interpolated().origin; RenderingServer.global_shader_parameter_set("glove", pp)
	var s0 := stride; if pl.was_floor and pl.st == "move": stride += pl.speed * dt * 1.35
	if mode == "play" and int(stride / PI) != int(s0 / PI) and pl.speed > 1.5: sfx("step", 1.15 if not pl.crouch else 1.4, -7.0 if not pl.crouch else -15.0)
	pl.animate(dt, T)
	for it in items: it.o.rotation.y += dt * 1.4; it.o.position.y = sin(T * 2) * .15; it.beam.visible = it.p.distance_to(pp) > 14 and save.pin == it.id
	for l in lots: l.n.visible = l.p.distance_to(pp) < 55; l.n.rotation.y = T * 1.3; l.n.position.y = l.p.y + sin(T * 2 + l.i) * .12
	for n in npcs:
		var d: Vector3 = pp - n.n.position; if d.length() > 60: n.n.visible = false; continue
		n.n.visible = not (mode == "end" and save.end == "FORECLOSE"); n.b.scale.y = 1 + sin(T * 2.2 + n.ph) * .025; n.hd.rotation.z = sin(T * 1.1 + n.ph) * .10
		n.n.rotation.y = lerp_angle(n.n.rotation.y, atan2(d.x, d.z) if d.length() < 7 else n.yaw, minf(1, dt * 5))
	for e in eyes: e.look_at(pp + Vector3.UP, Vector3.UP, true)
	camera(dt, pp); dome.position = cam.global_position; sharpness(dt)
func sharpness(dt: float) -> void: # keeps the frame rate by trading a little resolution, never detail
	if testing or film: return
	var h := float(DisplayServer.window_get_size().y); var top := minf(1.0, 1080.0 / maxf(h, 1)); var hz := maxf(60, minf(120, DisplayServer.screen_get_refresh_rate()))
	if res > top: res = top
	var f := Engine.get_frames_per_second()
	if T > 4 and f > 5 and f < hz * .9: slow += dt; quick = 0
	else: slow = 0; quick += dt
	if slow > 1.2 and res > top * .55: res *= .9; slow = 0
	if quick > 20 and res < top: res = minf(top, res * 1.05); quick = 14
	var v := get_viewport(); if absf(v.scaling_3d_scale - res) > .005: v.scaling_3d_scale = res
func camera(dt: float, pp: Vector3) -> void:
	shake = maxf(0, shake - dt * 1.8); var j := Vector3(sin(T * 71), sin(T * 83), sin(T * 97)) * shake * shake * .5
	if mode == "title":
		var a := T * .045 + .5; cam.look_at_from_position(Vector3(sin(a) * 74, 34 + sin(T * .1) * 6, cos(a) * 74), Vector3(0, 20, -8)); return
	if not cine.is_empty():
		cine.t += dt; var a: float = cam_yaw + cine.t * .35; var r: float = 7.0 + cine.t * .4
		if cine.has("wide"): cam.look_at_from_position(Vector3(sin(cine.t * .12) * (30 + cine.t * 4), 12 + cine.t * 2.4, cos(cine.t * .12) * (30 + cine.t * 4)), Vector3(0, 12, 0)); return
		var q: Vector3 = cine.p + Vector3(sin(a) * r, 1.5, cos(a) * r); cam.look_at_from_position(clip(cine.p, q) + j, cine.p - Vector3.UP * .5); return
	cam_idle += dt
	if cam_idle > .9 and pl.speed > 3 and pl.st == "move": cam_yaw -= pl.stick.x * dt * 1.5; if absf(pl.stick.x) < .5 and pl.was_floor: cam_pitch = lerpf(cam_pitch, -.28, dt * .5)
	if pl.st == "wire": cam_yaw = lerp_angle(cam_yaw, atan2(-pl.facing.x, -pl.facing.z), dt * 3)
	var want := pp + Vector3.UP * 1.7; var fy := minf(1, dt * (5.0 if pl.was_floor or pl.velocity.y < -6 or pl.st == "climb" else 2.6))
	cam_look = Vector3(lerpf(cam_look.x, want.x, minf(1, dt * 16)), lerpf(cam_look.y, want.y, fy), lerpf(cam_look.z, want.z, minf(1, dt * 16))); cam_look.y = clampf(cam_look.y, want.y - 2.2, want.y + 1.6)
	var fall := clampf((-pl.velocity.y - 14) * .02, 0, .4) if pl.st == "move" else 0.0; var pt := cam_pitch - fall; var d := Vector3(sin(cam_yaw) * cos(pt), -sin(pt), cos(cam_yaw) * cos(pt)); var full := 7.6 + pl.speed * .07
	var hit := clip(cam_look, cam_look + d * full); var l := cam_look.distance_to(hit)
	if l < 4.0: over = minf(1, over + dt * 4)
	elif l > 5.5: over = maxf(0, over - dt * 1.5)
	if over > .01: # squeezed: rise and look over the glove instead of into its back
		pt = lerpf(pt, minf(pt, -.85), over); d = Vector3(sin(cam_yaw) * cos(pt), -sin(pt), cos(cam_yaw) * cos(pt)); l = cam_look.distance_to(clip(cam_look, cam_look + d * full))
	cam_d = minf(l, lerpf(cam_d, l, minf(1, dt * 4)))
	cam.look_at_from_position(cam_look + d * cam_d + j, cam_look + Vector3.UP * .35); cam.fov = lerpf(cam.fov, 74.0 if pl.st == "wire" or pl.speed > 14 else 66.0, dt * 4)
	pl.tilt.visible = cam_d > 1.3
func clip(a: Vector3, b: Vector3) -> Vector3:
	var sp := get_world_3d().direct_space_state # a fat probe, so the lens never sits against a wall or behind a post
	if not eye: eye = PhysicsShapeQueryParameters3D.new(); var s := SphereShape3D.new(); s.radius = .55; eye.shape = s; eye.collision_mask = 1; eye.exclude = [pl.get_rid()]
	eye.transform = Transform3D(Basis(), a); eye.motion = b - a; var f := sp.cast_motion(eye); if f[0] > .12: return a.lerp(b, f[0])
	var r := sp.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1, [pl.get_rid()])); return b if r.is_empty() else r.position + (a - b).normalized() * .35

# ---------- memory ----------
func store() -> void:
	if testing or film: return
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(save))
func load_save() -> void:
	if not FileAccess.file_exists(PATH): return
	var d = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if d is Dictionary: for k in d: save[k] = d[k]
	save.coins = int(save.coins); save.cuff = int(save.cuff); for k in save.races: save.races[k] = int(save.races[k]) if k.ends_with("_m") else save.races[k]
	save.stamps = int(save.stamps); for k in save.visits: save.visits[k] = int(save.visits[k])
func wipe() -> void:
	save.lien = ""; save.cuff = 0
	for k in ["taken", "off", "got", "up", "open", "crack", "visits", "lots", "races"]: save[k] = {}
	save.coins = 0; save.tray = "plaza"; save.end = ""; save.time = 0.0; save.pin = ""; save.stamps = 0; store()
	for k in ["day", "noface", "nodoor", "nored", "paper"]: RenderingServer.global_shader_parameter_set(k, 0.0)
	get_tree().reload_current_scene()
func _notification(n: int) -> void: if n == NOTIFICATION_APPLICATION_PAUSED or n == NOTIFICATION_WM_CLOSE_REQUEST: store()

extends Node3D
# Pirate Skies, first flyable version. Player modes: aboard the ship, at a station, on foot, or on the line.
const HOOK_RANGE := 140.0; const EYE := 1.65; const GRAV := 18.0; const LOST := 1080.0
var ship := Ship.new(); var hud := Hud.new(); var cam := Camera3D.new(); var env := Environment.new(); var sky := ShaderMaterial.new(); var sun := DirectionalLight3D.new()
var islands: Array = []; var whale: AnimatableBody3D; var body := CharacterBody3D.new(); var rope := MeshInstance3D.new(); var fins: Array = []
var mode := "aboard"; var station := ""; var local := Vector3(0, 0, 3.5); var lift := 0.0; var yaw := 0.0; var pitch := -0.05
var hook := "idle"; var hook_pos := Vector3.ZERO; var hook_dir := Vector3.ZERO; var hook_gone := 0.0; var hook_on: Node3D; var hook_local := Vector3.ZERO; var line_len := 0.0
var grace := 0.0; var loot := 0; var steps := {}; var t := 0.0
const START := Vector3(0, 462, 0)

func _ready() -> void:
	_world(); add_child(ship); ship.position = START
	var cap := CollisionShape3D.new(); var sh := CapsuleShape3D.new(); sh.radius = 0.35; sh.height = 1.75; cap.shape = sh; cap.position.y = 0.9; body.add_child(cap); body.floor_max_angle = 0.95; add_child(body)
	cam.fov = 72; cam.near = 0.08; cam.far = 3500; add_child(cam); cam.current = true
	rope.mesh = CylinderMesh.new(); rope.mesh.top_radius = 0.05; rope.mesh.bottom_radius = 0.05; rope.mesh.height = 1.0; rope.mesh.radial_segments = 5
	var m := StandardMaterial3D.new(); m.albedo_color = Color("d8c08a"); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; rope.material_override = m; rope.visible = false; add_child(rope)
	var layer := CanvasLayer.new(); layer.add_child(hud); add_child(layer)

func _island(k: String, p: Vector3, r: float, s: int) -> void:
	var i := Island.new().setup(k, r, s); i.position = p; islands.append(i); add_child(i)
func _static(mesh: Mesh, p: Vector3, parent: Node3D = null) -> void:
	var b := StaticBody3D.new(); var mi := MeshInstance3D.new(); mi.mesh = mesh; b.add_child(mi); var c := CollisionShape3D.new(); var s := mesh.create_trimesh_shape(); s.backface_collision = true; c.shape = s; b.add_child(c); b.position = p; add_child(b)
func _world() -> void:
	sky.shader = preload("res://sky.gdshader"); var sk := Sky.new(); sk.sky_material = sky; sk.radiance_size = Sky.RADIANCE_SIZE_32
	env.background_mode = Environment.BG_SKY; env.sky = sk; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("a9c4dd"); env.ambient_light_energy = 0.75
	env.fog_enabled = true; env.fog_density = 0.0008; env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	sun.rotation = Vector3(-0.85, 0.7, 0); sun.light_color = Color("fff0d0"); sun.light_energy = 1.0; sun.shadow_enabled = true; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sun.directional_shadow_max_distance = 90; sun.shadow_bias = 0.5; sun.shadow_normal_bias = 3.0; add_child(sun)
	_island("cloud", Vector3(70, 452, -230), 52, 11); _island("cloud", Vector3(-300, 490, -430), 74, 12); _island("cloud", Vector3(330, 436, -560), 46, 13)
	_island("jungle", Vector3(-120, 300, -700), 84, 21); _island("jungle", Vector3(280, 262, -150), 62, 22); _island("jungle", Vector3(-390, 335, -40), 54, 23)
	_island("lava", Vector3(150, 62, -860), 60, 31)
	var lava := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(7000, 7000); lava.mesh = pl; var lm := ShaderMaterial.new(); lm.shader = preload("res://lava.gdshader"); lava.material_override = lm; add_child(lava)
	var rng := RandomNumberGenerator.new(); rng.seed = 5
	var st := Build.begin()
	for i in 34:
		var a := rng.randf() * TAU; var d := rng.randf_range(120, 1300)
		Build.tube(st, Build.at(cos(a) * d, -5, sin(a) * d - 350), rng.randf_range(14, 38), rng.randf_range(1, 4), rng.randf_range(50, 190), 7, Color("3b2f36").lightened(rng.randf() * 0.1))
	_static(Build.done(st), Vector3.ZERO)
	st = Build.begin()  # small floating rocks to hook onto between islands
	for p: Vector3 in [Vector3(-40, 480, -95), Vector3(45, 500, -150), Vector3(-120, 505, -210), Vector3(-190, 470, -300), Vector3(190, 470, -400), Vector3(250, 400, -470), Vector3(-90, 420, -480), Vector3(20, 370, -560), Vector3(180, 350, -230), Vector3(130, 400, -90), Vector3(-200, 430, -80), Vector3(-300, 400, -90), Vector3(60, 220, -760), Vector3(120, 150, -780)]:
		var r := rng.randf_range(5, 10); Build.blob(st, p, Vector3(r, r * 1.2, r), Color("9a917f"), 0.5, 8, int(p.x)); Build.blob(st, p + Vector3(0, r * 0.75, 0), Vector3(r * 0.85, r * 0.45, r * 0.85), Color("86bb58"), 0.3, 8, int(p.z))
	_static(Build.done(st), Vector3.ZERO)
	st = Build.begin()  # an old satellite at the edge of space
	Build.tube(st, Transform3D(Basis(Vector3(1, 0, 0), 1.2), Vector3.ZERO), 6, 5, 22, 10, Color("c9ccd2"))
	for s: float in [-1.0, 1.0]: Build.box(st, Transform3D(Basis(Vector3(0, 0, 1), 0.3), Vector3(s * 24, s * 7, 8)), Vector3(32, 0.5, 11), Color("2f5fa8"))
	Build.tube(st, Build.at(0, 5, 0), 0.5, 6, 5, 10, Color("e6d9b8")); _static(Build.done(st), Vector3(60, 835, -300))
	st = Build.begin()  # drifting clouds, kept as one mesh
	for i in 46:
		var p := Vector3(rng.randf_range(-1100, 1100), rng.randf_range(180, 700), rng.randf_range(-1500, 700))
		if p.distance_to(START) < 160: continue
		for k in 4: var r := rng.randf_range(10, 26); Build.blob(st, p + Vector3(k * 19 - 28, rng.randf_range(-4, 5), rng.randf_range(-9, 9)), Vector3(r * 1.3, r * 0.6, r), Color("ffffff"), 0.1, 9, i + k)
	var cl := MeshInstance3D.new(); cl.mesh = Build.done(st); cl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(cl)
	_whale()
func _whale() -> void:
	whale = AnimatableBody3D.new(); whale.sync_to_physics = false; var st := Build.begin(); var blue := Color("5b86a8"); var pale := Color("dfe8e6")
	for i in 14:
		for j in 12:
			var f := func(ii: int, jj: int) -> Vector3:
				var v := ii / 14.0; var u := TAU * (jj % 12) / 12.0; var r := 7.5 * pow(sin(PI * pow(v, 0.62)), 0.8) + 0.3
				return Vector3(cos(u) * r, sin(u) * r * 0.85 + v * v * 3.0, v * 46 - 18)
			var p: Vector3 = f.call(i, j); Build.quad(st, p, f.call(i, j + 1), f.call(i + 1, j + 1), f.call(i + 1, j), pale if sin(TAU * (j + 0.5) / 12.0) < -0.3 else blue)
	for s: float in [-1.0, 1.0]: Build.blob(st, Vector3(s * 5.6, 0.8, -12), Vector3.ONE * 0.6, Color("182530"))
	var mesh := Build.done(st); var mi := MeshInstance3D.new(); mi.mesh = mesh; whale.add_child(mi); var c := CollisionShape3D.new(); c.shape = mesh.create_trimesh_shape(); c.shape.backface_collision = true; whale.add_child(c)
	for s: float in [-1.0, 1.0, 0.0]:
		st = Build.begin()
		if s != 0.0: Build.quad(st, Vector3(0, 0, -3), Vector3(s * 14, -1, 4), Vector3(s * 13, -1, 7), Vector3(0, 0, 4), blue.darkened(0.1))
		else: for q: float in [-1.0, 1.0]: Build.quad(st, Vector3(0, 0, 0), Vector3(q * 9, 0, 6), Vector3(q * 7, 0, 9), Vector3(0, 0, 4), blue.darkened(0.1))
		var n := MeshInstance3D.new(); n.mesh = Build.done(st); n.position = Vector3(s * 5.5, -2, -4) if s != 0.0 else Vector3(0, 3, 27); whale.add_child(n); fins.append(n)
	add_child(whale)

func world_yaw() -> float: return yaw + (ship.yaw if mode in ["aboard", "station"] else 0.0)
func look_basis() -> Basis: return Basis(Vector3.UP, world_yaw()) * Basis(Vector3.RIGHT, pitch)
func axis() -> Vector2:
	var v := hud.stick
	v.x += float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)); v.y += float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	return v.limit_length(1.0)
func _unhandled_key_input(e: InputEvent) -> void:
	var map := {KEY_E: "use", KEY_SPACE: "jump", KEY_F: "fire", KEY_R: "ride", KEY_Q: "reel", KEY_G: "flare", KEY_C: "cut", KEY_X: "coal", KEY_SHIFT: "boost", KEY_V: "centre"}
	if e is InputEventKey and not e.echo and map.has(e.physical_keycode):
		if e.pressed: hud.tapped[map[e.physical_keycode]] = true; hud.held[map[e.physical_keycode]] = true
		else: hud.held.erase(map[e.physical_keycode])

func near_station() -> String:
	var best := ""; var bd := 1.9
	for k in Ship.STATIONS:
		var d := local.distance_to(Ship.STATIONS[k][1])
		if d < bd: bd = d; best = k
	return best
func on_deck(l: Vector3) -> bool: return l.z > -8.6 and l.z < 8.7 and absf(l.x) < Ship.half_width(l.z)
func leave_ship(v: Vector3) -> void:
	body.global_position = ship.to_global(local + Vector3(0, lift, 0)); body.velocity = v; yaw += ship.yaw; mode = "foot"; station = ""; lift = 0
func board(l: Vector3) -> void:
	local = Vector3(l.x, 0, l.z); if mode == "foot" or mode == "ride": yaw -= ship.yaw
	mode = "aboard"; lift = 0; body.velocity = Vector3.ZERO; body.position = Vector3(0, -500, 0)

func _physics_process(dt: float) -> void:
	t += dt; dt = minf(dt, 0.05); grace -= dt
	yaw = wrapf(yaw - hud.look.x * 0.0048, -PI, PI); pitch = clampf(pitch - hud.look.y * 0.0048, -1.45, 1.45); hud.look = Vector2.ZERO
	var a := t * 0.03; whale.position = Vector3(cos(a) * 250, 430 + sin(t * 0.11) * 25, sin(a) * 250 - 330); whale.rotation.y = -a - PI
	for i in 2: fins[i].rotation.z = sin(t * 1.3) * 0.35 * (1 if i else -1)
	fins[2].rotation.x = sin(t * 1.3) * 0.3
	ship.boosting = mode == "station" and station == "boiler" and hud.held.has("boost")
	_hook(dt); ship.anchor = hook_pos if hook == "ship" else null; ship.fly(dt, islands)
	if ship.bump >= 1.0: hud.say("Scraped the rocks", 2)
	if ship.position.y > LOST: _reset("Your ship drifted off into space. A new one is waiting.")
	match mode:
		"aboard": _aboard(dt)
		"station": _station(dt)
		"foot": _foot(dt)
		"ride": _ride(dt)
	hud.tapped.clear(); _camera(); _hud()
func _reset(msg: String) -> void:
	ship.position = START; ship.yaw = 0; ship.speed = 0; ship.vel = Vector3.ZERO; ship.sail = 0; ship.wheel = 0; ship.planes = 0; ship.power = true; ship.heat = 0; ship.fuel = 1
	hook = "idle"; board(Vector3(0, 0, 3.5)); yaw = 0; station = ""; hud.say(msg, 6)

func _aboard(dt: float) -> void:
	var v := axis(); var m := Basis(Vector3.UP, yaw) * Vector3(v.x, 0, v.y) * 4.2 * dt
	if hud.take("jump") and lift <= 0.0: body.velocity.y = 6.5
	if lift > 0.0 or body.velocity.y > 0.0: body.velocity.y -= GRAV * dt; lift = maxf(0.0, lift + body.velocity.y * dt)
	if lift <= 0.0: body.velocity.y = 0
	var n := local + m
	if lift > 0.75 and not on_deck(n): local = n; var up := body.velocity.y; leave_ship(ship.vel + look_basis() * Vector3(v.x, 0, v.y) * 4.2 + Vector3(0, up, 0)); return
	n.z = clampf(n.z, -8.2, 8.3); var w := maxf(0.2, Ship.half_width(n.z) - 0.45); n.x = clampf(n.x, -w, w)
	for k in Ship.STATIONS:  # stations are solid
		var o: Vector3 = Ship.STATIONS[k][0]; var d := Vector2(n.x - o.x, n.z - o.z)
		if d.length() < 0.8: d = (d.normalized() if d.length() > 0.01 else Vector2(0, 1)) * 0.8; n.x = o.x + d.x; n.z = o.z + d.y
	local = n
	if hud.take("use"):
		var s := near_station()
		if s != "": station = s; mode = "station"; local = Ship.STATIONS[s][1]; yaw = 0.0 if s != "boiler" else -0.5; pitch = -0.08
func _station(dt: float) -> void:
	var v := axis()
	match station:
		"wheel":
			ship.wheel = clampf(ship.wheel + v.x * dt * 0.9, -1, 1); if absf(v.x) > 0.3: steps["wheel"] = 1
			if hud.take("centre"): ship.wheel = 0
		"height":
			ship.planes = clampf(ship.planes - v.y * dt * 1.1, -1, 1); if absf(v.y) > 0.3: steps["height"] = 1
			if hud.take("centre"): ship.planes = 0
		"sails": ship.sail = clampf(ship.sail - v.y * dt * 0.45, 0, 1); if ship.sail > 0.4: steps["sails"] = 1
		"boiler":
			if hud.take("coal"): ship.fuel = minf(1, ship.fuel + 0.15)
			if hud.take("cut"): ship.power = not ship.power or ship.heat > 0.95
		"hook": _hook_buttons(dt)
	if mode == "station" and hud.take("use"): mode = "aboard"; station = ""
func aim_hit() -> Dictionary:
	var o := cam.global_position; var q := PhysicsRayQueryParameters3D.create(o, o - cam.global_basis.z * HOOK_RANGE); q.exclude = [body.get_rid()]; return get_world_3d().direct_space_state.intersect_ray(q)
func _hook_buttons(dt: float) -> void:
	if hud.take("fire"):
		if hook == "idle":
			hook = "out"; hook_pos = ship.bow(); hook_gone = 0; var h := aim_hit(); hook_dir = ((h.position if h else cam.global_position - cam.global_basis.z * HOOK_RANGE) - hook_pos).normalized()
		else: hook = "idle"
	if hook == "ship":
		if hud.held.has("reel"): ship.rope = maxf(22, ship.rope - 7 * dt)
		if hud.take("ride"):
			leave_ship(ship.vel); body.global_position = ship.to_global(Vector3(0, 1, -10.5)); grace = 1.5; hook = "me"; mode = "ride"; line_len = body.global_position.distance_to(hook_pos); steps["ride"] = 1
func _hook(dt: float) -> void:
	if hook == "out":
		var to := hook_pos + hook_dir * 110 * dt; var q := PhysicsRayQueryParameters3D.create(hook_pos, to); q.exclude = [body.get_rid()]; var h := get_world_3d().direct_space_state.intersect_ray(q)
		if h: hook = "ship"; hook_on = h.collider; hook_local = hook_on.to_local(h.position); hook_pos = h.position; ship.rope = ship.position.distance_to(hook_pos) + 1; steps["hook"] = 1
		else:
			hook_pos = to; hook_gone += 110 * dt
			if hook_gone > HOOK_RANGE: hook = "idle"; hud.say("Out of range", 1.5)
	elif hook in ["ship", "me"]: hook_pos = hook_on.to_global(hook_local)
func _gravity() -> float: return -GRAV if body.global_position.y < Ship.SPACE else 3.0   # pulls outward in space
func _foot(dt: float) -> void:
	var v := axis(); var d := Basis(Vector3.UP, yaw) * Vector3(v.x, 0, v.y) * 6.5; var fl := body.is_on_floor()
	var k := 30.0 if fl else 6.0; body.velocity.x = move_toward(body.velocity.x, d.x, k * dt); body.velocity.z = move_toward(body.velocity.z, d.z, k * dt)
	body.velocity.y = maxf(-45, body.velocity.y + _gravity() * dt)
	if hud.take("jump") and fl: body.velocity.y = 8.5
	body.move_and_slide(); _after_move()
	if hud.take("flare") and mode == "foot": board(Vector3(0, 0, 3.5)); yaw = 0; hud.say("Back aboard", 2)
func _ride(dt: float) -> void:
	var v := axis(); body.velocity += look_basis() * Vector3(v.x, 0, v.y) * 7.0 * dt; body.velocity.y += _gravity() * dt
	if hud.held.has("reel"): line_len = maxf(3, line_len - 14 * dt)
	var o := body.global_position - hook_pos; var n := o.normalized()
	if o.length() > line_len:
		body.velocity -= n * maxf(0, body.velocity.dot(n)); body.velocity -= n * minf(20, (o.length() - line_len) * 6)
	body.move_and_slide()
	if hud.take("jump"): hook = "idle"; mode = "foot"; body.velocity += Vector3(0, 4, 0)
	_after_move()
func _after_move() -> void:
	var p := body.global_position; var l := ship.to_local(p)
	if grace <= 0.0 and on_deck(l) and l.y > -0.6 and l.y < 0.5 and body.velocity.y - ship.vel.y <= 0.5:
		if hook == "me": hook = "idle"
		board(l); return
	if p.y < 2.5: hook = "idle"; board(Vector3(0, 0, 3.5)); yaw = 0; hud.say("The lava got you. Back on your ship.", 4); return
	if p.y > LOST: hook = "idle"; board(Vector3(0, 0, 3.5)); yaw = 0; hud.say("You drifted off into space. Back on your ship.", 4); return
	for i: Island in islands:
		if i.chest and i.chest.global_position.distance_to(p) < 2.6: i.chest.queue_free(); i.chest = null; loot += 1; hud.say("Treasure %d of %d" % [loot, islands.size()], 3)

func _camera() -> void:
	var p := ship.to_global(local + Vector3(0, lift + EYE, 0)) if mode in ["aboard", "station"] else body.global_position + Vector3(0, EYE, 0)
	var vp := get_viewport().get_visible_rect().size; cam.keep_aspect = Camera3D.KEEP_WIDTH if vp.y > vp.x else Camera3D.KEEP_HEIGHT; cam.fov = 58.0 if vp.y > vp.x else 70.0
	cam.global_transform = Transform3D(look_basis(), p)
	var h := p.y; var alt := clampf(h / 440.0 * 0.5 if h < 440 else 0.5 + (h - 440) / 800.0, 0, 1); sky.set_shader_parameter("alt", alt)
	var low := smoothstep(0.35, 0.05, alt); env.fog_light_color = Color("cfe6ea").lerp(Color("d9835c"), low).lerp(Color("20304f"), smoothstep(0.75, 1.0, alt)); env.fog_density = 0.0007 + low * 0.0014
	env.ambient_light_color = Color("a9c4dd").lerp(Color("e08a68"), low)
	if mode == "station" and station == "hook": ship.gun.rotation = Vector3(pitch, yaw, 0)
	rope.visible = hook != "idle"
	if rope.visible:
		var a := ship.bow() if hook != "me" else body.global_position + Vector3(0, 1.1, 0); var d := hook_pos - a; var ln := d.length()
		if ln > 0.1: rope.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, d / ln)) * Basis.from_scale(Vector3(1, ln, 1)), (a + hook_pos) * 0.5)
func _place(h: float) -> String: return "Surface" if h < 170 else "Troposphere" if h < 390 else "Mesosphere" if h < Ship.SPACE else "Edge of space"
func _hud() -> void:
	var b := []; hud.gauges = []; hud.aim = false; hud.hint = ""
	match mode:
		"aboard":
			b.append(["jump", "Jump"]); var s := near_station(); if s != "": b.append(["use", "Use " + Ship.STATIONS[s][2].to_lower()])
		"station":
			b.append(["use", "Leave"])
			match station:
				"wheel": b.append(["centre", "Centre"]); hud.gauges = [["Wheel", ship.wheel, true]]
				"height": b.append(["centre", "Level"]); hud.gauges = [["Rudder", ship.planes, true]]
				"sails": hud.gauges = [["Sails", ship.sail, false]]
				"boiler": b.append_array([["boost", "Boost up"], ["coal", "Add coal"], ["cut", "Cut power" if ship.power else "Power on"]]); hud.gauges = [["Fuel", ship.fuel, false]]
				"hook":
					hud.aim = hook == "idle"; hud.aim_ok = hud.aim and not aim_hit().is_empty(); b.append(["fire", "Fire" if hook == "idle" else "Let go"])
					if hook == "ship": b.append_array([["reel", "Reel in"], ["ride", "Ride line"]])
		"foot": b.append_array([["jump", "Jump"], ["flare", "Flare home"]])
		"ride": b.append_array([["jump", "Let go"], ["reel", "Reel in"]])
	if ship.heat > 0.02: hud.gauges.append(["Heat", ship.heat, false, Color("ff6b3d")])
	hud.buttons = b
	var h := cam.global_position.y; hud.line = "%s  %d m   Speed %d" % [_place(h), h, roundi(ship.vel.length())]
	hud.wind_a = atan2(ship.wind.x, -ship.wind.y) + world_yaw()
	if ship.position.y > Ship.SPACE: hud.hint = "Space is pulling you out. Push the height rudder down."
	elif not steps.has("sails"): hud.hint = "Push the stick up to lower the sails" if station == "sails" else "Walk forward to the sail winch on the left"
	elif not steps.has("wheel"): hud.hint = "Push the stick left or right. The wheel stays where you leave it." if station == "wheel" else "You're moving. Steer from the wheel at the back."
	elif not steps.has("height"): hud.hint = "Stick up to climb, down to sink" if station == "height" else "The height lever is just right of the wheel"
	elif not steps.has("hook"): hud.hint = "Aim at an island or floating rock. The ring turns green in range." if station == "hook" else "Try the hook at the front of the ship"

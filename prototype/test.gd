extends SceneTree
# Headless checks of the rules. Run: godot --headless --path . --script res://test.gd
var m; var fails := 0
func ok(c: bool, n: String) -> void:
	print(("ok   " if c else "FAIL ") + n); if not c: fails += 1
func run(secs: float) -> void:
	for i in int(secs * 60): m._physics_process(1.0 / 60); await physics_frame if i % 120 == 0 else null
func _initialize() -> void:
	m = load("res://main.tscn").instantiate(); root.add_child(m); await physics_frame; await physics_frame
	m.set_physics_process(false); var s = m.ship; var y0: float = s.position.y
	await run(2); ok(absf(s.position.y - y0) < 0.1, "a stopped ship holds its height")
	s.planes = 1.0; await run(3); ok(s.position.y - y0 < 0.1, "height rudders do nothing without speed")
	s.sail = 1.0; await run(15); ok(s.speed > 9 and s.position.y > y0 + 15, "sailing climbs: speed %.1f, gained %.0f m" % [s.speed, s.position.y - y0])
	s.planes = 0; var yw: float = s.yaw; s.wheel = 1; await run(4); ok(s.yaw < yw - 0.3, "wheel right turns right"); s.wheel = 0
	m._reset(""); m.mode = "station"; m.station = "boiler"; m.hud.held["boost"] = true; await run(4); ok(s.position.y > 475 and s.fuel < 0.95, "boost climbs while stopped, burns fuel"); m.hud.held.clear()
	m.hud.tapped["coal"] = true; var f0: float = s.fuel; await run(0.1); ok(s.fuel > f0, "coal refills")
	m.hud.tapped["cut"] = true; var h0: float = s.position.y; await run(5); ok(h0 - s.position.y > 80 and s.heat > 0.4, "cutting power drops %.0f m, heat %.2f" % [h0 - s.position.y, s.heat])
	await run(8); ok(s.power, "power returns at full heat"); ok(h0 - s.position.y < 330, "full-heat drop was %.0f m" % (h0 - s.position.y))
	m._reset(""); s.wind = Vector2(0, -1); s.yaw = 0; var a: float = s.wind_factor(); s.yaw = PI; ok(a > s.wind_factor() + 0.3, "tailwind %.2f beats headwind %.2f" % [a, s.wind_factor()])
	# Hook the ship to a point ahead and to the side; it must curve and stay on the rope.
	m._reset(""); s.sail = 1; s.speed = 14; m.hook = "ship"; m.hook_on = m; m.hook_local = Vector3(60, 462, 0); s.rope = 60; yw = s.yaw; await run(6)
	ok(s.position.distance_to(Vector3(60, 462, 0)) < 61.5 and absf(angle_difference(yw, s.yaw)) > 0.6, "ship whips round the hook, turned %.2f rad" % angle_difference(yw, s.yaw))
	# Real shot at the nearest floating rock
	m._reset(""); await run(0.1); m.mode = "station"; m.station = "hook"; m.local = Ship.STATIONS["hook"][1]; var to: Vector3 = (Vector3(-40, 480, -95) - (s.to_global(m.local) + Vector3(0, 1.65, 0))); m.yaw = atan2(-to.x, -to.z); m.pitch = asin(to.normalized().y); m._camera(); await physics_frame
	m.hud.tapped["fire"] = true; await run(2); ok(m.hook == "ship", "hook lands on a floating rock (%s)" % m.hook)
	m.hud.tapped["ride"] = true; await run(0.1); ok(m.mode == "ride", "player takes the line"); await run(6); ok(m.mode != "ride" or m.body.global_position.distance_to(m.hook_pos) < m.line_len + 4, "line holds the player")
	if m.mode == "ride": m.hud.tapped["jump"] = true; await run(0.1); ok(m.mode == "foot", "letting go")
	if m.mode == "foot": await run(60); ok(m.mode == "aboard" and m.body.position.y < 0, "falling into lava respawns aboard")
	# Stand on an island, take its treasure, flare home
	var i = m.islands[0]; m.mode = "foot"; m.body.global_position = i.chest.global_position + Vector3(3, 3, 0); m.body.velocity = Vector3.ZERO; await run(3); ok(m.body.is_on_floor(), "player stands on the island")
	m.body.global_position = i.chest.global_position + Vector3(1, 1, 0); await run(0.2); ok(m.loot == 1, "treasure collected")
	m.hud.tapped["flare"] = true; await run(0.1); ok(m.mode == "aboard", "flare returns to ship")
	# Jump off and land back on deck
	m.local = Vector3(0, 0, 0); m.hud.tapped["jump"] = true; await run(1.5); ok(m.mode == "aboard" and m.lift == 0.0, "jump on deck lands on deck")
	m.leave_ship(Vector3.ZERO); m.body.global_position = s.to_global(Vector3(0.6, 2.5, 3)); await run(2); ok(m.mode == "aboard", "landing on the deck boards the ship")
	# Fly straight into every island: the ship must never end up inside
	for k in m.islands:
		m._reset(""); s.position = k.position + Vector3(k.radius + 60, -3, 0); s.yaw = PI / 2; s.sail = 1; s.speed = 14; await run(15)
		var l: Vector3 = s.position - k.position; var d := Vector2(l.x, l.z).length(); ok(d > k.edge(atan2(l.z, l.x)) * 0.9 or l.y > k.height_at(l.x, l.z) + 1, "ship stops at %s island, %.0f of %.0f m" % [k.kind, d, k.radius])
	m._reset(""); s.position.y = 1000; var seen := false
	for q in 60: await run(1); seen = seen or s.position.y == 462.0; if seen: break
	ok(seen, "space takes a ship that goes too high"); print("fails ", fails); quit(fails)

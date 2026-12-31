extends SceneTree
# Renders stills of set moments for checking the look (needs a display).
func snap(n: String) -> void:
	for i in 4: await process_frame
	root.get_texture().get_image().save_png("/tmp/pw/" + n + ".png")
func _initialize() -> void:
	var m = load("res://main.tscn").instantiate(); root.add_child(m)
	for i in 3: await physics_frame
	var s = m.ship; s.sail = 1.0; m.mode = "station"; m.station = "wheel"; m.local = Ship.STATIONS["wheel"][1]; m.yaw = 0; m.pitch = 0.02; await snap("s1_wheel")
	m.mode = "station"; m.station = "hook"; m.local = Ship.STATIONS["hook"][1]; m.pitch = 0.1; m.yaw = 0.35; await snap("s2_hook")
	m.pitch = -0.9; m.yaw = 0.0; await snap("s3_down")
	m.set_physics_process(false)
	var f := func(p: Vector3, look: Vector3) -> void: m.cam.look_at_from_position(p, look); m.hud.buttons = []; m.sky.set_shader_parameter("alt", clampf(p.y / 880.0, 0, 1))
	f.call(s.position + Vector3(26, 10, 30), s.position + Vector3(0, 5, 0)); await snap("s4_ship")
	f.call(Vector3(-20, 360, -560), Vector3(-120, 310, -700)); await snap("s5_jungle")
	f.call(Vector3(-190, 525, -330), Vector3(-300, 495, -430)); await snap("s6_castle")
	f.call(m.whale.position + Vector3(50, 20, 50), m.whale.position); await snap("s7_whale")
	m.env.fog_light_color = Color("d9835c"); f.call(Vector3(150, 110, -720), Vector3(150, 60, -860)); await snap("s8_lava"); print("tris ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), " draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)); quit()

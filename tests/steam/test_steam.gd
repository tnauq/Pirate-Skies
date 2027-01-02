extends "res://tools/testing/test_case.gd"

const SAMPLE := "res://game/steam/play/steam.tscn"

func sample() -> Node3D:
	check(ResourceLoader.exists(SAMPLE),"comparison scene")
	if not ResourceLoader.exists(SAMPLE):
		return null
	var scene: Node3D = (load(SAMPLE) as PackedScene).instantiate()
	add_child(scene)
	return scene

func test_white_at_the_threshold_only() -> void:
	var scene := sample()
	if not scene:
		return
	var fx: Node3D = scene.get_node("Ship0/Steam")
	var keel: MeshInstance3D = fx.get_node("Keel")
	var paint := keel.material_override as StandardMaterial3D
	var limit := Tune.number("ram.hot_after")
	for distance: float in [0.0,limit/2,limit-0.0001,limit,limit+1,0.0]:
		fx.call("update_state",0,0.0,distance,false)
		var tint := paint.albedo_color
		if distance < limit:
			check(tint.r > tint.b+0.15,"still visibly colored at %.5f" % distance)
		else:
			equal(tint,Color.WHITE,"white at threshold and above")

func test_breach_count_pressure_and_pocket() -> void:
	var scene := sample()
	if not scene:
		return
	var camera: Camera3D = scene.get_node("Camera")
	var counts := [0,1,3]
	var single := 0
	for i: int in 3:
		var ship: Node3D = scene.get_node("Ship%d"%i)
		near(camera.position.distance_to(ship.position),100.0,0.01,"distance to hull")
		var fx: Node3D = ship.get_node("Steam")
		var jets: MultiMeshInstance3D = fx.get_node("SteamJets")
		var amount := jets.multimesh.instance_count
		if i == 1:
			single = amount
			check(single > 0,"visible steam")
		equal(amount,single*int(counts[i]),"one jet per breach")
		var gauge: MeshInstance3D = fx.get_node("Pressure")
		fx.call("update_state",12,25.0,0.0,false)
		var low := gauge.scale.z
		fx.call("update_state",12,90.0,0.0,true)
		check(gauge.scale.z > low,"pressure fills gauge")
		check(fx.get_node("Pocket").visible,"wreck pocket active")
		check(jets.multimesh.instance_count >= 12,"many breaches")
		var passes := 0
		for visual: GeometryInstance3D in ship.find_children("*","GeometryInstance3D",true,false):
			if not visual.visible:
				continue
			var mesh: Mesh = visual.multimesh.mesh if visual is MultiMeshInstance3D else visual.mesh
			passes += mesh.get_surface_count()
			equal(visual.cast_shadow,GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no shadow passes")
			var mat: Material = visual.material_override if visual.material_override else mesh.surface_get_material(0)
			check(mat.next_pass == null,"one pass per surface")
		check(passes > 0 and passes < 10,"whole sample ship uses %d surfaces" % passes)
		fx.call("update_state",0,0.0,0.0,false)
		check(not fx.get_node("Pocket").visible,"pocket disappears")
		equal(jets.multimesh.instance_count,0,"patches clear steam")

func test_photo_has_separate_white_plumes() -> void:
	var photo := Image.new()
	if photo.load("res://game/steam/views/breaches.png") != OK:
		check(false,"100 m picture")
		return
	var expected := [0,1,3]
	for i: int in 3:
		var groups := 0
		var last := -100
		for x: int in range(i*photo.get_width()/3,(i+1)*photo.get_width()/3):
			var pixels := 0
			for y: int in range(photo.get_height()/2,photo.get_height()*5/8):
				var color := photo.get_pixel(x,y)
				if color.b > 0.93 and color.r > 0.76 and color.g > 0.92:
					pixels += 1
			if pixels > 4:
				if x-last > 5:
					groups += 1
				last = x
		equal(groups,expected[i],"distinct steam silhouettes")

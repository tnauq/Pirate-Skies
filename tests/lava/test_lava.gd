extends "res://tools/testing/test_case.gd"

const PLUME := "res://game/lava/plume.gd"
var hits: Array[int] = []

func _hit() -> void:
	hits.append(Engine.get_physics_frames())

func test_no_shortcut_to_damage() -> void:
	check(ResourceLoader.exists(PLUME), "plume script exists")
	if not ResourceLoader.exists(PLUME):
		return
	var plume: Node3D = (load(PLUME) as GDScript).new()
	add_child(plume)
	plume.connect("damage_started", _hit)
	for delay: float in [-1.0, 0.1, 2.5]:
		hits.clear()
		var start := Engine.get_physics_frames()
		if delay >= 0:
			plume.call("warn", delay)
		plume.call("burst")
		check(plume.get_node("Sparks").visible, "warning shown before damage")
		var sound: AudioStreamPlayer3D = plume.get_node("Rumble")
		check(sound.playing and sound.stream.get_length() >= 2.0,"rumble started")
		await ticks(60)
		plume.call("burst")
		var minimum := maxi(120,ceili(delay*60.0))
		await ticks(minimum - 61)
		equal(hits.size(),0,"still safe one tick before deadline")
		await ticks(3)
		equal(hits.size(),1,"damage starts exactly once")
		if hits.size() == 1:
			check(hits[0]-start >= minimum,"full warning time")
		await ticks(120)
		equal(hits.size(),1,"no second hit")

func test_warning_picture() -> void:
	var photo := Image.new()
	var result := photo.load("res://game/lava/views/warning.png")
	equal(result,OK,"150 m preview")
	if result != OK:
		return
	var sparks := 0
	for y: int in range(photo.get_height()/4, photo.get_height()/2):
		for x: int in range(photo.get_width()*2/5,photo.get_width()*3/5):
			var pixel := photo.get_pixel(x,y)
			if pixel.r > 0.94 and pixel.g > 0.82 and pixel.b > 0.45:
				sparks += 1
	check(sparks > 60, "bright spray above the vent at 150 m")

func test_high_view_has_no_tiling() -> void:
	var photo := Image.new()
	var result := photo.load("res://game/lava/views/high.png")
	equal(result,OK,"800 m preview")
	if result != OK:
		return
	# A tiled image will nearly match itself at one of these offsets.
	for axis: Vector2i in [Vector2i.RIGHT,Vector2i.DOWN]:
		for shift: int in range(8,photo.get_height()/2,4):
			var contrast := 0.0
			var count := 0
			for y: int in range(0,photo.get_height()/2,13):
				for x: int in range(0,photo.get_width()/2,13):
					var p := Vector2i(x,y)
					contrast += absf(photo.get_pixelv(p).r-photo.get_pixelv(p+axis*shift).r)
					count += 1
			check(contrast/count > 0.045,"texture repeats at %s" % (axis*shift))

func test_sample_views_and_live_spray() -> void:
	var scene := (load("res://game/lava/play/lava.tscn") as PackedScene).instantiate()
	add_child(scene)
	var camera: Camera3D = scene.camera
	near(camera.position.length(),150.0,0.01,"warning distance")
	var sparks: MeshInstance3D = scene.get_node("Plume/Sparks")
	check(sparks.get_aabb().size.y > 20.0,"warning rises above lava")
	var first := sparks.mesh.get_faces()
	await ticks(10)
	check(first != sparks.mesh.get_faces(),"moving sparks")
	scene.call("select_view",1)
	near(camera.position.y,800.0,0.01,"high altitude")
	scene.call("select_view",2)
	near(camera.position.y,20.0,0.01,"close altitude")
	var surface: ShaderMaterial = scene.get_node("Sea").material_override
	check(surface.shader.code.contains("TIME"),"moving lava")

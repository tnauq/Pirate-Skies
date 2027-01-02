extends "res://tools/testing/test_case.gd"

const SAMPLE := "res://game/sky/play/sky.tscn"

func sample() -> Node:
	check(ResourceLoader.exists(SAMPLE), "sky sample exists")
	if not ResourceLoader.exists(SAMPLE):
		return null
	var scene := (load(SAMPLE) as PackedScene).instantiate()
	add_child(scene)
	return scene

func test_five_views_in_the_note() -> void:
	var note := FileAccess.get_file_as_string("res://docs/done/P07.md")
	var colors: Array[Color] = []
	for name: String in ["lava", "jungle", "mist", "summit", "orbit"]:
		var path := "game/sky/" + name + ".svg"
		var shot := "game/sky/views/%d.png" % (colors.size() * 250)
		check(note.contains("/" + shot + ")") and FileAccess.file_exists("res://" + shot), "render " + name)
		check(note.contains("/" + path + ")"), name + " embedded in PR body")
		check(ResourceLoader.exists("res://" + path), name + " texture")
		if not ResourceLoader.exists("res://" + path):
			continue
		var img := (load("res://" + path) as Texture2D).get_image()
		equal(img.get_width(), 2 * img.get_height(), "panorama")
		var sky := img.get_pixel(img.get_width()/2,img.get_height()/4)
		check(not colors.has(sky), "distinct sky at " + name)
		colors.append(sky)
		if name == "orbit":
			check(sky.v < 0.2, "black above the atmosphere")

func test_each_percent() -> void:
	var scene := sample()
	if not scene:
		return
	var slider: HSlider = scene.get_node("UI/Height")
	var dome: MeshInstance3D = scene.get_node("SkyDome")
	var mat := dome.material_override as ShaderMaterial
	var prev := 0.0
	for i: int in 101:
		slider.value = slider.max_value * i / 100.0
		var phase: float = mat.get_shader_parameter("phase")
		check(phase >= prev and phase-prev <= 0.041, "smooth blend at %d%%" % i)
		prev = phase
	near(prev,4.0,0.0001,"reached orbit")
	var names := ["lava","jungle","mist","summit","orbit"]
	for n: int in 5:
		var texture: Texture2D = mat.get_shader_parameter("view%d" % n)
		equal(texture.resource_path,"res://game/sky/%s.svg" % names[n],"bound picture")

func test_cloud_budget() -> void:
	var scene := sample()
	if not scene:
		return
	var clouds: MeshInstance3D = scene.get_node("SkyDome/Clouds")
	var count := 0
	for visual: MeshInstance3D in scene.get_node("SkyDome").find_children("*","MeshInstance3D",true,false):
		count += visual.mesh.get_surface_count()
		equal(visual.cast_shadow,GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no shadows")
		check(visual.material_override.next_pass == null,"single pass")
	check(count > 0 and count <= 4,"cloud surface budget")
	var material := clouds.material_override as ShaderMaterial
	check(material.shader.code.contains("hint_depth_texture"), "clip fog to the nearest opaque object")

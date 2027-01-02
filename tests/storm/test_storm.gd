extends "res://tools/testing/test_case.gd"

const DIR := "res://game/storm/"

func sample() -> Node3D:
	check(ResourceLoader.exists(DIR+"play/storm.tscn"),"storm sample")
	if not ResourceLoader.exists(DIR+"play/storm.tscn"):
		return null
	var scene := (load(DIR+"play/storm.tscn") as PackedScene).instantiate() as Node3D
	add_child(scene)
	return scene

func test_visibility_and_recovery() -> void:
	var scene := sample()
	if not scene:
		return
	var ship: Node3D = scene.get_node("Sloop")
	var eye: Vector3 = scene.get_node("Camera").position
	near(eye.distance_to(ship.position),80.0,0.001,"80 m target")
	check(not ship.visible and scene.weather.hides(eye,ship.position),"rain conceals hull")
	check(not scene.weather.hides(eye,eye+Vector3.RIGHT*3),"crew sees nearby deck")
	scene.call("strike")
	check(ship.visible and not scene.weather.hides(eye,ship.position),"flash reveals sail")
	await ticks(45)
	check(not ship.visible,"rain closes after flash")
	scene.get_node("Thunder").stop()

func test_drift_and_shortest_route() -> void:
	var scene := sample()
	if not scene:
		return
	var weather: RefCounted = scene.weather
	var side := Tune.number("world.side")
	weather.center = Vector3(side-1,0,0)
	var a := Vector3(side-40,0,0)
	var b := Vector3(40,0,0)
	check(weather.hides(a,b) and weather.hides(b,a),"storm extends across seam")
	check(not weather.hides(a+Vector3.UP*side,b+Vector3.UP*side),"no height wrap")
	weather.velocity = Vector3(10,0,0)
	weather.step(0.2)
	near(weather.center.x,1.0,0.001,"eastward wrap")
	weather.step(100.0)
	check(not weather.hides(a,b),"storm moves off sightline")

func test_delayed_thunder() -> void:
	var scene := sample()
	if not scene:
		return
	var weather: RefCounted = scene.weather
	var events: Array[float] = []
	weather.connect("thunder",func(distance: float) -> void: events.append(distance))
	weather.strike(Vector3.ZERO,Vector3.RIGHT*343)
	weather.strike(Vector3.ZERO,Vector3.RIGHT*34.3)
	weather.step(0.08)
	equal(events.size(),0,"silent at first")
	weather.step(0.04)
	equal(events.size(),1,"near strike heard first")
	near(events[0],34.3,0.001,"near range")
	check(scene.get_node("Thunder").playing,"player started")
	weather.step(0.85)
	equal(events.size(),1,"far strike still travelling")
	weather.step(0.05)
	equal(events.size(),2,"far strike arrives")
	near(events[1],343.0,0.001,"far range")
	scene.get_node("Thunder").stop()
	await ticks(5)

func test_pictures() -> void:
	for view: String in ["rain","flash"]:
		var photo := Image.new()
		var path := DIR+"views/"+view+".png"
		if not FileAccess.file_exists(path) or photo.load(path) != OK:
			check(false,view+" picture")
			continue
		var sail := 0
		for y: int in range(photo.get_height()/5,photo.get_height()*3/5):
			for x: int in range(photo.get_width()*2/5,photo.get_width()*3/5):
				var pixel := photo.get_pixel(x,y)
				if pixel.r > 0.72 and pixel.r > pixel.b+0.05:
					sail += 1
		if view == "rain":
			equal(sail,0,"sail fully hidden")
		else:
			check(sail > 300,"sail in lightning")

func test_partial_crossing_and_missed_cell() -> void:
	var scene := sample()
	if not scene:
		return
	var weather: RefCounted = scene.weather
	var a := Vector3(-400,0,0)
	var b := Vector3(400,0,0)
	weather.center = Vector3.ZERO
	check(weather.hides(a,b),"rain between two dry ships")
	weather.center = Vector3(0,500,0)
	check(not weather.hides(a,b),"same range in clear air")
	check(not weather.hides(a,a),"no zero-length occlusion")

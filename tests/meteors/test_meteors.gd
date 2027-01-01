extends "res://tools/testing/test_case.gd"

const PLAY := "res://game/meteors/play/meteors.tscn"
const DT := 1.0 / 60.0


func _shower(seed: int) -> MeteorShower:
	var shower: MeteorShower = MeteorShower.new()
	add_child(shower)
	shower.plan(seed)
	return shower


func test_every_landing_spot_glows_for_at_least_two_seconds_first() -> void:
	var shower: MeteorShower = _shower(21)
	check(shower.strikes.size() >= 3, "a shower has several landing spots")
	var glowed: PackedFloat32Array = PackedFloat32Array()
	glowed.resize(shower.strikes.size())
	glowed.fill(0.0)
	var marked: PackedInt32Array = PackedInt32Array()
	marked.resize(shower.strikes.size())
	marked.fill(0)
	var steps: int = 0
	while steps < 60 * 40 and not shower.all_fallen():
		for i: int in shower.strikes.size():
			if shower.glowing(i) and marked[i] == 0:
				glowed[i] += DT
			if shower.fallen(i) and marked[i] == 0:
				marked[i] = 1
				check(glowed[i] + 0.0001 >= MeteorShower.GLOW_SECONDS, "spot %d glowed %.3f s first" % [i, glowed[i]])
				equal(shower.metal_left(i) > 0, true, "metal waits until after the glow at %d" % i)
		shower.advance(DT)
		steps += 1
	for i: int in shower.strikes.size():
		check(shower.fallen(i), "meteor %d lands" % i)
		check(glowed[i] + 0.0001 >= MeteorShower.GLOW_SECONDS, "spot %d kept a %.3f s glow" % [i, glowed[i]])


func test_metal_comes_from_a_fresh_impact_only() -> void:
	var shower: MeteorShower = _shower(21)
	equal(shower.salvage(0), 0, "nothing to take before it lands")
	while not shower.fallen(0):
		shower.advance(DT)
	var chunk: int = shower.salvage(0)
	check(chunk >= 1, "fresh impact leaves metal, got %d" % chunk)
	equal(shower.salvage(0), 0, "already taken")
	while not shower.all_fallen():
		shower.advance(DT)
	shower.advance(MeteorShower.FRESH_SECONDS + 1.0)
	for i: int in shower.strikes.size():
		if i == 0:
			continue
		equal(shower.salvage(i), 0, "cold crater %d has no metal" % i)


func test_the_same_seed_gives_the_same_shower() -> void:
	var first: MeteorShower = _shower(42)
	var again: MeteorShower = _shower(42)
	var other: MeteorShower = _shower(43)
	equal(first.fingerprint(), again.fingerprint(), "the same seed gives the same shower")
	check(first.fingerprint() != other.fingerprint(), "a different seed gives a different shower")
	first.advance(5.0)
	again.advance(5.0)
	equal(first.fingerprint(), again.fingerprint(), "stepping the same way stays aligned")
	for i: int in first.strikes.size():
		near(first.strikes[i].impact, again.strikes[i].impact, 0.0001, "impact %d" % i)
		near(first.strikes[i].origin, again.strikes[i].origin, 0.0001, "origin %d" % i)
		near(first.strikes[i].glow_at, again.strikes[i].glow_at, 0.0001, "glow time %d" % i)
		near(first.strikes[i].hit_at, again.strikes[i].hit_at, 0.0001, "hit time %d" % i)
		equal(first.strikes[i].metal, again.strikes[i].metal, "metal %d" % i)


func test_the_trail_can_be_seen_from_one_kilometre_in_a_picture() -> void:
	var shower: MeteorShower = _shower(17)
	shower.advance(MeteorShower.GLOW_SECONDS + 0.5)
	var look: Vector3 = shower.center()
	var eye: Vector3 = look + Vector3(0.0, 90.0, 1000.0)
	near(Vector3(eye.x, look.y, eye.z).distance_to(Vector3(look.x, look.y, look.z)), 1000.0, 0.01, "camera is 1 km out")
	var photo: Image = shower.picture(eye, look, 1280, 720, 40.0)
	equal(photo.get_width(), 1280, "wide still")
	equal(photo.get_height(), 720, "tall still")
	var lit: int = 0
	var min_x: int = 1280
	var max_x: int = 0
	var min_y: int = 720
	var max_y: int = 0
	for y: int in photo.get_height():
		for x: int in photo.get_width():
			var pixel: Color = photo.get_pixel(x, y)
			if pixel.r > 0.72 and pixel.g > 0.45 and pixel.b < 0.72:
				lit += 1
				min_x = mini(min_x, x)
				max_x = maxi(max_x, x)
				min_y = mini(min_y, y)
				max_y = maxi(max_y, y)
	check(lit >= 400, "trail lights the frame from 1 km, got %d pixels" % lit)
	check(maxi(max_x - min_x, max_y - min_y) >= 80, "the streak spans the sky, %d by %d" % [max_x - min_x, max_y - min_y])
	check(ResourceLoader.exists(PLAY), "play/meteors.tscn is in the menu")
	if not ResourceLoader.exists(PLAY):
		return
	var scene: Node = (load(PLAY) as PackedScene).instantiate()
	add_child(scene)
	var camera: Camera3D = scene.get_node("Camera")
	var aim: Vector3 = scene.get_node("Shower").center()
	near(Vector3(camera.position.x, aim.y, camera.position.z).distance_to(Vector3(aim.x, aim.y, aim.z)), 1000.0, 1.0, "play camera stands 1 km off")
	var trail: MeshInstance3D = scene.get_node("Shower/Trail")
	check(trail.visible, "trail mesh is up")
	check(trail.get_aabb().size.length() >= 200.0, "trail mesh is long enough to read at range")

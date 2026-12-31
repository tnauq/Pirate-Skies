extends "res://tools/testing/test_case.gd"


func after_each() -> void:
	Tune.restore()


func test_a_shot_at_ten_degrees_rises_six_point_five_metres() -> void:
	var speed: float = Tune.number("cannon.speed")
	var pitch: float = Tune.number("cannon.aim_up")
	var gravity: float = Tune.number("cannon.gravity")
	var velocity := Vector3(0.0, speed * sin(deg_to_rad(pitch)), -speed * cos(deg_to_rad(pitch)))
	var peak_at: float = velocity.y / gravity
	var peak: Vector3 = Shot.at(Vector3.ZERO, velocity, peak_at)
	near(peak.y, 6.5, 0.1, "rise at 10 degrees up")


func test_one_hundred_twenty_metres_is_in_reach_and_one_more_is_not() -> void:
	var range_m: float = Tune.number("cannon.range")
	for height: float in [-80.0, -20.0, 0.0, 15.0, 90.0]:
		var from := Vector3(3.0, height, -8.0)
		var on: Vector3 = from + Vector3(range_m, 0.0, 0.0)
		var past: Vector3 = from + Vector3(range_m + 1.0, 0.0, 0.0)
		check(Shot.reaches(from, on), "exactly %.0f m at height %.1f is in reach" % [range_m, height])
		check(not Shot.reaches(from, past), "%.0f m at height %.1f is out of reach" % [range_m + 1.0, height])
	var origin := Vector3(3.0, 40.0, -8.0)
	check(Shot.reaches(origin, origin + Vector3(0.0, range_m, 0.0)), "exactly range straight up")
	check(not Shot.reaches(origin, origin + Vector3(0.0, range_m + 1.0, 0.0)), "one metre past straight up")
	check(Shot.reaches(origin, origin + Vector3(0.0, -range_m, 0.0)), "exactly range straight down")
	check(not Shot.reaches(origin, origin + Vector3(0.0, -range_m - 1.0, 0.0)), "one metre past straight down")


func test_aim_hits_a_thousand_targets_in_reach() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 19
	var from := Vector3(2.0, 11.0, -4.0)
	var range_m: float = Tune.number("cannon.range")
	var speed: float = Tune.number("cannon.speed")
	var misses: int = 0
	var farthest: float = 0.0
	for i: int in 1000:
		var offset := Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0))
		if offset.length_squared() < 0.0001:
			offset = Vector3(0.2, 0.1, -0.4)
		var span: float = rng.randf_range(1.0, range_m)
		var to: Vector3 = from + offset.normalized() * span
		check(Shot.reaches(from, to), "target %d is in reach" % i)
		var velocity: Vector3 = Shot.aim(from, to)
		check(velocity != Vector3.ZERO, "target %d has an aim" % i)
		near(velocity.length(), speed, 0.01, "target %d muzzle speed" % i)
		var hit: Vector3 = Shot.at(from, velocity, _flight(from, to, velocity))
		var gap: float = hit.distance_to(to)
		farthest = maxf(farthest, gap)
		if gap > 0.5:
			misses += 1
	check(misses == 0, "%d of 1000 aims landed more than 0.5 m off, worst %.3f m" % [misses, farthest])


func test_nothing_within_thirty_degrees_of_bow_or_stern_can_be_aimed() -> void:
	for side: int in [-1, 1]:
		for bearing: int in range(-180, 181):
			var bow: float = absf(_wrap(float(bearing)))
			var stern: float = absf(_wrap(float(bearing) - 180.0))
			var blocked: bool = bow < 30.0 or stern < 30.0
			var allowed: bool = Shot.can_aim(side, float(bearing), 0.0)
			if blocked:
				check(not allowed, "side %d bearing %d is within 30 of bow or stern" % [side, bearing])
			elif _on_this_side(side, float(bearing)):
				check(allowed, "side %d bearing %d is on the broadside" % [side, bearing])
			else:
				check(not allowed, "side %d bearing %d is the other beam" % [side, bearing])
		check(Shot.can_aim(side, 90.0 * float(side), Tune.number("cannon.aim_up")), "level-up limit on side %d" % side)
		check(not Shot.can_aim(side, 90.0 * float(side), Tune.number("cannon.aim_up") + 0.01), "above aim_up on side %d" % side)
		check(Shot.can_aim(side, 90.0 * float(side), -Tune.number("cannon.aim_down")), "aim_down limit on side %d" % side)
		check(not Shot.can_aim(side, 90.0 * float(side), -Tune.number("cannon.aim_down") - 0.01), "below aim_down on side %d" % side)


func _on_this_side(side: int, bearing: float) -> bool:
	var offset: float = absf(_wrap(bearing - 90.0 * float(side)))
	return offset <= Tune.number("cannon.side_arc")


func _wrap(degrees: float) -> float:
	return fposmod(degrees + 180.0, 360.0) - 180.0


func _flight(from: Vector3, to: Vector3, velocity: Vector3) -> float:
	var flat := Vector3(to.x - from.x, 0.0, to.z - from.z)
	var across := Vector3(velocity.x, 0.0, velocity.z)
	if across.length() > 0.001:
		return flat.length() / across.length()
	var gravity: float = Tune.number("cannon.gravity")
	var height: float = to.y - from.y
	var disc: float = velocity.y * velocity.y - 2.0 * gravity * height
	if disc < 0.0:
		return 0.0
	var root: float = sqrt(disc)
	var first: float = (velocity.y - root) / gravity
	if first > 0.001:
		return first
	return (velocity.y + root) / gravity

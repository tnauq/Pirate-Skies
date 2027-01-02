extends "res://tools/testing/test_case.gd"

const RealWind: GDScript = preload("res://game/weather/wind.gd")


## Direction of the wind in degrees clockwise from north. North is -Z.
func _direction(wind: Vector3) -> float:
	return fposmod(rad_to_deg(atan2(wind.x, -wind.z)), 360.0)


func _angle_diff(a: float, b: float) -> float:
	return absf(fposmod(a - b + 180.0, 360.0) - 180.0)


func test_moving_ten_meters_turns_it_by_less_than_two_degrees() -> void:
	var place := Vector3(1000.0, 500.0, 2000.0)
	var time := 100.0
	var base: float = _direction(RealWind.at(place, time))
	var steps := [Vector3(10, 0, 0), Vector3(-10, 0, 0), Vector3(0, 0, 10), Vector3(0, 0, -10), Vector3(7, 0, 7)]
	for step: Vector3 in steps:
		var other: float = _direction(RealWind.at(place + step, time))
		var turn: float = _angle_diff(base, other)
		check(turn <= 2.0, "moved %s turns by %.2f degrees" % [step, turn])


func test_waiting_one_second_turns_it_by_less_than_two_degrees() -> void:
	var place := Vector3(0.0, 100.0, 0.0)
	var time := 50.0
	var base: float = _direction(RealWind.at(place, time))
	var other: float = _direction(RealWind.at(place, time + 1.0))
	var turn: float = _angle_diff(base, other)
	check(turn <= 2.0, "one second turns by %.2f degrees" % turn)


func test_it_matches_across_the_map_edges() -> void:
	var side: float = Tune.number("world.side")
	var places := [
		Vector3(0.0, 200.0, 0.0),
		Vector3(side / 2.0, 300.0, side / 3.0),
		Vector3(-100.0, 50.0, side - 50.0),
	]
	var time := 200.0
	for place: Vector3 in places:
		var here: Vector3 = RealWind.at(place, time)
		var east: Vector3 = RealWind.at(place + Vector3(side, 0, 0), time)
		var north: Vector3 = RealWind.at(place + Vector3(0, 0, side), time)
		var both: Vector3 = RealWind.at(place + Vector3(side, 0, side), time)
		near(here, east, 0.01, "east edge match at %s" % place)
		near(here, north, 0.01, "north edge match at %s" % place)
		near(here, both, 0.01, "both edges match at %s" % place)


func test_averaged_over_an_hour_no_direction_gets_more_than_forty_percent() -> void:
	var place := Vector3(5000.0, 1000.0, -3000.0)
	var bins := PackedInt32Array()
	bins.resize(8)
	bins.fill(0)
	var samples := 3600
	for i: int in range(samples):
		var wind: Vector3 = RealWind.at(place, float(i))
		var dir: float = _direction(wind)
		var bin: int = int(dir / 45.0) % 8
		bins[bin] += 1
	for count: int in bins:
		var share: float = float(count) / samples
		check(share <= 0.40, "direction bin has %.1f%% of the hour" % (share * 100.0))


func test_it_weakens_toward_space() -> void:
	var place_low := Vector3(0.0, 0.0, 0.0)
	var place_high := Vector3(0.0, 20000.0, 0.0)
	var time := 0.0
	var low_vec: Vector3 = RealWind.at(place_low, time)
	var high_vec: Vector3 = RealWind.at(place_high, time)
	var low: float = low_vec.length()
	var high: float = high_vec.length()
	check(high < low * 0.5, "high wind %.2f is less than half of low %.2f" % [high, low])
	check(high < 1.0, "wind high up is weak, got %.2f" % high)

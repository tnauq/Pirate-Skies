extends "res://tools/testing/test_case.gd"

const PAIRS: int = 10000

var _side: float
var _half: float


func before_each() -> void:
	_side = Tune.number("world.side")
	_half = _side / 2.0


func after_each() -> void:
	Tune.restore()


func test_the_short_way_goes_over_the_edge() -> void:
	var east: Vector3 = Vector3(_half - 50.0, 0.0, 0.0)
	var past: Vector3 = Vector3(-_half + 50.0, 0.0, 0.0)
	near(Wrap.offset(east, past).x, 100.0, 0.01, "50 m either side of the east edge, heading east")
	near(Wrap.offset(past, east).x, -100.0, 0.01, "and heading back west")
	var north: Vector3 = Vector3(0.0, 0.0, -_half + 50.0)
	var over: Vector3 = Vector3(0.0, 0.0, _half - 50.0)
	near(Wrap.offset(north, over).z, -100.0, 0.01, "50 m either side of the north edge, heading north")


func test_random_places() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 2
	var longest: float = 0.0
	var worst_return: float = 0.0
	var wrong_height: int = 0
	for i: int in PAIRS:
		# Up to three maps away, so places that aren't written as inside the map are tried too.
		var from: Vector3 = Vector3(rng.randf_range(-3.0, 3.0) * _side, rng.randf_range(0.0, 5000.0), rng.randf_range(-3.0, 3.0) * _side)
		var to: Vector3 = Vector3(rng.randf_range(-3.0, 3.0) * _side, rng.randf_range(0.0, 5000.0), rng.randf_range(-3.0, 3.0) * _side)
		var there: Vector3 = Wrap.offset(from, to)
		var back: Vector3 = Wrap.offset(to, from)
		longest = maxf(longest, maxf(absf(there.x), absf(there.z)))
		worst_return = maxf(worst_return, (there + back).length())
		if absf(there.y - (to.y - from.y)) > 0.001:
			wrong_height += 1
	check(longest <= _half, "never longer than half the map, longest was %.1f of %.1f" % [longest, _half])
	check(longest > _half * 0.99, "the farthest places were tried too, longest was %.1f" % longest)
	check(worst_return < 0.01, "there and back adds up to zero, worst was %.5f m" % worst_return)
	equal(wrong_height, 0, "pairs whose height difference changed")


func test_home_is_the_same_place_inside_the_map() -> void:
	near(Wrap.home(Vector3(_half + 100.0, 700.0, 0.0)).x, -_half + 100.0, 0.01, "100 m past the east edge")
	near(Wrap.home(Vector3(0.0, 700.0, -_side - 25.0)).z, -25.0, 0.01, "a whole map north and a bit")
	near(Wrap.home(Vector3(_half + 100.0, 700.0, 0.0)).y, 700.0, 0.001, "the height stays")
	var inside: Vector3 = Vector3(1234.0, 5.0, -4321.0)
	check(Wrap.home(inside).is_equal_approx(inside), "a place inside the map stays put")


func test_height_never_wraps() -> void:
	near(Wrap.offset(Vector3.ZERO, Vector3(0.0, _side * 2.0, 0.0)).y, _side * 2.0, 0.01, "two maps straight up")


func test_bearings() -> void:
	var here: Vector3 = Vector3(100.0, 50.0, 100.0)
	near(Wrap.bearing(here, here + Vector3(0.0, 0.0, -500.0)), 0.0, 0.001, "north")
	near(Wrap.bearing(here, here + Vector3(500.0, 0.0, 0.0)), 90.0, 0.001, "east")
	near(Wrap.bearing(here, here + Vector3(0.0, 0.0, 500.0)), 180.0, 0.001, "south")
	near(Wrap.bearing(here, here + Vector3(-500.0, 0.0, 0.0)), 270.0, 0.001, "west")
	near(Wrap.bearing(here, here + Vector3(500.0, 900.0, -500.0)), 45.0, 0.001, "north-east, and height makes no difference")


func test_bearings_across_an_edge() -> void:
	var corner: Vector3 = Vector3(_half - 50.0, 0.0, -_half + 50.0)
	near(Wrap.bearing(corner, Vector3(-_half + 50.0, 0.0, -_half + 50.0)), 90.0, 0.01, "east, over the east edge")
	near(Wrap.bearing(corner, Vector3(_half - 50.0, 0.0, _half - 50.0)), 0.0, 0.01, "north, over the north edge")
	near(Wrap.bearing(Vector3(-_half + 50.0, 0.0, 0.0), Vector3(_half - 50.0, 0.0, 0.0)), 270.0, 0.01, "west, over the west edge")
	near(Wrap.bearing(Vector3(0.0, 0.0, _half - 50.0), Vector3(0.0, 0.0, -_half + 50.0)), 180.0, 0.01, "south, over the south edge")


func test_flying_time() -> void:
	near(Wrap.minutes(Vector3.ZERO, Vector3(720.0, 400.0, 0.0)), 1.0, 0.001, "720 m at 12 m/s, whatever the height")
	near(Wrap.minutes(Vector3(_half - 360.0, 0.0, 0.0), Vector3(-_half + 360.0, 0.0, 0.0)), 1.0, 0.001, "the same distance over the edge")
	Tune.change("ship.cruise", 24.0)
	near(Wrap.minutes(Vector3.ZERO, Vector3(720.0, 0.0, 0.0)), 0.5, 0.001, "it follows the cruising speed in tune.json")


func test_climbing_time() -> void:
	var low: Vector3 = Vector3(0.0, 100.0, 0.0)
	var high: Vector3 = Vector3(900.0, 220.0, 0.0)
	near(Wrap.climb_minutes(low, high), 1.0, 0.001, "120 m up")
	near(Wrap.climb_minutes(high, low), 0.5, 0.001, "120 m down")
	equal(Wrap.climb_minutes(low, low), 0.0, "no change in height")

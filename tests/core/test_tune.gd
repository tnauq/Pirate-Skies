extends "res://tools/testing/test_case.gd"


func after_each() -> void:
	Tune.restore()


func test_every_number_is_there_and_above_zero() -> void:
	check(Tune.names().size() >= 39, "39 or more numbers, got %d" % Tune.names().size())
	for name: String in Tune.names():
		check(Tune.number(name) > 0.0, "%s is above zero" % name)


## If one of these fails, somebody changed a number without checking what else depends on it.
func test_the_numbers_agree_with_each_other() -> void:
	var fall: float = Tune.number("boiler.fall_speed")
	var stop: float = fall * Tune.number("boiler.restart_seconds") + fall * fall / (2.0 * Tune.number("boiler.brake"))
	near(stop, Tune.number("boiler.stop_distance"), 0.01, "meters to stop a full-speed drop")
	near((Tune.number("boiler.whistle_gap") - stop) / fall, 2.0, 0.01, "seconds to react after the whistle")
	var rise: float = Tune.number("cannon.speed") * sin(deg_to_rad(Tune.number("cannon.aim_up")))
	near(rise * rise / (2.0 * Tune.number("cannon.gravity")), 6.5, 0.5, "meters a shot rises at its highest aim")
	var minutes: float = Tune.number("world.side") * sqrt(2.0) / Tune.number("ship.cruise") / 60.0
	check(minutes >= 30.0 and minutes <= 45.0, "corner to corner takes 30 to 45 minutes, got %.1f" % minutes)


func test_a_changed_number_goes_back() -> void:
	Tune.change("ship.cruise", 20.0)
	equal(Tune.number("ship.cruise"), 20.0, "after the change")
	Tune.restore()
	equal(Tune.number("ship.cruise"), 12.0, "after putting it back")


func test_a_misspelled_name_is_an_error() -> void:
	expect_error("There's no number called \"ship.criuse\"")
	equal(Tune.number("ship.criuse"), 0.0, "a name that doesn't exist")

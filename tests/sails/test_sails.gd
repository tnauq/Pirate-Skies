extends "res://tools/testing/test_case.gd"


func after_each() -> void:
	Tune.restore()


func test_full_sails_with_the_wind_behind_and_furled_sails() -> void:
	near(Sails.drive(1.0, 0.0, 0.0), 1.0, 0.001, "full sails, wind behind, sail straight")
	near(Sails.drive(0.0, 0.0, 0.0), 0.0, 0.001, "furled, wind behind")
	near(Sails.drive(0.0, 30.0, 180.0), 0.0, 0.001, "furled, any wind")
	near(Sails.drive(0.0, -45.0, 90.0), 0.0, 0.001, "furled, beam wind")


func test_trim_beats_straight_when_the_wind_is_off_the_stern() -> void:
	var straight: float = Sails.drive(1.0, 0.0, 30.0)
	var trimmed: float = Sails.drive(1.0, 30.0, 30.0)
	check(trimmed > straight, "wind 30 off the stern: sail at 30 (%.4f) beats sail straight (%.4f)" % [trimmed, straight])
	var other: float = Sails.drive(1.0, -30.0, -30.0)
	check(other > Sails.drive(1.0, 0.0, -30.0), "the same on the other side")


func test_a_headwind_is_half_speed_at_every_sail_angle() -> void:
	var headwind: float = Tune.number("sails.headwind")
	for angle: int in range(-45, 46):
		near(Sails.drive(1.0, float(angle), 180.0), headwind, 0.01, "dead ahead, sail at %d" % angle)
		near(Sails.drive(1.0, float(angle), -180.0), headwind, 0.01, "dead ahead the other way, sail at %d" % angle)


func test_no_sail_angle_beats_best_angle() -> void:
	var turn: int = int(Tune.number("sails.turn"))
	for wind: int in range(0, 360, 5):
		var best: float = Sails.best_angle(float(wind))
		var peak: float = Sails.drive(1.0, best, float(wind))
		for sail: int in range(-turn, turn + 1):
			var got: float = Sails.drive(1.0, float(sail), float(wind))
			check(got <= peak + 0.0001, "wind %d: sail %d drove %.5f, best_angle %.1f drove %.5f" % [wind, sail, got, best, peak])


func test_one_degree_never_jumps_the_drive() -> void:
	var turn: int = int(Tune.number("sails.turn"))
	var worst: float = 0.0
	for wind: int in range(0, 360, 5):
		var last: float = Sails.drive(1.0, float(-turn), float(wind))
		for sail: int in range(-turn + 1, turn + 1):
			var got: float = Sails.drive(1.0, float(sail), float(wind))
			worst = maxf(worst, absf(got - last))
			last = got
	check(worst <= 0.05, "biggest 1 degree change was %.4f" % worst)
	check(worst > 0.0, "the sail angle has to change the drive somewhere")

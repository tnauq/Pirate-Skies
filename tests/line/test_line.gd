extends "res://tools/testing/test_case.gd"


const TICK: float = 1.0 / 60.0


func after_each() -> void:
	Tune.restore()


func test_a_slack_line_leaves_velocity_alone() -> void:
	var line := HookLine.new()
	var from := Vector3.ZERO
	var to := Vector3(40.0, 0.0, 0.0)
	check(line.attach(from, to), "attaches inside reach")
	var at := Vector3(20.0, 0.0, 0.0)
	var velocity := Vector3(3.0, -2.0, 5.0)
	near(line.pull(at, velocity, from, TICK), velocity, 0.0, "slack pull keeps the same velocity")


func test_swinging_twenty_seconds_stays_on_the_line() -> void:
	var line := HookLine.new()
	var anchor := Vector3.ZERO
	var at := Vector3(60.0, 0.0, 0.0)
	check(line.attach(anchor, at), "60 m line attaches")
	var velocity := Vector3(0.0, 0.0, 12.0)
	var start_speed: float = velocity.length()
	var longest: float = at.distance_to(anchor)
	var fastest: float = start_speed
	var ticks_in_twenty: int = 20 * 60
	for _i: int in ticks_in_twenty:
		velocity = line.pull(at, velocity, anchor, TICK)
		at += velocity * TICK
		longest = maxf(longest, at.distance_to(anchor))
		fastest = maxf(fastest, velocity.length())
	check(longest <= 60.0 * 1.01, "never more than 1%% past 60 m, reached %.3f m" % longest)
	check(fastest <= start_speed * 1.01, "never more than 1%% faster than 12 m/s, reached %.3f" % fastest)


func test_letting_go_half_a_second_later_turns_five_to_seven_degrees() -> void:
	var line := HookLine.new()
	var anchor := Vector3.ZERO
	var at := Vector3(60.0, 0.0, 0.0)
	check(line.attach(anchor, at), "60 m line attaches")
	var velocity := Vector3(0.0, 0.0, 12.0)
	var first: Vector3 = velocity
	for _i: int in 30:
		velocity = line.pull(at, velocity, anchor, TICK)
		at += velocity * TICK
	line.cut()
	var later: Vector3 = line.pull(at, velocity, anchor, TICK)
	near(later, velocity, 0.0, "cut line leaves velocity alone")
	var degrees: float = rad_to_deg(first.angle_to(later))
	check(degrees >= 5.0 and degrees <= 7.0, "heading change is 5 to 7 degrees, got %.2f" % degrees)


func test_attach_works_at_reach_and_not_a_metre_past() -> void:
	var reach: float = Tune.number("hook.reach")
	var line := HookLine.new()
	var from := Vector3.ZERO
	check(line.attach(from, Vector3(reach, 0.0, 0.0)), "attaches at exactly hook.reach")
	check(not line.attach(from, Vector3(reach + 1.0, 0.0, 0.0)), "does not attach 1 m past reach")
	var past := Vector3(reach + 1.0, 0.0, 0.0)
	check(not HookLine.new().attach(from, past), "a fresh line also refuses 1 m past")

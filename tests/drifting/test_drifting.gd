extends "res://tools/testing/test_case.gd"

const ROLLS: int = 10000
const HOOK_IN: int = 8
const HOOK_SLACK: int = 2


func test_every_wreck_holds_something_worth_leaving_the_helm_for() -> void:
	var drifting: Drifting = Drifting.new()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 1
	for i: int in ROLLS:
		var wreck: Wreck = drifting.roll(rng)
		var worth: bool = wreck.take("plank") or wreck.take("hook spool")
		check(worth, "roll %d holds a plank or a hook spool" % i)


func test_a_hook_spool_turns_up_in_one_of_eight_within_two_points_over_ten_thousand_rolls() -> void:
	var drifting: Drifting = Drifting.new()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 1
	var hooks: int = 0
	for i: int in ROLLS:
		var wreck: Wreck = drifting.roll(rng)
		if wreck.take("hook spool"):
			hooks += 1
	var want: int = ROLLS / HOOK_IN
	near(float(hooks), float(want), float(HOOK_SLACK), "hook spools in %d rolls" % ROLLS)

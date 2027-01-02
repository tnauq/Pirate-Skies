extends "res://tools/testing/test_case.gd"

const DT: float = 1.0 / 60.0


func after_each() -> void:
	Tune.restore()


func test_the_wreck_floats_for_sixty_seconds_within_a_tick_then_loose_cargo_falls() -> void:
	var wreck: Wreck = Wreck.new(
		PackedStringArray(["treasure"]),
		PackedStringArray(["plank"]),
		PackedStringArray(["hook spool"])
	)
	var fails: Array[int] = [0]
	wreck.pocket_failed.connect(func() -> void: fails[0] += 1)
	var almost: int = int(round(Tune.number("wreck.float_seconds") / DT)) - 1
	for i: int in almost:
		wreck.step(DT)
	check(not wreck.falling, "still weightless one tick before sixty seconds")
	equal(fails[0], 0, "pocket has not failed early")
	check(wreck.take("treasure"), "loose cargo is still held in the pocket")
	wreck.step(DT)
	check(wreck.falling, "loose cargo falls when the pocket fails")
	equal(fails[0], 1, "pocket_failed fires once")
	near(float(almost + 1) * DT, Tune.number("wreck.float_seconds"), DT, "floats 60 seconds, within a tick")
	wreck.step(DT)
	equal(fails[0], 1, "pocket_failed does not fire again")


func test_treasure_and_supplies_can_be_taken_and_fitted_upgrades_are_gone_from_the_start() -> void:
	var wreck: Wreck = Wreck.new(
		PackedStringArray(["treasure", "treasure"]),
		PackedStringArray(["plank", "cannonball", "fuel can"]),
		PackedStringArray(["hook spool", "long hook"])
	)
	check(wreck.take("treasure"), "first treasure")
	check(wreck.take("treasure"), "second treasure")
	equal(wreck.take("treasure"), false, "no third treasure")
	check(wreck.take("plank"), "a plank")
	check(wreck.take("cannonball"), "a cannonball")
	check(wreck.take("fuel can"), "a fuel can")
	equal(wreck.take("plank"), false, "supplies are gone after they are taken")
	equal(wreck.take("hook spool"), false, "a fitted hook spool is gone from the start")
	equal(wreck.take("long hook"), false, "a fitted long hook is gone from the start")


func test_a_ship_lost_in_lava_leaves_nothing() -> void:
	var wreck: Wreck = Wreck.new(
		PackedStringArray(["treasure"]),
		PackedStringArray(["plank", "cannonball"]),
		PackedStringArray(["hook spool"]),
		true
	)
	equal(wreck.take("treasure"), false, "no treasure")
	equal(wreck.take("plank"), false, "no plank")
	equal(wreck.take("cannonball"), false, "no cannonball")
	equal(wreck.take("hook spool"), false, "no upgrade")
	var burned: PackedStringArray = PackedStringArray()
	wreck.lava_destroyed.connect(func(item: String) -> void: burned.append(item))
	wreck.lava_at(0.0)
	equal(burned.size(), 0, "lava finds nothing left to destroy")
	wreck.step(Tune.number("wreck.float_seconds"))
	equal(wreck.take("treasure"), false, "still nothing after the pocket would have failed")


func test_nothing_can_be_done_to_save_the_ship() -> void:
	var wreck: Wreck = Wreck.new(
		PackedStringArray(["treasure"]),
		PackedStringArray(["plank"]),
		PackedStringArray(["hook spool"])
	)
	equal(wreck.take("hook spool"), false, "taking the upgrade does not put it back")
	check(wreck.take("treasure"), "treasure can leave")
	check(wreck.take("plank"), "supplies can leave")
	var fails: Array[int] = [0]
	wreck.pocket_failed.connect(func() -> void: fails[0] += 1)
	var ticks_to_fail: int = int(round(Tune.number("wreck.float_seconds") / DT))
	for i: int in ticks_to_fail:
		wreck.step(DT)
	check(wreck.falling, "emptying the wreck does not save it")
	equal(fails[0], 1, "the pocket still fails")
	equal(wreck.take("hook spool"), false, "the upgrade is still gone after the pocket fails")
	equal(wreck.take("treasure"), false, "taken cargo does not come back")


func test_lava_destroys_each_thing_it_touches() -> void:
	var wreck: Wreck = Wreck.new(
		PackedStringArray(["treasure"]),
		PackedStringArray(["plank"]),
		PackedStringArray(["hook spool"])
	)
	var burned: PackedStringArray = PackedStringArray()
	wreck.lava_destroyed.connect(func(item: String) -> void: burned.append(item))
	wreck.lava_at(-1.0)
	equal(burned.size(), 0, "lava below the wreck touches nothing")
	check(wreck.take("treasure"), "treasure is still there")
	wreck.lava_at(0.0)
	equal(burned.size(), 1, "lava at the wreck burns what is left")
	equal(burned[0], "plank", "the remaining supply is what lava destroyed")
	equal(wreck.take("plank"), false, "burned cargo cannot be taken")
	equal(wreck.take("hook spool"), false, "upgrades were already gone, so lava does not report them")

extends "res://tools/testing/test_case.gd"

const DT: float = 1.0 / 60.0


func after_each() -> void:
	Tune.restore()


func test_one_breach_sinks_an_untouched_ship_in_fifty_seconds() -> void:
	var hull: Hull = Hull.new()
	hull.hit(0.0, 1)
	var ticks_to_sunk: int = 0
	var guard: int = 0
	while not hull.sunk and guard < 4000:
		guard += 1
		ticks_to_sunk += 1
		hull.step(DT, false)
	check(hull.sunk, "one open breach sinks the ship")
	var seconds: float = float(ticks_to_sunk) * DT
	near(seconds, 50.0, DT, "sinks in 50 seconds, within a tick")


func test_one_breach_and_the_pump_drops_pressure_six_a_second_and_not_below_zero() -> void:
	var hull: Hull = Hull.new()
	hull.hit(60.0, 1)
	near(hull.pressure, 60.0, 0.0001, "starting pressure")
	for i: int in 60:
		hull.step(DT, true)
	near(hull.pressure, 54.0, 0.05, "one second of pumping with one breach")
	check(not hull.sunk, "pumping keeps a 60-pressure ship up")
	var empty: Hull = Hull.new()
	empty.hit(1.0, 1)
	for i: int in 120:
		empty.step(DT, true)
	near(empty.pressure, 0.0, 0.0001, "pumping never takes pressure below zero")
	check(empty.pressure >= 0.0, "pressure stays at or above zero")
	check(not empty.sunk, "an emptied hull is still afloat")


func test_a_patch_takes_five_seconds_and_stopping_halfway_starts_it_over() -> void:
	var hull: Hull = Hull.new()
	hull.hit(0.0, 1)
	var patch_ticks: int = int(round(Tune.number("hull.patch_seconds") / DT))
	var finished_early: bool = false
	for i: int in patch_ticks - 1:
		if hull.patch(DT):
			finished_early = true
	check(not finished_early, "a patch is not done before five seconds")
	check(hull.patch(DT), "a patch finishes on the five-second tick")
	equal(hull.breaches, 0, "the finished patch closes one breach")

	var stopped: Hull = Hull.new()
	stopped.hit(0.0, 1)
	var half: int = patch_ticks / 2
	for i: int in half:
		check(not stopped.patch(DT), "halfway is not a finished patch")
		stopped.step(DT, false)
	stopped.step(DT, false)
	var restarted: bool = false
	for i: int in patch_ticks - 1:
		if stopped.patch(DT):
			restarted = true
	check(not restarted, "after stopping, four more seconds do not finish the patch")
	check(stopped.patch(DT), "a full five seconds after the stop finishes the patch")
	equal(stopped.breaches, 0, "the restarted patch still closes the breach")


func test_reaching_one_hundred_on_the_same_tick_a_patch_finishes_still_sinks() -> void:
	var hull: Hull = Hull.new()
	hull.hit(0.0, 1)
	hull.pressure = Tune.number("hull.sunk") - Tune.number("hull.breach_rate") * DT
	var patch_ticks: int = int(round(Tune.number("hull.patch_seconds") / DT))
	for i: int in patch_ticks - 1:
		check(not hull.patch(DT), "patch still open before the last tick")
	hull.step(DT, false)
	hull.patch(DT)
	check(hull.sunk, "the ship sinks even though a patch finishes on that tick")
	check(hull.pressure >= Tune.number("hull.sunk"), "pressure has reached the sunk mark")


func test_nothing_changes_after_it_has_sunk() -> void:
	var hull: Hull = Hull.new()
	hull.hit(Tune.number("hull.sunk"), 2)
	check(hull.sunk, "a 100-pressure hit sinks the ship")
	var pressure: float = hull.pressure
	var holes: int = hull.breaches
	var downs: int = 0
	var warnings: int = 0
	hull.went_down.connect(func() -> void: downs += 1)
	hull.warned.connect(func() -> void: warnings += 1)
	hull.step(1.0, true)
	hull.hit(40.0, 4)
	check(not hull.patch(Tune.number("hull.patch_seconds")), "a sunk hull does not finish a patch")
	equal(hull.sunk, true, "still sunk")
	equal(hull.pressure, pressure, "pressure frozen")
	equal(hull.breaches, holes, "breaches frozen")
	equal(downs, 0, "went_down does not fire again")
	equal(warnings, 0, "warned does not fire after the sinking")

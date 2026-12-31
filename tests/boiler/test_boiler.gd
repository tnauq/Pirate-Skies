extends "res://tools/testing/test_case.gd"

const DT: float = 1.0 / 60.0


func after_each() -> void:
	Tune.restore()


func test_from_full_fall_the_ship_stops_twenty_eight_metres_after_restore() -> void:
	var boiler: Boiler = Boiler.new()
	_reach_full_fall(boiler)
	boiler.restore()
	var dropped: float = _fall_until_stopped(boiler)
	near(dropped, 28.0, 0.3, "metres dropped after restore from full fall")
	near(boiler.step(DT), 0.0, 0.001, "no more fall once it has stopped")


func test_one_boost_lifts_a_stopped_ship_twenty_eight_metres() -> void:
	var boiler: Boiler = Boiler.new()
	check(boiler.boost(1), "a stopped ship with a can can boost")
	var lift: float = 0.0
	var guard: int = 0
	while guard < 2000:
		guard += 1
		var speed: float = boiler.step(DT)
		if speed <= 0.0:
			break
		lift += speed * DT
	near(lift, 28.0, 0.3, "metres one boost lifts a stopped ship")
	near(boiler.step(DT), 0.0, 0.001, "boost ends on its own")


func test_whistle_at_fifty_six_alarm_at_thirty_five_only_while_falling() -> void:
	var boiler: Boiler = Boiler.new()
	equal(boiler.warning(20.0), 0, "quiet when not falling, even close to the ground")
	_reach_full_fall(boiler)
	equal(boiler.warning(56.0), 1, "whistle starts at 56 m")
	equal(boiler.warning(56.1), 0, "quiet above 56 m")
	equal(boiler.warning(35.1), 1, "still the whistle just above 35 m")
	equal(boiler.warning(35.0), 2, "alarm starts at 35 m")
	equal(boiler.warning(10.0), 2, "alarm stays on closer than 35 m")


func test_restore_after_the_whistle_clears_the_ground_at_1_9_and_not_at_2_2() -> void:
	var after_19: float = _gap_after_whistle_delay(1.9)
	var after_22: float = _gap_after_whistle_delay(2.2)
	check(after_19 > 0.0, "restore 1.9 s after the whistle stops above the ground, gap %.3f" % after_19)
	check(after_22 <= 0.0, "restore 2.2 s after the whistle does not stop above the ground, gap %.3f" % after_22)


func test_a_refused_boost_changes_nothing() -> void:
	var idle: Boiler = Boiler.new()
	var idle_speed: float = idle.step(0.0)
	var idle_fallen: float = idle.fallen
	equal(idle.boost(0), false, "no cans, power on")
	equal(idle.step(0.0), idle_speed, "idle speed after a refused boost")
	equal(idle.fallen, idle_fallen, "idle fallen after a refused boost")
	near(idle.step(DT), 0.0, 0.001, "still no lift after a refused boost")

	var cut: Boiler = Boiler.new()
	_reach_full_fall(cut)
	var cut_speed: float = cut.step(0.0)
	var cut_fallen: float = cut.fallen
	equal(cut.boost(3), false, "cans ready, but no power")
	equal(cut.step(0.0), cut_speed, "fall speed after a refused boost")
	equal(cut.fallen, cut_fallen, "fallen after a refused boost")
	near(cut.step(DT), cut_speed, 0.001, "still falling the same way")

	var rising: Boiler = Boiler.new()
	check(rising.boost(2), "first can starts a boost")
	var rise: float = rising.step(DT)
	var rise_fallen: float = rising.fallen
	equal(rising.boost(0), false, "no cans left for a second boost")
	near(rising.step(DT), rise, 0.001, "an ongoing boost is not cancelled")
	equal(rising.fallen, rise_fallen, "fallen stays put during a refused second boost")


func _reach_full_fall(boiler: Boiler) -> void:
	boiler.cut()
	var fall: float = Tune.number("boiler.fall_speed")
	var guard: int = 0
	while boiler.step(0.0) > -fall + 0.001 and guard < 2000:
		guard += 1
		boiler.step(DT)


func _fall_until_stopped(boiler: Boiler) -> float:
	var dropped: float = 0.0
	var guard: int = 0
	while guard < 4000:
		guard += 1
		var speed: float = boiler.step(DT)
		if speed >= 0.0:
			break
		dropped += -speed * DT
	return dropped


func _gap_after_whistle_delay(delay: float) -> float:
	var boiler: Boiler = Boiler.new()
	_reach_full_fall(boiler)
	var gap: float = 56.0
	var waited: float = 0.0
	while waited + DT <= delay:
		gap += boiler.step(DT) * DT
		waited += DT
	boiler.restore()
	gap -= _fall_until_stopped(boiler)
	return gap

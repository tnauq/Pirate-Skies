extends "res://tools/testing/test_case.gd"

const DT: float = 1.0 / 60.0


func after_each() -> void:
	Tune.restore()


func test_a_hit_after_sixty_nine_metres_is_not_hot_and_seventy_one_is() -> void:
	var ram: HotRam = HotRam.new()
	check(not ram.glowing(69.0), "69 m is not past ram.hot_after")
	check(ram.glowing(71.0), "71 m is past ram.hot_after")
	var cool_above: Hull = Hull.new()
	var cool_below: Hull = Hull.new()
	ram.strike(cool_above, cool_below, 69.0, "cool", true)
	equal(cool_below.breaches, 0, "a 69 m hit opens no breaches below")
	near(cool_below.pressure, 0.0, 0.0001, "a 69 m hit adds no pressure below")
	equal(cool_above.breaches, 0, "a 69 m hit opens no breach on the diver")
	var hot_above: Hull = Hull.new()
	var hot_below: Hull = Hull.new()
	ram.strike(hot_above, hot_below, 71.0, "hot", true)
	equal(hot_below.breaches, int(Tune.number("ram.breaches")), "a 71 m hit opens three breaches below")
	near(hot_below.pressure, Tune.number("ram.pressure"), 0.0001, "a 71 m hit adds 60 pressure below")
	equal(hot_above.breaches, int(Tune.number("ram.own_breaches")), "a 71 m hit opens one breach on the diver")


func test_a_hot_hit_counts_once_while_touching_and_again_after_they_part() -> void:
	var ram: HotRam = HotRam.new()
	var above: Hull = Hull.new()
	var below: Hull = Hull.new()
	ram.strike(above, below, 71.0, "pair", true)
	equal(below.breaches, 3, "first contact opens three below")
	equal(above.breaches, 1, "first contact opens one on the diver")
	near(below.pressure, 60.0, 0.0001, "first contact adds 60 pressure")
	for i: int in 300:
		ram.strike(above, below, 71.0, "pair", true)
	equal(below.breaches, 3, "five seconds of contact does not add more breaches below")
	equal(above.breaches, 1, "five seconds of contact does not add more on the diver")
	near(below.pressure, 60.0, 0.0001, "five seconds of contact does not add more pressure")
	ram.strike(above, below, 71.0, "pair", false)
	ram.strike(above, below, 71.0, "pair", true)
	equal(below.breaches, 6, "a second contact after they part hits again below")
	equal(above.breaches, 2, "a second contact after they part hits the diver again")
	check(below.sunk, "the second 60-pressure hit takes the ship to the sunk mark")
	near(below.pressure, Tune.number("hull.sunk"), 0.0001, "pressure stops at the sunk mark")


func test_alone_on_an_untouched_ship_pump_then_patch_saves_and_patch_only_sinks() -> void:
	var saved: Hull = _untouched_after_hot_ram()
	_pump_then_patch_alone(saved)
	check(not saved.sunk, "pumping first then patching saves an untouched ship")
	equal(saved.breaches, 0, "the saved ship has no open breaches")
	var lost: Hull = _untouched_after_hot_ram()
	_patch_all_alone(lost)
	check(lost.sunk, "patching all three without pumping sinks it")


func test_one_open_breach_for_a_second_needs_two_people() -> void:
	var start: Hull = Hull.new()
	start.hit(0.0, 1)
	for i: int in 60:
		start.step(DT, false)
	var ram: HotRam = HotRam.new()
	var orders: Array[String] = ["patch", "pump_then_patch", "alternate"]
	for order: String in orders:
		var below: Hull = Hull.new()
		below.hit(start.pressure, start.breaches)
		ram.strike(Hull.new(), below, 71.0, order, true)
		_work_alone(below, order)
		check(below.sunk, "one person doing %s does not save a ship that already leaked for a second" % order)
	var crew: Hull = Hull.new()
	crew.hit(start.pressure, start.breaches)
	ram.strike(Hull.new(), crew, 71.0, "crew", true)
	_one_pumps_while_another_patches(crew)
	check(not crew.sunk, "one pumping while another patches saves it")
	equal(crew.breaches, 0, "the two-person crew closed every breach")


func test_forty_pressure_sinks_at_once() -> void:
	var above: Hull = Hull.new()
	var below: Hull = Hull.new()
	below.hit(40.0, 0)
	HotRam.new().strike(above, below, 71.0, "forty", true)
	check(below.sunk, "a hot hit at 40 pressure sinks the ship at once")
	near(below.pressure, Tune.number("hull.sunk"), 0.0001, "pressure is at the sunk mark")


func test_the_vent_shrieks_from_the_first_moment_of_the_drop() -> void:
	var ram: HotRam = HotRam.new()
	check(ram.shrieking(true), "power cut shrieks even before the keel is hot")
	check(not ram.glowing(0.0), "the keel is not hot at the first moment")
	check(not ram.shrieking(false), "power on is quiet")


func _untouched_after_hot_ram() -> Hull:
	var below: Hull = Hull.new()
	HotRam.new().strike(Hull.new(), below, 71.0, "fresh", true)
	return below


func _pump_then_patch_alone(hull: Hull) -> void:
	var guard: int = 0
	while not hull.sunk and hull.pressure > 0.0 and guard < 4000:
		guard += 1
		hull.step(DT, true)
	_patch_all_alone(hull)


func _patch_all_alone(hull: Hull) -> void:
	var guard: int = 0
	while not hull.sunk and hull.breaches > 0 and guard < 4000:
		guard += 1
		hull.step(DT, false)
		hull.patch(DT)


func _work_alone(hull: Hull, order: String) -> void:
	match order:
		"patch":
			_patch_all_alone(hull)
		"pump_then_patch":
			_pump_then_patch_alone(hull)
		"alternate":
			var guard: int = 0
			while not hull.sunk and hull.breaches > 0 and guard < 8000:
				guard += 1
				var pump_ticks: int = int(round(Tune.number("hull.patch_seconds") / DT))
				for i: int in pump_ticks:
					if hull.sunk:
						return
					hull.step(DT, true)
				for i: int in pump_ticks:
					if hull.sunk or hull.breaches < 1:
						return
					hull.step(DT, false)
					hull.patch(DT)


func _one_pumps_while_another_patches(hull: Hull) -> void:
	var guard: int = 0
	while not hull.sunk and hull.breaches > 0 and guard < 4000:
		guard += 1
		hull.step(DT, true)
		hull.patch(DT)

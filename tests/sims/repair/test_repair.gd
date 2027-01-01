extends "res://tools/testing/test_case.gd"

const DT: float = 1.0 / 60.0


func after_each() -> void:
	Tune.restore()


func test_lone_captain_saves_an_untouched_ship_after_a_hot_ram() -> void:
	var below: Hull = Hull.new()
	HotRam.new().strike(Hull.new(), below, 71.0, "fresh", true)
	equal(below.breaches, 3, "a hot ram opens three breaches")
	near(below.pressure, 60.0, 0.0001, "a hot ram adds 60 pressure")
	var sim: RepairSim = RepairSim.new()
	var saved_pump: RepairSim.Outcome = sim.play(1, below.pressure, below.breaches, RepairSim.ORDER_PUMP_THEN_PATCH)
	check(saved_pump.saved, "pumping before patching saves an untouched ship")
	var best: RepairSim.Outcome = sim.best(1, below.pressure, below.breaches)
	check(best.saved, "the best one-person order also saves an untouched ship")
	check(best.seconds > 0.0, "the save takes some time")


func test_one_open_breach_then_a_hot_ram_needs_two_people() -> void:
	var start: Hull = Hull.new()
	start.hit(0.0, 1)
	start.step(1.0, false)
	var below: Hull = Hull.new()
	below.hit(start.pressure, start.breaches)
	HotRam.new().strike(Hull.new(), below, 71.0, "leaked", true)
	equal(below.breaches, 4, "one old breach plus three from the ram")
	var sim: RepairSim = RepairSim.new()
	var alone: RepairSim.Outcome = sim.best(1, below.pressure, below.breaches)
	check(not alone.saved, "a lone captain cannot save after one leaked breach and a hot ram")
	var crew: RepairSim.Outcome = sim.best(2, below.pressure, below.breaches)
	check(crew.saved, "a crew of two still can")
	check(crew.seconds > 0.0, "the two-person save takes some time")


func test_forty_pressure_or_more_sinks_at_once() -> void:
	var sim: RepairSim = RepairSim.new()
	for start_pressure: float in [40.0, 45.0, 60.0]:
		var below: Hull = Hull.new()
		below.hit(start_pressure, 0)
		HotRam.new().strike(Hull.new(), below, 71.0, "p-%.0f" % start_pressure, true)
		check(below.sunk, "a hot ram at %.0f pressure sinks at once" % start_pressure)
		var one: RepairSim.Outcome = sim.best(1, below.pressure, below.breaches)
		check(not one.saved, "one person cannot raise a ship already sunk at %.0f" % start_pressure)
		var two: RepairSim.Outcome = sim.best(2, below.pressure, below.breaches)
		check(not two.saved, "two people cannot raise a ship already sunk at %.0f" % start_pressure)
		near(one.seconds, 0.0, 0.0001, "an instant sink takes no repair time at %.0f" % start_pressure)


func test_grid_covers_zero_to_four_breaches_and_pressure_in_steps_of_five() -> void:
	var sim: RepairSim = RepairSim.new()
	var rows: Array[RepairSim.Outcome] = sim.grid(1)
	equal(rows.size(), 5 * 13, "crew of one: 0..4 breaches times 0..60 by 5")
	rows = sim.grid(2)
	equal(rows.size(), 5 * 13, "crew of two: 0..4 breaches times 0..60 by 5")
	var seen: Dictionary = {}
	for row: RepairSim.Outcome in rows:
		seen["%d-%.0f" % [row.breaches, row.pressure]] = true
		check(row.crew == 2, "grid(2) marks crew size two")
	check(seen.has("0-0"), "includes 0 breaches at 0 pressure")
	check(seen.has("4-60"), "includes 4 breaches at 60 pressure")
	check(seen.has("3-25"), "includes a mid-grid cell")
	check(not seen.has("5-0"), "does not include 5 breaches")
	check(not seen.has("0-61"), "does not include 61 pressure")


func test_one_more_breach_turns_a_sure_save_into_a_sure_loss() -> void:
	var sim: RepairSim = RepairSim.new()
	var one: Array[RepairSim.Outcome] = sim.grid(1)
	var loss_at_four: bool = false
	var save_at_three: bool = false
	for row: RepairSim.Outcome in one:
		if row.pressure == 60.0 and row.breaches == 3:
			save_at_three = row.saved
		if row.pressure == 60.0 and row.breaches == 4:
			loss_at_four = not row.saved
	check(save_at_three, "at 60 pressure, 3 breaches is a save for one person")
	check(loss_at_four, "at 60 pressure, 4 breaches is a loss for one person")
	var two: Array[RepairSim.Outcome] = sim.grid(2)
	for row: RepairSim.Outcome in two:
		if row.pressure == 60.0 and row.breaches == 4:
			check(row.saved, "two people still save 60 pressure and 4 breaches")

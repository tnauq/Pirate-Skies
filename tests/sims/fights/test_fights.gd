extends "res://tools/testing/test_case.gd"

func test_same_seed_same_table() -> void:
	var sim := FightSim.new()
	var a: FightSim.Outcome = sim.run_row(5, 50.0, 1, 120.0, 42)
	var b: FightSim.Outcome = sim.run_row(5, 50.0, 1, 120.0, 42)
	equal(a.higher_sinks, b.higher_sinks, "higher sinks")
	equal(a.lower_sinks, b.lower_sinks, "lower sinks")
	equal(a.escapes, b.escapes, "escapes")
	equal(a.timeouts, b.timeouts, "timeouts")

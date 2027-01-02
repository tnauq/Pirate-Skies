extends "res://tools/testing/test_case.gd"

func test_same_seed_gives_the_same_table_twice() -> void:
	var sim: RamSim = RamSim.new()
	var first: Array[float] = sim.shares(42, 10)
	var second: Array[float] = sim.shares(42, 10)
	equal(first.size(), second.size(), "tables have the same length")
	for i: int in first.size():
		near(first[i], second[i], 0.0001, "share %d matches" % i)

extends SceneTree
## Prints the share of hot rams that the ship below got away from.
## tools/sim.sh ram [count]  — default 4000 per reaction time.

func _initialize() -> void:
	var count: int = 4000
	if OS.get_cmdline_user_args().size() > 0:
		count = int(OS.get_cmdline_user_args()[0])
	var sim: RamSim = RamSim.new()
	var shares: Array[float] = sim.shares(1, count)
	print("Reaction time (s) | Got away")
	for i: int in RamSim.REACTIONS.size():
		print("%16.1f | %6.1f%%" % [RamSim.REACTIONS[i], shares[i] * 100.0])
	quit()

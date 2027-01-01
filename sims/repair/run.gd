extends SceneTree
## Prints the repair grid. tools/sim.sh repair [count] — count is unused.

func _initialize() -> void:
	var sim: RepairSim = RepairSim.new()
	_print_table(1, sim.grid(1))
	print()
	_print_table(2, sim.grid(2))
	quit()


func _print_table(crew: int, rows: Array[RepairSim.Outcome]) -> void:
	print("Crew of %d. Cell is seconds to save, or loss." % crew)
	var header: String = "b\\p"
	var p: float = 0.0
	while p <= 60.0001:
		header += " %5.0f" % p
		p += 5.0
	print(header)
	var b: int = 0
	while b <= 4:
		var line: String = "%3d" % b
		for row: RepairSim.Outcome in rows:
			if row.breaches == b:
				if row.saved:
					line += " %5.1f" % row.seconds
				else:
					line += "  loss"
		print(line)
		b += 1

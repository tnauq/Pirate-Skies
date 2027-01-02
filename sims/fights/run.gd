extends SceneTree
## tools/sim.sh fights 1000 — prints the GDD table columns for each setup.

func _initialize() -> void:
	var count: int = 1000
	if OS.get_cmdline_user_args().size() > 0:
		count = int(OS.get_cmdline_user_args()[0])
	var sim := FightSim.new()
	print("Setup | Higher sinks | Lower sinks | Escapes | Timeouts")
	var rows: Array = [
		["Solo, 50 m gap, 120 m range", 50.0, 1, 120.0, 29],
		["Solo, 50 m gap, 350 m range", 50.0, 1, 350.0, 30],
		["Crews of two, 50 m gap, 120 m range", 50.0, 2, 120.0, 31]
	]
	for row: Array in rows:
		var out: FightSim.Outcome = sim.run_row(count, row[1], row[2], row[3], row[4])
		print("%s | %d | %d | %d | %d" % [row[0], out.higher_sinks, out.lower_sinks, out.escapes, out.timeouts])
	quit()

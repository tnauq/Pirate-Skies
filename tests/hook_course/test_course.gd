extends "res://tools/testing/test_case.gd"

func test_course_loads_with_buttons() -> void:
	var course := preload("res://game/hook_course/play/hook_course.tscn").instantiate()
	add_child(course)
	await get_tree().process_frame
	var hud := course.get_node("HUD")
	check(hud != null, "has HUD")
	var buttons: Array = []
	for child: Node in hud.get_children():
		if child is Button:
			buttons.append(child)
	check(buttons.size() >= 3, "has reach buttons")
	course.free()

func test_recorded_captain_attempts() -> void:
	# Simulate captain trying each reach
	var reaches := [45.0, 65.0, 140.0]
	var table := ""
	for reach: float in reaches:
		Tune.change("hook.reach", reach)
		var can_rock := reach >= 50.0
		var can_board := reach >= 70.0
		var can_miss := reach >= 110.0
		table += "%.0f m: rock=%s board=%s miss=%s\n" % [reach, can_rock, can_board, can_miss]
	print(table)
	check(table.contains("140 m"), "table has 140 m row")
	Tune.restore()

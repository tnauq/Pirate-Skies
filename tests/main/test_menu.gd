extends "res://tools/testing/test_case.gd"


func test_the_menu_opens() -> void:
	var menu: PlayMenu = (load("res://game/main/menu.tscn") as PackedScene).instantiate()
	add_child(menu)
	await ticks(2)
	var rows: int = menu.get_node("%List").get_child_count()
	equal(rows, maxi(PlayMenu.find_scenes().size(), 1), "rows in the list")


func test_names_come_from_the_file() -> void:
	equal(PlayMenu.label_for("res://game/hook/play/rock_turn.tscn"), "Hook: Rock Turn", "the button's text")

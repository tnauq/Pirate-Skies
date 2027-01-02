extends "res://tools/testing/test_case.gd"


func after_each() -> void:
	_wipe()


func test_only_gold_cosmetics_and_discoveries_are_kept_and_upgrades_and_cargo_never_are() -> void:
	var first: SaveFile = SaveFile.new()
	first.gold = 120
	first.add_cosmetic("red scarf")
	first.add_discovery("Windspire")
	check(first.write(), "the first write lands")
	var raw: String = FileAccess.get_file_as_string(SaveFile.PATH)
	check(raw.contains("\"gold\""), "gold is written")
	check(raw.contains("red scarf"), "cosmetics are written")
	check(raw.contains("Windspire"), "discoveries are written")
	check(not raw.contains("upgrade"), "upgrades are not written")
	check(not raw.contains("cargo"), "cargo is not written")
	check(not raw.contains("hook spool"), "a fitted upgrade name is not written")
	check(not raw.contains("chest"), "a cargo name is not written")
	_plant({
		"version": SaveFile.VERSION,
		"gold": 40,
		"cosmetics": ["brass goggles"],
		"discoveries": ["Hidden Dock"],
		"upgrades": ["hook spool"],
		"cargo": ["chest"],
	})
	var loaded: SaveFile = SaveFile.new()
	check(loaded.read(), "a file with extra keys still opens")
	equal(loaded.gold, 40, "banked gold comes back")
	check(loaded.has_cosmetic("brass goggles"), "cosmetics come back")
	check(loaded.has_discovery("Hidden Dock"), "discoveries come back")
	check(not loaded.has_cosmetic("hook spool"), "an upgrade is not treated as a cosmetic")
	check(not loaded.has_discovery("chest"), "cargo is not treated as a discovery")
	check(loaded.write(), "rewriting drops the extra keys")
	var again: String = FileAccess.get_file_as_string(SaveFile.PATH)
	check(not again.contains("upgrades"), "upgrades stay off the disk")
	check(not again.contains("cargo"), "cargo stays off the disk")
	check(not again.contains("hook spool"), "the planted upgrade is gone")
	check(not again.contains("chest"), "the planted cargo is gone")


func test_a_damaged_or_half_written_file_is_set_aside_and_the_last_good_one_is_used() -> void:
	var first: SaveFile = SaveFile.new()
	first.gold = 80
	first.add_cosmetic("sky tattoo")
	first.add_discovery("Foundry")
	check(first.write(), "the good file is written")
	var second: SaveFile = SaveFile.new()
	check(second.read(), "the good file opens")
	second.gold = 250
	check(second.write(), "a later write becomes the last good file")
	_write_raw(SaveFile.PATH, "{\"gold\": 9")
	var recovered: SaveFile = SaveFile.new()
	check(recovered.read(), "the last good file is used after the damage")
	equal(recovered.gold, 250, "gold comes from the last good file")
	check(recovered.has_cosmetic("sky tattoo"), "cosmetics come from the last good file")
	check(recovered.has_discovery("Foundry"), "discoveries come from the last good file")
	check(FileAccess.file_exists(SaveFile.DAMAGED_PATH), "the half-written file was set aside")
	var aside: String = FileAccess.get_file_as_string(SaveFile.DAMAGED_PATH)
	equal(aside, "{\"gold\": 9", "the set-aside file is the damaged one")
	check(FileAccess.file_exists(SaveFile.PATH), "a readable current file is put back")


func test_a_file_from_an_older_version_still_opens() -> void:
	_write_raw(SaveFile.PATH, "{\"gold\": 90}")
	var old: SaveFile = SaveFile.new()
	check(old.read(), "a file with no version still opens")
	equal(old.gold, 90, "gold from the old shape")
	equal(old.cosmetics.size(), 0, "missing cosmetics become an empty list")
	equal(old.discoveries.size(), 0, "missing discoveries become an empty list")
	_plant({"banked": 15, "cosmetics": ["old hat"]})
	var older: SaveFile = SaveFile.new()
	check(older.read(), "a file that called gold banked still opens")
	equal(older.gold, 15, "banked gold is read as gold")
	check(older.has_cosmetic("old hat"), "cosmetics from the older file")


func _plant(data: Dictionary) -> void:
	_write_raw(SaveFile.PATH, JSON.stringify(data))


func _write_raw(path: String, text: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	check(file != null, "could open %s" % path)
	if file == null:
		return
	file.store_string(text)
	file.flush()
	file.close()


func _wipe() -> void:
	for path: String in [SaveFile.PATH, SaveFile.TEMP_PATH, SaveFile.GOOD_PATH, SaveFile.DAMAGED_PATH]:
		DirAccess.remove_absolute(path)

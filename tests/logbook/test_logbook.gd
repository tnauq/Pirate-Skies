extends "res://tools/testing/test_case.gd"

const SCENE := "res://game/logbook/play/logbook.tscn"
const LONG_NAME := "The Long Brass Weathercock Of The High Cloud Market Spire And The Forgotten Bell"


func after_each() -> void:
	DirAccess.remove_absolute(LogBook.PATH)
	DirAccess.remove_absolute(LogBook.PATH + ".tmp")


func test_it_keeps_the_last_200_entries_newest_first() -> void:
	var book: LogBook = LogBook.new()
	book.found("Windspire")
	book.sold("bell clapper")
	book.lost("weather vane")
	equal(book.count(), 3, "three lines")
	equal(str(book.entries()[0]["kind"]), LogBook.LOST, "newest first")
	equal(str(book.entries()[0]["name"]), "weather vane", "the loss is on top")
	equal(str(book.entries()[2]["name"]), "Windspire", "the first find is last")
	for i: int in 200:
		book.found("place %d" % i)
	equal(book.count(), LogBook.LIMIT, "only 200 stay")
	equal(str(book.entries()[0]["name"]), "place 199", "the newest find is first")
	var names: PackedStringArray = PackedStringArray()
	for line: Dictionary in book.entries():
		names.append(str(line["name"]))
	check(not names.has("Windspire"), "the oldest find dropped off")
	check(not names.has("weather vane"), "the oldest loss dropped off")
	check(names.has("place 0"), "the 200th newest is still there")
	check(book.write(), "the book writes")
	var later: LogBook = LogBook.new()
	check(later.read(), "a new book reads the file")
	equal(later.count(), LogBook.LIMIT, "the file still holds 200")
	equal(str(later.entries()[0]["name"]), "place 199", "newest first after a restart")


func test_long_names_do_not_run_off_the_page_at_the_largest_text_size() -> void:
	var book: LogBook = LogBook.new()
	book.found(LONG_NAME)
	book.write()
	var scene: Control = (load(SCENE) as PackedScene).instantiate()
	add_child(scene)
	scene.size = Vector2(844, 390)
	await ticks(2)
	equal(int(scene.get("LARGE")), 28, "the page uses the large type")
	var title: Label = scene.find_child("Title", true, false)
	check(title != null, "the page has a title")
	if title != null:
		equal(title.get_theme_font_size("font_size"), 28, "title is large")
		check(title.size.x <= 844.0, "title stays on the page")
	var line: Label = scene.find_child("Line0", true, false)
	check(line != null, "the first line is on the page")
	if line != null:
		equal(line.get_theme_font_size("font_size"), 28, "the entry is large")
		equal(line.autowrap_mode, TextServer.AUTOWRAP_WORD_SMART, "long names wrap")
		check(line.text.contains(LONG_NAME) or line.text.contains("Weathercock"), "the long name is on the page")
		await ticks(2)
		check(line.size.x <= 812.0, "the wrapped line is no wider than the page, got %.1f" % line.size.x)
		check(line.position.x + line.size.x <= 844.0, "the line does not run off the right edge")
		check(line.position.y + line.size.y <= 390.0, "the line does not run off the bottom")

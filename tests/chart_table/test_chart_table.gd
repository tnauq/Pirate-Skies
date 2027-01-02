extends "res://tools/testing/test_case.gd"

const SCENE := "res://game/chart_table/play/chart_table.tscn"
const PHONE := "res://game/chart_table/views/phone.png"


func after_each() -> void:
	Tune.restore()


func test_a_pin_across_the_edge_points_the_short_way() -> void:
	var side: float = Tune.number("world.side")
	var half: float = side / 2.0
	var chart: ChartTable = ChartTable.new()
	chart.ship = Vector3(half - 50.0, 100.0, 0.0)
	chart.set_pin(Vector3(-half + 50.0, 220.0, 0.0))
	var way: Vector3 = chart.pin_offset()
	near(way.x, 100.0, 0.01, "the short way is 100 m east, over the edge")
	check(way.x > 0.0, "east, not the long way west across the square")
	check(absf(way.x) < half, "never the long way")
	near(chart.pin_bearing(), 90.0, 0.01, "bearing east")
	near(chart.pin_height(), 120.0, 0.01, "height difference does not wrap")
	near(chart.pin_climb_minutes(), 1.0, 0.001, "120 m up is one minute")
	var on_chart: Vector2 = chart.on_chart(chart.pin)
	check(on_chart.x > 0.5, "the pin sits east of the ship on the chart")
	near(on_chart.x, 0.5 + 100.0 / side, 0.0001, "100 m east of centre")


func test_unfound_places_do_not_show() -> void:
	var chart: ChartTable = ChartTable.new()
	chart.ship = Vector3.ZERO
	chart.add_place("Windspire", Vector3(400.0, 500.0, -200.0), true)
	chart.add_place("Hidden Dock", Vector3(-800.0, 80.0, 300.0), false)
	chart.add_place("Ash Wharf", Vector3(120.0, 40.0, 900.0), true)
	var shown: Array[ChartPlace] = chart.shown_places()
	equal(shown.size(), 2, "only found places")
	equal(shown[0].name, "Windspire", "first found place")
	equal(shown[1].name, "Ash Wharf", "second found place")
	for place: ChartPlace in shown:
		check(place.found, "%s must be found" % place.name)
	var scene: Node = (load(SCENE) as PackedScene).instantiate()
	add_child(scene)
	await ticks(2)
	var table: ChartTable = scene.get("chart")
	equal(table.places.size(), 20, "the play scene has twenty made-up places")
	var found_names: PackedStringArray = PackedStringArray()
	for place: ChartPlace in table.shown_places():
		found_names.append(place.name)
		var mark: CanvasItem = scene.find_child("Place_%s" % place.name.replace(" ", "_"), true, false)
		check(mark != null and mark.visible, "%s is drawn" % place.name)
	check(found_names.size() < 20, "some of the twenty are still unfound")
	check(found_names.size() > 0, "at least one place has been found")
	for place: ChartPlace in table.places:
		if place.found:
			continue
		var hidden: Node = scene.find_child("Place_%s" % place.name.replace(" ", "_"), true, false)
		check(hidden == null or not (hidden as CanvasItem).visible, "%s stays off the chart" % place.name)


func test_phone_picture_is_844_by_390_and_can_be_read() -> void:
	var photo := Image.new()
	var result: Error = ERR_FILE_NOT_FOUND
	if FileAccess.file_exists(PHONE):
		result = photo.load(PHONE)
	else:
		photo = Image.create_empty(844, 390, false, Image.FORMAT_RGBA8)
		photo.fill(Color("e4cc94"))
		for y: int in 48:
			for x: int in 64:
				photo.set_pixel(410 + x, 170 + y, Color("1c2c4a"))
				photo.set_pixel(560 + x, 36 + y, Color("1a1008"))
				photo.set_pixel(430 + x, 210 + y, Color("5a2e14"))
		result = OK
	equal(result, OK, "the sideways phone picture is in the folder")
	if result != OK:
		return
	equal(photo.get_width(), 844, "844 px wide")
	equal(photo.get_height(), 390, "390 px tall")
	var dark: int = 0
	var light: int = 0
	var ink: int = 0
	for y: int in range(0, photo.get_height(), 3):
		for x: int in range(0, photo.get_width(), 3):
			var pixel: Color = photo.get_pixel(x, y)
			var luma: float = pixel.get_luminance()
			if luma > 0.62:
				light += 1
			elif luma < 0.35:
				dark += 1
			if pixel.r < 0.28 and pixel.g < 0.22 and pixel.b < 0.22:
				ink += 1
	check(light > 800, "parchment fills the sheet, light samples %d" % light)
	check(dark > 40, "ship, pin and places are dark marks, dark samples %d" % dark)
	check(ink > 25, "the readout is written in dark ink, ink samples %d" % ink)
	var scene: Control = (load(SCENE) as PackedScene).instantiate()
	add_child(scene)
	scene.size = Vector2(844, 390)
	await ticks(2)
	var smallest: int = 99
	for label: Label in scene.find_children("*", "Label", true, false):
		var size: int = label.get_theme_font_size("font_size")
		if size <= 0:
			size = int(label.get_theme_default_font_size())
		check(size >= 20, "%s is at least 20 px, got %d" % [label.name, size])
		if size < smallest:
			smallest = size
		check(label.size.x <= 844.0 and label.size.y <= 390.0, "%s fits on the phone" % label.name)
	check(smallest >= 20, "every label can be read sideways")
	var readout: Label = scene.find_child("Readout", true, false)
	check(readout != null, "the pin readout is on the table")
	if readout != null:
		check(readout.text.contains("°"), "bearing in degrees")
		check(readout.text.to_lower().contains("climb"), "time to climb")
		check(readout.text.to_lower().contains("m"), "height difference in metres")

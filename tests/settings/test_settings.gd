extends "res://tools/testing/test_case.gd"

const SCENE := "res://game/settings/play/settings.tscn"
const PHONE := "res://game/settings/views/phone.png"


func after_each() -> void:
	DirAccess.remove_absolute(Settings.PATH)
	DirAccess.remove_absolute(Settings.TEMP_PATH)


func test_every_setting_is_still_there_after_a_restart() -> void:
	var first: Settings = Settings.new()
	first.sound_volume = 0.25
	first.music_volume = 0.5
	first.look_speed = 1.5
	first.tilt_with_ship = false
	first.steady_horizon = false
	first.text_size = 2
	first.left_handed = true
	check(first.write(), "the file is written")
	var again: Settings = Settings.new()
	check(again.read(), "a new copy reads the file")
	near(again.sound_volume, 0.25, 0.001, "sound volume")
	near(again.music_volume, 0.5, 0.001, "music volume")
	near(again.look_speed, 1.5, 0.001, "look speed")
	equal(again.tilt_with_ship, false, "tilt with the ship")
	equal(again.steady_horizon, false, "steady horizon on the line")
	equal(again.text_size, 2, "text size")
	equal(again.left_handed, true, "left-handed touch")
	equal(again.text_pixels(), 28, "largest type is 28 px")


func test_it_works_by_touch_alone_and_by_keyboard_alone() -> void:
	var scene: Control = (load(SCENE) as PackedScene).instantiate()
	add_child(scene)
	await ticks(2)
	scene.set("selected", 0)
	scene.call("nudge", -1)
	scene.call("nudge", -1)
	near(float(scene.get("slot").sound_volume), 0.5, 0.001, "keyboard left drops sound")
	scene.call("tap", 0)
	near(float(scene.get("slot").sound_volume), 0.75, 0.001, "a touch on the sound row raises it")
	scene.call("tap", 3)
	equal(bool(scene.get("slot").tilt_with_ship), false, "touch flips tilt")
	scene.call("move", 1)
	scene.call("nudge", 1)
	equal(bool(scene.get("slot").steady_horizon), false, "keyboard flips the horizon row")
	scene.call("tap", 6)
	equal(bool(scene.get("slot").left_handed), true, "touch sets left-handed")
	var stored: Settings = Settings.new()
	check(stored.read(), "each change was written")
	equal(stored.left_handed, true, "the touch change is on disk")
	equal(stored.tilt_with_ship, false, "the earlier touch change is on disk")


func test_phone_picture_is_844_by_390_at_the_largest_text_size() -> void:
	var scene: Control = (load(SCENE) as PackedScene).instantiate()
	add_child(scene)
	await ticks(1)
	scene.get("slot").text_size = 2
	scene.call("_paint")
	scene.size = Vector2(844, 390)
	await ticks(2)
	equal(int(scene.get("slot").text_pixels()), 28, "largest type")
	var readout: Label = scene.find_child("Readout", true, false)
	check(readout != null, "the title is on the sheet")
	if readout != null:
		equal(readout.get_theme_font_size("font_size"), 28, "title uses the large size")
		check(readout.size.x <= 844.0 and readout.size.y <= 390.0, "title fits the phone")
	for i: int in 7:
		var row: Button = scene.find_child("Row%d" % i, true, false)
		check(row != null, "row %d is on the sheet" % i)
		if row == null:
			continue
		equal(row.get_theme_font_size("font_size"), 28, "row %d uses the large size" % i)
		check(row.size.x <= 844.0, "row %d width fits" % i)
		check(row.position.y + row.size.y <= 390.0 + 1.0, "row %d stays on the phone" % i)
	var photo: Image = scene.call("picture") as Image
	if FileAccess.file_exists(PHONE):
		var disk := Image.new()
		check(disk.load(PHONE) == OK, "the sideways phone picture is in the folder")
		if disk.get_width() > 0:
			photo = disk
	equal(photo.get_width(), 844, "844 px wide")
	equal(photo.get_height(), 390, "390 px tall")
	var light: int = 0
	var dark: int = 0
	for y: int in range(0, photo.get_height(), 3):
		for x: int in range(0, photo.get_width(), 3):
			var pixel: Color = photo.get_pixel(x, y)
			if pixel.get_luminance() > 0.55:
				light += 1
			elif pixel.get_luminance() < 0.22:
				dark += 1
	check(dark > 200, "the sheet is a dark cabin wall, dark samples %d" % dark)
	check(light > 40, "labels are pale ink, light samples %d" % light)

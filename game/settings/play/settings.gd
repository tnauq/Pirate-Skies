extends Control
## Volumes, look, tilt, horizon, type size and handedness. Touch a row or use the arrows.

const ROWS: PackedStringArray = [
	"Sounds",
	"Music",
	"Look speed",
	"Tilt with the ship",
	"Steady horizon on the line",
	"Text size",
	"Left-handed touch",
]

var slot: Settings = Settings.new()
var selected: int = 0

var _readout: Label
var _rows: Array[Button] = []


func _ready() -> void:
	anchor_right = 1.0
	anchor_bottom = 1.0
	slot.read()
	_build()
	_paint()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if event.is_action("ui_down"):
		move(1)
	elif event.is_action("ui_up"):
		move(-1)
	elif event.is_action("ui_left"):
		nudge(-1)
	elif event.is_action("ui_right") or event.is_action("ui_accept"):
		nudge(1)
	else:
		return
	get_viewport().set_input_as_handled()


func move(delta: int) -> void:
	selected = posmod(selected + delta, ROWS.size())
	_paint()


func nudge(delta: int) -> void:
	match selected:
		0:
			slot.sound_volume = clampf(slot.sound_volume + float(delta) * 0.25, 0.0, 1.0)
		1:
			slot.music_volume = clampf(slot.music_volume + float(delta) * 0.25, 0.0, 1.0)
		2:
			slot.look_speed = _step_look(delta)
		3:
			slot.tilt_with_ship = not slot.tilt_with_ship
		4:
			slot.steady_horizon = not slot.steady_horizon
		5:
			slot.text_size = clampi(slot.text_size + delta, 0, Settings.TEXT_STEPS.size() - 1)
		6:
			slot.left_handed = not slot.left_handed
	slot.write()
	_paint()


func tap(index: int) -> void:
	selected = clampi(index, 0, ROWS.size() - 1)
	nudge(1)


func picture(width: int = 844, height: int = 390) -> Image:
	var photo: Image = Image.create_empty(width, height, false, Image.FORMAT_RGBA8)
	photo.fill(Color("1a1410"))
	var ink: Color = Color("f4e6c8")
	var mark: Color = Color("c45a28")
	_bar(photo, 16, 12, width - 32, 36, Color("2b2118"))
	_bar(photo, 24, 20, 220, 20, ink)
	var top: int = 56
	var row_h: int = int((height - 68) / float(ROWS.size()))
	for i: int in ROWS.size():
		var y: int = top + i * row_h
		var fill: Color = mark if i == selected else Color("2b2118")
		_bar(photo, 16, y, width - 32, row_h - 4, fill)
		_bar(photo, 28, y + 8, 180, 10, ink)
		_bar(photo, width - 160, y + 8, 110, 10, ink)
	return photo


func _step_look(delta: int) -> float:
	var at: int = 0
	for i: int in Settings.LOOK_STEPS.size():
		if is_equal_approx(slot.look_speed, Settings.LOOK_STEPS[i]):
			at = i
			break
	at = clampi(at + delta, 0, Settings.LOOK_STEPS.size() - 1)
	return Settings.LOOK_STEPS[at]


func _build() -> void:
	var sheet: ColorRect = ColorRect.new()
	sheet.color = Color("1a1410")
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(sheet)
	var root: VBoxContainer = VBoxContainer.new()
	root.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	root.offset_left = 8.0
	root.offset_top = 4.0
	root.offset_right = -8.0
	root.offset_bottom = -4.0
	root.add_theme_constant_override("separation", 2)
	add_child(root)
	_readout = Label.new()
	_readout.name = "Readout"
	_readout.autowrap_mode = TextServer.AUTOWRAP_OFF
	root.add_child(_readout)
	for i: int in ROWS.size():
		var row: Button = Button.new()
		row.name = "Row%d" % i
		row.size_flags_vertical = Control.SIZE_EXPAND_FILL
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.add_theme_constant_override(&"outline_size", 0)
		row.pressed.connect(tap.bind(i))
		root.add_child(row)
		_rows.append(row)


func _paint() -> void:
	var px: int = slot.text_pixels()
	_readout.add_theme_font_size_override(&"font_size", px)
	_readout.text = "Settings"
	for i: int in _rows.size():
		var row: Button = _rows[i]
		row.add_theme_font_size_override(&"font_size", px)
		row.text = "%s  %s" % [ROWS[i], _value(i)]
		row.modulate = Color("ffd7a0") if i == selected else Color.WHITE


func _value(index: int) -> String:
	match index:
		0:
			return "%d%%" % int(round(slot.sound_volume * 100.0))
		1:
			return "%d%%" % int(round(slot.music_volume * 100.0))
		2:
			return "%.1f" % slot.look_speed
		3:
			return "on" if slot.tilt_with_ship else "off"
		4:
			return "on" if slot.steady_horizon else "off"
		5:
			return "%d px" % slot.text_pixels()
		6:
			return "left" if slot.left_handed else "right"
	return ""


func _bar(photo: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	for py: int in h:
		for px: int in w:
			var xx: int = x + px
			var yy: int = y + py
			if xx >= 0 and yy >= 0 and xx < photo.get_width() and yy < photo.get_height():
				photo.set_pixel(xx, yy, color)

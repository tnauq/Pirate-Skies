extends Control
## Look down at the chart. Tap the map to drop a pin.

const PLACE_NAMES: PackedStringArray = [
	"Windspire", "Ash Wharf", "Caldera", "Bell Keep", "Mistfall",
	"Hook Reef", "Lantern Cay", "Basalt Stair", "Cloud Market", "Old Sluice",
	"Hidden Dock", "Black Buyer", "Temple Idol", "Observatory", "Spare Wreck",
	"Whale Rise", "Cast Iron", "Green Shelf", "South Spire", "North Bell",
]

var chart: ChartTable = ChartTable.new()

var _map: Control
var _readout: Label
var _marks: Dictionary = {}


func _ready() -> void:
	anchor_right = 1.0
	anchor_bottom = 1.0
	_fill_chart()
	_build()
	_redraw_marks()
	_write_pin()


func _fill_chart() -> void:
	var side: float = Tune.number("world.side")
	var half: float = side / 2.0
	chart.ship = Vector3(half - 80.0, 400.0, 120.0)
	var spots: Array[Vector3] = [
		Vector3(3200.0, 520.0, -4100.0),
		Vector3(-half + 140.0, 80.0, 200.0),
		Vector3(-2100.0, 40.0, 6400.0),
		Vector3(1800.0, 610.0, -2200.0),
		Vector3(-4200.0, 280.0, -3600.0),
		Vector3(6400.0, 90.0, 1800.0),
		Vector3(-700.0, 450.0, 2900.0),
		Vector3(900.0, 55.0, -7800.0),
		Vector3(-5600.0, 580.0, 400.0),
		Vector3(2500.0, 240.0, 5200.0),
		Vector3(1100.0, 70.0, -900.0),
		Vector3(-3300.0, 95.0, 1100.0),
		Vector3(4800.0, 310.0, -1500.0),
		Vector3(200.0, 890.0, -200.0),
		Vector3(-1500.0, 200.0, -4800.0),
		Vector3(7000.0, 360.0, 700.0),
		Vector3(-800.0, 50.0, 7600.0),
		Vector3(3600.0, 430.0, 2400.0),
		Vector3(half - 200.0, 500.0, -half + 180.0),
		Vector3(-half + 400.0, 540.0, half - 300.0),
	]
	# Twelve found, eight still off the chart.
	var found_at: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 16, 18]
	for i: int in PLACE_NAMES.size():
		chart.add_place(PLACE_NAMES[i], spots[i], i in found_at)
	chart.set_pin(Vector3(-half + 140.0, 520.0, 120.0))


func _build() -> void:
	var sheet := ColorRect.new()
	sheet.color = Color("e4cc94")
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(sheet)
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.add_theme_constant_override("separation", 12)
	row.offset_left = 10.0
	row.offset_top = 8.0
	row.offset_right = -10.0
	row.offset_bottom = -8.0
	add_child(row)
	_map = Control.new()
	_map.name = "Map"
	_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_map.mouse_filter = Control.MOUSE_FILTER_STOP
	_map.gui_input.connect(_on_map)
	row.add_child(_map)
	var paper := ColorRect.new()
	paper.color = Color("d7b56a")
	paper.set_anchors_preset(Control.PRESET_FULL_RECT)
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map.add_child(paper)
	var panel := VBoxContainer.new()
	panel.custom_minimum_size = Vector2(300, 0)
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(panel)
	var title := Label.new()
	title.name = "Title"
	title.text = "Chart table"
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color("1f140c"))
	panel.add_child(title)
	_readout = Label.new()
	_readout.name = "Readout"
	_readout.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_readout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_readout.add_theme_font_size_override("font_size", 22)
	_readout.add_theme_color_override("font_color", Color("1a1008"))
	panel.add_child(_readout)
	var hint := Label.new()
	hint.name = "Hint"
	hint.text = "Tap the map to move the pin."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 20)
	hint.add_theme_color_override("font_color", Color("3a2a18"))
	panel.add_child(hint)


func _on_map(event: InputEvent) -> void:
	var tap := event as InputEventScreenTouch
	var click := event as InputEventMouseButton
	var at := Vector2.ZERO
	var used := false
	if tap != null and tap.pressed:
		at = tap.position
		used = true
	elif click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		at = click.position
		used = true
	if not used or _map.size.x < 1.0 or _map.size.y < 1.0:
		return
	chart.set_pin(_world_from_chart(Vector2(at.x / _map.size.x, at.y / _map.size.y)))
	_redraw_marks()
	_write_pin()


func _world_from_chart(uv: Vector2) -> Vector3:
	var side: float = Tune.number("world.side")
	var way := Vector3((uv.x - 0.5) * side, 0.0, (uv.y - 0.5) * side)
	var at: Vector3 = chart.ship + way
	at.y = chart.pin.y if chart.pinned else chart.ship.y
	return at


func _redraw_marks() -> void:
	for node: Node in _marks.values():
		node.queue_free()
	_marks.clear()
	for place: ChartPlace in chart.shown_places():
		_dot("Place_%s" % place.name.replace(" ", "_"), chart.on_chart(place.at), Color("5a2e14"), 9.0)
	_dot("Ship", chart.on_chart(chart.ship), Color("1c2c4a"), 14.0)
	if chart.pinned:
		_dot("Pin", chart.on_chart(chart.pin), Color("a01c14"), 12.0)


func _dot(id: String, uv: Vector2, color: Color, radius: float) -> void:
	var mark := ColorRect.new()
	mark.name = id
	mark.color = color
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.custom_minimum_size = Vector2(radius * 2.0, radius * 2.0)
	mark.size = mark.custom_minimum_size
	_map.add_child(mark)
	_marks[id] = mark
	_place_dot(mark, uv)


func _place_dot(mark: Control, uv: Vector2) -> void:
	mark.position = Vector2(uv.x * _map.size.x, uv.y * _map.size.y) - mark.size * 0.5


func _write_pin() -> void:
	if not chart.pinned:
		_readout.text = "No pin."
		return
	var way: Vector3 = chart.pin_offset()
	var rise: float = chart.pin_height()
	var climb: float = chart.pin_climb_minutes()
	var east: String = "E %.0f m" % way.x if way.x >= 0.0 else "W %.0f m" % absf(way.x)
	var north: String = "S %.0f m" % way.z if way.z >= 0.0 else "N %.0f m" % absf(way.z)
	var height: String = "+%.0f m" % rise if rise >= 0.0 else "%.0f m" % rise
	_readout.text = "Pin\nNearest copy\n%s\n%s\nBearing %.0f°\nHeight %s\nClimb %.1f min" % [
		east, north, chart.pin_bearing(), height, climb,
	]


func _physics_process(_delta: float) -> void:
	if _map == null:
		return
	for id: String in _marks:
		var mark: Control = _marks[id]
		if id == "Ship":
			_place_dot(mark, chart.on_chart(chart.ship))
		elif id == "Pin":
			_place_dot(mark, chart.on_chart(chart.pin))
		else:
			var key: String = id.trim_prefix("Place_").replace("_", " ")
			for place: ChartPlace in chart.shown_places():
				if place.name == key:
					_place_dot(mark, chart.on_chart(place.at))
					break

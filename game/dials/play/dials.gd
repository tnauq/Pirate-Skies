extends Control
## Six station faces. Tap or press Enter to move every needle.

var faces: Array[Dial] = []

var _shots: Array[TextureRect] = []
var _labels: Array[Label] = []
var _phase: float = 0.0


func _ready() -> void:
	anchor_right = 1.0
	anchor_bottom = 1.0
	for kind: int in Dial.Kind.size():
		var face: Dial = Dial.new(kind as Dial.Kind)
		faces.append(face)
	_layout()
	_set_demo(0.0)
	_paint()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or (event is InputEventScreenTouch and event.pressed):
		_phase += 1.0
		_set_demo(_phase)
		_paint()
		get_viewport().set_input_as_handled()


func _physics_process(dt: float) -> void:
	var wind: Dial = faces[Dial.Kind.WIND]
	var compass: Dial = faces[Dial.Kind.COMPASS]
	compass.turn_toward(fposmod(compass.amount + 20.0 * dt, 360.0))
	wind.turn_toward(fposmod(wind.amount - 12.0 * dt, 360.0))
	_paint()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_phase += 1.0
		_set_demo(_phase)
		_paint()


func _set_demo(step: float) -> void:
	var t: float = fposmod(step, 3.0)
	var frac: float = 0.0 if t < 1.0 else (0.5 if t < 2.0 else 1.0)
	faces[Dial.Kind.HEIGHT].set_amount(frac * Dial.HEIGHT_TOP)
	faces[Dial.Kind.SPEED].set_amount(frac * Tune.number("ship.cruise") * 2.0)
	faces[Dial.Kind.FUEL].set_amount(frac)
	faces[Dial.Kind.PRESSURE].set_amount(frac * Tune.number("hull.sunk"))
	if step <= 0.0:
		faces[Dial.Kind.COMPASS].amount = 350.0
		faces[Dial.Kind.COMPASS].needle = 350.0
		faces[Dial.Kind.WIND].amount = 10.0
		faces[Dial.Kind.WIND].needle = 10.0
	faces[Dial.Kind.COMPASS].turn_toward(10.0 if frac > 0.0 else 350.0)
	faces[Dial.Kind.WIND].turn_toward(350.0 if frac > 0.0 else 10.0)


func _layout() -> void:
	var sheet: ColorRect = ColorRect.new()
	sheet.color = Color("1a1612")
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(sheet)
	var grid: GridContainer = GridContainer.new()
	grid.columns = 3
	grid.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	grid.offset_left = 8.0
	grid.offset_top = 8.0
	grid.offset_right = -8.0
	grid.offset_bottom = -8.0
	add_child(grid)
	for face: Dial in faces:
		var cell: VBoxContainer = VBoxContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var title: Label = Label.new()
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override(&"font_size", 18)
		_labels.append(title)
		cell.add_child(title)
		var shot: TextureRect = TextureRect.new()
		shot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		shot.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_shots.append(shot)
		cell.add_child(shot)
		grid.add_child(cell)


func _paint() -> void:
	for i: int in faces.size():
		var face: Dial = faces[i]
		_labels[i].text = face.title()
		if face.kind == Dial.Kind.HEIGHT:
			_labels[i].text = "%s · %s" % [face.title(), face.zone()]
		var photo: Image = face.picture(300)
		_shots[i].texture = ImageTexture.create_from_image(photo)

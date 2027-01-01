extends Control
## Page through finds, sales and losses. Tap or use left and right.

const PER_PAGE: int = 8
const LARGE: int = 28
const PAGE_W: float = 844.0
const PAGE_H: float = 390.0

var book: LogBook = LogBook.new()
var page: int = 0

var _title: Label
var _rows: Array[Label] = []


func _ready() -> void:
	anchor_right = 1.0
	anchor_bottom = 1.0
	book.read()
	if book.count() == 0:
		_seed()
	_build()
	_paint()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_right") or event.is_action_pressed("ui_accept"):
		turn(1)
	elif event.is_action_pressed("ui_left"):
		turn(-1)
	else:
		return
	get_viewport().set_input_as_handled()


func turn(delta: int) -> void:
	var pages: int = page_count()
	if pages < 1:
		page = 0
		_paint()
		return
	page = posmod(page + delta, pages)
	_paint()


func page_count() -> int:
	return int(ceil(float(book.count()) / float(PER_PAGE)))


func tap() -> void:
	turn(1)


func _seed() -> void:
	book.found("Windspire")
	book.sold("bell clapper")
	book.lost("weather vane")
	book.found("The Long Brass Weathercock Of The High Cloud Market Spire")
	book.write()


func _build() -> void:
	var sheet: ColorRect = ColorRect.new()
	sheet.color = Color("e4d2a8")
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(sheet)
	var root: VBoxContainer = VBoxContainer.new()
	root.name = "Page"
	root.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	root.offset_left = 16.0
	root.offset_top = 8.0
	root.offset_right = -16.0
	root.offset_bottom = -8.0
	root.add_theme_constant_override("separation", 4)
	add_child(root)
	_title = Label.new()
	_title.name = "Title"
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title.add_theme_font_size_override(&"font_size", LARGE)
	_title.add_theme_color_override(&"font_color", Color("1a1008"))
	root.add_child(_title)
	for i: int in PER_PAGE:
		var row: Label = Label.new()
		row.name = "Line%d" % i
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_theme_font_size_override(&"font_size", LARGE)
		row.add_theme_color_override(&"font_color", Color("1a1008"))
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		root.add_child(row)
		_rows.append(row)
	var next: Button = Button.new()
	next.name = "Next"
	next.text = "Next page"
	next.custom_minimum_size = Vector2(0.0, 48.0)
	next.pressed.connect(tap)
	root.add_child(next)


func _paint() -> void:
	var pages: int = maxi(page_count(), 1)
	_title.text = "Log  %d / %d" % [page + 1, pages]
	var start: int = page * PER_PAGE
	for i: int in PER_PAGE:
		var index: int = start + i
		_rows[i].text = book.line_text(index) if index < book.count() else ""

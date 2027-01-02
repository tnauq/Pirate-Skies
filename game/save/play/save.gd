extends Control
## Bank gold, keep a look and a find, then write and read the file.

var slot: SaveFile = SaveFile.new()

var _readout: Label


func _ready() -> void:
	anchor_right = 1.0
	anchor_bottom = 1.0
	var root: VBoxContainer = VBoxContainer.new()
	root.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 10)
	add_child(root)
	_readout = Label.new()
	_readout.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(_readout)
	_button(root, "Bank 50 gold", _bank)
	_button(root, "Keep red scarf", _scarf)
	_button(root, "Find Windspire", _find)
	_button(root, "Write file", _write)
	_button(root, "Read file", _read)
	_write_out()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_bank()
		get_viewport().set_input_as_handled()


func _button(root: VBoxContainer, title: String, action: Callable) -> void:
	var row: Button = Button.new()
	row.text = title
	row.custom_minimum_size = Vector2(0.0, 56.0)
	row.pressed.connect(action)
	root.add_child(row)


func _bank() -> void:
	slot.bank(50)
	_write_out()


func _scarf() -> void:
	slot.add_cosmetic("red scarf")
	_write_out()


func _find() -> void:
	slot.add_discovery("Windspire")
	_write_out()


func _write() -> void:
	slot.write()
	_write_out()


func _read() -> void:
	slot = SaveFile.new()
	slot.read()
	_write_out()


func _write_out() -> void:
	var looks: String = ", ".join(slot.cosmetics) if slot.cosmetics.size() > 0 else "none"
	var finds: String = ", ".join(slot.discoveries) if slot.discoveries.size() > 0 else "none"
	_readout.text = "Gold %d\nLooks %s\nFinds %s\nUpgrades and cargo are never written." % [slot.gold, looks, finds]

extends Control
## Tap Fight, Patch or Boost to spend one, Restock to take an outpost crate.

var ship: Supplies = Supplies.new()

var _readout: Label


func _ready() -> void:
	anchor_right = 1.0
	anchor_bottom = 1.0
	var root: VBoxContainer = VBoxContainer.new()
	root.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 12)
	add_child(root)
	_readout = Label.new()
	_readout.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(_readout)
	_button(root, "Fight", _on_fight)
	_button(root, "Patch", _on_patch)
	_button(root, "Boost", _on_boost)
	_button(root, "Restock at outpost", _on_restock)
	_write()


func _button(root: VBoxContainer, title: String, action: Callable) -> void:
	var row: Button = Button.new()
	row.text = title
	row.custom_minimum_size = Vector2(0.0, 56.0)
	row.pressed.connect(action)
	root.add_child(row)


func _on_fight() -> void:
	ship.fight()
	_write()


func _on_patch() -> void:
	ship.patch()
	_write()


func _on_boost() -> void:
	ship.boost()
	_write()


func _on_restock() -> void:
	ship.restock_at_outpost()
	_write()


func _write() -> void:
	_readout.text = "Balls %d / %d\nPlanks %d / %d\nFuel cans %d / %d" % [
		ship.count("cannonball"), ship.cap("cannonball"),
		ship.count("plank"), ship.cap("plank"),
		ship.count("fuel can"), ship.cap("fuel can"),
	]

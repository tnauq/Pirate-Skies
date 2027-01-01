extends Control
## Tap an upgrade to bolt it on or pull it off. Sink and Log off clear the lot.

var ship: Upgrades = Upgrades.new()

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
	for name: String in ship.names():
		var row: Button = Button.new()
		row.text = name
		row.custom_minimum_size = Vector2(0.0, 56.0)
		row.pressed.connect(_toggle.bind(name))
		root.add_child(row)
	var sink: Button = Button.new()
	sink.text = "Sink"
	sink.custom_minimum_size = Vector2(0.0, 56.0)
	sink.pressed.connect(_on_sink)
	root.add_child(sink)
	var leave: Button = Button.new()
	leave.text = "Log off"
	leave.custom_minimum_size = Vector2(0.0, 56.0)
	leave.pressed.connect(_on_log_off)
	root.add_child(leave)
	_write()


func _toggle(name: String) -> void:
	if ship.is_fitted(name):
		ship.lose(name)
	else:
		ship.fit(name)
	_write()


func _on_sink() -> void:
	ship.sink()
	_write()


func _on_log_off() -> void:
	ship.log_off()
	_write()


func _write() -> void:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("Fitted: %s" % (", ".join(ship.fitted()) if ship.fitted().size() > 0 else "none"))
	for name: String in ship.names():
		var key: String = ship.tune_name(name)
		lines.append("%s  %s = %.2f" % [name, key, ship.number(key)])
	_readout.text = "\n".join(lines)

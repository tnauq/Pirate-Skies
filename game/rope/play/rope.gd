extends Node3D

const Line := preload("../line.gd")
var slack := Line.new()
var tight := Line.new()

func _ready() -> void:
	var sky := Environment.new()
	sky.background_mode = Environment.BG_COLOR
	sky.background_color = Color("24445b")
	$Camera.environment = sky
	for x: int in [-41,-5,5,41]:
		var foot := Vector3(x,-14,-61.5)
		for band: Array in [[0,18,1.25,"142838"],[15,16,1.55,"bd7342"],[17,18,1.55,"ffd477"],[11,12,1.55,"b96a39"],[0,2,2.4,"102331"]]:
			Line.bar(self,foot+Vector3.UP*float(band[0]),foot+Vector3.UP*float(band[1]),band[2],Color(band[3]))
	slack.track(Vector3(-41,0,-60),Vector3(-5,0,-60),42)
	tight.track(Vector3(5,0,-60),Vector3(41,0,-60),36)
	add_child(slack)
	add_child(tight)
	var ui := CanvasLayer.new()
	add_child(ui)
	var label := Label.new()
	label.text = "SLACK                 •   60 m   •                 TIGHT"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",32)
	ui.add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	label.position.y = 90
	var row := HBoxContainer.new()
	ui.add_child(row)
	row.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	row.grow_horizontal = Control.GROW_DIRECTION_BOTH
	row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	row.offset_bottom = -48
	row.add_theme_constant_override("separation",24)
	for action: String in ["Fire at hull","Cut both"]:
		var button := Button.new()
		button.text = action
		button.custom_minimum_size = Vector2(245,96)
		button.add_theme_font_size_override("font_size",30)
		button.pressed.connect(fire if action == "Fire at hull" else cut)
		row.add_child(button)

func fire() -> void:
	slack.launch(slack.bow,slack.hold,42)
	tight.launch(tight.bow,tight.hold,36,true)

func cut() -> void:
	slack.sever()
	tight.sever()

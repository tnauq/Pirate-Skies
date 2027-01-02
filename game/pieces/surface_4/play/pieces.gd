extends Node3D
## Three surface pieces in a row. Tap to step through five seeds.

const SEEDS: PackedInt32Array = [1, 2, 3, 4, 5]
const VENT := preload("res://game/pieces/surface_4/magma_vent.gd")
const ARCH := preload("res://game/pieces/surface_4/cracked_arch.gd")
const FLUE := preload("res://game/pieces/surface_4/covered_flue.gd")

var _index: int = 0
var _tray: Node3D


func _ready() -> void:
	var camera := Camera3D.new()
	camera.name = "Camera"
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 16.0
	camera.rotation_degrees = Vector3(-22.0, 28.0, 0.0)
	camera.position = camera.basis.z * 20.0
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("e35939")
	add_child(camera)
	_tray = Node3D.new()
	_tray.name = "Tray"
	add_child(_tray)
	_show()


func _unhandled_input(event: InputEvent) -> void:
	if (event is InputEventScreenTouch and event.pressed) or event.is_action_pressed("ui_accept"):
		_index = (_index + 1) % SEEDS.size()
		_show()


func _show() -> void:
	for child: Node in _tray.get_children():
		child.queue_free()
	var seed: int = SEEDS[_index]
	var vent: StaticBody3D = VENT.new().build(seed)
	vent.position = Vector3(-6.0, 0.0, 0.0)
	_tray.add_child(vent)
	var arch: StaticBody3D = ARCH.new().build(seed)
	arch.position = Vector3(0.0, 0.0, 0.0)
	_tray.add_child(arch)
	var flue: StaticBody3D = FLUE.new().build(seed)
	flue.position = Vector3(6.0, 0.0, 0.0)
	_tray.add_child(flue)

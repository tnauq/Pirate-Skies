extends Node3D
## Three troposphere water pieces in a row. Tap to step through five seeds.

const SEEDS: PackedInt32Array = [1, 2, 3, 4, 5]
const FALL := preload("res://game/pieces/troposphere_2/waterfall.gd")
const POOL := preload("res://game/pieces/troposphere_2/pool.gd")
const STONES := preload("res://game/pieces/troposphere_2/stepping_stones.gd")

var _index: int = 0
var _tray: Node3D


func _ready() -> void:
	var camera := Camera3D.new()
	camera.name = "Camera"
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 14.0
	camera.rotation_degrees = Vector3(-22.0, 28.0, 0.0)
	camera.position = camera.basis.z * 20.0
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("5bc3bb")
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
	var fall: StaticBody3D = FALL.new().build(seed)
	fall.position = Vector3(-6.0, 0.6, 0.0)
	_tray.add_child(fall)
	var pool: StaticBody3D = POOL.new().build(seed)
	pool.position = Vector3(0.0, 0.0, 0.0)
	_tray.add_child(pool)
	var stones: StaticBody3D = STONES.new().build(seed)
	stones.position = Vector3(6.0, 0.0, 0.0)
	_tray.add_child(stones)

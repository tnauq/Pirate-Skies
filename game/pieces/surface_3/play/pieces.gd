extends Node3D
## Three surface pieces in a row. Tap to step through five seeds.

const SEEDS: PackedInt32Array = [1, 2, 3, 4, 5]
const DOCK := preload("res://game/pieces/surface_3/chain_dock.gd")
const HEAP := preload("res://game/pieces/surface_3/slag_heap.gd")
const STAND := preload("res://game/pieces/surface_3/crucible_stand.gd")

var _index: int = 0
var _tray: Node3D


func _ready() -> void:
	var camera := Camera3D.new()
	camera.name = "Camera"
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 16.0
	camera.rotation_degrees = Vector3(-20.0, 30.0, 0.0)
	camera.position = camera.basis.z * 22.0
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("3d2a3a")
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
	var dock: StaticBody3D = DOCK.new().build(seed)
	dock.position = Vector3(-7.0, 0.0, 0.0)
	_tray.add_child(dock)
	var heap: StaticBody3D = HEAP.new().build(seed)
	heap.position = Vector3(0.0, 0.0, 0.0)
	_tray.add_child(heap)
	var stand: StaticBody3D = STAND.new().build(seed)
	stand.position = Vector3(7.0, 0.0, 0.0)
	_tray.add_child(stand)

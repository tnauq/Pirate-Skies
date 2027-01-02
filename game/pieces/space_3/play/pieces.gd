extends Node3D
## Three space station pieces in a row. Tap to step through five seeds.

const SEEDS: PackedInt32Array = [1, 2, 3, 4, 5]
const CORRIDOR := preload("res://game/pieces/space_3/station_corridor.gd")
const HATCH := preload("res://game/pieces/space_3/hatch.gd")
const RING := preload("res://game/pieces/space_3/broken_ring.gd")

var _index: int = 0
var _tray: Node3D


func _ready() -> void:
	var camera := Camera3D.new()
	camera.name = "Camera"
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 16.0
	camera.rotation_degrees = Vector3(-22.0, 28.0, 0.0)
	camera.position = camera.basis.z * 22.0
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("322153")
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
	var corridor: StaticBody3D = CORRIDOR.new().build(seed)
	corridor.position = Vector3(-6.0, 0.0, 0.0)
	_tray.add_child(corridor)
	var hatch: StaticBody3D = HATCH.new().build(seed)
	hatch.position = Vector3(0.0, 1.2, 0.0)
	_tray.add_child(hatch)
	var ring: StaticBody3D = RING.new().build(seed)
	ring.position = Vector3(6.0, 0.0, 0.0)
	_tray.add_child(ring)

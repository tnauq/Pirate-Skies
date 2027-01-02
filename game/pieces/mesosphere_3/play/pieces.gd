extends Node3D
## Three mesosphere castle pieces in a row. Tap to step through five seeds.

const SEEDS: PackedInt32Array = [1, 2, 3, 4, 5]
const WALL := preload("res://game/pieces/mesosphere_3/castle_wall.gd")
const TOWER := preload("res://game/pieces/mesosphere_3/corner_tower.gd")
const GATE := preload("res://game/pieces/mesosphere_3/gate.gd")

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
	camera.environment.background_color = Color("73c8ed")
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
	var wall: StaticBody3D = WALL.new().build(seed)
	wall.position = Vector3(-7.0, 0.0, 0.0)
	_tray.add_child(wall)
	var tower: StaticBody3D = TOWER.new().build(seed)
	tower.position = Vector3(0.0, 0.0, 0.0)
	_tray.add_child(tower)
	var gate: StaticBody3D = GATE.new().build(seed)
	gate.position = Vector3(7.0, 0.0, 0.0)
	_tray.add_child(gate)

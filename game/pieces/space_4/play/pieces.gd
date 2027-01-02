extends Node3D
## Three space pieces in a row. Tap to step through five seeds.

const SEEDS: PackedInt32Array = [1, 2, 3, 4, 5]
const DOME := preload("res://game/pieces/space_4/observatory_dome.gd")
const SCOPE := preload("res://game/pieces/space_4/telescope.gd")
const POST := preload("res://game/pieces/space_4/anchor_post.gd")

var _index: int = 0
var _tray: Node3D


func _ready() -> void:
	var camera := Camera3D.new()
	camera.name = "Camera"
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 18.0
	camera.rotation_degrees = Vector3(-22.0, 28.0, 0.0)
	camera.position = camera.basis.z * 22.0
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("1a0d2e")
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
	var dome: StaticBody3D = DOME.new().build(seed)
	dome.position = Vector3(-7.0, 0.0, 0.0)
	_tray.add_child(dome)
	var scope: StaticBody3D = SCOPE.new().build(seed)
	scope.position = Vector3(0.0, 0.0, 0.0)
	_tray.add_child(scope)
	var post: StaticBody3D = POST.new().build(seed)
	post.position = Vector3(7.0, 0.0, 0.0)
	_tray.add_child(post)

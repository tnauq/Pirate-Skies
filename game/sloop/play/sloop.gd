extends Node3D

const FOCUS := Vector3(0,-2.35,0)
var camera: Camera3D
var angle := 0.4
var distant := false

func _ready() -> void:
	camera = Camera3D.new()
	add_child(preload("../sloop.tscn").instantiate())
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("619ed1")
	camera.fov = 60
	add_child(camera)
	place_camera()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed or event.is_action_pressed("ui_accept"):
		distant = not distant
		place_camera()

func _process(delta: float) -> void:
	if not distant:
		angle += delta * 0.16
		place_camera()

func place_camera() -> void:
	var offset := Vector3(-300,0,0) if distant else Vector3(-34,5,0).rotated(Vector3.UP,angle)
	camera.position = FOCUS + offset
	camera.look_at(FOCUS)

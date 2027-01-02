extends Node3D
## Far look at a seeded shower, then a close pass over the craters.

var shower: MeteorShower
var camera: Camera3D
var view: int = 0


func _ready() -> void:
	shower = MeteorShower.new()
	shower.name = "Shower"
	add_child(shower)
	shower.plan(17)
	shower.advance(MeteorShower.GLOW_SECONDS + 0.5)
	camera = Camera3D.new()
	camera.name = "Camera"
	camera.fov = 40.0
	camera.far = 4000.0
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("0b1020")
	add_child(camera)
	_look()


func _unhandled_input(event: InputEvent) -> void:
	if (event is InputEventScreenTouch and event.pressed) or event.is_action_pressed("ui_accept"):
		view = (view + 1) % 3
		if view == 2:
			for i: int in shower.strikes.size():
				shower.salvage(i)
		_look()


func _look() -> void:
	var aim: Vector3 = shower.center()
	if view == 0:
		camera.position = Vector3(aim.x, aim.y + 90.0, aim.z + 1000.0)
	elif view == 1:
		camera.position = aim + Vector3(55.0, 28.0, 70.0)
	else:
		camera.position = aim + Vector3(-30.0, 18.0, 40.0)
	camera.look_at(aim)

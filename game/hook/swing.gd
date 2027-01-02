extends "res://game/main/first_flight.gd"

var mount := preload("res://game/hook/bow_mount.gd").new()
var held := "Hook"
var started := false

func _ready() -> void:
	super()
	_column(Vector3(54,86,10),7,9,86,"443145")
	for i: int in 10:
		var edge := Vector3.RIGHT.rotated(Vector3.UP,i*TAU/10)
		var peak := 33.0+(i*17)%33
		_column(Vector3(54,peak,10)+edge*8,2.2,4.5,peak,"543346",6)
	_column(Vector3(55,90,10),4,6,5,"684041",7)
	camera.position = Vector3(0,1.8,-7.4)
	camera.rotation = Vector3(0,PI/2,0)
	add_child(mount)
	$HUD/Trim.hide()
	$HUD/Sail.hide()
	_layout()
	_labels()

func _layout() -> void:
	super()
	$HUD/Wheel.position.x = (get_viewport().get_visible_rect().size.x-$HUD/Wheel.size.x)/2
	$HUD/Height.text = "Reset"
	$HUD/Height.size.x = 200
	$HUD/Height.position.x = get_viewport().get_visible_rect().size.x-254

func _labels() -> void:
	$HUD/Wheel.text = mount.prompt()
	$HUD/Height.text = "Reset"
	info.text += "     "+("Drag to aim" if not started else mount.notice if mount.remaining>0 else "Bow")

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		if $HUD/Height.get_global_rect().has_point(event.position):
			get_tree().reload_current_scene()
			return
		if $HUD/Wheel.get_global_rect().has_point(event.position):
			_fire()
			return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			_fire()
		elif event.keycode == KEY_R:
			get_tree().reload_current_scene()
		elif event.keycode == KEY_C and mount.rope.target:
			mount.detach(true)
		return
	if event is InputEventScreenDrag:
		camera.rotation.y = wrapf(camera.rotation.y-event.relative.x*0.004,-PI,PI)
		camera.rotation.x = clampf(camera.rotation.x-event.relative.y*0.004,-1.4,1.4)

func _fire() -> void:
	started = true
	helm.length = 1
	mount.trigger()

func _physics_process(dt: float) -> void:
	elapsed += dt
	var before := ship.position
	ShipSim.step(ship,helm,Wind.at(ship.position,elapsed),dt)
	mount.tick(before,dt)
	_sync()
	_labels()

extends Node3D
## Hook course: one layout, three reaches. Rock turn, moving ship board, missed approach.
## Buttons set reach; results screen compares the three runs.

const REACHES := [45.0, 65.0, 140.0]
var current_reach := 140.0
var ship := ShipState.new()
var helm := ShipInput.new()
var results: Dictionary = {}  # reach -> {rock: bool, board: bool, miss: bool, time: float}
var start_time := 0.0
var rock: StaticBody3D
var moving_ship: Node3D
var far_target: StaticBody3D
var hud: CanvasLayer
var buttons: Array[Button] = []
var results_label: Label
var info: Label

func _ready() -> void:
	_setup_world()
	_setup_hud()
	_reset_run()

func _setup_world() -> void:
	# Sky and ground similar to other courses
	var sky := preload("res://game/sky/sky_dome.gd").new()
	add_child(sky)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-44, -35, 0)
	add_child(sun)
	# Rock for turn, ~50 m ahead
	rock = StaticBody3D.new()
	var rock_mesh := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.height = 20
	cyl.top_radius = 5
	cyl.bottom_radius = 8
	rock_mesh.mesh = cyl
	rock_mesh.position.y = 10
	rock.add_child(rock_mesh)
	var rock_shape := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.height = 20
	shape.radius = 6
	rock_shape.shape = shape
	rock_shape.position.y = 10
	rock.add_child(rock_shape)
	rock.position = Vector3(0, 0, -55)
	add_child(rock)
	rock.set_meta("hookable", true)
	# Moving ship for boarding, crosses at ~80 m
	moving_ship = Node3D.new()
	var ship_mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(12, 6, 20)
	ship_mesh.mesh = box
	moving_ship.add_child(ship_mesh)
	var ship_body := StaticBody3D.new()
	var ship_shape := CollisionShape3D.new()
	var sshape := BoxShape3D.new()
	sshape.size = Vector3(12, 6, 20)
	ship_shape.shape = sshape
	ship_body.add_child(ship_shape)
	moving_ship.add_child(ship_body)
	moving_ship.position = Vector3(-40, 10, -80)
	moving_ship.set_meta("hook_mass", 2.0)
	moving_ship.set_meta("hook_velocity", Vector3(4, 0, 0))
	add_child(moving_ship)
	# Far target for missed approach, 120 m away
	far_target = StaticBody3D.new()
	var far_mesh := MeshInstance3D.new()
	var far_cyl := CylinderMesh.new()
	far_cyl.height = 15
	far_cyl.top_radius = 4
	far_cyl.bottom_radius = 6
	far_mesh.mesh = far_cyl
	far_mesh.position.y = 7.5
	far_target.add_child(far_mesh)
	var far_shape := CollisionShape3D.new()
	var fshape := CylinderShape3D.new()
	fshape.height = 15
	fshape.radius = 5
	far_shape.shape = fshape
	far_shape.position.y = 7.5
	far_target.add_child(far_shape)
	far_target.position = Vector3(0, 0, -120)
	add_child(far_target)
	# Player ship visual (simple)
	var player := MeshInstance3D.new()
	var pbox := BoxMesh.new()
	pbox.size = Vector3(8, 4, 16)
	player.mesh = pbox
	player.position = Vector3(0, 2, 0)
	add_child(player)
	# Camera
	var cam := Camera3D.new()
	cam.position = Vector3(0, 3, 8)
	cam.current = true
	add_child(cam)

func _setup_hud() -> void:
	hud = CanvasLayer.new()
	hud.name = "HUD"
	add_child(hud)
	info = Label.new()
	info.text = "Hook Course - select reach, then fire at rock / ship / far"
	info.position = Vector2(20, 20)
	hud.add_child(info)
	var y := 80.0
	for r: float in REACHES:
		var btn := Button.new()
		btn.text = "%.0f m" % r
		btn.position = Vector2(20, y)
		btn.size = Vector2(120, 40)
		btn.pressed.connect(_set_reach.bind(r))
		hud.add_child(btn)
		buttons.append(btn)
		y += 50
	var compare := Button.new()
	compare.text = "Compare runs"
	compare.position = Vector2(20, y + 20)
	compare.pressed.connect(_show_results)
	hud.add_child(compare)
	results_label = Label.new()
	results_label.position = Vector2(200, 80)
	results_label.size = Vector2(400, 300)
	results_label.visible = false
	hud.add_child(results_label)
	var fire := Button.new()
	fire.text = "Fire Hook"
	fire.position = Vector2(20, 400)
	fire.pressed.connect(_try_fire)
	hud.add_child(fire)

func _set_reach(r: float) -> void:
	current_reach = r
	Tune.change("hook.reach", r)
	info.text = "Reach set to %.0f m. Fly and fire." % r
	_reset_run()

func _reset_run() -> void:
	ship.position = Vector3(0, 10, 0)
	ship.heading = 0
	ship.speed = 8
	start_time = Time.get_ticks_msec() / 1000.0
	# Reset moving ship
	moving_ship.position = Vector3(-40, 10, -80)

func _try_fire() -> void:
	# Simple ray from camera or bow
	var origin := Vector3(0, 3, 0)  # approximate bow
	var dir := -Vector3.FORWARD  # looking -Z
	var reach := Tune.number("hook.reach")
	var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * reach)
	var space := get_world_3d().direct_space_state
	var hit := space.intersect_ray(query)
	var part := "none"
	if not hit.is_empty():
		var body: Node = hit.collider
		if body == rock:
			part = "rock"
		elif body.get_parent() == moving_ship or body == moving_ship:
			part = "board"
		elif body == far_target:
			part = "miss"
	_record(part)

func _record(part: String) -> void:
	if not results.has(current_reach):
		results[current_reach] = {"rock": false, "board": false, "miss": false, "time": 0.0}
	if part != "none":
		results[current_reach][part] = true
	results[current_reach]["time"] = Time.get_ticks_msec() / 1000.0 - start_time
	info.text = "Hit %s at %.0f m" % [part, current_reach]

func _show_results() -> void:
	var text := "Results:\n"
	for r: float in REACHES:
		var res: Dictionary = results.get(r, {"rock": false, "board": false, "miss": false, "time": 0})
		text += "%.0f m: rock=%s board=%s miss=%s time=%.1f\n" % [r, res.rock, res.board, res.miss, res.time]
	results_label.text = text
	results_label.visible = true

func _physics_process(delta: float) -> void:
	# Simple movement for demo
	ship.position += Vector3(0, 0, -ship.speed) * delta
	moving_ship.position += moving_ship.get_meta("hook_velocity") * delta
	# Update visuals
	# visual update skipped for now

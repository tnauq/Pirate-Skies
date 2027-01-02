extends Node3D
## Direct helm controls for the flight course. Deck walking belongs to P10.
var ship := ShipState.new()
var helm := ShipInput.new()
var sky := SkyDome.new()
var info := Label.new()
var fingers: Dictionary[int, String] = {}
var raw_wheel := 0.0
var elapsed := 0.0
@onready var boat: Node3D = $Sloop
@onready var camera: Camera3D = $Sloop/Helm

func _ready() -> void:
	ship.position.y = 70
	add_child(sky)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-44, -35, 0)
	sun.light_color = Color("ffdfae")
	add_child(sun)
	var sea := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(4000,4000)
	sea.mesh = plane
	var lava := ShaderMaterial.new()
	lava.shader = preload("res://game/lava/sea.gdshader")
	var haze := ShaderMaterial.new()
	haze.shader = preload("res://game/main/haze.gdshader")
	lava.next_pass = haze
	sea.material_override = lava
	add_child(sea)
	_column(Ground.SPIRE,Ground.RADIUS,Ground.RADIUS,Ground.SPIRE.y,"342c41")
	_island(Vector3(62,68,185),0)
	_island(Vector3(-64,44,134),1)
	_island(Vector3(-56,101,265),2)
	for key: String in ["Wheel","Sail","Height","Trim"]:
		var pad := Label.new()
		pad.name = key
		pad.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pad.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		pad.add_theme_font_size_override("font_size",23)
		var panel := StyleBoxFlat.new()
		panel.bg_color = Color("101c29ea")
		panel.border_color = Color("d4ae68")
		panel.set_border_width_all(2)
		panel.set_corner_radius_all(12)
		pad.add_theme_stylebox_override("normal",panel)
		$HUD.add_child(pad)
	info.add_theme_font_size_override("font_size",24)
	info.add_theme_constant_override("outline_size",7)
	info.add_theme_color_override("font_outline_color",Color("121d2b"))
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	$HUD.add_child(info)
	get_viewport().size_changed.connect(_layout)
	_layout()
	_sync()

func _column(top: Vector3, radius: float, base: float, height: float, tint: String, sides: int = 7) -> void:
	var rock := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.radial_segments = sides
	mesh.rings = 0
	mesh.top_radius = radius
	mesh.bottom_radius = base
	mesh.height = height
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(tint)
	mat.emission_enabled = true
	mat.emission = mat.albedo_color * 0.28
	rock.mesh = mesh
	rock.material_override = mat
	rock.position = top - Vector3.UP*height*0.5
	add_child(rock)

func _island(p: Vector3, kind: int) -> void:
	_column(p,24,4,31,"514462")
	_column(p+Vector3.UP,24,25,2,"bc8050")
	for i: int in 9:
		var edge := Vector3.RIGHT.rotated(Vector3.UP,i*TAU/9)
		_column(p+edge*18,7,1,12+(i*7)%19,"393449")
	if kind == 0:
		for x: int in [-1,1]:
			_column(p+Vector3(x*11,14,0),5,6,14,"a25437")
			_column(p+Vector3(x*11,19,0),0,6,5,"263849")
		_column(p+Vector3.UP*25,7,8,25,"d0955b",4)
		_column(p+Vector3.UP*34,0,8,9,"204050",4)
	elif kind == 1:
		for x: int in [-1,1]:
			_column(p+Vector3(x*15,22,0),5,7,22,"554861")
		for x: int in range(-2,3):
			_column(p+Vector3(x*6,29-abs(x)*2,0),6,5,7,"66536a")
	else:
		_column(p+Vector3.UP*22,2,4,22,"b8562c")
		for x: int in range(-2,5):
			_column(p+Vector3(x*3,23,0),2,2,3,"ffc064",4)
		_column(p+Vector3(12,21,0),0.3,0.3,12,"272837")

func _layout() -> void:
	var size := get_viewport().get_visible_rect().size
	info.position = Vector2(0,20)
	info.size.x = size.x
	var width := minf(size.x*0.31,410)
	for key: String in ["Wheel","Sail","Height","Trim"]:
		var pad: Label = $HUD.get_node(key)
		pad.size = Vector2(width,90)
		pad.position = Vector2(60 if key in ["Wheel","Trim"] else size.x-width-60,
			size.y-(144 if key in ["Wheel","Height"] else 248))

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if not event.pressed:
			fingers.erase(event.index)
			return
		fingers[event.index] = "Look"
		for key: String in ["Wheel","Sail","Height","Trim"]:
			if $HUD.get_node(key).get_global_rect().has_point(event.position):
				fingers[event.index] = key
				_adjust(key,event.position.x)
				break
	elif event is InputEventScreenDrag and fingers.has(event.index):
		var key := fingers[event.index]
		if key == "Look":
			camera.rotation.y = clampf(camera.rotation.y-event.relative.x*0.004,-PI,PI)
			camera.rotation.x = clampf(camera.rotation.x-event.relative.y*0.004,-1.2,1.2)
		else:
			_adjust(key,event.position.x)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE: raw_wheel = 0
			KEY_UP: helm.height = 1
			KEY_DOWN: helm.height = -1
			KEY_LEFT: helm.height = 0
			KEY_R: get_tree().reload_current_scene()

func _adjust(key: String, x: float) -> void:
	var rect: Rect2 = $HUD.get_node(key).get_global_rect()
	var v := clampf((x-rect.get_center().x)/(rect.size.x*0.30),-1,1)
	match key:
		"Wheel": raw_wheel = 0.0 if absf(v)<0.12 else v
		"Height": helm.height = roundf(v)
		"Sail": helm.length = (v+1)*0.5
		"Trim": helm.angle = v*Tune.number("sails.turn")

func _physics_process(dt: float) -> void:
	elapsed += dt
	var delta := dt*Tune.number("ship.wheel_rate")
	raw_wheel = clampf(raw_wheel+delta*(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A))),-1,1)
	helm.wheel = raw_wheel
	helm.length = clampf(helm.length+delta*(int(Input.is_key_pressed(KEY_W))-int(Input.is_key_pressed(KEY_S))),0,1)
	var turn := Tune.number("sails.turn")
	helm.angle = clampf(helm.angle+delta*turn*(int(Input.is_key_pressed(KEY_E))-int(Input.is_key_pressed(KEY_Q))),-turn,turn)
	ShipSim.step(ship,helm,Wind.at(ship.position,elapsed),dt)
	ship.position.y = maxf(ship.position.y,4.0)
	_sync()

func _sync() -> void:
	boat.position = ship.position
	boat.rotation.y = PI+ship.heading
	sky.set_height(ship.position.y)
	var pivot := Vector3(0,1.2,6.4)
	var rotation_basis := Basis(Vector3.BACK,-helm.wheel*PI)
	$Sloop/WheelGear.transform = Transform3D(rotation_basis,pivot-rotation_basis*pivot)
	info.text = "%.1f m/s     •     %.0f m     •     %03d°" % [ship.speed,ship.position.y,posmod(roundi(180-rad_to_deg(ship.heading)),360)]
	$HUD/Wheel.text = "‹    WHEEL   %+d%%    ›" % roundi(helm.wheel*100)
	$HUD/Trim.text = "‹    TRIM   %+d°    ›" % roundi(helm.angle)
	$HUD/Sail.text = "0    •    SAIL   %3d%%    •    100" % roundi(helm.length*100)
	$HUD/Height.text = ["DIVE    ·    Level    ·    Rise","Dive    ·    LEVEL    ·    Rise","Dive    ·    Level    ·    RISE"][int(helm.height)+1]

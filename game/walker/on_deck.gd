extends "res://game/main/first_flight.gd"

const REACH := 1.6
const BANK := 0.095
const EYE := 1.78
var walker := DeckWalker.new()
var stations: Dictionary[String,DeckStation] = {}
var held := ""
var stick := Vector2.ZERO
var yaw := 0.0
var pitch := -0.14
var action := Label.new()
var extra: Node

func _ready() -> void:
	super()
	for key: String in ["Wheel","Sails","Boiler","Height"]:
		stations[key] = DeckStation.new(key)
	for shape: CollisionShape3D in $Sloop/Walk.get_children():
		if shape.name in ["Deck","Bow"]:
			continue
		var box := shape.shape as BoxShape3D
		var size := Vector2(box.size.x,box.size.z)
		walker.obstacles.append(Rect2(Vector2(shape.position.x,shape.position.z)-size/2,size).grow(0.16))
	action.name = "Action"
	action.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	action.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	action.add_theme_stylebox_override("normal",$HUD/Wheel.get_theme_stylebox("normal"))
	action.add_theme_font_size_override("font_size",24)
	action.add_theme_color_override("font_color",Color("ffdc91"))
	$HUD.add_child(action)
	# The bow module can land independently of the deck.
	var module := "res://game/hook/bow_mount.gd"
	if ResourceLoader.exists(module):
		extra = load(module).new()
		add_child(extra)
		stations["Hook"] = DeckStation.new("Hook")
	ship.cans = 1
	helm.length = 0.5
	_layout()
	_pose()
	_labels()

func _layout() -> void:
	super()
	var size := get_viewport().get_visible_rect().size
	action.size = Vector2(340,86)
	action.position = Vector2((size.x-340)/2,size.y-141)

func nearest() -> String:
	var best := REACH
	var found := ""
	for key: String in stations:
		var distance := walker.feet.distance_to(boat.get_node(key).position)
		if distance < best:
			found = key
			best = distance
	return found

func interact() -> void:
	if not walker.aboard:
		get_tree().reload_current_scene()
		return
	stick = Vector2.ZERO
	fingers.clear()
	if held != "":
		stations[held].release(1)
		held = ""
		return
	var key := nearest()
	if key == "" or not stations[key].take(1):
		return
	held = key
	walker.feet = boat.get_node(key).position
	walker.initialized = false
	yaw = 0.0 if key in ["Wheel","Hook"] else boat.get_node(key).rotation.y
	pitch = -0.15

func _pose() -> void:
	if walker.aboard:
		camera.position = walker.feet+Vector3.UP*EYE
		if held == "Wheel":
			camera.position = Vector3(0,2.23,6.98)
		camera.rotation = Vector3(pitch,yaw,0)
	else:
		if not camera.top_level:
			var view := camera.global_transform
			camera.top_level = true
			camera.global_transform = view
		camera.global_position = walker.world+Vector3.UP*EYE

func _labels() -> void:
	$HUD/Sail.hide()
	$HUD/Height.hide()
	$HUD/Trim.visible = held == "Sails"
	$HUD/Wheel.visible = walker.aboard
	var nearby := nearest()
	action.visible = not walker.aboard or held != "" or nearby != ""
	action.text = "Return aboard" if not walker.aboard else ("Release "+held if held != "" else "Use "+nearby)
	match held:
		"": $HUD/Wheel.text = "Drag to walk"
		"Height": $HUD/Wheel.text = "Dive    ·    Level    ·    Rise"
		"Boiler": $HUD/Wheel.text = "Boost    ·    Restore    ·    Cut"
		"Sails": $HUD/Wheel.text = $HUD/Sail.text
		"Hook": $HUD/Wheel.text = extra.call("prompt")
	if held == "Boiler":
		info.text += "    "+Boiler.Power.keys()[ship.power]+"    Fuel %d"%ship.cans
	elif held == "Height":
		info.text += ["    Dive","    Level","    Rise"][int(helm.height)+1]

func _physics_process(dt: float) -> void:
	elapsed += dt
	var x := int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A))
	var z := int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))
	var move := Vector2.ZERO
	if held == "":
		move = (stick+Vector2(x,z)).rotated(-yaw)
	elif held == "Wheel" and x:
		raw_wheel = clampf(raw_wheel+x*dt*Tune.number("ship.wheel_rate"),-1,1)
		stations[held].order(1,helm,raw_wheel)
	elif held == "Sails":
		if z:
			stations[held].order(1,helm,helm.length-z*dt)
		if x:
			stations[held].order(1,helm,helm.angle/Tune.number("sails.turn")+x*dt,true)
	var before := ship.position
	ShipSim.step(ship,helm,Wind.at(ship.position,elapsed),dt)
	if extra:
		extra.call("tick",before,dt)
	ship.position.y = maxf(4,ship.position.y)
	_sync()
	# P06 bakes the support into the wheel mesh. Keep its base below the hub.
	var hub := Vector3(0,1.2,6.4)
	var spin := Basis(Vector3.BACK,-helm.wheel*0.68)
	$Sloop/WheelGear.transform = Transform3D(spin,hub-spin*hub)
	boat.rotation.z = -BANK*helm.wheel*ship.speed/Tune.number("ship.cruise")
	walker.step(move,boat.global_transform,dt)
	_pose()
	_labels()

func _control(key: String, pos: Vector2, tap: bool) -> void:
	var rect: Rect2 = $HUD.get_node(key).get_global_rect()
	var offset := pos-rect.get_center()
	var v := clampf(offset.x/(rect.size.x*0.30),-1,1)
	match held:
		"": stick = Vector2(offset.x/95,offset.y/40).limit_length()
		"Wheel":
			raw_wheel = 0.0 if absf(v)<0.12 else v
			stations[held].order(1,helm,raw_wheel)
		"Sails":
			var trim := key == "Trim"
			stations[held].order(1,helm,v if trim else (v+1)/2,trim)
		"Height": stations[held].order(1,helm,roundf(v))
		"Boiler":
			if tap:
				stations[held].order(1,helm,roundf(v))
		"Hook":
			if tap:
				extra.call("trigger")

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if not event.pressed:
			if fingers.get(event.index,"") == "Wheel":
				stick = Vector2.ZERO
			fingers.erase(event.index)
			return
		if action.visible and action.get_global_rect().has_point(event.position):
			interact()
			return
		for key: String in ["Wheel","Trim"]:
			var pad: Label = $HUD.get_node(key)
			if pad.visible and pad.get_global_rect().has_point(event.position):
				fingers[event.index] = key
				_control(key,event.position,true)
				return
		fingers[event.index] = "Look"
	elif event is InputEventScreenDrag and fingers.has(event.index):
		var key := fingers[event.index]
		if key == "Look":
			yaw -= event.relative.x*0.004
			pitch = clampf(pitch-event.relative.y*0.004,-1.35,1.35)
		else:
			_control(key,event.position,false)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_E: interact()
			KEY_R: get_tree().reload_current_scene()
			KEY_SPACE:
				if held == "Wheel":
					raw_wheel = 0
					stations[held].order(1,helm,0)
				elif held == "Hook":
					extra.call("trigger")
			KEY_1,KEY_2,KEY_3:
				if held in ["Height","Boiler"]:
					stations[held].order(1,helm,event.keycode-KEY_2)

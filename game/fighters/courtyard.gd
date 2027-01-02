extends Node3D

const Sailor := preload("sailor.gd")
const SPEED := 4.2
var frame := Node3D.new()
var camera := Camera3D.new()
var walls: Array[Rect2] = [Rect2(-5,-2,3,1),Rect2(2,1,3,1)]
var squad: Array[Sailor] = []
var player := Vector2(0,8)
var yaw := 0.0
var elapsed := 0.0
var deck := false
var move := Vector2.ZERO
var finger := -1
var hud := Label.new()
var pad := Label.new()
var swap := Label.new()
var hurt := 0.0
var strikes := 0
var audio := WeaponSounds.new()

func _ready() -> void:
	add_child(frame)
	add_child(audio)
	add_child(SkyDome.new())
	frame.add_child(camera)
	camera.fov = 76
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50,-32,0)
	sun.shadow_enabled = true
	add_child(sun)
	var layer := CanvasLayer.new()
	add_child(layer)
	for label: Label in [hud,pad,swap]:
		layer.add_child(label)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size",24)
		var panel := StyleBoxFlat.new()
		panel.bg_color = Color("121c30dd")
		panel.set_corner_radius_all(12)
		label.add_theme_stylebox_override("normal",panel)
	pad.text = "Drag to walk"
	get_viewport().size_changed.connect(_layout)
	_layout()
	_reset()

func _layout() -> void:
	var size := get_viewport().get_visible_rect().size
	pad.position = Vector2(62,size.y-158)
	pad.size = Vector2(280,110)
	swap.position = Vector2(size.x-342,size.y-158)
	swap.size = pad.size
	hud.size = Vector2(560,58)
	hud.position = Vector2(size.x*0.5-280,22)

func _reset() -> void:
	for child: Node in frame.get_children():
		if child!=camera:
			child.free()
	frame.transform = Transform3D.IDENTITY
	squad.clear()
	strikes = 0
	yaw = 0
	move = Vector2.ZERO
	finger = -1
	player = Vector2(0,5 if deck else 8)
	swap.text = "Courtyard" if deck else "Board sloop"
	walls.clear()
	if deck:
		var boat := preload("res://game/sloop/sloop.tscn").instantiate()
		frame.add_child(boat)
		for hit: CollisionShape3D in boat.get_node("Walk").get_children():
			if hit.name in ["Deck","Bow"]:
				continue
			var size: Vector3 = hit.shape.size
			walls.append(Rect2(hit.position.x-size.x/2,hit.position.z-size.z/2,size.x,size.z))
	else:
		_yard()
	for i: int in 3:
		var guard := Sailor.new()
		frame.add_child(guard)
		guard.outfit(["96392d","15596a","b47532"][i])
		var x := (i-1)*(1.2 if deck else 5.8)
		var z := -4.0 if i==1 else -1.0
		guard.brain = SailorBrain.new([Vector2(x,z),Vector2(x,3),Vector2(x,-5)])
		if deck:
			guard.brain.bounds = Rect2(-2.68,-6,5.36,12)
		squad.append(guard)

func _yard() -> void:
	walls.assign([Rect2(-5,-2,3,1),Rect2(2,1,3,1)])
	Sailor.block(frame,Vector3(0,-.35,0),Vector3(25,.68,25),"a87050")
	for i: int in range(-6,7):
		Sailor.block(frame,Vector3(0,-.06,i*2),Vector3(24,.12,1.95),"ba8d65" if i%2 else "bf946f")
	for rect: Rect2 in walls:
		var mid := rect.get_center()
		Sailor.block(frame,Vector3(mid.x,1,mid.y),Vector3(3,2,1),"764547")
		Sailor.block(frame,Vector3(mid.x,2,mid.y),Vector3(3.2,.18,1.2),"e6ad69")
	for side: int in [-1,1]:
		Sailor.block(frame,Vector3(side*12,1,0),Vector3(.4,2,24),"844d46")
		Sailor.block(frame,Vector3(0,1,side*12),Vector3(24,2,.4),"844d46")
		for i: int in range(-2,3):
			var base := Vector3(i*5,0,side*12)
			Sailor.block(frame,base+Vector3.UP*3,Vector3(1.2,6,1.4),"c5824a")
			Sailor.block(frame,base+Vector3.UP*6,Vector3(1.6,.5,1.7),"42364a")
			Sailor.block(frame,base+Vector3(0,4,-side*.8),Vector3(.75,3,.1),"146579")
		Sailor.block(frame,Vector3(0,5.5,side*12),Vector3(24,.5,1),"593c42")

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if not event.pressed:
			if finger==event.index:
				finger = -1
				move = Vector2.ZERO
		elif swap.get_global_rect().has_point(event.position):
			deck = not deck
			_reset()
		elif pad.get_global_rect().has_point(event.position):
			finger = event.index
			move = ((event.position-pad.get_global_rect().get_center())/45).limit_length()
	elif event is InputEventScreenDrag:
		if event.index == finger:
			move = ((event.position-pad.get_global_rect().get_center())/45).limit_length()
		else:
			yaw -= event.relative.x*0.004
			camera.rotation.x = clampf(camera.rotation.x-event.relative.y*0.004,-1.2,1.2)
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_TAB:
		deck = not deck
		_reset()

func _physics_process(dt: float) -> void:
	elapsed += dt
	if deck:
		frame.position = Vector3(12*elapsed,55+sin(elapsed)*3,0)
		frame.rotation = Vector3(0,elapsed*.22,sin(elapsed)*.09)
	var keys := Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	var delta := (keys+move).limit_length().rotated(-yaw)*dt*SPEED
	var edge := Vector2(2.65,6) if deck else Vector2(11.5,11.5)
	for axis: Vector2 in [Vector2(delta.x,0),Vector2(0,delta.y)]:
		var next := (player+axis).clamp(-edge,edge)
		if SailorBrain.clear(player,next,walls,.22):
			player = next
	camera.position = Vector3(player.x,1.67,player.y)
	camera.rotation.y = yaw
	var alerts := 0
	hurt -= dt
	for guard: Sailor in squad:
		var pos := guard.brain.pos
		var attack := guard.brain.step(player,walls,dt)
		guard.animate(dt,pos.distance_to(guard.brain.pos),attack)
		alerts += int(guard.brain.alert)
		if attack!="":
			audio.call(attack)
			hurt = .3
			strikes += 1
	hud.modulate = Color("ff8171") if hurt>0 else Color.WHITE
	hud.text = "Watch alerted   %d / 3      •      Hits taken   %d" % [alerts,strikes]

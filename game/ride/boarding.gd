extends Node3D

const START := Vector3.ZERO
const TOP := Vector3(0,12,-12)
const LAUNCH := Vector3.FORWARD*4
const CROSSING := Vector3.RIGHT*2
const DECK := Vector3(-6.4,-10,-26)
const LEDGE := Vector3(0,-10,-26)
const Block := preload("res://game/fighters/sailor.gd")
var rider := LineRider.new()
var hook := BowHook.new()
var ship: Node3D = preload("res://game/sloop/sloop.tscn").instantiate()
var island := Node3D.new()
var eye := Camera3D.new()
var label := Label.new()
var cable: MeshInstance3D
var running := false
var comfort := true
var moving := true
var pending := ""
var elapsed := 0.0
var buttons: Array[Button] = []

func _ready() -> void:
	var sky := SkyDome.new()
	add_child(sky)
	sky.set_height(520)
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-48,-25,0)
	add_child(eye)
	add_child(ship)
	add_child(island)
	island.position = LEDGE
	Block.block(island,Vector3(0,-2,0),Vector3(14,4,14),"683e38")
	Block.block(island,Vector3(0,-.12,0),Vector3(14,.24,14),"548b78")
	for side: int in [-1,1]:
		Block.block(island,Vector3(6*side,1,-5),Vector3(.4,2,.4),"efb44c")
		Block.block(self,Vector3(5*side,-2,-12),Vector3(1,29,1),"544253")
	Block.block(self,TOP,Vector3(11,.6,.6),"d78a38")
	Block.block(self,Vector3(0,-.3,3),Vector3(5,.6,6),"aa6742")
	cable = Block.block(self,TOP,Vector3.ONE,"ffbc32")
	# This drill uses a shadowless sun. Skip unused caster submissions.
	for part: MeshInstance3D in find_children("*","MeshInstance3D",true,false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(label)
	label.position = Vector2(25,24)
	label.add_theme_font_size_override("font_size",26)
	label.add_theme_constant_override("outline_size",7)
	for i: int in 5:
		var button := Button.new()
		layer.add_child(button)
		button.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		button.position = Vector2((i-2)*212-100,-110)
		button.size = Vector2(200,86)
		button.add_theme_font_size_override("font_size",22)
		button.pressed.connect(func() -> void: pending = ["clip","cut","target","comfort","reset"][i])
		buttons.append(button)
	reset()

func reset() -> void:
	running = false
	elapsed = 0
	rider = LineRider.new()
	hook = BowHook.new()
	var hold := HookTarget.new()
	hold.hold = TOP
	hook.fire(START,hold)
	ship.position = DECK
	ship.visible = moving
	island.visible = not moving
	update_view()

func _physics_process(dt: float) -> void:
	match pending:
		"clip":
			if not running:
				running = rider.clip(hook,START,LAUNCH)
			else:
				rider.release()
		"cut": hook.cut()
		"target":
			moving = not moving
			reset()
		"comfort": comfort = not comfort
		"reset": reset()
	pending = ""
	if running:
		elapsed += dt
		ship.position = DECK+CROSSING*elapsed
		var frame := ship.transform if moving else island.transform
		if rider.landed:
			rider.feet = frame*rider.local_feet
		else:
			rider.step(dt)
			rider.board(frame,CROSSING if moving else Vector3.ZERO,dt,Vector2(3,7) if moving else Vector2(7,7))
	update_view()

func update_view() -> void:
	eye.position = rider.feet+Vector3.UP*1.6
	eye.rotation.x = -.31 if comfort else clampf(rider.velocity.y*.035-.31,-1,.25)
	var grip := rider.feet+Vector3(.24,1.1,-.45)
	cable.visible = not running or rider.attached()
	cable.position = (TOP+grip)*.5
	cable.look_at(TOP)
	cable.scale = Vector3(.055,.055,TOP.distance_to(grip))
	buttons[0].text = "Release" if running else "Clip on"
	buttons[0].disabled = running and not rider.attached()
	buttons[1].text = "Cut line"
	buttons[1].disabled = not rider.attached()
	buttons[2].text = "Try island" if moving else "Try ship"
	buttons[3].text = "Steady horizon" if comfort else "Pitch with swing"
	buttons[4].text = "Retry"
	label.text = "Clip on and release near 2 seconds  •  "+("Moving sloop" if moving else "Island")
	if rider.landed:
		label.text = "Boarded the sloop" if moving else "Landed on the island"
	elif rider.feet.y< -12:
		label.text = "Missed  •  Tap Retry"
	elif running:
		label.text = "%.2f s   •   %s"%[elapsed,"Swinging" if rider.attached() else "Released"]

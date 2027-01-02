extends Node3D
## Guided first-person rehearsal. P28 supplies free flight and the rival.
const Mission := preload("../mission.gd")
const Sailor := preload("res://game/fighters/sailor.gd")
const TURN := 5.0
var run := Mission.new()
var watch := Sailor.new()
var buyer := Sailor.new()
var prize := Node3D.new()
var audio := WeaponSounds.new()
var status := Label.new()
var primary := Button.new()
var other := Button.new()
var reset := Button.new()
var request := ""
@onready var camera: Camera3D = $Camera

func _ready() -> void:
	var sky := SkyDome.new()
	add_child(sky)
	sky.set_height(640)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48,-32,0)
	add_child(light)
	add_child(audio)
	add_child(watch)
	watch.outfit("b22f3e")
	watch.brain = run.guard
	add_child(buyer)
	buyer.outfit("13847f")
	buyer.position = Mission.BERTH+Vector3(7.2,0,5)
	buyer.rotation.y = PI/2
	add_child(prize)
	Sailor.block(prize,Vector3(0,0.36,0),Vector3(.11,.72,.11),"b57331")
	Sailor.block(prize,Vector3(0,0.07,0),Vector3(.31,.29,.31),"ffbf4b")
	Sailor.block(prize,Vector3(0,0.71,0),Vector3(.21,.09,.21),"ffe895")
	var ui := CanvasLayer.new()
	add_child(ui)
	for control: Control in [primary,other,reset,status]:
		ui.add_child(control)
		control.add_theme_font_size_override("font_size",28)
		var panel := StyleBoxFlat.new()
		panel.bg_color = Color("112437ef")
		panel.set_corner_radius_all(14)
		control.add_theme_stylebox_override("normal",panel)
		if control is Button:
			control.pressed.connect(_queue.bind(control))
			control.add_theme_color_override("font_color",Color("ffdc93"))
	reset.text = "Retry"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	get_viewport().size_changed.connect(_resize)
	_resize()
	_refresh(1.0)

func _resize() -> void:
	var area := get_viewport().get_visible_rect().size
	status.position = Vector2(area.x/2-400,28)
	status.size = Vector2(800,74)
	reset.position = Vector2(area.x-202,28)
	reset.size = Vector2(166,74)
	primary.size = Vector2(338,102)
	other.size = primary.size
	primary.position = area-Vector2(394,154)
	other.position = Vector2(56,area.y-154)

func _queue(button: Button) -> void:
	request = button.text

func _physics_process(dt: float) -> void:
	match request:
		"Retry":
			run = Mission.new()
			watch.brain = run.guard
			audio.stop_all()
			watch.timer = 0
			watch.phase = 0
		"Behind wall": run.cross_yard(false)
		"Cross yard": run.cross_yard(true)
		"Fire pistol":
			if run.shoot():
				audio.pistol()
		"Take clapper": run.take()
		"Back to sloop": run.go_back()
		"Put down": run.drop()
		"Use wheel": run.wheel()
		"Sell clapper": run.sell()
	request = ""
	var before := run.guard.pos
	run.step(dt)
	if run.attack == "pistol":
		audio.pistol()
	elif run.attack == "cutlass":
		audio.cutlass()
	watch.animate(dt,before.distance_to(run.guard.pos),run.attack)
	_refresh(dt)

func _prompt(title: String,action := "",second := "") -> void:
	status.text = title
	primary.text = action
	other.text = second
	primary.visible = action != ""
	other.visible = second != ""

func _refresh(dt: float) -> void:
	$Sloop.position = run.ship
	watch.visible = run.enemy_hp > 0
	prize.visible = run.gold == 0
	var eye := Vector3(run.player.x,1.72,run.player.y)+run.ship-Mission.START
	camera.position = eye
	var target := Vector3(-5,5.2,-9)
	var carrying := run.hands.held != ""
	var clapper := Vector3(-5,0.92,-8.65) if run.cargo == Mission.BELL else run.ship+Vector3(0.85,0.16,3.7)
	if run.hp <= 0:
		_prompt("Caught by the watch","Retry")
	elif run.gold > 0:
		_prompt("Delivered   •   %d gold banked" % run.gold,"Retry")
		target = buyer.position+Vector3.UP
	elif run.guard.alert:
		target = watch.position+Vector3.UP
		_prompt("Watch %d   •   Health %d   •   %s" % [run.enemy_hp,run.hp,"Reloading" if run.cooldown>0 else "Ready"],"Fire pistol")
	elif not run.path.is_empty():
		var next := run.path[0]
		target = Vector3(next.x,eye.y,next.y)
		_prompt("Return to the wheel" if carrying else "Reach the bell tower")
	elif run.docked:
		target = buyer.position+Vector3.UP if carrying else clapper
		_prompt("Trader at the crane" if carrying else "Recover the clapper","Sell clapper" if carrying else "Take clapper")
	elif run.steering:
		target = Mission.BERTH+Vector3(8,9,-2)
		_prompt("Climbing to the crane   •   %d m" % roundi(run.ship.distance_to(Mission.BERTH)))
	elif run.player == Mission.BELL:
		target = Vector3(-5,1.55,-9)
		_prompt("Clapper in hand" if carrying else "Under the bell","Back to sloop" if carrying else "Take clapper")
	elif carrying:
		target = run.ship+Vector3(0,1.2,6.4)
		_prompt("Free your hands for the wheel","Put down")
	elif run.cargo == Mission.HELM:
		target = clapper
		_prompt("Clapper secured on deck","Use wheel","Take clapper")
	else:
		_prompt("Steal the clapper   •   Avoid or fight the watch","Cross yard","Behind wall")
	if eye.distance_to(target)>0.01:
		var desired := Basis.looking_at(target-eye,Vector3.UP)
		camera.basis = camera.basis.slerp(desired,minf(1,TURN*dt)).orthonormalized()
	if carrying:
		prize.transform = camera.transform*Transform3D(Basis.IDENTITY,Vector3(0.53,-0.81,-1.04))
	else:
		prize.transform = Transform3D(Basis.IDENTITY,clapper)

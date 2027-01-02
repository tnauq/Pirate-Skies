extends Node3D

signal impact(report: HitReport)
const SLOOP := preload("res://game/sloop/sloop.tscn")
const Gun := preload("res://game/sloop/broadside.gd")
const AMMO := 20
const SPEED := 2.0
const SENSITIVITY := 0.065
const REACH := 0.6
const store_at := Vector3(0,0,2)
var ship: Node3D = SLOOP.instantiate()
var walker := DeckWalker.new()
var hands := Hands.new()
var stock := Barrel.new("cannonball",AMMO,AMMO)
var guns: Dictionary[int,Gun] = {}
var targets: Dictionary[int,Node3D] = {}
var hulls: Dictionary[int,Hull] = {}
var rounds: Array[CannonFlight] = []
var traces: Array[MeshInstance3D] = []
var sides: Array[int] = []
var drift := Vector3.FORWARD*SPEED
var destination := store_at
var audio := WeaponSounds.new()
var sight := Label.new()
var eye := Camera3D.new()
var status := Label.new()
var message := "Take a ball, then choose a rail."
var pending := ""
var adjustment := Vector2.ZERO

func _ready() -> void:
	add_child(ship)
	add_child(eye)
	add_child(audio)
	var light := DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees = Vector3(-52,30,0)
	eye.environment = Environment.new()
	eye.environment.background_mode = Environment.BG_COLOR
	eye.environment.background_color = Color("80b9cf")
	eye.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	eye.environment.ambient_light_color = Color("c7def6")
	eye.environment.ambient_light_energy = 0.65
	walker.feet = store_at
	var barrel := MeshInstance3D.new()
	barrel.mesh = CylinderMesh.new()
	barrel.scale = Vector3(.8,.45,.8)
	ship.add_child(barrel)
	barrel.position = store_at+Vector3(0,.45,-.95)
	for side: int in [-1,1]:
		var gun := ship.get_node("PortBarrel" if side<0 else "StarboardBarrel") as Gun
		guns[side] = gun
		gun.aim(side*90,-30)
		gun.fired.connect(launch.bind(side))
		var other := range_target()
		add_child(other)
		other.position = Vector3(54*side,-50,-12)
		targets[side] = other
		hulls[side] = Hull.new()
	# This drill uses a shadowless sun. Skip unused caster submissions.
	for part: MeshInstance3D in find_children("*","MeshInstance3D",true,false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ui := CanvasLayer.new()
	add_child(ui)
	ui.add_child(sight)
	sight.text = "+"
	sight.add_theme_font_size_override("font_size",32)
	sight.add_theme_constant_override("outline_size",5)
	sight.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	sight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(status)
	status.position = Vector2(24,15)
	status.add_theme_font_size_override("font_size",24)
	status.add_theme_constant_override("outline_size",6)
	var row := HBoxContainer.new()
	ui.add_child(row)
	row.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	row.grow_horizontal = Control.GROW_DIRECTION_BOTH
	row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	for title: String in ["Port","Barrel","Starboard","Take","Load","Fire","Reset"]:
		var button := Button.new()
		button.text = title
		button.custom_minimum_size = Vector2(148,84)
		button.add_theme_font_size_override("font_size",23)
		row.add_child(button)
		button.pressed.connect(func() -> void: pending = title)

func rail() -> int:
	for side: int in [-1,1]:
		if walker.feet.distance_to(Vector3(side*1.5,0,0))<REACH:
			return side
	return 0

func fetch_ball() -> bool:
	return walker.feet.distance_to(store_at)<REACH and stock.count>0 and hands.take(stock.kind) and stock.take_one()

func load_gun() -> bool:
	return rail()!=0 and guns[rail()].load_ball(hands)

func shoot() -> bool:
	return rail()!=0 and guns[rail()].fire()

func launch(start: Vector3, velocity: Vector3, side: int) -> void:
	audio.deck_cannon()
	rounds.append(CannonFlight.new(start,velocity,drift,0,side+2))
	sides.append(side)
	var trace := MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radial_segments = 10
	ball.rings = 5
	trace.mesh = ball
	trace.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	trace.scale = Vector3.ONE*.48
	add_child(trace)
	trace.position = start
	traces.append(trace)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		adjustment += event.relative


func _physics_process(dt: float) -> void:
	match pending:
		"Reset":
			get_tree().reload_current_scene()
			return
		"Port": destination = Vector3(-1.5,0,0)
		"Starboard": destination = Vector3(1.5,0,0)
		"Barrel": destination = store_at
		"Take": message = "Carrying a ball" if fetch_ball() else "Need empty hands at barrel"
		"Load": message = "Loaded • drag to aim" if load_gun() else "Bring a ball to an empty gun"
		"Fire": message = "Away!" if shoot() else "Load a gun first"
	pending = ""
	if absf(ship.position.z)>26 and ship.position.z*drift.z>0:
		drift.z *= -1
	ship.position += drift*dt
	var diff := destination-walker.feet
	walker.step(Vector2(diff.x,diff.z)/maxf(dt*DeckWalker.WALK,.001),ship.global_transform,dt)
	var side := rail()
	sight.visible = side!=0
	var info := "Walking" if diff.length()>.1 else "Barrel"
	if side:
		var gun := guns[side]
		var arc := Tune.number("cannon.side_arc")
		gun.aim(clampf(gun.bearing+adjustment.x*SENSITIVITY,side*90-arc,side*90+arc),
			clampf(gun.pitch-adjustment.y*SENSITIVITY,-Tune.number("cannon.aim_down"),Tune.number("cannon.aim_up")))
		eye.global_transform = gun.muzzle.global_transform
		info = "%s  %s   %.1f° / %.1f°   •   Drag to aim   •   Breaches %d"%[
			"Port" if side<0 else "Starboard","loaded" if gun.loaded else "empty",gun.bearing,gun.pitch,hulls[side].breaches]
	else:
		eye.global_position = walker.world+Vector3.UP*1.65
		eye.rotation = Vector3(-.22,0,0)
	adjustment = Vector2.ZERO
	for i: int in range(rounds.size()-1,-1,-1):
		var lane := sides[i]
		var frame := targets[lane].global_transform.translated_local(Vector3.DOWN*1.45)
		var hit := rounds[i].step(dt,frame,hulls[lane])
		traces[i].position = rounds[i].point
		if hit:
			impact.emit(hit)
			audio.breach()
			message = "Hull breached"
		if rounds[i].spent:
			if not hit:
				message = "Miss"
			traces[i].queue_free()
			traces.remove_at(i)
			rounds.remove_at(i)
			sides.remove_at(i)
	status.text = "%s    •    Stock %d    •    Hands %s\n%s"%[info,stock.count,hands.held if hands.held else "empty",message]

# Distant training hulls need the same dimensions, without working stations.
func range_target() -> Node3D:
	var pen := LowPoly.new()
	var rim := PackedVector3Array()
	for p: Vector2 in [Vector2(2.8,4),Vector2(2,7.5),Vector2(-2,7.5),Vector2(-2.8,4),
			Vector2(-2.8,-4),Vector2(0,-7.5),Vector2(2.8,-4)]:
		rim.append(Vector3(p.x,0,p.y))
	var seam := PackedVector3Array()
	var keel := PackedVector3Array()
	for v: Vector3 in rim:
		seam.append(v+Vector3.DOWN*.45)
		keel.append(Vector3(v.x*.42,-2.9,v.z*.85))
	pen.band(keel,seam,LowPoly.Ink.DARK)
	pen.band(seam,rim,LowPoly.Ink.LIGHT)
	pen.face(rim,LowPoly.Ink.BASE)
	keel.reverse()
	pen.face(keel,LowPoly.Ink.DARK)
	for side: int in [-1,1]:
		var wing := PackedVector3Array([Vector3(0,.25,-4),Vector3(5*side,.8,3),Vector3(0,1.2,2)])
		if side<0:
			wing.reverse()
		pen.face(wing,LowPoly.Ink.TRIM)
		wing.reverse()
		pen.face(wing,LowPoly.Ink.TRIM)
	var body := pen.build(preload("res://game/look/troposphere.tres"))
	body.collision_layer = 0
	body.collision_mask = 0
	return body

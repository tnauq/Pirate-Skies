extends Node3D
## Touch practice. The gun owns the chamber, the player shares hands and stores.
const Gun := preload("../broadside.gd")
const STEP := 5.0
@onready var ship: Node3D = preload("../sloop.tscn").instantiate()
@onready var camera := Camera3D.new()
var hands := Hands.new()
var stores := Supplies.new()
var gun: Gun
var scoped := false
@onready var status := Label.new()
@onready var cross := Label.new()
var buttons: Dictionary[String,Button] = {}
var balls: Array[MeshInstance3D] = []
var targets: Array[MeshInstance3D] = []
var hits := 0

func _ready() -> void:
	add_child(ship)
	add_child(camera)
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("5287ad")
	for label: String in ["Port","Starboard"]:
		gun = ship.get_node(label+"Barrel") as Gun
		gun.fired.connect(launch)
		var target := sphere(2.4,Color("bf4326"))
		target.position = gun.muzzle.global_position-gun.muzzle.global_basis.z*38
		targets.append(target)
	var root := Control.new()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bar := HBoxContainer.new()
	root.add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	bar.offset_bottom = 70
	button(bar,"Side",swap)
	button(bar,"Scope",sight)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.add_theme_font_size_override("font_size",23)
	status.add_theme_color_override("font_outline_color",Color("152136"))
	status.add_theme_constant_override("outline_size",6)
	bar.add_child(status)
	root.add_child(cross)
	cross.text = "+"
	cross.add_theme_font_size_override("font_size",42)
	cross.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	var panel := HBoxContainer.new()
	root.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_top = -80
	button(panel,"Left",turn.bind(-STEP,0.0))
	button(panel,"Right",turn.bind(STEP,0.0))
	button(panel,"Down",turn.bind(0.0,-STEP))
	button(panel,"Up",turn.bind(0.0,STEP))
	button(panel,"Take ball",take_ball)
	button(panel,"Load",load_ball)
	button(panel,"Fire",pull)
	refresh()

func button(row: HBoxContainer, caption: String, action: Callable) -> void:
	var b := Button.new()
	row.add_child(b)
	b.text = caption
	b.custom_minimum_size = Vector2(125,68)
	b.add_theme_font_size_override("font_size",22)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(action)
	buttons[caption] = b

func swap() -> void:
	gun = ship.get_node("PortBarrel" if gun.side>0 else "StarboardBarrel") as Gun
	refresh()

func sight() -> void:
	scoped = not scoped
	refresh()

func turn(horizontal: float, vertical: float) -> void:
	if horizontal:
		gun.turn_traverse(horizontal)
	else:
		gun.turn_elevation(vertical)
	refresh()

func take_ball() -> void:
	if hands.held=="" and stores.fight():
		hands.take("cannonball")
	refresh()

func load_ball() -> void:
	gun.load_ball(hands)
	refresh()

func pull() -> void:
	gun.fire()
	refresh()

func refresh() -> void:
	var side := "Port" if gun.side<0 else "Starboard"
	var state := "Loaded" if gun.loaded else "Empty"
	var held := "Holding ball" if hands.held!="" else "Hands free"
	status.text = "%s   •   %+.0f° traverse   %+.0f° elevation   •   %s\n%s   •   %d in store   •   %d hits" % [
		side,gun.bearing-90*gun.side,gun.pitch,state,held,stores.count("cannonball"),hits]
	buttons["Take ball"].disabled = hands.held!="" or stores.count("cannonball")==0
	buttons["Load"].disabled = hands.held=="" or gun.loaded
	buttons["Fire"].disabled = not gun.loaded
	buttons["Scope"].text = "Deck" if scoped else "Scope"
	buttons["Side"].text = "Port" if gun.side>0 else "Starboard"
	cross.visible = scoped
	if scoped:
		camera.fov = 35
		camera.global_transform = gun.muzzle.global_transform
		camera.position += camera.basis.y*0.23
	else:
		camera.fov = 84
		camera.position = Vector3(0.9*gun.side,1.57,0)
		camera.look_at(Vector3(2.34*gun.side,1.08,0))

func sphere(radius: float, color: Color) -> MeshInstance3D:
	var ball := MeshInstance3D.new()
	var shape := SphereMesh.new()
	shape.radius = radius
	shape.height = 2*radius
	ball.mesh = shape
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	ball.material_override = mat
	add_child(ball)
	return ball

func launch(origin: Vector3, velocity: Vector3) -> void:
	var ball := sphere(0.12,Color("ffdb70"))
	ball.global_position = origin
	ball.set_meta("origin",origin)
	ball.set_meta("velocity",velocity)
	ball.set_meta("time",0.0)
	balls.append(ball)

func _physics_process(delta: float) -> void:
	for ball: MeshInstance3D in balls.duplicate():
		var t: float = ball.get_meta("time")+delta
		var origin: Vector3 = ball.get_meta("origin")
		ball.set_meta("time",t)
		ball.global_position = Shot.at(origin,ball.get_meta("velocity"),t)
		var spent := not Shot.reaches(origin,ball.global_position)
		for target: MeshInstance3D in targets:
			if ball.global_position.distance_to(target.global_position)<2.52:
				hits += 1
				spent = true
				refresh()
				break
		if spent:
			balls.erase(ball)
			ball.queue_free()

extends Node3D
## Compare the same spot from the gunwale and the ventral lookout.
const Fin := preload("../sunfish.gd")
const DECK := Vector3(2.91,1.57,-1.46)
const MARK := Vector3(5.4,-26,1)
const HATCH := Vector3(0,1.57,1.77)
const CLIMB_SECONDS := 5.8
@onready var ship: Node3D = preload("../sloop.tscn").instantiate()
@onready var camera := Camera3D.new()
@onready var buttons := HBoxContainer.new()
@onready var title := Label.new()
var low := false
var travel := 0.0
var climbing := false
var yaw := 0.0
var pitch := 0.0

func _ready() -> void:
	add_child(ship)
	add_child(camera)
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("679abd")
	camera.fov = 78
	for i: int in 9:
		var buoy := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 0.58
		mesh.height = 1.16
		buoy.mesh = mesh
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color("fa391d" if i==0 else "ffe69c")
		buoy.material_override = mat
		add_child(buoy)
		buoy.position = MARK if i==0 else Vector3(12,-24,0).rotated(Vector3.UP,TAU*i/8)
	var root := Control.new()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(title)
	title.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size",24)
	title.add_theme_constant_override("outline_size",6)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(buttons)
	buttons.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	buttons.offset_top = -76
	for label: String in ["Deck","Nest","Hatch","Ladder","Look down"]:
		var b := Button.new()
		buttons.add_child(b)
		b.text = label
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size",22)
		b.pressed.connect(select_view.bind(label))
	select_view("Deck")

func select_view(label: String) -> void:
	climbing = false
	travel = 0
	ship.get_node("Hatch").rotation.x = 0
	match label:
		"Deck","Nest":
			low = label=="Nest"
			camera.position = Fin.EYE if low else DECK
			camera.look_at(MARK)
			title.text = label+"    /    Red buoy below    •    Drag to look around"
		"Hatch":
			low = false
			ship.get_node("Hatch").rotation.x = PI/2
			camera.position = Vector3(0.42,1.83,1.67)
			camera.look_at(Vector3(0,-0.58,1.35))
			title.text = "Deck hatch    /    Ladder to lookout"
		"Look down":
			camera.position = Fin.EYE if low else DECK
			camera.rotation = Vector3(-PI/2,0,0)
			title.text = "Straight down    •    Drag to look around"
		_:
			climbing = true
			title.text = ("Climbing up" if low else "Climbing down")
			_move(0)
	yaw = camera.rotation.y
	pitch = camera.rotation.x

func _unhandled_input(event: InputEvent) -> void:
	if not climbing and event is InputEventScreenDrag:
		yaw -= event.relative.x*0.005
		pitch = clampf(pitch-event.relative.y*0.005,-PI/2,PI/2)
		camera.rotation = Vector3(pitch,yaw,0)

func _physics_process(delta: float) -> void:
	if not climbing:
		return
	travel = minf(travel+delta/CLIMB_SECONDS,1)
	_move(travel)
	if travel>=1:
		select_view("Deck" if low else "Nest")

func _move(t: float) -> void:
	var f := 1-t if low else t
	ship.get_node("Hatch").rotation.x = PI/2*smoothstep(0,0.12,f)*(1-smoothstep(0.88,1,f))
	camera.position = HATCH.lerp(Fin.EYE,clampf((f-0.13)/0.74,0,1))
	camera.look_at(camera.position+Vector3(0,-1.4,-0.68))

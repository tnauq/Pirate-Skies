extends Node3D
## Two stationary headings. The spike sweeps for a deck, then the preview freezes on contact.
const Ship := preload("../sloop.gd")
const SCENE := preload("../sloop.tscn")
const EXTRA_DROP := 13.0
@onready var diver := SCENE.instantiate() as Ship
@onready var target := SCENE.instantiate() as Ship
@onready var camera := Camera3D.new()
@onready var status := Label.new()
var above: Hull
var below: Hull
var fallen := 0.0
var speed := 0.0
var running := false
var landed := false

func _ready() -> void:
	add_child(diver)
	add_child(target)
	add_child(camera)
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("6296bc")
	camera.fov = 53
	target.position = Vector3(2.05,0,diver.spike.POINT.z+1.85)
	var root := Control.new()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(status)
	status.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size",26)
	status.add_theme_constant_override("outline_size",6)
	var button := Button.new()
	root.add_child(button)
	button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	button.offset_top = -76
	button.text = "Drop again"
	button.pressed.connect(reset)
	reset()

func reset() -> void:
	above = Hull.new()
	below = Hull.new()
	fallen = 0
	speed = 0
	landed = false
	running = true
	diver.position.y = Tune.number("ram.hot_after")+EXTRA_DROP-diver.spike.POINT.y
	diver.spike.rules.strike(above,below,0,"preview",false)
	diver.spike.set_drop(0)
	refresh()

func _physics_process(dt: float) -> void:
	if not running:
		return
	speed = minf(Tune.number("boiler.fall_speed"),speed+dt*Tune.number("boiler.fall_pull"))
	var motion := Vector3.DOWN*speed*dt
	var hit := diver.spike.deck_contact(motion)
	if not hit.is_empty() and hit.collider==target.get_node("Hit"):
		motion = hit.position-diver.spike.tip.global_position
		landed = true
		running = false
	diver.global_position += motion
	fallen -= motion.y
	diver.spike.set_drop(fallen)
	diver.spike.rules.strike(above,below,fallen,"preview",landed)
	if diver.spike.tip.global_position.y < -1:
		running = false
	refresh()

func refresh() -> void:
	var point := diver.spike.tip.global_position
	var focus := point+Vector3.UP*3.5
	camera.position = focus+Vector3(-13,-0.6,-5)
	camera.look_at(focus)
	var state := "Hot" if diver.spike.rules.glowing(fallen) else "Heating"
	status.text = "%s   /   %.1f m drop" % [state,fallen]
	if landed:
		status.text += "   /   Target %.0f pressure, %d breaches   /   Diver %d breach" % [
			below.pressure,below.breaches,above.breaches]

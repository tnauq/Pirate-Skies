extends Node3D

const VIEWS := [Vector3(0,42,144), Vector3(0,800,0), Vector3(0,20,72)]
const I := LowPoly.Ink
var camera: Camera3D
var plume: Plume
var view := 0
var clock := 0

func _ready() -> void:
	camera = Camera3D.new()
	camera.fov = 62
	camera.far = 12000
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("e35939")
	add_child(camera)
	select_view(0)
	var ocean := MeshInstance3D.new()
	ocean.name = "Sea"
	var plane := PlaneMesh.new()
	plane.size = Vector2(24000,24000)
	ocean.mesh = plane
	var surface := ShaderMaterial.new()
	surface.shader = preload("../sea.gdshader")
	ocean.material_override = surface
	ocean.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ocean)
	var rng := RandomNumberGenerator.new()
	rng.seed = 8237
	_spires(rng)
	plume = Plume.new()
	plume.name = "Plume"
	add_child(plume)
	plume.warn(3.0)

func select_view(index: int) -> void:
	view = index
	camera.position = VIEWS[view]
	camera.look_at(Vector3(0,0,48) if view == 2 else Vector3.ZERO, Vector3.FORWARD if view == 1 else Vector3.UP)

func _unhandled_input(event: InputEvent) -> void:
	if (event is InputEventScreenTouch and event.pressed) or event.is_action_pressed("ui_accept"):
		select_view((view+1)%VIEWS.size())

func _physics_process(_delta: float) -> void:
	clock += 1
	if clock == 360:
		clock = 0
		plume.warn(3.0)

func _spire(pen: LowPoly, center: Vector3, height: float, radius: float) -> void:
	var bottom := PackedVector3Array()
	var rim := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in 6:
		var offset := Vector3.RIGHT.rotated(Vector3.UP,-TAU*i/6)*radius
		bottom.append(center+offset-Vector3.UP)
		rim.append(center+offset*0.76+Vector3.UP*height*0.91)
		top.append(center+offset*0.61+Vector3.UP*height)
	pen.band(bottom,rim,I.DARK)
	pen.band(rim,top,I.BASE)
	pen.face(top,I.BASE)

func _spires(rng: RandomNumberGenerator) -> void:
	var pen := LowPoly.new()
	for k: int in 60:
		var center := Vector3(rng.randf_range(-810,810),0,rng.randf_range(-480,480))
		if k < 3:
			center = [Vector3(-67,0,24),Vector3(78,0,-33),Vector3(-42,0,-112)][k]
		elif center.length() < 165:
			continue
		var height := rng.randf_range(25,116)
		var radius := height*rng.randf_range(0.10,0.19)
		_spire(pen,center,height,radius)
		for j: int in rng.randi_range(3,7):
			var offset := Vector3.RIGHT.rotated(Vector3.UP,j*2.4)*radius*1.35
			_spire(pen,center+offset,height*rng.randf_range(0.14,0.8),radius*0.59)
	var rock: ShaderMaterial = preload("res://game/look/surface.tres").duplicate()
	rock.set_shader_parameter("fog_start",220.0)
	rock.set_shader_parameter("fog_end",1950.0)
	var basalt := pen.build(rock)
	basalt.name = "Basalt"
	add_child(basalt)

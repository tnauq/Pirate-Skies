extends Node3D
## Instance layout.tscn in the fight. Local zero is the castle courtyard.
const Mission := preload("mission.gd")
const STONE := "53617b"
const EDGE := "a1b3bc"
const SHALE := "293650"
const OAK := "815040"
const BRASS := "efa74b"
const LAMP := "ffe398"
@export var opening := Vector2(38,31)
@export var arch_center := Vector3(-49,-25,-68)
@export var hook_offset := Vector3(-1,4,5)
var hook_point: StaticBody3D
var materials: Dictionary[String,StandardMaterial3D] = {}

func _ready() -> void:
	_castle()
	_arch()
	_market()

func _body(title: String,p: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = title
	body.position = p
	add_child(body)
	return body

func _piece(body: Node3D,p: Vector3,size: Vector3,ink: String,solid := true,angle := 0.0) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.position = p
	item.rotation_degrees.z = angle
	if not materials.has(ink):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(ink)
		mat.emission_enabled = true
		mat.emission = Color(ink)*(1.0 if ink == LAMP else 0.22)
		materials[ink] = mat
	item.material_override = materials[ink]
	body.add_child(item)
	if solid:
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collider.shape = shape
		collider.transform = item.transform
		body.add_child(collider)

func _castle() -> void:
	var fort := _body("Prison",Vector3.ZERO)
	_piece(fort,Vector3(0,-1,0),Vector3(18,2,22),STONE)
	_piece(fort,Vector3(-9.5,-0.15,8),Vector3(1,0.3,3),OAK)
	_piece(fort,Vector3(1,-5,1),Vector3(14,7,17),SHALE,true,-8)
	_piece(fort,Vector3(3,-10,3),Vector3(6,9,9),STONE,true,15)
	var wall := Mission.COVER
	_piece(fort,Vector3(wall.get_center().x,1.6,0),Vector3(wall.size.x,3.2,wall.size.y),STONE)
	for z: int in [-6,-4,0,2,4,6]:
		_piece(fort,Vector3(-1.5,3.55,z),Vector3(1.1,0.8,1),EDGE)
	for x: int in [-7,-3]:
		_piece(fort,Vector3(x,6,-9),Vector3(1,12,2),EDGE)
		_piece(fort,Vector3(x,9,-9),Vector3(1.4,0.6,2.4),BRASS)
		_piece(fort,Vector3(x,13,-9),Vector3(4.9,0.6,4),"883b36",true,32 if x==-7 else -32)
	_piece(fort,Vector3(-5,11.7,-9),Vector3(6,0.8,3),OAK)
	for i: int in 4:
		_piece(fort,Vector3(-5,10.8-i*0.62,-9),Vector3(1+i*0.55,0.65,1+i*0.55),BRASS)
	_piece(fort,Vector3(-5,0.4,-9),Vector3(2,0.8,1.4),OAK)
	# A snapped hoist leaves a barred cage hanging beneath the dock.
	_piece(fort,Vector3(7,2,7),Vector3(1,5,1),OAK,true,14)
	_piece(fort,Vector3(8,-5,9),Vector3(0.12,10,0.12),BRASS,false)
	for y: int in [-10,-13]:
		_piece(fort,Vector3(8,y,9),Vector3(3,0.28,3),OAK)
	for x: int in [7,8,9]:
		for z: int in [8,10]:
			_piece(fort,Vector3(x,-11.5,z),Vector3(0.16,3,0.16),SHALE,false)

func _arch() -> void:
	var rock := _body("Breakwater",arch_center)
	for side: int in [-1,1]:
		var x := side*(opening.x/2+6)
		_piece(rock,Vector3(x,0,0),Vector3(12,opening.y+9,12),STONE)
		_piece(rock,Vector3(x+side*7,-5,1),Vector3(9,opening.y+19,10),SHALE,true,side*12)
		_piece(rock,Vector3(x,-opening.y/2-6,0),Vector3(6,14,8),SHALE,true,side*9)
		_piece(rock,Vector3(x,6,0),Vector3(12.2,1,12.2),BRASS,false)
	_piece(rock,Vector3(0,opening.y/2+3,0),Vector3(opening.x+12,6,10),SHALE)
	hook_point = _body("HookPoint",arch_center+Vector3.RIGHT*opening.x/2+hook_offset)
	_piece(hook_point,Vector3.ZERO,Vector3(3,3,3),BRASS)
	_piece(hook_point,Vector3(0,0,1.55),Vector3(2,2,0.18),LAMP)

func _market() -> void:
	var pier := _body("Exchange",Mission.BERTH)
	_piece(pier,Vector3(12,-1,0),Vector3(18,2,16),OAK)
	_piece(pier,Vector3(14,-6,-1),Vector3(12,9,13),SHALE,true,10)
	_piece(pier,Vector3(12,8,0),Vector3(2,16,2),OAK)
	_piece(pier,Vector3(9,16,0),Vector3(22,1.5,2),BRASS)
	_piece(pier,Vector3(8,12,0),Vector3(1,11,1),OAK,true,45)
	_piece(pier,Vector3(3,12,0),Vector3(0.15,7,0.15),SHALE,false)
	_piece(pier,Vector3(3,8,0),Vector3(1,1,1),LAMP)
	for z: int in [-7,-3,1,7]:
		_piece(pier,Vector3(4,0.55,z),Vector3(0.65,1.1,0.65),LAMP)
	_piece(pier,Vector3(6,0.55,5),Vector3(2,1.1,3),OAK)

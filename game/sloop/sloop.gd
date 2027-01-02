extends Node3D

const Foil := preload("foil.gd")
const I := LowPoly.Ink
const STATIONS := {
	"Wheel": [Vector3(0,0,5), Vector3(0,1.2,6.4)],
	"Height": [Vector3(1.5,0,3.5), Vector3(2.3,1.2,3.3)],
	"Sails": [Vector3(-1.5,0,-3), Vector3(-2.3,1,-3)],
	"Boiler": [Vector3(1.5,0,6.22), Vector3(0,1,7.45)],
	"Port": [Vector3(-1.5,0,0), Vector3(-2.2,1,0)],
	"Starboard": [Vector3(1.5,0,0), Vector3(2.2,1,0)],
	"Pump": [Vector3(1.5,0,-3), Vector3(2.3,1,-3)],
	"Hook": [Vector3(0,0,-6.5), Vector3(0,1,-8.05)]
}
var pen := LowPoly.new()
var paint: ShaderMaterial = preload("res://game/look/troposphere.tres").duplicate()
var walk: StaticBody3D
var spike := preload("keel_spike.gd").new()

func _ready() -> void:
	walk = StaticBody3D.new()
	paint.set_shader_parameter("base", Color("a6613d"))
	paint.set_shader_parameter("trim", Color("a53421"))
	paint.set_shader_parameter("glow", Color("ffcf57"))
	paint.set_shader_parameter("fog_end", 740.0)
	paint.set_shader_parameter("dark", Color("202334"))
	paint.set_shader_parameter("highlight", Color("e7a754"))
	walk.name = "Walk"
	add_child(walk)
	box(walk,"Deck",Vector3(0,-0.15,0),Vector3(6,0.3,14))
	var hit := Area3D.new()
	hit.name = "Hit"
	hit.collision_layer = 2
	hit.collision_mask = 0
	add_child(hit)
	box(hit,"Hull",Vector3(0,-1.45,0),Vector3(5.6,2.9,15))
	box(hit,"Mast",Vector3(0,3.14,-5.6),Vector3(0.5,0.96,0.5))
	box(walk,"Bow",Vector3(0,-0.15,-7.65),Vector3(2.0,0.3,1.3))
	var canvas := CollisionShape3D.new()
	canvas.name = "Canvas"
	var shell := ConcavePolygonShape3D.new()
	shell.backface_collision = true
	canvas.shape = shell
	hit.add_child(canvas)
	hull()
	preload("drives.gd").build(pen,rod)
	finish("Drives")
	rig()
	shell.set_faces($Sail.mesh.get_faces()+$SolarCells.mesh.get_faces())
	fittings()
	var blade_root := preload("sunfish.gd").new().build(self,rod,finish)
	spike.build(self,blade_root,finish)

func box(body: Node3D, label: String, center: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var node := CollisionShape3D.new()
	node.name = label
	node.shape = shape
	node.position = center
	body.add_child(node)

func finish(label: String) -> MeshInstance3D:
	var body := pen.build(paint)
	var mesh := body.get_child(0) as MeshInstance3D
	body.remove_child(mesh)
	body.free()
	mesh.name = label
	add_child(mesh)
	pen = LowPoly.new()
	return mesh

func rod(a: Vector3, b: Vector3, radius: float, ink: LowPoly.Ink, sides: int = 6) -> void:
	var axis := (b-a).normalized()
	var u := axis.cross(Vector3.UP if absf(axis.y)<0.9 else Vector3.RIGHT).normalized()
	var low := PackedVector3Array()
	var high := PackedVector3Array()
	for k: int in sides:
		var offset := u.rotated(axis,-TAU*k/sides)*radius
		low.append(a+offset)
		high.append(b+offset)
	pen.band(low,high,ink)
	pen.face(high,ink)
	low.reverse()
	pen.face(low,ink)

func outline(y: float, scale_xz: float) -> PackedVector3Array:
	var ring := PackedVector3Array()
	for p: Vector2 in [Vector2(3,7),Vector2(2,8),Vector2(-2,8),Vector2(-3,7),
			Vector2(-3,-7),Vector2(0,-10),Vector2(3,-7)]:
		ring.append(Vector3(p.x*scale_xz,y,p.y*scale_xz))
	return ring

func hull() -> void:
	var keel := outline(-3.4,0.52)
	pen.band(keel,outline(-2.7,0.79),I.DARK)
	keel.reverse()
	preload("sunfish.gd").opening(pen,keel,I.DARK,true)
	var last := outline(-2.7,0.79)
	for row: Array in [[-2.57,0.82,I.LIGHT],[-1.64,0.95,I.TRIM],[-1.48,0.97,I.LIGHT],
			[-0.5,1,I.DARK],[-0.38,1,I.LIGHT],[-0.09,1,I.TRIM],[0,1,I.LIGHT]]:
		var next := outline(row[0],row[1])
		pen.band(last,next,row[2])
		last = next
	preload("sunfish.gd").opening(pen,last,I.BASE,false)
	for i: int in 22:
		var x := (i-10.5)*0.26
		if absf(x)<0.57:
			rod(Vector3(x,0,7.95),Vector3(x,0,1.96),0.011,I.DARK,4)
			rod(Vector3(x,0,0.66),Vector3(x,0,-9.94+absf(x)),0.011,I.DARK,4)
		else:
			rod(Vector3(x,0,7.95-maxf(absf(x)-2,0)),Vector3(x,0,-9.94+absf(x)),0.011,I.DARK,4)
	for side: int in [-1,1]:
		for z: int in range(-6,7,2):
			var p := Vector3(side*2.93,-0.97,z)
			var axis := Vector3.RIGHT*side
			rod(p-axis*0.12,p+axis*0.09,0.32,I.LIGHT,12)
			rod(p+axis*0.09,p+axis*0.12,0.25,I.DARK,12)
			rod(p+axis*0.12,p+axis*0.13,0.18,I.GLOW,12)
		var nose := Vector3(0,0.72,-11.45)
		rod(Vector3(side*2.95,-0.26,-7),nose,0.13,I.LIGHT)
		rod(Vector3(side*1.52,-3.3,-3.6),Vector3(0,-2.71,-7.93),0.11,I.LIGHT)
		rod(Vector3(0,-2.71,-7.93),nose,0.14,I.LIGHT)
	rod(Vector3(0,0,-8),Vector3(0,1,-12.4),0.16,I.DARK)
	rod(Vector3(0,0.93,-12.12),Vector3(0,1,-12.42),0.21,I.LIGHT)
	finish("Hull")

func rig() -> void:
	var foot := Vector3(0,Foil.ROOT,-5.6)
	# Split the mast foot above head height to keep the bow centerline clear.
	for side: int in [-1,1]:
		var heel := Vector3(1.8*side,0,-5.8)
		var knee := heel+Vector3.UP*2.25
		rod(heel,knee,0.135,I.DARK,10)
		rod(knee,foot,0.135,I.DARK,10)
		box(walk,"Mast%d"%side,heel+Vector3.UP*1.125,Vector3(0.32,2.25,0.32))
		var hit: Area3D = get_node("Hit")
		box(hit,"Foot%d"%side,heel+Vector3.UP*1.125,Vector3(0.32,2.25,0.32))
		for y: float in [0.06,0.36,2.14]:
			rod(heel+Vector3.UP*y,heel+Vector3.UP*(y+0.15),0.17,I.LIGHT,10)
	var outline := Foil.pattern()
	for i: int in outline.size():
		var a := Vector3(0,Foil.ROOT+outline[i-1].y,outline[i-1].x)
		var b := Vector3(0,Foil.ROOT+outline[i].y,outline[i].x)
		rod(a,b,0.14 if i==0 or i>Foil.ROWS.size() else 0.081,I.LIGHT,8)
	var tip := Vector3(0,Foil.ROOT+Foil.HEIGHT,0.27)

	for side: int in [-1,1]:
		for z: float in [-5.41,5.35]:
			var anchor := Vector3(side*2.88,0,z)
			var head := tip if z<0 else Vector3(0,12,3.26)
			rod(head,anchor,0.034,I.DARK)
			rod(anchor,anchor+Vector3.UP*0.28,0.13,I.LIGHT)
	rod(foot,Vector3(-2.3,1,-3),0.04,I.LIGHT)
	finish("Rig")
	preload("solar.gd").build(pen)
	finish("Sail")
	preload("solar.gd").seams(pen)
	finish("SolarCells")

func detail(label: String, base: Vector3, p: Vector3) -> void:
	rod(base,base+Vector3.UP*0.09,0.37,I.LIGHT,10)
	rod(base+Vector3.UP*0.09,base+Vector3.UP*0.19,0.32,I.DARK,10)
	if label=="Hook":
		var axis := Vector3.FORWARD
		for t: float in [-0.22,0.09,0.45,1.21]:
			rod(p+axis*t,p+axis*(t+0.07),0.29,I.LIGHT,10)
		rod(p-axis*0.28,p,0.27,I.DARK,10)
		rod(p+axis*1.55,p+axis*1.575,0.21,I.LIGHT,12)
		rod(p+axis*1.575,p+axis*1.59,0.16,I.DARK,12)
		for side: int in [-1,1]:
			var pivot := p+axis.cross(Vector3.UP)*side*0.33
			rod(pivot,p,0.13,I.LIGHT,8)
			rod(pivot,pivot-Vector3.UP*0.69,0.075,I.TRIM)
	elif label=="Boiler":
		for y: float in [0.2,0.48,1.25,1.46]:
			rod(base+Vector3.UP*y,base+Vector3.UP*(y+0.08),0.42,I.LIGHT,12)
		rod(p+Vector3.RIGHT*0.42,p+Vector3.RIGHT*0.46,0.14,I.GLOW,12)
		rod(p+Vector3.UP*1.09,p+Vector3.UP*1.2,0.21,I.LIGHT,10)
		for i: int in 6:
			var a := Vector3.RIGHT.rotated(Vector3.UP,TAU*i/6)*0.4
			rod(base+a+Vector3.UP*0.57,base+a+Vector3.UP*1.22,0.035,I.DARK)
	elif label=="Wheel":
		rod(p-Vector3.BACK*0.16,p+Vector3.BACK*0.16,0.16,I.LIGHT,12)
		for k: int in 8:
			var v := Vector3.RIGHT.rotated(Vector3.BACK,k*PI/4)
			rod(p+v*0.62,p+v*0.78,0.065,I.TRIM)
	else:
		rod(p-Vector3.UP*0.26,p,0.18,I.LIGHT,10)
		rod(p-Vector3.BACK*0.26,p+Vector3.BACK*0.26,0.105,I.TRIM,8)

func fittings() -> void:
	for label: String in STATIONS:
		var stand := Marker3D.new()
		stand.name = label
		stand.position = STATIONS[label][0]
		add_child(stand)
		var point: Vector3 = STATIONS[label][1]
		var grip := point + Vector3.RIGHT*0.46 if label=="Boiler" else point
		stand.look_at(to_global(Vector3(grip.x,0,grip.z)))
		var hold := Marker3D.new()
		hold.name = "Hold"
		stand.add_child(hold)
		hold.global_position = to_global(grip)
		var base := Vector3(point.x,0,point.z)
		if label in ["Port","Starboard"]:
			box(walk,label,base+Vector3(signf(point.x)*0.2,0.64,0),Vector3(0.82,1.28,1.62))
			preload("battery.gd").new().build(stand,rod,finish)
			continue
		box(walk,label,base+Vector3.UP*0.55,Vector3(0.65,1.1,0.75))
		rod(base,point,0.12 if label in ["Height","Wheel","Pump"] else 0.28,I.DARK)
		detail(label,base,point)
		match label:
			"Wheel":
				for k: int in 8:
					var spoke := Vector3.RIGHT.rotated(Vector3.BACK,k*PI/4)
					rod(point,point+spoke*0.72,0.045,I.LIGHT)
					rod(point+spoke*0.54,point+spoke.rotated(Vector3.BACK,PI/4)*0.54,0.06,I.BASE)
			"Hook":
				var aim := Vector3.FORWARD
				rod(point,point+aim*1.55,0.26,I.DARK,8)
				rod(point+aim*1.36,point+aim*1.5,0.3,I.LIGHT,8)
				for side: int in [-1,1]:
					rod(point+aim*1.6,point+aim+Vector3.RIGHT*side*0.45,0.08,I.LIGHT)
			"Boiler":
				rod(base,point+Vector3.UP*0.5,0.39,I.TRIM,8)
				rod(point,point+Vector3.RIGHT*0.42,0.18,I.LIGHT)
				rod(point,point+Vector3.UP*1.2,0.15,I.DARK)
			_:
				rod(point-Vector3.BACK*0.35,point+Vector3.BACK*0.35,0.08,I.LIGHT)
		finish(label+"Gear")
	for k: int in 3:
		var p := Vector3([-2.45,2.45,-2.45][k],0,[1.85,1.85,5.6][k])
		var label: String = ["Cannonballs","Planks","FuelCans"][k]
		box(walk,label,p+Vector3.UP*0.5,Vector3(0.85,1,0.85))
		rod(p,p+Vector3.UP,0.42,I.BASE,8)
		for y: float in [0.15,0.85]:
			rod(p+Vector3.UP*y,p+Vector3.UP*(y+0.1),0.44,[I.DARK,I.LIGHT,I.TRIM][k],8)
		finish(label)

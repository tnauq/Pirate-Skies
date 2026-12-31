extends Node3D

const I := LowPoly.Ink
const STATIONS := {
	"Wheel": [Vector3(0,0,5), Vector3(0,1.2,5.8)],
	"Height": [Vector3(1.5,0,3.5), Vector3(2.3,1.2,3.3)],
	"Sails": [Vector3(-1.5,0,-3), Vector3(-2.3,1,-3)],
	"Boiler": [Vector3(-1.5,0,3.5), Vector3(-2.3,1,3.5)],
	"Port": [Vector3(-1.5,0,0), Vector3(-2.2,1,0)],
	"Starboard": [Vector3(1.5,0,0), Vector3(2.2,1,0)],
	"Pump": [Vector3(1.5,0,-3), Vector3(2.3,1,-3)],
	"Hook": [Vector3(1.5,0,-5), Vector3(1.5,1,-5.9)]
}
var pen := LowPoly.new()
var paint: ShaderMaterial = preload("res://game/look/troposphere.tres").duplicate()
var walk: StaticBody3D

func _ready() -> void:
	walk = StaticBody3D.new()
	paint.set_shader_parameter("base", Color("aa5331"))
	paint.set_shader_parameter("trim", Color("e34329"))
	paint.set_shader_parameter("glow", Color("fff2c2"))
	paint.set_shader_parameter("fog_end", 740.0)
	walk.name = "Walk"
	add_child(walk)
	box(walk,"Deck",Vector3(0,-0.15,0),Vector3(6,0.3,14))
	var hit := Area3D.new()
	hit.name = "Hit"
	hit.collision_layer = 2
	hit.collision_mask = 0
	add_child(hit)
	box(hit,"Hull",Vector3(0,-1.45,0),Vector3(5.6,2.9,15))
	box(hit,"Mast",Vector3(0,7,-5.8),Vector3(0.5,14,0.5))
	box(hit,"Canvas",Vector3(0.45,8,0),Vector3(1,9,11))
	hull()
	rig()
	fittings()

func box(body: Node3D, label: String, center: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var node := CollisionShape3D.new()
	node.name = label
	node.shape = shape
	node.position = center
	body.add_child(node)

func finish(label: String) -> void:
	var body := pen.build(paint)
	var mesh := body.get_child(0) as MeshInstance3D
	body.remove_child(mesh)
	body.free()
	mesh.name = label
	add_child(mesh)
	pen = LowPoly.new()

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
	pen.band(keel,outline(-1,0.96),I.DARK)
	keel.reverse()
	pen.face(keel,I.DARK)
	pen.band(outline(-1,0.96),outline(-0.8,0.99),I.LIGHT)
	pen.band(outline(-0.8,0.99),outline(0,1),I.TRIM)
	pen.face(outline(0,1),I.BASE)
	for side: int in [-1,1]:
		var x := side*2.95
		for z: int in range(-6,7,2):
			rod(Vector3(x,-0.1,z),Vector3(x,0.7,z),0.07,I.DARK)
			rod(Vector3(x*0.81,-1.45,z),Vector3(x*0.91,-1.45,z),0.23,I.LIGHT)
		rod(Vector3(x,0.65,-7),Vector3(x,0.65,7),0.09,I.LIGHT)
		box(walk,"Rail%d"%side,Vector3(x,0.35,0),Vector3(0.1,0.7,14))
	finish("Hull")

func rig() -> void:
	var peak := Vector3(0,14,-5.8)
	rod(Vector3(0,0,-5.8),peak,0.22,I.DARK)
	box(walk,"Mast",Vector3(0,7,-5.8),Vector3(0.46,14,0.46))
	rod(Vector3(0,3.4,-6),Vector3(0,3.4,7),0.13,I.LIGHT)
	rod(Vector3(0,12,-6),Vector3(0,14,2),0.11,I.BASE)
	for side: int in [-1,1]:
		rod(peak,Vector3(side*2.9,0.65,-6),0.04,I.DARK)
		rod(Vector3(0,14,2),Vector3(side*2.9,0.65,6),0.04,I.DARK)
	rod(peak,Vector3(-2.3,1,-3),0.04,I.LIGHT)
	finish("Rig")
	# Two-sided panels with a full belly and a scarlet foot.
	var foot := [Vector3(0,3.6,-5.6),Vector3(1.1,3.6,0),Vector3(0,3.6,6.6)]
	var head := [Vector3(0,12,-5.6),Vector3(0.66,12.9,-2.0),Vector3(0,13.8,1.9)]
	for i: int in 2:
		for stripe: int in 3:
			var a := float([0,0.14,0.88][stripe])
			var b := float([0.14,0.88,1][stripe])
			var panel := PackedVector3Array([foot[i].lerp(head[i],a),foot[i+1].lerp(head[i+1],a),
				foot[i+1].lerp(head[i+1],b),foot[i].lerp(head[i],b)])
			var ink := I.GLOW if stripe == 1 else I.TRIM
			pen.face(panel,ink)
			pen.face([panel[0],panel[3],panel[2],panel[1]],ink)
	# A compass star on the port and starboard faces of the canvas.
	for side: int in [-1,1]:
		var center := Vector3(0.88+0.12*side,8,-1)
		for k: int in 8:
			var ray := Vector3.UP.rotated(Vector3.RIGHT,PI*k/4)
			var tip := center+ray*(2.3 if k%2 == 0 else 1.3)
			tip.x -= absf(ray.z)*0.33 + ray.y*0.09
			for edge: int in [-1,1]:
				var corner := center+ray.rotated(Vector3.RIGHT,edge*PI/8)*0.68
				var face := PackedVector3Array([center,tip,corner])
				var ink := I.DARK if edge==1 else I.TRIM
				pen.face(face,ink)
				face.reverse()
				pen.face(face,ink)
	finish("Sail")

func fittings() -> void:
	for label: String in STATIONS:
		var stand := Marker3D.new()
		stand.name = label
		stand.position = STATIONS[label][0]
		add_child(stand)
		var point: Vector3 = STATIONS[label][1]
		stand.look_at(to_global(Vector3(point.x,0,point.z)))
		var hold := Marker3D.new()
		hold.name = "Hold"
		stand.add_child(hold)
		hold.global_position = to_global(point)
		var base := Vector3(point.x,0,point.z)
		box(walk,label,base+Vector3.UP*0.55,Vector3(0.65,1.1,0.75))
		rod(base,point,0.12 if label in ["Height","Wheel","Pump"] else 0.28,I.DARK)
		match label:
			"Wheel":
				for k: int in 8:
					var spoke := Vector3.RIGHT.rotated(Vector3.BACK,k*PI/4)
					rod(point,point+spoke*0.72,0.045,I.LIGHT)
					rod(point+spoke*0.54,point+spoke.rotated(Vector3.BACK,PI/4)*0.54,0.06,I.BASE)
			"Port","Starboard","Hook":
				var aim := Vector3.FORWARD if label=="Hook" else Vector3.RIGHT*signf(point.x)
				rod(point,point+aim*1.55,0.26,I.DARK,8)
				rod(point+aim*1.36,point+aim*1.5,0.3,I.LIGHT,8)
				if label=="Hook":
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
		var p := Vector3([-2.45,2.45,-2.45][k],0,[1.7,1.7,5.6][k])
		var label: String = ["Cannonballs","Planks","FuelCans"][k]
		box(walk,label,p+Vector3.UP*0.5,Vector3(0.85,1,0.85))
		rod(p,p+Vector3.UP,0.42,I.BASE,8)
		for y: float in [0.15,0.85]:
			rod(p+Vector3.UP*y,p+Vector3.UP*(y+0.1),0.44,[I.DARK,I.LIGHT,I.TRIM][k],8)
		finish(label)

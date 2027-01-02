extends RefCounted
const I := LowPoly.Ink
const U := Vector3.UP
const X := Vector3.RIGHT
const Z := Vector3.BACK
const Foil := preload("foil.gd")
const TIP := Foil.KEEL-Foil.HEIGHT
# The basket is a rigid assembly built in its original local coordinates.
const FLOOR := -12.4
const DROP := TIP+9.76
const CENTER := Vector3(0,FLOOR,1)
const EYE := Vector3(0,FLOOR+DROP+1.57,1.72)
const RADIUS := 1.58
var pen: LowPoly
var rod: Callable
var finish: Callable
var body := StaticBody3D.new()

func build(ship: Node3D, stroke: Callable, commit: Callable) -> PackedVector3Array:
	rod = stroke
	finish = commit
	body.name = "Lookout"
	ship.add_child(body)
	pen = ship.get("pen")
	var blade_root := fin()
	finish.call("Fin")
	pen = ship.get("pen")
	shaft()
	finish.call("ShaftLip")
	pen = ship.get("pen")
	basket()
	var platform: MeshInstance3D = finish.call("Basket")
	platform.position.y = DROP
	body.position.y = DROP
	return blade_root

## Cut the same rectangular shaft through deck and keel.
static func opening(mesh: LowPoly, ring: PackedVector3Array, ink: LowPoly.Ink, bottom: bool) -> void:
	var w := 1.56 if bottom else 3.0
	var h := ring[0].y
	var scale_xz := w/3
	var a := Vector3(-w,h,0.66)
	var b := Vector3(w,h,0.66)
	var c := Vector3(w,h,1.96)
	var d := Vector3(-w,h,1.96)
	var sections := [
		[a,Vector3(-w,h,-7*scale_xz),Vector3(0,h,-10*scale_xz),Vector3(w,h,-7*scale_xz),b],
		[d,c,Vector3(w,h,7*scale_xz),Vector3(2*scale_xz,h,8*scale_xz),
			Vector3(-2*scale_xz,h,8*scale_xz),Vector3(-w,h,7*scale_xz)],
		[a,Vector3(-0.57,h,0.66),Vector3(-0.57,h,1.96),d],
		[Vector3(0.57,h,0.66),b,c,Vector3(0.57,h,1.96)]]
	for section: Array in sections:
		if bottom:
			section.reverse()
		mesh.face(section,ink)

func tube(a: Vector3,b: Vector3,r: float,ink: LowPoly.Ink,n: int = 6) -> void:
	rod.call(a,b,r,ink,n)

func both(points: PackedVector3Array, ink: LowPoly.Ink) -> void:
	pen.face(points,ink)
	points.reverse()
	points.insert(0,points[-1])
	points.resize(points.size()-1)
	pen.face(points,ink)

func fin() -> PackedVector3Array:
	var previous := PackedVector3Array()
	for row: Vector3 in Foil.ROWS:
		var front := Vector3(0,Foil.KEEL-row.x,row.y)
		# Carry the trailing edge directly into the blade, leaving space behind the basket.
		var aft := 5.1-0.045*(row.x-1.85) if row.x>=1.85 else row.z
		var rear := Vector3(0,Foil.KEEL-row.x,aft)
		var thickness := lerpf(1.03,0.65,row.x/Foil.HEIGHT)
		var ring := PackedVector3Array()
		for side: int in [1,-1]:
			var wing := PackedVector3Array()
			for i: int in 7:
				var p := front.lerp(rear,i/6.0)
				p.x = side*thickness*float([0.12,0.73,1,1,1,0.77,0.12][i])
				# Keep the leading shoulder outside the rectangular ladder shaft.
				if i==1:
					p.z = minf(p.z,0.61)
					p.x = side*maxf(absf(p.x),0.62)
				# The last two panels widen into a swept point beyond the ladder.
				if i in [4,5]:
					var t := smoothstep(4.1,10.2,row.x)
					p.z = lerpf(p.z,2.71 if i==4 else 4.13,t)
				wing.append(p)
			if side<0:
				wing.reverse()
			ring.append_array(wing)
		if not previous.is_empty():
			for i: int in ring.size():
				var j := (i+1)%ring.size()
				var stripe := mini(i,12-i)
				var ink := I.TRIM if stripe in [1,2,3,4] else I.DARK
				if row.x<=0.52:
					ink = I.LIGHT
				both([ring[i],ring[j],previous[j],previous[i]],ink)
				tube(ring[i],previous[i],0.044 if i%7 in [1,5] else 0.025,I.LIGHT)
				if row.x in [1.85,8.4]:
					tube(ring[i],ring[j],0.05,I.DARK)
		previous = ring
	# The six aft vertices are shared with the ram, so there is no separate socket.
	return previous.slice(4,10)

func shaft() -> void:
	# Hinged cover is its own mesh with local origin on the aft hinge.
	var lid := PackedVector3Array([Vector3(-0.58,0,-1.31),Vector3(0.58,0,-1.31),
		Vector3(0.58,0,0),Vector3(-0.58,0,0)])
	both(lid,I.TRIM)
	for i: int in 4:
		tube(lid[i-1],lid[i],0.041,I.LIGHT)
	for z: float in [-0.21,-1.1]:
		tube(Vector3(-0.57,0,z),Vector3(0.57,0,z),0.033,I.DARK)
	tube(Vector3(-0.14,0.05,-0.94),Vector3(0.14,0.05,-0.94),0.04,I.LIGHT)
	var hatch: MeshInstance3D = finish.call("Hatch")
	hatch.position = Vector3(0,0.027,1.96)
	pen = hatch.get_parent().get("pen")
	for side: int in [-1,1]:
		var a := Vector3(0.30*side,-0.05,1.29)
		tube(a,a+U*(FLOOR+DROP+0.1),0.047,I.DARK)
		for y: int in range(-15,0,2):
			tube(a+U*y,a+U*(y+0.14),0.061,I.GLOW)
		var p := Vector3(0.575*side,0,0.66)
		both([p,p+Z*1.3,p+Z*1.3-U*(-TIP-0.03),p-U*(-TIP-0.03)],I.DARK)
	for z: float in [0.66,1.96]:
		var a := Vector3(-0.575,0,z)
		both([a,a+X*1.15,a+X*1.15-U*(-TIP-0.03),a-U*(-TIP-0.03)],I.TRIM)
	for i: int in range(1,ceili(-(FLOOR+DROP)/0.32)):
		var p := Vector3(0,-i*0.32,1.29)
		tube(p-X*0.32,p+X*0.32,0.033,I.LIGHT)
		if i%3==1:
			tube(p-Z*0.29,p,0.047,I.DARK)
	var frame := PackedVector3Array([Vector3(-0.6,0,0.63),Vector3(0.6,0,0.63),
		Vector3(0.6,0,1.99),Vector3(-0.6,0,1.99)])
	for j: int in 4:
		tube(frame[j-1],frame[j],0.043,I.LIGHT)
		tube(frame[j],frame[j]+U*0.05,0.057,I.DARK)
	finish.call("Ladder")
	var bottom := CENTER+U*DROP
	tube(bottom-U*0.18,Z-U*0.055,0.145,I.DARK,12)
	for y: float in [FLOOR+DROP, TIP, -0.22]:
		tube(Z+U*y,Z+U*(y+0.14),0.19,I.LIGHT,12)
	tube(bottom-U*0.18,bottom+U*0.045,0.255,I.LIGHT,12)
	finish.call("NestMast")
	pen = hatch.get_parent().get("pen")
	# Cover the forward and aft ends of the bottom around the ladder opening.
	for section: Vector2 in [Vector2(0.45,0.66),Vector2(1.96,2.81)]:
		var a := U*TIP+Z*section.x
		var b := U*TIP+Z*section.y
		both([a-X*0.46,a+X*0.46,b+X*0.46,b-X*0.46],I.DARK)

func collision(label: String, shape: Shape3D, p: Vector3) -> void:
	var node := CollisionShape3D.new()
	node.shape = shape
	node.name = label
	node.position = p
	body.add_child(node)

func basket() -> void:
	var mast := CylinderShape3D.new()
	mast.radius = 0.17
	mast.height = 2.64
	collision("Centerpost",mast,CENTER+U*1.32)
	var floor_shape := CylinderShape3D.new()
	floor_shape.height = 0.14
	floor_shape.radius = RADIUS
	collision("Floor",floor_shape,CENTER-U*0.07)
	# A clear central pane leaves the vertical view open. The rim carries the deck planks.
	for i: int in 32:
		var a := X.rotated(U,-TAU*i/32)
		var b := X.rotated(U,-TAU*(i+1)/32)
		var p := CENTER+a*RADIUS
		var q := CENTER+b*RADIUS
		both([CENTER+a*1.13,p,q,CENTER+b*1.13],I.BASE if i%4 else I.TRIM)
		both([p,q,q-U*0.23,p-U*0.23],I.DARK)
		tube(p,q,0.048,I.LIGHT)
		tube(p-U*0.24,q-U*0.24,0.042,I.LIGHT)
		tube(CENTER+a*1.13,CENTER+b*1.13,0.042,I.LIGHT)
		tube(p,p-a*0.45,0.015,I.DARK)
		for height: float in [0.39,0.88]:
			tube(p+U*height,q+U*height,0.017,I.DARK)
		if i%4==0:
			tube(p,p+U*0.95,0.035,I.LIGHT)
			tube(p+U*0.88,p+U*0.97,0.055,I.GLOW)
		if i%8==4:
			tube(CENTER-U*0.14,p-U*0.14,0.043,I.DARK)
		var guard := BoxShape3D.new()
		guard.size = Vector3(0.045,0.92,p.distance_to(q)+0.015)
		collision("Guard%d"%i,guard,(p+q)*0.5+U*0.46)
		(body.get_child(-1) as CollisionShape3D).rotation.y = -TAU*(i+0.5)/32

extends RefCounted
## Geometry in ship space. Moving parts are built around their own pivots.
const I := LowPoly.Ink
const U := Vector3.UP
const LENGTH := 2.55
var rod: Callable
var finish: Callable
var out: Vector3
var right: Vector3
var label: String

func build(stand: Marker3D, stroke: Callable, commit: Callable) -> void:
	rod = stroke
	finish = commit
	label = stand.name
	out = Vector3.RIGHT*signf(stand.position.x)
	right = out.cross(U)
	scope()
	wheel(-1,"Traverse")
	wheel(1,"Elevation")
	loader()
	lever()
	gunport(stand)

func part(suffix: String, pivot: Vector3) -> MeshInstance3D:
	var mesh: MeshInstance3D = finish.call(label+suffix)
	mesh.position = pivot
	return mesh

func tube(a: Vector3, b: Vector3, radius: float, ink: LowPoly.Ink, sides: int = 12) -> void:
	rod.call(a,b,radius,ink,sides)

func hoop(center: Vector3, axis: Vector3, radius: float, thickness: float, ink: LowPoly.Ink) -> void:
	var arm := (U if absf(axis.y)<0.9 else right)*radius
	for i: int in 20:
		tube(center+arm.rotated(axis,TAU*i/20),center+arm.rotated(axis,TAU*(i+1)/20),thickness,ink,6)

func scope() -> void:
	var base := out*2.55
	tube(base,base+U*0.12,0.34,I.LIGHT)
	tube(base+U*0.12,base+U*0.56,0.23,I.TRIM)
	tube(base+U*0.56,base+U*1.99,0.142,I.DARK,16)
	for y: float in [0.17,0.48,0.58,1.04,1.41,1.62,1.86]:
		tube(base+U*y,base+U*(y+0.057),0.252 if y<0.55 else 0.175,I.LIGHT,16)
	var eye := base+U*1.52
	tube(eye,eye-out*0.43,0.124,I.LIGHT,16)
	tube(eye-out*0.3,eye-out*0.46,0.145,I.DARK,16)
	tube(eye-out*0.46,eye-out*0.47,0.106,I.LIGHT,16)
	tube(eye-out*0.47,eye-out*0.48,0.085,I.GLOW,16)
	var head := base+U*1.96
	tube(head-out*0.12,head+out*0.27,0.156,I.DARK,16)
	tube(head+out*0.22,head+out*0.32,0.176,I.LIGHT,16)
	tube(head+out*0.32,head+out*0.33,0.13,I.GLOW,16)
	for side: int in [-1,1]:
		var hub := base+right*side*0.285+U*1.04
		tube(base+U*1.04,hub,0.074,I.LIGHT)
		if side>0:
			var elbow := hub-right*0.16
			tube(elbow,elbow-out*0.33,0.058,I.DARK)
			tube(elbow-out*0.33,hub-out*0.33,0.063,I.LIGHT)
			continue
		tube(hub,hub-out*0.33,0.07,I.DARK)
		tube(hub-out*0.14,hub-out*0.21,0.107,I.TRIM)
		tube(base+right*side*0.14+U*0.2,hub,0.032,I.LIGHT)
	part("Periscope",Vector3.ZERO)

func wheel(side: int, suffix: String) -> void:
	var radius := 0.196
	hoop(Vector3.ZERO,out,radius,0.029,I.LIGHT)
	for i: int in 6:
		var spoke := U.rotated(out,TAU*i/6)
		tube(Vector3.ZERO,spoke*radius,0.014,I.LIGHT,6)
	tube(-out*0.055,out*0.055,0.069,I.DARK)
	tube(-out*0.07,-out*0.055,0.045,I.LIGHT,8)
	var crank := right*side*radius
	tube(crank,crank-out*0.145,0.032,I.TRIM if side>0 else I.BASE)
	tube(crank-out*0.145,crank-out*0.162,0.036,I.LIGHT)
	part(suffix,out*2.22+right*side*0.285+U*1.04)

func loader() -> void:
	var p := out*2.16-right*0.584
	tube(p,p+U*0.08,0.21,I.LIGHT)
	tube(p+U*0.08,p+U*0.71,0.163,I.DARK,16)
	for y: float in [0.1,0.48,0.64]:
		tube(p+U*y,p+U*(y+0.045),0.178,I.LIGHT,16)
	hoop(p+U*0.72,U,0.152,0.025,I.LIGHT)
	part("Cylinder",Vector3.ZERO)
	# The loaded ball sits just inside the brass lip.
	for i: int in 8:
		var y := (i+0.5)/8.0
		tube(U*0.12*i/8,U*0.12*(i+1)/8,0.12*sqrt(1-y*y),I.DARK,16)
	part("Round",p+U*0.71).hide()

func lever() -> void:
	var base := out*2.13+right*0.584
	tube(base,base+U*0.075,0.21,I.DARK)
	tube(base+U*0.075,base+U*0.145,0.155,I.LIGHT)
	var pivot := base+U*0.15
	tube(pivot-right*0.1,pivot+right*0.1,0.084,I.DARK)
	for i: int in range(-4,5):
		var ray := U.rotated(right,i*0.12)
		var a := pivot+right*0.065
		tube(a+ray*0.32,a+ray.rotated(right,0.12)*0.32,0.025,I.LIGHT,6)
		tube(a+ray*0.32,a+ray*0.356,0.012,I.DARK,6)
		if absi(i)==4:
			tube(a,a+ray*0.32,0.018,I.LIGHT)
	part("Quadrant",Vector3.ZERO)
	tube(Vector3.ZERO,U*0.7,0.038,I.DARK)
	tube(U*0.08,U*0.56,0.046,I.TRIM)
	tube(U*0.54,U*0.59,0.055,I.LIGHT)
	tube(U*0.7-right*0.12,U*0.7+right*0.12,0.055,I.TRIM)
	for side: int in [-1,1]:
		tube(U*0.7+right*side*0.12,U*0.7+right*side*0.14,0.06,I.LIGHT)
	part("Johnson",pivot)

func gunport(stand: Marker3D) -> void:
	var base := U*(-2.75)
	tube(base+out*1.96,base+out*2.65,0.59,I.DARK,16)
	tube(base+out*2.57,base+out*2.76,0.62,I.LIGHT,16)
	tube(base+out*2.76,base+out*2.92,0.51,I.TRIM,16)
	tube(base+out*2.92,base+out*3.06,0.43,I.DARK,16)
	for i: int in 12:
		var bolt := base+U.rotated(out,TAU*i/12)*0.555
		tube(bolt+out*2.76,bolt+out*2.79,0.037,I.DARK,6)
	part("Socket",Vector3.ZERO)
	var f := Vector3.FORWARD
	tube(-f*0.17,f*LENGTH,0.235,I.DARK,16)
	tube(-f*0.08,f*0.48,0.305,I.DARK,16)
	for t: float in [0.33,0.58,1.87,2.29]:
		tube(f*t,f*(t+0.085),0.32 if t<0.4 else 0.273,I.LIGHT,16)
	tube(f*2.38,f*LENGTH,0.285,I.LIGHT,16)
	tube(f*LENGTH,f*(LENGTH+0.005),0.13,I.DARK,16)
	var barrel := part("Barrel",base+out*3.05)
	barrel.set_script(preload("broadside.gd"))
	barrel.call("mount",stand,LENGTH)

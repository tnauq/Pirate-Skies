extends RefCounted
## Swept hexagonal hawser. Use the spare length to solve for the belly of a parabola.
const STEPS := 32
const RADIUS := 0.145

static func sag(a: Vector3,b: Vector3,length: float) -> float:
	if length <= a.distance_to(b):
		return 0
	var lo := 0.0
	var hi := length*0.5
	for iteration: int in 10:
		var drop := (lo+hi)*0.5
		var total := 0.0
		var prev := a
		for j: int in 16:
			var u := (j+1)/16.0
			var p := a.lerp(b,u)+Vector3.DOWN*4*u*(1-u)*drop
			total += prev.distance_to(p)
			prev = p
		if total < length:
			lo = drop
		else:
			hi = drop
	return (lo+hi)*0.5

static func build(a: Vector3,b: Vector3,length: float) -> ArrayMesh:
	var drop := sag(a,b,length)
	var side := (b-a).cross(Vector3.UP).normalized()
	if side.is_zero_approx():
		side = Vector3.FORWARD
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j: int in STEPS+1:
		var u := float(j)/STEPS
		var center := a.lerp(b,u)+Vector3.DOWN*4*u*(1-u)*drop
		var normal := side.cross(b-a+Vector3.DOWN*4*(1-2*u)*drop).normalized()
		for k: int in 6:
			var angle := TAU*k/6.0
			var rim := normal*cos(angle)+side*sin(angle)
			var base := Color("d79a57") if drop > 0 else Color("ffdd72")
			var shade := 0.48+0.41*rim.y+0.11*cos((k+j)*TAU/3)
			surface.set_color(Color("351f24").lerp(base,clampf(shade,0,1)))
			surface.add_vertex(center+rim*RADIUS)
			if j > 0:
				var i := (j-1)*6+k
				var n := (j-1)*6+(k+1)%6
				for index: int in [i,n,i+6,n,n+6,i+6]:
					surface.add_index(index)
	return surface.commit()

extends RefCounted
## A flat pattern cut to the gaff, then billowed in ship space.
const I := LowPoly.Ink
const Foil := preload("foil.gd")

static func cloth(p: Vector2) -> Vector3:
	var chord := Foil.chord(p.y)
	var t := clampf(inverse_lerp(chord.x,chord.y,p.x),0,1)
	var belly := (chord.y-chord.x)*0.145*sin(PI*t)*sin(PI*p.y/Foil.HEIGHT)
	return Vector3(belly,Foil.ROOT+p.y,p.x)

static func both(pen: LowPoly, vertices: PackedVector3Array, ink: LowPoly.Ink) -> void:
	pen.face(vertices,ink)
	vertices.reverse()
	pen.face(vertices,ink)

static func build(pen: LowPoly) -> void:
	cells(pen,false)

static func seams(pen: LowPoly) -> void:
	cells(pen,true)

static func cells(pen: LowPoly, lines: bool) -> void:
	var radius := 0.94
	var border := Foil.pattern()
	for col: int in range(-4,6):
		for row: int in range(-1,8):
			var center := Vector2(col*1.5,(row+0.5*(col%2))*sqrt(3.0))*radius
			var hex := PackedVector2Array()
			for k: int in 6:
				hex.append(center+Vector2.RIGHT.rotated(k*PI/3)*radius)
			for cut: PackedVector2Array in Geometry2D.intersect_polygons(hex,border):
				var mid := Vector2.ZERO
				for p: Vector2 in cut:
					mid += p
				mid /= cut.size()
				var ink := I.TRIM if (col+row*2)%5 else I.BASE
				for j: int in cut.size():
					var a := cut[j-1]
					var b := cut[j]
					var chord := Foil.chord(mid.y)
					var edge := minf(minf(mid.y,Foil.HEIGHT-mid.y),minf(mid.x-chord.x,chord.y-mid.x))
					var inset := 0.045 if edge>0.55 else 0.095
					var u := cloth(a.lerp(mid,inset))
					var v := cloth(b.lerp(mid,inset))
					if lines:
						both(pen,[cloth(a),cloth(b),v,u],I.GLOW if edge>0.55 else I.LIGHT)
					else:
						both(pen,[u,v,cloth(mid)],ink if edge>0.55 else I.DARK)

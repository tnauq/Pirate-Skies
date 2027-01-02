extends RefCounted
## Common broadside silhouette. Each row is distance from root, forward Z, aft Z.
const ROOT := 3.6
const KEEL := -3.25
const HEIGHT := 10.2
const ROWS := [
	Vector3(0,-5.6,6.6),Vector3(0.52,-5.02,6.09),Vector3(1.85,-3.85,5.1),
	Vector3(4.1,-2.52,4.02),Vector3(6.55,-1.44,3.47),Vector3(8.4,-0.65,3.26),
	Vector3(9.56,-0.10,3.04),Vector3(10.0,0.18,2.82),Vector3(HEIGHT,0.27,2.57)]

static func pattern() -> PackedVector2Array:
	var edge := PackedVector2Array()
	for row: Vector3 in ROWS:
		edge.append(Vector2(row.z,row.x))
	for i: int in range(ROWS.size()-1,-1,-1):
		edge.append(Vector2(ROWS[i].y,ROWS[i].x))
	return edge

static func chord(height: float) -> Vector2:
	for i: int in range(1,ROWS.size()):
		var a: Vector3 = ROWS[i-1]
		var b: Vector3 = ROWS[i]
		if height<=b.x:
			var p := a.lerp(b,inverse_lerp(a.x,b.x,height))
			return Vector2(p.y,p.z)
	return Vector2(ROWS[-1].y,ROWS[-1].z)

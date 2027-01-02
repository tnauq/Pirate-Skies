extends RefCounted
const I := LowPoly.Ink

static func build(pen: LowPoly, rod: Callable) -> void:
	for side: int in [-1,1]:
		var hub := Vector3(1.54*side,-2.57,6.8)
		rod.call(hub-Vector3.BACK*2,hub+Vector3.BACK*1.46,0.58,I.DARK,12)
		for z: float in [-1.4,-0.3,0.1,0.5,1.3]:
			rod.call(hub+Vector3.BACK*z,hub+Vector3.BACK*(z+0.13),0.64,I.LIGHT,12)
		rod.call(hub+Vector3.BACK*1.46,hub+Vector3.BACK*1.51,0.45,I.GLOW,12)
		rod.call(hub+Vector3.BACK*1.51,hub+Vector3.BACK*1.58,0.28,I.DARK,12)
		var tip := hub+Vector3(side*3.9,-0.48,2.6)
		for v: Vector3 in [Vector3.UP*0.22,Vector3.DOWN*0.22]:
			var wing := PackedVector3Array([hub+v-Vector3.BACK,tip,tip+Vector3.BACK*0.85,
				hub+v+Vector3.BACK*1.1])
			pen.face(wing,I.TRIM)
			wing.reverse()
			pen.face(wing,I.TRIM)
			rod.call(wing[3],tip,0.07,I.LIGHT)
		rod.call(hub+Vector3.BACK,tip+Vector3.BACK*0.85,0.08,I.DARK)
		for z: int in range(-5,6,2):
			var p := Vector3(side*2.99,-0.41,z)
			rod.call(p,p+Vector3(-0.08*side,-1.2,0),0.064,I.LIGHT)
			rod.call(p,p+Vector3.UP*0.42,0.075,I.DARK)

extends RefCounted
## A raised magma vent with a glowing bowl. Seed changes size and sides.

const PALETTE: Material = preload("res://game/look/surface.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var sides: int = 7 + seed
	var outer: float = 1.15 + float(seed) * 0.14
	var inner: float = outer * 0.62
	var bowl_r: float = outer * 0.28
	var rim_h: float = 0.42 + float(seed) * 0.05
	var depth: float = 0.35 + float(seed) * 0.04
	var wobble: float = rng.randf_range(0.04, 0.08)
	var ground := PackedVector3Array()
	var rim := PackedVector3Array()
	var lip := PackedVector3Array()
	var bowl := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var jiggle: float = 1.0 + sin(t * 2.0 + float(seed)) * wobble
		var x: float = cos(t)
		var z: float = sin(t)
		ground.append(Vector3(x * outer * jiggle, 0.0, z * outer * jiggle))
		rim.append(Vector3(x * outer * 0.9 * jiggle, rim_h, z * outer * 0.9 * jiggle))
		lip.append(Vector3(x * inner * jiggle, rim_h - 0.06, z * inner * jiggle))
		bowl.append(Vector3(x * bowl_r * jiggle, -depth, z * bowl_r * jiggle))
	var under := ground.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(ground, rim, I.BASE)
	pen.band(rim, lip, I.TRIM)
	pen.band(lip, bowl, I.DARK)
	pen.face(bowl, I.GLOW)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "MagmaVent"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(outer * 0.9, rim_h + 0.02, 0.0)
	body.add_child(hook)
	return body

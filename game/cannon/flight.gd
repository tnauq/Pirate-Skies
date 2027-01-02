class_name CannonFlight
extends RefCounted

const HULL_SIZE := Vector3(5.6,2.9,15)
var origin: Vector3
var velocity: Vector3
var point: Vector3
var elapsed := 0.0
var spent := false
var shooter: int
var victim: int

func _init(start: Vector3, launch: Vector3, drift: Vector3, source := 0, target := 1) -> void:
	origin = start
	point = start
	velocity = launch+drift
	shooter = source
	victim = target

# Target frame is centered on the hull collision box, below the walk surface.
func step(dt: float, frame: Transform3D, hull: Hull) -> HitReport:
	if spent:
		return null
	var previous := point
	elapsed += dt
	point = Shot.at(origin,velocity,elapsed)
	var local := frame.affine_inverse()
	var contact: Variant = AABB(-HULL_SIZE/2,HULL_SIZE).intersects_segment(local*previous,local*point)
	spent = not Shot.reaches(origin,point)
	if contact == null:
		return null
	var impact: Vector3 = frame*Vector3(contact)
	if not Shot.reaches(origin,impact):
		return null
	spent = true
	point = impact
	var report := HitReport.new()
	report.point = impact
	report.attacker = shooter
	report.victim = victim
	report.breaches = 1
	hull.hit(report.pressure,report.breaches)
	return report

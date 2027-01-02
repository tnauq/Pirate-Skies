class_name BowHook
extends RefCounted
## Solve the length constraint in relative space, then share the impulse.
signal struck(target: HookTarget)
var line := HookLine.new()
var target: HookTarget
var span := 0.0
var mass := 1.0

func fire(bow: Vector3, hit: HookTarget, weight := 1.0) -> bool:
	if target or not hit or weight <= 0 or hit.mass <= 0 or bow.is_equal_approx(hit.hold):
		return false
	if not line.attach(bow,hit.hold):
		return false
	target = hit
	mass = weight
	span = bow.distance_to(hit.hold)
	struck.emit(hit)
	return true

func solve(bow: Vector3, velocity: Vector3, dt: float) -> Vector3:
	if not target or dt <= 0:
		return velocity
	var relative := velocity-target.velocity
	var offset := bow-target.hold
	var predicted := offset+relative*dt
	if predicted.length() <= span:
		return velocity
	# Project only the excess beyond the sphere. This preserves slack travel
	# when a frame starts inside the sphere and ends outside it.
	var free := line.pull(predicted,relative,Vector3.ZERO,dt)
	var normal := predicted.normalized()
	var allowed := (span-offset.dot(normal))/dt
	var corrected := free+normal*(allowed-free.dot(normal))
	var impulse := (corrected-relative)/(1.0/mass+1.0/target.mass)
	target.velocity -= impulse/target.mass
	return velocity+impulse/mass

func cut() -> void:
	line.cut()
	target = null

func release() -> void:
	cut()

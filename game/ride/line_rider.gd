class_name LineRider
extends RefCounted

var feet := Vector3.ZERO
var velocity := Vector3.ZERO
var previous := Vector3.ZERO
var landed := false
var local_feet := Vector3.ZERO
var hook: BowHook
var anchor: HookTarget
var length := 0.0

func clip(line: BowHook, start: Vector3, momentum: Vector3) -> bool:
	if attached() or not line or not line.target:
		return false
	length = start.distance_to(line.target.hold)
	if length<.001 or length>Tune.number("hook.reach"):
		return false
	hook = line
	anchor = line.target
	previous = start
	feet = start
	velocity = momentum
	landed = false
	return true

func attached() -> bool:
	return hook!=null and hook.target!=null and hook.target==anchor

func release() -> void:
	hook = null
	anchor = null

# The caller supplies the hold at the end of the tick. A slack rope exerts
# no force. At full extension only outward relative velocity is constrained.
func step(dt: float) -> void:
	if dt<=0 or landed:
		return
	previous = feet
	velocity.y -= DeckWalker.GRAVITY*dt
	feet += velocity*dt
	if not attached():
		release()
		return
	var delta := feet-anchor.hold
	if delta.length()>=length:
		var radial := delta.normalized()
		feet = anchor.hold+radial*length
		velocity -= radial*maxf(0,(velocity-anchor.velocity).dot(radial))

# Compare the crossing point in the translating deck frame rather than
# testing only at the end, when a fast deck may already be past the rider.
func board(frame: Transform3D, speed: Vector3, dt: float, half := Vector2(3,7)) -> bool:
	if landed or attached():
		return false
	var local := frame.affine_inverse()
	var before := local*(previous+speed*dt)
	var after := local*feet
	if before.y<0 or after.y>0 or before.y<=after.y:
		return false
	var point := before.lerp(after,before.y/(before.y-after.y))
	if absf(point.x)>half.x or absf(point.z)>half.y:
		return false
	landed = true
	local_feet = Vector3(point.x,0,point.z)
	feet = frame*local_feet
	velocity = speed
	return true

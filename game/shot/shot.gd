class_name Shot
extends RefCounted
## Cannon-ball flight and aim. Every function is static. Meters and seconds.


static func at(from: Vector3, velocity: Vector3, seconds: float) -> Vector3:
	var drop: float = 0.5 * Tune.number("cannon.gravity") * seconds * seconds
	return from + velocity * seconds + Vector3(0.0, -drop, 0.0)


static func reaches(from: Vector3, to: Vector3) -> bool:
	return from.distance_to(to) <= Tune.number("cannon.range")


static func aim(from: Vector3, to: Vector3) -> Vector3:
	var delta: Vector3 = to - from
	var speed: float = Tune.number("cannon.speed")
	var gravity: float = Tune.number("cannon.gravity")
	var flat := Vector3(delta.x, 0.0, delta.z)
	var ground: float = flat.length()
	if ground < 0.0001:
		return _straight_up_or_down(delta.y, speed, gravity)
	var height: float = delta.y
	var speed2: float = speed * speed
	var disc: float = speed2 * speed2 - gravity * (gravity * ground * ground + 2.0 * height * speed2)
	if disc < 0.0:
		return Vector3.ZERO
	# Low (flatter) arc: the smaller elevation.
	var climb: float = (speed2 - sqrt(disc)) / (gravity * ground)
	var pitch: float = atan(climb)
	var heading: Vector3 = flat / ground
	return heading * (speed * cos(pitch)) + Vector3.UP * (speed * sin(pitch))


static func can_aim(side: int, bearing: float, pitch: float) -> bool:
	if side != -1 and side != 1:
		return false
	if pitch > Tune.number("cannon.aim_up") or pitch < -Tune.number("cannon.aim_down"):
		return false
	var from_beam: float = _wrap(bearing - 90.0 * float(side))
	return absf(from_beam) <= Tune.number("cannon.side_arc")


static func _straight_up_or_down(height: float, speed: float, gravity: float) -> Vector3:
	if absf(height) < 0.0001:
		return Vector3.ZERO
	# Direct shot: down if the target is below, otherwise up. That is the flatter path.
	var sign: float = 1.0 if height > 0.0 else -1.0
	var launch: float = sign * speed
	var disc: float = launch * launch - 2.0 * gravity * height
	if disc < -0.0001:
		return Vector3.ZERO
	return Vector3(0.0, launch, 0.0)


static func _wrap(degrees: float) -> float:
	return fposmod(degrees + 180.0, 360.0) - 180.0

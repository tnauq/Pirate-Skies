extends RefCounted
## The real wind field. Changes smoothly with place, height and time, weakens toward space.
## Spatial terms are periodic with the map side so it matches across the edges.
## Temporal term rotates the direction slowly so no direction dominates over an hour.

const BASE_SPEED: float = 12.0
const SPACE_SCALE: float = 8000.0
const TEMPORAL_RATE: float = 0.1  # degrees per second. 360 degrees in one hour.


static func at(place: Vector3, seconds: float) -> Vector3:
	var side: float = Tune.number("world.side")
	var phase_x: float = TAU * place.x / side
	var phase_z: float = TAU * place.z / side
	var spatial: float = (
		20.0 * sin(phase_x)
		+ 15.0 * cos(phase_z)
		+ 10.0 * sin(2.0 * phase_x + phase_z)
	)
	var angle: float = fposmod(spatial + TEMPORAL_RATE * seconds, 360.0)
	var strength: float = BASE_SPEED * exp(-maxf(place.y, 0.0) / SPACE_SCALE)
	var rad: float = deg_to_rad(angle)
	# North is -Z: a northward wind has a negative Z component.
	return Vector3(sin(rad), 0.0, -cos(rad)) * strength

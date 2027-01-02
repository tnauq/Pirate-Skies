class_name Ground
extends RefCounted

const SPIRE := Vector3(0, 62, 105)
const RADIUS := 9.0

static func below(place: Vector3) -> float:
	return ahead(place, Vector3.ZERO, 0)

## Closest approach on the whole segment catches even a narrow column.
static func ahead(place: Vector3, direction: Vector3, distance: float) -> float:
	var axis := Vector2(direction.x, direction.z).normalized()
	var delta := Vector2(SPIRE.x-place.x, SPIRE.z-place.z)
	var offset := delta - axis * clampf(delta.dot(axis),0,maxf(distance,0))
	return place.y - (SPIRE.y if offset.length() <= RADIUS else 0.0)

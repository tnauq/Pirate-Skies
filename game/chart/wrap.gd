class_name Wrap
extends RefCounted
## Distances and directions on a map that wraps east to west and north to south. Height never wraps.
##
## The map is a square `world.side` across with its middle at zero. North is -Z and east is +X.


## The shortest way from one place to another. At exactly half the map, either way is as short.
static func offset(from: Vector3, to: Vector3) -> Vector3:
	var side: float = Tune.number("world.side")
	return Vector3(_short(to.x - from.x, side), to.y - from.y, _short(to.z - from.z, side))


## The same place, written as a point inside the map.
static func home(at: Vector3) -> Vector3:
	return offset(Vector3.ZERO, at)


## Degrees clockwise from north, the short way there. Never reaches 360.
static func bearing(from: Vector3, to: Vector3) -> float:
	var way: Vector3 = offset(from, to)
	return fposmod(rad_to_deg(atan2(way.x, -way.z)), 360.0)


## Minutes to fly there at cruising speed, not counting any climb.
static func minutes(from: Vector3, to: Vector3) -> float:
	var way: Vector3 = offset(from, to)
	return Vector2(way.x, way.z).length() / Tune.number("ship.cruise") / 60.0


## Minutes to reach the other place's height at full speed. Going down is quicker than going up.
static func climb_minutes(from: Vector3, to: Vector3) -> float:
	var rise: float = to.y - from.y
	return absf(rise) / Tune.number("ship.climb" if rise > 0.0 else "ship.descend") / 60.0


static func _short(gap: float, side: float) -> float:
	return fposmod(gap + side / 2.0, side) - side / 2.0

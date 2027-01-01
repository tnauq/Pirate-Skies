class_name ChartTable
extends RefCounted
## A wrapping chart centred on the ship. The pin uses the nearest copy.

var ship: Vector3 = Vector3.ZERO
var pin: Vector3 = Vector3.ZERO
var pinned: bool = false
var places: Array[ChartPlace] = []


func add_place(place_name: String, at: Vector3, found: bool) -> ChartPlace:
	var place: ChartPlace = ChartPlace.new(place_name, at, found)
	places.append(place)
	return place


func set_pin(at: Vector3) -> void:
	pin = at
	pinned = true


func shown_places() -> Array[ChartPlace]:
	var found: Array[ChartPlace] = []
	for place: ChartPlace in places:
		if place.found:
			found.append(place)
	return found


func pin_offset() -> Vector3:
	return Wrap.offset(ship, pin)


func pin_bearing() -> float:
	return Wrap.bearing(ship, pin)


func pin_height() -> float:
	return pin.y - ship.y


func pin_climb_minutes() -> float:
	return Wrap.climb_minutes(ship, pin)


## Chart square 0..1, ship at the middle. +X is east, +Y is south.
func on_chart(at: Vector3) -> Vector2:
	var way: Vector3 = Wrap.offset(ship, at)
	var side: float = Tune.number("world.side")
	return Vector2(0.5 + way.x / side, 0.5 + way.z / side)

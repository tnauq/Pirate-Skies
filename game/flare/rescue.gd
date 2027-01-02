class_name Rescue
extends RefCounted
## Where one sailor is, and what falling, a flare, lava, a sinking and a landing do.


enum Place { ABOARD, ASHORE, FALLING, DEAD }

var place: Place = Place.ABOARD
var flares: int = 1
var home: int = 1
var deaths: int = 0


func fell() -> void:
	if place == Place.ABOARD or place == Place.ASHORE:
		place = Place.FALLING


func landed(on_deck: bool) -> void:
	if place != Place.FALLING:
		return
	place = Place.ABOARD if on_deck else Place.ASHORE


func touched_lava() -> void:
	if place == Place.ABOARD:
		return
	place = Place.DEAD
	deaths += 1
	place = Place.ABOARD


func ship_sank() -> void:
	home += 1
	if place == Place.ABOARD:
		place = Place.FALLING


func fire(at: Vector3, carrying: bool) -> Dictionary:
	if place == Place.ABOARD or place == Place.DEAD or flares < 1:
		return _shot(false, false, Vector3.ZERO)
	flares -= 1
	place = Place.ABOARD
	return _shot(true, carrying, at if carrying else Vector3.ZERO)


func _shot(used: bool, dropped: bool, at: Vector3) -> Dictionary:
	return { "place": place, "dropped": dropped, "at": at, "used": used, "home": home }

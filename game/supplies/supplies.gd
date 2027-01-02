class_name Supplies
extends RefCounted
## Balls, planks and fuel cans a sloop carries, and an outpost restock.

## Sea of Thieves sloop spawn: 40 cannonballs, 15 planks. One barrel of each holds 100.
## Fuel cans have no SoT match; start at 5 so a new ship can boost three times, cap 100 like a barrel.
## An outpost restock is one Merchant Alliance crate (50) of each kind, never past the cap.
const BALL_START: int = 40
const PLANK_START: int = 15
const CAN_START: int = 5
const BARREL_CAP: int = 100
const CRATE: int = 50

var _barrels: Dictionary = {}


func _init() -> void:
	_barrels["cannonball"] = Barrel.new("cannonball", BARREL_CAP, BALL_START)
	_barrels["plank"] = Barrel.new("plank", BARREL_CAP, PLANK_START)
	_barrels["fuel can"] = Barrel.new("fuel can", BARREL_CAP, CAN_START)


func count(kind: String) -> int:
	var barrel: Barrel = _barrel_of(kind)
	return barrel.count if barrel != null else 0


func cap(kind: String) -> int:
	var barrel: Barrel = _barrel_of(kind)
	return barrel.capacity if barrel != null else 0


func put(kind: String) -> bool:
	var barrel: Barrel = _barrel_of(kind)
	return barrel != null and barrel.put_one()


func fight() -> bool:
	return _spend("cannonball")


func patch() -> bool:
	return _spend("plank")


func boost() -> bool:
	return _spend("fuel can")


func stock(kind: String, amount: int) -> int:
	if amount <= 0:
		return 0
	var added: int = 0
	for _i: int in amount:
		if not put(kind):
			break
		added += 1
	return added


func restock_at_outpost() -> void:
	for kind: String in ["cannonball", "plank", "fuel can"]:
		stock(kind, CRATE)


func _spend(kind: String) -> bool:
	var barrel: Barrel = _barrel_of(kind)
	return barrel != null and barrel.take_one()


func _barrel_of(kind: String) -> Barrel:
	return _barrels.get(kind) as Barrel

class_name Roster
extends RefCounted
## Ten places on the world. Players, merchants, escorts and other computer ships share them.

const PLAYER: String = "player"
const MERCHANT: String = "merchant"
const ESCORT: String = "escort"
const OTHER: String = "other"

var _held: PackedStringArray = PackedStringArray()
var _waiting: int = 0
var _seen: Array[int] = []
var _fighting: Array[int] = []


func _init() -> void:
	var cap: int = _cap()
	var want: Dictionary[String, int] = _mix(cap)
	for i: int in want[MERCHANT]:
		_held.append(MERCHANT)
	for i: int in want[ESCORT]:
		_held.append(ESCORT)
	for i: int in want[OTHER]:
		_held.append(OTHER)


func join() -> void:
	_waiting += 1
	_seat()


func leave(ship: int) -> void:
	var cap: int = _cap()
	if ship < 0 or ship >= cap:
		return
	if _waiting > 0:
		_held[ship] = PLAYER
		_waiting -= 1
		return
	_held[ship] = OTHER
	_rebalance(ship)
	_seat()


func step(seen: Array[int], fighting: Array[int]) -> void:
	_seen = seen.duplicate()
	_fighting = fighting.duplicate()
	_seat()


func places() -> int:
	return _held.size()


func held_by(ship: int) -> String:
	if ship < 0 or ship >= _held.size():
		return ""
	return _held[ship]


func count(who: String) -> int:
	var n: int = 0
	for i: int in _held.size():
		if _held[i] == who:
			n += 1
	return n


func waiting() -> int:
	return _waiting


func _cap() -> int:
	return int(Tune.number("world.ships"))


func _seat() -> void:
	while _waiting > 0:
		var slot: int = _replaceable()
		if slot < 0:
			return
		_held[slot] = PLAYER
		_waiting -= 1


func _replaceable() -> int:
	for i: int in _held.size():
		if _held[i] == PLAYER:
			continue
		if _busy(i):
			continue
		return i
	return -1


func _busy(ship: int) -> bool:
	return _seen.has(ship) or _fighting.has(ship)


func _rebalance(slot: int) -> void:
	if _held[slot] == PLAYER:
		return
	var computers: int = 0
	for i: int in _held.size():
		if _held[i] != PLAYER:
			computers += 1
	var want: Dictionary[String, int] = _mix(computers)
	var have: Dictionary[String, int] = {
		MERCHANT: 0,
		ESCORT: 0,
		OTHER: 0,
	}
	for i: int in _held.size():
		if i == slot:
			continue
		var who: String = _held[i]
		if have.has(who):
			have[who] = int(have[who]) + 1
	if int(have[MERCHANT]) < int(want[MERCHANT]):
		_held[slot] = MERCHANT
	elif int(have[ESCORT]) < int(want[ESCORT]):
		_held[slot] = ESCORT
	else:
		_held[slot] = OTHER


func _mix(computers: int) -> Dictionary[String, int]:
	var merchants: int = 0
	var escorts: int = 0
	if computers >= 2:
		merchants = computers / 3
		if merchants < 1:
			merchants = 1
		escorts = merchants
		if merchants + escorts > computers:
			escorts = computers - merchants
	return {
		MERCHANT: merchants,
		ESCORT: escorts,
		OTHER: computers - merchants - escorts,
	}

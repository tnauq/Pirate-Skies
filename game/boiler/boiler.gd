class_name Boiler
extends RefCounted
## Power cut, restore and a fuel-can boost. Returns the up or down speed it adds.

enum Power { ON, CUT, RESTARTING }

var fallen: float = 0.0

var _power: Power = Power.ON
var _speed: float = 0.0
var _boost_left: float = 0.0
var _restart_left: float = 0.0


func cut() -> void:
	if _power != Power.CUT:
		fallen = 0.0
	_power = Power.CUT
	_boost_left = 0.0
	_restart_left = 0.0


func restore() -> void:
	if _power != Power.CUT:
		return
	_power = Power.RESTARTING
	_restart_left = Tune.number("boiler.restart_seconds")
	_boost_left = 0.0


func boost(cans: int) -> bool:
	if cans < 1 or _power != Power.ON:
		return false
	_boost_left = Tune.number("boiler.boost_seconds")
	return true


func step(dt: float) -> float:
	if dt <= 0.0:
		return _speed
	if _boost_left > 0.0:
		_boost_left -= dt
		_speed = Tune.number("boiler.boost_speed")
		return _speed
	if _power == Power.CUT:
		_speed = maxf(_speed - Tune.number("boiler.fall_pull") * dt, -Tune.number("boiler.fall_speed"))
		_count_fall(dt)
		return _speed
	if _power == Power.RESTARTING:
		if _restart_left > 0.0:
			_restart_left -= dt
		else:
			_speed = minf(_speed + Tune.number("boiler.brake") * dt, 0.0)
			if _speed >= 0.0:
				_speed = 0.0
				_power = Power.ON
		_count_fall(dt)
		return _speed
	_speed = 0.0
	return 0.0


func warning(gap: float) -> int:
	if _speed >= 0.0:
		return 0
	if gap <= Tune.number("boiler.alarm_gap"):
		return 2
	if gap <= Tune.number("boiler.whistle_gap"):
		return 1
	return 0


func _count_fall(dt: float) -> void:
	if _speed < 0.0:
		fallen += -_speed * dt

class_name Hull
extends RefCounted
## Pressure, open breaches, the pump and patches.

signal warned
signal went_down

var pressure: float = 0.0
var breaches: int = 0
var sunk: bool = false

var _patching: float = 0.0
var _held_patch: bool = false
var _above_warning: bool = false


func step(dt: float, pumping: bool) -> void:
	if not _held_patch:
		_patching = 0.0
	_held_patch = false
	if sunk or dt <= 0.0:
		return
	var rate: float = float(breaches) * Tune.number("hull.breach_rate")
	if pumping:
		rate -= Tune.number("hull.pump_rate")
	pressure = maxf(pressure + rate * dt, 0.0)
	_after_pressure()


func hit(added: float, new_breaches: int) -> void:
	if sunk:
		return
	pressure = maxf(pressure + added, 0.0)
	if new_breaches > 0:
		breaches += new_breaches
	_after_pressure()


func patch(dt: float) -> bool:
	_held_patch = true
	if sunk or dt <= 0.0 or breaches < 1:
		return false
	_patching += dt
	if _patching < Tune.number("hull.patch_seconds") - 0.0001:
		return false
	_patching = 0.0
	breaches -= 1
	_after_pressure()
	return true


func _after_pressure() -> void:
	var limit: float = Tune.number("hull.sunk")
	var alarm: float = Tune.number("hull.warning")
	if pressure >= alarm:
		if not _above_warning:
			_above_warning = true
			warned.emit()
	else:
		_above_warning = false
	if pressure < limit:
		return
	pressure = limit
	if sunk:
		return
	sunk = true
	went_down.emit()

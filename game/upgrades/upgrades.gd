class_name Upgrades
extends RefCounted
## Fitted ship upgrades. Each one changes one named number for this ship only.

const HOOK_SPOOL: String = "hook spool"
const FUEL_RACK: String = "fuel rack"
const STRONGER_PUMP: String = "stronger pump"
const TOUGHER_SAIL: String = "tougher sail"

## Not in tune.json yet. One rack at the start, two when the extra rack is fitted.
const FUEL_CANS: String = "boiler.cans"
const FUEL_CANS_BASE: float = 1.0
const FUEL_CANS_FITTED: float = 2.0

## Proposed fitted values until they live in tune.json.
const HOOK_REACH_FITTED: float = 180.0
const PUMP_RATE_FITTED: float = 12.0
const SAIL_HEADWIND_FITTED: float = 0.75

var _fitted: Dictionary = {}


func names() -> PackedStringArray:
	return PackedStringArray([HOOK_SPOOL, FUEL_RACK, STRONGER_PUMP, TOUGHER_SAIL])


func tune_name(upgrade: String) -> String:
	match upgrade:
		HOOK_SPOOL:
			return "hook.reach"
		FUEL_RACK:
			return FUEL_CANS
		STRONGER_PUMP:
			return "hull.pump_rate"
		TOUGHER_SAIL:
			return "sails.headwind"
		_:
			return ""


func fitted() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for name: String in names():
		if is_fitted(name):
			out.append(name)
	return out


func is_fitted(upgrade: String) -> bool:
	return bool(_fitted.get(upgrade, false))


func fit(upgrade: String) -> bool:
	if not names().has(upgrade) or is_fitted(upgrade):
		return false
	_fitted[upgrade] = true
	return true


func lose(upgrade: String) -> void:
	_fitted.erase(upgrade)


func sink() -> void:
	_fitted.clear()


func log_off() -> void:
	_fitted.clear()


func number(tune_key: String) -> float:
	for upgrade: String in names():
		if is_fitted(upgrade) and tune_name(upgrade) == tune_key:
			return _fitted_value(upgrade)
	if tune_key == FUEL_CANS:
		return FUEL_CANS_BASE
	return Tune.number(tune_key)


func _fitted_value(upgrade: String) -> float:
	match upgrade:
		HOOK_SPOOL:
			return HOOK_REACH_FITTED
		FUEL_RACK:
			return FUEL_CANS_FITTED
		STRONGER_PUMP:
			return PUMP_RATE_FITTED
		TOUGHER_SAIL:
			return SAIL_HEADWIND_FITTED
		_:
			return 0.0

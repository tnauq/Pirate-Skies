class_name Sails
extends RefCounted
## Share of full speed from sail length and how the sail faces the wind.
##
## Angles are degrees from the bow. `wind_angle` is the way the wind is blowing,
## so 0 is from astern and 180 is dead ahead. The sail only turns `sails.turn`
## degrees each way.


static func drive(length: float, sail_angle: float, wind_angle: float) -> float:
	var sheet: float = clampf(length, 0.0, 1.0)
	if sheet <= 0.0:
		return 0.0
	var turn: float = Tune.number("sails.turn")
	var headwind: float = Tune.number("sails.headwind")
	var wind: float = _wrap(wind_angle)
	var sail: float = clampf(_wrap(sail_angle), -turn, turn)
	var push: float = 0.5 * (1.0 + cos(deg_to_rad(wind)))
	var face: float = 0.5 * (1.0 + cos(deg_to_rad(_wrap(sail - wind))))
	return sheet * (headwind + (1.0 - headwind) * push * face)


static func best_angle(wind_angle: float) -> float:
	var turn: float = Tune.number("sails.turn")
	return clampf(_wrap(wind_angle), -turn, turn)


static func _wrap(degrees: float) -> float:
	return fposmod(degrees + 180.0, 360.0) - 180.0

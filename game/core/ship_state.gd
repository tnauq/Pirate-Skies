class_name ShipState
extends RefCounted
## Heading in radians, from south (+Z) towards east (+X) as seen from above.
var position := Vector3.ZERO
var speed := 0.0
var heading := 0.0
var boiler := Boiler.new()
var power: Boiler.Power:
	get: return boiler._power
var fallen: float:
	get: return boiler.fallen
var cans := 0
var pressure := 0.0
var breaches := 0
var cargo: Array[String] = []
var upgrades: Array[String] = []

class_name DeckStation
extends Station

var kind: String

func _init(key: String) -> void:
	kind = key

func order(actor: int, helm: ShipInput, value: float, trim := false) -> bool:
	if not use(actor,value):
		return false
	match kind:
		"Wheel": helm.wheel = value
		"Height": helm.height = clampf(roundf(value),-1,1)
		"Sails":
			if trim:
				helm.angle = clampf(value,-1,1)*Tune.number("sails.turn")
			else:
				helm.length = clampf(value,0,1)
		"Boiler":
			helm.cut = value > 0
			helm.restore = value == 0
			helm.boost = value < 0
		_: return false
	return true

class_name HotRam
extends RefCounted
## Hot keel after a cut-power drop: glow, shriek, and one strike per contact.

var _touching: Dictionary[String, bool] = {}


func glowing(fallen: float) -> bool:
	return fallen > Tune.number("ram.hot_after")


func shrieking(power_cut: bool) -> bool:
	return power_cut


func strike(above: Hull, below: Hull, fallen: float, pair: String, touching: bool) -> void:
	if not touching:
		_touching.erase(pair)
		return
	if _touching.get(pair, false):
		return
	_touching[pair] = true
	if not glowing(fallen):
		return
	below.hit(Tune.number("ram.pressure"), int(Tune.number("ram.breaches")))
	above.hit(0.0, int(Tune.number("ram.own_breaches")))

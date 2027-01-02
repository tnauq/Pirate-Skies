class_name DeckArms
extends RefCounted

signal crew_struck(damage: int, interruption: float)
const RELOAD := 1.25
const RECOVERY := 0.55
const STAGGER := 0.75
const LIFE := 3
var cooldown := 0.0

func tick(dt: float) -> void:
	cooldown = maxf(0,cooldown-dt)

func attack(blade: bool, surface: String, distance: float, hook: BowHook, ship: ShipState) -> String:
	if cooldown>0:
		return "Recovering"
	cooldown = RECOVERY if blade else RELOAD
	if distance<0 or distance>(SailorBrain.BLADE if blade else SailorBrain.RANGE):
		return "Out of reach"
	match surface:
		"rope":
			if blade and hook and hook.target:
				hook.cut()
				return "Line cut"
			return "Line intact"
		"crew":
			crew_struck.emit(1,STAGGER)
			return "Crew hit"
		"hull":
			if ship:
				return "Hull"
	return "Miss"

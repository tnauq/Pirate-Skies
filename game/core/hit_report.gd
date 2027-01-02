class_name HitReport
extends RefCounted
var attacker := -1
var victim := -1
var point := Vector3.ZERO
var pressure := 0.0
var breaches := 0

func apply(ship: ShipState) -> void:
	ship.pressure += pressure
	ship.breaches += breaches

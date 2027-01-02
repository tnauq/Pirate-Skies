class_name ShipInput
extends RefCounted
## Wheel and height persist between ticks. Boiler orders are one-shot.
var wheel := 0.0:
	set(value):
		wheel = 0.0 if absf(value) < Tune.number("ship.notch") else clampf(value,-1,1)
var height := 0.0
var length := 0.0
var angle := 0.0
var boost := false
var cut := false
var restore := false

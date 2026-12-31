class_name Hands
extends RefCounted
## One carried thing at a time: a cannonball, fuel can, plank or treasure.

const THINGS: PackedStringArray = ["cannonball", "fuel can", "plank", "treasure"]
const STATIONS: PackedStringArray = ["wheel", "height", "sails", "pump", "hook"]
const USES: Dictionary = {
	"cannonball": "cannon",
	"fuel can": "boiler",
	"plank": "breach",
}

var held: String = ""


func take(thing: String) -> bool:
	if held != "":
		return false
	if not THINGS.has(thing):
		return false
	held = thing
	return true


func put_down() -> String:
	var was: String = held
	held = ""
	return was


func use(on: String) -> bool:
	if held == "":
		return STATIONS.has(on)
	if USES.get(held, "") == on:
		held = ""
		return true
	return false

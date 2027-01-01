class_name Storm
extends RefCounted
## One drifting rain cell. Coordinates and thunder use the nearest horizontal copy.
signal thunder(distance: float)

const RADIUS := 195.0
const OPAQUE_METRES := 56.0
const FLASH_SECONDS := 0.32
const SOUND_SPEED := 343.0
const DRIFT := Vector3(6,0,2)

var center := Vector3.ZERO
var velocity := DRIFT
var flash_left := 0.0
var _pending: Array[Vector2] = []

func _shortest(v: Vector3) -> Vector3:
	var half := Tune.number("world.side")*0.5
	return Vector3(wrapf(v.x,-half,half),v.y,wrapf(v.z,-half,half))

func rain_metres(from: Vector3,to: Vector3) -> float:
	var ray := _shortest(to-from)
	var length := ray.length()
	if length == 0:
		return 0.0
	var direction := ray/length
	# The nearest copy to the midpoint also works for a cell near the far end.
	var offset := _shortest(center-from-ray*0.5)+ray*0.5
	var middle := offset.dot(direction)
	var perpendicular := (offset-direction*middle).length_squared()
	if perpendicular >= RADIUS*RADIUS:
		return 0.0
	var span := sqrt(RADIUS*RADIUS-perpendicular)
	return maxf(0.0,minf(length,middle+span)-maxf(0.0,middle-span))

func hides(from: Vector3,to: Vector3) -> bool:
	return flash_left <= 0.0 and rain_metres(from,to) >= OPAQUE_METRES

func strike(bolt: Vector3,listener: Vector3) -> void:
	flash_left = FLASH_SECONDS
	var distance := _shortest(listener-bolt).length()
	_pending.append(Vector2(distance/SOUND_SPEED,distance))

func step(dt: float) -> void:
	if dt <= 0.0:
		return
	var side := Tune.number("world.side")
	center += velocity*dt
	center.x = fposmod(center.x,side)
	center.z = fposmod(center.z,side)
	flash_left = maxf(0.0,flash_left-dt)
	for i: int in range(_pending.size()-1,-1,-1):
		_pending[i].x -= dt
		if _pending[i].x <= 0.000001:
			var distance := _pending[i].y
			_pending.remove_at(i)
			thunder.emit(distance)

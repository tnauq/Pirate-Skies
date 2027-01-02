class_name DeckWalker
extends RefCounted
## Integrate feet in the deck frame until departure, then conserve world velocity.
const WALK := 4.2
const GRAVITY := 9.8
var feet := Vector3(0,0,5)
var obstacles: Array[Rect2] = []
var aboard := true
var world := Vector3.ZERO
var velocity := Vector3.ZERO
var initialized := false

func step(stick: Vector2, deck: Transform3D, dt: float) -> void:
	if not aboard:
		velocity.y -= GRAVITY*dt
		world += velocity*dt
		return
	var movement := stick.limit_length()*WALK*dt
	var next := Vector2(feet.x,feet.z)
	for axis: Vector2 in [Vector2(movement.x,0),Vector2(0,movement.y)]:
		var free := true
		for rect: Rect2 in obstacles:
			if rect.has_point(next+axis):
				free = false
				break
		if free:
			next += axis
	feet = Vector3(next.x,0,next.y)
	var here := deck*feet
	if initialized and dt > 0:
		velocity = (here-world)/dt
	world = here
	initialized = true
	aboard = absf(feet.x)<=3 and absf(feet.z)<=7 or (absf(feet.x)<=1 and feet.z>=-8.3 and feet.z<=-7)

class_name SailorBrain
extends RefCounted
## Positions, patrol and walls live in the same local XZ frame as the deck.
const RANGE := 18.0
const MEMORY := 4.0
const BLADE := 1.9
const NOTICE := 0.48
const RUN := 2.9
const WALK := 1.2
var route: Array[Vector2]
var index := 0
var pos: Vector2
var facing := Vector2.UP
var bounds := Rect2(-12,-12,24,24)
var alert := false
var last: Vector2
var memory := 0.0
var spotted := 0.0
var cooldown := 0.0
var weapon := "pistol"

func _init(points: Array[Vector2]) -> void:
	route = points
	pos = route[0]
	index = 1%route.size()
	if pos != route[index]:
		facing = pos.direction_to(route[index])

func world(frame: Transform3D) -> Vector3:
	return frame*Vector3(pos.x,0,pos.y)

static func clear(a: Vector2,b: Vector2,walls: Array[Rect2],margin := 0.0) -> bool:
	for wall: Rect2 in walls:
		var box := wall.grow(margin)
		var lo := 0.0
		var hi := 1.0
		for axis: int in 2:
			var along := b[axis]-a[axis]
			if absf(along)<0.00001:
				if a[axis]<box.position[axis] or a[axis]>box.end[axis]:
					lo = 2
				continue
			var u := (box.position[axis]-a[axis])/along
			var v := (box.end[axis]-a[axis])/along
			lo = maxf(lo,minf(u,v))
			hi = minf(hi,maxf(u,v))
		if lo<=hi:
			return false
	return true

func step(player: Vector2,walls: Array[Rect2],dt: float) -> String:
	cooldown = maxf(cooldown-dt,0)
	var distance := pos.distance_to(player)
	var visible := distance<=RANGE and (alert or distance<3 or facing.dot(pos.direction_to(player))>=-0.1) and clear(pos,player,walls)
	if visible:
		spotted += dt
		last = player
		memory = MEMORY
		alert = alert or spotted>=NOTICE
	else:
		spotted = 0
		memory -= dt
		if memory<=0:
			alert = false
	var attack := ""
	if alert and visible:
		weapon = "cutlass" if distance<=BLADE else "pistol"
		if cooldown<=0 and distance<=12:
			attack = weapon
			cooldown = 1.1 if weapon=="cutlass" else 2.7
	var goal := last if alert or visible else route[index]
	if not alert and not visible and pos.distance_to(goal)<0.14:
		index = (index+1)%route.size()
	if goal != pos:
		facing = pos.direction_to(goal)
	if visible and (not alert or distance<1.25):
		return attack
	var next := pos.move_toward(goal,dt*(RUN if alert else WALK))
	next = next.clamp(bounds.position,bounds.end)
	if clear(pos,next,walls,0.25):
		pos = next
	elif not alert:
		index = (index+1)%route.size()
	return attack

class_name FlightGround
extends Ground
## Per-course ground. ShipState positions are the deck centers.
const HALF := Vector3(2.8,1.45,7.5)
const SAFE := 1.0
const EPS := .00001
var peaks: Array[Vector4] = []
var islands: Array[AABB] = []

func add_peak(top: Vector3, radius: float) -> void:
	assert(radius>0)
	peaks.append(Vector4(top.x,top.y,top.z,radius))

func add_island(box: AABB) -> void:
	islands.append(box.abs())

# Highest surface along a horizontal segment. Cones use the closest point
# rather than sampling at fixed intervals, so narrow peaks cannot be skipped.
func clearance(place: Vector3, direction := Vector3.ZERO, distance := 0.0, margin := 0.0) -> float:
	var start := Vector2(place.x,place.z)
	var axis := Vector2(direction.x,direction.z).normalized()
	var length := maxf(distance,0)
	var high := 0.0
	for peak: Vector4 in peaks:
		var delta := Vector2(peak.x,peak.z)-start
		var offset := delta-axis*clampf(delta.dot(axis),0,length)
		high = maxf(high,peak.y*(1-maxf(offset.length()-margin,0)/peak.w))
	for box: AABB in islands:
		if place.y<box.position.y:
			continue
		var expanded := box.grow(margin)
		var from := Vector3(place.x,box.get_center().y,place.z)
		if expanded.has_point(from) or expanded.intersects_segment(from,from+Vector3(axis.x,0,axis.y)*length)!=null:
			high = maxf(high,box.end.y)
	return place.y-high

func fly(ship: ShipState, orders: ShipInput, wind: Vector3, dt: float) -> int:
	var old := ship.position
	ShipSim.step(ship,orders,wind,dt)
	var direction := Vector3(sin(ship.heading),0,cos(ship.heading))
	var seconds := Tune.number("boiler.restart_seconds")+Tune.number("boiler.fall_speed")/Tune.number("boiler.brake")
	var keel := ship.position-Vector3.UP*HALF.y*2
	var gap := clearance(keel,direction,ship.speed*seconds+HALF.z,HALF.x)
	var warning := ship.boiler.warning(gap)
	land(ship,old,dt)
	return warning

static func _damage(ship: ShipState, speed: float) -> void:
	if speed>SAFE+.001:
		ship.breaches += 1

# Continuous separating-axis test on upright boxes, including relative motion.
# Returns outward normal and time of entry as a fraction of the tick.
static func _sweep(offset: Vector3, motion: Vector3, a: Basis, b: Basis, extent: Vector3) -> Vector4:
	var enter := -INF
	var leave := INF
	var normal := Vector3.ZERO
	for axis: Vector3 in [Vector3.UP,a.x,a.z,b.x,b.z]:
		var radius := (a.transposed()*axis).abs().dot(HALF)+(b.transposed()*axis).abs().dot(extent)
		var gap := offset.dot(axis)
		var rate := motion.dot(axis)
		if absf(rate)<EPS:
			if absf(gap)>=radius-EPS:
				return Vector4.ZERO
			continue
		var t := (-signf(rate)*radius-gap)/rate
		if t>enter:
			enter = t
			normal = -signf(rate)*axis
		leave = minf(leave,(signf(rate)*radius-gap)/rate)
	if enter>leave or enter>1 or enter< -EPS:
		return Vector4.ZERO
	return Vector4(normal.x,normal.y,normal.z,maxf(0,enter))

static func separate(a: ShipState, old_a: Vector3, b: ShipState, old_b: Vector3, dt: float) -> void:
	var motion := (a.position-old_a)-(b.position-old_b)
	var hit := _sweep(old_a-old_b,motion,Basis(Vector3.UP,a.heading),Basis(Vector3.UP,b.heading),HALF)
	if hit==Vector4.ZERO or dt<=0:
		return
	var normal := Vector3(hit.x,hit.y,hit.z)
	var closing := -motion.dot(normal)
	var correction := normal*closing*(1-hit.w)*.5
	a.position += correction
	b.position -= correction
	if hit.w<=EPS:
		return
	_damage(a,closing/dt)
	_damage(b,closing/dt)

func land(ship: ShipState, old: Vector3, dt: float) -> void:
	if dt<=0:
		return
	var motion := ship.position-old
	var first := Vector4.ZERO
	for box: AABB in islands:
		var hit := _sweep(old-Vector3.UP*HALF.y-box.get_center(),motion,Basis(Vector3.UP,ship.heading),Basis.IDENTITY,box.size*.5)
		if hit!=Vector4.ZERO and (first==Vector4.ZERO or hit.w<first.w):
			first = hit
	if first!=Vector4.ZERO:
		var normal := Vector3(first.x,first.y,first.z)
		ship.position = old+motion*first.w+motion.slide(normal)*(1-first.w)
		if first.w>EPS:
			_damage(ship,-motion.dot(normal)/dt)
	var floor_y := HALF.y*2
	var path := Vector2(ship.position.x-old.x,ship.position.z-old.z)
	for peak: Vector4 in peaks:
		var delta := Vector2(peak.x-old.x,peak.z-old.z)
		var offset := delta-path.limit_length(clampf(delta.dot(path.normalized()),0,path.length()))
		var height := peak.y*(1-maxf(offset.length()-HALF.x,0)/peak.w)
		floor_y = maxf(floor_y,height+HALF.y*2)
	if ship.position.y<floor_y:
		if old.y>floor_y+EPS or floor_y>old.y+EPS:
			_damage(ship,(floor_y-ship.position.y)/dt)
		ship.position.y = floor_y

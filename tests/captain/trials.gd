class_name CaptainTrials
extends RefCounted
## Identical guns, reloads, hulls and wind. Both decisions precede either move.
const DT := 0.2
const SIM := "res://game/ship/ship_sim.gd"
static var engine: Script = load(SIM) if ResourceLoader.exists(SIM) else null

# Branch-only fixtures allow tests before P01 merges. Once present always use P01.
class Snapshot:
	var position := Vector3.ZERO
	var heading := 0.0
	var speed := 0.0
	var pressure := 0.0
	var breaches := 0

class Orders:
	var length := 0.0
	var angle := 0.0
	var height := 0.0
	var wheel := 0.0

static func state() -> RefCounted:
	return load("res://game/core/ship_state.gd").new() if engine else Snapshot.new()

static func input() -> RefCounted:
	return load("res://game/core/ship_input.gd").new() if engine else Orders.new()

static func move(s: RefCounted,h: RefCounted,wind: Vector3) -> void:
	if engine:
		engine.step(s,h,wind,DT)
		return
	s.heading -= deg_to_rad(32)*h.wheel*DT
	var drive := Sails.drive(h.length,h.angle,rad_to_deg(s.heading-atan2(wind.x,wind.z)))
	s.speed = Tune.number("ship.cruise")*drive
	var climb: float = h.height*drive*Tune.number("ship.climb" if h.height>0 else "ship.descend")
	s.position += Vector3(sin(s.heading)*s.speed,climb,cos(s.heading)*s.speed)*DT

static func run() -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2142
	var wins := 0
	var losses := 0
	var elapsed := 0
	var decisions := 0
	for fight: int in 200:
		var pilots := [SkyCaptain.new(2),SkyCaptain.new(0)]
		var ships := [state(),state()]
		var origins := [Vector3.ZERO,Vector3.ZERO]
		var balls := [Vector3.ZERO,Vector3.ZERO]
		var guns := [0.0,0.0]
		var orders := [input(),input()]
		var hulls := [Hull.new(),Hull.new()]
		var wind := Vector3.BACK.rotated(Vector3.UP,rng.randf_range(-PI,PI))
		var gap := rng.randf_range(55,105)
		for i: int in 2:
			ships[i].position = Vector3(gap*(i-0.5),80,0)
			ships[i].heading = rng.randf_range(-PI,PI)
		for tick: int in 600:
			var start := Time.get_ticks_usec()
			for i: int in 2:
				pilots[i].decide(ships[i],ships[1-i],orders[i],wind,DT)
			elapsed += Time.get_ticks_usec()-start
			decisions += 2
			for i: int in 2:
				guns[i] -= DT
				if pilots[i].fire_side and guns[i]<=0:
					guns[i] = 5
					pilots[0].engaged = true
					pilots[1].engaged = true
					origins[i] = ships[i].position
					balls[i] = pilots[i].aim
			for i: int in 2:
				var t: float = 5.0-guns[i]
				if t<0 or t>2.2 or balls[i]==Vector3.ZERO:
					continue
				var rival: RefCounted = ships[1-i]
				var a := Shot.at(origins[i],balls[i],t)
				var b := Shot.at(origins[i],balls[i],t+DT)
				var velocity: Vector3 = Vector3(sin(rival.heading),0,cos(rival.heading))*rival.speed
				var point := Geometry3D.get_closest_point_to_segment(rival.position,a,b-velocity*DT)
				if Shot.reaches(origins[i],point) and point.distance_to(rival.position)<3.5:
					hulls[1-i].hit(0,1)
					balls[i] = Vector3.ZERO
			for i: int in 2:
				hulls[i].step(DT,false)
				ships[i].pressure = hulls[i].pressure
				ships[i].breaches = hulls[i].breaches
				move(ships[i],orders[i],wind)
			if hulls[0].sunk or hulls[1].sunk or pilots[0].escaped or pilots[1].escaped:
				break
		wins += int(hulls[1].sunk and not hulls[0].sunk)
		losses += int(hulls[0].sunk and not hulls[1].sunk)
	var crashes := 0
	var pilot := SkyCaptain.new(2)
	var ship := state()
	var foe := state()
	var helm := input()
	var rocks: Array[Vector4] = [Vector4(0,90,60,18),Vector4(-50,80,130,26),Vector4(60,95,145,24)]
	ship.position = Vector3.UP*28
	for tick: int in 30000:
		foe.position = Vector3(sin(tick*0.002)*90,18,90+cos(tick*0.006)*90)
		pilot.decide(ship,foe,helm,Vector3.BACK,DT,rocks)
		move(ship,helm,Vector3.BACK)
		crashes += int(ship.position.y<=0)
		for rock: Vector4 in rocks:
			crashes += int(ship.position.y<=rock.y and Vector2(ship.position.x-rock.x,ship.position.z-rock.z).length()<rock.w)
	return {"wins":wins,"losses":losses,"crashes":crashes,"us":float(elapsed)/decisions,"P01":engine!=null}

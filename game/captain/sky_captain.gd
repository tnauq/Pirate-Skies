class_name SkyCaptain
extends RefCounted
## One per ship. State is read-only. Pass the same ShipInput between decisions.
## Obstacles: Vector4(center x, top y, center z, horizontal radius).
const HEIGHT := [3.0,13.0,24.0]
const RESPONSE := [1.6,0.65,0.2]
const CLEARANCE := 12.0
const ESCAPE_SECONDS := 60.0
var skill: int
var running := false
var engaged := false
var escaped := false
var clear_time := 0.0
var rethink := 0.0
var fire_side := 0
var aim := Vector3.ZERO

func _init(level: int) -> void:
	skill = clampi(level,0,2)

func decide(own: RefCounted, foe: RefCounted, helm: RefCounted, wind: Vector3, dt: float, obstacles: Array[Vector4] = []) -> void:
	var delta: Vector3 = foe.position-own.position
	var reach := Tune.number("cannon.range")
	var distance := delta.length()
	running = own.pressure >= Tune.number("hull.warning") or (own.breaches>=2 and own.breaches>foe.breaches)
	clear_time = clear_time+dt if engaged and running and distance>reach else 0.0
	escaped = escaped or clear_time>=ESCAPE_SECONDS
	var bearing := atan2(delta.x,delta.z)
	var error := wrapf(bearing-own.heading,-PI,PI)
	var side := 1 if error<0 else -1
	fire_side = 0
	aim = Vector3.ZERO
	if distance<=reach and not running:
		var lead: Vector3 = Vector3(sin(foe.heading),0,cos(foe.heading))*foe.speed*distance/Tune.number("cannon.speed")
		var intercept: Vector3 = foe.position+lead*(0.52+skill*0.24)
		aim = Shot.aim(own.position,intercept)
		var pitch := rad_to_deg(atan2(aim.y,Vector2(aim.x,aim.z).length()))
		var relative := rad_to_deg(own.heading-atan2(aim.x,aim.z))
		if aim != Vector3.ZERO and Shot.can_aim(side,relative,pitch) and Shot.reaches(own.position,intercept):
			fire_side = side
	rethink -= dt
	if rethink<=0:
		rethink = RESPONSE[skill]
		var target := bearing
		if running:
			target += PI
		elif distance < reach*0.83:
			target += side*(PI/2+clampf((reach*0.55-distance)*0.019,-0.65,0.65))
		helm.wheel = clampf(wrapf(own.heading-target,-PI,PI)*1.7,-1,1)
		helm.length = 1.0
		helm.angle = Sails.best_angle(rad_to_deg(own.heading-atan2(wind.x,wind.z)))
		helm.height = -1.0 if running else clampf((delta.y+HEIGHT[skill])*0.35,-1,1)
	# Override stale orders every tick. Stop before the swept hull enters a rock.
	if own.position.y < CLEARANCE:
		helm.height = 1.0
	for rock: Vector4 in obstacles:
		if own.position.y>rock.y+CLEARANCE:
			continue
		var offset := Vector2(rock.x-own.position.x,rock.z-own.position.z)
		var path := Vector2(sin(own.heading),cos(own.heading))
		var forward := offset.dot(path)
		if forward>0 and (offset-path*minf(forward,30)).length()<rock.w+CLEARANCE:
			helm.wheel = 1.0 if offset.cross(path)>=0 else -1.0
			helm.length = 0.0
			helm.height = 1.0
			rethink = 0
			break

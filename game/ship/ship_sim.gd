class_name ShipSim
extends RefCounted

static func step(state: ShipState, input: ShipInput, wind: Vector3, dt: float) -> void:
	if dt <= 0:
		return
	var engine := state.boiler
	if input.cut:
		engine.cut()
	elif input.restore:
		engine.restore()
	elif input.boost and engine.boost(state.cans):
		state.cans -= 1
	input.cut = false
	input.restore = false
	input.boost = false
	var lift := engine.step(dt)
	var powered := state.power == Boiler.Power.ON
	var steering := 1.0 if powered else Tune.number("ship.cut_steering")
	state.heading = wrapf(state.heading - input.wheel * steering * deg_to_rad(Tune.number("ship.turn_degrees")) * dt, -PI, PI)
	var relative := rad_to_deg(state.heading - atan2(wind.x,wind.z))
	var drive := Sails.drive(input.length,input.angle,relative) if wind.x or wind.z else 0.0
	state.speed = Tune.number("ship.cruise") * drive
	if powered and is_zero_approx(lift):
		var rate := Tune.number("ship.climb" if input.height > 0 else "ship.descend")
		lift = clampf(input.height,-1,1) * drive * rate
	state.position += Vector3(sin(state.heading)*state.speed,lift,cos(state.heading)*state.speed)*dt

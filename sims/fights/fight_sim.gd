class_name FightSim
extends RefCounted
## 1,000 one-on-one fights per GDD row, using ShipSim, Shot, Hull and SkyCaptain.

const DT: float = 0.1
const LIMIT: float = 900.0
const ESCAPE: float = 60.0
const RELOAD: float = 5.0
const HIT_RADIUS: float = 5.0
const SHAKE: PackedStringArray = [
	"ship.cruise", "ship.climb", "ship.descend",
	"cannon.speed", "cannon.range", "cannon.aim_up",
	"hull.breach_rate", "hull.pump_rate", "hull.patch_seconds",
	"hull.warning", "hull.sunk"
]

class Outcome:
	var higher_sinks: int = 0
	var lower_sinks: int = 0
	var escapes: int = 0
	var timeouts: int = 0


func run_row(count: int, gap: float, crew: int, range_m: float, seed: int) -> Outcome:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var out := Outcome.new()
	for i: int in count:
		var result: String = _fight(rng, gap, crew, range_m)
		if result == "higher":
			out.higher_sinks += 1
		elif result == "lower":
			out.lower_sinks += 1
		elif result == "escape":
			out.escapes += 1
		else:
			out.timeouts += 1
	return out


func _fight(rng: RandomNumberGenerator, gap: float, crew: int, range_m: float) -> String:
	var originals: Dictionary = {}
	for key: String in SHAKE:
		originals[key] = Tune.number(key)
		Tune.change(key, originals[key] * rng.randf_range(0.85, 1.15))
	Tune.change("cannon.range", range_m * rng.randf_range(0.85, 1.15))
	var higher := ShipState.new()
	higher.position = Vector3(0, gap, 0)
	higher.heading = rng.randf_range(-PI, PI)
	var lower := ShipState.new()
	var angle: float = rng.randf() * TAU
	lower.position = Vector3(80 * cos(angle), 0, 80 * sin(angle))
	lower.heading = rng.randf_range(-PI, PI)
	var higher_input := ShipInput.new()
	var lower_input := ShipInput.new()
	var higher_captain := SkyCaptain.new(1)
	var lower_captain := SkyCaptain.new(1)
	var higher_hull := Hull.new()
	var lower_hull := Hull.new()
	var higher_reload: float = 0.0
	var lower_reload: float = 0.0
	var t: float = 0.0
	var shots: bool = false
	var apart: float = 0.0
	var wind := Vector3.ZERO
	while t < LIMIT:
		_sync(higher, higher_hull)
		_sync(lower, lower_hull)
		higher_captain.decide(higher, lower, higher_input, wind, DT)
		lower_captain.decide(lower, higher, lower_input, wind, DT)
		ShipSim.step(higher, higher_input, wind, DT)
		ShipSim.step(lower, lower_input, wind, DT)
		higher_reload = maxf(higher_reload - DT, 0.0)
		lower_reload = maxf(lower_reload - DT, 0.0)
		if higher_captain.fire_side != 0 and higher_reload <= 0.0:
			higher_reload = RELOAD
			shots = true
			if _hits(higher.position, higher_captain.aim, lower.position):
				lower_hull.hit(0.0, 1)
		if lower_captain.fire_side != 0 and lower_reload <= 0.0:
			lower_reload = RELOAD
			shots = true
			if _hits(lower.position, lower_captain.aim, higher.position):
				higher_hull.hit(0.0, 1)
		_repair(higher_hull, crew, higher_captain.running, DT)
		_repair(lower_hull, crew, lower_captain.running, DT)
		var dist: float = higher.position.distance_to(lower.position)
		apart = apart + DT if dist > Tune.number("cannon.range") else 0.0
		if higher_hull.sunk and lower_hull.sunk:
			_restore(originals)
			return "both"
		if lower_hull.sunk:
			_restore(originals)
			return "higher"
		if higher_hull.sunk:
			_restore(originals)
			return "lower"
		if shots and apart >= ESCAPE and (higher_captain.running or lower_captain.running):
			_restore(originals)
			return "escape"
		t += DT
	_restore(originals)
	return "timeout"


func _sync(state: ShipState, hull: Hull) -> void:
	state.pressure = hull.pressure
	state.breaches = hull.breaches


func _hits(from: Vector3, velocity: Vector3, to: Vector3) -> bool:
	if velocity == Vector3.ZERO:
		return false
	var t: float = 0.0
	while t < 10.0:
		var pos: Vector3 = Shot.at(from, velocity, t)
		if pos.distance_to(to) < HIT_RADIUS:
			return true
		t += DT
	return false


func _repair(hull: Hull, crew: int, running: bool, dt: float) -> void:
	var pumping: bool = crew >= 2 or running
	hull.step(dt, pumping)
	if hull.breaches > 0 and (crew >= 2 or running):
		hull.patch(dt)


func _restore(originals: Dictionary) -> void:
	for key: String in originals:
		Tune.change(key, originals[key])

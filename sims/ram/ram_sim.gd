class_name RamSim
extends RefCounted
## Hot ram drops: how often the ship below gets away by turning after a reaction time.
## Uses the game's own ShipSim, ShipState and Boiler.

const DT: float = 1.0 / 60.0
const DROP_HEIGHT: float = 70.0
const HIT_RADIUS: float = 12.0
const REACTIONS: Array[float] = [1.0, 1.5, 2.0, 2.5, 3.0]
const WIND: Vector3 = Vector3(0.0, 0.0, 10.0)

func shares(seed: int, count: int) -> Array[float]:
	var out: Array[float] = []
	for react: float in REACTIONS:
		var got_away: int = 0
		for i: int in count:
			if _drop(seed + i * 1000 + int(react * 10), react):
				got_away += 1
		out.append(float(got_away) / float(count))
	return out


func _drop(seed: int, react: float) -> bool:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed
	var offset_x: float = rng.randfn(0.0, 5.0)
	var offset_z: float = rng.randfn(0.0, 5.0)
	var side: float = 1.0 if rng.randf() < 0.5 else -1.0

	var above: ShipState = ShipState.new()
	above.position = Vector3(offset_x, DROP_HEIGHT, offset_z)
	above.boiler.cut()

	var below: ShipState = ShipState.new()
	below.position = Vector3.ZERO
	below.heading = 0.0

	var above_input: ShipInput = ShipInput.new()
	above_input.cut = true
	var below_input: ShipInput = ShipInput.new()
	below_input.length = 1.0
	below_input.angle = 0.0

	var t: float = 0.0
	var guard: int = 0
	while above.position.y > below.position.y and guard < 20000:
		guard += 1
		if t >= react:
			below_input.wheel = side
		else:
			below_input.wheel = 0.0
		ShipSim.step(above, above_input, Vector3.ZERO, DT)
		ShipSim.step(below, below_input, WIND, DT)
		t += DT
	var dx: float = above.position.x - below.position.x
	var dz: float = above.position.z - below.position.z
	return sqrt(dx * dx + dz * dz) >= HIT_RADIUS

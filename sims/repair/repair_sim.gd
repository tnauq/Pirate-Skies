class_name RepairSim
extends RefCounted
## Best repair order for a crew of one or two, using Hull on the physics tick.

const DT: float = 1.0 / 60.0
const ORDER_PUMP_THEN_PATCH: String = "pump then patch"
const ORDER_PATCH: String = "patch"
const ORDER_PUMP_AS_NEEDED: String = "pump only when the next patch would sink"
const ORDER_ONE_PUMPS_ONE_PATCHES: String = "one pumps while the other patches"
const ORDER_NOTHING: String = "nothing to repair"
const ORDER_ALREADY_SUNK: String = "already sunk"

const MAX_BREACHES: int = 4
const PRESSURE_STEP: float = 5.0
const PRESSURE_MAX: float = 60.0
const GUARD: int = 20000


class Outcome:
	var saved: bool = false
	var seconds: float = 0.0
	var order: String = ""
	var crew: int = 1
	var pressure: float = 0.0
	var breaches: int = 0


func best(crew: int, pressure: float, breaches: int) -> Outcome:
	if crew >= 2:
		return play(2, pressure, breaches, ORDER_ONE_PUMPS_ONE_PATCHES)
	var pump_first: Outcome = play(1, pressure, breaches, ORDER_PUMP_THEN_PATCH)
	var patch_only: Outcome = play(1, pressure, breaches, ORDER_PATCH)
	var needed: Outcome = play(1, pressure, breaches, ORDER_PUMP_AS_NEEDED)
	var pick: Outcome = needed
	for other: Outcome in [pump_first, patch_only]:
		if other.saved and not pick.saved:
			pick = other
		elif other.saved and pick.saved and other.seconds + 0.0001 < pick.seconds:
			pick = other
	if not pick.saved:
		if pump_first.order == ORDER_ALREADY_SUNK or pump_first.order == ORDER_NOTHING:
			return pump_first
		return needed
	return pick


func play(crew: int, pressure: float, breaches: int, order: String) -> Outcome:
	var out: Outcome = Outcome.new()
	out.crew = crew
	out.pressure = pressure
	out.breaches = breaches
	out.order = order
	var hull: Hull = Hull.new()
	if pressure > 0.0 or breaches > 0:
		hull.hit(pressure, breaches)
	if hull.sunk:
		out.order = ORDER_ALREADY_SUNK
		return out
	if hull.breaches < 1:
		out.saved = true
		out.order = ORDER_NOTHING
		return out
	var ticks: int = 0
	if crew >= 2:
		ticks = _crew_two(hull)
	else:
		ticks = _crew_one(hull, order)
	out.seconds = float(ticks) * DT
	out.saved = (not hull.sunk) and hull.breaches < 1
	return out


func grid(crew: int) -> Array[Outcome]:
	var rows: Array[Outcome] = []
	var breaches: int = 0
	while breaches <= MAX_BREACHES:
		var pressure: float = 0.0
		while pressure <= PRESSURE_MAX + 0.0001:
			rows.append(best(crew, pressure, breaches))
			pressure += PRESSURE_STEP
		breaches += 1
	return rows


func _crew_two(hull: Hull) -> int:
	var ticks: int = 0
	while not hull.sunk and hull.breaches > 0 and ticks < GUARD:
		ticks += 1
		hull.step(DT, true)
		hull.patch(DT)
	return ticks


func _crew_one(hull: Hull, order: String) -> int:
	var ticks: int = 0
	while not hull.sunk and hull.breaches > 0 and ticks < GUARD:
		if order == ORDER_PATCH:
			ticks += _patch_one(hull)
			continue
		if order == ORDER_PUMP_THEN_PATCH:
			ticks += _pump_until(hull, 0.0)
		else:
			ticks += _pump_until(hull, _safe_before_patch(hull.breaches))
		if hull.sunk or hull.breaches < 1:
			break
		ticks += _patch_one(hull)
	return ticks


func _pump_until(hull: Hull, target: float) -> int:
	if _pump_rate(hull.breaches) >= 0.0:
		return 0
	var ticks: int = 0
	while not hull.sunk and hull.pressure > target + 0.0001 and ticks < GUARD:
		ticks += 1
		var before: float = hull.pressure
		hull.step(DT, true)
		if before - hull.pressure <= 0.0000001:
			break
	return ticks


func _patch_one(hull: Hull) -> int:
	var before: int = hull.breaches
	var ticks: int = 0
	while not hull.sunk and hull.breaches == before and ticks < GUARD:
		ticks += 1
		hull.step(DT, false)
		hull.patch(DT)
	return ticks


func _pump_rate(breaches: int) -> float:
	return float(breaches) * Tune.number("hull.breach_rate") - Tune.number("hull.pump_rate")


func _safe_before_patch(breaches: int) -> float:
	var rise: float = float(breaches) * Tune.number("hull.breach_rate") * Tune.number("hull.patch_seconds")
	return Tune.number("hull.sunk") - rise - 0.001

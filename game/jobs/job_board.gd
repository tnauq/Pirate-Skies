class_name JobBoard
extends RefCounted
## Picks a job for a zone and pays whoever brings the cargo in, once.


const FILE: String = "res://game/jobs/jobs.json"
const CITY: String = "cloud city"
const FOUNDRY: String = "surface foundry"

var _catalog: Array[Job] = []
var _sold: Dictionary = {}


func _init() -> void:
	_load()


func offer(zone: String, rng: RandomNumberGenerator) -> Job:
	var pool: Array[Job] = jobs_in(zone)
	if pool.is_empty():
		push_error("No jobs in zone \"%s\"." % zone)
		return Job.new()
	var pick: Job = pool[rng.randi() % pool.size()]
	return pick.duplicate() as Job


func take(job: Job, who: String) -> void:
	job.holder = who


func deliver(job: Job, place: String) -> Dictionary:
	var id: int = job.get_instance_id()
	if bool(_sold.get(id, false)):
		return _payout(0, PackedStringArray(), job.holder, false)
	_sold[id] = true
	if _is_lens(job):
		return _payout(0, PackedStringArray(["trophy", "chart"]), job.holder, true)
	if _is_crucible(job) and place == FOUNDRY:
		return _payout(0, PackedStringArray(["space kit"]), job.holder, true)
	if _is_crucible(job) and place != CITY:
		return _payout(0, PackedStringArray(), job.holder, true)
	return _payout(job.pay, PackedStringArray(), job.holder, true)


func jobs_in(zone: String) -> Array[Job]:
	var found: Array[Job] = []
	var key: String = _zone_key(zone)
	for job: Job in _catalog:
		if job.zone == key:
			found.append(job)
	return found


func _payout(gold: int, items: PackedStringArray, who: String, paid: bool) -> Dictionary:
	return { "gold": gold, "items": items, "who": who, "paid": paid }


func _is_lens(job: Job) -> bool:
	return job.zone == "space" or job.cargo == "lens" or job.title.to_lower().contains("lens")


func _is_crucible(job: Job) -> bool:
	return job.cargo == "crucible" or job.title.to_lower().contains("crucible")


func _zone_key(zone: String) -> String:
	var key: String = zone.strip_edges().to_lower()
	if key == "space interface":
		return "space"
	return key


func _pay_for(zone: String) -> int:
	match zone:
		"mesosphere":
			return int(Tune.number("jobs.mesosphere"))
		"troposphere":
			return int(Tune.number("jobs.troposphere"))
		"surface":
			return int(Tune.number("jobs.surface"))
		_:
			return 0


func _load() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	if not data is Dictionary:
		push_error("%s can't be read." % FILE)
		return
	var rows: Array = (data as Dictionary).get("jobs", [])
	for row: Variant in rows:
		if not row is Dictionary:
			continue
		var raw: Dictionary = row
		var job: Job = Job.new()
		job.zone = _zone_key(str(raw.get("zone", "")))
		job.title = str(raw.get("title", ""))
		job.cargo = str(raw.get("cargo", ""))
		job.pay = _pay_for(job.zone)
		job.trades = _trades(raw, job)
		_catalog.append(job)


func _trades(raw: Dictionary, job: Job) -> PackedStringArray:
	var listed: Variant = raw.get("trades", [])
	var trades: PackedStringArray = PackedStringArray()
	if listed is Array:
		for item: Variant in listed:
			trades.append(str(item))
	if trades.is_empty():
		if job.zone == "space":
			trades = PackedStringArray(["trophy", "chart"])
		elif _is_crucible(job):
			trades = PackedStringArray(["gold", "space kit"])
		else:
			trades = PackedStringArray(["gold"])
	return trades

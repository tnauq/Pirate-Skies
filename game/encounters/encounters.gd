class_name Encounters
extends RefCounted
## What turns up between islands, and how long the sky stays empty first.

const KINDS: PackedStringArray = [
	"sky whale",
	"merchant ship",
	"drifting wreck",
	"storm",
	"meteor shower",
]

## True on a stretch marked empty on purpose. Nothing comes while it is set.
var empty: bool = false
## How many of the world's ten ships players already hold.
var player_ships: int = 0

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _waited: float = 0.0
var _gap: float = 0.0
var _recent: PackedStringArray = PackedStringArray()


func _init(seed: int = 0) -> void:
	_rng.seed = seed
	_gap = _next_gap()


func step(dt: float, on_route: bool) -> String:
	if dt <= 0.0 or not on_route or empty:
		return ""
	_waited += dt
	if _waited < _gap:
		return ""
	_waited = 0.0
	_gap = _next_gap()
	var name: String = _next_kind()
	_remember(name)
	return name


func _next_gap() -> float:
	var lo: float = Tune.number("encounters.gap_min")
	var hi: float = Tune.number("encounters.gap_max")
	return _rng.randf_range(lo, hi)


func _next_kind() -> String:
	var banned: String = ""
	if _recent.size() == 2 and _recent[0] == _recent[1]:
		banned = _recent[0]
	var names: PackedStringArray = PackedStringArray()
	var weights: PackedFloat32Array = PackedFloat32Array()
	var total: float = 0.0
	var full: bool = player_ships >= int(Tune.number("world.ships"))
	for kind: String in KINDS:
		if kind == banned:
			continue
		if kind == "merchant ship" and full:
			continue
		var weight: float = 2.0 if full and (kind == "sky whale" or kind == "drifting wreck") else 1.0
		names.append(kind)
		weights.append(weight)
		total += weight
	var roll: float = _rng.randf() * total
	var acc: float = 0.0
	for i: int in names.size():
		acc += weights[i]
		if roll < acc:
			return names[i]
	return names[names.size() - 1]


func _remember(name: String) -> void:
	_recent.append(name)
	if _recent.size() > 2:
		_recent.remove_at(0)

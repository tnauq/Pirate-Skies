class_name Settings
extends RefCounted
## What the player asked to remember: volumes, look, tilt, horizon, type and handedness.

const PATH: String = "user://settings.json"
const TEMP_PATH: String = "user://settings.json.tmp"
const TEXT_STEPS: PackedInt32Array = [18, 24, 28]

const LOOK_STEPS: PackedFloat32Array = [0.5, 1.0, 1.5, 2.0]

var sound_volume: float = 1.0
var music_volume: float = 1.0
var look_speed: float = 1.0
var tilt_with_ship: bool = true
var steady_horizon: bool = true
var text_size: int = 1
var left_handed: bool = false


func text_pixels() -> int:
	var step: int = clampi(text_size, 0, TEXT_STEPS.size() - 1)
	return TEXT_STEPS[step]


func write() -> bool:
	var body: String = JSON.stringify(_to_data())
	var tmp: FileAccess = FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if tmp == null:
		return false
	tmp.store_string(body)
	tmp.flush()
	tmp.close()
	DirAccess.remove_absolute(PATH)
	DirAccess.rename_absolute(TEMP_PATH, PATH)
	return FileAccess.file_exists(PATH)


func read() -> bool:
	if not FileAccess.file_exists(PATH):
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not parsed is Dictionary:
		return false
	_from_data(parsed as Dictionary)
	return true


func _to_data() -> Dictionary:
	return {
		"sound_volume": sound_volume,
		"music_volume": music_volume,
		"look_speed": look_speed,
		"tilt_with_ship": tilt_with_ship,
		"steady_horizon": steady_horizon,
		"text_size": text_size,
		"left_handed": left_handed,
	}


func _from_data(data: Dictionary) -> void:
	sound_volume = _unit(data.get("sound_volume", 1.0))
	music_volume = _unit(data.get("music_volume", 1.0))
	look_speed = _look(data.get("look_speed", 1.0))
	tilt_with_ship = bool(data.get("tilt_with_ship", true))
	steady_horizon = bool(data.get("steady_horizon", true))
	text_size = clampi(int(data.get("text_size", 1)), 0, TEXT_STEPS.size() - 1)
	left_handed = bool(data.get("left_handed", false))


func _unit(value: Variant) -> float:
	return clampf(float(value), 0.0, 1.0)


func _look(value: Variant) -> float:
	var want: float = float(value)
	var best: float = LOOK_STEPS[0]
	var gap: float = absf(want - best)
	for step: float in LOOK_STEPS:
		var d: float = absf(want - step)
		if d < gap:
			gap = d
			best = step
	return best

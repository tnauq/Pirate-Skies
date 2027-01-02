class_name ShipSounds
extends Node

const Synth := preload("synth.gd")
const LEVEL := 0.063
const WARNING := 0.108
var voices: Dictionary[String,AudioStreamPlayer] = {}
var falling := false
var stage := 0

func _ready() -> void:
	for cue: String in Synth.LENGTH:
		var voice := AudioStreamPlayer.new()
		voice.name = cue
		voice.stream = Synth.clip(cue)
		voice.volume_db = linear_to_db(WARNING if cue in ["whistle","alarm","vent"] else LEVEL)
		voices[cue] = voice
		add_child(voice)

func _play(cue: String) -> void:
	var voice := voices[cue]
	if cue not in Synth.LOOPS or not voice.playing:
		voice.play()

func wind(speed: float = -1.0) -> void:
	var cruise := Tune.number("ship.cruise")
	var ratio := 1.0 if speed < 0 else clampf(speed/cruise,0.0,1.0)
	if ratio == 0:
		voices.wind.stop()
		return
	voices.wind.volume_db = linear_to_db(LEVEL*ratio)
	voices.wind.pitch_scale = 0.68+0.45*ratio
	_play("wind")

func creak() -> void:
	_play("creak")

func wheel() -> void:
	_play("wheel")

func lever() -> void:
	_play("lever")

func sail_ropes() -> void:
	_play("sail_ropes")

func footsteps() -> void:
	_play("footsteps")

func hand_pump() -> void:
	_play("hand_pump")

func patching() -> void:
	_play("patching")

func boiler() -> void:
	_play("boiler")

func boost() -> void:
	_play("boost")

func hush() -> void:
	voices.boiler.stop()
	voices.boost.stop()
	_play("hush")

func whistle() -> void:
	_play("whistle")

func alarm() -> void:
	_play("alarm")

func vent() -> void:
	_play("vent")

## Call each physics tick with the clearance ahead, including during braking.
func drop(active: bool, gap: float) -> void:
	if active and not falling:
		hush()
		vent()
	elif not active and falling:
		voices.vent.stop()
	falling = active
	var next := 0
	if active:
		if gap <= Tune.number("boiler.alarm_gap"):
			next = 2
		elif gap <= Tune.number("boiler.whistle_gap"):
			next = 1
	if next == stage:
		return
	stage = next
	voices.whistle.stop()
	voices.alarm.stop()
	if stage == 1:
		whistle()
	elif stage == 2:
		alarm()

func stop_all() -> void:
	for voice: AudioStreamPlayer in voices.values():
		voice.stop()
	falling = false
	stage = 0

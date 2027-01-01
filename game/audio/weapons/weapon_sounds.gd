class_name WeaponSounds
extends Node
## One player per cue. Independent cues overlap, repeating one retriggers it.
const Synth := preload("synth.gd")
const LEVEL := 0.15
const DISTANT_LEVEL := 0.065
var voices: Dictionary[String,AudioStreamPlayer] = {}

func _ready() -> void:
	for cue: String in Synth.LENGTH:
		var voice := AudioStreamPlayer.new()
		voice.name = cue
		voice.stream = Synth.sound(cue)
		voice.volume_db = linear_to_db(DISTANT_LEVEL if cue == "distant_cannon" else LEVEL)
		voices[cue] = voice
		add_child(voice)

func deck_cannon() -> void:
	voices.deck_cannon.play()

func distant_cannon() -> void:
	voices.distant_cannon.play()

func ball_on_wood() -> void:
	voices.ball_on_wood.play()

func breach() -> void:
	voices.breach.play()

func pistol() -> void:
	voices.pistol.play()

func cutlass() -> void:
	voices.cutlass.play()

func sinking() -> void:
	voices.sinking.play()

func stop_all() -> void:
	for voice: AudioStreamPlayer in voices.values():
		voice.stop()

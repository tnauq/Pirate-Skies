class_name VoyageMusic
extends AudioStreamPlayer

const Mixer := preload("mixer.gd")
var mixer := Mixer.new()
var output: AudioStreamGeneratorPlayback

func _ready() -> void:
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = Mixer.RATE
	generator.buffer_length = 0.15
	stream = generator
	playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	play()
	output = get_stream_playback() as AudioStreamGeneratorPlayback
	_refill()

func set_height(metres: float) -> void:
	mixer.set_height(metres)

func set_mode(mode: String) -> void:
	mixer.set_mode(mode)

func _process(_delta: float) -> void:
	_refill()

func _refill() -> void:
	if playing and output:
		var free := output.get_frames_available()
		if free > 0:
			output.push_buffer(mixer.render(free))

func _exit_tree() -> void:
	stop()
	output = null

extends RefCounted
## Audio and offline tests consume the same continuous, sample-indexed mix.
const RATE := 16000
const TOP := 1000.0
const FADE_SECONDS := 0.19
const TRACKS := [preload("surface.wav"),preload("troposphere.wav"),
	preload("mesosphere.wav"),preload("space.wav"),preload("fight.wav"),preload("sinking.wav")]
var pcm: Array[PackedByteArray] = []
var cursor := 0
var frames: int
var weights: Array[float] = [1.0,0.0,0.0,0.0,0.0,0.0]
var target: Array[float] = weights.duplicate()
var mode := "voyage"
var height := 0.0

func _init() -> void:
	for clip: AudioStreamWAV in TRACKS:
		pcm.append(clip.data)
	frames = pcm[0].size()/2

func set_height(metres: float) -> void:
	height = clampf(metres,0,TOP)
	if mode == "voyage":
		_blend()

func set_mode(next: String) -> void:
	if next in ["voyage","fight","sinking"]:
		mode = next
		_blend()

func _blend() -> void:
	target.fill(0.0)
	if mode != "voyage":
		target[4 if mode == "fight" else 5] = 1.0
		return
	var zone := height*3.0/TOP
	var lower := mini(2,floori(zone))
	var fraction := smoothstep(0,1,zone-lower)
	target[lower] = 1.0-fraction
	target[lower+1] = fraction

func render(count: int) -> PackedVector2Array:
	var buffer := PackedVector2Array()
	if count <= 0:
		return buffer
	buffer.resize(count)
	# Interpolate within each block so even a sudden slider jump has no gain step.
	var response := 1.0-exp(-count/(RATE*FADE_SECONDS))
	for channel: int in pcm.size():
		var start := weights[channel]
		var finish := lerpf(start,target[channel],response)
		weights[channel] = finish
		if maxf(start,finish) < 0.000001:
			continue
		var samples := pcm[channel]
		var gain := start/32768.0
		var step := (finish-start)/(count*32768.0)
		for i: int in count:
			var offset := 2*((cursor+i)%frames)
			var value := gain*samples.decode_s16(offset)
			buffer[i] += Vector2(value,value)
			gain += step
	cursor = (cursor+count)%frames
	return buffer

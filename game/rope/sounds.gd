extends RefCounted
## Original mono PCM. A wooden double impact carries through the victim's hull.
const LEVEL := {"fire":0.14,"bite":0.13,"strain":0.075,"snap":0.16,"knock":0.48}
const LENGTH := {"fire":0.38,"bite":0.42,"strain":0.86,"snap":0.32,"knock":0.53}
const RATE := 22050
static var cache: Dictionary[String,AudioStreamWAV] = {}

static func clip(cue: String) -> AudioStreamWAV:
	if cache.has(cue):
		return cache[cue]
	var rng := RandomNumberGenerator.new()
	rng.seed = cue.hash()
	var pcm := PackedByteArray()
	var count := roundi(RATE*float(LENGTH[cue]))
	pcm.resize(count*2)
	var air := 0.0
	for i: int in count:
		var t := float(i)/RATE
		var noise := rng.randf_range(-1,1)
		air = lerpf(air,noise,0.18)
		var sample := 0.0
		match cue:
			"fire":
				sample = (air*2.8+sin(TAU*t*(165-200*t)))*exp(-12*t)
				sample += noise*0.38*pow(sin(t*121),8)*exp(-4*t)
			"bite":
				sample = noise*exp(-70*t)+(0.55*sin(733*TAU*t)+0.35*sin(1931*TAU*t))*exp(-12*t)
			"strain":
				var slip := pow(0.5+0.5*sin(54*t+3*sin(7*t)),4)
				sample = (air+0.55*sin(TAU*t*(216+38*t)+sin(81*t)))*slip*sin(PI*i/count)
			"snap":
				sample = (noise+0.73*sin(TAU*t*(840-1260*t)))*exp(-24*t)+air*exp(-10*t)
			"knock":
				sample = _wood(t,1.0)
				if t >= 0.16:
					sample += 0.89*_wood(t-0.16,0.84)
		sample *= smoothstep(0,16,mini(i,count-1-i))
		pcm.encode_s16(i*2,roundi(31400*tanh(sample)))
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = RATE
	wave.data = pcm
	if cue == "strain":
		wave.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wave.loop_end = count
	cache[cue] = wave
	return wave

static func _wood(t: float, pitch: float) -> float:
	var phase := TAU*t*pitch
	return smoothstep(0,0.001,t)*(sin(202*phase)+0.75*sin(519*phase)+0.55*sin(1287*phase)*exp(-35*t))*exp(-21*t)

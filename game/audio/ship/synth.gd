extends RefCounted
## Original mono effects. The cache shares immutable PCM between ships.
const RATE := 16000
const LENGTH := {
	"wind": 3.0, "creak": 1.16, "wheel": 0.53, "lever": 0.39, "sail_ropes": 0.94,
	"footsteps": 0.72, "hand_pump": 1.12, "patching": 1.28, "boiler": 2.0,
	"boost": 1.0, "hush": 0.52, "whistle": 0.91, "alarm": 1.0, "vent": 1.5
}
const LOOPS := ["wind","boiler","alarm","vent"]
static var cache: Dictionary[String,AudioStreamWAV] = {}

static func clip(cue: String) -> AudioStreamWAV:
	if cache.has(cue):
		return cache[cue]
	var rng := RandomNumberGenerator.new()
	rng.seed = cue.hash()
	var length: float = Tune.number("boiler.boost_seconds") if cue == "boost" else LENGTH[cue]
	var count := roundi(length*RATE)
	var audio := PackedFloat32Array()
	audio.resize(count)
	var peak := 0.0
	var air := 0.0
	var bass := 0.0
	for i: int in count:
		var t := float(i)/RATE
		var white := rng.randf_range(-1,1)
		air += 0.23*(white-air)
		bass += 0.048*(air-bass)
		var value := _sample(cue,t,white,air,bass)
		# Flat endpoint slopes and zero amplitude on both sides of the wrap.
		var edge := minf(t,float(count-1-i)/RATE)
		value *= smoothstep(0.0,0.012,edge)
		audio[i] = value
		peak = maxf(peak,absf(value))
	var data := PackedByteArray()
	data.resize(2*count)
	for i: int in count:
		data.encode_s16(i*2,roundi(audio[i]*25000.0/peak))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	if cue in LOOPS:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = count
	cache[cue] = wav
	return wav

static func _knock(t: float, hz: float, noise: float) -> float:
	return smoothstep(0.0,0.003,t)*exp(-23*t)*(sin(TAU*hz*t)+0.42*sin(TAU*hz*2.31*t)+noise*exp(-80*t))

static func _sample(cue: String,t: float,white: float,air: float,bass: float) -> float:
	var a := TAU*t
	match cue:
		"wind":
			return (bass+0.19*air)*(0.72-0.23*cos(a/3)+0.09*sin(2*a))
		"creak":
			var strain := sin(164*a+9*sin(1.4*a)+0.4*sin(21*a))
			return (strain+0.32*sin(326*a)+air)*sin(PI*t/1.16)*(0.6+0.4*sin(a*7))
		"wheel":
			return _knock(fmod(t,0.136),234,white)*exp(-2*t)+0.13*air
		"lever":
			return _knock(t,315,white)+0.85*_knock(maxf(0,t-0.145),122,white)+0.13*sin(1102*a)*exp(-9*t)
		"sail_ropes":
			return (white-air+0.44*sin(637*a+7*sin(a*3)))*(0.54+0.31*sin(38*a))*sin(PI*t/0.94)
		"footsteps":
			var step_time := fmod(t,0.38)
			return _knock(step_time,92 if t<0.38 else 78,air)+0.38*_knock(maxf(0,step_time-0.084),161,white)
		"hand_pump":
			var stroke := fmod(t,0.56)
			return _knock(stroke,105,white)+sin(PI*stroke/0.56)*(air+0.31*sin(a*201+12*sin(a*2)))
		"patching":
			var tap := fmod(t,0.43)
			return _knock(tap,182,white)+0.34*sin(868*TAU*tap)*exp(-13*tap)
		"boiler":
			return bass+0.14*sin(57*a)+0.08*sin(114*a)+air*pow(0.5+0.5*cos(a*4),5)
		"boost":
			return (bass*2+air+0.26*sin(a*85-24*sin(a*0.4)))*(1.0+exp(-6*t))
		"hush":
			return (air+0.3*sin(a*(302-235*t)))*exp(-8*t)
		"whistle":
			return sin(1020*a-7*sin(9*a))*sin(PI*t/0.91)
		"alarm":
			var beat := fmod(t,0.25)
			var pitch := 380.0 if t<0.5 else 480.0
			return sin(pitch*a)*smoothstep(0.0,0.012,beat)*(1.0-smoothstep(0.14,0.205,beat))
		"vent":
			return (sin(2160*a+13*sin(11*a))+0.18*sin(2240*a))*(0.7+0.3*sin(4*a))
	return 0.0

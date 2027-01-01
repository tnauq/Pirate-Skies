extends RefCounted
## Short original mono cues. Build each once, then share the PCM across ships.
const RATE := 22050
const LENGTH := {"deck_cannon":1.35, "distant_cannon":2.25, "ball_on_wood":0.67,
	"breach":1.86, "pistol":0.57, "cutlass":0.92, "sinking":3.65}
const TRAVEL := 100.0/343.0
const PCM_PEAK := 21500
static var clips: Dictionary[String,AudioStreamWAV] = {}

static func sound(cue: String) -> AudioStreamWAV:
	if clips.has(cue):
		return clips[cue]
	var samples := PackedFloat32Array()
	samples.resize(roundi(RATE*float(LENGTH[cue])))
	if cue == "distant_cannon":
		_distant(samples,sound("deck_cannon").data)
	else:
		var rng := RandomNumberGenerator.new()
		rng.seed = cue.hash()
		_fill(samples,cue,rng)
	var peak := 0.0
	for i: int in samples.size():
		var edge := mini(i,samples.size()-1-i)
		samples[i] *= smoothstep(0,0.002*RATE,edge)
		peak = maxf(peak,absf(samples[i]))
	var data := PackedByteArray()
	data.resize(2*samples.size())
	for i: int in samples.size():
		data.encode_s16(2*i,roundi(PCM_PEAK*samples[i]/peak))
	var wav := AudioStreamWAV.new()
	wav.mix_rate = RATE
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.data = data
	clips[cue] = wav
	return wav

static func _distant(out: PackedFloat32Array,source: PackedByteArray) -> void:
	var delay := roundi(TRAVEL*RATE)
	var low := 0.0
	var muffled := 0.0
	for i: int in source.size()/2:
		# Cascaded low passes remove the muzzle crack. Spread the report in time.
		low += 0.099*(source.decode_s16(2*i)-low)
		muffled += 0.099*(low-muffled)
		# Retain a low-mid resonance for speakers that roll off the bass.
		var t := float(i)/RATE
		var overtone := PCM_PEAK*0.145*sin(TAU*248*t-2.5*exp(-18*t))*exp(-6*t)
		var v := (muffled+overtone)*smoothstep(0,0.028*RATE,i)
		var j := i+delay
		out[j] += v
		out[j+roundi(0.137*RATE)] += 0.49*v
		out[j+roundi(0.319*RATE)] += 0.26*v
		out[j+roundi(0.552*RATE)] += 0.12*v

static func _wood(t: float,hz: float) -> float:
	if t <= 0.0:
		return 0.0
	var phase := TAU*hz*t
	return exp(-15*t)*(sin(phase)+0.41*sin(2.57*phase)+0.21*sin(4.13*phase))

static func _fill(samples: PackedFloat32Array,cue: String,rng: RandomNumberGenerator) -> void:
	var low := 0.0
	var mid := 0.0
	for i: int in samples.size():
		var t := float(i)/RATE
		var a := t*TAU
		var noise := rng.randf_range(-1,1)
		mid += 0.36*(noise-mid)
		low += 0.051*(mid-low)
		var high := noise-mid
		var v := 0.0
		match cue:
			"deck_cannon":
				var boom := sin(61*a-9.5*exp(-34*t))
				v = 1.6*high*exp(-48*t)+2.0*mid*exp(-15*t)
				v += (boom+2.8*low)*exp(-4.6*t)+0.48*_wood(t-0.068,118)
			"ball_on_wood":
				v = _wood(t,126)+0.66*noise*exp(-90*t)
				v += 0.43*_wood(t-0.043,231)+0.24*_wood(t-0.127,186)
			"breach":
				v = 0.71*_wood(t,88)+_wood(t-0.058,154)+0.55*_wood(t-0.142,323)
				var steam := smoothstep(0.055,0.19,t)*exp(-2.65*t)
				v += steam*(1.4*high+mid+0.23*sin(1310*a+5*sin(8*a)))
			"pistol":
				v = 1.6*noise*exp(-81*t)+sin(274*a-4*exp(-80*t))*exp(-30*t)
				v += 0.47*mid*exp(-9*t)+0.19*_wood(t-0.093,615)
			"cutlass":
				var hit := maxf(t-0.18,0.0)
				var steel := sin(1397*TAU*hit)+0.54*sin(2236*TAU*hit)+0.32*sin(3551*TAU*hit)
				v = mid*exp(-420*pow(t-0.112,2))+steel*exp(-6.6*hit)*smoothstep(0,0.002,hit)
			"sinking":
				var strain := sin(a*(143-13*t)+1.7*sin(6*a)+0.48*sin(24*a))
				var swell := smoothstep(0,0.49,t)*(1.0-smoothstep(1.85,3.65,t))
				v = swell*(0.36*strain+0.21*sin(a*(73-6*t))+0.71*low+0.13*mid)
				v += 0.48*_wood(t-0.72,181)+0.69*_wood(t-1.38,113)+_wood(t-2.14,61)
		samples[i] = v

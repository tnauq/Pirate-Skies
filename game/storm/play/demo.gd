extends Node3D

const Weather := preload("../storm.gd")
const INTERVAL := 6.0
const RATE := 16000
var weather := Weather.new()
var elapsed := 0.0
var until_strike := 2.0
var requested := false
@onready var rain: ShaderMaterial = $Overlay/Rain.material

func _ready() -> void:
	$Camera.look_at($Sloop.position+Vector3.UP*5)
	$Sky.set_height($Camera.position.y)
	weather.center = $Sloop.position
	weather.thunder.connect(_hear)
	var rng := RandomNumberGenerator.new()
	rng.seed = 431
	$Thunder.stream = _rumble(rng)
	_sync()

func _unhandled_input(event: InputEvent) -> void:
	if (event is InputEventScreenTouch and event.pressed) or event.is_action_pressed("ui_accept"):
		requested = true

func _physics_process(delta: float) -> void:
	elapsed += delta
	until_strike -= delta
	weather.step(delta)
	# Keep a passing cell in reach for repeat auditions.
	if weather.center.distance_to($Sloop.position) > Weather.RADIUS+100:
		weather.center = $Sloop.position-weather.velocity.normalized()*(Weather.RADIUS+100)
	if requested or until_strike <= 0.0:
		strike()
	_sync()

func strike() -> void:
	requested = false
	until_strike = INTERVAL
	weather.strike(weather.center,$Camera.position)
	_sync()

func _sync() -> void:
	var eye: Vector3 = $Camera.position
	var target: Vector3 = $Sloop.position
	$Sloop.visible = not weather.hides(eye,target)
	var wet := smoothstep(0.0,Weather.OPAQUE_METRES,weather.rain_metres(eye,target))
	rain.set_shader_parameter("wet",wet)
	rain.set_shader_parameter("elapsed",elapsed)
	rain.set_shader_parameter("flash",smoothstep(0.0,0.12,weather.flash_left))
	$Overlay/Rain.visible = wet > 0.0

func _hear(distance: float) -> void:
	$Thunder.volume_db = linear_to_db(0.65/(1.0+distance/180.0))
	$Thunder.play()

# Original thunder: a short snap and three rolling, filtered noise tails.
func _rumble(rng: RandomNumberGenerator) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(4*RATE)
	var bass := 0.0
	var mid := 0.0
	for i: int in 2*RATE:
		var t := float(i)/RATE
		var white := rng.randf_range(-1,1)
		mid += 0.19*(white-mid)
		bass += 0.044*(mid-bass)
		var roll := exp(-3*t)+0.55*exp(-31*pow(t-0.39,2))+0.28*exp(-14*pow(t-0.89,2))
		var wave := (bass*4.8+mid*0.6)*roll+white*0.8*exp(-53*t)
		data.encode_s16(i*2,roundi(24200*tanh(wave)*smoothstep(0,0.002,t)*(1-smoothstep(1.7,2,t))))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = data
	return clip

func _exit_tree() -> void:
	$Thunder.stop()

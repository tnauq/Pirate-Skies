extends Node3D
## Local endpoints. Feed BowHook's hold and span every physics frame via track.
## The caller decides whether this listener is aboard the struck ship.
const Sounds := preload("sounds.gd")
const Strand := preload("strand.gd")
const SPEED := 115.0
const SPARK_TIME := 0.32
const CUT_TIME := 0.46
var cable := MeshInstance3D.new()
var tip := Node3D.new()
var burst := Node3D.new()
var fray := Node3D.new()
var voices: Dictionary[String,AudioStreamPlayer] = {}
var bow := Vector3.ZERO
var hold := Vector3.ZERO
var span := 0.0
var crew := false
var flight := 0.0
var sparks := 0.0
var cut_time := 0.0

func _init() -> void:
	for part: Node3D in [cable,tip,burst,fray]:
		add_child(part)
		part.hide()
	var mat := paint(Color.WHITE)
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	cable.material_override = mat
	bar(tip,Vector3(-1.4,0,0),Vector3(0.4,0,0),0.32,Color("698399"))
	bar(tip,Vector3(-1.2,0,0),Vector3(-0.8,0,0),0.44,Color("f9b24c"))
	for k: int in 3:
		var arm := Vector3.UP.rotated(Vector3.RIGHT,k*TAU/3)
		var elbow := arm*0.67+Vector3.RIGHT*0.12
		bar(tip,Vector3.RIGHT*0.4,elbow,0.2,Color("829caf"))
		bar(tip,elbow,elbow-Vector3.RIGHT*0.58-arm*0.18,0.16,Color("efd393"))
	for k: int in 13:
		var ray := Vector3.UP.rotated(Vector3.BACK,k*2.4)
		bar(burst,ray*0.4,ray*(1.4+k%4*0.55),0.105,Color("fff89a") if k%2 else Color("ff832b"))
	for k: int in 7:
		var ray := Vector3.UP.rotated(Vector3.RIGHT,k*TAU/7)
		for end: int in [-1,1]:
			bar(fray,Vector3.RIGHT*end*1.8,Vector3.RIGHT*end*0.4+ray*0.76,0.09,Color("f3c787"))
	for cue: String in Sounds.LEVEL:
		var player := AudioStreamPlayer.new()
		player.stream = Sounds.clip(cue)
		player.volume_db = linear_to_db(Sounds.LEVEL[cue])
		add_child(player)
		voices[cue] = player

static func paint(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return mat

static func bar(parent: Node3D,a: Vector3,b: Vector3,width: float,color: Color) -> void:
	var piece := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(a.distance_to(b),width,width)
	piece.mesh = box
	piece.material_override = paint(color)
	piece.position = (a+b)*0.5
	piece.quaternion = Quaternion(Vector3.RIGHT,(b-a).normalized())
	parent.add_child(piece)

func _sound(cue: String) -> void:
	if is_inside_tree():
		voices[cue].play()

func launch(a: Vector3,b: Vector3,length: float,on_ship := false) -> void:
	clear()
	bow = a
	hold = b
	span = length
	crew = on_ship
	flight = a.distance_to(b)/SPEED
	tip.position = a
	tip.show()
	_sound("fire")

func track(a: Vector3,b: Vector3,length: float) -> void:
	var unchanged := bow == a and hold == b and span == length and cable.visible
	bow = a
	hold = b
	span = length
	if flight <= 0 and not unchanged:
		_draw_to(b,length)
		if a.distance_to(b) >= length and not voices.strain.playing:
			_sound("strain")
		elif a.distance_to(b) < length:
			voices.strain.stop()

func _draw_to(end: Vector3,length: float) -> void:
	if bow.is_equal_approx(end):
		cable.hide()
		tip.hide()
		return
	tip.show()
	tip.position = end
	tip.quaternion = Quaternion(Vector3.RIGHT,(end-bow).normalized())
	cable.mesh = Strand.build(bow,end,length)
	cable.show()

func advance(dt: float) -> void:
	if sparks > 0:
		sparks = maxf(0,sparks-dt)
		burst.scale = Vector3.ONE*(2.0-sparks/SPARK_TIME)
		burst.visible = sparks > 0
	if cut_time > 0:
		cut_time = maxf(0,cut_time-dt)
		fray.position.y -= dt*12*(1-cut_time/CUT_TIME)
		fray.scale = Vector3.ONE*(2-cut_time/CUT_TIME)
		fray.visible = cut_time > 0
	if flight <= 0:
		return
	flight = maxf(0,flight-dt)
	if flight > 0:
		var p := tip.position.move_toward(hold,SPEED*dt)
		_draw_to(p,bow.distance_to(p))
	else:
		cable.hide()
		track(bow,hold,span)
		sparks = SPARK_TIME
		burst.position = hold
		burst.scale = Vector3.ONE
		burst.show()
		_sound("bite")
		if crew:
			_sound("knock")

func _physics_process(delta: float) -> void:
	advance(delta)

func sever() -> void:
	if not cable.visible:
		return
	clear()
	fray.position = bow.lerp(hold,0.5)+Vector3.DOWN*Strand.sag(bow,hold,span)
	fray.quaternion = tip.quaternion
	fray.scale = Vector3.ONE
	fray.show()
	cut_time = CUT_TIME
	_sound("snap")

func clear() -> void:
	flight = 0
	cut_time = 0
	sparks = 0
	for part: Node3D in [tip,cable,burst,fray]:
		part.hide()
	for player: AudioStreamPlayer in voices.values():
		player.stop()

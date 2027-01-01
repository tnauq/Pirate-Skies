class_name Plume
extends Node3D

signal damage_started

const Cycle := preload("cycle.gd")
const SPARKS := 60
const HEIGHT := 78.0
const RATE := 11025
var cycle := Cycle.new()
var sparks: MeshInstance3D
var rumble: AudioStreamPlayer3D
var frame := 0
var start := 0
var spray := StandardMaterial3D.new()
static var sound: AudioStreamWAV

func _ready() -> void:
	sparks = MeshInstance3D.new()
	sparks.name = "Sparks"
	sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sparks.visible = false
	spray.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spray.cull_mode = BaseMaterial3D.CULL_DISABLED
	spray.vertex_color_use_as_albedo = true
	spray.vertex_color_is_srgb = true
	sparks.material_override = spray
	add_child(sparks)
	rumble = AudioStreamPlayer3D.new()
	rumble.name = "Rumble"
	rumble.unit_size = 105.0
	rumble.max_distance = 400.0
	if not sound:
		sound = _rumble()
	rumble.stream = sound
	add_child(rumble)

func warn(seconds: float) -> void:
	if cycle.finish >= 0:
		return
	var fresh := cycle.deadline < 0
	var now := frame
	cycle.warn(now,seconds,Engine.physics_ticks_per_second)
	if fresh:
		start = now
		rumble.play()
		sparks.visible = true
		_draw_spray(0.0,false)

## An unannounced request starts the minimum warning. A pending warning auto-fires.
func burst() -> void:
	if cycle.deadline < 0 and cycle.finish < 0:
		warn(Cycle.MIN_WARNING)

func _physics_process(_delta: float) -> void:
	var now := frame
	frame += 1
	var rate := Engine.physics_ticks_per_second
	var fired := cycle.advance(now,rate)
	if fired:
		start = now
		rumble.stop()
	sparks.visible = cycle.deadline >= 0 or cycle.finish >= 0
	if sparks.visible:
		_draw_spray(float(now-start)/rate,cycle.finish >= 0)
	if fired:
		damage_started.emit()

func _rumble() -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = RATE*2
	var data := PackedByteArray()
	data.resize(wav.loop_end*2)
	for i: int in wav.loop_end:
		var t := TAU*i/RATE
		var low := sin(t*52 + 1.8*sin(t*3)) + 0.55*sin(t*80.5) + 0.32*sin(t*133)
		data.encode_s16(i*2,roundi(8500*low*(0.72-0.28*cos(t*4))))
	wav.data = data
	return wav

func _triangle(st: SurfaceTool, a: Vector3,b: Vector3,c: Vector3,tint: Color) -> void:
	st.set_color(tint)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)

func _draw_spray(time: float, erupting: bool) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var strength := sin(PI*clampf(time/Cycle.DURATION,0.0,1.0)) if erupting else 0.0
	var radius := 10.0 + 2.0*sin(time*9)
	for i: int in 40:
		var a := Vector3.RIGHT.rotated(Vector3.UP,TAU*i/40)
		var b := Vector3.RIGHT.rotated(Vector3.UP,TAU*(i+1)/40)
		for band: int in 2:
			var inner := radius-1.3 if band == 0 else radius-3.0
			var outer := radius if band == 0 else radius-1.3
			var ink := Color("fffbb6") if band == 0 else Color("ff6408")
			var y := Vector3.UP*0.55
			_triangle(st,y+a*inner,y+a*outer,y+b*outer,ink)
			_triangle(st,y+b*outer,y+b*inner,y+a*inner,ink)
		if erupting:
			var length_m := HEIGHT*strength*(0.63+0.31*sin(i*4.9+time*9))
			var tip := a*(6+strength*(3+i%10)) + Vector3.UP*length_m
			var shoulder := a*5 + Vector3.UP*strength*HEIGHT*0.4
			var next := b*5 + Vector3.UP*strength*HEIGHT*0.4
			var fire := Color("ff510b") if i%3 else Color("ffbb21")
			_triangle(st,a*11,b*11,shoulder,fire)
			_triangle(st,shoulder,next,b*11,fire)
			_triangle(st,shoulder,next,tip,fire)
			_triangle(st,a*5,b*5,Vector3.UP*HEIGHT*strength,Color("fff590"))
	var camera := get_viewport().get_camera_3d()
	var right := camera.global_basis.x if camera else Vector3.RIGHT
	for i: int in SPARKS:
		var phase := fposmod(time*(0.75+0.06*(i%6))+i*0.618034,1.0)
		var direction := Vector3.RIGHT.rotated(Vector3.UP,i*2.39996)
		var reach := (12.0 + i%11*1.8) * (1.0+2.2*strength)
		var drift := direction*(11.0+i%9+strength*20.0)
		var p := phase*drift + Vector3.UP*(1+4*phase*(1-phase)*reach)
		var velocity := (drift+Vector3.UP*4*(1-2*phase)*reach).normalized()
		var across := velocity.cross(camera.global_basis.z if camera else Vector3.BACK)
		var width := (across.normalized() if not across.is_zero_approx() else right)*(0.72+strength*0.35)
		_triangle(st,p-width,p+width,p-velocity*5.0,Color("ff8b08"))
		_triangle(st,p-width,p+width,p+velocity*2.3,Color("fffec9"))
	sparks.mesh = st.commit()

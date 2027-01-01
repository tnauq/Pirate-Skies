class_name SteamEffects
extends Node3D
## Attach at the deck origin. Supply the current state after the hull physics tick.
const PUFFS := 16
var jets: MultiMeshInstance3D
var keel: MeshInstance3D
var gauge: MeshInstance3D
var pocket: MeshInstance3D
var holes := 0
var clock := 0.0

func _ready() -> void:
	keel = _piece("Keel",_keel(),Color("942314"))
	keel.position.y = -3.56
	var frame := _piece("Frame",_rails(0.58,10.6),Color("342438"))
	gauge = _piece("Pressure",_rails(0.34,10.2),Color("ffc448"))
	frame.position.y = -2.04
	gauge.position.y = frame.position.y
	pocket = _piece("Pocket",_orbits(),Color("54ffe3"))
	pocket.position.y = 3.7
	jets = MultiMeshInstance3D.new()
	jets.name = "SteamJets"
	jets.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ball := SphereMesh.new()
	ball.radial_segments = 8
	ball.rings = 4
	ball.radius = 1
	ball.height = 2
	jets.multimesh = MultiMesh.new()
	jets.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	jets.multimesh.use_colors = true
	jets.multimesh.mesh = ball
	var paint := _paint(Color.WHITE)
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	jets.material_override = paint
	add_child(jets)
	update_state(0,0,0,false)

func _paint(tint: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = tint
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return mat

func _piece(label: String, shape: Mesh, tint: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = shape
	part.material_override = _paint(tint)
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)
	return part

func _bar(size: Vector3) -> BoxMesh:
	var bar := BoxMesh.new()
	bar.size = size
	return bar

func _keel() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: int in [-1,1]:
		var x := side*0.48
		var bottom := Vector3(0,-0.32,0)
		var bow := Vector3(x,0.48,-5.6)
		var stern := Vector3(x,0.48,4.7)
		var front := bottom+Vector3.FORWARD*4.6
		var back := bottom+Vector3.BACK*3.9
		for point: Vector3 in [bow,stern,front,front,stern,back]:
			st.add_vertex(point)
	return st.commit()

func _rails(height: float,length_m: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	# Paired sight glasses at the waterline and matching strips above the deck.
	var width := 0.16 if height > 0.5 else 0.23
	for side: int in [-1,1]:
		var strip := _bar(Vector3(width,height,length_m))
		st.append_from(strip,0,Transform3D(Basis.IDENTITY,Vector3(2.39*side,0,0)))
		var top := _bar(Vector3(height,width,length_m))
		st.append_from(top,0,Transform3D(Basis.IDENTITY,Vector3(1.15*side,2.05,0)))
	return st.commit()

func _orbits() -> ArrayMesh:
	var st := SurfaceTool.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 11.88
	ring.outer_radius = 12.0
	ring.rings = 56
	ring.ring_segments = 5
	for tilt: float in [0.0,1.08,-1.08]:
		st.append_from(ring,0,Transform3D(Basis(Vector3.FORWARD,0.47)*Basis(Vector3.RIGHT,tilt),Vector3.ZERO))
	var shard := _bar(Vector3(0.35,0.65,0.35))
	for i: int in 12:
		var angle := TAU*i/12
		var offset := Vector3(10*cos(angle),6*sin(3*angle+0.7),10*sin(angle))
		st.append_from(shard,0,Transform3D(Basis(Vector3.RIGHT,angle),offset))
	return st.commit()

func update_state(breaches: int,pressure: float,fallen: float,pocket_active: bool) -> void:
	var hot := Tune.number("ram.hot_after")
	var tint := Color("942314").lerp(Color("ffcf55"),clampf(fallen/hot,0,1))
	(keel.material_override as StandardMaterial3D).albedo_color = Color.WHITE if fallen >= hot else tint
	var fill := clampf(pressure/Tune.number("hull.sunk"),0,1)
	gauge.visible = fill > 0
	gauge.scale.z = maxf(0.0001,fill)
	gauge.position.z = (1.0-fill)*5.1
	var danger := pressure >= Tune.number("hull.warning")
	(gauge.material_override as StandardMaterial3D).albedo_color = Color("ff3935") if danger else Color("ffcd43")
	pocket.visible = pocket_active
	if holes != maxi(0,breaches):
		holes = maxi(0,breaches)
		jets.multimesh.instance_count = holes*PUFFS
		_steam()

func _process(delta: float) -> void:
	clock += delta
	if pocket.visible:
		pocket.rotation.y = clock*0.31
		pocket.scale = Vector3.ONE*(1+0.026*sin(clock*2.1))
	if holes > 0:
		_steam()

func _steam() -> void:
	for id: int in jets.multimesh.instance_count:
		jets.multimesh.set_instance_transform(id,puff_pose(id))
		jets.multimesh.set_instance_color(id,puff_tint(id))

func puff_pose(id: int) -> Transform3D:
	var i := id / PUFFS
	var k := id % PUFFS
	var z := (i-0.5*(holes-1))*minf(4.9,11.0/maxi(1,holes-1))
	var age := fposmod(clock*0.51+float(k)/PUFFS+i*0.31,1)
	var radius := (0.24+1.26*age)*(1-smoothstep(0.66,1,age))
	radius *= 0.92+0.17*sin(k*2.77+i)
	var p := Vector3(-2.55-5.4*age,-1.38+7.1*age*age,z+age*(0.76*sin(i+age*8+clock)+0.45*cos(k*3.7)))
	var scale3 := Vector3(1.21,1.0,0.92)*maxf(radius,0.001)
	return Transform3D(Basis.from_scale(scale3),p)

func puff_tint(id: int) -> Color:
	return Color("cff6ff").lerp(Color.WHITE,0.5+0.5*sin((id%PUFFS)*2.4))

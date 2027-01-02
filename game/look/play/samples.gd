extends Node3D
## A tray of twelve original silhouettes. Each model has its own local origin.
const PALETTES := [preload("../space.tres"), preload("../mesosphere.tres"),
	preload("../troposphere.tres"), preload("../surface.tres")]
const I := LowPoly.Ink
var pen: LowPoly

func _ready() -> void:
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.rotation_degrees.x = -18
	camera.position = camera.basis.z * 24
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("101124")
	add_child(camera)
	for i: int in 4:
		var panel := Sprite3D.new()
		var hue: Color = [Color("373371"),Color("73c8ed"),Color("116969"),Color("bf4136")][i]
		var sky := GradientTexture2D.new()
		sky.gradient = Gradient.new()
		sky.gradient.colors = PackedColorArray([hue.darkened(0.64),hue])
		sky.fill_to = Vector2.DOWN
		panel.texture = sky
		panel.shaded = false
		panel.transparent = false
		panel.scale = Vector3(10.16,5.86,1)
		panel.pixel_size = 1.0/sky.width
		panel.position = Vector3(-5.1 if i%2 == 0 else 5.1,2.95 if i<2 else -2.95,-30)
		camera.add_child(panel)
	var pieces: Array[Callable] = [_satellite,_moon,_beacon,_keep,_mill,_spire,
		_palm,_temple,_falls,_basalt,_crater,_eruption]
	for i: int in pieces.size():
		pen = LowPoly.new()
		pieces[i].call()
		var piece := pen.build(PALETTES[floori(i/3.0)])
		piece.name = pieces[i].get_method()
		piece.rotation_degrees.y = -22
		piece.position = camera.basis * Vector3((i%6-2.5)*3.4, 2.95 if i<6 else -2.95, 0)
		add_child(piece)
	get_viewport().size_changed.connect(_fit.bind(camera))
	_fit(camera)

func _fit(camera: Camera3D) -> void:
	var size := get_viewport().get_visible_rect().size
	camera.size = maxf(11.8, 20.4*size.y/size.x)

# Stacked frustums. Each Vector3 gives height, radius and the ink of the incoming band.
func _lathe(at: Vector3, sides: int, profile: Array[Vector3], axis: Basis = Basis.IDENTITY) -> void:
	var prev := PackedVector3Array()
	for row: Vector3 in profile:
		var ring := PackedVector3Array()
		for j: int in sides:
			var t := TAU*(j+0.5)/sides
			ring.append(at + axis*Vector3(cos(t)*row.y,row.x,sin(t)*row.y))
		if prev.is_empty():
			var cap := ring.duplicate()
			cap.reverse()
			pen.face(cap,int(row.z) as LowPoly.Ink)
		else:
			pen.band(prev,ring,int(row.z) as LowPoly.Ink)
		prev = ring
	pen.face(prev,int(profile[-1].z) as LowPoly.Ink)

func _block(at: Vector3, size: Vector3, ink: LowPoly.Ink, rot: Basis = Basis.IDENTITY) -> void:
	_lathe(at,4,[Vector3(-0.5,0.707107,ink),Vector3(0.5,0.707107,ink)],rot*Basis.from_scale(size))

func _satellite() -> void:
	_lathe(Vector3.ZERO,8,[Vector3(-0.8,0.32,1),Vector3(-0.5,0.46,2),Vector3(0.5,0.46,3),
		Vector3(0.62,0.39,2),Vector3(0.9,0.08,0),Vector3(1.6,0.045,3),Vector3(1.76,0.1,4)])
	_block(Vector3.ZERO,Vector3(3,0.1,0.1),I.TRIM)
	for s: int in [-1,1]:
		_block(Vector3(s*1.07,0,0),Vector3(1,1.32,0.09),I.DARK)
		for j: int in 4:
			_block(Vector3(s*1.07,j*0.32-0.48,0.06),Vector3(0.91,0.035,0.04),I.GLOW)
	_block(Vector3(0,0,0.45),Vector3(0.36,0.35,0.12),I.GLOW)

func _moon() -> void:
	_lathe(Vector3.ZERO,9,[Vector3(-1.18,0.43,1),Vector3(-0.65,1.04,1),Vector3(0.2,1.23,0),
		Vector3(0.87,0.88,0),Vector3(1.1,0.5,3)])
	for p: Vector3 in [Vector3(0,0.3,1.07),Vector3(0.84,0.38,0.65),Vector3(0,1,0)]:
		_lathe(p,7,[Vector3(-0.13,0.47,0),Vector3(0.15,0.34,3),Vector3(0.17,0.25,0),
			Vector3(0.18,0.21,1)],Basis(Quaternion(Vector3.UP,p.normalized())))

func _beacon() -> void:
	_lathe(Vector3.ZERO,8,[Vector3(-1.8,0.05,2),Vector3(-0.6,0.44,1),Vector3(-0.35,0.66,0),
		Vector3(0,0.4,3),Vector3(1.25,0.17,4),Vector3(1.8,0.035,3)])
	for j: int in 12:
		var rot := Basis(Vector3.FORWARD,TAU*j/12)
		_block(rot*Vector3.UP*1.13,Vector3(0.62,0.16,0.27),I.TRIM if j%3 else I.GLOW,rot)

func _isle() -> void:
	_lathe(Vector3.DOWN*0.85,8,[Vector3(-1.05,0.15,1),Vector3(-0.45,0.88,1),
		Vector3(-0.12,1.22,0),Vector3(0,1.26,4)])

func _keep() -> void:
	_isle()
	for j: int in [-1,0,1]:
		var h := 1.7 if j == 0 else 0.62
		_lathe(Vector3(j*0.69,0,abs(j)*0.28),8,[Vector3(-0.86,0.4,0),Vector3(h-0.6,0.34,3),
			Vector3(h-0.52,0.48,1),Vector3(h-0.32,0.48,0),Vector3(h+0.46,0.03,2)])
		_block(Vector3(j*0.69,h-0.98,abs(j)*0.28+0.32),Vector3(0.14,0.36,0.06),I.DARK)

func _mill() -> void:
	_isle()
	_lathe(Vector3.ZERO,8,[Vector3(-0.86,0.67,0),Vector3(0.98,0.38,3),Vector3(1.06,0.55,1),
		Vector3(1.67,0.04,2)])
	for i: int in 4:
		var rot := Basis(Vector3.BACK,0.58+i*PI/2)
		_block(Vector3(0,0.82,0.64)+rot*Vector3.UP*0.72,Vector3(0.12,1.46,0.12),I.DARK,rot)
		_block(Vector3(0,0.82,0.64)+rot*Vector3(0.19,0.92,0),Vector3(0.29,1,0.07),I.BASE,rot)
	_block(Vector3(0,0.82,0.76),Vector3.ONE*0.33,I.TRIM)

func _spire() -> void:
	_isle()
	_lathe(Vector3.ZERO,6,[Vector3(-0.9,0.73,1),Vector3(0.48,0.42,0),Vector3(0.57,0.83,1),
		Vector3(0.72,0.83,2),Vector3(0.8,0.47,1),Vector3(1.44,0.47,3),Vector3(1.5,0.76,1),
		Vector3(2,0.06,2)])
	for i: int in 6:
		var p := Basis(Vector3.UP,TAU*i/6)*Vector3.BACK*0.48
		_block(p+Vector3.UP*1.09,Vector3(0.1,0.7,0.1),I.DARK)

func _palm() -> void:
	_lathe(Vector3.ZERO,7,[Vector3(-1.7,0.3,1),Vector3(-1.25,1.06,1),Vector3(-1.03,1.08,0),
		Vector3(-0.97,0.29,2),Vector3(0.96,0.14,3)])
	for i: int in 9:
		var rot := Basis(Vector3.UP,TAU*i/9)
		var peak := 1.34 + 0.38*(i%2)
		var a := Vector3.UP*0.93
		var b := rot*Vector3(0.76,peak,0.42)
		var c := rot*Vector3(1.49,peak-0.72,0)
		var d := rot*Vector3(0.76,peak,-0.42)
		var m := rot*Vector3(0.76,peak+0.23,0)
		var ring := [a,d,c,b]
		for j: int in 4:
			pen.face([ring[j-1],ring[j],m],I.TRIM if i%2 else I.BASE)
			pen.face([ring[j],ring[j-1],a-Vector3.UP*0.04],I.BASE)

func _temple() -> void:
	for j: int in 5:
		var w := 2.38-j*0.33
		_block(Vector3(0,-1.39+j*0.32,0),Vector3(w,0.33,w),I.BASE if j%2 else I.DARK)
	for s: int in [-1,1]:
		_block(Vector3(s*0.41,0.44,0),Vector3(0.35,1.08,0.9),I.LIGHT)
	_block(Vector3(0,1.04,0),Vector3(1.56,0.28,1.36),I.TRIM)
	_block(Vector3(0,1.35,0),Vector3(0.42,0.42,0.42),I.GLOW,Basis(Vector3.BACK,PI/4))
	for i: int in 6:
		_block(Vector3(0,-1.44+i*0.24,1.18-i*0.15),Vector3(0.53,0.28,0.38),I.LIGHT)

func _falls() -> void:
	_lathe(Vector3.ZERO,7,[Vector3(-0.76,0.15,1),Vector3(0.5,1.17,1),Vector3(0.86,1.28,0),
		Vector3(1,1.24,2)])
	for i: int in 3:
		_block(Vector3(0.3*i-0.3,-0.45,1.11),Vector3(0.31,2.64+0.27*i,0.31),I.GLOW if i!=1 else I.BASE)
		_block(Vector3(0.3*i-0.3,0.93,0.57),Vector3(0.31,0.2,1.38),I.GLOW if i!=1 else I.BASE)
	for i: int in [-1,1]:
		_lathe(Vector3(i*0.68,1,-0.22),6,[Vector3(-0.1,0.48,0),Vector3(0.54,0.59,0),Vector3(0.85,0.19,2)])

func _basalt() -> void:
	for i: int in 5:
		var h: Array[float] = [0.22,1.35,2.09,0.61,0.04]
		_lathe(Vector3((i-2)*0.53,0,(i%2)*0.38),6,[Vector3(-1.68,0.42,1),
			Vector3(-1.3,0.44,3),Vector3(h[i]-0.44,0.34,1),Vector3(h[i],0.24,0)])

func _crater() -> void:
	_lathe(Vector3.ZERO,9,[Vector3(-1.42,0.85,1),Vector3(-0.98,1.35,0),Vector3(-0.7,1.24,2),
		Vector3(0.61,0.72,1),Vector3(0.86,0.81,3),Vector3(0.88,0.6,2),Vector3(0.89,0.49,4)])
	for i: int in 6:
		var rot := Basis(Vector3.UP,i*TAU/6)
		_block(rot*Vector3(0,0.05,0.97),Vector3(0.12,1.63,0.1),I.LIGHT,rot*Basis(Vector3.RIGHT,-0.37))

func _eruption() -> void:
	_lathe(Vector3.ZERO,7,[Vector3(-1.6,1.13,1),Vector3(-1.37,1.21,2),Vector3(-1.12,0.9,3),
		Vector3(-1.02,0.6,4),Vector3(0.2,0.3,4),Vector3(0.5,0.22,3),Vector3(1.14,0.54,4),Vector3(1.38,0.12,2)])
	for i: int in 9:
		var rot := Basis(Vector3.BACK,0.7*i)
		_block(Vector3(0,0.83,0)+rot*Vector3.UP*(0.96+0.3*(i%2)),Vector3(0.17,0.38,0.2),I.GLOW,rot)

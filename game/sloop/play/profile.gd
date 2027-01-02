extends SceneTree
## Headless proof sheet. Project the actual indexed faces using the sample camera.
## godot --headless --script game/sloop/play/profile.gd
const SIZE := Vector2i(1280,720)
var depth := PackedFloat32Array()
var image := Image.create_empty(SIZE.x,SIZE.y,false,Image.FORMAT_RGB8)

func _initialize() -> void:
	render.call_deferred()

func render() -> void:
	var sample := preload("sloop.tscn").instantiate()
	root.add_child(sample)
	depth.resize(SIZE.x*SIZE.y)
	for label: String in ["near","far"]:
		sample.distant = label == "far"
		sample.place_camera()
		var camera: Camera3D = sample.camera
		depth.fill(INF)
		image.fill(camera.environment.background_color)
		for part: Node in sample.get_node("Sloop").get_children():
			if part is MeshInstance3D and part.visible:
				draw_mesh(part,camera)
		var path := "user://sloop-" + label + ".png"
		print(ProjectSettings.globalize_path(path))
		if image.save_png(path) != OK:
			quit(1)
			return
	quit()

func draw_mesh(part: MeshInstance3D, camera: Camera3D) -> void:
	var mat := part.mesh.surface_get_material(0) as ShaderMaterial
	var arrays := part.mesh.surface_get_arrays(0)
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var faces := part.global_transform * part.mesh.get_faces()
	var lens := SIZE.y * 0.5 / tan(deg_to_rad(camera.fov/2))
	for i: int in range(0,faces.size(),3):
		var normal := (faces[i+2]-faces[i]).cross(faces[i+1]-faces[i]).normalized()
		if normal.dot(camera.position-faces[i]) <= 0:
			continue
		var ink := roundi(colors[i].r*4)
		var key: String = ["base","dark","trim","highlight","glow"][ink]
		var paint: Color = mat.get_shader_parameter(key)
		var sun := normal.dot(Vector3(-0.55,0.85,0.4).normalized())
		var light := 1.0 if sun >= 0.55 or ink == 4 else (0.67 if sun >= -0.1 else 0.36)
		var shadow: Color = mat.get_shader_parameter("shadow")
		var fog: Color = mat.get_shader_parameter("fog")
		var color := (paint*shadow).lerp(paint,light)
		color = color.lerp(fog,smoothstep(45,mat.get_shader_parameter("fog_end"),camera.position.distance_to(faces[i])))
		var tri := PackedVector3Array()
		for j: int in 3:
			var v := camera.to_local(faces[i+j])
			tri.append(Vector3(640-lens*v.x/v.z,360+lens*v.y/v.z,-v.z))
		fill_triangle(tri[0],tri[1],tri[2],color)

func fill_triangle(a: Vector3,b: Vector3,c: Vector3,color: Color) -> void:
	var low := a.min(b).min(c)
	var high := a.max(b).max(c)
	var u := Vector2(b.x-a.x,b.y-a.y)
	var v := Vector2(c.x-a.x,c.y-a.y)
	var area := u.cross(v)
	if is_zero_approx(area):
		return
	for y: int in range(maxi(0,floori(low.y)),mini(SIZE.y,ceili(high.y))):
		for x: int in range(maxi(0,floori(low.x)),mini(SIZE.x,ceili(high.x))):
			var p := Vector2(x+0.5-a.x,y+0.5-a.y)
			var s := p.cross(v)/area
			var t := u.cross(p)/area
			if s < 0 or t < 0 or s+t > 1:
				continue
			var z := 1.0/((1-s-t)/a.z+s/b.z+t/c.z)
			var index := y*SIZE.x+x
			if z < depth[index]:
				depth[index] = z
				image.set_pixel(x,y,color)

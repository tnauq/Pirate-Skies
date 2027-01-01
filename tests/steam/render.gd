extends SceneTree
## Run godot --headless -s tests/steam/render.gd to regenerate both previews.
## Software projection adapted from the sloop profile, with the live puff poses.
const SIZE := Vector2i(1440,810)
var depth := PackedFloat32Array()
var image := Image.create_empty(SIZE.x,SIZE.y,false,Image.FORMAT_RGB8)
var camera: Camera3D

func _initialize() -> void:
	render.call_deferred()

func render() -> void:
	var scene := (load("res://game/steam/play/steam.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	camera = scene.get_node("Camera")
	depth.resize(SIZE.x*SIZE.y)
	for view: String in ["breaches","wreck"]:
		if view=="wreck":
			scene.wreck = true
			scene._refresh()
		image.fill(camera.environment.background_color)
		depth.fill(INF)
		for part: GeometryInstance3D in scene.find_children("*","GeometryInstance3D",true,false):
			if not part.visible:
				continue
			if part is MultiMeshInstance3D:
				for i: int in part.multimesh.instance_count:
					draw(part.multimesh.mesh,part.global_transform*part.get_parent().puff_pose(i),part.material_override,part.get_parent().puff_tint(i))
			else:
				draw(part.mesh,part.global_transform,part.material_override,Color.WHITE)
		if image.save_png("res://game/steam/views/"+view+".png") != OK:
			quit(1)
			return
	quit()

func draw(mesh: Mesh, pose: Transform3D,mat: Material,tint: Color) -> void:
	var faces := mesh.get_faces()
	var arrays := mesh.surface_get_arrays(0)
	var lens := SIZE.y * 0.5 / tan(deg_to_rad(camera.fov/2))
	for i: int in range(0,faces.size(),3):
		var color := tint
		if mat is ShaderMaterial:
			var normal := pose.basis*(faces[i+2]-faces[i]).cross(faces[i+1]-faces[i]).normalized()
			if normal.dot(camera.position-pose*faces[i]) <= 0:
				continue
			var ink := roundi(arrays[Mesh.ARRAY_COLOR][i].r*4)
			var key: String = ["base","dark","trim","highlight","glow"][ink]
			var paint: Color = mat.get_shader_parameter(key)
			var sun := normal.dot(Vector3(-0.55,0.85,0.4).normalized())
			var light := 1.0 if sun >= 0.55 or ink == 4 else (0.67 if sun >= -0.1 else 0.36)
			var shadow: Color = mat.get_shader_parameter("shadow")
			var fog: Color = mat.get_shader_parameter("fog")
			color = (paint*shadow).lerp(paint,light)
			color = color.lerp(fog,smoothstep(45,mat.get_shader_parameter("fog_end"),camera.position.distance_to(pose*faces[i])))
		else:
			color *= mat.albedo_color
		var tri := PackedVector3Array()
		for j: int in 3:
			var v := camera.to_local(pose*faces[i+j])
			tri.append(Vector3(720-lens*v.x/v.z,405+lens*v.y/v.z,-v.z))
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

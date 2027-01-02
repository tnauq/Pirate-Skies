extends SceneTree
## Run godot --headless -s tests/rope/render.gd to regenerate the comparison.
## Software projection adapted from the sloop profile, via tests/steam.
const SIZE := Vector2i(1440,810)
var depth := PackedFloat32Array()
var image := Image.create_empty(SIZE.x,SIZE.y,false,Image.FORMAT_RGB8)
var camera: Camera3D

func _initialize() -> void:
	render.call_deferred()

func render() -> void:
	var scene := (load("res://game/rope/play/rope.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	camera = scene.get_node("Camera")
	depth.resize(SIZE.x*SIZE.y)
	depth.fill(INF)
	image.fill(camera.environment.background_color)
	var lens := SIZE.y*0.5/tan(deg_to_rad(camera.fov/2))
	for part: MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
		if not part.is_visible_in_tree():
			continue
		var arrays := part.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		for i: int in range(0,indices.size(),3):
			var color: Color = part.material_override.albedo_color
			var tri := PackedVector3Array()
			for j: int in 3:
				var id := indices[i+j]
				var v := camera.to_local(part.to_global(vertices[id]))
				tri.append(Vector3(720-lens*v.x/v.z,405+lens*v.y/v.z,-v.z))
				if arrays[Mesh.ARRAY_COLOR] != null:
					color = color.lerp(arrays[Mesh.ARRAY_COLOR][id],1.0/(j+1))
			fill_triangle(tri[0],tri[1],tri[2],color)
	scene.tight.clear()
	scene.slack.clear()
	await process_frame
	await process_frame
	quit(image.save_png("res://game/rope/views/rope.png"))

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

extends RefCounted
## The aft portion of the last fin rib narrows into the striking point.
const Nest := preload("sunfish.gd")
const I := LowPoly.Ink
const POINT := Vector3(0,Nest.FLOOR+Nest.DROP-2.5,3.38)
var rules := HotRam.new()
var blade: MeshInstance3D
var tip: Marker3D
var cool: ShaderMaterial
var hot: ShaderMaterial

func build(ship: Node3D, base: PackedVector3Array, finish: Callable) -> void:
	var pen: LowPoly = ship.get("pen")
	var points := base.duplicate()
	var previous := base
	# Depth, inner curve and trailing edge. Carry the same six panel rails to the tip.
	for row: Vector3 in [Vector3(0.19,2.98,4.70),Vector3(0.58,3.17,4.65),
			Vector3(1.36,3.28,4.52),Vector3(2.6,3.35,4.23),Vector3(3.98,3.38,3.80)]:
		var ring := PackedVector3Array()
		var scale := (row.z-row.y)/(base[2].z-base[0].z)
		for p: Vector3 in base:
			ring.append(Vector3(p.x*scale,Nest.TIP-row.x,row.y+(p.z-base[0].z)*scale))
		for i: int in ring.size():
			var ink := I.TRIM if i in [1,5] else I.DARK
			pen.face([ring[i-1],ring[i],previous[i],previous[i-1]],ink)
			var radius := 0.044 if i in [1,4] else 0.025
			ship.call("rod",previous[i],ring[i],radius*sqrt(scale),I.LIGHT)
		points.append_array(ring)
		previous = ring
	for i: int in previous.size():
		pen.face([POINT,previous[i],previous[i-1]],I.TRIM if i in [1,5] else I.DARK)
	blade = finish.call("RamBlade")
	cool = blade.mesh.surface_get_material(0) as ShaderMaterial
	hot = cool.duplicate()
	hot.set_shader_parameter("dark",Color("ff7624"))
	hot.set_shader_parameter("highlight",Color("fffbe1"))
	hot.set_shader_parameter("shadow",Color("ffeed0"))
	tip = Marker3D.new()
	tip.name = "RamTip"
	tip.position = POINT
	ship.add_child(tip)
	points.append(POINT)
	var contact := CollisionShape3D.new()
	contact.name = "RamBlade"
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	contact.shape = shape
	ship.get_node("Hit").add_child(contact)

func set_drop(fallen: float) -> void:
	var mat := hot if rules.glowing(fallen) else cool
	if blade.mesh.surface_get_material(0)!=mat:
		blade.mesh.surface_set_material(0,mat)

## Sweep the actual tip through one physics step, excluding our own hit shapes.
func deck_contact(motion: Vector3) -> Dictionary:
	if motion.y>=0:
		return {}
	var own := tip.get_parent().get_node("Hit") as Area3D
	var start := tip.global_position
	var sweep := PhysicsRayQueryParameters3D.create(start,start+motion,own.collision_layer,[own.get_rid()])
	sweep.collide_with_areas = true
	sweep.collide_with_bodies = false
	var hit := tip.get_world_3d().direct_space_state.intersect_ray(sweep)
	if hit.is_empty() or hit.normal.dot(Vector3.UP)<0.7:
		return {}
	var area := hit.collider as Area3D
	if area.shape_owner_get_owner(area.shape_find_owner(hit.shape))!=area.get_node_or_null("Hull"):
		return {}
	return hit

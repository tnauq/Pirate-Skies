class_name Budget
extends RefCounted
## Counts and checks the phone's budget for a scene.
## Limits are for the Compatibility renderer in a phone browser (iPhone 17e).
## Provisional content limits, pending hardware measurements.
## - triangles: cap geometry submitted across all instance copies
## - meshes: each MeshInstance3D is roughly a draw call; stay under 100 to avoid CPU overhead
## - materials: unique materials cause state changes; keep under 12 for mobile
## - lights: forward rendering cost grows with lights; bound work per object
## - shadow_casters: shadow map rendering is the most expensive; limit to 40 geometry casters

const LIMIT_TRIANGLES: int = 50000
const LIMIT_MESHES: int = 100
const LIMIT_MATERIALS: int = 12
const LIMIT_LIGHTS: int = 6
const LIMIT_SHADOW_CASTERS: int = 40

static func count(root: Node) -> Dictionary:
	var counts: Dictionary = {
		"triangles": 0,
		"meshes": 0,
		"materials": {},
		"lights": 0,
		"shadow_casters": 0,
	}
	_walk(root, counts)
	counts.materials = counts.materials.size()
	return counts

static func within_limits(counts: Dictionary) -> bool:
	return counts.triangles <= LIMIT_TRIANGLES \
		and counts.meshes <= LIMIT_MESHES \
		and counts.materials <= LIMIT_MATERIALS \
		and counts.lights <= LIMIT_LIGHTS \
		and counts.shadow_casters <= LIMIT_SHADOW_CASTERS

static func _walk(node: Node, counts: Dictionary) -> void:
	if node is MeshInstance3D:
		_geometry(node,node.mesh,1,counts)
	elif node is MultiMeshInstance3D and node.multimesh != null:
		var batch: MultiMesh = node.multimesh
		var copies := batch.visible_instance_count
		_geometry(node,batch.mesh,batch.instance_count if copies < 0 else copies,counts)
	elif node is Light3D:
		counts.lights += 1
	for child: Node in node.get_children():
		_walk(child,counts)

static func _geometry(item: GeometryInstance3D, mesh: Mesh, copies: int, counts: Dictionary) -> void:
	if mesh == null or copies == 0:
		return
	counts.meshes += 1
	counts.triangles += int(mesh.get_faces().size()/3)*copies
	if item.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
		counts.shadow_casters += 1
	if item.material_overlay:
		counts.materials[item.material_overlay] = true
	for surface: int in mesh.get_surface_count():
		var active := item.material_override
		if active == null and item is MeshInstance3D:
			active = item.get_surface_override_material(surface)
		if active == null:
			active = mesh.surface_get_material(surface)
		if active:
			counts.materials[active] = true

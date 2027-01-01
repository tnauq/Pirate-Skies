class_name Budget
extends RefCounted
## Counts and checks the phone's budget for a scene.
## Limits are for the Compatibility renderer in a phone browser (iPhone 17e).
## Reasons:
## - triangles: vertex processing and fill rate stay under ~50k so the GPU keeps 30+ fps
## - meshes: each MeshInstance3D is roughly a draw call; stay under 100 to avoid CPU overhead
## - materials: unique materials cause state changes; keep under 12 for mobile
## - lights: forward rendering cost grows with lights; 6 is safe for the prototype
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
		var mesh_instance: MeshInstance3D = node as MeshInstance3D
		var mesh: Mesh = mesh_instance.mesh
		if mesh != null:
			counts.meshes += 1
			var faces: PackedVector3Array = mesh.get_faces()
			counts.triangles += faces.size() / 3
			for surface: int in mesh.get_surface_count():
				var material: Material = mesh.surface_get_material(surface)
				if material != null:
					counts.materials[material] = true
				var override: Material = mesh_instance.get_surface_override_material(surface)
				if override != null:
					counts.materials[override] = true
			if mesh_instance.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				counts.shadow_casters += 1
	if node is Light3D:
		counts.lights += 1
	for child: Node in node.get_children():
		_walk(child, counts)

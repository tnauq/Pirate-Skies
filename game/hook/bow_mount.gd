extends Node3D
## Flight-course adapter. A hit on a moving body is stored in its local frame.
signal crew_alert(body: Node3D, point: Vector3)
const RECOIL_RECOVERY := 2.0
var rope := BowHook.new()
var rival: Node3D
var cable := MeshInstance3D.new()
var moving: Node3D
var local_hold := Vector3.ZERO
var momentum := Vector3.ZERO
var recovering := false
var pending := false
var notice := ""
var remaining := 0.0
var each: Dictionary[RID,Node3D] = {}
var aim := Label.new()
@onready var course: Node = get_parent()
@onready var boat: Node3D = course.get_node("Sloop")
@onready var camera: Camera3D = boat.get_node("Helm")

func _ready() -> void:
	for piece: Node in course.get_children():
		if piece is MeshInstance3D and piece.mesh is CylinderMesh:
			piece.create_trimesh_collision()
	rival = preload("res://game/sloop/sloop.tscn").instantiate()
	rival.position = Vector3(-34,70,44)
	add_child(rival)
	rival.set_meta("hook_mass",1.5)
	rival.set_meta("hook_velocity",Vector3.RIGHT*2)
	register_ship(rival)
	var strand := CylinderMesh.new()
	strand.top_radius = 0.065
	strand.bottom_radius = 0.065
	strand.height = 1
	strand.radial_segments = 6
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("ffbf53")
	strand.material = mat
	cable.mesh = strand
	cable.hide()
	add_child(cable)
	aim.text = "+"
	aim.add_theme_font_size_override("font_size",36)
	aim.add_theme_constant_override("outline_size",6)
	aim.add_theme_color_override("font_outline_color",Color.BLACK)
	course.get_node("HUD").add_child(aim)
	rope.struck.connect(_hit)

func register_ship(body: Node3D) -> void:
	for collider: Node in body.find_children("*","CollisionObject3D",true,false):
		each[collider.get_rid()] = body

func _hit(hit: HookTarget) -> void:
	if moving:
		crew_alert.emit(moving,hit.hold)
		moving.set_meta("hooked",true)
		var bell := preload("res://game/hook/crew_bell.gd").new()
		moving.add_child(bell)
		bell.position = local_hold
		bell.play()
		notice = "Crew alerted"
	else:
		notice = "Rock held"
	remaining = 1.5

func prompt() -> String:
	if rope.target:
		return "Release line"
	return notice if remaining > 0 else "Fire hook"

func trigger() -> void:
	if rope.target:
		detach(false)
	else:
		pending = true

func detach(sever: bool) -> void:
	if is_instance_valid(moving):
		moving.set_meta("hooked",false)
	moving = null
	if sever:
		rope.cut()
	else:
		rope.release()
	pending = false
	cable.hide()
	remaining = 0
	recovering = true

func _fire(origin: Vector3) -> void:
	var excluded: Array[RID] = []
	for collider: Node in boat.find_children("*","CollisionObject3D",true,false):
		excluded.append(collider.get_rid())
	var reach := Tune.number("hook.reach")
	var ray := PhysicsRayQueryParameters3D.create(origin,origin-camera.global_basis.z*reach,0xffffffff,excluded)
	ray.collide_with_areas = true
	var result := get_world_3d().direct_space_state.intersect_ray(ray)
	notice = "Miss · fire again"
	remaining = 1.2
	if result.is_empty():
		return
	var anchor := HookTarget.new()
	anchor.hold = result.position
	moving = each.get(result.rid)
	if moving:
		local_hold = moving.to_local(anchor.hold)
		anchor.mass = moving.get_meta("hook_mass",1.0)
		anchor.velocity = moving.get_meta("hook_velocity",Vector3.ZERO)
	if not rope.fire(origin,anchor):
		moving = null

func tick(before: Vector3, dt: float) -> void:
	remaining -= dt
	aim.visible = course.get("held") == "Hook"
	aim.position = (get_viewport().get_visible_rect().size-aim.size)/2
	var ship: ShipState = course.get("ship")
	var origin := boat.to_global(Vector3(0,1,-9.6))
	if pending:
		pending = false
		_fire(origin)
	var drive := (ship.position-before)/dt
	if rope.target:
		if moving:
			rope.target.hold = moving.to_global(local_hold)
			rope.target.velocity = moving.get_meta("hook_velocity")
		momentum = rope.solve(origin,drive,dt)
		if moving:
			moving.set_meta("hook_velocity",rope.target.velocity)
		ship.position = before+momentum*dt
		if momentum.length_squared() > 0.001:
			ship.heading = atan2(momentum.x,momentum.z)
		ship.speed = momentum.length()
	elif recovering:
		ship.position = before+momentum*dt
		ship.speed = momentum.length()
		momentum = momentum.move_toward(drive,RECOIL_RECOVERY*dt)
		recovering = not momentum.is_equal_approx(drive)
	rival.position += Vector3(rival.get_meta("hook_velocity"))*dt
	if rope.target:
		var end := moving.to_global(local_hold) if moving else rope.target.hold
		var start := ship.position+Vector3(0,1,-9.6).rotated(Vector3.UP,PI+ship.heading)
		var axis := end-start
		cable.visible = axis.length() > 0.01
		if cable.visible:
			var rot := Basis(Quaternion(Vector3.UP,axis.normalized()))
			cable.global_transform = Transform3D(rot.scaled_local(Vector3(1,axis.length(),1)),(start+end)/2)

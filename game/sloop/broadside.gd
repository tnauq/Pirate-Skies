extends MeshInstance3D
## Ship-local bearing runs clockwise from the bow. Shot events use world space.
signal fired(origin: Vector3, velocity: Vector3)
const REST := -55.0
var side: int
var bearing: float
var pitch: float
var loaded := false
var muzzle := Marker3D.new()
var traverse: MeshInstance3D
var elevation: MeshInstance3D
var johnson: MeshInstance3D
var round_mesh: MeshInstance3D

func mount(stand: Marker3D, length_m: float) -> void:
	side = int(signf(position.x))
	muzzle.name = "Muzzle"
	muzzle.position = Vector3.FORWARD*(length_m+0.01)
	add_child(muzzle)
	stand.set_meta("barrel",stand.get_path_to(self))
	traverse = get_parent().get_node(stand.name+"Traverse")
	elevation = get_parent().get_node(stand.name+"Elevation")
	johnson = get_parent().get_node(stand.name+"Johnson")
	round_mesh = get_parent().get_node(stand.name+"Round")
	aim(90.0*side,REST)
	_set_loaded(false)

func aim(azimuth: float, elevation_deg: float) -> bool:
	if not Shot.can_aim(side,azimuth,elevation_deg):
		return false
	bearing = wrapf(azimuth,-180,180)
	pitch = elevation_deg
	basis = Basis(Vector3.UP,-deg_to_rad(bearing))*Basis(Vector3.RIGHT,deg_to_rad(pitch))
	traverse.rotation.x = side*deg_to_rad(bearing-90*side)
	elevation.basis = Basis(Vector3.UP,PI/2)*Basis(Vector3.RIGHT,side*deg_to_rad(REST-pitch))
	return true

func turn_traverse(degrees: float) -> bool:
	return aim(bearing+degrees,pitch)

func turn_elevation(degrees: float) -> bool:
	return aim(bearing,pitch+degrees)

func _set_loaded(value: bool) -> void:
	loaded = value
	round_mesh.visible = value
	johnson.rotation.z = side*(-0.22 if value else 0.39)

func load_ball(hands: Hands) -> bool:
	if loaded or not hands.use("cannon"):
		return false
	_set_loaded(true)
	return true

func fire() -> bool:
	if not loaded:
		return false
	_set_loaded(false)
	fired.emit(muzzle.global_position,-muzzle.global_basis.z.normalized()*Tune.number("cannon.speed"))
	return true

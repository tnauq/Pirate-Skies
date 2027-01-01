extends Node3D

@export var model: PackedScene
var wreck := false

func _ready() -> void:
	var camera: Camera3D = $Camera
	camera.look_at(Vector3(0,4,0))
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("31537c")
	for i: int in 3:
		var ship := model.instantiate() as Node3D
		ship.name = "Ship%d"%i
		add_child(ship)
		_batch(ship)
		var angle := (i-1)*0.26
		ship.position = camera.position+Vector3(cos(angle),0,sin(angle))*100
		ship.rotation.y = -angle
		var fx := SteamEffects.new()
		fx.name = "Steam"
		ship.add_child(fx)
	_refresh()

# Only the static demonstration model is combined. Leave the playable sloop untouched.
func _batch(ship: Node3D) -> void:
	var st := SurfaceTool.new()
	var paint: Material
	for part: Node in ship.get_children():
		if part is MeshInstance3D:
			paint = part.mesh.surface_get_material(0)
			st.append_from(part.mesh,0,part.transform)
			part.free()
	var body := MeshInstance3D.new()
	body.mesh = st.commit()
	body.material_override = paint
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ship.add_child(body)

func _unhandled_input(event: InputEvent) -> void:
	if (event is InputEventScreenTouch and event.pressed) or event.is_action_pressed("ui_accept"):
		wreck = not wreck
		_refresh()

func _refresh() -> void:
	for i: int in 3:
		var fx: SteamEffects = get_node("Ship%d/Steam"%i)
		var pressure := float(i)*Tune.number("hull.warning")/2
		var fallen := float(i)*Tune.number("ram.hot_after")/2
		fx.update_state([0,1,3][i],pressure,fallen, wreck and i==2)

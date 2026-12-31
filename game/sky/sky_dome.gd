class_name SkyDome
extends MeshInstance3D
## One per viewport. Height is explicit so the same sky works with a floating origin.
const TOP := 1000.0
const RADII := Vector3(255,350,200)
const BANKS := [Vector3(-295,435,-170), Vector3(335,560,-190), Vector3(-20,530,250)]
const DENSITY := 3.6
const VIEWS := [preload("lava.svg"), preload("jungle.svg"), preload("mist.svg"),
	preload("summit.svg"), preload("orbit.svg")]

var horizon := ShaderMaterial.new()
var fog := ShaderMaterial.new()

func _init() -> void:
	horizon.shader = preload("horizon.gdshader")
	for i: int in VIEWS.size():
		horizon.set_shader_parameter("view%d" % i,VIEWS[i])
	fog.shader = preload("clouds.gdshader")
	fog.set_shader_parameter("ceiling",TOP)
	fog.set_shader_parameter("radii",RADII)
	fog.set_shader_parameter("bank_a",BANKS[0])
	fog.set_shader_parameter("bank_b",BANKS[1])
	fog.set_shader_parameter("bank_c",BANKS[2])
	fog.set_shader_parameter("density",DENSITY)
	set_height(0.0)

func _ready() -> void:
	_screen(self,horizon)
	var clouds := MeshInstance3D.new()
	clouds.name = "Clouds"
	_screen(clouds,fog)
	add_child(clouds)

func _screen(node: MeshInstance3D, material: ShaderMaterial) -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(2,2)
	node.mesh = quad
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.ignore_occlusion_culling = true
	node.custom_aabb = AABB(Vector3.ONE * -100000, Vector3.ONE * 200000)

func set_height(meters: float) -> void:
	horizon.set_shader_parameter("phase",clampf(meters/TOP,0.0,1.0)*4.0)
	fog.set_shader_parameter("altitude",meters)

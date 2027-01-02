extends Node3D
## Aiming is through the touched pixel, with the nearest solid contact winning.
const Sailor := preload("res://game/fighters/sailor.gd")
const BOW := Vector3(-.64,1.22,-1.18)
const END := Vector3(-.64,1.22,-10)
const BOARDER := Vector3(.68,0,-1.54)
var arms := DeckArms.new()
var hook := BowHook.new()
var hull := ShipState.new()
var camera := Camera3D.new()
var sailor := Sailor.new()
var audio := WeaponSounds.new()
var rope: MeshInstance3D
var pistol := Node3D.new()
var blade := Node3D.new()
var flash: MeshInstance3D
var health := DeckArms.LIFE
var stagger := 0.0
var selected := false
var target := Vector2.INF
var hud := Label.new()
var result := "Tap the boarder or cut the gold line"
var areas: Dictionary[String,AABB] = {}

func _ready() -> void:
	add_child(camera)
	camera.position = Vector3(0,1.45,0)
	camera.rotation.x = -.19
	add_child(SkyDome.new())
	add_child(audio)
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-48,-25,0)
	var rival: Node3D = preload("res://game/sloop/sloop.tscn").instantiate()
	add_child(rival)
	rival.position = Vector3(0,2.65,-13)
	rival.rotation.y = PI/2
	areas["hull"] = AABB(Vector3(-7.5,-.25,-15.8),Vector3(15,2.9,5.6))
	for i: int in range(-5,6):
		Sailor.block(self,Vector3(i*.5,-.12,0),Vector3(.49,.24,5),"985935" if i%2 else "844528")
	Sailor.block(self,Vector3(BOW.x,.57,BOW.z),Vector3(.16,1.14,.16),"392e35")
	rope = Sailor.block(self,(BOW+END)/2,Vector3(.095,.095,BOW.distance_to(END)),"ffbf29")
	areas["rope"] = AABB(END-Vector3(.11,.11,0),Vector3(.22,.22,BOW.distance_to(END)))
	var anchor := HookTarget.new()
	anchor.hold = END
	anchor.mass = 1
	hook.fire(BOW,anchor)
	add_child(sailor)
	sailor.outfit("ad4332")
	sailor.position = BOARDER
	sailor.rotation.y = PI
	sailor.flash.hide()
	sailor.blade.hide()
	areas["crew"] = AABB(BOARDER-Vector3(.37,0,.22),Vector3(.74,1.86,.44))
	arms.crew_struck.connect(hurt)
	camera.add_child(pistol)
	camera.add_child(blade)
	Sailor.block(pistol,Vector3.ZERO,Vector3(.085,.09,.36),"392832")
	Sailor.block(pistol,Vector3(0,.04,-.06),Vector3(.072,.055,.3),"ae7945")
	flash = Sailor.block(pistol,Vector3(0,.04,-.24),Vector3.ONE*.1,"ffcc53")
	Sailor.block(blade,Vector3.ZERO,Vector3(.18,.055,.08),"edaa45")
	Sailor.block(blade,Vector3(0,.36,0),Vector3(.06,.72,.026),"cde7f2")
	# This drill uses a shadowless sun. Skip unused caster submissions.
	for part: MeshInstance3D in find_children("*","MeshInstance3D",true,false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bake_colors()
	var ui := CanvasLayer.new()
	add_child(ui)
	ui.add_child(hud)
	hud.position = Vector2(25,18)
	hud.add_theme_font_size_override("font_size",23)
	hud.add_theme_constant_override("outline_size",7)
	for i: int in 3:
		var button := Button.new()
		ui.add_child(button)
		button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		button.position = Vector2(24+i*188,-105)
		button.size = Vector2(174,84)
		button.text = ["Pistol","Cutlass","Retry"][i]
		button.add_theme_font_size_override("font_size",24)
		button.pressed.connect(select.bind(i))

func select(index: int) -> void:
	if index==2:
		get_tree().reload_current_scene()
	else:
		selected = index==1

func hurt(damage: int, duration: float) -> void:
	health -= damage
	stagger = duration
	if health<=0:
		sailor.hide()
		areas.erase("crew")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		target = event.position
	elif event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		target = event.position

func strike(pixel: Vector2) -> void:
	var start := camera.global_position
	var end := start+camera.project_ray_normal(pixel)*SailorBrain.RANGE
	var nearest := INF
	var surface := ""
	for key: String in areas:
		var contact: Variant = areas[key].intersects_segment(start,end)
		if contact!=null:
			var distance := start.distance_to(Vector3(contact))
			if distance<nearest:
				nearest = distance
				surface = key
	if selected:
		audio.cutlass()
	else:
		audio.pistol()
	result = arms.attack(selected,surface,nearest,hook,hull)
	if not hook.target:
		rope.hide()
		areas.erase("rope")

func _physics_process(dt: float) -> void:
	arms.tick(dt)
	if target!=Vector2.INF and arms.cooldown<=0:
		strike(target)
	target = Vector2.INF
	stagger = maxf(0,stagger-dt)
	sailor.rotation.x = -stagger*.45
	pistol.visible = not selected
	blade.visible = selected
	var kick := maxf(0,arms.cooldown-DeckArms.RELOAD+.2)
	flash.visible = kick>.14
	pistol.position = Vector3(.32,-.28+kick*.35,-.56)
	pistol.rotation = Vector3(kick,.32,0)
	blade.position = Vector3(.42,-.34,-.66)
	blade.rotation = Vector3(-.6,0,-.35+sin(PI*minf(1,arms.cooldown/DeckArms.RECOVERY))*1.65)
	hud.text = "%s  •  %s  •  Boarder %d/%d  •  Breaches %d\n%s"%[
		"Cutlass" if selected else "Pistol","Ready" if arms.cooldown<=0 else "Recovering",
		health,DeckArms.LIFE,hull.breaches,result]

# Keep individual animated pieces but share their material. The original
# albedo and proportional glow are stored in each box's vertex colors.
func bake_colors() -> void:
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.emission_enabled = true
	paint.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	paint.emission = Color.WHITE*.38
	for part: MeshInstance3D in find_children("*","MeshInstance3D",true,false):
		if not part.mesh is BoxMesh:
			continue
		var source := part.mesh.surface_get_material(0) as StandardMaterial3D
		if not source:
			continue
		var arrays := part.mesh.surface_get_arrays(0)
		var colors := PackedColorArray()
		colors.resize(arrays[Mesh.ARRAY_VERTEX].size())
		colors.fill(source.albedo_color)
		arrays[Mesh.ARRAY_COLOR] = colors
		var baked := ArrayMesh.new()
		baked.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		baked.surface_set_material(0,paint)
		part.mesh = baked

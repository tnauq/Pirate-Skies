extends "res://tools/testing/test_case.gd"

const NAMES := ["Wheel", "Height", "Sails", "Boiler", "Port", "Starboard", "Pump", "Hook"]
const PATH := "res://game/sloop/sloop.tscn"

func ship_model() -> Node3D:
	check(ResourceLoader.exists(PATH), "instantiable sloop")
	if not ResourceLoader.exists(PATH):
		return null
	var ship: Node3D = (load(PATH) as PackedScene).instantiate()
	add_child(ship)
	return ship

func test_walks_and_times() -> void:
	var ship := ship_model()
	if not ship:
		return
	var deck: CollisionShape3D = ship.get_node("Walk/Deck")
	var half := (deck.shape as BoxShape3D).size / 2
	var note := FileAccess.get_file_as_string("res://docs/done/P06.md")
	for label: String in NAMES:
		var stand: Marker3D = ship.get_node(label)
		var grip: Marker3D = stand.get_node("Hold")
		check(grip.position.y > 0.5 and grip.position.length() < 2.0, label + " reach")
		var row := "| " + label + " |"
		for other: String in NAMES:
			var end: Marker3D = ship.get_node(other)
			var d := stand.position.distance_to(end.position)
			if other != label:
				check(d >= 1.5, label + " spacing " + other)
			row += " %.2f |" % (d / 4.0)
			# A straight, level path with 35 cm clearance on either side.
			for i: int in range(ceili(d * 10) + 1):
				var foot := stand.position.move_toward(end.position, i * 0.1)
				var p := foot - deck.position
				check(absf(p.x)+0.35 < half.x and absf(p.z)+0.35 < half.z and is_equal_approx(p.y, half.y), "supported " + label)
				for box: CollisionShape3D in ship.get_node("Walk").get_children():
					if box == deck:
						continue
					var extent := (box.shape as BoxShape3D).size / 2
					var gap := (foot - box.position).abs() - extent
					check(gap.x >= 0.35 or gap.z >= 0.35, "clear of " + box.name)
		check(note.contains(row), row)

func test_distant_profile() -> void:
	var ship := ship_model()
	if not ship:
		return
	check(ship.get_node("Walk").collision_layer & ship.get_node("Hit").collision_layer == 0, "separate masks")
	# Broadside at 300 m, 720p, vertical FOV 60 degrees.
	for label: String in ["Hull", "Sail"]:
		var part: MeshInstance3D = ship.get_node(label)
		var pixels := part.get_aabb().size * 360.0 / (300.0 * tan(deg_to_rad(30.0)))
		check(pixels.z > 15 and pixels.y > 5, label + " visible profile")
		var paint := part.mesh.surface_get_material(0) as ShaderMaterial
		check(paint.get_shader_parameter("fog_end") > 400.0, "avoid fog washout")

extends "res://tools/testing/test_case.gd"

func test_minute_under_way() -> void:
	var level := preload("res://game/walker/play/on_deck.tscn").instantiate()
	add_child(level)
	var deck: Node3D = level.get_node("Sloop")
	var eye: Camera3D = deck.get_node("Helm")
	var start := deck.to_local(eye.global_position)
	level.get("helm").height = 1
	level.get("helm").wheel = 0.45
	level.get("helm").length = 1
	for tick: int in 3600:
		level.call("_physics_process",1.0/60)
	check(deck.position.y > 100 and absf(deck.rotation.z)>0.001, "climbing and banking")
	check(deck.to_local(eye.global_position).distance_to(start)<0.05,"less than 5 cm drift")

func test_controls() -> void:
	var helm := ShipInput.new()
	for key: String in ["Wheel","Height","Sails","Boiler"]:
		var control := DeckStation.new(key)
		check(not control.order(1,helm,1), "unattended "+key)
		check(control.take(1), "take "+key)
		check(control.order(1,helm,1), "operate "+key)
		if key != "Boiler":
			check(not helm.cut and not helm.restore, "no remote power")
		else:
			check(helm.cut, "cut")
			check(control.order(1,helm,0) and helm.restore and not helm.cut, "restore")
		control.release(1)
		check(not control.order(1,helm,-1), "released "+key)
	near(helm.wheel,1,0.001,"wheel stays")
	near(helm.height,1,0.001,"lever stays")
	near(helm.length,1,0.001,"sails hold")

func test_fall() -> void:
	var walker := DeckWalker.new()
	walker.feet = Vector3(2.99,0,1)
	walker.step(Vector2.RIGHT,Transform3D.IDENTITY,0.1)
	check(not walker.aboard,"off deck")
	walker.step(Vector2.ZERO,Transform3D.IDENTITY,0.2)
	check(walker.world.y < -0.1,"gravity")

func test_station_inputs() -> void:
	var level := preload("res://game/walker/play/on_deck.tscn").instantiate()
	add_child(level)
	var helm: ShipInput = level.get("helm")
	var walker: DeckWalker = level.get("walker")
	for key: String in ["Wheel","Height","Sails","Boiler"]:
		walker.feet = level.get_node("Sloop/"+key).position
		level.call("_labels")
		var touch := InputEventScreenTouch.new()
		touch.pressed = true
		touch.position = level.get_node("HUD/Action").get_global_rect().get_center()
		level.call("_input",touch)
		equal(level.get("held"),key,"take by touch")
		var pad: Rect2 = level.get_node("HUD/Wheel").get_global_rect()
		touch.position = pad.get_center()+Vector2.RIGHT*pad.size.x*0.4
		level.call("_input",touch)
		match key:
			"Wheel": near(helm.wheel,1,0.001,"touch wheel")
			"Height": near(helm.height,1,0.001,"touch height")
			"Sails": near(helm.length,1,0.001,"touch sails")
			"Boiler": check(helm.cut,"touch cut")
		var event := InputEventKey.new()
		event.pressed = true
		event.keycode = KEY_E
		level.call("_input",event)
		equal(level.get("held"),"","release by keyboard")

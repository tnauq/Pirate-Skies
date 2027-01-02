extends "res://tools/testing/test_case.gd"

func _start() -> Variant:
	var script := load("res://game/jobs_bell/mission.gd") as GDScript
	check(script != null,"mission loads")
	return script.new() if script else null

func _walk(m: Variant) -> void:
	for i: int in 900:
		m.step(1.0/60)
		if m.path.is_empty() or m.guard.alert:
			break

func test_hidden_theft_and_hands_at_wheel() -> void:
	var m: Variant = _start()
	if not m:
		return
	check(not m.take(),"cannot take from ship")
	m.cross_yard(false)
	_walk(m)
	check(m.take(),"take under bell")
	check(not m.wheel(),"station out of reach")
	m.go_back()
	_walk(m)
	check(not m.seen and m.enemy_hp > 0,"slip past living watch both ways")
	check(not m.wheel(),"full hands block helm")
	check(m.drop() and m.wheel(),"set down to work wheel")
	check(not m.take(),"hands busy steering")
	for i: int in 1500:
		m.step(1.0/60)
	check(m.docked and m.take(),"recover aboard after crossing")

func test_fight_and_single_payment() -> void:
	var m: Variant = _start()
	if not m:
		return
	check(not m.shoot(),"wall stops shot")
	m.cross_yard(true)
	_walk(m)
	check(m.seen and m.hp < m.MAX_HP,"patrol spots and attacks")
	for i: int in 120:
		m.shoot()
		m.step(1.0/60)
	check(m.enemy_hp == 0,"defeat watch")
	_walk(m)
	check(m.take(),"fight to steal")
	check(m.sell()==0,"no sale at castle")
	m.go_back()
	_walk(m)
	m.drop()
	m.wheel()
	for i: int in 1500:
		m.step(1.0/60)
	check(m.sell()==0,"buyer needs cargo in hand")
	m.take()
	var reward := int(Tune.number("jobs.mesosphere"))
	check(m.sell()==reward,"agreed gold")
	check(m.sell()==0 and m.gold==reward and not m.take(),"cannot sell or recover twice")

func test_capture_blocks_theft() -> void:
	var m: Variant = _start()
	m.cross_yard(true)
	for i: int in 900:
		m.step(1.0/60)
	check(m.hp == 0 and not m.take() and not m.shoot() and m.gold == 0,"watch stops an undefended theft")

func test_adjustable_arch_and_high_berth() -> void:
	var layout: Variant = (load("res://game/jobs_bell/layout.tscn") as PackedScene).instantiate()
	layout.opening.x += 8
	layout.hook_offset.y += 2
	add_child(layout)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var m: Variant = _start()
	var center: Vector3 = layout.arch_center
	var point: Vector3 = layout.hook_point.global_position
	check(point.distance_to(m.START)<Tune.number("hook.reach"),"hook in reach of departure")
	check(point.y<center.y+layout.opening.y/2 and point.x>center.x+18,"target moved with opening")
	var space: PhysicsDirectSpaceState3D = layout.get_world_3d().direct_space_state
	var approach := center+Vector3.BACK*35
	var through := PhysicsRayQueryParameters3D.create(approach,center+Vector3.FORWARD*35)
	check(space.intersect_ray(through).is_empty(),"clear centerline")
	var hook := PhysicsRayQueryParameters3D.create(approach,point)
	check(space.intersect_ray(hook).get("collider")==layout.hook_point,"visible hook collider")
	check(layout.get_node("Exchange").position.y>layout.get_node("Prison").position.y,"buyer above castle")

extends "res://tools/testing/test_case.gd"

func test_trim_and_rudders() -> void:
	for fraction: float in [1.0, 0.5]:
		var ship := ShipState.new()
		var helm := ShipInput.new()
		helm.length = fraction
		helm.height = 1
		ShipSim.step(ship, helm, Wind.at(Vector3.ZERO, 0), 1)
		near(ship.position.z, 12 * fraction, 0.001, "tailwind travel")
		near(ship.position.y, 2 * fraction, 0.001, "rise")
		helm.height = -1
		ShipSim.step(ship, helm, Vector3.BACK, 1)
		near(ship.position.y, -2 * fraction, 0.001, "dive")

func test_hold_and_tick_cost() -> void:
	var ship := ShipState.new()
	var helm := ShipInput.new()
	helm.height = 1
	ship.position.y = 94
	for i: int in 18000:
		ShipSim.step(ship, helm, Vector3.BACK, 1.0/60)
	near(ship.position.y, 94, 0.01, "five minutes stopped")
	helm.length = 1
	helm.wheel = 0.5
	var start := Time.get_ticks_usec()
	for i: int in 60000:
		ShipSim.step(ship, helm, Vector3.BACK, 1.0/60)
	var elapsed := Time.get_ticks_usec() - start
	print("1000 s flight in %d us" % elapsed)
	check(elapsed < 2000000, "simulation budget")
	near(helm.wheel, 0.5, 0.001, "wheel holds")
	helm.wheel = 0.01
	near(helm.wheel, 0, 0.001, "centre notch")

func test_shared_contracts() -> void:
	var station := Station.new()
	check(station.take(1) and not station.take(2), "exclusive use")
	check(station.use(1,0.7) and not station.use(2,0), "owner controls")
	station.release(1)
	check(station.take(2), "release")
	var report := HitReport.new()
	report.breaches = 2
	var ship := ShipState.new()
	report.apply(ship)
	equal(ship.breaches, 2, "impact")
	var target := HookTarget.new()
	target.velocity = Vector3.RIGHT
	near(target.at(2).x, 2, 0.001, "moving hold")
	near(Ground.below(Vector3.UP*100), 100, 0.01, "lava")
	check(Ground.ahead(Vector3.UP*100,Vector3.BACK,120) < 100, "spire ahead")

func test_first_flight() -> void:
	var scene := load("res://game/main/play/first_flight.tscn") as PackedScene
	var world := scene.instantiate()
	add_child(world)
	check(world.has_node("Sloop/Walk/Deck"), "deck")
	check(world.get_viewport().get_camera_3d() != null, "helm camera")
	var press := InputEventScreenTouch.new()
	press.index = 1
	press.pressed = true
	press.position = world.get_node("HUD/Sail").get_global_rect().get_center()
	world.call("_input", press)
	check(world.get("helm").length > 0, "touch lowers sail")
	var sail: Rect2 = world.get_node("HUD/Sail").get_global_rect()
	press.position.x = sail.position.x + sail.size.x*0.83
	world.call("_input",press)
	near(world.get("helm").length,1,0.001,"full sail label")
	press.position.x = sail.position.x + sail.size.x*0.17
	world.call("_input",press)
	near(world.get("helm").length,0,0.001,"furled label")

func test_orders_and_heading() -> void:
	var ship := ShipState.new()
	var helm := ShipInput.new()
	helm.wheel = 1
	helm.length = 1
	ShipSim.step(ship,helm,Vector3.BACK,1)
	check(ship.position.x < 0,"starboard from south is west")
	ship.cans = 2
	helm.length = 0
	helm.boost = true
	for tick: int in 60:
		ShipSim.step(ship,helm,Vector3.BACK,1.0/60)
	equal(ship.cans,1,"single fuel order")
	near(ship.position.y,7,0.001,"boiler lift while stopped")
	helm.cut = true
	ShipSim.step(ship,helm,Vector3.BACK,2)
	check(ship.fallen > 0,"power cut drops ship")
	helm.restore = true
	for tick: int in 300:
		ShipSim.step(ship,helm,Vector3.BACK,1.0/60)
	equal(ship.power,Boiler.Power.ON,"restarted")

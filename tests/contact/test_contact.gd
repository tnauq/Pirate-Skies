extends "res://tools/testing/test_case.gd"

func test_recover() -> void:
	for spire: bool in [false,true]:
		var ground := FlightGround.new()
		if spire:
			ground.add_peak(Vector3(0,60,110),28)
		var ship := ShipState.new()
		ship.position.y = 160
		var orders := ShipInput.new()
		orders.cut = true
		orders.length = 1
		var warned := false
		for tick: int in 1000:
			var warning := ground.fly(ship,orders,Vector3.BACK,1.0/60)
			if warning==1 and not warned:
				warned = true
				orders.restore = true
				if spire:
					check(ship.position.y>100,"whistle before peak")
			if warned and ship.power==Boiler.Power.ON:
				break
		check(warned and ship.power==Boiler.Power.ON,"restarts")
		check(ship.breaches==0 and ship.position.y>3,"miss survives")
		if spire:
			check(ship.position.y>63,"clears peak")

func test_slope_and_landing() -> void:
	var ground := FlightGround.new()
	ground.add_peak(Vector3(0,50,20),10)
	near(ground.clearance(Vector3(0,80,15)),55,.001,"sloping flank")
	near(ground.clearance(Vector3(0,80,0),Vector3.BACK,40),30,.001,"peak between samples")
	var ship := ShipState.new()
	ground.add_island(AABB(Vector3(30,10,0),Vector3(20,5,20)))
	ship.position = Vector3(40,17.89,10)
	ground.land(ship,Vector3(40,17.91,10),.02)
	near(ship.position.y,17.9,.001,"keel stops on island")
	check(ship.breaches==0 and ship.pressure==0,"one meter per second landing")
	ship.position = Vector3(60,13,10)
	ground.land(ship,Vector3(10,13,10),1)
	check(ship.position.x<30 and ship.breaches>0,"fast side impact stops at wall")

func test_opposing_hulls() -> void:
	for dt: float in [1.0/60,2.0]:
		var a := ShipState.new()
		var b := ShipState.new()
		a.position.z = -20
		b.position.z = 20
		b.heading = PI
		for tick: int in ceili(2/dt):
			var old_a := a.position
			var old_b := b.position
			a.position.z += 13*dt
			b.position.z -= 13*dt
			FlightGround.separate(a,old_a,b,old_b,dt)
		near(b.position.z-a.position.z,15,.001,"26 m/s closing speed")
		equal(a.breaches,1,"maintained contact isn't a new collision")

func test_alarm_ahead() -> void:
	var ship := ShipState.new()
	ship.position.y = 80
	var orders := ShipInput.new()
	orders.cut = true
	orders.length = 1
	var ground := FlightGround.new()
	ground.add_island(AABB(Vector3(-3,20,30),Vector3(6,30,10)))
	equal(ground.fly(ship,orders,Vector3.BACK,1.0/60),2,"urgent alarm before island")

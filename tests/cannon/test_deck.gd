extends "res://tools/testing/test_case.gd"

func test_round_trip() -> void:
	var deck := preload("res://game/cannon/play/gunnery.tscn").instantiate()
	add_child(deck)
	for side: int in [-1,1]:
		deck.walker.feet = Vector3(side*1.5,0,0)
		check(not deck.load_gun() and not deck.shoot(),"empty gun and hands")
		check(not deck.fetch_ball(),"barrel out of reach")
		deck.walker.feet = deck.store_at
		check(deck.fetch_ball() and not deck.fetch_ball(),"one in hand")
		check(not deck.load_gun(),"must carry to rail")
		deck.walker.feet = Vector3(side*1.5,0,0)
		check(deck.load_gun(),"carried to gun")
		deck.drift = Vector3(1,2,-8)
		deck.guns[side].aim(side*90,0)
		check(deck.shoot() and not deck.shoot(),"one discharge")
		near(deck.rounds.back().velocity,Vector3(side*65+1,2,-8),0.01,"inherits deck speed")
	equal(deck.stock.count,deck.stock.capacity-2,"two balls spent")

func test_downhill() -> void:
	var hull := Hull.new()
	for i: int in 10:
		var center := Vector3(50,-50,i-5)
		var ball := CannonFlight.new(Vector3.ZERO,Shot.aim(Vector3.ZERO,center),Vector3.ZERO)
		for tick: int in 180:
			var hit := ball.step(1.0/60,Transform3D(Basis.IDENTITY,center),hull)
			if hit:
				equal(hit.breaches,1,"breach report")
				break
	check(hull.breaches>=8,"at least eight downhill hits, got %d"%hull.breaches)

func test_crossing_and_limit() -> void:
	var hull := Hull.new()
	var far := Vector3(130,0,0)
	var shot := CannonFlight.new(Vector3.ZERO,Shot.aim(Vector3.ZERO,far),Vector3.ZERO)
	for tick: int in 150:
		shot.step(1.0/60,Transform3D(Basis.IDENTITY,far),hull)
	check(shot.spent and hull.breaches==0,"beyond range expires harmlessly")
	var through := CannonFlight.new(Vector3.ZERO,Vector3.RIGHT*65,Vector3.ZERO)
	var hit := through.step(.3,Transform3D(Basis.IDENTITY,Vector3.RIGHT*10),hull)
	check(hit!=null and hull.breaches==1,"sweep catches hull between samples")

extends "res://tools/testing/test_case.gd"


func test_a_new_ship_can_fight_patch_and_boost_at_least_three_times_each() -> void:
	var ship: Supplies = Supplies.new()
	var balls: int = ship.count("cannonball")
	var boards: int = ship.count("plank")
	var fuel: int = ship.count("fuel can")
	check(balls >= 3, "a new sloop starts with at least three balls")
	check(boards >= 3, "a new sloop starts with at least three planks")
	check(fuel >= 3, "a new sloop starts with at least three fuel cans")
	for n: int in 3:
		check(ship.fight(), "fight %d spends a ball" % (n + 1))
		equal(ship.count("cannonball"), balls - n - 1, "balls left after fight %d" % (n + 1))
		check(ship.patch(), "patch %d spends a plank" % (n + 1))
		equal(ship.count("plank"), boards - n - 1, "planks left after patch %d" % (n + 1))
		check(ship.boost(), "boost %d spends a can" % (n + 1))
		equal(ship.count("fuel can"), fuel - n - 1, "cans left after boost %d" % (n + 1))


func test_nothing_can_be_stocked_past_its_limit() -> void:
	for kind: String in ["cannonball", "plank", "fuel can"]:
		var ship: Supplies = Supplies.new()
		var limit: int = ship.cap(kind)
		check(limit > ship.count(kind), "%s cap is above the starting load" % kind)
		while ship.put(kind):
			pass
		equal(ship.count(kind), limit, "%s filled to the cap" % kind)
		equal(ship.put(kind), false, "a full %s barrel refuses another" % kind)
		equal(ship.count(kind), limit, "%s stays at the cap after a refused put" % kind)
		equal(ship.stock(kind, 50), 0, "a crate adds nothing to a full %s barrel" % kind)
		equal(ship.count(kind), limit, "%s still at the cap after a crate" % kind)
		ship.restock_at_outpost()
		equal(ship.count(kind), limit, "an outpost restock cannot push %s past the cap" % kind)
	var drained: Supplies = Supplies.new()
	while drained.fight():
		pass
	equal(drained.count("cannonball"), 0, "every ball was spent")
	drained.restock_at_outpost()
	check(drained.count("cannonball") > 0, "the outpost put balls back aboard")
	check(drained.count("cannonball") <= drained.cap("cannonball"), "restocked balls stay at or under the cap")
	var room: int = drained.cap("cannonball") - drained.count("cannonball")
	equal(drained.stock("cannonball", drained.cap("cannonball") + 20), room, "stock only fills the free space")
	equal(drained.count("cannonball"), drained.cap("cannonball"), "stock stops at the cap")

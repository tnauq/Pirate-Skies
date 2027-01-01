extends "res://tools/testing/test_case.gd"

const DT: float = 1.0 / 60.0


func after_each() -> void:
	Tune.restore()


func test_a_dropped_solo_ship_stays_ten_minutes_with_cargo_and_upgrades_and_can_be_attacked_and_rejoined() -> void:
	var ship: Leaving = Leaving.new(
		PackedStringArray(["chest", "spice"]),
		PackedStringArray(["long hook", "hot ram"])
	)
	ship.board("ada")
	ship.drop("ada")
	var limit: float = Tune.number("leaving.rejoin_minutes") * 60.0
	var almost: int = int(round(limit / DT)) - 1
	for i: int in almost:
		ship.step(DT)
	check(ship.present, "solo drop is still in the world one tick before ten minutes")
	check(ship.attackable(), "rivals can attack the dropped ship")
	check(ship.has_cargo("chest"), "cargo stays after the drop")
	check(ship.has_cargo("spice"), "every cargo piece stays")
	check(ship.has_upgrade("long hook"), "fitted upgrades stay after the drop")
	check(ship.has_upgrade("hot ram"), "every upgrade stays")
	check(ship.can_rejoin("ada"), "the dropped sailor can rejoin before ten minutes")
	check(ship.come_back("ada"), "the sailor gets back aboard")
	equal(ship.connected_count(), 1, "the sailor is connected again")
	check(ship.present, "rejoining keeps the ship")
	check(not ship.sunk, "a drop does not sink the ship")
	check(ship.has_upgrade("long hook"), "upgrades are still fitted after rejoin")


func test_a_dropped_solo_ship_cannot_be_rejoined_after_ten_minutes() -> void:
	var ship: Leaving = Leaving.new(
		PackedStringArray(["chest"]),
		PackedStringArray(["long hook"])
	)
	ship.board("ada")
	ship.drop("ada")
	var limit: float = Tune.number("leaving.rejoin_minutes") * 60.0
	var ticks_to_end: int = int(round(limit / DT))
	for i: int in ticks_to_end:
		ship.step(DT)
	check(not ship.present, "the ship is gone once ten minutes have passed")
	check(not ship.attackable(), "a vanished ship cannot be attacked")
	check(not ship.can_rejoin("ada"), "there is no rejoining after ten minutes")
	equal(ship.come_back("ada"), false, "come_back fails after the window")
	near(float(ticks_to_end) * DT, limit, DT, "the window is ten minutes, within a tick")


func test_when_the_last_one_aboard_quits_the_ship_sinks_loose_cargo_stays_and_there_is_no_rejoining() -> void:
	var ship: Leaving = Leaving.new(
		PackedStringArray(["chest", "spice"]),
		PackedStringArray(["long hook"])
	)
	ship.board("ada")
	ship.quit("ada")
	check(ship.sunk, "the ship sinks when the last sailor quits")
	check(ship.take_loose("chest"), "loose cargo stays to be looted")
	check(ship.take_loose("spice"), "every loose piece stays")
	equal(ship.take_loose("chest"), false, "taken cargo does not come back")
	check(not ship.has_upgrade("long hook"), "fitted upgrades are gone when it sinks")
	equal(ship.take_loose("long hook"), false, "an upgrade is not loose cargo")
	check(not ship.can_rejoin("ada"), "there is no rejoining after a quit")
	equal(ship.come_back("ada"), false, "come_back fails after the last quit")
	check(not ship.attackable(), "a sunk ship is no longer a ship to attack")


func test_if_one_of_two_quits_nothing_happens_to_the_ship() -> void:
	var ship: Leaving = Leaving.new(
		PackedStringArray(["chest"]),
		PackedStringArray(["long hook"])
	)
	ship.board("ada")
	ship.board("bev")
	ship.quit("ada")
	check(not ship.sunk, "the ship does not sink")
	check(ship.present, "the ship stays in the world")
	check(ship.attackable(), "the ship is still a ship")
	check(ship.has_cargo("chest"), "cargo is untouched")
	check(ship.has_upgrade("long hook"), "upgrades are untouched")
	equal(ship.connected_count(), 1, "the other sailor is still aboard")
	check(not ship.can_rejoin("ada"), "the one who quit cannot rejoin")
	equal(ship.come_back("ada"), false, "a quit is not a drop")
	ship.step(Tune.number("leaving.rejoin_minutes") * 60.0)
	check(ship.present, "ten minutes later the ship is still there")
	check(not ship.sunk, "it still has not sunk")
	check(ship.has_upgrade("long hook"), "upgrades remain with the remaining sailor")

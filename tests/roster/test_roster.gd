extends "res://tools/testing/test_case.gd"


func after_each() -> void:
	Tune.restore()


func test_there_are_never_more_than_ten_and_never_fewer_over_ten_thousand_random_joins_and_leaves() -> void:
	var roster: Roster = Roster.new()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 49
	var cap: int = int(Tune.number("world.ships"))
	equal(roster.places(), cap, "starts with every place filled")
	for n: int in 10000:
		if rng.randi() % 2 == 0:
			roster.join()
		else:
			roster.leave(rng.randi_range(0, cap - 1))
		roster.step(_some_seen(rng, cap), _some_fighting(rng, cap))
		equal(roster.places(), cap, "still ten after step %d" % n)
		equal(_holders(roster).size(), cap, "every place still has a holder after step %d" % n)


func test_merchants_and_escorts_count_toward_the_ten() -> void:
	var roster: Roster = Roster.new()
	var cap: int = int(Tune.number("world.ships"))
	var merchants: int = roster.count("merchant")
	var escorts: int = roster.count("escort")
	var others: int = roster.count("other")
	var players: int = roster.count("player")
	check(merchants > 0, "merchants sail when players have not filled the world")
	check(escorts > 0, "escorts sail with the merchants")
	equal(merchants + escorts + others + players, cap, "merchants and escorts sit in the ten places")
	equal(players, 0, "a fresh roster is computer-controlled")


func test_a_joining_player_replaces_a_computer_ship_only_when_out_of_sight_and_out_of_combat() -> void:
	var roster: Roster = Roster.new()
	var cap: int = int(Tune.number("world.ships"))
	var all: Array[int] = []
	for i: int in cap:
		all.append(i)
	roster.step(all, [])
	roster.join()
	equal(roster.count("player"), 0, "in sight, the computer ships stay")
	equal(roster.waiting(), 1, "the player waits while every ship is in sight")
	roster.step([], all)
	equal(roster.count("player"), 0, "in combat, the computer ships stay")
	equal(roster.waiting(), 1, "the player waits while every ship is fighting")
	var seen: Array[int] = [0, 1, 2]
	var fighting: Array[int] = [4, 5, 6, 7, 8, 9]
	roster.step(seen, fighting)
	equal(roster.count("player"), 1, "one player sits once a computer ship is free")
	equal(roster.waiting(), 0, "the waiter is seated")
	equal(roster.held_by(3), "player", "the free ship was the one out of sight and out of combat")
	equal(roster.places(), cap, "the seat came from a computer ship, not an eleventh place")


func test_with_ten_players_there_are_no_merchants() -> void:
	var roster: Roster = Roster.new()
	var cap: int = int(Tune.number("world.ships"))
	for i: int in cap:
		roster.join()
		roster.step([], [])
	equal(roster.count("player"), cap, "ten players hold the world")
	equal(roster.count("merchant"), 0, "no merchants when players fill every place")
	equal(roster.count("escort"), 0, "no escorts either")
	roster.join()
	roster.step([], [])
	equal(roster.places(), cap, "an eleventh player does not add a ship")
	equal(roster.waiting(), 1, "the extra player waits")
	equal(roster.count("merchant"), 0, "still no merchants")
	equal(roster.count("player"), cap, "still ten players")


func _holders(roster: Roster) -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray()
	for i: int in roster.places():
		var who: String = roster.held_by(i)
		check(
			who == "player" or who == "merchant" or who == "escort" or who == "other",
			"place %d is a known holder, got %s" % [i, who]
		)
		names.append(who)
	return names


func _some_seen(rng: RandomNumberGenerator, cap: int) -> Array[int]:
	var seen: Array[int] = []
	for i: int in cap:
		if rng.randi() % 4 == 0:
			seen.append(i)
	return seen


func _some_fighting(rng: RandomNumberGenerator, cap: int) -> Array[int]:
	var fighting: Array[int] = []
	for i: int in cap:
		if rng.randi() % 5 == 0:
			fighting.append(i)
	return fighting

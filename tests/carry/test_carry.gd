extends "res://tools/testing/test_case.gd"

const KINDS: PackedStringArray = ["cannonball", "fuel can", "plank", "treasure"]
const STATIONS: PackedStringArray = ["wheel", "height", "sails", "pump", "hook"]


func test_full_hands_cannot_take_or_work_a_station() -> void:
	for kind: String in KINDS:
		var hands: Hands = Hands.new()
		check(hands.take(kind), "empty hands take a %s" % kind)
		equal(hands.held, kind, "holding the %s" % kind)
		for other: String in KINDS:
			equal(hands.take(other), false, "full hands refuse another %s" % other)
			equal(hands.held, kind, "still holding the %s after a refused take" % kind)
		for station: String in STATIONS:
			equal(hands.use(station), false, "full hands cannot work the %s" % station)
			equal(hands.held, kind, "the %s stays after refusing the %s" % [kind, station])
		equal(hands.put_down(), kind, "put down returns the %s" % kind)
		equal(hands.held, "", "hands are empty after putting down")
		for station: String in STATIONS:
			check(hands.use(station), "empty hands can work the %s" % station)
			equal(hands.held, "", "working the %s leaves hands empty" % station)


func test_a_ball_loads_a_cannon_a_can_feeds_the_boiler_a_plank_patches_a_breach() -> void:
	var match: Dictionary = {
		"cannonball": "cannon",
		"fuel can": "boiler",
		"plank": "breach",
	}
	var targets: PackedStringArray = ["cannon", "boiler", "breach", "wheel", "height", "sails", "pump", "hook", "deck"]
	for kind: String in KINDS:
		for target: String in targets:
			var hands: Hands = Hands.new()
			check(hands.take(kind), "pick up a %s" % kind)
			var ok: bool = hands.use(target)
			var should: bool = match.has(kind) and str(match[kind]) == target
			equal(ok, should, "%s on %s" % [kind, target])
			if should:
				equal(hands.held, "", "%s is spent on the %s" % [kind, target])
			else:
				equal(hands.held, kind, "%s stays after refusing %s" % [kind, target])


func test_nothing_appears_or_vanishes_over_ten_thousand_random_moves() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 26
	var balls: Barrel = Barrel.new("cannonball", 8, 5)
	var cans: Barrel = Barrel.new("fuel can", 8, 3)
	var planks: Barrel = Barrel.new("plank", 8, 4)
	var barrels: Array[Barrel] = [balls, cans, planks]
	var deck: PackedStringArray = ["treasure", "cannonball", "plank", "fuel can", "treasure"]
	var hands: Hands = Hands.new()
	var start: Dictionary = _counts(hands, barrels, deck)
	for i: int in 10000:
		var move: int = rng.randi_range(0, 3)
		if move == 0:
			var barrel: Barrel = barrels[rng.randi_range(0, barrels.size() - 1)]
			if hands.held == "" and barrel.take_one():
				check(hands.take(barrel.kind), "a barrel only holds something hands can carry")
		elif move == 1:
			if hands.held != "":
				for barrel: Barrel in barrels:
					if barrel.kind == hands.held and barrel.put_one():
						hands.put_down()
						break
		elif move == 2:
			if hands.held != "":
				deck.append(hands.put_down())
		else:
			if hands.held == "" and not deck.is_empty():
				var at: int = rng.randi_range(0, deck.size() - 1)
				var thing: String = deck[at]
				if hands.take(thing):
					deck.remove_at(at)
	var end: Dictionary = _counts(hands, barrels, deck)
	for kind: String in KINDS:
		equal(int(end[kind]), int(start[kind]), "%s count after 10,000 moves" % kind)
	equal(int(end["_total"]), int(start["_total"]), "nothing extra after 10,000 moves")
	check(int(start["_total"]) >= 10, "the run started with a pile of items to shuffle")


func _counts(hands: Hands, barrels: Array[Barrel], deck: PackedStringArray) -> Dictionary:
	var tallies: Dictionary = {"cannonball": 0, "fuel can": 0, "plank": 0, "treasure": 0, "_total": 0}
	if hands.held != "":
		tallies[hands.held] = int(tallies[hands.held]) + 1
		tallies["_total"] = int(tallies["_total"]) + 1
	for barrel: Barrel in barrels:
		tallies[barrel.kind] = int(tallies[barrel.kind]) + barrel.count
		tallies["_total"] = int(tallies["_total"]) + barrel.count
	for thing: String in deck:
		tallies[thing] = int(tallies[thing]) + 1
		tallies["_total"] = int(tallies["_total"]) + 1
	return tallies

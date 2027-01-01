extends "res://tools/testing/test_case.gd"

const KINDS: PackedStringArray = [
	"sky whale",
	"merchant ship",
	"drifting wreck",
	"storm",
	"meteor shower",
]


func after_each() -> void:
	Tune.restore()


func test_on_a_route_the_gap_is_between_forty_five_and_ninety_seconds() -> void:
	var sky: Encounters = Encounters.new(7)
	var seen: int = 0
	var waited: float = 0.0
	while seen < 40:
		waited += 1.0
		var name: String = sky.step(1.0, true)
		if name == "":
			continue
		check(KINDS.has(name), "named one of the five things, got %s" % name)
		check(waited >= Tune.number("encounters.gap_min"), "gap %.1f is at least 45" % waited)
		check(waited <= Tune.number("encounters.gap_max"), "gap %.1f is at most 90" % waited)
		seen += 1
		waited = 0.0
	equal(seen, 40, "forty things turned up on the route")


func test_an_empty_stretch_brings_nothing() -> void:
	var sky: Encounters = Encounters.new(3)
	sky.empty = true
	var found: PackedStringArray = PackedStringArray()
	for i: int in 200:
		var name: String = sky.step(1.0, true)
		if name != "":
			found.append(name)
	equal(found.size(), 0, "nothing comes on a stretch marked empty")


func test_a_thousand_in_a_row_never_triples_and_each_kind_is_at_least_ten_percent() -> void:
	var names: PackedStringArray = _collect(Encounters.new(11), 1000)
	equal(names.size(), 1000, "a thousand things in a row")
	var counts: Dictionary[String, int] = {}
	for kind: String in KINDS:
		counts[kind] = 0
	for i: int in names.size():
		var name: String = names[i]
		check(KINDS.has(name), "every name is one of the five, got %s" % name)
		counts[name] = int(counts[name]) + 1
		if i >= 2:
			check(
				not (names[i] == names[i - 1] and names[i] == names[i - 2]),
				"the same thing does not come three times running at %d" % i
			)
	for kind: String in KINDS:
		check(int(counts[kind]) >= 100, "%s is at least 10 percent, got %d" % [kind, int(counts[kind])])


func test_full_player_ships_stop_merchants_and_raise_wrecks_and_whales() -> void:
	var open_names: PackedStringArray = _collect(Encounters.new(19), 1000)
	var full: Encounters = Encounters.new(19)
	full.player_ships = int(Tune.number("world.ships"))
	var full_names: PackedStringArray = _collect(full, 1000)
	equal(int(Tune.number("world.ships")), 10, "ten ships share a world")
	equal(open_names.count("merchant ship") > 0, true, "merchants still sail when slots are free")
	equal(full_names.count("merchant ship"), 0, "merchants stop when players take every slot")
	check(
		full_names.count("sky whale") > open_names.count("sky whale"),
		"more whales when the ten slots are full"
	)
	check(
		full_names.count("drifting wreck") > open_names.count("drifting wreck"),
		"more wrecks when the ten slots are full"
	)


func test_the_same_seed_gives_the_same_list() -> void:
	var first: PackedStringArray = _collect(Encounters.new(42), 80)
	var second: PackedStringArray = _collect(Encounters.new(42), 80)
	var other: PackedStringArray = _collect(Encounters.new(43), 80)
	equal(first, second, "the same seed gives the same list")
	check(first != other, "a different seed gives a different list")


func _collect(sky: Encounters, want: int) -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray()
	var steps: int = 0
	while names.size() < want and steps < want * 200:
		var name: String = sky.step(1.0, true)
		steps += 1
		if name != "":
			names.append(name)
	return names

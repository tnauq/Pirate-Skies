extends "res://tools/testing/test_case.gd"

const FILE: String = "res://game/names/names.json"

func test_file_has_the_right_counts() -> void:
	var data: Dictionary = _load()
	check(data.has("places") and data["places"] is Array, "places is an array")
	check(data.has("ships") and data["ships"] is Array, "ships is an array")
	check(data.has("captains") and data["captains"] is Array, "captains is an array")
	equal((data["places"] as Array).size(), 160, "160 places")
	equal((data["ships"] as Array).size(), 60, "60 ships")
	equal((data["captains"] as Array).size(), 60, "60 captains")


func test_no_name_is_used_twice_or_runs_past_22_letters() -> void:
	var data: Dictionary = _load()
	var seen: Dictionary = {}
	var all: Array = []
	all.append_array(data["places"])
	all.append_array(data["ships"])
	all.append_array(data["captains"])
	for item: Variant in all:
		var name: String = String(item.get("name", ""))
		check(name.length() > 0, "every item has a name")
		check(name.length() <= 22, "%s is 22 letters or less" % name)
		check(not seen.has(name), "name used twice: %s" % name)
		seen[name] = true


func test_none_comes_from_sea_of_thieves() -> void:
	var data: Dictionary = _load()
	var forbidden: PackedStringArray = PackedStringArray([
		"Ancient Spire Outpost", "Dagger Tooth Outpost", "Galleon's Grave Outpost",
		"Golden Sands Outpost", "Morrow's Peak Outpost", "Plunder Outpost",
		"Sanctuary Outpost", "The Crooked Masts", "Crook's Hollow", "Devil's Ridge",
		"Kraken's Fall", "Marauder's Arch", "Old Faithful Isle", "Plunder Valley",
		"Shark Bait Cove", "Shipwreck Bay", "Smuggler's Bay", "Snake Island",
		"The Sunken Grove", "Thieves' Haven", "Wanderers Refuge", "Cannon Cove",
		"Crescent Isle", "Discovery Ridge", "Lone Cove", "Mermaid's Hideaway",
		"Sailor's Bounty", "Salty Sands", "The Shores of Plenty", "Ancient Isles",
		"The Wilds", "Devil's Roar", "Sea of Thieves"
	])
	var all_names: PackedStringArray = PackedStringArray()
	for list_name: String in ["places", "ships", "captains"]:
		for item: Variant in data[list_name]:
			all_names.append(String(item.get("name", "")))
	for name: String in all_names:
		for bad: String in forbidden:
			check(name != bad and not name.to_lower().contains(bad.to_lower()), "name from Sea of Thieves: %s" % name)


func test_places_are_sorted_by_zone() -> void:
	var data: Dictionary = _load()
	var places: Array = data["places"]
	var zone_order: Dictionary = {"mesosphere": 0, "troposphere": 1, "surface": 2, "space": 3}
	var last_order: int = -1
	for item: Variant in places:
		var zone: String = String(item.get("zone", ""))
		check(zone_order.has(zone), "known zone: %s" % zone)
		var order: int = zone_order[zone]
		check(order >= last_order, "places sorted by zone, %s after previous" % zone)
		last_order = order




func test_zone_counts_match_the_gdd() -> void:
	var data: Dictionary = _load()
	var counts: Dictionary = {}
	for item: Variant in data["places"]:
		var zone: String = String(item.get("zone", ""))
		var kind: String = String(item.get("type", ""))
		var key: String = "%s/%s" % [zone, kind]
		counts[key] = int(counts.get(key, 0)) + 1
	equal(int(counts.get("mesosphere/outpost", 0)), 4, "mesosphere outposts")
	equal(int(counts.get("mesosphere/seapost", 0)), 4, "mesosphere seaposts")
	equal(int(counts.get("mesosphere/large", 0)), 14, "mesosphere large")
	equal(int(counts.get("mesosphere/small", 0)), 20, "mesosphere small")
	equal(int(counts.get("troposphere/outpost", 0)), 4, "troposphere outposts")
	equal(int(counts.get("troposphere/seapost", 0)), 4, "troposphere seaposts")
	equal(int(counts.get("troposphere/large", 0)), 14, "troposphere large")
	equal(int(counts.get("troposphere/small", 0)), 20, "troposphere small")
	equal(int(counts.get("surface/outpost", 0)), 4, "surface outposts")
	equal(int(counts.get("surface/seapost", 0)), 4, "surface seaposts")
	equal(int(counts.get("surface/large", 0)), 12, "surface large")
	equal(int(counts.get("surface/small", 0)), 20, "surface small")
	equal(int(counts.get("surface/landmark", 0)), 1, "surface landmark")
	equal(int(counts.get("space/outpost", 0)), 2, "space outposts")
	equal(int(counts.get("space/seapost", 0)), 4, "space seaposts")
	equal(int(counts.get("space/large", 0)), 10, "space large")
	equal(int(counts.get("space/small", 0)), 18, "space small")
	equal(int(counts.get("space/landmark", 0)), 1, "space landmark")

func _load() -> Dictionary:
	var text: String = FileAccess.get_file_as_string(FILE)
	check(text.length() > 0, "names.json is not empty")
	var parsed: Variant = JSON.parse_string(text)
	check(parsed is Dictionary, "names.json is an object")
	return parsed as Dictionary

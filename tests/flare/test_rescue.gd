extends "res://tools/testing/test_case.gd"


func test_a_flare_from_the_air_brings_you_back_aboard() -> void:
	var sailor: Rescue = Rescue.new()
	sailor.fell()
	equal(sailor.place, Rescue.Place.FALLING, "off the deck is falling")
	var shot: Dictionary = sailor.fire(Vector3(8.0, 40.0, -3.0), false)
	equal(shot["used"], true, "a flare in mid-air is spent")
	equal(shot["place"], Rescue.Place.ABOARD, "fire says you go aboard")
	equal(sailor.place, Rescue.Place.ABOARD, "and you are aboard")
	equal(shot["dropped"], false, "empty hands drop nothing")


func test_treasure_you_were_carrying_drops_where_you_fired() -> void:
	var sailor: Rescue = Rescue.new()
	sailor.fell()
	var where: Vector3 = Vector3(12.0, 22.0, -4.5)
	var shot: Dictionary = sailor.fire(where, true)
	equal(shot["used"], true, "the flare is spent")
	equal(shot["dropped"], true, "the chest leaves your hands")
	near(shot["at"], where, 0.001, "it lands where you fired")
	equal(sailor.place, Rescue.Place.ABOARD, "you still go aboard")
	var again: Dictionary = sailor.fire(Vector3(1.0, 2.0, 3.0), true)
	equal(again["used"], false, "already aboard, no second flare")
	equal(again["dropped"], false, "already aboard, no second drop")


func test_a_flare_after_the_ship_sank_goes_to_the_replacement() -> void:
	var sailor: Rescue = Rescue.new()
	var wreck: int = sailor.home
	sailor.fell()
	sailor.ship_sank()
	check(sailor.home != wreck, "sinking names a replacement ship")
	var shot: Dictionary = sailor.fire(Vector3(0.0, 10.0, 0.0), false)
	equal(shot["place"], Rescue.Place.ABOARD, "the flare still boards you")
	equal(shot["home"], sailor.home, "fire names the ship you board")
	check(int(shot["home"]) != wreck, "you do not board the wreck")


func test_lava_kills_you_and_you_come_back_aboard() -> void:
	var sailor: Rescue = Rescue.new()
	sailor.fell()
	equal(sailor.deaths, 0, "alive before the lava")
	sailor.touched_lava()
	equal(sailor.deaths, 1, "lava kills you")
	equal(sailor.place, Rescue.Place.ABOARD, "then you are back aboard")
	var holding: Rescue = Rescue.new()
	holding.fell()
	holding.touched_lava()
	equal(holding.deaths, 1, "lava still kills a sailor who was carrying")
	equal(holding.place, Rescue.Place.ABOARD, "and still puts them aboard")


func test_a_flare_fired_while_aboard_does_nothing_and_is_not_used() -> void:
	var sailor: Rescue = Rescue.new()
	var left: int = sailor.flares
	check(left > 0, "you start with a flare")
	var shot: Dictionary = sailor.fire(Vector3(4.0, 1.0, 0.0), true)
	equal(shot["used"], false, "aboard, the flare is not used")
	equal(shot["dropped"], false, "aboard, treasure stays in your hands")
	equal(shot["place"], Rescue.Place.ABOARD, "you stay aboard")
	equal(sailor.place, Rescue.Place.ABOARD, "place is unchanged")
	equal(sailor.flares, left, "the flare is still in the pouch")


func test_ashore_a_flare_returns_you_and_drops_the_chest() -> void:
	var sailor: Rescue = Rescue.new()
	sailor.fell()
	sailor.landed(false)
	equal(sailor.place, Rescue.Place.ASHORE, "landing off the ship is ashore")
	var where: Vector3 = Vector3(-20.0, 80.0, 6.0)
	var shot: Dictionary = sailor.fire(where, true)
	equal(shot["used"], true, "ashore uses a flare")
	equal(shot["dropped"], true, "the chest stays on the island")
	near(shot["at"], where, 0.001, "dropped where you fired")
	equal(sailor.place, Rescue.Place.ABOARD, "you go back aboard")


func test_landing_on_deck_boards_you_without_a_flare() -> void:
	var sailor: Rescue = Rescue.new()
	var left: int = sailor.flares
	sailor.fell()
	equal(sailor.place, Rescue.Place.FALLING, "jumped first")
	sailor.landed(true)
	equal(sailor.place, Rescue.Place.ABOARD, "the deck takes you aboard")
	equal(sailor.flares, left, "no flare was spent on the landing")


func test_sinking_under_you_leaves_you_falling_toward_the_new_ship() -> void:
	var sailor: Rescue = Rescue.new()
	var wreck: int = sailor.home
	sailor.ship_sank()
	equal(sailor.place, Rescue.Place.FALLING, "the deck is gone")
	check(sailor.home != wreck, "a replacement is already named")
	sailor.landed(true)
	equal(sailor.place, Rescue.Place.ABOARD, "you can still land on the new deck")
	check(sailor.home != wreck, "home is still the replacement")

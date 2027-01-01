extends "res://tools/testing/test_case.gd"


func after_each() -> void:
	Tune.restore()


func test_no_upgrade_is_fitted_at_the_start() -> void:
	var ship: Upgrades = Upgrades.new()
	equal(ship.fitted().size(), 0, "none fitted")
	for name: String in ship.names():
		check(not ship.is_fitted(name), "%s is not owned at the start" % name)
	near(ship.number("hook.reach"), Tune.number("hook.reach"), 0.0001, "hook reach is the stock number")
	near(ship.number("hull.pump_rate"), Tune.number("hull.pump_rate"), 0.0001, "pump rate is the stock number")
	near(ship.number("sails.headwind"), Tune.number("sails.headwind"), 0.0001, "sail headwind is the stock number")
	near(ship.number(Upgrades.FUEL_CANS), Upgrades.FUEL_CANS_BASE, 0.0001, "one fuel rack at the start")


func test_fitting_one_changes_its_number_for_that_ship_only() -> void:
	var a: Upgrades = Upgrades.new()
	var b: Upgrades = Upgrades.new()
	var stock_reach: float = Tune.number("hook.reach")
	var stock_pump: float = Tune.number("hull.pump_rate")
	check(a.fit(Upgrades.HOOK_SPOOL), "hook spool fits on A")
	check(a.is_fitted(Upgrades.HOOK_SPOOL), "A owns the spool")
	check(not b.is_fitted(Upgrades.HOOK_SPOOL), "B does not own A's spool")
	check(a.number("hook.reach") > stock_reach, "A's hook reach is longer than stock")
	near(b.number("hook.reach"), stock_reach, 0.0001, "B's hook reach stays stock")
	near(Tune.number("hook.reach"), stock_reach, 0.0001, "the shared tune number is untouched")
	check(a.fit(Upgrades.STRONGER_PUMP), "stronger pump fits on A")
	check(a.number("hull.pump_rate") > stock_pump, "A's pump is stronger")
	near(b.number("hull.pump_rate"), stock_pump, 0.0001, "B's pump stays stock")
	check(a.fit(Upgrades.FUEL_RACK), "second fuel rack fits on A")
	near(a.number(Upgrades.FUEL_CANS), Upgrades.FUEL_CANS_FITTED, 0.0001, "A has two racks")
	near(b.number(Upgrades.FUEL_CANS), Upgrades.FUEL_CANS_BASE, 0.0001, "B still has one rack")
	var stock_sail: float = Tune.number("sails.headwind")
	check(a.fit(Upgrades.TOUGHER_SAIL), "tougher sail fits on A")
	check(a.number("sails.headwind") > stock_sail, "A's sail holds more in a headwind")
	near(b.number("sails.headwind"), stock_sail, 0.0001, "B's sail stays stock")


func test_losing_one_puts_its_number_back() -> void:
	var ship: Upgrades = Upgrades.new()
	var stock_reach: float = Tune.number("hook.reach")
	var stock_pump: float = Tune.number("hull.pump_rate")
	var stock_sail: float = Tune.number("sails.headwind")
	check(ship.fit(Upgrades.HOOK_SPOOL), "spool on")
	check(ship.fit(Upgrades.STRONGER_PUMP), "pump on")
	check(ship.fit(Upgrades.FUEL_RACK), "rack on")
	check(ship.fit(Upgrades.TOUGHER_SAIL), "sail on")
	ship.lose(Upgrades.HOOK_SPOOL)
	check(not ship.is_fitted(Upgrades.HOOK_SPOOL), "spool is gone")
	near(ship.number("hook.reach"), stock_reach, 0.0001, "hook reach is stock again")
	check(ship.number("hull.pump_rate") > stock_pump, "the pump is still fitted")
	ship.lose(Upgrades.STRONGER_PUMP)
	near(ship.number("hull.pump_rate"), stock_pump, 0.0001, "pump rate is stock again")
	ship.lose(Upgrades.FUEL_RACK)
	near(ship.number(Upgrades.FUEL_CANS), Upgrades.FUEL_CANS_BASE, 0.0001, "fuel cans are stock again")
	ship.lose(Upgrades.TOUGHER_SAIL)
	near(ship.number("sails.headwind"), stock_sail, 0.0001, "sail headwind is stock again")
	equal(ship.fitted().size(), 0, "nothing left fitted")


func test_sinking_and_logging_off_lose_every_upgrade() -> void:
	var sunk: Upgrades = Upgrades.new()
	_fit_all(sunk)
	equal(sunk.fitted().size(), 4, "all four were on before the sink")
	sunk.sink()
	equal(sunk.fitted().size(), 0, "sinking strips the ship")
	near(sunk.number("hook.reach"), Tune.number("hook.reach"), 0.0001, "hook after sink")
	near(sunk.number("hull.pump_rate"), Tune.number("hull.pump_rate"), 0.0001, "pump after sink")
	near(sunk.number("sails.headwind"), Tune.number("sails.headwind"), 0.0001, "sail after sink")
	near(sunk.number(Upgrades.FUEL_CANS), Upgrades.FUEL_CANS_BASE, 0.0001, "fuel after sink")
	var left: Upgrades = Upgrades.new()
	_fit_all(left)
	left.log_off()
	equal(left.fitted().size(), 0, "logging off strips the ship")
	near(left.number("hook.reach"), Tune.number("hook.reach"), 0.0001, "hook after log off")
	near(left.number("hull.pump_rate"), Tune.number("hull.pump_rate"), 0.0001, "pump after log off")
	near(left.number("sails.headwind"), Tune.number("sails.headwind"), 0.0001, "sail after log off")
	near(left.number(Upgrades.FUEL_CANS), Upgrades.FUEL_CANS_BASE, 0.0001, "fuel after log off")


func test_each_upgrade_names_a_tune_number() -> void:
	var ship: Upgrades = Upgrades.new()
	equal(ship.tune_name(Upgrades.HOOK_SPOOL), "hook.reach", "spool")
	equal(ship.tune_name(Upgrades.STRONGER_PUMP), "hull.pump_rate", "pump")
	equal(ship.tune_name(Upgrades.TOUGHER_SAIL), "sails.headwind", "sail")
	equal(ship.tune_name(Upgrades.FUEL_RACK), Upgrades.FUEL_CANS, "rack")
	check(ship.names().has(Upgrades.HOOK_SPOOL), "catalog has a hook spool")
	check(ship.names().has(Upgrades.FUEL_RACK), "catalog has a second fuel rack")
	check(ship.names().has(Upgrades.STRONGER_PUMP), "catalog has a stronger pump")
	check(ship.names().has(Upgrades.TOUGHER_SAIL), "catalog has a tougher sail")


func _fit_all(ship: Upgrades) -> void:
	check(ship.fit(Upgrades.HOOK_SPOOL), "fit spool")
	check(ship.fit(Upgrades.FUEL_RACK), "fit rack")
	check(ship.fit(Upgrades.STRONGER_PUMP), "fit pump")
	check(ship.fit(Upgrades.TOUGHER_SAIL), "fit sail")

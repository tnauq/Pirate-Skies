extends "res://tools/testing/test_case.gd"


func after_each() -> void:
	Tune.restore()


func test_the_bell_pays_one_hundred_the_idol_two_twenty_the_crucible_four_fifty() -> void:
	var board: JobBoard = JobBoard.new()
	var bell: Dictionary = board.deliver(_job(board, "mesosphere", "clapper"), "cloud city")
	equal(int(bell["gold"]), int(Tune.number("jobs.mesosphere")), "bell gold matches jobs.mesosphere")
	equal(int(Tune.number("jobs.mesosphere")), 100, "the GDD starting pay for the bell")
	equal((bell["items"] as PackedStringArray).size(), 0, "the bell is gold, not a prize")
	var idol: Dictionary = board.deliver(_job(board, "troposphere", "idol"), "cloud city")
	equal(int(idol["gold"]), int(Tune.number("jobs.troposphere")), "idol gold matches jobs.troposphere")
	equal(int(Tune.number("jobs.troposphere")), 220, "the GDD starting pay for the idol")
	var pot: Dictionary = board.deliver(_job(board, "surface", "crucible"), "cloud city")
	equal(int(pot["gold"]), int(Tune.number("jobs.surface")), "crucible gold matches jobs.surface")
	equal(int(Tune.number("jobs.surface")), 450, "the GDD starting pay for the crucible")


func test_the_lens_gives_a_trophy_and_a_chart_instead_of_gold() -> void:
	var board: JobBoard = JobBoard.new()
	var sale: Dictionary = board.deliver(_job(board, "space", "lens"), "cloud city")
	equal(int(sale["gold"]), 0, "the lens pays no gold")
	var items: PackedStringArray = sale["items"]
	check(items.has("trophy"), "the lens hands over a trophy")
	check(items.has("chart"), "and a chart")
	equal(items.size(), 2, "those two things, nothing else")


func test_the_crucible_pays_gold_in_a_city_or_a_kit_at_a_foundry_never_both() -> void:
	var city_board: JobBoard = JobBoard.new()
	var city: Dictionary = city_board.deliver(_job(city_board, "surface", "crucible"), "cloud city")
	equal(int(city["gold"]), int(Tune.number("jobs.surface")), "a cloud city pays the surface gold")
	equal((city["items"] as PackedStringArray).size(), 0, "a cloud city does not hand over a kit")
	var foundry_board: JobBoard = JobBoard.new()
	var foundry: Dictionary = foundry_board.deliver(_job(foundry_board, "surface", "crucible"), "surface foundry")
	equal(int(foundry["gold"]), 0, "a foundry pays no gold")
	var kit: PackedStringArray = foundry["items"]
	equal(kit.size(), 1, "one thing from the foundry")
	equal(kit[0], "space kit", "that thing is a space kit")


func test_whoever_delivers_is_paid_once_not_the_crew_that_took_the_job() -> void:
	var board: JobBoard = JobBoard.new()
	var job: Job = _job(board, "mesosphere", "clapper")
	board.take(job, "red")
	board.take(job, "blue")
	var first: Dictionary = board.deliver(job, "cloud city")
	equal(first["paid"], true, "the first sale goes through")
	equal(str(first["who"]), "blue", "blue brought it in and is paid")
	check(str(first["who"]) != "red", "red took it and is not paid")
	equal(int(first["gold"]), int(Tune.number("jobs.mesosphere")), "blue gets the bell's gold")
	var second: Dictionary = board.deliver(job, "cloud city")
	equal(second["paid"], false, "a second sale is refused")
	equal(int(second["gold"]), 0, "no second bag of gold")
	equal((second["items"] as PackedStringArray).size(), 0, "no second prize either")


func test_the_same_seed_always_offers_the_same_jobs() -> void:
	var first: PackedStringArray = _titles(7, 42)
	var second: PackedStringArray = _titles(7, 42)
	var other: PackedStringArray = _titles(7, 43)
	equal(first, second, "seed 42 twice is the same list")
	check(first != other, "a different seed is a different list")


func test_each_zone_has_the_gdd_job_and_five_more_at_the_same_pay() -> void:
	var board: JobBoard = JobBoard.new()
	_zone_is_full(board, "mesosphere", "clapper", int(Tune.number("jobs.mesosphere")))
	_zone_is_full(board, "troposphere", "idol", int(Tune.number("jobs.troposphere")))
	_zone_is_full(board, "surface", "crucible", int(Tune.number("jobs.surface")))
	var space: Array[Job] = board.jobs_in("space")
	check(space.size() >= 6, "space has the lens and five more, got %d" % space.size())
	check(_has(space, "lens"), "space still has the observatory lens")
	for job: Job in space:
		equal(job.pay, 0, "%s is a prize job, not gold" % job.title)
		equal(job.zone, "space", "%s is a space job" % job.title)


func _zone_is_full(board: JobBoard, zone: String, needle: String, pay: int) -> void:
	var jobs: Array[Job] = board.jobs_in(zone)
	check(jobs.size() >= 6, "%s has the GDD job and five more, got %d" % [zone, jobs.size()])
	check(_has(jobs, needle), "%s still has its GDD job (%s)" % [zone, needle])
	for job: Job in jobs:
		equal(job.pay, pay, "%s pays the %s rate" % [job.title, zone])
		equal(job.zone, zone, "%s belongs to %s" % [job.title, zone])
		check(job.title != "", "%s has a title" % zone)
		check(job.cargo != "", "%s names what to bring" % job.title)
		check(job.trades.size() > 0, "%s names what it trades for" % job.title)


func _job(board: JobBoard, zone: String, needle: String) -> Job:
	for job: Job in board.jobs_in(zone):
		if job.title.to_lower().contains(needle) or job.cargo.to_lower().contains(needle):
			return job
	check(false, "no %s job in %s" % [needle, zone])
	return Job.new()


func _has(jobs: Array[Job], needle: String) -> bool:
	for job: Job in jobs:
		if job.title.to_lower().contains(needle) or job.cargo.to_lower().contains(needle):
			return true
	return false


func _titles(count: int, seed: int) -> PackedStringArray:
	var board: JobBoard = JobBoard.new()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed
	var zones: PackedStringArray = PackedStringArray(["mesosphere", "troposphere", "surface", "space"])
	var titles: PackedStringArray = PackedStringArray()
	for i: int in count:
		var job: Job = board.offer(zones[i % zones.size()], rng)
		titles.append("%s/%s" % [job.zone, job.title])
	return titles

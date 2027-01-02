extends "res://tools/testing/test_case.gd"


func after_each() -> void:
	Tune.restore()


func test_each_needle_is_within_one_degree_at_empty_half_and_full() -> void:
	var height: Dial = Dial.new(Dial.Kind.HEIGHT)
	height.set_amount(0.0)
	near(height.needle, Dial.EMPTY_DEG, 1.0, "height empty")
	height.set_amount(Dial.HEIGHT_TOP * 0.5)
	near(height.needle, Dial.HALF_DEG, 1.0, "height half")
	equal(height.zone(), "troposphere", "half height is the troposphere")
	height.set_amount(Dial.HEIGHT_TOP)
	near(height.needle, Dial.FULL_DEG, 1.0, "height full")
	equal(height.zone(), "space", "the top is space")
	height.set_amount(80.0)
	equal(height.zone(), "surface", "low is the surface")
	var speed: Dial = Dial.new(Dial.Kind.SPEED)
	speed.set_amount(0.0)
	near(speed.needle, Dial.EMPTY_DEG, 1.0, "speed empty")
	speed.set_amount(Tune.number("ship.cruise"))
	near(speed.needle, Dial.HALF_DEG, 1.0, "speed half is cruise")
	speed.set_amount(Tune.number("ship.cruise") * 2.0)
	near(speed.needle, Dial.FULL_DEG, 1.0, "speed full")
	var fuel: Dial = Dial.new(Dial.Kind.FUEL)
	fuel.set_amount(0.0)
	near(fuel.needle, Dial.EMPTY_DEG, 1.0, "fuel empty")
	fuel.set_amount(0.5)
	near(fuel.needle, Dial.HALF_DEG, 1.0, "fuel half")
	fuel.set_amount(1.0)
	near(fuel.needle, Dial.FULL_DEG, 1.0, "fuel full")
	var pressure: Dial = Dial.new(Dial.Kind.PRESSURE)
	pressure.set_amount(0.0)
	near(pressure.needle, Dial.EMPTY_DEG, 1.0, "pressure empty")
	pressure.set_amount(Tune.number("hull.sunk") * 0.5)
	near(pressure.needle, Dial.HALF_DEG, 1.0, "pressure half")
	pressure.set_amount(Tune.number("hull.sunk"))
	near(pressure.needle, Dial.FULL_DEG, 1.0, "pressure full")
	near(pressure.warning_needle(), pressure.sweep(0.75), 1.0, "the warning mark sits at 75")


func test_the_compass_turns_the_short_way_past_north() -> void:
	var compass: Dial = Dial.new(Dial.Kind.COMPASS)
	compass.amount = 350.0
	compass.needle = 350.0
	var delta: float = compass.turn_toward(10.0)
	near(delta, 20.0, 0.01, "350 to 10 is twenty degrees east")
	check(delta > 0.0, "the short way past north is east, not the long way west")
	near(compass.amount, 10.0, 0.01, "heading is 10")
	near(compass.needle, 10.0, 1.0, "the needle followed the short way")
	check(absf(Dial.short_way(350.0, 10.0)) < 180.0, "the short step is under a half turn")
	near(Dial.short_way(10.0, 350.0), -20.0, 0.01, "the other way is twenty west")
	var wind: Dial = Dial.new(Dial.Kind.WIND)
	wind.amount = 5.0
	wind.needle = 5.0
	var back: float = wind.turn_toward(350.0)
	near(back, -15.0, 0.01, "wind also crosses north the short way")


func test_all_six_can_be_read_in_a_picture_300_pixels_wide_each() -> void:
	var kinds: Array[Dial.Kind] = [
		Dial.Kind.HEIGHT, Dial.Kind.SPEED, Dial.Kind.COMPASS,
		Dial.Kind.WIND, Dial.Kind.FUEL, Dial.Kind.PRESSURE,
	]
	for kind: Dial.Kind in kinds:
		var face: Dial = Dial.new(kind)
		if kind == Dial.Kind.HEIGHT:
			face.set_amount(500.0)
		elif kind == Dial.Kind.SPEED:
			face.set_amount(Tune.number("ship.cruise"))
		elif kind == Dial.Kind.FUEL:
			face.set_amount(0.5)
		elif kind == Dial.Kind.PRESSURE:
			face.set_amount(75.0)
		else:
			face.amount = 45.0
			face.needle = 45.0
		var photo: Image = face.picture(300)
		equal(photo.get_width(), 300, "%s is 300 wide" % face.title())
		equal(photo.get_height(), 300, "%s is 300 tall" % face.title())
		var light: int = 0
		var dark: int = 0
		var ink: int = 0
		for y: int in range(0, 300, 2):
			for x: int in range(0, 300, 2):
				var pixel: Color = photo.get_pixel(x, y)
				if pixel.get_luminance() > 0.55:
					light += 1
				elif pixel.get_luminance() < 0.2:
					dark += 1
				if pixel.r > 0.7 and pixel.g > 0.6 and pixel.b < 0.8:
					ink += 1
		check(dark > 200, "%s face is a dark cabin dial, dark %d" % [face.title(), dark])
		check(light > 40, "%s needle and ring can be read, light %d" % [face.title(), light])
		check(ink > 30, "%s brass marks show, ink %d" % [face.title(), ink])
	var scene: Control = (load("res://game/dials/play/dials.tscn") as PackedScene).instantiate()
	add_child(scene)
	await ticks(2)
	equal((scene.get("faces") as Array).size(), 6, "the play scene moves all six")

extends "res://tools/testing/test_case.gd"

func test_hull_and_crew() -> void:
	var arms := DeckArms.new()
	var ship := ShipState.new()
	for blade: bool in [true,false]:
		for i: int in 100:
			arms.tick(2.0)
			equal(arms.attack(blade,"hull",1.0,null,ship),"Hull","hit hull")
		arms.tick(2.0)
		equal(arms.attack(blade,"crew",1.0,null,ship),"Crew hit","interrupt crew")
	equal(ship.breaches,0,"no breach")
	equal(ship.pressure,0.0,"no damage")

func test_free_both() -> void:
	var hook := BowHook.new()
	var target := HookTarget.new()
	target.mass = 1
	target.hold = Vector3.RIGHT*8
	check(hook.fire(Vector3.ZERO,target),"tether")
	var arms := DeckArms.new()
	arms.attack(false,"rope",1,hook,null)
	check(hook.target==target,"shot leaves rope")
	arms.tick(2)
	arms.attack(true,"rope",5,hook,null)
	check(hook.target==target,"out of reach")
	arms.tick(2)
	arms.attack(true,"rope",1,hook,null)
	check(hook.target==null,"one swing cuts")
	equal(hook.solve(Vector3.ZERO,Vector3.LEFT,0.1),Vector3.LEFT,"bow free")
	equal(target.velocity,Vector3.ZERO,"target free")

func test_touch_and_mouse() -> void:
	var arena := preload("res://game/weapons/play/repel.tscn").instantiate()
	add_child(arena)
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	mouse.position = arena.camera.unproject_position(arena.sailor.position+Vector3.UP)
	arena._unhandled_input(mouse)
	arena._physics_process(.016)
	equal(arena.health,DeckArms.LIFE-1,"mouse shot damages boarder")
	check(arena.stagger>0,"interrupts boarder")
	arena.select(1)
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = arena.camera.unproject_position(arena.BOW)
	arena._unhandled_input(touch)
	arena._physics_process(2.0)
	check(not arena.rope.visible and arena.hook.target==null,"touch swing severs hook")

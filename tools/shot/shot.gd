extends Node
## Opens a scene, waits, saves a picture and quits. Use it through tools/shot.sh.


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var scene: PackedScene = load(args[0]) as PackedScene
	if scene == null:
		_stop("Couldn't open %s." % args[0])
		return
	var shown: Node = scene.instantiate()
	# The scene has to be the current one, as in the game. The tree is busy during _ready.
	_take.call_deferred(shown, args[1], args[2].to_float(), args[3])


func _take(shown: Node, png: String, seconds: float, action: String) -> void:
	get_tree().root.add_child(shown)
	get_tree().current_scene = shown
	var wait_ticks: int = maxi(roundi(seconds * Engine.physics_ticks_per_second), 2)
	if action:
		# Let the scene settle, then press the button and leave it held.
		await get_tree().physics_frame
		var press: InputEventAction = InputEventAction.new()
		press.action = action
		press.pressed = true
		Input.parse_input_event(press)
	for i: int in wait_ticks:
		await get_tree().physics_frame
	await RenderingServer.frame_post_draw
	var error: Error = get_viewport().get_texture().get_image().save_png(png)
	if error != OK:
		_stop("Couldn't save %s: %s" % [png, error_string(error)])
		return
	get_tree().quit()


func _stop(why: String) -> void:
	push_error(why)
	get_tree().quit(1)

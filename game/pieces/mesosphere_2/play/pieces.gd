extends Node3D

func _ready() -> void:
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.rotation_degrees.x = -20
	camera.position = Vector3(0, 3, 8)
	camera.size = 8
	add_child(camera)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-45, 30, 0)
	add_child(light)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var house := MesoPieces.house(rng)
	house.position = Vector3(-3, 0, 0)
	add_child(house)
	rng.seed = 43
	var stall := MesoPieces.stall(rng)
	stall.position = Vector3(0, 0, 0)
	add_child(stall)
	rng.seed = 44
	var lamp := MesoPieces.lamp(rng)
	lamp.position = Vector3(3, 0, 0)
	add_child(lamp)

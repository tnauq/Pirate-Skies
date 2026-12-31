extends Node
## The base for every test file. Start one with:
##
##     extends "res://tools/testing/test_case.gd"
##
##     func test_a_can_adds_four_seconds() -> void:
##         equal(tank.seconds, 4.0, "seconds in the tank")
##
## Save it as `tests/<system>/test_<something>.gd`. Each function that starts with `test_` is one test,
## and runs in its own fresh copy of the file, inside the scene tree. Tests may `await`.
## A test fails if a check fails, if it checks nothing, or if Godot reports any error meanwhile.

## A test that takes longer than this, in game time, fails. Raise it in `before_each` for a long one.
var max_seconds: float = 30.0

var problems: PackedStringArray = []
var checks_made: int = 0
var errors_expected: PackedStringArray = []


## Runs before each test. It may `await`.
func before_each() -> void:
	pass


## Runs after each test, even a failed one. Child nodes are freed for you.
func after_each() -> void:
	pass


func check(ok: bool, what: String) -> void:
	checks_made += 1
	if not ok:
		problems.append(what)


func equal(got: Variant, want: Variant, what: String) -> void:
	check(typeof(got) == typeof(want) and got == want, "%s: got %s, wanted %s" % [what, got, want])


## Passes if two floats, or two vectors, are no further apart than `within`.
func near(got: Variant, want: Variant, within: float, what: String) -> void:
	var gap: float = INF
	if got is Vector3 and want is Vector3:
		gap = (got as Vector3).distance_to(want as Vector3)
	elif got is Vector2 and want is Vector2:
		gap = (got as Vector2).distance_to(want as Vector2)
	elif (got is float or got is int) and (want is float or want is int):
		gap = absf(float(got) - float(want))
	check(gap <= within, "%s: got %s, wanted %s within %s" % [what, got, want, within])


## Says that Godot should report an error containing this text during the test.
func expect_error(part: String) -> void:
	errors_expected.append(part)


## Waits for a number of physics ticks. There are 60 in a second.
func ticks(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame

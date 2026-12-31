extends Node
## Runs every test in tests/ and quits, with exit code 0 only if all of them passed.
## Use tools/check.sh, which also catches what this can't see.
## After `--`, a word runs only the tests whose name contains it.
## With `--share=<folder>`, several copies split the tests: each claims one by making a folder in there.

const TestCase: GDScript = preload("res://tools/testing/test_case.gd")
const ErrorCatcher: GDScript = preload("res://tools/testing/error_catcher.gd")

var _errors: ErrorCatcher = ErrorCatcher.new()
var _ran: int = 0
var _failed: int = 0
var _share: String = ""


func _ready() -> void:
	OS.add_logger(_errors)
	# So that a test can open and leave scenes without closing this one.
	get_tree().current_scene = null
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var filter: String = ""
	for arg: String in args:
		if arg.begins_with("--share="):
			_share = arg.trim_prefix("--share=")
		else:
			filter = arg
	if filter.is_empty() and _claim("everything loads"):
		_load_everything()
	for path: String in _files("res://tests", ".gd"):
		if path.get_file().begins_with("test_"):
			await _run_file(path, filter)
	OS.remove_logger(_errors)
	if _ran == 0:
		print("No tests ran.")
	elif _failed > 0:
		print("%d of %d tests failed." % [_failed, _ran])
	else:
		print("All %d tests passed." % _ran)
	get_tree().quit(0 if _ran > 0 and _failed == 0 else 1)


## Loads every script, scene and resource, so a mistake in a file no test uses still shows up.
func _load_everything() -> void:
	var problems: PackedStringArray = []
	for folder: String in ["res://game", "res://tests", "res://tools"]:
		for path: String in _files(folder, ".gd") + _files(folder, ".tres") + _files(folder, ".tscn"):
			var loaded: Resource = load(path)
			if loaded is PackedScene:
				var root: Node = (loaded as PackedScene).instantiate()
				if root:
					root.free()
			var errors: PackedStringArray = _errors.take()
			if loaded == null and errors.is_empty():
				errors.append("It didn't load.")
			for error: String in errors:
				problems.append("%s: %s" % [path.trim_prefix("res://"), error])
	_report("every script, resource and scene loads", problems)


## True for the one copy that gets to run this. Only one of them can make the folder.
func _claim(what: String) -> bool:
	return _share.is_empty() or DirAccess.make_dir_absolute(_share.path_join(what.md5_text())) == OK


func _run_file(path: String, filter: String) -> void:
	var script: GDScript = load(path) as GDScript
	var short: String = path.trim_prefix("res://tests/").trim_suffix(".gd")
	if script == null or not script.can_instantiate():
		_errors.take()
		if not _claim(short):
			return
		_report(short, ["The test file has a mistake in it, so none of its tests ran."])
		return
	var names: PackedStringArray = []
	for method: Dictionary in script.get_script_method_list():
		var method_name: String = method["name"]
		if method_name.begins_with("test_") and not method_name in names:
			names.append(method_name)
	if names.is_empty() and _claim(short):
		_report(short, ["The file has no tests in it."])
	for method_name: String in names:
		var full_name: String = "%s: %s" % [short, method_name.trim_prefix("test_").replace("_", " ")]
		if (filter.is_empty() or filter in full_name or filter in method_name) and _claim(full_name):
			await _run_test(script, method_name, full_name)


func _run_test(script: GDScript, method_name: String, full_name: String) -> void:
	var made: Object = script.new()
	if not made is TestCase:
		_report(full_name, ["The file doesn't extend tools/testing/test_case.gd."])
		if not made is RefCounted:
			made.free()
		return
	var test: TestCase = made
	_empty_saves()
	add_child(test)
	_errors.take()
	# An array, because a lambda gets its own copy of a plain variable.
	var finished: Array[bool] = [false]
	var run: Callable = func() -> void:
		await test.before_each()
		await test.call(method_name)
		await test.after_each()
		finished[0] = true
	run.call()
	var waited: int = 0
	while not finished[0] and waited < test.max_seconds * Engine.physics_ticks_per_second:
		await get_tree().physics_frame
		waited += 1

	var problems: PackedStringArray = test.problems.duplicate()
	if not finished[0]:
		problems.append("It didn't finish within %s seconds, or an error stopped it." % test.max_seconds)
	var reported: PackedStringArray = _errors.take()
	for part: String in test.errors_expected:
		var found: int = -1
		for i: int in reported.size():
			if part in reported[i]:
				found = i
				break
		if found < 0:
			problems.append("It expected an error with \"%s\" and there wasn't one." % part)
		else:
			reported.remove_at(found)
	for error: String in reported:
		problems.append("Godot reported: " + error)
	if test.checks_made == 0 and problems.is_empty() and test.errors_expected.is_empty():
		problems.append("It didn't check anything.")
	_report(full_name, problems)
	test.queue_free()
	await get_tree().process_frame


## Every test starts with an empty user folder. tools/check.sh gives each copy a folder of its own.
func _empty_saves() -> void:
	if not OS.get_environment("XDG_DATA_HOME").contains("pirate-check"):
		return
	_empty("user://")


func _empty(folder: String) -> void:
	for inner: String in DirAccess.get_directories_at(folder):
		if inner in ["logs", "shader_cache", "vulkan"]:
			continue
		_empty(folder.path_join(inner))
		DirAccess.remove_absolute(folder.path_join(inner))
	for file: String in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file))


func _report(test_name: String, problems: PackedStringArray) -> void:
	_ran += 1
	if problems.is_empty():
		print("  ok    ", test_name)
		return
	_failed += 1
	print("  FAIL  ", test_name)
	for problem: String in problems:
		print("          ", problem)


func _files(folder: String, ending: String) -> PackedStringArray:
	var found: PackedStringArray = []
	for entry: String in ResourceLoader.list_directory(folder):
		var path: String = folder.path_join(entry)
		if entry.ends_with("/"):
			found.append_array(_files(path, ending))
		elif entry.ends_with(ending):
			found.append(path)
	return found

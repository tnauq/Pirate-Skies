extends Logger
## Collects every error Godot reports, so a test can fail on it. Godot may call this from any thread.

var _errors: PackedStringArray = []
var _lock: Mutex = Mutex.new()


func _log_error(_function: String, file: String, line: int, code: String, rationale: String,
		_editor_notify: bool, error_type: int, script_backtraces: Array[ScriptBacktrace]) -> void:
	if error_type == ERROR_TYPE_WARNING:
		return
	var where: String = "%s:%d" % [file, line]
	for trace: ScriptBacktrace in script_backtraces:
		if trace.get_frame_count() > 0:
			where = "%s:%d" % [trace.get_frame_file(0), trace.get_frame_line(0)]
			break
	_lock.lock()
	_errors.append("%s (%s)" % [rationale if rationale else code, where])
	_lock.unlock()


## Hands over the errors so far and forgets them.
func take() -> PackedStringArray:
	_lock.lock()
	var taken: PackedStringArray = _errors.duplicate()
	_errors.clear()
	_lock.unlock()
	return taken

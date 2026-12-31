class_name PlayMenu
extends Control
## The opening screen. It lists every scene in `game/*/play/`, so each task can add something to try.

@onready var _list: VBoxContainer = %List


func _ready() -> void:
	var scenes: PackedStringArray = find_scenes()
	for path: String in scenes:
		var button: Button = Button.new()
		button.text = label_for(path)
		button.custom_minimum_size = Vector2(0, 64)
		button.add_theme_font_size_override(&"font_size", 26)
		button.pressed.connect(func() -> void: get_tree().change_scene_to_file(path))
		_list.add_child(button)
	if scenes.is_empty():
		var note: Label = Label.new()
		note.text = "Nothing to try yet."
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_list.add_child(note)
	print("The menu found %d scenes." % scenes.size())


## "res://game/hook/play/rock_turn.tscn" becomes "Hook: Rock Turn".
static func label_for(path: String) -> String:
	return "%s: %s" % [path.trim_prefix("res://game/").get_slice("/", 0).capitalize(), path.get_file().get_basename().capitalize()]


static func find_scenes(root: String = "res://game") -> PackedStringArray:
	var found: PackedStringArray = []
	for system: String in ResourceLoader.list_directory(root):
		if not system.ends_with("/"):
			continue
		var folder: String = root.path_join(system + "play")
		for entry: String in ResourceLoader.list_directory(folder):
			if entry.ends_with(".tscn"):
				found.append(folder.path_join(entry))
	found.sort()
	return found

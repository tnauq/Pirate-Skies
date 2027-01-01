extends ColorRect

@onready var bank: ShipSounds = $ShipSounds
@onready var grid: GridContainer = $Center/Panel/Grid
@onready var status: Label = $Center/Panel/Status

func _ready() -> void:
	for cue: String in bank.voices:
		_button(cue)
	_button("stop_all")
	resized.connect(_layout)
	_layout()

func _layout() -> void:
	var cols := 2 if size.x < 700 else 3
	grid.columns = cols
	for button: Button in grid.get_children():
		button.custom_minimum_size = Vector2(minf(275,(size.x-54)/cols),66)

func _button(cue: String) -> void:
	var button := Button.new()
	button.name = cue
	button.text = cue.capitalize()
	if cue == "whistle" or cue == "alarm":
		button.text += "  ·  %d m" % Tune.number("boiler."+cue+"_gap")
	button.add_theme_font_size_override("font_size",22)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("1c4557")
	if cue in ["whistle","alarm","vent"]:
		style.bg_color = Color("93412b")
	elif cue == "stop_all":
		style.bg_color = Color("5b394c")
	style.set_corner_radius_all(9)
	button.add_theme_stylebox_override("normal",style)
	button.pressed.connect(_listen.bind(cue,button.text))
	grid.add_child(button)

func _listen(cue: String,title: String) -> void:
	bank.stop_all()
	bank.call(cue)
	status.text = "Stopped" if cue == "stop_all" else title
	if cue in ShipSounds.Synth.LOOPS:
		status.text += "  ·  Loops until stopped"

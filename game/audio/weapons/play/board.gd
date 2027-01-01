extends ColorRect

const LABELS := {"deck_cannon":"Cannon · On deck", "distant_cannon":"Cannon · 100 m",
	"ball_on_wood":"Ball on wood", "breach":"Breach", "pistol":"Pistol",
	"cutlass":"Cutlass", "sinking":"Sinking", "stop_all":"Stop all"}
@onready var bank: Node = $WeaponSounds
@onready var status: Label = $Center/Panel/Status

func _ready() -> void:
	for cue: String in LABELS:
		var button := Button.new()
		button.name = "play_"+cue
		button.text = LABELS[cue]
		button.custom_minimum_size = Vector2(272,82)
		button.add_theme_font_size_override("font_size",23)
		var style := StyleBoxFlat.new()
		style.bg_color = Color("1c4557")
		if cue.ends_with("cannon"):
			style.bg_color = Color("93412b")
		elif cue == "stop_all":
			style.bg_color = Color("533547")
		style.set_corner_radius_all(10)
		button.add_theme_stylebox_override("normal",style)
		button.pressed.connect(_listen.bind(cue))
		$Center/Panel/Grid.add_child(button)

func _listen(cue: String) -> void:
	bank.call("stop_all")
	if cue == "stop_all":
		status.text = "Stopped"
		return
	bank.call(cue)
	status.text = "Last played   ·   "+str(LABELS[cue])

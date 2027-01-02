extends ColorRect

const ZONES := ["Surface","Troposphere","Mesosphere","Space"]
const COLORS := [Color("472333"),Color("104940"),Color("174463"),Color("141531")]
@onready var music: VoyageMusic = $Music
@onready var slider: HSlider = $Center/Panel/Height

func _ready() -> void:
	slider.max_value = VoyageMusic.Mixer.TOP
	slider.value_changed.connect(_height)
	for button: Button in $Center/Panel/Modes.get_children():
		button.pressed.connect(_mode.bind(button.text.to_lower()))
	_height(slider.value)
	_mode("voyage")

func _height(metres: float) -> void:
	music.set_height(metres)
	var phase := slider.ratio*3.0
	var zone := mini(2,floori(phase))
	color = COLORS[zone].lerp(COLORS[zone+1],phase-zone)
	$Center/Panel/Zone.text = "%d m   ·   %s" % [roundi(metres),ZONES[roundi(phase)]]

func _mode(mode: String) -> void:
	music.set_mode(mode)
	for button: Button in $Center/Panel/Modes.get_children():
		button.modulate = Color("ffce75") if button.text.to_lower()==mode else Color.WHITE

extends Node3D

func _ready() -> void:
	var slider: HSlider = $UI/Height
	slider.max_value = SkyDome.TOP
	slider.value_changed.connect(_height)
	_height(slider.value)

func _height(meters: float) -> void:
	$SkyDome.set_height(meters)
	$UI/Readout.text = "ALTITUDE    %d m" % roundi(meters)

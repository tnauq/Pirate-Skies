class_name Dial
extends RefCounted
## One station face: height, speed, compass, wind, fuel or pressure.

enum Kind { HEIGHT, SPEED, COMPASS, WIND, FUEL, PRESSURE }

const EMPTY_DEG: float = -90.0
const HALF_DEG: float = 0.0
const FULL_DEG: float = 90.0
const HEIGHT_TOP: float = 1000.0
const FACE: int = 300
const ZONE_BAND: float = 250.0

var kind: Kind = Kind.HEIGHT
## Metres, metres a second, heading degrees, wind degrees, fuel 0–1, or pressure 0–100.
var amount: float = 0.0
## Drawn needle, degrees clockwise from up. Compass and wind move the short way.
var needle: float = 0.0


func _init(which: Kind = Kind.HEIGHT) -> void:
	kind = which
	if which == Kind.COMPASS or which == Kind.WIND:
		needle = 0.0
	else:
		needle = EMPTY_DEG


func set_amount(value: float) -> void:
	amount = value
	if kind == Kind.COMPASS or kind == Kind.WIND:
		return
	needle = sweep(fraction())


## Turn compass or wind the short way, including past north.
func turn_toward(heading: float) -> float:
	var want: float = fposmod(heading, 360.0)
	var delta: float = short_way(amount, want)
	amount = fposmod(amount + delta, 360.0)
	needle = fposmod(needle + delta, 360.0)
	return delta


static func short_way(from_deg: float, to_deg: float) -> float:
	return fposmod(to_deg - from_deg + 180.0, 360.0) - 180.0


func fraction() -> float:
	match kind:
		Kind.HEIGHT:
			return clampf(amount / HEIGHT_TOP, 0.0, 1.0)
		Kind.SPEED:
			var top: float = Tune.number("ship.cruise") * 2.0
			return clampf(amount / top, 0.0, 1.0) if top > 0.0 else 0.0
		Kind.FUEL:
			return clampf(amount, 0.0, 1.0)
		Kind.PRESSURE:
			var sunk: float = Tune.number("hull.sunk")
			return clampf(amount / sunk, 0.0, 1.0) if sunk > 0.0 else 0.0
		_:
			return 0.0


func sweep(frac: float) -> float:
	return lerpf(EMPTY_DEG, FULL_DEG, clampf(frac, 0.0, 1.0))


func warning_needle() -> float:
	var sunk: float = Tune.number("hull.sunk")
	if sunk <= 0.0:
		return sweep(0.75)
	return sweep(Tune.number("hull.warning") / sunk)


func zone() -> String:
	if amount < ZONE_BAND:
		return "surface"
	if amount <= ZONE_BAND * 2.0:
		return "troposphere"
	if amount < ZONE_BAND * 3.0:
		return "mesosphere"
	return "space"


func title() -> String:
	match kind:
		Kind.HEIGHT:
			return "Height"
		Kind.SPEED:
			return "Speed"
		Kind.COMPASS:
			return "Compass"
		Kind.WIND:
			return "Wind"
		Kind.FUEL:
			return "Fuel"
		Kind.PRESSURE:
			return "Pressure"
	return ""


func picture(wide: int = FACE) -> Image:
	var photo: Image = Image.create_empty(wide, wide, false, Image.FORMAT_RGBA8)
	photo.fill(Color("1a1612"))
	var cx: float = float(wide) * 0.5
	var cy: float = float(wide) * 0.52
	var radius: float = float(wide) * 0.36
	_ring(photo, cx, cy, radius, Color("c9b48a"), 3)
	_ticks(photo, cx, cy, radius)
	if kind == Kind.PRESSURE:
		_hand(photo, cx, cy, radius * 0.78, warning_needle(), Color("c43c28"), 2)
	var angle: float = needle
	if kind == Kind.COMPASS or kind == Kind.WIND:
		angle = needle
	_hand(photo, cx, cy, radius * 0.88, angle, Color("f3e6c4"), 3)
	_label(photo, title())
	if kind == Kind.HEIGHT:
		_stamp(photo, zone(), 8, wide - 28)
	return photo


func _ticks(photo: Image, cx: float, cy: float, radius: float) -> void:
	if kind == Kind.COMPASS or kind == Kind.WIND:
		for i: int in 12:
			_hand(photo, cx, cy, radius * 0.12, float(i * 30), Color("8a7a5a"), 1)
		return
	for frac: float in [0.0, 0.5, 1.0]:
		_hand(photo, cx, cy, radius * 0.16, sweep(frac), Color("8a7a5a"), 2)


func _hand(photo: Image, cx: float, cy: float, length: float, degrees: float, color: Color, thick: int) -> void:
	var rad: float = deg_to_rad(degrees)
	var tip := Vector2(cx + sin(rad) * length, cy - cos(rad) * length)
	var steps: int = int(length) + 2
	for i: int in steps:
		var t: float = float(i) / float(maxi(steps - 1, 1))
		var x: int = int(round(lerpf(cx, tip.x, t)))
		var y: int = int(round(lerpf(cy, tip.y, t)))
		_dot(photo, x, y, color, thick)


func _ring(photo: Image, cx: float, cy: float, radius: float, color: Color, thick: int) -> void:
	var steps: int = int(radius * 8.0)
	for i: int in steps:
		var a: float = TAU * float(i) / float(steps)
		_dot(photo, int(round(cx + cos(a) * radius)), int(round(cy + sin(a) * radius)), color, thick)


func _label(photo: Image, text: String) -> void:
	_stamp(photo, text, 8, 8)


func _stamp(photo: Image, text: String, x: int, y: int) -> void:
	var w: int = mini(text.length() * 7, photo.get_width() - x - 4)
	_bar(photo, x, y, w, 14, Color("f3e6c4"))


func _bar(photo: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	for py: int in h:
		for px: int in w:
			_dot(photo, x + px, y + py, color, 1)


func _dot(photo: Image, x: int, y: int, color: Color, thick: int) -> void:
	var half: int = thick / 2
	for dy: int in range(-half, half + 1):
		for dx: int in range(-half, half + 1):
			var xx: int = x + dx
			var yy: int = y + dy
			if xx >= 0 and yy >= 0 and xx < photo.get_width() and yy < photo.get_height():
				photo.set_pixel(xx, yy, color)

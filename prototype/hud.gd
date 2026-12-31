class_name Hud
extends Control
# Touch and mouse input plus the on-screen text. The game reads `stick`, `look`, `held` and `pressed`.
var stick := Vector2.ZERO; var look := Vector2.ZERO; var held := {}; var tapped := {}
var buttons: Array = []       # [[id, label], ...] bottom to top on the right
var line := ""; var hint := ""; var toast := ""; var toast_t := 0.0; var gauges: Array = []; var wind_a := 0.0; var aim := false; var aim_ok := false
var _roles := {}; var _origin := Vector2.ZERO; var _knob := Vector2.ZERO; var font: Font
const INK := Color("fdf6e3"); const SHADE := Color(0.07, 0.13, 0.2, 0.55); const BRASS := Color("f2c14e")

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE; font = ThemeDB.fallback_font
func say(t: String, secs := 4.0) -> void: toast = t; toast_t = secs
func rect(i: int) -> Rect2:
	var w := 190.0; var h := 82.0; var per := 4; return Rect2(size.x - 24 - w, size.y - 40 - h - i * (h + 14), w, h)
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			for i in buttons.size():
				if rect(i).grow(6).has_point(e.position):
					_roles[e.index] = buttons[i][0]; held[buttons[i][0]] = true; tapped[buttons[i][0]] = true; return
			if e.position.x < size.x * 0.45 and e.position.y > size.y * 0.35 and not "stick" in _roles.values():
				_roles[e.index] = "stick"; _origin = e.position; _knob = e.position
			else: _roles[e.index] = "look"
		else:
			var r = _roles.get(e.index, ""); _roles.erase(e.index); held.erase(r)
			if r == "stick": stick = Vector2.ZERO
	elif e is InputEventScreenDrag:
		var r = _roles.get(e.index, "")
		if r == "stick": _knob = _origin + (e.position - _origin).limit_length(80); stick = (_knob - _origin) / 80.0
		elif r == "look": look += e.relative
func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_FOCUS_OUT or w == NOTIFICATION_WM_WINDOW_FOCUS_OUT: _roles.clear(); held.clear(); stick = Vector2.ZERO
func take(id: String) -> bool: return tapped.erase(id)
func _process(dt: float) -> void: size = get_viewport_rect().size; toast_t -= dt; queue_redraw()
func _text(p: Vector2, t: String, s: int, col := INK, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0) -> void:
	draw_multiline_string_outline(font, p, t, al, w, s, -1, 8, Color(0.05, 0.1, 0.16, 0.75)); draw_multiline_string(font, p, t, al, w, s, -1, col)
func _draw() -> void:
	_text(Vector2(28, 62), line, 28)
	var c := Vector2(size.x - 66, 74); draw_circle(c, 40, SHADE); draw_arc(c, 40, 0, TAU, 32, BRASS, 3, true)
	var d := Vector2(sin(wind_a), -cos(wind_a)); var s := Vector2(-d.y, d.x)
	draw_colored_polygon([c + d * 30, c - d * 20 + s * 13, c - d * 11, c - d * 20 - s * 13], INK); _text(c + Vector2(-50, 66), "Wind", 22, INK, HORIZONTAL_ALIGNMENT_CENTER, 100)
	for i in gauges.size():
		var g: Array = gauges[i]; var p := Vector2(28, 92 + i * 40); _text(p + Vector2(0, 20), g[0], 22)
		var r := Rect2(p + Vector2(96, 4), Vector2(170, 18)); draw_rect(r, SHADE)
		if g[2]: var m := r.position.x + r.size.x * 0.5; draw_rect(Rect2(minf(m, m + g[1] * 85.0), r.position.y, absf(g[1]) * 85.0, 18), BRASS); draw_line(Vector2(m, r.position.y - 3), Vector2(m, r.end.y + 3), INK, 2)
		else: draw_rect(Rect2(r.position, Vector2(170 * g[1], 18)), g[3] if g.size() > 3 else BRASS)
	if hint != "": _text(Vector2(40, size.y * 0.30), hint, 27, INK, HORIZONTAL_ALIGNMENT_CENTER, size.x - 80)
	if toast_t > 0: _text(Vector2(40, size.y * 0.42), toast, 32, BRASS, HORIZONTAL_ALIGNMENT_CENTER, size.x - 80)
	for i in buttons.size():
		var r := rect(i); var on: bool = held.has(buttons[i][0]); var sb := StyleBoxFlat.new(); sb.bg_color = Color(BRASS, 0.85) if on else SHADE; sb.set_corner_radius_all(20); sb.set_border_width_all(3); sb.border_color = BRASS; draw_style_box(sb, r)
		draw_string(font, r.position + Vector2(0, 51), buttons[i][1], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 27, Color("14202c") if on else INK)
	var o := _origin if "stick" in _roles.values() else Vector2(130, size.y - 150); var k := _knob if "stick" in _roles.values() else o
	draw_circle(o, 80, Color(SHADE, 0.35)); draw_arc(o, 80, 0, TAU, 40, Color(INK, 0.6), 3, true); draw_circle(k, 34, Color(INK, 0.75))
	if aim: draw_arc(size * 0.5, 16, 0, TAU, 24, Color("8ff0a4") if aim_ok else INK, 4, true); draw_circle(size * 0.5, 3, INK)

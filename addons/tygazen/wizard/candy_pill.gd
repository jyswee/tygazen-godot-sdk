class_name TygaZenCandyPill
extends Control

const FACE_SHARE := 0.88
const EDGE_SHARE := 0.12
const EDGE_DARK := 0.55
const RIM_SHARE := 0.07
const RIM_MAX := 3.0
const FACE_TOP_WHITE := 0.12
const FACE_FOOT_BLACK := 0.18
const REFLECT_TOP := 0.08
const REFLECT_BOTTOM := 0.48
const REFLECT_INSET := 0.18
const REFLECT_RADIUS := 0.2
const REFLECT_WHITE := 0.55
const REFLECT_FOOT_WHITE := 0.12
const DROP_ALPHA := 0.22
const DROP_RIGHT := 0.6
const RING_MS := 180.0
const RING_GROW := 0.25
const OUTLINE_DARK := 0.60
const RIM_COLOR := Color(0x2B / 255.0, 0x22 / 255.0, 0x42 / 255.0, 1.0)
const PRESS_MS := 120.0
const DISABLED_OPACITY := 0.45
const BAND_TOP := 0.28
const BAND_BOTTOM := 0.72
const NAME := "tz-candy"

var fill := Color.WHITE
var line := RIM_COLOR
var danger := false
var pressed := false
var hover := false
var disabled := false
var reduced := false
var radius := -1.0
var face_y := 0.0
var label: Control
var label_base := 0.0
var _label_top := 0.0
var _label_bottom := 0.0
var _ring_at := -1.0
var _tween: Tween

static func lip(_l0: float) -> float:
	return maxf(2.0, roundf(_l0 * EDGE_SHARE))

static func rim(_l0: float) -> float:
	return minf(RIM_MAX, maxf(1.0, roundf(_l0 * RIM_SHARE)))

static func mix(_l0: Color, _l1: Color, _l2: float) -> Color:
	var _l3 := _l0.lerp(_l1, _l2)
	_l3.a = _l0.a
	return _l3

static func face_top(_l0: Color) -> Color:
	return mix(_l0, Color.WHITE, FACE_TOP_WHITE)

static func face_foot(_l0: Color) -> Color:
	return mix(_l0, Color.BLACK, FACE_FOOT_BLACK)

static func edge(_l0: Color) -> Color:
	return mix(_l0, Color.BLACK, EDGE_DARK)

static func reflect(_l0: Color) -> Color:
	return mix(_l0, Color.WHITE, REFLECT_WHITE)

static func reflect_foot(_l0: Color) -> Color:
	return mix(_l0, Color.WHITE, REFLECT_FOOT_WHITE)

static func outline_of(_l0: Color) -> Color:
	var _l1 := mix(_l0, Color.BLACK, OUTLINE_DARK)
	_l1.a = 1.0
	return _l1

static func at(_l0: float, _l1: Color, _l2 := true) -> Color:
	var _l3 := face_top(_l1).lerp(face_foot(_l1), _l0)
	if _l2 and _l0 >= REFLECT_TOP and _l0 <= REFLECT_BOTTOM:
		_l3 = reflect(_l1).lerp(reflect_foot(_l1), (_l0 - REFLECT_TOP) / (REFLECT_BOTTOM - REFLECT_TOP))
	_l3.a = 1.0
	return _l3

static func label_inks(_l0: Color, _l1: Color, _l2: Color, _l3 := false) -> Array:
	if _l3 or TygaZenTheme.luminance(_l1) <= 0.5:
		return [_l1, _l2]
	var _l4 := outline_of(_l0)
	if TygaZenTheme.contrast(Color.WHITE, _l4) < 4.5:
		_l4 = TygaZenTheme.NEAR_BLACK
	return [Color.WHITE, _l4]

func band() -> Array:
	if danger:
		return [fill, fill]
	return [at(BAND_TOP, fill), at(BAND_BOTTOM, fill)]

func _init() -> void:
	name = NAME
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(_place_label)

func carry(_l0: Control) -> void:
	label = _l0
	var _l1 := get_parent()
	if _l1 != null and _l1.has_meta("tz_role") and not _l0.has_meta("tz_role"):
		_l0.set_meta("tz_role", _l1.get_meta("tz_role"))
	_label_top = _l0.offset_top
	_label_bottom = _l0.offset_bottom
	_place_label()

func _place_label() -> void:
	var _l0 := size.y
	if _l0 <= 0.0:
		return
	var _l1 := _l0 * FACE_SHARE
	label_base = -(_l0 - _l1) / 2.0 + _l1 * 0.03
	if label != null and is_instance_valid(label):
		label.offset_top = _label_top + label_base + face_y
		label.offset_bottom = _label_bottom + label_base + face_y

func pose_y() -> float:
	var _l0 := lip(size.y)
	if pressed:
		return _l0
	if hover and not disabled:
		return -_l0 * 0.5
	return 0.0

func _pose() -> void:
	var _l0 := pose_y()
	if _tween != null:
		_tween.kill()
	if reduced or not is_inside_tree():
		_set_face(_l0)
		return
	_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	_tween.tween_method(_set_face, face_y, _l0, PRESS_MS / 1000.0)

func _set_face(_l0: float) -> void:
	face_y = _l0
	_place_label()
	queue_redraw()

func press(_l0: bool) -> void:
	if pressed == _l0 or (_l0 and disabled):
		return
	pressed = _l0
	_pose()
	if _l0 and not reduced:
		_ring_at = TygaZenMotion.now_ms()
		set_process(true)

func set_hover(_l0: bool) -> void:
	if hover == _l0:
		return
	hover = _l0
	_pose()

func set_disabled(_l0: bool) -> void:
	disabled = _l0
	if _l0:
		pressed = false
		hover = false
	_pose()
	queue_redraw()

func flat(_l0: Color, _l1: Color) -> void:
	fill = Color(_l0, 1.0)
	set_disabled(true)
	var _l2 := get_parent() as CanvasItem
	if _l2 != null:
		_l2.modulate.a = 1.0
	if label is Label and (label as Label).label_settings != null:
		(label as Label).label_settings.font_color = _l1
		(label as Label).label_settings.outline_size = 0
	elif _l2 is Button:
		for _l3 in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color", "font_disabled_color"]:
			(_l2 as Button).add_theme_color_override(_l3, _l1)
		(_l2 as Button).add_theme_constant_override("outline_size", 0)

func ring_now() -> Array:
	if _ring_at < 0.0:
		return []
	var _l0 := TygaZenMotion.now_ms() - _ring_at
	if _l0 >= RING_MS:
		return []
	var _l1 := TygaZenMotion.ease_out(_l0 / RING_MS)
	var _l2 := size.y
	var _l3 := maxf(1.0, size.x)
	return [1.0 + 2.0 * RING_GROW * _l2 / _l3 * _l1, 1.0 + 2.0 * RING_GROW * _l1, 0.9 * (1.0 - _l1)]

func _process(_l0: float) -> void:
	if ring_now().is_empty():
		_ring_at = -1.0
		set_process(false)
	queue_redraw()

func _ready() -> void:
	set_process(false)

func _draw() -> void:
	var _l0 := size.y
	var _l1 := size.x
	if _l0 <= 0.0 or _l1 <= 0.0:
		return
	var _l2 := rim(_l0)
	var _l3 := lip(_l0)
	var _l4 := _l0 * FACE_SHARE
	var _l5 := maxf(0.0, _l4 / 2.0) if radius < 0.0 else minf(radius, _l4 / 2.0)
	if not disabled:
		_pill(Rect2(_l2 * DROP_RIGHT, _l0 - _l4 + _l2, _l1, _l4), _l5, Color(0, 0, 0, DROP_ALPHA), Color(0, 0, 0, DROP_ALPHA))
	_pill(Rect2(0, 0, _l1, _l0), _l5, line, line)
	_pill(Rect2(_l2, _l3, _l1 - 2.0 * _l2, _l0 - _l3 - _l2), maxf(0.0, _l5 - _l2), edge(fill), edge(fill))
	var _l6 := face_y
	var _l7 := Rect2(_l2, _l2 + _l6, _l1 - 2.0 * _l2, _l4 - _l2)
	if danger:
		_pill(_l7, maxf(0.0, _l5 - _l2), fill, fill)
	else:
		_pill(_l7, maxf(0.0, _l5 - _l2), face_top(fill), face_foot(fill))
		if not disabled:
			var _l8 := roundf(_l4 * REFLECT_INSET)
			var _l9 := roundf(_l4 * REFLECT_TOP)
			var _l10 := roundf(_l4 * (1.0 - REFLECT_BOTTOM))
			var _l11 := Rect2(_l2 + _l8, _l2 + _l6 + _l9, _l1 - 2.0 * _l2 - 2.0 * _l8, _l4 - _l2 - _l9 - _l10)
			_pill(_l11, _l4 * REFLECT_RADIUS, reflect(fill), reflect_foot(fill))
	var _l12 := ring_now()
	if not _l12.is_empty():
		var _l13 := reflect(fill)
		_l13.a = _l12[2]
		var _l14: float = _l1 * _l12[0]
		var _l15: float = _l0 * _l12[1]
		var _l16 := Rect2((_l1 - _l14) * 0.5, (_l0 - _l15) * 0.5, _l14, _l15)
		var _l17 := _outline(_l16, minf(_l5 * _l12[1], minf(_l14, _l15) * 0.5))
		_l17.append(_l17[0])
		draw_polyline(_l17, _l13, maxf(2.0, _l2), true)

func _pill(_l0: Rect2, radius: float, _l1: Color, _l2: Color) -> void:
	if _l0.size.x <= 0.0 or _l0.size.y <= 0.0:
		return
	var _l3 := _outline(_l0, radius)
	var _l4 := PackedColorArray()
	_l4.resize(_l3.size())
	for _l5 in _l3.size():
		var _l6 := clampf((_l3[_l5].y - _l0.position.y) / _l0.size.y, 0.0, 1.0)
		_l4[_l5] = _l1.lerp(_l2, _l6)
	draw_polygon(_l3, _l4)

static func _outline(_l0: Rect2, radius: float) -> PackedVector2Array:
	var _l1 := clampf(radius, 0.0, minf(_l0.size.x, _l0.size.y) * 0.5)
	var _l2 := PackedVector2Array()
	var _l3 := maxi(2, ceili(_l1 / 2.0))
	var _l4 := [
		[Vector2(_l0.end.x - _l1, _l0.position.y + _l1), -PI / 2.0],
		[Vector2(_l0.end.x - _l1, _l0.end.y - _l1), 0.0],
		[Vector2(_l0.position.x + _l1, _l0.end.y - _l1), PI / 2.0],
		[Vector2(_l0.position.x + _l1, _l0.position.y + _l1), PI],
	]
	if _l1 < 0.5:
		return PackedVector2Array([_l0.position, Vector2(_l0.end.x, _l0.position.y), _l0.end, Vector2(_l0.position.x, _l0.end.y)])
	for _l5 in _l4:
		for _l6 in _l3 + 1:
			var _l7: float = _l5[1] + (PI / 2.0) * _l6 / _l3
			var _l8: Vector2 = _l5[0] + Vector2(cos(_l7), sin(_l7)) * _l1
			if _l2.is_empty() or _l2[_l2.size() - 1].distance_to(_l8) > 0.01:
				_l2.append(_l8)
	if _l2.size() > 2 and _l2[0].distance_to(_l2[_l2.size() - 1]) <= 0.01:
		_l2.remove_at(_l2.size() - 1)
	return _l2

static func dress(_l0: Button, _l1: float, _l2: float, _l3: Color, _l4: Color, _l5: Color, _l6: bool,
		line_color := Color(0, 0, 0, 0), label_name := "tz-pill-label") -> TygaZenCandyPill:
	var _l7 := TygaZenCandyPill.new()
	_l7.fill = Color(_l3, 1.0)
	_l7.radius = _l2
	_l7.reduced = _l6
	if line_color.a > 0.0:
		_l7.danger = true
		_l7.line = line_color
	var _l8 := [line_color, Color(0, 0, 0, 0)] if line_color.a > 0.0 else label_inks(_l7.fill, _l4, _l5)
	var _l9 := _l0.get_node_or_null(label_name) as Label
	var _l10 := _l0.get_theme_stylebox("normal")
	var _l11 := _l10.content_margin_left if _l10 != null else 16.0
	var _l12 := _l10.content_margin_right if _l10 != null else 16.0
	if _l9 != null:
		_l0.add_child(_l7)
		_l0.move_child(_l7, 0)
		for _l13 in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
			var _l14 := StyleBoxEmpty.new()
			_l14.content_margin_left = _l11
			_l14.content_margin_right = _l12
			_l0.add_theme_stylebox_override(_l13, _l14)
		if _l9.label_settings != null:
			_l9.label_settings.font_color = _l8[0]
			_l9.label_settings.shadow_size = 0
			if _l8[1].a > 0.0:
				_l9.label_settings.outline_color = _l8[1]
				_l9.label_settings.outline_size = maxi(1, _l9.label_settings.outline_size)
		_l7.carry(_l9)
	else:
		_l7.show_behind_parent = true
		_l0.add_child(_l7)
		_l0.move_child(_l7, 0)
		var _l15 := func(drop: float) -> StyleBoxEmpty:
			var _l14 := StyleBoxEmpty.new()
			_l14.content_margin_left = _l11
			_l14.content_margin_right = _l12
			_l14.content_margin_top = drop
			_l14.content_margin_bottom = roundf(_l1 * (1.0 - FACE_SHARE)) - drop
			return _l14
		var _l16: StyleBoxEmpty = _l15.call(0.0)
		var _l17: StyleBoxEmpty = _l15.call(lip(_l1))
		for _l13 in ["normal", "hover", "focus", "disabled"]:
			_l0.add_theme_stylebox_override(_l13, _l16)
		for _l13 in ["pressed", "hover_pressed"]:
			_l0.add_theme_stylebox_override(_l13, _l17)
		for _l18 in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color", "font_disabled_color"]:
			_l0.add_theme_color_override(_l18, _l8[0])
		_l0.remove_theme_color_override("font_shadow_color")
		if _l8[1].a > 0.0:
			_l0.add_theme_color_override("font_outline_color", _l8[1])
			_l0.add_theme_constant_override("outline_size", 1)
	_l0.button_down.connect(func() -> void: _l7.press(true))
	_l0.button_up.connect(func() -> void: _l7.press(false))
	_l0.mouse_entered.connect(func() -> void: _l7.set_hover(not _l0.disabled))
	_l0.mouse_exited.connect(func() -> void: _l7.set_hover(false))
	return _l7

static func face_of(_l0: Control) -> Color:
	var _l1 := of(_l0)
	if _l1 != null:
		return _l1.fill
	var _l2 := _l0.get_theme_stylebox("normal") as StyleBoxFlat if _l0 != null else null
	return _l2.bg_color if _l2 != null else Color(0, 0, 0, 0)

static func radius_of(_l0: Control) -> float:
	var _l1 := of(_l0)
	if _l1 != null:
		return _l1.radius
	var _l2 := _l0.get_theme_stylebox("normal") as StyleBoxFlat if _l0 != null else null
	return float(_l2.corner_radius_top_left) if _l2 != null else 0.0

static func of(_l0: Node) -> TygaZenCandyPill:
	if _l0 == null:
		return null
	if _l0.get("candy") is TygaZenCandyPill:
		return _l0.get("candy")
	for _l1 in _l0.get_children():
		if _l1 is TygaZenCandyPill:
			return _l1
	return null

class_name TygaZenCandyButton
extends Button

const PILL_FACE_NAME := "tz-pill-face"
const PILL_SHADOW_NAME := "tz-pill-shadow"
const PILL_LABEL_NAME := "tz-pill-label"
const GLOSS_NAME := "tz-gloss"
const SHRUNK_META := "tz_shrunk"
const PRESS_DARKEN := 0.12
const PRESS_MS := 80.0
const DISABLED_OPACITY := 0.45
const GLOSS_BAND := 0.35
const PILL_PAD_X := 16.0
const PILL_LETTER_SPACING := 1.5
const RING := 4.0
const PILL_OUTLINE_SIZE := 1

var face: Panel
var body: Panel
var shadow: Panel
var _label: Label
var fill: Color
var gloss := false
var primary := false
var down := false
var disabled_look := false
var press_ms := PRESS_MS
var _font_size := 16
var _min_font := 14
var _off := 4.0
var _lay_extra := 0.0
var _tween: Tween
var candy: TygaZenCandyPill

static func make(_l0: String, _l1: TygaZenTheme, _l2: bool, _l3: int, _l4: float, _l5: int = 1,
		reduced_motion: bool = false) -> TygaZenCandyButton:
	var _l6 := TygaZenCandyButton.new()
	_l6._build(_l0, _l1, _l2, _l3, _l4, _l5, reduced_motion)
	return _l6

func _build(_l0: String, _l1: TygaZenTheme, _l2: bool, _l3: int, _l4: float, _l5: int, _l6: bool) -> void:
	primary = _l2
	gloss = _l1.gloss
	fill = _l1.accent if primary else _l1.secondary
	var _l7: Array = _l1.pill_label(primary)
	var _l8: Color = _l7[0]
	_off = 0.0 if gloss else maxf(1.0, _l1.shadow_offset)
	_lay_extra = 0.0 if gloss else maxf(0.0, maxf(1.0, _l1.layout_shadow()) - _off)
	_font_size = _l3
	_min_font = _l5
	press_ms = 0.0 if _l6 else PRESS_MS
	var _l9 := _l4 * 0.5 if _l1.button_radius < 0 else _l1.button_radius
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var _l10 := StyleBoxEmpty.new()
	for _l11 in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		add_theme_stylebox_override(_l11, _l10)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	custom_minimum_size = Vector2(0, _l4 + _off + _lay_extra)
	shadow = Panel.new()
	shadow.name = PILL_SHADOW_NAME
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shadow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shadow.offset_left = _off
	shadow.offset_top = _off
	shadow.offset_bottom = -_lay_extra
	shadow.add_theme_stylebox_override("panel", _flat(TygaZenTheme.darken(fill, 0.72) if gloss else _l1.panel_shadow, _l9))
	add_child(shadow)
	face = Panel.new()
	face.name = PILL_FACE_NAME
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	face.offset_right = -_off
	face.offset_bottom = -_off - _lay_extra
	add_child(face)
	if gloss:
		shadow.visible = false
		face.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		body = face
		candy = TygaZenCandyPill.new()
		candy.fill = fill
		candy.reduced = _l6
		add_child(candy)
		move_child(candy, 0)
		var _l12 := TygaZenCandyPill.label_inks(fill, _l8, _l7[1])
		_l8 = _l12[0]
		_l7 = [_l12[0], _l12[1]]
	else:
		var _l13 := _flat(fill, _l9)
		_l13.set_border_width_all(2)
		_l13.border_color = _l1.ink
		face.add_theme_stylebox_override("panel", _l13)
		body = face
	_label = Label.new()
	_label.name = PILL_LABEL_NAME
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.text = _l0.to_upper()
	_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_label.offset_left = PILL_PAD_X
	_label.offset_right = -PILL_PAD_X
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_label.set_meta("tz_role", TygaZenTheme.TypeRole.BUTTON)
	var _l14 := LabelSettings.new()
	_l14.font_size = _l3
	_l14.font_color = _l8
	_l14.font = _font(_l1.role_font(TygaZenTheme.TypeRole.BUTTON, _l1.display), PILL_LETTER_SPACING,
		_l1.role_bold(TygaZenTheme.TypeRole.BUTTON, true))
	if gloss:
		_l14.shadow_size = 2
		_l14.shadow_color = TygaZenTheme.darken(fill, 0.55)
		_l14.shadow_offset = Vector2(0, 1.5)
	ink_outline(_l14, _l7[1])
	_label.label_settings = _l14
	if candy != null:
		add_child(_label)
		candy.carry(_label)
		mouse_entered.connect(func() -> void:
			if not disabled and not disabled_look:
				candy.set_hover(true))
		mouse_exited.connect(func() -> void: candy.set_hover(false))
	else:
		body.add_child(_label)
	button_down.connect(press.bind(true))
	button_up.connect(press.bind(false))
	mouse_exited.connect(press.bind(false))
	resized.connect(_fit_label)

static func ink_outline(_l0: LabelSettings, _l1: Color) -> void:
	if _l1.a <= 0.0:
		return
	_l0.outline_color = _l1
	_l0.outline_size = PILL_OUTLINE_SIZE

static func button_outline(_l0: Button, _l1: Color) -> void:
	if _l1.a <= 0.0:
		return
	_l0.add_theme_color_override("font_outline_color", _l1)
	_l0.add_theme_constant_override("outline_size", PILL_OUTLINE_SIZE)

static func gloss_cap_line(_l0: float, _l1: float) -> float:
	return _l0 * 0.5 - 0.42 * _l1

func press(_l0: bool) -> void:
	if _l0 and disabled:
		return
	if down == _l0:
		return
	down = _l0
	if candy != null:
		candy.press(_l0)
		return
	var _l1 := _off - 1.0 if down else 0.0
	var _l2 := TygaZenTheme.darken(fill, PRESS_DARKEN) if down else fill
	var _l3 := body.get_theme_stylebox("panel") as StyleBoxFlat
	if _tween != null:
		_tween.kill()
	if press_ms <= 0.0 or not is_inside_tree():
		face.position = Vector2(_l1, _l1)
		_l3.bg_color = _l2
		return
	_tween = create_tween().set_parallel(true).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	_tween.tween_property(face, "position", Vector2(_l1, _l1), press_ms / 1000.0)
	_tween.tween_property(_l3, "bg_color", _l2, press_ms / 1000.0)

func body_color() -> Color:
	if candy != null:
		return fill
	return (body.get_theme_stylebox("panel") as StyleBoxFlat).bg_color

func disable() -> void:
	disabled = true
	set_disabled_look(true)

func set_disabled_look(_l0: bool) -> void:
	disabled_look = _l0
	modulate.a = DISABLED_OPACITY if _l0 else 1.0
	if candy != null:
		candy.set_disabled(_l0)
		return
	shadow.visible = not _l0
	if body != face:
		body.clip_children = CanvasItem.CLIP_CHILDREN_DISABLED if _l0 else CanvasItem.CLIP_CHILDREN_AND_DRAW
	for _l1 in body.get_children():
		if String(_l1.name).begins_with(GLOSS_NAME):
			_l1.visible = not _l0

func set_label(_l0: String) -> void:
	_label.text = _l0.to_upper()
	_fit_label()

func label_text() -> String:
	return _label.text

func label_width() -> float:
	var _l0 := _label.label_settings
	return _l0.font.get_string_size(_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, _l0.font_size).x

func measured_need() -> float:
	return ceilf(label_width()) + 2.0 * PILL_PAD_X + 4.0 + _off

func floor_need() -> float:
	var _l0 := _label.label_settings
	var _l1 := _l0.font.get_string_size(_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, mini(_min_font, _l0.font_size)).x
	return ceilf(_l1) + 2.0 * PILL_PAD_X + 4.0 + _off

func _fit_label() -> void:
	var _l0 := _label.size.x
	if size.x > 0.0:
		_l0 = size.x - (2.0 * PILL_PAD_X + 4.0 + _off)
	if _l0 <= 0.0 or _label.text.is_empty():
		return
	var _l1 := _label.label_settings
	_l1.font_size = _font_size
	(_l1.font as FontVariation).spacing_glyph = roundi(PILL_LETTER_SPACING)
	if _label.has_meta(SHRUNK_META):
		_label.remove_meta(SHRUNK_META)
	var _l2 := label_width()
	if _l2 <= _l0 + 0.5:
		return
	var _l3 := maxi(_min_font, floori(_font_size * _l0 / _l2))
	if _l3 < _font_size:
		_l1.font_size = _l3
		(_l1.font as FontVariation).spacing_glyph = 0
		_label.set_meta(SHRUNK_META, true)

func _font(_l0: Font, _l1: float, _l2: bool) -> FontVariation:
	var _l3 := FontVariation.new()
	TygaZenTheme.set_face(_l3, _l0, _l2)
	_l3.spacing_glyph = roundi(_l1)
	return _l3

static func _flat(_l0: Color, _l1: float) -> StyleBoxFlat:
	var _l2 := StyleBoxFlat.new()
	_l2.bg_color = _l0
	_l2.set_corner_radius_all(roundi(_l1))
	_l2.anti_aliasing = true
	return _l2

class_name TygaZenCandyButton
extends Button

var _label: Label
var _max_font := 12

static func make(_l0: String, _l1: TygaZenTheme, _l2: bool, _l3: bool, _l4: float, _l5: int = 0, _l6: float = 0.0) -> TygaZenCandyButton:
	var _l7 := TygaZenCandyButton.new()
	_l7._build(_l0, _l1, _l2, _l3, _l4, _l5, _l6)
	return _l7

func _build(_l0: String, _l1: TygaZenTheme, _l2: bool, _l3: bool, _l4: float, _l5: int, _l6: float) -> void:
	if _l5 == 0:
		_l5 = roundi(12.5 * _l4)
	if _l6 <= 0.0:
		_l6 = _l1.button_height * (1.2 if _l3 else 0.95)
	var _l7 := _l1.accent if _l2 else _l1.secondary
	var _l8 := _l1.accent_ink if _l2 else _l1.secondary_ink
	var _l9 := _l6 * 0.5 if _l1.button_radius < 0 else _l1.button_radius
	_max_font = _l5
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var _l10 := StyleBoxEmpty.new()
	for _l11 in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		add_theme_stylebox_override(_l11, _l10)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var _l12 := Panel.new()
	_l12.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l12.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var _l13 := Panel.new()
	_l13.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l13.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	if _l1.gloss:
		custom_minimum_size = Vector2(0, _l6 + 10.0)
		var _l14 := _flat(TygaZenTheme.darken(_l7, 0.46), _l9 + 3.5)
		_l14.border_width_bottom = 3
		_l14.border_color = TygaZenTheme.darken(_l7, 0.72)
		_l12.add_theme_stylebox_override("panel", _l14)
		_l13.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_l13.offset_left = 4.0
		_l13.offset_right = -4.0
		_l13.offset_top = 3.5
		_l13.offset_bottom = -3.5 - 3.0
		_l13.add_theme_stylebox_override("panel", _flat(_l7, _l9))
		var _l15 := TextureRect.new()
		_l15.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l15.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_l15.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_l15.stretch_mode = TextureRect.STRETCH_SCALE
		_l15.texture = _gradient(TygaZenTheme.lighten(_l7, 0.34), TygaZenTheme.darken(_l7, 0.16))
		_l13.add_child(_l15)
		_l13.add_child(_blob(0.10, 0.04, 0.46, 0.52, 0.20))
		_l13.add_child(_blob(0.12, 0.07, 0.42, 0.44, 0.40))
		_l13.add_child(_blob(0.78, 0.66, 0.14, 0.16, 0.34))
	else:
		custom_minimum_size = Vector2(0, _l6)
		_l12.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		_l13.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var _l16 := _flat(_l7, _l9)
		_l16.set_border_width_all(2)
		_l16.border_color = _l1.ink
		_l13.add_theme_stylebox_override("panel", _l16)
	_l12.add_child(_l13)
	add_child(_l12)
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.text = _l0.to_upper()
	_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.clip_text = true
	var _l17 := LabelSettings.new()
	_l17.font_size = _l5
	_l17.font_color = _l8
	var _l18 := FontVariation.new()
	if _l1.display != null:
		_l18.base_font = _l1.display
	else:
		_l18.base_font = ThemeDB.fallback_font
	_l18.variation_embolden = 0.6
	_l18.spacing_glyph = 1
	_l17.font = _l18
	if _l1.gloss:
		var _l19 := TygaZenTheme.darken(_l7, 0.55)
		_l17.outline_size = maxi(1, roundi(_l5 * 0.09)) * 2
		_l17.outline_color = _l19
		_l17.shadow_size = 1
		_l17.shadow_color = _l19
		_l17.shadow_offset = Vector2(0, 1.5)
	_label.label_settings = _l17
	add_child(_label)
	resized.connect(_fit_label)

func _fit_label() -> void:
	if _label == null or _label.label_settings == null:
		return
	var _l0 := size.x - 16.0
	if _l0 <= 0.0 or _label.text.is_empty():
		return
	var _l1 := _label.label_settings
	_l1.font_size = _max_font
	var _l2 := _l1.font.get_string_size(_label.text, HORIZONTAL_ALIGNMENT_CENTER, -1, _l1.font_size).x
	if _l2 <= _l0:
		return
	var _l3 := maxi(8, floori(_max_font * _l0 / _l2))
	_l1.font_size = _l3
	if _l1.outline_size > 0:
		_l1.outline_size = maxi(1, roundi(_l3 * 0.09)) * 2

static func _flat(_l0: Color, _l1: float) -> StyleBoxFlat:
	var _l2 := StyleBoxFlat.new()
	_l2.bg_color = _l0
	_l2.set_corner_radius_all(roundi(_l1))
	_l2.anti_aliasing = true
	return _l2

static func _blob(_l0: float, _l1: float, _l2: float, _l3: float, _l4: float) -> Panel:
	var _l5 := Panel.new()
	_l5.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l5.anchor_left = _l0
	_l5.anchor_top = _l1
	_l5.anchor_right = _l0 + _l2
	_l5.anchor_bottom = _l1 + _l3
	_l5.add_theme_stylebox_override("panel", _flat(Color(1, 1, 1, _l4), 999))
	return _l5

static func _gradient(_l0: Color, _l1: Color) -> GradientTexture2D:
	var _l2 := Gradient.new()
	_l2.offsets = PackedFloat32Array([0.0, 0.33, 0.66, 1.0])
	_l2.colors = PackedColorArray([_l0, _l0.lerp(_l1, 0.33), _l0.lerp(_l1, 0.66), _l1])
	var _l3 := GradientTexture2D.new()
	_l3.gradient = _l2
	_l3.fill_from = Vector2(0, 0)
	_l3.fill_to = Vector2(0, 1)
	_l3.width = 4
	_l3.height = 32
	return _l3

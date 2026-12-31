class_name TygaZenSdkView
extends Control

const OVER_GAME_LAYER := 1 << 20

var z: Node
var opts: Dictionary = {}
var style: TygaZenTheme
var tier := TygaZenTheme.TextTier.DESKTOP
var full_screen := false
var on_close: Callable = Callable()
var nav: TygaZenNav
var nav_device: Variant = null
var _layer: CanvasLayer
var _fit_size := Vector2.ZERO

static func host(_l0: TygaZenSdkView, _l1: Node, _l2: String) -> TygaZenSdkView:
	var _l3 := CanvasLayer.new()
	_l3.name = _l2
	_l3.layer = OVER_GAME_LAYER
	_l0.full_screen = true
	_l0._layer = _l3
	_l3.add_child(_l0)
	_l1.add_child(_l3)
	return _l0

func _facade() -> Node:
	if z != null and is_instance_valid(z):
		return z
	var _l0 := Engine.get_main_loop() as SceneTree
	return _l0.root.get_node_or_null("TygaZen") if _l0 != null else null

func _enter_tree() -> void:
	style = _screen_theme()
	var _l0 := _title_look()
	look_key = _l0.key() if _l0 != null else ""
	if full_screen:
		mouse_filter = Control.MOUSE_FILTER_STOP
		get_viewport().size_changed.connect(_fit)
		_fit()
	else:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var _l1 := get_viewport().get_visible_rect().size
	tier = tier_now(_l1) if _device_points() else \
		TygaZenTheme.text_tier_for(roundi(_l1.x), roundi(_l1.y), DisplayServer.screen_get_dpi(), OS.has_feature("mobile"))

func _screen_theme() -> TygaZenTheme:
	var _l0 := _facade()
	if _l0 != null and _l0.has_method("ScreenTheme"):
		return _l0.ScreenTheme()
	return _l0.Style if _l0 != null and _l0.get("Style") != null else TygaZenTheme.default_theme()

func _device_points() -> bool:
	return false

static func tier_now(_l0: Vector2) -> int:
	return TygaZenDevice.device_class(_l0)

static func device_dpi() -> float:
	return TygaZenDevice.dpi()

static func device_mobile() -> bool:
	return TygaZenDevice.mobile()

static func panel_scale(_l0: float, _l1: float) -> float:
	return TygaZenDevice.panel_scale(Vector2(_l0, _l1))

func _fit() -> void:
	var _l0 := get_viewport().get_visible_rect().size
	var _l1 := panel_scale(_l0.x, _l0.y) if _device_points() else (_l0.y / 800.0 if _l0.x > _l0.y else sqrt((maxf(1.0, _l0.x) / 390.0) * (maxf(1.0, _l0.y) / 844.0)))
	position = Vector2.ZERO
	scale = Vector2(_l1, _l1)
	size = _l0 / _l1
	_fit_size = _l0

func attach_nav(_l0: Callable, _l1: Dictionary = {}) -> TygaZenNav:
	var _l2 := {"theme": style, "modal": full_screen}
	_l2.merge(_l1, true)
	nav = TygaZenNav.attach(self, null, _l0, opts.get("device", nav_device), _l2)
	return nav

func close() -> void:
	var _l0 := on_close
	on_close = Callable()
	if _layer != null and is_instance_valid(_layer):
		_layer.queue_free()
	else:
		queue_free()
	if _l0.is_valid():
		_l0.call()

func _o(_l0: String, _l1: Variant = null) -> Variant:
	var _l2: Variant = opts.get(_l0)
	return _l1 if _l2 == null or (_l2 is String and _l2.is_empty() and _l1 is String) else _l2

func _os(_l0: String, _l1 := "") -> String:
	var _l2: Variant = opts.get(_l0)
	return str(_l2) if _l2 != null and str(_l2) != "" else _l1

func _c(_l0: String, _l1: Color) -> Color:
	var _l2: Variant = opts.get("colors")
	if _l2 is Dictionary and _l2.has(_l0):
		var _l3: Variant = _l2[_l0]
		if _l3 is Color:
			return _l3
		if _l3 is String and Color.html_is_valid(_l3):
			return Color.html(_l3)
	return _l1

func _display_font() -> Font:
	var _l0: Variant = opts.get("displayFont")
	return _l0 if _l0 is Font else (style.display if style != null else null)

func _body_font() -> Font:
	var _l0: Variant = opts.get("bodyFont")
	return _l0 if _l0 is Font else (style.body if style != null else null)

var _themed_now: Variant = null
var _legible: TygaZenTheme

func _palette_defaults() -> Dictionary:
	return {}

func themed() -> bool:
	if _themed_now == null:
		var _l0 := _facade()
		_themed_now = _l0 != null and (_l0.get("ThemeSet") == true or (_l0.has_method("TitleThemed") and _l0.TitleThemed())) \
			and palette_is_default(opts.get("colors"), _palette_defaults())
	return _themed_now

var look_key := ""

func _title_look() -> TygaZenTitleLook:
	var _l0 := _facade()
	return _l0.get("_look") if _l0 != null and _l0.get("_look") is TygaZenTitleLook else null

func served_look() -> TygaZenTitleTheme:
	var _l0 := _facade()
	var _l1 := _title_look()
	if _l1 == null or _l0.get("ThemeSet") == true or not palette_is_default(opts.get("colors"), _palette_defaults()):
		return null
	return _l1.served()

func _take_look(_l0: Dictionary) -> bool:
	var _l1 := _title_look()
	if _l1 == null:
		return false
	_l1.remember(TygaZenTitleTheme.from_body(_l0))
	return _facade().get("ThemeSet") != true and _l1.key() != look_key

func _restart() -> void:
	for _l0 in get_signal_list():
		for _l1 in get_signal_connection_list(_l0["name"]):
			var _l2: Callable = _l1["callable"]
			if _l2.get_object() == self:
				disconnect(_l0["name"], _l2)
	for _l3 in get_children():
		remove_child(_l3)
		_l3.queue_free()
	var _l4: Object = get_script().new()
	var _l5 := ["z", "opts", "full_screen", "on_close", "_layer", "_fit_size", "tier", "nav_device"]
	for _l6 in get_property_list():
		var _l7: String = _l6["name"]
		if int(_l6["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE and _l7 not in _l5:
			set(_l7, _l4.get(_l7))
	_l4.free()
	style = _screen_theme()
	var _l8 := _title_look()
	look_key = _l8.key() if _l8 != null else ""

static func palette_is_default(_l0: Variant, _l1: Dictionary) -> bool:
	if not (_l0 is Dictionary):
		return _l0 == null
	for _l2 in _l0:
		if not _l1.has(_l2):
			return false
		var _l3: Variant = _l0[_l2]
		var _l4: Variant = _l3 if _l3 is Color else (Color.html(_l3) if _l3 is String and Color.html_is_valid(_l3) else null)
		var _l5: Variant = _l1[_l2]
		if _l4 == null or not (_l5 is Color) or not (_l4 as Color).is_equal_approx(_l5):
			if not (_l3 is bool and _l5 is bool and _l3 == _l5):
				return false
	return true

func theme_l() -> TygaZenTheme:
	if _legible == null:
		_legible = (style if style != null else TygaZenTheme.default_theme()).legible()
	return _legible

func heading_shadow(_l0: Label) -> void:
	var _l1: Array = theme_l().shadow(Color(0, 0, 0, 0.55), Vector2(0, 1.5)) if themed() else []
	if not _l1.is_empty():
		_l0.label_settings.shadow_color = _l1[0]
		_l0.label_settings.shadow_offset = _l1[1]
		_l0.label_settings.shadow_size = 2

func pill_ink(_l0: bool) -> Array:
	return theme_l().pill_label(_l0)

const PILL_LABEL_NAME := "tz-pill-label"
const ROLE_META := "tz_role"
const GLOSS_NAME := "tz-gloss"

func themed_pill(_l0: Button, _l1: bool, _l2: float, _l3: int, _l4: float, _l5: float) -> void:
	if _l3 <= 0:
		_l3 = _l0.get_theme_font_size("font_size")
	var _l6 := _l0.get_theme_stylebox("normal")
	var _l7 := [_l6.content_margin_left, _l6.content_margin_right] if _l6 != null else [0.0, 0.0]
	var _l8 := theme_l()
	var _l9 := _l8.accent if _l1 else _l8.secondary
	var _l10 := pill_ink(_l1)
	var _l11: Color = _l10[0]
	var _l12: Color = _l10[1]
	var _l13 := TygaZenTheme.darken(_l9, 0.46) if _l8.gloss else _l8.ink
	var _l14 := _l2 / 2.0 if _l8.button_radius < 0 else _l8.button_radius
	for _l15 in ["normal", "hover", "pressed", "focus", "disabled"]:
		var _l16 := box(_l9 if _l15 != "hover" else _l9.lerp(_l11, 0.08), _l13, 2, _l14)
		_l16.content_margin_left = _l5 if _l5 >= 0.0 else _l7[0]
		_l16.content_margin_right = _l5 if _l5 >= 0.0 else _l7[1]
		_l16.content_margin_top = 0
		_l16.content_margin_bottom = 0
		_l0.add_theme_stylebox_override(_l15, _l16)
	_l0.custom_minimum_size.y = _l2
	_l0.set_meta(ROLE_META, TygaZenTheme.TypeRole.BUTTON)
	var _l17: Font = _l8.role_font(TygaZenTheme.TypeRole.BUTTON, _l8.display if _l8.display != null else _body_font())
	var _l18 := font_of(_l17, _l8.role_bold(TygaZenTheme.TypeRole.BUTTON, true), _l3)
	_l18.spacing_glyph = roundi(_l4)
	_l0.add_theme_font_override("font", _l18)
	_l0.add_theme_font_size_override("font_size", _l3)
	for _l19 in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		_l0.add_theme_color_override(_l19, _l11)
	_l0.add_theme_color_override("font_disabled_color", Color(_l11, _l11.a * 0.5))
	if _l12.a > 0.0:
		_l0.add_theme_color_override("font_outline_color", _l12)
		_l0.add_theme_constant_override("outline_size", pill_outline_size(_l3))
	_l0.text = _l0.text.to_upper()
	if not _l8.gloss:
		return
	for _l15 in ["normal", "hover", "pressed", "focus", "disabled"]:
		var _l20 := StyleBoxEmpty.new()
		_l20.content_margin_left = _l5 if _l5 >= 0.0 else _l7[0]
		_l20.content_margin_right = _l5 if _l5 >= 0.0 else _l7[1]
		_l0.add_theme_stylebox_override(_l15, _l20)
	var _l21 := TygaZenCandyPill.new()
	_l21.fill = Color(_l9, 1.0)
	_l21.radius = -1.0 if _l8.button_radius < 0 else _l8.button_radius
	_l21.reduced = _l8.reduced_motion
	_l0.add_child(_l21)
	_l0.move_child(_l21, 0)
	var _l22 := TygaZenCandyPill.label_inks(_l21.fill, _l11, _l12)
	var _l23 := Label.new()
	_l23.name = PILL_LABEL_NAME
	_l23.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l23.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l23.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l23.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var _l24 := LabelSettings.new()
	_l24.font = _l18
	_l24.font_size = _l3
	_l24.font_color = _l22[0]
	if _l22[1].a > 0.0:
		_l24.outline_color = _l22[1]
		_l24.outline_size = pill_outline_size(_l3)
	_l23.label_settings = _l24
	_l0.add_child(_l23)
	_l21.carry(_l23)
	_l0.button_down.connect(func() -> void: _l21.press(true))
	_l0.button_up.connect(func() -> void: _l21.press(false))
	_l0.mouse_entered.connect(func() -> void: _l21.set_hover(not _l0.disabled))
	_l0.mouse_exited.connect(func() -> void: _l21.set_hover(false))
	set_pill_text(_l0, _l0.text)

func candy(_l0: Button, _l1: Color, _l2: Color, _l3: float, _l4: float) -> TygaZenCandyPill:
	if not theme_l().gloss:
		return null
	_l1.a = 1.0
	var _l5: Array = TygaZenTheme.pill_ink(_l2, _l1)
	return TygaZenCandyPill.dress(_l0, _l3, _l4, _l1, _l5[0], _l5[1], opts.get("reducedMotion") == true or theme_l().reduced_motion,
		Color(0, 0, 0, 0), "")

static func styled_heading_reads(_l0: Color) -> bool:
	_l0.a = 1.0
	return maxf(TygaZenTheme.contrast(TygaZenTitleGlyphs.MID, _l0), TygaZenTheme.contrast(TygaZenTitleGlyphs.EDGE, _l0)) >= 3.0

const WRAPPED_META := "tz_kept_whole"

static func keep_whole(_l0: Control) -> void:
	_l0.set("clip_text", false)
	_l0.set("text_overrun_behavior", TextServer.OVERRUN_NO_TRIMMING)
	_l0.set("autowrap_mode", TextServer.AUTOWRAP_WORD_SMART)
	_l0.set_meta(WRAPPED_META, true)
	_l0.update_minimum_size()

static func one_line_width(_l0: Control) -> float:
	var _l1 := str(_l0.get("text"))
	var _l2: Font = null
	var _l3 := 0
	if _l0 is Label and (_l0 as Label).label_settings != null:
		_l2 = (_l0 as Label).label_settings.font
		_l3 = (_l0 as Label).label_settings.font_size
	if _l2 == null:
		_l2 = _l0.get_theme_font("font")
	if _l3 <= 0:
		_l3 = _l0.get_theme_font_size("font_size")
	return _l2.get_string_size(_l1, HORIZONTAL_ALIGNMENT_LEFT, -1, _l3).x if _l2 != null and not _l1.is_empty() else 0.0

static func wrap_when_cut(_l0: Control, _l1 := 0.0) -> void:
	_l0.set("autowrap_mode", TextServer.AUTOWRAP_OFF)
	_l0.set("clip_text", true)
	_l0.set("text_overrun_behavior", TextServer.OVERRUN_NO_TRIMMING)
	var _l2 := func() -> void:
		if not is_instance_valid(_l0) or _l0.has_meta(WRAPPED_META):
			return
		var _l3 := _l0.size.x - _l1
		var _l4 := one_line_width(_l0)
		if _l3 <= 1.0 or _l4 <= _l3 + 0.5:
			return
		keep_whole(_l0)
	_l0.resized.connect(_l2, CONNECT_DEFERRED)

const LABEL_SHARE := 0.62

static func fit_label_share(_l0: Button) -> void:
	var _l1 := func() -> void:
		if not is_instance_valid(_l0):
			return
		var _l2 := _l0.get_node_or_null(PILL_LABEL_NAME) as Label
		var _l3 := _l2.text if _l2 != null else _l0.text
		var _l4: Font = _l2.label_settings.font if _l2 != null and _l2.label_settings != null else _l0.get_theme_font("font")
		var _l5: int = _l2.label_settings.font_size if _l2 != null and _l2.label_settings != null else _l0.get_theme_font_size("font_size")
		if _l3.is_empty() or _l4 == null:
			return
		var _l6 := _l4.get_string_size(_l3, HORIZONTAL_ALIGNMENT_LEFT, -1, _l5).x
		if not (_l6 > 0.0):
			return
		for _l7 in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
			if not _l0.has_theme_stylebox_override(_l7):
				continue
			var _l8 := _l0.get_theme_stylebox(_l7)
			var _l9 := float((_l8 as StyleBoxFlat).border_width_left) if _l8 is StyleBoxFlat else 0.0
			var _l10 := ceilf((_l6 / LABEL_SHARE - _l6) / 2.0 - _l9) + _l9
			if _l10 > _l8.content_margin_left + 0.5:
				_l8.content_margin_left = _l10
				_l8.content_margin_right = _l10
			if _l7 == "normal":
				var _l11 := ceilf(_l6 + 2.0 * maxf(_l10, _l8.content_margin_left))
				if _l0.custom_minimum_size.x > 0.0 and _l11 > _l0.custom_minimum_size.x + 0.5:
					_l0.custom_minimum_size.x = _l11
	_l0.resized.connect(_l1)
	_l1.call_deferred()

static func pill_outline_size(_l0: int) -> int:
	return TygaZenCandyButton.PILL_OUTLINE_SIZE

func set_pill_text(_l0: Button, _l1: String) -> void:
	if _l0 == null:
		return
	if themed():
		_l1 = _l1.to_upper()
	var _l2 := _l0.get_node_or_null(PILL_LABEL_NAME) as Label
	if _l2 == null:
		_l0.text = _l1
		return
	_l0.text = ""
	_l2.text = _l1
	var _l3 := _l0.get_theme_stylebox("normal")
	_l0.custom_minimum_size.x = _l2.label_settings.font.get_string_size(_l1, HORIZONTAL_ALIGNMENT_LEFT, -1, _l2.label_settings.font_size).x \
		+ (_l3.content_margin_left + _l3.content_margin_right if _l3 != null else 0.0)

static func pill_text_of(_l0: Button) -> String:
	var _l1 := _l0.get_node_or_null(PILL_LABEL_NAME) as Label
	return _l1.text if _l1 != null else _l0.text

const BOLD_SPACING_EM := 0.07
const LINE_PITCH_EM := 1.2

static func font_of(_l0: Font, _l1: bool, _l2 := 0) -> FontVariation:
	var _l3 := FontVariation.new()
	if TygaZenTheme.set_face(_l3, _l0, _l1) and _l2 > 0:
		_l3.spacing_glyph = roundi(BOLD_SPACING_EM * _l2)
	return _l3

func role_bold(_l0: int, _l1: bool) -> bool:
	return (style if style != null else TygaZenTheme.default_theme()).role_bold(_l0, _l1)

func text(_l0: String, _l1: float, _l2: Color, _l3 := false, _l4: Font = null, _l5 := false, _l6 := -1) -> Label:
	var _l7 := Label.new()
	_l7.text = _l0
	_l7.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var _l8 := LabelSettings.new()
	_l8.font_size = roundi(_l1) if _l5 else style.text_size(_l1, tier)
	_l8.font_color = _l2
	if _l6 < 0:
		_l6 = TygaZenTheme.TypeRole.HEADING if _l4 != null else TygaZenTheme.TypeRole.BODY
	_l7.set_meta(ROLE_META, _l6)
	var _l9: Font = (style.role_font(_l6, _l4) if style != null else _l4) if _l4 != null else _body_font()
	_l8.font = font_of(_l9, role_bold(_l6, _l3), _l8.font_size)
	_l8.line_spacing = roundf(LINE_PITCH_EM * _l8.font_size) - _l8.font.get_height(_l8.font_size)
	_l7.label_settings = _l8
	return _l7

static func wrapped(_l0: Label, _l1 := true) -> Label:
	_l0.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if _l1:
		_l0.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return _l0

static func box(_l0: Color, _l1: Color, _l2: float, _l3: float) -> StyleBoxFlat:
	var _l4 := StyleBoxFlat.new()
	_l4.bg_color = _l0
	_l4.border_color = _l1
	_l4.set_border_width_all(roundi(_l2))
	_l4.set_corner_radius_all(roundi(_l3))
	_l4.anti_aliasing = true
	return _l4

func pill(_l0: String, _l1: Color, _l2: Color, _l3: Color, _l4: float, _l5: Callable, _l6 := 44.0,
		radius := 22.0, edge_w := 1.0) -> Button:
	var _l7 := Button.new()
	_l7.text = _l0
	_l7.focus_mode = Control.FOCUS_NONE
	_l7.custom_minimum_size = Vector2(0, _l6)
	for _l8 in ["normal", "hover", "pressed", "focus", "disabled"]:
		var _l9 := box(_l1 if _l8 != "hover" else _l1.lerp(_l2, 0.08), _l3, edge_w, radius)
		_l9.content_margin_left = 22
		_l9.content_margin_right = 22
		_l7.add_theme_stylebox_override(_l8, _l9)
	for _l10 in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		_l7.add_theme_color_override(_l10, _l2)
	_l7.add_theme_color_override("font_disabled_color", Color(_l2, _l2.a * 0.5))
	_l7.set_meta(ROLE_META, TygaZenTheme.TypeRole.BUTTON)
	_l7.add_theme_font_override("font", font_of(_body_font(), role_bold(TygaZenTheme.TypeRole.BUTTON, true),
		style.text_size(_l4, tier)))
	_l7.add_theme_font_size_override("font_size", style.text_size(_l4, tier))
	if _l5.is_valid():
		_l7.pressed.connect(_l5)
	return _l7

func _layout_table() -> Dictionary:
	return {}

func _gap(_l0: String) -> float:
	var _l1: Variant = opts.get("layout")
	if _l1 is Dictionary and (_l1 as Dictionary).has(_l0):
		return float(_l1[_l0])
	return float(_layout_table()[_l0])

static func gap(_l0: float) -> Control:
	var _l1 := Control.new()
	_l1.custom_minimum_size = Vector2(0, _l0)
	_l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return _l1

static func n0(_l0: int) -> String:
	var _l1 := str(absi(_l0))
	var _l2 := ""
	while _l1.length() > 3:
		_l2 = "," + _l1.right(3) + _l2
		_l1 = _l1.left(_l1.length() - 3)
	return ("-" if _l0 < 0 else "") + _l1 + _l2

func face_well(_l0: float, _l1: String, _l2 := false) -> Control:
	var _l3 := Panel.new()
	_l3.custom_minimum_size = Vector2(_l0, _l0)
	_l3.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_l3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var _l4 := 10.0 if _l2 else _l0 / 2.0
	_l3.add_theme_stylebox_override("panel", box(style.field, style.panel_stroke, 2, _l4))
	var _l5 := TextureRect.new()
	_l5.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_l5.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_l5.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_l5.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l5.offset_left = 2
	_l5.offset_top = 2
	_l5.offset_right = -2
	_l5.offset_bottom = -2
	_l5.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not _l2:
		var _l6 := ShaderMaterial.new()
		_l6.shader = _circle_shader()
		_l5.material = _l6
	_l3.add_child(_l5)
	if not _l1.is_empty():
		picture(_l1, _l5)
	return _l3

var _face_circle: Shader

func _circle_shader() -> Shader:
	if _face_circle == null:
		_face_circle = Shader.new()
		_face_circle.code = "shader_type canvas_item;\nvoid fragment() { if (distance(UV, vec2(0.5)) > 0.5) { discard; } }"
	return _face_circle

var _pictures: Dictionary = {}

const WANT_META := "tz_want_url"

func picture(_l0: String, _l1: TextureRect) -> void:
	if _pictures.has(_l0):
		_l1.texture = _pictures[_l0]
		return
	var _l2 := weakref(_l1)
	var _l3 := HTTPRequest.new()
	add_child(_l3)
	_l3.request_completed.connect(func(res: int, _l4: int, _l5: PackedStringArray, _l6: PackedByteArray) -> void:
		_l3.queue_free()
		if res != HTTPRequest.RESULT_SUCCESS or _l4 < 200 or _l4 >= 300:
			return
		var _l7 := TygaZenImageBytes.texture(_l6)
		if _l7 == null:
			return
		_pictures[_l0] = _l7
		var _l8: Variant = _l2.get_ref()
		if _l8 != null and str((_l8 as TextureRect).get_meta(WANT_META, _l0)) == _l0:
			(_l8 as TextureRect).texture = _l7)
	if _l3.request(_l0) != OK:
		_l3.queue_free()

func offline_chip_node(_l0: String, _l1 := "") -> Control:
	var _l2 := style.role_size(TygaZenTheme.TypeRole.CAPTION, tier)
	var _l3 := ceilf(_l2 * 1.3) + 8.0
	var _l4 := PanelContainer.new()
	if not _l1.is_empty():
		_l4.name = _l1
	_l4.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_l4.custom_minimum_size.y = _l3
	var _l5 := box(style.secondary, style.field_stroke, 1, _l3 / 2.0)
	_l5.content_margin_left = 13
	_l5.content_margin_right = 13
	_l4.add_theme_stylebox_override("panel", _l5)
	var _l6 := text(_l0, _l2, style.secondary_ink, false, null, true)
	_l6.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_l4.add_child(_l6)
	return _l4

const SKELETON_BAR_GROUP := "tz-skeleton-bar"
const SHIMMER_NAME := "tz-shimmer"
const SHIMMER_LOW := 0.35
const SHIMMER_HIGH := 0.7
const SHIMMER_HELD := 0.5
const SHIMMER_SECONDS := 1.2

static func faint(_l0: Color, _l1: float) -> Color:
	return Color(_l0.r, _l0.g, _l0.b, clampf(maxf(_l0.a, 0.25) * _l1 * 2.0, 0.0, 1.0))

static func skeleton_bar(_l0: Color, _l1: float, _l2: float, _l3: float) -> Panel:
	var _l4 := Panel.new()
	_l4.add_to_group(SKELETON_BAR_GROUP)
	_l4.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l4.custom_minimum_size = Vector2(maxf(_l1, 0.0), maxf(_l2, 0.0))
	_l4.add_theme_stylebox_override("panel", box(_l0, Color(0, 0, 0, 0), 0, _l3))
	_l4.modulate.a = SHIMMER_HELD
	return _l4

func shimmer(_l0: bool) -> void:
	if _l0:
		return
	var _l1 := get_node_or_null(SHIMMER_NAME) as _Shimmer
	if _l1 == null:
		_l1 = _Shimmer.new()
		_l1.name = SHIMMER_NAME
		add_child(_l1)
	_l1.start()

func skeleton_bars() -> Array[Control]:
	var _l0: Array[Control] = []
	for _l1 in get_tree().get_nodes_in_group(SKELETON_BAR_GROUP) if is_inside_tree() else []:
		if is_ancestor_of(_l1) and not _l1.is_queued_for_deletion():
			_l0.append(_l1)
	return _l0

class _Shimmer extends Node:
	var _t0 := 0

	func start() -> void:
		if not is_processing():
			_t0 = Time.get_ticks_msec()
		set_process(true)

	func _process(_l0: float) -> void:
		var _l1 := get_parent() as TygaZenSdkView
		var _l2 := _l1.skeleton_bars() if _l1 != null else []
		if _l2.is_empty():
			set_process(false)
			return
		var _l3 := 0.5 - 0.5 * cos((Time.get_ticks_msec() - _t0) / 1000.0 / TygaZenSdkView.SHIMMER_SECONDS * TAU)
		var _l4 := lerpf(TygaZenSdkView.SHIMMER_LOW, TygaZenSdkView.SHIMMER_HIGH, _l3)
		for _l5 in _l2:
			_l5.modulate.a = _l4

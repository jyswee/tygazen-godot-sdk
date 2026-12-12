class_name TygaZenSdkView
extends Control

var z: Node
var opts: Dictionary = {}
var style: TygaZenTheme
var tier := TygaZenTheme.TextTier.DESKTOP
var full_screen := false
var on_close: Callable = Callable()
var _layer: CanvasLayer
var _fit_size := Vector2.ZERO

static func host(_l0: TygaZenSdkView, _l1: Node, _l2: String) -> TygaZenSdkView:
	var _l3 := CanvasLayer.new()
	_l3.name = _l2
	_l3.layer = 100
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
	var _l0 := _facade()
	style = _l0.Style if _l0 != null and _l0.get("Style") != null else TygaZenTheme.default_theme()
	if full_screen:
		mouse_filter = Control.MOUSE_FILTER_STOP
		get_viewport().size_changed.connect(_fit)
		_fit()
	else:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var _l1 := get_viewport().get_visible_rect().size
	tier = tier_now(_l1) if _device_points() else \
		TygaZenTheme.text_tier_for(roundi(_l1.x), roundi(_l1.y), DisplayServer.screen_get_dpi(), OS.has_feature("mobile"))

func _device_points() -> bool:
	return false

static func tier_now(_l0: Vector2) -> int:
	var _l1 := _l0
	if TygaZenWizardScreen.device_override.is_empty() and device_mobile():
		var _l2 := Vector2(DisplayServer.window_get_size())
		if _l2.x > 0.0 and _l2.y > 0.0:
			_l1 = _l2
	return TygaZenTheme.text_tier_for(roundi(_l1.x), roundi(_l1.y), device_dpi(), device_mobile())

static func device_dpi() -> float:
	var _l0: Array = TygaZenWizardScreen.device_override
	return float(_l0[0]) if _l0.size() == 2 else float(DisplayServer.screen_get_dpi())

static func device_mobile() -> bool:
	var _l0: Array = TygaZenWizardScreen.device_override
	return bool(_l0[1]) if _l0.size() == 2 else OS.has_feature("mobile")

static func panel_scale(_l0: float, _l1: float) -> float:
	_l0 = maxf(1.0, _l0)
	_l1 = maxf(1.0, _l1)
	if device_mobile() and device_dpi() > 0.0:
		var _l2 := 1.0
		if TygaZenWizardScreen.device_override.is_empty():
			var _l3 := Vector2(DisplayServer.window_get_size())
			if _l3.x > 0.0:
				_l2 = _l3.x / _l0
		return device_dpi() / 160.0 / _l2
	return _l1 / 800.0 if _l0 > _l1 else sqrt((_l0 / 390.0) * (_l1 / 844.0))

func _fit() -> void:
	var _l0 := get_viewport().get_visible_rect().size
	var _l1 := panel_scale(_l0.x, _l0.y) if _device_points() else (_l0.y / 800.0 if _l0.x > _l0.y else sqrt((maxf(1.0, _l0.x) / 390.0) * (maxf(1.0, _l0.y) / 844.0)))
	position = Vector2.ZERO
	scale = Vector2(_l1, _l1)
	size = _l0 / _l1
	_fit_size = _l0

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

const BOLD_SPACING_EM := 0.07
const LINE_PITCH_EM := 1.2

static func font_of(_l0: Font, _l1: bool, _l2 := 0) -> FontVariation:
	var _l3 := FontVariation.new()
	_l3.base_font = _l0 if _l0 != null else ThemeDB.fallback_font
	if _l1:
		_l3.variation_embolden = 0.6
		if _l2 > 0:
			_l3.spacing_glyph = roundi(BOLD_SPACING_EM * _l2)
	return _l3

func text(_l0: String, _l1: float, _l2: Color, _l3 := false, _l4: Font = null, _l5 := false) -> Label:
	var _l6 := Label.new()
	_l6.text = _l0
	_l6.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var _l7 := LabelSettings.new()
	_l7.font_size = roundi(_l1) if _l5 else style.text_size(_l1, tier)
	_l7.font_color = _l2
	_l7.font = font_of(_l4 if _l4 != null else _body_font(), _l3, _l7.font_size)
	_l7.line_spacing = roundf(LINE_PITCH_EM * _l7.font_size) - _l7.font.get_height(_l7.font_size)
	_l6.label_settings = _l7
	return _l6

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
	_l7.add_theme_font_override("font", font_of(_body_font(), true, style.text_size(_l4, tier)))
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
		var _l7 := Image.new()
		var _l8 := _l7.load_png_from_buffer(_l6)
		if _l8 != OK:
			_l8 = _l7.load_jpg_from_buffer(_l6)
		if _l8 != OK:
			_l8 = _l7.load_webp_from_buffer(_l6)
		if _l8 != OK:
			return
		var _l9 := ImageTexture.create_from_image(_l7)
		_pictures[_l0] = _l9
		var _l10: Variant = _l2.get_ref()
		if _l10 != null:
			(_l10 as TextureRect).texture = _l9)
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

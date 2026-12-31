class_name TygaZenCoverCard
extends TygaZenSdkView

const CARD_NAME := "tz-cover-card"
const BANNER_NAME := "tz-cover-banner"
const EDIT_NAME := "tz-cover-edit"
const FACE_NAME := "tz-cover-face"
const HANDLE_NAME := "tz-cover-handle"
const LINE_NAME := "tz-cover-line"
const BODY_NAME := "tz-cover-card-body"
const TEXT_NAME := "tz-cover-card-text"
const DROP_NAME := "tz-cover-face-drop"
const PICTURE_NAME := "tz-cover-picture"
const EDIT_SIZE := 44.0
const EDIT_INSET := 8.0
var pictures := true
var cover: Variant = null
var _panel: PanelContainer
var _banner: Control
var _picture: TextureRect
var _editor: TygaZenCoverPicker
var _default: Control

static func build(_l0: Control, _l1: Dictionary = {}, _l2: Node = null, _l3 := true) -> TygaZenCoverCard:
	var _l4 := TygaZenCoverCard.new()
	_l4.z = _l2
	_l4.opts = _l1
	_l4.pictures = _l3
	_l4.cover = _l1.get("cover")
	if _l0 != null:
		_l0.add_child(_l4)
	return _l4

func _enter_tree() -> void:
	super._enter_tree()
	var _l0: Variant = opts.get("theme")
	style = (_l0 if _l0 is TygaZenTheme else style).legible()
	size_flags_horizontal = Control.SIZE_EXPAND_FILL

func _ready() -> void:
	name = CARD_NAME
	mouse_filter = Control.MOUSE_FILTER_PASS
	_compose()
	resized.connect(_fit_card)
	_panel.minimum_size_changed.connect(_fit_card)
	_fit_card()

func cover_id() -> String:
	return str(cover["id"]) if cover is Dictionary and cover.get("id") is String else ""

func set_cover(_l0: Variant) -> void:
	cover = _l0
	if _picture == null:
		return
	_picture.texture = null
	_load_banner()

func _default_banner(_l0: float) -> Control:
	var _l1 := Control.new()
	_l1.name = TygaZenCoverPicker.DEFAULT_COVER_NAME
	_l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l1.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l1.material = TygaZenCoverPicker.round_material(_l0, true)
	_l1.resized.connect(func() -> void: TygaZenCoverPicker.round_size(_l1))
	var _l2 := 2166136261
	var _l3 := str(opts.get("handle")) if opts.get("handle") is String and not (opts["handle"] as String).is_empty() else "tygazen"
	for _l4 in _l3.to_utf32_buffer().to_int32_array():
		_l2 = ((_l2 ^ _l4) * 16777619) & 0xFFFFFFFF
	var _l5 := style.accent.lerp(Color.BLACK, 0.45)
	var _l6 := style.accent.lerp(style.panel, 0.55)
	var _l7 := style.panel.lerp(style.accent, 0.30)
	var _l8 := style.panel.lerp(Color.BLACK, 0.25)
	_l5.a = 1.0
	_l6.a = 1.0
	_l7.a = 1.0
	_l8.a = 1.0
	_l1.draw.connect(func() -> void:
		var _l9 := _l1.size.x
		var _l10 := _l1.size.y
		if _l9 <= 0.0 or _l10 <= 0.0:
			return
		_l1.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(_l9, 0), Vector2(_l9, _l10), Vector2(0, _l10)]),
			PackedColorArray([_l5, _l5, _l6, _l6]))
		var _l11 := maxf(4.0, roundf(_l10 / 12.0))
		var _l12 := _l2
		for _l13 in ceili(_l9 / _l11):
			_l12 = (_l12 * 1664525 + 1013904223) & 0xFFFFFFFF
			var _l14 := 3 + ((_l12 >> 24) % 4)
			var _l15 := 1 + ((_l12 >> 16) % 3)
			var _l16 := _l13 * _l11
			var _l17 := minf(_l9, _l16 + _l11)
			_l1.draw_rect(Rect2(_l16, _l10 - _l14 * _l11, _l17 - _l16, _l14 * _l11), _l7)
			_l1.draw_rect(Rect2(_l16, _l10 - _l15 * _l11, _l17 - _l16, _l15 * _l11), _l8))
	return _l1

static func initial_ink(_l0: TygaZenTheme) -> Color:
	if TygaZenTheme.contrast(_l0.accent_ink, _l0.accent) >= 4.5:
		return _l0.accent_ink
	return Color.WHITE if TygaZenTheme.contrast(Color.WHITE, _l0.accent) >= TygaZenTheme.contrast(Color.BLACK, _l0.accent) else Color.BLACK

func face_size() -> float:
	return 56.0 if tier == TygaZenTheme.TextTier.PHONE else 72.0

func banner() -> Control:
	return _banner

func _compose() -> void:
	var _l0 := style.panel_stroke_width
	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	_panel.clip_contents = true
	_panel.add_theme_stylebox_override("panel", box(style.panel, style.panel_stroke, _l0, style.panel_radius))
	var _l1 := _panel.get_theme_stylebox("panel") as StyleBoxFlat
	_l1.content_margin_left = roundi(_l0)
	_l1.content_margin_right = roundi(_l0)
	_l1.content_margin_top = roundi(_l0)
	_l1.content_margin_bottom = roundi(_l0)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	add_child(_panel)
	var _l2 := VBoxContainer.new()
	_l2.add_theme_constant_override("separation", 0)
	_l2.mouse_filter = Control.MOUSE_FILTER_PASS
	_panel.add_child(_l2)

	_banner = Control.new()
	_banner.name = BANNER_NAME
	_banner.mouse_filter = Control.MOUSE_FILTER_PASS
	_banner.custom_minimum_size.y = 120
	_l2.add_child(_banner)
	var _l3 := maxf(0.0, style.panel_radius - _l0)
	var _l4 := Panel.new()
	_l4.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var _l5 := box(style.field, Color(0, 0, 0, 0), 0, 0)
	_l5.corner_radius_top_left = roundi(_l3)
	_l5.corner_radius_top_right = roundi(_l3)
	_l4.add_theme_stylebox_override("panel", _l5)
	_l4.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_banner.add_child(_l4)
	_default = _default_banner(_l3)
	_banner.add_child(_default)
	_picture = TextureRect.new()
	_picture.name = PICTURE_NAME
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_picture.material = TygaZenCoverPicker.round_material(_l3, true)
	_picture.resized.connect(func() -> void: TygaZenCoverPicker.round_size(_picture))
	_banner.add_child(_picture)
	var _l6 := ColorRect.new()
	_l6.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l6.color = style.panel_stroke
	_l6.anchor_top = 1.0
	_l6.anchor_bottom = 1.0
	_l6.anchor_right = 1.0
	_l6.offset_top = -_l0
	_banner.add_child(_l6)
	if opts.get("own") == true:
		_banner.add_child(_pencil())

	var _l7 := face_size()
	var _l8 := tier == TygaZenTheme.TextTier.PHONE
	var _l9 := 16.0 if _l8 else 24.0
	var _l10 := 0.59 if _l8 else 0.53
	var _l11 := 2 if _l8 else 4
	var _l12 := MarginContainer.new()
	_l12.name = BODY_NAME
	_l12.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l12.add_theme_constant_override("margin_left", int(_l9))
	_l12.add_theme_constant_override("margin_right", int(_l9))
	_l12.add_theme_constant_override("margin_top", 8)
	_l12.add_theme_constant_override("margin_bottom", int(_l9))
	_l12.custom_minimum_size.y = _l7 * (1.0 - _l10) + _l9
	_l2.add_child(_l12)
	var _l13 := HBoxContainer.new()
	_l13.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l13.add_theme_constant_override("separation", 12)
	_l13.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_l12.add_child(_l13)
	var _l14 := Control.new()
	_l14.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l14.custom_minimum_size = Vector2(_l7, 0)
	_l14.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_l13.add_child(_l14)
	var _l15 := Control.new()
	_l15.name = DROP_NAME
	_l15.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l15.position = Vector2(0, -8.0 - _l7 * _l10)
	_l15.size = Vector2(_l7, _l7)
	_l15.draw.connect(func() -> void:
		for _l16 in 3:
			var _l17 := 2.0 * _l16
			_l15.draw_circle(Vector2(_l7 / 2.0, _l7 / 2.0 + 4.0), _l7 / 2.0 + _l17, Color(0, 0, 0, 0.11), true, -1.0, true))
	_l14.add_child(_l15)
	var _l18 := face_well(_l7, str(opts.get("avatarUrl", "")) if pictures and opts.get("avatarUrl") is String else "")
	_l18.name = FACE_NAME
	(_l18.get_theme_stylebox("panel") as StyleBoxFlat).set_border_width_all(_l11)
	(_l18.get_theme_stylebox("panel") as StyleBoxFlat).border_color = Color(style.panel, 1.0)
	(_l18.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = style.accent
	_l18.position = Vector2(0, -8.0 - _l7 * _l10)
	_l18.size = Vector2(_l7, _l7)
	var _l19 := text(TygaZenFoundersWall.initial(str(opts.get("handle")) if opts.get("handle") is String else ""),
		style.role_size(TygaZenTheme.TypeRole.HEADING, tier), initial_ink(style), true, null, true, TygaZenTheme.TypeRole.HEADING)
	_l19.name = TygaZenCoverPicker.INITIAL_NAME
	_l19.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l19.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_l19.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l18.add_child(_l19)
	_l18.move_child(_l19, 0)
	for _l20 in _l18.get_children():
		if _l20 is TextureRect:
			var _l21 := _l20 as TextureRect
			_l21.draw.connect(func() -> void:
				if _l21.texture != null and is_instance_valid(_l19) and not _l19.is_queued_for_deletion():
					_l19.queue_free())
	_l14.add_child(_l18)
	var _l22 := VBoxContainer.new()
	_l22.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l22.add_theme_constant_override("separation", 0)
	_l22.name = TEXT_NAME
	_l22.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l13.add_child(_l22)
	var _l23: Font = style.role_font(TygaZenTheme.TypeRole.HEADING, style.display if style.display != null else style.body)
	var _l24 := text(str(opts.get("handle", "")) if opts.get("handle") is String else "",
		style.role_size(TygaZenTheme.TypeRole.HEADING, tier), style.ink, true, _l23, true, TygaZenTheme.TypeRole.HEADING)
	_l24.name = HANDLE_NAME
	wrap_when_cut(_l24)
	_l22.add_child(_l24)
	if opts.get("line") is String and not (opts["line"] as String).is_empty():
		var _l25 := wrapped(text(opts["line"], style.role_size(TygaZenTheme.TypeRole.CAPTION, tier), style.muted, false, null,
			true, TygaZenTheme.TypeRole.CAPTION), false)
		_l25.name = LINE_NAME
		_l22.add_child(_l25)
	_load_banner()

func _pencil() -> Button:
	var _l0 := Button.new()
	_l0.name = EDIT_NAME
	_l0.tooltip_text = TygaZenCoverPicker.EDIT
	_l0.focus_mode = Control.FOCUS_ALL
	_l0.custom_minimum_size = Vector2(EDIT_SIZE, EDIT_SIZE)
	for _l1 in ["normal", "hover", "pressed", "focus", "disabled"]:
		_l0.add_theme_stylebox_override(_l1, box(style.secondary, style.panel_stroke, 2, EDIT_SIZE / 2.0))
	_l0.anchor_left = 1.0
	_l0.anchor_right = 1.0
	_l0.offset_left = -(EDIT_INSET + EDIT_SIZE)
	_l0.offset_right = -EDIT_INSET
	_l0.offset_top = EDIT_INSET
	_l0.offset_bottom = EDIT_INSET + EDIT_SIZE
	var _l2 := style.secondary_ink
	_l0.draw.connect(func() -> void:
		var _l3 := _l0.size
		var _l4 := Vector2(_l3.x * 0.36, _l3.y * 0.64)
		var _l5 := Vector2(_l3.x * 0.68, _l3.y * 0.32)
		_l0.draw_line(_l4, _l5, _l2, 5.0, true)
		_l0.draw_colored_polygon(PackedVector2Array([Vector2(_l3.x * 0.27, _l3.y * 0.73), Vector2(_l3.x * 0.31, _l3.y * 0.59),
			Vector2(_l3.x * 0.41, _l3.y * 0.69)]), _l2)
		_l0.draw_line(Vector2(_l3.x * 0.27, _l3.y * 0.77), Vector2(_l3.x * 0.73, _l3.y * 0.77), _l2, 2.0, true))
	_l0.pressed.connect(open_editor)
	return _l0

func open_editor() -> void:
	var _l0: Variant = opts.get("edit")
	if _l0 is Callable and (_l0 as Callable).is_valid():
		(_l0 as Callable).call()
		return
	if _editor != null and is_instance_valid(_editor):
		return
	var _l1 := {"theme": opts.get("theme"), "personaKey": opts.get("personaKey"), "handle": opts.get("handle"),
		"line": opts.get("line"), "avatarUrl": opts.get("avatarUrl"), "current": cover,
		"onChange": func(cv: Variant) -> void:
			if is_instance_valid(self):
				set_cover(cv)
			var _l2: Variant = opts.get("onChange")
			if _l2 is Callable and (_l2 as Callable).is_valid():
				(_l2 as Callable).call(cv)}
	for _l3 in ["device", "fixtureCatalogue", "fixtureCurrent", "fixtureSave"]:
		if opts.has(_l3):
			_l1[_l3] = opts[_l3]
	_editor = TygaZenCoverPicker.show_editor(_facade(), Callable(), _l1, pictures)

func _load_banner() -> void:
	if _picture == null:
		return
	if _default != null:
		_default.visible = not (cover is Dictionary)
	var _l0 := TygaZenCovers.url_for(cover, get_viewport().get_visible_rect().size.x if is_inside_tree() else 1344.0) \
		if cover is Dictionary else ""
	_picture.set_meta(WANT_META, _l0)
	if pictures and not _l0.is_empty():
		picture(_l0, _picture)

func _fit_card() -> void:
	if _panel == null:
		return
	var _l0 := style.panel_stroke_width
	var _l1 := maxf(0.0, size.x - 2.0 * _l0)
	var _l2 := roundf(_l1 / 6.0)
	if absf(_banner.custom_minimum_size.y - _l2) > 0.5 and _l1 > 0.0:
		_banner.custom_minimum_size.y = _l2
	var _l3 := _panel.get_combined_minimum_size().y
	_panel.offset_top = 0.0
	_panel.offset_bottom = _l3
	if absf(custom_minimum_size.y - _l3) > 0.5:
		custom_minimum_size.y = _l3

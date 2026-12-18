class_name TygaZenFoundersWall
extends TygaZenSdkView

const ROOT_NAME := "tz-founders-wall"
const GRID_NAME := "tz-founders-grid"
const COUNT_NAME := "tz-founders-count"
const MORE_NAME := "tz-founders-more"
const CTA_NAME := "tz-founders-cta"
const CLOSE_NAME := "tz-founders-close"
const SCROLL_NAME := "tz-founders-scroll"
const CARD_CLASS := "tz-founders-card"
const HANDLE_CLASS := "tz-founders-handle"
const SINCE_CLASS := "tz-founders-since"
const TIER_CLASS := "tz-founders-tier"
const WORDS := ["no", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve",
	"thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen", "twenty"]
const MONTHS := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
const LAYOUT := {
	"bar_side": 16, "bar_top": 12, "bar_bottom": 4,
	"top": 17, "top_built_in": 24, "side": 16, "bottom": 32,
	"kicker_title": 16, "title_sub": 19, "sub_count": 40, "count_noun": 10, "noun_panel": 21, "more": 14, "cta": 26,
	"panel_pad": 14, "phone_panel_pad": 6,
	"card_top": 21, "face_handle": 10, "handle_when": 9, "when_tier": 15, "card_bottom": 17,
	"number_left": 6, "number_top": 4,
	"card_pad": 4, "handle_room": 4, "min_card": 112, "gap": 10,
	"handle_inset": 8, "bold_overhang": 2,
	"handle_pad": 4, "phone_handle_pad": 2,
	"phone_grid": 400, "phone_gap": 6, "phone_pad": 0, "phone_room": 2,
}
const CIRCLE := "shader_type canvas_item;\nvoid fragment() { if (distance(UV, vec2(0.5)) > 0.5) { discard; } }"

var grid: GridContainer
var message_box: VBoxContainer
var cta_box: VBoxContainer
var count_label: Label
var count_noun: Label
var cta_note: Label
var more_button: Button
var cta_button: Button
var close_button: Button
var scroll: ScrollContainer
var wall_panel: PanelContainer
var cursor := ""
var shown := 0
var loading := false
var grid_width := 0.0
var columns := 3
var card_width := 0.0
var _col: VBoxContainer
var _pad_box: MarginContainer
var _sub: Label
var _circle: Shader
var _bar: MarginContainer
var _inner: VBoxContainer
var _last_size_key := ""

static func show_wall(_l0: Node, _l1: Dictionary = {}, _l2: Callable = Callable()) -> TygaZenFoundersWall:
	var _l3 := TygaZenFoundersWall.new()
	_l3.z = _l0
	_l3.opts = _l1
	_l3.on_close = _l2
	return host(_l3, _l0 if _l0 != null else (Engine.get_main_loop() as SceneTree).root, "TygaZenFoundersWall") as TygaZenFoundersWall

static func build(_l0: Control, _l1: Dictionary = {}, _l2: Node = null) -> TygaZenFoundersWall:
	var _l3 := TygaZenFoundersWall.new()
	_l3.z = _l2
	_l3.opts = _l1
	_l0.add_child(_l3)
	return _l3

func _device_points() -> bool:
	return true

func _show_close() -> bool:
	return full_screen and opts.get("showClose") != false

func _name() -> String:
	return _os("titleName", "this game")

func _noun() -> String:
	return _os("noun", "Founder")

var _words: TygaZenTitleCopy
var _served_copy: Variant = null
var _kicker: Label
var _title: Label
var _cta_closed := false

func words() -> TygaZenTitleCopy:
	if _words == null:
		_words = TygaZenTitleCopy.founders(_os("titleName"), _noun(), _served_copy, style.words if style != null else Callable())
	return _words

func _put_words() -> void:
	if _kicker == null:
		return
	var _l0 := words()
	_kicker.text = _l0.line("kicker", opts.get("kicker"), true)
	_title.text = _l0.line("title", opts.get("title"))
	_sub.text = _l0.line("sub", opts.get("sub"))
	_pill_text(more_button, _l0.line("more", opts.get("more")))
	_pill_text(cta_button, _l0.line("cta", opts.get("cta")))
	if cta_note != null:
		cta_note.text = _l0.line("closed", opts.get("closed")) if _cta_closed else _l0.line("ctaNote", opts.get("ctaNote"))
	if is_inside_tree() and size.x > 0.0:
		_fit_kicker(maxf(100.0, size.x - 2.0 * _gap("side") - _frame_inset()))

func _pill_text(_l0: Button, _l1: String) -> void:
	set_pill_text(_l0, _l1)

const PALETTE := {
	"background": Color(0x14 / 255.0, 0x16 / 255.0, 0x1B / 255.0), "panel": Color(1, 1, 1, 0.07), "line": Color(1, 1, 1, 0.18),
	"card": Color(1, 1, 1, 0.05), "cardLine": Color(1, 1, 1, 0.10), "text": Color(0xF4 / 255.0, 0xF6 / 255.0, 0xFA / 255.0),
	"dim": Color(0xA9 / 255.0, 0xB1 / 255.0, 0xC2 / 255.0), "accent": Color(0xFF / 255.0, 0xD2 / 255.0, 0x3F / 255.0),
	"accent2": Color(0xA6 / 255.0, 0xF3 / 255.0, 0x4A / 255.0),
}
const FRAME_NAME := "tz-founders-frame"
const PANEL_NAME := "tz-founders-panel"
var _from_theme: Dictionary = {}

func _palette_defaults() -> Dictionary:
	return PALETTE

func _pc(_l0: String) -> Color:
	if themed():
		if _from_theme.is_empty():
			_from_theme = from_theme(theme_l())
		return _from_theme[_l0]
	return _c(_l0, PALETTE[_l0])

static func from_theme(_l0: TygaZenTheme) -> Dictionary:
	var _l1 := TygaZenTheme.readable(_l0.heading, 4.5, [_l0.panel, _l0.cell_bg])
	var _l2: Variant = _l0.try_opaque_page()
	return {
		"background": PALETTE["background"] if _l2 == null else _l2,
		"panel": _l0.field, "line": _l0.field_stroke, "card": _l0.cell_bg, "cardLine": _l0.cell_stroke,
		"text": TygaZenTheme.readable(_l0.ink, 4.5, [_l0.cell_bg, _l0.panel]),
		"dim": TygaZenTheme.readable(_l0.muted, 4.5, [_l0.panel, _l0.field, _l0.cell_bg]),
		"accent": _l1, "accent2": _l1,
	}

func _frame_inset() -> float:
	if not themed():
		return 0.0
	var _l0 := theme_l()
	var _l1 := tier == TygaZenTheme.TextTier.PHONE
	var _l2 := TygaZenThemeSlot.is_set(_l0.panel_frame)
	var _l3 := (0.0 if _l2 else 8.0) if _l1 else 24.0
	var _l4 := float(_l0.panel_frame.border_left + _l0.panel_frame.border_right) if _l2 else 0.0
	var _l5 := 2.0 * _l3 + _l4
	if _l1:
		_l5 += maxf(0.0, _l0.shadow_offset) - 2.0 * (_gap("side") - 8.0)
	return _l5

func _fit_kicker(_l0: float) -> void:
	if _kicker == null or not themed():
		return
	var _l1 := _l0 - 24.0 - 2.0
	var _l2 := _kicker.label_settings
	var _l3 := _l2.font.get_string_size(_kicker.text, HORIZONTAL_ALIGNMENT_LEFT, -1, _l2.font_size).x
	if _l3 > _l1:
		_kicker.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_kicker.custom_minimum_size.x = _l1
	else:
		_kicker.autowrap_mode = TextServer.AUTOWRAP_OFF
		_kicker.custom_minimum_size.x = 0.0

func _cell_radius() -> float:
	return 8.0 if theme_l().panel_radius > 0.0 else 0.0

func _card_radius() -> float:
	return _cell_radius() if themed() else 14.0

func _pill(_l0: String, _l1: Color, _l2: Color, _l3: Color, _l4: float, _l5: Callable, _l6: bool) -> Button:
	var _l7 := pill(_l0, _l1, _l2, _l3, _l4, _l5)
	if themed():
		themed_pill(_l7, _l6, maxf(44.0, theme_l().button_height), theme_l().role_size(TygaZenTheme.TypeRole.BUTTON, tier), 1.5, 22.0, true)
	return _l7

func _frame(_l0: VBoxContainer, _l1: MarginContainer) -> VBoxContainer:
	var _l2 := theme_l()
	var _l3 := tier == TygaZenTheme.TextTier.PHONE
	var _l4 := maxf(0.0, _l2.shadow_offset)
	if _l3:
		_l1.add_theme_constant_override("margin_left", 8)
		_l1.add_theme_constant_override("margin_right", 8)
	var _l5 := MarginContainer.new()
	_l5.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l5.add_theme_constant_override("margin_bottom", roundi(_l4))
	_l5.add_theme_constant_override("margin_right", roundi(_l4) if _l3 else 0)
	if _l4 > 0.0:
		var _l6 := box(_l2.panel_shadow, Color(0, 0, 0, 0), 0, _l2.panel_radius)
		_l5.draw.connect(func() -> void:
			_l5.draw_style_box(_l6, Rect2(Vector2(_l4, _l4), _l5.size - Vector2(_l4, _l4) - Vector2(0 if _l3 else _l4, 0))))
	_l0.add_child(_l5)
	var _l7 := PanelContainer.new()
	_l7.name = FRAME_NAME
	var _l8 := box(_l2.panel, _l2.panel_stroke, _l2.panel_stroke_width, _l2.panel_radius)
	_l7.add_theme_stylebox_override("panel", _l8)
	var _l9 := TygaZenThemeSlot.is_set(_l2.panel_frame)
	var _l10 := (0.0 if _l9 else 8.0) if _l3 else 24.0
	var _l11 := TygaZenThemeSlot.apply(_l7, _l2.panel_frame, false)
	var _l12: StyleBox = _l7.get_theme_stylebox("panel")
	var _l13 := _l2.panel_frame
	_l12.content_margin_left = _l10 + (_l13.border_left if _l11 else 0)
	_l12.content_margin_right = _l10 + (_l13.border_right if _l11 else 0)
	_l12.content_margin_top = _l10 + (_l13.border_top if _l11 else 0)
	_l12.content_margin_bottom = _l10 + (_l13.border_bottom if _l11 else 0)
	_l5.add_child(_l7)
	var _l14 := VBoxContainer.new()
	_l14.add_theme_constant_override("separation", 0)
	_l7.add_child(_l14)
	return _l14

func _ready() -> void:
	_build()
	_load(true)

func _build() -> void:
	name = ROOT_NAME
	_circle = Shader.new()
	_circle.code = CIRCLE
	var _l0 := ColorRect.new()
	_l0.color = Color(_pc("background"), 1.0)
	_l0.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l0.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_l0)
	var _l1 := Control.new()
	_l1.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l1.draw.connect(func() -> void: _vignette(_l1))
	_l1.resized.connect(_l1.queue_redraw)
	add_child(_l1)
	var _l2 := VBoxContainer.new()
	_l2.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l2.add_theme_constant_override("separation", 0)
	add_child(_l2)
	if _show_close():
		_bar = MarginContainer.new()
		_l2.add_child(_bar)
		close_button = _pill(_os("close", "Close"), _pc("card"), _pc("text"), _pc("line"), 15, close, false)
		close_button.name = CLOSE_NAME
		close_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_bar.add_child(close_button)
		_safe_bar()
	scroll = ScrollContainer.new()
	scroll.name = SCROLL_NAME
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_l2.add_child(scroll)
	var _l3 := MarginContainer.new()
	_l3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l3.add_theme_constant_override("margin_left", int(_gap("side")))
	_l3.add_theme_constant_override("margin_right", int(_gap("side")))
	_l3.add_theme_constant_override("margin_top", int(_gap("top") if _show_close() else _gap("top_built_in")))
	_l3.add_theme_constant_override("margin_bottom", int(_gap("bottom")))
	scroll.add_child(_l3)
	_col = VBoxContainer.new()
	_col.add_theme_constant_override("separation", 0)
	_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l3.add_child(_col)
	_pad_box = _l3
	if themed():
		_col = _frame(_col, _l3)
	resized.connect(_width_changed)
	resized.connect(_safe_bar)
	_compose()
	_width_changed()
	var _l4 := Color(_pc("background"), 1.0)
	attach_nav(func() -> void:
		if full_screen:
			close(), {"autofocus": full_screen, "surfaces": [_l4, theme_l().panel] if themed() else [_l4]})

func _redraw() -> void:
	_restart()
	_build()
	_skeleton()

func _safe_bar() -> void:
	if _bar == null:
		return
	var _l0 := 0.0
	var _l1 := 0.0
	if OS.has_feature("mobile"):
		var _l2 := Vector2(DisplayServer.window_get_size())
		var _l3 := Rect2(DisplayServer.get_display_safe_area())
		if _l2.x > 0 and _l2.y > 0 and _l3.has_area():
			_l0 = maxf(0.0, _l3.position.y / _l2.y * size.y)
			_l1 = maxf(0.0, _l3.position.x / _l2.x * size.x)
	_bar.add_theme_constant_override("margin_left", int(_gap("bar_side") + _l1))
	_bar.add_theme_constant_override("margin_right", int(_gap("bar_side")))
	_bar.add_theme_constant_override("margin_top", int(_gap("bar_top") + _l0))
	_bar.add_theme_constant_override("margin_bottom", int(_gap("bar_bottom")))

func _vignette(_l0: Control) -> void:
	var _l1 := _l0.size.x
	var _l2 := _l0.size.y
	if _l1 <= 0.0 or _l2 <= 0.0:
		return
	var _l3 := minf(220.0, _l2 * 0.28)
	var _l4 := Color(0, 0, 0, 0.28)
	var _l5 := Color(0, 0, 0, 0)
	_l0.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(_l1, 0), Vector2(_l1, _l3), Vector2(0, _l3)]),
		PackedColorArray([_l4, _l4, _l5, _l5]))
	_l0.draw_polygon(PackedVector2Array([Vector2(0, _l2 - _l3), Vector2(_l1, _l2 - _l3), Vector2(_l1, _l2), Vector2(0, _l2)]),
		PackedColorArray([_l5, _l5, _l4, _l4]))

func _width_changed() -> void:
	if _col == null:
		return
	var _l0 := maxf(100.0, size.x - 2.0 * _gap("side") - _frame_inset())
	if _sub != null:
		_sub.custom_minimum_size.x = minf(600.0, _l0)
	_fit_kicker(_l0)
	if cta_note != null:
		cta_note.custom_minimum_size.x = minf(560.0, _l0)
	var _l1 := 0.0 if themed() else 4.0
	var _l2 := _l0 - _l1 - 2.0 * _gap("panel_pad")
	if _l2 < _gap("phone_grid"):
		_l2 = _l0 - _l1 - 2.0 * _gap("phone_panel_pad")
	if absf(_l2 - grid_width) > 0.5:
		grid_width = _l2
		_size_cards()

func _compose() -> void:
	var _l0 := _pc("accent")
	var _l1 := _pc("accent2")
	var _l2 := _pc("dim")
	var _l3 := VBoxContainer.new()
	_l3.alignment = BoxContainer.ALIGNMENT_CENTER
	_l3.add_theme_constant_override("separation", 0)
	_col.add_child(_l3)
	var _l4 := text("", 11, _l1, true, null, false, TygaZenTheme.TypeRole.CAPTION)
	_kicker = _l4
	var _l5 := PanelContainer.new()
	var _l6 := box(Color(0, 0, 0, 0), _l1, 1, 12)
	_l6.content_margin_left = 12
	_l6.content_margin_right = 12
	_l6.content_margin_top = 4
	_l6.content_margin_bottom = 4
	_l5.add_theme_stylebox_override("panel", _l6)
	_l5.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_l5.add_child(_l4)
	_l3.add_child(_l5)
	_l3.add_child(gap(_gap("kicker_title")))
	var _l7 := wrapped(text("", 34, _l0, true, _display_font(), false, TygaZenTheme.TypeRole.TITLE))
	_title = _l7
	heading_shadow(_l7)
	_l4.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l3.add_child(_l7)
	_l3.add_child(gap(_gap("title_sub")))
	var _l8 := wrapped(text("", 15, _l2))
	_sub = _l8
	var _l9 := CenterContainer.new()
	_l9.add_child(_l8)
	_l3.add_child(_l9)
	_col.add_child(gap(_gap("sub_count")))
	count_label = text("…", 26, _l1, true, _display_font())
	count_label.name = COUNT_NAME
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading_shadow(count_label)
	_col.add_child(count_label)
	_col.add_child(gap(_gap("count_noun")))
	count_noun = text(words().line("many", null, true), 11, _l2, false, null, false, TygaZenTheme.TypeRole.CAPTION)
	count_noun.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_col.add_child(count_noun)
	_col.add_child(gap(_gap("noun_panel")))
	wall_panel = PanelContainer.new()
	wall_panel.name = PANEL_NAME
	var _l10 := box(_pc("panel"), _pc("line"), 0 if themed() else 2, _cell_radius() if themed() else 20.0)
	_l10.set_content_margin_all(_gap("panel_pad"))
	wall_panel.add_theme_stylebox_override("panel", _l10)
	_col.add_child(wall_panel)
	_inner = VBoxContainer.new()
	_inner.add_theme_constant_override("separation", 0)
	wall_panel.add_child(_inner)
	grid = GridContainer.new()
	grid.name = GRID_NAME
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", int(_gap("gap")))
	grid.add_theme_constant_override("v_separation", int(_gap("gap")))
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_inner.add_child(grid)
	message_box = VBoxContainer.new()
	message_box.alignment = BoxContainer.ALIGNMENT_CENTER
	message_box.visible = false
	_inner.add_child(message_box)
	more_button = _pill(words().line("more", opts.get("more")), _pc("card"), _pc("text"),
		_pc("line"), 15, func() -> void: _load(false), false)
	more_button.name = MORE_NAME
	more_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	more_button.visible = false
	_inner.add_child(gap(_gap("more")))
	_inner.add_child(more_button)
	cta_box = VBoxContainer.new()
	cta_box.name = CTA_NAME
	cta_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_col.add_child(gap(_gap("cta")))
	_col.add_child(cta_box)
	var _l11 := _os("wishlistUrl")
	if _l11.is_empty():
		cta_box.visible = false
		_put_words()
		return
	cta_button = _pill(words().line("cta", opts.get("cta")), _l0, _pc("background"), _l0, 16,
		func() -> void: OS.shell_open(_l11), true)
	TygaZenNav.mark_primary(cta_button)
	cta_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cta_box.add_child(cta_button)
	cta_note = wrapped(text("", 14, _l2))
	var _l12 := CenterContainer.new()
	_l12.add_child(cta_note)
	cta_box.add_child(gap(10))
	cta_box.add_child(_l12)
	_put_words()
	if opts.get("launchedAt") != null:
		_close_cta_at(str(opts["launchedAt"]))
	else:
		_close_cta_from_title()

func _close_cta_from_title() -> void:
	var _l0 := _facade()
	if _l0 == null or _l0.get("Client") == null:
		return
	var _l1: Dictionary
	if _l0.get("Title") != null:
		_l1 = await _l0.Title.Config()
	else:
		_l1 = await TygaZenTitleClient.new(_l0.Client).config()
	if not is_instance_valid(self) or not _l1["ok"] or not (_l1["data"] is Dictionary):
		return
	var _l2: Dictionary = _l1["data"]
	var _l3 := str(_l2["foundersCloseAt"]) if _l2.get("foundersCloseAt") is String and not _l2["foundersCloseAt"].is_empty() \
		else (str(_l2["launchedAt"]) if _l2.get("launchedAt") is String else "")
	_close_cta_at(_l3)

func _close_cta_at(_l0: String) -> void:
	if cta_button == null or _l0.is_empty():
		return
	var _l1: Variant = TygaZenTitleClient.iso_unix(_l0)
	if _l1 == null or Time.get_unix_time_from_system() < float(_l1):
		return
	cta_button.visible = false
	_cta_closed = true
	cta_note.text = words().line("closed", opts.get("closed"))

func _avatar_size() -> float:
	return 56.0 if grid_width > 0.0 and grid_width < 560.0 else (72.0 if grid_width < 860.0 else 88.0)

func _phone_grid() -> bool:
	return grid_width > 0.0 and grid_width < _gap("phone_grid")

func _handle_base() -> int:
	return style.text_size(14, tier)

func text_floor() -> float:
	return style.min_text(tier)

static func _text_w(_l0: Label, _l1: String, _l2: int) -> float:
	var _l3: Font = _l0.label_settings.font if _l0.label_settings != null and _l0.label_settings.font != null else _l0.get_theme_font("font")
	return _l3.get_string_size(_l1, HORIZONTAL_ALIGNMENT_LEFT, -1, _l2).x

func _size_cards() -> void:
	if grid == null:
		return
	var _l0 := _phone_grid()
	var _l1 := _gap("phone_gap") if _l0 else _gap("gap")
	var _l2 := _gap("phone_pad") if _l0 else _gap("card_pad")
	var _l3 := _gap("phone_handle_pad") if _l0 else _gap("handle_pad")
	var _l4 := (_gap("phone_room") if _l0 else _gap("handle_room")) + _l3
	var _l5 := _gap("phone_panel_pad") if _l0 else _gap("panel_pad")
	var _l6 := wall_panel.get_theme_stylebox("panel") as StyleBoxFlat
	if absf(_l6.content_margin_left - _l5) > 0.5:
		_l6.content_margin_left = _l5
		_l6.content_margin_right = _l5
	grid.add_theme_constant_override("h_separation", int(_l1))
	grid.add_theme_constant_override("v_separation", int(_l1))
	var _l7 := _handle_base()
	var _l8 := 0.0
	var _l9 := 0.0
	for _l10 in grid.get_children():
		var _l11: Label = _l10.get_meta("handle") if _l10.has_meta("handle") else null
		if _l11 != null:
			_l8 = maxf(_l8, _text_w(_l11, _l11.get_meta("full"), _l7))
		var _l12: Label = _l10.get_meta("since") if _l10.has_meta("since") else null
		if _l12 != null and not _l12.text.is_empty():
			_l9 = maxf(_l9, _text_w(_l12, _l12.text, _l12.label_settings.font_size) + 2.0)
		var _l13: Label = _l10.get_meta("tier") if _l10.has_meta("tier") else null
		if _l13 != null:
			_l9 = maxf(_l9, _text_w(_l13, _l13.text, _l13.label_settings.font_size) + 2.0 + 24.0)
		if _l10.has_meta("face"):
			_l9 = maxf(_l9, _avatar_size() + 4.0)
	var _l14 := grid_width if grid_width > 0.0 else 600.0
	var _l15 := _gap("handle_inset")
	var _l16 := func(hw: float) -> float: return ceilf(maxf(_gap("min_card"), maxf(maxf(hw + 2.0 * _l2 + _l4, hw + 2.0 * _l15 + 1.0 + _gap("bold_overhang")),
		_l9 + 2.0 * _l2 + _l4 - _l3)))
	var _l17 := func(hw: float) -> int: return clampi(floori((_l14 + _l1) / (_l16.call(hw) + _l1)), 1, 6)
	var _l18: int = _l17.call(_l8)
	var _l19: float = _l16.call(_l8)
	if _l18 < 2:
		var _l20 := 0.0
		var _l21 := text_floor()
		for _l10 in grid.get_children():
			var _l22: Label = _l10.get_meta("handle") if _l10.has_meta("handle") else null
			if _l22 != null:
				_l20 = maxf(_l20, tight_width(_l22, _l22.get_meta("full"), ceili(_l21)))
		_l18 = mini(2, _l17.call(_l20))
		_l19 = (floorf((_l14 - _l1) / 2.0) - 0.5) if _l18 == 2 else minf(_l19, _l14)
	columns = _l18
	card_width = _l19
	grid.columns = _l18
	var _l23 := _avatar_size()
	for _l10 in grid.get_children():
		_l10.custom_minimum_size.x = maxf(1.0, _l19)
		var _l24 := _l10.get_theme_stylebox("panel") as StyleBoxFlat
		if _l24 != null and _l10.is_in_group(CARD_CLASS):
			_l24.content_margin_left = _l2
			_l24.content_margin_right = _l2
		var _l25: Control = _l10.get_meta("face") if _l10.has_meta("face") else null
		if _l25 != null:
			_l25.custom_minimum_size = Vector2(_l23, _l23)
			var _l26: StyleBoxFlat = _l25.get_theme_stylebox("panel")
			if _l26 != null:
				_l26.set_corner_radius_all(roundi(_l23 / 2.0))
		var _l27: Label = _l10.get_meta("number") if _l10.has_meta("number") else null
		if _l27 != null:
			_l27.position = Vector2(_gap("number_left") - _l2, _gap("number_top") - _gap("card_top"))
		var _l11: Label = _l10.get_meta("handle") if _l10.has_meta("handle") else null
		if _l11 != null:
			fit_handle(_l11, minf(_l19 - 2.0 * _l2 - _l4, _l19 - 2.0 * _l15 - 1.0 - _gap("bold_overhang")), _l7, text_floor())

static func fit_handle(_l0: Label, _l1: float, _l2: int, _l3: float = 14.0) -> void:
	var _l4 := str(_l0.get_meta("full", _l0.text))
	if _l4.is_empty() or _l1 <= 1.0:
		return
	if _l0.text != _l4:
		_l0.text = _l4
	var _l5 := _l0.label_settings
	var _l6: Font = (_l5.font as FontVariation).base_font if _l5.font is FontVariation else _l5.font
	var _l7 := _l2
	var _l8 := roundi(BOLD_SPACING_EM * _l2)
	while _l8 > 0 and _width_at(_l6, _l4, _l7, _l8) > _l1:
		_l8 -= 1
	if _width_at(_l6, _l4, _l7, _l8) > _l1:
		_l8 = 0
		var _l9 := _width_at(_l6, _l4, _l2, 0)
		_l7 = maxi(ceili(_l3), floori(_l2 * _l1 / _l9))
		while _l7 > ceili(_l3) and _width_at(_l6, _l4, _l7, 0) > _l1:
			_l7 -= 1
	var _l10 := font_of(_l6, true)
	_l10.spacing_glyph = _l8
	_l5.font_size = _l7
	_l5.font = _l10
	_l5.line_spacing = roundf(LINE_PITCH_EM * _l7) - _l10.get_height(_l7)

static func _width_at(_l0: Font, _l1: String, _l2: int, _l3: int) -> float:
	var _l4 := font_of(_l0, true)
	_l4.spacing_glyph = _l3
	return _l4.get_string_size(_l1, HORIZONTAL_ALIGNMENT_LEFT, -1, _l2).x

static func tight_width(_l0: Label, _l1: String, _l2: int) -> float:
	var _l3: Font = (_l0.label_settings.font as FontVariation).base_font if _l0.label_settings.font is FontVariation else _l0.label_settings.font
	return _width_at(_l3, _l1, _l2, 0)

func reload() -> void:
	_load(true)

func _load(_l0: bool) -> void:
	if loading:
		return
	loading = true
	if _l0:
		cursor = ""
		shown = 0
		_skeleton()
	more_button.disabled = true
	var _l1 := _facade()
	var _l2 := {"order": "since", "limit": int(_o("limit", 60)) if int(_o("limit", 60)) > 0 else 60, "cursor": cursor,
		"test": _os("test")}
	var _l3: Dictionary = await TygaZenFoundersClient.new(_l1.Client).wall(_l2) if _l1 != null and _l1.get("Client") != null \
		else TygaZenGameCenterClient.fail("founders-not-configured", "TygaZen.Init was not called")
	if not is_instance_valid(self) or is_queued_for_deletion():
		return
	loading = false
	more_button.disabled = false
	var _l4: Variant = _l3.get("data")
	if _l0 and _l3["ok"] and _l4 is Dictionary and _l4.get("success") == true and _take_look(_l4):
		_redraw()
	if _l3["ok"] and _l4 is Dictionary and _l4.get("success") == true and _served_copy == null \
			and not TygaZenTitleCopy.served_map(_l4.get("copy"), TygaZenTitleCopy.FOUNDERS_KEYS, false).is_empty():
		_served_copy = _l4["copy"]
		_words = null
		_put_words()
	if not _l3["ok"] or not (_l4 is Dictionary) or _l4.get("success") != true:
		if _l0:
			count_label.text = "--"
			var _l5 := int(_l3.get("status", 0)) == 0 and str(_l3.get("error", "")) not in ["test-invalid", "title-required"]
			_message(words().line("offline", opts.get("offline")) if _l5 else words().line("unreadable", opts.get("unreadable")), true)
		return
	if _l0:
		_clear_grid()
		message_box.visible = false
		var _l6 := int(_l4["count"].get("total", 0)) if _l4.get("count") is Dictionary else 0
		count_label.text = WORDS[_l6] if _l6 >= 0 and _l6 <= 20 else n0(_l6)
		count_noun.text = words().line("one", null, true) if _l6 == 1 else words().line("many", null, true)
	var _l7: Array = _l4.get("rows", [])
	if _l0 and _l7.is_empty():
		_message(words().line("empty", opts.get("empty")), false)
		more_button.visible = false
		return
	for _l8 in _l7.size():
		if _l7[_l8] is Dictionary:
			grid.add_child(_card(_l7[_l8], shown + _l8))
	shown += _l7.size()
	cursor = str(_l4["nextCursor"]) if TygaZenFoundersClient.has_more(_l4) else ""
	more_button.visible = not cursor.is_empty()
	_size_cards()

func _clear_grid() -> void:
	for _l0 in grid.get_children():
		grid.remove_child(_l0)
		_l0.queue_free()

func _skeleton() -> void:
	_clear_grid()
	message_box.visible = false
	for _l0 in 12:
		var _l1 := Panel.new()
		_l1.custom_minimum_size = Vector2(1, 170)
		_l1.add_theme_stylebox_override("panel", box(_pc("card"), _pc("cardLine"), 1, _card_radius()))
		grid.add_child(_l1)
	_size_cards()

func _message(_l0: String, _l1: bool) -> void:
	_clear_grid()
	for _l2 in message_box.get_children():
		_l2.queue_free()
	message_box.visible = true
	var _l3 := wrapped(text(_l0, 15, _pc("dim")))
	message_box.add_child(gap(24))
	message_box.add_child(_l3)
	message_box.add_child(gap(24))
	if _l1:
		var _l4 := _pill(words().line("retry", opts.get("retry")), Color(0, 0, 0, 0), _pc("accent2"),
			_pc("accent2"), 15, reload, false)
		_l4.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		message_box.add_child(_l4)

static func since_text(_l0: Variant, _l1 := "Since") -> String:
	if not (_l0 is String):
		return ""
	var _l2: Variant = TygaZenTitleClient.iso_unix(_l0)
	if _l2 == null:
		return ""
	var _l3 := Time.get_datetime_dict_from_unix_time(int(_l2))
	return "%s %d %s %d" % [_l1, _l3["day"], MONTHS[int(_l3["month"]) - 1], _l3["year"]]

func _card(_l0: Dictionary, _l1: int) -> Control:
	var _l2 := _pc("accent")
	var _l3 := _pc("dim")
	var _l4 := PanelContainer.new()
	_l4.add_to_group(CARD_CLASS)
	_l4.clip_contents = true
	var _l5 := box(_pc("card"), _pc("cardLine"), 1, _card_radius())
	_l5.content_margin_top = _gap("card_top")
	_l5.content_margin_bottom = _gap("card_bottom")
	_l5.content_margin_left = _gap("card_pad")
	_l5.content_margin_right = _gap("card_pad")
	_l4.add_theme_stylebox_override("panel", _l5)
	var _l6 := VBoxContainer.new()
	_l6.add_theme_constant_override("separation", 0)
	_l6.alignment = BoxContainer.ALIGNMENT_BEGIN
	_l4.add_child(_l6)
	var _l7 := _avatar_size()
	var _l8 := PanelContainer.new()
	_l8.custom_minimum_size = Vector2(_l7, _l7)
	_l8.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var _l9 := box(_pc("card"), _l2, 2, _l7 / 2.0)
	_l9.set_content_margin_all(2)
	_l8.add_theme_stylebox_override("panel", _l9)
	var _l10 := TextureRect.new()
	_l10.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_l10.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_l10.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var _l11 := ShaderMaterial.new()
	_l11.shader = _circle
	_l10.material = _l11
	_l8.add_child(_l10)
	_l4.set_meta("face", _l8)
	_l6.add_child(_l8)
	var _l12 := str(_l0["avatarUrl"]) if _l0.get("avatarUrl") is String else ""
	if not _l12.is_empty():
		_avatar(_l12, _l10)
	_l6.add_child(gap(_gap("face_handle")))
	var _l13 := str(_l0.get("handle", "")) if _l0.get("handle") != null else ""
	var _l14 := text(_l13, 14, _pc("text"), true)
	_l14.add_to_group(HANDLE_CLASS)
	_l14.set_meta("full", _l13)
	_l14.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l14.autowrap_mode = TextServer.AUTOWRAP_OFF
	_l14.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	_l4.set_meta("handle", _l14)
	_l6.add_child(_l14)
	_l6.add_child(gap(_gap("handle_when")))
	var when := text(since_text(_l0.get("since"), words().line("since")), 11, _l3, false, null, false, TygaZenTheme.TypeRole.CAPTION)
	when.add_to_group(SINCE_CLASS)
	when.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l4.set_meta("since", when)
	_l6.add_child(when)
	_l6.add_child(gap(_gap("when_tier")))
	var _l15 := HBoxContainer.new()
	_l15.alignment = BoxContainer.ALIGNMENT_CENTER
	_l15.add_theme_constant_override("separation", 4)
	_l15.add_child(_badge_for(_l0.get("tier")))
	var _l16 := text(words().line("recruiter") if _l0.get("tier") == "recruiter" else words().line("one"), 12, _l2, true, null, false, TygaZenTheme.TypeRole.CAPTION)
	_l16.add_to_group(TIER_CLASS)
	_l4.set_meta("tier", _l16)
	_l15.add_child(_l16)
	_l6.add_child(_l15)
	var _l17 := text("#" + str(_l1 + 1), 9, _l3, false, _display_font(), false, TygaZenTheme.TypeRole.CAPTION)
	_l17.position = Vector2(_gap("number_left") - _gap("card_pad"), _gap("number_top") - _gap("card_top"))
	_l4.set_meta("number", _l17)
	var _l18 := Control.new()
	_l18.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l18.add_child(_l17)
	_l4.add_child(_l18)
	return _l4

func _badge_for(_l0: Variant) -> Control:
	var _l1 := _facade()
	var _l2 := _title_look()
	var _l3: Dictionary = _l2.served().badge if _l2 != null and _l2.served() != null and _l1.get("ThemeSet") != true else {}
	if _l3.is_empty():
		return TygaZenFounderBadge.control(_l0, 20.0)
	return TygaZenFounderBadge.control(_l0, 20.0, "", _l3.get("fill", TygaZenFounderBadge.FILL),
		_l3.get("rim", TygaZenFounderBadge.RIM), _l3.get("ink", TygaZenFounderBadge.INK))

func _avatar(_l0: String, _l1: TextureRect) -> void:
	var _l2 := HTTPRequest.new()
	add_child(_l2)
	_l2.request_completed.connect(func(result: int, _l3: int, _l4: PackedStringArray, _l5: PackedByteArray) -> void:
		_l2.queue_free()
		if result != HTTPRequest.RESULT_SUCCESS or _l3 < 200 or _l3 >= 300 or not is_instance_valid(_l1):
			return
		var _l6 := Image.new()
		var _l7 := _l6.load_png_from_buffer(_l5)
		if _l7 != OK:
			_l7 = _l6.load_jpg_from_buffer(_l5)
		if _l7 != OK:
			_l7 = _l6.load_webp_from_buffer(_l5)
		if _l7 != OK:
			_l7 = _l6.load_svg_from_buffer(_l5, 4.0)
		if _l7 == OK:
			_l1.texture = ImageTexture.create_from_image(_l6))
	if _l2.request(_l0) != OK:
		_l2.queue_free()

func _layout_table() -> Dictionary:
	return LAYOUT

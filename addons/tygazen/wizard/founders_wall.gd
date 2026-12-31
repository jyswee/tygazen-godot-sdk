class_name TygaZenFoundersWall
extends TygaZenSdkView

const ROOT_NAME := "tz-founders-wall"
const GRID_NAME := "tz-founders-grid"
const COUNT_NAME := "tz-founders-count"
const KICKER_NAME := "tz-founders-kicker"
const MORE_NAME := "tz-founders-more"
const LOADING_NAME := "tz-founders-loading"
const MORE_FAILED_NAME := "tz-founders-more-failed"
const END_NAME := "tz-founders-end"
const NEAR_SCREENS := 1.5
enum TailState { IDLE, LOADING, FAILED, END }
const CTA_NAME := "tz-founders-cta"
const CLOSE_NAME := "tz-founders-close"
const SCROLL_NAME := "tz-founders-scroll"
const CARD_CLASS := "tz-founders-card"
const COUNT_SKELETON_NAME := "tz-count-skeleton"
const SKELETON_CARD_GROUP := "tz-founders-skeleton"
const HANDLE_CLASS := "tz-founders-handle"
const SINCE_CLASS := "tz-founders-since"
const TIER_CLASS := "tz-founders-tier"
const STALE_NAME := "tz-founders-stale"
const INITIAL_NAME := "tz-founders-initial"
const PHONE_GUTTER := 16.0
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
var reload_queued := false
var tail_state := TailState.IDLE
var _tail_box: VBoxContainer
var _loading_label: Label
var _more_failed_row: VBoxContainer
var _more_failed_label: Label
var _more_retry: Button
var _end_label: Label
var _seen := {}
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
var _back_frame := -1
static var _last_walls := {}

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
	if _loading_label != null:
		_loading_label.text = _l0.line("loadingMore", opts.get("loadingMore"))
		_more_failed_label.text = _l0.line("moreFailed", opts.get("moreFailed"))
		_end_label.text = _l0.line("end", opts.get("end"))
		_pill_text(_more_retry, _l0.line("retry", opts.get("retry")))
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

func _reduced() -> bool:
	return opts.get("reducedMotion") == true or theme_l().reduced_motion

func one_glass() -> bool:
	return themed()

func _card_fill() -> Color:
	return Color(0, 0, 0, 0) if one_glass() else _pc("card")

func _pc(_l0: String) -> Color:
	if themed():
		if _from_theme.is_empty():
			_from_theme = from_theme(theme_l())
			_glass_palette(_from_theme)
		return _from_theme[_l0]
	return _c(_l0, PALETTE[_l0])

const BOARD_NAME := "tz-founders-board"
const GLASS_CLASS := "tz-founders-glass"
const BOARD_DIM := 0.5
const GLASS_ALPHA := 0.72
var glass_alpha := GLASS_ALPHA
var _count_glass: Control

func board_shows() -> bool:
	if not themed():
		return false
	var _l0 := theme_l()
	return TygaZenThemeSlot.is_set(_l0.panel_frame) or _l0.panel.a < 0.99

static func over(_l0: Color, _l1: Color) -> Color:
	var _l2 := _l0.a + _l1.a * (1.0 - _l0.a)
	if _l2 <= 0.0:
		return Color(0, 0, 0, 0)
	var _l3 := _l1.a * (1.0 - _l0.a)
	return Color((_l0.r * _l0.a + _l1.r * _l3) / _l2, (_l0.g * _l0.a + _l1.g * _l3) / _l2, (_l0.b * _l0.a + _l1.b * _l3) / _l2, _l2)

func _card_tint(_l0: float) -> Color:
	var _l1 := theme_l().panel
	return Color(_l1.r, _l1.g, _l1.b, _l0)

func behind_glass(_l0: float, _l1: Color) -> Array:
	var _l2 := theme_l()
	var _l3: Array = [Color.BLACK, Color.WHITE] if TygaZenThemeSlot.is_set(_l2.panel_frame) else [over(_l2.panel, Color(_l1, 1.0))]
	var _l4: Array = []
	for _l5 in _l3:
		_l4.append(over(_card_tint(_l0), over(_card_tint(BOARD_DIM), _l5)))
	return _l4

func _glass_palette(_l0: Dictionary) -> void:
	glass_alpha = GLASS_ALPHA
	if not board_shows():
		return
	if light_glass_on():
		_light_glass_palette(_l0)
		return
	var _l1 := GLASS_ALPHA
	while true:
		var _l2 := behind_glass(_l1, _l0["background"])
		var _l3 := {}
		var _l4 := true
		for _l5 in ["text", "dim", "accent", "accent2"]:
			_l3[_l5] = TygaZenTheme.readable(_l0[_l5], 4.5, _l2)
			for _l6 in _l2:
				if TygaZenTheme.contrast(_l3[_l5], _l6) < 4.5:
					_l4 = false
		if _l4 or _l1 >= 1.0:
			for _l5 in _l3:
				_l0[_l5] = _l3[_l5]
			glass_alpha = _l1
			return
		_l1 = minf(1.0, _l1 + 0.04)

var _light_dark := Color.BLACK
var _light_light := Color.WHITE

func light_glass_on() -> bool:
	return board_shows()

func light_glass_behind() -> Array:
	return [_light_dark, _light_light]

func _light_glass_palette(_l0: Dictionary) -> void:
	var _l1 := theme_l()
	var _l2: Color = _l0["background"]
	_l2.a = 1.0
	var _l3: Color
	var _l4: Color
	if TygaZenThemeSlot.is_set(_l1.panel_frame):
		_l3 = Color.BLACK
		_l4 = Color.WHITE
	else:
		_l3 = over(_l1.panel, _l2)
		_l4 = _l3
	var _l5 := TygaZenGlassGrab.dark_ink(_l1)
	var _l6 := TygaZenGlassGrab.TINT_FROM
	var _l7 := _l3
	var _l8 := _l4
	while true:
		_l7 = over(Color(1, 1, 1, _l6), _l3)
		_l8 = over(Color(1, 1, 1, _l6), _l4)
		if TygaZenTheme.contrast(_l5, _l7) >= TygaZenGlassGrab.TINT_INK or _l6 >= 1.0:
			break
		_l6 = minf(1.0, _l6 + TygaZenGlassGrab.TINT_STEP)
	glass_alpha = _l6
	var _l9 := func(c: Color) -> bool: return TygaZenTheme.contrast(c, _l7) >= 4.5 and TygaZenTheme.contrast(c, _l8) >= 4.5
	_l0["text"] = _l0["text"] if _l9.call(_l0["text"]) else _l5
	_l0["dim"] = _l0["dim"] if _l9.call(_l0["dim"]) else TygaZenTheme.readable(_l0["dim"], 4.5, [_l7, _l8])
	_l0["accent"] = TygaZenTheme.readable(_l0["accent"], 4.5, [_l7, _l8])
	_l0["accent2"] = TygaZenTheme.readable(_l0["accent2"], 4.5, [_l7, _l8])
	var _l10 := TygaZenTheme.readable(_l1.cell_stroke, 3.0, [_l7, _l8])
	if _l0.has("cardLine"):
		_l0["cardLine"] = _l10
	_l0["line"] = _l10
	_light_dark = _l7
	_light_light = _l8

func _glass(_l0: Control, _l1 := 12.0, _l2 := 16.0) -> Control:
	if not board_shows() or light_glass_on():
		return _l0
	var _l3 := PanelContainer.new()
	_l3.add_to_group(GLASS_CLASS)
	_l3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var _l4 := theme_l().panel_radius
	var _l5 := box(_card_tint(glass_alpha), Color(0, 0, 0, 0), 0, maxf(_cell_radius(), minf(_l4, 16.0)) if _l4 > 0 else 0.0)
	_l5.content_margin_left = _l2
	_l5.content_margin_right = _l2
	_l5.content_margin_top = _l1
	_l5.content_margin_bottom = _l1
	_l3.add_theme_stylebox_override("panel", _l5)
	_l3.add_child(_l0)
	return _l3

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
		_l5 += maxf(0.0, _l0.shadow_offset) - 2.0 * (_gap("side") - PHONE_GUTTER)
	return _l5

const KICKER_TIGHTEST_EM := -0.06
var _kicker_base := 0
var _kicker_sp := 0

func _fit_kicker(_l0: float) -> void:
	if _kicker == null or _kicker.text.is_empty():
		return
	var _l1 := _kicker.label_settings
	if _kicker_base <= 0:
		_kicker_base = _l1.font_size
		_kicker_sp = (_l1.font as FontVariation).spacing_glyph if _l1.font is FontVariation else 0
	var _l2 := _l0 - 24.0 - 2.0 - 8.0
	var _l3 := _l1.font as FontVariation
	var _l4 := maxi(1, _kicker.text.length() - 1)
	var _l5 := _kicker_base
	if _l3 != null:
		_l3.spacing_glyph = _kicker_sp
	var _l6 := _l1.font.get_string_size(_kicker.text, HORIZONTAL_ALIGNMENT_LEFT, -1, _l5).x
	var _l7 := func(size: float, _l8: float) -> float: return _l6 * size / _kicker_base + _l4 * _l8 * size
	var _l8 := 0.0
	var _l9 := false
	if _l7.call(float(_l5), 0.0) > _l2:
		_l8 = maxf(KICKER_TIGHTEST_EM, (_l2 - _l6) / (_l4 * _l5))
		_l8 = floorf(_l8 * 1000.0) / 1000.0
		if _l7.call(float(_l5), _l8) > _l2:
			_l8 = KICKER_TIGHTEST_EM
			var _l10 := ceili(text_floor())
			var _l11 := float(_l5)
			while _l11 - 0.5 >= _l10 and _l7.call(_l11, _l8) > _l2:
				_l11 -= 0.5
			_l5 = maxi(_l10, floori(_l11))
			_l9 = _l7.call(float(_l5), _l8) > _l2
	_l1.font_size = _l5
	if _l3 != null:
		_l3.spacing_glyph = _kicker_sp + (floori(_l8 * _l5) if _l8 < 0.0 else 0)
	if _l9:
		_kicker.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_kicker.custom_minimum_size.x = _l2
	else:
		_kicker.autowrap_mode = TextServer.AUTOWRAP_OFF
		_kicker.custom_minimum_size.x = 0.0

func _cell_radius() -> float:
	return 8.0 if theme_l().panel_radius > 0.0 else 0.0

func _card_radius() -> float:
	return _cell_radius() if themed() else 14.0

func _pill(_l0: String, _l1: Color, _l2: Color, _l3: Color, size: float, _l4: Callable, _l5: bool) -> Button:
	var _l6 := pill(_l0, _l1, _l2, _l3, size, _l4)
	if themed():
		themed_pill(_l6, _l5, maxf(44.0, theme_l().button_height), theme_l().role_size(TygaZenTheme.TypeRole.BUTTON, tier), 1.5, 22.0)
	else:
		candy(_l6, _l1, _l2, 44.0, 22.0)
	return _l6

func _frame(_l0: VBoxContainer, _l1: MarginContainer) -> VBoxContainer:
	var _l2 := theme_l()
	var _l3 := tier == TygaZenTheme.TextTier.PHONE
	var _l4 := maxf(0.0, _l2.shadow_offset)
	if _l3:
		_l1.add_theme_constant_override("margin_left", int(PHONE_GUTTER))
		_l1.add_theme_constant_override("margin_right", int(PHONE_GUTTER))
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
	if board_shows():
		var _l15 := PanelContainer.new()
		_l15.name = BOARD_NAME
		var _l16 := box(Color(1, 1, 1, glass_alpha) if light_glass_on() else _card_tint(BOARD_DIM), Color(0, 0, 0, 0), 0,
			maxf(0.0, _l2.panel_radius - _l10))
		_l16.set_content_margin_all(8.0 if _l3 else 16.0)
		_l15.add_theme_stylebox_override("panel", _l16)
		_l7.add_child(_l15)
		_l15.add_child(_l14)
		return _l14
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
		fit_label_share(close_button)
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
			system_back(), {"autofocus": full_screen, "surfaces": [_l4, theme_l().panel] if themed() else [_l4]})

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

func _vignette(c: Control) -> void:
	var _l0 := c.size.x
	var _l1 := c.size.y
	if _l0 <= 0.0 or _l1 <= 0.0:
		return
	var _l2 := minf(220.0, _l1 * 0.28)
	var _l3 := Color(0, 0, 0, 0.28)
	var _l4 := Color(0, 0, 0, 0)
	c.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(_l0, 0), Vector2(_l0, _l2), Vector2(0, _l2)]),
		PackedColorArray([_l3, _l3, _l4, _l4]))
	c.draw_polygon(PackedVector2Array([Vector2(0, _l1 - _l2), Vector2(_l0, _l1 - _l2), Vector2(_l0, _l1), Vector2(0, _l1)]),
		PackedColorArray([_l4, _l4, _l3, _l3]))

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
	_col.add_child(_glass(_l3))
	var _l4 := text("", 11, _l1, true, null, false, TygaZenTheme.TypeRole.CAPTION)
	_l4.name = KICKER_NAME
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
	if palette_is_default(opts.get("colors"), _palette_defaults()):
		TygaZenTitleGlyphs.treat(_l7, theme_l(), float(_l7.label_settings.font_size))
	_l4.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l3.add_child(_l7)
	_l3.add_child(gap(_gap("title_sub")))
	var _l8 := wrapped(text("", 15, _l2))
	_sub = _l8
	var _l9 := CenterContainer.new()
	_l9.add_child(_l8)
	_l3.add_child(_l9)
	_col.add_child(gap(_gap("sub_count")))
	var _l10: Font = opts.get("displayFont") if opts.get("displayFont") is Font else null
	if _l10 == null and style != null:
		_l10 = style.heading_font
	if _l10 == null:
		_l10 = TygaZenTheme.default_title_font()
	count_label = text("", 26, _l1, false, _l10, false, TygaZenTheme.TypeRole.HEADING)
	count_label.name = COUNT_NAME
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading_shadow(count_label)
	var _l11 := float(count_label.get_theme_font_size("font_size"))
	var _l12 := skeleton_bar(faint(_pc("cardLine"), 0.6), _l11 * 4.5, _l11, 8.0)
	_l12.name = COUNT_SKELETON_NAME
	_l12.set_anchors_preset(Control.PRESET_CENTER)
	_l12.position = -_l12.custom_minimum_size / 2.0
	_l12.size = _l12.custom_minimum_size
	count_label.custom_minimum_size = _l12.custom_minimum_size
	count_label.add_child(_l12)
	count_noun = text(words().line("many", null, true), 11, _l2, false, null, false, TygaZenTheme.TypeRole.CAPTION)
	count_noun.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_count_glass = null
	if board_shows():
		var _l13 := VBoxContainer.new()
		_l13.add_theme_constant_override("separation", 0)
		_l13.add_child(count_label)
		_l13.add_child(gap(_gap("count_noun")))
		_l13.add_child(count_noun)
		_count_glass = _glass(_l13, 8.0)
		_count_glass.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_col.add_child(_count_glass)
	else:
		_col.add_child(count_label)
		_col.add_child(gap(_gap("count_noun")))
		_col.add_child(count_noun)
	_col.add_child(gap(_gap("noun_panel")))
	wall_panel = PanelContainer.new()
	wall_panel.name = PANEL_NAME
	var _l14 := box(Color(0, 0, 0, 0) if light_glass_on() else _card_tint(glass_alpha) if board_shows() else Color(0, 0, 0, 0) if one_glass() else _pc("panel"), _pc("line"), 0 if themed() else 2, _cell_radius() if themed() else 20.0)
	_l14.set_content_margin_all(_gap("panel_pad"))
	wall_panel.add_theme_stylebox_override("panel", _l14)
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
	fit_label_share(more_button)
	more_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	more_button.visible = false
	_inner.add_child(gap(_gap("more")))
	_inner.add_child(more_button)
	_tail_box = VBoxContainer.new()
	_tail_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_tail_box.add_theme_constant_override("separation", 0)
	_loading_label = wrapped(text(words().line("loadingMore", opts.get("loadingMore")), 15, _pc("dim")))
	_loading_label.name = LOADING_NAME
	_loading_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_label.visible = false
	_tail_box.add_child(_loading_label)
	_more_failed_row = VBoxContainer.new()
	_more_failed_row.name = MORE_FAILED_NAME
	_more_failed_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_more_failed_row.add_theme_constant_override("separation", 8)
	_more_failed_row.visible = false
	_more_failed_label = wrapped(text(words().line("moreFailed", opts.get("moreFailed")), 15, _pc("dim")))
	_more_failed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_more_failed_row.add_child(_more_failed_label)
	_more_retry = _pill(words().line("retry", opts.get("retry")), Color(0, 0, 0, 0), _pc("accent2"), _pc("accent2"), 15,
		func() -> void: _load(false), false)
	fit_label_share(_more_retry)
	_more_retry.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_more_failed_row.add_child(_more_retry)
	_tail_box.add_child(_more_failed_row)
	_end_label = wrapped(text(words().line("end", opts.get("end")), 15, _pc("dim")))
	_end_label.name = END_NAME
	_end_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_label.visible = false
	_tail_box.add_child(_end_label)
	_inner.add_child(gap(12))
	_inner.add_child(_tail_box)
	if auto_load():
		scroll.get_v_scroll_bar().value_changed.connect(func(_v) -> void: _check_near())
		grid.resized.connect(_check_near)
		scroll.resized.connect(_check_near)
		var _l15 := Timer.new()
		_l15.wait_time = 1.0
		_l15.autostart = true
		_l15.timeout.connect(_check_near)
		add_child(_l15)
	cta_box = VBoxContainer.new()
	cta_box.name = CTA_NAME
	cta_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_col.add_child(gap(_gap("cta")))
	_col.add_child(cta_box)
	var _l16 := _os("wishlistUrl")
	if _l16.is_empty():
		cta_box.visible = false
		_put_words()
		return
	cta_button = _pill(words().line("cta", opts.get("cta")), _l0, _pc("background"), _l0, 16,
		func() -> void: OS.shell_open(_l16), true)
	TygaZenNav.mark_primary(cta_button)
	fit_label_share(cta_button)
	cta_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cta_box.add_child(cta_button)
	cta_note = wrapped(text("", 14, _l2))
	var _l17 := CenterContainer.new()
	_l17.add_child(cta_note)
	cta_box.add_child(gap(10))
	var _l18 := _glass(_l17, 8.0, 12.0)
	if _l18 != _l17:
		_l18.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cta_box.add_child(_l18)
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
	if _l18 < 2:
		var _l19 := 0.0
		var _l20 := text_floor()
		for _l10 in grid.get_children():
			var _l21: Label = _l10.get_meta("handle") if _l10.has_meta("handle") else null
			if _l21 != null:
				_l19 = maxf(_l19, tight_width(_l21, _l21.get_meta("full"), ceili(_l20)))
		_l18 = mini(2, _l17.call(_l19))
	var _l22 := maxf(1.0, floorf((_l14 - (_l18 - 1) * _l1) / _l18))
	columns = _l18
	card_width = _l22
	grid.columns = _l18
	var _l23 := _avatar_size()
	for _l10 in grid.get_children():
		_l10.custom_minimum_size.x = maxf(1.0, _l22)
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
			fit_handle(_l11, minf(_l22 - 2.0 * _l2 - _l4, _l22 - 2.0 * _l15 - 1.0 - _gap("bold_overhang")), _l7, text_floor())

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
		if _l0:
			reload_queued = true
		return
	loading = true
	if _l0 and not _cards_drawn():
		cursor = ""
		shown = 0
		var _l1: Variant = _last_walls.get(_last_key())
		if not (_l1 is Dictionary and _draw_first(_l1)):
			_skeleton()
	if not _l0 and (cursor.is_empty() or TygaZenSafetySheet.offline()):
		loading = false
		return
	if not _l0:
		_tail(TailState.LOADING)
	more_button.disabled = true
	var _l2 := _facade()
	var _l3 := {"order": "since", "limit": int(_o("limit", 60)) if int(_o("limit", 60)) > 0 else 60, "cursor": cursor,
		"test": _os("test")}
	var _l4: Dictionary = await TygaZenFoundersClient.new(_l2.Client).wall(_l3) if _l2 != null and _l2.get("Client") != null \
		else TygaZenGameCenterClient.fail("founders-not-configured", "TygaZen.Init was not called")
	if not is_instance_valid(self) or is_queued_for_deletion():
		return
	loading = false
	more_button.disabled = false
	if reload_queued and not _l0:
		reload_queued = false
		_load(true)
		return
	var _l5: Variant = _l4.get("data")
	if _l0 and _l4["ok"] and _l5 is Dictionary and _l5.get("success") == true and _take_look(_l5):
		_redraw()
	if _l4["ok"] and _l5 is Dictionary and _l5.get("success") == true and _served_copy == null \
			and not TygaZenTitleCopy.served_map(_l5.get("copy"), TygaZenTitleCopy.FOUNDERS_KEYS, false).is_empty():
		_served_copy = _l5["copy"]
		_words = null
		_put_words()
	if not _l4["ok"] or not (_l5 is Dictionary) or _l5.get("success") != true:
		if _l0:
			var _l6 := int(_l4.get("status", 0)) == 0 and str(_l4.get("error", "")) not in ["test-invalid", "title-required"]
			var _l7 := words().line("offline", opts.get("offline")) if _l6 else words().line("unreadable", opts.get("unreadable"))
			if _cards_drawn():
				_stale(_l7)
			else:
				_show_count(-1)
				_message(_l7, true)
		else:
			_tail(TailState.FAILED)
		return
	if _l0:
		_last_walls[_last_key()] = {"success": true, "count": _l5.get("count"), "rows": _l5.get("rows", []),
			"nextCursor": _l5.get("nextCursor")}
		_draw_first(_l5)
		return
	var _l8 := scroll.scroll_vertical if scroll != null else 0
	var _l9 := cursor
	var _l10 := _fresh(_l5.get("rows"))
	for _l11 in _l10.size():
		grid.add_child(_card(_l10[_l11], shown + _l11))
	shown += _l10.size()
	cursor = str(_l5["nextCursor"]) if TygaZenFoundersClient.has_more(_l5) else ""
	if _l10.is_empty() and cursor == _l9:
		cursor = ""
	more_button.visible = not cursor.is_empty() and not auto_load()
	_tail(TailState.IDLE if not cursor.is_empty() else TailState.END)
	_size_cards()
	_keep_offset(_l8)

func _last_key() -> String:
	var _l0 := _facade()
	var _l1: Variant = _l0.get("Config") if _l0 != null else null
	var _l2: String = _l1.base_url() + "|" + _l1.title_slug if _l1 is TygaZenGameCenterConfig else "|"
	return _l2 + "|" + _os("test")

static func forget_last_walls() -> void:
	_last_walls.clear()

func _cards_drawn() -> bool:
	for c in grid.get_children():
		if c.is_in_group(CARD_CLASS) and not c.is_queued_for_deletion():
			return true
	return false

func _show_count(_l0: int) -> void:
	var _l1 := count_label.get_node_or_null(COUNT_SKELETON_NAME)
	if _l1 != null:
		count_label.remove_child(_l1)
		_l1.queue_free()
		count_label.custom_minimum_size = Vector2.ZERO
	count_label.visible = _l0 >= 0
	count_noun.visible = _l0 >= 0
	if _count_glass != null and is_instance_valid(_count_glass):
		_count_glass.visible = _l0 >= 0
	if _l0 < 0:
		return
	count_label.text = n0(_l0)
	count_noun.text = words().line("one", null, true) if _l0 == 1 else words().line("many", null, true)

func _draw_first(_l0: Dictionary) -> bool:
	_clear_grid()
	message_box.visible = false
	shown = 0
	_seen.clear()
	_drop_stale()
	_show_count(int(_l0["count"].get("total", 0)) if _l0.get("count") is Dictionary else 0)
	var _l1 := _fresh(_l0.get("rows"))
	if _l1.is_empty():
		_message(words().line("empty", opts.get("empty")), false)
		more_button.visible = false
		cursor = ""
		_tail(TailState.IDLE)
		return false
	for _l2 in _l1.size():
		grid.add_child(_card(_l1[_l2], _l2))
	shown = _l1.size()
	cursor = str(_l0["nextCursor"]) if TygaZenFoundersClient.has_more(_l0) else ""
	more_button.visible = not cursor.is_empty() and not auto_load()
	_tail(TailState.IDLE if not cursor.is_empty() else TailState.END)
	_size_cards()
	return true

func auto_load() -> bool:
	return opts.get("autoLoad", true) != false

func _tail(_l0: int) -> void:
	tail_state = _l0 if auto_load() else TailState.IDLE
	if _loading_label == null:
		return
	_loading_label.visible = tail_state == TailState.LOADING
	_more_failed_row.visible = tail_state == TailState.FAILED
	_end_label.visible = tail_state == TailState.END

func _fresh(_l0: Variant) -> Array:
	var _l1 := []
	if not (_l0 is Array):
		return _l1
	for _l2 in _l0:
		if not (_l2 is Dictionary):
			continue
		var _l3 := str(_l2.get("personaKey", "")) if str(_l2.get("personaKey", "")) != "" else str(_l2.get("handle", ""))
		if not _l3.is_empty():
			if _seen.has(_l3):
				continue
			_seen[_l3] = true
		_l1.append(_l2)
	return _l1

static func near(_l0: Rect2, _l1: float) -> bool:
	return _l0.size.y > 0.0 and not is_nan(_l1) and _l1 - _l0.end.y <= NEAR_SCREENS * _l0.size.y

func _check_near() -> void:
	if not auto_load() or loading or cursor.is_empty() or tail_state != TailState.IDLE or scroll == null or _tail_box == null \
			or TygaZenSafetySheet.offline() or not is_inside_tree() or not _cards_drawn():
		return
	if _inner.get_node_or_null(STALE_NAME) != null:
		return
	if near(scroll.get_global_rect(), _tail_box.get_global_rect().position.y):
		_load(false)

func _keep_offset(_l0: int) -> void:
	if scroll == null:
		return
	await get_tree().process_frame
	if not is_instance_valid(self) or scroll == null:
		return
	if scroll.scroll_vertical != _l0:
		scroll.scroll_vertical = _l0
	_check_near()

func _drop_stale() -> void:
	var _l0 := _inner.get_node_or_null(STALE_NAME) if _inner != null else null
	if _l0 != null:
		_inner.remove_child(_l0)
		_l0.queue_free()

func _stale(_l0: String) -> void:
	_drop_stale()
	var _l1 := VBoxContainer.new()
	_l1.name = STALE_NAME
	_l1.add_theme_constant_override("separation", 0)
	var _l2 := wrapped(text(_l0, 15, _pc("dim")))
	_l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l1.add_child(_l2)
	_l1.add_child(gap(8))
	var _l3 := _pill(words().line("retry", opts.get("retry")), Color(0, 0, 0, 0), _pc("accent2"), _pc("accent2"), 15, reload,
		false)
	fit_label_share(_l3)
	_l3.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_l1.add_child(_l3)
	_l1.add_child(gap(12))
	_inner.add_child(_l1)
	_inner.move_child(_l1, 0)

func system_back() -> bool:
	var _l0 := Engine.get_process_frames()
	if _l0 == _back_frame:
		return true
	_back_frame = _l0
	if full_screen:
		close()
		return true
	return false

func _notification(_l0: int) -> void:
	if _l0 == NOTIFICATION_WM_GO_BACK_REQUEST and full_screen and is_visible_in_tree():
		system_back()

func _clear_grid() -> void:
	for c in grid.get_children():
		grid.remove_child(c)
		c.queue_free()

func _skeleton() -> void:
	_clear_grid()
	message_box.visible = false
	for _l0 in 12:
		var _l1 := Panel.new()
		_l1.custom_minimum_size = Vector2(1, 170)
		_l1.add_theme_stylebox_override("panel", box(_card_fill(), _pc("cardLine"), 1, _card_radius()))
		_l1.add_to_group(SKELETON_CARD_GROUP)
		if one_glass():
			var _l2 := skeleton_bar(faint(_pc("cardLine"), 0.5), 0, 0, maxf(0.0, _card_radius() - 4.0))
			_l2.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
			_l1.add_child(_l2)
		grid.add_child(_l1)
	_size_cards()
	shimmer(_reduced())

func _message(_l0: String, _l1: bool) -> void:
	_clear_grid()
	for c in message_box.get_children():
		c.queue_free()
	message_box.visible = true
	var _l2 := wrapped(text(_l0, 15, _pc("dim")))
	message_box.add_child(gap(24))
	message_box.add_child(_l2)
	message_box.add_child(gap(24))
	if _l1:
		var _l3 := _pill(words().line("retry", opts.get("retry")), Color(0, 0, 0, 0), _pc("accent2"),
			_pc("accent2"), 15, reload, false)
		fit_label_share(_l3)
		_l3.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		message_box.add_child(_l3)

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
	var _l5 := box(_card_fill(), _pc("cardLine"), 1, _card_radius())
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
	var _l9 := box(_card_fill(), _l2, 2, _l7 / 2.0)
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
	var _l12 := text(initial(str(_l0.get("handle", "")) if _l0.get("handle") != null else ""), 17, _l3, true, _display_font(),
		false, TygaZenTheme.TypeRole.HEADING)
	_l12.name = INITIAL_NAME
	_l12.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l12.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l12.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_l8.add_child(_l12)
	_l4.set_meta("face", _l8)
	_l6.add_child(_l8)
	var _l13 := str(_l0["avatarUrl"]) if _l0.get("avatarUrl") is String else ""
	if not _l13.is_empty():
		_avatar(_l13, _l10)
	_l6.add_child(gap(_gap("face_handle")))
	var _l14 := str(_l0.get("handle", "")) if _l0.get("handle") != null else ""
	var _l15 := text(_l14, 14, _pc("text"), true)
	_l15.add_to_group(HANDLE_CLASS)
	_l15.set_meta("full", _l14)
	_l15.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l15.autowrap_mode = TextServer.AUTOWRAP_OFF
	_l15.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	_l4.set_meta("handle", _l15)
	_l6.add_child(_l15)
	_l6.add_child(gap(_gap("handle_when")))
	var when := text(since_text(_l0.get("since"), words().line("since")), 11, _l3, false, null, false, TygaZenTheme.TypeRole.CAPTION)
	when.add_to_group(SINCE_CLASS)
	when.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l4.set_meta("since", when)
	_l6.add_child(when)
	_l6.add_child(gap(_gap("when_tier")))
	var _l16 := HBoxContainer.new()
	_l16.alignment = BoxContainer.ALIGNMENT_CENTER
	_l16.add_theme_constant_override("separation", 4)
	_l16.add_child(_badge_for(_l0.get("tier")))
	var _l17 := text(words().line("recruiter") if _l0.get("tier") == "recruiter" else words().line("one"), 12, _l2, true, null, false, TygaZenTheme.TypeRole.CAPTION)
	_l17.add_to_group(TIER_CLASS)
	_l4.set_meta("tier", _l17)
	_l16.add_child(_l17)
	_l6.add_child(_l16)
	var _l18 := text("#" + str(_l1 + 1), 9, _l3, false, _display_font(), false, TygaZenTheme.TypeRole.CAPTION)
	_l18.position = Vector2(_gap("number_left") - _gap("card_pad"), _gap("number_top") - _gap("card_top"))
	_l4.set_meta("number", _l18)
	var _l19 := Control.new()
	_l19.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l19.add_child(_l18)
	_l4.add_child(_l19)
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
		var _l6 := TygaZenImageBytes.texture(_l5)
		if _l6 != null:
			_l1.texture = _l6
			var _l7 := _l1.get_parent().get_node_or_null(INITIAL_NAME) if _l1.get_parent() != null else null
			if _l7 != null:
				_l7.queue_free())
	if _l2.request(_l0) != OK:
		_l2.queue_free()

static func initial(_l0: String) -> String:
	var _l1 := _l0.strip_edges().lstrip("@").strip_edges()
	return "?" if _l1.is_empty() else _l1.substr(0, 1).to_upper()

func _layout_table() -> Dictionary:
	return LAYOUT

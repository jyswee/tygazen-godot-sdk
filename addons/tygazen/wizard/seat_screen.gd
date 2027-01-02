class_name TygaZenSeatScreen
extends CanvasLayer

const TT := TygaZenTheme.TextTier
const TR := TygaZenTheme.TypeRole
const FX := preload("res://addons/tygazen/wizard/flex_box.gd")
const F := preload("res://addons/tygazen/wizard/seat_flow.gd")
const W := preload("res://addons/tygazen/wizard/wizard_screen.gd")

const ROOT_NAME := "tz-seat"
const CARD_NAME := "tz-seat-card"
const KICK_NAME := "tz-seat-player"
const HEADING_NAME := "tz-seat-heading"
const WHO_NAME := "tz-who"
const WHO_LINE_NAME := "tz-who-line"
const CALLSIGN_NAME := "tz-callsign"
const FACE_NAME := "tz-seat-face"
const FACE_IMAGE_NAME := "tz-seat-face-image"
const HANDLE_NAME := "tz-seat-handle"
const PAGE_NAME := "tz-seat-page"
const PAGE_IMAGE_NAME := "tz-seat-page-image"
const SCRIM_NAME := "tz-seat-scrim"
const SCROLL_NAME := "tz-seat-scroll"
const COL_SCROLL_NAME := "tz-seat-col-scroll"
const COLS_NAME := "tz-seat-cols"
const PAD_ASIDE_NAME := "tz-seat-pad-aside"
const ACTS_NAME := "tz-seat-acts"
const CHECK_NAME := "tz-seat-check"
const BAD_NAME := "tz-seat-error"
const PILL_PREFIX := "tz-seat-"
const ACTION_META := &"tz_seat_action"
const CHIP_PREFIX := "tz-seat-chip-"

const S1 := 4.0
const S2 := 8.0
const S3 := 12.0
const S4 := 16.0
const S6 := 24.0
const MIN_HIT := 44.0

var flow: TygaZenSeatFlow
var device: Variant = null
var on_done: Callable = Callable()
var theme: TygaZenTheme
var reduced_motion := false
var safe_area_override := Rect2()
var keyboard := TygaZenSoftKeyboard.new()
var nav: TygaZenNav

var _z: Node
var _given: TygaZenTheme
var _root: Control
var _bg: ColorRect
var _image: TextureRect
var _scrim: ColorRect
var _frame: Control
var _scroll: ScrollContainer
var _pad: MarginContainer
var _card: PanelContainer
var _col: TygaZenFlexBox
var _col_scroll: ScrollContainer
var _kb_open := false
var _card_vpad := 0.0
var _page_vpad := 0.0
var _shadow: Panel
var _tier: int = TT.DESKTOP
var _land := false
var _col_w := 0.0
var _aside_w := 0.0
var _win := Vector2.ZERO
var _last_vp := Vector2.ZERO
var _last_safe := Rect2()
var _layout := ""
var _who_field: LineEdit
var _code_field: LineEdit
var _callsign_field: LineEdit
var _who_line: Label
var _code_line: Label
var _boxes: Array = []
var _pills: Dictionary = {}
var _chips: Array = []
var _send_link: Button
var _face_image: TextureRect
var _closed := false
var _back_frame := -1
var _code_was: int = -1
var _tick_at := 0
var _code_focused := false
var _pictures: Dictionary = {}
var _circle: Shader

static func open(_l0: Node, _l1: String, _l2: int, _l3: Variant, _l4: TygaZenTheme, _l5: Callable,
		session_id := "", return_url := "") -> TygaZenSeatScreen:
	var _l6 := TygaZenSeatScreen.new()
	_l6.name = "TygaZenSeat" + str(TygaZenSeatFlow.seat_number(_l2))
	_l6.layer = TygaZenSdkView.OVER_GAME_LAYER
	_l6._z = _l0
	_l6._given = _l4
	_l6.device = _l3
	_l6.on_done = _l5
	_l6.flow = TygaZenSeatFlow.new(_l0, _l1, _l2, session_id, return_url)
	_l0.add_child(_l6)
	return _l6

func _ready() -> void:
	var _l0: TygaZenTheme = _given
	if _l0 == null:
		_l0 = _z.ScreenTheme() if _z != null and _z.has_method("ScreenTheme") else TygaZenTheme.default_theme()
	theme = _l0.legible()
	reduced_motion = theme.reduced_motion
	flow.changed.connect(_paint)
	flow.finished.connect(func(r: Dictionary) -> void: _close.call_deferred(r))
	_root = Control.new()
	_root.name = ROOT_NAME
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	_bg = ColorRect.new()
	_bg.name = PAGE_NAME
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_bg)
	var page := TygaZenPage.page_color(theme)
	if theme.dim_over_game:
		_bg.color = Color(0, 0, 0, theme.dim_alpha)
	else:
		_bg.color = page
		if theme.page_image != null:
			_image = TextureRect.new()
			_image.name = PAGE_IMAGE_NAME
			_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_image.texture = theme.page_image
			_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			_image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			_root.add_child(_image)
			_scrim = ColorRect.new()
			_scrim.name = SCRIM_NAME
			_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_scrim.color = TygaZenPage.scrim(theme, page)
			_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			_root.add_child(_scrim)
	_frame = Control.new()
	_frame.name = "tz-seat-frame"
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_frame)
	_scroll = ScrollContainer.new()
	_scroll.name = SCROLL_NAME
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_scroll.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_frame.add_child(_scroll)
	_pad = MarginContainer.new()
	_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pad.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll.add_child(_pad)
	var _l1 := CenterContainer.new()
	_l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pad.add_child(_l1)
	_card = PanelContainer.new()
	_card.name = CARD_NAME
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l1.add_child(_card)
	_card.sort_children.connect(_place_shadow)
	_col_scroll = ScrollContainer.new()
	_col_scroll.name = COL_SCROLL_NAME
	_col_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_col_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_col_scroll.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_col_scroll.set_meta(TygaZenNav.OWN_SCROLL_META, true)
	_card.add_child(_col_scroll)
	get_viewport().size_changed.connect(_relayout)
	if not reduced_motion:
		_root.modulate.a = 0.0
		create_tween().tween_property(_root, "modulate:a", 1.0, 0.2)
	_relayout()
	var _l2 := {"theme": theme, "surfaces": [theme.panel], "on_number": _answer_by_number, "on_enter": _on_enter,
		"step_key": func() -> Variant: return flow.screen, "pad_key_h": _pad_key_h, "pad_aside": _pad_aside}
	nav = TygaZenNav.attach(self, primary, back, device, _l2)

func _exit_tree() -> void:
	keyboard.dismiss()

func _relayout() -> void:
	if _closed or _frame == null:
		return
	var _l0 := get_viewport().get_visible_rect().size
	_last_vp = _l0
	_win = TygaZenPage.window_points(_l0)
	_tier = TygaZenPage.tier(_win.x, _win.y)
	_land = _tier == TT.PHONE and _win.x > _win.y
	var _l1 := 1.0 / maxf(0.0001, TygaZenDevice.pt_per_vp(_l0))
	_frame.scale = Vector2(_l1, _l1)
	_frame.position = Vector2.ZERO
	_frame.size = _l0 / _l1
	var _l2 := safe_area()
	_last_safe = _l2
	_scroll.position = _l2.position / _l1
	_scroll.size = _l2.size / _l1
	var _l3 := _kb_page_vpad() if _kb_open else _page_vpad_normal()
	_pad.add_theme_constant_override("margin_left", roundi(S4))
	_pad.add_theme_constant_override("margin_top", roundi(_l3))
	_pad.add_theme_constant_override("margin_right", roundi(S4))
	_pad.add_theme_constant_override("margin_bottom", roundi(_l3))
	var _l4 := _scroll.size.x - 2.0 * S4
	_col_w = minf(TygaZenPage.column_width(_win.x, _win.y), floorf(_l4))
	_card.custom_minimum_size.x = _col_w if _aside_w <= 0.0 else minf(_aside_w, floorf(_l4))
	var _l5 := _flat(theme.panel, theme.panel_radius)
	_l5.set_border_width_all(roundi(theme.panel_stroke_width))
	_l5.border_color = theme.panel_stroke
	_l5.content_margin_left = _card_pad_h()
	_l5.content_margin_right = _card_pad_h()
	_l5.content_margin_top = _card_vpad_normal() if not _kb_open or _land else S4
	_l5.content_margin_bottom = _l5.content_margin_top
	_card.add_theme_stylebox_override("panel", _l5)
	_card_vpad = _l5.content_margin_top + float(_l5.border_width_top)
	_page_vpad = _l3
	if _shadow != null:
		_shadow.queue_free()
		_shadow = null
	if _tier != TT.PHONE and theme.shadow_offset > 0.0:
		_shadow = Panel.new()
		_shadow.name = "tz-seat-shadow"
		_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_shadow.show_behind_parent = true
		_shadow.add_theme_stylebox_override("panel", _flat(theme.panel_shadow, theme.panel_radius))
		_card.add_child(_shadow)
	_layout = ""
	_paint()

func _page_vpad_normal() -> float:
	return S4 if _tier == TT.PHONE else S6

func _card_vpad_normal() -> float:
	return S2 if _land else (S4 + S1 if _tier == TT.PHONE else S6)

func _kb_page_vpad() -> float:
	return 0.0 if _land else S4

func _col_room(_l0: bool) -> float:
	var _l1 := 0.0
	var _l2 := _card.get_theme_stylebox("panel") as StyleBoxFlat if _card != null else null
	if _l2 != null:
		_l1 = float(_l2.border_width_top)
	var page := _kb_page_vpad() if _l0 else _page_vpad_normal()
	var card := (_card_vpad_normal() if _land else S4) if _l0 else _card_vpad_normal()
	return floorf(_scroll.size.y - 2.0 * page - 2.0 * (card + _l1))

func _col_over() -> bool:
	return _col != null and _col_scroll != null and _col.get_combined_minimum_size().y > _col_room(false) + 0.5

func _pad_key_h(_l0: String, _l1: float) -> float:
	if _col == null or _scroll == null:
		return 0.0
	var _l2 := TygaZenDevice.viewport_pt(get_viewport().get_visible_rect().size).y < 480.0
	var _l3 := TygaZenNav.pad_measures(_l0, _l1, 52.0, _l2)
	if _col.get_combined_minimum_size().y + 8.0 + float(_l3.height) > _col_room(true) + 0.5:
		return TygaZenNav.MIN_HIT
	return 0.0

func _pad_aside(_l0: Control, _l1: String) -> Dictionary:
	if not _land or _closed or _col_scroll == null or not _col_scroll.is_ancestor_of(_l0) or _card == null:
		return {}
	var _l2 := get_viewport().get_visible_rect().size
	var _l3 := TygaZenDevice.viewport_pt(_l2).y < 480.0
	var _l4 := floorf(_scroll.size.x - 2.0 * S4)
	var _l5 := _l4 - 2.0 * _card_pad_h()
	var _l6 := ceilf(TygaZenNav.pad_need_wide()) if _l1 != "numeric" \
		else float(TygaZenNav.pad_measures(_l1, inner_width(), TygaZenNav.MIN_HIT, _l3).width)
	var _l7 := S3
	var _l8 := floorf(_l5 - _l6 - _l7)
	if _l8 < 160.0:
		return {}
	var _l9 := FX.make(true, COLS_NAME)
	_l9.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l9.align_items = FX.Align.CENTER
	var _l10 := _col_scroll.get_index()
	_card.remove_child(_col_scroll)
	_l9.add_child(_col_scroll)
	FX.fixed(_col_scroll, _l8)
	var _l11 := FX.make(false, PAD_ASIDE_NAME)
	_l11.justify = FX.Justify.CENTER
	FX.fixed(_l11, _l6)
	FX.margins(_l11, 0, 0, _l7, 0)
	TygaZenNav.mark_pad_column(_l11)
	_l9.add_child(_l11)
	_card.add_child(_l9)
	_card.move_child(_l9, _l10)
	_aside_w = _l4
	_card.custom_minimum_size.x = _l4
	_fit_column()
	var _l12 := func() -> void:
		_aside_w = 0.0
		if not is_instance_valid(_l9):
			return
		if is_instance_valid(_col_scroll) and _col_scroll.get_parent() == _l9:
			_l9.remove_child(_col_scroll)
			if _col_scroll.has_meta("fx_fixed"):
				_col_scroll.remove_meta("fx_fixed")
			if is_instance_valid(_card):
				_card.add_child(_col_scroll)
				_card.move_child(_col_scroll, mini(_l9.get_index(), _card.get_child_count() - 1))
		if _l9.get_parent() != null:
			_l9.get_parent().remove_child(_l9)
		_l9.queue_free()
		if is_instance_valid(_card):
			_card.custom_minimum_size.x = _col_w
		_fit_column()
	return {"slot": _l11, "width": _l6, "undo": _l12, "wide": _l1 != "numeric"}

func _fit_column() -> void:
	if _col == null or _col_scroll == null:
		return
	var _l0 := floorf(_scroll.size.y - 2.0 * _page_vpad - 2.0 * _card_vpad)
	var _l1 := maxf(0.0, minf(ceilf(_col.get_combined_minimum_size().y), _l0))
	if absf(_col_scroll.custom_minimum_size.y - _l1) >= 0.5:
		_col_scroll.custom_minimum_size.y = _l1

func _place_shadow() -> void:
	if _shadow != null and is_instance_valid(_shadow):
		_shadow.position = Vector2(theme.shadow_offset, theme.shadow_offset)
		_shadow.size = _card.size

func safe_area() -> Rect2:
	var _l0 := get_viewport().get_visible_rect()
	if safe_area_override.has_area():
		return safe_area_override.intersection(_l0)
	if not (OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")):
		return _l0
	var _l1 := Vector2(DisplayServer.window_get_size())
	var _l2 := Rect2(DisplayServer.get_display_safe_area())
	if _l1.x <= 0 or _l1.y <= 0 or not _l2.has_area():
		return _l0
	var _l3 := TygaZenDevice.px_per_vp(_l0.size)
	var _l4 := (_l1 - _l0.size * _l3) * 0.5
	_l2.position -= Vector2(DisplayServer.window_get_position())
	var r := Rect2((_l2.position - _l4) / _l3, _l2.size / _l3).intersection(_l0)
	return r if r.has_area() else _l0

func _process(_l0: float) -> void:
	if _closed or _frame == null:
		return
	if safe_area() != _last_safe or get_viewport().get_visible_rect().size != _last_vp:
		_relayout()
	keyboard.tick()
	var _l1 := nav != null and nav.pad_keyboard() != null and (_land or _col_over())
	if _l1 != _kb_open:
		_kb_open = _l1
		_page_vpad = _kb_page_vpad() if _kb_open else _page_vpad_normal()
		_pad.add_theme_constant_override("margin_top", roundi(_page_vpad))
		_pad.add_theme_constant_override("margin_bottom", roundi(_page_vpad))
		var _l2 := _card.get_theme_stylebox("panel") as StyleBoxFlat
		if _l2 != null and not _land:
			_l2.content_margin_top = S4 if _kb_open else _card_vpad_normal()
			_l2.content_margin_bottom = _l2.content_margin_top
			_card_vpad = _l2.content_margin_top + float(_l2.border_width_top)
	_fit_column()
	if flow.ticking() and Time.get_ticks_msec() >= _tick_at:
		_tick_at = Time.get_ticks_msec() + 1000
		_paint()

func _answer_by_number(_l0: int) -> bool:
	if flow.screen != F.Screen.INVITE or flow.check_token.is_empty() or _l0 > flow.check_options.size():
		return false
	flow.answer_check(flow.check_options[_l0 - 1])
	return true

func _on_enter(_l0: Control) -> void:
	if _l0 == _code_field and _code_field != null:
		if flow.code != null and flow.code.can_submit_code():
			flow.submit_code()
		return
	primary()

func _notification(_l0: int) -> void:
	if _l0 == NOTIFICATION_WM_GO_BACK_REQUEST:
		back()

func back() -> void:
	var _l0 := Engine.get_process_frames()
	if _l0 == _back_frame or _closed:
		return
	_back_frame = _l0
	if TygaZenSoftKeyboard.touch() and keyboard.dismiss():
		return
	flow.back()

func primary() -> void:
	if not _closed:
		flow.primary()

func close() -> void:
	_close({})

func _close(r: Dictionary) -> void:
	if _closed:
		return
	_closed = true
	var _l0 := r if not r.is_empty() else (flow.result if flow.done() else flow._cancelled())
	flow.destroy()
	keyboard.dismiss()
	queue_free()
	var _l1 := on_done
	on_done = Callable()
	if _l1.is_valid():
		_l1.call(_l0)

func closed() -> bool:
	return _closed

func primary_action() -> Control:
	for _l0 in _pills.values():
		if is_instance_valid(_l0) and _l0.has_meta(TygaZenNav.PRIMARY_META):
			return _l0
	return null

func back_action() -> Control:
	var _l0: Variant = _pills.get("back")
	return _l0 if _l0 != null and is_instance_valid(_l0) else null

func first_focus() -> Control:
	for _l0 in [_who_field, _code_field, _callsign_field]:
		if _l0 != null and is_instance_valid(_l0) and _l0.has_meta(TygaZenNav.FIRST_META) and TygaZenNav.focusable(_l0):
			return _l0
	return primary_action()

func focusables() -> Array[Control]:
	var _l0: Array[Control] = []
	if nav != null:
		for _l1 in nav.order():
			if _l1 is Control:
				_l0.append(_l1)
	return _l0

func pad_keyboard_open() -> bool:
	return nav != null and nav.pad_keyboard() != null

func card() -> PanelContainer:
	return _card

func page() -> ColorRect:
	return _bg

func tier() -> int:
	return _tier

func column_width() -> float:
	return _col_w

func who_field() -> LineEdit:
	return _who_field if _who_field != null and is_instance_valid(_who_field) else null

func code_field() -> LineEdit:
	return _code_field if _code_field != null and is_instance_valid(_code_field) else null

func callsign_field() -> LineEdit:
	return _callsign_field if _callsign_field != null and is_instance_valid(_callsign_field) else null

func face_image() -> TextureRect:
	return _face_image if _face_image != null and is_instance_valid(_face_image) else null

func pill(_l0: String) -> TygaZenCandyButton:
	var _l1: Variant = _pills.get(_l0)
	return _l1 if _l1 != null and is_instance_valid(_l1) else null

func pills() -> Array:
	var _l0: Array = []
	for _l1 in _card.find_children("*", "TygaZenCandyButton", true, false):
		if _l1.has_meta(ACTION_META) and _l1.is_visible_in_tree():
			_l0.append([str(_l1.get_meta(ACTION_META)), (_l1 as TygaZenCandyButton).disabled, _l1.has_meta(TygaZenNav.PRIMARY_META)])
	return _l0

func texts() -> String:
	var _l0: PackedStringArray = []
	if _card == null:
		return ""
	_texts(_card, _l0)
	return " ".join(_l0)

func _texts(_l0: Node, _l1: PackedStringArray) -> void:
	for _l2 in _l0.get_children():
		if _l2 is CanvasItem and not (_l2 as CanvasItem).visible:
			continue
		if _l2 is Control and (_l2 as Control).has_meta(W.CODE_BOX_META):
			continue
		if _l2 is LineEdit:
			continue
		var _l3 := ""
		if _l2 is Label:
			_l3 = (_l2 as Label).text
		elif _l2 is Button:
			_l3 = (_l2 as Button).text
		if not _l3.strip_edges().is_empty():
			_l1.append(_l3.strip_edges())
		_texts(_l2, _l1)

func _layout_key() -> String:
	return "|".join([str(flow.screen), flow.check_question, str(flow.dead()), flow.notice, flow.code_error,
		str(not flow.check_error.is_empty())])

func _paint() -> void:
	if _card == null or _closed:
		return
	var _l0 := _layout_key()
	if _l0 != _layout:
		var _l1 := _layout.get_slice("|", 0) != str(flow.screen)
		var _l2 := ""
		if nav != null and nav.pad_keyboard() != null and nav._pad_field != null and is_instance_valid(nav._pad_field):
			_l2 = String(nav._pad_field.name) if not _l1 else ""
			nav.close_pad_keyboard()
		_layout = _l0
		_rebuild()
		if not _l2.is_empty():
			var _l3 := _card.find_child(_l2, true, false) as Control
			if _l3 != null:
				(func() -> void:
					if not _closed and is_instance_valid(_l3) and _l3.is_inside_tree() and nav != null:
						nav.open_pad_keyboard(_l3)).call_deferred()
	_patch()
	var _l4: int = flow.code.code_status if flow.code != null else -1
	if _l4 == TygaZenWizardController.CodeState.WRONG and _code_was == TygaZenWizardController.CodeState.SENDING \
			and nav != null and nav.pad_keyboard() == null and code_field() != null:
		nav.focus(code_field())
	_code_was = _l4

func _rebuild() -> void:
	if _col != null:
		_col_scroll.remove_child(_col)
		_col.queue_free()
	_col = FX.make(false, "tz-seat-col")
	_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	TygaZenNav.mark_pad_column(_col)
	_col_scroll.add_child(_col)
	_col_scroll.scroll_vertical = 0
	if _shadow != null:
		_card.move_child(_shadow, 0)
	_boxes.clear()
	_pills.clear()
	_chips.clear()
	_who_field = null
	_code_field = null
	_callsign_field = null
	_who_line = null
	_code_line = null
	_send_link = null
	_face_image = null
	_add(_kick())
	match flow.screen:
		F.Screen.INVITE:
			_build_invite()
		F.Screen.CODE:
			_build_code()
		F.Screen.SEATED:
			_build_seated()
		F.Screen.GUEST:
			_build_guest()
		_:
			_build_choose()

func _add(_l0: Control, _l1: float = S3) -> void:
	if _col.get_child_count() > 0:
		FX.margin_top(_l0, _l1)
	_col.add_child(_l0)
	_fit_column()

func _kick() -> Label:
	var _l0 := _text(w(F.player(flow.seat_index)).to_upper(), TR.CAPTION, theme.muted, true, true, -1, false)
	_l0.name = KICK_NAME
	_l0.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	(_l0.label_settings.font as FontVariation).spacing_glyph = roundi(_rs(TR.CAPTION) * 0.08)
	return _l0

func _heading(_l0: String) -> Label:
	var _l1 := _text(w(_l0).to_upper(), TR.TITLE, theme.heading, true, true, TR.HEADING, false)
	_l1.name = HEADING_NAME
	_l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l1.autowrap_mode = TextServer.AUTOWRAP_WORD
	_l1.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	var _l2 := float(ceili(theme.min_text(_tier)))
	_l1.resized.connect(func() -> void: fit_longest_word(_l1, _l2))
	var _l3: Array = theme.shadow(Color(0, 0, 0, 0.55), Vector2(0, 1.5))
	if not _l3.is_empty():
		_l1.label_settings.shadow_size = 2
		_l1.label_settings.shadow_color = _l3[0]
		_l1.label_settings.shadow_offset = _l3[1]
	TygaZenTitleGlyphs.treat(_l1, theme, float(_l1.label_settings.font_size))
	return _l1

static func fit_longest_word(_l0: Label, _l1: float) -> void:
	var _l2 := _l0.label_settings
	var _l3 := _l0.size.x
	if _l2 == null or _l2.font == null or _l0.text.strip_edges().is_empty() or _l3 <= 1.0:
		return
	var _l4 := 0.0
	for _l5 in _l0.text.split(" ", false):
		_l4 = maxf(_l4, _l2.font.get_string_size(_l5, HORIZONTAL_ALIGNMENT_LEFT, -1, _l2.font_size).x)
	if _l4 <= _l3 + 0.5:
		return
	var _l6 := maxi(int(_l1), floori(_l2.font_size * _l3 / _l4))
	if _l6 < _l2.font_size:
		_l2.line_spacing += TygaZenTheme.line_height(TR.HEADING) * (_l6 - _l2.font_size) \
			- _l2.font.get_height(_l6) + _l2.font.get_height(_l2.font_size)
		_l2.font_size = _l6
		_l0.set_meta(TygaZenCandyButton.SHRUNK_META, true)

func _body(_l0: String) -> Label:
	var _l1 := _text(_l0, TR.BODY, theme.ink)
	_l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return _l1

func _muted(_l0: String) -> Label:
	var _l1 := _text(_l0, TR.CAPTION, theme.muted)
	_l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return _l1

func _bad(_l0: String) -> Label:
	var _l1 := _text(_l0, TR.CAPTION, theme.field_error, true)
	_l1.name = BAD_NAME
	_l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return _l1

func _field_label(_l0: String, _l1: bool) -> Label:
	var _l2 := _text(_l0, TR.CAPTION, theme.ink, true)
	if _l1:
		_l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return _l2

func _line(_l0: String, _l1: bool) -> Label:
	var _l2 := _text("", TR.CAPTION, theme.muted)
	_l2.name = _l0
	_l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if _l1 else HORIZONTAL_ALIGNMENT_LEFT
	_l2.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_l2.custom_minimum_size.y = ceilf(2.0 * _rs(TR.CAPTION) * TygaZenTheme.line_height(TR.CAPTION))
	return _l2

func _set_line(_l0: Label, _l1: String, _l2: bool) -> void:
	var _l3 := w(_l1)
	if _l0.text != _l3:
		_l0.text = _l3
	_l0.label_settings.font_color = theme.field_error if _l2 else theme.muted
	TygaZenTheme.set_face(_l0.label_settings.font as FontVariation, theme.role_font(TR.CAPTION, theme.body),
			theme.role_bold(TR.CAPTION, _l2))

func _build_choose() -> void:
	_add(_heading(F.CHOOSE_TITLE))
	_add(_body(F.CHOOSE_BODY))
	var _l0 := FX.make(false, "tz-seat-choices")
	_l0.add_child(_pill("tygazen", F.HAVE_TYGAZEN, true, flow.choose_tygazen))
	_l0.add_child(FX.margin_top(_pill("guest", F.AS_GUEST, false, flow.choose_guest), S3))
	_l0.add_child(FX.margin_top(_muted(F.GUEST_NOTE), S2))
	_add(_l0, S4)
	_add(_acts([_pill("back", F.BACK, false, back)]))

func _build_invite() -> void:
	_add(_heading(F.INVITE_TITLE))
	var _l0 := FX.make(false, "tz-seat-who")
	_l0.add_child(_field_label(F.WHO_LABEL, false))
	_who_field = _field(WHO_NAME, flow.who, 254, false)
	TygaZenNav.mark_first(_who_field)
	_who_field.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_EMAIL_ADDRESS
	_who_field.text_changed.connect(flow.set_who)
	keyboard.field(_who_field, flow.send)
	_l0.add_child(FX.margin_top(_who_field, S2))
	_who_line = _line(WHO_LINE_NAME, false)
	_l0.add_child(FX.margin_top(_who_line, S2))
	_add(_l0)
	if not flow.check_token.is_empty():
		var _l1 := FX.make(false, CHECK_NAME)
		_l1.add_child(_body(flow.check_question))
		var _l2 := HFlowContainer.new()
		_l2.name = "tz-seat-chips"
		_l2.alignment = FlowContainer.ALIGNMENT_CENTER
		_l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l2.add_theme_constant_override("h_separation", roundi(S2))
		_l2.add_theme_constant_override("v_separation", roundi(S2))
		for _l3 in flow.check_options:
			_l2.add_child(_chip(_l3))
		_l1.add_child(FX.margin_top(_l2, S1))
		if not flow.check_error.is_empty():
			_l1.add_child(FX.margin_top(_bad(flow.check_error), S2))
		_add(_l1)
	elif not flow.check_error.is_empty():
		_add(_bad(flow.check_error))
	var _l4 := _pill("back", F.BACK, false, back)
	var _l5 := _pill("send", F.SENDING if flow.busy else F.SEND_CODE, true, flow.send)
	_add(_acts([_l4, _l5]), S4)

func _build_code() -> void:
	_add(_heading(F.CODE_TITLE))
	_add(_body(F.code_sent_to(flow.who.strip_edges() if flow.sent_to.is_empty() else flow.sent_to)))
	_add(_field_label(F.CODE_LABEL, true), S4)
	_add(_code_row())
	_code_line = _line(W.CODE_LINE_NAME, true)
	_add(_code_line)
	if not flow.notice.is_empty():
		_add(_muted(flow.notice))
	var _l0 := _pill("back", F.BACK, false, back)
	var _l1: TygaZenCandyButton
	if flow.dead():
		_l1 = _pill("resend", _send_again_text(), true, flow.resend)
	else:
		_l1 = _pill("signIn", F.SIGN_IN, true, flow.submit_code)
	_add(_acts([_l0, _l1]), S4)
	if not flow.code_error.is_empty():
		_add(_bad(flow.code_error))
	var _l2 := HFlowContainer.new()
	_l2.name = W.CODE_LINKS_NAME
	W.quiet_row(_l2)
	_l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not flow.dead():
		_send_link = _link(W.SEND_AGAIN_NAME, _send_again_text(), flow.resend)
		_l2.add_child(_send_link)
	_l2.add_child(_link(W.OTHER_EMAIL_NAME, F.OTHER_EMAIL, flow.other_email))
	_add(_l2)

func _build_seated() -> void:
	_add(_face(str(flow.redeemed.get("avatar_url", "")) if flow.redeemed.get("avatar_url") != null else ""))
	var _l0 := _text(str(flow.redeemed.get("handle", "")) if flow.redeemed.get("handle") != null else "", TR.TITLE, theme.ink,
		true, true, -1, false)
	_l0.name = HANDLE_NAME
	_l0.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_add(_l0)
	_add(_body(F.SEATED))
	_add(_acts([_pill("play", F.PLAY, true, flow.play)]))

func _build_guest() -> void:
	_add(_face(""))
	var _l0 := FX.make(false, "tz-seat-callsign-box")
	_l0.add_child(_field_label(F.CALLSIGN_LABEL, true))
	_callsign_field = _field(CALLSIGN_NAME, flow.callsign, F.CALLSIGN_MAX, true)
	TygaZenNav.mark_first(_callsign_field)
	_callsign_field.set_meta(TygaZenNav.KIND_META, "callsign")
	_callsign_field.text_changed.connect(_on_callsign)
	keyboard.field(_callsign_field, flow.play)
	_l0.add_child(FX.margin_top(_callsign_field, S2))
	_add(_l0)
	_add(_acts([_pill("play", F.PLAY, true, flow.play)]))

func _on_callsign(_l0: String) -> void:
	var _l1 := _l0.to_upper()
	if _l1 != _l0 and _callsign_field != null:
		var _l2 := _callsign_field.caret_column
		_callsign_field.text = _l1
		_callsign_field.caret_column = _l2
	flow.set_callsign(_l1)

func _send_again_text() -> String:
	if flow.resending:
		return F.SENDING
	return F.SEND_AGAIN if flow.can_resend() else F.send_again_in(flow.resend_wait())

func _patch() -> void:
	match flow.screen:
		F.Screen.INVITE:
			if _who_field != null and is_instance_valid(_who_field):
				if _who_field.text != flow.who:
					_who_field.text = flow.who
					_who_field.caret_column = flow.who.length()
				_who_field.editable = not flow.busy
				_alpha(_who_field, 0.7 if flow.busy else 1.0)
				_field_border(_who_field, theme.field_error if not flow.error.is_empty() else theme.field_stroke)
			if _who_line != null:
				_set_line(_who_line, flow.error if not flow.error.is_empty() else F.WHO_HELPER, not flow.error.is_empty())
			_set_pill("send", F.SENDING if flow.busy else F.SEND_CODE, not flow.can_send())
			_set_pill("back", F.BACK, flow.busy)
			for _l0 in _chips:
				if is_instance_valid(_l0):
					_chip_state(_l0, str(_l0.get_meta("tz_word")) == flow.answer, flow.busy)
		F.Screen.CODE:
			var _l0 := flow.code
			if _l0 != null and _code_field != null and is_instance_valid(_code_field):
				var _l1 := _l0.code_boxes_enabled()
				var _l2 := _l0.code_sending()
				var _l3 := _l0.code_line_is_error()
				if _code_field.text != _l0.typed_code:
					_code_field.text = _l0.typed_code
					_code_field.caret_column = _l0.typed_code.length()
				_code_field.editable = _l1
				_code_field.mouse_filter = Control.MOUSE_FILTER_STOP if _l1 else Control.MOUSE_FILTER_IGNORE
				_code_field.focus_mode = Control.FOCUS_ALL if _l1 else Control.FOCUS_NONE
				var _l4 := mini(_l0.typed_code.length(), TygaZenWizardController.CODE_LENGTH - 1)
				for _l5 in _boxes.size():
					var _l6: Panel = _boxes[_l5][0]
					var _l7: Label = _boxes[_l5][1]
					_l7.text = _l0.typed_code[_l5] if _l5 < _l0.typed_code.length() else ""
					var _l8 := _code_focused and _l1 and not _l2 and _l5 == _l4
					var _l9 := _flat(theme.field, _box_r())
					_l9.set_border_width_all(3 if _l3 or _l8 else 2)
					_l9.border_color = theme.field_error if _l3 else (theme.accent if _l8 else theme.field_stroke)
					_l6.add_theme_stylebox_override("panel", _l9)
					_alpha(_l6, 1.0 if _l1 else TygaZenCandyButton.DISABLED_OPACITY)
				if _code_line != null:
					_set_line(_code_line, _l0.code_line(), _l3)
				_set_pill("signIn", F.SIGNING_IN if _l2 else F.SIGN_IN, not _l0.can_submit_code() or _l2)
			_set_pill("resend", _send_again_text(), not flow.can_resend() or flow.resending)
			if _send_link != null and is_instance_valid(_send_link):
				var _l10 := flow.can_resend() and not flow.resending
				_set_link_text(_send_link, _send_again_text())
				_send_link.disabled = not _l10
				_alpha(_send_link, 1.0 if _l10 else TygaZenCandyButton.DISABLED_OPACITY)
		F.Screen.GUEST:
			if _callsign_field != null and is_instance_valid(_callsign_field) and _callsign_field.text != flow.callsign.to_upper():
				_callsign_field.text = flow.callsign.to_upper()
				_callsign_field.caret_column = _callsign_field.text.length()

func w(_l0: String) -> String:
	return theme.word(_l0)

func _rs(_l0: int) -> int:
	return theme.role_size(_l0, _tier)

func _card_pad_h() -> float:
	return S4 if _tier == TT.PHONE else S6

func inner_width() -> float:
	return _col_w - 2.0 * _card_pad_h() - 2.0 * theme.panel_stroke_width

func pill_height() -> float:
	return 44.0 if _land else maxf(theme.button_height, 52.0 if _tier == TT.PHONE else 56.0)

func _field_h() -> float:
	return 44.0 if _land else (48.0 if _tier == TT.PHONE else 56.0)

func _box_r() -> float:
	return 12.0 if theme.panel_radius > 0.0 else 0.0

func _font(_l0: Font, _l1: bool, _l2: float) -> FontVariation:
	var _l3 := FontVariation.new()
	TygaZenTheme.set_face(_l3, _l0, _l1)
	_l3.spacing_glyph = roundi(_l2)
	return _l3

func _text(_l0: String, _l1: int, _l2: Color, _l3 := false, _l4 := false, _l5 := -1, _l6 := true) -> Label:
	var _l7 := Label.new()
	_l7.text = w(_l0) if _l6 else _l0
	_l7.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_l7.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l7.set_meta(W.ROLE_META, _l1)
	var _l8 := LabelSettings.new()
	_l8.font_size = _rs(_l1)
	_l8.font_color = _l2
	var _l9: Font = theme.display if _l4 and theme.display != null else theme.body
	var _l10: Font = theme.role_font(_l5 if _l5 >= 0 else _l1, _l9)
	_l8.font = _font(_l10, theme.role_bold(_l1, _l3), 0.0)
	_l8.line_spacing = TygaZenTheme.line_height(_l1) * _l8.font_size - _l8.font.get_height(_l8.font_size)
	_l7.label_settings = _l8
	TygaZenTheme.hold_reference(_l7, _l0, _l1, _tier, _l3, _l4,
		2.0 * (theme.panel_stroke_width - TygaZenTheme.reference_look().panel_stroke_width))
	return _l7

func _pill(_l0: String, _l1: String, primary: bool, _l2: Callable) -> TygaZenCandyButton:
	var _l3 := TygaZenCandyButton.make(w(_l1), theme, primary, _rs(TR.BUTTON), pill_height(), ceili(theme.min_text(_tier)),
		reduced_motion)
	_l3.name = PILL_PREFIX + _l0
	_l3.set_meta(ACTION_META, _l0)
	if primary:
		TygaZenNav.mark_primary(_l3)
	_l3.focus_mode = Control.FOCUS_ALL
	_l3.pressed.connect(_l2)
	_pills[_l0] = _l3
	return _l3

func _set_pill(_l0: String, _l1: String, _l2: bool) -> void:
	var _l3 := pill(_l0)
	if _l3 == null:
		return
	var _l4 := w(_l1).to_upper()
	if _l3._label.text != _l4:
		_l3._label.text = _l4
		_l3._fit_label()
	if _l3.disabled != _l2:
		_l3.disabled = _l2
	if _l3.disabled_look != _l2:
		_l3.set_disabled_look(_l2)

func _acts(pills: Array) -> Control:
	var _l0 := 0.0
	for _l1 in pills:
		_l0 += (_l1 as TygaZenCandyButton).measured_need()
	_l0 += S3 * (pills.size() - 1)
	var _l2 := pills.size() > 1 and _l0 <= inner_width() + 0.5
	var _l3 := FX.make(_l2, ACTS_NAME)
	var _l4 := 0
	for _l1 in pills:
		var _l5 := _l1 as Control
		if _l2:
			FX.grow(_l5, 1.0, true)
			if _l4 > 0:
				FX.margins(_l5, 0.0, 0.0, S3, 0.0)
		elif _l4 > 0:
			FX.margin_top(_l5, S3)
		_l3.add_child(_l5)
		_l4 += 1
	return _l3

func _link(_l0: String, _l1: String, _l2: Callable) -> Button:
	var _l3 := Button.new()
	_l3.name = _l0
	_l3.set_meta(W.LINK_META, true)
	_l3.focus_mode = Control.FOCUS_ALL
	_l3.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var _l4 := _flat(theme.field, MIN_HIT * 0.5)
	_l4.set_border_width_all(W.QUIET_STROKE)
	_l4.border_color = theme.field_stroke
	_l4.content_margin_left = W.QUIET_PAD
	_l4.content_margin_right = W.QUIET_PAD
	for _l5 in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		_l3.add_theme_stylebox_override(_l5, _l4)
	var _l6 := _text(_l1, TR.CAPTION, theme.field_ink)
	_l6.autowrap_mode = TextServer.AUTOWRAP_OFF
	_l6.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l6.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_l6.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l3.add_child(_l6)
	_size_link(_l3, _l6)
	_l3.pressed.connect(_l2)
	if theme.gloss:
		var _l7: Array = theme.pill_label(false)
		var _l8 := TygaZenCandyPill.label_inks(theme.secondary, _l7[0], _l7[1])
		var _l9 := TygaZenCandyPill.dress(_l3, MIN_HIT, -1.0, theme.secondary, _l7[0], _l7[1], theme.reduced_motion, Color(0, 0, 0, 0), "")
		_l6.label_settings.font_color = _l8[0]
		if _l8[1].a > 0.0:
			_l6.label_settings.outline_color = _l8[1]
			_l6.label_settings.outline_size = 1
		_l9.carry(_l6)
	return _l3

func _size_link(_l0: Button, _l1: Label) -> void:
	var _l2 := _l1.label_settings
	var _l3 := _l2.font.get_string_size(_l1.text, HORIZONTAL_ALIGNMENT_LEFT, -1, _l2.font_size).x
	_l0.custom_minimum_size = Vector2(maxf(MIN_HIT, ceilf(_l3) + 2.0 * W.QUIET_PAD), MIN_HIT)

func _alpha(_l0: Control, _l1: float) -> void:
	if nav != null and is_instance_valid(nav):
		nav.set_alpha(_l0, _l1)
	elif _l0 != null and is_instance_valid(_l0):
		_l0.modulate.a = _l1

func _set_link_text(_l0: Button, _l1: String) -> void:
	for _l2 in _l0.get_children():
		if _l2 is Label:
			var _l3 := w(_l1)
			if (_l2 as Label).text != _l3:
				(_l2 as Label).text = _l3
				_size_link(_l0, _l2)
				(_l2 as Label).queue_redraw()
			return

func _field(_l0: String, _l1: String, _l2: int, _l3: bool) -> LineEdit:
	var _l4 := LineEdit.new()
	_l4.name = _l0
	_l4.text = _l1.to_upper() if _l3 else _l1
	_l4.max_length = _l2
	_l4.caret_blink = true
	_l4.set_meta(W.ROLE_META, TR.BODY)
	_l4.add_theme_font_size_override("font_size", _rs(TR.BODY))
	var _l5: Font = theme.display if _l3 and theme.display != null else theme.body
	_l4.add_theme_font_override("font", _font(_l5, theme.role_bold(TR.BODY, _l3),
		roundf(_rs(TR.BODY) * 0.04 * 10.0) / 10.0 if _l3 else 0.0))
	_l4.add_theme_color_override("font_color", theme.field_ink)
	_l4.add_theme_color_override("font_uneditable_color", theme.field_ink)
	_l4.add_theme_color_override("font_placeholder_color", theme.muted)
	_l4.add_theme_color_override("caret_color", theme.field_ink)
	_l4.add_theme_constant_override("minimum_character_width", 0)
	_l4.custom_minimum_size = Vector2(0, _field_h())
	if _l3:
		_l4.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_field_border(_l4, theme.field_stroke)
	return _l4

func _field_border(_l0: LineEdit, _l1: Color) -> void:
	var _l2 := _flat(theme.field, _box_r())
	_l2.set_border_width_all(2)
	_l2.border_color = _l1
	_l2.content_margin_left = S3
	_l2.content_margin_right = S3
	for _l3 in ["normal", "focus", "read_only"]:
		_l0.add_theme_stylebox_override(_l3, _l2)

func _chip(_l0: String) -> Button:
	var _l1 := Button.new()
	_l1.name = CHIP_PREFIX + _l0
	_l1.set_meta("tz_word", _l0)
	_l1.text = _l0
	_l1.focus_mode = Control.FOCUS_ALL
	_l1.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_l1.set_meta(W.ROLE_META, TR.BODY)
	_l1.custom_minimum_size = Vector2(MIN_HIT, MIN_HIT)
	_l1.add_theme_font_size_override("font_size", _rs(TR.BODY))
	for _l2 in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color",
			"font_disabled_color"]:
		_l1.add_theme_color_override(_l2, theme.field_ink)
	_l1.pressed.connect(func() -> void: flow.answer_check(_l0))
	_chips.append(_l1)
	_chip_state(_l1, _l0 == flow.answer, flow.busy)
	return _l1

func _chip_state(_l0: Button, _l1: bool, _l2: bool) -> void:
	var _l3 := _flat(theme.field, 22.0)
	_l3.set_border_width_all(3 if _l1 else 2)
	_l3.border_color = theme.ink if _l1 else theme.field_stroke
	_l3.content_margin_left = S3
	_l3.content_margin_right = S3
	for _l4 in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		_l0.add_theme_stylebox_override(_l4, _l3)
	_l0.add_theme_font_override("font", _font(theme.body, _l1, 0.0))
	_l0.set_meta("tz_on", _l1)
	_l0.disabled = _l2
	_l0.modulate.a = TygaZenCandyButton.DISABLED_OPACITY if _l2 else 1.0

func _code_row() -> Control:
	var _l0 := inner_width()
	var _l1 := S2
	var _l2 := minf(48.0, floorf((_l0 - 5.0 * _l1) / 6.0))
	if _l2 < MIN_HIT:
		_l1 = S1
		_l2 = minf(48.0, floorf((_l0 - 5.0 * _l1) / 6.0))
	var _l3 := Control.new()
	_l3.name = W.CODE_ROW_NAME
	_l3.custom_minimum_size = Vector2(6.0 * _l2 + 5.0 * _l1, _l2)
	_l3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FX.align(_l3, FX.Align.CENTER)
	for _l4 in TygaZenWizardController.CODE_LENGTH:
		var _l5 := Panel.new()
		_l5.name = W.CODE_BOX_NAME
		_l5.set_meta(W.CODE_BOX_META, W.CODE_BOX_NAME)
		_l5.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l5.position = Vector2(_l4 * (_l2 + _l1), 0)
		_l5.size = Vector2(_l2, _l2)
		var _l6 := _text("", TR.TITLE, theme.field_ink, true, true, -1, false)
		_l6.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_l6.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_l6.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_l5.add_child(_l6)
		_l3.add_child(_l5)
		_boxes.append([_l5, _l6])
	var _l7 := LineEdit.new()
	_l7.name = W.CODE_FIELD_NAME
	_l7.text = flow.code.typed_code if flow.code != null else ""
	_l7.max_length = 24
	TygaZenNav.mark_first(_l7)
	TygaZenNav.mark_ring_parent(_l7)
	_l7.set_meta(TygaZenNav.KIND_META, "numeric")
	_l7.set_meta(TygaZenNav.MAX_META, TygaZenWizardController.CODE_LENGTH)
	_l7.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l7.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	_l7.selecting_enabled = false
	_l7.add_theme_constant_override("minimum_character_width", 0)
	var _l8 := Color(0, 0, 0, 0)
	for _l9 in ["normal", "focus", "read_only"]:
		_l7.add_theme_stylebox_override(_l9, StyleBoxEmpty.new())
	for _l10 in ["font_color", "font_uneditable_color", "font_placeholder_color", "font_selected_color", "caret_color",
			"selection_color", "font_outline_color", "clear_button_color"]:
		_l7.add_theme_color_override(_l10, _l8)
	_l7.text_changed.connect(_on_code_typed)
	_l7.focus_entered.connect(func() -> void:
		_code_focused = true
		_patch())
	_l7.focus_exited.connect(func() -> void:
		_code_focused = false
		if not _closed:
			_patch())
	keyboard.field(_l7, func() -> void:
		if flow.code != null and flow.code.can_submit_code():
			flow.submit_code())
	_l3.add_child(_l7)
	_code_field = _l7
	return _l3

func _on_code_typed(_l0: String) -> void:
	var _l1 := flow.code
	if _l1 == null or _code_field == null:
		return
	if _l1.code_sending() or not _l1.code_boxes_enabled():
		_code_field.text = _l1.typed_code
	else:
		flow.type_code(TygaZenWizardController.code_digits(_l0))
	if _code_field.text != _l1.typed_code:
		_code_field.text = _l1.typed_code
	_code_field.caret_column = _code_field.text.length()

func _face(_l0: String) -> Control:
	var _l1 := 96.0 if _tier == TT.PHONE else (120.0 if _tier == TT.TABLET else 128.0)
	var _l2 := Panel.new()
	_l2.name = FACE_NAME
	_l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l2.custom_minimum_size = Vector2(_l1, _l1)
	FX.align(_l2, FX.Align.CENTER)
	_l2.add_theme_stylebox_override("panel", _flat(theme.field, _l1 / 2.0))
	var _l3 := TextureRect.new()
	_l3.name = FACE_IMAGE_NAME
	_l3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_l3.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_l3.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_l3.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var _l4 := ShaderMaterial.new()
	_l4.shader = _circle_shader()
	_l3.material = _l4
	_l3.texture = _stock_face()
	_l2.add_child(_l3)
	var _l5 := Panel.new()
	_l5.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l5.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var _l6 := _flat(Color(0, 0, 0, 0), _l1 / 2.0)
	_l6.draw_center = false
	_l6.set_border_width_all(2)
	_l6.border_color = theme.panel_stroke
	_l5.add_theme_stylebox_override("panel", _l6)
	_l2.add_child(_l5)
	_face_image = _l3
	if not _l0.is_empty():
		_picture(_l0, _l3)
	return _l2

func _stock_face() -> Texture2D:
	if _z != null and _z.get("Avatar") != null:
		return _z.Avatar.Placeholder()
	return TygaZenPixelArtRenderer.texture(TygaZenPixelArtRenderer.placeholder_config())

func _circle_shader() -> Shader:
	if _circle == null:
		_circle = Shader.new()
		_circle.code = "shader_type canvas_item;\nvoid fragment() { if (distance(UV, vec2(0.5)) > 0.5) { discard; } }"
	return _circle

func _picture(_l0: String, _l1: TextureRect) -> void:
	if _pictures.has(_l0):
		_l1.texture = _pictures[_l0]
		return
	var _l2 := weakref(_l1)
	var _l3 := HTTPRequest.new()
	_l3.timeout = TygaZenGameCenterClient.TIMEOUT_SECONDS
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
		if _l8 != null:
			(_l8 as TextureRect).texture = _l7)
	if _l3.request(_l0) != OK:
		_l3.queue_free()

static func _flat(_l0: Color, _l1: float) -> StyleBoxFlat:
	var _l2 := StyleBoxFlat.new()
	_l2.bg_color = _l0
	_l2.set_corner_radius_all(roundi(_l1))
	_l2.anti_aliasing = true
	return _l2

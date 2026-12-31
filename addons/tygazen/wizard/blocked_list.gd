class_name TygaZenBlockedList
extends TygaZenSdkView

const ROOT_NAME := "tz-blocked-list"
const LIST_NAME := "tz-blocked-rows"
const COUNT_NAME := "tz-blocked-count"
const ROW_CLASS := "tz-blocked-row"
const CLOSE_NAME := "tz-blocked-close"
const SHEET_NAME := "tz-blocked-sheet"
const UNBLOCK_NAME := "tz-blocked-unblock"
const RESOLVE_WAIT_S := 10.0
const LAYOUT := {"box_top": 26, "box_bottom": 20, "heading_next": 18, "count_rows": 18, "row_gap": 12, "row_top": 9,
	"row_bottom": 8, "unblock_margin": 2, "text_bottom": 6, "gap": 12}

var rows: Array = []
var loading := true
var failed := false
var error := ""
var busy_key := ""
var _box: PanelContainer
var _col: VBoxContainer
var _scroll: ScrollContainer
var _close_pill: Button

static func show_list(_l0: Node, _l1: Callable = Callable(), _l2: Dictionary = {}) -> TygaZenBlockedList:
	var _l3 := TygaZenBlockedList.new()
	_l3.z = _l0
	_l3.opts = _l2
	_l3.on_close = _l1
	return host(_l3, _l0 if _l0 != null else (Engine.get_main_loop() as SceneTree).root, "TygaZenBlockedList") as TygaZenBlockedList

static func build(_l0: Control, _l1: Dictionary = {}, _l2: Node = null) -> TygaZenBlockedList:
	var _l3 := TygaZenBlockedList.new()
	_l3.z = _l2
	_l3.opts = _l1
	_l0.add_child(_l3)
	return _l3

func _enter_tree() -> void:
	super._enter_tree()
	var _l0: Variant = opts.get("theme")
	style = (_l0 if _l0 is TygaZenTheme else style).opaque_card().legible()

func _ready() -> void:
	name = ROOT_NAME
	if full_screen:
		var _l0 := ColorRect.new()
		_l0.color = Color(0, 0, 0, style.dim_alpha)
		_l0.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_l0.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(_l0)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_child(_scroll)
	var _l1 := VBoxContainer.new()
	_l1.add_theme_constant_override("separation", 12)
	_l1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_l1)
	var _l2 := PanelContainer.new()
	_l2.name = SHEET_NAME
	var _l3 := box(style.panel, style.panel_stroke, style.panel_stroke_width, style.panel_radius)
	_l3.content_margin_left = style.panel_stroke_width + 16
	_l3.content_margin_right = style.panel_stroke_width + 16
	_l3.content_margin_top = style.panel_stroke_width + _gap("box_top")
	_l3.content_margin_bottom = style.panel_stroke_width + _gap("box_bottom")
	_l2.add_theme_stylebox_override("panel", _l3)
	_l1.add_child(_l2)
	var _l4 := VBoxContainer.new()
	_l4.add_theme_constant_override("separation", 16)
	_l2.add_child(_l4)
	_box = PanelContainer.new()
	_box.name = LIST_NAME
	_box.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_l4.add_child(_box)
	_col = VBoxContainer.new()
	_col.add_theme_constant_override("separation", 0)
	_box.add_child(_col)
	if full_screen:
		_close_pill = _pill(TygaZenSafetyCopy.CLOSE, false, close)
		_close_pill.name = CLOSE_NAME
		_l4.add_child(_close_pill)
	_place()
	resized.connect(_place)
	redraw()
	reload()
	attach_nav(func() -> void:
		if full_screen:
			close(), {"autofocus": false, "surfaces": [style.panel]})

func _place() -> void:
	if _scroll == null:
		return
	var _l0 := minf(560.0, size.x - 32.0)
	var _l1 := 24.0 if full_screen else 0.0
	_scroll.position = Vector2((size.x - _l0) / 2.0, _l1)
	_scroll.size = Vector2(_l0, size.y - _l1 - (24.0 if full_screen else 0.0))

func reload() -> void:
	loading = true
	failed = false
	error = ""
	redraw()
	var _l0 := _facade()
	var _l1: Dictionary = await _l0.Safety.Refresh() if _l0 != null else TygaZenGameCenterClient.fail("transport")
	if not is_instance_valid(self):
		return
	rows.clear()
	if not _l1.get("ok", false):
		loading = false
		failed = true
		error = TygaZenSafetyCopy.OFFLINE if TygaZenSafetySheet.offline() else TygaZenSafetyCopy.LIST_UNREADABLE
		redraw()
		return
	var _l2: Array[String] = _l0.Safety.Blocked()
	var _l3 := {}
	var _l4: Variant = opts.get("resolve")
	if _l4 is Callable and (_l4 as Callable).is_valid() and not _l2.is_empty():
		var _l5 := [false, null]
		(_l4 as Callable).call(_l2.duplicate(), func(people: Variant) -> void:
			_l5[1] = people
			_l5[0] = true)
		var _l6 := Time.get_ticks_msec() + int(RESOLVE_WAIT_S * 1000)
		while not _l5[0] and Time.get_ticks_msec() < _l6:
			await get_tree().process_frame
		if not is_instance_valid(self):
			return
		if _l5[1] is Array:
			for p in _l5[1]:
				if p is TygaZenSafetyTarget and not p.persona_key.is_empty() and not p.handle.is_empty():
					_l3[p.persona_key] = p
	for _l7 in _l2:
		if not _l3.has(_l7) and TygaZenSafetySheet.seen.has(_l7):
			var _l8: Array = TygaZenSafetySheet.seen[_l7]
			_l3[_l7] = TygaZenSafetyTarget.Player(_l7, _l8[0], _l8[1])
	if _l0.Config != null and not _l0.Config.care_proxy_url.strip_edges().is_empty():
		for _l7 in _l2:
			if _l3.has(_l7):
				continue
			var _l9: Dictionary = await TygaZenExtensionTransport.fetch(_l0.Client, "care", _l0.Config.care_proxy_url,
				"/api/v1/players", "/" + _l7.uri_encode() + "/verified")
			if not is_instance_valid(self):
				return
			if _l9.get("ok", false) and _l9["data"] is Dictionary and not str(_l9["data"].get("handle", "")).is_empty():
				_l3[_l7] = TygaZenSafetyTarget.Player(_l7, str(_l9["data"]["handle"]))
	for _l7 in _l2:
		rows.append(_l3[_l7] if _l3.has(_l7) else TygaZenSafetyTarget.Player(_l7))
	loading = false
	redraw()

func press_unblock(_l0: String) -> void:
	if not busy_key.is_empty():
		return
	busy_key = _l0
	error = ""
	redraw()
	var _l1: Dictionary = await _facade().Safety.Unblock(_l0)
	if not is_instance_valid(self):
		return
	busy_key = ""
	if _l1.get("ok", false):
		rows = rows.filter(func(p) -> bool: return p.persona_key != _l0)
	else:
		error = TygaZenSafetyCopy.failure_line(_l1.get("error", "transport"))
	redraw()

func redraw() -> void:
	if _col == null:
		return
	for _l0 in _col.get_children():
		_col.remove_child(_l0)
		_l0.queue_free()
	var _l1 := _t(TygaZenSafetyCopy.LIST_TITLE, TygaZenTheme.TypeRole.HEADING, style.heading, true)
	TygaZenTitleGlyphs.treat(_l1, style, style.role_size(TygaZenTheme.TypeRole.HEADING, tier))
	_col.add_child(_l1)
	var _l2: bool = TygaZenSafetySheet.offline()
	if loading:
		for _l3 in 3:
			var _l4 := Panel.new()
			_l4.custom_minimum_size.y = 56
			_l4.add_theme_stylebox_override("panel", box(style.field, Color(0, 0, 0, 0), 0, 8))
			_put(_l4, "gap")
		return
	if failed and rows.is_empty():
		_put(_t(TygaZenSafetyCopy.no_widow(error), TygaZenTheme.TypeRole.CAPTION, style.field_error), "heading_next")
		var _l5 := _pill(TygaZenSafetyCopy.RETRY, false, reload, true)
		_l5.name = "tz-blocked-retry"
		_l5.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_put(_l5, "gap")
		return
	if _l2:
		_put(offline_chip_node(TygaZenSafetyCopy.OFFLINE, TygaZenSafetySheet.OFFLINE_NAME), "heading_next")
	if rows.is_empty():
		_put(_t(TygaZenSafetyCopy.LIST_EMPTY, TygaZenTheme.TypeRole.BODY, style.muted), "gap" if _l2 else "heading_next")
		_col.add_child(gap(_gap("text_bottom")))
		return
	var _l6 := _t(TygaZenSafetyCopy.count_line(rows.size()), TygaZenTheme.TypeRole.CAPTION, style.muted)
	_l6.name = COUNT_NAME
	_put(_l6, "gap" if _l2 else "heading_next")
	if not error.is_empty():
		_put(_t(error, TygaZenTheme.TypeRole.CAPTION, style.field_error), "gap")
	var _l7 := 40.0 if tier == TygaZenTheme.TextTier.PHONE else (48.0 if tier == TygaZenTheme.TextTier.TABLET else 56.0)
	var _l8 := true
	for p in rows:
		var _l9 := PanelContainer.new()
		_l9.add_to_group(ROW_CLASS)
		var _l10 := StyleBoxFlat.new()
		_l10.bg_color = Color(0, 0, 0, 0)
		_l10.border_width_top = 1
		_l10.border_color = style.field_stroke
		_l10.content_margin_top = _gap("row_top")
		_l10.content_margin_bottom = _gap("row_bottom")
		_l9.add_theme_stylebox_override("panel", _l10)
		_l9.custom_minimum_size.y = 56
		var _l11 := HBoxContainer.new()
		_l11.add_theme_constant_override("separation", 12)
		_l9.add_child(_l11)
		_l11.add_child(face_well(_l7, p.avatar_url))
		var _l12 := _t(TygaZenSafetyCopy.SOMEONE if p.handle.is_empty() else p.handle, TygaZenTheme.TypeRole.BODY, style.ink, true)
		wrap_when_cut(_l12)
		_l12.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_l12.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_l11.add_child(_l12)
		var _l13: String = p.persona_key
		var _l14 := _pill(TygaZenSafetyCopy.UNBLOCK_SHORT, _l2 or not busy_key.is_empty(), func() -> void: press_unblock(_l13), true)
		_l14.name = UNBLOCK_NAME
		_l14.custom_minimum_size.x = maxf(128.0, _l14.custom_minimum_size.x)
		var _l15 := MarginContainer.new()
		_l15.add_theme_constant_override("margin_top", int(_gap("unblock_margin")))
		_l15.add_theme_constant_override("margin_bottom", int(_gap("unblock_margin")))
		_l15.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_l15.add_child(_l14)
		_l11.add_child(_l15)
		_put(_l9, "count_rows" if _l8 and error.is_empty() else "row_gap")
		_l8 = false

func _put(_l0: Control, _l1: String) -> void:
	_col.add_child(gap(_gap(_l1)))
	_col.add_child(_l0)

func _layout_table() -> Dictionary:
	return LAYOUT

func _t(_l0: String, _l1: int, _l2: Color, _l3 := false) -> Label:
	var _l4: Font = style.role_font(_l1, style.display if style.display != null else style.body) \
		if _l1 == TygaZenTheme.TypeRole.HEADING or _l1 == TygaZenTheme.TypeRole.TITLE else null
	return wrapped(text(_l0, style.role_size(_l1, tier), _l2, _l3, _l4, true, _l1), false)

func _pill(_l0: String, _l1: bool, _l2: Callable, _l3 := false) -> Button:
	var _l4 := Button.new()
	_l4.text = _l0
	_l4.focus_mode = Control.FOCUS_NONE
	var _l5 := 46.0 if _l3 else (56.0 if tier == TygaZenTheme.TextTier.DESKTOP else 52.0)
	var _l6 := style.role_size(TygaZenTheme.TypeRole.BUTTON, tier)
	var _l7 := _l5 / 2.0 if style.button_radius < 0 else style.button_radius
	for _l8 in ["normal", "hover", "pressed", "focus", "disabled"]:
		var _l9 := box(style.secondary, style.panel_stroke, 2, _l7)
		_l9.content_margin_left = 18
		_l9.content_margin_right = 18
		_l4.add_theme_stylebox_override(_l8, _l9)
	for _l10 in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color",
			"font_hover_pressed_color"]:
		_l4.add_theme_color_override(_l10, style.secondary_ink)
	_l4.set_meta(ROLE_META, TygaZenTheme.TypeRole.BUTTON)
	_l4.add_theme_font_override("font", font_of(_body_font(), role_bold(TygaZenTheme.TypeRole.BUTTON, true), _l6))
	_l4.add_theme_font_size_override("font_size", _l6)
	_l4.custom_minimum_size = Vector2(44, _l5)
	if _l3:
		var _l11: Font = _l4.get_theme_font("font")
		_l4.custom_minimum_size.x = maxf(44.0, _l11.get_string_size(_l0, HORIZONTAL_ALIGNMENT_LEFT, -1, _l6).x + 40)
	else:
		_l4.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l4.pressed.connect(_l2)
	var _l12: TygaZenCandyPill = null
	if style.gloss:
		_l12 = TygaZenCandyPill.dress(_l4, _l5, -1.0 if style.button_radius < 0 else style.button_radius, style.secondary,
			style.secondary_ink, style.pill_label(false)[1], style.reduced_motion)
	if _l1:
		_l4.disabled = true
		_l4.modulate.a = 0.45
		if _l12 != null:
			_l12.set_disabled(true)
	return _l4

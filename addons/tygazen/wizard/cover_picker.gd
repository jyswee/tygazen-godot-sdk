class_name TygaZenCoverPicker
extends TygaZenSdkView

const ROOT_NAME := "tz-cover-picker"
const STRIP_NAME := "tz-cover-strip"
const CELL_GROUP := "tz-cover-cell"
const CELL_PREFIX := "tz-cover-"
const ON_META := "tz_selected"
const STATUS_NAME := "tz-cover-status"
const CLOSE_NAME := "tz-cover-close"
const PREVIEW_NAME := "tz-cover-preview"
const SAVE_NAME := "tz-cover-save"
const CANCEL_NAME := "tz-cover-cancel"
const TITLE_NAME := "tz-cover-title"
const TAG_GROUP := "tz-cover-tag"
const GROUP_GROUP := "tz-cover-group"
const FADE_NAME := "tz-cover-fade"
const FOOT_NAME := "tz-cover-foot"
const COLS_META := "tz_cover_cols"
const FADE_H := 40.0
const SHEET_PANEL := Color("1b1d24")
const SHEET_FIELD := Color("2b2e38")
const SHEET_DIM := 0.55
const CELL_GAP := 12.0
const MAX_WIDTH := 960.0

const EDIT_TITLE := "EDIT COVER"
const EDIT := "Edit cover"
const SAVE := "SAVE"
const CANCEL := "Cancel"
const TITLE := "COVER"
const HINT := "The banner on your card in this game."
const SAVING := "Saving..."
const SAVED := "Saved to your Tygazen."
const FAILED := "Your cover could not be saved. Try again."
const RATE := "Too many changes. Try again later."
const SIGN_IN := "Sign in to this game to choose your cover."
const OFFLINE := "You are offline."
const CLOSE := "Close"

var editor := false
var catalogue: Dictionary = TygaZenCovers.catalogue(null)
var current: Variant = null
var saved: Variant = null
var busy := false
var status := ""
var error := ""
var pictures := true
var _box: PanelContainer
var _col: VBoxContainer
var _scroll: ScrollContainer
var _close_pill: Button
var _cells: Array[Button] = []
var _preview: TygaZenCoverCard
var _fade: TextureRect
var _groups: Array[GridContainer] = []
var _heads: Dictionary = {}
var _at_worn := false
var _worn_running := false

static func show_picker(_l0: Node, _l1: Callable = Callable(), _l2: Dictionary = {}, _l3 := true) -> TygaZenCoverPicker:
	return _show(_l0, _l1, _l2, false, _l3, "TygaZenCover")

static func show_editor(_l0: Node, _l1: Callable = Callable(), _l2: Dictionary = {}, _l3 := true) -> TygaZenCoverPicker:
	return _show(_l0, _l1, _l2, true, _l3, "TygaZenEditCover")

static func _show(_l0: Node, _l1: Callable, _l2: Dictionary, _l3: bool, _l4: bool, _l5: String) -> TygaZenCoverPicker:
	var _l6 := TygaZenCoverPicker.new()
	_l6.z = _l0
	_l6.opts = _l2
	_l6.on_close = _l1
	_l6.editor = _l3
	_l6.pictures = _l4
	return host(_l6, _l0 if _l0 != null else (Engine.get_main_loop() as SceneTree).root, _l5) as TygaZenCoverPicker

static func build(_l0: Control, _l1: Dictionary = {}, _l2: Node = null, _l3 := false, _l4 := true) -> TygaZenCoverPicker:
	var _l5 := TygaZenCoverPicker.new()
	_l5.z = _l2
	_l5.opts = _l1
	_l5.editor = _l3
	_l5.pictures = _l4
	_l0.add_child(_l5)
	return _l5

static func failure_line(_l0: TygaZenProfileResult) -> String:
	var _l1 := "transport" if _l0 == null else (_l0.code if not _l0.code.is_empty() else _l0.error)
	match _l1:
		"profile_rate_limited":
			return RATE
		"not_a_member_of_this_title", "guest_unverified", "profile-not-configured", "personaKey-required":
			return SIGN_IN
		"transport":
			return OFFLINE
	return FAILED

func cols() -> int:
	var _l0: Variant = opts.get("columns")
	var _l1 := int(_l0) if (_l0 is int or _l0 is float) and int(_l0) > 0 else (style.cover_columns if style.cover_columns > 0 else \
		(1 if tier == TygaZenTheme.TextTier.PHONE else (2 if tier == TygaZenTheme.TextTier.TABLET else 3)))
	return clampi(_l1, 1, 4)

static func group_cols(_l0: int, _l1: int) -> int:
	if _l1 <= 1 or _l0 <= _l1 or _l0 % _l1 != 1:
		return _l1
	for _l2 in range(_l1 - 1, 1, -1):
		if _l0 % _l2 != 1:
			return _l2
	return _l1

func group_columns() -> Array[int]:
	var _l0: Array[int] = []
	for _l1 in _groups:
		if is_instance_valid(_l1):
			_l0.append(_l1.columns)
	return _l0

func more_below() -> bool:
	if _scroll == null or _scroll.get_child_count() == 0:
		return false
	var _l0 := _scroll.get_child(0) as Control
	return _l0.size.y - _scroll.scroll_vertical - _scroll.size.y > 2.0

func fade() -> Control:
	return _fade

func scroller() -> ScrollContainer:
	return _scroll

func pill_h() -> float:
	return maxf(44.0, style.cover_button_height) if style.cover_button_height > 0.0 else 52.0

static func disabled_fill(_l0: TygaZenTheme) -> Color:
	var _l1 := _l0.panel.lerp(_l0.accent, TygaZenCandyButton.DISABLED_OPACITY * _l0.accent.a)
	_l1.a = 1.0
	return _l1

static func disabled_label(_l0: TygaZenTheme) -> Color:
	var _l1 := disabled_fill(_l0)
	var _l2 := _l0.disabled_ink if _l0.disabled_ink.a > 0.0 else _l0.accent_ink
	if TygaZenTheme.contrast(_l2, _l1) >= 4.5:
		return _l2
	return Color.WHITE if TygaZenTheme.contrast(Color.WHITE, _l1) >= TygaZenTheme.contrast(Color.BLACK, _l1) else Color.BLACK

func cells() -> Array[Button]:
	return _cells

func box_panel() -> PanelContainer:
	return _box

func preview() -> TygaZenCoverCard:
	return _preview

func _enter_tree() -> void:
	super._enter_tree()
	var _l0: Variant = opts.get("theme")
	var _l1: TygaZenTheme = _l0 if _l0 is TygaZenTheme else style
	if _l1.panel.a < 0.99 or (full_screen and _l1.dim_alpha <= 0.0):
		_l1 = _l1.clone()
		if _l1.panel.a < 0.99:
			_l1.panel = SHEET_PANEL
			_l1.field = SHEET_FIELD
			_l1.cell_bg = SHEET_FIELD
			if _l1.panel_stroke.a < 0.99:
				_l1.panel_stroke = SHEET_FIELD
		if full_screen and _l1.dim_alpha <= 0.0:
			_l1.dim_alpha = SHEET_DIM
	style = _l1.legible()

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
	_box = PanelContainer.new()
	_box.name = STRIP_NAME
	var _l2 := box(style.panel, style.panel_stroke, style.panel_stroke_width, style.panel_radius)
	_l2.content_margin_left = style.panel_stroke_width + 16
	_l2.content_margin_right = style.panel_stroke_width + 16
	_l2.content_margin_top = style.panel_stroke_width + 20
	_l2.content_margin_bottom = style.panel_stroke_width + 20
	_box.add_theme_stylebox_override("panel", _l2)
	_l1.add_child(_box)
	_col = VBoxContainer.new()
	_col.add_theme_constant_override("separation", 0)
	_box.add_child(_col)
	if full_screen and not editor:
		_close_pill = _pill(CLOSE, false, false, close)
		_close_pill.name = CLOSE_NAME
		_close_pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_l1.add_child(_close_pill)
	_fade = TextureRect.new()
	_fade.name = FADE_NAME
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fade.stretch_mode = TextureRect.STRETCH_SCALE
	var _l3 := Gradient.new()
	_l3.set_color(0, Color(style.panel, 0.0))
	_l3.set_color(1, Color(style.panel, 1.0))
	var _l4 := GradientTexture2D.new()
	_l4.gradient = _l3
	_l4.fill_from = Vector2(0, 0)
	_l4.fill_to = Vector2(0, 1)
	_l4.width = 4
	_l4.height = 32
	_fade.texture = _l4
	_fade.visible = false
	add_child(_fade)
	_scroll.get_v_scroll_bar().value_changed.connect(func(_v: float) -> void: _update_fade())
	_scroll.get_v_scroll_bar().changed.connect(_update_fade)
	_l1.resized.connect(_update_fade)
	_place()
	resized.connect(_place)
	redraw()
	reload()
	attach_nav(func() -> void:
		if editor:
			cancel_edit()
		elif full_screen:
			close(), {"autofocus": false, "surfaces": [style.panel]})

func _place() -> void:
	if _scroll == null:
		return
	var _l0 := 16.0 if full_screen else 0.0
	var _l1 := minf(MAX_WIDTH, size.x - 2.0 * _l0) if full_screen else size.x
	var _l2 := 24.0 if full_screen else 0.0
	_scroll.position = Vector2((size.x - _l1) / 2.0, _l2)
	_scroll.size = Vector2(_l1, size.y - _l2 - (24.0 if full_screen else 0.0))
	if _fade != null:
		_fade.position = _scroll.position + Vector2(0, maxf(0.0, _scroll.size.y - FADE_H))
		_fade.size = Vector2(_l1, minf(FADE_H, _scroll.size.y))
	_fit_cells()
	_update_fade()

func _update_fade() -> void:
	if _fade != null and is_instance_valid(_fade):
		_fade.visible = more_below()

func _to_worn() -> void:
	if _at_worn or _worn_running or _scroll == null or TygaZenCovers.is_empty(catalogue) or not (saved is String) \
			or (saved as String).is_empty() or not is_inside_tree():
		return
	_worn_running = true
	var _l0 := -1.0
	for _l1 in 300:
		await get_tree().process_frame
		if not is_instance_valid(self) or _at_worn or _scroll == null or _scroll.get_child_count() == 0:
			return
		var _l2 := _scroll.get_child(0) as Control
		var _l3 := _l2.size.y
		var _l4 := _scroll.size.y
		if _l4 <= 0.0 or absf(_l3 - _l0) > 0.5:
			_l0 = _l3
			continue
		var _l5: Button = null
		for _l6 in _cells:
			if is_instance_valid(_l6) and _l6.get_meta("tz_cover_id", "") == saved:
				_l5 = _l6
		if _l5 == null:
			break
		var _l7 := _l2.global_position.y
		if _l5.global_position.y + _l5.size.y - _l7 <= _l4:
			break
		var _l8: Control = _heads.get(_l5.get_parent(), _l5.get_parent())
		var _l9 := clampf(_l8.global_position.y - _l7 - 8.0, 0.0, maxf(0.0, _l3 - _l4))
		_scroll.scroll_vertical = roundi(_l9)
		if absf(_scroll.scroll_vertical - _l9) <= 1.0:
			break
	_at_worn = true
	_worn_running = false
	_update_fade()

func _who() -> String:
	var _l0: Variant = opts.get("personaKey")
	if _l0 is String and not (_l0 as String).is_empty():
		return _l0
	var _l1 := _facade()
	var _l2: Variant = _l1.Session.Current() if _l1 != null and _l1.get("Session") != null else null
	return _l2.persona_key if _l2 != null else ""

func reload() -> void:
	if opts.has("fixtureCatalogue"):
		catalogue = opts["fixtureCatalogue"] if opts["fixtureCatalogue"] is Dictionary else TygaZenCovers.catalogue(null)
		current = opts.get("fixtureCurrent")
		saved = current
		redraw()
		return
	var _l0 := _facade()
	if _l0 == null:
		return
	var _l1: Dictionary = await _l0.Title.Config()
	if not is_instance_valid(self):
		return
	catalogue = TygaZenCovers.catalogue(_l1["data"].get("covers") if _l1.get("ok") == true and _l1.get("data") is Dictionary else null)
	var _l2 := _who()
	if not _l2.is_empty():
		var _l3: TygaZenProfileResult = await _l0.Profile.Cover(_l2)
		if not is_instance_valid(self):
			return
		current = _l3.cover["id"] if _l3 != null and _l3.ok and _l3.cover is Dictionary else null
	saved = current
	redraw()

func press(_l0: String) -> void:
	if editor:
		if busy:
			return
		current = _l0
		error = ""
		redraw()
		return
	if busy or (current is String and _l0 == current):
		return
	var _l1: Variant = current
	current = _l0
	busy = true
	error = ""
	status = SAVING
	redraw()
	var _l2 := await _save(_l0)
	if not is_instance_valid(self):
		return
	busy = false
	if _l2 != null and _l2.ok:
		status = SAVED
		_changed(_l2.cover)
	else:
		current = _l1
		status = ""
		error = failure_line(_l2)
	redraw()

func save_edit() -> void:
	if not editor or busy or not (current is String) or (saved is String and current == saved):
		return
	busy = true
	error = ""
	redraw()
	var _l0 := await _save(current)
	if not is_instance_valid(self):
		return
	busy = false
	if _l0 != null and _l0.ok:
		saved = current
		_changed(_l0.cover if _l0.cover is Dictionary else TygaZenCovers.find(catalogue, current))
		close()
	else:
		error = failure_line(_l0)
		redraw()

func cancel_edit() -> void:
	if not busy:
		close()

func _changed(_l0: Variant) -> void:
	var _l1: Variant = opts.get("onChange")
	if _l1 is Callable and (_l1 as Callable).is_valid():
		(_l1 as Callable).call(_l0)

func _save(_l0: String) -> TygaZenProfileResult:
	var _l1: Variant = opts.get("fixtureSave")
	if _l1 is Callable and (_l1 as Callable).is_valid():
		var _l2: Variant = (_l1 as Callable).call(_l0)
		return _l2 if _l2 is TygaZenProfileResult else null
	var _l3 := _who()
	if _l3.is_empty():
		return TygaZenProfileResult.refused("personaKey-required")
	var _l4 := _facade()
	if _l4 == null:
		return TygaZenProfileResult.refused("profile-not-configured", "TygaZen.Init was not called")
	return await _l4.Profile.SetCover(_l3, _l0)

func shown_cover() -> Variant:
	var _l0: Variant = TygaZenCovers.find(catalogue, current)
	if _l0 != null:
		return _l0
	return opts.get("current") if current == null else null

func redraw() -> void:
	if _col == null:
		return
	for _l0 in _col.get_children():
		_col.remove_child(_l0)
		_l0.queue_free()
	_cells.clear()
	_groups.clear()
	_heads.clear()
	_preview = null
	var _l1 := TygaZenCovers.is_empty(catalogue)
	_box.visible = not _l1
	if _close_pill != null:
		_close_pill.visible = true
	if _l1:
		return
	if editor:
		var _l2 := _t(EDIT_TITLE, TygaZenTheme.TypeRole.HEADING, style.heading, true)
		_l2.name = TITLE_NAME
		_col.add_child(_l2)
		_col.add_child(gap(12))
		_preview = TygaZenCoverCard.build(null, {"theme": opts.get("theme"), "cover": shown_cover(),
			"handle": opts.get("handle"), "line": opts.get("line"), "avatarUrl": opts.get("avatarUrl"), "own": false,
			"device": opts.get("device")}, z, pictures)
		_col.add_child(_preview)
		_preview.name = PREVIEW_NAME
	else:
		var _l2 := _t(TITLE, TygaZenTheme.TypeRole.HEADING, style.heading, true)
		_l2.name = TITLE_NAME
		_col.add_child(_l2)
		_col.add_child(gap(4))
		_col.add_child(_t(HINT, TygaZenTheme.TypeRole.CAPTION, style.muted))
	var _l3 := "\u0001"
	var _l4: GridContainer = null
	for _l5 in catalogue["covers"]:
		if _l4 == null or str(_l5["tag"]) != _l3:
			_l3 = str(_l5["tag"])
			var _l6: Control = null
			if not _l3.is_empty():
				_col.add_child(gap(16))
				var _l7 := _t(_l3.to_upper(), TygaZenTheme.TypeRole.CAPTION, style.muted, true)
				_l7.add_to_group(TAG_GROUP)
				_col.add_child(_l7)
				_l6 = _l7
			_col.add_child(gap(8 if not _l3.is_empty() else 24))
			_l4 = GridContainer.new()
			_l4.add_to_group(GROUP_GROUP)
			_groups.append(_l4)
			_heads[_l4] = _l6 if _l6 != null else _l4
			_l4.columns = cols()
			_l4.add_theme_constant_override("h_separation", roundi(CELL_GAP))
			_l4.add_theme_constant_override("v_separation", roundi(CELL_GAP))
			_l4.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			_col.add_child(_l4)
		_l4.add_child(_cell(_l5))
	if not error.is_empty():
		_col.add_child(gap(12))
		var _l8 := _t(error, TygaZenTheme.TypeRole.CAPTION, style.field_error)
		_l8.name = STATUS_NAME
		_col.add_child(_l8)
	elif not status.is_empty() and not editor:
		_col.add_child(gap(12))
		var _l9 := _t(status, TygaZenTheme.TypeRole.CAPTION, style.muted)
		_l9.name = STATUS_NAME
		_col.add_child(_l9)
	if editor:
		_col.add_child(gap(16))
		var _l10 := HBoxContainer.new()
		_l10.name = FOOT_NAME
		_l10.alignment = BoxContainer.ALIGNMENT_END
		_l10.add_theme_constant_override("separation", 12)
		var _l11 := _pill(CANCEL, false, busy, cancel_edit)
		_l11.name = CANCEL_NAME
		var _l12: bool = busy or not (current is String) or (saved is String and current == saved)
		var _l13 := _pill(SAVE, true, _l12, save_edit)
		_l13.name = SAVE_NAME
		var _l14 := maxf(_l11.custom_minimum_size.x, _l13.custom_minimum_size.x)
		_l11.custom_minimum_size.x = _l14
		_l13.custom_minimum_size.x = _l14
		if tier == TygaZenTheme.TextTier.PHONE:
			_l11.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_l13.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_l10.add_child(_l11)
		_l10.add_child(_l13)
		_col.add_child(_l10)
	var _l15 := cols()
	for _l16 in _groups:
		_l16.columns = group_cols(_l16.get_child_count(), _l15)
		_l16.set_meta(COLS_META, _l16.columns)
	_fit_cells()
	_update_fade.call_deferred()
	_to_worn()

func _cell(_l0: Dictionary) -> Button:
	var _l1: bool = current is String and _l0["id"] == current
	var _l2 := Button.new()
	_l2.name = CELL_PREFIX + str(_l0["id"])
	_l2.add_to_group(CELL_GROUP)
	_l2.set_meta(ON_META, _l1)
	_l2.set_meta("tz_cover_id", _l0["id"])
	_l2.focus_mode = Control.FOCUS_ALL
	_l2.clip_contents = false
	_l2.tooltip_text = str(_l0["id"]) if str(_l0["tag"]).is_empty() else str(_l0["tag"]) + " " + str(_l0["id"])
	_l2.custom_minimum_size = Vector2(44, 44)
	for _l3 in ["normal", "hover", "pressed", "focus", "disabled"]:
		_l2.add_theme_stylebox_override(_l3, box(style.field, Color(0, 0, 0, 0), 0, 8))
	var _l4 := TextureRect.new()
	_l4.name = TygaZenCoverCard.PICTURE_NAME
	_l4.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l4.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_l4.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_l4.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l4.material = round_material(8.0, false)
	_l4.resized.connect(func() -> void: round_size(_l4))
	_l2.add_child(_l4)
	var _l5 := Panel.new()
	_l5.name = "tz-cover-ring"
	_l5.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var _l6 := box(Color(0, 0, 0, 0), style.ink if _l1 else style.field_stroke, 3 if _l1 else 1, 8)
	_l6.draw_center = false
	_l5.add_theme_stylebox_override("panel", _l6)
	_l5.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l2.add_child(_l5)
	if busy:
		_l2.disabled = true
	var _l7: String = _l0["id"]
	_l2.pressed.connect(func() -> void: press(_l7))
	if pictures:
		var _l8 := TygaZenCovers.url_for(_l0, get_viewport().get_visible_rect().size.x / cols() if is_inside_tree() else 1344.0)
		if not _l8.is_empty():
			picture(_l8, _l4)
	_cells.append(_l2)
	return _l2

static func ring_width(_l0: Button) -> int:
	var _l1 := _l0.get_node_or_null("tz-cover-ring") as Panel
	return (_l1.get_theme_stylebox("panel") as StyleBoxFlat).border_width_top if _l1 != null else 0

func _fit_cells() -> void:
	if _box == null or _scroll == null:
		return
	var _l0 := _box.get_theme_stylebox("panel")
	var _l1 := _scroll.size.x - _l0.get_margin(SIDE_LEFT) - _l0.get_margin(SIDE_RIGHT)
	if _l1 <= 0.0:
		return
	for _l2 in _groups:
		if not is_instance_valid(_l2):
			continue
		var _l3 := maxi(1, _l2.columns)
		var _l4 := floorf((_l1 - CELL_GAP * (_l3 - 1)) / _l3)
		for _l5 in _l2.get_children():
			(_l5 as Control).custom_minimum_size = Vector2(_l4, maxf(44.0, roundf(_l4 / 6.0)))

func _t(_l0: String, _l1: int, _l2: Color, _l3 := false) -> Label:
	var _l4: Font = style.role_font(_l1, style.display if style.display != null else style.body) \
		if _l1 == TygaZenTheme.TypeRole.HEADING or _l1 == TygaZenTheme.TypeRole.TITLE else null
	return wrapped(text(_l0, style.role_size(_l1, tier), _l2, _l3, _l4, true, _l1), false)

func _pill(_l0: String, _l1: bool, _l2: bool, _l3: Callable) -> Button:
	var _l4 := Button.new()
	_l4.text = _l0
	_l4.focus_mode = Control.FOCUS_ALL
	var _l5 := pill_h()
	var _l6 := style.role_size(TygaZenTheme.TypeRole.BUTTON, tier)
	var _l7 := _l5 / 2.0 if style.button_radius < 0 else style.button_radius
	var _l8 := not _l1 and style.secondary_style == TygaZenTheme.PillStyle.OUTLINE
	var _l9 := style.accent if _l1 else (Color(0, 0, 0, 0) if _l8 else style.secondary)
	var _l10 := style.ink if _l8 else style.panel_stroke
	var _l11 := style.accent_ink if _l1 else (style.ink if _l8 else style.secondary_ink)
	if _l2 and _l1:
		_l9 = disabled_fill(style)
		_l11 = disabled_label(style)
		_l10 = style.panel.lerp(style.panel_stroke, TygaZenCandyButton.DISABLED_OPACITY)
		_l10.a = 1.0
	for _l12 in ["normal", "hover", "pressed", "focus", "disabled"]:
		var _l13 := box(_l9, _l10, 2, _l7)
		_l13.draw_center = not _l8
		_l13.content_margin_left = 20
		_l13.content_margin_right = 20
		_l4.add_theme_stylebox_override(_l12, _l13)
	for _l14 in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color",
			"font_hover_pressed_color"]:
		_l4.add_theme_color_override(_l14, _l11)
	_l4.set_meta(ROLE_META, TygaZenTheme.TypeRole.BUTTON)
	_l4.add_theme_font_override("font", font_of(_body_font(), role_bold(TygaZenTheme.TypeRole.BUTTON, true), _l6))
	_l4.add_theme_font_size_override("font_size", _l6)
	var _l15: Font = _l4.get_theme_font("font")
	_l4.custom_minimum_size = Vector2(maxf(44.0, ceilf(_l15.get_string_size(_l0, HORIZONTAL_ALIGNMENT_LEFT, -1, _l6).x) + 40.0), _l5)
	_l4.pressed.connect(_l3)
	if _l2:
		_l4.disabled = true
		if not _l1:
			_l4.modulate.a = TygaZenCandyButton.DISABLED_OPACITY
	return _l4

const ROUND_SHADER := "shader_type canvas_item;\nuniform vec2 px = vec2(1.0);\nuniform float r = 8.0;\nuniform bool top_only = false;\nvarying vec2 lp;\nvoid vertex() { lp = VERTEX; }\nvoid fragment() {\n\tvec2 q = abs(lp - px * 0.5) - (px * 0.5 - vec2(r));\n\tbool corner = q.x > 0.0 && q.y > 0.0 && length(q) > r;\n\tif (corner && !(top_only && lp.y > px.y * 0.5)) { discard; }\n}\n"
static var _round: Shader

static func round_material(_l0: float, _l1: bool) -> ShaderMaterial:
	if _round == null:
		_round = Shader.new()
		_round.code = ROUND_SHADER
	var _l2 := ShaderMaterial.new()
	_l2.shader = _round
	_l2.set_shader_parameter("r", _l0)
	_l2.set_shader_parameter("top_only", _l1)
	return _l2

static func round_size(_l0: Control) -> void:
	var _l1 := _l0.material as ShaderMaterial
	if _l1 != null:
		_l1.set_shader_parameter("px", _l0.size)

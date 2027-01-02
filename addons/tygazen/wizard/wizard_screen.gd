class_name TygaZenWizardScreen
extends CanvasLayer

const TT := TygaZenTheme.TextTier
const TR := TygaZenTheme.TypeRole
const FX := preload("res://addons/tygazen/wizard/flex_box.gd")

const GRID4: Array[float] = [0.0, 4.0, 8.0, 12.0, 16.0, 24.0, 32.0]
const S1 := 4.0
const S2 := 8.0
const S3 := 12.0
const S4 := 16.0
const S6 := 24.0
const S8 := 32.0
const DESK_CARD_W := 880.0
const DESK_CARD_H := 680.0
const DESK_CARD_MIN_H := 480.0
const SINGLE_COL_W := 560.0
const TABLET_CARD_W := 640.0
const TABLET_CARD_H := 960.0
const COL_GAP := S6
const GUTTER := S4
const MIN_HIT := 44.0
const BODY_LEFT_SHARE := 0.55
const CLAIM_TIGHT_SHARE := 0.30
const CLAIM_PREVIEW_SHARE := 0.46
const INBOX_PREVIEW_SHARE := 0.30
const DONE_PREVIEW_SHARE := 0.30
const PHONE_DONE_BODY_MAX := 320.0
const PHONE_BODY_H := 240.0
const SHAKE_S := 0.24
const MY_FACE_FILE := "user://tygazen/myface.json"
const MY_FACE_OWNER_FILE := "user://tygazen/myface.owner"
const SIGNED_IN_AS_FILE := "user://tygazen/signedinas"

const CARD_NAME := "tz-card"
const LEFT_NAME := "tz-left"
const RIGHT_NAME := "tz-right"
const LEFT_COL_NAME := "tz-left-col"
const RIGHT_COL_NAME := "tz-right-col"
const FOOT_NAME := "tz-foot"
const FADE_NAME := "tz-fade"
const FOLD_COVER_NAME := "tz-fold-cover"
const FOLD_CLIP_NAME := "tz-fold-clip"
const FOLD_MORE_NAME := "tz-fold-more"
const FOLD_MORE_W := 16.0
const FOLD_MORE_H := 9.0
const ERROR_NAME := "tz-error"
const SCROLL_NAME := "tz-scroll"
const PILLS_NAME := "tz-pills"
const PANEL_NAME := "tz-panel"
const GRID_NAME := "tz-grid"
const GRID_FRAME_NAME := "tz-grid-frame"
const CARD_SCROLL_NAME := "tz-card-scroll"
const PAD_ASIDE_NAME := "tz-pad-aside"
const STACK_META := &"tz_stack_narrow"
const PREVIEW_NAME := "tz-preview"
const BODY_TILE_NAME := "tz-body"
const CHECK_ROW_NAME := "tz-check"
const BOARD_NAME := "tz-board"
const YOUR_ROW_NAME := "tz-board-you"
const NEIGHBOUR_ROW_NAME := "tz-board-row"
const BOARD_WHY_NAME := "tz-board-why"
const RANK_NAME := "tz-board-rank"
const BOARD_HANDLE_NAME := "tz-board-handle"
const BOARD_HANDLE_COLUMN_NAME := "tz-board-handle-col"
const BOARD_HANDLE_BASE_META := "tz_board_handle_base"
const REVEAL_CAPTION_NAME := "tz-reveal-caption"
const BODY_CAPTION_NAME := "tz-body-caption"
const ROLE_META := "tz_role"
const FIELD_LABEL_META := "tz_field_label"
const CAPTION_META := "tz_flag_caption"
const PLAYER_META := "tz_player"
const STACK_ROOM := 96.0
const MEASURE_OFF_META := &"tz_measure_off"
const MEASURE_FLAGS_META := &"tz_measure_flags"
const MEASURE_KEY_META := &"tz_measure_key"
const GIVE_META := "tz_gives"
const GIVE_PERKS := 1
const GIVE_BOARD := 2
const GIVE_HANDLE := 3
const GIVE_PARAGRAPH := 4
const GIVE_HELPER := 5
const LEGAL_META := "tz_legal"
const LINK_META := "tz_link"
const SELECTED_META := "tz_selected"
const QUIET_PAD := 16.0
const QUIET_STROKE := 2
const QUIET_GAP := 12.0
const LOGIN_ID_LABEL := "Username or email"

var ctl: TygaZenWizardController
var theme: TygaZenTheme
var client: TygaZenGameCenterClient
var config: TygaZenGameCenterConfig
var session: TygaZenSession
var on_done: Callable = Callable()
signal face_changed(handle: String)
signal signed_in(player)
signal sign_in_code(player, code: String)
signal sound_played(stream: AudioStream)
var prime_my_face: Callable = Callable()

var reduced_motion := false
static var device_override: Array = []
var safe_area_override := Rect2()

var _backdrop: ColorRect
var _frame: Control
var _card: PanelContainer
var _card_col: TygaZenFlexBox
var _card_scroll: ScrollContainer
var _left: TygaZenFlexBox
var _right: TygaZenFlexBox
var _pills: TygaZenFlexBox
var _grid: ScrollContainer
var _grid_cells: GridContainer
var _board_host: TygaZenFlexBox
var _board_around: Dictionary = {}
var _board_most := 2
var _board_stacked := false
var _board_stacked_for := Vector2i(-1, -1)
var _thumbs: Dictionary = {}
var _land := false
var _tier: int = TT.DESKTOP
var _compact := false
var _single := false
var _tall := false
var _scale := 1.0
var _logged_for := Vector3.ZERO
var _card_logged_for := ""
var _insets := Vector4.ZERO
var _last_viewport := Vector2.ZERO
var _last_safe := Rect2()
var _country_open := false
var _pending := 0
var _check_loading := false
var _poll_running := false
var _poll_until := 0
var _ticking := false
var _rebuild_on_enter := false
var _closed := false
var _sfx: AudioStreamPlayer
var _handle_field: LineEdit
var _handle_hint: Label
var _handle_primary: TygaZenCandyButton
var _refused_for := ""
var _below_actions: Array[Control] = []
var _actions_lead: Control
var _portrait_scroll: ScrollContainer
const REVEAL_WAY_ON_SECONDS := 6.0
var reveal_way_on_seconds := REVEAL_WAY_ON_SECONDS
var _reveal_since := -1
var _customise_fit: Dictionary = {}
var _portrait_band: Control
var _folds: Array = []
var _settle_frames := 0
var _chip_pad := S2
var _chip_fs := 0
var _back_frame := -1
var _down: Dictionary = {}
var _down_at := 0
var _rebuild_held := false
var _shake: Tween
var keyboard := TygaZenSoftKeyboard.new()
const KB_SCROLL_NAME := "tz-kb-scroll"
const LAND_SCROLL_NAME := "tz-land-scroll"
var _press_took_keyboard := false
var _from_keyboard := false
var _root_margin: MarginContainer
var _base_top := 0.0
var _face_shift := Vector2.ZERO
var _base_foot := 0.0
var _card_box: Control
var _box_fixed := -1.0
var _card_min_y := 0.0
var _kb_scroll: ScrollContainer
var _land_scroll: ScrollContainer
var _kb_inset := -1.0
var _keep_frames := 0
var _made_way: Array = []
var _pinned: Array = []
var _cols: TygaZenFlexBox
var _pill_pair: Array = [null, null]
var _pill_row := false
var _pill_host_w := 0.0
var _pad_open := false
var _legal_undo := Callable()
var _built_frame := -1
var handoff: Callable
var claimed_by := ""
var _poll_gen := 0
var _code_field: LineEdit
var _code_boxes: Array = []
var _code_line: Label
var _code_primary: TygaZenCandyButton
var _send_again: Control
var _code_focused := false
var _code_req := false
var _code_cancel := false
var nav: TygaZenNav
var nav_device: Variant = null
var _nav_country := false

static func open(_l0: Node, _l1: TygaZenTheme, _l2: TygaZenGameCenterClient, _l3: TygaZenGameCenterConfig,
		p_session: TygaZenSession, p_on_done: Callable, edit: TygaZenPixelConfig = null) -> TygaZenWizardScreen:
	var s := TygaZenWizardScreen.new()
	s.name = "TygaZenSignup"
	s.layer = TygaZenSdkView.OVER_GAME_LAYER
	s._src_theme = _l1 if _l1 != null else TygaZenTheme.default_theme()
	s.theme = s._src_theme.legible()
	s.reduced_motion = s.theme.reduced_motion
	s.client = _l2
	s.config = _l3
	s.session = p_session
	s.on_done = p_on_done
	s.ctl = TygaZenWizardController.new()
	if edit != null:
		s.ctl.start_edit(edit)
	_l0.add_child(s)
	return s

static var _layout_theme: Theme

static func layout_theme() -> Theme:
	if _layout_theme != null:
		return _layout_theme
	var _l0 := Theme.new()
	_l0.default_base_scale = 1.0
	_l0.default_font_size = 16
	_l0.default_font = TygaZenTheme.default_face()
	for _l1 in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		_l0.set_constant(_l1, "MarginContainer", 0)
	for _l2 in ["BoxContainer", "HBoxContainer", "VBoxContainer"]:
		_l0.set_constant("separation", _l2, 4)
	for _l2 in ["GridContainer", "FlowContainer", "HFlowContainer", "VFlowContainer"]:
		_l0.set_constant("h_separation", _l2, 4)
		_l0.set_constant("v_separation", _l2, 4)
	for _l3 in [["line_spacing", 3], ["outline_size", 0], ["shadow_offset_x", 1], ["shadow_offset_y", 1], ["shadow_outline_size", 1]]:
		_l0.set_constant(_l3[0], "Label", _l3[1])
	for _l3 in [["h_separation", 4], ["icon_max_width", 0], ["outline_size", 0], ["align_to_largest_stylebox", 0]]:
		_l0.set_constant(_l3[0], "Button", _l3[1])
	for _l3 in [["minimum_character_width", 4], ["caret_width", 1], ["outline_size", 0]]:
		_l0.set_constant(_l3[0], "LineEdit", _l3[1])
	for _l3 in [["line_separation", 0], ["paragraph_separation", 0], ["table_h_separation", 3], ["table_v_separation", 3]]:
		_l0.set_constant(_l3[0], "RichTextLabel", _l3[1])
	for _l2 in ["Label", "Button", "LineEdit"]:
		_l0.set_font_size("font_size", _l2, 16)
	for _l4 in ["normal_font_size", "bold_font_size", "italics_font_size", "bold_italics_font_size", "mono_font_size"]:
		_l0.set_font_size(_l4, "RichTextLabel", 16)
	_l0.set_stylebox("normal", "Label", StyleBoxEmpty.new())
	_l0.set_stylebox("panel", "ScrollContainer", StyleBoxEmpty.new())
	var _l5 := StyleBoxEmpty.new()
	_l5.set_content_margin_all(0.0)
	_l0.set_stylebox("normal", "RichTextLabel", _l5)
	_layout_theme = _l0
	return _l0

static func open_login(_l0: Node, _l1: TygaZenTheme, _l2: TygaZenGameCenterClient, _l3: TygaZenGameCenterConfig,
		p_session: TygaZenSession, p_on_done: Callable) -> TygaZenWizardScreen:
	var s := open(_l0, _l1, _l2, _l3, p_session, p_on_done)
	s.ctl.start_login(true)
	return s

static func open_resume(_l0: Node, _l1: TygaZenTheme, _l2: TygaZenGameCenterClient, _l3: TygaZenGameCenterConfig,
		p_session: TygaZenSession, p_on_done: Callable, r: Dictionary) -> TygaZenWizardScreen:
	var s := open(_l0, _l1, _l2, _l3, p_session, p_on_done)
	s.ctl.resume_inbox(bool(r["login"]), str(r["email"]), str(r["poll"]), str(r["sentTo"]))
	return s

func _ready() -> void:
	ctl.changed.connect(_rebuild)
	_sfx = AudioStreamPlayer.new()
	_sfx.name = "TygaZenSfx"
	_sfx.bus = theme.sound_bus
	add_child(_sfx)
	get_tree().node_added.connect(_on_node_added)
	_grab_game_frame()
	_backdrop = ColorRect.new()
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_backdrop)
	_frame = Control.new()
	_frame.name = "tz-panel-root"
	_frame.theme = layout_theme()
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_frame)
	get_viewport().size_changed.connect(_on_viewport_changed)
	_fit_scale()
	_rebuild()
	nav = TygaZenNav.attach(self, null, _nav_back, nav_device, {
		"theme": theme, "surfaces": [theme.panel], "on_number": _answer_by_number,
		"step_key": func() -> Variant: return ctl.step, "pad_aside": _pad_aside})
	nav.pad_keyboard_changed.connect(func(up: bool) -> void:
		_pad_open = up
		if not up and _legal_undo.is_valid():
			var _l0 := _legal_undo
			_legal_undo = Callable()
			_l0.call()
		if not up and _kb_inset <= 0.0:
			for _l1 in _made_way:
				if is_instance_valid(_l1):
					(_l1 as Control).visible = true
			_made_way.clear()
		_settle_frames = maxi(_settle_frames, 4))

func _enter_tree() -> void:
	if _rebuild_on_enter and _frame != null and not _closed:
		_rebuild_on_enter = false
		_rebuild.call_deferred()

func _exit_tree() -> void:
	_rebuild_on_enter = _frame != null
	keyboard.dismiss()
	if _body_preview != null and is_instance_valid(_body_preview) and _body_preview.morph != null:
		_body_preview.morph.set_process(false)

func _on_viewport_changed() -> void:
	_down.clear()
	_fit_scale()
	_rebuild()

func _process(_l0: float) -> void:
	_apply_motion()
	if _closed or _frame == null:
		return
	if not _down.is_empty() and Time.get_ticks_msec() - _down_at > 10000:
		_down.clear()
		if _rebuild_held:
			_rebuild()
	if safe_area() != _last_safe or get_viewport().get_visible_rect().size != _last_viewport:
		_down.clear()
		_fit_scale()
		_rebuild()
	if _settle_frames > 0:
		_settle_frames -= 1
		_settle()
	_keep_measure()
	_fit_card()
	keyboard.tick()
	_apply_keyboard(false)
	if _keep_frames > 0:
		_keep_frames -= 1
		_keep_field_in_view()

func _input(_l0: InputEvent) -> void:
	if _closed:
		return
	if _l0 is InputEventMouseButton and _l0.button_index == MOUSE_BUTTON_LEFT:
		_press_keyboard(_l0)
		_pointer(-1, _l0.pressed)
	elif _l0 is InputEventScreenTouch:
		_press_keyboard(_l0)
		_pointer(_l0.index, _l0.pressed or (_l0 as InputEventScreenTouch).canceled == false and _l0.pressed)
	elif nav != null and _l0 is InputEventKey and _l0.pressed and (_l0.keycode == KEY_ESCAPE or _l0.is_action_pressed("ui_cancel")):
		nav._input(_l0)

func _nav_back() -> void:
	if not TygaZenSoftKeyboard.touch():
		keyboard.dismiss()
	system_back()

func _answer_by_number(_l0: int) -> bool:
	if nav == null:
		return false
	var _l1: Array = []
	for c in nav.order():
		if c is Control and String((c as Control).name).begins_with("Check_"):
			_l1.append(c)
	if _l0 > _l1.size():
		return false
	nav.activate(_l1[_l0 - 1], "key")
	return true

func _pointer(_l0: int, _l1: bool) -> void:
	if _l1:
		_down[_l0] = true
		_down_at = Time.get_ticks_msec()
		return
	if not _down.erase(_l0) or not _down.is_empty() or not _rebuild_held:
		return
	_held_rebuild.call_deferred()

func _held_rebuild() -> void:
	if _down.is_empty() and _rebuild_held:
		_rebuild()

func _press_keyboard(_l0: InputEvent) -> void:
	if not _l0.is_pressed():
		return
	if _down.is_empty():
		_press_took_keyboard = false
	if keyboard.press(_l0.position):
		_press_took_keyboard = true

func press_in_flight() -> bool:
	return not _down.is_empty()

func system_back() -> void:
	var _l0 := Engine.get_process_frames()
	if _l0 == _back_frame:
		return
	_back_frame = _l0
	if keyboard.dismiss():
		return
	if _country_open:
		_country_open = false
		_rebuild()
		return
	back_pressed()

func on_screen_back() -> void:
	if _press_took_keyboard:
		_press_took_keyboard = false
		return
	system_back()

func _notification(_l0: int) -> void:
	if _l0 == NOTIFICATION_WM_GO_BACK_REQUEST:
		system_back()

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
	var _l5 := Rect2((_l2.position - _l4) / _l3, _l2.size / _l3).intersection(_l0)
	return _l5 if _l5.has_area() else _l0

func _dpi() -> float:
	return TygaZenDevice.dpi()

func _mobile() -> bool:
	return TygaZenDevice.mobile()

func _fit_scale() -> bool:
	var _l0 := get_viewport().get_visible_rect().size
	_last_viewport = _l0
	var w := maxf(1.0, _l0.x)
	var _l1 := maxf(1.0, _l0.y)
	var _l2 := w > _l1
	var s := TygaZenDevice.panel_scale(Vector2(w, _l1))
	var tier := TygaZenDevice.device_class(Vector2(w, _l1))
	var _l3 := _l2 != _land or absf(s - _scale) > 0.0001 or tier != _tier
	_land = _l2
	_tier = tier
	_scale = s
	_frame.scale = Vector2(s, s)
	_frame.position = Vector2.ZERO
	_frame.size = _l0 / s
	var _l4 := safe_area()
	_last_safe = _l4
	_insets = Vector4(_l4.position.x / s, _l4.position.y / s, (_l0.x - _l4.end.x) / s, (_l0.y - _l4.end.y) / s)
	if _l3 and not _logged_for == Vector3(w, _l1, s):
		_logged_for = Vector3(w, _l1, s)
		print(TygaZenDevice.log_line("wizard", Vector2(w, _l1), s, tier) + ", safe area %s" % [_insets.round()])
	return _l3

func card_rect_pt() -> Rect2:
	if _card == null or not is_instance_valid(_card) or not _card.is_inside_tree():
		return Rect2()
	var _l0 := _card.get_global_transform_with_canvas()
	var _l1 := TygaZenDevice.pt_per_vp(get_viewport().get_visible_rect().size)
	return Rect2(_l0.origin * _l1, _card.size * _l0.get_scale() * _l1)

func card_room_pt() -> Rect2:
	var _l0 := TygaZenDevice.pt_per_vp(get_viewport().get_visible_rect().size)
	return Rect2(safe_area().position * _l0, safe_area().size * _l0).grow(-page_gutter() * unit_points())

func page_gutter() -> float:
	return _glass_gutter() if first_page() else GUTTER

func _log_card(_l0: float) -> void:
	if _settle_frames > 0 or _card_box.size.x < 1.0:
		return
	var _l1 := card_rect_pt()
	var _l2 := card_room_pt()
	var _l3 := "%d|%v|%v|%v|%v|%.3f" % [ctl.step, _l1.position.round(), _l1.size.round(), _l2.position.round(), _l2.size.round(), _l0]
	if _l3 == _card_logged_for:
		return
	_card_logged_for = _l3
	print("[Tygazen] wizard card: step %s, drawn at (%.0f, %.0f) %.0fx%.0f pt, room (%.0f, %.0f) %.0fx%.0f pt, scale %.3f%s" % [
		TygaZenWizardController.Step.find_key(ctl.step), _l1.position.x, _l1.position.y, _l1.size.x, _l1.size.y, _l2.position.x,
		_l2.position.y, _l2.size.x, _l2.size.y, _l0, "" if _l2.grow(1.5).encloses(_l1) else ", OUTSIDE its room"])

func unit_points() -> float:
	return _scale * TygaZenDevice.pt_per_vp(get_viewport().get_visible_rect().size)

func tier() -> int:
	return _tier

func min_text() -> float:
	return theme.min_text(_tier)

func compact() -> bool:
	return _compact

func card_size() -> Vector2:
	return Vector2(_card_w(), _card_h())

func _rs(_l0: int) -> int:
	return theme.role_size(_l0, _tier)

func _pad() -> float:
	return S4 if _tier == TT.PHONE else S6

func _pill_h() -> float:
	var _l0 := 56.0
	if _tier == TT.PHONE:
		_l0 = 44.0 if _compact else 52.0
	return maxf(theme.button_height, _l0)

func _field_h() -> float:
	return maxf(48.0, ceilf(_rs(TR.BODY) * 2.4 / 4.0) * 4.0)

func _panel_w() -> float:
	return _frame.size.x

func _panel_h() -> float:
	return _frame.size.y

func _framed_card() -> bool:
	return TygaZenThemeSlot.is_set(theme.panel_frame)

func _card_pad_h() -> float:
	var _l0 := theme.panel_frame
	return 2.0 * _pad() + (float(_l0.border_left + _l0.border_right) if _framed_card() else 0.0)

func _card_pad_v() -> float:
	var _l0 := theme.panel_frame
	return 2.0 * _pad() + (float(_l0.border_top + _l0.border_bottom) if _framed_card() else 0.0)

func _stroke() -> float:
	return 0.0 if _framed_card() else theme.panel_stroke_width

func _card_w() -> float:
	if not _land:
		return minf(_panel_w() - 2.0 * GUTTER, INF if _tier == TT.PHONE else TABLET_CARD_W)
	var _l0 := _panel_w() - _insets.x - _insets.z - 2.0 * GUTTER - theme.shadow_offset
	if _l0 >= DESK_CARD_W and _panel_h() - _insets.y - _insets.w - 2.0 * GUTTER - theme.layout_shadow() >= DESK_CARD_H:
		return DESK_CARD_W
	return _l0

func _card_h() -> float:
	return minf(DESK_CARD_H, _panel_h() - _insets.y - _insets.w - 2.0 * GUTTER - theme.layout_shadow())

func _inner_w() -> float:
	if _land:
		return _card_w() - _card_pad_h() - 2.0 * _stroke()
	var w := _panel_w() - _insets.x - _insets.z - 2.0 * GUTTER
	if _tier != TT.PHONE:
		w = minf(w, TABLET_CARD_W)
	return w - theme.shadow_offset - _card_pad_h() - 2.0 * _stroke()

func _inner_h() -> float:
	return _card_h() - _card_pad_v() - 2.0 * _stroke()

func _single_w() -> float:
	if not _land:
		return _inner_w()
	return _inner_w() if ctl.step == TygaZenWizardController.Step.REVEAL else minf(_inner_w(), SINGLE_COL_W)

func _left_w() -> float:
	if _single:
		return _single_w()
	if not _land:
		return _inner_w()
	var _l0 := BODY_LEFT_SHARE if ctl.step == TygaZenWizardController.Step.BODY and not _compact \
		else CLAIM_TIGHT_SHARE if _compact and ctl.step == TygaZenWizardController.Step.CLAIM and claim_tight_level() >= 2 \
		else 0.40
	return floorf((_inner_w() - COL_GAP) * _l0)

func _right_w() -> float:
	if _single:
		return _single_w()
	return _inner_w() - _left_w() - COL_GAP if _land else _inner_w()

func _preview_h(_l0: float, _l1: float) -> float:
	if not _land:
		return _l1 if _tier == TT.PHONE else roundf(_l1 * 1.5)
	var _l2 := floorf(_left_w() * _l0)
	return minf(_l2, floorf(_card_h() * 0.30)) if _compact else _l2

static func single_column(_l0: int) -> bool:
	var _l1 := TygaZenWizardController.Step
	return _l0 in [_l1.LOGIN, _l1.INBOX, _l1.DONE, _l1.REVEAL]

func _grid_step() -> bool:
	var _l0 := TygaZenWizardController.Step
	return ctl.step in [_l0.WELCOME, _l0.ROLL, _l0.CUSTOMISE] or (ctl.step in [_l0.HANDLE, _l0.BOARD] and _country_open)

func _actions_left() -> bool:
	var _l0 := TygaZenWizardController.Step
	return ctl.step in [_l0.HANDLE, _l0.BOARD]

func hero_3d() -> bool:
	var _l0 := TygaZenWizardController.Step
	return _shows_body() and ctl.step in [_l0.BODY, _l0.REVEAL, _l0.DONE]

func _grow_preview() -> bool:
	return (_compact or _shows_body()) if _land else _portrait_grow()

func _portrait_grow() -> bool:
	return not _land and ctl.step == TygaZenWizardController.Step.CUSTOMISE

func _on_node_added(_l0: Node) -> void:
	if _l0 is BaseButton and is_ancestor_of(_l0) and not _l0.button_down.is_connected(_on_press):
		_l0.button_down.connect(_on_press.bind(_l0))

func _on_press(_l0: BaseButton) -> void:
	if not _l0.disabled:
		play_sound(theme.click)

func play_sound(_l0: AudioStream) -> void:
	if _l0 == null or _sfx == null:
		return
	_sfx.stream = _l0
	_sfx.volume_db = linear_to_db(maxf(theme.sound_volume, 0.0001))
	_sfx.play()
	sound_played.emit(_l0)

func w(s: String) -> String:
	return theme.word(s)

func refresh() -> void:
	_rebuild()

func _rebuild() -> void:
	if _closed or _frame == null:
		return
	if not is_inside_tree():
		_rebuild_on_enter = true
		return
	if not _down.is_empty():
		_rebuild_held = true
		return
	_rebuild_held = false
	_built_frame = Engine.get_process_frames()
	keyboard.dismiss()
	_kb_scroll = null
	_land_scroll = null
	_made_way.clear()
	_pinned.clear()
	_kb_inset = -1.0
	_handle_field = null
	_handle_hint = null
	_handle_primary = null
	_code_field = null
	_code_line = null
	_code_primary = null
	_send_again = null
	_code_focused = false
	_code_boxes.clear()
	_board_host = null
	_board_most = 2
	_cols = null
	_pill_pair = [null, null]
	var _l0 := Vector2i(get_viewport().get_visible_rect().size)
	if _board_stacked_for != _l0:
		_board_stacked = false
		_board_stacked_for = _l0
	_below_actions.clear()
	_actions_lead = null
	_portrait_scroll = null
	_portrait_band = null
	_folds.clear()
	_grid = null
	_grid_cells = null
	_card_scroll = null
	_chip_pad = S2
	if _body_preview != null and _body_preview.get_parent() != null:
		_body_preview.get_parent().remove_child(_body_preview)
	if not _shows_body() and _body_preview != null:
		_body_preview.queue_free()
		_body_preview = null
	for c in _frame.get_children():
		_frame.remove_child(c)
		c.queue_free()
	_backdrop.color = Color(0, 0, 0, theme.dim_alpha) if theme.dim_over_game else theme.background
	var _l1 := TygaZenWizardController.Step
	_compact = _land and _card_h() < DESK_CARD_H - 0.5
	_single = single_column(ctl.step) and not _compact
	var _l2 := _grid_step()
	_tall = _land and (_l2 or _compact or hero_3d())
	_page_theme()
	if first_page():
		_card_col = null
		_left = null
		_right = null
		_grid = null
		_box_fixed = -1.0
		var _l3 := _build_glass_page()
		_card_min_y = _card.custom_minimum_size.y
		TygaZenNav.mark_pad_column(_work)
		_settle_frames = 4
		_apply_keyboard(true)
		_after_build(_l3)
		return
	var _l4 := theme.shadow_offset
	var _l5 := theme.layout_shadow()

	var _l6 := MarginContainer.new()
	_l6.name = "tz-root"
	_l6.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l6.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var _l7 := 0.0 if _land else GUTTER
	_face_shift = Vector2(_l4, _l5) * 0.5
	_l6.add_theme_constant_override("margin_left", roundi(_insets.x + _l7 + _face_shift.x))
	_l6.add_theme_constant_override("margin_top", roundi(_insets.y + _l7 + _face_shift.y))
	_l6.add_theme_constant_override("margin_right", roundi(_insets.z + _l7 - _face_shift.x))
	_l6.add_theme_constant_override("margin_bottom", roundi(_insets.w + _l7 - _face_shift.y))
	_frame.add_child(_l6)
	_root_margin = _l6
	_base_top = _insets.y + _l7
	_base_foot = _insets.w + _l7
	var _l8 := FX.make(false, "tz-column")
	_l8.justify = FX.Justify.CENTER
	_l8.align_items = FX.Align.CENTER
	_l6.add_child(_l8)

	var _l9 := MarginContainer.new()
	_l9.name = "tz-shadow"
	_l9.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l9.add_theme_constant_override("margin_right", roundi(_l4))
	_l9.add_theme_constant_override("margin_bottom", roundi(_l5))
	var _l10 := _flat(theme.panel_shadow, theme.panel_radius)
	_l9.draw.connect(func() -> void:
		if _l4 > 0.0:
			_l9.draw_style_box(_l10, Rect2(Vector2(_l4, _l4), _l9.size - Vector2(_l4, _l5))))
	_card = PanelContainer.new()
	_card.name = CARD_NAME
	var _l11 := _flat(theme.panel, theme.panel_radius)
	_l11.set_border_width_all(roundi(theme.panel_stroke_width))
	_l11.border_color = theme.panel_stroke
	_card.add_theme_stylebox_override("panel", _l11)
	var _l12 := TygaZenThemeSlot.apply(_card, theme.panel_frame, false)
	var _l13: StyleBox = _card.get_theme_stylebox("panel")
	var _l14 := theme.panel_frame
	var _l15 := _stroke()
	_l13.content_margin_left = _pad() + _l15 + (_l14.border_left if _l12 else 0)
	_l13.content_margin_right = _pad() + _l15 + (_l14.border_right if _l12 else 0)
	_l13.content_margin_top = _pad() + _l15 + (_l14.border_top if _l12 else 0)
	_l13.content_margin_bottom = _pad() + _l15 + (_l14.border_bottom if _l12 else 0)
	_card.clip_contents = true
	_l9.add_child(_card)
	_l8.add_child(_l9)
	if _land:
		_card.custom_minimum_size = Vector2(_card_w(), _card_h() if _tall else (0.0 if _compact else minf(DESK_CARD_MIN_H, _card_h())))
		if _tall:
			FX.fixed(_l9, _card_h() + _l4)
	else:
		var _l16 := _panel_h() - _insets.y - _insets.w - 2.0 * GUTTER
		var _l17 := _panel_w() - _insets.x - _insets.z - 2.0 * GUTTER
		if _tier != TT.PHONE:
			_l17 = minf(_l17, TABLET_CARD_W + _l4)
		_l9.custom_minimum_size.x = _l17
		if _l2:
			if _tier == TT.PHONE:
				FX.grow(_l9, 1.0)
			else:
				FX.fixed(_l9, minf(TABLET_CARD_H, _l16))
	_card_box = _l9
	_box_fixed = float(_l9.get_meta("fx_fixed", -1.0))
	_card_min_y = _card.custom_minimum_size.y
	_card_col = FX.make(false, "tz-card-col")
	_card.add_child(_card_col)
	if _land and not _tall:
		_card_col.justify = FX.Justify.CENTER

	var _l18 := _heading(_title(), TR.TITLE)
	_l18.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_spacing(_l18, 1.0)
	FX.margin_bottom(_l18, S4 if _land and not _compact else (S2 if _compact else S3))
	var _l19: Control = _l18
	if _compact and ctl.step == _l1.CLAIM:
		var _l20 := HFlowContainer.new()
		_l20.name = "tz-title-line"
		_l20.alignment = FlowContainer.ALIGNMENT_CENTER
		_l20.add_theme_constant_override("h_separation", roundi(S3))
		_l18.autowrap_mode = TextServer.AUTOWRAP_OFF
		FX.margins(_l18, 0, 0)
		_l20.add_child(_l18)
		var _l21 := _text("@" + _shown_handle(), TR.HEADING, theme.ink, true, false)
		_l21.autowrap_mode = TextServer.AUTOWRAP_OFF
		_l20.add_child(_l21)
		FX.margin_bottom(_l20, S2)
		_l19 = _l20
	var _l22 := not (ctl.step == _l1.REVEAL and not _compact)
	if _l22 and not _compact:
		_card_col.add_child(_l19)

	var _l23 := FX.make(_land and not _single, "tz-cols")
	_cols = _l23
	if _l2 or _tall:
		FX.grow(_l23, 1.0)
	_left = FX.make(false, LEFT_NAME)
	_right = FX.make(false, RIGHT_NAME)
	var _l24 := _land and not _compact
	var _l25: TygaZenFlexBox = null
	var _l26: TygaZenFlexBox = null
	if _compact:
		_l23.row = true
		var _l27 := FX.make(false, LEFT_COL_NAME)
		FX.fixed(_l27, _left_w())
		FX.margin_right(_l27, COL_GAP)
		var _l28 := FX.make(false, RIGHT_COL_NAME)
		FX.grow(_l28, 1.0)
		if _l2:
			var _l29 := _fold(true)
			FX.grow(_l29.wrap, 1.0)
			_l27.add_child(_l29.wrap)
			_l29.content.add_child(_left)
			FX.grow(_left, 1.0)
		else:
			FX.grow(_left, 1.0)
			_left.justify = FX.Justify.CENTER
			_l27.add_child(_left)
		if ctl.step == _l1.REVEAL:
			FX.grow(_right, 1.0)
			_right.justify = FX.Justify.CENTER
			_right.add_child(_l19)
			_l28.add_child(_right)
		else:
			if _l22 and claim_tight():
				_l27.add_child(_l19)
				_l27.move_child(_l19, 0)
			elif _l22:
				_l28.add_child(_l19)
			if _l2:
				FX.grow(_right, 1.0)
				_l28.add_child(_right)
				TygaZenNav.mark_pad_column(_right)
			else:
				var _l30 := _fold(false)
				FX.grow(_l30.wrap, 1.0)
				_l28.add_child(_l30.wrap)
				_l26 = FX.make(false, "tz-moved")
				_l30.content.add_child(_l26)
				_l30.content.add_child(_right)
				TygaZenNav.mark_pad_column(_l30.content)
		_l25 = FX.make(false, FOOT_NAME)
		_l28.add_child(_l25)
		_l23.add_child(_l27)
		_l23.add_child(_l28)
		_card_col.add_child(_l23)
	elif _land and _single:
		var _l31 := FX.make(false, LEFT_COL_NAME)
		_l31.custom_minimum_size.x = _single_w()
		FX.align(_l31, FX.Align.CENTER)
		if _tall:
			FX.grow(_l31, 1.0)
			FX.grow(_left, 1.0)
		_l31.add_child(_left)
		_right = _left
		_l23.add_child(_l31)
		var _l32 := _kb_wrap(_l23)
		if _l32 == _l23 and not _tall:
			var _l33 := _scroller()
			_l33.name = LAND_SCROLL_NAME
			_l33.clip_contents = false
			_l23.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_l33.add_child(_l23)
			_land_scroll = _l33
			_l32 = _l33
		_card_col.add_child(_l32)
	elif _land:
		var _l27 := FX.make(false, LEFT_COL_NAME)
		FX.fixed(_l27, _left_w())
		FX.margin_right(_l27, COL_GAP)
		FX.grow(_left, 1.0)
		_l27.add_child(_left)
		if not _actions_left():
			_left.justify = FX.Justify.CENTER
		FX.grow(_right, 1.0)
		_l23.add_child(_l27)
		_l23.add_child(_right)
		_card_col.add_child(_kb_wrap(_l23))
	elif _l2 and not _customise_memo().get("scroll", false):
		if _portrait_grow():
			FX.grow(_left, 1.0)
		else:
			FX.grow(_right, 1.0)
		_l23.add_child(_left)
		_l23.add_child(_right)
		_card_col.add_child(_l23)
	else:
		var _l34 := _fold(false)
		_l34["portrait"] = true
		var _l35: Control = _l34.content
		_l35.name = "tz-scroll-content"
		_l35.add_child(_left)
		if _single:
			_right = _left
		else:
			_l35.add_child(_right)
		_portrait_scroll = _l34.view
		_portrait_band = _l34.wrap
		_l23.add_child(_l34.wrap)
		_card_col.add_child(_l23)

	var _l36: Array = [null, null]
	match ctl.step:
		_l1.WELCOME, _l1.ROLL:
			_build_spawn(_l36)
		_l1.CUSTOMISE:
			_build_customise(_l36)
		_l1.HANDLE, _l1.BOARD:
			_build_handle(_l36)
		_l1.CLAIM:
			_build_claim(_l36)
		_l1.INBOX:
			_build_inbox(_l36)
		_l1.DONE:
			_build_done(_l36)
		_l1.CODE:
			_build_code(_l36)
		_l1.BODY:
			_build_body(_l36)
		_l1.REVEAL:
			_build_reveal(_l36)
		_l1.LOGIN:
			_build_login(_l36)
	var _l37 := ctl.step in [_l1.HANDLE, _l1.BOARD]
	if _l26 != null:
		for c in _left.get_children():
			if not c.has_meta(PLAYER_META):
				c.reparent(_l26, false)

	var _l38: TygaZenCandyButton = _l36[0]
	var _l39: TygaZenCandyButton = _l36[1]
	_pills = FX.make(false, PILLS_NAME)
	var _l40: TygaZenFlexBox
	var _l41: float
	if _compact:
		_l40 = _l25
		_l41 = _right_w()
	elif _l24:
		_l40 = _left if _single or _actions_left() else _right
		_l41 = _single_w() if _single else (_left_w() if _actions_left() else _right_w())
	else:
		_l40 = _card_col
		_l41 = _single_w() if _land and _single else _inner_w()
	var _l42 := _tier == TT.PHONE and not _land and not phone_row()
	var _l43 := _actions_lead != null or (not _l42 and (_l38 == null or _l39 == null
		or _l38.measured_need() + _l39.measured_need() + S2 <= _l41))
	var _l44 := _l24 and (_l2 or _tall)
	if _l44:
		FX.auto_before(_pills)
		FX.margin_top(_pills, S4)
	else:
		FX.margin_top(_pills, S2 if _compact else (S4 if _l24 else S3))
	if _actions_lead != null:
		_pills.row = true
		_pills.align_items = FX.Align.CENTER
		FX.grow(_actions_lead, 1.0)
		FX.margin_right(_actions_lead, S3)
		_pills.add_child(_actions_lead)
	if _l38 != null:
		_pills.add_child(_l38)
	if _l39 != null:
		_pills.add_child(_l39)
	if _actions_lead != null and _l39 != null:
		FX.fixed(_l39, maxf(_l39.measured_need(), roundf(_l41 * 0.25)))
	else:
		_layout_pills(_l38, _l39, _l43, _l41)
		_pill_pair = [_l38, _l39]
		_pill_row = _l43
		_pill_host_w = _l41
	_l40.add_child(_pills)
	if not ctl.error.is_empty() and not _l37:
		var _l45 := _text(ctl.error, TR.BODY, theme.field_error, true)
		_l45.name = ERROR_NAME
		_l45.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		FX.margin_top(_l45, S2)
		_l40.add_child(_l45)
	for _l46 in _below_actions:
		_l40.add_child(_l46)
	if not _compact:
		TygaZenNav.mark_pad_column(_l40)
	_settle_frames = 4
	_apply_keyboard(true)
	if nav != null and _nav_country != _country_open:
		if nav.mode != "" and nav.activated_within():
			var _l47 := COUNTRY_SEARCH_NAME if _country_open else "tz-country-field"
			nav.focus_first_laid_out(func() -> Variant: return _frame.find_child(_l47, true, false) if _frame != null else null)
		else:
			nav.drop_focus()
	_nav_country = _country_open
	_after_build(_l39)

func phone_row() -> bool:
	return _single or ctl.step in [TygaZenWizardController.Step.ROLL, TygaZenWizardController.Step.WELCOME]

func _layout_pills(_l0: TygaZenCandyButton, _l1: TygaZenCandyButton, _l2: bool, _l3: float) -> void:
	_pills.row = _l2
	for _l4 in [_l0, _l1]:
		if _l4 != null:
			for _l5 in ["fx_grow", "fx_fixed", "fx_align"]:
				if _l4.has_meta(_l5):
					_l4.remove_meta(_l5)
	if _l0 != null:
		FX.margins(_l0, 0, 0 if _l2 else S2, 0, S2 if _l2 else 0)
	if _l0 != null and _l1 != null:
		if not _l2:
			_l0.custom_minimum_size.x = 0.0
			return
		var _l6 := minf(secondary_width(_l0), maxf(MIN_HIT, _l3 - S2 - _l1.floor_need()))
		_l0.custom_minimum_size.x = _l6
		FX.fixed(_l0, _l6)
		FX.grow(_l1, 1.0)
		return
	for _l4 in [_l0, _l1]:
		if _l4 != null:
			_l4.custom_minimum_size.x = 0.0
			if _l2:
				FX.grow(_l4, 1.0)

static func secondary_width(_l0: TygaZenCandyButton) -> float:
	return maxf(MIN_HIT, _l0.measured_need())

func _title() -> String:
	var _l0 := TygaZenWizardController.Step
	match ctl.step:
		_l0.CUSTOMISE:
			return "Make it yours"
		_l0.HANDLE, _l0.BOARD:
			return "Pick your handle"
		_l0.CLAIM:
			return "Claim your player"
		_l0.INBOX:
			return "Check your email"
		_l0.DONE:
			return "You're a " + theme.brand.to_lower() + " now."
		_l0.CODE:
			return "Enter your code"
		_l0.BODY:
			return "Your 3D body"
		_l0.REVEAL:
			return "Meet your " + theme.brand
		_l0.LOGIN:
			return "Welcome back"
	return "Spawn your player"

func back_pressed() -> void:
	var _l0 := TygaZenWizardController.Step
	if ctl.step == _l0.REVEAL:
		_skip_reveal()
		return
	if ctl.edit_only and ctl.step == _l0.BODY:
		ctl.back()
		return
	if ctl.step in [_l0.ROLL, _l0.WELCOME, _l0.DONE, _l0.CODE] or (ctl.edit_only and ctl.step == _l0.CUSTOMISE) \
			or (ctl.login_only and ctl.step == _l0.LOGIN):
		_finish(session.current() if ctl.step == _l0.DONE else null)
	else:
		ctl.back()

func _back_pressed() -> void:
	back_pressed()

func _fold(_l0: bool) -> Dictionary:
	var _l1 := Control.new()
	_l1.name = "tz-fold"
	_l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l1.clip_contents = true
	var _l2 := Control.new()
	_l2.name = FOLD_CLIP_NAME
	_l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l2.clip_contents = true
	_l2.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l1.add_child(_l2)
	var _l3 := _scroller()
	_l3.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l2.add_child(_l3)
	var _l4 := FX.make(false, "tz-fold-content")
	_l4.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l3.add_child(_l4)
	var _l5 := ColorRect.new()
	_l5.name = FOLD_COVER_NAME
	_l5.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l5.color = theme.panel
	_l5.visible = false
	_l5.anchor_right = 1.0
	_l5.anchor_bottom = 1.0
	_l1.add_child(_l5)
	var _l6 := TextureRect.new()
	_l6.name = FADE_NAME
	_l6.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l6.texture = _fade_texture()
	_l6.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_l6.stretch_mode = TextureRect.STRETCH_SCALE
	_l6.visible = false
	_l6.anchor_right = 1.0
	_l1.add_child(_l6)
	var _l7 := Control.new()
	_l7.name = FOLD_MORE_NAME
	_l7.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l7.visible = false
	_l7.size = Vector2(FOLD_MORE_W, FOLD_MORE_H)
	var _l8 := theme.muted
	_l7.draw.connect(func() -> void:
		var _l9 := _l7.size
		_l7.draw_polyline(PackedVector2Array([Vector2(1, 1), Vector2(_l9.x / 2.0, _l9.y - 1), Vector2(_l9.x - 1, 1)]), _l8, 2.0, true))
	_l1.add_child(_l7)
	var _l10 := {"view": _l3, "wrap": _l1, "fade": _l6, "cover": _l5, "content": _l4, "pin": _l0, "clip": _l2,
		"more": _l7}
	_l3.get_v_scroll_bar().value_changed.connect(func(_v: float) -> void:
		_update_fold(_l10)
		_settle_frames = maxi(_settle_frames, 1))
	_l3.resized.connect(func() -> void:
		if _l0:
			_l4.custom_minimum_size.y = _l1.size.y
		_settle_frames = maxi(_settle_frames, 2))
	_folds.append(_l10)
	return _l10

static func fold_atom(v: Node) -> bool:
	if v is LineEdit or v is BaseButton or v is TextureRect:
		return not _has_ancestor_of(v, "BaseButton") and not _has_ancestor_of(v, "LineEdit")
	if v is Label:
		return not _has_ancestor_of(v, "BaseButton")
	return v.name == YOUR_ROW_NAME or String(v.name).begins_with(NEIGHBOUR_ROW_NAME)

static func _has_ancestor_of(v: Node, _l0: String) -> bool:
	var _l1 := v.get_parent()
	while _l1 != null:
		if _l1.is_class(_l0):
			return true
		_l1 = _l1.get_parent()
	return false

func _update_fold(_l0: Dictionary) -> void:
	var _l1: ScrollContainer = _l0.view
	var _l2: Control = _l0.wrap
	var _l3: TextureRect = _l0.fade
	var _l4: ColorRect = _l0.cover
	if not is_instance_valid(_l1) or not _l1.is_inside_tree():
		return
	_l4.visible = false
	var _l5 := _l0.content as Control
	var _l6 := _unit_rect(_l2)
	var _l7 := _l6.size.y
	var _l8 := _unit_rect(_l5)
	var _l9 := _l7 >= 1.0 and _l8.end.y > _l6.end.y + 0.5
	if _l0.get("portrait", false) and (_pad_open or (nav != null and nav.pad_keyboard() != null)):
		_l9 = false
	var _l10 := _l6.end.y
	var _l11 := _l6.position.y
	if _l9:
		var _l12 := _l6.end.y
		var _l13: Array[Rect2] = []
		var _l14: Array[Rect2] = []
		var _l15: Array[Rect2] = []
		var _l16: Array[Rect2] = []
		for v in _l5.find_children("*", "Control", true, false):
			if not (v as Control).is_visible_in_tree():
				continue
			if _in_own_scroller(v, _l1):
				continue
			var _l17 := _unit_rect(v)
			if fold_atom(v):
				_l13.append(_l17)
				if v.has_meta(FIELD_LABEL_META):
					_l14.append(_l17)
			elif _fold_box(v) and _l17.position.y > _l6.position.y + 0.5:
				if _l17.size.y <= _l7 + 0.5 and _l17.position.y >= _l6.position.y + _l7 * 0.5 - 0.5:
					_l15.append(_l17)
				else:
					_l16.append(_l17)
		for _l17 in _l13:
			if _l17.end.y > _l6.position.y + 0.5 and _l17.position.y < _l12 - 0.5 and _l17.end.y > _l12 + 0.5:
				_l10 = minf(_l10, _l17.position.y)
		for _l17 in _l15:
			if _l17.position.y < _l12 - 0.5 and _l17.end.y > _l12 + 0.5:
				_l10 = minf(_l10, _l17.position.y)
		var _l18 := true
		while _l18:
			_l18 = false
			for _l17 in _l13:
				if _l17.position.y < _l10 - 0.5 and _l17.end.y > _l10 + 0.5:
					_l10 = _l17.position.y
					_l18 = true
			for _l17 in _l14:
				if _l17.position.y < _l10 - 0.5 and _l17.end.y <= _l10 + 0.5 and _l10 - _l17.end.y <= S2 + 0.5:
					_l10 = _l17.position.y
					_l18 = true
			for _l17 in _l15:
				if _l17.position.y < _l10 - 0.5 and _l17.end.y > _l10 + 0.5:
					_l10 = _l17.position.y
					_l18 = true
			for _l17 in _l16:
				if _l17.position.y < _l10 - 0.5 and _l17.end.y > _l10 + 0.5 and _l10 - _l17.position.y <= S6:
					_l10 = _l17.position.y
					_l18 = true
		for _l17 in _l13:
			if _l17.end.y <= _l10 + 0.5 and _l17.end.y > _l6.position.y:
				_l11 = maxf(_l11, _l17.end.y)
	var _l19 := clampf(_l10 - _l6.position.y, 0.0, _l7)
	var _l20 := -(_l7 - _l19) if _l9 else 0.0
	var _l21: Control = _l0.clip
	if absf(_l21.offset_bottom - _l20) >= 0.5:
		_l21.offset_bottom = _l20
		_l1.offset_bottom = -_l20
	var _l22 := clampf(maxf(_l11, _l10 - S6) - _l6.position.y, 0.0, _l19)
	_l3.visible = _l9 and _l19 - _l22 >= 2.0
	_l3.offset_top = _l22
	_l3.offset_bottom = _l19
	_l3.anchor_top = 0.0
	_l3.anchor_bottom = 0.0
	var _l23: Control = _l0.more
	_l23.visible = _l9 and not _l3.visible
	if _l23.visible:
		var _l24 := _l7 - _l19
		var _l25 := _l19 + (_l24 - FOLD_MORE_H) / 2.0 if _l24 >= FOLD_MORE_H + 4.0 else _l7 - FOLD_MORE_H - 2.0
		_l23.position = Vector2(roundf((_l6.size.x - FOLD_MORE_W) / 2.0), roundf(_l25))

static func _in_own_scroller(v: Node, _l0: Node) -> bool:
	var _l1 := v.get_parent()
	while _l1 != null and _l1 != _l0:
		if _l1 is ScrollContainer:
			return true
		_l1 = _l1.get_parent()
	return false

static func _fold_box(v: Node) -> bool:
	return v.name == PANEL_NAME or (v is PanelContainer and (v as Control).has_theme_stylebox_override("panel") \
		and not _has_ancestor_of(v, "BaseButton"))

var _fade_tex: ImageTexture
var _fade_for := Color(0, 0, 0, -1)

func _fade_texture() -> ImageTexture:
	var c := glass_fill() if not _glass.is_empty() else theme.panel
	if _fade_tex != null and _fade_for == c:
		return _fade_tex
	_fade_for = c
	var _l0 := Image.create(1, 16, false, Image.FORMAT_RGBA8)
	for _l1 in 16:
		var _l2 := _l1 / 15.0
		_l0.set_pixel(0, _l1, Color(c.r, c.g, c.b, _l2 * _l2 * (3.0 - 2.0 * _l2)))
	_fade_tex = ImageTexture.create_from_image(_l0)
	return _fade_tex

func _scroller() -> ScrollContainer:
	var _l0 := ScrollContainer.new()
	_l0.name = SCROLL_NAME
	_l0.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_l0.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_l0.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_l0.follow_focus = true
	_scroll_cue(_l0)
	return _l0

const SCROLL_CUE_NAME := "tz-scroll-cue"
const SCROLL_THUMB_NAME := "tz-scroll-thumb"
const THUMB_ROOM := 8.0

func _scroll_cue(_l0: ScrollContainer) -> void:
	var _l1 := TextureRect.new()
	_l1.name = SCROLL_CUE_NAME
	_l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l1.texture = _fade_texture()
	_l1.stretch_mode = TextureRect.STRETCH_SCALE
	_l1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_l1.visible = false
	var _l2 := Panel.new()
	_l2.name = SCROLL_THUMB_NAME
	_l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var _l3 := _flat(theme.muted, 1.5)
	_l2.add_theme_stylebox_override("panel", _l3)
	_l2.visible = false
	_l0.add_child(_l1, false, Node.INTERNAL_MODE_BACK)
	_l0.add_child(_l2, false, Node.INTERNAL_MODE_BACK)
	var _l4 := func() -> void:
		if not is_instance_valid(_l0) or _l0.get_child_count() == 0:
			return
		var _l5 := _l0.get_child(0) as Control
		var _l6 := _l0.size.y
		var _l7 := _l5.size.y if _l5 != null else 0.0
		if _l6 < 1.0:
			return
		var _l8 := _l7 > _l6 + 1.0
		_l2.visible = _l8
		if _l5 is MarginContainer:
			_l5.add_theme_constant_override("margin_right", roundi(THUMB_ROOM if _l8 else 0.0))
		var _l9 := float(_l0.scroll_vertical)
		var _l10 := maxf(1.0, _l7 - _l6)
		_l1.visible = _l8 and _l9 < _l10 - 1.0
		_l1.position = Vector2(0, _l6 - S6)
		_l1.size = Vector2(_l0.size.x, S6)
		if not _l8:
			return
		var _l11 := maxf(MIN_HIT * 0.5, _l6 * _l6 / _l7)
		_l2.size = Vector2(3, _l11)
		_l2.position = Vector2(_l0.size.x - 1.0 - 3.0, (_l6 - _l11) * clampf(_l9 / _l10, 0.0, 1.0))
	_l0.resized.connect(_l4)
	_l0.get_v_scroll_bar().value_changed.connect(func(_v: float) -> void: _l4.call())
	_l0.get_v_scroll_bar().changed.connect(_l4)
	_l0.child_entered_tree.connect(func(c: Node) -> void:
		if c is Control and c.get_parent() == _l0 and not (c as Control).resized.is_connected(_l4):
			(c as Control).resized.connect(_l4))

static func cue_shown(_l0: ScrollContainer) -> bool:
	if _l0 == null:
		return false
	for c in _l0.get_children(true):
		if c.name == SCROLL_THUMB_NAME:
			return (c as Control).visible
	return false

func _settle() -> void:
	if _portrait_scroll != null and is_instance_valid(_portrait_scroll):
		var _l0: Control = _portrait_scroll.get_child(0)
		var _l1 := _l0.get_combined_minimum_size().y
		var _l2 := _panel_h() - _insets.y - _insets.w - 2.0 * GUTTER - (_foot() - _base_foot)
		var _l3 := _portrait_band.custom_minimum_size.y
		var _l4 := _card.get_combined_minimum_size().y + theme.layout_shadow() - _l3
		var _l5 := maxf(0.0, minf(_l1, _l2 - _l4))
		var _l6: Control = nav.pad_keyboard_field() if nav != null and nav.pad_keyboard() != null else null
		if _l6 != null and _portrait_scroll.is_ancestor_of(_l6):
			_l5 = maxf(_l5, minf(_l1, _l6.size.y + 2.0 * (TygaZenNav.RING_GAP + TygaZenNav.RING_WIDTH + 1.0) + S6))
			if _l1 > _l5 + 0.5:
				for _l7 in [PREVIEW_NAME, BODY_TILE_NAME]:
					for _l8 in _l0.find_children(_l7, "", true, false):
						if _l8 is Control and (_l8 as Control).visible:
							(_l8 as Control).visible = false
							_made_way.append(_l8)
							_settle_frames = maxi(_settle_frames, 2)
		if _l6 != null and _portrait_scroll.is_ancestor_of(_l6) and _l1 > _l5 + 0.5:
			_give_way(_l0, _l5)
		if absf(_l5 - _l3) > 0.5:
			_portrait_band.custom_minimum_size.y = _l5
			_settle_frames = maxi(_settle_frames, 2)
	_trim_to_fold()
	_title_gives()
	_band_gives()
	for _l9 in _folds:
		_update_fold(_l9)
	_size_kb_scroll()
	_size_land_scroll()
	if _kb_inset > 0.0:
		_pin_actions(true)
		_make_way()
		_keep_field_in_view()

func keyboard_up() -> bool:
	return keyboard.up()

func keyboard_inset() -> float:
	var _l0 := TygaZenSoftKeyboard.height()
	if _l0 < 1.0 or _scale <= 0.0:
		return 0.0
	var _l1 := 1.0
	if not TygaZenDevice.overridden():
		_l1 = 1.0 / TygaZenDevice.px_per_vp(get_viewport().get_visible_rect().size)
	return _l0 * _l1 / _scale

func _foot() -> float:
	return maxf(_base_foot, _kb_inset + GUTTER) if _kb_inset > 0.0 else _base_foot

func _room() -> float:
	return _panel_h() - _base_top - _foot() - theme.layout_shadow() - (GUTTER if _land else 0.0)

func _apply_keyboard(_l0: bool) -> void:
	if _closed or _root_margin == null or not is_instance_valid(_root_margin):
		return
	var _l1 := keyboard_inset()
	if not _l0 and (absf(_l1 - _kb_inset) < 0.5 or press_in_flight()):
		return
	_kb_inset = _l1
	var up := _l1 > 0.0
	_root_margin.add_theme_constant_override("margin_bottom", roundi(_foot() - (_face_shift.y if _kb_inset <= 0.0 else 0.0)))
	var _l2 := _room()
	if _card != null and is_instance_valid(_card):
		_card.custom_minimum_size.y = minf(_card_min_y, maxf(_l2, 0.0)) if up else _card_min_y
	if _card_box != null and is_instance_valid(_card_box) and _box_fixed >= 0.0:
		FX.fixed(_card_box, minf(_box_fixed, maxf(_l2, 0.0) + theme.layout_shadow()) if up else _box_fixed)
		var _l3 := _card_box.get_parent() as Control
		if _l3 != null:
			_l3.update_minimum_size()
			_l3.queue_sort()
	if _kb_scroll != null and is_instance_valid(_kb_scroll):
		_kb_scroll.clip_contents = up
	if not up:
		for _l4 in _made_way:
			if is_instance_valid(_l4):
				(_l4 as Control).visible = true
		_made_way.clear()
	elif _code_field != null and is_instance_valid(_code_field) and _code_field.is_inside_tree():
		_step_aside()
	_pin_actions(up)
	_size_kb_scroll()
	_settle_frames = maxi(_settle_frames, 4)
	_keep_frames = 4

func _card_room() -> Vector2:
	return Vector2(_panel_w() - _insets.x - _insets.z - 2.0 * GUTTER, _panel_h() - _insets.y - _insets.w - 2.0 * GUTTER)

func _keep_measure() -> void:
	if _card == null or not is_instance_valid(_card):
		return
	var _l0: int = TygaZenTheme.MEASURE_CHARS[_tier]
	for x in _card.find_children("*", "Label", true, false):
		var _l1 := x as Label
		if not _l1.has_meta(ROLE_META) or int(_l1.get_meta(ROLE_META)) not in [TR.BODY, TR.CAPTION] or _l1.label_settings == null:
			continue
		if _l1.autowrap_mode == TextServer.AUTOWRAP_OFF or not _l1.is_visible_in_tree():
			continue
		if _l1.has_meta(BALANCE_META) and not _l1.has_meta(MEASURE_OFF_META):
			continue
		var _l2 := _l1.get_parent() as Container
		if _l2 == null or _l2 is HFlowContainer or _l2 is HBoxContainer or _has_ancestor_of(_l1, "BaseButton"):
			continue
		var _l3 := _l1.has_meta(MEASURE_OFF_META)
		if not _l3 and (_l1.custom_minimum_size.x > 0.5 or _l1.size.x < 1.0):
			continue
		var _l4: float = float(_l1.get_meta(MEASURE_OFF_META)) if _l3 else _l2.size.x - _l1.size.x
		var _l5 := _l2.size.x - _l4
		if _l5 < 1.0:
			continue
		var _l6 := "%s|%d|%.0f|%d" % [_l1.text, _l1.label_settings.font_size, _l5, _l0]
		if str(_l1.get_meta(MEASURE_KEY_META, "")) == _l6:
			continue
		_l1.set_meta(MEASURE_KEY_META, _l6)
		var _l7 := float(_l1.get_meta(&"tz_measure_avail", -1.0))
		_l1.set_meta(&"tz_measure_avail", _l5)
		var _l8 := TygaZenTheme.measure_width(_l1.text, _l1.label_settings.font, _l1.label_settings.font_size, _l0, _l5)
		if _l8 >= _l5 - 0.5 and not _l3 and absf(_l7 - _l5) > 0.5:
			_l1.resized.emit()
		if _l8 < _l5 - 0.5:
			if not _l3:
				_l1.set_meta(MEASURE_OFF_META, _l4)
				_l1.set_meta(MEASURE_FLAGS_META, _l1.size_flags_horizontal)
			_l1.custom_minimum_size.x = _l8
			match _l1.horizontal_alignment:
				HORIZONTAL_ALIGNMENT_CENTER:
					_l1.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				HORIZONTAL_ALIGNMENT_RIGHT:
					_l1.size_flags_horizontal = Control.SIZE_SHRINK_END
				_:
					_l1.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		elif _l3:
			_l1.custom_minimum_size.x = 0.0
			_l1.size_flags_horizontal = int(_l1.get_meta(MEASURE_FLAGS_META))
			_l1.remove_meta(MEASURE_OFF_META)
			_l1.remove_meta(MEASURE_FLAGS_META)

func _fit_card() -> void:
	if _closed or _card == null or not is_instance_valid(_card) or _card_box == null or not is_instance_valid(_card_box) \
			or _card_col == null or not is_instance_valid(_card_col) or _kb_inset > 0.0 or press_in_flight():
		return
	var _l0 := _card_room()
	var _l1 := _box_pad()
	var _l2 := maxf(0.0, _l0.y - _l1.y)
	var _l3 := _card.get_combined_minimum_size().y
	var _l4 := _card_box.get_parent() as Control
	if Engine.get_process_frames() == _built_frame:
		return
	if _card_scroll == null and _l3 > _l2 + 0.5 and _pad_open and _portrait_scroll != null \
			and is_instance_valid(_portrait_scroll) and _l3 - _portrait_band.custom_minimum_size.y <= _l2 + 0.5:
		_settle_frames = maxi(_settle_frames, 2)
		return
	if _card_scroll == null and _l3 > _l2 + 0.5 and _customise_gives(_l3 - _l2):
		return
	if _card_scroll == null and _l3 > _l2 + 0.5:
		_wrap_card_scroll(_l2)
	elif _card_scroll == null and _box_fixed >= 0.0 and _l3 + _l1.y > _box_fixed + 0.5:
		_box_fixed = _l3 + _l1.y
		FX.fixed(_card_box, _box_fixed)
		if _l4 != null:
			_l4.update_minimum_size()
			_l4.queue_sort()
	var _l5 := _card_box.get_combined_minimum_size().max(_card_box.size)
	var _l6 := 1.0
	if _l5.x > _l0.x + 0.5 or _l5.y > _l0.y + 0.5:
		_l6 = minf(1.0, minf(_l0.x / _l5.x, _l0.y / maxf(_l5.y, 1.0)))
	if absf(_l6 - _card_box.scale.x) > 0.0005:
		_card_box.scale = Vector2(_l6, _l6)
	if _l6 < 1.0 and _l4 != null:
		var _l7 := _card_box.position
		var _l8: Node = _l4
		while _l8 != null and _l8 != _frame and _l8 is Control:
			_l7 += (_l8 as Control).position
			_l8 = _l8.get_parent()
		var _l9 := Vector2(_insets.x + GUTTER, _insets.y + GUTTER) + (_l0 - _card_box.size * _l6) * 0.5
		_card_box.pivot_offset = (_l9 - _l7) / (1.0 - _l6)
	elif _l6 >= 1.0 and _card_box.pivot_offset != Vector2.ZERO:
		_card_box.pivot_offset = Vector2.ZERO
	_log_card(_l6)

func _box_pad() -> Vector2:
	var _l0 := _card_box as MarginContainer
	if _l0 == null:
		return Vector2(theme.shadow_offset, theme.layout_shadow())
	return Vector2(_l0.get_theme_constant("margin_left") + _l0.get_theme_constant("margin_right"),
		_l0.get_theme_constant("margin_top") + _l0.get_theme_constant("margin_bottom"))

func _wrap_card_scroll(_l0: float) -> void:
	var _l1 := _card.get_theme_stylebox("panel")
	var _l2 := _l1.get_margin(SIDE_TOP) + _l1.get_margin(SIDE_BOTTOM)
	var _l3 := _scroller()
	_l3.name = CARD_SCROLL_NAME
	_l3.set_meta(TygaZenNav.OWN_SCROLL_META, true)
	_l3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l3.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_l3.custom_minimum_size.y = maxf(0.0, _l0 - _l2)
	_card.remove_child(_card_col)
	_card_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_card_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_l3.add_child(_card_col)
	_card.add_child(_l3)
	_card_scroll = _l3
	_card_min_y = _l0
	_card.custom_minimum_size.y = _l0
	if _box_fixed >= 0.0:
		_box_fixed = _l0 + _box_pad().y
		FX.fixed(_card_box, _box_fixed)
	var _l4 := _card_box.get_parent() as Control
	if _l4 != null:
		_l4.update_minimum_size()
		_l4.queue_sort()
	_settle_frames = maxi(_settle_frames, 2)

func _kb_wrap(_l0: Control) -> Control:
	var _l1 := TygaZenWizardController.Step
	if _tall or _compact or not (ctl.step in [_l1.HANDLE, _l1.BOARD, _l1.CLAIM, _l1.LOGIN, _l1.CODE]) or not TygaZenSoftKeyboard.touch():
		return _l0
	var _l2 := _scroller()
	_l2.name = KB_SCROLL_NAME
	_l2.clip_contents = false
	_l0.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l2.add_child(_l0)
	_kb_scroll = _l2
	return _l2

func _size_kb_scroll() -> void:
	if _kb_scroll == null or not is_instance_valid(_kb_scroll) or _kb_scroll.get_child_count() == 0:
		return
	var _l0 := _kb_scroll.get_child(0) as Control
	var _l1 := _l0.get_combined_minimum_size().y
	var _l2 := _kb_scroll.custom_minimum_size.y
	var _l3 := _l1
	if _kb_inset > 0.0:
		var _l4 := _card.get_theme_stylebox("panel")
		var _l5 := _card_col.get_combined_minimum_size().y - _l2 + _l4.content_margin_top + _l4.content_margin_bottom
		_l3 = clampf(_room() - _l5, 0.0, _l1)
	if absf(_l3 - _l2) > 0.5:
		_kb_scroll.custom_minimum_size.y = _l3
		_settle_frames = maxi(_settle_frames, 2)

func _size_land_scroll() -> void:
	if _land_scroll == null or not is_instance_valid(_land_scroll) or _land_scroll.get_child_count() == 0:
		return
	var _l0 := _land_scroll.get_child(0) as Control
	var _l1 := _l0.get_combined_minimum_size().y
	var _l2 := _land_scroll.custom_minimum_size.y
	var _l3 := _card.get_theme_stylebox("panel")
	var _l4 := _card_col.get_combined_minimum_size().y - _l2 + _l3.content_margin_top + _l3.content_margin_bottom
	var _l5 := _card_h() if _kb_inset <= 0.0 else minf(_card_h(), _room())
	var _l6 := clampf(_l5 - _l4, 0.0, _l1)
	_land_scroll.clip_contents = _l1 > _l6 + 0.5
	if absf(_l6 - _l2) > 0.5:
		_land_scroll.custom_minimum_size.y = _l6
		_settle_frames = maxi(_settle_frames, 2)

func _pin_actions(up: bool) -> void:
	if press_in_flight():
		return
	if up and _pinned.is_empty():
		var _l0: ScrollContainer = _kb_scroll if _kb_scroll != null and is_instance_valid(_kb_scroll) else _land_scroll
		if _l0 == null or not is_instance_valid(_l0) or _pills == null or not is_instance_valid(_pills) \
				or not _l0.is_ancestor_of(_pills) or _pills.size.x < 1.0:
			return
		var _l1 := _pills.get_parent()
		var at := _pills.get_index()
		var _l2: Vector4 = _pills.get_meta("fx_m", Vector4.ZERO)
		var _l3 := _unit_rect(_pills)
		var _l4 := _unit_rect(_card_col)
		_l1.remove_child(_pills)
		FX.margins(_pills, S3, 0, maxf(0.0, _l3.position.x - _l4.position.x), maxf(0.0, _l4.end.x - _l3.end.x))
		_card_col.add_child(_pills)
		_pinned = [_pills, _l1, at, _l2]
		_settle_frames = maxi(_settle_frames, 2)
	elif not up and not _pinned.is_empty():
		var _l5: Control = _pinned[0]
		var _l1: Node = _pinned[1]
		var at: int = _pinned[2]
		var _l2: Vector4 = _pinned[3]
		_pinned.clear()
		if not is_instance_valid(_l5) or not is_instance_valid(_l1):
			return
		_l5.get_parent().remove_child(_l5)
		_l5.set_meta("fx_m", _l2)
		_l1.add_child(_l5)
		_l1.move_child(_l5, mini(at, _l1.get_child_count() - 1))
		_settle_frames = maxi(_settle_frames, 2)

func _make_way() -> void:
	if _kb_inset <= 0.0 or _card == null or not is_instance_valid(_card):
		return
	if _card.get_combined_minimum_size().y <= _room() + 0.5:
		return
	for _l0 in [PREVIEW_NAME, BODY_TILE_NAME]:
		for _l1 in _card.find_children(_l0, "", true, false):
			if _l1 is Control and (_l1 as Control).visible:
				(_l1 as Control).visible = false
				_made_way.append(_l1)
				_settle_frames = maxi(_settle_frames, 2)

func _keep_field_in_view() -> void:
	var _l0 := keyboard.active
	if _l0 == null or not is_instance_valid(_l0) or not _l0.is_inside_tree() or _kb_inset <= 0.0:
		return
	var _l1 := _l0.get_parent()
	while _l1 != null and _l1 != _frame:
		if _l1 is ScrollContainer:
			(_l1 as ScrollContainer).ensure_control_visible(_l0)
			return
		_l1 = _l1.get_parent()

func _pad_aside(_l0: Control, _l1: String) -> Dictionary:
	var _l2 := TygaZenWizardController.Step
	_pin_legal()
	_pills_side_by_side()
	if not _land or _closed or _cols == null or not is_instance_valid(_cols) or not _cols.is_ancestor_of(_l0) \
			or ctl.step == _l2.REVEAL or _kb_inset > 0.0 or _grid_step():
		return {}
	var _l3: Control = null
	var _l4: Control = null
	for c in _cols.get_children():
		if not (c is Control) or not (c as Control).visible:
			continue
		if (c as Control).is_ancestor_of(_l0):
			_l3 = c
		elif _l4 == null:
			_l4 = c
	if _l3 == null:
		return {}
	var _l5 := get_viewport().get_visible_rect().size
	var _l6 := TygaZenDevice.viewport_pt(_l5).y < 480.0
	var _l7 := TygaZenNav.MIN_HIT if TygaZenDevice.device_class(_l5) == TT.PHONE or _l6 else 52.0
	var _l8 := _l4 != null and _cols.row
	var _l9: float
	var _l10 := S3 if _compact else COL_GAP
	if _compact:
		_l9 = ceilf(TygaZenNav.pad_need_wide()) if _l1 != "numeric" else TygaZenNav.pad_measures(_l1, _left_w(), _l7, _l6).width
	elif _l8:
		_l9 = _l4.size.x
	else:
		_l9 = TygaZenNav.pad_measures(_l1, _single_w(), _l7, _l6).width
		_l9 = minf(_l9, 440.0) if _l1 != "numeric" else _l9
	var _l11 := S2 if _compact and _card_scroll == null else 0.0
	var _l12 := _inner_w() - _l9 - _l10 + _l11
	if not _compact:
		var _l13 := _card.get_theme_stylebox("panel")
		var _l14 := _card_room().y - _box_pad().y - _l13.get_margin(SIDE_TOP) - _l13.get_margin(SIDE_BOTTOM)
		var _l15 := (_l3 as Control).size.x
		var _l16 := _card_col.get_combined_minimum_size().y + 8.0 \
			+ float(TygaZenNav.pad_measures(_l1, _l15, _l7, _l6).height)
		if _l16 <= _l14 + 0.5:
			return {}
		if not _l8 and _l12 < TygaZenNav.pad_need(_l1):
			return {}
	if _l12 < 120.0:
		return {}
	var _l17 := FX.make(false, PAD_ASIDE_NAME)
	_l17.justify = FX.Justify.CENTER
	FX.fixed(_l17, _l9)
	TygaZenNav.mark_pad_column(_l17)
	var _l18 := {"row": _cols.row, "justify": _cols.justify}
	var _l19 := {"min_x": (_l3 as Control).custom_minimum_size.x}
	var _l20 := Vector4.ZERO
	if _l8:
		_l20 = _l4.get_meta("fx_m", Vector4.ZERO)
		_l4.visible = false
		if _l4.get_index() < _l3.get_index():
			FX.margins(_l17, 0, 0, _l10, -_l11)
			_cols.add_child(_l17)
			_cols.move_child(_l17, _l3.get_index() + 1)
		else:
			FX.margins(_l17, _l20.x, _l20.y, _l20.z, _l20.w)
			_cols.add_child(_l17)
			_cols.move_child(_l17, _l4.get_index())
	else:
		_cols.row = true
		_cols.justify = FX.Justify.CENTER
		(_l3 as Control).custom_minimum_size.x = _l12
		FX.margins(_l17, 0, 0, _l10, 0)
		_cols.add_child(_l17)
	var _l21: TygaZenCandyButton = _pill_pair[0]
	var _l22: TygaZenCandyButton = _pill_pair[1]
	var _l23 := _l12 if (_compact or not _l8) else _pill_host_w
	var _l24 := _pills != null and is_instance_valid(_pills) and _pill_row and _l21 != null and _l22 != null \
		and _l3.is_ancestor_of(_pills) and _l21.measured_need() + _l22.measured_need() + S2 > _l23
	if _l24:
		_layout_pills(_l21, _l22, false, _l23)
	elif _pills != null and is_instance_valid(_pills) and _pill_row and _l3.is_ancestor_of(_pills) and _l23 != _pill_host_w:
		_layout_pills(_l21, _l22, true, _l23)
	var _l25 := maxf(0.0, _ref_dx())
	if _compact:
		for c in _below_actions:
			if is_instance_valid(c) and c.has_meta(KB_ASIDE_META) and (c as Control).visible:
				(c as Control).visible = false
				_made_way.append(c)
		var _l26 := _l3.find_child("tz-title-line", true, false) as HFlowContainer
		if _l26 != null and _l26.get_child_count() == 2:
			var _l27 := _l26.get_child(0) as Control
			var _l28 := _l26.get_child(1) as Control
			if _l28.visible and _l27.get_combined_minimum_size().x + float(_l26.get_theme_constant("h_separation")) \
					+ _l28.get_combined_minimum_size().x > _l12 + 0.5:
				_l28.visible = false
				_made_way.append(_l28)
	var _l29: Array = []
	for _l30 in _l3.find_children("*", "Label", true, false):
		var _l31 := _l30 as Label
		if _l31.is_visible_in_tree() and _l31.autowrap_mode == TextServer.AUTOWRAP_OFF and _l31.get_combined_minimum_size().x > _l12 \
				and not _has_ancestor_of(_l31, "BaseButton"):
			_l29.append([_l31, _l31.custom_minimum_size.x])
			_l31.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			if _l31.get_parent() is HFlowContainer:
				_l31.custom_minimum_size.x = _l12
	var _l32: Array = []
	if _compact or not _l8:
		for _l33 in _l3.find_children("*", "TygaZenFlexBox", true, false):
			var _l34 := _l33 as TygaZenFlexBox
			if _l34.row and _l34.has_meta(STACK_META) and _l34.get_combined_minimum_size().x + STACK_ROOM > _l12 + _l25 + 0.5:
				_l32.append(_stack_row(_l34, null))
	_relay(_cols)
	_settle_frames = maxi(_settle_frames, 4)
	var _l35 := func() -> void:
		for _l36 in _l29:
			if is_instance_valid(_l36[0]):
				(_l36[0] as Label).autowrap_mode = TextServer.AUTOWRAP_OFF
				(_l36[0] as Label).custom_minimum_size.x = _l36[1]
		for _l37 in _l32:
			if is_instance_valid(_l37[0]):
				_stack_row(_l37[0], _l37)
		if is_instance_valid(_l17):
			if _l17.get_parent() != null:
				_l17.get_parent().remove_child(_l17)
			_l17.queue_free()
		if is_instance_valid(_l4):
			_l4.visible = true
		if is_instance_valid(_l3):
			(_l3 as Control).custom_minimum_size.x = _l19.min_x
		if is_instance_valid(_cols):
			_cols.row = _l18.row
			_cols.justify = _l18.justify
			_relay(_cols)
		if _pills != null and is_instance_valid(_pills) and is_instance_valid(_l21) and is_instance_valid(_l22) \
				and (_l24 or _l23 != _pill_host_w):
			_layout_pills(_l21, _l22, _pill_row, _pill_host_w)
			_relay(_pills)
		_settle_frames = maxi(_settle_frames, 4)
	return {"slot": _l17, "width": _l9, "undo": _l35, "wide": _compact}

func _fields_span(_l0: Node) -> float:
	var _l1 := INF
	var _l2 := -INF
	for _l3 in _l0.find_children("*", "LineEdit", true, false):
		var _l4 := _l3 as Control
		if not _l4.is_visible_in_tree():
			continue
		var _l5 := _unit_rect(_l4)
		var t := _l5.position.y
		var _l6 := _l4.get_parent()
		if _l6 is Container and _l4.get_index() > 0 and _l6.get_child(_l4.get_index() - 1) is Label:
			t = _unit_rect(_l6.get_child(_l4.get_index() - 1) as Control).position.y
		elif _l6 != null and _l6.get_parent() is Container and _l6.get_index() > 0 \
				and _l6.get_parent().get_child(_l6.get_index() - 1) is Label:
			t = _unit_rect(_l6.get_parent().get_child(_l6.get_index() - 1) as Control).position.y
		_l1 = minf(_l1, t)
		_l2 = maxf(_l2, _l5.end.y)
	return _l2 - _l1 if _l2 > _l1 else 0.0

func _gives(c: Control, _l0: int) -> Control:
	c.set_meta(GIVE_META, _l0)
	return c

func _give_way(_l0: Node, _l1 := -1.0) -> bool:
	var _l2: Control = null
	var _l3 := 1 << 20
	for _l4 in _l0.find_children("*", "Control", true, false):
		var c := _l4 as Control
		if c.has_meta(GIVE_META) and c.is_visible_in_tree() and int(c.get_meta(GIVE_META)) < _l3:
			_l2 = c
			_l3 = int(c.get_meta(GIVE_META))
	if (_l2 == null or _l3 >= GIVE_HELPER) and _card_col != null and is_instance_valid(_card_col) \
			and _card_col.get_child_count() > 0:
		var _l5 := _card_col.get_child(0) as Control
		if _l5 is Label and _l5.visible and not _l5.is_ancestor_of(_l0) and _l1 >= 0.0 \
				and (_l2 != null or _fields_span(_l0) > _l1 + 0.5):
			_l2 = _l5
	if _l2 == null:
		return false
	_l2.visible = false
	_made_way.append(_l2)
	_settle_frames = maxi(_settle_frames, 3)
	if nav != null:
		nav.reveal_pad_again()
	return true

func _title_gives() -> void:
	if not _compact or not _pad_open or nav == null or _cols == null or not is_instance_valid(_cols) \
			or _cols.find_child(PAD_ASIDE_NAME, false, false) == null:
		return
	var _l0 := nav.pad_keyboard_field()
	if _l0 == null or not is_instance_valid(_l0):
		return
	for _l1 in _folds:
		var _l2 := _l1.content as Control
		var _l3 := _l1.wrap as Control
		if not _l2.is_ancestor_of(_l0) or _l3.get_parent() == null:
			continue
		var _l4: Control = _l0.get_parent() as Control if _l0.has_meta(TygaZenNav.RING_PARENT_META) else _l0
		var _l5 := _l4.size.y + 2.0 * (TygaZenNav.RING_GAP + TygaZenNav.RING_WIDTH + 1.0)
		var _l6 := _l4.get_parent()
		if _l6 is Container and _l4.get_index() > 0:
			var _l7 := _l6.get_child(_l4.get_index() - 1) as Control
			if _l7 is Label and _l7.visible:
				_l5 += _l7.size.y + 4.0
		var _l8 := _unit_rect(_l4)
		var _l9 := _l8.position.y
		if _l6 is Container and _l4.get_index() > 0 and _l6.get_child(_l4.get_index() - 1) is Label:
			_l9 = _unit_rect(_l6.get_child(_l4.get_index() - 1) as Control).position.y
		elif _l6 != null and _l6.get_parent() is Container and _l6.get_index() > 0 \
				and _l6.get_parent().get_child(_l6.get_index() - 1) is Label:
			_l9 = _unit_rect(_l6.get_parent().get_child(_l6.get_index() - 1) as Control).position.y
		for _l10 in _l2.find_children("*", "Label", true, false):
			var _l11 := _l10 as Control
			if _l11.is_visible_in_tree() and int(_l11.get_meta(GIVE_META, 0)) == GIVE_HELPER:
				var _l12 := _unit_rect(_l11)
				if _l12.position.y >= _l8.end.y - 0.5:
					_l5 = maxf(_l5, _l12.end.y - _l9 + TygaZenNav.RING_GAP + TygaZenNav.RING_WIDTH + 1.0)
		if _l3.size.y + 0.5 >= _l5:
			return
		var _l13 := (_l3.get_parent() as Control).get_child(0) as Control
		if _l13 != null and _l13 != _l3 and _l13.visible and not _l13.is_ancestor_of(_l0):
			_l13.visible = false
			_made_way.append(_l13)
			_settle_frames = maxi(_settle_frames, 3)
		return

func _band_gives() -> void:
	if not _compact or not _pad_open or nav == null:
		return
	var _l0 := nav.pad_keyboard_field()
	if _l0 == null or not is_instance_valid(_l0):
		return
	for _l1 in _folds:
		var _l2 := _l1.content as Control
		var _l3 := _l1.view as ScrollContainer
		if not _l2.is_ancestor_of(_l0) or not is_instance_valid(_l3) or _l3.size.y < 1.0:
			return
		var _l4 := _unit_rect(_l0.get_parent() as Control if _l0.has_meta(TygaZenNav.RING_PARENT_META) else _l0)
		var _l5 := _l4.position.y
		var _l6 := _l4.end.y + TygaZenNav.RING_GAP + TygaZenNav.RING_WIDTH + 1.0
		for _l7 in _l2.find_children("*", "Control", true, false):
			var c := _l7 as Control
			if not c.is_visible_in_tree() or not TygaZenNav.scroll_atom(c):
				continue
			var _l8 := _unit_rect(c)
			_l5 = minf(_l5, _l8.position.y)
			if int(c.get_meta(GIVE_META, 0)) == GIVE_HELPER and _l8.position.y >= _l4.end.y - 0.5:
				_l6 = maxf(_l6, _l8.end.y)
		if _l6 - _l5 > _unit_rect(_l3).size.y + 0.5:
			_give_way(_l2)
		return

func _pills_side_by_side() -> void:
	if _land or _tier != TT.PHONE or _pill_row or _pills == null or not is_instance_valid(_pills) or _pill_pair.size() < 2:
		return
	var _l0: TygaZenCandyButton = _pill_pair[0]
	var _l1: TygaZenCandyButton = _pill_pair[1]
	if _l0 == null or _l1 == null or not is_instance_valid(_l0) or not is_instance_valid(_l1) or _pills.row:
		return
	if _l0.floor_need() + _l1.floor_need() + S2 > _pill_host_w:
		return
	_layout_pills(_l0, _l1, true, _pill_host_w)
	_relay(_pills)
	_settle_frames = maxi(_settle_frames, 4)
	var _l2 := _legal_undo
	_legal_undo = func() -> void:
		if _l2.is_valid():
			_l2.call()
		if is_instance_valid(_pills) and is_instance_valid(_l0) and is_instance_valid(_l1):
			_layout_pills(_l0, _l1, false, _pill_host_w)
			_relay(_pills)
		_settle_frames = maxi(_settle_frames, 4)

func _pin_legal() -> void:
	if _legal_undo.is_valid() or _pills == null or not is_instance_valid(_pills) or _pills.get_parent() == null:
		return
	var _l0: TygaZenCandyButton = _pill_pair[1] if _pill_pair.size() > 1 else null
	if _l0 == null or not is_instance_valid(_l0) or not _l0.visible:
		return
	var _l1: Label = null
	for _l2 in _card.find_children("*", "Label", true, false):
		if _l2.has_meta(LEGAL_META):
			_l1 = _l2
			break
	if _l1 == null or not _l1.visible:
		return
	var _l3 := _pills.get_parent() as Control
	if _l1.get_parent() == _l3:
		return
	var _l4 := _compact and _left != null and is_instance_valid(_left) and _left.is_ancestor_of(_l1)
	var _l5 := not _l4 and _l1.is_visible_in_tree() and _scroll_ancestor(_l1) == null \
		and _scroll_ancestor(_pills) == null
	if _l5:
		return
	var _l6 := _l1.get_parent()
	var _l7 := _l1.get_index()
	var _l8: Vector4 = _l1.get_meta("fx_m", Vector4.ZERO)
	var _l9 := _l1.horizontal_alignment
	_l6.remove_child(_l1)
	_l3.add_child(_l1)
	_l3.move_child(_l1, _pills.get_index())
	FX.margins(_l1, S2, 0, 0, 0)
	_relay(_l1)
	_relay(_l6 as Control)
	_settle_frames = maxi(_settle_frames, 4)
	_legal_undo = func() -> void:
		if not is_instance_valid(_l1):
			return
		if _l1.get_parent() != null:
			_l1.get_parent().remove_child(_l1)
		if is_instance_valid(_l6):
			_l6.add_child(_l1)
			_l6.move_child(_l1, mini(_l7, _l6.get_child_count() - 1))
			FX.margins(_l1, _l8.x, _l8.y, _l8.z, _l8.w)
			_l1.horizontal_alignment = _l9
			_relay(_l1)
		else:
			_l1.queue_free()
		_settle_frames = maxi(_settle_frames, 4)

func _stack_row(_l0: TygaZenFlexBox, _l1: Variant) -> Array:
	if _l1 == null:
		var _l2 := [_l0, _l0.align_items]
		for c in _l0.get_children():
			if c is Control:
				_l2.append([c, c.get_meta("fx_m", Vector4.ZERO), c.get_meta("fx_grow", null)])
				var _l3: Vector4 = c.get_meta("fx_m", Vector4.ZERO)
				FX.margins(c, _l3.x, _l3.y + (S2 if c.get_index() < _l0.get_child_count() - 1 else 0.0), 0, 0)
				if c.has_meta("fx_grow"):
					c.remove_meta("fx_grow")
		_l0.row = false
		_l0.align_items = FX.Align.STRETCH
		_relay(_l0)
		return _l2
	var w: Array = _l1
	_l0.row = true
	_l0.align_items = w[1]
	for i in range(2, w.size()):
		var c: Control = w[i][0]
		if not is_instance_valid(c):
			continue
		c.set_meta("fx_m", w[i][1])
		if w[i][2] != null:
			c.set_meta("fx_grow", w[i][2])
	_relay(_l0)
	return w

func _relay(c: Control) -> void:
	var _l0: Node = c
	while _l0 != null and _l0 != _frame and _l0 is Control:
		(_l0 as Control).update_minimum_size()
		if _l0 is Container:
			(_l0 as Container).queue_sort()
		_l0 = _l0.get_parent()

func _unit_rect(c: Control) -> Rect2:
	var _l0 := c.get_global_rect()
	var _l1 := _frame.get_global_transform().affine_inverse()
	return Rect2(_l1 * _l0.position, _l0.size / _scale)

func unit_rect(c: Control) -> Rect2:
	return _unit_rect(c)

func _build_spawn(_l0: Array) -> void:
	_left.add_child(_preview(_preview_h(0.80, 140.0)))
	var _l1 := _heading("Become a " + theme.brand, TR.HEADING)
	_l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FX.margin_top(_l1, S3)
	_left.add_child(_l1)
	if not theme.welcome_subtitle.is_empty():
		_left.add_child(_balanced(_hint(theme.welcome_subtitle)))
	_left.add_child(_balanced(_hint("Roll until it looks like you. Nothing is saved yet.")))
	var _l2 := _grid_box(3, ctl.deal.size())
	for i in range(ctl.deal.size()):
		_l2.content.add_child(_cell(_thumb(ctl.deal[i]), i == ctl.deal_index, ctl.pick_deal.bind(i), _l2.cell))
	_right.add_child(_l2.view)
	var _l3 := HFlowContainer.new()
	_l3.name = "tz-links"
	quiet_row(_l3)
	_l3.add_child(_link("Not now", back_pressed))
	_l3.add_child(_link("Already a player? Log in", ctl.start_login.bind(false)))
	FX.margin_top(_l3, S2)
	_below_actions.append(_l3)
	_l0[0] = _button("Reroll", ctl.reroll, false)
	_l0[1] = _button("That's me", ctl.this_is_me, true)

func _part_cols() -> int:
	var _l0 := 4
	if not _compact:
		return _l0
	var _l1 := _inner_h() - (_rs(TR.TITLE) * 1.15 + S3) - (_pill_h() + maxf(1.0, theme.layout_shadow()) + S2) - 2.0 * (_tab_h() + S1) - 2.0 * S2
	while _l0 < 6 and floorf((_right_w() - 2.0 * S2 - _l0 * S2) / _l0) + S2 > _l1:
		_l0 += 1
	return _l0

func _build_customise(_l0: Array) -> void:
	_left.add_child(_face_or_body(_preview_h(0.80, 72.0 if _tier == TT.PHONE and _panel_h() - _insets.y - _insets.w < 700.0 else 96.0)))
	if _land and not _compact:
		_left.add_child(_label(TygaZenWizardController.tab_label(ctl.tab), true))
		_left.add_child(_balanced(_hint("Skin, hair, eyes, mouth, clothes, beard, hat, glasses, extras.")))
	var _l1: Array = []
	for _l2 in TygaZenWizardController.TABS:
		var _l3 := _chip(TygaZenWizardController.tab_label(_l2), _l2 == ctl.tab, ctl.select_tab.bind(_l2), true)
		_l3.name = "Tab_" + _l2
		_l1.append(_l3)
	var _l4 := _tab_rows(_l1, _right_w())
	FX.margins(_l4, 0.0 if _land else S2, S2)
	_right.add_child(_l4)
	var _l5 := TygaZenWizardController.tab_options(ctl.tab)
	var _l6 := TygaZenWizardController.tab_colors(ctl.tab)
	var _l7 := _l6.size() > 0
	var _l8 := _part_cols()
	if _l5.size() > 0:
		var _l9 := TygaZenWizardController.nullable(ctl.tab)
		var _l10 := _grid_box(_l8, _l5.size() + (1 if _l9 else 0))
		var _l11 := ctl.current_part(ctl.tab)
		if _l9:
			var _l12 := ctl.config.clone()
			_l12.set_part_off(ctl.tab)
			var _l13 := _cell(_thumb(_l12), _l11.is_empty(), ctl.set_part.bind(ctl.tab, ""), _l10.cell)
			_l13.tooltip_text = TygaZenWizardController.off_label(ctl.tab)
			_l10.content.add_child(_l13)
		for v in _l5:
			_l10.content.add_child(_cell(_thumb(TygaZenPixelArtRenderer.thumb_config(ctl.config, ctl.tab, v)), v == _l11, ctl.set_part.bind(ctl.tab, v), _l10.cell))
		_right.add_child(_l10.view)
	elif _l6.size() > 0:
		var _l10 := _grid_box(_l8, _l6.size())
		var _l14 := ctl.current_color(ctl.tab)
		for c in _l6:
			var _l15 := ctl.config.clone()
			_l15.colors[ctl.tab] = c.trim_prefix("#")
			_l10.content.add_child(_cell(_thumb(_l15), c.trim_prefix("#").to_lower() == _l14.to_lower(), ctl.set_color.bind(ctl.tab, c), _l10.cell))
		_right.add_child(_l10.view)
		_l7 = false
	var _l16 := _left if _compact else _right
	if _l7:
		var _l17 := _label("Colour", true)
		_l17.set_meta(PLAYER_META, true)
		_l16.add_child(_l17)
		var _l14 := ctl.current_color(ctl.tab)
		var _l18: Array = []
		for c in _l6:
			_l18.append(_swatch(c, c.to_lower() == _l14.to_lower(), ctl.set_color.bind(ctl.tab, c)))
		var _l19 := _swatch_rows(_l18, _left_w() if _l16 == _left else _right_w(), "tz-swatches")
		_l19.set_meta(PLAYER_META, true)
		_l16.add_child(_l19)
	_left.add_child(_kind_chips())
	if ctl.edit_only:
		_l0[0] = _button("Cancel", _finish.bind(null), false)
		_l0[1] = _button("Next", ctl.customise_next, true) if _edit_through_body() else _button("Save", _save_edit, true)
		_add_save_line()
	else:
		_l0[0] = _button("Back", ctl.back, false)
		_l0[1] = _button("Next", ctl.customise_next, true)

func _edit_through_body() -> bool:
	return ctl.is_3d() and ctl.body_kind == TygaZenAvatarLook.VOXEL

func _build_handle(_l0: Array) -> void:
	_left.add_child(_preview(_preview_h(0.56, 96.0)))
	_left.add_child(_label("Your handle"))
	var _l1 := _field(ctl.handle, 14)
	_l1.name = "HandleField"
	TygaZenNav.mark_first(_l1)
	keyboard.field(_l1, _handle_done)
	_handle_field = _l1
	_handle_hint = _hint("Don't use your real name.")
	_handle_hint.name = "HandleHint"
	_handle_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_l1.text_changed.connect(func(v: String) -> void:
		ctl.handle = v
		ctl.error = ""
		_update_board_row()
		_handle_state())
	_left.add_child(_l1)
	_left.add_child(_handle_hint)
	_left.add_child(_label("Where do you play from?"))
	_left.add_child(_country_search() if _country_open else _country_field())
	if _country_open:
		_right.add_child(_label("Pick your flag"))
		_right.add_child(_country_grid())
		_filter_countries()
	else:
		_board_around = _ask_board()
		_right.add_child(_gives(_label("You're on the board. Keep it?"), GIVE_BOARD))
		var _l2 := _panel()
		_board_host = FX.make(false, BOARD_NAME)
		_l2.add_child(_board_host)
		_update_board_row()
		var _l3 := _hint("Your row on the World League, in this game and " + theme.every_game + ". A taken or rude handle turns the field red before you can go on.")
		_l3.name = BOARD_WHY_NAME
		_l3.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		FX.margin_top(_l3, S3)
		_l2.add_child(_l3)
		_right.add_child(_gives(_boxed(_l2), GIVE_BOARD))
	_l0[0] = _button("Back", on_screen_back, false)
	_l0[1] = _button("That's me", handle_next, true)
	_l0[1].name = "ThatsMe"
	_handle_primary = _l0[1]
	if not ctl.error.is_empty():
		_refused_for = ctl.handle.strip_edges()
	_handle_state()

func _handle_state() -> void:
	if _handle_field == null or not is_instance_valid(_handle_field):
		return
	var _l0 := ctl.handle.strip_edges()
	var _l1 := ctl.handle_problem()
	var _l2 := _l1.is_empty()
	var _l3 := ctl.error if not ctl.error.is_empty() and _l0 == _refused_for else ""
	var _l4 := _l3 if not _l3.is_empty() else (_l1 if not _l0.is_empty() and not _l2 else "")
	var _l5 := not _l4.is_empty()
	var _l6: StyleBoxFlat = (_handle_field.get_theme_stylebox("normal") as StyleBoxFlat).duplicate()
	_l6.set_border_width_all(3 if _l5 else 2)
	_l6.border_color = theme.field_error if _l5 else theme.field_stroke
	for _l7 in ["normal", "focus", "read_only"]:
		_handle_field.add_theme_stylebox_override(_l7, _l6)
	_handle_hint.text = w(_l4) if _l5 else w("Don't use your real name.")
	_handle_hint.label_settings.font_color = theme.field_error if _l5 else theme.muted
	_handle_hint.label_settings.font = _font(theme.body, theme.role_bold(TR.BODY, _l5), 0.0)
	_line_height(_handle_hint, TR.BODY)
	var _l8 := _l2 and _l3.is_empty()
	if _handle_primary != null and is_instance_valid(_handle_primary):
		_handle_primary.set_disabled_look(not _l8)
	if _board_host != null and is_instance_valid(_board_host):
		_board_host.modulate.a = 1.0 if _l8 else 0.45

func _refuse_handle(_l0: String) -> void:
	ctl.error = _l0
	_refused_for = ctl.handle.strip_edges()
	_handle_state()
	play_sound(theme.refuse if theme.refuse != null else theme.click)
	if _handle_field == null or not is_instance_valid(_handle_field):
		return
	var _l1 := _handle_field
	if not reduced_motion:
		if _shake != null:
			_shake.kill()
		_shake = _l1.create_tween()
		_shake.tween_method(func(t: float) -> void:
			if is_instance_valid(_l1):
				var _l2 := 1.0 - t
				_l1.set_meta("tz_shake", sin(t * 6.0 * PI) * 8.0 * maxf(0.0, _l2 * _l2))
				_l1.queue_redraw(), 0.0, 1.0, SHAKE_S)
		_shake.tween_callback(func() -> void:
			if is_instance_valid(_l1):
				_l1.set_meta("tz_shake", 0.0))
	if not _from_keyboard and not TygaZenSoftKeyboard.touch():
		_l1.grab_focus()

func _handle_done() -> void:
	_from_keyboard = true
	handle_next()
	_from_keyboard = false

func _claim_done() -> void:
	if ctl.step == TygaZenWizardController.Step.CLAIM and ctl.claim_valid():
		send_magic_link()

func shake_offset() -> float:
	if _handle_field == null or not is_instance_valid(_handle_field):
		return 0.0
	return float(_handle_field.get_meta("tz_shake", 0.0))

func handle_next() -> void:
	var _l0 := ctl.handle_problem()
	if not _l0.is_empty():
		if ctl.step == TygaZenWizardController.Step.HANDLE and _handle_field != null:
			_refuse_handle(_l0)
		else:
			ctl.thats_me()
		return
	if client == null:
		ctl.thats_me()
		return
	if _pending > 0:
		return
	_pending += 1
	var _l1 := ctl.handle.strip_edges()
	var _l2 := ctl.step
	var _l3: Dictionary = await client.check_handle(_l1)
	_pending -= 1
	if _closed:
		return
	if ctl.step != _l2 or ctl.handle.strip_edges() != _l1:
		return
	if _l3["ok"] and _l3["data"] is Dictionary and not bool(_l3["data"].get("available", true)):
		var _l4 := str(_l3["data"].get("message", ""))
		_l4 = "That handle is taken. Try another." if _l4.is_empty() else _l4
		if ctl.step == TygaZenWizardController.Step.HANDLE and _handle_field != null:
			_refuse_handle(_l4)
		else:
			ctl.fail(_l4)
		return
	ctl.thats_me()

func show_country_picker(open: bool) -> void:
	_country_open = open
	_rebuild()

func scroll_selections(_l0: int) -> float:
	if _grid == null:
		return -1.0
	var _l1 := _grid.get_v_scroll_bar()
	for i in _l0:
		_grid.scroll_vertical = int(_grid.scroll_vertical + _l1.page / 8.0)
	return float(_grid.scroll_vertical)

func selections_scrollable_height() -> float:
	if _grid == null:
		return -1.0
	var _l0 := _grid.get_v_scroll_bar()
	return maxf(_l0.max_value - _l0.page, 0.0)

func _flag_chip(_l0: String, _l1: float, _l2: bool = false) -> Control:
	var _l3 := Panel.new()
	_l3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l3.custom_minimum_size = Vector2(roundf(_l1 * 10.0 / 7.0), _l1)
	var _l4 := _flat(theme.cell_bg, S1)
	_l4.set_border_width_all(1)
	_l4.border_color = theme.cell_stroke
	_l3.add_theme_stylebox_override("panel", _l4)
	_l3.clip_contents = true
	var _l5 := TygaZenCountries.flag(_l0)
	if _l5 != null:
		var _l6 := TextureRect.new()
		_l6.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l6.texture = _l5
		_l6.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_l6.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_l6.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_l3.add_child(_l6)
	elif _l2:
		var _l7 := _text("?", TR.TITLE, theme.muted, true, false)
		_l7.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_l7.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_l7.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_l3.add_child(_l7)
	return _l3

func _country_field() -> Control:
	var _l0 := Button.new()
	_l0.name = COUNTRY_FIELD_NAME
	_l0.focus_mode = Control.FOCUS_NONE
	_l0.custom_minimum_size = Vector2(0, _field_h())
	var _l1 := _flat(theme.field, _field_radius())
	_l1.set_border_width_all(2)
	_l1.border_color = theme.panel_stroke if _country_open else theme.field_stroke
	for _l2 in ["normal", "hover", "pressed", "focus"]:
		_l0.add_theme_stylebox_override(_l2, _l1)
	_l0.pressed.connect(func() -> void:
		_country_open = not _country_open
		_rebuild())
	var _l3 := FX.make(true)
	_l3.align_items = FX.Align.CENTER
	_l3.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l3.offset_left = S3
	_l3.offset_right = -S3
	_l3.add_child(_flag_chip(ctl.country, roundf(_rs(TR.BODY) * 1.15)))
	var _l4 := ctl.country.is_empty() and not ctl.country_picked
	var _l5 := _text("Pick your flag" if _l4 else ("Prefer not to say" if ctl.country.is_empty() else
		TygaZenCountries.name_of(ctl.country)), TR.BODY, theme.muted if _l4 else theme.field_ink, not _l4)
	TygaZenSdkView.wrap_when_cut(_l5)
	_l5.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_l5.minimum_size_changed.connect(func() -> void:
		if is_instance_valid(_l0) and _l5.has_meta(TygaZenSdkView.WRAPPED_META):
			_l0.custom_minimum_size.y = maxf(_field_h(), _l5.get_minimum_size().y + 2.0 * S2))
	FX.margins(_l5, 0, 0, S2, 0)
	FX.grow(_l5, 1.0)
	_l3.add_child(_l5)
	var _l6 := TygaZenVectorIcons.chevron(TygaZenVectorIcons.Kind.CHEVRON_UP if _country_open else TygaZenVectorIcons.Kind.CHEVRON_DOWN,
		roundf(_rs(TR.BODY) * 1.1), theme.muted, COUNTRY_CHEVRON_NAME)
	FX.margins(_l6, 0, 0, S1, 0)
	_l3.add_child(_l6)
	_l0.add_child(_l3)
	return _l0

func flag_columns() -> int:
	var _l0 := float(_rs(TR.CAPTION))
	var _l1 := _l0 * 6.1 + 2.0 * S2 + S2
	return clampi(floori((_right_w() - 2.0 * S2) / _l1), 2, 3 if _tier == TT.DESKTOP else 4)

const COUNTRY_SEARCH_NAME := "tz-country-search"
const COUNTRY_FIELD_NAME := "tz-country-field"
const COUNTRY_CHEVRON_NAME := "tz-country-chevron"
var _country_query := ""
var _country_cells: Array = []
var countries_shown := 0

func _country_search() -> LineEdit:
	var _l0 := _field(_country_query, 40)
	_l0.name = COUNTRY_SEARCH_NAME
	_l0.placeholder_text = w("Search country or code")
	_l0.text_changed.connect(func(v: String) -> void:
		_country_query = v
		_filter_countries())
	return keyboard.field(_l0)

static func country_matches(_l0: String, _l1: String, _l2: String) -> bool:
	var _l3 := _l2.strip_edges().to_lower()
	if _l3.is_empty() or _l0.is_empty():
		return true
	if _l0.to_lower().begins_with(_l3):
		return true
	return _l1.to_lower().contains(_l3)

func _filter_countries() -> void:
	var _l0 := 0
	for _l1 in _country_cells:
		if not is_instance_valid(_l1[0]):
			continue
		var _l2 := country_matches(_l1[1], _l1[2], _country_query)
		(_l1[0] as Control).visible = _l2
		if _l2:
			_l0 += 1
	if _grid != null and is_instance_valid(_grid):
		_grid.scroll_vertical = 0
	countries_shown = _l0

func set_country_query(_l0: String) -> void:
	_country_query = _l0
	var _l1 := find_child(COUNTRY_SEARCH_NAME, true, false) as LineEdit
	if _l1 != null:
		_l1.text = _l0
	_filter_countries()

func _country_grid() -> Control:
	_country_cells.clear()
	var _l0 := flag_columns()
	var _l1 := _grid_box(_l0, TygaZenCountries.LIST.size())
	var _l2 := float(_rs(TR.CAPTION))
	var _l3: float = _l1.cell
	var _l4 := _l3 - 2.0 * S2
	var _l5 := floorf(_l4 * 0.7)
	var _l6 := S2 + _l5 + S1 + ceilf(2.0 * _l2 * TygaZenTheme.line_height(TR.CAPTION)) + S2
	for c in TygaZenCountries.LIST:
		var _l7: String = c[0]
		var _l8 := _l7 == ctl.country and (not _l7.is_empty() or ctl.country_picked)
		var _l9 := Button.new()
		_l9.focus_mode = Control.FOCUS_NONE
		_l9.custom_minimum_size = Vector2(_l3, _l6)
		var _l10 := _flat(theme.cell_bg, _cell_radius())
		_l10.set_border_width_all(3 if _l8 else 1)
		_l10.border_color = theme.ink if _l8 else theme.cell_stroke
		for _l11 in ["normal", "hover", "pressed", "focus"]:
			_l9.add_theme_stylebox_override(_l11, _l10)
		_l9.pressed.connect(func() -> void:
			ctl.country = _l7
			ctl.country_picked = true
			_country_open = false
			_country_query = ""
			_rebuild())
		_country_cells.append([_l9, _l7, c[1]])
		var _l12 := _flag_chip(_l7, _l5, true)
		_l12.position = Vector2(S2, S2)
		_l12.size = Vector2(_l4, _l5)
		_l12.custom_minimum_size = Vector2(_l4, _l5)
		_l9.add_child(_l12)
		var _l13 := _text("Prefer not to say" if _l7.is_empty() else c[1], TR.CAPTION, theme.ink if _l8 else theme.muted, _l8)
		_l13.name = "Name"
		_l13.set_meta(CAPTION_META, true)
		_l13.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_l13.autowrap_mode = TextServer.AUTOWRAP_WORD
		_l13.position = Vector2(S2, S2 + _l5 + S1)
		_l13.size = Vector2(_l4, _l6 - (S2 + _l5 + S1) - S2)
		_l9.add_child(_l13)
		var _l14 := _l9
		var _l15 := _l12
		var _l16 := _l13
		_l9.set_meta(CELL_MIN_META, _l2 * 6.1 + 2.0 * S2)
		_l9.set_meta(CELL_H_META, func(cell_w: float) -> float:
			return S2 + floorf((cell_w - 2.0 * S2) * 0.7) + S1 + ceilf(2.0 * _l2 * TygaZenTheme.line_height(TR.CAPTION)) + S2)
		_l9.set_meta(CELL_FIT_META, func(cell_w: float) -> float:
			var _l17 := cell_w - 2.0 * S2
			var _l18 := floorf(_l17 * 0.7)
			var _l19 := S2 + _l18 + S1 + ceilf(2.0 * _l2 * TygaZenTheme.line_height(TR.CAPTION)) + S2
			_l14.custom_minimum_size = Vector2(cell_w, _l19)
			_l15.size = Vector2(_l17, _l18)
			_l15.custom_minimum_size = Vector2(_l17, _l18)
			_l16.position = Vector2(S2, S2 + _l18 + S1)
			_l16.size = Vector2(_l17, _l19 - (S2 + _l18 + S1) - S2)
			return _l19)
		_l9.set_meta(SELECTED_META, _l8)
		_l1.content.add_child(_l9)
	return _l1.view

func _ask_board() -> Dictionary:
	if not theme.board_neighbours.is_valid():
		return {}
	var _l0: Variant = theme.board_neighbours.call()
	return _l0 if _l0 is Dictionary else {}

static func nearest(_l0: Variant, _l1: bool, _l2: int = 2) -> Array:
	var _l3: Array = []
	if _l0 is Array:
		for r: Variant in _l0:
			if r is Dictionary and not str(r.get("handle", "")).is_empty():
				_l3.append(r)
	var _l4 := clampi(_l2, 0, 2)
	if _l1:
		return _l3.slice(maxi(0, _l3.size() - _l4))
	return _l3.slice(0, mini(_l4, _l3.size()))

func _update_board_row() -> void:
	if _board_host == null or not is_instance_valid(_board_host):
		return
	for c in _board_host.get_children():
		_board_host.remove_child(c)
		c.queue_free()
	var _l0 := nearest(_board_around.get("above"), true, _board_most)
	var _l1 := nearest(_board_around.get("below"), false, _board_most)
	var _l2 := _l0.size() + _l1.size() > 0
	for n: Dictionary in _l0:
		_board_host.add_child(_neighbour_row(n))
	var _l3: Control = null
	if theme.board_row.is_valid():
		_l3 = theme.board_row.call(_face_texture(), ctl.handle, ctl.country)
	var _l4: Control = _l3 if _l3 != null else _default_board_row(int(_board_around.get("yourRank", 0)), _l2, true)
	_l4.name = YOUR_ROW_NAME
	_board_host.add_child(_l4)
	for n: Dictionary in _l1:
		_board_host.add_child(_neighbour_row(n))
	for i in range(1, _board_host.get_child_count()):
		FX.margin_top(_board_host.get_child(i), S1)
	if _l2:
		_align_rank_column()
	_settle_frames = maxi(_settle_frames, 2)

func _rank_w() -> float:
	return ceilf(_rs(TR.CAPTION) * 2.6 / 4.0) * 4.0

func _align_rank_column() -> void:
	var _l0 := _board_host.find_children(RANK_NAME + "*", "Label", true, false)
	var _l1 := _rank_w()
	for l: Label in _l0:
		var _l2 := l.label_settings
		_l1 = maxf(_l1, ceilf(_l2.font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, _l2.font_size).x / 4.0) * 4.0 + 4.0)
	for l: Label in _l0:
		FX.fixed(l, _l1)
		l.custom_minimum_size.x = _l1

func _trim_to_fold() -> void:
	if _board_host == null or not is_instance_valid(_board_host) or not _board_host.is_inside_tree():
		return
	var _l0 := _scroll_ancestor(_board_host)
	var _l1 := _board_host.get_node_or_null(YOUR_ROW_NAME) as Control
	if _l0 == null or _l1 == null or _l0.scroll_vertical > 0 or _l0.size.y < 1.0:
		return
	if _l1.size.y < 1.0:
		_settle_frames = maxi(_settle_frames, 1)
		return
	var _l2 := _unit_rect(_l0)
	var _l3 := _unit_rect(_l1)
	if _l3.end.y <= _l2.end.y + 0.5:
		for _l4 in _board_host.get_children():
			if _l4 != _l1 and _l4 is Control and (_l4 as Control).visible:
				var _l5 := _unit_rect(_l4)
				if _l5.position.y > _l3.position.y and _l5.end.y > _l2.end.y + 0.5:
					(_l4 as Control).visible = false
		var _l6 := _board_host.get_parent().get_node_or_null(BOARD_WHY_NAME) as Control
		if _l6 != null and _l6.visible:
			var _l7 := _unit_rect(_l6)
			if _l7.position.y < _l2.end.y - 0.5 and _l7.end.y > _l2.end.y + 0.5:
				_l6.visible = false
		return
	if _board_most == 0:
		return
	_board_most -= 1
	_update_board_row()

func _scroll_ancestor(_l0: Node) -> ScrollContainer:
	var _l1 := _l0.get_parent()
	while _l1 != null and _l1 != _frame:
		if _l1 is ScrollContainer and _l1.name != GRID_NAME and _l1.name != KB_SCROLL_NAME:
			return _l1
		_l1 = _l1.get_parent()
	return null

func _neighbour_row(_l0: Dictionary) -> Control:
	var _l1 := PanelContainer.new()
	_l1.name = NEIGHBOUR_ROW_NAME
	var _l2 := _flat(theme.panel, S2)
	_l2.set_border_width_all(2)
	_l2.border_color = theme.cell_stroke
	_l2.content_margin_left = S3
	_l2.content_margin_right = S3
	_l2.content_margin_top = S2
	_l2.content_margin_bottom = S2
	_l1.add_theme_stylebox_override("panel", _l2)
	var _l3 := FX.make(true)
	_l3.align_items = FX.Align.CENTER
	var _l4 := float(_rs(TR.BODY))
	var _l5 := roundf(_l4 * 1.8)
	var _l6 := int(_l0.get("rank", 0))
	var _l7 := _text("#" + str(_l6) if _l6 > 0 else "#", TR.CAPTION, theme.muted, true, false)
	_l7.name = RANK_NAME
	_l7.autowrap_mode = TextServer.AUTOWRAP_OFF
	FX.fixed(_l7, _rank_w())
	_l3.add_child(_l7)
	var _l8 := str(_l0.get("handle", "")).lstrip("@")
	var _l9: Variant = _l0.get("face")
	var _l10: Control
	if _l9 is Texture2D:
		var _l11 := TextureRect.new()
		_l11.texture = _l9
		_l11.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_l11.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_l11.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_l10 = _l11
	else:
		var _l12 := PanelContainer.new()
		var _l13 := _flat(theme.cell_bg, S1)
		_l13.set_border_width_all(1)
		_l13.border_color = theme.cell_stroke
		_l12.add_theme_stylebox_override("panel", _l13)
		var _l14 := _text(_l8.substr(0, 1).to_upper(), TR.CAPTION, theme.muted, true, false)
		_l14.name = "Initial"
		_l14.autowrap_mode = TextServer.AUTOWRAP_OFF
		_l14.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_l14.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_l12.add_child(_l14)
		_l10 = _l12
	_l10.custom_minimum_size = Vector2(_l5, _l5)
	FX.margins(_l10, 0, 0, 0, S2)
	FX.align(_l10, FX.Align.CENTER)
	_l3.add_child(_l10)
	var _l15 := _text("@" + _l8, TR.BODY, theme.ink, false, false)
	var _l16: Variant = _l0.get("score")
	var _l17: Label = null
	if _l16 != null and not str(_l16).is_empty():
		_l17 = _text(str(_l16), TR.CAPTION, theme.muted, false, false)
	_board_tail(_l1, _l3, _l15, str(_l0.get("country", "")), _l17, _l4, _board_stacked, _restack)
	_l1.add_child(_l3)
	return _l1

func _default_board_row(_l0: int = 0, _l1: bool = false, _l2: bool = false) -> Control:
	var _l3 := PanelContainer.new()
	var _l4 := _flat(theme.you_row_fill(), S2)
	_l4.set_border_width_all(2)
	_l4.border_color = theme.panel_stroke
	_l4.content_margin_left = S3
	_l4.content_margin_right = S3
	_l4.content_margin_top = S2
	_l4.content_margin_bottom = S2
	_l3.add_theme_stylebox_override("panel", _l4)
	_fill_own_row(_l3, _l0, _l1, _board_stacked, _l2)
	return _l3

func _fill_own_row(_l0: PanelContainer, _l1: int, _l2: bool, _l3: bool, _l4: bool) -> void:
	var _l5 := FX.make(true)
	_l5.align_items = FX.Align.CENTER
	var _l6 := float(_rs(TR.BODY))
	var _l7 := theme.you_row_text()
	var _l8 := _text("#" + str(_l1) if _l1 > 0 else "#", TR.CAPTION, _l7, true, false)
	_l8.autowrap_mode = TextServer.AUTOWRAP_OFF
	if _l2:
		_l8.name = RANK_NAME
		FX.fixed(_l8, _rank_w())
	_l5.add_child(_l8)
	var _l9 := TextureRect.new()
	_l9.texture = _face_texture()
	_l9.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_l9.custom_minimum_size = Vector2(roundf(_l6 * 1.8), roundf(_l6 * 1.8))
	_l9.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_l9.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	FX.margins(_l9, 0, 0, 0.0 if _l2 else S2, S2)
	FX.align(_l9, FX.Align.CENTER)
	_l5.add_child(_l9)
	var _l10 := _text("@" + _shown_handle(), TR.BODY, _l7, true, false)
	var _l11 := _text("you", TR.CAPTION, _l7, true)
	var _l12 := _restack
	if not _l4:
		_l12 = func() -> void:
			if not is_instance_valid(_l0):
				return
			_board_stacked = true
			for c in _l0.get_children():
				_l0.remove_child(c)
				c.queue_free()
			_fill_own_row(_l0, _l1, _l2, true, false)
	_board_tail(_l0, _l5, _l10, ctl.country, _l11, _l6, _l3, _l12)
	_l0.add_child(_l5)

func _restack() -> void:
	if _board_stacked or _board_host == null or not is_instance_valid(_board_host):
		return
	_board_stacked = true
	_update_board_row()

func _board_tail(_l0: PanelContainer, _l1: TygaZenFlexBox, _l2: Label, _l3: String, _l4: Label, _l5: float,
		stacked: bool, restack: Callable) -> void:
	_l2.name = BOARD_HANDLE_NAME
	_l2.set_meta(BOARD_HANDLE_BASE_META, _l2.label_settings.font_size)
	_one_line(_l2)
	_l2.resized.connect(_fit_board_handle.bind(_l2, stacked, restack), CONNECT_DEFERRED)
	if _l4 != null:
		_l4.autowrap_mode = TextServer.AUTOWRAP_OFF
	if not stacked:
		FX.grow(_l2, 1.0)
		_l1.add_child(_l2)
		if not _l3.is_empty():
			var _l6 := _flag_chip(_l3, roundf(_l5))
			FX.margins(_l6, 0, 0, S2, S2)
			FX.align(_l6, FX.Align.CENTER)
			_l1.add_child(_l6)
		if _l4 != null:
			if _l3.is_empty():
				FX.margins(_l4, 0, 0, S2, 0)
			_l1.add_child(_l4)
		return
	var _l7 := _l0.get_theme_stylebox("panel") as StyleBoxFlat
	if _l7 != null:
		_l7.content_margin_top = S1
		_l7.content_margin_bottom = S1
	var _l8 := FX.make(false, BOARD_HANDLE_COLUMN_NAME)
	FX.grow(_l8, 1.0)
	_l8.add_child(_l2)
	var _l9 := FX.make(true)
	_l9.align_items = FX.Align.CENTER
	if not _l3.is_empty():
		var _l6 := _flag_chip(_l3, roundf(_l5))
		FX.margins(_l6, 0, 0, 0, S2)
		FX.align(_l6, FX.Align.CENTER)
		_l9.add_child(_l6)
	if _l4 != null:
		_l9.add_child(_l4)
	if _l9.get_child_count() > 0:
		_l8.add_child(_l9)
	else:
		_l9.free()
	_l1.add_child(_l8)

func _fit_board_handle(_l0, _l1: bool, _l2: Callable) -> void:
	if not is_instance_valid(_l0) or not (_l0 as Label).is_inside_tree() or _closed:
		return
	var _l3 := _l0 as Label
	var _l4 := _l3.label_settings
	var _l5 := _l3.size.x
	var _l6 := float(_l4.font_size)
	var _l7 := float(_l3.get_meta(BOARD_HANDLE_BASE_META, 0))
	if _l5 <= 1.0 or _l6 <= 0.0 or _l7 <= 0.0:
		return
	var _l8 := _l4.font.get_string_size(_l3.text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(_l6)).x
	if not (_l8 > 0.0):
		return
	var _l9 := _l8 * _l7 / _l6
	if _l9 <= _l5 + 0.5:
		if absf(_l6 - _l7) > 0.01:
			_set_handle_size(_l3, int(_l7))
		return
	if not _l1 and _l2.is_valid():
		_l2.call()
		return
	var _l10 := maxf(ceilf(theme.min_text(_tier)), floorf(_l7 * _l5 / _l9))
	if absf(_l10 - _l6) > 0.01:
		_set_handle_size(_l3, int(_l10))
	elif _l8 > _l5 + 0.5 and _l10 <= ceilf(theme.min_text(_tier)) + 0.01 and not _l3.has_meta(TygaZenSdkView.WRAPPED_META):
		TygaZenSdkView.keep_whole(_l3)

func _set_handle_size(_l0: Label, _l1: int) -> void:
	var _l2 := _l0.label_settings
	_l2.font_size = _l1
	_line_height(_l0, int(_l0.get_meta(ROLE_META, TR.BODY)))
	if _l1 == int(_l0.get_meta(BOARD_HANDLE_BASE_META, _l1)):
		if _l0.has_meta(TygaZenCandyButton.SHRUNK_META):
			_l0.remove_meta(TygaZenCandyButton.SHRUNK_META)
	else:
		_l0.set_meta(TygaZenCandyButton.SHRUNK_META, true)

func _shown_handle() -> String:
	var _l0 := ctl.handle.strip_edges()
	return "you" if _l0.is_empty() else _l0

func _build_claim(_l0: Array) -> void:
	_left.add_child(_preview(_preview_h(CLAIM_PREVIEW_SHARE, 96.0)))
	if not _compact:
		_left.add_child(_gives(_handle_line(), GIVE_HANDLE))
	if not _land:
		_left.add_child(_gives(_balanced(_hint("Keep this player in " + theme.every_game + ".")), GIVE_PARAGRAPH))
	var _l1 := _field(ctl.email, 0)
	_l1.name = "EmailField"
	TygaZenNav.mark_first(_l1)
	_l1.text_changed.connect(func(v: String) -> void: ctl.email = v)
	keyboard.field(_l1, _claim_done)
	var _l2 := FX.make(true, "tz-dob")
	_l2.add_child(_small("DD", ctl.dob_day, func(v: String) -> void: ctl.dob_day = v, 1.0))
	_l2.add_child(_small("MM", ctl.dob_month, func(v: String) -> void: ctl.dob_month = v, 1.0))
	_l2.add_child(_small("YYYY", ctl.dob_year, func(v: String) -> void: ctl.dob_year = v, 2.0, true))
	if _compact:
		var _l3 := FX.make(true, "tz-email-dob")
		_l3.align_items = FX.Align.END
		_l3.set_meta(STACK_META, true)
		var _l4 := FX.make(false)
		FX.grow(_l4, 52.0)
		FX.margin_right(_l4, S2)
		var _l5 := FX.make(false)
		FX.grow(_l5, 48.0)
		var _l6 := _label("Email")
		FX.margin_top(_l6, 0)
		_l4.add_child(_l6)
		_l4.add_child(_l1)
		var _l7 := _label("Date of birth")
		FX.margin_top(_l7, 0)
		_l5.add_child(_l7)
		_l5.add_child(_l2)
		for _l8 in _l2.get_children():
			for _l9 in ["normal", "focus", "read_only"]:
				var _l10 := (_l8 as LineEdit).get_theme_stylebox(_l9).duplicate() as StyleBoxFlat
				_l10.content_margin_left = S1
				_l10.content_margin_right = S1
				(_l8 as LineEdit).add_theme_stylebox_override(_l9, _l10)
			(_l8 as LineEdit).custom_minimum_size.x = maxf(MIN_HIT, _small_min_w(_l8 as LineEdit, str(_l8.get_meta("tz_placeholder"))))
		_l3.add_child(_l4)
		_l3.add_child(_l5)
		_right.add_child(_l3)
		_add_check(_right, _right_w())
	else:
		_right.add_child(_label("Email"))
		_right.add_child(_l1)
		_right.add_child(_label("Date of birth"))
		_right.add_child(_l2)
	var _l11 := _gives(_hint("You must be 18 or over. We won't show it."), GIVE_HELPER)
	_l11.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_right.add_child(_l11)
	var _l12 := _panel()
	_l12.name = "Perks"
	FX.margin_top(_boxed(_l12), S3)
	_gives(_boxed(_l12), GIVE_PERKS)
	var _l13 := _label("Your email makes you a " + theme.brand)
	FX.margin_top(_l13, 0)
	_l12.add_child(_l13)
	var _l14 := float(_rs(TR.BODY))
	for _l15 in ["This player in " + theme.every_game, "Your row on the World League", "Clans, chat and versus", "A home at " + theme.home_url]:
		var _l16 := FX.make(true)
		_l16.align_items = FX.Align.START
		FX.margin_top(_l16, S1)
		var _l17 := Panel.new()
		_l17.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l17.custom_minimum_size = Vector2(S2, S2)
		_l17.add_theme_stylebox_override("panel", _flat(theme.heading, 99))
		FX.margins(_l17, roundf(_l14 * TygaZenTheme.line_height(TR.BODY) * 0.5 - S1), 0, 0, S2)
		_l16.add_child(_l17)
		var _l18 := _text(_l15, TR.BODY, theme.ink)
		FX.grow(_l18, 1.0)
		_l16.add_child(_l18)
		_l12.add_child(_l16)
	(_left if _land and not _compact else _right).add_child(_boxed(_l12))
	if not _compact:
		_add_check(_right, _right_w())
	var _l19 := _hint("No password. Ever. We email you a link that keeps this player. By tapping Send, you agree to the Terms and Privacy Policy.")
	_l19.set_meta(LEGAL_META, true)
	_l19.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	FX.margin_top(_l19, S3)
	if _compact:
		FX.margin_top(_l19, S2)
		_l19.set_meta(PLAYER_META, true)
		_left.add_child(_l19)
	else:
		_right.add_child(_l19)
	_l0[0] = _button("Back", on_screen_back, false)
	_l0[1] = _button("Send magic link", send_magic_link, true)

func _build_login(_l0: Array) -> void:
	var _l1 := _heading("Already a " + theme.brand + "?", TR.HEADING)
	_title_look(_l1, float(theme.role_size(TR.HEADING, _tier)))
	_l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l1.set_meta(PLAYER_META, true)
	_left.add_child(_l1)
	var _l2 := _gives(_hint("Sign in with your username or your email. Your player, username and clan come back with you, in this game and every other."),
		GIVE_PARAGRAPH)
	FX.margin_top(_l2, S2)
	if not _compact:
		_l2.set_meta(PLAYER_META, true)
		_left.add_child(_l2)
	if _compact:
		var _l3 := FX.make(false, "tz-check-box")
		_l3.set_meta(PLAYER_META, true)
		_add_check(_l3, _left_w())
		if _l3.get_child_count() > 0:
			_left.add_child(_l3)
		var _l4 := _label(LOGIN_ID_LABEL)
		FX.margin_top(_l4, 0)
		_left.add_child(_l4)
	else:
		_left.add_child(_label(LOGIN_ID_LABEL))
	var _l5 := _field(ctl.email, 0)
	_l5.name = "EmailField"
	TygaZenNav.mark_first(_l5)
	_l5.text_changed.connect(func(v: String) -> void: ctl.email = v)
	keyboard.field(_l5, send_login_link)
	_left.add_child(_l5)
	var _l6 := _hint("No password. We email you a link that signs you in.")
	_l6.set_meta(LEGAL_META, true)
	_l6.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	if _compact:
		_l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_left.add_child(_l2)
		_left.add_child(_l6)
	else:
		_left.add_child(_l6)
		_add_check(_left, _single_w() if _land else _inner_w())
	_l0[0] = _button("Back", on_screen_back, false)
	_l0[1] = _button("Send sign-in link", send_login_link, true)
	if ctl.login_only:
		var _l7 := _link("New here? Join", ctl.start_join)
		if _compact:
			_l7.set_meta(PLAYER_META, true)
			_left.add_child(_l7)
		else:
			_below_actions.append(_l7)

func _build_inbox(_l0: Array) -> void:
	if ctl.code_offered():
		_build_inbox_code(_l0)
		return
	if ctl.logging_in:
		var _l1 := _heading("Signing in", TR.HEADING)
		_l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_l1.set_meta(PLAYER_META, true)
		_left.add_child(_l1)
	else:
		_left.add_child(_preview(_preview_h(INBOX_PREVIEW_SHARE, 96.0)))
		_left.add_child(_handle_line())
	var _l2 := _panel()
	FX.margin_top(_boxed(_l2), S4)
	var _l3 := _text("Your link is on its way to\n" + (ctl.email.strip_edges() if ctl.sent_to.is_empty() else ctl.sent_to), TR.BODY, theme.ink, true)
	_l3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l2.add_child(_l3)
	var _l4 := _hint(("Tap it and you are signed in, here and in every other " + theme.brand + " game." if ctl.logging_in
			else "Tap it and your player is verified: a " + theme.brand.to_lower() + ", in this game and every other.")
		+ " The game keeps checking in the background, so leave this open or come back later.")
	FX.margin_top(_l4, S2)
	_l2.add_child(_l4)
	_left.add_child(_boxed(_l2))
	if not ctl.notice.is_empty():
		var _l5 := _hint(ctl.notice)
		_l5.name = RESEND_STATUS_NAME
		FX.margin_top(_l5, S2)
		_left.add_child(_l5)
	if ctl.resend_pass.is_empty():
		_add_check(_left, _single_w() if _land else _inner_w())
	_l0[0] = _button("Use another email", ctl.different_email, false)
	var _l6 := ctl.can_resend()
	var _l7 := _button("Sending..." if _resending else ("Resend" if _l6 else "Resend in " + str(ctl.resend_wait_seconds()) + "s"),
		resend_link, true)
	if not _l6 or _resending:
		_l7.disable()
	_l0[1] = _l7
	if not _poll_running:
		_poll_claim()
	if not _ticking:
		_tick()

const CODE_FIELD_NAME := "tz-code"
const CODE_ROW_NAME := "tz-code-row"
const CODE_BOX_NAME := "tz-code-box"
const CODE_BOX_META := &"tz_code_box"
const CODE_LINE_NAME := "tz-code-line"
const SEND_AGAIN_NAME := "tz-send-again"
const OTHER_EMAIL_NAME := "tz-other-email"
const CODE_LINKS_NAME := "tz-code-links"
const SIGN_IN_LABEL := "Sign in"
const SIGNING_IN_LABEL := "Signing in..."
const KB_ASIDE_META := "tz_kb_aside"
const INBOX_CODE_PREVIEW_SHARE := 0.22

func code_field() -> LineEdit:
	return _code_field if _code_field != null and is_instance_valid(_code_field) else null

func _build_inbox_code(_l0: Array) -> void:
	if ctl.logging_in:
		var _l1 := _heading("Signing in", TR.HEADING)
		_l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_l1.set_meta(PLAYER_META, true)
		_l1.set_meta(KB_ASIDE_META, true)
		_left.add_child(_l1)
	else:
		var _l2 := _preview(_preview_h(INBOX_CODE_PREVIEW_SHARE, 72.0))
		_l2.set_meta(KB_ASIDE_META, true)
		_left.add_child(_l2)
		var _l3 := _handle_line()
		_l3.set_meta(KB_ASIDE_META, true)
		_left.add_child(_l3)
	var _l4 := _text("We sent a link and a code to " + (ctl.email.strip_edges() if ctl.sent_to.is_empty() else ctl.sent_to) + ".",
		TR.BODY, theme.ink, true)
	_l4.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FX.margin_top(_l4, S1 if _compact else S3)
	_left.add_child(_l4)
	_left.add_child(_gives(_balanced(_hint("Open the link on any device, or type the code here.")), GIVE_PARAGRAPH))
	_left.add_child(_label("Code", true))
	_left.add_child(_code_row())
	_code_line = _text("", TR.BODY, theme.muted)
	_code_line.name = CODE_LINE_NAME
	_code_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_code_line.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_code_line.custom_minimum_size.y = ceilf(2.0 * _rs(TR.BODY) * TygaZenTheme.line_height(TR.BODY))
	FX.margin_top(_code_line, S1)
	_left.add_child(_code_line)
	if not ctl.notice.is_empty():
		var _l5 := _hint(ctl.notice)
		_l5.name = RESEND_STATUS_NAME
		_left.add_child(_l5)
	if ctl.resend_pass.is_empty():
		_add_check(_left, _single_w() if _land else _inner_w())
	_l0[0] = _button("Back", on_screen_back, false)
	var _l6 := ctl.code_status == TygaZenWizardController.CodeState.EXPIRED
	if _l6:
		var _l7 := _button(_send_again_text(), resend_link, true)
		if not ctl.can_resend() or _resending:
			_l7.disable()
		_send_again = _l7
		_l0[1] = _l7
	else:
		_code_primary = _button(SIGNING_IN_LABEL if ctl.code_sending() else SIGN_IN_LABEL, submit_typed_code, true)
		_l0[1] = _code_primary
	var _l8 := HFlowContainer.new()
	_l8.name = CODE_LINKS_NAME
	quiet_row(_l8)
	_l8.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l8.set_meta(KB_ASIDE_META, true)
	if not _l6:
		var _l9 := _link(_send_again_text(), resend_link)
		_l9.name = SEND_AGAIN_NAME
		FX.margin_top(_l9, 0)
		_send_again = _l9
		_l8.add_child(_l9)
	var _l10 := _link("Use another email", ctl.different_email)
	_l10.name = OTHER_EMAIL_NAME
	FX.margin_top(_l10, 0)
	_l8.add_child(_l10)
	FX.margin_top(_l8, S2)
	_below_actions.append(_l8)
	_code_state()
	if not _poll_running:
		_poll_claim()
	if not _ticking and (not ctl.can_resend() or ctl.code_wait_seconds() > 0):
		_tick()

func _send_again_text() -> String:
	return "Sending..." if _resending else ("Send it again" if ctl.can_resend() else "Send it again in " + str(ctl.resend_wait_seconds()) + " s")

func _step_aside() -> void:
	if _card == null or not is_instance_valid(_card):
		return
	for _l0 in _card.find_children("*", "Control", true, false):
		var c := _l0 as Control
		if c.has_meta(KB_ASIDE_META) and c.visible:
			c.visible = false
			_made_way.append(c)
			_settle_frames = maxi(_settle_frames, 2)
	for c in _below_actions:
		if is_instance_valid(c) and c.has_meta(KB_ASIDE_META) and c.visible:
			c.visible = false
			_made_way.append(c)

func _code_row() -> Control:
	_code_boxes.clear()
	var _l0 := _right_w() if _compact else (_single_w() if _single else _inner_w())
	var _l1 := S2
	var _l2 := minf(48.0, floorf((_l0 - 5.0 * _l1) / 6.0))
	if _l2 < MIN_HIT:
		_l1 = S1
		_l2 = minf(48.0, floorf((_l0 - 5.0 * _l1) / 6.0))
	var _l3 := Control.new()
	_l3.name = CODE_ROW_NAME
	_l3.custom_minimum_size = Vector2(6.0 * _l2 + 5.0 * _l1, _l2)
	_l3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FX.align(_l3, FX.Align.CENTER)
	FX.margin_top(_l3, S1)
	for i in TygaZenWizardController.CODE_LENGTH:
		var _l4 := Panel.new()
		_l4.name = CODE_BOX_NAME
		_l4.set_meta(CODE_BOX_META, CODE_BOX_NAME)
		_l4.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l4.position = Vector2(i * (_l2 + _l1), 0)
		_l4.size = Vector2(_l2, _l2)
		var _l5 := _text("", TR.HEADING, theme.field_ink, true, false)
		_l5.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l5.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_l5.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_l5.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_l4.add_child(_l5)
		_l3.add_child(_l4)
		_code_boxes.append([_l4, _l5])
	var _l6 := LineEdit.new()
	_l6.name = CODE_FIELD_NAME
	_l6.text = ctl.typed_code
	_l6.max_length = 24
	_l6.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l6.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	_l6.selecting_enabled = false
	_l6.add_theme_constant_override("minimum_character_width", 0)
	var _l7 := Color(0, 0, 0, 0)
	for _l8 in ["normal", "focus", "read_only"]:
		_l6.add_theme_stylebox_override(_l8, StyleBoxEmpty.new())
	for _l9 in ["font_color", "font_uneditable_color", "font_placeholder_color", "font_selected_color", "caret_color",
			"selection_color", "font_outline_color", "clear_button_color"]:
		_l6.add_theme_color_override(_l9, _l7)
	_l6.text_changed.connect(_on_code_typed)
	TygaZenNav.mark_first(_l6)
	TygaZenNav.mark_ring_parent(_l6)
	_l6.set_meta(TygaZenNav.KIND_META, "numeric")
	_l6.set_meta(TygaZenNav.MAX_META, TygaZenWizardController.CODE_LENGTH)
	_l6.focus_entered.connect(func() -> void:
		_code_focused = true
		_code_state())
	_l6.focus_exited.connect(func() -> void:
		_code_focused = false
		_code_state())
	keyboard.field(_l6, _code_done)
	_l3.add_child(_l6)
	_code_field = _l6
	return _l3

func _on_code_typed(_l0: String) -> void:
	if _code_field == null or not is_instance_valid(_code_field):
		return
	var _l1 := false
	if ctl.code_sending() or not ctl.code_boxes_enabled():
		_l1 = false
	else:
		_l1 = ctl.type_code(TygaZenWizardController.code_edit(ctl.typed_code, _l0))
	if _code_field.text != ctl.typed_code:
		_code_field.text = ctl.typed_code
	_code_field.caret_column = _code_field.text.length()
	_code_state()
	if _l1 and ctl.can_submit_code():
		submit_typed_code.call_deferred()

func _code_done() -> void:
	if ctl.can_submit_code():
		submit_typed_code()

func _code_state() -> void:
	if _code_field == null or not is_instance_valid(_code_field) or not _code_field.is_inside_tree():
		return
	var _l0 := ctl.code_boxes_enabled()
	var _l1 := ctl.code_sending()
	var _l2 := ctl.code_line_is_error()
	if _code_field.editable != _l0:
		_code_field.editable = _l0
	_code_field.mouse_filter = Control.MOUSE_FILTER_STOP if _l0 else Control.MOUSE_FILTER_IGNORE
	_code_field.focus_mode = Control.FOCUS_ALL if _l0 else Control.FOCUS_NONE
	if _code_field.text != ctl.typed_code:
		_code_field.text = ctl.typed_code
		_code_field.caret_column = _code_field.text.length()
	var at := mini(ctl.typed_code.length(), TygaZenWizardController.CODE_LENGTH - 1)
	for i in _code_boxes.size():
		var _l3: Panel = _code_boxes[i][0]
		var _l4: Label = _code_boxes[i][1]
		_l4.text = ctl.typed_code[i] if i < ctl.typed_code.length() else ""
		var _l5 := _code_focused and _l0 and not _l1 and i == at
		var _l6 := _flat(theme.field, _field_radius())
		_l6.set_border_width_all(3 if _l2 or _l5 else 2)
		_l6.border_color = theme.field_error if _l2 else (theme.accent if _l5 else theme.field_stroke)
		_l3.add_theme_stylebox_override("panel", _l6)
		_l3.modulate.a = 1.0 if _l0 else TygaZenCandyButton.DISABLED_OPACITY
	if _code_line != null and is_instance_valid(_code_line):
		_code_line.text = w(ctl.code_line())
		if _l2:
			_code_line.remove_meta(GIVE_META)
			if _made_way.has(_code_line):
				_made_way.erase(_code_line)
				_code_line.visible = true
		else:
			_code_line.set_meta(GIVE_META, GIVE_HELPER)
		_code_line.label_settings.font_color = theme.field_error if _l2 else theme.muted
	if _code_primary != null and is_instance_valid(_code_primary):
		var _l7 := w(SIGNING_IN_LABEL if _l1 else SIGN_IN_LABEL).to_upper()
		if _code_primary._label.text != _l7:
			_code_primary._label.text = _l7
		var _l8 := ctl.can_submit_code() and not _l1
		_code_primary.disabled = not _l8
		if _code_primary.disabled_look == _l8:
			_code_primary.set_disabled_look(not _l8)
	if _send_again != null and is_instance_valid(_send_again):
		var _l9 := ctl.can_resend() and not _resending
		if _send_again is TygaZenCandyButton:
			var _l10 := _send_again as TygaZenCandyButton
			_l10._label.text = w(_send_again_text()).to_upper()
			_l10.disabled = not _l9
			_l10.set_disabled_look(not _l9)
		else:
			_set_link_text(_send_again as Button, _send_again_text())
			(_send_again as Button).disabled = not _l9
			_send_again.modulate.a = 1.0 if _l9 else TygaZenCandyButton.DISABLED_OPACITY

func _set_link_text(_l0: Button, _l1: String) -> void:
	for c in _l0.get_children():
		if c is Label:
			var _l2 := c as Label
			var t := w(_l1)
			if _l2.text == t:
				return
			_l2.text = t
			var _l3 := _l2.label_settings
			_l0.custom_minimum_size.x = maxf(MIN_HIT, ceilf(_l3.font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, _l3.font_size).x) + 2.0 * QUIET_PAD)
			_l2.queue_redraw()
			return

func submit_typed_code() -> void:
	if _closed or not ctl.can_submit_code() or not claimed_by.is_empty() or _code_req:
		return
	if client == null:
		ctl.fail("TygaZen.Init was not called")
		return
	ctl.code_sent()
	_code_cancel = false
	_code_state()
	_typed_code_flow(ctl.claim_poll, ctl.typed_code)

func _typed_code_flow(_l0: String, _l1: String) -> void:
	_code_req = true
	var _l2: Dictionary = await client.sign_in_with_code(_l0, _l1, func() -> bool:
		return _code_cancel or _closed or not claimed_by.is_empty() or ctl.step != TygaZenWizardController.Step.INBOX)
	_code_req = false
	if _closed or str(_l2.get("error", "")) == TygaZenGameCenterClient.CANCELLED or not claimed_by.is_empty() \
			or ctl.step != TygaZenWizardController.Step.INBOX:
		return
	print(code_log_line(_l2, ctl.logging_in))
	var _l3: Dictionary = _l2["data"] if _l2.get("data") is Dictionary else {}
	if _l2["ok"] and _l3.get("ok", true) != false and str(_l3.get("status", "")) == "claimed" and _l3.get("player") is Dictionary:
		_on_claimed(_l3, "code")
		return
	var _l4 := TygaZenGameCenterClient.refusal(_l2)
	var _l5 := int(_l3.get("triesLeft", 0)) if _l3.get("triesLeft") != null else 0
	var _l6 := ctl.code_answered(500 if _l2["ok"] else int(_l2.get("status", 0)), str(_l4["reason"]), _l5,
		int(_l4["retryIn"]), str(_l2.get("error", "")) == TygaZenGameCenterClient.NOT_LIVE)
	match _l6:
		TygaZenWizardController.CodeOutcome.HANDLE_TAKEN:
			_stop_poll()
			TygaZenPendingLink.clear()
			_refused_for = ctl.handle.strip_edges()
			ctl.handle_taken_while_away(str(_l4["message"]))
		TygaZenWizardController.CodeOutcome.DEAD:
			_rebuild()
		_:
			_code_state()
			if ctl.code_status == TygaZenWizardController.CodeState.WRONG and _code_field != null and is_instance_valid(_code_field) \
					and not TygaZenSoftKeyboard.touch():
				_code_field.grab_focus()
			if ctl.code_wait_seconds() > 0 and not _ticking:
				_tick()

static func code_log_line(_l0: Dictionary, _l1: bool) -> String:
	var _l2: Dictionary = _l0["data"] if _l0.get("data") is Dictionary else {}
	var _l3 := int(_l0.get("status", 0))
	var _l4 := str(_l2.get("reason", "")) if _l2.get("reason") != null else ""
	var _l5: bool = bool(_l0.get("ok", false)) and _l2.get("ok", true) != false
	return "[Tygazen] sign-in code: " + str(_l3) + " " + ("ok" if _l5 else (_l4 if not _l4.is_empty()
		else ("transport" if _l3 == 0 else "refused"))) + (" (log in)" if _l1 else " (join)")

func _stop_poll() -> void:
	_poll_gen += 1
	_poll_running = false

func _on_claimed(_l0: Dictionary, _l1: String) -> void:
	if not claimed_by.is_empty() or not (_l0.get("player") is Dictionary):
		return
	claimed_by = _l1
	_code_cancel = true
	_stop_poll()
	keyboard.dismiss()
	var _l2 := TygaZenSession.PlayerRef.from_dict(_l0["player"])
	if _l2.persona_key.is_empty():
		_l2.persona_key = _l2.id
	session.keep_renew(str(_l0.get("renewSecret", "")) if _l0.get("renewSecret") != null else "")
	session.set_player(_l2)
	var _l3 := str(_l0.get("code", "")) if _l0.get("code") != null else ""
	if not _l3.is_empty():
		sign_in_code.emit(_l2, _l3)
	signed_in.emit(_l2)
	face_changed.emit(_l2.handle)
	TygaZenPendingLink.clear()
	if ctl.logging_in:
		_finish(_l2)
		return
	ctl.claimed()

func _build_code(_l0: Array) -> void:
	_left.add_child(_preview(_preview_h(0.56, 96.0)))
	_left.add_child(_hint("Already a " + theme.brand.to_lower() + "? Sign in with the code from your browser."))
	_left.add_child(_label("Your sign-in code"))
	var _l1 := _field(ctl.code, 64)
	_l1.placeholder_text = w("Type or paste it here")
	TygaZenNav.mark_first(_l1)
	_l1.text_changed.connect(func(v: String) -> void: ctl.set_code(v))
	keyboard.field(_l1, submit_code)
	_left.add_child(_l1)
	_left.add_child(_hint("Codes last about a minute. Expired? Open the page again for a fresh one."))
	var _l2 := _panel()
	var _l3 := _text("1. Open the " + theme.brand + " sign-in page.\n2. Sign in there, in your browser.\n3. It shows a short code: type it here.", TR.BODY, theme.ink, true)
	_l2.add_child(_l3)
	var _l4 := _hint("The code works once, and goes nowhere but this game's own server.")
	FX.margin_top(_l4, S3)
	_l2.add_child(_l4)
	_right.add_child(_boxed(_l2))
	_l0[0] = _button("Open the page", open_hub_page, false)
	var _l5 := _button("Sign in", submit_code, true)
	if _pending > 0:
		_l5.disable()
	_l0[1] = _l5

func open_hub_page() -> void:
	if config == null:
		return
	var _l0 := config.base_url() + "/auth/join"
	if not config.title_slug.is_empty():
		_l0 += "?title=" + config.title_slug.uri_encode()
	OS.shell_open(_l0)

func submit_code() -> void:
	var _l0 := ctl.code_problem()
	if not _l0.is_empty():
		ctl.fail(_l0)
		return
	if _pending > 0:
		return
	_code_flow()

func _code_flow() -> void:
	if not handoff.is_valid():
		ctl.fail("This game can't finish sign-in here yet.")
		return
	_pending += 1
	ctl.error = ""
	_rebuild()
	var _l0: Dictionary = await handoff.call(ctl.code_clean())
	_pending -= 1
	if _closed:
		return
	if not _l0["ok"]:
		ctl.fail(handoff_message(_l0))
		return
	var _l1: Dictionary = _l0["data"] if _l0["data"] is Dictionary else {}
	var _l2: Variant = _l1.get("avatar")
	if _l2 is Dictionary and not str(_l2.get("configJson", "")).is_empty():
		var _l3: Variant = session.current() if session != null else null
		save_my_face(str(_l2["configJson"]), _l3.persona_key if _l3 != null else "")
		face_changed.emit(str(_l1.get("handle", "")))
	ctl.claimed(true)

static func handoff_message(_l0: Dictionary) -> String:
	var _l1 := str(_l0.get("error", ""))
	var _l2 := int(_l0.get("status", 0))
	var _l3: Dictionary = _l0["data"] if _l0.get("data") is Dictionary else {}
	var _l4 := (_l1 + " " + str(_l3.get("error", _l3.get("code", ""))) + " " + str(_l0.get("detail", ""))).to_lower()
	if _l1 == "handoff-not-configured":
		return "This game can't finish sign-in here yet."
	if _l1 == "handoff-no-code":
		return "Type the code first."
	if _l1 == TygaZenGameCenterClient.TRANSPORT or _l1 == TygaZenGameCenterClient.NOT_LIVE:
		return "Couldn't reach the server. Check your connection and try again."
	if _l2 in [404, 410] or _l4.contains("expired") or _l4.contains("burnt") or _l4.contains("used") or _l4.contains("invalid"):
		return "That code has expired or was already used. Open the page again for a fresh one."
	var _l5 := str(_l3.get("message", ""))
	return _l5 if not _l5.is_empty() else "Sign-in failed. Try again."

func _build_done(_l0: Array) -> void:
	var _l1 = session.current() if session != null else null
	var _l2: String = _l1.member_url(theme.home_url) if _l1 != null else ""
	var _l3: String = _l1.handle if _l1 != null else ""
	var _l4 := "" if _l2.is_empty() else "\n" + _l2.replace("https://", "")
	if _shows_body():
		_left.add_child(_body_view(minf(_inner_w(), PHONE_DONE_BODY_MAX) if _tier == TT.PHONE else _inner_w()))
		_left.add_child(_handle_line(_l3))
		_left.add_child(_hint("Your face, now in 3D. It goes with you to every " + theme.brand + " game. Change your look any time from the lobby." + _l4))
		var _l5 := _default_board_row()
		_l5.name = YOUR_ROW_NAME
		FX.margin_top(_l5, S3)
		_left.add_child(_l5)
	else:
		_left.add_child(_preview(_preview_h(DONE_PREVIEW_SHARE, 120.0)))
		_left.add_child(_handle_line(_l3))
		_left.add_child(_hint("One player, " + theme.every_game + "." + _l4))
		var _l6 := _panel()
		FX.margin_top(_boxed(_l6), S4)
		var _l7 := _text("Change your look any time from the lobby.", TR.BODY, theme.ink, true)
		_l7.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_l6.add_child(_l7)
		var _l8 := _default_board_row()
		_l8.name = YOUR_ROW_NAME
		FX.margins(_l8, S3, S3)
		_l6.add_child(_l8)
		_l6.add_child(_hint("Your face and handle now show on the board, in chat, in clans and in versus, in this game and every other " + theme.brand + " game you open with this email."))
		_left.add_child(_boxed(_l6))
	_l0[0] = null if _l2.is_empty() else _button("Copy link", func() -> void: DisplayServer.clipboard_set(_l2), false)
	_l0[1] = _button("Play", play, true)

func _tick() -> void:
	_ticking = true
	while not _closed and is_inside_tree() and ctl.step == TygaZenWizardController.Step.INBOX and (not ctl.can_resend() or ctl.code_wait_seconds() > 0):
		await get_tree().create_timer(1.0).timeout
		if _closed or not is_inside_tree() or ctl.step != TygaZenWizardController.Step.INBOX:
			break
		if code_field() != null and _code_field.is_inside_tree():
			_code_state()
		elif not ctl.can_resend():
			_rebuild()
	_ticking = false
	if not _closed and is_inside_tree() and ctl.step == TygaZenWizardController.Step.INBOX and code_field() != null:
		_code_state()

func _save_edit() -> void:
	if _saving:
		return
	var _l0 = session.current() if session != null else null
	var _l1: String = str(_l0.persona_key) if _l0 != null else ""
	save_my_face(ctl.pixel_config_json(), _l1)
	if ctl.is_3d():
		TygaZenAvatarLook.save_draft(TygaZenAvatarLook.recipe_of(ctl.config), ctl.bodies, ctl.body_kind)
	if not _l1.is_empty() and config != null and not config.profile_proxy_url.strip_edges().is_empty() and client != null:
		_saving = true
		_save_line("Saving...", "saving")
		var _l2 := await TygaZenProfileClient.new(client).set_face(_l1, {"pixel": ctl.config.clone()})
		_saving = false
		if _closed:
			return
		if _l2.ok:
			_l2.where = "tygazen"
		_save_line(TygaZenProfileClient.save_message(_l2), TygaZenProfileClient.save_state(_l2))
		last_save = _l2
		if not _l2.ok:
			return
	if _l0 != null:
		face_changed.emit(_l0.handle)
	_close(_l0)

var last_save: TygaZenProfileResult
var _saving := false
var _save_text := ""
var _save_state := ""

func _save_line(_l0: String, _l1: String) -> void:
	_save_text = _l0
	_save_state = _l1
	_rebuild()

func _add_save_line() -> void:
	if _save_text.is_empty() or _left == null:
		return
	var _l0 := _hint(_save_text)
	_l0.name = "TygaZenSave"
	_l0.set_meta("state", _save_state)
	_left.add_child(_l0)

const _AE := preload("res://addons/tygazen/avatar_editor/editor_screen.gd")
const _VB := preload("res://addons/tygazen/avatar_editor/voxel_build.gd")
const _FACE := preload("res://addons/tygazen/avatar_editor/face_grid.gd")
var _body_preview: TygaZenBodyPreview
const BALANCE_META := &"tz_balance_words"

func _body_model() -> Dictionary:
	return _VB.build(TygaZenAvatarLook.recipe_of(ctl.config), ctl.body_picks, [])

func _body_key() -> String:
	return JSON.stringify([TygaZenAvatarLook.recipe_of(ctl.config), ctl.body_picks])

func body_preview() -> TygaZenBodyPreview:
	return _body_preview if _body_preview != null and is_instance_valid(_body_preview) and _body_preview.is_inside_tree() else null

func _body_view(_l0: float) -> Control:
	var _l1 := Panel.new()
	_l1.name = BODY_TILE_NAME
	_l1.set_meta(PLAYER_META, true)
	_l1.add_theme_stylebox_override("panel", _flat(theme.cell_bg, S3 if theme.panel_radius > 0 else 0.0))
	TygaZenThemeSlot.apply(_l1, theme.profile_card, false)
	_l1.clip_contents = true
	if _grow_preview():
		_grow(_l1)
	else:
		_l1.custom_minimum_size = Vector2(0, _l0)
	if _body_preview == null:
		_body_preview = TygaZenBodyPreview.new()
	_body_preview.auto_turn = not reduced_motion
	_body_preview.dress(_body_model(), _body_key())
	_body_preview.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l1.add_child(_body_preview)
	return _l1

func _shows_body() -> bool:
	var _l0 := TygaZenWizardController.Step
	return ctl.is_3d() and (ctl.step == _l0.BODY or ctl.step == _l0.REVEAL or (ctl.body_kind == TygaZenAvatarLook.VOXEL
		and (ctl.step == _l0.CUSTOMISE or ctl.step == _l0.DONE)))

func _face_or_body(_l0: float) -> Control:
	return _body_view(_l0) if _shows_body() else _preview(_l0)

func _kind_chips() -> Control:
	var _l0 := HFlowContainer.new()
	_l0.name = "BodyKinds"
	_l0.alignment = FlowContainer.ALIGNMENT_CENTER
	_l0.add_theme_constant_override("h_separation", 0)
	_l0.set_meta(PLAYER_META, true)
	FX.margin_top(_l0, S1)
	if not ctl.is_3d():
		_l0.visible = false
		return _l0
	for _l1 in TygaZenAvatarLook.BODY_KINDS:
		var _l2 := String(_l1.id)
		var c := _chip(String(_l1.label), ctl.body_kind == _l2, ctl.set_body_kind.bind(_l2))
		c.name = "Kind_" + _l2
		_l0.add_child(c)
	return _l0

func _build_body(_l0: Array) -> void:
	var _l1 := _body_view(PHONE_BODY_H if _tier == TT.PHONE else _inner_w())
	_left.add_child(_l1)
	var _l2 := "Your face, in 3D. Drag to turn. Pick the rest."
	if _land and not _compact:
		var _l3 := _text(_l2, TR.CAPTION, theme.muted)
		_l3.name = BODY_CAPTION_NAME
		_l3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_l3.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		_l3.anchor_right = 1.0
		_l3.anchor_top = 1.0
		_l3.anchor_bottom = 1.0
		_l3.offset_left = S3
		_l3.offset_right = -S3
		_l3.offset_bottom = -S3
		_l3.offset_top = -S3 - ceilf(2.0 * _rs(TR.CAPTION) * 1.3)
		balance_lines(_l3, TygaZenTheme.MEASURE_CHARS[_tier])
		_l1.add_child(_l3)
	elif _land:
		var _l4 := _hint(_l2)
		balance_lines(_l4, TygaZenTheme.MEASURE_CHARS[_tier])
		_left.add_child(_l4)
	var _l5: Dictionary = _body_model().meta.colours
	var _l6: Dictionary = _VB.spec()
	var _l7 := _panel()
	var _l8 := ceilf(_rs(TR.CAPTION) * 6.5 / 4.0) * 4.0
	var _l9 := _right_w() - 2.0 * S3 >= _l8 + 9.0 * (_swatch_size() + S2) - S2
	if _l9:
		var _l10 := _boxed(_l7).get_theme_stylebox("panel") as StyleBoxFlat
		_l10.content_margin_top = S1
		_l10.content_margin_bottom = S1
	for _l11 in _AE.BODY_ROWS:
		var _l12: String = _l11[0]
		var _l13: Array = []
		for _l14 in _l6[_l11[2]]:
			var _l15 := String(_l14)
			var _l16 := String(_l5.get(_l12, "")).to_lower() == _l15.to_lower()
			var _l17 := _swatch(_l15.trim_prefix("#"), _l16, ctl.choose_body.bind(_l12, _l15))
			_l17.name = "Body_%s_%s" % [_l12, _l15.trim_prefix("#")]
			_l17.tooltip_text = String(_AE.BODY_NAMES.get(_l15.to_lower(), _l15))
			_l13.append(_l17)
		var _l18 := _swatch_rows(_l13, _right_w() - 2.0 * S3 - _l8 if _l9 else _right_w() - 2.0 * S3, "Body_" + _l12)
		_l7.add_child(_pick_row(_l11[1], _l18, _l9, _l8))
	var _l19 := HFlowContainer.new()
	_l19.add_theme_constant_override("h_separation", 0)
	for _l20 in [["qr", "QR code"], ["pixel", "Pixel tag"]]:
		var c := _chip(_l20[1], String(ctl.body_picks.get("idTag", "qr")) == _l20[0], ctl.choose_body.bind("idTag", _l20[0]))
		c.name = "Body_id_" + _l20[0]
		_l19.add_child(c)
	_l7.add_child(_pick_row("Back ID", _l19, _l9, _l8))
	if not _l9 or _land:
		var _l21 := _hint("The QR on your back is your citizen ID: scan it to find you.")
		_l21.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		FX.margin_top(_l21, S3)
		_l7.add_child(_l21)
	_right.add_child(_boxed(_l7))
	_l0[0] = _button("Back", ctl.back, false)
	_l0[1] = _button("Save", _save_edit, true) if ctl.edit_only else _button("Next", ctl.body_next, true)
	if ctl.edit_only:
		_add_save_line()

func _pick_row(_l0: String, _l1: Control, _l2: bool, _l3: float) -> Control:
	var _l4 := _label(_l0)
	if not _l2:
		var _l5 := FX.make(false)
		_l5.add_child(_l4)
		_l5.add_child(_l1)
		return _l5
	var _l6 := FX.make(true)
	_l6.align_items = FX.Align.CENTER
	FX.margins(_l4, 0, 0)
	FX.fixed(_l4, _l3)
	_l4.autowrap_mode = TextServer.AUTOWRAP_OFF
	_l6.add_child(_l4)
	FX.grow(_l1, 1.0)
	_l6.add_child(_l1)
	return _l6

func _build_reveal(_l0: Array) -> void:
	var _l1 = session.current() if session != null else null
	_left.add_child(_body_view(_inner_w()))
	var _l2: String = "@" + (str(_l1.handle) if _l1 != null else _shown_handle())
	var _l3 := HFlowContainer.new()
	_l3.name = REVEAL_CAPTION_NAME
	_l3.add_theme_constant_override("h_separation", roundi(S3))
	var _l4 := _heading(_l2, TR.HEADING, false)
	_l4.label_settings.font_color = theme.ink
	_l4.autowrap_mode = TextServer.AUTOWRAP_OFF
	var _l5 := _text("This is you, in 3D.", TR.BODY, theme.muted)
	_l5.autowrap_mode = TextServer.AUTOWRAP_OFF
	_l3.add_child(_l4)
	_l3.add_child(_l5)
	if _compact:
		_l3.alignment = FlowContainer.ALIGNMENT_CENTER
		_right.add_child(_l3)
	else:
		_actions_lead = _l3
	var _l6: Dictionary = TygaZenAvatarLook.recipe_of(ctl.config).duplicate(true)
	if _l6.get("seed") == null:
		_l6.seed = ""
	if not _body_preview.reveal_finished.is_connected(_on_reveal_finished):
		_body_preview.reveal_finished.connect(_on_reveal_finished)
	if _body_preview.morph == null or _body_preview.morph.t < 0.0:
		if not _body_preview.reveal(_body_model(), _FACE.image(_l6), _body_key(), reduced_motion):
			ctl.reveal_done.call_deferred()
	var _l7 := _button("Skip", _skip_reveal, true)
	_l0[1] = _l7
	if _reveal_since < 0:
		_reveal_since = Time.get_ticks_msec()
	_reveal_way_on(_l7)

func _reveal_way_on(_l0: TygaZenCandyButton) -> void:
	var _l1 := reveal_way_on_seconds - (Time.get_ticks_msec() - _reveal_since) / 1000.0
	if _l1 > 0.0:
		await get_tree().create_timer(_l1).timeout
		if not is_instance_valid(self) or not is_instance_valid(_l0) or not _l0.is_inside_tree():
			return
	if ctl.step == TygaZenWizardController.Step.REVEAL:
		_l0.set_label(w("Continue"))

func _on_reveal_finished() -> void:
	_reveal_since = -1
	if ctl.step == TygaZenWizardController.Step.REVEAL:
		ctl.reveal_done.call_deferred()

func _skip_reveal() -> void:
	_reveal_since = -1
	if _body_preview != null:
		_body_preview.skip_reveal()
	if ctl.step == TygaZenWizardController.Step.REVEAL:
		ctl.reveal_done()

func send_magic_link() -> void:
	var _l0 := ctl.claim_problem()
	if not _l0.is_empty():
		ctl.fail(_l0)
		return
	if _pending > 0:
		return
	_claim_flow()

func _claim_flow() -> void:
	if client == null:
		ctl.fail("TygaZen.Init was not called")
		return
	_pending += 1
	var _l0 := ctl.has_check_answer()
	var _l1: Dictionary = await client.claim(ctl.handle.strip_edges(), ctl.country, ctl.email.strip_edges(), ctl.dob_iso(),
		ctl.hub_pixel_json(), "", ctl.check_token if _l0 else "", ctl.check_answer if _l0 else "")
	_pending -= 1
	if _closed:
		return
	_after_send(_l1)
	if not _l1["ok"]:
		var _l2 := TygaZenGameCenterClient.refusal(_l1)
		if not _l2["message"].is_empty():
			ctl.fail(_l2["message"])
			if _l2["field"] == "handle":
				ctl.back()
		elif _l1["status"] == 429:
			ctl.fail("Too soon. Wait a moment and try again.")
		elif _l1["error"] == TygaZenGameCenterClient.NOT_LIVE:
			ctl.fail("The game center is not answering. Try again in a minute.")
		elif _l1["data"] is Dictionary and not str(_l1["data"].get("message", _l1["data"].get("error", ""))).is_empty():
			ctl.fail(str(_l1["data"].get("message", _l1["data"].get("error", ""))))
			if str(_l1["data"].get("field", "")) == "handle":
				ctl.back()
		else:
			ctl.fail("Could not send the magic link. Check your connection and try again.")
		return
	var _l3: Dictionary = _l1["data"] if _l1["data"] is Dictionary else {}
	if _l3.has("ok") and not bool(_l3["ok"]):
		var _l4 := str(_l3.get("message", ""))
		ctl.fail("Something went wrong." if _l4.is_empty() else _l4)
		if str(_l3.get("field", "")) == "handle":
			ctl.back()
		return
	_sent(_l3)

func _sent(_l0: Dictionary) -> void:
	ctl.claimed_email = ctl.email.strip_edges()
	ctl.claim_poll = str(_l0.get("poll", "")) if _l0.get("poll") != null else ""
	var _l1 := str(_l0.get("sentTo", "")) if _l0.get("sentTo") != null else ""
	ctl.sent_to = ctl.email.strip_edges() if _l1.is_empty() else _l1
	ctl.resend_pass = str(_l0.get("resendPass", "")) if _l0.get("resendPass") != null else ""
	TygaZenPendingLink.save(ctl.logging_in, ctl.claimed_email, ctl.claim_poll, ctl.sent_to)
	ctl.sent_magic_link()

func send_login_link() -> void:
	var _l0 := ctl.login_problem()
	if not _l0.is_empty():
		ctl.fail(_l0)
		return
	if _pending > 0:
		return
	_login_flow()

func _login_flow() -> void:
	if client == null:
		ctl.fail("TygaZen.Init was not called")
		return
	_pending += 1
	var _l0 := ctl.has_check_answer()
	var _l1: Dictionary = await client.login(ctl.email.strip_edges(), "", ctl.check_token if _l0 else "",
		ctl.check_answer if _l0 else "")
	_pending -= 1
	if _closed:
		return
	_after_send(_l1)
	if not _l1["ok"]:
		var _l2 := TygaZenGameCenterClient.refusal(_l1)
		if _l2["retryIn"] > 0:
			ctl.fail("A link just went out. Try again in " + str(_l2["retryIn"]) + "s.")
		elif not _l2["message"].is_empty():
			ctl.fail(_l2["message"])
		elif _l1["error"] == TygaZenGameCenterClient.NOT_LIVE:
			ctl.fail("The game center is not answering. Try again in a minute.")
		else:
			ctl.fail("Could not send the sign-in link. Check your connection and try again.")
		return
	var _l3: Dictionary = _l1["data"] if _l1["data"] is Dictionary else {}
	if _l3.has("ok") and not bool(_l3["ok"]):
		var _l4 := str(_l3.get("message", "")) if _l3.get("message") != null else ""
		ctl.fail("Could not send the sign-in link. Check your connection and try again." if _l4.is_empty() else _l4)
		return
	_sent(_l3)

const RESEND_STATUS_NAME := "tz-resend-status"
var _resending := false

func resend_link() -> void:
	if _resending:
		return
	if not ctl.can_resend():
		ctl.fail("A link just went out. Try again in " + str(ctl.resend_wait_seconds()) + "s.")
		return
	var _l0 := ctl.check_problem()
	if not _l0.is_empty():
		ctl.fail(_l0)
		return
	if client == null:
		ctl.fail("TygaZen.Init was not called")
		return
	_resending = true
	ctl.error = ""
	_rebuild()
	_resend_flow()

func _resend_flow() -> void:
	var _l0 := ctl.has_check_answer()
	var _l1: Dictionary = await client.resend(ctl.claimed_email if not ctl.claimed_email.is_empty() else ctl.email.strip_edges(),
		ctl.check_token if _l0 else "", ctl.check_answer if _l0 else "", ctl.resend_pass)
	_resending = false
	print(resend_log_line(_l1, ctl.logging_in))
	if _closed:
		return
	var _l2 := TygaZenGameCenterClient.refusal(_l1)
	if _l2["field"] == "check":
		ctl.resend_pass = ""
	_after_send(_l1)
	if not resend_ok(_l1):
		if int(_l2["retryIn"]) > 0:
			ctl.hold_resend(int(_l2["retryIn"]))
		ctl.fail(resend_message(_l1))
		return
	TygaZenPendingLink.save(ctl.logging_in, ctl.claimed_email, ctl.claim_poll, ctl.sent_to)
	_poll_until = Time.get_ticks_msec() + 15 * 60 * 1000
	ctl.resent()

static func resend_ok(_l0: Dictionary) -> bool:
	return bool(_l0.get("ok", false)) and not (_l0.get("data") is Dictionary and _l0["data"].get("ok", true) == false)

static func resend_message(_l0: Dictionary) -> String:
	var _l1 := TygaZenGameCenterClient.refusal(_l0)
	if not str(_l1["message"]).is_empty():
		return _l1["message"]
	if int(_l1["retryIn"]) > 0:
		return "A link just went out. Try again in " + str(_l1["retryIn"]) + "s."
	return "The game center is not answering. Try again in a minute." if str(_l0.get("error", "")) == TygaZenGameCenterClient.NOT_LIVE \
		else "Could not resend. Check your connection and try again."

static func resend_log_line(_l0: Dictionary, _l1: bool) -> String:
	var _l2 := TygaZenGameCenterClient.refusal(_l0)
	var _l3 := int(_l0.get("status", 0))
	var _l4 := "ok" if resend_ok(_l0) else (str(_l2["reason"]) if not str(_l2["reason"]).is_empty()
		else ("retry_in_" + str(_l2["retryIn"]) if int(_l2["retryIn"]) > 0 else ("transport" if _l3 == 0 else "refused")))
	return "[Tygazen] resend: " + str(_l3) + " " + _l4 + (" (log in)" if _l1 else " (join)")

func _add_check(_l0: Control, _l1: float) -> void:
	if not ctl.check_loaded:
		if not _check_loading:
			_load_check()
		return
	if ctl.check_token.is_empty():
		return
	_l0.add_child(_label(ctl.check_question))
	if not _compact:
		var _l2: Array = []
		for _l3 in ctl.check_options:
			var _l4: String = _l3
			var _l5 := _chip(_l4, _l4 == ctl.check_answer, func() -> void: ctl.answer_check(_l4), true)
			_l5.name = "Check_" + _l4
			_l2.append(_l5)
		_l0.add_child(_even_rows(_l2, _l1, CHECK_ROW_NAME, MIN_HIT if _tier == TT.PHONE else 48.0))
		return
	if theme.gloss:
		_chip_pad = TygaZenCandyButton.PILL_PAD_X
		_chip_fs = 0
		var _l6 := _check_chips()
		var _l7 := 0.0
		for w in (_l6.get_meta("tz_widths") as Array):
			_l7 += float(w)
		var _l8 := ceili(min_text())
		if _l7 > _l1 + 0.5 and _l8 < _rs(TR.CAPTION):
			_l6.free()
			_chip_fs = _l8
			_l6 = _check_chips()
			_l7 = 0.0
			for w in (_l6.get_meta("tz_widths") as Array):
				_l7 += float(w)
			if _l7 > _l1 + 0.5:
				_l6.free()
				_chip_fs = 0
				_l6 = _check_chips()
		_balance_check_row(_l6, _l1)
		_l0.add_child(_l6)
		_chip_fs = 0
		_watch_claim_fit(_l6)
		return
	_chip_pad = S2
	var _l9 := _check_chips()
	var _l10: Array[float] = _l9.get_meta("tz_widths")
	var _l11 := 0.0
	for w in _l10:
		_l11 += w
	if _compact and _l11 > _l1 + 0.5:
		_l9.free()
		_chip_pad = S1
		_l9 = _check_chips()
		_l10 = _l9.get_meta("tz_widths")
		_l11 = 0.0
		for w in _l10:
			_l11 += w
	_balance_check_row(_l9, _l1)
	_l0.add_child(_l9)
	_watch_claim_fit(_l9)

var _claim_tight_for := ""
var _claim_tight_level := 0

func claim_tight_level() -> int:
	return _claim_tight_level if not _claim_tight_for.is_empty() and _claim_tight_for == _claim_tight_key() else 0

func claim_tight() -> bool:
	return claim_tight_level() > 0

func _claim_tight_key() -> String:
	var v: Vector2 = get_viewport().get_visible_rect().size if is_inside_tree() else Vector2.ZERO
	return "%dx%d:%s" % [roundi(v.x), roundi(v.y), "|".join(ctl.check_options)]

func _watch_claim_fit(_l0: Control) -> void:
	if not _compact or ctl.step != TygaZenWizardController.Step.CLAIM or claim_tight_level() >= 2:
		return
	var at := _card
	var _l1 := _claim_tight_key()
	var _l2 := claim_tight_level()
	var _l3 := {"stepped": false, "confirming": false}
	var _l4 := func() -> bool:
		return not _l3["stepped"] and not _closed_or_gone(_l0) and _card == at and claim_tight_level() == _l2 \
				and ctl.step == TygaZenWizardController.Step.CLAIM
	var _l5 := func() -> void:
		if not _l4.call() or _l3["confirming"] or not claim_answers_over_fold(_l0):
			return
		_l3["confirming"] = true
		await get_tree().process_frame
		await get_tree().process_frame
		_l3["confirming"] = false
		if _l4.call() and claim_answers_over_fold(_l0):
			_l3["stepped"] = true
			_claim_tight_for = _l1
			_claim_tight_level = _l2 + 1
			_rebuild.call_deferred()
	var _l6 := func(c: Control) -> void:
		if c != null and not c.resized.is_connected(_l5):
			c.resized.connect(_l5)
	_l6.call(_l0)
	for c in _l0.get_children():
		_l6.call(c as Control)
	if at != null:
		_l6.call(at)
	var _l7 := func() -> void:
		var _l8: Node = _l0.get_parent()
		while _l8 != null:
			if _l8 is ScrollContainer or _l8.name == FOLD_CLIP_NAME:
				_l6.call(_l8 as Control)
			_l8 = _l8.get_parent()
	if _l0.is_inside_tree():
		_l7.call()
	else:
		_l0.tree_entered.connect(_l7, CONNECT_ONE_SHOT)
	for _l9 in [0, 60, 250, 500, 1000]:
		get_tree().create_timer(_l9 / 1000.0, true, false, true).timeout.connect(_l5)

func _closed_or_gone(c: Control) -> bool:
	return _closed or not is_instance_valid(c) or not c.is_inside_tree() or not is_inside_tree()

static func claim_answers_over_fold(_l0: Control) -> bool:
	if _l0 == null or not _l0.is_inside_tree() or _l0.get_child_count() == 0:
		return false
	var _l1: ScrollContainer = null
	var _l2 := INF
	var _l3: Node = _l0.get_parent()
	while _l3 != null:
		if _l3 is ScrollContainer and _l1 == null:
			_l1 = _l3
			_l2 = minf(_l2, (_l3 as Control).get_global_rect().end.y)
		elif _l3.name == FOLD_CLIP_NAME:
			_l2 = minf(_l2, (_l3 as Control).get_global_rect().end.y)
		_l3 = _l3.get_parent()
	if _l1 == null or _l1.size.y < 1.0:
		return false
	var _l4 := -INF
	for c in _l0.get_children():
		var _l5 := c as Control
		if _l5 == null or not _l5.visible:
			continue
		var _l6 := _l5.get_global_rect()
		if _l6.size.y < 1.0:
			return false
		_l4 = maxf(_l4, _l6.end.y)
	if _l4 == -INF:
		return false
	return _l4 + maxf(0.0, _l1.scroll_vertical) > _l2 + 0.5

func _balance_check_row(_l0: HFlowContainer, _l1: float) -> void:
	var _l2: Array = (_l0.get_meta("tz_widths") as Array).duplicate()
	var _l3 := 0.0
	for w in _l2:
		_l3 += float(w)
	if _l3 - S1 <= _l1 + 0.5 or _l2.size() < 2:
		return
	var _l4 := 2
	while _l4 < _l2.size():
		_l2.sort()
		_l2.reverse()
		var _l5 := (_l2.size() + _l4 - 1) / _l4
		var _l6 := -S1
		for i in _l5:
			_l6 += float(_l2[i])
		if _l6 <= _l1 + 0.5:
			_l0.custom_minimum_size.x = ceilf(_l6) + 2.0
			FX.align(_l0, FX.Align.START)
			return
		_l4 += 1

func _check_chips() -> HFlowContainer:
	var _l0 := HFlowContainer.new()
	_l0.name = CHECK_ROW_NAME
	_l0.add_theme_constant_override("h_separation", roundi(S1))
	_l0.add_theme_constant_override("v_separation", roundi(S1))
	var _l1: Array[float] = []
	for _l2 in ctl.check_options:
		var _l3: String = _l2
		var _l4 := _chip(_l3, _l3 == ctl.check_answer, func() -> void: ctl.answer_check(_l3), true)
		_l4.name = "Check_" + _l3
		_l0.add_child(_l4)
		_l1.append(_chip_width(_l4) + S1)
	_l0.set_meta("tz_widths", _l1)
	return _l0

func _load_check() -> void:
	if client == null:
		return
	_check_loading = true
	var _l0 := ctl.step
	var _l1: Dictionary = await client.human_check()
	_check_loading = false
	if _closed or ctl.step != _l0:
		return
	var _l2: Dictionary = _l1["data"] if _l1["ok"] and _l1["data"] is Dictionary else {}
	var c: Variant = _l2.get("check")
	var _l3 := bool(_l2.get("required", false))
	if c is Dictionary and not str(c.get("token", "")).is_empty():
		ctl.set_check(str(c["token"]), str(c.get("question", "")), c.get("options", []), _l3)
	else:
		ctl.set_check("", "", [], _l3)

func _after_send(_l0: Dictionary) -> void:
	var c: Variant = TygaZenGameCenterClient.refusal(_l0)["check"]
	if c != null:
		ctl.set_check(str(c["token"]), str(c.get("question", "")), c.get("options", []), ctl.check_required)
	else:
		ctl.clear_check()

func _poll_claim() -> void:
	if client == null or not claimed_by.is_empty():
		return
	_poll_running = true
	var _l0 := _poll_gen
	var _l1: float = config.claim_poll_seconds if config != null else 2.0
	_poll_until = Time.get_ticks_msec() + TygaZenPendingLink.seconds_left(15 * 60) * 1000
	var _l2 := false
	while not _closed and is_inside_tree() and _l0 == _poll_gen and Time.get_ticks_msec() < _poll_until and ctl.step == TygaZenWizardController.Step.INBOX:
		await get_tree().create_timer(_l1).timeout
		if _closed or not is_inside_tree() or _l0 != _poll_gen or ctl.step != TygaZenWizardController.Step.INBOX:
			break
		var _l3: Dictionary = await client.claim_status(ctl.claim_poll)
		if _closed or _l0 != _poll_gen or not claimed_by.is_empty():
			return
		if not _l3["ok"] and _l3["error"] in [TygaZenGameCenterClient.NOT_LIVE, TygaZenGameCenterClient.POLL_REQUIRED]:
			if not _l2:
				push_warning("[Tygazen] this game center does not answer a claim poll (needs 1.0.384); the link still works in a browser")
				_l2 = true
			_l1 = maxf(_l1, 10.0)
			continue
		var _l4: Dictionary = _l3["data"] if _l3["ok"] and _l3["data"] is Dictionary else {}
		if str(_l4.get("status", "")) == "claimed" and _l4.get("player") is Dictionary:
			_on_claimed(_l4, "poll")
			return
		if str(_l4.get("status", "")) == "expired":
			TygaZenPendingLink.clear()
			ctl.fail("That link expired. Send a new one.")
			break
	if _l0 == _poll_gen:
		_poll_running = false

func play() -> void:
	_finish(session.current())

func _finish(_l0) -> void:
	if _l0 != null:
		save_signed_in_as(_l0.persona_key, ctl.sent_to)
	if _l0 != null and not ctl.edit_only and not ctl.via_code and not ctl.logging_in:
		save_my_face(ctl.pixel_config_json(), _l0.persona_key)
		if ctl.is_3d():
			TygaZenAvatarLook.save_draft(TygaZenAvatarLook.recipe_of(ctl.config), ctl.bodies, ctl.body_kind)
	elif _l0 != null and ctl.logging_in and load_my_face(_l0.persona_key).is_empty() and prime_my_face.is_valid():
		prime_my_face.call(_l0)
	_close(_l0)

func _close(_l0) -> void:
	if _closed:
		return
	keyboard.dismiss()
	_closed = true
	if _body_preview != null and is_instance_valid(_body_preview) and _body_preview.morph != null:
		_body_preview.morph.set_process(false)
	var _l1 := on_done
	on_done = Callable()
	if not _close_page():
		queue_free()
	if _l1.is_valid():
		_l1.call(_l0)

static func save_my_face(_l0: String, _l1: String = "") -> void:
	if _l0.is_empty():
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://tygazen"))
	var _l2 := FileAccess.open(MY_FACE_FILE, FileAccess.WRITE)
	if _l2 != null:
		_l2.store_string(_l0)
		_l2.close()
	var _l3 := FileAccess.open(MY_FACE_OWNER_FILE, FileAccess.WRITE)
	if _l3 != null:
		_l3.store_string(_l1)
		_l3.close()

static func load_my_face(_l0: String = "*") -> String:
	if not FileAccess.file_exists(MY_FACE_FILE):
		return ""
	var _l1 := FileAccess.get_file_as_string(MY_FACE_FILE)
	if _l0 == "*" or _l1.is_empty():
		return _l1
	var _l2 := FileAccess.get_file_as_string(MY_FACE_OWNER_FILE) if FileAccess.file_exists(MY_FACE_OWNER_FILE) else ""
	return _l1 if _l2.is_empty() or _l2 == _l0 else ""

static func signed_in_as(_l0: String) -> Variant:
	if not FileAccess.file_exists(SIGNED_IN_AS_FILE):
		return null
	var v := FileAccess.get_file_as_string(SIGNED_IN_AS_FILE)
	var _l1 := v.find("|")
	if _l1 < 0:
		return null
	return v.substr(_l1 + 1) if v.substr(0, _l1) == _l0 else null

static func save_signed_in_as(_l0: String, _l1: String) -> void:
	if _l0.is_empty() or _l1.is_empty() or _l1.find("\u2022") < 0:
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://tygazen"))
	var _l2 := FileAccess.open(SIGNED_IN_AS_FILE, FileAccess.WRITE)
	if _l2 != null:
		_l2.store_string(_l0 + "|" + _l1)
		_l2.close()

static func clear_my_face() -> void:
	for _l0 in [MY_FACE_FILE, MY_FACE_OWNER_FILE, SIGNED_IN_AS_FILE]:
		if FileAccess.file_exists(_l0):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(_l0))

func _face_texture() -> Texture2D:
	return _thumb(ctl.config)

func _thumb(_l0: TygaZenPixelConfig) -> Texture2D:
	var _l1 := _l0.key()
	if not _thumbs.has(_l1):
		_thumbs[_l1] = TygaZenPixelArtRenderer.texture(_l0)
	return _thumbs[_l1]

func _preview(_l0: float) -> Control:
	if _shows_body():
		return _body_view(_l0)
	var _l1 := Panel.new()
	_l1.name = PREVIEW_NAME
	_l1.set_meta(PLAYER_META, true)
	_l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l1.add_theme_stylebox_override("panel", _flat(theme.cell_bg, S3 if theme.panel_radius > 0 else 0.0))
	TygaZenThemeSlot.apply(_l1, theme.profile_card, false)
	var _l2 := 0.8
	var _l3: Control = _framed(_face_texture(), roundf(_l0 * _l2), false)
	_l3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l1.add_child(_l3)
	if _grow_preview():
		_grow(_l1)
	else:
		_l1.custom_minimum_size = Vector2(0, _l0)
	_l1.resized.connect(func() -> void:
		var s := roundf(minf(_l1.size.x, _l1.size.y) * _l2)
		_l3.size = Vector2(s, s)
		_l3.position = ((_l1.size - _l3.size) * 0.5).floor())
	return _l1

func _grow(_l0: Control) -> void:
	FX.grow(_l0, 1.0)
	var _l1 := 0.0
	if _compact and _grid_step():
		_l1 = 96.0
	elif _portrait_grow():
		_l1 = 96.0 if _tier == TT.PHONE else 144.0
		var _l2 := _customise_memo()
		if _l2.has("player"):
			_l1 = minf(_l1, float(_l2["player"]))
			_l0.visible = _l1 >= PLAYER_LEAST
	_l0.custom_minimum_size = Vector2(0, _l1)

const PLAYER_LEAST := 32.0

func _customise_key() -> String:
	return "%dx%d|%s|%s|%s" % [roundi(_panel_w()), roundi(_panel_h()), ctl.tab, ctl.body_kind, str(_insets)]

func _customise_memo() -> Dictionary:
	if not _portrait_grow() or _tier != TT.PHONE:
		return {}
	return _customise_fit.get(_customise_key(), {})

func _customise_gives(_l0: float) -> bool:
	if not _portrait_grow() or _tier != TT.PHONE or _card_scroll != null:
		return false
	var _l1 := _customise_key()
	var _l2: Dictionary = _customise_fit.get(_l1, {})
	if _l2.get("scroll", false):
		return false
	var _l3: Control = null
	for _l4 in [PREVIEW_NAME, BODY_TILE_NAME]:
		for _l5 in _card.find_children(_l4, "", true, false):
			if _l5 is Control and (_l5 as Control).visible and (_l5 as Control).custom_minimum_size.y > 0.0:
				_l3 = _l5
	if _l3 != null:
		var _l6 := maxf(0.0, _l3.custom_minimum_size.y - ceilf(_l0))
		if _l6 < PLAYER_LEAST:
			_l6 = 0.0
			_l3.visible = false
		_l3.custom_minimum_size.y = _l6
		_l2["player"] = _l6
		_customise_fit[_l1] = _l2
		_settle_frames = maxi(_settle_frames, 3)
		return true
	_l2["player"] = 0.0
	_l2["scroll"] = true
	_customise_fit[_l1] = _l2
	_rebuild.call_deferred()
	return true

func _framed(_l0: Texture2D, _l1: float, _l2: bool) -> Control:
	if TygaZenThemeSlot.is_set(theme.avatar_frame):
		var _l3 := Panel.new()
		_l3.name = "AvatarFrame"
		_l3.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l3.size = Vector2(_l1, _l1)
		TygaZenThemeSlot.apply(_l3, theme.avatar_frame, _l2)
		_l3.add_child(TygaZenThemeSlot.window(_l0, theme.avatar_frame.inner_window))
		return _l3
	var _l4 := TextureRect.new()
	_l4.name = "Face"
	_l4.texture = _l0
	_l4.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_l4.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_l4.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_l4.size = Vector2(_l1, _l1)
	return _l4

func _handle_line(_l0: String = "") -> Label:
	var _l1 := _heading("@" + (_l0 if not _l0.is_empty() else _shown_handle()), TR.HEADING, false)
	_l1.label_settings.font_color = theme.ink
	_l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FX.margin_top(_l1, S2)
	return _l1

func _panel() -> TygaZenFlexBox:
	var _l0 := PanelContainer.new()
	_l0.name = PANEL_NAME
	var _l1 := _flat(theme.field, S2 if theme.panel_radius > 0 else 0.0)
	_l1.content_margin_left = S3
	_l1.content_margin_right = S3
	_l1.content_margin_top = S3
	_l1.content_margin_bottom = S3
	_l0.add_theme_stylebox_override("panel", _l1)
	var v := FX.make(false)
	_l0.add_child(v)
	return v

static func _boxed(v: Control) -> Control:
	return v.get_parent()

func _grid_box(_l0: int, _l1: int) -> Dictionary:
	var _l2 := S2
	var _l3 := S2
	var _l4 := floorf((_right_w() - 2.0 * _l2 - _l0 * _l3) / _l0)
	var _l5 := PanelContainer.new()
	_l5.name = GRID_FRAME_NAME
	var _l6 := _flat(theme.field, S2 if theme.panel_radius > 0 else 0.0)
	_l6.content_margin_left = _l2
	_l6.content_margin_right = _l2
	_l6.content_margin_top = _l2
	_l6.content_margin_bottom = _l2
	_l5.add_theme_stylebox_override("panel", _l6)
	var _l7 := ScrollContainer.new()
	_l7.name = GRID_NAME
	_l7.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_l7.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var _l8 := StyleBoxEmpty.new()
	_l8.set_content_margin_all(0.0)
	_l7.add_theme_stylebox_override("panel", _l8)
	_l7.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l7.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_l5.add_child(_l7)
	_grid = _l7
	var _l9 := ceili(_l1 / float(maxi(1, _l0)))
	FX.grow(_l5, 1.0)
	FX.max_main(_l5, _l9 * (_l4 + _l3) + 2.0 * _l2 + 1.0)
	FX.pref_main(_l5, _l9 * (_l4 + _l3) + 2.0 * _l2 + 1.0)
	if not _land and ctl.step == TygaZenWizardController.Step.CUSTOMISE:
		_l5.custom_minimum_size.y = minf(_l4 + 0.5 * _l3 + 2.0 * _l2, _l9 * (_l4 + _l3) + 2.0 * _l2 + 1.0) if _l9 > 0 else 0.0
	var _l10 := CenterContainer.new()
	_l10.name = "Centre"
	_l10.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l7.add_child(_l10)
	var _l11 := GridContainer.new()
	_l11.name = "Cells"
	_l11.columns = _l0
	_l11.add_theme_constant_override("h_separation", roundi(_l3))
	_l11.add_theme_constant_override("v_separation", roundi(_l3))
	_l10.add_child(_l11)
	_grid_cells = _l11
	var _l12 := _l9 * (_l4 + _l3) + 2.0 * _l2 + 1.0
	_l7.set_meta(GRID_FILL_META, {"cols": _l0, "count": _l1, "cell": _l4, "pad": _l2, "gap": _l3, "ceiling": _l12,
		"snapped": false, "cap": NAN, "tries": 0, "refits": 0, "unfits": 0, "held": 0.0, "closed": [], "room": 0.0})
	_l7.resized.connect(_grid_resized.bind(_l7))
	_l11.resized.connect(_fit_rows_later.bind(_l7))
	_l5.tree_entered.connect(func() -> void:
		var up := _l5.get_parent() as Control
		if up != null and not up.resized.is_connected(_grid_room_changed.bind(_l7, up)):
			up.resized.connect(_grid_room_changed.bind(_l7, up)), CONNECT_ONE_SHOT)
	return {"view": _l5, "scroller": _l7, "content": _l11, "cell": _l4}

const GRID_FILL_META := "tz_grid_fill"
const CELL_FIT_META := "tz_cell_fit"
const CELL_H_META := "tz_cell_h"
const CELL_MIN_META := "tz_cell_min"

func _grid_resized(_l0: ScrollContainer) -> void:
	if not is_instance_valid(_l0) or not _l0.has_meta(GRID_FILL_META):
		return
	var _l1: Dictionary = _l0.get_meta(GRID_FILL_META)
	if _l1.snapped and _l0.size.y + 2.0 * float(_l1.pad) < float(_l1.held) - 0.5 and int(_l1.refits) < 3:
		_l1.refits = int(_l1.refits) + 1
		_unfit(_l0)
	_refill(_l0)
	_fit_rows(_l0)
	_fit_rows_later(_l0)

func _grid_room_changed(_l0: ScrollContainer, up: Control) -> void:
	if not is_instance_valid(_l0) or not _l0.has_meta(GRID_FILL_META) or not is_instance_valid(up):
		return
	var _l1: Dictionary = _l0.get_meta(GRID_FILL_META)
	var _l2: float = _l1.room
	_l1.room = up.size.y
	if _l1.snapped and up.size.y > _l2 + 0.5 and int(_l1.unfits) < 6:
		_l1.unfits = int(_l1.unfits) + 1
		_unfit(_l0)

var _fit_pending: Array = []

func _fit_rows_later(_l0: ScrollContainer) -> void:
	if not _fit_pending.has(_l0):
		_fit_pending.append(_l0)
	if is_inside_tree() and not get_tree().process_frame.is_connected(_fit_pending_rows):
		get_tree().process_frame.connect(_fit_pending_rows, CONNECT_ONE_SHOT)

func _fit_pending_rows() -> void:
	var _l0 := _fit_pending
	_fit_pending = []
	for _l1 in _l0:
		if is_instance_valid(_l1):
			_fit_rows(_l1)

func _fit_rows(_l0: ScrollContainer) -> void:
	if not is_instance_valid(_l0) or not _l0.has_meta(GRID_FILL_META) or not _l0.is_inside_tree():
		return
	var _l1: Dictionary = _l0.get_meta(GRID_FILL_META)
	if _l1.snapped:
		return
	var _l2 := _l0.get_node_or_null("Centre/Cells") as GridContainer
	var _l3 := _l0.size.y
	if _l2 == null or _l3 <= 0.0:
		_fit_rows_retry(_l0, _l1)
		return
	var _l4: float = _l1.gap
	var _l5: Array[float] = []
	var _l6: Array[float] = []
	var _l7: Control = null
	for c in _l2.get_children():
		var _l8 := c as Control
		if _l8 == null or not _l8.visible or _l8.size.y <= 0.0:
			continue
		if absf(_l8.size.x - float(_l1.cell)) > 1.0:
			_fit_rows_retry(_l0, _l1)
			return
		if _l7 == null:
			_l7 = _l8
		var i := -1
		for _l9 in _l5.size():
			if absf(_l5[_l9] - _l8.position.y) < 1.0:
				i = _l9
		if i >= 0:
			_l6[i] = maxf(_l6[i], _l8.position.y + _l8.size.y)
		else:
			_l5.append(_l8.position.y)
			_l6.append(_l8.position.y + _l8.size.y)
	if _l5.size() < 2:
		if _l5.is_empty():
			_fit_rows_retry(_l0, _l1)
		return
	_l5.sort()
	_l6.sort()
	var _l10 := 0
	while _l10 < _l5.size() and _l6[_l10] - _l5[0] <= _l3 + 0.5:
		_l10 += 1
	if _l10 >= _l5.size():
		return
	var _l11 := _l5[1] - _l5[0]
	var _l12 := (_l3 - (_l5[_l10] - _l5[0])) / _l11
	var _l13 := 2.0 * float(_l1.pad)
	if _l12 >= 0.5 - 1e-3:
		var _l14: Callable = _l7.get_meta(CELL_H_META) if _l7.has_meta(CELL_H_META) else Callable()
		var _l15: float = _l7.get_meta(CELL_MIN_META, MIN_HIT)
		var _l16 := float(_l10 + 1)
		var c := floorf(float(_l1.cell))
		while c >= _l15 and _l16 * (_row_h(_l14, c) + _l4) > _l3 + 0.01:
			c -= 1.0
		if c >= _l15:
			_l1.cap = c
			_l1.cell = c
			_l1.snapped = true
			for _l17 in _l2.get_children():
				if _l17.has_meta(CELL_FIT_META):
					(_l17.get_meta(CELL_FIT_META) as Callable).call(c)
				elif _l17 is Control:
					(_l17 as Control).custom_minimum_size = Vector2(c, c)
			_hold(_l0, _l16 * (_row_h(_l14, c) + _l4) + _l13)
			return
	if _l10 == 0:
		return
	_l1.snapped = true
	_hold(_l0, minf(_l5[_l10] - _l5[0], _l3) + _l13)
	_close_gap(_l0, _l1)

func _fit_rows_retry(_l0: ScrollContainer, _l1: Dictionary) -> void:
	if int(_l1.tries) < 30:
		_l1.tries = int(_l1.tries) + 1
		_fit_rows_later(_l0)

static func _row_h(_l0: Callable, c: float) -> float:
	return float(_l0.call(c)) if _l0.is_valid() else c

func _hold(_l0: ScrollContainer, _l1: float) -> void:
	var _l2: Dictionary = _l0.get_meta(GRID_FILL_META)
	var _l3 := _l0.get_parent() as Control
	FX.max_main(_l3, _l1)
	FX.pref_main(_l3, _l1)
	_l2.held = _l1
	_resort(_l3)

func _resort(c: Control) -> void:
	var up := c.get_parent() as Container
	if up != null:
		up.queue_sort()
	c.update_minimum_size()

func _close_gap(_l0: ScrollContainer, _l1: Dictionary) -> void:
	if _compact:
		return
	var _l2 := (_l0.get_parent() as Control).get_parent() as Control
	while _l2 != null and _l2 != _card:
		var up := _l2.get_parent() as Control
		if up == null or up == _card:
			break
		if up is TygaZenFlexBox:
			if (up as TygaZenFlexBox).row:
				break
			var _l3 := false
			for _l4 in up.get_children():
				if _l4 != _l2 and _l4 is Control and (_l4 as Control).visible and float(_l4.get_meta("fx_grow", 0.0)) > 0.0:
					_l3 = true
			if _l3:
				break
			var _l5: float = _l2.get_meta("fx_grow", 0.0)
			if _l5 > 0.0:
				(_l1.closed as Array).append([_l2, _l5])
				_l2.set_meta("fx_grow", 0.0)
				_resort(_l2)
		elif not (up is PanelContainer or up is MarginContainer):
			break
		_l2 = up
	if _pills != null and is_instance_valid(_pills) and _pills.get_meta("fx_auto", false):
		(_l1.closed as Array).append([_pills, -1.0])
		FX.auto_before(_pills, false)
		_resort(_pills)

func _unfit(_l0: ScrollContainer) -> void:
	var _l1: Dictionary = _l0.get_meta(GRID_FILL_META)
	_l1.snapped = false
	_l1.cap = NAN
	_l1.tries = 0
	_l1.held = 0.0
	var _l2 := _l0.get_parent() as Control
	FX.max_main(_l2, float(_l1.ceiling))
	FX.pref_main(_l2, float(_l1.ceiling))
	_resort(_l2)
	for _l3 in _l1.closed:
		var _l4 := _l3[0] as Control
		if not is_instance_valid(_l4):
			continue
		if float(_l3[1]) < 0.0:
			FX.auto_before(_l4, true)
		else:
			_l4.set_meta("fx_grow", float(_l3[1]))
		_resort(_l4)
	(_l1.closed as Array).clear()
	_refill(_l0)

func grid_shrunk() -> bool:
	return _grid != null and is_instance_valid(_grid) and _grid.has_meta(GRID_FILL_META) and \
		not is_nan(float(_grid.get_meta(GRID_FILL_META).cap))

func grid_fitted() -> bool:
	return _grid != null and is_instance_valid(_grid) and _grid.has_meta(GRID_FILL_META) and \
		bool(_grid.get_meta(GRID_FILL_META).snapped)

func _refill(_l0: ScrollContainer) -> void:
	if not is_instance_valid(_l0) or not _l0.has_meta(GRID_FILL_META):
		return
	var _l1: Dictionary = _l0.get_meta(GRID_FILL_META)
	var _l2 := _l0.size.x
	if _l2 <= 0.0:
		return
	var _l3: int = _l1.cols
	var _l4 := floorf((_l2 - _l3 * float(_l1.gap)) / _l3)
	if not is_nan(float(_l1.cap)):
		_l4 = minf(_l4, float(_l1.cap))
	if _l4 <= 0.0 or absf(_l4 - float(_l1.cell)) < 0.5:
		return
	_l1.cell = _l4
	_l0.set_meta(GRID_FILL_META, _l1)
	var _l5 := _l0.get_node_or_null("Centre/Cells") as GridContainer
	if _l5 == null:
		return
	var _l6 := _l4
	for c in _l5.get_children():
		if c.has_meta(CELL_FIT_META):
			_l6 = (c.get_meta(CELL_FIT_META) as Callable).call(_l4)
		else:
			(c as Control).custom_minimum_size = Vector2(_l4, _l4)
	var _l7 := ceili(int(_l1.count) / float(maxi(1, _l3)))
	var _l8 := _l0.get_parent() as Control
	_l1.ceiling = _l7 * (_l6 + float(_l1.gap)) + 2.0 * float(_l1.pad) + 1.0
	_l1.snapped = false
	FX.max_main(_l8, float(_l1.ceiling))
	FX.pref_main(_l8, float(_l1.ceiling))

func _cell_radius() -> float:
	return S2 if theme.panel_radius > 0 else 0.0

func _field_radius() -> float:
	return S3 if theme.button_radius < 0 else minf(theme.button_radius, S3)

func _cell(_l0: Texture2D, _l1: bool, _l2: Callable, _l3: float) -> Button:
	var _l4 := Button.new()
	_l4.focus_mode = Control.FOCUS_NONE
	_l4.custom_minimum_size = Vector2(_l3, _l3)
	var _l5 := _flat(theme.cell_bg, _cell_radius())
	_l5.set_border_width_all(3 if _l1 else 1)
	_l5.border_color = theme.ink if _l1 else theme.cell_stroke
	for _l6 in ["normal", "hover", "pressed", "focus"]:
		_l4.add_theme_stylebox_override(_l6, _l5)
	_l4.pressed.connect(_l2)
	var _l7 := TextureRect.new()
	_l7.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l7.texture = _l0
	_l7.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_l7.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l7.offset_left = S1
	_l7.offset_top = S1
	_l7.offset_right = -S1
	_l7.offset_bottom = -S1
	_l7.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_l7.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_l4.add_child(_l7)
	_l4.set_meta(SELECTED_META, _l1)
	return _l4

func _chip(_l0: String, _l1: bool, _l2: Callable, _l3: bool = false) -> Button:
	var _l4 := Button.new()
	_l4.focus_mode = Control.FOCUS_NONE
	_l4.text = w(_l0)
	_l4.set_meta(ROLE_META, TR.CAPTION)
	_l4.custom_minimum_size = Vector2(MIN_HIT, MIN_HIT)
	_l4.add_theme_font_size_override("font_size", _chip_fs if _l3 and _chip_fs > 0 else _rs(TR.CAPTION))
	_l4.add_theme_font_override("font", _font(theme.body, theme.role_bold(TR.CAPTION, true), 0.0 if _compact and _chip_pad < S2 else 0.5))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		_l4.add_theme_color_override(c, theme.pill_label(true)[0] if _l1 else theme.ink)
	if _l1:
		TygaZenCandyButton.button_outline(_l4, theme.pill_label(true)[1])
	var _l5 := _flat(theme.accent if _l1 else theme.field, S2 if theme.panel_radius > 0 else 0.0)
	_l5.set_border_width_all(2 if _l1 else 1)
	if _l1:
		_l5.border_width_bottom = roundi(S1)
	_l5.border_color = TygaZenTheme.darken(theme.accent, 0.46) if _l1 else theme.cell_stroke
	var _l6 := _chip_pad if _compact else S3
	_l5.content_margin_left = _l6
	_l5.content_margin_right = _l6
	_l5.content_margin_top = 0
	_l5.content_margin_bottom = 0
	for _l7 in ["normal", "hover", "pressed", "focus"]:
		_l4.add_theme_stylebox_override(_l7, _l5)
	var _l8: Array = theme.shadow(Color(0, 0, 0, 0.5), Vector2(0, 1)) if _l1 else []
	if not _l8.is_empty():
		_l4.add_theme_color_override("font_shadow_color", _l8[0])
		if theme.text_shadow_color.a > 0.0:
			_l4.add_theme_constant_override("shadow_offset_x", roundi(_l8[1].x))
		_l4.add_theme_constant_override("shadow_offset_y", roundi(_l8[1].y))
	_l4.pressed.connect(_l2)
	if theme.gloss and _l3:
		var _l9: Array = theme.pill_label(_l1)
		_candy_dress(_l4, MIN_HIT, S2 if theme.panel_radius > 0 else 0.0, theme.accent if _l1 else theme.secondary, _l9[0], _l9[1])
	return _l4

func _candy_dress(_l0: Button, _l1: float, _l2: float, _l3: Color, _l4: Color, _l5: Color) -> TygaZenCandyPill:
	_l0.set_meta(CANDY_META, true)
	return TygaZenCandyPill.dress(_l0, _l1, _l2, _l3, _l4, _l5, reduced_motion, Color(0, 0, 0, 0), "")

const CANDY_META := "tz_candy"

static func candy_of(_l0: Node) -> TygaZenCandyPill:
	return TygaZenCandyPill.of(_l0)

func _chip_width(_l0: Button) -> float:
	var _l1: Font = _l0.get_theme_font("font")
	var _l2 := _l0.get_theme_font_size("font_size")
	var _l3 := _l0.get_theme_stylebox("normal")
	return maxf(MIN_HIT, ceilf(_l1.get_string_size(_l0.text, HORIZONTAL_ALIGNMENT_LEFT, -1, _l2).x) + _l3.content_margin_left + _l3.content_margin_right)

func _swatch(_l0: String, _l1: bool, _l2: Callable) -> Button:
	var _l3 := Button.new()
	_l3.focus_mode = Control.FOCUS_NONE
	var _l4 := _swatch_size()
	_l3.custom_minimum_size = Vector2(_l4, _l4)
	_l3.tooltip_text = _l0
	var _l5 := StyleBoxEmpty.new()
	for _l6 in ["normal", "hover", "pressed", "focus"]:
		_l3.add_theme_stylebox_override(_l6, _l5)
	var _l7 := Panel.new()
	_l7.name = "Chip"
	_l7.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var _l8 := _flat(Color("#" + _l0.trim_prefix("#")), S2 if theme.panel_radius > 0 else 0.0)
	_l8.set_border_width_all(3 if _l1 else 1)
	_l8.border_color = theme.ink if _l1 else theme.cell_stroke
	_l7.add_theme_stylebox_override("panel", _l8)
	_l7.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l3.add_child(_l7)
	_l3.pressed.connect(_l2)
	return _l3

func _swatch_size() -> float:
	return MIN_HIT if _tier == TT.PHONE else 48.0

const SWATCH_ROWS_META := "tz_swatch_rows"

func _swatch_rows(_l0: Array, _l1: float, _l2: String) -> Control:
	var _l3 := VBoxContainer.new()
	_l3.name = _l2
	_l3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l3.set_meta(SWATCH_ROWS_META, true)
	var _l4 := _l0.size()
	var _l5 := _swatch_size()
	var _l6 := S2
	var _l7 := maxi(1, floori((_l1 + _l6 + 0.5) / (_l5 + _l6)))
	var _l8 := maxi(1, ceili(_l4 / float(_l7)))
	if _l8 > 2:
		_l6 = S1
		_l7 = maxi(1, floori((_l1 + _l6 + 0.5) / (_l5 + _l6)))
		_l8 = maxi(1, ceili(_l4 / float(_l7)))
	_l3.add_theme_constant_override("separation", roundi(_l6))
	var at := 0
	for i in _l8:
		var _l9 := ceili((_l4 - at) / float(_l8 - i))
		var _l10 := HBoxContainer.new()
		_l10.name = "tz-swatch-row"
		_l10.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l10.alignment = BoxContainer.ALIGNMENT_CENTER
		_l10.add_theme_constant_override("separation", roundi(_l6))
		for _l11 in _l9:
			_l10.add_child(_l0[at + _l11])
		at += _l9
		_l3.add_child(_l10)
	return _l3

static func swatches_in(_l0: Node) -> Array:
	var _l1: Array = []
	if _l0 == null:
		return _l1
	for _l2 in _l0.get_children():
		for _l3 in _l2.get_children():
			if _l3 is Button:
				_l1.append(_l3)
	return _l1

func _tab_h() -> float:
	return MIN_HIT if _tier == TT.PHONE else 48.0

func _tab_rows(_l0: Array, _l1: float) -> Control:
	if TygaZenDevice.mobile() and _even_lines(_l0, _l1) > 2:
		var _l2 := _packed_lines(_l0, _l1, TR.BUTTON)
		var _l3 := _packed_lines(_l0, _l1, TR.CAPTION)
		return _packed_rows(_l0, _l1, "tz-tabs", _tab_h(), TR.CAPTION if _l3.size() < _l2.size() else TR.BUTTON)
	return _even_rows(_l0, _l1, "tz-tabs", _tab_h())

func _even_lines(_l0: Array, _l1: float) -> int:
	var _l2 := 0.0
	for c in _l0:
		var _l3 := c as Button
		_l3.add_theme_font_size_override("font_size", _rs(TR.BUTTON))
		_l2 = maxf(_l2, _chip_width(_l3))
	var _l4 := _l0.size()
	var _l5 := 1
	while _l5 < _l4 and (_l1 - (ceili(_l4 / float(_l5)) - 1) * S1) / ceili(_l4 / float(_l5)) < _l2:
		_l5 += 1
	return _l5

func _packed_lines(_l0: Array, _l1: float, _l2: int) -> Array[int]:
	var _l3 := S1
	var _l4: Array[float] = []
	for c in _l0:
		var _l5 := c as Button
		_l5.add_theme_font_size_override("font_size", _rs(_l2))
		_l4.append(_chip_width(_l5))
	var _l6 := _l4.size()
	var _l7 := 1
	var at := 0.0
	for x in _l4:
		if at > 0.0 and at + _l3 + x > _l1 + 0.5:
			_l7 += 1
			at = x
		else:
			at += (_l3 if at > 0.0 else 0.0) + x
	var _l8 := 1e9
	var _l9: Array = []
	var _l10: Array = []
	for _l11 in _l7 + 1:
		var _l12: Array[float] = []
		var _l13: Array[int] = []
		_l12.resize(_l6 + 1)
		_l13.resize(_l6 + 1)
		_l12.fill(_l8)
		_l13.fill(0)
		_l9.append(_l12)
		_l10.append(_l13)
	_l9[0][0] = 0.0
	for _l11 in range(1, _l7 + 1):
		for i in range(1, _l6 + 1):
			var _l14 := 0.0
			for _l15 in range(i - 1, -1, -1):
				_l14 += _l4[_l15] + (_l3 if _l15 < i - 1 else 0.0)
				if _l14 > _l1 + 0.5:
					break
				var _l16 := maxf(float(_l9[_l11 - 1][_l15]), _l14)
				if _l16 < float(_l9[_l11][i]):
					_l9[_l11][i] = _l16
					_l10[_l11][i] = _l15
	var _l17: Array[int] = []
	var i := _l6
	for _l11 in range(_l7, 0, -1):
		var _l15: int = _l10[_l11][i]
		_l17.push_front(i - _l15)
		i = _l15
	return _l17

func _packed_rows(_l0: Array, _l1: float, _l2: String, _l3: float, _l4: int) -> Control:
	var _l5 := _packed_lines(_l0, _l1, _l4)
	var _l6 := VBoxContainer.new()
	_l6.name = _l2
	_l6.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l6.add_theme_constant_override("separation", roundi(S1))
	var at := 0
	for _l7 in _l5:
		var _l8 := HBoxContainer.new()
		_l8.name = _l2 + "-row"
		_l8.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l8.add_theme_constant_override("separation", roundi(S1))
		for _l9 in _l7:
			var _l10 := _l0[at + _l9] as Button
			_l10.set_meta(ROLE_META, _l4)
			_l10.custom_minimum_size = Vector2(_chip_width(_l10), _l3)
			_l10.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_l8.add_child(_l10)
		at += _l7
		_l6.add_child(_l8)
	return _l6

func _even_rows(_l0: Array, _l1: float, _l2: String, _l3: float, _l4: int = 99) -> Control:
	var _l5 := S1
	var _l6 := 0.0
	for c in _l0:
		var _l7 := c as Button
		_l7.add_theme_font_size_override("font_size", _rs(TR.BUTTON))
		_l7.set_meta(ROLE_META, TR.BUTTON)
		_l6 = maxf(_l6, _chip_width(_l7))
	var _l8 := _l0.size()
	var _l9 := 1
	while _l9 < _l8:
		var _l10 := ceili(_l8 / float(_l9))
		if (_l1 - (_l10 - 1) * _l5) / _l10 >= _l6:
			break
		_l9 += 1
	if _l9 > _l4:
		return null
	var _l11 := VBoxContainer.new()
	_l11.name = _l2
	_l11.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l11.add_theme_constant_override("separation", roundi(_l5))
	var at := 0
	for i in _l9:
		var _l12 := ceili((_l8 - at) / float(_l9 - i))
		var _l13 := HBoxContainer.new()
		_l13.name = _l2 + "-row"
		_l13.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l13.add_theme_constant_override("separation", roundi(_l5))
		var _l14 := floorf((_l1 - (_l12 - 1) * _l5) / _l12)
		for _l15 in _l12:
			var _l7 := _l0[at + _l15] as Button
			_l7.custom_minimum_size = Vector2(maxf(_l6, _l14), _l3)
			_l7.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_l13.add_child(_l7)
		at += _l12
		_l11.add_child(_l13)
	return _l11

func _button(_l0: String, _l1: Callable, _l2: bool) -> TygaZenCandyButton:
	var _l3 := TygaZenCandyButton.make(w(_l0), theme, _l2, _rs(TR.BUTTON), _pill_h(), ceili(min_text()), reduced_motion)
	_l3.name = "tz-pill"
	if _l2:
		TygaZenNav.mark_primary(_l3)
	_l3.pressed.connect(_l1)
	return _l3

func _heading(s: String, _l0: int, _l1: bool = true) -> Label:
	var t := w(s)
	var _l2 := _text(t.to_upper() if _l1 and theme.upper_headings else t, _l0, theme.heading, true, false)
	if _l0 == TR.TITLE and title_look_on():
		_title_look(_l2, float(_l2.label_settings.font_size))
		return _l2
	var _l3: Array = theme.shadow(Color(0, 0, 0, 0.55), Vector2(0, 1.5))
	if not _l3.is_empty():
		_l2.label_settings.shadow_size = 2
		_l2.label_settings.shadow_color = _l3[0]
		_l2.label_settings.shadow_offset = _l3[1]
	return _l2

func _link(_l0: String, _l1: Callable) -> Button:
	var _l2 := Button.new()
	_l2.name = "tz-link"
	_l2.set_meta(LINK_META, true)
	_l2.focus_mode = Control.FOCUS_NONE
	_l2.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var _l3 := _flat(theme.field, MIN_HIT * 0.5)
	_l3.set_border_width_all(QUIET_STROKE)
	_l3.border_color = theme.field_stroke
	_l3.content_margin_left = QUIET_PAD
	_l3.content_margin_right = QUIET_PAD
	for _l4 in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		_l2.add_theme_stylebox_override(_l4, _l3)
	var _l5 := _text(_l0, TR.BODY, theme.field_ink, true)
	_l5.autowrap_mode = TextServer.AUTOWRAP_OFF
	_l5.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l5.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_l5.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l5.offset_left = QUIET_PAD
	_l5.offset_right = -QUIET_PAD
	_l2.add_child(_l5)
	var _l6 := _l5.label_settings
	var _l7 := _l6.font.get_string_size(_l5.text, HORIZONTAL_ALIGNMENT_LEFT, -1, _l6.font_size).x
	_l2.custom_minimum_size = Vector2(maxf(MIN_HIT, ceilf(_l7) + 2.0 * QUIET_PAD), MIN_HIT)
	if theme.gloss:
		var _l8: Array = theme.pill_label(false)
		var c := _candy_dress(_l2, MIN_HIT, -1.0, theme.secondary, _l8[0], _l8[1])
		var _l9 := TygaZenCandyPill.label_inks(theme.secondary, _l8[0], _l8[1])
		_l6.font_color = _l9[0]
		if _l9[1].a > 0.0:
			_l6.outline_color = _l9[1]
			_l6.outline_size = TygaZenCandyButton.PILL_OUTLINE_SIZE
		c.carry(_l5)
	FX.margin_top(_l2, S2)
	FX.align(_l2, FX.Align.CENTER)
	_l2.pressed.connect(_l1)
	return _l2

static func quiet_row(_l0: FlowContainer) -> void:
	_l0.alignment = FlowContainer.ALIGNMENT_CENTER
	_l0.add_theme_constant_override("h_separation", roundi(QUIET_GAP))
	_l0.add_theme_constant_override("v_separation", roundi(S2))

func _font(_l0: Font, _l1: bool, _l2: float) -> FontVariation:
	var _l3 := FontVariation.new()
	TygaZenTheme.set_face(_l3, _l0, _l1)
	_l3.spacing_glyph = roundi(_l2)
	return _l3

func _text(s: String, _l0: int, _l1: Color, _l2: bool = false, _l3: bool = true) -> Label:
	var _l4 := Label.new()
	_l4.text = w(s) if _l3 else s
	_l4.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_l4.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l4.set_meta(ROLE_META, _l0)
	var _l5 := LabelSettings.new()
	_l5.font_size = _rs(_l0)
	_l5.font_color = _l1
	var _l6 := _l0 in [TR.TITLE, TR.HEADING, TR.BUTTON]
	var _l7: Font = theme.role_font(_l0, theme.display if _l6 and theme.display != null else theme.body)
	_l5.font = _font(_l7, theme.role_bold(_l0, _l2), 0.0)
	_l4.label_settings = _l5
	_line_height(_l4, _l0)
	TygaZenTheme.hold_reference(_l4, s, _l0, _tier, _l2, _l6, _ref_dx())
	return _l4

func _ref_dx() -> float:
	var _l0 := _inner_w()
	var _l1 := theme
	theme = TygaZenTheme.reference_look()
	var _l2 := _inner_w()
	theme = _l1
	return _l2 - _l0

func _line_height(_l0: Label, _l1: int) -> void:
	var _l2 := _l0.label_settings
	if _l2.font is FontVariation:
		TygaZenTheme.match_line(_l2.font as FontVariation, _l2.font_size)
	_l2.line_spacing = TygaZenTheme.line_height(_l1) * _l2.font_size - _l2.font.get_height(_l2.font_size)

func _spacing(_l0: Label, _l1: float) -> void:
	(_l0.label_settings.font as FontVariation).spacing_glyph = roundi(_l1)

func _one_line(_l0: Label) -> void:
	_l0.autowrap_mode = TextServer.AUTOWRAP_OFF
	_l0.clip_text = true
	_l0.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	_l0.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func _label(s: String, _l0: bool = false) -> Label:
	var _l1 := _text(w(s).to_upper(), TR.CAPTION, theme.heading, true, false)
	_spacing(_l1, 1.0)
	_l1.set_meta(FIELD_LABEL_META, true)
	if _l0:
		_l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FX.margins(_l1, S2 if _compact else S3, S1)
	return _l1

static func balance_lines(_l0: Label, _l1 := 0) -> void:
	_l0.set_meta(BALANCE_META, _l0.text.replace("\n", " "))
	var _l2 := func() -> void:
		if not is_instance_valid(_l0):
			return
		var _l3: String = _l0.get_meta(BALANCE_META, "")
		var _l4 := _l0.label_settings
		var _l5 := _l0.size.x
		if _l3.is_empty() or _l4 == null or _l4.font == null or _l5 <= 1.0:
			return
		var _l6 := func(x: String) -> float:
			return _l4.font.get_string_size(x, HORIZONTAL_ALIGNMENT_LEFT, -1, _l4.font_size).x
		var _l7 := func(x: String) -> bool:
			return float(_l6.call(x)) <= _l5 + 0.5 and (_l1 <= 0 or x.length() <= _l1)
		var _l8 := _l3
		if not _l7.call(_l3):
			var _l9 := ""
			var _l10 := INF
			for _l11 in [true, false]:
				var i := _l3.find(" ")
				while i > 0:
					var _l12 := _l3.substr(0, i)
					var _l13 := _l3.substr(i + 1)
					i = _l3.find(" ", i + 1)
					if _l11 and not ".!?".contains(_l12[_l12.length() - 1]):
						continue
					if not _l12.contains(" ") or not _l13.contains(" "):
						continue
					var _l14 := maxf(_l6.call(_l12), _l6.call(_l13))
					if _l7.call(_l12) and _l7.call(_l13) and _l14 < _l10:
						_l9 = _l12 + "\n" + _l13
						_l10 = _l14
				if not _l9.is_empty():
					break
			if not _l9.is_empty():
				_l8 = _l9
		if _l0.text != _l8:
			_l0.text = _l8
	_l0.resized.connect(_l2)
	_l2.call_deferred()

func _balanced(_l0: Label) -> Label:
	balance_lines(_l0)
	return _l0

func _hint(s: String) -> Label:
	var _l0 := _text(s, TR.BODY, theme.muted)
	_l0.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FX.margin_top(_l0, S1)
	return _l0

func _field(_l0: String, _l1: int) -> LineEdit:
	var _l2 := LineEdit.new()
	_l2.text = _l0
	_l2.max_length = _l1
	_l2.caret_blink = true
	_l2.set_meta(ROLE_META, TR.BODY)
	_l2.add_theme_font_size_override("font_size", _rs(TR.BODY))
	_l2.add_theme_font_override("font", theme.body if theme.body != null else TygaZenTheme.default_face())
	_l2.add_theme_color_override("font_color", theme.field_ink)
	_l2.add_theme_color_override("font_placeholder_color", theme.muted)
	_l2.add_theme_color_override("caret_color", theme.field_ink)
	_l2.custom_minimum_size = Vector2(0, _field_h())
	_l2.add_theme_constant_override("minimum_character_width", 0)
	var _l3 := _flat(theme.field, _field_radius())
	_l3.set_border_width_all(2)
	_l3.border_color = theme.field_stroke
	_l3.content_margin_left = S3
	_l3.content_margin_right = S3
	for _l4 in ["normal", "focus", "read_only"]:
		_l2.add_theme_stylebox_override(_l4, _l3)
	_l2.draw.connect(func() -> void:
		var _l5 := float(_l2.get_meta("tz_shake", 0.0))
		_l2.draw_set_transform(Vector2(_l5, 0)))
	return _l2

func _small(_l0: String, _l1: String, _l2: Callable, _l3: float, _l4: bool = false) -> LineEdit:
	var _l5 := _field(_l1, _l0.length())
	_l5.placeholder_text = w(_l0)
	_l5.set_meta("tz_placeholder", _l0)
	_l5.text_changed.connect(_l2)
	keyboard.field(_l5, _claim_done)
	_l5.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	_l5.set_meta(TygaZenNav.KIND_META, "numeric")
	_l5.custom_minimum_size.x = maxf(MIN_HIT, _small_min_w(_l5, _l0))
	FX.grow(_l5, _l3)
	if not _l4:
		FX.margin_right(_l5, S2)
	return _l5

func _small_min_w(_l0: LineEdit, _l1: String) -> float:
	var _l2 := _l0.get_theme_font("font")
	var _l3 := _l0.get_theme_font_size("font_size")
	var _l4 := 0.0
	for _l5 in "0123456789":
		_l4 = maxf(_l4, _l2.get_string_size(_l5, HORIZONTAL_ALIGNMENT_LEFT, -1, _l3).x)
	var _l6 := maxf(_l2.get_string_size(w(_l1), HORIZONTAL_ALIGNMENT_LEFT, -1, _l3).x, _l4 * _l1.length())
	var _l7 := _l0.get_theme_stylebox("normal")
	return ceilf(_l6 + _l7.get_margin(SIDE_LEFT) + _l7.get_margin(SIDE_RIGHT) + 2.0)

static func _flat(_l0: Color, _l1: float) -> StyleBoxFlat:
	var _l2 := StyleBoxFlat.new()
	_l2.bg_color = _l0
	_l2.set_corner_radius_all(roundi(_l1))
	_l2.anti_aliasing = true
	return _l2

const MOTION_SCREEN := "signup"
const CROWD_BOARD_NAME := "tz-crowd-board"
const GLASS_GRAB_NAME := "tz-glass-grab"
const GLASS_TINT_NAME := "tz-glass-tint"
const MONTAGE_NAME := "tz-montage"
const SPAWN_LINKS_NAME := "tz-links"
const GLASS_HEADING_NAME := "tz-heading"
const STRAPLINE_NAME := "tz-strapline"
const PICKS_NAME := "tz-picks"
const PICK_NAME := "tz-pick"
const HERO_HALF_NAME := "tz-hero-half"
const WORK_HALF_NAME := "tz-work-half"
const HERO_FILL_NAME := "tz-hero-fill"
const DIVIDER_NAME := "tz-divider"
const FRAME_OVER_NAME := "tz-frame-over"
const GLASS_PICKS := 4
const GLASS_HALF_MAX := 420.0
const GLASS_COLUMN_MAX := 480.0
const GLASS_HERO_SHARE := 0.86
const WALL_HERO_STEP := 0.5
const WALL_BLEED := 0.5
const PICK_MAX := 96.0
const GLASS_FACE_TINT := 0.15

var _base_theme: TygaZenTheme
var _glass_theme: TygaZenTheme
var _glass := {}
var _grab: TygaZenGlassGrab.Shot
var _grab_for := Vector2i(-1, -1)
var _crowd: TygaZenCrowd
var _crowd_asked := false
var _montage: Control
var _hero: Control
var _work: Control

func first_page() -> bool:
	var _l0 := TygaZenWizardController.Step
	return ctl.step in [_l0.WELCOME, _l0.ROLL] and not ctl.edit_only and not ctl.login_only

func light_glass_on() -> bool:
	return first_page() or (_base_theme != null and _base_theme.panel.a < 0.95)

func crowd_on() -> bool:
	if not first_page() or theme.crowd_count <= 0.0:
		return false
	for _l0 in TygaZenCrowdLayout.tiers(maxf(1.0, _panel_w()), maxf(1.0, _panel_h()), theme.crowd_count):
		if int(_l0[0]) > 0:
			return true
	return false

func glass_tint_alpha() -> float:
	return float(_glass.get("alpha", 1.0))

func glass_behind() -> Array:
	return [_glass.get("dark", Color.BLACK), _glass.get("light", Color.WHITE)]

func glass_fill() -> Color:
	return _glass.get("fill", theme.panel)

func crowd_view() -> TygaZenCrowd:
	return _crowd

func grab() -> TygaZenGlassGrab.Shot:
	return _grab

func _page_theme() -> void:
	if theme != _glass_theme or _base_theme == null:
		_base_theme = theme
	theme = _base_theme
	_glass = {}
	if light_glass_on():
		_take_grab()
		_glass = TygaZenGlassGrab.light_glass(_base_theme, _src_theme if _src_theme != null else _base_theme, _grab)
		_glass_theme = _glass["theme"]
		theme = _glass_theme

var _src_theme: TygaZenTheme

func _take_grab() -> void:
	var at := Vector2i(get_viewport().get_visible_rect().size) if is_inside_tree() else Vector2i.ZERO
	if _grab_for == at and (_grab != null or not TygaZenGlassGrab.on(_base_theme)):
		return
	_grab_for = at
	_grab = null
	if not TygaZenGlassGrab.on(_base_theme):
		return
	var _l0: Image = _game_frame
	_grab = TygaZenGlassGrab.take(_l0, ceili(_panel_w() / TygaZenGlassGrab.POINTS_PER_TEXEL),
		ceili(_panel_h() / TygaZenGlassGrab.POINTS_PER_TEXEL), Color(0, 0, 0, _base_theme.dim_alpha))

var _game_frame: Image

func _grab_game_frame() -> void:
	_game_frame = null
	if DisplayServer.get_name() == "headless" or get_viewport() == null or (theme != null and not theme.glass_grab):
		return
	var _l0 := get_viewport().get_texture()
	if _l0 != null:
		var _l1 := _l0.get_image()
		if _l1 != null and not _l1.is_empty():
			_game_frame = _l1

static var _line_insets := {}

func glass_frame_insets() -> Vector4:
	if not _framed_card():
		return Vector4.ZERO
	var _l0 := theme.panel_frame.for_state(false)
	if _l0 == null:
		return Vector4.ZERO
	if _line_insets.has(_l0):
		return _line_insets[_l0]
	var _l1 := Vector4.ZERO
	var _l2 := _l0.get_image()
	if _l2 != null and not _l2.is_empty():
		if _l2.is_compressed():
			_l2.decompress()
		var w := _l2.get_width()
		var _l3 := _l2.get_height()
		var _l4 := _l2.get_used_rect()
		_l1 = Vector4(_l4.position.x, _l4.position.y, w - _l4.end.x, _l3 - _l4.end.y)
		var _l5 := func(x: int, _l6: int) -> float: return _l2.get_pixel(clampi(x, 0, w - 1), clampi(_l6, 0, _l3 - 1)).a
		var _l7 := func(at: Callable, _l8: int, _l9: float) -> float:
			var _l10 := -1
			var _l11 := -1
			for i in _l8:
				var _l12: bool = at.call(i) > 128.0 / 255.0
				if _l12 and _l10 < 0:
					_l10 = i
				if not _l12 and _l10 >= 0:
					_l11 = i - 1
					break
			if _l10 < 0:
				return _l9
			if _l11 < 0:
				_l11 = _l8 - 1
			return maxf(_l9, floorf((_l10 + _l11 + 1) * 0.5))
		var _l13 := w / 2
		var _l14 := _l3 / 2
		_l1 = Vector4(_l7.call(func(i: int) -> float: return _l5.call(i, _l14), w / 3, _l1.x),
			_l7.call(func(i: int) -> float: return _l5.call(_l13, i), _l3 / 3, _l1.y),
			_l7.call(func(i: int) -> float: return _l5.call(w - 1 - i, _l14), w / 3, _l1.z),
			_l7.call(func(i: int) -> float: return _l5.call(_l13, _l3 - 1 - i), _l3 / 3, _l1.w))
	_line_insets[_l0] = _l1
	return _l1

func _crowd_board(_l0: float) -> Control:
	var _l1 := Control.new()
	_l1.name = CROWD_BOARD_NAME
	_l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var _l2 := Panel.new()
	_l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l2.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l2.add_theme_stylebox_override("panel", _flat(Color.WHITE, _l0))
	_l2.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	_l1.add_child(_l2)
	if _grab != null and _grab.texture != null:
		var _l3 := TextureRect.new()
		_l3.name = GLASS_GRAB_NAME
		_l3.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l3.texture = _grab.texture
		_l3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_l3.stretch_mode = TextureRect.STRETCH_SCALE
		_l2.add_child(_l3)
		var _l4 := func() -> void:
			if not is_instance_valid(_l3) or not _l3.is_inside_tree() or _frame == null:
				return
			_l3.size = Vector2(_panel_w(), _panel_h())
			var _l5 := _frame.get_global_transform().affine_inverse() * _l1.get_global_rect().position
			_l3.position = -_l5.round()
		_l1.resized.connect(_l4)
		_l1.item_rect_changed.connect(_l4)
	var _l6 := ColorRect.new()
	_l6.name = GLASS_TINT_NAME
	_l6.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l6.color = Color(1, 1, 1, glass_tint_alpha())
	_l6.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l2.add_child(_l6)
	return _l1

func _add_crowd(_l0: Control) -> void:
	if not crowd_on():
		return
	var _l1 := config.title_slug if config != null else ""
	var _l2: TygaZenSession.PlayerRef = session.current() if session != null else null
	var _l3 := _l2.persona_key if _l2 != null else ""
	var _l4 := _l2.handle if _l2 != null else ""
	if _crowd == null or not is_instance_valid(_crowd):
		_crowd = TygaZenCrowd.new()
		_crowd.use(theme.crowd_count, theme.crowd_dim, TygaZenMotion.reduced(theme))
		_crowd.show_faces(TygaZenCrowd.initial(_l1, _l3, _l4))
	else:
		_crowd.use(theme.crowd_count, theme.crowd_dim, TygaZenMotion.reduced(theme))
	if _crowd.get_parent() != null:
		_crowd.get_parent().remove_child(_crowd)
	_l0.add_child(_crowd)
	_l0.move_child(_crowd, 0)
	if not _crowd_asked and config != null and client != null and is_inside_tree():
		_crowd_asked = true
		_fresh_crowd(_l1, _l3, _l4)

func _fresh_crowd(_l0: String, _l1: String, _l2: String) -> void:
	var _l3 := TygaZenRoster.new(config, self)
	await TygaZenCrowd.fresh(self, _l3, _l0, _l1, _l2)

static var _opaque_bounds := {}

static func opaque_bounds(_l0: Texture2D) -> Rect2:
	if _l0 == null:
		return Rect2(0, 0, 1, 1)
	if _opaque_bounds.has(_l0):
		return _opaque_bounds[_l0]
	var _l1 := Rect2(0, 0, 1, 1)
	var _l2 := _l0.get_image()
	if _l2 != null and not _l2.is_empty():
		if _l2.is_compressed():
			_l2.decompress()
		var w := _l2.get_width()
		var _l3 := _l2.get_height()
		var _l4 := w
		var _l5 := _l3
		var _l6 := -1
		var _l7 := -1
		for _l8 in _l3:
			for x in w:
				if _l2.get_pixel(x, _l8).a > 0.1:
					_l4 = mini(_l4, x)
					_l6 = maxi(_l6, x)
					_l5 = mini(_l5, _l8)
					_l7 = maxi(_l7, _l8)
		if _l6 >= _l4:
			_l1 = Rect2(float(_l4) / w, float(_l5) / _l3, float(_l6 - _l4 + 1) / w, float(_l7 - _l5 + 1) / _l3)
	_opaque_bounds[_l0] = _l1
	return _l1

func _glass_gutter() -> float:
	return S1 if _land and _compact else S4

func _build_glass_page() -> TygaZenCandyButton:
	var _l0 := _glass_gutter()
	var _l1 := theme.shadow_offset
	var _l2 := floorf(_panel_w() - _insets.x - _insets.z - 2.0 * _l0 - _l1)
	var _l3 := floorf(_panel_h() - _insets.y - _insets.w - 2.0 * _l0 - _l1)
	var _l4 := MarginContainer.new()
	_l4.name = "tz-root"
	_l4.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l4.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_face_shift = Vector2(_l1, _l1) * 0.5
	_l4.add_theme_constant_override("margin_left", roundi(_insets.x + _l0 + _face_shift.x))
	_l4.add_theme_constant_override("margin_top", roundi(_insets.y + _l0 + _face_shift.y))
	_l4.add_theme_constant_override("margin_right", roundi(_insets.z + _l0 - _face_shift.x))
	_l4.add_theme_constant_override("margin_bottom", roundi(_insets.w + _l0 - _face_shift.y))
	_frame.add_child(_l4)
	_root_margin = _l4
	_base_top = _insets.y + _l0
	_base_foot = _insets.w + _l0
	var _l5 := CenterContainer.new()
	_l5.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l4.add_child(_l5)

	var _l6 := Control.new()
	_l6.name = "tz-shadow"
	_l6.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l5.add_child(_l6)
	_card_box = _l6
	_card = PanelContainer.new()
	_card.name = CARD_NAME
	var _l7 := _flat(Color(0, 0, 0, 0), theme.panel_radius)
	_l7.set_border_width_all(1)
	_l7.border_color = theme.panel_stroke
	_card.add_theme_stylebox_override("panel", _l7)
	var _l8 := TygaZenThemeSlot.apply(_card, theme.panel_frame, false)
	var _l9 := theme.panel_frame
	var _l10 := _pad()
	var _l11 := _l10 + (float(_l9.border_left) if _l8 else 0.0)
	var _l12 := _l10 + (float(_l9.border_right) if _l8 else 0.0)
	var _l13 := _l10 + (float(_l9.border_top) if _l8 else 0.0)
	var _l14 := _l10 + (float(_l9.border_bottom) if _l8 else 0.0)
	var _l15 := 0.0 if _l8 else 1.0
	var _l16: StyleBox = _card.get_theme_stylebox("panel")
	for _l17 in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		_l16.set_content_margin(_l17, 0.0)
	_card.clip_contents = true
	var _l18 := _l11 + _l12 + 2.0 * _l15
	var _l19 := _l13 + _l14 + 2.0 * _l15
	var _l20 := _l3 - _l19

	var _l21 := floorf(minf(minf((_l2 - _l18 - COL_GAP) * 0.5, GLASS_HALF_MAX), _l20 * 1.2)) if _land \
		else floorf(minf(_l2 - _l18, GLASS_COLUMN_MAX))
	var _l22 := w("Become a " + theme.brand)
	var _l23 := theme.welcome_subtitle
	var _l24 := float(_rs(TR.TITLE))
	var _l25 := float(_rs(TR.BODY))
	var _l26 := (34.0 if _tier == TT.PHONE else (42.0 if _tier == TT.TABLET else 52.0)) * 0.9 / 0.72
	_l24 = maxf(_l24, floorf(minf(_l26, 2.0 * _l21 / maxf(1.0, _l22.length() * 0.62))))
	var _l27 := maxf(1.0, ceilf(_l22.length() * 0.68 * _l24 / _l21)) * _l24 * 1.15
	var _l28 := 0.0 if _l23.is_empty() else S1 + maxf(1.0, ceilf(_l23.length() * 0.55 * _l25 / _l21)) * _l25 * 1.3
	var _l29 := S2 if _compact else S4
	var _l30 := _l29 + _pill_h() + maxf(1.0, _l1) + S2 + MIN_HIT
	var _l31 := floorf(minf(PICK_MAX, (_l21 - (GLASS_PICKS - 1) * S2) / GLASS_PICKS))
	if _land:
		_l31 = minf(_l31, floorf(_l20 - _l27 - _l28 - _l29 - _l30 - S2))
	_l31 = maxf(MIN_HIT, _l31)
	var _l32 := _l27 + _l28 + _l29 + _l31 + _l30
	var _l33 := _l21
	var _l34 := minf(_l21, _l20) if _land else floorf(clampf(_l20 - _l32 - S3 - S2, 2.0 * MIN_HIT, _l21))
	var _l35 := (2.0 * _l21 + COL_GAP + _l18) if _land else (_l21 + _l18)
	_card.custom_minimum_size = Vector2(_l35, 0)

	var _l36 := 0.0
	var _l37 := 0.0
	var _l38 := 0.0
	var _l39 := 0.0
	if _l8 and _l9.texture != null:
		var _l40 := opaque_bounds(_l9.texture)
		var _l41 := _l9.texture.get_size()
		_l36 = floorf(_l40.position.x * _l41.x)
		_l37 = floorf(_l40.position.y * _l41.y)
		_l38 = floorf((1.0 - _l40.end.x) * _l41.x)
		_l39 = floorf((1.0 - _l40.end.y) * _l41.y)

	var _l42 := maxf(0.0, theme.panel_radius - _l15)
	var _l43 := Panel.new()
	_l43.name = MONTAGE_NAME
	_l43.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var _l44 := _flat(Color.WHITE, 0.0)
	if _land:
		_l44.corner_radius_top_left = roundi(_l42)
		_l44.corner_radius_bottom_left = roundi(_l42)
	else:
		_l44.corner_radius_top_left = roundi(_l42)
		_l44.corner_radius_top_right = roundi(_l42)
	_l43.add_theme_stylebox_override("panel", _l44)
	_l43.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	_montage = _l43
	var _l45 := Control.new()
	_l45.name = "tz-wall"
	_l45.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l45.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l43.add_child(_l45)
	_add_crowd(_l45)
	var _l46 := floorf(GLASS_HERO_SHARE * minf(_l33, _l34))
	var _l47 := Control.new()
	_l47.name = PREVIEW_NAME
	_l47.set_meta(PLAYER_META, true)
	_l47.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l43.add_child(_l47)
	_hero = _l47
	var _l48 := func(s: float) -> void:
		for c in _l47.get_children():
			_l47.remove_child(c)
			c.queue_free()
		_l47.size = Vector2(s, s)
		var _l49: Control = _framed(_face_texture(), s, false)
		_l49.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if TygaZenThemeSlot.is_set(theme.avatar_frame):
			var _l50 := theme.avatar_frame.inner_window
			var _l51 := Panel.new()
			_l51.name = HERO_FILL_NAME
			_l51.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_l51.position = Vector2(_l50.position.x * s, _l50.position.y * s)
			_l51.size = Vector2(_l50.size.x * s, _l50.size.y * s)
			_l51.add_theme_stylebox_override("panel", _flat(glass_fill(), 0.5 * minf(_l50.size.x, _l50.size.y) * s))
			_l47.add_child(_l51)
		_l47.add_child(_l49)
	_l48.call(_l46)
	if _crowd != null:
		_crowd.glass(GLASS_FACE_TINT, glass_fill())

	var _l52 := FX.make(false, WORK_HALF_NAME)
	_l52.justify = FX.Justify.CENTER
	_l52.custom_minimum_size.x = _l21
	_work = _l52
	var _l53 := _heading("Become a " + theme.brand, TR.TITLE)
	_l53.name = GLASS_HEADING_NAME
	_l53.label_settings.font_size = roundi(_l24)
	_l53.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l52.add_child(_l53)
	if title_look_on():
		_title_look(_l53, _l24)
	if not _l23.is_empty():
		var _l54 := _balanced(_hint(_l23))
		_l54.name = STRAPLINE_NAME
		_l52.add_child(_l54)
	var _l55 := HBoxContainer.new()
	_l55.name = PICKS_NAME
	_l55.alignment = BoxContainer.ALIGNMENT_CENTER
	_l55.add_theme_constant_override("separation", roundi(S2))
	FX.margin_top(_l55, _l29)
	var _l56 := []
	for i in ctl.deal.size():
		if _l56.size() >= GLASS_PICKS:
			break
		_l56.append(i)
	if ctl.deal_index >= GLASS_PICKS and ctl.deal_index < ctl.deal.size() and not _l56.is_empty():
		_l56[_l56.size() - 1] = ctl.deal_index
	for _l57 in _l56:
		var c := _cell(_thumb(ctl.deal[_l57]), _l57 == ctl.deal_index, ctl.pick_deal.bind(_l57), _l31)
		c.name = PICK_NAME
		for _l54 in ["normal", "hover", "pressed", "focus"]:
			var _l58 := c.get_theme_stylebox(_l54) as StyleBoxFlat
			if _l58 != null:
				_l58.bg_color = Color(0, 0, 0, 0)
		_l55.add_child(c)
	_l52.add_child(_l55)
	var _l59 := _button("Reroll", ctl.reroll, false)
	var _l60 := _button("That's me", ctl.this_is_me, true)
	_pills = FX.make(true, PILLS_NAME)
	FX.margin_top(_pills, _l29)
	_pills.add_child(_l59)
	_pills.add_child(_l60)
	_layout_pills(_l59, _l60, true, _l21)
	_pill_pair = [_l59, _l60]
	_pill_row = true
	_pill_host_w = _l21
	_l52.add_child(_pills)
	if not ctl.error.is_empty():
		var _l61 := _text(ctl.error, TR.BODY, theme.field_error, true)
		_l61.name = ERROR_NAME
		_l61.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		FX.margin_top(_l61, S2)
		_l52.add_child(_l61)
	var _l62 := HFlowContainer.new()
	_l62.name = SPAWN_LINKS_NAME
	quiet_row(_l62)
	_l62.add_child(_link("Not now", back_pressed))
	_l62.add_child(_link("Log in", ctl.start_login.bind(false)))
	FX.margin_top(_l62, S2)
	_l52.add_child(_l62)

	var _l63 := theme.panel_stroke
	if _land:
		var _l64 := HBoxContainer.new()
		_l64.name = "tz-cols"
		_l64.add_theme_constant_override("separation", 0)
		_l43.custom_minimum_size = Vector2(_l21 + _l11 + (COL_GAP - 1.0) * 0.0, _l34)
		_l43.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var _l65 := Control.new()
		_l65.name = HERO_HALF_NAME
		_l65.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l65.custom_minimum_size = Vector2(_l21 + _l11 - _l36, _l34)
		_l65.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_l43.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_l43.offset_left = _l36
		_l43.offset_top = _l37
		_l43.offset_bottom = -_l39
		_l65.add_child(_l43)
		_l64.add_child(_l65)
		var _l66 := ColorRect.new()
		_l66.name = DIVIDER_NAME
		_l66.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l66.color = _l63
		_l66.custom_minimum_size = Vector2(1, 0)
		_l64.add_child(_l66)
		var _l67 := MarginContainer.new()
		_l67.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l67.add_theme_constant_override("margin_left", roundi(COL_GAP - 1.0))
		_l67.add_theme_constant_override("margin_right", roundi(_l12))
		_l67.add_theme_constant_override("margin_top", roundi(_l13))
		_l67.add_theme_constant_override("margin_bottom", roundi(_l14))
		_l67.add_child(_l52)
		_l64.add_child(_l67)
		_card.add_child(_l64)
		_card.custom_minimum_size.y = minf(_l3, maxf(_l34 + _l13 + _l14, 0.0))
	else:
		var _l68 := VBoxContainer.new()
		_l68.name = "tz-cols"
		_l68.add_theme_constant_override("separation", 0)
		var _l69 := Control.new()
		_l69.name = HERO_HALF_NAME
		_l69.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l69.custom_minimum_size = Vector2(0, _l34 + _l13 - _l37)
		_l43.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_l43.offset_left = _l36
		_l43.offset_top = _l37
		_l43.offset_right = -_l38
		_l69.add_child(_l43)
		_l68.add_child(_l69)
		var _l66 := ColorRect.new()
		_l66.name = DIVIDER_NAME
		_l66.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l66.color = _l63
		_l66.custom_minimum_size = Vector2(0, 1)
		_l68.add_child(_l66)
		var _l67 := MarginContainer.new()
		_l67.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l67.add_theme_constant_override("margin_left", roundi(_l11))
		_l67.add_theme_constant_override("margin_right", roundi(_l12))
		_l67.add_theme_constant_override("margin_top", roundi(S3))
		_l67.add_theme_constant_override("margin_bottom", roundi(_l14))
		_l52.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_l67.add_child(_l52)
		_l68.add_child(_l67)
		_card.add_child(_l68)
	if _l8:
		var _l70 := Panel.new()
		_l70.name = FRAME_OVER_NAME
		_l70.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l70.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		TygaZenThemeSlot.apply(_l70, theme.panel_frame, false)
		_card.add_child(_l70)

	var _l71 := glass_frame_insets()
	var _l72 := _crowd_board(maxf(0.0, theme.panel_radius - minf(_l71.x, _l71.y)) if _l71 != Vector4.ZERO else theme.panel_radius)
	_l6.add_child(_l72)
	_l6.add_child(_card)
	var _l73 := func() -> void:
		if not is_instance_valid(_card) or not is_instance_valid(_l6):
			return
		var _l74 := _card.get_combined_minimum_size()
		_l74.y = minf(_l74.y, _l3)
		_card.size = _l74
		_card.position = Vector2.ZERO
		_l72.position = Vector2(_l71.x, _l71.y)
		_l72.size = Vector2(maxf(0.0, _l74.x - _l71.x - _l71.z), maxf(0.0, _l74.y - _l71.y - _l71.w))
		_l6.custom_minimum_size = _l74 + Vector2(_l1, _l1)
	_card.minimum_size_changed.connect(_l73)
	_l73.call()

	var _l75 := func() -> void:
		if not is_instance_valid(_l43) or _l43.size.x < 1.0:
			return
		var _l76 := _l43.size
		var _l77 := TygaZenCrowdLayout.tiers(_l76.x, _l76.y, theme.crowd_count)
		var _l61 := roundf(WALL_BLEED * (int(_l77[_l77.size() - 1][1]) if _l77.size() > 0 else 32))
		_l45.offset_left = -_l61
		_l45.offset_top = -_l61
		_l45.offset_right = _l61
		_l45.offset_bottom = _l61
		if _crowd != null and is_instance_valid(_crowd):
			_crowd.edge(_l61 + _l76.x if _land else _l61 + _l76.y, _land)
		var _l78 := _l76.x - (_l11 - _l36) - (0.0 if _land else (_l12 - _l38))
		var _l79 := _l76.y - (_l13 - _l37) - ((_l14 - _l39) if _land else 0.0)
		var _l80 := minf(_l76.x, _l76.y)
		var s := floorf(lerpf(GLASS_HERO_SHARE * minf(_l78, _l79), _l80, WALL_HERO_STEP))
		if s >= MIN_HIT and absf(s - _l47.size.x) > 0.5:
			_l48.call(s)
		_l47.position = ((_l76 - _l47.size) * 0.5).floor()
		if _crowd != null and is_instance_valid(_crowd):
			_crowd.pop_from(Vector2(_l61, _l61) + _l47.position + _l47.size * 0.5)
	_l43.resized.connect(_l75)
	return _l60

var _last_title := ""

static func title_look_on() -> bool:
	return TygaZenTheme.default_title_font() != null

func _title_look(_l0: Label, _l1: float) -> void:
	var _l2: Font = theme.heading_font if theme.heading_font != null else TygaZenTheme.default_title_font()
	if _l2 == null:
		return
	_l0.label_settings.font = _font(_l2, false, 1.0)
	_l0.label_settings.font_size = roundi(_l1)
	_l0.label_settings.line_spacing = TygaZenTheme.line_height(TR.TITLE) * _l0.label_settings.font_size - _l0.label_settings.font.get_height(_l0.label_settings.font_size)
	_l0.label_settings.font_color = TygaZenTitleGlyphs.MID
	_l0.label_settings.outline_size = 0
	_l0.label_settings.shadow_size = 0
	_l0.label_settings.shadow_color = Color(0, 0, 0, 0)
	_l0.set_meta(TygaZenTitleGlyphs.LOOK_META, true)
	if _l0.has_meta(&"tz_ref_y"):
		_l0.custom_minimum_size.y = float(_l0.get_meta(&"tz_ref_base", 0.0))
		_l0.remove_meta(&"tz_ref_y")
	var _l3 := TygaZenTitleGlyphs.attach(_l0)
	if not TygaZenMotion.reduced(theme) and _l0.text != _last_title:
		_last_title = _l0.text
		_l3.pop(TygaZenMotion.now_ms())

static var page_motion := true

var _opened := false
var _open_at := -1.0
var _close_at := -1.0
var _built_step := -1
var _step_at := -1.0
var _step_fading := false
var _card_moving := false
var _burst: TygaZenMotion.Burst
var _burst_state := 0
var _gone := false

func _after_build(_l0: Control) -> void:
	var _l1 := TygaZenMotion.now_ms()
	if not _opened:
		_opened = true
		_open_at = _l1 if page_motion else -1.0
		TygaZenMotion.raise_open(MOTION_SCREEN)
	elif _built_step >= 0 and _built_step != ctl.step and page_motion:
		_step_at = _l1
		_step_fading = true
	_built_step = ctl.step
	if _burst != null:
		_burst.attach(_frame)
	if ctl.step == TygaZenWizardController.Step.DONE and _burst_state < 2 and _l0 != null and not ctl.logging_in \
			and not ctl.edit_only:
		_burst_state = 1
		var _l2 := _l0
		var _l3 := func() -> void:
			if _burst_state == 1 and is_instance_valid(_l2) and _l2.is_inside_tree():
				_start_burst(_l2)
		_l2.resized.connect(_l3, CONNECT_ONE_SHOT | CONNECT_DEFERRED)
	_apply_motion()

func _start_burst(_l0: Control) -> void:
	_burst_state = 2
	var _l1: Control = _l0.candy if _l0 is TygaZenCandyButton and (_l0 as TygaZenCandyButton).candy != null else _l0
	TygaZenMotion.raise_success(MOTION_SCREEN, _l1.get_global_rect())
	if theme.burst != TygaZenTheme.BURST_DEFAULT or TygaZenMotion.reduced(theme):
		return
	var at := _step_at + TygaZenMotion.dur(TygaZenMotion.STEP_MS, theme) if _step_fading else TygaZenMotion.now_ms()
	var c := _l1.get_global_rect().get_center()
	var _l2 := _frame.get_global_transform().affine_inverse() * c
	_burst = TygaZenMotion.Burst.new(_l2, theme, at)
	_burst.attach(_frame)
	_burst.tick()

func _close_page() -> bool:
	if not page_motion or not is_inside_tree() or _card_box == null or TygaZenMotion.dur(TygaZenMotion.CLOSE_MS, theme) <= 0.0:
		TygaZenMotion.raise_close(MOTION_SCREEN)
		return false
	TygaZenMotion.raise_close(MOTION_SCREEN)
	_close_at = TygaZenMotion.now_ms()
	_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.propagate_call("set_mouse_filter", [Control.MOUSE_FILTER_IGNORE])
	_apply_motion()
	return true

func _apply_motion() -> void:
	if _gone or _card_box == null or not is_instance_valid(_card_box):
		return
	var _l0 := TygaZenMotion.reduced(theme)
	var _l1 := TygaZenMotion.now_ms()
	var _l2 := Vector2.ONE
	var _l3 := false
	if _close_at >= 0.0:
		var _l4 := _l1 - _close_at
		_l2 = TygaZenMotion.close(_l4, theme, _l0)
		_l3 = true
		if _l4 >= TygaZenMotion.dur(TygaZenMotion.CLOSE_MS, theme):
			_gone = true
			_l2.y = 0.0
			queue_free()
	elif _open_at >= 0.0:
		var _l4 := _l1 - _open_at
		_l2 = TygaZenMotion.open(_l4, theme, _l0)
		_l3 = true
		if _l4 >= TygaZenMotion.dur(TygaZenMotion.OPEN_MS, theme):
			_open_at = -1.0
			_l3 = false
	if _l3 or _card_moving:
		var s := _l2.x if _l3 else 1.0
		var _l5 := _l2.y if _l3 else 1.0
		_card_box.pivot_offset = _card_box.size * 0.5
		_card_box.scale = Vector2(s, s)
		_card_box.modulate.a = _l5
		var _l6 := Color(0, 0, 0, theme.dim_alpha) if theme.dim_over_game else theme.background
		_backdrop.color = Color(_l6.r, _l6.g, _l6.b, _l6.a * _l5)
		if _crowd != null and is_instance_valid(_crowd):
			_crowd.modulate.a = _l5 if _l3 and _close_at >= 0.0 else 1.0
		_card_moving = _l3
	if _step_fading and _card != null and _close_at < 0.0:
		var _l4 := _l1 - _step_at
		var _l7 := TygaZenMotion.step(_l4, theme)
		var _l8 := _l4 >= TygaZenMotion.dur(TygaZenMotion.STEP_MS, theme)
		for c in _card.get_children():
			if c is CanvasItem:
				(c as CanvasItem).modulate.a = 1.0 if _l8 else _l7
		if _l8:
			_step_fading = false
			_step_at = -1.0
	if _burst != null:
		_burst.tick()
		if _burst.over:
			_burst = null

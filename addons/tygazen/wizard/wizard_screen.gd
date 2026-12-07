class_name TygaZenWizardScreen
extends CanvasLayer

const CARD_W := 620.0
const CARD_H := 640.0
const PAD := 14.0
const COL_GAP := 10.0
const GUTTER := 16.0
const BACK_H := 32.0
const BACK_GAP := 12.0
const BACK_TOP := 8.0
const MY_FACE_FILE := "user://tygazen/myface.json"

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

var _backdrop: ColorRect
var _frame: Control
var _card: Control
var _left: VBoxContainer
var _right: VBoxContainer
var _grid: ScrollContainer
var _grid_cells: GridContainer
var _board_host: Control
var _thumbs: Dictionary = {}
var _land := false
var _k := 1.0
var _last_viewport := Vector2i.ZERO
var _last_safe := Rect2()
var safe_area_override := Rect2()
var _country_open := false
var _pending := 0
var _check_loading := false
var _poll_running := false
var _ticking := false
var _closed := false
var _sfx: AudioStreamPlayer
var _handle_field: LineEdit
var _handle_hint: Label
var _handle_primary: Control
var _refused_for := ""
var handoff: Callable

static func open(_l0: Node, _l1: TygaZenTheme, _l2: TygaZenGameCenterClient, _l3: TygaZenGameCenterConfig,
		p_session: TygaZenSession, p_on_done: Callable, edit: TygaZenPixelConfig = null) -> TygaZenWizardScreen:
	var _l4 := TygaZenWizardScreen.new()
	_l4.name = "TygaZenSignup"
	_l4.layer = 100
	_l4.theme = _l1 if _l1 != null else TygaZenTheme.default_theme()
	_l4.client = _l2
	_l4.config = _l3
	_l4.session = p_session
	_l4.on_done = p_on_done
	_l4.ctl = TygaZenWizardController.new()
	if edit != null:
		_l4.ctl.start_edit(edit)
	_l0.add_child(_l4)
	return _l4

static func open_login(_l0: Node, _l1: TygaZenTheme, _l2: TygaZenGameCenterClient, _l3: TygaZenGameCenterConfig,
		p_session: TygaZenSession, p_on_done: Callable) -> TygaZenWizardScreen:
	var _l4 := open(_l0, _l1, _l2, _l3, p_session, p_on_done)
	_l4.ctl.start_login(true)
	return _l4

static func open_resume(_l0: Node, _l1: TygaZenTheme, _l2: TygaZenGameCenterClient, _l3: TygaZenGameCenterConfig,
		p_session: TygaZenSession, p_on_done: Callable, r: Dictionary) -> TygaZenWizardScreen:
	var _l4 := open(_l0, _l1, _l2, _l3, p_session, p_on_done)
	_l4.ctl.resume_inbox(bool(r["login"]), str(r["email"]), str(r["poll"]), str(r["sentTo"]))
	return _l4

func _ready() -> void:
	ctl.changed.connect(_rebuild)
	_sfx = AudioStreamPlayer.new()
	_sfx.name = "TygaZenSfx"
	_sfx.bus = theme.sound_bus
	add_child(_sfx)
	get_tree().node_added.connect(_on_node_added)
	_backdrop = ColorRect.new()
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_backdrop)
	_frame = Control.new()
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_frame)
	get_viewport().size_changed.connect(_on_viewport_changed)
	_fit_scale()
	_rebuild()

func _on_viewport_changed() -> void:
	_fit_scale()
	_rebuild()

func _process(_l0: float) -> void:
	if _closed or _frame == null:
		return
	if safe_area() != _last_safe:
		_fit_scale()
		_rebuild()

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
	var _l3 := _l0.size / _l1
	_l2.position -= Vector2(DisplayServer.window_get_position())
	var _l4 := Rect2(_l2.position * _l3, _l2.size * _l3).intersection(_l0)
	return _l4 if _l4.has_area() else _l0

func _fit_scale() -> bool:
	var _l0 := safe_area()
	_last_safe = _l0
	var _l1 := _l0.size
	var _l2 := _l1.x > _l1.y
	var _l3 := Vector2(1280, 800) if _l2 else Vector2(390, 844)
	var _l4: float
	if _l2:
		_l4 = minf(_l1.y / _l3.y, _l1.x / (CARD_W + 2.0 * GUTTER))
	else:
		_l4 = pow(2.0, lerpf(log(_l1.x / _l3.x) / log(2.0), log(_l1.y / _l3.y) / log(2.0), 0.5))
		_l4 = minf(_l4, _l1.x / _l3.x)
	var _l5 := _l2 != _land
	_land = _l2
	_k = 1.45 if _land else 1.0
	_frame.size = (_l1 / _l4).floor()
	_frame.scale = Vector2(_l4, _l4)
	_frame.position = _l0.position + (_l1 - _frame.size * _l4) * 0.5
	return _l5

func _inner_w() -> float:
	return (CARD_W if _land else _frame.size.x - 2.0 * GUTTER - maxf(theme.shadow_offset, 0.0)) - 2.0 * PAD - 2.0 * theme.panel_stroke_width

func _frame_inset_w() -> float:
	var _l0 := theme.panel_frame
	return float(_l0.border_left + _l0.border_right) if _l0 != null and _l0.texture != null else 0.0

func _left_w() -> float:
	return floorf(_inner_w() * 0.40) if _land else _inner_w()

func _right_w() -> float:
	return _inner_w() - _left_w() - COL_GAP if _land else _inner_w()

func _on_node_added(_l0: Node) -> void:
	if _l0 is BaseButton and is_ancestor_of(_l0) and not _l0.button_down.is_connected(_on_press):
		_l0.button_down.connect(_on_press)

func _on_press() -> void:
	play_sound(theme.click)

func play_sound(_l0: AudioStream) -> void:
	if _l0 == null or _sfx == null:
		return
	_sfx.stream = _l0
	_sfx.volume_db = linear_to_db(maxf(theme.sound_volume, 0.0001))
	_sfx.play()
	sound_played.emit(_l0)

func w(_l0: String) -> String:
	return theme.word(_l0)

func _rebuild() -> void:
	if _closed or _frame == null:
		return
	_handle_field = null
	_handle_hint = null
	_handle_primary = null
	if _body_preview != null and _body_preview.get_parent() != null:
		_body_preview.get_parent().remove_child(_body_preview)
	if not _shows_body() and _body_preview != null:
		_body_preview.queue_free()
		_body_preview = null
	for _l0 in _frame.get_children():
		_frame.remove_child(_l0)
		_l0.queue_free()
	_grid = null
	_board_host = null
	_backdrop.color = Color(0, 0, 0, theme.dim_alpha) if theme.dim_over_game else theme.background

	var _l1 := Panel.new()
	_l1.add_theme_stylebox_override("panel", _flat(theme.panel_shadow, theme.panel_radius))
	_card = Panel.new()
	var _l2 := _flat(theme.panel, theme.panel_radius)
	_l2.set_border_width_all(roundi(theme.panel_stroke_width))
	_l2.border_color = theme.panel_stroke
	_card.add_theme_stylebox_override("panel", _l2)
	var _l3 := TygaZenThemeSlot.apply(_card, theme.panel_frame, false)
	_card.clip_contents = true
	var _l4 := _frame.size
	if _land:
		_l1.size = Vector2(CARD_W, CARD_H)
		_l1.position = ((_l4 - _l1.size) * 0.5).floor()
	else:
		var _l5 := maxf(theme.shadow_offset, 0.0)
		var _l6 := BACK_TOP + BACK_H + BACK_GAP
		_l1.position = Vector2(GUTTER + _l5, _l6 + _l5)
		_l1.size = Vector2(_l4.x - 2.0 * GUTTER - _l5, _l4.y - _l6 - _l5 - 10)
	_card.size = _l1.size
	_card.position = Vector2(-theme.shadow_offset, -theme.shadow_offset)
	_l1.add_child(_card)
	_frame.add_child(_l1)

	var _l7 := VBoxContainer.new()
	_l7.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l7.offset_left = PAD + (theme.panel_frame.border_left if _l3 else 0)
	_l7.offset_top = PAD + (theme.panel_frame.border_top if _l3 else 0)
	_l7.offset_right = -PAD - (theme.panel_frame.border_right if _l3 else 0)
	_l7.offset_bottom = -PAD - (theme.panel_frame.border_bottom if _l3 else 0)
	_l7.add_theme_constant_override("separation", 0)
	_card.add_child(_l7)

	var _l8 := TygaZenCandyButton.make("Back", theme, true, _land, _k, roundi(11 * _k), 34.0 if _land else BACK_H)
	_l8.name = "Back"
	_l8.position = Vector2(16, 12) if _land else Vector2(GUTTER, BACK_TOP)
	_l8.size = Vector2(112 if _land else 88, _l8.custom_minimum_size.y)
	_l8.pressed.connect(_back_pressed)
	_frame.add_child(_l8)

	var _l9 := _heading(_title(), roundi(14 * _k), 3.0 * _k)
	_l9.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l9.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_l9.custom_minimum_size = Vector2(0, 30 * _k)
	_l7.add_child(_l9)

	var _l10: BoxContainer = HBoxContainer.new() if _land else VBoxContainer.new()
	_l10.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_l10.add_theme_constant_override("separation", roundi(COL_GAP) if _land else 0)
	_left = VBoxContainer.new()
	_left.add_theme_constant_override("separation", 0)
	_right = VBoxContainer.new()
	_right.add_theme_constant_override("separation", 0)
	_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if _land:
		_left.custom_minimum_size = Vector2(_left_w(), 0)
		_left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_l10.add_child(_left)
	_l10.add_child(_right)
	_l7.add_child(_l10)

	var _l11: Array = [null, null]
	match ctl.step:
		TygaZenWizardController.Step.WELCOME, TygaZenWizardController.Step.ROLL:
			_build_spawn(_l11)
		TygaZenWizardController.Step.CUSTOMISE:
			_build_customise(_l11)
		TygaZenWizardController.Step.HANDLE, TygaZenWizardController.Step.BOARD:
			_build_handle(_l11)
		TygaZenWizardController.Step.CLAIM:
			_build_claim(_l11)
		TygaZenWizardController.Step.INBOX:
			_build_inbox(_l11)
		TygaZenWizardController.Step.DONE:
			_build_done(_l11)
		TygaZenWizardController.Step.CODE:
			_build_code(_l11)
		TygaZenWizardController.Step.BODY:
			_build_body(_l11)
		TygaZenWizardController.Step.REVEAL:
			_build_reveal(_l11)
		TygaZenWizardController.Step.LOGIN:
			_build_login(_l11)
	if not ctl.error.is_empty() and ctl.step != TygaZenWizardController.Step.HANDLE:
		var _l12 := _text(ctl.error, roundi(11 * _k), Color(1.0, 0.45, 0.45), true, null, 0.0, true)
		_right.add_child(_margin(_l12, 4, 0))

	var _l13: BoxContainer = VBoxContainer.new() if _land else HBoxContainer.new()
	_l13.add_theme_constant_override("separation", 6 if _land else 8)
	for _l14 in _l11:
		if _l14 != null:
			_l13.add_child(_l14)
	if _land:
		var _l15 := Control.new()
		_l15.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_left.add_child(_l15)
		_left.add_child(_l13)
	else:
		_l7.add_child(_margin(_l13, 8, 0))

func _title() -> String:
	match ctl.step:
		TygaZenWizardController.Step.CUSTOMISE:
			return "Make it yours"
		TygaZenWizardController.Step.HANDLE, TygaZenWizardController.Step.BOARD:
			return "Pick your handle"
		TygaZenWizardController.Step.CLAIM:
			return "Claim your player"
		TygaZenWizardController.Step.INBOX:
			return "Check your email"
		TygaZenWizardController.Step.DONE:
			return "You're a " + theme.brand.to_lower() + " now."
		TygaZenWizardController.Step.CODE:
			return "Enter your code"
		TygaZenWizardController.Step.BODY:
			return "Pick your look"
		TygaZenWizardController.Step.REVEAL:
			return "Meet your " + theme.brand
		TygaZenWizardController.Step.LOGIN:
			return "Welcome back"
	return "Spawn your player"

func _back_pressed() -> void:
	var _l0 := TygaZenWizardController.Step
	if ctl.step == _l0.REVEAL:
		ctl.reveal_done()
	elif ctl.step == _l0.ROLL or ctl.step == _l0.WELCOME or ctl.step == _l0.DONE or ctl.step == _l0.CODE or (ctl.edit_only and ctl.step == _l0.CUSTOMISE) \
			or (ctl.login_only and ctl.step == _l0.LOGIN):
		_finish(session.current() if ctl.step == _l0.DONE else null)
	else:
		ctl.back()

func _build_spawn(_l0: Array) -> void:
	_left.add_child(_preview(_left_w() * 0.88 if _land else 150.0))
	_left.add_child(_label("Become a " + theme.brand, true))
	if not theme.welcome_subtitle.is_empty():
		_left.add_child(_hint(theme.welcome_subtitle))
	_left.add_child(_hint("Roll until it looks like you. Nothing is saved yet."))
	var _l1 := _grid_box(3)
	for _l2 in range(ctl.deal.size()):
		_l1["content"].add_child(_cell(_thumb(ctl.deal[_l2]), _l2 == ctl.deal_index, ctl.pick_deal.bind(_l2), _l1["cell"]))
	_right.add_child(_l1["view"])
	_right.add_child(_link("Already a player? Log in", ctl.start_login.bind(false)))
	_l0[0] = _button("Reroll", ctl.reroll, false)
	_l0[1] = _button("That's me", ctl.this_is_me, true)

func _build_customise(_l0: Array) -> void:
	_left.add_child(_face_or_body(_left_w() * 0.88 if _land else 140.0))
	_left.add_child(_view_toggle())
	if _land:
		_left.add_child(_label(TygaZenWizardController.tab_label(ctl.tab)))
		_left.add_child(_hint("Skin, hair, eyes, mouth, clothes, beard, hat, glasses, extras."))
	var _l1 := HFlowContainer.new()
	_l1.add_theme_constant_override("h_separation", 4)
	_l1.add_theme_constant_override("v_separation", 4)
	for _l2 in TygaZenWizardController.TABS:
		_l1.add_child(_chip(TygaZenWizardController.tab_label(_l2), _l2 == ctl.tab, ctl.select_tab.bind(_l2)))
	_right.add_child(_margin(_l1, 0, 4))

	var _l3 := TygaZenWizardController.tab_options(ctl.tab)
	var _l4 := TygaZenWizardController.tab_colors(ctl.tab)
	if _l3.size() > 0:
		var _l5 := TygaZenWizardController.nullable(ctl.tab)
		var _l6 := _grid_box(4)
		var _l7 := ctl.current_part(ctl.tab)
		if _l5:
			var _l8 := ctl.config.clone()
			_l8.set_part_off(ctl.tab)
			var _l9 := _cell(_thumb(_l8), _l7.is_empty(), ctl.set_part.bind(ctl.tab, ""), _l6["cell"])
			_l9.tooltip_text = TygaZenWizardController.off_label(ctl.tab)
			_l6["content"].add_child(_l9)
		for v in _l3:
			_l6["content"].add_child(_cell(_thumb(TygaZenPixelArtRenderer.thumb_config(ctl.config, ctl.tab, v)), v == _l7, ctl.set_part.bind(ctl.tab, v), _l6["cell"]))
		_right.add_child(_l6["view"])
	else:
		var _l10 := _panel()
		var _l11 := _hint("Skin has colours only. Pick one below.")
		_l11.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_l11.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_l10.add_child(_l11)
		_right.add_child(_boxed(_l10))
	if _l4.size() > 0:
		_right.add_child(_label("Colour"))
		var _l12 := HFlowContainer.new()
		_l12.add_theme_constant_override("h_separation", 4)
		_l12.add_theme_constant_override("v_separation", 4)
		var _l13 := ctl.current_color(ctl.tab)
		for _l14 in _l4:
			_l12.add_child(_swatch(_l14, _l14.to_lower() == _l13.to_lower(), ctl.set_color.bind(ctl.tab, _l14)))
		_right.add_child(_l12)
	if ctl.edit_only:
		_l0[0] = _button("Cancel", _finish.bind(null), false)
		_l0[1] = _button("Save", _save_edit, true)
	else:
		_l0[0] = _button("Back", ctl.back, false)
		_l0[1] = _button("Next", ctl.customise_next, true)

func _build_handle(_l0: Array) -> void:
	_left.add_child(_preview(_left_w() * 0.62 if _land else 110.0))
	_left.add_child(_label("Your handle"))
	var _l1 := _field(ctl.handle, 14)
	_l1.name = "HandleField"
	_handle_field = _l1
	_handle_hint = _hint("Don't use your real name.")
	_handle_hint.name = "HandleHint"
	_l1.text_changed.connect(func(v: String) -> void:
		ctl.handle = v
		ctl.error = ""
		_update_board_row()
		_handle_state())
	_left.add_child(_l1)
	_left.add_child(_handle_hint)
	_left.add_child(_label("Where do you play from?"))
	_left.add_child(_country_field())
	if _country_open:
		_right.add_child(_label("Pick your flag"))
		_right.add_child(_country_grid())
	else:
		_right.add_child(_label("You're on the board. Keep it?"))
		var _l2 := _panel()
		_board_host = VBoxContainer.new()
		_l2.add_child(_board_host)
		_update_board_row()
		var _l3 := Control.new()
		_l3.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_l2.add_child(_l3)
		var _l4 := _hint("Your row on the World League, in this game and " + theme.every_game + ". A taken or rude handle turns the field red before you can go on.")
		_l4.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_l2.add_child(_l4)
		_right.add_child(_boxed(_l2))
	_l0[0] = _button("Back", ctl.back, false)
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
	_handle_hint.label_settings.font = _bold(theme.body, 0.0) if _l5 else null
	var _l8 := _l2 and _l3.is_empty()
	if _handle_primary != null and is_instance_valid(_handle_primary):
		_handle_primary.modulate.a = 1.0 if _l8 else 0.45
	if _board_host != null and is_instance_valid(_board_host):
		_board_host.modulate.a = 1.0 if _l8 else 0.4

func _refuse_handle(_l0: String) -> void:
	ctl.error = _l0
	_refused_for = ctl.handle.strip_edges()
	_handle_state()
	play_sound(theme.refuse if theme.refuse != null else theme.click)
	if _handle_field == null or not is_instance_valid(_handle_field):
		return
	var _l1 := _handle_field
	var _l2 := _l1.position.x
	var _l3 := _l1.create_tween()
	_l3.tween_method(func(t: float) -> void:
		if is_instance_valid(_l1):
			_l1.position.x = _l2 + sin(t * 60.0) * 9.0 * maxf(0.0, 1.0 - t / 0.35), 0.0, 0.36, 0.36)
	_l3.tween_callback(func() -> void:
		if is_instance_valid(_l1):
			_l1.position.x = _l2)
	_l1.grab_focus()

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
	var _l1: Dictionary = await client.check_handle(ctl.handle.strip_edges())
	_pending -= 1
	if _closed:
		return
	if _l1["ok"] and _l1["data"] is Dictionary and not bool(_l1["data"].get("available", true)):
		var _l2 := str(_l1["data"].get("message", ""))
		_l2 = "That handle is taken. Try another." if _l2.is_empty() else _l2
		if ctl.step == TygaZenWizardController.Step.HANDLE and _handle_field != null:
			_refuse_handle(_l2)
		else:
			ctl.fail(_l2)
		return
	ctl.thats_me()

func show_country_picker(open: bool) -> void:
	_country_open = open
	_rebuild()

func refresh() -> void:
	_rebuild()

func scroll_selections(_l0: int) -> float:
	if _grid == null:
		return -1.0
	var _l1 := _grid.get_v_scroll_bar()
	for _l2 in _l0:
		_grid.scroll_vertical = int(_grid.scroll_vertical + _l1.page / 8.0)
	return float(_grid.scroll_vertical)

func selections_scrollable_height() -> float:
	if _grid == null:
		return -1.0
	var _l0 := _grid.get_v_scroll_bar()
	return maxf(_l0.max_value - _l0.page, 0.0)

func _flag_chip(_l0: String, _l1: float) -> Control:
	var _l2 := Panel.new()
	_l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l2.custom_minimum_size = Vector2(_l1 * 10.0 / 7.0, _l1)
	var _l3 := _flat(theme.cell_bg, 3)
	_l3.set_border_width_all(1)
	_l3.border_color = theme.cell_stroke
	_l2.add_theme_stylebox_override("panel", _l3)
	_l2.clip_contents = true
	var _l4 := TygaZenCountries.flag(_l0)
	if _l4 != null:
		var _l5 := TextureRect.new()
		_l5.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l5.texture = _l4
		_l5.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_l5.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_l5.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_l2.add_child(_l5)
	else:
		var _l6 := _text("?", roundi(_l1 * 0.6), theme.muted, true)
		_l6.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_l6.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_l6.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_l2.add_child(_l6)
	return _l2

func _country_field() -> Control:
	var _l0 := Button.new()
	_l0.focus_mode = Control.FOCUS_NONE
	_l0.custom_minimum_size = Vector2(0, 30 * _k)
	var _l1 := _flat(theme.field, 12 if theme.button_radius < 0 else theme.button_radius * 0.6)
	_l1.set_border_width_all(2)
	_l1.border_color = theme.panel_stroke if _country_open else theme.field_stroke
	_l1.content_margin_left = 8
	_l1.content_margin_right = 8
	for _l2 in ["normal", "hover", "pressed", "focus"]:
		_l0.add_theme_stylebox_override(_l2, _l1)
	_l0.pressed.connect(func() -> void:
		_country_open = not _country_open
		_rebuild())
	var _l3 := HBoxContainer.new()
	_l3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l3.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l3.offset_left = 8
	_l3.offset_right = -8
	_l3.alignment = BoxContainer.ALIGNMENT_BEGIN
	_l3.add_theme_constant_override("separation", 8)
	_l3.add_child(_flag_chip(ctl.country, 16 * _k))
	var _l4 := ctl.country.is_empty()
	var _l5 := _text("Pick your flag" if _l4 else TygaZenCountries.name_of(ctl.country), roundi(13 * _k), theme.muted if _l4 else theme.field_ink, not _l4)
	_l5.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l5.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_l5.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_l3.add_child(_l5)
	var _l6 := _text("⌄" if not _country_open else "⌃", roundi(13 * _k), theme.muted, true)
	_l6.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_l3.add_child(_l6)
	_l0.add_child(_l3)
	return _l0

func _country_grid() -> Control:
	var _l0 := 4 if _land else 3
	var _l1 := _grid_box(_l0)
	var w: float = _l1["cell"]
	var _l2 := floorf((w - 10.0) * 0.7)
	var _l3 := _l2 + 2.0 * 8.5 * _k * 1.3 + 14.0
	for _l4 in TygaZenCountries.LIST:
		var _l5: String = _l4[0]
		var _l6 := _l5 == ctl.country
		var _l7 := Button.new()
		_l7.focus_mode = Control.FOCUS_NONE
		_l7.custom_minimum_size = Vector2(w, _l3)
		var _l8 := _flat(theme.cell_bg, 8 if theme.panel_radius > 0 else 0)
		_l8.set_border_width_all(roundi(2.6 if _l6 else 1.2))
		_l8.border_color = theme.panel_stroke if _l6 else theme.cell_stroke
		for _l9 in ["normal", "hover", "pressed", "focus"]:
			_l7.add_theme_stylebox_override(_l9, _l8)
		_l7.pressed.connect(func() -> void:
			ctl.country = _l5
			_country_open = false
			_rebuild())
		var _l10 := VBoxContainer.new()
		_l10.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l10.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_l10.offset_left = 5
		_l10.offset_right = -5
		_l10.offset_top = 5
		_l10.alignment = BoxContainer.ALIGNMENT_BEGIN
		_l10.add_theme_constant_override("separation", 3)
		var _l11 := _flag_chip(_l5, _l2)
		_l11.custom_minimum_size = Vector2(w - 10.0, _l2)
		_l10.add_child(_l11)
		var _l12 := _text("Prefer not to say" if _l5.is_empty() else _l4[1], roundi(8.5 * _k), theme.ink if _l6 else theme.muted, _l6)
		_l12.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_l12.name = "Name"
		_l12.custom_minimum_size = Vector2(w - 8.0, 0)
		_l12.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_l12.max_lines_visible = 2
		_l12.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_l10.add_child(_l12)
		_l7.add_child(_l10)
		if _l6:
			_l7.add_child(_dot())
		_l1["content"].add_child(_l7)
	return _l1["view"]

func _update_board_row() -> void:
	if _board_host == null:
		return
	for _l0 in _board_host.get_children():
		_board_host.remove_child(_l0)
		_l0.queue_free()
	var _l1: Control = null
	if theme.board_row.is_valid():
		_l1 = theme.board_row.call(_face_texture(), ctl.handle, ctl.country)
	_board_host.add_child(_l1 if _l1 != null else _default_board_row())

func _default_board_row() -> Control:
	var _l0 := PanelContainer.new()
	var _l1 := _flat(theme.accent * Color(0.45, 0.45, 0.45, 1.0), 6)
	_l1.set_border_width_all(2)
	_l1.border_color = theme.panel_stroke
	_l1.content_margin_left = 8
	_l1.content_margin_right = 8
	_l1.content_margin_top = 5 * _k
	_l1.content_margin_bottom = 5 * _k
	_l0.add_theme_stylebox_override("panel", _l1)
	var _l2 := HBoxContainer.new()
	_l2.add_theme_constant_override("separation", 8)
	_l2.add_child(_text("#", roundi(11 * _k), theme.muted, true))
	var _l3 := TextureRect.new()
	_l3.texture = _face_texture()
	_l3.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_l3.custom_minimum_size = Vector2(22 * _k, 22 * _k)
	_l3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_l3.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_l2.add_child(_l3)
	var _l4 := ctl.handle.strip_edges()
	var _l5 := _text("@" + ("you" if _l4.is_empty() else _l4), roundi(12 * _k), theme.ink, true)
	_l5.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_l2.add_child(_l5)
	if not ctl.country.is_empty():
		_l2.add_child(_flag_chip(ctl.country, 12 * _k))
	var _l6 := Control.new()
	_l6.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l2.add_child(_l6)
	var _l7 := _text("you", roundi(11 * _k), theme.heading, true)
	_l7.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_l2.add_child(_l7)
	_l0.add_child(_l2)
	return _l0

func _build_claim(_l0: Array) -> void:
	_left.add_child(_preview(_left_w() * 0.46 if _land else 110.0))
	_left.add_child(_handle_line())
	if not _land:
		_left.add_child(_hint("Keep this player in " + theme.every_game + "."))

	_right.add_child(_label("Email"))
	var _l1 := _field(ctl.email, 0)
	_l1.text_changed.connect(func(v: String) -> void: ctl.email = v)
	_right.add_child(_l1)
	_right.add_child(_label("Date of birth"))
	var _l2 := HBoxContainer.new()
	_l2.add_theme_constant_override("separation", 6)
	_l2.add_child(_small("DD", ctl.dob_day, func(v: String) -> void: ctl.dob_day = v, 1.0))
	_l2.add_child(_small("MM", ctl.dob_month, func(v: String) -> void: ctl.dob_month = v, 1.0))
	_l2.add_child(_small("YYYY", ctl.dob_year, func(v: String) -> void: ctl.dob_year = v, 2.0))
	_right.add_child(_l2)
	_right.add_child(_hint("You must be 18 or over. We won't show it."))
	var _l3 := _panel()
	_l3.name = "Perks"
	_boxed(_l3).size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var _l4 := _label("Your email makes you a " + theme.brand)
	(_l4.get_child(0) as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_l3.add_child(_l4)
	var _l5 := roundi(11 * _k)
	for _l6 in ["This player in " + theme.every_game, "Your row on the World League", "Clans, chat and versus", "A home at " + theme.home_url]:
		var _l7 := HBoxContainer.new()
		_l7.add_theme_constant_override("separation", 7)
		var _l8 := Control.new()
		_l8.custom_minimum_size = Vector2(7 * _k, 7 * _k)
		_l8.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		var _l9 := Panel.new()
		_l9.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l9.size = Vector2(7 * _k, 7 * _k)
		_l9.position = Vector2(0, maxf(0.0, _l5 * 0.62 - 3.5 * _k))
		_l9.add_theme_stylebox_override("panel", _flat(theme.heading, 99))
		_l8.add_child(_l9)
		_l7.add_child(_l8)
		var _l10 := _text(_l6, _l5, theme.ink, false, null, 0.0, true)
		_l10.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_l7.add_child(_l10)
		_l3.add_child(_margin(_l7, 0, 4 * _k))
	(_left if _land else _right).add_child(_margin(_boxed(_l3), 8, 0))
	var _l11 := Control.new()
	_l11.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_right.add_child(_l11)
	_add_check(_right)
	var _l12 := _hint("No password. Ever. We email you a link that keeps this player. By tapping Send, you agree to the Terms and Privacy Policy.")
	_l12.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_right.add_child(_l12)
	_l0[0] = _button("Back", ctl.back, false)
	_l0[1] = _button("Send magic link", send_magic_link, true)

func _build_login(_l0: Array) -> void:
	_left.add_child(_label("Already a " + theme.brand + "?", true))
	_left.add_child(_hint("Sign in with the email you joined with. Your player, handle and clan come back with you, in this game and every other."))
	_right.add_child(_label("Email"))
	var _l1 := _field(ctl.email, 0)
	_l1.text_changed.connect(func(v: String) -> void: ctl.email = v)
	_right.add_child(_l1)
	var _l2 := Control.new()
	_l2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_right.add_child(_l2)
	_add_check(_right)
	var _l3 := _hint("No password. We email you a link that signs you in.")
	_l3.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_right.add_child(_l3)
	_l0[0] = _button("New here? Join", ctl.start_join, false)
	_l0[1] = _button("Send sign-in link", send_login_link, true)

func _build_inbox(_l0: Array) -> void:
	if ctl.logging_in:
		_left.add_child(_label("Signing in", true))
	else:
		_left.add_child(_preview(_left_w() * 0.78 if _land else 110.0))
		_left.add_child(_handle_line())
	_left.add_child(_hint("Waiting for the link."))
	var _l1 := _panel()
	_l1.alignment = BoxContainer.ALIGNMENT_CENTER
	var _l2 := _text("Your link is on its way to\n" + (ctl.email.strip_edges() if ctl.sent_to.is_empty() else ctl.sent_to), roundi(13 * _k), theme.ink, true)
	_l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l1.add_child(_l2)
	var _l3 := _hint(("Tap it and you are signed in, here and in every other " + theme.brand + " game." if ctl.logging_in
			else "Tap it and your player is verified: a " + theme.brand.to_lower() + ", in this game and every other.")
		+ " The game keeps checking in the background, so leave this open or come back later.")
	_l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_l1.add_child(_margin(_l3, 8, 0))
	_right.add_child(_boxed(_l1))
	_add_check(_right)
	_l0[0] = _button("Use a different email", ctl.different_email, false)
	var _l4 := ctl.can_resend()
	var _l5 := _button("Resend" if _l4 else "Resend in " + str(ctl.resend_wait_seconds()) + "s", resend_link, true)
	if not _l4:
		_l5.disabled = true
		_l5.modulate.a = 0.75
	_l0[1] = _l5
	if not _poll_running:
		_poll_claim()
	if not _ticking:
		_tick()

func _build_code(_l0: Array) -> void:
	_left.add_child(_preview(_left_w() * 0.62 if _land else 110.0))
	_left.add_child(_hint("Already a " + theme.brand.to_lower() + "? Sign in with the code from your browser."))
	_left.add_child(_label("Your sign-in code"))
	var _l1 := _field(ctl.code, 64)
	_l1.placeholder_text = w("Type or paste it here")
	_l1.text_changed.connect(func(v: String) -> void: ctl.set_code(v))
	_l1.text_submitted.connect(func(_v: String) -> void: submit_code())
	_left.add_child(_l1)
	_left.add_child(_hint("Codes last about a minute. Expired? Open the page again for a fresh one."))
	var _l2 := _panel()
	var _l3 := _text("1. Open the " + theme.brand + " sign-in page.\n2. Sign in there, in your browser.\n3. It shows a short code: type it here.",
		roundi(12 * _k), theme.ink, true, null, 0.0, true)
	_l2.add_child(_l3)
	var _l4 := Control.new()
	_l4.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_l2.add_child(_l4)
	_l2.add_child(_hint("The code works once, and goes nowhere but this game's own server."))
	_right.add_child(_boxed(_l2))
	_l0[0] = _button("Open the page", open_hub_page, false)
	var _l5 := _button("Sign in", submit_code, true)
	if _pending > 0:
		_l5.disabled = true
		_l5.modulate.a = 0.75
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
		save_my_face(str(_l2["configJson"]))
		face_changed.emit(str(_l1.get("handle", "")))
	ctl.claimed()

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
	var _l1 := session.current()
	_left.add_child(_face_or_body(_left_w() * 0.88 if _land else 150.0))
	if ctl.is_3d():
		_left.add_child(_view_toggle())
	_left.add_child(_handle_line(_l1.handle if _l1 != null else ""))
	_left.add_child(_hint("One player, " + theme.every_game + "."))
	var _l2 := _l1.member_url(theme.home_url) if _l1 != null else ""
	if not _l2.is_empty():
		_left.add_child(_hint(_l2.replace("https://", "")))
	var _l3 := _panel()
	var t := _text("Change your look any time and it follows you.", roundi(12 * _k), theme.ink, true, null, 0.0, true)
	_l3.add_child(t)
	_l3.add_child(_margin(_default_board_row(), 6, 6))
	_l3.add_child(_hint("Your face and handle now show on the board, in chat, in clans and in versus, in this game and every other " + theme.brand + " game you open with this email."))
	var _l4 := Control.new()
	_l4.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_l3.add_child(_l4)
	_l3.add_child(_hint("Tap your avatar in the lobby to come back to MAKE IT YOURS."))
	_right.add_child(_boxed(_l3))
	_l0[0] = null if _l2.is_empty() else _button("Copy link", func() -> void: DisplayServer.clipboard_set(_l2), false)
	_l0[1] = _button("Play", play, true)

func _tick() -> void:
	_ticking = true
	while not _closed and ctl.step == TygaZenWizardController.Step.INBOX and not ctl.can_resend():
		await get_tree().create_timer(1.0).timeout
		if not _closed and ctl.step == TygaZenWizardController.Step.INBOX:
			_rebuild()
	_ticking = false

func _save_edit() -> void:
	save_my_face(ctl.pixel_config_json())
	var _l0 := session.current()
	if _l0 != null:
		face_changed.emit(_l0.handle)
	_close(_l0)

const _AE := preload("res://addons/tygazen/avatar_editor/editor_screen.gd")
const _VB := preload("res://addons/tygazen/avatar_editor/voxel_build.gd")
const _BR := preload("res://addons/tygazen/avatar_editor/body_rig.gd")
var _body_preview: SubViewportContainer
var _body_rig: Dictionary = {}

func _body_view(_l0: float) -> Control:
	var _l1 := _VB.build(TygaZenAvatarLook.recipe_of(ctl.config), ctl.body_picks, [])
	if _body_preview == null:
		_body_preview = SubViewportContainer.new()
		_body_preview.name = "BodyPreview"
		_body_preview.stretch = true
		var _l2 := SubViewport.new()
		_l2.own_world_3d = true
		_l2.transparent_bg = true
		_l2.msaa_3d = Viewport.MSAA_4X
		_body_preview.add_child(_l2)
		var _l3 := Node3D.new()
		_l3.name = "Turntable"
		_l2.add_child(_l3)
		_body_rig = _BR.load_rig()
		if not _body_rig.is_empty():
			_l3.add_child(_body_rig.root)
		var _l4 := Camera3D.new()
		_l4.fov = 30.0
		_l4.transform = Transform3D.IDENTITY.looking_at(_AE.CAM_AT - _AE.CAM_EYE, Vector3.UP).translated(_AE.CAM_EYE)
		_l2.add_child(_l4)
		var _l5 := DirectionalLight3D.new()
		_l5.rotation_degrees = Vector3(-40, 30, 0)
		_l2.add_child(_l5)
		var _l6 := WorldEnvironment.new()
		_l6.environment = Environment.new()
		_l6.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		_l6.environment.ambient_light_color = Color(0.75, 0.75, 0.8)
		_l6.environment.ambient_light_energy = 0.9
		_l2.add_child(_l6)
		var _l7 := _l3.create_tween().set_loops()
		_l7.tween_property(_l3, "rotation_degrees:y", 360.0, 20.0).from(0.0)
	if not _body_rig.is_empty():
		_BR.dress(_body_rig, _l1)
		if not (_body_rig.player as AnimationPlayer).is_playing():
			_BR.play(_body_rig, "Idle")
	_body_preview.custom_minimum_size = Vector2(0, _l0)
	_body_preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return _body_preview

func _shows_body() -> bool:
	var _l0 := TygaZenWizardController.Step
	return ctl.is_3d() and (ctl.step == _l0.BODY or (ctl.body_kind == TygaZenAvatarLook.VOXEL
		and (ctl.step == _l0.CUSTOMISE or ctl.step == _l0.DONE)))

func _face_or_body(_l0: float) -> Control:
	return _body_view(_l0) if _shows_body() else _preview(_l0)

func _view_toggle() -> Control:
	var _l0 := HBoxContainer.new()
	_l0.name = "BodyKinds"
	_l0.alignment = BoxContainer.ALIGNMENT_CENTER
	_l0.add_theme_constant_override("separation", 4)
	if not ctl.is_3d():
		return _l0
	for _l1 in TygaZenAvatarLook.BODY_KINDS:
		var _l2 := String(_l1.id)
		var _l3 := _chip(String(_l1.label), ctl.body_kind == _l2, ctl.set_body_kind.bind(_l2))
		_l3.name = "Kind_" + _l2
		_l0.add_child(_l3)
	return _margin(_l0, 4, 4)

func _build_body(_l0: Array) -> void:
	_left.add_child(_body_view(_left_w() * 1.1 if _land else 170.0))
	var _l1: Dictionary = _VB.build(TygaZenAvatarLook.recipe_of(ctl.config), ctl.body_picks, []).meta.colours
	var _l2: Dictionary = _VB.spec()
	for _l3 in _AE.BODY_ROWS:
		var _l4: String = _l3[0]
		_right.add_child(_label(_l3[1]))
		var _l5 := HFlowContainer.new()
		_l5.name = "Body_" + _l4
		_l5.add_theme_constant_override("h_separation", 4)
		_l5.add_theme_constant_override("v_separation", 4)
		for _l6 in _l2[_l3[2]]:
			var _l7 := String(_l6)
			var _l8 := String(_l1.get(_l4, "")).to_lower() == _l7.to_lower()
			var _l9 := _swatch(_l7.trim_prefix("#"), _l8, ctl.choose_body.bind(_l4, _l7))
			_l9.name = "Body_%s_%s" % [_l4, _l7.trim_prefix("#")]
			_l9.tooltip_text = String(_AE.BODY_NAMES.get(_l7.to_lower(), _l7))
			_l5.add_child(_l9)
		_right.add_child(_margin(_l5, 0, 4))
	_right.add_child(_label("Back ID"))
	var _l10 := HFlowContainer.new()
	_l10.add_theme_constant_override("h_separation", 4)
	for _l11 in [["qr", "QR code"], ["pixel", "Pixel tag"]]:
		var _l12 := _chip(_l11[1], String(ctl.body_picks.get("idTag", "qr")) == _l11[0], ctl.choose_body.bind("idTag", _l11[0]))
		_l12.name = "Body_id_" + _l11[0]
		_l10.add_child(_l12)
	_right.add_child(_margin(_l10, 0, 4))
	_l0[0] = _button("Back", ctl.back, false)
	_l0[1] = _button("Next", ctl.body_next, true)

func _build_reveal(_l0: Array) -> void:
	var _l1 := session.current() if session != null else null
	if _land:
		_left.custom_minimum_size = Vector2(150, 0)
	_left.add_child(_handle_line(_l1.handle if _l1 != null else ctl.handle))
	_left.add_child(_hint("Your face, now in 3D. It goes with you to every " + theme.brand + " game."))
	var _l2 = _AE.new()
	_l2.name = "TygaZenAvatarEditor"
	_l2.reveal_only = true
	_l2.ground_colour = Color(0, 0, 0, 0)
	_l2.custom_minimum_size = Vector2(0, (CARD_H - 140.0) if _land else 380.0)
	_l2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_l2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l2.open(TygaZenAvatarLook.recipe_of(ctl.config), ctl.body_picks)
	_right.add_child(_l2)
	_l2.play_reveal()
	if _l2.reveal == null:
		ctl.reveal_done.call_deferred()
	else:
		_l2.reveal.finished.connect(ctl.reveal_done, CONNECT_ONE_SHOT)
	_l0[1] = _button("Skip", ctl.reveal_done, true)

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

func resend_link() -> void:
	if not ctl.can_resend() or _pending > 0:
		return
	var _l0 := ctl.check_problem()
	if not _l0.is_empty():
		ctl.fail(_l0)
		return
	_resend_flow()

func _resend_flow() -> void:
	if client == null:
		ctl.fail("TygaZen.Init was not called")
		return
	_pending += 1
	var _l0 := ctl.has_check_answer()
	var _l1: Dictionary = await client.resend(ctl.claimed_email if not ctl.claimed_email.is_empty() else ctl.email.strip_edges(),
		ctl.check_token if _l0 else "", ctl.check_answer if _l0 else "")
	_pending -= 1
	if _closed:
		return
	_after_send(_l1)
	var _l2 := TygaZenGameCenterClient.refusal(_l1)
	if _l1["status"] == 429 and _l2["reason"].is_empty():
		ctl.sent_magic_link()
		return
	if not _l1["ok"]:
		ctl.fail(_l2["message"] if not _l2["message"].is_empty() else "Could not resend. Check your connection and try again.")
		return
	TygaZenPendingLink.save(ctl.logging_in, ctl.claimed_email, ctl.claim_poll, ctl.sent_to)
	ctl.sent_magic_link()

func _add_check(_l0: Control) -> void:
	if not ctl.check_loaded:
		if not _check_loading:
			_load_check()
		return
	if ctl.check_token.is_empty():
		return
	_l0.add_child(_label(ctl.check_question))
	var _l1 := GridContainer.new()
	_l1.name = "CheckChips"
	_l1.columns = 3
	_l1.add_theme_constant_override("h_separation", 4)
	_l1.add_theme_constant_override("v_separation", 4)
	for _l2 in ctl.check_options:
		var _l3: String = _l2
		var _l4 := TygaZenCandyButton.make(w(_l3), theme, _l3 == ctl.check_answer, _land, _k, roundi(11 * _k), theme.button_height * 0.7)
		_l4.pressed.connect(func() -> void: ctl.answer_check(_l3))
		_l4.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_l4.name = "Check_" + _l3
		_l1.add_child(_l4)
	_l0.add_child(_margin(_l1, 2, 4))

func _load_check() -> void:
	if client == null:
		return
	_check_loading = true
	var _l0: Dictionary = await client.human_check()
	_check_loading = false
	if _closed:
		return
	var _l1: Dictionary = _l0["data"] if _l0["ok"] and _l0["data"] is Dictionary else {}
	var _l2: Variant = _l1.get("check")
	var _l3 := bool(_l1.get("required", false))
	if _l2 is Dictionary and not str(_l2.get("token", "")).is_empty():
		ctl.set_check(str(_l2["token"]), str(_l2.get("question", "")), _l2.get("options", []), _l3)
	else:
		ctl.set_check("", "", [], _l3)

func _after_send(_l0: Dictionary) -> void:
	var _l1: Variant = TygaZenGameCenterClient.refusal(_l0)["check"]
	if _l1 != null:
		ctl.set_check(str(_l1["token"]), str(_l1.get("question", "")), _l1.get("options", []), ctl.check_required)
	else:
		ctl.clear_check()

func _poll_claim() -> void:
	if client == null:
		return
	_poll_running = true
	var _l0: float = config.claim_poll_seconds if config != null else 2.0
	var _l1 := Time.get_ticks_msec() + TygaZenPendingLink.seconds_left(15 * 60) * 1000
	var _l2 := false
	while not _closed and Time.get_ticks_msec() < _l1 and ctl.step == TygaZenWizardController.Step.INBOX:
		await get_tree().create_timer(_l0).timeout
		if _closed or ctl.step != TygaZenWizardController.Step.INBOX:
			break
		var _l3: Dictionary = await client.claim_status(ctl.claim_poll)
		if _closed:
			break
		if not _l3["ok"] and _l3["error"] in [TygaZenGameCenterClient.NOT_LIVE, TygaZenGameCenterClient.POLL_REQUIRED]:
			if not _l2:
				push_warning("[TygaZen] this game center does not answer a claim poll (needs 1.0.384); the link still works in a browser")
				_l2 = true
			_l0 = maxf(_l0, 10.0)
			continue
		var _l4: Dictionary = _l3["data"] if _l3["ok"] and _l3["data"] is Dictionary else {}
		if str(_l4.get("status", "")) == "claimed" and _l4.get("player") is Dictionary:
			var _l5 := TygaZenSession.PlayerRef.from_dict(_l4["player"])
			if _l5.persona_key.is_empty():
				_l5.persona_key = _l5.id
			session.set_player(_l5)
			var _l6 := str(_l4.get("code", "")) if _l4.get("code") != null else ""
			if not _l6.is_empty():
				sign_in_code.emit(_l5, _l6)
			signed_in.emit(_l5)
			face_changed.emit(_l5.handle)
			TygaZenPendingLink.clear()
			if ctl.logging_in:
				_poll_running = false
				_close(_l5)
				return
			ctl.claimed()
			break
		if str(_l4.get("status", "")) == "expired":
			TygaZenPendingLink.clear()
			ctl.fail("That link expired. Send a new one.")
			break
	_poll_running = false

func play() -> void:
	_finish(session.current())

func _finish(_l0) -> void:
	if _l0 != null and not ctl.edit_only and not ctl.via_code and not ctl.logging_in:
		save_my_face(ctl.pixel_config_json())
		if ctl.is_3d():
			TygaZenAvatarLook.save_draft(TygaZenAvatarLook.recipe_of(ctl.config), ctl.bodies, ctl.body_kind)
	_close(_l0)

func _close(_l0) -> void:
	if _closed:
		return
	_closed = true
	var _l1 := on_done
	on_done = Callable()
	queue_free()
	if _l1.is_valid():
		_l1.call(_l0)

static func save_my_face(_l0: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://tygazen"))
	var _l1 := FileAccess.open(MY_FACE_FILE, FileAccess.WRITE)
	if _l1 != null:
		_l1.store_string(_l0)

static func load_my_face() -> String:
	if not FileAccess.file_exists(MY_FACE_FILE):
		return ""
	return FileAccess.get_file_as_string(MY_FACE_FILE)

func _face_texture() -> Texture2D:
	return _thumb(ctl.config)

func _thumb(_l0: TygaZenPixelConfig) -> Texture2D:
	var _l1 := _l0.key()
	if not _thumbs.has(_l1):
		_thumbs[_l1] = TygaZenPixelArtRenderer.texture(_l0)
	return _thumbs[_l1]

func _preview(_l0: float) -> Control:
	var _l1 := Panel.new()
	_l1.custom_minimum_size = Vector2(0, _l0)
	_l1.add_theme_stylebox_override("panel", _flat(theme.cell_bg, 10 if theme.panel_radius > 0 else 0))
	TygaZenThemeSlot.apply(_l1, theme.profile_card, false)
	var _l2: Control = _framed(_face_texture(), _l0 * 0.8, false)
	_l2.anchor_left = 0.5
	_l2.anchor_right = 0.5
	_l2.anchor_top = 0.5
	_l2.anchor_bottom = 0.5
	_l2.offset_left = -_l0 * 0.4
	_l2.offset_right = _l0 * 0.4
	_l2.offset_top = -_l0 * 0.4
	_l2.offset_bottom = _l0 * 0.4
	_l1.add_child(_l2)
	return _l1

func _framed(_l0: Texture2D, _l1: float, _l2: bool) -> Control:
	if TygaZenThemeSlot.is_set(theme.avatar_frame):
		var _l3 := Panel.new()
		_l3.name = "AvatarFrame"
		_l3.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l3.custom_minimum_size = Vector2(_l1, _l1)
		TygaZenThemeSlot.apply(_l3, theme.avatar_frame, _l2)
		_l3.add_child(TygaZenThemeSlot.window(_l0, theme.avatar_frame.inner_window))
		return _l3
	var _l4 := TextureRect.new()
	_l4.texture = _l0
	_l4.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_l4.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_l4.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return _l4

func _handle_line(_l0: String = "") -> Control:
	var _l1 := _l0 if not _l0.is_empty() else ("you" if ctl.handle.strip_edges().is_empty() else ctl.handle.strip_edges())
	var _l2 := _text("@" + _l1, roundi(13 * _k), theme.ink, true)
	_l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return _margin(_l2, 6, 0)

func _panel() -> VBoxContainer:
	var _l0 := PanelContainer.new()
	_l0.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var _l1 := _flat(theme.field, 8 if theme.panel_radius > 0 else 0)
	_l1.content_margin_left = 10
	_l1.content_margin_right = 10
	_l1.content_margin_top = 8
	_l1.content_margin_bottom = 8
	_l0.add_theme_stylebox_override("panel", _l1)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	_l0.add_child(v)
	return v

static func _boxed(v: Control) -> Control:
	return v.get_parent()

func _grid_box(_l0: int) -> Dictionary:
	var _l1 := 5.0
	var _l2 := 4.0
	var w := _right_w() - 2.0 * _l1 - _l0 * _l2 - 2.0
	var _l3 := floorf(w / _l0)
	_l0 = clampi(floori((_right_w() - _frame_inset_w() - 2.0 * _l1 - 2.0) / (_l3 + _l2)), 1, _l0)
	var _l4 := ScrollContainer.new()
	_l4.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_l4.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_l4.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_l4.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var _l5 := _flat(theme.field, 8 if theme.panel_radius > 0 else 0)
	_l5.content_margin_left = _l1
	_l5.content_margin_right = _l1
	_l5.content_margin_top = _l1
	_l5.content_margin_bottom = _l1
	_l4.add_theme_stylebox_override("panel", _l5)
	_grid = _l4
	var _l6 := CenterContainer.new()
	_l6.name = "Centre"
	_l6.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l6.use_top_left = false
	_l4.add_child(_l6)
	var _l7 := GridContainer.new()
	_l7.name = "Cells"
	_l7.columns = _l0
	_l7.add_theme_constant_override("h_separation", roundi(_l2))
	_l7.add_theme_constant_override("v_separation", roundi(_l2))
	_l6.add_child(_l7)
	_grid_cells = _l7
	return {"view": _l4, "content": _l7, "cell": _l3}

func _cell(_l0: Texture2D, _l1: bool, _l2: Callable, _l3: float) -> Control:
	var _l4 := Button.new()
	_l4.focus_mode = Control.FOCUS_NONE
	_l4.custom_minimum_size = Vector2(_l3, _l3)
	var _l5 := _flat(theme.cell_bg, 8 if theme.panel_radius > 0 else 0)
	_l5.set_border_width_all(roundi(2.6 if _l1 else 1.2))
	_l5.border_color = theme.panel_stroke if _l1 else theme.cell_stroke
	for _l6 in ["normal", "hover", "pressed", "focus"]:
		_l4.add_theme_stylebox_override(_l6, _l5)
	_l4.pressed.connect(_l2)
	var _l7 := TextureRect.new()
	_l7.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l7.texture = _l0
	_l7.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_l7.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l7.offset_left = 2
	_l7.offset_top = 2
	_l7.offset_right = -2
	_l7.offset_bottom = -2
	_l7.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_l7.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_l4.add_child(_l7)
	if _l1:
		_l4.add_child(_dot())
	return _l4

func _dot() -> Control:
	var _l0 := Panel.new()
	_l0.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l0.anchor_left = 1.0
	_l0.anchor_right = 1.0
	_l0.offset_left = -12
	_l0.offset_right = -4
	_l0.offset_top = 4
	_l0.offset_bottom = 12
	_l0.add_theme_stylebox_override("panel", _flat(theme.panel_stroke, 99))
	return _l0

func _chip(_l0: String, _l1: bool, _l2: Callable) -> Button:
	var _l3 := Button.new()
	_l3.focus_mode = Control.FOCUS_NONE
	_l3.text = w(_l0)
	_l3.custom_minimum_size = Vector2(0, 22 * _k)
	_l3.add_theme_font_size_override("font_size", roundi(9.5 * _k))
	_l3.add_theme_color_override("font_color", theme.accent_ink if _l1 else theme.muted)
	_l3.add_theme_color_override("font_hover_color", theme.accent_ink if _l1 else theme.ink)
	_l3.add_theme_color_override("font_pressed_color", theme.accent_ink if _l1 else theme.ink)
	_l3.add_theme_font_override("font", _bold(theme.body, 1.0))
	var _l4 := _flat(theme.accent if _l1 else theme.field, 8 if theme.panel_radius > 0 else 0)
	_l4.set_border_width_all(2 if _l1 else 1)
	if _l1:
		_l4.border_width_bottom = 3
	_l4.border_color = TygaZenTheme.darken(theme.accent, 0.46) if _l1 else theme.cell_stroke
	_l4.content_margin_left = 10
	_l4.content_margin_right = 10
	for _l5 in ["normal", "hover", "pressed", "focus"]:
		_l3.add_theme_stylebox_override(_l5, _l4)
	_l3.pressed.connect(_l2)
	return _l3

func _swatch(_l0: String, _l1: bool, _l2: Callable) -> Button:
	var _l3 := Button.new()
	_l3.focus_mode = Control.FOCUS_NONE
	_l3.custom_minimum_size = Vector2(22 * _k, 22 * _k)
	var _l4 := _flat(Color("#" + _l0.trim_prefix("#")), 6 if theme.panel_radius > 0 else 0)
	_l4.set_border_width_all(3 if _l1 else 1)
	_l4.border_color = theme.ink if _l1 else theme.cell_stroke
	for _l5 in ["normal", "hover", "pressed", "focus"]:
		_l3.add_theme_stylebox_override(_l5, _l4)
	_l3.pressed.connect(_l2)
	return _l3

func _button(_l0: String, _l1: Callable, _l2: bool) -> TygaZenCandyButton:
	var _l3 := TygaZenCandyButton.make(w(_l0), theme, _l2, _land, _k)
	_l3.pressed.connect(_l1)
	return _l3

func _heading(_l0: String, _l1: int, _l2: float) -> Label:
	var _l3 := _text_raw(w(_l0).to_upper() if theme.upper_headings else w(_l0), _l1, theme.heading, true, theme.display, _l2)
	if theme.text_shadow:
		_l3.label_settings.shadow_size = 2
		_l3.label_settings.shadow_color = Color(0, 0, 0, 0.55)
		_l3.label_settings.shadow_offset = Vector2(0, 1.5)
	return _l3

func _link(_l0: String, _l1: Callable) -> Control:
	var _l2 := _text(_l0, roundi(11 * _k), theme.heading)
	_l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l2.mouse_filter = Control.MOUSE_FILTER_STOP
	_l2.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_l2.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_l1.call())
	return _margin(_l2, 6, 0)

func _bold(_l0: Font, _l1: float) -> FontVariation:
	var _l2 := FontVariation.new()
	_l2.base_font = _l0 if _l0 != null else ThemeDB.fallback_font
	_l2.variation_embolden = 0.6
	_l2.spacing_glyph = roundi(_l1)
	return _l2

func _text(_l0: String, _l1: int, _l2: Color, _l3: bool = false, _l4: Font = null, _l5: float = 0.0, _l6: bool = false) -> Label:
	return _text_raw(w(_l0), _l1, _l2, _l3, _l4, _l5, _l6)

func _text_raw(_l0: String, _l1: int, _l2: Color, _l3: bool = false, _l4: Font = null, _l5: float = 0.0, _l6: bool = false) -> Label:
	var _l7 := Label.new()
	_l7.text = _l0
	if _l6:
		_l7.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_l7.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var _l8 := LabelSettings.new()
	_l8.font_size = _l1
	_l8.font_color = _l2
	var _l9: Font = _l4 if _l4 != null else theme.body
	if _l3:
		_l8.font = _bold(_l9, _l5)
	elif _l9 != null or _l5 != 0.0:
		var _l10 := FontVariation.new()
		_l10.base_font = _l9 if _l9 != null else ThemeDB.fallback_font
		_l10.spacing_glyph = roundi(_l5)
		_l8.font = _l10
	_l7.label_settings = _l8
	return _l7

func _label(_l0: String, _l1: bool = false) -> Control:
	var _l2 := _text_raw(w(_l0).to_upper(), roundi(9.5 * _k), theme.heading, true, null, 2.0)
	if _l1:
		_l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return _margin(_l2, 6, 3)

func _hint(_l0: String) -> Label:
	var _l1 := _text(_l0, roundi(10.5 * _k), theme.muted, false, null, 0.0, true)
	_l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return _l1

func _field(_l0: String, _l1: int) -> LineEdit:
	var _l2 := LineEdit.new()
	_l2.text = _l0
	_l2.max_length = _l1
	_l2.caret_blink = true
	_style_field(_l2)
	return _l2

func _small(_l0: String, _l1: String, _l2: Callable, _l3: float) -> LineEdit:
	var _l4 := _field(_l1, _l0.length())
	_l4.placeholder_text = w(_l0)
	_l4.text_changed.connect(_l2)
	_l4.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l4.size_flags_stretch_ratio = _l3
	return _l4

func _style_field(_l0: LineEdit) -> void:
	_l0.add_theme_font_size_override("font_size", roundi(13 * _k))
	_l0.add_theme_color_override("font_color", theme.field_ink)
	_l0.add_theme_color_override("font_placeholder_color", theme.muted)
	_l0.add_theme_color_override("caret_color", theme.field_ink)
	_l0.custom_minimum_size = Vector2(0, 30 * _k)
	var _l1 := _flat(theme.field, 12 if theme.button_radius < 0 else theme.button_radius * 0.6)
	_l1.set_border_width_all(2)
	_l1.border_color = theme.field_stroke
	_l1.content_margin_left = 8
	_l1.content_margin_right = 8
	for _l2 in ["normal", "focus", "read_only"]:
		_l0.add_theme_stylebox_override(_l2, _l1)

static func _flat(_l0: Color, _l1: float) -> StyleBoxFlat:
	var _l2 := StyleBoxFlat.new()
	_l2.bg_color = _l0
	_l2.set_corner_radius_all(roundi(_l1))
	_l2.anti_aliasing = true
	return _l2

static func _margin(_l0: Control, _l1: float, _l2: float) -> Control:
	var _l3 := MarginContainer.new()
	_l3.add_theme_constant_override("margin_top", roundi(_l1))
	_l3.add_theme_constant_override("margin_bottom", roundi(_l2))
	_l3.add_theme_constant_override("margin_left", 0)
	_l3.add_theme_constant_override("margin_right", 0)
	_l3.size_flags_horizontal = _l0.size_flags_horizontal
	_l3.size_flags_vertical = _l0.size_flags_vertical
	_l3.add_child(_l0)
	return _l3

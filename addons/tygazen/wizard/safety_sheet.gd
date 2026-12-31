class_name TygaZenSafetySheet
extends TygaZenSdkView

const ROOT_NAME := "tz-safety-sheet"
const CARD_NAME := "tz-safety-card"
const ERROR_NAME := "tz-safety-error"
const OFFLINE_NAME := "tz-safety-offline"
const PILL_CLASS := "tz-safety-pill"
const REASON_CLASS := "tz-safety-reason"
const NOTE_NAME := "tz-safety-note"
const MIDDLE_NAME := "tz-safety-middle"
const FADE_NAME := "tz-safety-fade"
const BLOCK_ICON_NAME := "tz-safety-block-icon"
const GAP := 12.0
const SECTION := 16.0
const LAYOUT := {"head_heading": 9, "urgent_gap": -4, "note_count": 9}

static var offline_probe: Callable = Callable()

static func offline() -> bool:
	return offline_probe.is_valid() and bool(offline_probe.call())
static var seen: Dictionary = {}

var target: TygaZenSafetyTarget
var result := {"reported": false, "reportId": "", "blocked": false}
var step := "actions"
var given: TygaZenTheme
var danger_text := Color.RED
var who := ""
var reason := ""
var note := ""
var error := ""
var busy := ""
var last := ""
var failed := ""
var blocked := false
var retry := false

var _card: PanelContainer
var _shadow: Panel
var _top: VBoxContainer
var _mid: ScrollContainer
var _mid_box: VBoxContainer
var _mid_gap: Control
var _foot: BoxContainer
var _fade: Control
var _close_cb: Callable = Callable()
var keyboard := TygaZenSoftKeyboard.new()
var _kb_inset := -1.0
var _kb_keep := 0
var _foot_row := false
var _foot_reversed := false
var _typing_at_tap := false
var _back_frame := -1

static func show_actions(_l0: Node, _l1: TygaZenSafetyTarget, _l2: Callable = Callable(),
		theme: TygaZenTheme = null) -> TygaZenSafetySheet:
	if not _allowed(_l0, _l1):
		return null
	var _l3 := TygaZenSafetySheet.new()
	_l3.z = _l0
	_l3._init_with(_l1, _l2, theme)
	return host(_l3, _l0 if _l0 != null else (Engine.get_main_loop() as SceneTree).root, "TygaZenSafetySheet") as TygaZenSafetySheet

static func build(_l0: Control, _l1: TygaZenSafetyTarget, _l2: Callable = Callable(),
		theme: TygaZenTheme = null, facade: Node = null) -> TygaZenSafetySheet:
	var _l3 := TygaZenSafetySheet.new()
	_l3.z = facade
	if not _allowed(_l3._facade(), _l1):
		_l3.free()
		return null
	_l3._init_with(_l1, _l2, theme)
	_l0.add_child(_l3)
	return _l3

static func _allowed(_l0: Node, _l1: TygaZenSafetyTarget) -> bool:
	if _l1 == null or (_l1.persona_key.is_empty() and not _l1.is_clan()):
		push_error("[Tygazen] Safety.ShowActions needs TygaZenSafetyTarget.Player or TygaZenSafetyTarget.Clan")
		return false
	var _l2 := _me_of(_l0)
	if not _l1.is_clan() and not _l2.is_empty() and _l2 == _l1.persona_key:
		print("[Tygazen] Safety.ShowActions: not shown for the player themself.")
		return false
	return true

static func _me_of(_l0: Node) -> String:
	if _l0 == null or _l0.get("_session") == null:
		return ""
	var _l1 = _l0._session.current()
	return "" if _l1 == null else str(_l1.persona_key)

func _init_with(_l0: TygaZenSafetyTarget, _l1: Callable, _l2: TygaZenTheme) -> void:
	target = _l0
	_close_cb = _l1
	given = _l2
	who = TygaZenSafetyCopy.target_name(_l0)
	var _l3 := _facade()
	blocked = not _l0.is_clan() and _l3 != null and _l3.Safety.IsBlocked(_l0.persona_key)
	result["blocked"] = blocked

func _enter_tree() -> void:
	super._enter_tree()
	style = (given if given != null else style).opaque_card().legible()
	danger_text = TygaZenTheme.readable(style.danger, 4.5, [style.panel])

func close() -> void:
	var _l0 := _close_cb
	_close_cb = Callable()
	on_close = Callable()
	super.close()
	if _l0.is_valid():
		_l0.call(result.duplicate())

func _phone() -> bool:
	return tier == TygaZenTheme.TextTier.PHONE

func _ready() -> void:
	name = ROOT_NAME
	var _l0 := _phone()
	if full_screen:
		var _l1 := ColorRect.new()
		_l1.color = Color(0, 0, 0, style.dim_alpha)
		_l1.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_l1.mouse_filter = Control.MOUSE_FILTER_STOP
		_l1.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and e.pressed and busy.is_empty() and not _typing_at_tap:
				close())
		add_child(_l1)
	if not _l0 and style.shadow_offset > 0:
		_shadow = Panel.new()
		_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_shadow.add_theme_stylebox_override("panel", box(style.panel_shadow, Color(0, 0, 0, 0), 0, style.panel_radius))
		add_child(_shadow)
	_card = PanelContainer.new()
	_card.name = CARD_NAME
	_card.mouse_filter = Control.MOUSE_FILTER_STOP
	var _l2 := style.panel_stroke_width
	var _l3 := box(style.panel, style.panel_stroke, _l2, style.panel_radius)
	if _l0:
		_l3.set_corner_radius_all(0)
		_l3.corner_radius_top_left = 20
		_l3.corner_radius_top_right = 20
		_l3.border_width_bottom = 0
	_l3.content_margin_left = _l2 + (16 if _l0 else 24)
	_l3.content_margin_right = _l2 + (16 if _l0 else 24)
	_l3.content_margin_top = _l2 + (20 if _l0 else 24)
	_l3.content_margin_bottom = (0.0 if _l0 else _l2) + 24
	_card.add_theme_stylebox_override("panel", _l3)
	add_child(_card)
	var _l4 := VBoxContainer.new()
	_l4.add_theme_constant_override("separation", 0)
	_card.add_child(_l4)
	_top = _stack()
	_l4.add_child(_top)
	_mid_gap = gap(SECTION)
	_l4.add_child(_mid_gap)
	_mid = ScrollContainer.new()
	_mid.name = MIDDLE_NAME
	_mid.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_mid.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_l4.add_child(_mid)
	_mid_box = _stack()
	_mid_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mid.add_child(_mid_box)
	_l4.add_child(gap(SECTION))
	_foot = BoxContainer.new()
	_foot.vertical = true
	_foot.add_theme_constant_override("separation", int(GAP))
	_l4.add_child(_foot)
	_fade = Control.new()
	_fade.name = FADE_NAME
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.draw.connect(_draw_fade)
	add_child(_fade)
	redraw()
	_relayout()
	attach_nav(func() -> void:
		if full_screen or keyboard.up():
			if not TygaZenSoftKeyboard.touch():
				keyboard.dismiss()
			system_back(), {"autofocus": false, "surfaces": [style.panel]})
	var _l5 := _facade()
	if not target.is_clan() and _l5 != null and _l5.Config != null and not _l5.Config.safety_proxy_url.is_empty() \
			and not _me_of(_l5).is_empty():
		var r: Dictionary = await _l5.Safety.Refresh()
		if r["ok"] and is_instance_valid(self) and step == "actions" and busy.is_empty():
			blocked = _l5.Safety.IsBlocked(target.persona_key)
			result["blocked"] = blocked
			redraw()

func _stack() -> VBoxContainer:
	var _l0 := VBoxContainer.new()
	_l0.add_theme_constant_override("separation", int(GAP))
	return _l0

func _process(_l0: float) -> void:
	keyboard.tick()
	_relayout()
	if _kb_keep > 0 and _kb_inset > 0.0:
		_kb_keep -= 1
		var _l1 := keyboard.active
		if _l1 != null and is_instance_valid(_l1) and _l1.is_inside_tree() and _mid != null and _mid.is_ancestor_of(_l1):
			_mid.ensure_control_visible(_l1)

func _input(e: InputEvent) -> void:
	if _card == null or not is_visible_in_tree():
		return
	if (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT) or e is InputEventScreenTouch:
		if e.is_pressed():
			_typing_at_tap = keyboard.up()
			keyboard.press(e.position)
		return

func _notification(_l0: int) -> void:
	if _l0 == NOTIFICATION_WM_GO_BACK_REQUEST and full_screen and is_visible_in_tree():
		system_back()

func system_back() -> void:
	var _l0 := Engine.get_process_frames()
	if _l0 == _back_frame:
		return
	_back_frame = _l0
	if keyboard.dismiss():
		return
	if not busy.is_empty():
		return
	if step == "reason" or step == "note":
		press("back")
	else:
		close()

func keyboard_inset() -> float:
	return _kb_inset if _kb_inset > 0.0 else 0.0

func keyboard_up() -> bool:
	return keyboard.up()

func foot_in_row() -> bool:
	return _foot_row

func _set_foot_row(_l0: bool) -> void:
	_foot_row = _l0
	if _foot == null:
		return
	_foot.vertical = not _l0
	if _l0 != _foot_reversed:
		var _l1 := _foot.get_children()
		_l1.reverse()
		for _l2 in _l1.size():
			_foot.move_child(_l1[_l2], _l2)
		_foot_reversed = _l0

func _exit_tree() -> void:
	keyboard.dismiss()

func _relayout() -> void:
	if _card == null:
		return
	var _l0 := size.x
	var _l1 := size.y
	var _l2 := _phone()
	var _l3 := keyboard.inset_for(self)
	if absf(_l3 - _kb_inset) >= 0.5:
		_kb_inset = _l3
		_set_foot_row(_l3 > 0.0 and _l0 > _l1)
		_kb_keep = 3
	var _l4 := _l0 if _l2 else minf(520.0 if _foot_row else 420.0, _l0 - 32.0)
	var _l5 := 8.0 if _l2 else 16.0
	var _l6 := (0.0 if _l2 else 16.0) + maxf(0.0, _l3)
	var _l7 := _card.get_theme_stylebox("panel")
	var _l8 := _mid_box.get_child_count() > 0
	_mid.visible = _l8
	_mid_gap.visible = _l8
	_card.size.x = _l4
	var _l9 := _top.get_combined_minimum_size().y
	var _l10 := _foot.get_combined_minimum_size().y
	var _l11 := _mid_box.get_combined_minimum_size().y
	var _l12 := _l7.content_margin_top + _l7.content_margin_bottom + _l9 + SECTION + _l10
	var _l13 := 0.0
	if _l8:
		_l13 = clampf(_l11, 0.0, maxf(0.0, _l1 - _l5 - _l6 - _l12 - SECTION))
	_mid.custom_minimum_size.y = _l13
	var _l14 := _l12 + ((SECTION + _l13) if _l8 else 0.0)
	_card.size = Vector2(_l4, _l14)
	if _l2:
		_card.position = Vector2(0, _l1 - _l6 - _l14)
	else:
		_card.position = Vector2((_l0 - _l4) / 2.0, _l5 + (_l1 - _l5 - _l6 - _l14) / 2.0)
	if _shadow != null:
		_shadow.position = _card.position + Vector2(style.shadow_offset, style.shadow_offset)
		_shadow.size = _card.size
	var _l15 := more_below()
	_fade.visible = _l15
	if _l15:
		_fade.position = _card.position + (_mid.global_position - _card.global_position) / scale + Vector2(0, _l13 - 40.0)
		_fade.size = Vector2(_mid.size.x, 40)
		_fade.queue_redraw()

func more_below() -> bool:
	if _mid == null or not _mid.visible:
		return false
	return _mid_box.size.y - _mid.scroll_vertical - _mid.size.y > 2.0

func _draw_fade() -> void:
	var _l0 := style.panel
	var _l1 := Color(_l0, 0.0)
	var _l2 := _fade.size
	_fade.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(_l2.x, 0), _l2, Vector2(0, _l2.y)]),
		PackedColorArray([_l1, _l1, _l0, _l0]))

func redraw() -> void:
	if _card == null:
		return
	for _l0 in _top.get_children() + _mid_box.get_children() + _foot.get_children():
		_l0.get_parent().remove_child(_l0)
		_l0.queue_free()
	var offline := offline()
	var _l1 := not busy.is_empty() or offline
	match step:
		"reason":
			_head()
			_top.add_child(_after(_styled(_t(TygaZenSafetyCopy.why(who), TygaZenTheme.TypeRole.HEADING, style.heading, true)), "head_heading"))
			_offline_chip(offline)
			_error_line()
			for r in TygaZenSafetyCopy.REASONS:
				_mid_box.add_child(_reason_cell(r[0], r[1]))
			_foot.add_child(_pill("next", TygaZenSafetyCopy.NEXT, "pri", reason.is_empty() or _l1))
			_foot.add_child(_pill("back", TygaZenSafetyCopy.BACK, "sec", not busy.is_empty()))
		"note":
			_head()
			_top.add_child(_after(_styled(_t(TygaZenSafetyCopy.reason_label(reason), TygaZenTheme.TypeRole.HEADING, style.heading, true)), "head_heading"))
			_offline_chip(offline)
			_error_line()
			_note_field()
			if failed != "send":
				_foot.add_child(_pill("send", TygaZenSafetyCopy.SEND, "pri", _l1, busy == "send"))
			_foot.add_child(_pill("back", TygaZenSafetyCopy.BACK, "sec", not busy.is_empty()))
		"sent":
			_head()
			_error_line()
			_mid_box.add_child(_tick())
			var _l2 := _t(TygaZenSafetyCopy.no_widow(TygaZenSafetyCopy.THANKS), TygaZenTheme.TypeRole.BODY, style.ink)
			_l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_mid_box.add_child(_l2)
			_foot.add_child(_pill("done", TygaZenSafetyCopy.DONE, "pri", not busy.is_empty()))
			if not target.is_clan() and not blocked and failed != "alsoBlock":
				_foot.add_child(_pill("alsoBlock", TygaZenSafetyCopy.also_block(who), "sec", _l1, busy == "alsoBlock"))
		"blockAsk":
			_head()
			_offline_chip(offline)
			_error_line()
			_mid_box.add_child(_t(TygaZenSafetyCopy.no_widow(TygaZenSafetyCopy.block_ask(who)), TygaZenTheme.TypeRole.BODY, style.ink))
			_foot.add_child(_pill("confirmBlock", TygaZenSafetyCopy.block_confirm(who), "dan", _l1, busy == "confirmBlock"))
			_foot.add_child(_pill("cancel", TygaZenSafetyCopy.CANCEL, "sec", not busy.is_empty()))
		"blocked", "unblocked":
			_head()
			_mid_box.add_child(_t(TygaZenSafetyCopy.blocked_done(who) if step == "blocked" else TygaZenSafetyCopy.unblocked_done(who),
				TygaZenTheme.TypeRole.BODY, style.ink))
			_foot.add_child(_pill("done", TygaZenSafetyCopy.DONE, "pri", false))
		_:
			_head()
			_offline_chip(offline)
			_error_line()
			_foot.add_child(_pill("report", TygaZenSafetyCopy.REPORT_CLAN if target.is_clan() else TygaZenSafetyCopy.report(who), "sec", _l1))
			if not target.is_clan():
				if blocked:
					_foot.add_child(_pill("unblock", TygaZenSafetyCopy.unblock(who), "sec", _l1, busy == "unblock"))
				else:
					_foot.add_child(_pill("block", TygaZenSafetyCopy.block(who), "sec", _l1))
			_foot.add_child(_pill("cancel", TygaZenSafetyCopy.CANCEL, "sec", not busy.is_empty()))
	if _mid != null:
		_mid.scroll_vertical = 0
	_foot_reversed = false
	_set_foot_row(_foot_row)
	_relayout()

func press(_l0: String) -> void:
	if not busy.is_empty() and _l0 != "cancel" and _l0 != "done":
		return
	var _l1 := _facade()
	match _l0:
		"report":
			step = "reason"
			_clear()
			redraw()
		"block":
			step = "blockAsk"
			_clear()
			redraw()
		"next":
			if not reason.is_empty():
				step = "note"
				_clear()
				redraw()
		"back":
			_clear()
			step = "reason" if step == "note" else "actions"
			redraw()
		"cancel", "done":
			if busy.is_empty():
				close()
		"retry":
			if not last.is_empty():
				press(last)
		"send":
			var _l2 := TygaZenSafetyTarget.Clan(target.clan_id) if target.is_clan() else TygaZenSafetyTarget.Player(target.persona_key)
			_run("send", func() -> Dictionary: return await _l1.Safety.Report(_l2, reason, note),
				func(r: Dictionary) -> void:
					result["reported"] = true
					result["reportId"] = str((r["data"] as Dictionary).get("reportId", "")) if r["data"] is Dictionary else ""
					step = "sent")
		"alsoBlock", "confirmBlock":
			_run(_l0, func() -> Dictionary: return await _l1.Safety.Block(target.persona_key),
				func(_r: Dictionary) -> void:
					blocked = true
					result["blocked"] = true
					step = "blocked"
					if not target.handle.is_empty():
						seen[target.persona_key] = [target.handle, target.avatar_url])
		"unblock":
			_run("unblock", func() -> Dictionary: return await _l1.Safety.Unblock(target.persona_key),
				func(_r: Dictionary) -> void:
					blocked = false
					result["blocked"] = false
					step = "unblocked")

func pick_reason(r: String) -> void:
	reason = r
	error = ""
	failed = ""
	redraw()

func set_note(_l0: String) -> void:
	note = _l0
	if step == "note":
		redraw()

func _clear() -> void:
	error = ""
	failed = ""
	retry = false

func _run(_l0: String, _l1: Callable, _l2: Callable) -> void:
	busy = _l0
	error = ""
	failed = ""
	redraw()
	var r: Dictionary = await _l1.call()
	if not is_instance_valid(self):
		return
	busy = ""
	if r.get("ok", false):
		retry = false
		last = ""
		_l2.call(r)
	else:
		error = TygaZenSafetyCopy.failure_line(r.get("error"))
		retry = true
		last = _l0
		failed = _l0
		if _l0 == "confirmBlock" or _l0 == "unblock":
			step = "actions"
	redraw()

func _layout_table() -> Dictionary:
	return LAYOUT

func _after(_l0: Control, _l1: String) -> Control:
	var _l2 := MarginContainer.new()
	_l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l2.add_theme_constant_override("margin_top", roundi(_gap(_l1) - GAP))
	_l2.add_child(_l0)
	return _l2

func _t(_l0: String, _l1: int, _l2: Color, _l3 := false) -> Label:
	var _l4: Font = style.role_font(_l1, style.display if style.display != null else style.body) \
		if _l1 == TygaZenTheme.TypeRole.HEADING or _l1 == TygaZenTheme.TypeRole.TITLE else null
	return wrapped(text(_l0, style.role_size(_l1, tier), _l2, _l3, _l4, true, _l1), false)

func _head() -> void:
	var _l0 := HBoxContainer.new()
	_l0.add_theme_constant_override("separation", 12)
	_l0.alignment = BoxContainer.ALIGNMENT_BEGIN
	var _l1 := 48.0 if tier == TygaZenTheme.TextTier.PHONE else (56.0 if tier == TygaZenTheme.TextTier.TABLET else 64.0)
	_l0.add_child(face_well(_l1, target.crest_url if target.is_clan() else target.avatar_url, target.is_clan()))
	var _l2 := text(who, style.role_size(TygaZenTheme.TypeRole.HEADING, tier), style.ink, true,
		style.role_font(TygaZenTheme.TypeRole.HEADING, style.display if style.display != null else style.body), true,
		TygaZenTheme.TypeRole.HEADING)
	_l2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	wrap_when_cut(_l2)
	_l0.add_child(_l2)
	_top.add_child(_l0)

func _offline_chip(offline: bool) -> void:
	if offline:
		_top.add_child(offline_chip_node(TygaZenSafetyCopy.OFFLINE, OFFLINE_NAME))

func _error_line() -> void:
	if error.is_empty():
		return
	var _l0 := VBoxContainer.new()
	_l0.name = ERROR_NAME
	_l0.add_theme_constant_override("separation", int(GAP))
	_l0.add_child(_t(TygaZenSafetyCopy.no_widow(error), TygaZenTheme.TypeRole.CAPTION, style.field_error))
	if retry:
		var r := _pill("retry", TygaZenSafetyCopy.RETRY, "sec", not busy.is_empty(), false, true)
		r.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_l0.add_child(r)
	_top.add_child(_l0)

func _reason_cell(_l0: String, _l1: String) -> Control:
	var _l2 := PanelContainer.new()
	_l2.name = "tz-safety-reason-" + _l0
	_l2.add_to_group(REASON_CLASS)
	_l2.custom_minimum_size.y = 48
	var _l3 := 8.0 if _phone() else 12.0
	var _l4 := box(style.field, style.field_stroke, 1, 12.0 if style.panel_radius > 0 else 0.0)
	_l4.content_margin_left = 13
	_l4.content_margin_right = 13
	_l4.content_margin_top = _l3 + 1
	_l4.content_margin_bottom = _l3 + 1
	_l2.add_theme_stylebox_override("panel", _l4)
	var _l5 := HBoxContainer.new()
	_l5.add_theme_constant_override("separation", 12)
	_l5.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l2.add_child(_l5)
	var _l6 := Control.new()
	_l6.custom_minimum_size = Vector2(22, 22)
	_l6.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_l6.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var _l7 := reason == _l0
	var _l8 := style.field_ink
	_l6.draw.connect(func() -> void:
		_l6.draw_arc(Vector2(11, 11), 10, 0, TAU, 48, _l8, 1.5, true)
		if _l7:
			_l6.draw_circle(Vector2(11, 11), 6, _l8, true, -1.0, true))
	_l5.add_child(_l6)
	var _l9 := VBoxContainer.new()
	_l9.add_theme_constant_override("separation", int(_gap("urgent_gap")))
	_l9.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l9.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_l9.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l9.add_child(_t(_l1, TygaZenTheme.TypeRole.BODY, style.field_ink))
	if TygaZenSafetyCopy.urgent(_l0):
		_l9.add_child(_t(TygaZenSafetyCopy.URGENT_HELP, TygaZenTheme.TypeRole.CAPTION, style.field_ink))
	_l5.add_child(_l9)
	var _l10: bool = not busy.is_empty() or offline()
	_l2.mouse_filter = Control.MOUSE_FILTER_IGNORE if _l10 else Control.MOUSE_FILTER_STOP
	if not _l10:
		TygaZenNav.mark_item(_l2, func() -> void: pick_reason(_l0))
		_l2.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed:
				pick_reason(_l0))
	return _l2

func _note_field() -> void:
	var _l0 := TextEdit.new()
	_l0.name = NOTE_NAME
	_l0.text = note
	_l0.placeholder_text = TygaZenSafetyCopy.NOTE_PLACEHOLDER
	_l0.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_l0.custom_minimum_size.y = 120
	_l0.scroll_fit_content_height = false
	var _l1 := box(style.field, style.field_stroke, 1, 12.0 if style.panel_radius > 0 else 0.0)
	_l1.set_content_margin_all(13)
	for _l2 in ["normal", "focus", "read_only"]:
		_l0.add_theme_stylebox_override(_l2, _l1)
	_l0.add_theme_color_override("font_color", style.field_ink)
	_l0.add_theme_color_override("font_placeholder_color", Color(style.field_ink, 0.6))
	_l0.add_theme_color_override("caret_color", style.field_ink)
	_l0.add_theme_font_override("font", font_of(_body_font(), false))
	var _l3 := style.role_size(TygaZenTheme.TypeRole.BODY, tier)
	_l0.add_theme_font_size_override("font_size", _l3)
	var _l4 := font_of(_body_font(), false)
	_l0.add_theme_constant_override("line_spacing", roundi(LINE_PITCH_EM * _l3 - _l4.get_height(_l3)))
	var _l5 := _l0.get_v_scroll_bar()
	for _l2 in ["scroll", "scroll_focus", "grabber", "grabber_highlight", "grabber_pressed"]:
		_l5.add_theme_stylebox_override(_l2, StyleBoxEmpty.new())
	keyboard.field(_l0)
	_mid_box.add_child(_l0)
	var _l6 := _t("%d/%d" % [TygaZenSafetyClient.utf16_length(note), TygaZenSafetyCopy.NOTE_MAX],
		TygaZenTheme.TypeRole.CAPTION, style.muted)
	_l6.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_mid_box.add_child(_after(_l6, "note_count"))
	_l0.text_changed.connect(func() -> void:
		var _l7 := _l0.text
		if TygaZenSafetyClient.utf16_length(_l7) > TygaZenSafetyCopy.NOTE_MAX:
			var _l8 := _l0.get_caret_column()
			while TygaZenSafetyClient.utf16_length(_l7) > TygaZenSafetyCopy.NOTE_MAX:
				_l7 = _l7.left(_l7.length() - 1)
			_l0.text = _l7
			_l0.set_caret_line(_l0.get_line_count() - 1)
			_l0.set_caret_column(mini(_l8, _l0.get_line(_l0.get_line_count() - 1).length()))
		note = _l7
		_l6.text = "%d/%d" % [TygaZenSafetyClient.utf16_length(note), TygaZenSafetyCopy.NOTE_MAX])

func _tick() -> Control:
	var _l0 := Control.new()
	_l0.custom_minimum_size = Vector2(56, 56)
	_l0.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_l0.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var _l1 := style.accent
	var _l2 := style.accent_ink
	_l0.draw.connect(func() -> void:
		_l0.draw_circle(Vector2(28, 28), 28, _l1, true, -1.0, true)
		_l0.draw_polyline(PackedVector2Array([Vector2(17, 29), Vector2(25, 37), Vector2(40, 21)]), _l2, 4.0, true))
	return _l0

func _pill(_l0: String, _l1: String, _l2: String, _l3: bool, _l4 := false, _l5 := false) -> Button:
	var _l6 := Button.new()
	_l6.name = "tz-safety-" + _l0
	_l6.text = _l1
	if _l2 == "pri":
		TygaZenNav.mark_primary(_l6)
	_l6.add_to_group(PILL_CLASS)
	_l6.focus_mode = Control.FOCUS_NONE
	var _l7 := 46.0 if _l5 else (56.0 if tier == TygaZenTheme.TextTier.DESKTOP else 52.0)
	var _l8: Color = style.accent if _l2 == "pri" else (style.panel if _l2 == "dan" else style.secondary)
	var _l9: Color = style.accent_ink if _l2 == "pri" else (danger_text if _l2 == "dan" else style.secondary_ink)
	var _l10: Color = danger_text if _l2 == "dan" else style.panel_stroke
	var _l11 := style.role_size(TygaZenTheme.TypeRole.BUTTON, tier)
	var _l12 := _l7 / 2.0 if style.button_radius < 0 else style.button_radius
	var _l13 := 20.0 if _l5 else 18.0
	var _l14 := _l11 * 1.15
	var _l15 := (_l14 + 26.0) if _l2 == "dan" and not _l4 else _l13
	_l6.custom_minimum_size = Vector2(44, _l7)
	_l6.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for _l16 in ["normal", "hover", "pressed", "focus", "disabled"]:
		var _l17 := box(_l8, _l10, 2, _l12)
		_l17.content_margin_left = 2 + _l15
		_l17.content_margin_right = 2 + _l13
		_l6.add_theme_stylebox_override(_l16, _l17)
	for _l18 in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color",
			"font_hover_pressed_color"]:
		_l6.add_theme_color_override(_l18, _l9)
	_l6.set_meta(ROLE_META, TygaZenTheme.TypeRole.BUTTON)
	_l6.add_theme_font_override("font", font_of(_body_font(), role_bold(TygaZenTheme.TypeRole.BUTTON, true), _l11))
	_l6.add_theme_font_size_override("font_size", _l11)
	if _l5:
		var _l19: Font = _l6.get_theme_font("font")
		_l6.custom_minimum_size.x = maxf(44.0, _l19.get_string_size(_l1, HORIZONTAL_ALIGNMENT_LEFT, -1, _l11).x + 4 + _l13 * 2)
	else:
		wrap_when_cut(_l6, 4.0 + _l15 + _l13)
	if _l2 == "dan" and not _l4:
		var _l20 := Control.new()
		_l20.name = BLOCK_ICON_NAME
		_l20.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l20.size = Vector2(_l14, _l14)
		_l20.draw.connect(func() -> void:
			var r := _l14 / 2.0 - 1.5
			var _l21 := Vector2(_l14 / 2.0, _l14 / 2.0)
			var _l22 := maxf(2.0, _l14 * 0.11)
			_l20.draw_arc(_l21, r, 0, TAU, 48, _l9, _l22, true)
			var _l23 := r * 0.7071
			_l20.draw_line(_l21 + Vector2(-_l23, _l23), _l21 + Vector2(_l23, -_l23), _l9, _l22, true))
		_l6.add_child(_l20)
		var _l24 := func() -> void:
			var _l19: Font = _l6.get_theme_font("font")
			var _l25 := _l19.get_string_size(_l1, HORIZONTAL_ALIGNMENT_LEFT, -1, _l11).x
			var _l26 := 2 + _l15
			var _l27 := _l6.size.x - _l26 - (2 + _l13)
			var _l28 := _l26 + maxf(0.0, (_l27 - _l25) / 2.0)
			_l20.position = Vector2(maxf(8.0, _l28 - _l14 - 10.0), (_l7 - _l14) / 2.0)
		_l6.resized.connect(_l24)
	if _l4:
		var _l29 := Control.new()
		_l29.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l29.position = Vector2(20, _l7 / 2.0 - 9)
		_l29.size = Vector2(18, 18)
		var _l30 := [0.0]
		_l29.draw.connect(func() -> void: _l29.draw_arc(Vector2(9, 9), 8, _l30[0], _l30[0] + TAU * 0.75, 24, _l9, 2.0, true))
		var _l31 := func(_x = null) -> void:
			_l30[0] = fmod(_l30[0] + 0.2, TAU)
			_l29.queue_redraw()
		_l6.add_child(_l29)
		var _l32 := Timer.new()
		_l32.wait_time = 0.016
		_l32.autostart = true
		_l32.timeout.connect(_l31)
		_l29.add_child(_l32)
	_l6.pressed.connect(func() -> void: press(_l0))
	var _l33: TygaZenCandyPill = null
	if style.gloss:
		var _l34: Color = style.accent_ink if _l2 == "pri" else (danger_text if _l2 == "dan" else style.secondary_ink)
		var _l35: Array = TygaZenTheme.pill_ink(_l34, _l8)
		_l33 = TygaZenCandyPill.dress(_l6, _l7, -1.0 if style.button_radius < 0 else style.button_radius, _l8, _l35[0], _l35[1],
			style.reduced_motion, danger_text if _l2 == "dan" else Color(0, 0, 0, 0), "")
		var _l36 := _l6.get_node_or_null(BLOCK_ICON_NAME)
		if _l36 != null:
			_l6.move_child(_l36, _l6.get_child_count() - 1)
	if _l3:
		_l6.disabled = true
		_l6.modulate.a = 0.45
		if _l33 != null:
			_l33.set_disabled(true)
	return _l6

func _styled(_l0: Label) -> Label:
	TygaZenTitleGlyphs.treat(_l0, style, style.role_size(TygaZenTheme.TypeRole.HEADING, tier))
	return _l0

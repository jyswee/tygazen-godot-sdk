class_name TygaZenWishlistPortrait
extends RefCounted

const LIST_NAME := "tz-wishlist-list"
const HEADER_NAME := "tz-wishlist-header"
const COLUMN_NAME := "tz-wishlist-column"
const RESTING_NAME := "tz-wishlist-resting"
const STRIPE_NAME := "tz-wishlist-stripe"
const SECTION_GROUP := "tz-wishlist-section"
const SECTION_HEAD_GROUP := "tz-wishlist-section-head"
const NODE_PILL_GROUP := "tz-wishlist-node"
const COLUMN := 640.0
const LIST_MIN := 120.0

const TT := TygaZenTheme.TextTier
const ROLE := TygaZenTheme.TypeRole

var v: TygaZenWishlistTree
var column: Control
var bar: HBoxContainer
var header: VBoxContainer
var list_wrap: Control
var list: ScrollContainer
var list_body: VBoxContainer
var fade_top: Control
var fade_bottom: Control
var detail_wrap: MarginContainer
var _plant_gap: Control
var _row_of: Dictionary = {}
var _kb := -1.0
var _keep := 0
var _made_way: Array = []
var _scroll_to := -1
var _reveal: Variant = null
var _tween: Tween

func _init(_l0: TygaZenWishlistTree) -> void:
	v = _l0

func role(_l0: int) -> int:
	return v.style.role_size(_l0, v.tier)

func title_size() -> int:
	return role(ROLE.TITLE)

func head_size() -> int:
	return role(ROLE.HEADING)

func body_size() -> int:
	return role(ROLE.BODY)

func caption_size() -> int:
	return role(ROLE.CAPTION)

func button_size() -> int:
	return role(ROLE.BUTTON)

func tall(_l0: float, _l1: float, _l2: float) -> float:
	return _l0 if v.tier == TT.PHONE else (_l1 if v.tier == TT.TABLET else _l2)

func main_pill_h() -> float:
	return tall(52, 56, 56)

func part_pill_h() -> float:
	return tall(44, 52, 56)

func row_h() -> float:
	return tall(56, 64, 64)

func role_sizes() -> Array:
	return [title_size(), head_size(), body_size(), button_size()]

func row_of(_l0: TygaZenWishlistTree.TreeNode) -> Button:
	var _l1: Variant = _row_of.get(_l0)
	return _l1 if _l1 != null and is_instance_valid(_l1) and not (_l1 as Node).is_queued_for_deletion() else null

func compose() -> void:
	column = Control.new()
	column.name = COLUMN_NAME
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.add_child(column)
	_compose_bar()
	_compose_header()
	_compose_list()
	_compose_detail()
	_compose_panel()
	header.modulate.a = 0.0
	v.kicker_label.modulate.a = 0.0
	v.tree_exiting.connect(free_orphans)

func free_orphans() -> void:
	if v.tree_exiting.is_connected(free_orphans):
		v.tree_exiting.disconnect(free_orphans)
	if detail_wrap != null and is_instance_valid(detail_wrap) and detail_wrap.get_parent() == null:
		detail_wrap.free()

func _compose_bar() -> void:
	bar = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 12)
	bar.custom_minimum_size.y = 44
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if v.full_screen:
		var _l0 := v.pill(v.words().line("close", v.opts.get("close")), TygaZenWishlistTree._opaque(v.C("panel")), v.C("text"),
			v.C("line"), button_size(), v.close, 44.0, 22.0, 1.0)
		_l0.name = TygaZenWishlistTree.CLOSE_NAME
		v._pad_pill(_l0, 18)
		_l0.add_theme_font_override("font", TygaZenSdkView.font_of(v._body_font(), false))
		_l0.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if v.themed():
			v.themed_pill(_l0, false, 44.0, 0, 1.0, 18.0)
		TygaZenSdkView.fit_label_share(_l0)
		v.close_button = _l0
		bar.add_child(_l0)
	var _l1 := TygaZenSdkView.wrapped(v.text("", caption_size(), v.C("info"), true, v._display_font(), false, ROLE.CAPTION), false)
	_l1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l1.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if v.full_screen else HORIZONTAL_ALIGNMENT_LEFT
	_l1.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.kicker_label = _l1
	bar.add_child(_l1)
	column.add_child(bar)

func _compose_header() -> void:
	header = VBoxContainer.new()
	header.name = HEADER_NAME
	header.add_theme_constant_override("separation", 0)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var _l0 := TygaZenSdkView.wrapped(v.text("", title_size(), v.C("accent"), true, v._heading_font(), false, ROLE.HEADING), false)
	v.heading_shadow(_l0)
	if v.palette_is_default(v.opts.get("colors"), v._palette_defaults()) and TygaZenSdkView.styled_heading_reads(v.C("background")):
		TygaZenTitleGlyphs.treat(_l0, v.theme_l(), float(title_size()))
	v.heading_label = _l0
	header.add_child(_l0)
	header.add_child(TygaZenSdkView.gap(4))
	var _l1 := TygaZenSdkView.wrapped(v.text("", body_size(), v.C("dim"), false, null, false, ROLE.BODY), false)
	v._panel_lead = _l1
	header.add_child(_l1)
	v._panel_lead_gap = TygaZenSdkView.gap(12)
	header.add_child(v._panel_lead_gap)
	header.add_child(_goal())
	header.add_child(TygaZenSdkView.gap(12))

func _goal() -> PanelContainer:
	var _l0 := v._box(TygaZenWishlistTree.GOAL_NAME, 16, 12, 12)
	var _l1 := _l0.get_theme_stylebox("panel") as StyleBoxFlat
	_l1.content_margin_left = 16
	_l1.content_margin_right = 16
	v.goal = _l0
	var _l2 := VBoxContainer.new()
	_l2.add_theme_constant_override("separation", 0)
	_l0.add_child(_l2)
	v._goal_v = _l2
	var _l3 := HBoxContainer.new()
	_l3.add_theme_constant_override("separation", 8)
	v._goal_row = _l3
	var _l4 := v.text(v._count(0), head_size(), v.C("accent"), true, v._display_font(), false, ROLE.HEADING)
	_l4.autowrap_mode = TextServer.AUTOWRAP_OFF
	v.goal_count = _l4
	v._count_base = _l4.label_settings.font_size
	_l3.add_child(_l4)
	_l2.add_child(_l3)
	v._next_gap = TygaZenSdkView.gap(2)
	_l2.add_child(v._next_gap)
	var _l5 := VBoxContainer.new()
	_l5.add_theme_constant_override("separation", 6)
	_l5.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v._next_col = _l5
	var _l6 := TygaZenSdkView.wrapped(v.text("", body_size(), v.C("dim"), false, null, false, ROLE.BODY), false)
	_l6.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	v.goal_next = _l6
	_l5.add_child(_l6)
	var _l7 := PanelContainer.new()
	_l7.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var _l8 := TygaZenSdkView.box(Color(0, 0, 0, 0), v.C("accent"), 1, 8)
	_l8.content_margin_left = 8
	_l8.content_margin_right = 8
	_l8.content_margin_top = 2
	_l8.content_margin_bottom = 2
	_l7.add_theme_stylebox_override("panel", _l8)
	v.goal_gate = v.text("", caption_size(), v.C("accent"), true, v._display_font(), false, ROLE.CAPTION)
	_l7.add_child(v.goal_gate)
	_l7.visible = false
	v._goal_gate_box = _l7
	_l5.add_child(_l7)
	_l2.add_child(_l5)
	v._bar_gap = TygaZenSdkView.gap(8)
	_l2.add_child(v._bar_gap)
	var _l9 := Panel.new()
	_l9.custom_minimum_size = Vector2(0, 10)
	_l9.add_theme_stylebox_override("panel", TygaZenSdkView.box(v.C("field"), Color(0, 0, 0, 0), 0, 5))
	_l9.clip_contents = true
	_l9.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var _l10 := ColorRect.new()
	_l10.color = v.C("accent2")
	_l10.size = Vector2(0, 10)
	_l10.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l9.add_child(_l10)
	_l9.resized.connect(func() -> void: _l10.size = Vector2(_l9.size.x * v._goal_ratio, 10))
	v.goal_bar = _l9
	v.goal_fill = _l10
	_l2.add_child(_l9)
	v._bar_gap.visible = v.milestones
	_l9.visible = v.milestones
	_l5.visible = v.milestones
	var _l11 := HBoxContainer.new()
	_l11.name = TygaZenWishlistTree.SUPPORTERS_NAME
	_l11.add_theme_constant_override("separation", 8)
	_l11.visible = false
	var _l12 := Control.new()
	_l12.clip_contents = true
	_l12.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l12.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l11.add_child(_l12)
	v.sup_chips = _l12
	var _l13 := Button.new()
	_l13.name = TygaZenWishlistTree.SEE_ALL_NAME
	_l13.text = v.words().line("seeAll", v.opts.get("seeAll"))
	_l13.focus_mode = Control.FOCUS_NONE
	_l13.custom_minimum_size = Vector2(0, 44)
	_l13.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for _l14 in ["normal", "hover", "pressed", "focus"]:
		var _l15 := TygaZenSdkView.box(Color(0, 0, 0, 0) if _l14 == "normal" or _l14 == "focus" else Color(v.C("accent2"), 0.12),
			v.C("accent2"), 1, 22)
		_l15.content_margin_left = 16
		_l15.content_margin_right = 16
		_l13.add_theme_stylebox_override(_l14, _l15)
	for _l16 in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		_l13.add_theme_color_override(_l16, v.C("accent2"))
	_l13.add_theme_font_override("font", TygaZenSdkView.font_of(v._body_font(), v.role_bold(ROLE.BUTTON, true), button_size()))
	_l13.add_theme_font_size_override("font_size", button_size())
	_l13.pressed.connect(v.show_all)
	if v.themed():
		v.themed_pill(_l13, false, 44.0, 0, 1.0, 16.0)
	TygaZenSdkView.fit_label_share(_l13)
	_l11.add_child(_l13)
	v.see_all = _l13
	v.sup_row = _l11
	var _l17 := TygaZenSdkView.gap(10)
	_l2.add_child(_l17)
	_l2.add_child(_l11)
	_l11.visibility_changed.connect(func() -> void: _l17.visible = _l11.visible)
	_l17.visible = false
	_l2.add_child(v.fail_box(body_size(), 44.0))
	return _l0

func _compose_list() -> void:
	list_wrap = Control.new()
	list_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(list_wrap)
	list = ScrollContainer.new()
	list.name = LIST_NAME
	list.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	list.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	list.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	list_wrap.add_child(list)
	list_body = VBoxContainer.new()
	list_body.add_theme_constant_override("separation", 0)
	list_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_body.mouse_filter = Control.MOUSE_FILTER_PASS
	list.add_child(list_body)
	list_body.add_child(header)
	fade_top = _fade(true)
	fade_bottom = _fade(false)
	list_wrap.add_child(fade_top)
	list_wrap.add_child(fade_bottom)

func _compose_detail() -> void:
	v._compose_detail()
	var _l0 := v.detail
	v.remove_child(_l0)
	detail_wrap = MarginContainer.new()
	detail_wrap.add_child(_l0)
	detail_wrap.visible = false
	_l0.visibility_changed.connect(func() -> void:
		if is_instance_valid(detail_wrap):
			detail_wrap.visible = _l0.visible)
	var _l1 := Color(v.C("panel"), 1.0).lerp(Color(v.C("field"), 1.0), v.C("field").a)
	var _l2 := TygaZenSdkView.box(_l1, Color(0, 0, 0, 0), 0, 12)
	_l2.content_margin_left = 18
	_l2.content_margin_right = 14
	_l2.content_margin_top = 12
	_l2.content_margin_bottom = 12
	_l0.add_theme_stylebox_override("panel", _l2)
	v.detail_body.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_size(v.detail_badge, caption_size())
	_size(v.detail_kind, caption_size())
	_size(v.detail_name, head_size())
	_size(v.detail_blurb, body_size())
	_size(v.people_head, caption_size())
	for _l3 in ["normal_font_size", "bold_font_size"]:
		v.detail_meta.add_theme_font_size_override(_l3, body_size())
	var _l4 := v.detail_close
	v.remove_child(_l4)
	var _l5 := Control.new()
	_l5.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l0.add_child(_l5)
	_l5.add_child(_l4)
	_l4.anchor_left = 1.0
	_l4.anchor_right = 1.0
	_l4.offset_left = _l2.content_margin_right - 2.0 - 44.0
	_l4.offset_right = _l2.content_margin_right - 2.0
	_l4.offset_top = -_l2.content_margin_top + 2.0
	_l4.offset_bottom = -_l2.content_margin_top + 46.0
	_l4.add_theme_font_size_override("font_size", role(ROLE.TITLE) + 2)

func _compose_panel() -> void:
	var _l0 := v._box(TygaZenWishlistTree.PANEL_NAME, 18, 14, 16)
	var _l1 := _l0.get_theme_stylebox("panel") as StyleBoxFlat
	_l1.content_margin_left = 16
	_l1.content_margin_right = 16
	v.panel = _l0
	var _l2 := VBoxContainer.new()
	_l2.add_theme_constant_override("separation", 0)
	_l0.add_child(_l2)
	var _l3 := VBoxContainer.new()
	_l3.add_theme_constant_override("separation", 0)
	v.capture = _l3
	_l2.add_child(_l3)
	var _l4 := HBoxContainer.new()
	_l4.add_theme_constant_override("separation", 0)
	v.plant_on_label = v.text("", caption_size(), v.C("dim"), false, null, false, ROLE.CAPTION)
	_l4.add_child(v.plant_on_label)
	var _l5 := TygaZenSdkView.wrapped(v.text("", caption_size(), v.C("accent2"), true, null, false, ROLE.CAPTION), false)
	_l5.name = TygaZenWishlistTree.PLANT_NAME
	_l5.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.plant_label = _l5
	_l4.add_child(_l5)
	_l3.add_child(_l4)
	v._plant_row = _l4
	_plant_gap = TygaZenSdkView.gap(10)
	_l3.add_child(_plant_gap)
	var _l6 := v._member()
	var _l7 := _field(TygaZenWishlistTree.HANDLE_NAME)
	_l7.max_length = 24
	var _l8 := _field(TygaZenWishlistTree.EMAIL_NAME)
	v.handle_field = _l7
	v.email_field = _l8
	v.keyboard.field(_l7, func() -> void:
		if TygaZenWishlistTree._looks_like_email(_l8.text.strip_edges()):
			v._submit())
	v.keyboard.field(_l8, v._submit)
	if not _l6:
		_l3.add_child(_l7)
		var _l9 := TygaZenSdkView.gap(8)
		_l3.add_child(_l9)
		_l3.add_child(_l8)
		var _l10 := TygaZenSdkView.gap(8)
		_l3.add_child(_l10)
		v._field_gaps = [_l9, _l10]
	else:
		v.tree_exiting.connect(func() -> void:
			if is_instance_valid(_l7):
				_l7.free()
			if is_instance_valid(_l8):
				_l8.free())
	_l3.add_child(TygaZenSdkView.gap(4))
	var _l11 := main_pill_h()
	var _l12 := v.pill(v.words().line("submit", v.opts.get("submit")), v.C("accent2"), v.C("nodeInk"), v.C("accent2"),
		button_size(), v._submit_pressed, _l11, 12.0, 0.0)
	_l12.name = TygaZenWishlistTree.SUBMIT_NAME
	if v.themed():
		v.themed_pill(_l12, true, _l11, 0, 1.0, -1.0)
	v.submit_button = _l12
	TygaZenNav.mark_primary(_l12)
	_l3.add_child(_l12)
	v._message_gap = TygaZenSdkView.gap(8)
	_l3.add_child(v._message_gap)
	var _l13 := TygaZenSdkView.wrapped(v.text("", body_size(), v.C("dim"), false, null, false, ROLE.BODY), false)
	_l13.name = TygaZenWishlistTree.MESSAGE_NAME
	_l13.visible = false
	v.message = _l13
	_l3.add_child(_l13)
	var _l14: Control = v._message_gap
	_l14.visible = false
	_l13.visibility_changed.connect(func() -> void: _l14.visible = _l13.visible)
	v._panel_note_gap = TygaZenSdkView.gap(6)
	_l3.add_child(v._panel_note_gap)
	v._panel_note = TygaZenSdkView.wrapped(v.text("", caption_size(), v.C("dim"), false, null, false, ROLE.CAPTION), false)
	_l3.add_child(v._panel_note)

	var _l15 := VBoxContainer.new()
	_l15.name = TygaZenWishlistTree.DASH_NAME
	_l15.visible = false
	_l15.add_theme_constant_override("separation", 0)
	v.dash = _l15
	_l2.add_child(_l15)
	v.dash_kicker = v.text("", caption_size(), v.C("info"), true, v._display_font(), false, ROLE.CAPTION)
	_l15.add_child(v.dash_kicker)
	_l15.add_child(TygaZenSdkView.gap(6))
	v.pos_label = v.text("", head_size(), v.C("accent"), true, v._display_font(), false, ROLE.HEADING)
	v.heading_shadow(v.pos_label)
	_l15.add_child(v.pos_label)
	v.pos_sub = TygaZenSdkView.wrapped(v.text("", body_size(), v.C("dim"), false, null, false, ROLE.BODY), false)
	_l15.add_child(v.pos_sub)
	_l15.add_child(TygaZenSdkView.gap(10))
	v.grow_label = TygaZenSdkView.wrapped(v.text("", body_size(), v.C("dim"), false, null, false, ROLE.BODY), false)
	_l15.add_child(v.grow_label)
	_l15.add_child(TygaZenSdkView.gap(10))
	var _l16 := HBoxContainer.new()
	_l16.add_theme_constant_override("separation", 8)
	var _l17 := _field("tz-wishlist-share")
	_l17.editable = false
	_l17.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.share_field = _l17
	v.keyboard.field(_l17)
	_l16.add_child(_l17)
	var _l18 := v.pill(v.words().line("copy"), v.C("info"), v.C("nodeInk"), v.C("info"), button_size(),
		func() -> void: DisplayServer.clipboard_set(_l17.text), 48.0, 12.0, 0.0)
	v._pad_pill(_l18, 16)
	if v.themed():
		v.themed_pill(_l18, false, 48.0, 0, 1.0, 16.0)
	TygaZenSdkView.fit_label_share(_l18)
	v.copy_button = _l18
	_l16.add_child(_l18)
	_l15.add_child(_l16)
	_l15.add_child(TygaZenSdkView.gap(10))
	v.branch_label = v._rich(body_size(), v.C("dim"))
	_l15.add_child(v.branch_label)
	column.add_child(_l0)

func _field(_l0: String) -> LineEdit:
	var _l1 := v._line_edit(_l0, "")
	_l1.custom_minimum_size.y = 48
	_l1.add_theme_font_size_override("font_size", body_size())
	for _l2 in ["normal", "focus", "read_only"]:
		var _l3 := _l1.get_theme_stylebox(_l2) as StyleBoxFlat
		if _l3 != null:
			_l3.content_margin_left = 12
			_l3.content_margin_right = 12
	return _l1

static func _size(_l0: Label, _l1: int) -> void:
	var _l2 := _l0.label_settings
	_l2.font_size = _l1
	_l2.line_spacing = roundf(TygaZenSdkView.LINE_PITCH_EM * _l1) - _l2.font.get_height(_l1)

func show_words() -> void:
	header.modulate.a = 1.0
	v.kicker_label.modulate.a = 1.0

func tick() -> void:
	_keyboard()
	place()
	v._fit_goal()
	v._fit_chips()
	_fades()
	if _scroll_to >= 0:
		list.scroll_vertical = _scroll_to
		_scroll_to = -1
	if _reveal != null:
		_reveal[1] -= 1
		if _reveal[1] <= 0:
			var _l0: TygaZenWishlistTree.TreeNode = _reveal[0]
			_reveal = null
			reveal(_l0)

func safe() -> Rect2:
	var _l0 := v.safe_area()
	var _l1 := v.scale.x if v.scale.x > 0.0 else 1.0
	return Rect2(_l0.position / _l1, _l0.size / _l1)

func place() -> void:
	var _l0 := v.size.x
	var _l1 := v.size.y
	if _l0 <= 1.0 or _l1 <= 1.0:
		return
	var _l2 := safe()
	var _l3 := _l2.size.x
	var _l4 := minf(_l3, COLUMN + 32.0)
	var _l5 := _l2.position.x + (_l3 - _l4) / 2.0 + 16.0
	var _l6 := _l4 - 32.0
	var _l7 := 12.0 + _l2.position.y
	var _l8 := _l1 - 12.0 - maxf(_l1 - _l2.end.y, maxf(0.0, _kb))
	var _l9 := maxf(44.0, bar.get_combined_minimum_size().y)
	_put(bar, Vector2(_l5, _l7), Vector2(_l6, _l9))
	var _l10 := v.panel
	_l10.size = Vector2(_l6, 0)
	var _l11 := _l10.get_combined_minimum_size().y
	_put(_l10, Vector2(_l5, _l8 - _l11), Vector2(_l6, _l11))
	var _l12 := _l7 + _l9 + 12.0
	var _l13 := _l10.position.y - 12.0
	_put(list_wrap, Vector2(_l5, _l12), Vector2(_l6, maxf(0.0, _l13 - _l12)))

static func _put(_l0: Control, _l1: Vector2, _l2: Vector2) -> void:
	if not _l0.position.is_equal_approx(_l1):
		_l0.position = _l1
	if not _l0.size.is_equal_approx(_l2):
		_l0.size = _l2

func _keyboard() -> void:
	var _l0 := v.keyboard.inset_for(v)
	if absf(_l0 - _kb) >= 0.5:
		_kb = _l0
		v._kb_inset = _l0
		if _l0 <= 0.0 and not _made_way.is_empty():
			for _l1 in _made_way:
				if is_instance_valid(_l1):
					(_l1 as Control).visible = true
			_made_way.clear()
			v._set_collapsed(v.collapsed)
		_keep = 8
	if _l0 <= 0.0 or _keep <= 0:
		return
	_keep -= 1
	place()
	if list_wrap.visible and list_wrap.size.y < LIST_MIN:
		list_wrap.visible = false
		_made_way.append(list_wrap)
		_keep = 8
		return
	var _l2 := bar.position.y + bar.size.y + 12.0
	if v.panel.position.y >= _l2 - 0.5:
		return
	for _l3 in [[v._panel_note, v._panel_note_gap], [v._plant_row, _plant_gap]]:
		var _l1: Control = _l3[0]
		if _l1 != null and _l1.visible:
			_l1.visible = false
			_made_way.append(_l1)
			if _l3[1] != null and (_l3[1] as Control).visible:
				(_l3[1] as Control).visible = false
				_made_way.append(_l3[1])
			_keep = 8
			return

func on_list(_l0: Vector2) -> bool:
	if list == null or not list.is_visible_in_tree():
		return false
	var _l1 := list.get_global_transform_with_canvas()
	return Rect2(_l1.origin, list.size * _l1.get_scale()).has_point(_l0)

func render() -> void:
	if list_body == null:
		return
	var _l0 := list.scroll_vertical
	if detail_wrap.get_parent() != null:
		detail_wrap.get_parent().remove_child(detail_wrap)
	for _l1 in list_body.get_children():
		list_body.remove_child(_l1)
		if _l1 != header:
			_l1.queue_free()
	_row_of.clear()
	list_body.add_child(header)
	var _l2: Array = []
	var _l3 := v.ROOT
	if _l3 == null:
		v.visible_nodes = _l2
		return
	_l2.append(_l3)
	var _l4 := v.selected == _l3 and v.show_root_people
	for _l5 in ["margin_left", "margin_right"]:
		detail_wrap.add_theme_constant_override(_l5, 0 if _l4 else 12)
	detail_wrap.add_theme_constant_override("margin_top", 4)
	detail_wrap.add_theme_constant_override("margin_bottom", 12)
	if _l4:
		list_body.add_child(detail_wrap)
	for _l6 in _l3.children:
		_l2.append(_l6)
		list_body.add_child(_section(_l6, _l2))
	v.visible_nodes = _l2
	_scroll_to = _l0

func _section(_l0: TygaZenWishlistTree.TreeNode, _l1: Array) -> Control:
	var _l2 := v._box("tz-wishlist-section-" + _l0.key, 16, 0, 0)
	var _l3 := _l2.get_theme_stylebox("panel") as StyleBoxFlat
	_l3.content_margin_left = 0
	_l3.content_margin_right = 0
	if not v.themed():
		_l3.set_border_width_all(1)
	_l2.add_to_group(SECTION_GROUP)
	_l2.mouse_filter = Control.MOUSE_FILTER_PASS
	var _l4 := VBoxContainer.new()
	_l4.add_theme_constant_override("separation", 0)
	_l2.add_child(_l4)
	var _l5 := _l0.expanded and _l0.loaded
	var _l6 := Button.new()
	_l6.name = "tz-wishlist-row-" + _l0.key
	_l6.add_to_group(SECTION_HEAD_GROUP)
	_flat(_l6)
	_l6.custom_minimum_size.y = row_h()
	_l6.pressed.connect(func() -> void: tap(_l0))
	var _l7 := _inner(_l6, 14, 16, 8, 8, row_h())
	var _l8 := Panel.new()
	_l8.name = STRIPE_NAME
	_l8.custom_minimum_size.x = 4
	_l8.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l8.add_theme_stylebox_override("panel", TygaZenSdkView.box(v._color_for(_l0), Color(0, 0, 0, 0), 0, 2))
	_l7.add_child(_l8)
	_l7.add_child(_space(12))
	var _l9 := TygaZenSdkView.wrapped(v.text(_l0.name, head_size(), v.C("accent") if _l0 == v.selected else v.C("text"), true,
		v._heading_font(), false, ROLE.HEADING), false)
	_l9.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l9.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_l7.add_child(_l9)
	if _l0.upcoming:
		_l7.add_child(_space(8))
		_l7.add_child(_mid(v.text(v.words().line("soon", null, true), caption_size(), v.C("dream"), true, null, false, ROLE.CAPTION)))
	if _l0.harvesters > 0:
		_l7.add_child(_space(8))
		_l7.add_child(_mid(v.text(TygaZenSdkView.n0(_l0.harvesters), head_size(), v.C("harvester"), true, null, false, ROLE.HEADING)))
	var _l10 := _l0.loaded and _l0.children.is_empty()
	if not _l10:
		_l7.add_child(_space(14))
		_l7.add_child(_chevron(_l5, _l0.loading))
	_l4.add_child(_l6)
	_row_of[_l0] = _l6
	if v.selected == _l0:
		_l4.add_child(detail_wrap)
	if _l5:
		_parts(_l4, _l0, 0, _l1)
	return _l2

func _parts(_l0: VBoxContainer, _l1: TygaZenWishlistTree.TreeNode, _l2: int, _l3: Array) -> void:
	if _l1.children.is_empty():
		return
	var _l4 := MarginContainer.new()
	var _l5 := 14 + _l2 * 12
	_l4.add_theme_constant_override("margin_left", _l5)
	_l4.add_theme_constant_override("margin_right", 14)
	_l4.add_theme_constant_override("margin_top", 0 if _l2 > 0 else 2)
	_l4.add_theme_constant_override("margin_bottom", 14)
	_l4.mouse_filter = Control.MOUSE_FILTER_PASS
	var _l6 := HFlowContainer.new()
	_l6.add_theme_constant_override("h_separation", 8)
	_l6.add_theme_constant_override("v_separation", 8)
	_l6.mouse_filter = Control.MOUSE_FILTER_PASS
	_l4.add_child(_l6)
	var _l7 := maxf(80.0, _card_w() - _l5 - 14.0)
	for _l8 in _l1.children:
		_l3.append(_l8)
		_l6.add_child(_pill_for(_l8, _l7))
	_l0.add_child(_l4)
	var _l9 := v.selected
	if _l9 != null and _l9 != _l1 and _l9.parent == _l1:
		_l0.add_child(detail_wrap)
	for _l8 in _l1.children:
		if not _l8.expanded or _l8.children.is_empty():
			continue
		var _l10 := MarginContainer.new()
		_l10.add_theme_constant_override("margin_left", 14 + (_l2 + 1) * 12)
		_l10.add_theme_constant_override("margin_right", 14)
		_l10.add_theme_constant_override("margin_top", 4)
		_l10.add_theme_constant_override("margin_bottom", 6)
		_l10.add_child(TygaZenSdkView.wrapped(v.text(_l8.name, caption_size(), v.C("dim"), true, null, false, ROLE.CAPTION), false))
		_l0.add_child(_l10)
		_parts(_l0, _l8, _l2 + 1, _l3)
	if _l2 == 0:
		_l0.add_child(TygaZenSdkView.gap(6))

func _card_w() -> float:
	var _l0 := list_wrap.size.x if list_wrap != null and list_wrap.size.x > 1.0 else 0.0
	if _l0 <= 1.0:
		var _l1 := safe()
		_l0 = minf(_l1.size.x, COLUMN + 32.0) - 32.0
	return _l0

func _pill_for(_l0: TygaZenWishlistTree.TreeNode, _l1: float) -> Button:
	var _l2 := Button.new()
	_l2.name = "tz-wishlist-node-" + _l0.key
	_l2.add_to_group(NODE_PILL_GROUP)
	var _l3 := v._color_for(_l0)
	var _l4 := _l0 == v.selected
	var _l5 := part_pill_h()
	var _l6 := _l3 if _l4 else v.C("nodeBase").lerp(_l3, 0.4 if _l0.expanded else 0.18)
	_l6.a = 1.0
	var _l7 := _l3 if _l4 else v.C("nodeBase").lerp(_l3, 0.6)
	_l7.a = 1.0
	var _l8 := 2.0 if _l4 or _l0.expanded else 1.0
	for _l9 in ["normal", "hover", "pressed", "focus", "disabled"]:
		var _l10 := _l6
		if _l9 == "pressed":
			_l10 = _l6.darkened(0.18)
		elif _l9 == "hover":
			_l10 = _l6.lerp(Color.WHITE, 0.06)
		var _l11 := TygaZenSdkView.box(_l10, _l7, _l8, _l5 / 2.0)
		_l2.add_theme_stylebox_override(_l9, _l11)
	_l2.focus_mode = Control.FOCUS_NONE
	_l2.mouse_filter = Control.MOUSE_FILTER_PASS
	_l2.pressed.connect(func() -> void: tap(_l0))
	var _l12 := _inner(_l2, 14, 16, 6, 6, _l5)
	var _l13 := v.C("nodeInk") if _l4 else _l3
	var _l14 := not _l0.children.is_empty()
	var _l15 := tall(9, 11, 12)
	var _l16 := Control.new()
	_l16.custom_minimum_size = Vector2(_l15, _l15)
	_l16.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_l16.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l16.draw.connect(func() -> void:
		var _l17 := _l16.size / 2.0
		if _l14:
			_l16.draw_arc(_l17, _l15 / 2.0 - 1.0, 0.0, TAU, 24, _l13, 2.0, true)
		else:
			_l16.draw_circle(_l17, _l15 / 2.0, _l13))
	_l12.add_child(_l16)
	_l12.add_child(_space(10))
	var _l18 := button_size()
	var _l19 := TygaZenSdkView.wrapped(v.text(_l0.name, _l18, v.C("nodeInk") if _l4 else v.C("nodeText"), _l0.kind != "harvester", null, false, ROLE.BUTTON), false)
	_l19.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_l12.add_child(_l19)
	var _l20 := 14.0 + 16.0 + _l15 + 10.0
	if _l0.harvesters > 0 and _l0.kind != "harvester":
		var _l21 := v.text(TygaZenSdkView.n0(_l0.harvesters), _l18, v.C("nodeInk") if _l4 else v.C("harvester"), true, null, false, ROLE.BUTTON)
		_l12.add_child(_space(10))
		_l12.add_child(_mid(_l21))
		_l20 += 10.0 + _text_w(_l21)
	if _l0.upcoming:
		var _l22 := v.text(v.words().line("soon", null, true), caption_size(), v.C("nodeInk") if _l4 else v.C("dream"), true, null, false, ROLE.CAPTION)
		_l12.add_child(_space(10))
		_l12.add_child(_mid(_l22))
		_l20 += 10.0 + _text_w(_l22)
	_l19.custom_minimum_size.x = clampf(_text_w(_l19), 24.0, maxf(24.0, _l1 - _l20))
	_row_of[_l0] = _l2
	return _l2

static func _text_w(_l0: Label) -> float:
	var _l1 := _l0.label_settings
	return ceilf(_l1.font.get_string_size(_l0.text, HORIZONTAL_ALIGNMENT_LEFT, -1, _l1.font_size).x) + 1.0

static func _flat(_l0: Button) -> void:
	var _l1 := StyleBoxEmpty.new()
	for _l2 in ["normal", "hover", "pressed", "focus", "disabled"]:
		_l0.add_theme_stylebox_override(_l2, _l1)
	_l0.focus_mode = Control.FOCUS_NONE
	_l0.mouse_filter = Control.MOUSE_FILTER_PASS
	_l0.text = ""
	_l0.button_down.connect(func() -> void: _l0.modulate.a = 0.8)
	_l0.button_up.connect(func() -> void: _l0.modulate.a = 1.0)

static func _inner(_l0: Button, _l1: float, _l2: float, _l3: float, _l4: float, _l5: float) -> HBoxContainer:
	var _l6 := MarginContainer.new()
	_l6.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l6.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l6.add_theme_constant_override("margin_left", int(_l1))
	_l6.add_theme_constant_override("margin_right", int(_l2))
	_l6.add_theme_constant_override("margin_top", int(_l3))
	_l6.add_theme_constant_override("margin_bottom", int(_l4))
	var _l7 := HBoxContainer.new()
	_l7.add_theme_constant_override("separation", 0)
	_l7.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l6.add_child(_l7)
	_l0.add_child(_l6)
	var _l8 := func() -> void:
		var _l9 := _l6.get_combined_minimum_size()
		_l0.custom_minimum_size = Vector2(_l9.x, maxf(_l5, _l9.y))
	_l6.minimum_size_changed.connect(_l8)
	_l8.call()
	return _l7

static func _space(_l0: float) -> Control:
	var _l1 := Control.new()
	_l1.custom_minimum_size.x = _l0
	_l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return _l1

static func _mid(_l0: Label) -> Label:
	_l0.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return _l0

func _chevron(_l0: bool, _l1: bool) -> Control:
	var _l2 := tall(12, 14, 14)
	var _l3 := Control.new()
	_l3.custom_minimum_size = Vector2(_l2, _l2)
	_l3.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_l3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l3.modulate.a = 0.4 if _l1 else 1.0
	var _l4 := v.C("dim")
	_l3.draw.connect(func() -> void:
		var _l5 := PackedVector2Array([Vector2(1, _l2 * 0.32), Vector2(_l2 / 2.0, _l2 * 0.75), Vector2(_l2 - 1, _l2 * 0.32)]) if _l0 \
			else PackedVector2Array([Vector2(_l2 * 0.32, 1), Vector2(_l2 * 0.75, _l2 / 2.0), Vector2(_l2 * 0.32, _l2 - 1)])
		_l3.draw_polyline(_l5, _l4, 2.0, true))
	return _l3

func tap(_l0: TygaZenWishlistTree.TreeNode) -> void:
	if _l0.loading:
		return
	var _l1 := row_of(_l0)
	if not _l0.loaded and _l1 != null:
		_l1.modulate.a = 0.6
	var _l2 := v.client
	await v._toggle(_l0)
	if not is_instance_valid(v) or v.client != _l2 or v._portrait != self:
		return
	render()
	reveal_soon(v.selected if v.selected != null else _l0)

func reveal_soon(_l0: TygaZenWishlistTree.TreeNode) -> void:
	if _l0 != null:
		_reveal = [_l0, 3]

func _y_in_body(_l0: Control) -> float:
	return (list_body.get_global_transform().affine_inverse() * _l0.get_global_transform()).origin.y

func reveal(_l0: TygaZenWishlistTree.TreeNode) -> void:
	if list == null:
		return
	var _l1: Control = detail_wrap if _l0 == v.ROOT and v.show_root_people else row_of(_l0)
	if _l1 == null or not _l1.is_inside_tree():
		return
	var _l2 := list.size.y
	if _l2 <= 1.0:
		return
	var _l3 := _y_in_body(_l1)
	var _l4 := detail_wrap.is_inside_tree() and detail_wrap.visible
	var _l5 := maxf(_l3 + _l1.size.y, _y_in_body(detail_wrap) + detail_wrap.size.y) if _l4 else _l3 + _l1.size.y
	var _l6: Control = null
	var _l7 := _l1.get_parent()
	while _l7 != null and _l7 != list_body:
		if _l7 is Control and (_l7 as Control).is_in_group(SECTION_GROUP):
			_l6 = _l7
			break
		_l7 = _l7.get_parent()
	if _l6 != null:
		var _l8 := _y_in_body(_l6)
		if _l1.is_in_group(SECTION_HEAD_GROUP) and _l0.expanded:
			_l5 = maxf(_l5, _l8 + _l6.size.y)
		if _l5 - _l8 <= _l2 - 16.0 or _l3 + _l1.size.y - _l8 <= _l2 - 160.0:
			_l3 = _l8
			_l5 = minf(_l5, _l8 + _l2 - 16.0)
	var _l9 := float(list.scroll_vertical)
	var _l10 := _l9
	if _l3 < _l9 + 4.0:
		_l10 = _l3 - 8.0
	elif _l5 > _l9 + _l2 - 4.0:
		_l10 = minf(_l3 - 8.0, _l5 - _l2 + 8.0)
	_l10 = clampf(_l10, 0.0, maxf(0.0, list_body.size.y - _l2))
	if absf(_l10 - _l9) < 1.0:
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	if v.reduced:
		list.scroll_vertical = roundi(_l10)
		return
	_tween = list.create_tween()
	_tween.tween_property(list, "scroll_vertical", roundi(_l10), 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _fade(_l0: bool) -> Control:
	var _l1 := Control.new()
	_l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l1.anchor_right = 1.0
	if _l0:
		_l1.offset_bottom = 28
	else:
		_l1.anchor_top = 1.0
		_l1.anchor_bottom = 1.0
		_l1.offset_top = -28
	_l1.visible = false
	var _l2 := Color(v.C("background"), 1.0)
	var _l3 := Color(_l2, 0.0)
	_l1.draw.connect(func() -> void:
		var _l4 := _l1.size.x
		var _l5 := _l1.size.y
		var _l6 := _l2 if _l0 else _l3
		var _l7 := _l3 if _l0 else _l2
		_l1.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(_l4, 0), Vector2(_l4, _l5), Vector2(0, _l5)]), PackedColorArray([_l6, _l6, _l7, _l7])))
	return _l1

func _fades() -> void:
	if list == null:
		return
	var _l0 := float(list.scroll_vertical)
	var _l1 := list_body.size.y - list.size.y
	var _l2 := _l0 > 1.0
	var _l3 := _l1 - _l0 > 1.0
	if fade_top.visible != _l2:
		fade_top.visible = _l2
	if fade_bottom.visible != _l3:
		fade_bottom.visible = _l3

func show_resting() -> void:
	if list_body == null:
		return
	for _l0 in list_body.get_children():
		list_body.remove_child(_l0)
		if _l0 != header:
			_l0.queue_free()
	list_body.add_child(header)
	var _l1 := MarginContainer.new()
	_l1.name = RESTING_NAME
	_l1.add_theme_constant_override("margin_top", 24)
	_l1.add_theme_constant_override("margin_left", 16)
	_l1.add_theme_constant_override("margin_right", 16)
	_l1.add_child(TygaZenSdkView.wrapped(v.text(v.words().line("resting"), body_size(), v.C("dim"), false, null, false, ROLE.BODY)))
	list_body.add_child(_l1)

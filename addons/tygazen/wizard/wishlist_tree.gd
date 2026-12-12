class_name TygaZenWishlistTree
extends TygaZenSdkView

const LAYOUT := {
	"edge": 12,
	"box_side": 17, "box_top": 12, "box_bottom": 12,
	"goal_top": 20, "goal_bottom": 13,
	"goal_bar": 12, "bar_chips": 7,
	"count_next": 11, "next_gate": 10, "gate_pad_y": 4,
	"chip_gap": 6, "chip_pad": 8, "chip_pad_y": 8, "chip_flag": 6, "see_all_gap": 6, "see_all_h": 32, "see_all_pad": 10,
	"detail_top": 18, "detail_bottom": 20, "badge_top": 4, "badge_bottom": 3, "badge_kind": 8, "kind_name": 11,
	"name_blurb": 11, "blurb_meta": 15, "name_meta": 14,
	"meta_people": 14, "people_line": 12, "people_head": 8, "person_h": 30, "person_pad_y": 8, "person_gap": 6, "people_more": 8,
	"detail_close": 44, "detail_close_inset": 4, "detail_w": 300, "sheet_share": 0.45,
	"panel_top": 20, "panel_bottom": 19, "kicker": 17, "heading_lead": 14, "lead_plant": 19, "plant_fields": 16,
	"field_field": 8, "field_submit": 12, "submit_inset": 3, "submit_message": 19, "compact_message": 15, "message_note": 13, "panel_w": 360,
	"crumbs_pad": 4, "crumbs_under": 8,
	"close_left": 12, "close_top": 12, "close_h": 40, "close_pad": 14,
	"recentre_right": 16, "recentre_h": 40, "recentre_pad": 14, "recentre_above": 10,
	"hint_gap": 8,
	"pill_gap": 8,
	"dot_label": 8,
}

const ROOT_NAME := "tz-wishlist"
const FIELD_NAME := "tz-wishlist-field"
const GOAL_NAME := "tz-wishlist-goal"
const DETAIL_NAME := "tz-wishlist-detail"
const PANEL_NAME := "tz-wishlist-panel"
const EMAIL_NAME := "tz-wishlist-email"
const HANDLE_NAME := "tz-wishlist-handle"
const SUBMIT_NAME := "tz-wishlist-submit"
const MESSAGE_NAME := "tz-wishlist-message"
const CRUMBS_NAME := "tz-wishlist-crumbs"
const PLANT_NAME := "tz-wishlist-plant"
const DASH_NAME := "tz-wishlist-dash"
const CLOSE_NAME := "tz-wishlist-close"
const SUPPORTERS_NAME := "tz-wishlist-supporters"
const SEE_ALL_NAME := "tz-wishlist-see-all"
const PEOPLE_NAME := "tz-wishlist-people"
const DETAIL_CLOSE_NAME := "tz-wishlist-detail-close"
const RECENTRE_NAME := "tz-wishlist-recentre"
const DETAIL_BODY_NAME := "tz-wishlist-detail-body"
const HINT_NAME := "tz-wishlist-hint"
const MORE_NAME := "tz-wishlist-people-more"
const CHIP_GROUP := "tz-wishlist-chip"
const PERSON_GROUP := "tz-wishlist-person"
const NARROW_WIDTH := 900.0

const LEVEL_GAP := 200.0
const SPRING := 40.0
const DAMPING := 7.5
const REPULSE := 78.0
const DRIFT := 4.0
const REST_STEP := 0.01
const REST_SNAP := 0.25
const REST_FRAMES := 24

class TreeNode:
	extends RefCounted
	var key := ""
	var name := ""
	var kind := ""
	var blurb := ""
	var public_id := ""
	var harvesters := 0
	var ref_count := 0
	var depth := 0
	var upcoming := false
	var parent: TreeNode
	var children: Array = []
	var people: Array = []
	var expanded := false
	var loaded := false
	var loading := false
	var dragged := false
	var tx := 0.0
	var ty := 0.0
	var vx := NAN
	var vy := 0.0
	var velx := 0.0
	var vely := 0.0
	var scale := 1.0
	var dx := 0.0
	var dy := 0.0
	var sw := 0.0
	var sh := 0.0

var client: TygaZenWishlistClient
var reduced := false
var narrow := false
var collapsed := false
var _message_gap: Control
var milestones := true
var field: Control
var detail: PanelContainer
var detail_body: ScrollContainer
var crumbs: PanelContainer
var crumbs_row: HFlowContainer
var goal: PanelContainer
var panel: PanelContainer
var capture: VBoxContainer
var dash: VBoxContainer
var goal_count: Label
var goal_next: Label
var goal_gate: Label
var _goal_gate_box: PanelContainer
var _goal_v: VBoxContainer
var _goal_row: HBoxContainer
var _next_col: VBoxContainer
var _next_gap: Control
var _bar_gap: Control
var _next_full := ""
var _count_base := 0
var _fit_key := ""
var goal_fill: ColorRect
var goal_bar: Control
var sup_row: HBoxContainer
var sup_chips: Control
var see_all: Button
var plant_label: Label
var message: Label
var detail_kind: Label
var detail_name: Label
var detail_blurb: Label
var detail_meta: RichTextLabel
var detail_badge: Label
var detail_badge_box: PanelContainer
var detail_close: Button
var people_box: VBoxContainer
var people_head: Label
var people_list: VBoxContainer
var _detail_v: VBoxContainer
var _blurb_gap: Control
var _meta_gap: Control
var _panel_lead: Control
var _panel_lead_gap: Control
var _panel_note: Control
var _panel_note_gap: Control
var _field_gaps: Array = []
var pos_label: Label
var pos_sub: Label
var branch_label: RichTextLabel
var email_field: LineEdit
var handle_field: LineEdit
var share_field: LineEdit
var submit_button: Button
var close_button: Button
var recentre_button: Button
var hint_label: Label

var ROOT: TreeNode
var selected: TreeNode
var hover: TreeNode
var visible_nodes: Array = []
var hidden_nodes: Dictionary = {}
var show_root_people := false
var painted_total := 0
var pill_font := 14
var cam_x := 0.0
var cam_y := 0.0
var cam_z := 1.0
var _fitted := Vector2.ZERO
var _last_free := ""
var _goal_ratio := 0.0
var _tweens: Array = []
var _particles: Array = []
var plant_key := ""
var _clock := 0.0
var ticks := 0
var redraws := 0
var _awake := false
var _wake_asked := false
var _fresh := true
var _rest_time := 0.0
var _fonts: Dictionary = {}
var _widths: Dictionary = {}
var _pts: Dictionary = {}
var _down: Variant = null
var _panned := false
var _pinch: Variant = null
var _left_edge := Color.TRANSPARENT

static func show_tree(_l0: Node, _l1: Dictionary = {}, _l2: Callable = Callable()) -> TygaZenWishlistTree:
	var v := TygaZenWishlistTree.new()
	v.z = _l0
	v.opts = _l1
	v.on_close = _l2
	return host(v, _l0 if _l0 != null else (Engine.get_main_loop() as SceneTree).root, "TygaZenWishlist") as TygaZenWishlistTree

static func build(_l0: Control, _l1: Dictionary = {}, _l2: Node = null) -> TygaZenWishlistTree:
	var v := TygaZenWishlistTree.new()
	v.z = _l2
	v.opts = _l1
	_l0.add_child(v)
	return v

func _device_points() -> bool:
	return true

func nodes() -> Array:
	return visible_nodes

func tap(n: TreeNode) -> void:
	await _toggle(n)

func _noun() -> String:
	return _os("noun", "Supporter")

func _lower() -> String:
	return _noun().to_lower()

func _field_word() -> String:
	return _os("field", "the whole field")

func _member() -> bool:
	return not _os("personaKey").is_empty()

func _compact() -> bool:
	return narrow and not _member()

func C(k: String) -> Color:
	match k:
		"background": return _c(k, Color8(0x1C, 0x1F, 0x27))
		"root": return _c(k, Color8(0xC9, 0xCC, 0xD6))
		"branch": return _c(k, Color8(0xFF, 0x4F, 0xA3))
		"content": return _c(k, Color8(0xFF, 0xD2, 0x3F))
		"harvester": return _c(k, Color8(0xA6, 0xF3, 0x4A))
		"dream": return _c(k, Color8(0xB3, 0x4F, 0xFF))
		"link": return _c(k, Color(1, 1, 1, 0.16))
		"nodeText": return _c(k, Color.WHITE)
		"nodeBase": return _c(k, Color8(0x22, 0x24, 0x2C))
		"nodeInk": return _c(k, Color8(0x14, 0x16, 0x1B))
		"plate": return _c(k, Color8(0xC4, 0xCE, 0xDC))
		"plateGlow": return _c(k, Color8(0xA6, 0xF3, 0x4A))
		"panel": return _c(k, Color8(0x1C, 0x1E, 0x25, 0xF0))
		"line": return _c(k, Color(1, 1, 1, 0.18))
		"field": return _c(k, Color8(0x0A, 0x0B, 0x0F, 0x8C))
		"text": return _c(k, Color8(0xF4, 0xF6, 0xFA))
		"dim": return _c(k, Color8(0xA9, 0xB1, 0xC2))
		"accent": return _c(k, Color8(0xFF, 0xD2, 0x3F))
		"accent2": return _c(k, Color8(0xA6, 0xF3, 0x4A))
		"info": return _c(k, Color8(0x5C, 0xC8, 0xFF))
		"error": return _c(k, Color8(0xFF, 0x7A, 0x7A))
	return Color.MAGENTA

func _saucer_on() -> bool:
	var _l0: Variant = opts.get("colors")
	return not (_l0 is Dictionary and _l0.get("saucer") == false)

func _ready() -> void:
	name = ROOT_NAME
	clip_contents = true
	reduced = opts.get("reducedMotion") == true
	milestones = opts.get("milestones") != false
	pill_font = pill_floor()
	var _l0 := _facade()
	client = TygaZenWishlistClient.new(_l0.Client if _l0 != null and _l0.get("Client") != null else null)
	var _l1 := ColorRect.new()
	_l1.color = C("background")
	_l1.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_l1)
	field = Control.new()
	field.name = FIELD_NAME
	field.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	field.mouse_filter = Control.MOUSE_FILTER_STOP
	field.clip_contents = true
	field.draw.connect(_paint)
	field.gui_input.connect(_input_on_field)
	field.mouse_exited.connect(func() -> void:
		if hover != null:
			hover = null
			wake())
	field.resized.connect(wake)
	add_child(field)
	_compose_goal()
	_compose_crumbs()
	_compose_panel()
	_compose_detail()
	hint_label = wrapped(text(_os("hint"), 12, C("dim")))
	hint_label.name = HINT_NAME
	hint_label.modulate.a = 0.8
	hint_label.visible = false
	add_child(hint_label)
	recentre_button = pill(_os("recentre", "Recentre"), C("panel"), C("text"), C("line"), 12, _recentre, _gap("recentre_h"), 20.0, 2.0)
	recentre_button.name = RECENTRE_NAME
	_pad_pill(recentre_button, _gap("recentre_pad"))
	recentre_button.visible = false
	add_child(recentre_button)
	if full_screen:
		close_button = pill(_os("close", "Close"), _opaque(C("panel")), C("text"), C("line"), 14, close, _gap("close_h"), 20.0, 1.0)
		_pad_pill(close_button, _gap("close_pad"))
		close_button.name = CLOSE_NAME
		close_button.add_theme_font_override("font", font_of(_body_font(), false))
		add_child(close_button)
	narrow = _view_w() <= NARROW_WIDTH
	_apply_narrow()
	resized.connect(wake)
	for c: Control in [goal, panel, detail, crumbs, hint_label]:
		c.minimum_size_changed.connect(wake)
		c.visibility_changed.connect(wake)
	var _l2 := _body_font()
	if _l2 != null:
		_l2.changed.connect(_font_changed)
	_awake = true
	_fresh = true
	set_process(true)
	_boot()

func wake() -> void:
	_wake_asked = true
	if _awake or not is_inside_tree():
		return
	_awake = true
	_fresh = true
	set_process(true)

func frame_loop_running() -> bool:
	return _awake

func _font_changed() -> void:
	_fonts.clear()
	_widths.clear()
	_fit_key = ""
	_layout()
	wake()

func _view_w() -> float:
	return size.x if size.x > 1.0 else 800.0

func _view_h() -> float:
	return size.y if size.y > 1.0 else 600.0

static func _opaque(_l0: Color) -> Color:
	return Color(_l0, 1.0)

func _pad_pill(_l0: Button, _l1: float) -> void:
	for _l2 in ["normal", "hover", "pressed", "focus", "disabled"]:
		var _l3 := _l0.get_theme_stylebox(_l2) as StyleBoxFlat
		_l3.content_margin_left = _l1
		_l3.content_margin_right = _l1

func _box(n: String, _l0: float, _l1 := -1.0, _l2 := -1.0) -> PanelContainer:
	var _l3 := PanelContainer.new()
	_l3.name = n
	var _l4 := box(_opaque(C("panel")), C("line"), 2, _l0)
	_l4.content_margin_left = _gap("box_side")
	_l4.content_margin_right = _gap("box_side")
	_l4.content_margin_top = _l1 if _l1 >= 0.0 else _gap("box_top")
	_l4.content_margin_bottom = _l2 if _l2 >= 0.0 else _gap("box_bottom")
	_l3.add_theme_stylebox_override("panel", _l4)
	_l3.mouse_filter = Control.MOUSE_FILTER_STOP
	return _l3

func _compose_goal() -> void:
	goal = _box(GOAL_NAME, 14, _gap("goal_top"), _gap("goal_bottom"))
	_goal_v = VBoxContainer.new()
	_goal_v.add_theme_constant_override("separation", 0)
	goal.add_child(_goal_v)
	_goal_row = HBoxContainer.new()
	_goal_row.add_theme_constant_override("separation", 8)
	goal_count = text(_count(0), 13, C("accent"), true, _display_font())
	goal_count.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	goal_count.autowrap_mode = TextServer.AUTOWRAP_OFF
	_count_base = goal_count.label_settings.font_size
	_goal_row.add_child(goal_count)
	_next_col = VBoxContainer.new()
	_next_col.add_theme_constant_override("separation", int(_gap("next_gate")))
	_next_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_next_col.custom_minimum_size.x = 60
	goal_next = wrapped(text("", 12, C("dim")), false)
	goal_next.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_next_col.add_child(goal_next)
	_goal_gate_box = PanelContainer.new()
	_goal_gate_box.size_flags_horizontal = Control.SIZE_SHRINK_END
	var _l0 := box(Color(0, 0, 0, 0), C("accent"), 1, 6)
	_l0.content_margin_left = 7
	_l0.content_margin_right = 7
	_l0.content_margin_top = _gap("gate_pad_y")
	_l0.content_margin_bottom = _gap("gate_pad_y")
	_goal_gate_box.add_theme_stylebox_override("panel", _l0)
	goal_gate = text("", 10, C("accent"), true, _display_font())
	_goal_gate_box.add_child(goal_gate)
	_goal_gate_box.visible = false
	_next_col.add_child(_goal_gate_box)
	_goal_row.add_child(_next_col)
	_goal_v.add_child(_goal_row)
	_next_gap = gap(_gap("count_next"))
	_next_gap.visible = false
	_goal_v.add_child(_next_gap)
	_bar_gap = gap(_gap("goal_bar"))
	_goal_v.add_child(_bar_gap)
	goal_bar = Panel.new()
	goal_bar.custom_minimum_size = Vector2(0, 8)
	goal_bar.add_theme_stylebox_override("panel", box(C("field"), Color(0, 0, 0, 0), 0, 4))
	goal_bar.clip_contents = true
	goal_fill = ColorRect.new()
	goal_fill.color = C("accent2")
	goal_fill.size = Vector2(0, 8)
	goal_bar.add_child(goal_fill)
	goal_bar.resized.connect(func() -> void: goal_fill.size = Vector2(goal_bar.size.x * _goal_ratio, 8))
	_goal_v.add_child(goal_bar)
	_bar_gap.visible = milestones
	goal_bar.visible = milestones
	_next_col.visible = milestones
	sup_row = HBoxContainer.new()
	sup_row.name = SUPPORTERS_NAME
	sup_row.add_theme_constant_override("separation", int(_gap("see_all_gap")))
	sup_row.visible = false
	sup_chips = Control.new()
	sup_chips.clip_contents = true
	sup_chips.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sup_chips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sup_row.add_child(sup_chips)
	see_all = Button.new()
	see_all.name = SEE_ALL_NAME
	see_all.text = _os("seeAll", "See all")
	see_all.focus_mode = Control.FOCUS_NONE
	see_all.custom_minimum_size = Vector2(0, _gap("see_all_h"))
	see_all.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for _l1 in ["normal", "hover", "pressed", "focus"]:
		var _l2 := box(Color(0, 0, 0, 0) if _l1 != "hover" else Color(C("accent2"), 0.08), C("accent2"), 1, 16)
		_l2.content_margin_left = _gap("see_all_pad")
		_l2.content_margin_right = _gap("see_all_pad")
		see_all.add_theme_stylebox_override(_l1, _l2)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		see_all.add_theme_color_override(k, C("accent2"))
	var _l3 := style.text_size(12, tier)
	see_all.add_theme_font_override("font", font_of(_body_font(), true, _l3))
	see_all.add_theme_font_size_override("font_size", _l3)
	see_all.pressed.connect(show_all)
	sup_row.add_child(see_all)
	var _l4 := gap(_gap("bar_chips"))
	_l4.set_meta("sup_gap", true)
	_goal_v.add_child(_l4)
	_goal_v.add_child(sup_row)
	sup_row.visibility_changed.connect(func() -> void: _l4.visible = sup_row.visible)
	_l4.visible = false
	add_child(goal)

func _compose_crumbs() -> void:
	crumbs = _box(CRUMBS_NAME, 20, _gap("crumbs_pad"), _gap("crumbs_pad"))
	crumbs_row = HFlowContainer.new()
	crumbs_row.add_theme_constant_override("h_separation", 0)
	crumbs_row.add_theme_constant_override("v_separation", 0)
	crumbs.add_child(crumbs_row)
	crumbs.visible = false
	add_child(crumbs)

func _compose_panel() -> void:
	panel = _box(PANEL_NAME, 18, _gap("panel_top"), _gap("panel_bottom"))
	var _l0 := VBoxContainer.new()
	_l0.add_theme_constant_override("separation", 0)
	panel.add_child(_l0)
	capture = VBoxContainer.new()
	capture.add_theme_constant_override("separation", 0)
	_l0.add_child(capture)
	capture.add_child(_kicker(_os("kicker", "WISHLIST NOW")))
	capture.add_child(text(_os("heading", "Plant your vote"), 22, C("accent"), true))
	_panel_lead_gap = gap(_gap("heading_lead"))
	capture.add_child(_panel_lead_gap)
	var _l1 := _member()
	var _l2 := wrapped(text(_os("memberLead", "You are signed in: one tap and we mail your confirm link to your own address.") if _l1
		else _os("lead", "Join the field and be first in. Confirm once, no account needed."), 14, C("dim")), false)
	_panel_lead = _l2
	capture.add_child(_l2)
	capture.add_child(gap(_gap("lead_plant")))
	var _l3 := HBoxContainer.new()
	_l3.add_theme_constant_override("separation", 0)
	_l3.add_child(text("Planting on: ", 13, C("dim")))
	plant_label = wrapped(text(_field_word(), 13, C("accent2"), true), false)
	plant_label.name = PLANT_NAME
	plant_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l3.add_child(plant_label)
	capture.add_child(_l3)
	var _l4 := gap(_gap("plant_fields"))
	capture.add_child(_l4)
	handle_field = _line_edit(HANDLE_NAME, _noun() + " name (optional)")
	handle_field.max_length = 24
	email_field = _line_edit(EMAIL_NAME, "you@example.com")
	if not _l1:
		capture.add_child(handle_field)
		var _l5 := gap(_gap("field_field"))
		capture.add_child(_l5)
		capture.add_child(email_field)
		var _l6 := gap(_gap("field_submit"))
		capture.add_child(_l6)
		_field_gaps = [_l5, _l6]
	else:
		tree_exiting.connect(func() -> void:
			handle_field.free()
			email_field.free())
	submit_button = pill(_os("submit", "Wishlist"), C("accent2"), C("nodeInk"), C("accent2"), 14, _submit_pressed, 46.0, 10.0, 0.0)
	submit_button.name = SUBMIT_NAME
	var _l7 := MarginContainer.new()
	_l7.add_theme_constant_override("margin_left", int(_gap("submit_inset")))
	_l7.add_theme_constant_override("margin_right", int(_gap("submit_inset")))
	_l7.add_child(submit_button)
	capture.add_child(_l7)
	_message_gap = gap(_gap("submit_message"))
	capture.add_child(_message_gap)
	message = wrapped(text("", 13, C("dim")), false)
	message.name = MESSAGE_NAME
	capture.add_child(message)
	message.visible = false
	_panel_note_gap = gap(_gap("message_note"))
	capture.add_child(_panel_note_gap)
	_panel_note = wrapped(text(_os("note", "Double opt-in. One email to confirm, then only news that matters. We never show your email on the field."), 11, C("dim")), false)
	capture.add_child(_panel_note)

	dash = VBoxContainer.new()
	dash.name = DASH_NAME
	dash.visible = false
	dash.add_theme_constant_override("separation", 0)
	_l0.add_child(dash)
	dash.add_child(_kicker("YOU ARE IN THE FIELD"))
	pos_label = text("", 20, C("accent"), true, _display_font())
	dash.add_child(pos_label)
	pos_sub = text("", 12, C("dim"))
	dash.add_child(pos_sub)
	dash.add_child(gap(10))
	dash.add_child(wrapped(text("Grow your branch. Every %s you recruit sprouts under you." % _lower(), 13, C("dim")), false))
	dash.add_child(gap(8))
	var _l8 := HBoxContainer.new()
	share_field = _line_edit("tz-wishlist-share", "")
	share_field.editable = false
	share_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l8.add_child(share_field)
	var _l9 := pill("Copy", C("info"), C("nodeInk"), C("info"), 14, func() -> void: DisplayServer.clipboard_set(share_field.text), 42.0, 10.0, 0.0)
	_l8.add_child(_l9)
	dash.add_child(_l8)
	dash.add_child(gap(8))
	branch_label = _rich(13, C("dim"))
	dash.add_child(branch_label)
	add_child(panel)

func _compose_detail() -> void:
	detail = _box(DETAIL_NAME, 16, _gap("detail_top"), _gap("detail_bottom"))
	detail.visible = false
	detail_body = ScrollContainer.new()
	detail_body.name = DETAIL_BODY_NAME
	detail_body.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	detail_body.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	detail.add_child(detail_body)
	_detail_v = VBoxContainer.new()
	_detail_v.add_theme_constant_override("separation", 0)
	_detail_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_body.add_child(_detail_v)
	var _l0 := _detail_v
	detail_badge_box = PanelContainer.new()
	detail_badge_box.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	detail_badge = text("", 10, C("accent2"), true)
	detail_badge_box.add_child(detail_badge)
	_l0.add_child(detail_badge_box)
	detail_kind = text("", 11, C("info"), true, _display_font())
	_l0.add_child(gap(_gap("badge_kind")))
	_l0.add_child(detail_kind)
	_l0.add_child(gap(_gap("kind_name")))
	var _l1 := MarginContainer.new()
	_l1.add_theme_constant_override("margin_right", 40)
	detail_name = wrapped(text("", 18, C("accent"), true), false)
	_l1.add_child(detail_name)
	_l0.add_child(_l1)
	detail_blurb = wrapped(text("", 14, C("text")), false)
	_blurb_gap = gap(_gap("name_blurb"))
	_l0.add_child(_blurb_gap)
	_l0.add_child(detail_blurb)
	detail_meta = _rich(12, C("dim"))
	_meta_gap = gap(_gap("blurb_meta"))
	_l0.add_child(_meta_gap)
	_l0.add_child(detail_meta)
	people_box = VBoxContainer.new()
	people_box.name = PEOPLE_NAME
	people_box.add_theme_constant_override("separation", 0)
	people_box.add_child(gap(_gap("meta_people")))
	var _l2 := ColorRect.new()
	_l2.color = C("line")
	_l2.custom_minimum_size = Vector2(0, 1)
	_l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	people_box.add_child(_l2)
	people_box.add_child(gap(_gap("people_line")))
	people_head = text("", 12, C("dim"), true)
	people_box.add_child(people_head)
	people_box.add_child(gap(_gap("people_head")))
	people_list = VBoxContainer.new()
	people_list.add_theme_constant_override("separation", 0)
	people_box.add_child(people_list)
	_l0.add_child(people_box)
	detail.draw.connect(_detail_edge)
	add_child(detail)
	detail_close = Button.new()
	detail_close.name = DETAIL_CLOSE_NAME
	detail_close.text = "×"
	detail_close.tooltip_text = _os("close", "Close")
	detail_close.focus_mode = Control.FOCUS_NONE
	detail_close.flat = true
	var _l3 := StyleBoxEmpty.new()
	for _l4 in ["normal", "hover", "pressed", "focus"]:
		detail_close.add_theme_stylebox_override(_l4, _l3)
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		detail_close.add_theme_color_override(k, C("dim"))
	detail_close.add_theme_font_size_override("font_size", 24)
	detail_close.add_theme_font_override("font", font_of(_body_font(), false))
	detail_close.custom_minimum_size = Vector2(_gap("detail_close"), _gap("detail_close"))
	detail_close.visible = false
	detail_close.pressed.connect(close_detail)
	add_child(detail_close)

func _kicker(_l0: String) -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.add_child(text(_l0, 10, C("info"), true, _display_font()))
	v.add_child(gap(_gap("kicker")))
	return v

func _rich(_l0: float, _l1: Color) -> RichTextLabel:
	var _l2 := RichTextLabel.new()
	_l2.bbcode_enabled = true
	_l2.fit_content = true
	_l2.scroll_active = false
	_l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l2.add_theme_color_override("default_color", _l1)
	var _l3 := style.text_size(_l0, tier)
	for k in ["normal_font_size", "bold_font_size"]:
		_l2.add_theme_font_size_override(k, _l3)
	_l2.add_theme_font_override("normal_font", font_of(_body_font(), false))
	_l2.add_theme_font_override("bold_font", font_of(_body_font(), true, _l3))
	_l2.add_theme_constant_override("line_separation", int(roundf(LINE_PITCH_EM * _l3) - font_of(_body_font(), false).get_height(_l3)))
	return _l2

func _line_edit(n: String, _l0: String) -> LineEdit:
	var t := LineEdit.new()
	t.name = n
	t.placeholder_text = _l0
	t.custom_minimum_size = Vector2(0, 42)
	for _l1 in ["normal", "focus", "read_only"]:
		var _l2 := box(C("field"), C("line") if _l1 != "focus" else C("accent2"), 2, 10)
		_l2.content_margin_left = 10
		_l2.content_margin_right = 10
		t.add_theme_stylebox_override(_l1, _l2)
	t.add_theme_color_override("font_color", C("text"))
	t.add_theme_color_override("font_uneditable_color", C("text"))
	t.add_theme_color_override("font_placeholder_color", Color(C("text"), 0.92))
	t.add_theme_font_override("font", font_of(_body_font(), false))
	t.add_theme_font_size_override("font_size", style.text_size(14, tier))
	return t

func _apply_narrow() -> void:
	_set_collapsed(_compact())
	var _l0: Node = _goal_v if narrow else _goal_row
	if _next_col.get_parent() != _l0:
		_next_col.get_parent().remove_child(_next_col)
		if narrow:
			_goal_v.add_child(_next_col)
			_goal_v.move_child(_next_col, _next_gap.get_index() + 1)
		else:
			_goal_row.add_child(_next_col)
	_next_gap.visible = narrow and milestones
	goal_next.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if narrow else HORIZONTAL_ALIGNMENT_RIGHT
	_goal_gate_box.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if narrow else Control.SIZE_SHRINK_END
	_fit_key = ""

func _set_collapsed(_l0: bool) -> void:
	collapsed = _l0
	if not _member():
		handle_field.visible = not _l0
		email_field.visible = not _l0
		for _l1 in _field_gaps:
			_l1.visible = not _l0
	_panel_lead.visible = not _l0
	_panel_lead_gap.visible = not _l0
	_panel_note.visible = not _l0
	_panel_note_gap.visible = not _l0
	_message_gap.custom_minimum_size.y = _gap("compact_message") if _l0 else _gap("submit_message")

func _place_panels() -> void:
	var _l0 := size.x
	var _l1 := size.y
	var _l2 := _gap("edge")
	var _l3 := _l0 <= NARROW_WIDTH
	if _l3 != narrow:
		narrow = _l3
		_apply_narrow()
		_layout()
	if close_button != null:
		close_button.position = Vector2(_gap("close_left"), _gap("close_top"))
		close_button.size = close_button.get_combined_minimum_size()
	var _l4 := minf(520.0, _l0 * (0.70 if _l3 else 0.60))
	var _l5 := _l0 * (0.58 if _l3 else 0.50) - _l4 / 2.0
	goal.position = Vector2(_l5, _l2)
	goal.size = Vector2(_l4, 0)
	_fit_goal()
	goal.size = Vector2(_l4, goal.get_combined_minimum_size().y)
	_fit_chips()
	var _l6 := goal.position.y + goal.size.y
	var _l7 := _l6
	hint_label.visible = not _l3 and not _os("hint").is_empty()
	if hint_label.visible:
		var _l8 := minf(_l4 + 96.0, _l0 - 32.0)
		hint_label.size = Vector2(_l8, 0)
		hint_label.size = Vector2(_l8, hint_label.get_combined_minimum_size().y)
		hint_label.position = Vector2(_l0 / 2.0 - _l8 / 2.0, _l6 + _gap("hint_gap"))
		_l7 = maxf(_l7, hint_label.position.y + hint_label.size.y)
	var _l9 := (_l0 - 2.0 * _l2) if _l3 else _gap("panel_w")
	panel.size = Vector2(_l9, 0)
	var _l10 := panel.get_combined_minimum_size().y
	panel.size = Vector2(_l9, _l10)
	panel.position = Vector2(_l0 - _l2 - _l9, _l1 - _l2 - _l10)
	_place_crumbs()
	_place_detail(_l7)
	_place_recentre()
	_refit_if_moved()

func _place_detail(_l0: float) -> void:
	detail_close.visible = detail.visible
	if not detail.visible:
		return
	var _l1 := _gap("edge")
	var _l2 := (size.x - 2.0 * _l1) if narrow else _gap("detail_w")
	var _l3 := detail.get_theme_stylebox("panel")
	var _l4 := _detail_v.get_combined_minimum_size().y + _l3.content_margin_top + _l3.content_margin_bottom
	var _l5 := maxf(120.0, detail_room())
	var _l6 := minf(_l4, _l5)
	detail.size = Vector2(_l2, _l6)
	detail_body.custom_minimum_size = Vector2(0, 0)
	if narrow:
		detail.position = Vector2(_l1, size.y - _l1 - _l6)
	else:
		detail.position = Vector2(_l1, _l0 + _l1)
	detail_close.size = detail_close.custom_minimum_size
	detail_close.position = detail.position + Vector2(_l2 - _gap("detail_close_inset") - detail_close.size.x, _gap("detail_close_inset"))

func detail_room() -> float:
	var _l0 := _gap("edge")
	var _l1 := size.y
	var _l2 := goal.position.y + goal.size.y + _l0
	if hint_label.visible:
		_l2 = maxf(_l2, hint_label.position.y + hint_label.size.y + _l0)
	return ((_l1 - _l0) - maxf(_l2, _l1 * (1.0 - _gap("sheet_share")))) if narrow else ((_l1 - _l0) - _l2)

func _place_crumbs() -> void:
	var _l0 := selected != null and selected != ROOT
	crumbs.visible = _l0
	if not _l0:
		return
	var _l1 := _gap("edge")
	var _l2 := (close_button.position.y + close_button.size.y + _gap("crumbs_under")) if close_button != null else _l1
	var _l3 := goal.position.x - 2.0 * _l1
	var _l4 := crumbs.get_theme_stylebox("panel")
	var _l5 := _l4.content_margin_left + _l4.content_margin_right
	var _l6 := _l5
	for _l7 in crumbs_row.get_children():
		_l6 += (_l7 as Control).get_combined_minimum_size().x
	var _l8: float
	var _l9: float
	if not narrow and _l3 >= 160.0:
		_l8 = _l2
		_l9 = minf(_l6, _l3)
	else:
		_l8 = goal.position.y + goal.size.y + _gap("crumbs_under")
		_l9 = size.x - 2.0 * _l1
	crumbs.size = Vector2(_l9, 0)
	crumbs.size = Vector2(_l9, crumbs.get_combined_minimum_size().y)
	crumbs.position = Vector2(_l1, _l8)

func _place_recentre() -> void:
	recentre_button.size = recentre_button.get_combined_minimum_size()
	var _l0 := size.x - _gap("recentre_right") - recentre_button.size.x
	if narrow:
		recentre_button.position = Vector2(_l0, panel.position.y - _gap("edge") - _gap("recentre_above") - recentre_button.size.y)
	else:
		recentre_button.position = Vector2(_l0, size.y * 0.5)

func _make_part(_l0: Dictionary, kind: String, depth: int, parent: TreeNode) -> TreeNode:
	var n := TreeNode.new()
	n.key = str(_l0.get("key", "")) if _l0.get("key") != null else ""
	n.name = str(_l0["label"]) if _l0.get("label") != null else n.key
	n.kind = kind
	n.blurb = str(_l0["blurb"]) if _l0.get("blurb") != null else ""
	n.harvesters = int(_l0.get("harvesters", 0)) if _l0.get("harvesters") != null else 0
	n.upcoming = _l0.get("upcoming") == true
	n.depth = depth
	n.parent = parent
	return n

static func people_of(_l0: Dictionary) -> Array:
	var _l1: Array = []
	for _l2 in _l0.get("harvesters", []):
		if _l2 is Dictionary:
			_l1.append({"id": str(_l2.get("id", "")) if _l2.get("id") != null else "",
				"handle": str(_l2["handle"]) if _l2.get("handle") is String else "",
				"country": str(_l2["country"]) if _l2.get("country") is String else "",
				"seq": int(_l2["seq"]) if _l2.get("seq") is float or _l2.get("seq") is int else 0,
				"refCount": int(_l2["refCount"]) if _l2.get("refCount") is float or _l2.get("refCount") is int else 0,
				"member": _l2.get("member") == true, "founder": _l2.get("founder") == true, "you": _l2.get("you") == true})
	return _l1

func _parts_of(_l0: Dictionary, depth: int, parent: TreeNode) -> Array:
	var _l1: Array = []
	for _l2 in _l0.get("children", []):
		if _l2 is Dictionary:
			_l1.append(_make_part(_l2, str(_l2.get("kind", "")) if _l2.get("kind") != null else "", depth, parent))
	return _l1

func _read_tree(_l0: String) -> Dictionary:
	if client.client == null:
		return TygaZenGameCenterClient.fail("wishlist-not-configured")
	return await client.tree(_l0, _os("personaKey") if _member() else "")

func _boot() -> void:
	var _l0: Dictionary = await _read_tree("")
	if not is_instance_valid(self) or is_queued_for_deletion():
		return
	if not _l0["ok"] or not (_l0["data"] is Dictionary) or _l0["data"].get("ok") != true:
		_say("The field is resting. The wishlist still works: drop your email.", C("dim"))
		return
	var _l1: Dictionary = _l0["data"]
	ROOT = _make_part(_l1["node"] if _l1.get("node") is Dictionary else {"key": "root", "label": _os("titleName")}, "root", 0, null)
	ROOT.expanded = true
	ROOT.loaded = true
	ROOT.children = _parts_of(_l1, 1, ROOT)
	ROOT.people = people_of(_l1)
	_layout()
	_render_crumbs()
	_paint_goal(_l1.get("totals"))
	_paint_supporters(_l1.get("totals"))
	if _os("confirm") == "1" and not _os("id").is_empty():
		_dashboard(_os("id"))
	elif _os("confirm") in ["invalid", "expired"]:
		_say("That confirmation link is invalid or expired. Try wishlisting again.", C("error"))

func _load_children(n: TreeNode) -> void:
	if n.loaded or n.loading:
		return
	n.loading = true
	var _l0: Array = []
	var people: Array = []
	var _l1: Dictionary = await _read_tree(n.key)
	if _l1["ok"] and _l1["data"] is Dictionary:
		_l0 = _parts_of(_l1["data"], n.depth + 1, n)
		people = people_of(_l1["data"])
	n.loading = false
	n.loaded = true
	n.children = _l0
	n.people = people

func show_all() -> void:
	if ROOT == null:
		return
	_close_below(ROOT)
	show_root_people = true
	_select(ROOT)
	_layout()

static func _close_below(n: TreeNode) -> void:
	for _l0 in n.children:
		_l0.expanded = false
		_close_below(_l0)

func close_detail() -> void:
	show_root_people = false
	selected = null
	_render_crumbs()
	detail.visible = false
	detail_close.visible = false
	wake()

func _toggle(n: TreeNode) -> void:
	if n == ROOT:
		show_all()
		return
	if n.expanded:
		n.expanded = false
		_layout()
		if selected == n:
			_select(n.parent)
		return
	await _load_children(n)
	if not is_instance_valid(self):
		return
	n.expanded = true
	_select(n)
	if not n.children.is_empty():
		_layout()

static func _leaf_weight(n: TreeNode) -> int:
	if not n.expanded or n.children.is_empty():
		return 1
	var _l0 := 0
	for _l1 in n.children:
		_l0 += _leaf_weight(_l1)
	return maxi(_l0, 1)

static func _wedge(n: TreeNode, _l0: float, _l1: float, _l2: Array) -> void:
	if not n.expanded:
		return
	var _l3 := 0
	for _l4 in n.children:
		_l3 += _leaf_weight(_l4)
	if _l3 == 0:
		_l3 = 1
	var _l5 := _l0
	for _l4 in n.children:
		var _l6 := float(_leaf_weight(_l4)) / _l3 * _l1
		var _l7 := _l5 + _l6 / 2.0
		var _l8: float = LEVEL_GAP * (1.0 + (_l4.depth - 1) * 0.78)
		_l4.tx = cos(_l7) * _l8
		_l4.ty = sin(_l7) * _l8
		if _l4.dragged:
			_l4.tx = _l4.vx
			_l4.ty = _l4.vy
		_l2.append(_l4)
		_wedge(_l4, _l5, _l6, _l2)
		_l5 += _l6

func pill_floor() -> int:
	return ceili(style.min_text(tier))

func top_pill_font() -> int:
	return maxi(pill_floor(), style.text_size(12, tier))

func text_floor() -> float:
	return style.min_text(tier)

func _layout() -> void:
	if ROOT == null:
		return
	var _l0: Array = [ROOT]
	ROOT.tx = 0.0
	ROOT.ty = 0.0
	if is_nan(ROOT.vx):
		ROOT.vx = 0.0
		ROOT.vy = 0.0
		ROOT.scale = 1.0
	var _l1 := pill_floor()
	var _l2 := top_pill_font()
	while true:
		pill_font = _l2
		for n in _l0:
			if n != ROOT and not n.dragged:
				n.tx = 0.0
				n.ty = 0.0
		_l0 = [ROOT]
		_wedge(ROOT, -PI / 2.0, PI * 2.0, _l0)
		_fit_field(_l0)
		if _fits_at(_l0):
			break
		if _grid_focus(_l0) and _fits_at(_l0):
			break
		if _l2 == _l1:
			break
		_l2 = maxi(_l1, _l2 - 2)
	for n in _l0:
		if is_nan(n.vx):
			var p: TreeNode = n.parent
			n.vx = p.vx if p != null else 0.0
			n.vy = p.vy if p != null else 0.0
			n.scale = 0.2
			var _l3: float = n.tx - n.vx
			var _l4: float = n.ty - n.vy
			var _l5 := maxf(sqrt(_l3 * _l3 + _l4 * _l4), 1.0)
			var _l6 := 0.0 if reduced else 820.0 + randf() * 320.0
			n.velx = _l3 / _l5 * _l6
			n.vely = _l4 / _l5 * _l6
			if reduced:
				n.vx = n.tx
				n.vy = n.ty
		elif reduced and not n.dragged:
			n.vx = n.tx
			n.vy = n.ty
			n.velx = 0.0
			n.vely = 0.0
		var _l7: TreeNode = n
		_tween(_l7, func() -> float: return _l7.scale, func(v: float) -> void: _l7.scale = v, 1.0, 320.0)
	visible_nodes = _l0
	_update_hidden()
	wake()

func _focus_on() -> bool:
	var _l0 := fit_set(visible_nodes)
	return not _l0.is_empty() and _l0[0] == selected and selected != ROOT

func free_rect() -> Rect2:
	var _l0 := _gap("edge")
	var _l1 := (goal.position.y + goal.size.y if goal.size.y > 0.0 else 0.0) + _l0
	if hint_label.visible:
		_l1 = maxf(_l1, hint_label.position.y + hint_label.size.y + _l0)
	var _l2 := (panel.position.y - _l0) if narrow and panel.size.y > 0.0 else (_H() - _l0)
	var _l3 := detail.visible and detail.size.y > 0.0
	if narrow and _l3:
		_l2 = minf(_l2, detail.position.y - _l0)
	if crumbs.visible and crumbs.size.y > 0.0:
		_l1 = maxf(_l1, crumbs.position.y + crumbs.size.y + _l0)
	var _l4 := (panel.position.x - _l0) if not narrow and panel.size.x > 0.0 else (_W() - _l0)
	var _l5 := (detail.position.x + detail.size.x + _l0) if not narrow and _l3 else _l0
	return Rect2(_l5, _l1, maxf(_l4, _l5 + 160.0) - _l5, maxf(_l2, _l1 + 120.0) - _l1)

func fit_set(_l0: Array) -> Array:
	var _l1 := selected
	if _l1 != null and _l1 != ROOT and _l1.expanded and not _l1.children.is_empty() and _l0.has(_l1):
		var _l2: Array = [_l1]
		for _l3 in _l1.children:
			if _l0.has(_l3):
				_l2.append(_l3)
		return _l2
	return _l0.filter(func(n) -> bool: return n != ROOT)

func fit_nodes() -> Array:
	return fit_set(visible_nodes)

static func _inset(_l0: Rect2) -> Rect2:
	return _l0.grow(-DRIFT)

func _world(_l0: float, _l1: float) -> Vector2:
	return Vector2((_l0 - _W() / 2.0) / cam_z + cam_x, (_l1 - _H() / 2.0) / cam_z + cam_y)

func _grid_focus(_l0: Array) -> bool:
	var _l1 := fit_set(_l0)
	if _l1.size() < 2 or _l1[0] != selected or selected == ROOT:
		return false
	var _l2 := _inset(free_rect())
	var _l3: TreeNode = _l1[0]
	var _l4: Array = _l1.slice(1).filter(func(k) -> bool: return not k.dragged)
	if _l4.is_empty():
		return false
	var _l5 := metrics(_l3)
	var _l6 := 0.0
	var _l7 := 0.0
	for k in _l4:
		var _l8 := metrics(k)
		_l6 = maxf(_l6, _l8[0])
		_l7 = maxf(_l7, _l8[1])
	var _l9 := _gap("pill_gap") + 4.0
	var _l10 := clampi(floori((_l2.size.x + _l9) / (_l6 + _l9)), 1, _l4.size())
	var _l11 := ceili(_l4.size() / float(_l10))
	var _l12 := clampf((_l2.size.y - _l5[1] - _l11 * _l7) / _l11, 4.0, 12.0)
	var _l13: float = _l5[1] + _l12 + _l11 * (_l7 + _l12) - _l12
	var _l14 := maxf(_l2.position.y, _l2.get_center().y - _l13 / 2.0)
	var _l15 := _world(_l2.get_center().x, _l14 + _l5[1] / 2.0)
	_l3.tx = _l15.x
	_l3.ty = _l15.y
	for _l16 in _l4.size():
		var _l17 := _l16 / _l10
		var _l18 := _l16 % _l10
		var _l19 := mini(_l10, _l4.size() - _l17 * _l10)
		var p := _world(_l2.get_center().x + (_l18 - (_l19 - 1) / 2.0) * (_l6 + _l12), _l14 + _l5[1] + _l12 + _l17 * (_l7 + _l12) + _l7 / 2.0)
		_l4[_l16].tx = p.x
		_l4[_l16].ty = p.y
	return true

func _fits_at(_l0: Array) -> bool:
	var _l1 := _inset(free_rect())
	var _l2 := fit_set(_l0)
	var _l3: bool = not _l2.is_empty() and _l2[0] == selected and selected != ROOT
	if not _l3:
		_l2.append(ROOT)
	var _l4: Array = []
	for n in _l2:
		_l4.append(target_rect(n))
	for _l5 in _l4:
		if _l5.position.x < _l1.position.x - 0.5 or _l5.end.x > _l1.end.x + 0.5 or _l5.position.y < _l1.position.y - 0.5 or _l5.end.y > _l1.end.y + 0.5:
			return false
	for _l6 in _l4.size():
		for _l7 in range(_l6 + 1, _l4.size()):
			if (_l4[_l6] as Rect2).intersects(_l4[_l7]):
				return false
	return true

func target_rect(n: TreeNode) -> Rect2:
	var _l0 := metrics(n)
	var _l1 := _to_screen(n.tx, n.ty)
	return Rect2(_l1.x - _l0[0] * cam_z / 2.0, _l1.y - _l0[1] * cam_z / 2.0, _l0[0] * cam_z, _l0[1] * cam_z)

func screen_rect(n: TreeNode) -> Rect2:
	var _l0 := metrics(n)
	var _l1 := _to_screen(n.vx, n.vy)
	return Rect2(_l1.x - _l0[0] * cam_z / 2.0, _l1.y - _l0[1] * cam_z / 2.0, _l0[0] * cam_z, _l0[1] * cam_z)

func _fit_field(_l0: Array) -> void:
	var _l1 := 1.0
	var _l2 := free_rect()
	var _l3 := _l2.size.x / 2.0 / _l1 - DRIFT
	var _l4 := _l2.size.y / 2.0 / _l1 - DRIFT
	var _l5 := fit_set(_l0)
	var _l6: bool = not _l5.is_empty() and _l5[0] == selected and selected != ROOT
	var _l7 := 0.0
	var _l8 := 0.0
	if _l6:
		var _l9 := INF
		var _l10 := -INF
		var _l11 := INF
		var _l12 := -INF
		for n in _l5:
			_l9 = minf(_l9, n.tx)
			_l10 = maxf(_l10, n.tx)
			_l11 = minf(_l11, n.ty)
			_l12 = maxf(_l12, n.ty)
		_l7 = (_l9 + _l10) / 2.0
		_l8 = (_l11 + _l12) / 2.0
	var _l13 := 1.25
	var _l14 := 1.25
	for n in _l5:
		if n.dragged:
			continue
		var _l15 := metrics(n)
		if absf(n.tx - _l7) > 1.0:
			_l13 = minf(_l13, (_l3 - _l15[0] / 2.0) / absf(n.tx - _l7))
		if absf(n.ty - _l8) > 1.0:
			_l14 = minf(_l14, (_l4 - _l15[1] / 2.0) / absf(n.ty - _l8))
	_l13 = maxf(0.02, _l13)
	_l14 = maxf(0.3, _l14)
	for n in _l0:
		if n == ROOT or n.dragged:
			continue
		n.tx *= _l13
		n.ty *= _l14
	_l7 *= _l13
	_l8 *= _l14
	var _l16: Array = []
	for n in _l0:
		if not n.dragged:
			_l16.append([n, metrics(n)])
	var _l17 := _gap("pill_gap")
	for _l18 in 40:
		var _l19 := _l18 < 8
		var _l20 := false
		for _l21 in _l16.size():
			for _l22 in range(_l21 + 1, _l16.size()):
				var _l23: Array = _l16[_l21]
				var _l24: Array = _l16[_l22]
				var _l25: TreeNode = _l23[0]
				var _l26: TreeNode = _l24[0]
				var _l27: float = (_l23[1][0] + _l24[1][0]) / 2.0 + _l17 - absf(_l25.tx - _l26.tx)
				var _l28: float = (_l23[1][1] + _l24[1][1]) / 2.0 + _l17 - absf(_l25.ty - _l26.ty)
				if _l27 <= 0.0 or _l28 <= 0.0:
					continue
				var _l29: Array = _l23 if _l25.ty <= _l26.ty else _l24
				var _l30: Array = _l24 if _l29 == _l23 else _l23
				var _l31: TreeNode = _l29[0]
				var _l32: TreeNode = _l30[0]
				var _l33 := _l28 / 2.0
				if _l31 != ROOT:
					_l31.ty = maxf(_l8 - _l4 + _l29[1][1] / 2.0, _l31.ty - _l33) if _l19 else _l31.ty - (_l28 if _l32 == ROOT else _l33)
				if _l32 != ROOT:
					_l32.ty = minf(_l8 + _l4 - _l30[1][1] / 2.0, _l32.ty + _l33) if _l19 else _l32.ty + (_l28 if _l31 == ROOT else _l33)
				_l20 = true
		if not _l20:
			break
	cam_z = _l1
	_fitted = Vector2(_l7 - (_l2.get_center().x - _W() / 2.0) / _l1, _l8 - (_l2.get_center().y - _H() / 2.0) / _l1)
	cam_x = _fitted.x
	cam_y = _fitted.y
	_last_free = _key(_l2) + (("|" + selected.key) if _l6 else "")
	if recentre_button != null:
		recentre_button.visible = false
	wake()

static func _key(_l0: Rect2) -> String:
	return "%d,%d,%d,%d" % [roundi(_l0.position.x), roundi(_l0.position.y), roundi(_l0.end.x), roundi(_l0.end.y)]

func _refit_if_moved() -> void:
	if ROOT == null or field == null or field.size.x <= 1.0:
		return
	var k := _key(free_rect()) + (("|" + selected.key) if _focus_on() else "")
	if k != _last_free:
		_layout()

func _recentre() -> void:
	_tween("camx", func() -> float: return cam_x, func(v: float) -> void: cam_x = v, _fitted.x, 320.0)
	_tween("camy", func() -> float: return cam_y, func(v: float) -> void: cam_y = v, _fitted.y, 320.0)
	_tween("camz", func() -> float: return cam_z, func(v: float) -> void: cam_z = v, 1.0, 320.0)
	recentre_button.visible = false

func drawn_pill_rects() -> Array:
	var _l0: Array = []
	for n in visible_nodes:
		if not is_nan(n.vx):
			_l0.append(screen_rect(n))
	return _l0

func overlapping_pills(_l0 := false) -> Array:
	var _l1: Array = []
	var _l2: Array = visible_nodes.filter(func(n) -> bool: return not is_nan(n.vx) and not hidden_nodes.has(n))
	for _l3 in _l2.size():
		for _l4 in range(_l3 + 1, _l2.size()):
			var _l5: TreeNode = _l2[_l3]
			var _l6: TreeNode = _l2[_l4]
			var _l7 := _world_rect(_l5, _l0)
			var _l8 := _world_rect(_l6, _l0)
			if _l7.intersects(_l8):
				_l1.append("%s x %s%s" % [_l5.name, _l6.name, " (target)" if _l0 else ""])
	return _l1

func _world_rect(n: TreeNode, _l0: bool) -> Rect2:
	var _l1 := metrics(n)
	var _l2 := n.tx if _l0 else n.vx
	var _l3 := n.ty if _l0 else n.vy
	return Rect2(_l2 - _l1[0] / 2.0, _l3 - _l1[1] / 2.0, _l1[0], _l1[1])

func _box_at(n: TreeNode, _l0: float, _l1: float) -> Rect2:
	var _l2 := metrics(n)
	var _l3 := _gap("pill_gap")
	return Rect2(_l0 - _l2[0] / 2.0 - _l3 / 2.0, _l1 - _l2[1] / 2.0 - _l3 / 2.0, _l2[0] + _l3, _l2[1] + _l3)

func _physics(_l0: float) -> bool:
	if reduced:
		for n in visible_nodes:
			if n == ROOT or n.dragged or is_nan(n.vx):
				continue
			n.vx = n.tx
			n.vy = n.ty
			n.velx = 0.0
			n.vely = 0.0
		return true
	var _l1 := minf(_l0, 40.0) / 1000.0
	var _l2 := visible_nodes.size()
	for _l3 in _l2:
		var _l4: TreeNode = visible_nodes[_l3]
		if _l4 == ROOT or is_nan(_l4.vx):
			continue
		for _l5 in range(_l3 + 1, _l2):
			var _l6: TreeNode = visible_nodes[_l5]
			if _l6 == ROOT or is_nan(_l6.vx):
				continue
			var _l7 := _box_at(_l4, _l4.vx, _l4.vy)
			var _l8 := _box_at(_l6, _l6.vx, _l6.vy)
			if not _l7.intersects(_l8):
				continue
			var _l9 := _l6.tx - _l4.tx
			var _l10 := _l6.ty - _l4.ty
			if absf(_l9) < 0.5 and absf(_l10) < 0.5:
				_l9 = _l6.vx - _l4.vx
				_l10 = _l6.vy - _l4.vy
			if absf(_l9) < 0.5 and absf(_l10) < 0.5:
				_l9 = randf() - 0.5
				_l10 = randf() - 0.5
			var _l11 := minf(_l7.end.x, _l8.end.x) - maxf(_l7.position.x, _l8.position.x)
			var _l12 := minf(_l7.end.y, _l8.end.y) - maxf(_l7.position.y, _l8.position.y)
			var _l13 := 0.0
			var _l14 := 0.0
			if _l11 < _l12:
				_l13 = signf(_l9) * _l11 * 60.0 * _l1 * REPULSE / 78.0
			else:
				_l14 = signf(_l10) * _l12 * 60.0 * _l1 * REPULSE / 78.0
			if not _l4.dragged:
				_l4.velx -= _l13
				_l4.vely -= _l14
			if not _l6.dragged:
				_l6.velx += _l13
				_l6.vely += _l14
	var _l15 := 0.0
	var _l16 := true
	var _l17 := sqrt(SPRING)
	for n in visible_nodes:
		if n == ROOT or n.dragged or is_nan(n.vx):
			continue
		if n.velx == 0.0 and n.vely == 0.0 and n.vx == n.tx and n.vy == n.ty:
			continue
		n.velx += (n.tx - n.vx) * SPRING * _l1 - n.velx * DAMPING * _l1
		n.vely += (n.ty - n.vy) * SPRING * _l1 - n.vely * DAMPING * _l1
		n.vx += n.velx * _l1
		n.vy += n.vely * _l1
		_l15 = maxf(_l15, maxf(absf(n.velx), absf(n.vely)) / 60.0)
		if absf(n.tx - n.vx) + absf(n.velx) / _l17 >= REST_SNAP or absf(n.ty - n.vy) + absf(n.vely) / _l17 >= REST_SNAP:
			_l16 = false
	_rest_time = _rest_time + _l1 if _l15 < REST_STEP else 0.0
	if not _l16 and _rest_time < REST_FRAMES / 60.0:
		return false
	for n in visible_nodes:
		if n == ROOT or n.dragged or is_nan(n.vx):
			continue
		if absf(n.tx - n.vx) < REST_SNAP and absf(n.ty - n.vy) < REST_SNAP:
			n.vx = n.tx
			n.vy = n.ty
		n.velx = 0.0
		n.vely = 0.0
	return true

func _tween(_l0: Variant, _l1: Callable, _l2: Callable, _l3: float, _l4: float) -> void:
	_tweens = _tweens.filter(func(t) -> bool: return not (is_same(t["obj"], _l0) and t["to"] == _l3))
	_tweens.append({"obj": _l0, "fset": _l2, "from": float(_l1.call()), "to": _l3, "t": 0.0, "ms": 1.0 if reduced else _l4})
	wake()

func _step_tweens(_l0: float) -> void:
	for _l1 in range(_tweens.size() - 1, -1, -1):
		var t: Dictionary = _tweens[_l1]
		t["t"] += _l0
		var p := minf(1.0, t["t"] / t["ms"])
		var _l2 := 1.0 - pow(1.0 - p, 3.0)
		t["fset"].call(t["from"] + (t["to"] - t["from"]) * _l2)
		if p >= 1.0:
			_tweens.remove_at(_l1)

func _W() -> float:
	return field.size.x if field != null and field.size.x > 1.0 else 800.0

func _H() -> float:
	return field.size.y if field != null and field.size.y > 1.0 else 600.0

func _to_screen(_l0: float, _l1: float) -> Vector2:
	return Vector2((_l0 - cam_x) * cam_z + _W() / 2.0, (_l1 - cam_y) * cam_z + _H() / 2.0)

func _to_world(_l0: Vector2) -> Vector2:
	return Vector2((_l0.x - _W() / 2.0) / cam_z + cam_x, (_l0.y - _H() / 2.0) / cam_z + cam_y)

func _process(_l0: float) -> void:
	if field == null:
		return
	ticks += 1
	_wake_asked = false
	var _l1 := 1000.0 / 60.0 if _fresh else clampf(_l0 * 1000.0, 0.0, 100.0)
	_fresh = false
	_clock += _l1 / 1000.0
	_step_tweens(_l1)
	var _l2 := _physics(_l1)
	for _l3 in visible_nodes.size():
		var n: TreeNode = visible_nodes[_l3]
		if n == ROOT or n.dragged or reduced:
			n.dx = 0.0
			n.dy = 0.0
			continue
		n.dx = sin(_clock * 0.6 + _l3 * 1.7) * 2.5
		n.dy = cos(_clock * 0.5 + _l3 * 2.3) * 2.5
	for _l3 in range(_particles.size() - 1, -1, -1):
		var p: Dictionary = _particles[_l3]
		p["age"] += _l1 / 1000.0
		if p["age"] > p["life"]:
			_particles.remove_at(_l3)
			continue
		p["p"] += p["v"] * _l1 / 1000.0
		p["v"].y += 210.0 * _l1 / 1000.0
	_place_panels()
	_update_hidden()
	field.queue_redraw()
	if _tweens.is_empty() and _particles.is_empty() and _l2 and not _wake_asked:
		_awake = false
		_rest_time = 0.0
		set_process(false)

func _color_for(n: TreeNode) -> Color:
	match n.kind:
		"root": return C("root")
		"branch": return C("branch")
		"harvester": return C("harvester")
		"dream": return C("dream")
	return C("content")

func _font(_l0: bool, _l1: int) -> Font:
	var k := "%s|%d" % [_l0, _l1]
	if not _fonts.has(k):
		_fonts[k] = font_of(_body_font(), _l0, _l1 if _l0 else 0)
	return _fonts[k]

func measure(_l0: String, _l1: int) -> float:
	var _l2 := _body_font()
	var k := "%d|%d|%s|%d" % [tier, _l2.get_instance_id() if _l2 != null else 0, _l0, _l1]
	if not _widths.has(k):
		_widths[k] = _font(true, _l1).get_string_size(_l0, HORIZONTAL_ALIGNMENT_LEFT, -1, _l1).x + 2.0
	return _widths[k]

func metrics(n: TreeNode) -> Array:
	var _l0 := n.kind == "root"
	var _l1 := pill_font + 4 if _l0 else pill_font
	var k := _l1 / 14.0
	var _l2 := pill_font / 14.0
	var _l3 := (46.0 if _l0 else 38.0) * _l2
	var _l4 := measure(n.name, _l1) + _l3
	if n.harvesters > 0:
		_l4 += measure(n0(n.harvesters), _l1) + 10.0 * _l2
	var _l5 := (44.0 / 18.0 * _l1) if _l0 else 32.0 * k
	return [maxf(_l4, (110.0 if _l0 else 78.0) * _l2), _l5, _l1]

func _label_lead(n: TreeNode) -> float:
	var _l0 := pill_font / 14.0
	return 4.0 * _l0 + (1.0 if not n.children.is_empty() else 0.0) + _gap("dot_label")

func dot_gap(n: TreeNode) -> float:
	var _l0 := pill_font / 14.0
	return (_label_lead(n) - 4.0 * _l0 - (1.0 if not n.children.is_empty() else 0.0)) * n.scale * cam_z

func _update_hidden() -> void:
	hidden_nodes.clear()
	if ROOT == null or visible_nodes.is_empty():
		return
	var _l0 := fit_set(visible_nodes)
	var _l1: bool = not _l0.is_empty() and _l0[0] == selected and selected != ROOT
	var _l2 := free_rect()
	for n in visible_nodes:
		if is_nan(n.vx):
			continue
		var _l3 := drawn_rect(n)
		var _l4 := _l3.position.x >= 1.0 and _l3.position.y >= 1.0 and _l3.end.x <= _W() - 1.0 and _l3.end.y <= _H() - 1.0
		var _l5 := _l3.position.x >= _l2.position.x - 1.0 and _l3.position.y >= _l2.position.y - 1.0 and _l3.end.x <= _l2.end.x + 1.0 and _l3.end.y <= _l2.end.y + 1.0
		if not _l4 or (not _l5 and not (_l1 and _l0.has(n))):
			hidden_nodes[n] = true
	if _l1:
		for n in visible_nodes:
			if _l0.has(n) or hidden_nodes.has(n) or is_nan(n.vx):
				continue
			var _l3 := drawn_rect(n)
			for _l6 in _l0:
				if not is_nan(_l6.vx) and drawn_rect(_l6).intersects(_l3):
					hidden_nodes[n] = true
					break

func drawn_rect(n: TreeNode) -> Rect2:
	var _l0 := metrics(n)
	var _l1 := n.scale * cam_z
	var _l2 := _to_screen(n.vx + n.dx, n.vy + n.dy)
	return Rect2(_l2.x - _l0[0] * _l1 / 2.0, _l2.y - _l0[1] * _l1 / 2.0, _l0[0] * _l1, _l0[1] * _l1)

func drawn_pills() -> Array:
	var _l0: Array = []
	for n in visible_nodes:
		if not is_nan(n.vx) and not hidden_nodes.has(n):
			_l0.append([n, drawn_rect(n)])
	return _l0

func label_size(n: TreeNode) -> float:
	return metrics(n)[2] * n.scale * cam_z

func _paint() -> void:
	redraws += 1
	if _saucer_on() and ROOT != null and not is_nan(ROOT.vx):
		_saucer()
	var _l0 := C("link")
	for _l1 in visible_nodes:
		if _l1.parent == null or is_nan(_l1.vx) or is_nan(_l1.parent.vx) or hidden_nodes.has(_l1):
			continue
		var _l2 := _to_screen(_l1.parent.vx + _l1.parent.dx, _l1.parent.vy + _l1.parent.dy)
		var _l3 := _to_screen(_l1.vx + _l1.dx, _l1.vy + _l1.dy)
		field.draw_line(_l2, _l3, Color(_l0, _l0.a * minf(1.0, _l1.scale)), 1.0, true)
	for n in visible_nodes:
		if n != hover and n != selected and not hidden_nodes.has(n):
			_pill(n)
	if selected != null and visible_nodes.has(selected) and not hidden_nodes.has(selected):
		_pill(selected)
	if hover != null and hover != selected and visible_nodes.has(hover) and not hidden_nodes.has(hover):
		_pill(hover)
	for _l4 in _particles:
		var _l5: float = 1.0 - _l4["age"] / _l4["life"]
		field.draw_circle(_l4["p"], _l4["size"] * _l5 + 0.5, Color(_l4["c"], _l5))

func _rounded(_l0: Vector2, _l1: float, _l2: float, _l3: Color, _l4 := Color(0, 0, 0, 0), _l5 := 0.0) -> void:
	var _l6 := StyleBoxFlat.new()
	_l6.bg_color = _l3
	_l6.set_corner_radius_all(roundi(_l2 / 2.0))
	_l6.corner_detail = 12
	_l6.anti_aliasing = true
	if _l5 > 0.0:
		_l6.border_color = _l4
		_l6.set_border_width_all(maxi(1, roundi(_l5)))
	_l6.draw(field.get_canvas_item(), Rect2(_l0.x - _l1 / 2.0, _l0.y - _l2 / 2.0, _l1, _l2))

func _pill(n: TreeNode) -> void:
	if is_nan(n.vx):
		return
	var _l0 := n.scale * cam_z
	var _l1 := _to_screen(n.vx + n.dx, n.vy + n.dy)
	var _l2 := metrics(n)
	var _l3: float = _l2[0]
	var _l4: float = _l2[1]
	var _l5: int = _l2[2]
	var _l6 := pill_font / 14.0
	var _l7 := _l3 * _l0
	var _l8 := _l4 * _l0
	var _l9 := _color_for(n)
	var _l10 := n == hover
	var _l11 := n == selected
	var _l12 := minf(1.0, n.scale * 1.4)
	_rounded(_l1, _l7 + 10.0 * _l0, _l8 + 10.0 * _l0, Color(_l9, (0.30 if _l10 or _l11 else 0.14) * _l12))
	var _l13 := _l9 if _l11 or n.kind == "root" else C("nodeBase").lerp(_l9, 0.4 if n.expanded else (0.32 if _l10 else 0.18))
	_l13.a = _l12
	var _l14 := _l9 if _l10 else C("nodeBase").lerp(_l9, 0.6)
	_l14.a = _l12
	_rounded(_l1, _l7, _l8, _l13, _l14, 1.2)
	var _l15 := _l1.x - (_l3 / 2.0 - 15.0 * _l6) * _l0
	var _l16 := C("nodeInk") if _l11 or n.kind == "root" else _l9
	_l16.a = _l12
	var _l17 := 4.0 * _l6 * _l0
	if n.children.is_empty():
		field.draw_circle(Vector2(_l15, _l1.y), _l17, _l16)
	else:
		field.draw_arc(Vector2(_l15, _l1.y), _l17, 0.0, TAU, 16, _l16, 2.0 * _l0, true)
	n.sw = _l7
	n.sh = _l8
	var _l18 := maxi(1, roundi(_l5 * _l0))
	if _l18 < 3:
		return
	var _l19 := _font(true, _l5)
	var _l20 := (measure(n0(n.harvesters), _l5) + 10.0 * _l6) if n.harvesters > 0 else 0.0
	var _l21 := _label_lead(n)
	var _l22 := maxf(1.0, (_l3 - 15.0 * _l6 - _l21 - 3.0 * _l6 - _l20) * _l0)
	var _l23 := C("nodeInk") if _l11 or n.kind == "root" else C("nodeText")
	_l23.a = _l12
	var _l24 := _l1.y - _l19.get_height(_l18) / 2.0 + _l19.get_ascent(_l18)
	field.draw_string(_l19, Vector2(_l15 + _l21 * _l0, _l24), n.name, HORIZONTAL_ALIGNMENT_LEFT, _l22, _l18, _l23)
	if n.harvesters > 0:
		var _l25 := n0(n.harvesters)
		var _l26 := (_l20 - 10.0 * _l6) * _l0
		field.draw_string(_l19, Vector2(_l1.x + (_l3 / 2.0 - 10.0 * _l6) * _l0 - _l26, _l24), _l25, HORIZONTAL_ALIGNMENT_RIGHT, _l26, _l18,
			Color(C("harvester"), _l12))
	if n.upcoming:
		var _l27 := maxi(1, roundi(pill_font * _l0))
		field.draw_string(_l19, Vector2(_l1.x + (_l3 / 2.0 - 34.0 * _l6) * _l0, _l1.y - _l4 * _l0 / 2.0 - pill_font * 1.3 * _l0 + _l19.get_ascent(_l27)),
			"SOON", HORIZONTAL_ALIGNMENT_LEFT, -1, _l27, Color(C("dream"), _l12))

func _saucer() -> void:
	var _l0 := _to_screen(ROOT.vx, ROOT.vy)
	var _l1 := LEVEL_GAP * 6.0 * 0.82 * cam_z
	var _l2 := C("root")
	field.draw_circle(_l0, _l1, Color(_l2, 0.06))
	var _l3 := Color(0.63, 0.66, 0.71, 0.05)
	for _l4 in 12:
		var _l5 := _l4 / 12.0 * TAU
		field.draw_line(_l0, _l0 + Vector2(cos(_l5), sin(_l5)) * _l1, _l3, 1.0, true)
	var _l6 := C("plate")
	var _l7 := C("plateGlow")
	for _l8 in range(1, 7):
		var _l9 := LEVEL_GAP * _l8 * 0.82 * cam_z
		var _l10 := 1.0 if _l8 % 2 == 0 else -1.0
		var _l11 := 0.0 if reduced else _clock * (0.12 + _l8 * 0.015) * _l10
		var _l12 := 0.10 + 0.04 * sin(_clock / 1.4 - _l8 * 0.7)
		var _l13 := maxi(8, roundi(_l9 / 26.0))
		var _l14 := TAU / _l13
		for k in _l13:
			var _l15 := _l11 + k * _l14
			field.draw_arc(_l0, _l9, _l15, _l15 + _l14 / 2.0, 6, Color(_l6, _l12 * 0.9), 1.5, true)
		field.draw_arc(_l0, _l9, 0.0, TAU, maxi(32, _l13 * 2), Color(_l7, _l12 * 0.35), 1.0, true)
		var _l16 := Color(0.82, 0.84, 0.88, _l12 * 0.8)
		for k in _l13:
			var _l5 := _l11 + k * _l14
			field.draw_circle(_l0 + Vector2(cos(_l5), sin(_l5)) * _l9, 1.1, _l16)

func _explode(_l0: float, _l1: float) -> void:
	if reduced:
		return
	wake()
	var _l2 := _to_screen(_l0, _l1)
	var _l3 := [C("harvester"), C("content"), C("branch"), Color.WHITE]
	for _l4 in 44:
		var _l5 := randf() * TAU
		var v := 60.0 + randf() * 240.0
		_particles.append({"p": _l2, "v": Vector2(cos(_l5) * v, sin(_l5) * v - 40.0), "life": 0.6 + randf() * 0.5, "age": 0.0,
			"size": 1.5 + randf() * 3.2, "c": _l3[randi() % _l3.size()]})

func _node_at(_l0: Vector2) -> TreeNode:
	for _l1 in range(visible_nodes.size() - 1, -1, -1):
		var n: TreeNode = visible_nodes[_l1]
		if is_nan(n.vx) or hidden_nodes.has(n):
			continue
		var _l2 := _to_screen(n.vx + n.dx, n.vy + n.dy)
		if absf(_l0.x - _l2.x) <= n.sw / 2.0 and absf(_l0.y - _l2.y) <= n.sh / 2.0:
			return n
	return null

func _zoom_at(_l0: Vector2, _l1: float) -> void:
	var _l2 := _to_world(_l0)
	cam_z = clampf(_l1, 0.35, 2.2)
	var _l3 := _to_world(_l0)
	cam_x += _l2.x - _l3.x
	cam_y += _l2.y - _l3.y
	recentre_button.visible = true
	wake()

func _input_on_field(_l0: InputEvent) -> void:
	if _l0 is InputEventMouseButton:
		if _l0.button_index == MOUSE_BUTTON_WHEEL_UP and _l0.pressed:
			_zoom_at(_l0.position, cam_z * 1.12)
		elif _l0.button_index == MOUSE_BUTTON_WHEEL_DOWN and _l0.pressed:
			_zoom_at(_l0.position, cam_z * 0.89)
		elif _l0.button_index == MOUSE_BUTTON_LEFT:
			if _l0.pressed:
				_press(-1, _l0.position)
			else:
				_release(-1, _l0.position)
		field.accept_event()
	elif _l0 is InputEventScreenTouch:
		if _l0.pressed:
			_press(_l0.index, _l0.position)
		else:
			_release(_l0.index, _l0.position)
		field.accept_event()
	elif _l0 is InputEventMouseMotion:
		_move(-1, _l0.position)
	elif _l0 is InputEventScreenDrag:
		_move(_l0.index, _l0.position)

func _press(_l0: int, _l1: Vector2) -> void:
	_pts[_l0] = _l1
	wake()
	var _l2 := _pts.keys().filter(func(k) -> bool: return k >= 0)
	if _l2.size() == 2:
		var v: Array = _l2.map(func(k) -> Vector2: return _pts[k])
		_pinch = {"d": maxf(1.0, v[0].distance_to(v[1])), "z": cam_z}
		if _down != null and _down["node"] != null:
			_down["node"].dragged = false
		_down = null
		_panned = true
		return
	_down = {"at": _l1, "camx": cam_x, "camy": cam_y, "node": _node_at(_l1)}
	_panned = false

func _move(_l0: int, _l1: Vector2) -> void:
	if _pts.has(_l0):
		_pts[_l0] = _l1
	var _l2 := _pts.keys().filter(func(k) -> bool: return k >= 0)
	if _pinch != null and _l2.size() == 2:
		var v: Array = _l2.map(func(k) -> Vector2: return _pts[k])
		_zoom_at((v[0] + v[1]) / 2.0, _pinch["z"] * (v[0].distance_to(v[1]) / _pinch["d"]))
		return
	if _down != null:
		wake()
		var _l3: Vector2 = _l1 - _down["at"]
		if absf(_l3.x) > 3 or absf(_l3.y) > 3:
			_panned = true
		var _l4: TreeNode = _down["node"]
		if _l4 != null and _l4 != ROOT:
			_l4.dragged = true
			var _l5 := _to_world(_l1)
			_l4.vx = _l5.x
			_l4.vy = _l5.y
			_l4.velx = 0.0
			_l4.vely = 0.0
		else:
			cam_x = _down["camx"] - _l3.x / cam_z
			cam_y = _down["camy"] - _l3.y / cam_z
			if _panned:
				recentre_button.visible = true
	else:
		var _l6 := _node_at(_l1)
		if _l6 != hover:
			hover = _l6
			wake()

func _release(_l0: int, _l1: Vector2) -> void:
	_pts.erase(_l0)
	if _pts.keys().filter(func(k) -> bool: return k >= 0).size() < 2:
		_pinch = null
	if _down != null and _down["node"] != null:
		_down["node"].dragged = false
	wake()
	if not _panned and _down != null:
		var n := _node_at(_l1)
		if n != null:
			_toggle(n)
	_down = null

func pan_by(_l0: Vector2) -> void:
	_down = {"at": Vector2.ZERO, "camx": cam_x, "camy": cam_y, "node": null}
	_move(-1, _l0)
	_down = null

func _select(n: TreeNode) -> void:
	if n != ROOT:
		show_root_people = false
	selected = n
	wake()
	_render_crumbs()
	_render_detail(n)
	if n == ROOT or n == null:
		_set_plant("", _field_word())
	elif n.kind != "harvester" and n.kind != "branch":
		_set_plant(n.key, n.name)

func _set_plant(key: String, _l0: String) -> void:
	plant_key = key if not key.is_empty() and ROOT != null and key != ROOT.key else ""
	plant_label.text = _l0 if not _l0.is_empty() else _field_word()

func _kind_label(k: String) -> String:
	match k:
		"dream": return "DREAM WISH"
		"world": return "WORLD"
		"mode": return "GAME MODE"
		"mechanic": return "MECHANIC"
		"feature": return "FEATURE"
		"content": return "THE FIELD"
		"branch": return "CATEGORY"
		"harvester": return _noun().to_upper()
	return k.to_upper()

func _badge(_l0: String, _l1: Color) -> void:
	detail_badge.text = _l0
	detail_badge.label_settings.font_color = _l1
	var _l2 := box(Color(0, 0, 0, 0), _l1, 1, 6)
	_l2.content_margin_left = 6
	_l2.content_margin_right = 6
	_l2.content_margin_top = _gap("badge_top")
	_l2.content_margin_bottom = _gap("badge_bottom")
	detail_badge_box.add_theme_stylebox_override("panel", _l2)
	detail_badge_box.visible = true

func _render_detail(n: TreeNode) -> void:
	if n == null or (n == ROOT and not show_root_people):
		detail.visible = false
		detail_close.visible = false
		return
	_render_people(n)
	detail_kind.text = "THE WHOLE FIELD" if n == ROOT else _kind_label(n.kind)
	detail_name.text = n.name
	detail_blurb.text = n.blurb
	detail_blurb.visible = not n.blurb.is_empty()
	_blurb_gap.visible = detail_blurb.visible
	_meta_gap.custom_minimum_size.y = _gap("blurb_meta") if detail_blurb.visible else _gap("name_meta")
	detail_body.scroll_vertical = 0
	if n.upcoming or n.kind == "dream":
		_badge("NOT SHIPPED · PLANT TO VOTE", C("dream"))
	elif n == ROOT or n.kind == "harvester" or n.kind == "branch":
		detail_badge_box.visible = false
	else:
		_badge("IN THE GAME", C("accent2"))
	var _l0 := "#" + C("accent2").to_html(false)
	detail_meta.visible = n != ROOT
	_meta_gap.visible = n != ROOT
	if n.kind == "branch":
		detail_meta.text = "Its parts are open in the field now. [color=%s][b]Pick one[/b][/color] to plant your vote on it." % _l0
	elif n.upcoming or n.kind == "dream":
		detail_meta.text = "Plant your vote here to [color=%s][b]vote this wish into the game[/b][/color]." % _l0
	else:
		detail_meta.text = "Plant your vote here to back this part of the field."
	_left_edge = _color_for(n)
	detail.queue_redraw()
	detail.visible = true

func _detail_edge() -> void:
	if _left_edge.a <= 0.0:
		return
	var _l0 := StyleBoxFlat.new()
	_l0.draw_center = false
	_l0.border_color = _left_edge
	_l0.border_width_left = 4
	_l0.set_corner_radius_all(16)
	_l0.anti_aliasing = true
	_l0.draw(detail.get_canvas_item(), Rect2(Vector2.ZERO, detail.size))

func _render_crumbs() -> void:
	for _l0 in crumbs_row.get_children():
		crumbs_row.remove_child(_l0)
		_l0.queue_free()
	var _l1: Array = []
	var _l2: TreeNode = selected if selected != null else ROOT
	while _l2 != null:
		_l1.push_front(_l2)
		_l2 = _l2.parent
	for _l3 in _l1.size():
		if _l3 > 0:
			var _l4 := text(" › ", 13, C("line"))
			_l4.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			crumbs_row.add_child(_l4)
		var n: TreeNode = _l1[_l3]
		var _l5 := Button.new()
		_l5.text = n.name
		_l5.flat = true
		_l5.focus_mode = Control.FOCUS_NONE
		var _l6 := C("accent") if _l3 == _l1.size() - 1 else C("dim")
		for k in ["font_color", "font_hover_color", "font_pressed_color"]:
			_l5.add_theme_color_override(k, _l6)
		_l5.add_theme_font_override("font", font_of(_body_font(), false))
		_l5.add_theme_font_size_override("font_size", style.text_size(13, tier))
		var _l7 := StyleBoxEmpty.new()
		_l7.content_margin_left = 2
		_l7.content_margin_right = 2
		_l7.content_margin_top = 8
		_l7.content_margin_bottom = 8
		for _l8 in ["normal", "hover", "pressed", "focus"]:
			_l5.add_theme_stylebox_override(_l8, _l7)
		_l5.pressed.connect(func() -> void: _focus(n))
		crumbs_row.add_child(_l5)

func _focus(n: TreeNode) -> void:
	_select(n)
	if not is_nan(n.vx):
		_tween("camx", func() -> float: return cam_x, func(v: float) -> void: cam_x = v, n.vx, 420.0)
		_tween("camy", func() -> float: return cam_y, func(v: float) -> void: cam_y = v, n.vy, 420.0)

func _paint_goal(t: Variant) -> void:
	if not (t is Dictionary):
		return
	var _l0 := int(t.get("confirmed", 0)) if t.get("confirmed") != null else 0
	var _l1 := int(t.get("goal", 0)) if t.get("goal") != null else 0
	goal_count.text = _count(_l0)
	_goal_ratio = minf(1.0, float(_l0) / _l1) if _l1 > 0 else 0.0
	goal_fill.size = Vector2(goal_bar.size.x * _goal_ratio, 8)
	var _l2: Variant = t.get("next")
	var _l3 := ""
	if _l2 is Dictionary and _l2.get("reward") is String and not _l2["reward"].is_empty():
		_l3 = str(_l2["gate"]) if _l2.get("gate") is String else ""
		_next_full = "Next: %s at %s" % [_l2["reward"], n0(int(_l2.get("at", 0)))]
	else:
		_next_full = "All milestones unlocked!"
	goal_next.text = _next_full
	goal_gate.text = _l3
	_goal_gate_box.visible = not _l3.is_empty()
	goal_count.label_settings.font_size = _count_base
	_fit_key = ""

func _fit_goal() -> void:
	var _l0 := goal.get_theme_stylebox("panel")
	var _l1 := goal.size.x - _l0.content_margin_left - _l0.content_margin_right
	var key := "%s|%d|%s" % [goal_count.text, roundi(_l1), narrow]
	if key == _fit_key or _l1 <= 0:
		return
	_fit_key = key
	var _l2 := goal_count.label_settings
	var _l3 := ceili(style.min_text(tier))
	_l2.font_size = _count_base
	while _l2.font_size > _l3 and goal_count.get_minimum_size().x > _l1 * 0.5:
		_l2.font_size -= 1
		_l2.line_spacing = roundf(LINE_PITCH_EM * _l2.font_size) - _l2.font.get_height(_l2.font_size)

func _fit_chips() -> void:
	if not sup_row.visible:
		return
	var _l0 := sup_chips.size.x
	var _l1 := 0.0
	var _l2 := 0.0
	for _l3 in sup_chips.get_children():
		var _l4 := _l3 as Control
		_l4.size = _l4.get_combined_minimum_size()
		_l2 = maxf(_l2, _l4.size.y)
	sup_chips.custom_minimum_size.y = _l2
	for _l3 in sup_chips.get_children():
		var _l4 := _l3 as Control
		_l4.position = Vector2(_l1, (sup_chips.size.y - _l4.size.y) / 2.0)
		_l4.visible = _l0 > 0.0 and _l1 + _l4.size.x <= _l0 + 0.5
		_l1 += _l4.size.x + _gap("chip_gap")

func goal_bottom_and_detail_top() -> Vector2:
	return Vector2(goal.position.y + goal.size.y, detail.position.y)

func detail_bottom_and_signup_top() -> Vector2:
	return Vector2(detail.position.y + detail.size.y, panel.position.y)

func _count(n: int) -> String:
	return "%s %s%s" % [n0(n), _lower(), "" if n == 1 else "s"]

func _flag_of(_l0: String, _l1: float) -> TextureRect:
	if _l0.length() != 2:
		return null
	var _l2 := TygaZenCountries.flag(_l0)
	if _l2 == null:
		return null
	var _l3 := TextureRect.new()
	_l3.texture = _l2
	_l3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_l3.stretch_mode = TextureRect.STRETCH_SCALE
	_l3.custom_minimum_size = Vector2(_l1, _l1 * 0.75)
	_l3.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_l3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return _l3

func _handle_of(p: Dictionary) -> String:
	var _l0 := str(p.get("handle", ""))
	return _l0 if not _l0.is_empty() else "%s #%d" % [_noun(), int(p.get("seq", 0))]

func _paint_supporters(t: Variant) -> void:
	var _l0 := int(t.get("confirmed", 0)) if t is Dictionary and t.get("confirmed") != null else 0
	var n := _l0 if _l0 > 0 else (ROOT.people.size() if ROOT != null else 0)
	painted_total = n
	for _l1 in sup_chips.get_children():
		sup_chips.remove_child(_l1)
		_l1.queue_free()
	var people: Array = ROOT.people if ROOT != null else []
	for p in people.slice(0, 5):
		var _l2 := PanelContainer.new()
		_l2.add_to_group(CHIP_GROUP)
		var _l3 := box(C("field"), C("line"), 1, 12)
		_l3.content_margin_left = _gap("chip_pad")
		_l3.content_margin_right = _gap("chip_pad")
		_l3.content_margin_top = _gap("chip_pad_y")
		_l3.content_margin_bottom = _gap("chip_pad_y")
		_l2.add_theme_stylebox_override("panel", _l3)
		_l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var _l4 := HBoxContainer.new()
		_l4.add_theme_constant_override("separation", int(_gap("chip_flag")))
		var _l5 := _flag_of(str(p.get("country", "")), 14.0)
		if _l5 != null:
			_l4.add_child(_l5)
		_l4.add_child(text(_handle_of(p), 12, C("text")))
		_l2.add_child(_l4)
		sup_chips.add_child(_l2)
	sup_row.visible = n > 0

func _render_people(n: TreeNode) -> void:
	var _l0: Array = n.people if n != null else []
	var _l1 := painted_total if n == ROOT and painted_total > 0 else _l0.size()
	people_head.text = "%ss · %s" % [_noun(), n0(_l1)]
	for _l2 in people_list.get_children():
		people_list.remove_child(_l2)
		_l2.queue_free()
	if _l0.is_empty():
		var _l3 := wrapped(text(_os("peopleNone", "No one here yet. Plant the first vote."), 13, C("dim")), false)
		people_list.add_child(_l3)
		return
	var _l4: Array = _l0.filter(func(p) -> bool: return p.get("you") == true)
	var _l5: Array = _l4 + _l0.filter(func(p) -> bool: return p.get("you") != true)
	for p in _l5:
		var _l6: bool = p.get("you") == true
		var _l7 := PanelContainer.new()
		_l7.add_to_group(PERSON_GROUP)
		var _l8 := StyleBoxFlat.new()
		_l8.draw_center = false
		_l8.border_color = C("line")
		_l8.border_width_bottom = 1
		_l7.add_theme_stylebox_override("panel", _l8)
		_l7.custom_minimum_size.y = _gap("person_h")
		_l7.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var _l9 := HBoxContainer.new()
		_l9.add_theme_constant_override("separation", int(_gap("person_gap")))
		var _l10 := _flag_of(str(p.get("country", "")), 16.0)
		if _l10 != null:
			_l9.add_child(_l10)
		var _l11 := wrapped(text(_handle_of(p), 14, C("accent2") if _l6 else C("text"), _l6), false)
		_l11.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_l11.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_l11.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_l9.add_child(_l11)
		var _l12 := _l11.label_settings.font_size
		_l7.custom_minimum_size.y = maxf(_gap("person_h"), roundf(LINE_PITCH_EM * _l12) + 2.0 * _gap("person_pad_y"))
		if _l6 or p.get("founder") == true:
			var _l13 := PanelContainer.new()
			var _l14 := box(Color(0, 0, 0, 0), C("accent"), 1, 6)
			_l14.content_margin_left = 5
			_l14.content_margin_right = 5
			_l13.add_theme_stylebox_override("panel", _l14)
			_l13.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			_l13.add_child(text(_os("you", "You") if _l6 else _os("founder", "Founder"), 11, C("accent"), true))
			_l9.add_child(_l13)
		_l7.add_child(_l9)
		people_list.add_child(_l7)
	var _l15: int = painted_total if n == ROOT else maxi(n.harvesters, _l0.size())
	if _l15 > _l0.size():
		var _l16 := wrapped(text("Showing the newest %s of %s" % [n0(_l0.size()), n0(_l15)], 13, C("dim")), false)
		_l16.name = MORE_NAME
		people_list.add_child(gap(_gap("people_more")))
		people_list.add_child(_l16)

func _say(_l0: String, _l1: Color) -> void:
	message.text = _l0
	message.label_settings.font_color = _l1
	message.visible = not _l0.is_empty()

static func _looks_like_email(_l0: String) -> bool:
	var _l1 := RegEx.create_from_string("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")
	return _l1.search(_l0) != null

func _submit_pressed() -> void:
	if _compact() and collapsed:
		_set_collapsed(false)
		email_field.grab_focus()
		return
	_submit()

func _submit() -> void:
	var _l0 := _member()
	var _l1 := email_field.text.strip_edges()
	if not _l0 and not _looks_like_email(_l1):
		_say("That email does not look right. Check it and try again.", C("error"))
		return
	var _l2 := {"planted": plant_key, "source": _os("source")}
	var _l3 := handle_field.text.strip_edges()
	if not _l0 and not _l3.is_empty():
		_l2["handle"] = _l3
	var _l4 := _os("ref")
	if TygaZenWishlistClient.is_wishlist_id(_l4):
		_l2["ref"] = _l4
	submit_button.disabled = true
	_say("Sending your confirmation…", C("dim"))
	var _l5: Dictionary
	if _l0:
		_l5 = await client.signup_member(_os("personaKey"), _l2)
	else:
		_l5 = await client.signup(_l1, _l2)
	if not is_instance_valid(self):
		return
	_signed(_l5)

func _signed(_l0: Dictionary) -> void:
	submit_button.disabled = false
	var _l1: Variant = opts.get("onSignup")
	if _l1 is Callable and _l1.is_valid():
		_l1.call(_l0)
	var _l2: Variant = _l0.get("data")
	if not _l0["ok"] or not (_l2 is Dictionary) or _l2.get("ok") != true:
		var _l3 := str(_l0.get("error", ""))
		_say(("%s names use letters, digits, spaces and dashes (24 at most)." % _noun()) if _l3 == "handle-invalid"
			else ("That email does not look right." if _l3 in ["email-required", "invalid_email"]
			else "Something went wrong. Try again shortly."), C("error"))
		return
	if _l2.get("status") == "confirmed":
		_say("You are already in the field. Nice.", C("accent2"))
	else:
		var _l4 := str(_l2["sentTo"]) if _l2.get("sentTo") is String else ""
		_say(("Check %s and click the confirm link to plant your vote." % _l4) if not _l4.is_empty()
			else "Check your inbox and click the confirm link to plant your vote.", C("accent2"))
	email_field.text = ""
	handle_field.text = ""

func _dashboard(_l0: String) -> void:
	var _l1: Dictionary = await client.me(_l0)
	if not is_instance_valid(self) or not _l1["ok"] or not (_l1["data"] is Dictionary) or not (_l1["data"].get("me") is Dictionary):
		return
	var _l2: Dictionary = _l1["data"]
	var _l3: Dictionary = _l2["me"]
	capture.visible = false
	dash.visible = true
	var _l4 := str(_l3["handle"]) if _l3.get("handle") is String else ""
	var _l5 := int(_l3.get("seq", 0)) if _l3.get("seq") != null else 0
	pos_label.text = _l4 if not _l4.is_empty() else "%s #%d" % [_noun(), _l5]
	pos_sub.text = "Queue position #%d · you are in the field" % _l5
	share_field.text = str(_l2["shareUrl"]) if _l2.get("shareUrl") is String else ""
	var _l6 := "#" + C("accent2").to_html(false)
	var _l7 := int(_l3.get("refCount", 0)) if _l3.get("refCount") != null else 0
	branch_label.text = ("Your branch: [color=%s][b]%s[/b][/color] %s%s recruited" % [_l6, n0(_l7), _lower(), "" if _l7 == 1 else "s"]) \
		if _l7 > 0 else "Your branch is empty: share your link to grow it."
	_paint_goal(_l2.get("totals"))

func _exit_tree() -> void:
	_unlink(ROOT)
	ROOT = null
	selected = null
	hover = null
	visible_nodes = []
	hidden_nodes = {}
	_tweens = []
	_down = null

static func _unlink(n: TreeNode) -> void:
	if n == null:
		return
	for _l0 in n.children:
		_unlink(_l0)
	n.children = []
	n.parent = null

func _layout_table() -> Dictionary:
	return LAYOUT

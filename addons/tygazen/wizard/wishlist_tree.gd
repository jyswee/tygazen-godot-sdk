class_name TygaZenWishlistTree
extends TygaZenSdkView

const LAYOUT := {
	"box_side": 17, "box_top": 12, "box_bottom": 12,
	"goal_top": 20, "goal_bar": 12, "goal_bottom": 13,
	"detail_top": 18, "detail_bottom": 20, "badge_top": 4, "badge_bottom": 3, "badge_kind": 8, "kind_name": 11,
	"name_blurb": 11, "blurb_meta": 15, "name_meta": 14,
	"panel_top": 20, "panel_bottom": 19, "kicker": 17, "heading_lead": 14, "lead_plant": 19, "plant_fields": 16,
	"field_field": 8, "field_submit": 12, "submit_inset": 3, "submit_message": 11, "message_note": 13,
	"crumbs_pad": 16,
	"close_left": 16, "close_top": 14, "close_pad": 14,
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

const LEVEL_GAP := 200.0
const SPRING := 40.0
const DAMPING := 7.5
const REPULSE := 78.0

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
	var has_children_list := false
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
var field: Control
var detail: PanelContainer
var crumbs: PanelContainer
var crumbs_row: HBoxContainer
var goal: PanelContainer
var panel: PanelContainer
var capture: VBoxContainer
var dash: VBoxContainer
var goal_count: Label
var goal_next: Label
var goal_gate: Label
var _goal_gate_box: PanelContainer
var _next_full := ""
var _blurb_full := ""
var _count_base := 0
var _fit_key := ""
var _blurb_key := ""
var goal_fill: ColorRect
var goal_bar: Control
var plant_label: Label
var message: Label
var detail_kind: Label
var detail_name: Label
var detail_blurb: Label
var detail_meta: RichTextLabel
var detail_badge: Label
var detail_badge_box: PanelContainer
var _blurb_gap: Control
var _meta_gap: Control
var _crumbs_clip: Control
var pos_label: Label
var pos_sub: Label
var branch_label: RichTextLabel
var email_field: LineEdit
var handle_field: LineEdit
var share_field: LineEdit
var submit_button: Button
var close_button: Button

var ROOT: TreeNode
var selected: TreeNode
var hover: TreeNode
var visible_nodes: Array = []
var cam_x := 0.0
var cam_y := 0.0
var cam_z := 1.0
var _goal_ratio := 0.0
var _tweens: Array = []
var _particles: Array = []
var plant_key := ""
var _clock := 0.0
var _fonts: Dictionary = {}
var _pts: Dictionary = {}
var _down: Variant = null
var _panned := false
var _pinch: Variant = null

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

func nodes() -> Array:
	return visible_nodes

func tap(_l0: TreeNode) -> void:
	await _toggle(_l0)

func _noun() -> String:
	return _os("noun", "Supporter")

func _lower() -> String:
	return _noun().to_lower()

func _field_word() -> String:
	return _os("field", "the whole field")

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
	field.mouse_exited.connect(func() -> void: hover = null)
	add_child(field)

	goal = _box(GOAL_NAME, 14, _gap("goal_top"), _gap("goal_bottom"))
	var _l2 := VBoxContainer.new()
	_l2.add_theme_constant_override("separation", int(_gap("goal_bar")))
	goal.add_child(_l2)
	var _l3 := HBoxContainer.new()
	_l3.add_theme_constant_override("separation", 8)
	goal_count = text(_count(0), 13, C("accent"), true, _display_font())
	goal_count.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	goal_count.autowrap_mode = TextServer.AUTOWRAP_OFF
	_count_base = goal_count.label_settings.font_size
	_l3.add_child(goal_count)
	var _l4 := VBoxContainer.new()
	_l4.add_theme_constant_override("separation", 4)
	_l4.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l4.custom_minimum_size.x = 60
	goal_next = text("", 12, C("dim"))
	goal_next.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	goal_next.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	goal_next.mouse_filter = Control.MOUSE_FILTER_PASS
	_l4.add_child(goal_next)
	_goal_gate_box = PanelContainer.new()
	_goal_gate_box.size_flags_horizontal = Control.SIZE_SHRINK_END
	var _l5 := box(Color(0, 0, 0, 0), C("accent"), 1, 6)
	_l5.content_margin_left = 7
	_l5.content_margin_right = 7
	_l5.content_margin_top = 1
	_l5.content_margin_bottom = 1
	_goal_gate_box.add_theme_stylebox_override("panel", _l5)
	goal_gate = text("", 10, C("accent"), true, _display_font())
	_goal_gate_box.add_child(goal_gate)
	_goal_gate_box.visible = false
	_l4.add_child(_goal_gate_box)
	_l3.add_child(_l4)
	_l2.add_child(_l3)
	goal_bar = Panel.new()
	goal_bar.custom_minimum_size = Vector2(0, 8)
	goal_bar.add_theme_stylebox_override("panel", box(C("field"), Color(0, 0, 0, 0), 0, 4))
	goal_bar.clip_contents = true
	goal_fill = ColorRect.new()
	goal_fill.color = C("accent2")
	goal_fill.size = Vector2(0, 8)
	goal_bar.add_child(goal_fill)
	goal_bar.resized.connect(func() -> void: goal_fill.size = Vector2(goal_bar.size.x * _goal_ratio, 8))
	_l2.add_child(goal_bar)
	add_child(goal)

	detail = _box(DETAIL_NAME, 16, _gap("detail_top"), _gap("detail_bottom"))
	detail.visible = false
	var _l6 := VBoxContainer.new()
	_l6.add_theme_constant_override("separation", 0)
	detail.add_child(_l6)
	detail_badge_box = PanelContainer.new()
	detail_badge_box.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	detail_badge = text("", 10, C("accent2"), true)
	detail_badge_box.add_child(detail_badge)
	_l6.add_child(detail_badge_box)
	detail_kind = text("", 11, C("info"), true, _display_font())
	_l6.add_child(gap(_gap("badge_kind")))
	_l6.add_child(detail_kind)
	_l6.add_child(gap(_gap("kind_name")))
	detail_name = wrapped(text("", 18, C("accent"), true), false)
	_l6.add_child(detail_name)
	detail_blurb = wrapped(text("", 14, C("text")), false)
	detail_blurb.mouse_filter = Control.MOUSE_FILTER_PASS
	_blurb_gap = gap(_gap("name_blurb"))
	_l6.add_child(_blurb_gap)
	_l6.add_child(detail_blurb)
	detail_meta = _rich(12, C("dim"))
	_meta_gap = gap(_gap("blurb_meta"))
	_l6.add_child(_meta_gap)
	_l6.add_child(detail_meta)
	detail.draw.connect(_detail_edge)
	add_child(detail)

	crumbs = _box(CRUMBS_NAME, 20, _gap("crumbs_pad"), _gap("crumbs_pad"))
	crumbs.clip_contents = true
	_crumbs_clip = Control.new()
	_crumbs_clip.clip_contents = true
	_crumbs_clip.mouse_filter = Control.MOUSE_FILTER_PASS
	crumbs.add_child(_crumbs_clip)
	crumbs_row = HBoxContainer.new()
	crumbs_row.add_theme_constant_override("separation", 0)
	_crumbs_clip.add_child(crumbs_row)
	add_child(crumbs)

	panel = _box(PANEL_NAME, 18, _gap("panel_top"), _gap("panel_bottom"))
	var _l7 := VBoxContainer.new()
	_l7.add_theme_constant_override("separation", 0)
	panel.add_child(_l7)
	capture = VBoxContainer.new()
	capture.add_theme_constant_override("separation", 0)
	_l7.add_child(capture)
	capture.add_child(_kicker(_os("kicker", "WISHLIST NOW")))
	capture.add_child(text(_os("heading", "Plant your vote"), 22, C("accent"), true))
	capture.add_child(gap(_gap("heading_lead")))
	var _l8 := not _os("personaKey").is_empty()
	var _l9 := wrapped(text(_os("memberLead", "You are signed in: one tap and we mail your confirm link to your own address.") if _l8
		else _os("lead", "Join the field and be first in. Confirm once, no account needed."), 14, C("dim")), false)
	capture.add_child(_l9)
	capture.add_child(gap(_gap("lead_plant")))
	var _l10 := HBoxContainer.new()
	_l10.add_theme_constant_override("separation", 0)
	_l10.add_child(text("Planting on: ", 13, C("dim")))
	plant_label = text(_field_word(), 13, C("accent2"), true)
	plant_label.name = PLANT_NAME
	plant_label.clip_text = true
	plant_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l10.add_child(plant_label)
	capture.add_child(_l10)
	capture.add_child(gap(_gap("plant_fields")))
	handle_field = _line_edit(HANDLE_NAME, _noun() + " name (optional)")
	handle_field.max_length = 24
	email_field = _line_edit(EMAIL_NAME, "you@example.com")
	if not _l8:
		capture.add_child(handle_field)
		capture.add_child(gap(_gap("field_field")))
		capture.add_child(email_field)
		capture.add_child(gap(_gap("field_submit")))
	else:
		tree_exiting.connect(func() -> void:
			handle_field.free()
			email_field.free())
	submit_button = pill(_os("submit", "Wishlist"), C("accent2"), C("nodeInk"), C("accent2"), 14, _submit, 46.0, 10.0, 0.0)
	submit_button.name = SUBMIT_NAME
	var _l11 := MarginContainer.new()
	_l11.add_theme_constant_override("margin_left", int(_gap("submit_inset")))
	_l11.add_theme_constant_override("margin_right", int(_gap("submit_inset")))
	_l11.add_child(submit_button)
	capture.add_child(_l11)
	capture.add_child(gap(_gap("submit_message")))
	message = wrapped(text("", 13, C("dim")), false)
	message.name = MESSAGE_NAME
	capture.add_child(message)
	capture.add_child(gap(_gap("message_note")))
	capture.add_child(wrapped(text(_os("note", "Double opt-in. One email to confirm, then only news that matters. We never show your email on the field."), 11, C("dim")), false))

	dash = VBoxContainer.new()
	dash.name = DASH_NAME
	dash.visible = false
	dash.add_theme_constant_override("separation", 0)
	_l7.add_child(dash)
	dash.add_child(_kicker("YOU ARE IN THE FIELD"))
	pos_label = text("", 20, C("accent"), true, _display_font())
	dash.add_child(pos_label)
	pos_sub = text("", 12, C("dim"))
	dash.add_child(pos_sub)
	dash.add_child(gap(10))
	dash.add_child(wrapped(text("Grow your branch. Every %s you recruit sprouts under you." % _lower(), 13, C("dim")), false))
	dash.add_child(gap(8))
	var _l12 := HBoxContainer.new()
	share_field = _line_edit("tz-wishlist-share", "")
	share_field.editable = false
	share_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l12.add_child(share_field)
	var _l13 := pill("Copy", C("info"), C("nodeInk"), C("info"), 14, func() -> void: DisplayServer.clipboard_set(share_field.text), 42.0, 10.0, 0.0)
	_l12.add_child(_l13)
	dash.add_child(_l12)
	dash.add_child(gap(8))
	branch_label = _rich(13, C("dim"))
	dash.add_child(branch_label)
	add_child(panel)

	if full_screen:
		close_button = pill(_os("close", "Close"), C("panel"), C("text"), C("line"), 14, close, 40.0, 20.0, 1.0)
		for _l14 in ["normal", "hover", "pressed", "focus", "disabled"]:
			var _l15 := close_button.get_theme_stylebox(_l14) as StyleBoxFlat
			_l15.content_margin_left = _gap("close_pad")
			_l15.content_margin_right = _gap("close_pad")
		close_button.name = CLOSE_NAME
		close_button.add_theme_font_override("font", font_of(_body_font(), false))
		close_button.position = Vector2(_gap("close_left"), _gap("close_top"))
		add_child(close_button)
	_boot()

func _box(_l0: String, _l1: float, _l2 := -1.0, _l3 := -1.0) -> PanelContainer:
	var _l4 := PanelContainer.new()
	_l4.name = _l0
	var _l5 := box(C("panel"), C("line"), 2, _l1)
	_l5.content_margin_left = _gap("box_side")
	_l5.content_margin_right = _gap("box_side")
	_l5.content_margin_top = _l2 if _l2 >= 0.0 else _gap("box_top")
	_l5.content_margin_bottom = _l3 if _l3 >= 0.0 else _gap("box_bottom")
	_l4.add_theme_stylebox_override("panel", _l5)
	_l4.mouse_filter = Control.MOUSE_FILTER_STOP
	return _l4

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

func _line_edit(_l0: String, _l1: String) -> LineEdit:
	var t := LineEdit.new()
	t.name = _l0
	t.placeholder_text = _l1
	t.custom_minimum_size = Vector2(0, 42)
	for _l2 in ["normal", "focus", "read_only"]:
		var _l3 := box(C("field"), C("line") if _l2 != "focus" else C("accent2"), 2, 10)
		_l3.content_margin_left = 10
		_l3.content_margin_right = 10
		t.add_theme_stylebox_override(_l2, _l3)
	t.add_theme_color_override("font_color", C("text"))
	t.add_theme_color_override("font_uneditable_color", C("text"))
	t.add_theme_color_override("font_placeholder_color", Color(C("text"), 0.92))
	t.add_theme_font_override("font", font_of(_body_font(), false))
	t.add_theme_font_size_override("font_size", style.text_size(14, tier))
	return t

func _place_panels() -> void:
	var _l0 := size.x
	var _l1 := size.y
	var _l2 := _l0 <= 768.0
	var _l3 := minf(520.0, _l0 * (0.70 if _l2 else 0.60))
	var _l4 := _l0 * (0.58 if _l2 else 0.50) - _l3 / 2.0
	goal.size = Vector2(_l3, 0)
	goal.position = Vector2(_l4, 12)
	goal.size = Vector2(_l3, goal.get_combined_minimum_size().y)
	var _l5 := (_l0 - 24.0) if _l2 else 300.0
	_fit_goal(_l2)
	goal.size = Vector2(_l3, goal.get_combined_minimum_size().y)
	var _l6 := (_l0 - 24.0) if _l2 else 360.0
	panel.size = Vector2(_l6, 0)
	var _l7 := panel.get_combined_minimum_size().y
	panel.size = Vector2(_l6, _l7)
	panel.position = Vector2(_l0 - 12 - _l6, _l1 - 12 - _l7)
	detail.size = Vector2(_l5, 0)
	detail.position = Vector2(12, goal.position.y + goal.size.y + 12.0)
	_fit_detail(_l2, panel.position.y)
	detail.size = Vector2(_l5, detail.get_combined_minimum_size().y)
	crumbs.visible = not _l2 and ROOT != null
	if crumbs.visible:
		var _l8 := crumbs_row.get_combined_minimum_size()
		crumbs_row.size = _l8
		_crumbs_clip.custom_minimum_size = Vector2(0, _l8.y)
		var _l9 := crumbs.get_theme_stylebox("panel")
		var _l10 := crumbs.get_combined_minimum_size()
		var _l11 := minf(_l8.x + _l9.content_margin_left + _l9.content_margin_right, _l0 * 0.40)
		crumbs.size = Vector2(_l11, _l10.y)
		crumbs.position = Vector2(_l0 / 2.0 - _l11 / 2.0, _l1 - 12 - _l10.y)

func _make_part(_l0: Dictionary, kind: String, depth: int, parent: TreeNode) -> TreeNode:
	var _l1 := TreeNode.new()
	_l1.key = str(_l0.get("key", "")) if _l0.get("key") != null else ""
	_l1.name = str(_l0["label"]) if _l0.get("label") != null else _l1.key
	_l1.kind = kind
	_l1.blurb = str(_l0["blurb"]) if _l0.get("blurb") != null else ""
	_l1.harvesters = int(_l0.get("harvesters", 0)) if _l0.get("harvesters") != null else 0
	_l1.upcoming = _l0.get("upcoming") == true
	_l1.depth = depth
	_l1.parent = parent
	return _l1

func _make_person(_l0: Dictionary, depth: int, parent: TreeNode) -> TreeNode:
	var _l1 := TreeNode.new()
	var _l2 := str(_l0["handle"]) if _l0.get("handle") != null else ""
	_l1.key = str(_l0.get("id", ""))
	_l1.public_id = _l1.key
	_l1.name = _l2 if not _l2.is_empty() else "%s #%d" % [_noun(), int(_l0.get("seq", 0))]
	_l1.kind = "harvester"
	_l1.ref_count = int(_l0.get("refCount", 0)) if _l0.get("refCount") != null else 0
	_l1.harvesters = _l1.ref_count
	_l1.depth = depth
	_l1.parent = parent
	return _l1

func _kids_of(_l0: Dictionary, depth: int, parent: TreeNode) -> Array:
	var _l1: Array = []
	for _l2 in _l0.get("children", []):
		if _l2 is Dictionary:
			_l1.append(_make_part(_l2, str(_l2.get("kind", "")) if _l2.get("kind") != null else "", depth, parent))
	for _l3 in _l0.get("harvesters", []):
		if _l3 is Dictionary:
			_l1.append(_make_person(_l3, depth, parent))
	return _l1

func _boot() -> void:
	var _l0: Dictionary = TygaZenGameCenterClient.fail("wishlist-not-configured")
	if client.client != null:
		_l0 = await client.tree()
	if not is_instance_valid(self) or is_queued_for_deletion():
		return
	if not _l0["ok"] or not (_l0["data"] is Dictionary) or _l0["data"].get("ok") != true:
		_say("The field is resting. The wishlist still works: drop your email.", C("dim"))
		return
	var _l1: Dictionary = _l0["data"]
	ROOT = _make_part(_l1["node"] if _l1.get("node") is Dictionary else {"key": "root", "label": _os("titleName")}, "root", 0, null)
	ROOT.expanded = true
	ROOT.loaded = true
	ROOT.children = _kids_of(_l1, 1, ROOT)
	_layout()
	_render_crumbs()
	_paint_goal(_l1.get("totals"))
	if _os("confirm") == "1" and not _os("id").is_empty():
		_dashboard(_os("id"))
	elif _os("confirm") in ["invalid", "expired"]:
		_say("That confirmation link is invalid or expired. Try wishlisting again.", C("error"))

func _load_children(_l0: TreeNode) -> void:
	if _l0.loaded or _l0.loading:
		return
	_l0.loading = true
	var _l1: Array = []
	if _l0.kind == "harvester":
		var _l2: Dictionary = await client.me(_l0.public_id)
		if _l2["ok"] and _l2["data"] is Dictionary:
			for _l3 in _l2["data"].get("branch", []):
				if _l3 is Dictionary:
					_l1.append(_make_person(_l3, _l0.depth + 1, _l0))
	else:
		var _l2: Dictionary = await client.tree(_l0.key)
		if _l2["ok"] and _l2["data"] is Dictionary:
			_l1 = _kids_of(_l2["data"], _l0.depth + 1, _l0)
	_l0.loading = false
	_l0.loaded = true
	_l0.children = _l1

func _toggle(_l0: TreeNode) -> void:
	if _l0.expanded:
		_l0.expanded = false
		_layout()
		if selected == _l0:
			_select(_l0.parent)
		return
	await _load_children(_l0)
	if not is_instance_valid(self):
		return
	_l0.expanded = true
	if not _l0.children.is_empty():
		_layout()
	_select(_l0)

static func _leaf_weight(_l0: TreeNode) -> int:
	if not _l0.expanded or _l0.children.is_empty():
		return 1
	var _l1 := 0
	for _l2 in _l0.children:
		_l1 += _leaf_weight(_l2)
	return maxi(_l1, 1)

static func _wedge(_l0: TreeNode, _l1: float, _l2: float, _l3: Array) -> void:
	if not _l0.expanded:
		return
	var _l4 := 0
	for _l5 in _l0.children:
		_l4 += _leaf_weight(_l5)
	if _l4 == 0:
		_l4 = 1
	var _l6 := _l1
	for _l5 in _l0.children:
		var _l7 := float(_leaf_weight(_l5)) / _l4 * _l2
		var _l8 := _l6 + _l7 / 2.0
		var _l9: float = LEVEL_GAP * (1.0 + (_l5.depth - 1) * 0.78)
		_l5.tx = cos(_l8) * _l9
		_l5.ty = sin(_l8) * _l9
		if _l5.dragged:
			_l5.tx = _l5.vx
			_l5.ty = _l5.vy
		_l3.append(_l5)
		_wedge(_l5, _l6, _l7, _l3)
		_l6 += _l7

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
	_wedge(ROOT, -PI / 2.0, PI * 2.0, _l0)
	for _l1 in _l0:
		if is_nan(_l1.vx):
			var _l2: TreeNode = _l1.parent
			_l1.vx = _l2.vx if _l2 != null else 0.0
			_l1.vy = _l2.vy if _l2 != null else 0.0
			_l1.scale = 0.2
			var _l3: float = _l1.tx - _l1.vx
			var _l4: float = _l1.ty - _l1.vy
			var _l5 := maxf(sqrt(_l3 * _l3 + _l4 * _l4), 1.0)
			var _l6 := 0.0 if reduced else 820.0 + randf() * 320.0
			_l1.velx = _l3 / _l5 * _l6
			_l1.vely = _l4 / _l5 * _l6
			if reduced:
				_l1.vx = _l1.tx
				_l1.vy = _l1.ty
		var _l7: TreeNode = _l1
		_tween(_l7, func() -> float: return _l7.scale, func(v: float) -> void: _l7.scale = v, 1.0, 320.0)
	visible_nodes = _l0

func _physics(_l0: float) -> void:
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
			var _l7 := _l6.vx - _l4.vx
			var _l8 := _l6.vy - _l4.vy
			var _l9 := sqrt(_l7 * _l7 + _l8 * _l8)
			if _l9 < 1.0:
				_l7 = randf() - 0.5
				_l8 = randf() - 0.5
				_l9 = 1.0
			if _l9 < REPULSE:
				var _l10 := (REPULSE - _l9) / REPULSE * 1300.0 * _l1
				var _l11 := _l7 / _l9 * _l10
				var _l12 := _l8 / _l9 * _l10
				if not _l4.dragged:
					_l4.velx -= _l11
					_l4.vely -= _l12
				if not _l6.dragged:
					_l6.velx += _l11
					_l6.vely += _l12
	for _l13 in visible_nodes:
		if _l13 == ROOT or _l13.dragged or is_nan(_l13.vx):
			continue
		_l13.velx += (_l13.tx - _l13.vx) * SPRING * _l1 - _l13.velx * DAMPING * _l1
		_l13.vely += (_l13.ty - _l13.vy) * SPRING * _l1 - _l13.vely * DAMPING * _l1
		_l13.vx += _l13.velx * _l1
		_l13.vy += _l13.vely * _l1

func _tween(_l0: Object, _l1: Callable, _l2: Callable, _l3: float, _l4: float) -> void:
	_tweens = _tweens.filter(func(t) -> bool: return not (t["obj"] == _l0 and t["to"] == _l3))
	_tweens.append({"obj": _l0, "set": _l2, "from": float(_l1.call()), "to": _l3, "t": 0.0, "ms": 1.0 if reduced else _l4})

func _step_tweens(_l0: float) -> void:
	for _l1 in range(_tweens.size() - 1, -1, -1):
		var t: Dictionary = _tweens[_l1]
		t["t"] += _l0
		var _l2 := minf(1.0, t["t"] / t["ms"])
		var _l3 := 1.0 - pow(1.0 - _l2, 3.0)
		t["set"].call(t["from"] + (t["to"] - t["from"]) * _l3)
		if _l2 >= 1.0:
			_tweens.remove_at(_l1)

func _W() -> float:
	return field.size.x if field.size.x > 1.0 else 800.0

func _H() -> float:
	return field.size.y if field.size.y > 1.0 else 600.0

func _to_screen(_l0: float, _l1: float) -> Vector2:
	return Vector2((_l0 - cam_x) * cam_z + _W() / 2.0, (_l1 - cam_y) * cam_z + _H() / 2.0)

func _to_world(_l0: Vector2) -> Vector2:
	return Vector2((_l0.x - _W() / 2.0) / cam_z + cam_x, (_l0.y - _H() / 2.0) / cam_z + cam_y)

func _process(_l0: float) -> void:
	if field == null:
		return
	var _l1 := clampf(_l0 * 1000.0, 0.0, 100.0)
	_clock += _l0
	_step_tweens(_l1)
	_physics(_l1)
	for _l2 in visible_nodes.size():
		var _l3: TreeNode = visible_nodes[_l2]
		if _l3 == ROOT or _l3.dragged or reduced:
			_l3.dx = 0.0
			_l3.dy = 0.0
			continue
		_l3.dx = sin(_clock * 0.6 + _l2 * 1.7) * 2.5
		_l3.dy = cos(_clock * 0.5 + _l2 * 2.3) * 2.5
	for _l2 in range(_particles.size() - 1, -1, -1):
		var _l4: Dictionary = _particles[_l2]
		_l4["age"] += _l1 / 1000.0
		if _l4["age"] > _l4["life"]:
			_particles.remove_at(_l2)
			continue
		_l4["p"] += _l4["v"] * _l1 / 1000.0
		_l4["v"].y += 210.0 * _l1 / 1000.0
	_place_panels()
	field.queue_redraw()

func _color_for(_l0: TreeNode) -> Color:
	match _l0.kind:
		"root": return C("root")
		"branch": return C("branch")
		"harvester": return C("harvester")
		"dream": return C("dream")
	return C("content")

static func metrics(_l0: TreeNode) -> Array:
	var _l1 := _l0.kind == "root"
	var _l2 := _l0.kind == "harvester"
	var _l3 := 15 if _l1 else (11 if _l2 else 12)
	var _l4 := 46.0 if _l1 else (26.0 if _l2 else 38.0)
	var _l5 := _l0.name.length() * _l3 * 0.64 + _l4
	return [maxf(_l5, 110.0 if _l1 else (56.0 if _l2 else 78.0)), 38.0 if _l1 else (22.0 if _l2 else 28.0), _l3]

func _font(_l0: bool) -> Font:
	if not _fonts.has(_l0):
		_fonts[_l0] = font_of(_body_font(), _l0)
	return _fonts[_l0]

func _paint() -> void:
	if _saucer_on() and ROOT != null and not is_nan(ROOT.vx):
		_saucer()
	var _l0 := C("link")
	for _l1 in visible_nodes:
		if _l1.parent == null or is_nan(_l1.vx) or is_nan(_l1.parent.vx):
			continue
		var _l2 := _to_screen(_l1.parent.vx + _l1.parent.dx, _l1.parent.vy + _l1.parent.dy)
		var _l3 := _to_screen(_l1.vx + _l1.dx, _l1.vy + _l1.dy)
		field.draw_line(_l2, _l3, Color(_l0, _l0.a * minf(1.0, _l1.scale)), 1.0, true)
	for _l4 in visible_nodes:
		if _l4 != hover and _l4 != selected:
			_pill(_l4)
	if selected != null and visible_nodes.has(selected):
		_pill(selected)
	if hover != null and hover != selected and visible_nodes.has(hover):
		_pill(hover)
	for _l5 in _particles:
		var _l6: float = 1.0 - _l5["age"] / _l5["life"]
		field.draw_circle(_l5["p"], _l5["size"] * _l6 + 0.5, Color(_l5["c"], _l6))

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

func _pill(_l0: TreeNode) -> void:
	if is_nan(_l0.vx):
		return
	var _l1 := _l0.scale * cam_z
	var _l2 := _to_screen(_l0.vx + _l0.dx, _l0.vy + _l0.dy)
	var _l3 := metrics(_l0)
	var _l4: float = _l3[0]
	var _l5: float = _l3[1]
	var _l6: int = _l3[2]
	var _l7 := _l4 * _l1
	var _l8 := _l5 * _l1
	var _l9 := _color_for(_l0)
	var _l10 := _l0 == hover
	var _l11 := _l0 == selected
	var _l12 := minf(1.0, _l0.scale * 1.4)
	_rounded(_l2, _l7 + 10.0 * _l1, _l8 + 10.0 * _l1, Color(_l9, (0.30 if _l10 or _l11 else 0.14) * _l12))
	var _l13 := _l9 if _l11 or _l0.kind == "root" else C("nodeBase").lerp(_l9, 0.4 if _l0.expanded else (0.32 if _l10 else 0.18))
	_l13.a = _l12
	var _l14 := _l9 if _l10 else C("nodeBase").lerp(_l9, 0.6)
	_l14.a = _l12
	_rounded(_l2, _l7, _l8, _l13, _l14, 1.2)
	var _l15 := _l2.x - (_l4 / 2.0 - (12.0 if _l0.kind == "harvester" else 15.0)) * _l1
	var _l16 := C("nodeInk") if _l11 or _l0.kind == "root" else _l9
	_l16.a = _l12
	var _l17 := (3.0 if _l0.kind == "harvester" else 4.0) * _l1
	if _l0.kind == "harvester" or _l0.children.is_empty():
		field.draw_circle(Vector2(_l15, _l2.y), _l17, _l16)
	else:
		field.draw_arc(Vector2(_l15, _l2.y), _l17, 0.0, TAU, 16, _l16, 2.0 * _l1, true)
	_l0.sw = _l7
	_l0.sh = _l8
	var _l18 := maxi(1, roundi(_l6 * _l1))
	if _l18 >= 3:
		var _l19 := _font(_l0.kind != "harvester")
		var _l20 := maxf(1.0, (_l4 - (20.0 if _l0.kind == "harvester" else 26.0) - (22.0 if _l0.harvesters > 0 and _l0.kind != "harvester" else 0.0)) * _l1)
		var _l21 := C("nodeInk") if _l11 or _l0.kind == "root" else C("nodeText")
		_l21.a = _l12
		var _l22 := _l19.get_ascent(_l18)
		var _l23 := _l19.get_height(_l18)
		field.draw_string(_l19, Vector2(_l15 + 8.0 * _l1, _l2.y - _l23 / 2.0 + _l22), _l0.name, HORIZONTAL_ALIGNMENT_LEFT, _l20, _l18, _l21,
			TextServer.JUSTIFICATION_NONE, TextServer.DIRECTION_AUTO, TextServer.ORIENTATION_HORIZONTAL)
		if _l0.harvesters > 0 and _l0.kind != "harvester":
			var _l24 := maxi(1, roundi(9.0 * _l1))
			var _l25 := _font(true)
			field.draw_string(_l25, Vector2(_l2.x + (_l4 / 2.0 - 30.0) * _l1, _l2.y - 6.0 * _l1 + _l25.get_ascent(_l24)), n0(_l0.harvesters),
				HORIZONTAL_ALIGNMENT_RIGHT, 22.0 * _l1, _l24, Color(C("harvester"), _l12))
		if _l0.upcoming:
			var _l26 := maxi(1, roundi(8.0 * _l1))
			var _l27 := _font(true)
			field.draw_string(_l27, Vector2(_l2.x + (_l4 / 2.0 - 34.0) * _l1, _l2.y - _l5 * _l1 / 2.0 - 12.0 * _l1 + _l27.get_ascent(_l26)), "SOON",
				HORIZONTAL_ALIGNMENT_LEFT, -1, _l26, Color(C("dream"), _l12))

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
	var _l2 := _to_screen(_l0, _l1)
	var _l3 := [C("harvester"), C("content"), C("branch"), Color.WHITE]
	for _l4 in 44:
		var _l5 := randf() * TAU
		var v := 60.0 + randf() * 240.0
		_particles.append({"p": _l2, "v": Vector2(cos(_l5) * v, sin(_l5) * v - 40.0), "life": 0.6 + randf() * 0.5, "age": 0.0,
			"size": 1.5 + randf() * 3.2, "c": _l3[randi() % _l3.size()]})

func _node_at(_l0: Vector2) -> TreeNode:
	for _l1 in range(visible_nodes.size() - 1, -1, -1):
		var _l2: TreeNode = visible_nodes[_l1]
		if is_nan(_l2.vx):
			continue
		var _l3 := _to_screen(_l2.vx + _l2.dx, _l2.vy + _l2.dy)
		if absf(_l0.x - _l3.x) <= _l2.sw / 2.0 and absf(_l0.y - _l3.y) <= _l2.sh / 2.0:
			return _l2
	return null

func _zoom_at(_l0: Vector2, _l1: float) -> void:
	var _l2 := _to_world(_l0)
	cam_z = clampf(_l1, 0.35, 2.2)
	var _l3 := _to_world(_l0)
	cam_x += _l2.x - _l3.x
	cam_y += _l2.y - _l3.y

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
	else:
		hover = _node_at(_l1)

func _release(_l0: int, _l1: Vector2) -> void:
	_pts.erase(_l0)
	if _pts.keys().filter(func(k) -> bool: return k >= 0).size() < 2:
		_pinch = null
	if _down != null and _down["node"] != null:
		_down["node"].dragged = false
	if not _panned and _down != null:
		var _l2 := _node_at(_l1)
		if _l2 != null:
			_toggle(_l2)
	_down = null

func _select(_l0: TreeNode) -> void:
	selected = _l0
	_render_crumbs()
	_render_detail(_l0)
	if _l0 == ROOT or _l0 == null:
		_set_plant("", _field_word())
	elif _l0.kind != "harvester" and _l0.kind != "branch":
		_set_plant(_l0.key, _l0.name)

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

func _render_detail(_l0: TreeNode) -> void:
	if _l0 == null or _l0 == ROOT:
		detail.visible = false
		return
	detail_kind.text = _kind_label(_l0.kind)
	detail_name.text = _l0.name
	_blurb_full = _l0.blurb
	_blurb_key = ""
	detail_blurb.text = _l0.blurb
	detail_blurb.tooltip_text = _l0.blurb
	detail_blurb.visible = not _l0.blurb.is_empty()
	_blurb_gap.visible = detail_blurb.visible
	_meta_gap.custom_minimum_size.y = _gap("blurb_meta") if detail_blurb.visible else _gap("name_meta")
	if _l0.upcoming or _l0.kind == "dream":
		_badge("NOT SHIPPED · PLANT TO VOTE", C("dream"))
	elif _l0.kind == "harvester" or _l0.kind == "branch":
		detail_badge_box.visible = false
	else:
		_badge("IN THE GAME", C("accent2"))
	var _l1 := "#" + C("accent2").to_html(false)
	if _l0.kind == "harvester":
		detail_meta.text = ("[color=%s][b]%s[/b][/color] in their branch" % [_l1, n0(_l0.harvesters)]) if _l0.harvesters > 0 \
			else "A fellow %s in the field" % _lower()
	elif _l0.kind == "branch":
		detail_meta.text = "Its parts are open in the field now. [color=%s][b]Pick one[/b][/color] to plant your vote on it." % _l1
	elif _l0.upcoming or _l0.kind == "dream":
		detail_meta.text = "Plant your vote here to [color=%s][b]vote this wish into the game[/b][/color]." % _l1
	else:
		detail_meta.text = "Plant your vote here to back this part of the field."
	detail.queue_redraw()
	_left_edge = _color_for(_l0)
	detail.visible = true

var _left_edge := Color.TRANSPARENT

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
		_l0.queue_free()
	var _l1: Array = []
	var _l2: TreeNode = selected if selected != null else ROOT
	while _l2 != null:
		_l1.push_front(_l2)
		_l2 = _l2.parent
	for _l3 in _l1.size():
		if _l3 > 0:
			crumbs_row.add_child(text(" › ", 13, C("line")))
		var _l4: TreeNode = _l1[_l3]
		var _l5 := Button.new()
		_l5.text = _l4.name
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
		for _l8 in ["normal", "hover", "pressed", "focus"]:
			_l5.add_theme_stylebox_override(_l8, _l7)
		_l5.pressed.connect(func() -> void: _focus(_l4))
		crumbs_row.add_child(_l5)

func _focus(_l0: TreeNode) -> void:
	_select(_l0)
	if not is_nan(_l0.vx):
		_tween(self, func() -> float: return cam_x, func(v: float) -> void: cam_x = v, _l0.vx, 420.0)
		_tween(field, func() -> float: return cam_y, func(v: float) -> void: cam_y = v, _l0.vy, 420.0)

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
	goal_next.tooltip_text = _next_full
	goal_gate.text = _l3
	_goal_gate_box.visible = not _l3.is_empty()
	goal_count.label_settings.font_size = _count_base
	_fit_key = ""

func _fit_goal(_l0: bool) -> void:
	var _l1 := goal.get_theme_stylebox("panel")
	var _l2 := goal.size.x - _l1.content_margin_left - _l1.content_margin_right
	var key := "%s|%s|%d|%s" % [_next_full, goal_count.text, roundi(_l2), _l0]
	if key == _fit_key or _l2 <= 0:
		return
	_fit_key = key
	var _l3 := goal_count.label_settings
	var _l4 := ceili(style.min_text(tier))
	_l3.font_size = _count_base
	while _l3.font_size > _l4 and goal_count.get_minimum_size().x > _l2 * 0.5:
		_l3.font_size -= 1
		_l3.line_spacing = roundf(LINE_PITCH_EM * _l3.font_size) - _l3.font.get_height(_l3.font_size)
	var _l5 := _l2 - goal_count.get_minimum_size().x - 8.0
	goal_next.text = _clamp_lines(goal_next, _next_full, _l5, 2) if _l0 else _next_full

static func _clamp_lines(_l0: Label, _l1: String, _l2: float, _l3: int) -> String:
	var _l4 := _height_of(_l0, "\n".join(PackedStringArray(range(_l3).map(func(_i) -> String: return "Next:"))), _l2) + 0.5
	return _clamp_height(_l0, _l1, _l2, _l4)

static func _clamp_height(_l0: Label, _l1: String, _l2: float, _l3: float) -> String:
	if _l1.is_empty() or _height_of(_l0, _l1, _l2) <= _l3:
		return _l1
	var _l4 := 0
	var _l5 := _l1.length()
	while _l4 < _l5:
		var _l6 := (_l4 + _l5 + 1) / 2
		if _height_of(_l0, _l1.left(_l6).strip_edges(false, true) + "…", _l2) <= _l3:
			_l4 = _l6
		else:
			_l5 = _l6 - 1
	return _l1.left(_l4).strip_edges(false, true) + "…" if _l4 > 0 else ""

static func _height_of(_l0: Label, _l1: String, _l2: float) -> float:
	var _l3 := _l0.label_settings
	var _l4 := TextParagraph.new()
	_l4.width = maxf(1.0, _l2)
	_l4.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	_l4.add_string(_l1, _l3.font, _l3.font_size)
	var _l5 := _l4.get_line_count()
	var _l6 := 0.0
	for _l7 in _l5:
		_l6 += _l4.get_line_size(_l7).y
	return _l6 + _l3.line_spacing * maxf(0, _l5 - 1)

func _fit_detail(_l0: bool, _l1: float) -> void:
	if not detail.visible or _blurb_full.is_empty() or not detail_blurb.visible:
		return
	var _l2 := detail.get_theme_stylebox("panel")
	var _l3 := detail.size.x - _l2.content_margin_left - _l2.content_margin_right
	var key := "%s|%d|%d|%d|%s" % [_blurb_full, roundi(_l3), roundi(_l1), roundi(detail.position.y), _l0]
	if key == _blurb_key:
		return
	_blurb_key = key
	if not _l0:
		detail_blurb.text = _blurb_full
		return
	detail_blurb.text = _blurb_full
	var _l4 := _height_of(detail_blurb, _blurb_full, _l3)
	var _l5 := detail.get_combined_minimum_size().y - detail_blurb.get_minimum_size().y
	if detail_blurb.get_minimum_size().y <= 0:
		_l5 = detail.get_combined_minimum_size().y - _l4
	var _l6 := _l1 - 12.0 - detail.position.y - _l5
	detail_blurb.text = _clamp_height(detail_blurb, _blurb_full, _l3, _l6)

func goal_bottom_and_detail_top() -> Vector2:
	return Vector2(goal.position.y + goal.size.y, detail.position.y)

func detail_bottom_and_signup_top() -> Vector2:
	return Vector2(detail.position.y + detail.size.y, panel.position.y)

func _count(_l0: int) -> String:
	return "%s %s%s" % [n0(_l0), _lower(), "" if _l0 == 1 else "s"]

func _say(_l0: String, _l1: Color) -> void:
	message.text = _l0
	message.label_settings.font_color = _l1

static func _looks_like_email(_l0: String) -> bool:
	var _l1 := RegEx.create_from_string("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")
	return _l1.search(_l0) != null

func _submit() -> void:
	var _l0 := not _os("personaKey").is_empty()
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
	await get_tree().create_timer(0.9, true, false, true).timeout
	if not is_instance_valid(self):
		return
	var _l8 := _find(ROOT, _l0)
	if _l8 != null and not is_nan(_l8.vx):
		_explode(_l8.vx, _l8.vy)
		_focus(_l8)

static func _find(_l0: TreeNode, _l1: String) -> TreeNode:
	if _l0 == null:
		return null
	if _l0.public_id == _l1:
		return _l0
	for _l2 in _l0.children:
		var _l3 := _find(_l2, _l1)
		if _l3 != null:
			return _l3
	return null

func _exit_tree() -> void:
	_unlink(ROOT)
	ROOT = null
	selected = null
	hover = null
	visible_nodes = []
	_tweens = []
	_down = null

static func _unlink(_l0: TreeNode) -> void:
	if _l0 == null:
		return
	for _l1 in _l0.children:
		_unlink(_l1)
	_l0.children = []
	_l0.parent = null

func _layout_table() -> Dictionary:
	return LAYOUT

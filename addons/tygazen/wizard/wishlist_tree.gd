class_name TygaZenWishlistTree
extends TygaZenSdkView

const LAYOUT := {
	"edge": 12,
	"box_side": 17, "box_top": 12, "box_bottom": 12,
	"goal_top": 20, "goal_bottom": 13,
	"goal_bar": 12, "bar_chips": 7,
	"count_next": 11, "next_gate": 10, "gate_pad_y": 4,
	"chip_gap": 6, "chip_pad": 8, "chip_pad_y": 8, "chip_flag": 6, "see_all_gap": 6, "see_all_h": 44, "see_all_pad": 10,
	"detail_top": 18, "detail_bottom": 20, "badge_top": 4, "badge_bottom": 3, "badge_kind": 8, "kind_name": 11,
	"name_blurb": 11, "blurb_meta": 15, "name_meta": 14,
	"meta_people": 14, "people_line": 12, "people_head": 8, "person_h": 30, "person_pad_y": 8, "person_gap": 6, "people_more": 8,
	"detail_close": 44, "detail_close_inset": 4, "detail_w": 300, "sheet_share": 0.45,
	"panel_top": 20, "panel_bottom": 19, "kicker": 17, "heading_lead": 14, "lead_plant": 19, "plant_fields": 16,
	"field_field": 8, "field_submit": 12, "submit_inset": 3, "submit_message": 19, "compact_message": 15, "message_note": 13, "panel_w": 360,
	"crumbs_pad": 4, "crumbs_under": 8,
	"close_left": 12, "close_top": 12, "close_h": 44, "close_pad": 14,
	"recentre_right": 16, "recentre_h": 44, "recentre_pad": 14, "recentre_above": 10,
	"field_h": 44, "copy_h": 44, "crumb_min": 44,
	"pill_hit": 44,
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
const CRUMB_SEP_NAME := "tz-wishlist-crumb-sep"
const STALE_NAME := "tz-wishlist-stale"
const RETRY_NAME := "tz-wishlist-retry"
const PEOPLE_LOADING_NAME := "tz-wishlist-people-loading"
const PEOPLE_FAILED_NAME := "tz-wishlist-people-failed"
const PEOPLE_RETRY_NAME := "tz-wishlist-people-retry"
const PEOPLE_END_NAME := "tz-wishlist-people-end"
const PEOPLE_SHOW_MORE_NAME := "tz-wishlist-people-show-more"
const NEAR_SCREENS := 1.5
enum ReadFailure { NONE, STALE, FAILED }
enum PeopleState { IDLE, LOADING, FAILED }
const CHIP_GROUP := "tz-wishlist-chip"
const PERSON_GROUP := "tz-wishlist-person"
const NARROW_WIDTH := 900.0
const GOAL_STACK_W := 440.0
const SIDE_SHEET_FIELD := 240.0
const SHORT_VIEW := 560.0

const LEVEL_GAP := 200.0
const SPRING := 40.0
const DAMPING := 7.5
const REPULSE := 78.0
const DRIFT := 4.0
const REST_STEP := 0.01
const REST_SNAP := 0.25
const REST_FRAMES := 24
const AMBIENT_S := 1.0 / 30.0
const AMBIENT_EARLY := 0.004
const AMBIENT_GAP := 0.1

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
	var people_cursor := ""
	var people_state := 0
	var people_seen := {}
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
	var rw := 0.0
	var rh := 0.0

class PillItem:
	extends Node2D
	var n: TreeNode
	var at := Vector2.ZERO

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
var panel_scroll: ScrollContainer
var _short := false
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
var _goal_stacked := false
var side_sheet := false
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
var keyboard := TygaZenSoftKeyboard.new()
var _kb_inset := 0.0
var _kb_keep := 0
var _kb_thaw := 0
var _frozen_free: Variant = null
var _kb_made_way: Array = []
var _kb_took_press := false
var _kb_swallow := false
var _back_frame := -1
var _plant_row: Control

var ROOT: TreeNode
var selected: TreeNode
var hover: TreeNode
var visible_nodes: Array = []
var hidden_nodes: Dictionary = {}
var show_root_people := false
static var _last_trees := {}
var read_failure := ReadFailure.NONE
var _fail_box: HFlowContainer
var _fail_label: Label
var _fail_retry: Button
var people_node: TreeNode
var _wired_people: Node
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
var ambient_ticks := 0
var redraws := 0
var full_redraws := 0
var pill_draws := 0
var frame_usec := 0
var _busy := false
var _wake_asked := false
var _fresh := true
var _rest_time := 0.0
var _amb_acc := 0.0
var _amb_elapsed := 0.0
var _amb_fresh := true
var _away := false
var _base_layer: Control
var _plate_layer: Control
var _rings: Array = []
var _link_layer: Control
var _pill_layer: Control
var _fx_layer: Control
var _items: Dictionary = {}
var _ci: CanvasItem
var _hid_free := Rect2()
var _hid_focus := false
var _hid_fset: Array = []
var _fonts: Dictionary = {}
var _widths: Dictionary = {}
var _pts: Dictionary = {}
var _down: Variant = null
var _panned := false
var _pinch: Variant = null
var _left_edge := Color.TRANSPARENT
var portrait := false
var _portrait: TygaZenWishlistPortrait
var safe_area_override := Rect2()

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
	return _os("noun", _served_noun if not _served_noun.is_empty() else "Supporter")

func _lower() -> String:
	return _noun().to_lower()

func _field_word() -> String:
	return words().line("field", opts.get("field"))

var _words: TygaZenTitleCopy
var _served_copy: Variant = null
var _served_noun := ""
var _last_totals: Variant = null
var words_shown := false
var kicker_label: Label
var heading_label: Label
var plant_on_label: Label
var dash_kicker: Label
var grow_label: Label
var copy_button: Button

func words() -> TygaZenTitleCopy:
	if _words == null:
		_words = TygaZenTitleCopy.wishlist(_os("titleName"), _noun(), _served_copy, style.words if style != null else Callable())
	return _words

func _take_words(_l0: Dictionary) -> void:
	if _l0.get("copy") is Dictionary:
		_served_copy = _l0["copy"]
	if _l0.get("noun") is String and not str(_l0["noun"]).strip_edges().is_empty():
		_served_noun = str(_l0["noun"])
	_words = null
	_put_words()

func _pill_text(_l0: Button, _l1: String) -> void:
	set_pill_text(_l0, _l1)

func _put_words() -> void:
	if kicker_label == null:
		return
	var _l0 := words()
	kicker_label.text = _l0.line("kicker", opts.get("kicker"), true)
	heading_label.text = _l0.line("heading", opts.get("heading"))
	(_panel_lead as Label).text = _l0.line("memberLead", opts.get("memberLead")) if _member() else _l0.line("lead", opts.get("lead"))
	plant_on_label.text = _l0.line("plantOn") + " "
	if plant_key.is_empty():
		plant_label.text = _field_word()
	handle_field.placeholder_text = _l0.line("handlePh")
	email_field.placeholder_text = _l0.line("emailPh")
	_pill_text(submit_button, _l0.line("submit", opts.get("submit")))
	(_panel_note as Label).text = _l0.line("note", opts.get("note"))
	dash_kicker.text = _l0.line("dashKicker", null, true)
	grow_label.text = _l0.line("grow")
	_pill_text(copy_button, _l0.line("copy"))
	_pill_text(see_all, _l0.line("seeAll", opts.get("seeAll")))
	_pill_text(recentre_button, _l0.line("recentre", opts.get("recentre")))
	detail_close.tooltip_text = _l0.line("close", opts.get("close"))
	_pill_text(close_button, _l0.line("close", opts.get("close")))
	if read_failure != ReadFailure.NONE:
		_read_state(read_failure)
	if _last_totals is Dictionary:
		_paint_goal(_last_totals)
	elif read_failure != ReadFailure.FAILED:
		goal_count.text = _count(0)
	if selected != null or show_root_people:
		_render_detail(selected if selected != null else ROOT)

func _show_words() -> void:
	if words_shown or not is_instance_valid(self):
		return
	words_shown = true
	_drop_skeleton()
	capture.modulate.a = 1.0
	dash.modulate.a = 1.0
	if _portrait != null:
		_portrait.show_words()

func _member() -> bool:
	return not _os("personaKey").is_empty()

func _compact() -> bool:
	return (narrow or _short) and not _member()

const PALETTE := {
	"background": Color(0x1C / 255.0, 0x1F / 255.0, 0x27 / 255.0), "root": Color(0xC9 / 255.0, 0xCC / 255.0, 0xD6 / 255.0),
	"branch": Color(0xFF / 255.0, 0x4F / 255.0, 0xA3 / 255.0), "content": Color(0xFF / 255.0, 0xD2 / 255.0, 0x3F / 255.0),
	"harvester": Color(0xA6 / 255.0, 0xF3 / 255.0, 0x4A / 255.0), "dream": Color(0xB3 / 255.0, 0x4F / 255.0, 0xFF / 255.0),
	"link": Color(1, 1, 1, 0.16), "nodeText": Color.WHITE, "nodeBase": Color(0x22 / 255.0, 0x24 / 255.0, 0x2C / 255.0),
	"nodeInk": Color(0x14 / 255.0, 0x16 / 255.0, 0x1B / 255.0), "plate": Color(0xC4 / 255.0, 0xCE / 255.0, 0xDC / 255.0),
	"plateGlow": Color(0xA6 / 255.0, 0xF3 / 255.0, 0x4A / 255.0), "panel": Color(0x1C / 255.0, 0x1E / 255.0, 0x25 / 255.0, 0xF0 / 255.0),
	"line": Color(1, 1, 1, 0.18), "field": Color(0x0A / 255.0, 0x0B / 255.0, 0x0F / 255.0, 0x8C / 255.0),
	"text": Color(0xF4 / 255.0, 0xF6 / 255.0, 0xFA / 255.0), "dim": Color(0xA9 / 255.0, 0xB1 / 255.0, 0xC2 / 255.0),
	"accent": Color(0xFF / 255.0, 0xD2 / 255.0, 0x3F / 255.0), "accent2": Color(0xA6 / 255.0, 0xF3 / 255.0, 0x4A / 255.0),
	"info": Color(0x5C / 255.0, 0xC8 / 255.0, 0xFF / 255.0), "error": Color(0xFF / 255.0, 0x7A / 255.0, 0x7A / 255.0),
	"saucer": true,
}
var _from_theme: Dictionary = {}

func _palette_defaults() -> Dictionary:
	return PALETTE

static func from_theme(t: TygaZenTheme, _l0 := false) -> Dictionary:
	var _l1 := {
		"panel": t.panel, "line": t.panel_stroke, "field": t.field, "text": t.ink, "dim": t.muted, "accent": t.heading,
		"info": t.heading, "accent2": TygaZenTheme.readable(t.accent, 4.5, [t.panel, t.field]), "error": t.field_error,
	}
	var _l2: Variant = t.try_opaque_page() if _l0 else null
	if _l2 != null:
		_l1["background"] = _l2
		_l1["link"] = link_on(_l2)
	return _l1

static func link_on(_l0: Color) -> Color:
	return Color(0, 0, 0, 0.22) if TygaZenTheme.luminance(_l0) > 0.4 else Color(1, 1, 1, 0.16)

static func served_field(_l0: TygaZenTitleTheme, _l1 := false) -> Dictionary:
	var _l2 := {}
	if _l0 == null:
		return _l2
	if _l0.colors.has("page"):
		_l2["background"] = _l0.colors["page"]
		if _l1:
			_l2["link"] = link_on(_l0.colors["page"])
	if _l0.colors.has("info") and not _l1:
		_l2["info"] = _l0.colors["info"]
	if not _l0.background_kind.is_empty():
		_l2["saucer"] = _l0.background_kind == "saucer"
	for _l3 in [["root", "root"], ["branch", "branch"], ["content", "content"], ["supporter", "harvester"],
			["dream", "dream"], ["link", "link"], ["node", "nodeBase"], ["nodeInk", "nodeInk"], ["nodeText", "nodeText"]]:
		if _l0.palette.has(_l3[0]):
			_l2[_l3[1]] = _l0.palette[_l3[0]]
	if _l0.saucer.has("plate"):
		_l2["plate"] = _l0.saucer["plate"]
	if _l0.saucer.has("glow"):
		_l2["plateGlow"] = _l0.saucer["glow"]
	return _l2

var _served_field_now: Variant = null

func _served_field() -> Dictionary:
	if _served_field_now == null:
		var _l0 := _title_look()
		if _game_theme():
			_served_field_now = served_field(_l0.served() if _l0 != null else null, true)
		else:
			_served_field_now = served_field(served_look())
	return _served_field_now

func _game_theme() -> bool:
	var _l0 := _facade()
	return _l0 != null and _l0.get("ThemeSet") == true and themed()

func C(k: String) -> Color:
	var _l0 := _served_field()
	if _l0.has(k) and _l0[k] is Color:
		return _l0[k]
	if themed():
		if _from_theme.is_empty():
			_from_theme = from_theme(theme_l(), _game_theme())
			if light_glass_on():
				_light_glass(_from_theme)
		if _from_theme.has(k):
			return _from_theme[k]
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

func _heading_font() -> Font:
	var _l0: Variant = opts.get("displayFont")
	if _l0 is Font:
		return _l0
	if not (themed() or served_look() != null):
		return null
	return theme_l().role_font(TygaZenTheme.TypeRole.HEADING, theme_l().display)

func _saucer_on() -> bool:
	var _l0 := _served_field()
	if _l0.has("saucer"):
		return _l0["saucer"]
	var _l1: Variant = opts.get("colors")
	return not (_l1 is Dictionary and _l1.get("saucer") == false)

func _ready() -> void:
	_build()
	_ready_keyboard()
	_boot()

func _build() -> void:
	name = ROOT_NAME
	clip_contents = true
	var _l0 := Color(C("background"), 1.0)
	attach_nav(func() -> void:
		if full_screen or keyboard.up():
			if not TygaZenSoftKeyboard.touch():
				keyboard.dismiss()
			system_back(), {"autofocus": full_screen, "surfaces": [_l0], "items": _nav_pills})
	reduced = opts.get("reducedMotion") == true
	milestones = opts.get("milestones") != false
	pill_font = pill_floor()
	var _l1 := _facade()
	client = TygaZenWishlistClient.new(_l1.Client if _l1 != null and _l1.get("Client") != null else null)
	var _l2 := ColorRect.new()
	_l2.color = C("background")
	_l2.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_l2)
	portrait = full_screen and _tall_screen()
	if portrait:
		narrow = true
		_portrait = TygaZenWishlistPortrait.new(self)
		_portrait.compose()
		_apply_narrow()
		_put_words()
		capture.modulate.a = 0.0
		dash.modulate.a = 0.0
		get_tree().create_timer(1.5).timeout.connect(_show_words)
		_put_skeleton(true)
		return
	field = Control.new()
	field.name = FIELD_NAME
	field.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	field.mouse_filter = Control.MOUSE_FILTER_STOP
	field.clip_contents = true
	_base_layer = _field_layer(field, _paint_base)
	_plate_layer = _field_layer(field, Callable())
	for _l3 in range(1, 7):
		var _l4 := Node2D.new()
		_l4.draw.connect(_paint_ring.bind(_l4, _l3))
		_plate_layer.add_child(_l4)
		_rings.append(_l4)
	_link_layer = _field_layer(field, _paint_links)
	_pill_layer = _field_layer(field, Callable())
	_fx_layer = _field_layer(field, _paint_fx)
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
	hint_label = wrapped(text(_os("hint"), 12, C("dim"), false, null, false, TygaZenTheme.TypeRole.CAPTION))
	hint_label.name = HINT_NAME
	hint_label.modulate.a = 0.8
	hint_label.visible = false
	add_child(hint_label)
	recentre_button = pill(words().line("recentre", opts.get("recentre")), C("panel"), C("text"), C("line"), 12, _recentre, _gap("recentre_h"), 20.0, 2.0)
	recentre_button.name = RECENTRE_NAME
	_pad_pill(recentre_button, _gap("recentre_pad"))
	if themed():
		themed_pill(recentre_button, false, _gap("recentre_h"), 0, 1.0, 14.0)
	else:
		candy(recentre_button, C("panel"), C("text"), _gap("recentre_h"), _gap("recentre_h") / 2.0)
	fit_label_share(recentre_button)
	recentre_button.visible = false
	add_child(recentre_button)
	if full_screen:
		close_button = pill(words().line("close", opts.get("close")), _opaque(C("panel")), C("text"), C("line"), 14, close, _gap("close_h"), 20.0, 1.0)
		_pad_pill(close_button, _gap("close_pad"))
		close_button.name = CLOSE_NAME
		close_button.add_theme_font_override("font", font_of(_body_font(), false))
		if themed():
			themed_pill(close_button, false, _gap("close_h"), 0, 1.0, -1.0)
		else:
			candy(close_button, _opaque(C("panel")), C("text"), _gap("close_h"), _gap("close_h") / 2.0)
		fit_label_share(close_button)
		add_child(close_button)
	narrow = narrow_view(_view_w(), _view_h())
	_apply_narrow()
	resized.connect(wake)
	for c: Control in [goal, panel, detail, crumbs, hint_label]:
		c.minimum_size_changed.connect(wake)
		c.visibility_changed.connect(wake)
	var _l5 := _body_font()
	if _l5 != null:
		if not _l5.changed.is_connected(_font_changed):
			_l5.changed.connect(_font_changed)
	_put_words()
	capture.modulate.a = 0.0
	dash.modulate.a = 0.0
	get_tree().create_timer(1.5).timeout.connect(_show_words)
	_put_skeleton(false)
	_busy = true
	_fresh = true
	set_process(true)

func _redraw() -> void:
	for _l0 in [handle_field, email_field]:
		if _l0 != null and is_instance_valid(_l0) and not _l0.is_inside_tree():
			_l0.free()
	if _portrait != null:
		_portrait.free_orphans()
	_unlink(ROOT)
	_restart()
	_build()

static func _field_layer(parent: Control, _l0: Callable) -> Control:
	var _l1 := Control.new()
	_l1.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _l0.is_valid():
		_l1.draw.connect(_l0)
	parent.add_child(_l1)
	return _l1

func wake() -> void:
	_wake_asked = true
	if not is_inside_tree() or not is_visible_in_tree() or (_busy and is_processing()):
		return
	_busy = true
	_fresh = true
	set_process(true)

func frame_loop_running() -> bool:
	return _busy

func ambient_running() -> bool:
	return not _busy and is_processing()

func _ambient_on() -> bool:
	return not reduced and field != null and not visible_nodes.is_empty() and is_inside_tree() and is_visible_in_tree() \
		and not _away

func _on_screen() -> bool:
	var _l0 := get_viewport()
	if _l0 == null:
		return false
	return (get_global_transform_with_canvas() * Rect2(Vector2.ZERO, size)).intersects(_l0.get_visible_rect())

func _notification(_l0: int) -> void:
	match _l0:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			if full_screen and field != null and is_visible_in_tree():
				system_back()
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED:
			_away = true
			_ambient_check()
		NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED:
			_away = false
			_ambient_check()
		NOTIFICATION_VISIBILITY_CHANGED:
			if field != null and is_visible_in_tree():
				wake()
			else:
				_ambient_check()

func _ambient_check() -> void:
	if _busy or field == null or not is_inside_tree():
		return
	if _ambient_on():
		if not is_processing():
			_amb_acc = 0.0
			_amb_elapsed = 0.0
			_amb_fresh = true
			set_process(true)
	elif is_processing():
		set_process(false)
		_amb_fresh = true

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

func _tall_screen() -> bool:
	var _l0 := get_viewport().get_visible_rect().size if is_inside_tree() else size
	return _l0.y > _l0.x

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

func _turn() -> bool:
	if email_field == null or handle_field == null:
		return false
	var _l0 := email_field.text
	var _l1 := handle_field.text
	var _l2 := plant_key
	var _l3 := plant_label.text if plant_label != null else ""
	var _l4 := not collapsed
	keyboard.dismiss()
	_redraw()
	email_field.text = _l0
	handle_field.text = _l1
	if not _l2.is_empty():
		plant_key = _l2
		plant_label.text = _l3
	_boot()
	if _l4:
		get_tree().create_timer(0.12).timeout.connect(func() -> void:
			if is_instance_valid(self) and _compact() and collapsed:
				_set_collapsed(false)
				wake())
	return true

static func _opaque(_l0: Color) -> Color:
	return Color(_l0, 1.0)

func action_pill_h() -> float:
	if tier != TygaZenTheme.TextTier.PHONE:
		return 56.0
	return 44.0 if _view_w() > _view_h() else 52.0

func _pad_pill(_l0: Button, _l1: float) -> void:
	for _l2 in ["normal", "hover", "pressed", "focus", "disabled"]:
		var _l3 := _l0.get_theme_stylebox(_l2) as StyleBoxFlat
		_l3.content_margin_left = _l1
		_l3.content_margin_right = _l1

func _box(n: String, _l0: float, _l1 := -1.0, _l2 := -1.0) -> PanelContainer:
	var _l3 := PanelContainer.new()
	_l3.name = n
	var _l4 := box(_opaque(C("panel")), C("line"), theme_l().panel_stroke_width if themed() else 2.0,
		theme_l().panel_radius if themed() else _l0)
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
	goal_gate = text("", 10, C("accent"), true, _display_font(), false, TygaZenTheme.TypeRole.CAPTION)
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
	see_all.text = words().line("seeAll", opts.get("seeAll"))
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
	see_all.add_theme_font_override("font", font_of(_body_font(), role_bold(TygaZenTheme.TypeRole.BUTTON, true), _l3))
	see_all.add_theme_font_size_override("font_size", _l3)
	see_all.pressed.connect(show_all)
	fit_label_share.call_deferred(see_all)
	if themed():
		themed_pill(see_all, false, _gap("see_all_h"), 0, 1.0, -1.0)
	else:
		candy(see_all, C("accent2"), C("nodeInk"), _gap("see_all_h"), 16.0)
	sup_row.add_child(see_all)
	var _l4 := gap(_gap("bar_chips"))
	_l4.set_meta("sup_gap", true)
	_goal_v.add_child(_l4)
	_goal_v.add_child(sup_row)
	sup_row.visibility_changed.connect(func() -> void: _l4.visible = sup_row.visible)
	_l4.visible = false
	_goal_v.add_child(fail_box(12, _gap("see_all_h")))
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
	panel_scroll = ScrollContainer.new()
	panel_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(panel_scroll)
	var _l0 := VBoxContainer.new()
	_l0.add_theme_constant_override("separation", 0)
	_l0.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_scroll.add_child(_l0)
	capture = VBoxContainer.new()
	capture.add_theme_constant_override("separation", 0)
	_l0.add_child(capture)
	capture.add_child(_kicker(""))
	kicker_label = _last_kicker
	heading_label = text("", 22, C("accent"), true, _heading_font())
	heading_shadow(heading_label)
	if palette_is_default(opts.get("colors"), _palette_defaults()):
		TygaZenTitleGlyphs.treat(heading_label, theme_l(), float(heading_label.label_settings.font_size))
	capture.add_child(heading_label)
	_panel_lead_gap = gap(_gap("heading_lead"))
	capture.add_child(_panel_lead_gap)
	var _l1 := _member()
	var _l2 := wrapped(text("", 14, C("dim")), false)
	_panel_lead = _l2
	capture.add_child(_l2)
	capture.add_child(gap(_gap("lead_plant")))
	var _l3 := HBoxContainer.new()
	_l3.add_theme_constant_override("separation", 0)
	plant_on_label = text("", 13, C("dim"), false, null, false, TygaZenTheme.TypeRole.CAPTION)
	_l3.add_child(plant_on_label)
	plant_label = wrapped(text("", 13, C("accent2"), true, null, false, TygaZenTheme.TypeRole.CAPTION), false)
	plant_label.name = PLANT_NAME
	plant_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l3.add_child(plant_label)
	capture.add_child(_l3)
	_plant_row = _l3
	var _l4 := gap(_gap("plant_fields"))
	capture.add_child(_l4)
	handle_field = _line_edit(HANDLE_NAME, "")
	handle_field.max_length = 24
	email_field = _line_edit(EMAIL_NAME, "")
	keyboard.field(handle_field, func() -> void:
		if _looks_like_email(email_field.text.strip_edges()):
			_submit())
	keyboard.field(email_field, _submit)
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
	submit_button = pill(words().line("submit", opts.get("submit")), C("accent2"), C("nodeInk"), C("accent2"), 14, _submit_pressed, action_pill_h(), 10.0, 0.0)
	submit_button.name = SUBMIT_NAME
	TygaZenNav.mark_primary(submit_button)
	if themed():
		themed_pill(submit_button, true, action_pill_h(), 0, 1.0, -1.0)
	else:
		candy(submit_button, C("accent2"), C("nodeInk"), action_pill_h(), action_pill_h() / 2.0)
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
	_panel_note = wrapped(text("", 11, C("dim"), false, null, false, TygaZenTheme.TypeRole.CAPTION), false)
	capture.add_child(_panel_note)

	dash = VBoxContainer.new()
	dash.name = DASH_NAME
	dash.visible = false
	dash.add_theme_constant_override("separation", 0)
	_l0.add_child(dash)
	dash.add_child(_kicker(""))
	dash_kicker = _last_kicker
	pos_label = text("", 20, C("accent"), true, _display_font())
	heading_shadow(pos_label)
	dash.add_child(pos_label)
	pos_sub = text("", 12, C("dim"))
	dash.add_child(pos_sub)
	dash.add_child(gap(10))
	grow_label = wrapped(text("", 13, C("dim")), false)
	dash.add_child(grow_label)
	dash.add_child(gap(8))
	var _l8 := HBoxContainer.new()
	share_field = _line_edit("tz-wishlist-share", "")
	share_field.editable = false
	share_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	keyboard.field(share_field)
	_l8.add_child(share_field)
	var _l9 := pill(words().line("copy"), C("info"), C("nodeInk"), C("info"), 14, func() -> void: DisplayServer.clipboard_set(share_field.text), _gap("copy_h"), 10.0, 0.0)
	copy_button = _l9
	if themed():
		themed_pill(_l9, false, _gap("copy_h"), 0, 1.0, 14.0)
		_l8.add_theme_constant_override("separation", 6)
	else:
		candy(_l9, C("info"), C("nodeInk"), _gap("copy_h"), _gap("copy_h") / 2.0)
	fit_label_share(_l9)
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
	detail_badge = text("", 10, C("accent2"), true, null, false, TygaZenTheme.TypeRole.CAPTION)
	detail_badge_box.add_child(detail_badge)
	_l0.add_child(detail_badge_box)
	detail_kind = text("", 11, C("info"), true, _display_font(), false, TygaZenTheme.TypeRole.CAPTION)
	_l0.add_child(gap(_gap("badge_kind")))
	_l0.add_child(detail_kind)
	_l0.add_child(gap(_gap("kind_name")))
	var _l1 := MarginContainer.new()
	_l1.add_theme_constant_override("margin_right", 40)
	detail_name = wrapped(text("", 18, C("accent"), true, _heading_font()), false)
	heading_shadow(detail_name)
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
	people_head = text("", 12, C("dim"), true, null, false, TygaZenTheme.TypeRole.CAPTION)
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
	detail_close.text = ""
	var _l3 := TygaZenVectorIcons.cross(18.0, C("dim"), "tz-wishlist-detail-close-mark")
	_l3.set_anchors_preset(Control.PRESET_CENTER)
	_l3.offset_left = -9.0
	_l3.offset_top = -9.0
	_l3.offset_right = 9.0
	_l3.offset_bottom = 9.0
	detail_close.add_child(_l3)
	detail_close.tooltip_text = words().line("close", opts.get("close"))
	detail_close.focus_mode = Control.FOCUS_NONE
	detail_close.flat = true
	var _l4 := StyleBoxEmpty.new()
	for _l5 in ["normal", "hover", "pressed", "focus"]:
		detail_close.add_theme_stylebox_override(_l5, _l4)
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		detail_close.add_theme_color_override(k, C("dim"))
	detail_close.add_theme_font_size_override("font_size", 24)
	detail_close.add_theme_font_override("font", font_of(_body_font(), false))
	detail_close.custom_minimum_size = Vector2(_gap("detail_close"), _gap("detail_close"))
	detail_close.visible = false
	detail_close.pressed.connect(close_detail)
	add_child(detail_close)

var _last_kicker: Label

func _kicker(_l0: String) -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	_last_kicker = text(_l0, 10, C("info"), true, _display_font(), false, TygaZenTheme.TypeRole.CAPTION)
	v.add_child(_last_kicker)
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
	_l2.add_theme_font_override("normal_font", font_of(_body_font(), role_bold(TygaZenTheme.TypeRole.BODY, false), _l3))
	_l2.add_theme_font_override("bold_font", font_of(_body_font(), true, _l3))
	_l2.add_theme_constant_override("line_separation", int(roundf(LINE_PITCH_EM * _l3) - font_of(_body_font(), false).get_height(_l3)))
	return _l2

func _line_edit(n: String, _l0: String) -> LineEdit:
	var t := LineEdit.new()
	t.name = n
	t.placeholder_text = _l0
	t.custom_minimum_size = Vector2(0, _gap("field_h"))
	for _l1 in ["normal", "focus", "read_only"]:
		var _l2 := box(C("field"), C("line") if _l1 != "focus" else C("accent2"), 2, 10)
		if themed():
			_l2 = box(C("field"), theme_l().field_stroke if _l1 != "focus" else C("accent2"), 1, 12.0 if theme_l().panel_radius > 0.0 else 0.0)
		_l2.content_margin_left = 10
		_l2.content_margin_right = 10
		t.add_theme_stylebox_override(_l1, _l2)
	var _l3 := theme_l().field_ink if themed() else C("text")
	t.add_theme_color_override("font_color", _l3)
	t.add_theme_color_override("font_uneditable_color", _l3)
	t.add_theme_color_override("font_placeholder_color", Color(_l3, 0.92))
	t.add_theme_font_override("font", font_of(_body_font(), false))
	t.add_theme_font_size_override("font_size", style.text_size(14, tier))
	return t

func _apply_narrow() -> void:
	_set_collapsed(_compact())
	_stack_goal(narrow)

func _stack_goal(_l0: bool) -> void:
	_goal_stacked = _l0
	var _l1: Node = _goal_v if _l0 else _goal_row
	if _next_col.get_parent() != _l1:
		_next_col.get_parent().remove_child(_next_col)
		if _l0:
			_goal_v.add_child(_next_col)
			_goal_v.move_child(_next_col, _next_gap.get_index() + 1)
		else:
			_goal_row.add_child(_next_col)
	_next_gap.visible = _l0 and _next_col.visible
	goal_next.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if _l0 else HORIZONTAL_ALIGNMENT_RIGHT
	_goal_gate_box.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if _l0 else Control.SIZE_SHRINK_END
	_fit_key = ""

func _set_collapsed(_l0: bool) -> void:
	collapsed = _l0
	if not _member():
		handle_field.visible = not _l0
		email_field.visible = not _l0
		for _l1 in _field_gaps:
			_l1.visible = not _l0
	if not portrait:
		_panel_lead.visible = not _l0
		_panel_lead_gap.visible = not _l0
		_message_gap.custom_minimum_size.y = _gap("compact_message") if _l0 else _gap("submit_message")
	_panel_note.visible = not _l0
	_panel_note_gap.visible = not _l0

const SIGNUP_EDGE := 16.0

static func goal_fill_ratio(t: Variant) -> float:
	if not (t is Dictionary):
		return 0.0
	var _l0 := float(t.get("confirmed", 0)) if t.get("confirmed") != null else 0.0
	var _l1: Variant = t.get("next")
	var at := float(_l1.get("at", 0)) if _l1 is Dictionary and _l1.get("at") != null else 0.0
	var _l2 := at if at > 0.0 else (float(t.get("goal", 0)) if t.get("goal") != null else 0.0)
	return minf(1.0, _l0 / _l2) if _l2 > 0.0 else 0.0

var goal_under_close := false

func goal_min_width() -> float:
	if goal == null or not is_instance_valid(goal):
		return 0.0
	var _l0 := goal.get_theme_stylebox("panel")
	var _l1 := (_l0.content_margin_left + _l0.content_margin_right) if _l0 != null else 0.0
	var _l2 := maxf(0.0, goal.size.x - _l1)
	var _l3 := 0.0
	for _l4 in goal.find_children("*", "Label", true, false):
		var t := _l4 as Label
		if not t.is_visible_in_tree() or t.text.strip_edges().is_empty() or (sup_row != null and sup_row.is_ancestor_of(t)):
			continue
		var _l5 := t.get_theme_font("font")
		var _l6 := t.get_theme_font_size("font_size")
		if _l5 == null:
			continue
		var measure := func(x: String) -> float: return _l5.get_string_size(x, HORIZONTAL_ALIGNMENT_LEFT, -1, _l6).x
		if t.autowrap_mode == TextServer.AUTOWRAP_OFF:
			_l3 = maxf(_l3, measure.call(t.text) + _l1)
			continue
		if t.size.x <= 0.0:
			continue
		var _l7 := 0.0 if t == goal_next else maxf(0.0, _l2 - t.size.x)
		for _l8 in t.text.replace("\n", " ").split(" ", false):
			_l3 = maxf(_l3, measure.call(_l8) + _l7 + _l1)
	if see_all != null and see_all.is_visible_in_tree() and see_all.size.x > 0.0:
		_l3 = maxf(_l3, see_all.get_combined_minimum_size().x + _l1)
	return ceilf(_l3)

func _place_panels() -> void:
	var _l0 := size.x
	var _l1 := size.y
	var _l2 := _gap("edge")
	var _l3 := narrow_view(_l0, _l1)
	if _l3 != narrow:
		narrow = _l3
		_apply_narrow()
		_layout()
	var _l4 := safe_units()
	var _l5 := _l4.position.x + _l2
	var _l6 := _l4.end.x - _l2
	var _l7 := _l5
	if close_button != null:
		close_button.position = _l4.position + Vector2(_gap("close_left"), _gap("close_top"))
		close_button.size = close_button.get_combined_minimum_size()
		_l7 = close_button.position.x + close_button.size.x + _l2
	var _l8 := not _l3 and _l4.size.y < SHORT_VIEW
	if _l8 != _short:
		_short = _l8
		_set_collapsed(_compact())
	var _l9 := _l4.position.x + SIGNUP_EDGE
	var _l10 := _l4.end.x - SIGNUP_EDGE
	var _l11 := (_l10 - _l9) if _l3 else minf(_gap("panel_w"), _l10 - _l9)
	panel.size = Vector2(_l11, 0)
	var _l12 := panel.get_theme_stylebox("panel")
	var _l13: float = (panel_scroll.get_child(0) as Control).get_combined_minimum_size().y + _l12.content_margin_top + _l12.content_margin_bottom
	var k := _keyboard_room()
	var _l14 := (minf(_l4.end.y, _l1 - k) - _l2) if k > 0.0 else _l4.end.y - SIGNUP_EDGE
	var _l15 := maxf(0.0, _l14 - (_l4.position.y + _l2))
	var _l16 := _l13 > _l15 + 0.5
	var _l17 := ScrollContainer.SCROLL_MODE_AUTO if _l16 else ScrollContainer.SCROLL_MODE_DISABLED
	if panel_scroll.vertical_scroll_mode != _l17:
		panel_scroll.vertical_scroll_mode = _l17
	if _l16:
		_l13 = _l15
		var _l18 := get_viewport().gui_get_focus_owner()
		if _l18 != null and panel_scroll.is_ancestor_of(_l18) and k > 0.0:
			if submit_button.is_visible_in_tree():
				panel_scroll.ensure_control_visible.call_deferred(submit_button)
			panel_scroll.ensure_control_visible.call_deferred(_l18)
	panel.size = Vector2(_l11, _l13)
	panel.position = Vector2(_l10 - _l11, _l14 - _l13)
	var _l19 := maxf(_l5, _l7)
	var _l20 := _l6
	var _l21 := minf(minf(520.0, _l0 * (0.70 if _l3 else 0.60)), _l20 - _l19)
	var _l22 := _l4.position.y + _l2
	if not _l3 and _goal_height(_l21) + _l22 + _l2 > panel.position.y:
		_l20 = panel.position.x - _l2
		_l21 = minf(_l21, _l20 - _l19)
	var _l23 := goal_min_width()
	goal_under_close = false
	if _l21 < _l23 and close_button != null and close_button.visible and close_button.size.y > 0.0:
		goal_under_close = true
		_l19 = _l5
		_l22 = close_button.position.y + close_button.size.y + 8.0
		_l21 = minf(_l0 * 0.70 if _l3 else minf(520.0, _l0 * 0.60), _l20 - _l19)
	_l21 = maxf(_l23, maxf(_l21, 0.0))
	_goal_height(_l21)
	var _l24 := clampf(_l0 * (0.58 if _l3 else 0.50) - _l21 / 2.0, _l19, maxf(_l19, _l20 - _l21))
	goal.position = Vector2(_l24, _l22)
	goal.size = Vector2(_l21, goal.get_combined_minimum_size().y)
	_fit_goal()
	goal.size = Vector2(_l21, goal.get_combined_minimum_size().y)
	_fit_chips()
	var _l25 := goal.position.y + goal.size.y
	var _l26 := _l25
	hint_label.visible = not _l3 and not _os("hint").is_empty()
	if hint_label.visible:
		var _l27 := minf(_l21 + 96.0, _l20 - _l19)
		hint_label.size = Vector2(_l27, 0)
		hint_label.size = Vector2(_l27, hint_label.get_combined_minimum_size().y)
		hint_label.position = Vector2(clampf(_l24 + _l21 / 2.0 - _l27 / 2.0, _l19, maxf(_l19, _l20 - _l27)), _l25 + _gap("hint_gap"))
		_l26 = maxf(_l26, hint_label.position.y + hint_label.size.y)
	_make_way_above(k)
	side_sheet = detail.visible and not _l3 and _l11 > 0.0 \
		and (panel.position.x - _l2) - (_l4.position.x + 2.0 * _l2 + _gap("detail_w")) < SIDE_SHEET_FIELD
	_place_crumbs()
	if crumbs.visible and crumbs.position.y >= _l25 - 0.5:
		_l26 = maxf(_l26, crumbs.position.y + crumbs.size.y)
	_place_detail(_l26)
	_place_recentre()
	_refit_if_moved()

static func narrow_view(_l0: float, _l1: float) -> bool:
	return _l0 <= NARROW_WIDTH and _l1 >= _l0 * 0.75

func _goal_height(_l0: float) -> float:
	var _l1 := narrow or _l0 < GOAL_STACK_W
	if _l1 != _goal_stacked:
		_stack_goal(_l1)
	goal.size = Vector2(_l0, 0)
	_fit_goal()
	return goal.get_combined_minimum_size().y

func safe_units() -> Rect2:
	var _l0 := get_global_transform().affine_inverse() * safe_area()
	var _l1 := _l0.intersection(Rect2(Vector2.ZERO, size))
	return _l1 if _l1.size.x > 1.0 and _l1.size.y > 1.0 else Rect2(Vector2.ZERO, size)

func _place_detail(_l0: float) -> void:
	detail_close.visible = detail.visible
	var _l1 := _gap("edge")
	var _l2 := safe_units()
	panel.visible = not side_sheet
	if not detail.visible:
		return
	var _l3 := (_l2.size.x - 2.0 * _l1) if narrow else (panel.size.x if side_sheet else _gap("detail_w"))
	var _l4 := detail.get_theme_stylebox("panel")
	var _l5 := _detail_v.get_combined_minimum_size().y + _l4.content_margin_top + _l4.content_margin_bottom
	var _l6 := _l2.position.y + _l1
	var _l7 := maxf(120.0, (panel.position.y + panel.size.y - _l6) if side_sheet else detail_room())
	var _l8 := minf(_l5, _l7)
	detail.size = Vector2(_l3, _l8)
	detail_body.custom_minimum_size = Vector2(0, 0)
	if narrow:
		detail.position = Vector2(_l2.position.x + _l1, _l2.end.y - _l1 - _l8)
	elif side_sheet:
		detail.position = Vector2(panel.position.x, _l6)
	else:
		detail.position = Vector2(_l2.position.x + _l1, _l0 + _l1)
	detail_close.size = detail_close.custom_minimum_size
	detail_close.position = detail.position + Vector2(_l3 - _gap("detail_close_inset") - detail_close.size.x, _gap("detail_close_inset"))

func detail_room() -> float:
	var _l0 := _gap("edge")
	var _l1 := safe_units().end.y
	var _l2 := goal.position.y + goal.size.y + _l0
	if hint_label.visible:
		_l2 = maxf(_l2, hint_label.position.y + hint_label.size.y + _l0)
	return ((_l1 - _l0) - maxf(_l2, _l1 * (1.0 - _gap("sheet_share")))) if narrow else ((_l1 - _l0) - _l2)

func _place_crumbs() -> void:
	var _l0 := selected != null and selected != ROOT and not side_sheet
	crumbs.visible = _l0
	if not _l0:
		return
	var _l1 := _gap("edge")
	var _l2 := safe_units()
	var _l3 := (close_button.position.y + close_button.size.y + _gap("crumbs_under")) if close_button != null else _l2.position.y + _l1
	var _l4 := goal.position.x - _l2.position.x - 2.0 * _l1
	var _l5 := crumbs.get_theme_stylebox("panel")
	var _l6 := _l5.content_margin_left + _l5.content_margin_right
	var _l7 := _l6
	for _l8 in crumbs_row.get_children():
		_l7 += (_l8 as Control).get_combined_minimum_size().x
	var _l9: float
	var _l10: float
	if not narrow and _l4 >= 160.0:
		_l9 = _l3
		_l10 = minf(_l7, _l4)
	else:
		_l9 = goal.position.y + goal.size.y + _gap("crumbs_under")
		_l10 = _l2.size.x - 2.0 * _l1
		if not narrow and panel.size.x > 0.0:
			_l10 = minf(_l10, panel.position.x - _l1 - (_l2.position.x + _l1))
	crumbs.size = Vector2(_l10, 0)
	crumbs.size = Vector2(_l10, crumbs.get_combined_minimum_size().y)
	crumbs.position = Vector2(_l2.position.x + _l1, _l9)

func _place_recentre() -> void:
	recentre_button.size = recentre_button.get_combined_minimum_size()
	var _l0 := safe_units()
	var x := _l0.end.x - _gap("recentre_right") - recentre_button.size.x
	if narrow:
		recentre_button.position = Vector2(x, panel.position.y - _gap("edge") - _gap("recentre_above") - recentre_button.size.y)
	else:
		var _l1 := size.y * 0.5
		if _l1 + recentre_button.size.y > panel.position.y - _gap("edge"):
			x = minf(x, panel.position.x - _gap("edge") - recentre_button.size.x)
			_l1 = _l0.end.y - _gap("edge") - recentre_button.size.y
		recentre_button.position = Vector2(x, _l1)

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

func _read_tree(_l0: String, _l1 := "") -> Dictionary:
	if client.client == null:
		return TygaZenGameCenterClient.fail("wishlist-not-configured")
	return await client.tree(_l0, _os("personaKey") if _member() else "", _l1)

func _boot() -> void:
	var _l0 := client
	var _l1: Dictionary = await _read_tree("")
	if not is_instance_valid(self) or is_queued_for_deletion() or client != _l0:
		return
	var _l2: bool = _l1["ok"] and _l1["data"] is Dictionary and _l1["data"].get("ok") == true
	var _l3: Variant = _l1["data"] if _l2 else _last_trees.get(tree_key())
	if _l2:
		_last_trees[tree_key()] = _l1["data"]
	if not (_l3 is Dictionary):
		_read_state(ReadFailure.FAILED)
		_show_words()
		if portrait:
			_portrait.show_resting()
		else:
			_say(words().line("resting"), C("dim"))
		_drop_skeleton()
		return
	if _take_look(_l3) or (_game_theme() and _title_look() != null and _title_look().key() != look_key):
		_redraw()
	_take_words(_l3)
	_read_state(ReadFailure.NONE if _l2 else ReadFailure.STALE)
	_show_words()
	ROOT = _make_part(_l3["node"] if _l3.get("node") is Dictionary else {"key": "root", "label": _os("titleName")}, "root", 0, null)
	ROOT.expanded = true
	ROOT.loaded = true
	ROOT.children = _parts_of(_l3, 1, ROOT)
	ROOT.people = people_of(_l3)
	page_of(ROOT, TygaZenWishlistClient.next_cursor(_l3))
	_layout()
	_render_crumbs()
	_paint_goal(_l3.get("totals"))
	_paint_supporters(_l3.get("totals"))
	if _os("confirm") == "1" and not _os("id").is_empty():
		_dashboard(_os("id"))
	elif _os("confirm") in ["invalid", "expired"]:
		_say(words().line("linkBad"), C("error"))
	_drop_skeleton()

const SKELETON_NAME := "tz-skeleton"
const SKELETON_RINGS_NAME := "tz-skeleton-rings"
const SKELETON_ROWS_NAME := "tz-skeleton-rows"
const SKELETON_GOAL_NAME := "tz-skeleton-goal"
const SKELETON_PANEL_NAME := "tz-skeleton-panel"
const SKELETON_RING_D := 440.0
var _skeleton: Control

func skeleton() -> Control:
	return _skeleton if _skeleton != null and is_instance_valid(_skeleton) and _skeleton.is_inside_tree() else null

func _skeleton_card(_l0: String, _l1: float, _l2: float, _l3: float, _l4: Array) -> PanelContainer:
	var _l5 := C("line")
	var _l6 := PanelContainer.new()
	_l6.name = _l0
	_l6.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var _l7 := box(Color(C("panel"), 1.0), _l5, theme_l().panel_stroke_width if themed() else 2.0,
		theme_l().panel_radius if themed() else _l1)
	_l7.set_content_margin_all(_l2)
	_l6.add_theme_stylebox_override("panel", _l7)
	var _l8 := VBoxContainer.new()
	_l8.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l8.add_theme_constant_override("separation", int(_l3))
	_l6.add_child(_l8)
	var _l9 := faint(_l5, 0.7)
	var _l10 := Color(C("accent"), 0.7)
	for b: Array in _l4:
		var _l11 := HBoxContainer.new()
		_l11.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l11.add_theme_constant_override("separation", 0)
		var _l12 := skeleton_bar(_l10 if b[3] else _l9, 0, b[1], b[2])
		_l12.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_l12.size_flags_stretch_ratio = b[0]
		_l11.add_child(_l12)
		if b[0] < 100.0:
			var _l13 := Control.new()
			_l13.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_l13.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_l13.size_flags_stretch_ratio = 100.0 - b[0]
			_l11.add_child(_l13)
		_l8.add_child(_l11)
	return _l6

func _put_skeleton(_l0: bool) -> void:
	if _skeleton != null and is_instance_valid(_skeleton):
		_skeleton.queue_free()
	var _l1 := Control.new()
	_l1.name = SKELETON_NAME
	_l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l1.clip_contents = true
	_l1.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_skeleton = _l1
	var _l2 := C("line")
	var _l3 := _skeleton_card(SKELETON_GOAL_NAME, 14, 13, 9, [[55.0, 13.0, 6.0, false], [70.0, 13.0, 6.0, false]])
	var p := _skeleton_card(SKELETON_PANEL_NAME, 18, 18, 11, [[40.0, 13.0, 6.0, false], [85.0, 22.0, 6.0, false],
		[70.0, 13.0, 6.0, false], [100.0, 42.0, 12.0, false], [100.0, 42.0, 12.0, false], [100.0, 44.0, 22.0, true]])
	if _l0:
		var _l4 := VBoxContainer.new()
		_l4.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l4.add_theme_constant_override("separation", 0)
		_l1.add_child(_l4)
		_l4.add_child(gap(12))
		_l4.add_child(_l3)
		_l4.add_child(gap(16))
		var _l5 := VBoxContainer.new()
		_l5.name = SKELETON_ROWS_NAME
		_l5.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l5.add_theme_constant_override("separation", 10)
		for _l6 in 5:
			_l5.add_child(skeleton_bar(faint(_l2, 0.7), 0, 42, 12))
		_l4.add_child(_l5)
		var _l7 := Control.new()
		_l7.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l7.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_l4.add_child(_l7)
		_l4.add_child(p)
		var _l8: Control = _portrait.bar if _portrait != null else null
		var _l9 := func() -> void:
			if not is_instance_valid(_l1) or not is_instance_valid(_l4) or _l1.is_queued_for_deletion():
				return
			var _l10 := minf(_l1.size.x, TygaZenWishlistPortrait.COLUMN + 32.0) - 32.0
			var _l11 := 12.0
			if _l8 != null and is_instance_valid(_l8) and _l8.is_inside_tree():
				_l11 = maxf(_l11, _l8.get_global_rect().end.y - _l1.get_global_rect().position.y)
			_l4.position = Vector2((_l1.size.x - _l10) / 2.0, _l11)
			_l4.size = Vector2(_l10, maxf(0.0, _l1.size.y - _l11 - 12.0))
		_l1.resized.connect(_l9)
		if _l8 != null:
			_l8.resized.connect(_l9)
			_l8.item_rect_changed.connect(_l9)
	else:
		var _l12 := SKELETON_RING_D
		var _l13 := Control.new()
		_l13.name = SKELETON_RINGS_NAME
		_l13.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l13.set_anchors_preset(Control.PRESET_CENTER)
		_l13.position = Vector2(-_l12 / 2.0, -_l12 / 2.0)
		_l13.size = Vector2(_l12, _l12)
		for ring: Array in [[_l12, 0.5, false], [_l12 * 0.64, 0.4, false], [_l12 * 0.28, 0.3, false], [_l12 * 0.08, 0.35, true]]:
			var _l14: float = ring[0]
			var _l15 := Color(_l2.r, _l2.g, _l2.b, _l2.a * ring[1])
			var _l16 := Panel.new()
			_l16.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_l16.position = Vector2.ONE * (_l12 - _l14) / 2.0
			_l16.size = Vector2(_l14, _l14)
			var _l17 := box(_l15, Color(0, 0, 0, 0), 0, _l14 / 2.0) if ring[2] else box(Color(0, 0, 0, 0), _l15, 2, _l14 / 2.0)
			_l17.corner_detail = 48
			_l16.add_theme_stylebox_override("panel", _l17)
			_l13.add_child(_l16)
		_l1.add_child(_l13)
		_l1.add_child(_l3)
		_l1.add_child(p)
		var _l18 := func() -> void:
			var _l19 := minf(_l1.size.x * 0.6, 520.0)
			_l3.size = Vector2(_l19, 0)
			_l3.position = Vector2((_l1.size.x - _l19) / 2.0, 12)
			var _l20 := minf(360.0, _l1.size.x * 0.92)
			p.size = Vector2(_l20, 0)
			p.position = Vector2(_l1.size.x - SIGNUP_EDGE - _l20, _l1.size.y - SIGNUP_EDGE - p.get_combined_minimum_size().y)
		_l1.resized.connect(_l18)
		_l3.minimum_size_changed.connect(_l18)
		p.minimum_size_changed.connect(_l18)
	add_child(_l1)
	for c: Control in [goal, panel]:
		if c != null:
			c.modulate.a = 0.0
	shimmer(reduced)

func _drop_skeleton() -> void:
	if _skeleton == null:
		return
	if is_instance_valid(_skeleton):
		_skeleton.get_parent().remove_child(_skeleton)
		_skeleton.queue_free()
	_skeleton = null
	for c: Control in [goal, panel]:
		if c != null and is_instance_valid(c):
			c.modulate.a = 1.0

func _load_children(n: TreeNode) -> void:
	if n.loaded or n.loading:
		return
	n.loading = true
	var _l0: Array = []
	var people: Array = []
	var _l1 := ""
	var _l2: Dictionary = await _read_tree(n.key)
	if _l2["ok"] and _l2["data"] is Dictionary:
		_l0 = _parts_of(_l2["data"], n.depth + 1, n)
		people = people_of(_l2["data"])
		_l1 = TygaZenWishlistClient.next_cursor(_l2["data"])
	n.loading = false
	n.loaded = true
	n.children = _l0
	n.people = people
	page_of(n, _l1)

func show_all() -> void:
	if ROOT == null:
		return
	_close_below(ROOT)
	show_root_people = true
	_select(ROOT)
	_layout()
	if portrait:
		_portrait.reveal_soon(ROOT)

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
	if portrait:
		_portrait.render()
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
	var _l0 := client
	await _load_children(n)
	if not is_instance_valid(self) or client != _l0:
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
	if portrait:
		_portrait.render()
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
	if _frozen_free is Rect2:
		return _frozen_free
	var _l0 := _gap("edge")
	var _l1 := (goal.position.y + goal.size.y if goal.size.y > 0.0 else 0.0) + _l0
	if hint_label.visible:
		_l1 = maxf(_l1, hint_label.position.y + hint_label.size.y + _l0)
	var _l2 := safe_units()
	var _l3 := (panel.position.y - _l0) if narrow and panel.size.y > 0.0 else (_l2.end.y - _l0)
	var _l4 := detail.visible and detail.size.y > 0.0
	if narrow and _l4:
		_l3 = minf(_l3, detail.position.y - _l0)
	if crumbs.visible and crumbs.size.y > 0.0:
		_l1 = maxf(_l1, crumbs.position.y + crumbs.size.y + _l0)
	var _l5 := (panel.position.x - _l0) if not narrow and panel.size.x > 0.0 else (_l2.end.x - _l0)
	var _l6 := (detail.position.x + detail.size.x + _l0) if not narrow and _l4 and not side_sheet else _l2.position.x + _l0
	return Rect2(_l6, _l1, maxf(_l5, _l6 + 160.0) - _l6, maxf(_l3, _l1 + 120.0) - _l1)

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
	var x := n.tx if _l0 else n.vx
	var _l2 := n.ty if _l0 else n.vy
	return Rect2(x - _l1[0] / 2.0, _l2 - _l1[1] / 2.0, _l1[0], _l1[1])

func _box_at(n: TreeNode, x: float, _l0: float) -> Rect2:
	var _l1 := metrics(n)
	var _l2 := _gap("pill_gap")
	return Rect2(x - _l1[0] / 2.0 - _l2 / 2.0, _l0 - _l1[1] / 2.0 - _l2 / 2.0, _l1[0] + _l2, _l1[1] + _l2)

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

func _to_screen(x: float, _l0: float) -> Vector2:
	return Vector2((x - cam_x) * cam_z + _W() / 2.0, (_l0 - cam_y) * cam_z + _H() / 2.0)

func _to_world(_l0: Vector2) -> Vector2:
	return Vector2((_l0.x - _W() / 2.0) / cam_z + cam_x, (_l0.y - _H() / 2.0) / cam_z + cam_y)

func _process(_l0: float) -> void:
	if field == null:
		set_process(false)
		return
	if not _busy:
		_ambient(_l0)
		return
	var _l1 := Time.get_ticks_usec()
	ticks += 1
	_wake_asked = false
	var _l2 := 1000.0 / 60.0 if _fresh else clampf(_l0 * 1000.0, 0.0, 100.0)
	_fresh = false
	_clock += _l2 / 1000.0
	_step_tweens(_l2)
	var _l3 := _physics(_l2)
	_drift()
	for _l4 in range(_particles.size() - 1, -1, -1):
		var p: Dictionary = _particles[_l4]
		p["age"] += _l2 / 1000.0
		if p["age"] > p["life"]:
			_particles.remove_at(_l4)
			continue
		p["p"] += p["v"] * _l2 / 1000.0
		p["v"].y += 210.0 * _l2 / 1000.0
	_place_panels()
	_update_hidden()
	_redraw_all()
	if _tweens.is_empty() and _particles.is_empty() and _l3 and not _wake_asked:
		_busy = false
		_rest_time = 0.0
		_amb_acc = 0.0
		_amb_elapsed = 0.0
		_amb_fresh = false
		if not _ambient_on():
			set_process(false)
			_amb_fresh = true
	frame_usec += Time.get_ticks_usec() - _l1

func _ambient(_l0: float) -> void:
	if not _ambient_on():
		set_process(false)
		_amb_fresh = true
		return
	_amb_acc += _l0
	_amb_elapsed += _l0
	if _amb_acc < AMBIENT_S - AMBIENT_EARLY:
		return
	var _l1 := Time.get_ticks_usec()
	var _l2 := 1.0 / 60.0 if _amb_fresh else minf(_amb_elapsed, AMBIENT_GAP)
	_amb_elapsed = 0.0
	_amb_acc -= AMBIENT_S
	if _amb_acc > AMBIENT_GAP:
		_amb_acc = 0.0
	if not _on_screen():
		_amb_fresh = true
		return
	_amb_fresh = false
	ticks += 1
	ambient_ticks += 1
	_clock += _l2
	_drift()
	_update_hidden(true)
	_turn_plates()
	for n: TreeNode in _items:
		var _l3: PillItem = _items[n]
		_l3.visible = not hidden_nodes.has(n)
		if _l3.visible and not is_nan(n.vx):
			_l3.position = _to_screen(n.vx + n.dx, n.vy + n.dy) - _l3.at
	_link_layer.queue_redraw()
	frame_usec += Time.get_ticks_usec() - _l1

func _drift() -> void:
	for _l0 in visible_nodes.size():
		var n: TreeNode = visible_nodes[_l0]
		if n == ROOT or n.dragged or reduced:
			n.dx = 0.0
			n.dy = 0.0
			continue
		n.dx = sin(_clock * 0.6 + _l0 * 1.7) * 2.5
		n.dy = cos(_clock * 0.5 + _l0 * 2.3) * 2.5

func _redraw_all() -> void:
	_base_layer.queue_redraw()
	for r: Node2D in _rings:
		r.queue_redraw()
	_turn_plates()
	_link_layer.queue_redraw()
	_fx_layer.queue_redraw()
	var _l0: Array = []
	for n in visible_nodes:
		if n != hover and n != selected:
			_l0.append(n)
	if selected != null and visible_nodes.has(selected):
		_l0.append(selected)
	if hover != null and hover != selected and visible_nodes.has(hover):
		_l0.append(hover)
	var _l1 := {}
	for _l2 in _l0.size():
		var n: TreeNode = _l0[_l2]
		_l1[n] = true
		var _l3: PillItem = _items.get(n)
		if _l3 == null:
			_l3 = PillItem.new()
			_l3.n = n
			_l3.draw.connect(_paint_pill.bind(_l3))
			_pill_layer.add_child(_l3)
			_items[n] = _l3
		if _l3.get_index() != _l2:
			_pill_layer.move_child(_l3, _l2)
		_l3.position = Vector2.ZERO
		_l3.visible = not hidden_nodes.has(n)
		_l3.queue_redraw()
	for n: TreeNode in _items.keys():
		if not _l1.has(n):
			_items[n].queue_free()
			_items.erase(n)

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
		var _l2 := role_bold(TygaZenTheme.TypeRole.BUTTON, _l0)
		_fonts[k] = font_of(_body_font(), _l2, _l1 if _l2 else 0)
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

func _update_hidden(_l0 := false) -> void:
	hidden_nodes.clear()
	if ROOT == null or visible_nodes.is_empty():
		return
	if not _l0:
		_hid_fset = fit_set(visible_nodes)
		_hid_focus = not _hid_fset.is_empty() and _hid_fset[0] == selected and selected != ROOT
		_hid_free = free_rect()
		for n in visible_nodes:
			if not is_nan(n.vx):
				var _l1 := metrics(n)
				n.rw = _l1[0] * n.scale * cam_z
				n.rh = _l1[1] * n.scale * cam_z
	var _l2 := _hid_fset
	var _l3 := _hid_focus
	var _l4 := _hid_free
	for n in visible_nodes:
		if is_nan(n.vx):
			continue
		var _l5 := _kept_rect(n)
		var _l6 := _l5.position.x >= 1.0 and _l5.position.y >= 1.0 and _l5.end.x <= _W() - 1.0 and _l5.end.y <= _H() - 1.0
		var _l7 := _l5.position.x >= _l4.position.x - 1.0 and _l5.position.y >= _l4.position.y - 1.0 and _l5.end.x <= _l4.end.x + 1.0 and _l5.end.y <= _l4.end.y + 1.0
		if not _l6 or (not _l7 and not (_l3 and _l2.has(n))):
			hidden_nodes[n] = true
	if _l3:
		for n in visible_nodes:
			if _l2.has(n) or hidden_nodes.has(n) or is_nan(n.vx):
				continue
			var _l5 := _kept_rect(n)
			for _l8 in _l2:
				if not is_nan(_l8.vx) and _kept_rect(_l8).intersects(_l5):
					hidden_nodes[n] = true
					break

func _kept_rect(n: TreeNode) -> Rect2:
	var _l0 := _to_screen(n.vx + n.dx, n.vy + n.dy)
	return Rect2(_l0.x - n.rw / 2.0, _l0.y - n.rh / 2.0, n.rw, n.rh)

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

func _saucer_shown() -> bool:
	return _saucer_on() and ROOT != null and not is_nan(ROOT.vx)

func _paint_base() -> void:
	var _l0 := Time.get_ticks_usec()
	full_redraws += 1
	if _saucer_shown():
		_saucer_base()
	frame_usec += Time.get_ticks_usec() - _l0

func _paint_links() -> void:
	var _l0 := Time.get_ticks_usec()
	redraws += 1
	var _l1 := C("link")
	for _l2 in visible_nodes:
		if _l2.parent == null or is_nan(_l2.vx) or is_nan(_l2.parent.vx) or hidden_nodes.has(_l2):
			continue
		var _l3 := _to_screen(_l2.parent.vx + _l2.parent.dx, _l2.parent.vy + _l2.parent.dy)
		var _l4 := _to_screen(_l2.vx + _l2.dx, _l2.vy + _l2.dy)
		_link_layer.draw_line(_l3, _l4, Color(_l1, _l1.a * minf(1.0, _l2.scale)), 1.0, true)
	frame_usec += Time.get_ticks_usec() - _l0

func _paint_pill(_l0: PillItem) -> void:
	var _l1 := Time.get_ticks_usec()
	pill_draws += 1
	var n := _l0.n
	if not is_nan(n.vx):
		_l0.at = _to_screen(n.vx + n.dx, n.vy + n.dy) - _l0.position
	_ci = _l0
	_pill(n, _l0.position)
	frame_usec += Time.get_ticks_usec() - _l1

func _paint_fx() -> void:
	for _l0 in _particles:
		var _l1: float = 1.0 - _l0["age"] / _l0["life"]
		_fx_layer.draw_circle(_l0["p"], _l0["size"] * _l1 + 0.5, Color(_l0["c"], _l1))

func _rounded(_l0: Vector2, _l1: float, _l2: float, _l3: Color, _l4 := Color(0, 0, 0, 0), _l5 := 0.0) -> void:
	var _l6 := StyleBoxFlat.new()
	_l6.bg_color = _l3
	_l6.set_corner_radius_all(roundi(_l2 / 2.0))
	_l6.corner_detail = 12
	_l6.anti_aliasing = true
	if _l5 > 0.0:
		_l6.border_color = _l4
		_l6.set_border_width_all(maxi(1, roundi(_l5)))
	_l6.draw(_ci.get_canvas_item(), Rect2(_l0.x - _l1 / 2.0, _l0.y - _l2 / 2.0, _l1, _l2))

func _pill(n: TreeNode, _l0 := Vector2.ZERO) -> void:
	if is_nan(n.vx):
		return
	var _l1 := n.scale * cam_z
	var _l2 := _to_screen(n.vx + n.dx, n.vy + n.dy) - _l0
	var _l3 := metrics(n)
	var _l4: float = _l3[0]
	var _l5: float = _l3[1]
	var _l6: int = _l3[2]
	var _l7 := pill_font / 14.0
	var _l8 := _l4 * _l1
	var _l9 := _l5 * _l1
	var _l10 := _color_for(n)
	var _l11 := n == hover
	var _l12 := n == selected
	var _l13 := minf(1.0, n.scale * 1.4)
	_rounded(_l2, _l8 + 10.0 * _l1, _l9 + 10.0 * _l1, Color(_l10, (0.30 if _l11 or _l12 else 0.14) * _l13))
	var _l14 := _l10 if _l12 or n.kind == "root" else C("nodeBase").lerp(_l10, 0.4 if n.expanded else (0.32 if _l11 else 0.18))
	_l14.a = _l13
	var _l15 := _l10 if _l11 else C("nodeBase").lerp(_l10, 0.6)
	_l15.a = _l13
	_rounded(_l2, _l8, _l9, _l14, _l15, 1.2)
	var _l16 := _l2.x - (_l4 / 2.0 - 15.0 * _l7) * _l1
	var _l17 := C("nodeInk") if _l12 or n.kind == "root" else _l10
	_l17.a = _l13
	var _l18 := 4.0 * _l7 * _l1
	if n.children.is_empty():
		_ci.draw_circle(Vector2(_l16, _l2.y), _l18, _l17)
	else:
		_ci.draw_arc(Vector2(_l16, _l2.y), _l18, 0.0, TAU, 16, _l17, 2.0 * _l1, true)
	n.sw = _l8
	n.sh = _l9
	var _l19 := maxi(1, roundi(_l6 * _l1))
	if _l19 < 3:
		return
	var _l20 := _font(true, _l6)
	var _l21 := (measure(n0(n.harvesters), _l6) + 10.0 * _l7) if n.harvesters > 0 else 0.0
	var _l22 := _label_lead(n)
	var _l23 := maxf(1.0, (_l4 - 15.0 * _l7 - _l22 - 3.0 * _l7 - _l21) * _l1)
	var _l24 := C("nodeInk") if _l12 or n.kind == "root" else C("nodeText")
	_l24.a = _l13
	var _l25 := _l2.y - _l20.get_height(_l19) / 2.0 + _l20.get_ascent(_l19)
	_ci.draw_string(_l20, Vector2(_l16 + _l22 * _l1, _l25), n.name, HORIZONTAL_ALIGNMENT_LEFT, _l23, _l19, _l24)
	if n.harvesters > 0:
		var _l26 := n0(n.harvesters)
		var _l27 := (_l21 - 10.0 * _l7) * _l1
		_ci.draw_string(_l20, Vector2(_l2.x + (_l4 / 2.0 - 10.0 * _l7) * _l1 - _l27, _l25), _l26, HORIZONTAL_ALIGNMENT_RIGHT, _l27, _l19,
			Color(C("harvester"), _l13))
	if n.upcoming:
		var _l28 := maxi(1, roundi(pill_font * _l1))
		_ci.draw_string(_l20, Vector2(_l2.x + (_l4 / 2.0 - 34.0 * _l7) * _l1, _l2.y - _l5 * _l1 / 2.0 - pill_font * 1.3 * _l1 + _l20.get_ascent(_l28)),
			words().line("soon", null, true), HORIZONTAL_ALIGNMENT_LEFT, -1, _l28, Color(C("dream"), _l13))

const HULL_STEPS := 48

static func hull_alpha(t: float) -> float:
	if t <= 0.45:
		return 0.06
	if t <= 0.8:
		return lerpf(0.06, 0.05, (t - 0.45) / 0.35)
	return lerpf(0.05, 0.0, (t - 0.8) / 0.2)

static func hull_discs() -> Array:
	var _l0: Array = []
	var _l1 := 0.0
	for k in HULL_STEPS:
		var t := 1.0 - float(k) / HULL_STEPS
		var _l2 := hull_alpha(1.0 - (k + 0.5) / HULL_STEPS)
		var _l3 := (_l2 - _l1) / maxf(1e-4, 1.0 - _l1)
		if _l3 <= 0.0:
			continue
		_l0.append([t, _l3])
		_l1 = _l2
	return _l0

func _saucer_base() -> void:
	var _l0 := _to_screen(ROOT.vx, ROOT.vy)
	var _l1 := LEVEL_GAP * 6.0 * 0.82 * cam_z
	var _l2 := C("root")
	for _l3 in hull_discs():
		_base_layer.draw_circle(_l0, _l1 * _l3[0], Color(_l2, _l3[1]))
	var _l4 := Color(0.63, 0.66, 0.71, 0.05)
	for _l5 in 12:
		var _l6 := _l5 / 12.0 * TAU
		_base_layer.draw_line(_l0, _l0 + Vector2(cos(_l6), sin(_l6)) * _l1, _l4, 1.0, true)

static func _spin(_l0: float, _l1: int) -> float:
	return _l0 * (0.12 + _l1 * 0.015) * (1.0 if _l1 % 2 == 0 else -1.0)

static func _pulse(_l0: float, _l1: int) -> float:
	return 0.10 + 0.04 * sin(_l0 / 1.4 - _l1 * 0.7)

func _paint_ring(_l0: Node2D, _l1: int) -> void:
	var _l2 := Time.get_ticks_usec()
	if _saucer_shown():
		var _l3 := reduced
		var _l4 := _to_screen(ROOT.vx, ROOT.vy) if _l3 else Vector2.ZERO
		var _l5 := _pulse(_clock, _l1) if _l3 else 1.0
		var _l6 := C("plate")
		var _l7 := C("plateGlow")
		var _l8 := LEVEL_GAP * _l1 * 0.82 * cam_z
		var _l9 := maxi(8, roundi(_l8 / 26.0))
		var _l10 := TAU / _l9
		for k in _l9:
			var _l11 := k * _l10
			_l0.draw_arc(_l4, _l8, _l11, _l11 + _l10 / 2.0, 6, Color(_l6, _l5 * 0.9), 1.5, true)
		_l0.draw_arc(_l4, _l8, 0.0, TAU, maxi(32, _l9 * 2), Color(_l7, _l5 * 0.35), 1.0, true)
		var _l12 := Color(0.82, 0.84, 0.88, _l5 * 0.8)
		for k in _l9:
			var _l13 := k * _l10
			_l0.draw_circle(_l4 + Vector2(cos(_l13), sin(_l13)) * _l8, 1.1, _l12)
	frame_usec += Time.get_ticks_usec() - _l2

func _turn_plates() -> void:
	_plate_layer.visible = _saucer_shown()
	if reduced or not _plate_layer.visible:
		return
	var _l0 := _to_screen(ROOT.vx, ROOT.vy)
	for _l1 in _rings.size():
		var _l2: Node2D = _rings[_l1]
		_l2.position = _l0
		_l2.rotation = _spin(_clock, _l1 + 1)
		_l2.self_modulate = Color(1, 1, 1, _pulse(_clock, _l1 + 1))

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
	var _l1: TreeNode = null
	var _l2 := INF
	for _l3 in range(visible_nodes.size() - 1, -1, -1):
		var n: TreeNode = visible_nodes[_l3]
		if is_nan(n.vx) or hidden_nodes.has(n):
			continue
		var _l4 := _to_screen(n.vx + n.dx, n.vy + n.dy)
		if absf(_l0.x - _l4.x) <= n.sw / 2.0 and absf(_l0.y - _l4.y) <= n.sh / 2.0:
			return n
		if hit_rect(n).has_point(_l0) and _l0.distance_squared_to(_l4) < _l2:
			_l1 = n
			_l2 = _l0.distance_squared_to(_l4)
	return _l1

func hit_rect(n: TreeNode) -> Rect2:
	var _l0 := _to_screen(n.vx + n.dx, n.vy + n.dy)
	var _l1 := Vector2(maxf(n.sw, _gap("pill_hit")), maxf(n.sh, _gap("pill_hit")))
	return Rect2(_l0 - _l1 / 2.0, _l1)

func min_zoom() -> float:
	return minf(1.0, text_floor() / maxf(1.0, pill_font))

func _zoom_at(at: Vector2, _l0: float) -> void:
	var _l1 := _to_world(at)
	cam_z = clampf(_l0, min_zoom(), 2.2)
	var _l2 := _to_world(at)
	cam_x += _l1.x - _l2.x
	cam_y += _l1.y - _l2.y
	recentre_button.visible = true
	wake()

func _input_on_field(_l0: InputEvent) -> void:
	if (_l0 is InputEventMouseButton and _l0.button_index == MOUSE_BUTTON_LEFT) or _l0 is InputEventScreenTouch:
		if _l0.is_pressed() and _kb_took_press:
			_kb_took_press = false
			_kb_swallow = true
			field.accept_event()
			return
		if not _l0.is_pressed() and _kb_swallow:
			_kb_swallow = false
			field.accept_event()
			return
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
	if portrait:
		_portrait.render()

func _set_plant(key: String, _l0: String) -> void:
	plant_key = key if not key.is_empty() and ROOT != null and key != ROOT.key else ""
	plant_label.text = _l0 if not _l0.is_empty() else _field_word()

func _kind_label(k: String) -> String:
	return words().line("kinds." + k, null, true) if TygaZenTitleCopy.KINDS.has(k) else k.to_upper()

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
	detail_kind.text = words().line("kinds.root", null, true) if n == ROOT else _kind_label(n.kind)
	detail_name.text = n.name
	detail_blurb.text = n.blurb
	detail_blurb.visible = not n.blurb.is_empty()
	_blurb_gap.visible = detail_blurb.visible
	_meta_gap.custom_minimum_size.y = _gap("blurb_meta") if detail_blurb.visible else _gap("name_meta")
	detail_body.scroll_vertical = 0
	if n.upcoming or n.kind == "dream":
		_badge(words().line("unshipped", null, true), C("dream"))
	elif n == ROOT or n.kind == "harvester" or n.kind == "branch":
		detail_badge_box.visible = false
	else:
		_badge(words().line("shipped", null, true), C("accent2"))
	var _l0 := "#" + C("accent2").to_html(false)
	detail_meta.visible = n != ROOT
	_meta_gap.visible = n != ROOT
	if n.kind == "harvester":
		detail_meta.text = ("[color=%s][b]%s[/b][/color] in their branch" % [_l0, n0(n.harvesters)]) if n.harvesters > 0 \
			else TygaZenTitleCopy.plain_bb("A fellow %s on the list" % _lower())
	elif n.kind == "branch":
		detail_meta.text = words().markup("metaBranch", _l0)
	elif n.upcoming or n.kind == "dream":
		detail_meta.text = words().markup("metaDream", _l0)
	else:
		detail_meta.text = words().markup("metaShipped", _l0)
	_left_edge = _color_for(n)
	detail.queue_redraw()
	detail.visible = true
	if portrait:
		detail_close.visible = true

func _detail_edge() -> void:
	if _left_edge.a <= 0.0:
		return
	var _l0 := StyleBoxFlat.new()
	_l0.draw_center = false
	_l0.border_color = _left_edge
	_l0.border_width_left = 4
	var _l1 := detail.get_theme_stylebox("panel") as StyleBoxFlat
	_l0.set_corner_radius_all(_l1.corner_radius_top_left if _l1 != null else 16)
	_l0.anti_aliasing = true
	_l0.draw(detail.get_canvas_item(), Rect2(Vector2.ZERO, detail.size))

func _render_crumbs() -> void:
	if portrait:
		return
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
			var _l4 := TygaZenVectorIcons.chevron(TygaZenVectorIcons.Kind.CHEVRON_RIGHT, roundf(style.text_size(13, tier) * 0.9), C("line"), CRUMB_SEP_NAME)
			var _l5 := MarginContainer.new()
			_l5.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_l5.add_theme_constant_override("margin_left", 2)
			_l5.add_theme_constant_override("margin_right", 2)
			_l5.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			_l5.add_child(_l4)
			crumbs_row.add_child(_l5)
		var n: TreeNode = _l1[_l3]
		var _l6 := Button.new()
		_l6.text = n.name
		_l6.flat = true
		_l6.focus_mode = Control.FOCUS_NONE
		var _l7 := C("accent") if _l3 == _l1.size() - 1 else C("dim")
		for k in ["font_color", "font_hover_color", "font_pressed_color"]:
			_l6.add_theme_color_override(k, _l7)
		_l6.add_theme_font_override("font", font_of(_body_font(), false))
		_l6.add_theme_font_size_override("font_size", style.text_size(13, tier))
		var _l8 := StyleBoxEmpty.new()
		_l8.content_margin_left = 2
		_l8.content_margin_right = 2
		_l8.content_margin_top = 8
		_l8.content_margin_bottom = 8
		for _l9 in ["normal", "hover", "pressed", "focus"]:
			_l6.add_theme_stylebox_override(_l9, _l8)
		_l6.custom_minimum_size = Vector2(_gap("crumb_min"), _gap("crumb_min"))
		_l6.pressed.connect(func() -> void: _focus(n))
		crumbs_row.add_child(_l6)

func _focus(n: TreeNode) -> void:
	_select(n)
	if not is_nan(n.vx):
		_tween("camx", func() -> float: return cam_x, func(v: float) -> void: cam_x = v, n.vx, 420.0)
		_tween("camy", func() -> float: return cam_y, func(v: float) -> void: cam_y = v, n.vy, 420.0)

func _paint_goal(t: Variant) -> void:
	if not (t is Dictionary) or read_failure == ReadFailure.FAILED:
		return
	_last_totals = t
	var _l0 := milestones and has_milestones(t)
	_next_gap.visible = _goal_stacked and _l0
	_bar_gap.visible = _l0
	goal_bar.visible = _l0
	_next_col.visible = _l0
	var _l1 := int(t.get("confirmed", 0)) if t.get("confirmed") != null else 0
	var _l2 := int(t.get("goal", 0)) if t.get("goal") != null else 0
	goal_count.text = _count(_l1)
	_goal_ratio = goal_fill_ratio(t)
	goal_fill.size = Vector2(goal_bar.size.x * _goal_ratio, goal_bar.custom_minimum_size.y)
	var _l3: Variant = t.get("next")
	var _l4 := ""
	if _l3 is Dictionary and _l3.get("reward") is String and not _l3["reward"].is_empty():
		_l4 = str(_l3["gate"]) if _l3.get("gate") is String else ""
		_next_full = "%s %s at %s" % [words().line("next"), _l3["reward"], n0(int(_l3.get("at", 0)))]
	else:
		_next_full = words().line("allDone")
	goal_next.text = _next_full
	goal_gate.text = _l4
	_goal_gate_box.visible = not _l4.is_empty()
	goal_count.label_settings.font_size = _count_base
	_fit_key = ""

static func has_milestones(t: Variant) -> bool:
	if not (t is Dictionary):
		return true
	var _l0: Variant = t.get("next")
	var _l1: bool = _l0 is Dictionary and ((_l0.get("at") is float or _l0.get("at") is int) and float(_l0["at"]) > 0.0
		or (_l0.get("reward") is String and not _l0["reward"].is_empty()) or (_l0.get("gate") is String and not _l0["gate"].is_empty()))
	var _l2: bool = t.get("milestones") is Array and not t["milestones"].is_empty()
	var _l3: Variant = t.get("goal")
	return _l2 or ((_l3 is float or _l3 is int) and float(_l3) > 0.0) or _l1

func _fit_goal() -> void:
	var _l0 := goal.get_theme_stylebox("panel")
	var _l1 := goal.size.x - _l0.content_margin_left - _l0.content_margin_right
	var key := "%s|%d|%s" % [goal_count.text, roundi(_l1), _goal_stacked]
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
	var x := 0.0
	var _l1 := 0.0
	for _l2 in sup_chips.get_children():
		var _l3 := _l2 as Control
		_l3.size = _l3.get_combined_minimum_size()
		_l1 = maxf(_l1, _l3.size.y)
	sup_chips.custom_minimum_size.y = _l1
	for _l2 in sup_chips.get_children():
		var _l3 := _l2 as Control
		_l3.position = Vector2(x, (sup_chips.size.y - _l3.size.y) / 2.0)
		_l3.visible = _l0 > 0.0 and x + _l3.size.x <= _l0 + 0.5
		x += _l3.size.x + _gap("chip_gap")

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
	var _l1 := int(p.get("seq", 0)) if p.get("seq") != null else 0
	return _l0 if not _l0.is_empty() else words().line("numbered", null, false, {"seq": TygaZenTitleCopy.seq(_l1)})

var light_glass_alpha := 1.0

func light_glass_on() -> bool:
	return themed() and theme_l().panel.a < 0.95

func _light_glass(_l0: Dictionary) -> void:
	var t := theme_l()
	var _l1: Color = _l0.get("background", C("background"))
	_l1.a = 1.0
	var _l2 := TygaZenFoundersWall.over(t.panel, _l1)
	_l2.a = 1.0
	var _l3 := TygaZenGlassGrab.dark_ink(t)
	var _l4 := _l2
	var _l5 := TygaZenGlassGrab.TINT_FROM
	while true:
		_l4 = TygaZenFoundersWall.over(Color(1, 1, 1, _l5), _l2)
		_l4.a = 1.0
		if TygaZenTheme.contrast(_l3, _l4) >= TygaZenGlassGrab.TINT_INK or _l5 >= 1.0:
			break
		_l5 = minf(1.0, _l5 + TygaZenGlassGrab.TINT_STEP)
	light_glass_alpha = _l5
	_l0["panel"] = _l4
	_l0["text"] = _l0["text"] if TygaZenTheme.contrast(_l0["text"], _l4) >= 4.5 else _l3
	for k in ["dim", "accent", "info", "accent2", "error"]:
		if _l0.has(k):
			_l0[k] = TygaZenTheme.readable(_l0[k], 4.5, [_l4])
	_l0["line"] = TygaZenTheme.readable(t.cell_stroke, 3.0, [_l4])
	var _l6: Color = _l0.get("field", t.field)
	if TygaZenTheme.luminance(Color(_l6, 1.0)) < 0.5:
		var _l7 := TygaZenFoundersWall.over(Color(1, 1, 1, 0.6), _l4)
		_l7.a = 1.0
		_l0["field"] = _l7

const SUP_CHIP_H := 26.0

func _paint_supporters(t: Variant) -> void:
	var _l0 := int(t.get("confirmed", 0)) if t is Dictionary and t.get("confirmed") != null else 0
	var n := _l0 if _l0 > 0 else (ROOT.people.size() if ROOT != null else 0)
	painted_total = n
	for _l1 in sup_chips.get_children():
		sup_chips.remove_child(_l1)
		_l1.queue_free()
	var people: Array = ROOT.people if ROOT != null else []
	var _l2 := theme_l().gloss
	for p in people.slice(0, 5):
		var _l3: Control = Button.new() if _l2 else PanelContainer.new()
		_l3.add_to_group(CHIP_GROUP)
		_l3.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var _l4 := HBoxContainer.new()
		_l4.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l4.add_theme_constant_override("separation", int(_gap("chip_flag")))
		var _l5 := _flag_of(str(p.get("country", "")), 14.0)
		if _l5 != null:
			_l4.add_child(_l5)
		var _l6 := text(_handle_of(p), 12, C("text"), false, null, false, TygaZenTheme.TypeRole.CAPTION)
		_l4.add_child(_l6)
		if _l2:
			var _l7 := _l3 as Button
			_l7.focus_mode = Control.FOCUS_NONE
			var _l8: Array = theme_l().pill_label(false)
			var _l9 := TygaZenCandyPill.label_inks(theme_l().secondary, _l8[0], _l8[1])
			_l6.label_settings.font_color = _l9[0]
			if _l9[1].a > 0.0:
				_l6.label_settings.outline_color = _l9[1]
				_l6.label_settings.outline_size = 1
			_l4.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			_l4.offset_left = 10.0
			_l4.offset_right = -10.0
			_l4.alignment = BoxContainer.ALIGNMENT_CENTER
			_l7.add_child(_l4)
			var _l10 := StyleBoxEmpty.new()
			for _l11 in ["normal", "hover", "pressed", "focus", "disabled"]:
				_l7.add_theme_stylebox_override(_l11, _l10)
			var _l1 := TygaZenCandyPill.dress(_l7, SUP_CHIP_H, SUP_CHIP_H / 2.0, theme_l().secondary, _l8[0], _l8[1], true,
				Color(0, 0, 0, 0), "")
			_l1.carry(_l4)
			_l7.custom_minimum_size = Vector2(_l4.get_combined_minimum_size().x + 20.0, SUP_CHIP_H)
		else:
			var _l12 := box(C("field"), C("line"), 1, 12)
			_l12.content_margin_left = _gap("chip_pad")
			_l12.content_margin_right = _gap("chip_pad")
			_l12.content_margin_top = _gap("chip_pad_y")
			_l12.content_margin_bottom = _gap("chip_pad_y")
			_l3.add_theme_stylebox_override("panel", _l12)
			_l3.add_child(_l4)
		sup_chips.add_child(_l3)
	sup_row.visible = n > 0

func _render_people(n: TreeNode) -> void:
	people_node = n
	var _l0: Array = n.people if n != null else []
	var _l1 := painted_total if n == ROOT and painted_total > 0 else _l0.size()
	people_head.text = words().line("peopleHead", null, false, {"n": TygaZenTitleCopy.n(_l1)})
	for _l2 in people_list.get_children():
		people_list.remove_child(_l2)
		_l2.queue_free()
	if _l0.is_empty():
		var _l3 := wrapped(text(words().line("peopleNone", opts.get("peopleNone")), 13, C("dim")), false)
		people_list.add_child(_l3)
		_people_tail(n, 0)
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
			_l13.add_child(text(words().line("you", opts.get("you")) if _l6 else words().line("founder", opts.get("founder")), 11, C("accent"), true, null, false, TygaZenTheme.TypeRole.CAPTION))
			_l9.add_child(_l13)
		_l7.add_child(_l9)
		people_list.add_child(_l7)
	var _l15: int = painted_total if n == ROOT else maxi(n.harvesters, _l0.size())
	_people_tail(n, _l15)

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
		if nav != null and nav.mode != "":
			nav.focus(email_field)
		return
	_submit()

func _submit() -> void:
	var _l0 := _member()
	var _l1 := email_field.text.strip_edges()
	if not _l0 and not _looks_like_email(_l1):
		_say(words().line("badEmail"), C("error"))
		return
	var _l2 := {"planted": plant_key, "source": _os("source")}
	var _l3 := handle_field.text.strip_edges()
	if not _l0 and not _l3.is_empty():
		_l2["handle"] = _l3
	var _l4 := _os("ref")
	if TygaZenWishlistClient.is_wishlist_id(_l4):
		_l2["ref"] = _l4
	submit_button.disabled = true
	_say(words().line("sending"), C("dim"))
	var _l5: Dictionary
	if _l0:
		_l5 = await client.signup_member(_os("personaKey"), _l2)
	else:
		_l5 = await client.signup(_l1, _l2)
	if not is_instance_valid(self) or submit_button == null or not is_instance_valid(submit_button):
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
		var _l4 := int(_l0.get("status", 0)) == 0 and _l3 == TygaZenGameCenterClient.TRANSPORT
		_say(words().line("badHandle") if _l3 == "handle-invalid"
			else (words().line("badEmail") if _l3 in ["email-required", "invalid_email"]
			else (words().line("offline") if _l4 else words().line("failed"))), C("error"))
		return
	if _l2.get("status") == "confirmed":
		_say(words().line("already"), C("accent2"))
	else:
		var _l5 := str(_l2["sentTo"]) if _l2.get("sentTo") is String else ""
		_say(words().line("sentTo", null, false, {"masked": _l5}) if not _l5.is_empty() else words().line("sent"), C("accent2"))
	email_field.text = ""
	handle_field.text = ""
	if portrait and _compact():
		keyboard.dismiss()
		_set_collapsed(true)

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
	var _l6 := {"seq": TygaZenTitleCopy.seq(_l5)}
	pos_label.text = _l4 if not _l4.is_empty() else words().line("numbered", null, false, _l6)
	pos_sub.text = words().line("position", null, false, _l6)
	share_field.text = str(_l2["shareUrl"]) if _l2.get("shareUrl") is String else ""
	var _l7 := "#" + C("accent2").to_html(false)
	var _l8 := int(_l3.get("refCount", 0)) if _l3.get("refCount") != null else 0
	branch_label.text = ("Your branch: [color=%s][b]%s[/b][/color] %s%s recruited" % [_l7, n0(_l8), _lower(), "" if _l8 == 1 else "s"]) \
		if _l8 > 0 else "Your branch is empty: share your link to grow it."
	_paint_goal(_l2.get("totals"))

func keyboard_inset() -> float:
	return _kb_inset if _kb_inset > 0.0 else 0.0

func keyboard_up() -> bool:
	return keyboard.up()

func _ready_keyboard() -> void:
	var t := get_tree()
	if t != null and not t.process_frame.is_connected(_kb_tick):
		t.process_frame.connect(_kb_tick)

func _kb_tick() -> void:
	if (field == null and not portrait) or not is_inside_tree():
		return
	if full_screen and _tall_screen() != portrait and _turn():
		return
	keyboard.tick()
	if portrait:
		_portrait.tick()
		return
	var k := keyboard.inset_for(self)
	if absf(k - _kb_inset) >= 0.5 or _kb_keep > 0 or (k <= 0.0 and _frozen_free != null):
		wake()

func _keyboard_room() -> float:
	var k := keyboard.inset_for(self)
	if absf(k - _kb_inset) >= 0.5:
		if k > 0.0 and _frozen_free == null:
			_frozen_free = free_rect()
		_kb_inset = k
		if k <= 0.0 and not _kb_made_way.is_empty():
			for _l0 in _kb_made_way:
				if is_instance_valid(_l0):
					(_l0 as Control).visible = true
			_kb_made_way.clear()
			_set_collapsed(collapsed)
		if k <= 0.0:
			_kb_thaw = 30
		_kb_keep = 8
	if k <= 0.0 and _frozen_free is Rect2:
		var _l1: Rect2 = _frozen_free
		_frozen_free = null
		var _l2 := free_rect()
		_kb_thaw -= 1
		if _key(_l2) != _key(_l1) and _kb_thaw > 0:
			_frozen_free = _l1
	return maxf(0.0, k)

func _make_way_above(k: float) -> void:
	if _kb_keep <= 0:
		return
	_kb_keep -= 1
	if k <= 0.0:
		return
	var _l0 := _gap("edge")
	if goal.visible and goal.position.x + goal.size.x > panel.position.x and goal.position.x < panel.position.x + panel.size.x:
		_l0 = goal.position.y + goal.size.y + _gap("edge")
	if panel.position.y >= _l0 - 0.5:
		return
	for _l1 in [_panel_note, kicker_label, _panel_lead, _plant_row, goal]:
		if _l1 != null and (_l1 as Control).visible:
			(_l1 as Control).visible = false
			_kb_made_way.append(_l1)
			if _l1 == _panel_note:
				_panel_note_gap.visible = false
				_kb_made_way.append(_panel_note_gap)
			elif _l1 == _panel_lead:
				_panel_lead_gap.visible = false
				_kb_made_way.append(_panel_lead_gap)
			_kb_keep = 8
			wake()
			return

func _input(_l0: InputEvent) -> void:
	if (field == null and not portrait) or not is_visible_in_tree():
		return
	if (_l0 is InputEventMouseButton and _l0.button_index == MOUSE_BUTTON_LEFT) or _l0 is InputEventScreenTouch:
		if _l0.is_pressed():
			_kb_took_press = keyboard.press(_l0.position)
			if portrait and _kb_took_press and _portrait.on_list(_l0.position):
				_kb_took_press = false
				_kb_swallow = true
				get_viewport().set_input_as_handled()
		elif portrait and _kb_swallow:
			_kb_swallow = false
			get_viewport().set_input_as_handled()
		return

func _nav_pills() -> Array:
	var _l0: Array = []
	if field == null or portrait or not field.is_visible_in_tree():
		return _l0
	var _l1 := field.get_global_transform()
	var _l2 := Rect2(Vector2.ZERO, field.size)
	for n: TreeNode in visible_nodes:
		if is_nan(n.vx) or hidden_nodes.has(n) or n.sw <= 0.0:
			continue
		var _l3 := _to_screen(n.vx + n.dx, n.vy + n.dy)
		var _l4 := Rect2(_l3 - Vector2(n.sw, n.sh) / 2.0, Vector2(n.sw, n.sh))
		if not _l2.encloses(_l4):
			continue
		var _l5 := n
		_l0.append({"key": "pill:" + n.key, "rect": _l1 * _l4, "activate": func() -> void: tap(_l5)})
	return _l0

func system_back() -> bool:
	var _l0 := Engine.get_process_frames()
	if _l0 == _back_frame:
		return true
	_back_frame = _l0
	if keyboard.dismiss():
		return true
	if detail != null and detail.visible:
		close_detail()
		return true
	if _compact() and not collapsed:
		_set_collapsed(true)
		wake()
		return true
	if full_screen:
		close()
		return true
	return false

func _exit_tree() -> void:
	keyboard.dismiss()
	var t := get_tree()
	if t != null and t.process_frame.is_connected(_kb_tick):
		t.process_frame.disconnect(_kb_tick)
	_unlink(ROOT)
	ROOT = null
	selected = null
	hover = null
	visible_nodes = []
	hidden_nodes = {}
	_tweens = []
	_down = null
	for it: PillItem in _items.values():
		it.queue_free()
	_items = {}
	_hid_fset = []

static func _unlink(n: TreeNode) -> void:
	if n == null:
		return
	for _l0 in n.children:
		_unlink(_l0)
	n.children = []
	n.parent = null

func _layout_table() -> Dictionary:
	return LAYOUT

func auto_load() -> bool:
	return opts.get("autoLoad", true) != false

func tree_key() -> String:
	var _l0: Variant = client.client.config if client != null and client.client != null else null
	var _l1: String = _l0.base_url() + "|" + _l0.title_slug if _l0 is TygaZenGameCenterConfig else "|"
	return _l1 + "|" + _os("personaKey")

static func forget_last_trees() -> void:
	_last_trees.clear()

static func _offline() -> bool:
	return TygaZenSafetySheet.offline()

func small_pill(_l0: String, _l1: String, _l2: float, _l3: Callable) -> Button:
	var _l4 := Button.new()
	_l4.name = _l0
	_l4.text = _l1
	_l4.focus_mode = Control.FOCUS_NONE
	_l4.custom_minimum_size = Vector2(0, _l2)
	_l4.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for _l5 in ["normal", "hover", "pressed", "focus"]:
		var _l6 := box(Color(0, 0, 0, 0) if _l5 != "hover" else Color(C("accent2"), 0.08), C("accent2"), 1, _l2 / 2.0)
		_l6.content_margin_left = 12
		_l6.content_margin_right = 12
		_l4.add_theme_stylebox_override(_l5, _l6)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		_l4.add_theme_color_override(k, C("accent2"))
	var _l7 := style.text_size(12, tier)
	_l4.add_theme_font_override("font", font_of(_body_font(), role_bold(TygaZenTheme.TypeRole.BUTTON, true), _l7))
	_l4.add_theme_font_size_override("font_size", _l7)
	_l4.pressed.connect(_l3)
	if themed():
		themed_pill(_l4, false, _l2, 0, 1.0, -1.0)
	else:
		candy(_l4, C("accent2"), C("nodeInk"), _l2, _l2 / 2.0)
	fit_label_share.call_deferred(_l4)
	return _l4

func fail_box(_l0: int, _l1: float) -> Control:
	var _l2 := HFlowContainer.new()
	_l2.name = STALE_NAME
	_l2.add_theme_constant_override("h_separation", 8)
	_l2.add_theme_constant_override("v_separation", 6)
	_l2.visible = false
	_fail_label = wrapped(text("", _l0, C("dim")), false)
	_fail_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fail_label.custom_minimum_size.x = 120
	_l2.add_child(_fail_label)
	_fail_retry = small_pill(RETRY_NAME, words().line("retry", opts.get("retry")), _l1, _retry_read)
	_l2.add_child(_fail_retry)
	_fail_box = _l2
	var _l3 := gap(6)
	_l2.visibility_changed.connect(func() -> void: _l3.visible = _l2.visible)
	_l3.visible = false
	var _l4 := VBoxContainer.new()
	_l4.add_theme_constant_override("separation", 0)
	_l4.add_child(_l3)
	_l4.add_child(_l2)
	return _l4

func _read_state(_l0: int) -> void:
	read_failure = _l0
	if _fail_box == null or not is_instance_valid(_fail_box):
		return
	_fail_box.visible = _l0 != ReadFailure.NONE
	_fail_label.text = words().line("stale", opts.get("stale")) if _l0 == ReadFailure.STALE \
		else words().line("offline") if _offline() else words().line("unreadable", opts.get("unreadable"))
	_pill_text(_fail_retry, words().line("retry", opts.get("retry")))
	if _l0 == ReadFailure.FAILED:
		goal_count.visible = false
		goal_bar.visible = false
		_bar_gap.visible = false
		_next_col.visible = false
		sup_row.visible = false
	else:
		goal_count.visible = true

func _retry_read() -> void:
	read_failure = ReadFailure.NONE
	_redraw()
	_boot()

static func page_of(n: TreeNode, _l0: String) -> void:
	if n == null:
		return
	n.people_cursor = _l0
	n.people_state = PeopleState.IDLE
	n.people_seen.clear()
	for p in n.people:
		if p is Dictionary and not str(p.get("id", "")).is_empty():
			n.people_seen[str(p["id"])] = true

func people_scroll() -> ScrollContainer:
	return _portrait.list if portrait and _portrait != null else detail_body

func _people_tail(n: TreeNode, _l0: int) -> void:
	var _l1: Array = n.people if n != null else []
	var _l2 := 13
	if n != null and not n.people_cursor.is_empty():
		if auto_load():
			if n.people_state == PeopleState.LOADING:
				var _l3 := wrapped(text(words().line("peopleLoading", opts.get("peopleLoading")), _l2, C("dim")), false)
				_l3.name = PEOPLE_LOADING_NAME
				people_list.add_child(gap(6))
				people_list.add_child(_l3)
			elif n.people_state == PeopleState.FAILED:
				var _l4 := HFlowContainer.new()
				_l4.name = PEOPLE_FAILED_NAME
				_l4.add_theme_constant_override("h_separation", 8)
				var _l3 := wrapped(text(words().line("peopleFailed", opts.get("peopleFailed")), _l2, C("dim")), false)
				_l3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_l4.add_child(_l3)
				_l4.add_child(small_pill(PEOPLE_RETRY_NAME, words().line("retry", opts.get("retry")), _gap("see_all_h"),
					func() -> void: more_people(n)))
				people_list.add_child(gap(6))
				people_list.add_child(_l4)
		else:
			var _l5 := small_pill(PEOPLE_SHOW_MORE_NAME, words().line("peopleShowMore", opts.get("peopleShowMore")), _gap("see_all_h"),
				func() -> void: more_people(n))
			_l5.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			_l5.disabled = n.people_state == PeopleState.LOADING
			people_list.add_child(gap(8))
			people_list.add_child(_l5)
	elif _l0 > _l1.size():
		var _l6 := wrapped(text(words().line("peopleMore", null, false, {"shown": TygaZenTitleCopy.n(_l1.size()), "total": TygaZenTitleCopy.n(_l0)}), _l2, C("dim")), false)
		_l6.name = MORE_NAME
		people_list.add_child(gap(_gap("people_more")))
		people_list.add_child(_l6)
	elif auto_load() and not _l1.is_empty():
		var _l7 := wrapped(text(words().line("peopleEnd", opts.get("peopleEnd")), _l2, C("dim")), false)
		_l7.name = PEOPLE_END_NAME
		people_list.add_child(gap(6))
		people_list.add_child(_l7)
	_wire_people()
	_check_people_near.call_deferred()

func _wire_people() -> void:
	if not auto_load() or people_list == null or _wired_people == people_list:
		return
	_wired_people = people_list
	people_list.resized.connect(_check_people_near)
	for _l0 in [detail_body, _portrait.list if _portrait != null else null]:
		if _l0 != null:
			(_l0 as ScrollContainer).get_v_scroll_bar().value_changed.connect(func(_v) -> void: _check_people_near())

static func near(_l0: Rect2, _l1: float) -> bool:
	return _l0.size.y > 0.0 and not is_nan(_l1) and _l1 - _l0.end.y <= NEAR_SCREENS * _l0.size.y

func _check_people_near() -> void:
	if not is_instance_valid(self) or not is_inside_tree():
		return
	var n := people_node
	if not auto_load() or n == null or n.people_cursor.is_empty() or n.people_state != PeopleState.IDLE or _offline():
		return
	var _l0 := people_scroll()
	if _l0 == null or people_list == null or not people_list.is_inside_tree() or detail == null or not detail.is_visible_in_tree():
		return
	if near(_l0.get_global_rect(), people_list.get_global_rect().end.y):
		more_people(n)

func more_people(n: TreeNode) -> void:
	if n == null or n.people_cursor.is_empty() or n.people_state == PeopleState.LOADING or _offline():
		return
	var at := n.people_cursor
	n.people_state = PeopleState.LOADING
	if people_node == n:
		_redraw_people(n)
	var _l0: Dictionary = await _read_tree("" if n == ROOT else n.key, at)
	if not is_instance_valid(self) or is_queued_for_deletion():
		return
	if not _l0["ok"] or not (_l0["data"] is Dictionary) or _l0["data"].get("ok") != true:
		n.people_state = PeopleState.FAILED
	else:
		var _l1 := 0
		for p in people_of(_l0["data"]):
			var _l2 := str(p.get("id", ""))
			if not _l2.is_empty():
				if n.people_seen.has(_l2):
					continue
				n.people_seen[_l2] = true
			n.people.append(p)
			_l1 += 1
		n.people_cursor = TygaZenWishlistClient.next_cursor(_l0["data"])
		if _l1 == 0 and n.people_cursor == at:
			n.people_cursor = ""
		n.people_state = PeopleState.IDLE
	if people_node == n:
		_redraw_people(n)

func _redraw_people(n: TreeNode) -> void:
	var _l0 := people_scroll()
	var _l1 := _l0.scroll_vertical if _l0 != null else 0
	_render_people(n)
	if _l0 == null:
		return
	_l0.scroll_vertical = _l1
	await get_tree().process_frame
	if is_instance_valid(_l0) and _l0.scroll_vertical != _l1:
		_l0.scroll_vertical = _l1

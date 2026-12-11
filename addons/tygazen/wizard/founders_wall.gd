class_name TygaZenFoundersWall
extends TygaZenSdkView

const ROOT_NAME := "tz-founders-wall"
const GRID_NAME := "tz-founders-grid"
const COUNT_NAME := "tz-founders-count"
const MORE_NAME := "tz-founders-more"
const CTA_NAME := "tz-founders-cta"
const CLOSE_NAME := "tz-founders-close"
const CARD_CLASS := "tz-founders-card"
const WORDS := ["no", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve",
	"thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen", "twenty"]
const MONTHS := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
const GAP := 10.0
const LAYOUT := {
	"top": 68, "top_built_in": 28,
	"kicker_title": 16, "title_sub": 17, "sub_count": 40, "count_noun": 10, "noun_panel": 21, "more": 14, "cta": 26,
	"card_top": 21, "face_handle": 10, "handle_when": 9, "when_tier": 17, "card_bottom": 19,
	"number_top": 12,
	"close_right": 17, "close_top": 14,
}
const CIRCLE := "shader_type canvas_item;\nvoid fragment() { if (distance(UV, vec2(0.5)) > 0.5) { discard; } }"

var grid: GridContainer
var message_box: VBoxContainer
var cta_box: VBoxContainer
var count_label: Label
var count_noun: Label
var cta_note: Label
var more_button: Button
var cta_button: Button
var cursor := ""
var shown := 0
var loading := false
var grid_width := 0.0
var _col: VBoxContainer
var _sub: Label
var _circle: Shader

static func show_wall(_l0: Node, _l1: Dictionary = {}, _l2: Callable = Callable()) -> TygaZenFoundersWall:
	var _l3 := TygaZenFoundersWall.new()
	_l3.z = _l0
	_l3.opts = _l1
	_l3.on_close = _l2
	return host(_l3, _l0 if _l0 != null else (Engine.get_main_loop() as SceneTree).root, "TygaZenFoundersWall") as TygaZenFoundersWall

static func build(_l0: Control, _l1: Dictionary = {}, _l2: Node = null) -> TygaZenFoundersWall:
	var _l3 := TygaZenFoundersWall.new()
	_l3.z = _l2
	_l3.opts = _l1
	_l0.add_child(_l3)
	return _l3

func _name() -> String:
	return _os("titleName", "this game")

func _noun() -> String:
	return _os("noun", "Founder")

func _ready() -> void:
	name = ROOT_NAME
	_circle = Shader.new()
	_circle.code = CIRCLE
	var _l0 := ColorRect.new()
	_l0.color = _c("background", Color8(0x14, 0x16, 0x1B, 0xF2))
	_l0.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l0.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_l0)
	var _l1 := ScrollContainer.new()
	_l1.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_l1.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_l1)
	var _l2 := CenterContainer.new()
	_l2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l2.use_top_left = false
	_l1.add_child(_l2)
	var _l3 := MarginContainer.new()
	_l3.add_theme_constant_override("margin_left", 16)
	_l3.add_theme_constant_override("margin_right", 16)
	_l3.add_theme_constant_override("margin_top", int(_gap("top") if full_screen else _gap("top_built_in")))
	_l3.add_theme_constant_override("margin_bottom", 32)
	_l2.add_child(_l3)
	_col = VBoxContainer.new()
	_col.add_theme_constant_override("separation", 0)
	_l3.add_child(_col)
	resized.connect(_width_changed)
	_compose()
	_width_changed()
	if full_screen:
		var _l4 := pill(_os("close", "Close"), _c("card", Color(1, 1, 1, 0.05)), _c("text", Color8(0xF4, 0xF6, 0xFA)),
			_c("line", Color(1, 1, 1, 0.18)), 15, close)
		_l4.name = CLOSE_NAME
		add_child(_l4)
		_l4.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		var _l5 := func() -> void:
			_l4.position = Vector2(size.x - _gap("close_right") - _l4.get_combined_minimum_size().x, _gap("close_top"))
		_l5.call()
		resized.connect(_l5)
	_load(true)

func _width_changed() -> void:
	if _col == null:
		return
	var _l0 := minf(1040.0 - 32.0, maxf(100.0, size.x - 32.0))
	_col.custom_minimum_size.x = _l0
	if _sub != null:
		_sub.custom_minimum_size.x = minf(600.0, _l0)
	if cta_note != null:
		cta_note.custom_minimum_size.x = minf(560.0, _l0)

func _compose() -> void:
	var _l0 := _c("accent", Color8(0xFF, 0xD2, 0x3F))
	var _l1 := _c("accent2", Color8(0xA6, 0xF3, 0x4A))
	var _l2 := _c("dim", Color8(0xA9, 0xB1, 0xC2))
	var _l3 := VBoxContainer.new()
	_l3.alignment = BoxContainer.ALIGNMENT_CENTER
	_l3.add_theme_constant_override("separation", 0)
	_col.add_child(_l3)
	var _l4 := text(_os("kicker", "EARLY SUPPORTERS · ON TYGAZEN"), 11, _l1, true)
	var _l5 := PanelContainer.new()
	var _l6 := box(Color(0, 0, 0, 0), _l1, 1, 12)
	_l6.content_margin_left = 12
	_l6.content_margin_right = 12
	_l6.content_margin_top = 4
	_l6.content_margin_bottom = 4
	_l5.add_theme_stylebox_override("panel", _l6)
	_l5.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_l5.add_child(_l4)
	_l3.add_child(_l5)
	_l3.add_child(gap(_gap("kicker_title")))
	var _l7 := wrapped(text(_os("title", _name().to_upper() + " " + _noun().to_upper() + "S"), 34, _l0, true, _display_font()))
	_l3.add_child(_l7)
	_l3.add_child(gap(_gap("title_sub")))
	var _l8 := wrapped(text(_os("sub", "Everyone who wishlisted %s before launch, first %ss first. %s status belongs to your Tygazen, so it follows you to every game on the network." % [_name(), _noun().to_lower(), _noun()]), 15, _l2))
	_sub = _l8
	var _l9 := CenterContainer.new()
	_l9.add_child(_l8)
	_l3.add_child(_l9)
	_col.add_child(gap(_gap("sub_count")))
	count_label = text("…", 26, _l1, true, _display_font())
	count_label.name = COUNT_NAME
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_col.add_child(count_label)
	_col.add_child(gap(_gap("count_noun")))
	count_noun = text(_noun().to_upper() + "S", 11, _l2)
	count_noun.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_col.add_child(count_noun)
	_col.add_child(gap(_gap("noun_panel")))
	var _l10 := PanelContainer.new()
	var _l11 := box(_c("panel", Color(1, 1, 1, 0.07)), _c("line", Color(1, 1, 1, 0.18)), 2, 20)
	_l11.set_content_margin_all(14)
	_l10.add_theme_stylebox_override("panel", _l11)
	_col.add_child(_l10)
	var _l12 := VBoxContainer.new()
	_l12.add_theme_constant_override("separation", 0)
	_l10.add_child(_l12)
	grid = GridContainer.new()
	grid.name = GRID_NAME
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", int(GAP))
	grid.add_theme_constant_override("v_separation", int(GAP))
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l12.add_child(grid)
	grid.resized.connect(func() -> void:
		if absf(grid.size.x - grid_width) > 1.0:
			grid_width = grid.size.x
			_size_cards())
	message_box = VBoxContainer.new()
	message_box.alignment = BoxContainer.ALIGNMENT_CENTER
	message_box.visible = false
	_l12.add_child(message_box)
	more_button = pill(_os("more", "Show more"), _c("card", Color(1, 1, 1, 0.05)), _c("text", Color8(0xF4, 0xF6, 0xFA)),
		_c("line", Color(1, 1, 1, 0.18)), 15, func() -> void: _load(false))
	more_button.name = MORE_NAME
	more_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	more_button.visible = false
	_l12.add_child(gap(_gap("more")))
	_l12.add_child(more_button)
	cta_box = VBoxContainer.new()
	cta_box.name = CTA_NAME
	cta_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_col.add_child(gap(_gap("cta")))
	_col.add_child(cta_box)
	var _l13 := _os("wishlistUrl")
	if _l13.is_empty():
		cta_box.visible = false
		return
	cta_button = pill(_os("cta", "Join the wishlist"), _l0, _c("background", Color8(0x14, 0x16, 0x1B)), _l0, 16,
		func() -> void: OS.shell_open(_l13))
	cta_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cta_box.add_child(cta_button)
	cta_note = wrapped(text(_os("ctaNote", "Confirm your wishlist before launch and you are a %s of %s. Bring 3 or more people with your link and you are a Recruiter." % [_noun(), _name()]), 14, _l2))
	var _l14 := CenterContainer.new()
	_l14.add_child(cta_note)
	cta_box.add_child(gap(10))
	cta_box.add_child(_l14)
	if opts.get("launchedAt") != null:
		_close_cta_at(str(opts["launchedAt"]))
	else:
		_close_cta_from_title()

func _close_cta_from_title() -> void:
	var _l0 := _facade()
	if _l0 == null or _l0.get("Client") == null:
		return
	var _l1: Dictionary = await TygaZenTitleClient.new(_l0.Client).config()
	if not is_instance_valid(self) or not _l1["ok"] or not (_l1["data"] is Dictionary):
		return
	var _l2: Dictionary = _l1["data"]
	var _l3 := str(_l2["foundersCloseAt"]) if _l2.get("foundersCloseAt") is String and not _l2["foundersCloseAt"].is_empty() \
		else (str(_l2["launchedAt"]) if _l2.get("launchedAt") is String else "")
	_close_cta_at(_l3)

func _close_cta_at(_l0: String) -> void:
	if cta_button == null or _l0.is_empty():
		return
	var _l1: Variant = TygaZenTitleClient.iso_unix(_l0)
	if _l1 == null or Time.get_unix_time_from_system() < float(_l1):
		return
	cta_button.visible = false
	cta_note.text = _os("closed", "%s has launched: the %ss are final." % [_name(), _noun().to_lower()])

func _columns() -> int:
	if grid_width <= 0.0:
		return 3
	return 3 if grid_width < 560.0 else (4 if grid_width < 860.0 else 6)

func _avatar_size() -> float:
	return 56.0 if grid_width > 0.0 and grid_width < 560.0 else (72.0 if grid_width < 860.0 else 88.0)

func _size_cards() -> void:
	var _l0 := _columns()
	grid.columns = _l0
	var _l1 := floorf((grid_width - GAP * (_l0 - 1)) / _l0) - 0.5
	var _l2 := _avatar_size()
	for _l3 in grid.get_children():
		_l3.custom_minimum_size.x = maxf(1.0, _l1)
		var _l4: Control = _l3.get_meta("face") if _l3.has_meta("face") else null
		if _l4 != null:
			_l4.custom_minimum_size = Vector2(_l2, _l2)
			var _l5: StyleBoxFlat = _l4.get_theme_stylebox("panel")
			if _l5 != null:
				_l5.set_corner_radius_all(roundi(_l2 / 2.0))

func reload() -> void:
	_load(true)

func _load(_l0: bool) -> void:
	if loading:
		return
	loading = true
	if _l0:
		cursor = ""
		shown = 0
		_skeleton()
	more_button.disabled = true
	var _l1 := _facade()
	var _l2 := {"order": "since", "limit": int(_o("limit", 60)) if int(_o("limit", 60)) > 0 else 60, "cursor": cursor,
		"test": _os("test")}
	var _l3: Dictionary = await TygaZenFoundersClient.new(_l1.Client).wall(_l2) if _l1 != null and _l1.get("Client") != null \
		else TygaZenGameCenterClient.fail("founders-not-configured", "TygaZen.Init was not called")
	if not is_instance_valid(self) or is_queued_for_deletion():
		return
	loading = false
	more_button.disabled = false
	var _l4: Variant = _l3.get("data")
	if not _l3["ok"] or not (_l4 is Dictionary) or _l4.get("success") != true:
		if _l0:
			count_label.text = "--"
			var _l5 := int(_l3.get("status", 0)) == 0 and str(_l3.get("error", "")) not in ["test-invalid", "title-required"]
			_message(_os("offline", "You are offline. The %ss come back when you do." % _noun().to_lower()) if _l5
				else _os("unreadable", "The %ss wall could not be read right now." % _noun().to_lower()), true)
		return
	if _l0:
		_clear_grid()
		message_box.visible = false
		var _l6 := int(_l4["count"].get("total", 0)) if _l4.get("count") is Dictionary else 0
		count_label.text = WORDS[_l6] if _l6 >= 0 and _l6 <= 20 else n0(_l6)
		count_noun.text = (_noun() if _l6 == 1 else _noun() + "s").to_upper()
	var _l7: Array = _l4.get("rows", [])
	if _l0 and _l7.is_empty():
		_message(_os("empty", "No %ss yet. Wishlist before launch to be one." % _noun().to_lower()), false)
		more_button.visible = false
		return
	for _l8 in _l7.size():
		if _l7[_l8] is Dictionary:
			grid.add_child(_card(_l7[_l8], shown + _l8))
	shown += _l7.size()
	cursor = str(_l4["nextCursor"]) if TygaZenFoundersClient.has_more(_l4) else ""
	more_button.visible = not cursor.is_empty()
	_size_cards()

func _clear_grid() -> void:
	for _l0 in grid.get_children():
		grid.remove_child(_l0)
		_l0.queue_free()

func _skeleton() -> void:
	_clear_grid()
	message_box.visible = false
	for _l0 in 12:
		var _l1 := Panel.new()
		_l1.custom_minimum_size = Vector2(1, 170)
		_l1.add_theme_stylebox_override("panel", box(_c("card", Color(1, 1, 1, 0.05)), _c("cardLine", Color(1, 1, 1, 0.10)), 1, 14))
		grid.add_child(_l1)
	_size_cards()

func _message(_l0: String, _l1: bool) -> void:
	_clear_grid()
	for _l2 in message_box.get_children():
		_l2.queue_free()
	message_box.visible = true
	var _l3 := wrapped(text(_l0, 15, _c("dim", Color8(0xA9, 0xB1, 0xC2))))
	message_box.add_child(gap(24))
	message_box.add_child(_l3)
	message_box.add_child(gap(24))
	if _l1:
		var _l4 := pill(_os("retry", "Retry"), Color(0, 0, 0, 0), _c("accent2", Color8(0xA6, 0xF3, 0x4A)),
			_c("accent2", Color8(0xA6, 0xF3, 0x4A)), 15, reload)
		_l4.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		message_box.add_child(_l4)

static func since_text(_l0: Variant) -> String:
	if not (_l0 is String):
		return ""
	var _l1: Variant = TygaZenTitleClient.iso_unix(_l0)
	if _l1 == null:
		return ""
	var _l2 := Time.get_datetime_dict_from_unix_time(int(_l1))
	return "Since %d %s %d" % [_l2["day"], MONTHS[int(_l2["month"]) - 1], _l2["year"]]

func _card(_l0: Dictionary, _l1: int) -> Control:
	var _l2 := _c("accent", Color8(0xFF, 0xD2, 0x3F))
	var _l3 := _c("dim", Color8(0xA9, 0xB1, 0xC2))
	var _l4 := PanelContainer.new()
	_l4.add_to_group(CARD_CLASS)
	_l4.clip_contents = true
	var _l5 := box(_c("card", Color(1, 1, 1, 0.05)), _c("cardLine", Color(1, 1, 1, 0.10)), 1, 14)
	_l5.content_margin_top = _gap("card_top")
	_l5.content_margin_bottom = _gap("card_bottom")
	_l5.content_margin_left = 4
	_l5.content_margin_right = 4
	_l4.add_theme_stylebox_override("panel", _l5)
	var _l6 := VBoxContainer.new()
	_l6.add_theme_constant_override("separation", 0)
	_l6.alignment = BoxContainer.ALIGNMENT_BEGIN
	_l4.add_child(_l6)
	var _l7 := _avatar_size()
	var _l8 := PanelContainer.new()
	_l8.custom_minimum_size = Vector2(_l7, _l7)
	_l8.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var _l9 := box(_c("card", Color(1, 1, 1, 0.05)), _l2, 2, _l7 / 2.0)
	_l9.set_content_margin_all(2)
	_l8.add_theme_stylebox_override("panel", _l9)
	var _l10 := TextureRect.new()
	_l10.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_l10.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_l10.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var _l11 := ShaderMaterial.new()
	_l11.shader = _circle
	_l10.material = _l11
	_l8.add_child(_l10)
	_l4.set_meta("face", _l8)
	_l6.add_child(_l8)
	var _l12 := str(_l0["avatarUrl"]) if _l0.get("avatarUrl") is String else ""
	if not _l12.is_empty():
		_avatar(_l12, _l10)
	_l6.add_child(gap(_gap("face_handle")))
	var _l13 := text(str(_l0.get("handle", "")) if _l0.get("handle") != null else "", 14, _c("text", Color8(0xF4, 0xF6, 0xFA)), true)
	_l13.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l13.clip_text = true
	_l13.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_l13.custom_minimum_size.x = 1
	_l6.add_child(_l13)
	_l6.add_child(gap(_gap("handle_when")))
	var when := wrapped(text(since_text(_l0.get("since")), 11, _l3))
	when.custom_minimum_size.x = 1
	_l6.add_child(when)
	_l6.add_child(gap(_gap("when_tier")))
	var _l14 := HBoxContainer.new()
	_l14.alignment = BoxContainer.ALIGNMENT_CENTER
	_l14.add_theme_constant_override("separation", 4)
	_l14.add_child(TygaZenFounderBadge.control(_l0.get("tier"), 20.0))
	var _l15 := text("Recruiter" if _l0.get("tier") == "recruiter" else _noun(), 12, _l2, true)
	_l14.add_child(_l15)
	_l6.add_child(_l14)
	var _l16 := text("#" + str(_l1 + 1), 10, _l3, false, _display_font(), true)
	_l16.position = Vector2(6 - 4, _gap("number_top") - _gap("card_top"))
	var _l17 := Control.new()
	_l17.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l17.add_child(_l16)
	_l4.add_child(_l17)
	return _l4

func _avatar(_l0: String, _l1: TextureRect) -> void:
	var _l2 := HTTPRequest.new()
	add_child(_l2)
	_l2.request_completed.connect(func(result: int, _l3: int, _l4: PackedStringArray, _l5: PackedByteArray) -> void:
		_l2.queue_free()
		if result != HTTPRequest.RESULT_SUCCESS or _l3 < 200 or _l3 >= 300 or not is_instance_valid(_l1):
			return
		var _l6 := Image.new()
		var _l7 := _l6.load_png_from_buffer(_l5)
		if _l7 != OK:
			_l7 = _l6.load_jpg_from_buffer(_l5)
		if _l7 != OK:
			_l7 = _l6.load_webp_from_buffer(_l5)
		if _l7 != OK:
			_l7 = _l6.load_svg_from_buffer(_l5, 4.0)
		if _l7 == OK:
			_l1.texture = ImageTexture.create_from_image(_l6))
	if _l2.request(_l0) != OK:
		_l2.queue_free()

func _layout_table() -> Dictionary:
	return LAYOUT

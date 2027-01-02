class_name TygaZenTitleLook
extends RefCounted

var _served: TygaZenTitleTheme
var _fonts: Dictionary = {}
var _warned: Dictionary = {}

func served() -> TygaZenTitleTheme:
	return _served

func key() -> String:
	return _served.raw if _served != null else ""

func remember(_l0: TygaZenTitleTheme) -> void:
	_served = _l0

func forget() -> void:
	_served = null

func register(_l0: String, _l1: Font) -> void:
	var _l2 := _l0.strip_edges().to_lower()
	if _l2.is_empty():
		push_warning("[Tygazen] RegisterFont: a family name is required.")
		return
	if _l1 == null:
		_fonts.erase(_l2)
	else:
		_fonts[_l2] = _l1

func clear_fonts() -> void:
	_fonts.clear()
	_warned.clear()

func font_for(_l0: String) -> Font:
	if _l0.is_empty():
		return null
	var _l1 := _l0.to_lower()
	var _l2: Variant = _fonts.get(_l1)
	if _l2 is Font and is_instance_valid(_l2):
		return _l2
	if not _warned.has(_l1):
		_warned[_l1] = true
		push_warning("[Tygazen] font: " + _l0 + " not registered")
	return null

func resolve(_l0: TygaZenTheme, _l1: bool) -> TygaZenTheme:
	var _l2 := _served
	if _l2 == null:
		return _l0
	if _l1:
		var _l3 := font_for(_l2.display_family)
		var _l4 := font_for(_l2.body_family)
		var _l5 := font_for(_l2.heading_family)
		var _l6 := font_for(_l2.button_family)
		if (_l3 == null or _l0.display != null) and (_l4 == null or _l0.body != null) \
				and (_l5 == null or _l0.heading_font != null) and (_l6 == null or _l0.button_font != null):
			return _l0
		var _l7 := _l0.clone()
		if _l7.display == null and _l3 != null:
			_l7.display = _l3
		if _l7.body == null and _l4 != null:
			_l7.body = _l4
		if _l7.heading_font == null and _l5 != null:
			_l7.heading_font = _l5
		if _l7.button_font == null and _l6 != null:
			_l7.button_font = _l6
		return _l7
	return over(_l2, _l0.clone())

func over(_l0: TygaZenTitleTheme, _l1: TygaZenTheme) -> TygaZenTheme:
	var _l2 := _l1
	if _l0.motion_scale != null:
		_l2.motion_scale = _l0.motion_scale
	if _l0.motion_speed != null:
		_l2.motion_speed = _l0.motion_speed
	if not _l0.motion_burst.is_empty():
		_l2.burst = {"none": TygaZenTheme.BURST_NONE, "game": TygaZenTheme.BURST_GAME}.get(_l0.motion_burst, TygaZenTheme.BURST_DEFAULT)
	if _l0.motion_reduced == true:
		_l2.reduced_motion = true
	if _l0.glass_grab != null:
		_l2.glass_grab = _l0.glass_grab
	if _l0.crowd_count != null:
		_l2.crowd_count = _l0.crowd_count
	if _l0.crowd_dim != null:
		_l2.crowd_dim = _l0.crowd_dim
	var _l3: Dictionary = _l0.colors
	if _l3.has("page"):
		_l2.background = _l3["page"]
	if _l3.has("card"):
		_l2.panel = _l3["card"]
	if _l3.has("cardLine"):
		_l2.panel_stroke = _l3["cardLine"]
	if _l3.has("ink"):
		_l2.ink = _l3["ink"]
	if _l3.has("heading"):
		_l2.heading = _l3["heading"]
	if _l3.has("muted"):
		_l2.muted = _l3["muted"]
	if _l3.has("accent"):
		_l2.accent = _l3["accent"]
	if _l3.has("accentInk"):
		_l2.accent_ink = _l3["accentInk"]
	if _l3.has("disabledInk"):
		_l2.disabled_ink = _l3["disabledInk"]
	if _l3.has("secondary"):
		_l2.secondary = _l3["secondary"]
	if _l3.has("secondaryInk"):
		_l2.secondary_ink = _l3["secondaryInk"]
	if _l3.has("field"):
		_l2.field = _l3["field"]
		_l2.cell_bg = _l3["field"]
	if _l3.has("fieldInk"):
		_l2.field_ink = _l3["fieldInk"]
	if _l3.has("fieldLine"):
		_l2.field_stroke = _l3["fieldLine"]
		_l2.cell_stroke = _l3["fieldLine"]
	if _l3.has("error"):
		_l2.field_error = _l3["error"]
	if _l3.has("danger"):
		_l2.danger = _l3["danger"]
	if _l3.has("dangerInk"):
		_l2.danger_ink = _l3["dangerInk"]
	if _l3.has("shadow"):
		_l2.panel_shadow = _l3["shadow"]
	if _l3.has("youRow"):
		_l2.you_row = _l3["youRow"]
	if _l3.has("youRowInk"):
		_l2.you_row_ink = _l3["youRowInk"]
	if _l3.has("focusRing"):
		_l2.focus_ring = _l3["focusRing"]
	if _l3.has("pageScrim"):
		_l2.page_scrim = _l3["pageScrim"]
	if _l0.radius != null:
		_l2.panel_radius = _l0.radius
	if _l0.button_radius != null:
		_l2.button_radius = _l0.button_radius
	if _l0.stroke != null:
		_l2.panel_stroke_width = _l0.stroke
	if _l0.shadow_offset != null:
		_l2.shadow_offset = _l0.shadow_offset
	if _l0.gloss != null:
		_l2.gloss = _l0.gloss
	if _l0.floor_phone != null:
		_l2.min_text_phone = _l0.floor_phone
	if _l0.floor_tablet != null:
		_l2.min_text_tablet = _l0.floor_tablet
	if _l0.floor_desktop != null:
		_l2.min_text_desktop = _l0.floor_desktop
	if _l0.upper_headings != null:
		_l2.upper_headings = _l0.upper_headings
	if _l0.text_shadow != null:
		_l2.text_shadow = _l0.text_shadow
		_l2.text_shadow_color = _l0.text_shadow_color if _l0.text_shadow_color != null else Color(0, 0, 0, 0)
		if _l0.text_shadow_offset != null:
			_l2.text_shadow_offset = _l0.text_shadow_offset
	for _l4 in TygaZenTitleTheme.BOLD_KEYS.size():
		var _l5: String = TygaZenTitleTheme.BOLD_KEYS[_l4]
		if _l0.bold.has(_l5):
			_l2.set("bold_" + _l5, _l0.bold[_l5])
	var _l6 := font_for(_l0.display_family)
	if _l6 != null:
		_l2.display = _l6
	var _l7 := font_for(_l0.body_family)
	if _l7 != null:
		_l2.body = _l7
	var _l8 := font_for(_l0.heading_family)
	if _l8 != null:
		_l2.heading_font = _l8
	var _l9 := font_for(_l0.button_family)
	if _l9 != null:
		_l2.button_font = _l9
	return _l2

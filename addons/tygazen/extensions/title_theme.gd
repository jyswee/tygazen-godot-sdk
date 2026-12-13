class_name TygaZenTitleTheme
extends RefCounted

const COLOR_KEYS := ["page", "card", "cardLine", "ink", "heading", "muted", "accent", "accentInk", "secondary",
	"secondaryInk", "field", "fieldInk", "fieldLine", "error", "danger", "dangerInk", "info", "shadow", "youRow", "youRowInk"]
const PALETTE_KEYS := ["root", "branch", "content", "supporter", "dream", "link", "node", "nodeInk", "nodeText"]
const FRAME_KEYS := ["avatarFrame", "profileCard", "panelFrame"]

var colors: Dictionary = {}
var palette: Dictionary = {}
var saucer: Dictionary = {}
var badge: Dictionary = {}
var radius: Variant = null
var button_radius: Variant = null
var stroke: Variant = null
var shadow_offset: Variant = null
var gloss: Variant = null
var display_family := ""
var body_family := ""
var pixel_family := ""
var display_url := ""
var body_url := ""
var floor_phone: Variant = null
var floor_tablet: Variant = null
var floor_desktop: Variant = null
var upper_headings: Variant = null
var text_shadow: Variant = null
var background_kind := ""
var background_image_url := ""
var frames: Dictionary = {}
var raw := ""

func has_chrome() -> bool:
	return not colors.is_empty() or radius != null or button_radius != null or stroke != null or shadow_offset != null \
		or gloss != null

func color(_l0: String) -> Variant:
	return colors.get(_l0)

static func from_body(_l0: Variant) -> TygaZenTitleTheme:
	if _l0 is String:
		_l0 = JSON.parse_string(_l0) if not (_l0 as String).is_empty() else null
	if not (_l0 is Dictionary):
		return null
	return parse(_l0.get("theme"))

static func parse(_l0: Variant) -> TygaZenTitleTheme:
	if _l0 is String:
		_l0 = JSON.parse_string(_l0) if (_l0 as String).strip_edges().begins_with("{") else null
	if not (_l0 is Dictionary):
		return null
	var _l1 := TygaZenTitleTheme.new()
	_l1.raw = JSON.stringify(_l0, "", true)
	_read_colors(_l0.get("colors"), COLOR_KEYS, _l1.colors)

	var _l2: Variant = _l0.get("shape")
	_l1.radius = _num(_l2, "radius", 0, 64)
	var _l3: Variant = _l2.get("buttonRadius") if _l2 is Dictionary else null
	_l1.button_radius = -1.0 if _is_num(_l3) and float(_l3) == -1.0 else _num(_l2, "buttonRadius", 0, 64)
	_l1.stroke = _num(_l2, "stroke", 0, 8)
	_l1.shadow_offset = _num(_l2, "shadowOffset", 0, 16)
	_l1.gloss = _bool(_l2, "gloss")

	var _l4: Variant = _l0.get("type")
	var _l5 := _family(_l4.get("display") if _l4 is Dictionary else null)
	_l1.display_family = _l5[0]
	_l1.display_url = _l5[1]
	var _l6 := _family(_l4.get("body") if _l4 is Dictionary else null)
	_l1.body_family = _l6[0]
	_l1.body_url = _l6[1]
	_l1.pixel_family = _family(_l4.get("pixel") if _l4 is Dictionary else null)[0]
	var _l7: Variant = _l4.get("floors") if _l4 is Dictionary else null
	_l1.floor_phone = _num(_l7, "phone", 12, 32)
	_l1.floor_tablet = _num(_l7, "tablet", 12, 32)
	_l1.floor_desktop = _num(_l7, "desktop", 12, 32)
	_l1.upper_headings = _bool(_l4, "upperHeadings")
	_l1.text_shadow = _bool(_l4, "textShadow")

	var _l8: Variant = _l0.get("background")
	var _l9 := _str(_l8, "kind")
	if _l9 == "saucer" or _l9 == "plain":
		_l1.background_kind = _l9
	elif _l9 == "image":
		var _l10 := _asset(_str(_l8, "imageUrl"))
		if not _l10.is_empty():
			_l1.background_kind = _l9
			_l1.background_image_url = _l10

	var _l11: Variant = _l0.get("wishlist")
	_read_colors(_l11.get("palette") if _l11 is Dictionary else null, PALETTE_KEYS, _l1.palette)
	_read_colors(_l11.get("saucer") if _l11 is Dictionary else null, ["plate", "glow"], _l1.saucer)
	var _l12: Variant = _l0.get("founders")
	_read_colors(_l12.get("badge") if _l12 is Dictionary else null, ["fill", "rim", "ink"], _l1.badge)
	var _l13: Variant = _l0.get("builder")
	var _l14: Variant = _l13.get("frames") if _l13 is Dictionary else null
	if _l14 is Dictionary:
		for _l15 in FRAME_KEYS:
			var _l16: Variant = _l14.get(_l15)
			if _l16 is Dictionary and not _asset(_str(_l16, "url")).is_empty():
				_l1.frames[_l15] = _l16

	var _l17 := _l1.has_chrome() or not _l1.display_family.is_empty() or not _l1.body_family.is_empty() \
		or not _l1.pixel_family.is_empty() or _l1.floor_phone != null or _l1.floor_tablet != null or _l1.floor_desktop != null \
		or _l1.upper_headings != null or _l1.text_shadow != null or not _l1.background_kind.is_empty() or not _l1.palette.is_empty() \
		or not _l1.saucer.is_empty() or not _l1.badge.is_empty() or not _l1.frames.is_empty()
	return _l1 if _l17 else null

static func parse_color(_l0: Variant) -> Variant:
	if not (_l0 is String):
		return null
	var _l1 := RegEx.create_from_string("^#(?:[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$")
	return Color.html(_l0) if _l1.search(_l0) != null else null

static func _read_colors(_l0: Variant, _l1: Array, _l2: Dictionary) -> void:
	if not (_l0 is Dictionary):
		return
	for _l3 in _l1:
		var _l4: Variant = parse_color(_l0.get(_l3))
		if _l4 != null:
			_l2[_l3] = _l4

static func _str(_l0: Variant, _l1: String) -> String:
	if not (_l0 is Dictionary):
		return ""
	var _l2: Variant = _l0.get(_l1)
	return _l2 if _l2 is String else ""

static func _is_num(_l0: Variant) -> bool:
	return typeof(_l0) == TYPE_FLOAT or typeof(_l0) == TYPE_INT

static func _num(_l0: Variant, _l1: String, _l2: float, _l3: float) -> Variant:
	if not (_l0 is Dictionary):
		return null
	var _l4: Variant = _l0.get(_l1)
	if not _is_num(_l4):
		return null
	var _l5 := float(_l4)
	if is_nan(_l5) or _l5 < _l2 or _l5 > _l3:
		return null
	return _l5

static func _bool(_l0: Variant, _l1: String) -> Variant:
	if not (_l0 is Dictionary):
		return null
	var _l2: Variant = _l0.get(_l1)
	return _l2 if _l2 is bool else null

static func _family(_l0: Variant) -> Array:
	var _l1 := _str(_l0, "family").strip_edges()
	if _l1.is_empty() or RegEx.create_from_string("^[A-Za-z0-9][A-Za-z0-9 _-]{0,59}$").search(_l1) == null:
		return ["", ""]
	return [_l1, _asset(_str(_l0, "url"))]

static func _asset(_l0: String) -> String:
	if _l0.is_empty() or _l0.length() > 512 or _l0.contains(".."):
		return ""
	var _l1 := RegEx.create_from_string("^https://prodmedia\\.tyga\\.host/public/[A-Za-z0-9._~/-]+$")
	return _l0 if _l1.search(_l0) != null else ""

class_name TygaZenThemeSlot
extends Resource

@export var texture: Texture2D
@export var selected: Texture2D
@export var border_left := 0
@export var border_top := 0
@export var border_right := 0
@export var border_bottom := 0
var border: Variant:
	get:
		return {"left": border_left, "top": border_top, "right": border_right, "bottom": border_bottom}
	set(v):
		if v == null:
			border_left = 0
			border_top = 0
			border_right = 0
			border_bottom = 0
			return
		border_left = int(v.get("left"))
		border_top = int(v.get("top"))
		border_right = int(v.get("right"))
		border_bottom = int(v.get("bottom"))
@export var cover := false
@export var inner_window := Rect2(0, 0, 1, 1)

static func is_set(_l0: TygaZenThemeSlot) -> bool:
	return _l0 != null and _l0.texture != null

func is_sliced() -> bool:
	return border_left + border_top + border_right + border_bottom > 0

func for_state(_l0: bool) -> Texture2D:
	return selected if _l0 and selected != null else texture

static func apply(_l0: Control, _l1: TygaZenThemeSlot, _l2: bool, _l3: Array = ["panel"]) -> bool:
	if not is_set(_l1):
		return false
	var _l4 := _l1.for_state(_l2)
	var _l5 := StyleBoxTexture.new()
	if _l1.cover and not _l1.is_sliced():
		_l5.texture = null
		var _l6 := TextureRect.new()
		_l6.name = "SlotArt"
		_l6.texture = _l4
		_l6.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l6.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_l6.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_l6.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_l6.show_behind_parent = true
		_l0.clip_contents = true
		_l0.add_child(_l6)
		_l0.move_child(_l6, 0)
	else:
		_l5.texture = _l4
		_l5.texture_margin_left = _l1.border_left
		_l5.texture_margin_top = _l1.border_top
		_l5.texture_margin_right = _l1.border_right
		_l5.texture_margin_bottom = _l1.border_bottom
	for _l7 in _l3:
		_l0.add_theme_stylebox_override(_l7, _l5)
	return true

static func window(_l0: Texture2D, _l1: Rect2) -> TextureRect:
	var _l2 := TextureRect.new()
	_l2.name = "Face"
	_l2.texture = _l0
	_l2.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_l2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_l2.anchor_left = _l1.position.x
	_l2.anchor_top = _l1.position.y
	_l2.anchor_right = _l1.position.x + _l1.size.x
	_l2.anchor_bottom = _l1.position.y + _l1.size.y
	_l2.offset_left = 0
	_l2.offset_top = 0
	_l2.offset_right = 0
	_l2.offset_bottom = 0
	return _l2

class_name TygaZenTitleGlyphs
extends Control

const TOP := Color(0xF4 / 255.0, 0xFF / 255.0, 0x6B / 255.0)
const MID := Color(0x7F / 255.0, 0xE2 / 255.0, 0x3A / 255.0)
const FOOT := Color(0x2F / 255.0, 0xAE / 255.0, 0x4A / 255.0)
const MID_AT := 0.55
const EDGE := Color(0x0D / 255.0, 0x3B / 255.0, 0x2A / 255.0)
const DROP := Color(0x0A / 255.0, 0x1F / 255.0, 0x5C / 255.0)
const EDGE_SHARE := 8.0 / 150.0
const DROP_SHARE := 12.0 / 150.0
const STAGGER_MS := 65.0
const POP_MS := 260.0
const OVERLAY_NAME := "tz-title-glyphs"
const LAYER_NAME := "tz-title-glyph"
const META := "tz_title_glyphs"

var heading: Label
var _text := ""
var _width := -1.0
var _layers: Array = []
var pop_at := -1.0

static func at(_l0: float) -> Color:
	_l0 = clampf(_l0, 0.0, 1.0)
	return TOP.lerp(MID, _l0 / MID_AT) if _l0 <= MID_AT else MID.lerp(FOOT, (_l0 - MID_AT) / (1.0 - MID_AT))

static func pop_scale(_l0: float) -> float:
	if _l0 <= 0.0:
		return 0.0
	var _l1 := clampf(_l0 / POP_MS, 0.0, 1.0)
	var _l2 := 1.0 - pow(1.0 - _l1, 3.0)
	return 1.0 if _l1 >= 1.0 else _l2 * (1.0 + 0.22 * sin(PI * _l1))

static func pop_ms(_l0: int) -> float:
	return maxi(0, _l0 - 1) * STAGGER_MS + POP_MS

static func of(_l0: Label) -> TygaZenTitleGlyphs:
	if _l0 == null or not _l0.has_meta(META):
		return null
	var _l1 = _l0.get_meta(META)
	return _l1 if is_instance_valid(_l1) else null

static func attach(_l0: Label) -> TygaZenTitleGlyphs:
	var _l1 := of(_l0)
	if _l1 != null:
		return _l1
	_l1 = TygaZenTitleGlyphs.new()
	_l1.heading = _l0
	_l0.set_meta(META, _l1)
	_l0.self_modulate.a = 0.0
	if _l0.is_inside_tree():
		_l1._mirror()
	else:
		_l0.tree_entered.connect(_l1._mirror, CONNECT_ONE_SHOT)
	_l0.resized.connect(_l1._mirror)
	return _l1

func _init() -> void:
	name = OVERLAY_NAME
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE

func pop(_l0: float) -> void:
	pop_at = _l0
	_apply_pop()

func popping() -> bool:
	return pop_at >= 0.0 and TygaZenMotion.now_ms() - pop_at < pop_ms(_layers.size())

func _process(_l0: float) -> void:
	if heading != null and is_instance_valid(heading) and (heading.text != _text or not is_equal_approx(heading.size.x, _width)):
		_build()
	if pop_at >= 0.0:
		_apply_pop()

func _apply_pop() -> void:
	var _l0 := TygaZenMotion.now_ms() - pop_at if pop_at >= 0.0 else INF
	var _l1 := _l0 >= pop_ms(_layers.size())
	for _l2 in _layers.size():
		var _l3: Control = _layers[_l2]
		var _l4 := 1.0 if _l1 else pop_scale(_l0 - _l2 * STAGGER_MS)
		_l3.pivot_offset = _l3.size * 0.5
		_l3.scale = Vector2(_l4, _l4)

func _mirror() -> void:
	var _l0 := heading
	if _l0 == null or not is_instance_valid(_l0):
		return
	if get_parent() != _l0:
		if get_parent() != null:
			get_parent().remove_child(self)
		_l0.add_child(self, false, Node.INTERNAL_MODE_BACK)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if _l0.text != _text or not is_equal_approx(_l0.size.x, _width):
		_build()

func _font_and_size() -> Array:
	var _l0 := heading.label_settings
	var _l1: Font = _l0.font if _l0 != null and _l0.font != null else heading.get_theme_font("font")
	var _l2: int = _l0.font_size if _l0 != null else heading.get_theme_font_size("font_size")
	return [_l1, _l2]

func glyphs() -> Array:
	var _l0 := []
	if heading == null or heading.text.is_empty():
		return _l0
	var _l1 := _font_and_size()
	var _l2: Font = _l1[0]
	var _l3: int = _l1[1]
	var _l4 := TextServerManager.get_primary_interface()
	var _l5 := TextParagraph.new()
	_l5.width = heading.size.x if heading.autowrap_mode != TextServer.AUTOWRAP_OFF else -1.0
	_l5.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
	_l5.alignment = heading.horizontal_alignment
	_l5.add_string(heading.text, _l2, _l3)
	var _l6: float = heading.label_settings.line_spacing if heading.label_settings != null else 0.0
	var _l7 := 0.0
	for _l8 in _l5.get_line_count():
		_l7 += _l5.get_line_size(_l8).y + (_l6 if _l8 > 0 else 0.0)
	var _l9 := 0.0
	match heading.vertical_alignment:
		VERTICAL_ALIGNMENT_CENTER:
			_l9 = (heading.size.y - _l7) * 0.5
		VERTICAL_ALIGNMENT_BOTTOM:
			_l9 = heading.size.y - _l7
	for _l8 in _l5.get_line_count():
		var _l10 := _l5.get_line_width(_l8)
		var _l11 := 0.0
		match heading.horizontal_alignment:
			HORIZONTAL_ALIGNMENT_CENTER:
				_l11 = (heading.size.x - _l10) * 0.5
			HORIZONTAL_ALIGNMENT_RIGHT:
				_l11 = heading.size.x - _l10
		var _l12 := _l5.get_line_ascent(_l8)
		var _l13 := Vector2(_l11, _l9 + _l12)
		for g in _l4.shaped_text_get_glyphs(_l5.get_line_rid(_l8)):
			var _l14: int = g["index"]
			var _l15: RID = g["font_rid"]
			var _l16: float = g["advance"]
			var _l17: Vector2 = _l13 + g["offset"]
			if _l14 != 0 and _l15.is_valid():
				var _l18 := _l4.font_get_glyph_size(_l15, Vector2i(_l3, 0), _l14)
				var _l19 := _l4.font_get_glyph_offset(_l15, Vector2i(_l3, 0), _l14)
				if _l18.x > 0.0 and _l18.y > 0.0:
					_l0.append({"rect": Rect2(_l17 + _l19, _l18), "font_rid": _l15, "index": _l14, "pos": _l17, "size": _l3})
			_l13.x += _l16
		_l9 += _l5.get_line_size(_l8).y + _l6
	return _l0

func _build() -> void:
	_text = heading.text
	_width = heading.size.x
	for _l0 in get_children():
		_l0.queue_free()
		remove_child(_l0)
	_layers.clear()
	for g in glyphs():
		var _l1 := _Glyph.new()
		_l1.name = LAYER_NAME
		_l1.g = g
		var pad: float = ceilf(g["size"] * (EDGE_SHARE + DROP_SHARE)) + 2.0
		_l1.pad = pad
		_l1.position = g["rect"].position - Vector2(pad, pad)
		_l1.size = g["rect"].size + Vector2(pad, pad) * 2.0
		add_child(_l1)
		var _l2 := _Face.new()
		_l2.g = g
		_l2.pad = pad
		_l2.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_l2.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
		_l1.add_child(_l2)
		var _l3 := TextureRect.new()
		_l3.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_l3.texture = _gradient()
		_l3.stretch_mode = TextureRect.STRETCH_SCALE
		_l3.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_l3.position = Vector2(pad, pad)
		_l3.size = g["rect"].size
		_l2.add_child(_l3)
		_layers.append(_l1)
	_apply_pop()

static var _grad: GradientTexture2D

static func _gradient() -> GradientTexture2D:
	if _grad == null:
		var _l0 := Gradient.new()
		_l0.offsets = PackedFloat32Array([0.0, MID_AT, 1.0])
		_l0.colors = PackedColorArray([TOP, MID, FOOT])
		_grad = GradientTexture2D.new()
		_grad.gradient = _l0
		_grad.fill_from = Vector2(0, 0)
		_grad.fill_to = Vector2(0, 1)
		_grad.width = 4
		_grad.height = 64
	return _grad

func layers() -> Array:
	return _layers

class _Glyph:
	extends Control
	var g: Dictionary
	var pad := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var _l0 := TextServerManager.get_primary_interface()
		var _l1: int = g["size"]
		var _l2: Vector2 = g["pos"] - g["rect"].position + Vector2(pad, pad)
		var _l3 := maxi(1, roundi(_l1 * TygaZenTitleGlyphs.EDGE_SHARE))
		var _l4 := Vector2(0, maxf(1.0, roundf(_l1 * TygaZenTitleGlyphs.DROP_SHARE)))
		_l0.font_draw_glyph_outline(g["font_rid"], get_canvas_item(), _l1, _l3, _l2 + _l4, g["index"], TygaZenTitleGlyphs.DROP)
		_l0.font_draw_glyph(g["font_rid"], get_canvas_item(), _l1, _l2 + _l4, g["index"], TygaZenTitleGlyphs.DROP)
		_l0.font_draw_glyph_outline(g["font_rid"], get_canvas_item(), _l1, _l3, _l2, g["index"], TygaZenTitleGlyphs.EDGE)

class _Face:
	extends Control
	var g: Dictionary
	var pad := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var _l0 := TextServerManager.get_primary_interface()
		var _l1: Vector2 = g["pos"] - g["rect"].position + Vector2(pad, pad)
		_l0.font_draw_glyph(g["font_rid"], get_canvas_item(), g["size"], _l1, g["index"], Color.WHITE)

static func treat(_l0: Label, _l1: TygaZenTheme, _l2: float) -> void:
	if _l0 == null or _l1 == null:
		return
	var _l3: Font = _l1.heading_font if _l1.heading_font != null else TygaZenTheme.default_title_font()
	if _l3 == null:
		return
	if _l0.label_settings != null:
		var _l4 := _l0.label_settings.duplicate() as LabelSettings
		_l4.font = _l3
		_l4.font_size = roundi(_l2)
		_l4.line_spacing = TygaZenTheme.line_height(TygaZenTheme.TypeRole.HEADING) * _l4.font_size - _l3.get_height(_l4.font_size)
		_l4.font_color = MID
		_l4.outline_size = 0
		_l4.shadow_size = 0
		_l4.shadow_color = Color(0, 0, 0, 0)
		_l0.label_settings = _l4
	else:
		_l0.add_theme_font_override("font", _l3)
		_l0.add_theme_font_size_override("font_size", roundi(_l2))
		_l0.add_theme_color_override("font_color", MID)
		_l0.add_theme_constant_override("outline_size", 0)
		_l0.add_theme_constant_override("shadow_offset_y", 0)
		_l0.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	_l0.set_meta(LOOK_META, true)
	attach(_l0)

const LOOK_META := "tz_title_look"

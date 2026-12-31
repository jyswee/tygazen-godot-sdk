class_name TygaZenVectorIcons
extends Control

const ICON_GROUP := "tz-vector-icon"
enum Kind { CHEVRON_DOWN, CHEVRON_UP, CHEVRON_RIGHT, CHEVRON_LEFT, CROSS, PENCIL }

var kind := Kind.CROSS
var ink := Color.WHITE

static func make(_l0: int, _l1: float, _l2: Color, _l3 := "") -> TygaZenVectorIcons:
	var _l4 := TygaZenVectorIcons.new()
	_l4.kind = _l0
	_l4.ink = _l2
	if not _l3.is_empty():
		_l4.name = _l3
	_l4.add_to_group(ICON_GROUP)
	_l4.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l4.focus_mode = Control.FOCUS_NONE
	_l4.custom_minimum_size = Vector2(_l1, _l1)
	_l4.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_l4.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return _l4

static func chevron(_l0: int, _l1: float, _l2: Color, _l3 := "") -> TygaZenVectorIcons:
	return make(_l0, _l1, _l2, _l3)

static func cross(_l0: float, _l1: Color, _l2 := "") -> TygaZenVectorIcons:
	return make(Kind.CROSS, _l0, _l1, _l2)

static func pencil(_l0: float, _l1: Color, _l2 := "") -> TygaZenVectorIcons:
	return make(Kind.PENCIL, _l0, _l1, _l2)

func set_ink(_l0: Color) -> void:
	ink = _l0
	queue_redraw()

func _draw() -> void:
	var _l0 := minf(size.x, size.y)
	if _l0 <= 0.0:
		return
	var _l1 := Vector2((size.x - _l0) * 0.5, (size.y - _l0) * 0.5)
	var _l2 := func(x: float, _l3: float) -> Vector2: return _l1 + Vector2(x * _l0, _l3 * _l0)
	var _l4 := maxf(1.5, _l0 / 9.0)
	match kind:
		Kind.CHEVRON_DOWN:
			draw_polyline(PackedVector2Array([_l2.call(0.2, 0.36), _l2.call(0.5, 0.66), _l2.call(0.8, 0.36)]), ink, _l4, true)
		Kind.CHEVRON_UP:
			draw_polyline(PackedVector2Array([_l2.call(0.2, 0.64), _l2.call(0.5, 0.34), _l2.call(0.8, 0.64)]), ink, _l4, true)
		Kind.CHEVRON_RIGHT:
			draw_polyline(PackedVector2Array([_l2.call(0.36, 0.2), _l2.call(0.66, 0.5), _l2.call(0.36, 0.8)]), ink, _l4, true)
		Kind.CHEVRON_LEFT:
			draw_polyline(PackedVector2Array([_l2.call(0.64, 0.2), _l2.call(0.34, 0.5), _l2.call(0.64, 0.8)]), ink, _l4, true)
		Kind.CROSS:
			draw_line(_l2.call(0.22, 0.22), _l2.call(0.78, 0.78), ink, _l4, true)
			draw_line(_l2.call(0.78, 0.22), _l2.call(0.22, 0.78), ink, _l4, true)
		Kind.PENCIL:
			var _l5 := maxf(1.5, _l0 / 11.0)
			draw_polyline(PackedVector2Array([_l2.call(0.68, 0.14), _l2.call(0.86, 0.32), _l2.call(0.36, 0.82), _l2.call(0.18, 0.64), _l2.call(0.68, 0.14)]), ink, _l5, true)
			draw_line(_l2.call(0.58, 0.24), _l2.call(0.76, 0.42), ink, _l5, true)
			draw_colored_polygon(PackedVector2Array([_l2.call(0.18, 0.64), _l2.call(0.36, 0.82), _l2.call(0.12, 0.88)]), ink)

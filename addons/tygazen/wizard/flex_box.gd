class_name TygaZenFlexBox
extends Container

enum Justify { START, CENTER, END }
enum Align { STRETCH, START, CENTER, END }

@export var row := false:
	set(v):
		if row == v:
			return
		row = v
		update_minimum_size()
		queue_sort()
@export var justify := Justify.START
@export var align_items := Align.STRETCH

static func make(_l0: bool = false, _l1: String = "") -> TygaZenFlexBox:
	var _l2 := TygaZenFlexBox.new()
	_l2.row = _l0
	if not _l1.is_empty():
		_l2.name = _l1
	_l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return _l2

static func margins(c: Control, _l0: float, _l1: float = 0.0, _l2: float = 0.0, _l3: float = 0.0) -> Control:
	c.set_meta("fx_m", Vector4(_l0, _l1, _l2, _l3))
	return c

static func margin_top(c: Control, _l0: float) -> Control:
	var _l1 := _m(c)
	_l1.x = _l0
	c.set_meta("fx_m", _l1)
	return c

static func margin_bottom(c: Control, _l0: float) -> Control:
	var _l1 := _m(c)
	_l1.y = _l0
	c.set_meta("fx_m", _l1)
	return c

static func margin_right(c: Control, _l0: float) -> Control:
	var _l1 := _m(c)
	_l1.w = _l0
	c.set_meta("fx_m", _l1)
	return c

static func grow(c: Control, _l0: float = 1.0, _l1: bool = true) -> Control:
	c.set_meta("fx_grow", _l0)
	c.set_meta("fx_basis0", _l1)
	return c

static func max_main(c: Control, _l0: float) -> Control:
	c.set_meta("fx_max", _l0)
	return c

static func pref_main(c: Control, _l0: float) -> Control:
	c.set_meta("fx_pref", _l0)
	return c

static func fixed(c: Control, _l0: float) -> Control:
	c.set_meta("fx_fixed", _l0)
	return c

static func align(c: Control, _l0: int) -> Control:
	c.set_meta("fx_align", _l0)
	return c

static func auto_before(c: Control, _l0: bool = true) -> Control:
	c.set_meta("fx_auto", _l0)
	return c

static func _m(c: Control) -> Vector4:
	return c.get_meta("fx_m", Vector4.ZERO)

func _kids() -> Array[Control]:
	var _l0: Array[Control] = []
	for c in get_children():
		if c is Control and c.visible and not c.top_level:
			_l0.append(c)
	return _l0

func _main(_l0: Vector2) -> float:
	return _l0.x if row else _l0.y

func _cross(_l0: Vector2) -> float:
	return _l0.y if row else _l0.x

func _vec(_l0: float, _l1: float) -> Vector2:
	return Vector2(_l0, _l1) if row else Vector2(_l1, _l0)

func _child_min_main(c: Control) -> float:
	if c.has_meta("fx_fixed"):
		return c.get_meta("fx_fixed")
	return _main(c.get_combined_minimum_size())

func _child_pref_main(c: Control) -> float:
	if c.has_meta("fx_fixed"):
		return c.get_meta("fx_fixed")
	var _l0 := _main(c.get_combined_minimum_size())
	if c.has_meta("fx_pref"):
		return maxf(_l0, c.get_meta("fx_pref"))
	if c is TygaZenFlexBox and (c as TygaZenFlexBox).row == row:
		var _l1 := 0.0
		for _l2 in (c as TygaZenFlexBox)._kids():
			var _l3 := _m(_l2)
			_l1 += (c as TygaZenFlexBox)._child_pref_main(_l2) + (_l3.z + _l3.w if row else _l3.x + _l3.y)
		return maxf(_l0, _l1)
	return _l0

func _get_minimum_size() -> Vector2:
	var _l0 := 0.0
	var _l1 := 0.0
	for c in _kids():
		var _l2 := _m(c)
		var _l3 := Vector2(_l2.z + _l2.w, _l2.x + _l2.y)
		var _l4 := c.get_combined_minimum_size()
		var _l5 := _child_min_main(c)
		_l0 += _l5 + _main(_l3)
		_l1 = maxf(_l1, _cross(_l4) + _cross(_l3))
	return _vec(_l0, _l1)

func _notification(_l0: int) -> void:
	if _l0 == NOTIFICATION_SORT_CHILDREN:
		_sort()

func _sort() -> void:
	var _l0 := _kids()
	if _l0.is_empty():
		return
	var _l1 := _main(size)
	var _l2 := _cross(size)
	var _l3 := {}
	for c in _l0:
		var _l4 := _m(c)
		var _l5 := Vector2(_l4.z + _l4.w, _l4.x + _l4.y)
		var _l6: int = c.get_meta("fx_align", align_items)
		var _l7 := _l2 - _cross(_l5)
		if _l6 != Align.STRETCH:
			_l7 = minf(_l7, _cross(c.get_combined_minimum_size()))
		_l3[c] = maxf(_l7, 0.0)
		if row:
			c.size = Vector2(c.size.x, _l3[c])
		else:
			c.size = Vector2(_l3[c], c.size.y)
	var _l8 := {}
	var _l9 := {}
	var _l10 := 0.0
	var _l11 := 0.0
	for c in _l0:
		var _l4 := _m(c)
		var _l12 := _child_min_main(c)
		_l8[c] = _l12
		var _l13 := _child_pref_main(c)
		var _l14: float = c.get_meta("fx_grow", 0.0)
		if _l14 > 0.0 and c.get_meta("fx_basis0", true):
			_l13 = 0.0
		_l9[c] = _l13
		_l10 += _l13 + (_l4.x + _l4.y if not row else _l4.z + _l4.w)
		_l11 += _l14
	var _l15 := _l1 - _l10
	var _l16 := _l0.filter(func(c: Control) -> bool: return c.get_meta("fx_grow", 0.0) > 0.0)
	for _l17 in 4:
		if _l15 <= 0.001 or _l16.is_empty():
			break
		var _l18 := 0.0
		for c in _l16:
			_l18 += c.get_meta("fx_grow", 0.0)
		var _l19 := 0.0
		var _l20: Array = []
		for c in _l16:
			var _l21: float = _l15 * c.get_meta("fx_grow", 0.0) / _l18
			var _l22: float = _l9[c] + _l21
			var _l23: float = c.get_meta("fx_max", INF)
			if _l22 > _l23:
				_l22 = maxf(_l23, _l8[c])
			else:
				_l20.append(c)
			_l19 += _l22 - _l9[c]
			_l9[c] = _l22
		_l15 -= _l19
		_l16 = _l20
	for c in _l0:
		if _l9[c] < _l8[c]:
			_l15 -= _l8[c] - _l9[c]
			_l9[c] = _l8[c]
	if _l15 < -0.001:
		var _l24 := 0.0
		for c in _l0:
			_l24 += _l9[c] - _l8[c]
		if _l24 > 0.0:
			var _l25 := minf(1.0, -_l15 / _l24)
			for c in _l0:
				var _l26: float = (_l9[c] - _l8[c]) * _l25
				_l9[c] -= _l26
				_l15 += _l26
	var _l27 := 0.0
	var _l28: Control = null
	for c in _l0:
		if c.get_meta("fx_auto", false):
			_l28 = c
			break
	if _l15 > 0.0 and _l28 == null:
		if justify == Justify.CENTER:
			_l27 = floorf(_l15 * 0.5)
		elif justify == Justify.END:
			_l27 = _l15
	var _l29 := _l27
	for c in _l0:
		var _l4 := _m(c)
		var _l30 := _l4.x if not row else _l4.z
		var _l31 := _l4.y if not row else _l4.w
		if c == _l28 and _l15 > 0.0:
			_l29 += _l15
		_l29 += _l30
		var _l6: int = c.get_meta("fx_align", align_items)
		var _l7: float = _l3[c]
		var _l32 := (_l4.z if not row else _l4.x)
		var _l33 := _l2 - (_l4.z + _l4.w if not row else _l4.x + _l4.y)
		if _l6 == Align.CENTER:
			_l32 += floorf((_l33 - _l7) * 0.5)
		elif _l6 == Align.END:
			_l32 += _l33 - _l7
		var _l34 := Rect2(_vec(_l29, _l32), _vec(_l9[c], _l7))
		fit_child_in_rect(c, _l34)
		_l29 += _l9[c] + _l31

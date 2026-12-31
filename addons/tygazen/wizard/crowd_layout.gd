class_name TygaZenCrowdLayout
extends RefCounted

const FILL_TRIES := 1200
const EDGE_FACES := 2
const GRID := 16
const STEP_MS := 75
const STAGGER_MS := 900
const LAYOUT_SEED := 1013
const ORDER_SEED := 7
const TRIES := 60
const STEPS := [1, 2, 4, 8, 16]
const DESKTOP_WIDTH := 900.0
const CUT_TOLERANCE := 2
const CUT_MIN_BORDER := 16
const ART_GRID_FIT := 0.96
const U32 := 0xFFFFFFFF

class Tile:
	var x := 0
	var y := 0
	var size := 0
	var born := 0
	var phase := 0.0
	var face := 0

	func _init(_l0 := 0, _l1 := 0, _l2 := 0) -> void:
		x = _l0
		y = _l1
		size = _l2

class Rng:
	var a := 0

	func _init(_l0: int) -> void:
		a = _l0 & U32

	static func _mul(x: int, y: int) -> int:
		return ((x * (y & 0xFFFF)) + (((x * (y >> 16)) & 0xFFFF) << 16)) & U32

	func next() -> float:
		a = (a + 0x6D2B79F5) & U32
		var _l0 := a
		_l0 = _mul(_l0 ^ (_l0 >> 15), _l0 | 1)
		_l0 = (_l0 ^ ((_l0 + _mul(_l0 ^ (_l0 >> 7), _l0 | 61)) & U32)) & U32
		return float((_l0 ^ (_l0 >> 14)) & U32) / 4294967296.0

static func js_round(_l0: float) -> int:
	return int(floor(_l0 + 0.5))

static func base_of(_l0: float, _l1: float) -> float:
	return minf(_l0, _l1 * 1.4)

static func gap_of(_l0: float, _l1: float) -> int:
	return maxi(6, maxi(2, js_round(base_of(_l0, _l1) / 200.0)) * 2)

static func tiers(_l0: float, _l1: float, _l2 := 1.0) -> Array:
	var _l3 := base_of(_l0, _l1)
	var _l4: Array = [[3, 0.24], [6, 0.15], [12, 0.09], [26, 0.05]] if _l0 >= DESKTOP_WIDTH else \
		[[2, 0.46], [4, 0.28], [8, 0.17], [18, 0.10]]
	var _l5 := clampf(_l2, 0.0, 1.0)
	var _l6 := []
	for _l7 in _l4:
		_l6.append([js_round(_l7[0] * _l5), maxi(GRID * 2, js_round(_l7[1] * _l3 / GRID) * GRID)])
	return _l6

static func _clear(x: int, y: int, size: int, _l0: int, _l1: Tile) -> bool:
	return x + size + _l0 <= _l1.x or _l1.x + _l1.size + _l0 <= x or y + size + _l0 <= _l1.y or _l1.y + _l1.size + _l0 <= y

static func layout(_l0: float, _l1: float, _l2: int, _l3 := 1.0, _l4 := false, _l5 := Vector2.ZERO,
		edge_vertical := true, circle := Vector3.ZERO) -> Array:
	var _l6 := Rng.new(LAYOUT_SEED)
	var _l7 := gap_of(_l0, _l1)
	var _l8: Array = []
	if _l0 <= 0.0 or _l1 <= 0.0:
		return _l8
	var _l9: Array = tiers(_l0, _l1, _l3)
	if _l5.y > 0.0 and _l9.size() > 1:
		var _l10: int = _l9[1][1]
		var _l11 := _l1 if edge_vertical else _l0
		for _l12 in EDGE_FACES:
			for _l13 in TRIES:
				var _l14 := js_round(_l5.x - _l10 * (0.35 + 0.3 * _l6.next()))
				var _l15 := js_round(_l11 * _l12 / EDGE_FACES + _l6.next() * (_l11 / EDGE_FACES - _l10))
				var x := _l14 if edge_vertical else _l15
				var y := _l15 if edge_vertical else _l14
				var _l16 := true
				for _l17 in _l8:
					if not _clear(x, y, _l10, _l7, _l17):
						_l16 = false
						break
				if _l16:
					_l8.append(Tile.new(x, y, _l10))
					break
	const ENDLESS := 1 << 62
	if _l4 and _l9.size() > 0:
		_l9.append([ENDLESS, _l9[-1][1]])
		if _l9[-2][1] > GRID * 2:
			_l9.append([ENDLESS, GRID * 2])
	for _l18 in _l9:
		var _l19: int = _l18[0]
		var size: int = _l18[1]
		var _l12 := 0
		while _l12 < _l19:
			var _l20 := false
			var _l21 := FILL_TRIES if _l19 == ENDLESS else TRIES
			for _l13 in _l21:
				var x := js_round(_l6.next() * (_l0 - size * 0.6) - size * 0.2)
				var y := js_round(_l6.next() * (_l1 - size * 0.6) - size * 0.2)
				var _l22 := true
				for _l17 in _l8:
					if not _clear(x, y, size, _l7, _l17):
						_l22 = false
						break
				if _l22 and circle.z > 0.0:
					var _l23 := clampf(circle.x, x, x + size) - circle.x
					var _l24 := clampf(circle.y, y, y + size) - circle.y
					if _l23 * _l23 + _l24 * _l24 < (circle.z + _l7) * (circle.z + _l7):
						_l22 = false
				if _l22:
					_l8.append(Tile.new(x, y, size))
					_l20 = true
					break
			if not _l20 and _l19 == ENDLESS:
				break
			_l12 += 1
	var _l25 := Rng.new(ORDER_SEED)
	for i in _l8.size():
		var _l26: Tile = _l8[i]
		_l26.born = js_round(_l25.next() * STAGGER_MS)
		_l26.phase = _l25.next() * 6.28
		_l26.face = i % _l2 if _l2 > 0 else 0
	var _l27 := range(_l8.size())
	_l27.sort_custom(func(a: int, _l28: int) -> bool:
		var _l29: int = _l8[a].size
		var _l30: int = _l8[_l28].size
		return _l29 > _l30 if _l29 != _l30 else a < _l28)
	var _l31 := []
	for i in _l27:
		_l31.append(_l8[i])
	return _l31

static func order_from(_l0: Array, _l1: Vector2) -> void:
	var _l2 := range(_l0.size())
	var _l3 := func(i: int) -> float:
		var _l4: Tile = _l0[i]
		return (Vector2(_l4.x + _l4.size * 0.5, _l4.y + _l4.size * 0.5) - _l1).length_squared()
	_l2.sort_custom(func(a: int, _l5: int) -> bool:
		var _l6: float = _l3.call(a)
		var _l7: float = _l3.call(_l5)
		return _l6 < _l7 if _l6 != _l7 else a < _l5)
	for _l8 in _l2.size():
		_l0[_l2[_l8]].born = js_round(float(STAGGER_MS) * _l8 / maxi(1, _l2.size() - 1))

static func frame(_l0: Tile, _l1: int, _l2: float, _l3: bool, _l4: float) -> Array:
	var _l5 := INF if _l3 else _l2 - _l0.born
	if _l5 < 0.0:
		return [-1, 0.0]
	var _l6: int = STEPS.size() - 1 if _l5 >= STEP_MS * (STEPS.size() - 1) else int(floor(_l5 / STEP_MS))
	var _l7 := minf(1.0, 0.25 + _l5 / (STEP_MS * 3.0))
	return [_l6, _l7 * depth(_l0.size, _l1) * (1.0 - clampf(_l4, 0.0, 1.0))]

static func depth(size: int, _l0: int) -> float:
	return 0.5 + 0.5 * size / _l0 if _l0 > 0 else 1.0

static func settled_ms(_l0: Array) -> float:
	var _l1 := 0
	for _l2 in _l0:
		_l1 = maxi(_l1, _l2.born)
	return _l1 + STEP_MS * (STEPS.size() - 1)

const POP_MS := 180.0
const POP_OVER := 1.02
const POP_RISE := 0.7

static func pop_scale(_l0: float) -> float:
	if _l0 <= 0.0:
		return 0.0
	var _l1 := clampf(_l0 / POP_MS, 0.0, 1.0)
	if _l1 < POP_RISE:
		var _l2 := _l1 / POP_RISE
		return POP_OVER * (1.0 - (1.0 - _l2) * (1.0 - _l2))
	return POP_OVER - (POP_OVER - 1.0) * ((_l1 - POP_RISE) / (1.0 - POP_RISE))

static func pop_settled_ms(_l0: Array) -> float:
	var _l1 := 0
	for _l2 in _l0:
		_l1 = maxi(_l1, _l2.born)
	return _l1 + POP_MS

static func _near(a: Color, _l0: Color) -> bool:
	return absi(a.r8 - _l0.r8) <= CUT_TOLERANCE and absi(a.g8 - _l0.g8) <= CUT_TOLERANCE and \
		absi(a.b8 - _l0.b8) <= CUT_TOLERANCE and absi(a.a8 - _l0.a8) <= CUT_TOLERANCE

static func cut_background(_l0: Array) -> int:
	var _l1 := int(round(sqrt(_l0.size())))
	if _l1 < 2 or _l1 * _l1 != _l0.size():
		return 0
	var _l2 := []
	for _l3 in _l0:
		_l2.append(Color8(_l3.r8, _l3.g8, _l3.b8, _l3.a8))
	var _l4 := []
	for i in _l1:
		_l4.append(i)
		_l4.append((_l1 - 1) * _l1 + i)
	for i in range(1, _l1 - 1):
		_l4.append(i * _l1)
		_l4.append(i * _l1 + _l1 - 1)
	var _l5 := {}
	var _l6 := 0
	var _l7 := Color(0, 0, 0, 0)
	for i in _l4:
		var _l3: Color = _l2[i]
		var _l8 := _l3.to_rgba32()
		_l5[_l8] = int(_l5.get(_l8, 0)) + 1
		if _l5[_l8] > _l6:
			_l6 = _l5[_l8]
			_l7 = _l3
	if _l6 < CUT_MIN_BORDER or _l7.a8 <= 8:
		return 0
	var _l9 := []
	_l9.resize(_l0.size())
	_l9.fill(false)
	var _l10 := []
	for i in _l4:
		if not _l9[i] and _near(_l2[i], _l7):
			_l9[i] = true
			_l10.append(i)
	var _l11 := 0
	while not _l10.is_empty():
		var i: int = _l10.pop_back()
		_l0[i] = Color(0, 0, 0, 0)
		_l11 += 1
		var x := i % _l1
		var y := i / _l1
		for _l12 in [i - 1 if x > 0 else -1, i + 1 if x < _l1 - 1 else -1, i - _l1 if y > 0 else -1, i + _l1 if y < _l1 - 1 else -1]:
			if _l12 >= 0 and not _l9[_l12] and _near(_l2[_l12], _l7):
				_l9[_l12] = true
				_l10.append(_l12)
	return _l11

static func art_grid(_l0: Image) -> int:
	if _l0 == null or _l0.is_empty():
		return GRID
	var _l1 := _l0.get_width()
	var _l2 := _l0.get_height()
	for _l3 in range(8, 49):
		if _l3 * 2 > mini(_l1, _l2):
			break
		var _l4 := int(_l1 * _l2 * (1.0 - ART_GRID_FIT))
		var _l5 := 0
		for _l6 in _l3:
			if _l5 > _l4:
				break
			var _l7 := _l6 * _l2 / _l3
			var _l8 := (_l6 + 1) * _l2 / _l3
			var _l9 := (_l7 + _l8) / 2
			for _l10 in _l3:
				if _l5 > _l4:
					break
				var _l11 := _l10 * _l1 / _l3
				var _l12 := (_l10 + 1) * _l1 / _l3
				var _l13 := _l0.get_pixel((_l11 + _l12) / 2, _l9)
				for y in range(_l7, _l8):
					for x in range(_l11, _l12):
						if _l0.get_pixel(x, y) != _l13:
							_l5 += 1
		if _l5 <= _l4:
			return _l3
	return GRID

static func crisp(_l0: Image) -> Image:
	if _l0 == null or _l0.is_empty():
		return null
	var _l1 := _l0
	if _l1.get_format() != Image.FORMAT_RGBA8:
		_l1 = _l0.duplicate()
		_l1.convert(Image.FORMAT_RGBA8)
	var _l2 := _l1.get_width()
	var _l3 := _l1.get_height()
	var _l4 := art_grid(_l1)
	var _l5 := []
	for _l6 in _l4:
		for _l7 in _l4:
			var _l8 := (_l6 * _l3 / _l4 + (_l6 + 1) * _l3 / _l4) / 2
			var _l9 := (_l7 * _l2 / _l4 + (_l7 + 1) * _l2 / _l4) / 2
			_l5.append(_l1.get_pixel(_l9, _l8))
	cut_background(_l5)
	var _l10 := Image.create_empty(_l4, _l4, false, Image.FORMAT_RGBA8)
	for y in _l4:
		for x in _l4:
			_l10.set_pixel(x, y, _l5[y * _l4 + x])
	return _l10

static func pixelate(_l0: Image) -> Array:
	var _l1 := []
	if _l0 == null or _l0.is_empty():
		return _l1
	var _l2 := _l0
	if _l2.get_format() != Image.FORMAT_RGBA8:
		_l2 = _l0.duplicate()
		_l2.convert(Image.FORMAT_RGBA8)
	var _l3 := _l2.get_width()
	var _l4 := _l2.get_height()
	var _l5 := []
	for _l6 in GRID:
		for _l7 in GRID:
			var _l8 := _l7 * _l3 / GRID
			var _l9 := maxi(_l8 + 1, (_l7 + 1) * _l3 / GRID)
			var _l10 := _l6 * _l4 / GRID
			var _l11 := maxi(_l10 + 1, (_l6 + 1) * _l4 / GRID)
			var _l12 := Vector4.ZERO
			var _l13 := 0
			for y in range(_l10, _l11):
				for x in range(_l8, _l9):
					var _l14 := _l2.get_pixel(x, y)
					_l12 += Vector4(_l14.r * _l14.a, _l14.g * _l14.a, _l14.b * _l14.a, _l14.a)
					_l13 += 1
			_l5.append(_l12 / maxi(1, _l13))
	var _l15 := []
	for _l16 in _l5:
		_l15.append(Color(_l16.x / _l16.w, _l16.y / _l16.w, _l16.z / _l16.w, _l16.w) if _l16.w > 0.0 else Color(0, 0, 0, 0))
	cut_background(_l15)
	for i in _l5.size():
		var _l14: Color = _l15[i]
		_l5[i] = Vector4(_l14.r * _l14.a, _l14.g * _l14.a, _l14.b * _l14.a, _l14.a)
	for _l17 in STEPS:
		var _l18: int = GRID / _l17
		var _l19 := Image.create_empty(_l17, _l17, false, Image.FORMAT_RGBA8)
		for _l20 in _l17:
			for _l21 in _l17:
				var _l12 := Vector4.ZERO
				for y in _l18:
					for x in _l18:
						_l12 += _l5[(_l20 * _l18 + y) * GRID + _l21 * _l18 + x]
				_l12 /= _l18 * _l18
				_l19.set_pixel(_l21, _l20, Color(_l12.x / _l12.w, _l12.y / _l12.w, _l12.z / _l12.w, _l12.w) if _l12.w > 0.0 else Color(0, 0, 0, 0))
		_l1.append(_l19)
	return _l1

class_name TygaZenLoudness
extends RefCounted

static func envelope(_l0: PackedFloat32Array, _l1: int, _l2: float = 10.0) -> PackedFloat32Array:
	var _l3 := PackedFloat32Array()
	if _l1 <= 0 or _l0.is_empty():
		return _l3
	var _l4 := maxi(1, int(round(_l1 * _l2 / 1000.0)))
	var _l5 := 0
	while _l5 < _l0.size():
		var _l6 := mini(_l5 + _l4, _l0.size())
		var _l7 := 0.0
		for _l8 in range(_l5, _l6):
			_l7 += _l0[_l8] * _l0[_l8]
		_l3.append(sqrt(_l7 / (_l6 - _l5)))
		_l5 = _l6
	return _l3

static func mono(_l0: PackedVector2Array) -> PackedFloat32Array:
	var _l1 := PackedFloat32Array()
	_l1.resize(_l0.size())
	for _l2 in _l0.size():
		_l1[_l2] = (_l0[_l2].x + _l0[_l2].y) * 0.5
	return _l1

static func peak_db(_l0: PackedFloat32Array) -> float:
	var _l1 := 0.0
	for _l2 in _l0:
		_l1 = maxf(_l1, absf(_l2))
	return linear_to_db(_l1) if _l1 > 0.0 else -INF

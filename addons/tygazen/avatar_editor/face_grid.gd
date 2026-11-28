extends RefCounted

const PARTS_PATH := "res://addons/tygazen/avatar_editor/data/face_parts.json"
static var _data: Dictionary = {}

static func data() -> Dictionary:
	if _data.is_empty():
		var _l0 := FileAccess.open(PARTS_PATH, FileAccess.READ)
		if _l0 == null:
			push_error("face_grid: cannot open %s" % PARTS_PATH)
			return {}
		_data = JSON.parse_string(_l0.get_as_text())
	return _data

static func _hex(_l0: String) -> Array:
	return [_l0.substr(1, 2).hex_to_int(), _l0.substr(3, 2).hex_to_int(), _l0.substr(5, 2).hex_to_int()]

static func _lum(_l0: String) -> float:
	var _l1 := _hex(_l0)
	return (0.2126 * _l1[0] + 0.7152 * _l1[1] + 0.0722 * _l1[2]) / 255.0

static func _jround(_l0: float) -> int:
	return int(floor(_l0 + 0.5))

static func _over(_l0: PackedInt32Array, _l1: int, _l2: int, _l3: int, _l4: int, _l5: float) -> void:
	var _l6 := _l1 * 4
	var _l7 := _l0[_l6 + 3] / 255.0
	var _l8 := _l5 + _l7 * (1.0 - _l5)
	if _l8 <= 0.0:
		return
	_l0[_l6] = _jround((_l2 * _l5 + _l0[_l6] * _l7 * (1.0 - _l5)) / _l8)
	_l0[_l6 + 1] = _jround((_l3 * _l5 + _l0[_l6 + 1] * _l7 * (1.0 - _l5)) / _l8)
	_l0[_l6 + 2] = _jround((_l4 * _l5 + _l0[_l6 + 2] * _l7 * (1.0 - _l5)) / _l8)
	_l0[_l6 + 3] = _jround(_l8 * 255.0)

static func compose(_l0: Dictionary, _l1: Dictionary = {}) -> PackedInt32Array:
	var _l2: Dictionary = _l1 if not _l1.is_empty() else data()
	var _l3: int = int(_l2.n)
	var _l4 := _l3 * _l3
	var _l5: Dictionary = _l0.get("colors", {})
	var _l6: Dictionary = _l0.get("parts", {})
	var _l7 := func(ref) -> String:
		if ref == null:
			return ""
		var _l8 := String(ref)
		return "#" + String(_l5.get(_l8.substr(1), "000000")) if _l8.begins_with("@") else _l8
	var _l9: Array = []
	_l9.append_array(_l2.head)
	for _l10 in _l2.order:
		var _l11 = _l6.get(_l10)
		if _l11 != null:
			_l9.append_array(_l2.parts[_l10][_l11])
	_l9.append_array(_l2.tail)
	var _l12 := PackedInt32Array()
	_l12.resize(_l4 * 4)
	var _l13 := {}
	var _l14: Array = []
	for _l15 in _l9:
		var _l16: String = _l15.t
		if _l16 == "mask":
			var _l17 := PackedFloat32Array()
			_l17.resize(_l4)
			for _l18 in _l15.paths:
				var _l11: float = (_lum(_l7.call(_l18.fill)) if _l15.lum else 1.0) * float(_l18.op)
				var _l19: String = _l18.cells
				for _l20 in _l4:
					if _l19.unicode_at(_l20) == 49:
						_l17[_l20] = _l11 + _l17[_l20] * (1.0 - _l11)
			_l13[_l15.id] = _l17
		elif _l16 == "g":
			var _l17 = _l13.get(_l15.mask) if _l15.mask != null else null
			var _l21 := false
			if _l17 != null:
				_l21 = true
				for _l22 in _l17:
					if _l22 != 1.0:
						_l21 = false
						break
			var _l23 = null
			if _l17 != null and not _l21:
				_l23 = PackedInt32Array()
				_l23.resize(_l4 * 4)
			_l14.append({"alpha": _l17, "fill": _l7.call(_l15.fill), "buf": _l23})
		elif _l16 == "/g":
			var _l24 = _l14.pop_back()
			if _l24 != null and _l24.buf != null:
				var _l25 := _target(_l14, _l12)
				var _l23: PackedInt32Array = _l24.buf
				for _l20 in _l4:
					if _l23[_l20 * 4 + 3] != 0:
						_over(_l25, _l20, _l23[_l20 * 4], _l23[_l20 * 4 + 1], _l23[_l20 * 4 + 2], (_l23[_l20 * 4 + 3] / 255.0) * _l24.alpha[_l20])
				_write_back(_l14, _l12, _l25)
		else:
			var _l26: String = _l7.call(_l15.fill)
			var _l27 := _l14.size() - 1
			while _l26 == "" and _l27 >= 0:
				_l26 = _l14[_l27].fill
				_l27 -= 1
			if _l26 == "":
				continue
			var _l28 := _hex(_l26)
			var _l25 := _target(_l14, _l12)
			var _l19: String = _l15.cells
			var _l22 := float(_l15.op)
			for _l20 in _l4:
				if _l19.unicode_at(_l20) == 49:
					_over(_l25, _l20, _l28[0], _l28[1], _l28[2], _l22)
			_write_back(_l14, _l12, _l25)
	return _l12

static func _target(_l0: Array, _l1: PackedInt32Array) -> PackedInt32Array:
	for _l2 in range(_l0.size() - 1, -1, -1):
		if _l0[_l2].buf != null:
			return _l0[_l2].buf
	return _l1

static func _write_back(_l0: Array, _l1: PackedInt32Array, _l2: PackedInt32Array) -> void:
	for _l3 in range(_l0.size() - 1, -1, -1):
		if _l0[_l3].buf != null:
			_l0[_l3].buf = _l2
			return
	for _l3 in _l1.size():
		_l1[_l3] = _l2[_l3]

static func image(_l0: Dictionary) -> Image:
	var _l1 := compose(_l0)
	var _l2 := int(data().n)
	var _l3 := PackedByteArray()
	_l3.resize(_l1.size())
	for _l4 in _l1.size():
		_l3[_l4] = _l1[_l4]
	return Image.create_from_data(_l2, _l2, false, Image.FORMAT_RGBA8, _l3)

static func to_hex(_l0: PackedInt32Array) -> String:
	var _l1 := ""
	for _l2 in _l0:
		_l1 += "%02x" % _l2
	return _l1

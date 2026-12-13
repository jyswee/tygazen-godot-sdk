class_name TygaZenPixelArtSvg

const SIZE := 16

static func round_even(_l0: float) -> float:
	var _l1: float = floorf(_l0)
	var _l2: float = _l0 - _l1
	if _l2 > 0.5:
		return _l1 + 1.0
	if _l2 < 0.5:
		return _l1
	return _l1 if fmod(_l1, 2.0) == 0.0 else _l1 + 1.0

class Canvas:
	var px: PackedFloat64Array

	func _init() -> void:
		px = PackedFloat64Array()
		px.resize(SIZE * SIZE * 4)

	func blend(_l0: int, _l1: int, _l2: float, _l3: float, _l4: float, _l5: float) -> void:
		if _l5 <= 0.0:
			return
		var _l6 := (_l1 * SIZE + _l0) * 4
		var _l7 := px[_l6]
		var _l8 := px[_l6 + 1]
		var _l9 := px[_l6 + 2]
		var _l10 := px[_l6 + 3]
		var _l11 := _l5 + _l10 * (1.0 - _l5)
		if _l11 <= 0.0:
			px[_l6] = 0.0
			px[_l6 + 1] = 0.0
			px[_l6 + 2] = 0.0
			px[_l6 + 3] = 0.0
			return
		px[_l6] = (_l2 * _l5 + _l7 * _l10 * (1.0 - _l5)) / _l11
		px[_l6 + 1] = (_l3 * _l5 + _l8 * _l10 * (1.0 - _l5)) / _l11
		px[_l6 + 2] = (_l4 * _l5 + _l9 * _l10 * (1.0 - _l5)) / _l11
		px[_l6 + 3] = _l11

	func to_bytes() -> PackedByteArray:
		var _l0 := PackedByteArray()
		_l0.resize(SIZE * SIZE * 4)
		for _l1 in range(SIZE * SIZE):
			var _l2 := px[_l1 * 4]
			var _l3 := px[_l1 * 4 + 1]
			var _l4 := px[_l1 * 4 + 2]
			var _l5 := px[_l1 * 4 + 3]
			var _l6 := int(TygaZenPixelArtSvg.round_even(_l5 * 255.0))
			if _l6 == 0:
				_l0[_l1 * 4] = 0
				_l0[_l1 * 4 + 1] = 0
				_l0[_l1 * 4 + 2] = 0
				_l0[_l1 * 4 + 3] = 0
				continue
			var _l7 := TygaZenPixelArtSvg.round_even(_l2 * _l5 * 255.0)
			var _l8 := TygaZenPixelArtSvg.round_even(_l3 * _l5 * 255.0)
			var _l9 := TygaZenPixelArtSvg.round_even(_l4 * _l5 * 255.0)
			_l0[_l1 * 4] = mini(255, int(TygaZenPixelArtSvg.round_even(_l7 * 255.0 / _l6)))
			_l0[_l1 * 4 + 1] = mini(255, int(TygaZenPixelArtSvg.round_even(_l8 * 255.0 / _l6)))
			_l0[_l1 * 4 + 2] = mini(255, int(TygaZenPixelArtSvg.round_even(_l9 * 255.0 / _l6)))
			_l0[_l1 * 4 + 3] = _l6
		return _l0

static func rasterise(_l0: String, even_odd: bool) -> PackedByteArray:
	var _l1 := _parse_edges(_l0)
	var mask := PackedByteArray()
	mask.resize(SIZE * SIZE)
	var _l2 := _l1.size() / 4
	for _l3 in range(SIZE):
		var _l4 := _l3 + 0.5
		for _l5 in range(SIZE):
			var _l6 := _l5 + 0.5
			var _l7 := 0
			var _l8 := 0
			for _l9 in range(_l2):
				var _l10 := _l1[_l9 * 4]
				var _l11 := _l1[_l9 * 4 + 1]
				var _l12 := _l1[_l9 * 4 + 2]
				var _l13 := _l1[_l9 * 4 + 3]
				if _l11 == _l13:
					continue
				var _l14 := _l13 > _l11
				var _l15 := _l11 if _l14 else _l13
				var _l16 := _l13 if _l14 else _l11
				if _l4 < _l15 or _l4 >= _l16:
					continue
				if _l10 > _l6:
					_l8 += 1
					_l7 += 1 if _l14 else -1
			mask[_l3 * SIZE + _l5] = 1 if ((_l8 & 1) == 1 if even_odd else _l7 != 0) else 0
	return mask

static func _add_edge(_l0: PackedFloat64Array, _l1: float, _l2: float, _l3: float, _l4: float) -> void:
	if _l1 == _l3 and _l2 == _l4:
		return
	_l0.append(_l1)
	_l0.append(_l2)
	_l0.append(_l3)
	_l0.append(_l4)

static func _is_num_char(_l0: String) -> bool:
	return (_l0 >= "0" and _l0 <= "9") or _l0 == "." or _l0 == "-" or _l0 == "+"

static func _parse_edges(_l0: String) -> PackedFloat64Array:
	var _l1 := PackedFloat64Array()
	var _l2 := 0.0
	var _l3 := 0.0
	var _l4 := 0.0
	var _l5 := 0.0
	var _l6 := 0
	var _l7 := ""
	var _l8 := _l0.length()
	while _l6 < _l8:
		var _l9 := _l0[_l6]
		if _l9 == " " or _l9 == "," or _l9 == "\t" or _l9 == "\n" or _l9 == "\r":
			_l6 += 1
			continue
		if (_l9 >= "a" and _l9 <= "z") or (_l9 >= "A" and _l9 <= "Z"):
			_l7 = _l9
			_l6 += 1
			if _l7 == "z" or _l7 == "Z":
				_add_edge(_l1, _l2, _l3, _l4, _l5)
				_l2 = _l4
				_l3 = _l5
			continue
		var _l10 := _read_number(_l0, _l6)
		_l6 = int(_l10[1])
		var _l11: float = _l10[0]
		match _l7:
			"M":
				var _l12 := _read_number(_l0, _l6)
				_l6 = int(_l12[1])
				_l2 = _l11
				_l3 = _l12[0]
				_l4 = _l2
				_l5 = _l3
				_l7 = "L"
			"m":
				var _l12 := _read_number(_l0, _l6)
				_l6 = int(_l12[1])
				_l2 += _l11
				_l3 += _l12[0]
				_l4 = _l2
				_l5 = _l3
				_l7 = "l"
			"L":
				var _l12 := _read_number(_l0, _l6)
				_l6 = int(_l12[1])
				_add_edge(_l1, _l2, _l3, _l11, _l12[0])
				_l2 = _l11
				_l3 = _l12[0]
			"l":
				var _l12 := _read_number(_l0, _l6)
				_l6 = int(_l12[1])
				_add_edge(_l1, _l2, _l3, _l2 + _l11, _l3 + _l12[0])
				_l2 += _l11
				_l3 += _l12[0]
			"H":
				_add_edge(_l1, _l2, _l3, _l11, _l3)
				_l2 = _l11
			"h":
				_add_edge(_l1, _l2, _l3, _l2 + _l11, _l3)
				_l2 += _l11
			"V":
				_add_edge(_l1, _l2, _l3, _l2, _l11)
				_l3 = _l11
			"v":
				_add_edge(_l1, _l2, _l3, _l2, _l3 + _l11)
				_l3 += _l11
			_:
				push_error("[Tygazen] unsupported path command '" + _l7 + "' in " + _l0)
				return _l1
	return _l1

static func _read_number(_l0: String, _l1: int) -> Array:
	var _l2 := _l0.length()
	while _l1 < _l2 and (_l0[_l1] == " " or _l0[_l1] == "," or _l0[_l1] == "\t"):
		_l1 += 1
	var _l3 := _l1
	if _l1 < _l2 and (_l0[_l1] == "-" or _l0[_l1] == "+"):
		_l1 += 1
	while _l1 < _l2 and ((_l0[_l1] >= "0" and _l0[_l1] <= "9") or _l0[_l1] == "."):
		_l1 += 1
	if _l3 == _l1:
		push_error("[Tygazen] number expected at " + str(_l3) + " in " + _l0)
		return [0.0, _l2]
	return [_l0.substr(_l3, _l1 - _l3).to_float(), _l1]

static func parse_color(_l0: String) -> Array:
	if _l0.is_empty() or _l0 == "none" or _l0 == "transparent":
		return [false, 0.0, 0.0, 0.0]
	if _l0[0] == "#":
		_l0 = _l0.substr(1)
	if _l0.length() == 3:
		_l0 = _l0[0] + _l0[0] + _l0[1] + _l0[1] + _l0[2] + _l0[2]
	if _l0.length() != 6:
		return [false, 0.0, 0.0, 0.0]
	return [true, _l0.substr(0, 2).hex_to_int() / 255.0, _l0.substr(2, 2).hex_to_int() / 255.0,
			_l0.substr(4, 2).hex_to_int() / 255.0]

class Tag:
	var name := ""
	var closing := false
	var self_closing := false
	var attr: Dictionary = {}

class State:
	var fill: String = ""
	var fill_opacity := 1.0
	var opacity := 1.0
	var even_odd := false
	var mask: PackedFloat64Array = PackedFloat64Array()

	func clone() -> State:
		var _l0 := State.new()
		_l0.fill = fill
		_l0.fill_opacity = fill_opacity
		_l0.opacity = opacity
		_l0.even_odd = even_odd
		_l0.mask = mask
		return _l0

static func _apply(_l0: State, _l1: Tag) -> State:
	if _l1.attr.has("fill"):
		_l0.fill = _l1.attr["fill"]
	if _l1.attr.has("fill-opacity"):
		_l0.fill_opacity *= float(_l1.attr["fill-opacity"])
	if _l1.attr.has("opacity"):
		_l0.opacity *= float(_l1.attr["opacity"])
	if _l1.attr.has("fill-rule"):
		_l0.even_odd = _l1.attr["fill-rule"] == "evenodd"
	if _l0.fill.is_empty():
		_l0.fill = "#000"
	return _l0

static func draw(_l0: Canvas, _l1: String) -> void:
	var _l2 := _tokenise(_l1)
	var _l3: Dictionary = {}
	var _l4 := 0
	while _l4 < _l2.size():
		var _l5: Tag = _l2[_l4]
		if _l5.name == "mask" and not _l5.closing:
			var _l6: String = _l5.attr.get("id", "")
			var _l7 := PackedFloat64Array()
			_l7.resize(SIZE * SIZE)
			var _l8 := _l4 + 1
			var _l9 := State.new()
			while _l8 < _l2.size() and not (_l2[_l8].name == "mask" and _l2[_l8].closing):
				var _l10: Tag = _l2[_l8]
				if _l10.name == "path":
					var _l11 := _apply(_l9, _l10)
					var _l12 := rasterise(_l10.attr.get("d", ""), _l11.even_odd)
					var _l13 := parse_color(_l11.fill)
					var _l14: float = _l11.fill_opacity * _l11.opacity
					var _l15: float = 0.2125 * _l13[1] + 0.7154 * _l13[2] + 0.0721 * _l13[3]
					for _l16 in range(_l12.size()):
						if _l12[_l16] != 0:
							_l7[_l16] = maxf(_l7[_l16], _l15 * _l14)
				_l8 += 1
			_l3[_l6] = _l7
			_l4 = _l8
		_l4 += 1
	var _l17 := false
	var _l18: Array[State] = [State.new()]
	var _l19: Array[Canvas] = [_l0]
	for _l5 in _l2:
		if _l5.name == "mask":
			_l17 = not _l5.closing
			continue
		if _l17:
			continue
		if _l5.closing:
			if _l5.name != "g":
				continue
			var _l20: State = _l18.pop_back()
			if not _l20.mask.is_empty():
				var _l21: Canvas = _l19.pop_back()
				var _l22: Canvas = _l19.back()
				for _l16 in range(SIZE * SIZE):
					var _l23: float = _l21.px[_l16 * 4 + 3] * _l20.mask[_l16]
					if _l23 > 0.0:
						_l22.blend(_l16 % SIZE, _l16 / SIZE, _l21.px[_l16 * 4], _l21.px[_l16 * 4 + 1], _l21.px[_l16 * 4 + 2], _l23)
			continue
		if _l5.name == "g":
			var _l11 := _apply(_l18.back().clone(), _l5)
			_l11.mask = PackedFloat64Array()
			if _l5.attr.has("mask"):
				var _l6: String = str(_l5.attr["mask"]).replace("url(#", "").replace(")", "").strip_edges()
				if _l3.has(_l6):
					_l11.mask = _l3[_l6]
					_l19.append(Canvas.new())
			_l18.append(_l11)
			continue
		if _l5.name == "path":
			var _l11 := _apply(_l18.back().clone(), _l5)
			var _l13 := parse_color(_l11.fill)
			if not _l13[0]:
				continue
			var _l12 := rasterise(_l5.attr.get("d", ""), _l11.even_odd)
			var _l14: float = _l11.fill_opacity * _l11.opacity
			var _l22: Canvas = _l19.back()
			for _l24 in range(SIZE):
				for _l25 in range(SIZE):
					if _l12[_l24 * SIZE + _l25] != 0:
						_l22.blend(_l25, _l24, _l13[1], _l13[2], _l13[3], _l14)

static func _tokenise(_l0: String) -> Array[Tag]:
	var _l1: Array[Tag] = []
	var _l2 := 0
	while true:
		var _l3 := _l0.find("<", _l2)
		if _l3 < 0:
			break
		var _l4 := _l0.find(">", _l3)
		if _l4 < 0:
			break
		var _l5 := _l0.substr(_l3 + 1, _l4 - _l3 - 1).strip_edges()
		_l2 = _l4 + 1
		var _l6 := Tag.new()
		if _l5.begins_with("/"):
			_l6.closing = true
			_l6.name = _l5.substr(1).strip_edges()
			_l1.append(_l6)
			continue
		if _l5.ends_with("/"):
			_l6.self_closing = true
			_l5 = _l5.substr(0, _l5.length() - 1)
		var _l7 := _l5.find(" ")
		_l6.name = _l5 if _l7 < 0 else _l5.substr(0, _l7)
		if _l7 >= 0:
			var _l8 := _l5.substr(_l7 + 1)
			var _l9 := 0
			while _l9 < _l8.length():
				while _l9 < _l8.length() and (_l8[_l9] == " " or _l8[_l9] == "\t"):
					_l9 += 1
				var _l10 := _l8.find("=", _l9)
				if _l10 < 0:
					break
				var name := _l8.substr(_l9, _l10 - _l9).strip_edges()
				var _l11 := _l8.find("\"", _l10)
				var _l12 := _l8.find("\"", _l11 + 1)
				if _l11 < 0 or _l12 < 0:
					break
				_l6.attr[name] = _l8.substr(_l11 + 1, _l12 - _l11 - 1)
				_l9 = _l12 + 1
		_l1.append(_l6)
		if _l6.self_closing and _l6.name == "g":
			var _l13 := Tag.new()
			_l13.name = "g"
			_l13.closing = true
			_l1.append(_l13)
			_l6.self_closing = false
	return _l1

extends RefCounted
const Face := preload("res://addons/tygazen/avatar_editor/face_grid.gd")
const SPEC_PATH := "res://addons/tygazen/avatar_editor/data/body_spec.json"
static var _spec: Dictionary = {}

static func spec() -> Dictionary:
	if _spec.is_empty():
		_spec = JSON.parse_string(FileAccess.get_file_as_string(SPEC_PATH))
	return _spec

static func _jround(v: float) -> int:
	return int(floor(v + 0.5))

static func hx(r: float, g: float, _l0: float) -> String:
	return "#%02x%02x%02x" % [clampi(_jround(r), 0, 255), clampi(_jround(g), 0, 255), clampi(_jround(_l0), 0, 255)]

static func rgb(_l0: String) -> Array:
	return [_l0.substr(1, 2).hex_to_int(), _l0.substr(3, 2).hex_to_int(), _l0.substr(5, 2).hex_to_int()]

static func shade(_l0: String, _l1: float) -> String:
	var _l2 := rgb(_l0)
	return hx(_l2[0] * _l1, _l2[1] * _l1, _l2[2] * _l1)

static func _lin(v: float) -> float:
	v /= 255.0
	return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)

static func _gam(v: float) -> float:
	return 255.0 * (12.92 * v if v <= 0.0031308 else 1.055 * pow(v, 1.0 / 2.4) - 0.055)

static func _cbrt(_l0: float) -> float:
	return -pow(-_l0, 1.0 / 3.0) if _l0 < 0.0 else pow(_l0, 1.0 / 3.0)

static func _f(_l0: float) -> float:
	return _cbrt(_l0) if _l0 > 216.0 / 24389.0 else (24389.0 / 27.0 * _l0 + 16.0) / 116.0

static func _fi(_l0: float) -> float:
	return _l0 * _l0 * _l0 if _l0 * _l0 * _l0 > 216.0 / 24389.0 else (116.0 * _l0 - 16.0) / (24389.0 / 27.0)

static func lab(_l0: String) -> Array:
	var _l1 := rgb(_l0)
	var r := _lin(_l1[0])
	var g := _lin(_l1[1])
	var _l2 := _lin(_l1[2])
	var _l3 := (0.4124 * r + 0.3576 * g + 0.1805 * _l2) / 0.95047
	var _l4 := 0.2126 * r + 0.7152 * g + 0.0722 * _l2
	var _l5 := (0.0193 * r + 0.1192 * g + 0.9505 * _l2) / 1.08883
	return [116.0 * _f(_l4) - 16.0, 500.0 * (_f(_l3) - _f(_l4)), 200.0 * (_f(_l4) - _f(_l5))]

static func unlab(_l0: float, _l1: float, _l2: float) -> String:
	var _l3 := (_l0 + 16.0) / 116.0
	var _l4 := 0.95047 * _fi(_l3 + _l1 / 500.0)
	var _l5 := _fi(_l3)
	var _l6 := 1.08883 * _fi(_l3 - _l2 / 200.0)
	return hx(_gam(3.2406 * _l4 - 1.5372 * _l5 - 0.4986 * _l6), _gam(-0.9689 * _l4 + 1.8758 * _l5 + 0.0415 * _l6), _gam(0.0557 * _l4 - 0.2040 * _l5 + 1.0570 * _l6))

static func sole_of(_l0: String, _l1 := true) -> String:
	var _l2 := lab(_l0)
	return unlab(maxf(18.5, _l2[0] * 0.65 if _l1 else _l2[0]), _l2[1], _l2[2])

static func hash32(_l0: String) -> int:
	var _l1 := 2166136261
	for _l2 in _l0.length():
		_l1 = ((_l1 ^ _l0.unicode_at(_l2)) * 16777619) & 0xFFFFFFFF
	return _l1

static func _b36(_l0: int) -> String:
	var _l1 := "0123456789abcdefghijklmnopqrstuvwxyz"
	if _l0 == 0:
		return "0"
	var _l2 := ""
	while _l0 > 0:
		_l2 = _l1[_l0 % 36] + _l2
		_l0 /= 36
	return _l2

static func citizen_id(_l0) -> String:
	var _l1 := "seed:" + ("" if _l0 == null else str(_l0))
	return ("TYGX-" + _b36(hash32("cid-a:" + _l1)).lpad(7, "0") + _b36(hash32("cid-b:" + _l1)).lpad(7, "0")).to_upper()

static func _grid(_l0: Dictionary, _l1: Dictionary = {}) -> Array:
	var r := _l0.duplicate(true)
	for g in _l1:
		r.parts[g] = _l1[g]
	var px := Face.compose(r)
	var _l2: Array = []
	for _l3 in 16:
		var row: Array = []
		for x in 16:
			var _l4 := (_l3 * 16 + x) * 4
			row.append([px[_l4], px[_l4 + 1], px[_l4 + 2], px[_l4 + 3]])
		_l2.append(row)
	return _l2

static func _same(a: Array, _l0: Array) -> bool:
	return a[0] == _l0[0] and a[1] == _l0[1] and a[2] == _l0[2] and a[3] == _l0[3]

static func _restyle_glasses(g: Array, _l0: Array) -> int:
	var _l1 := 99
	var _l2 := -1
	for _l3 in range(3, 11):
		for x in 16:
			if not _same(g[_l3][x], _l0[_l3][x]):
				_l1 = mini(_l1, _l3)
				_l2 = maxi(_l2, _l3)
	if _l2 - _l1 < 3:
		return 0
	var _l4 := 0
	for _l3 in [_l1, _l2]:
		var _l5: Array = []
		var _l6 := -1
		for x in 17:
			var _l7: bool = x < 16 and not _same(g[_l3][x], _l0[_l3][x])
			if _l7 and _l6 < 0:
				_l6 = x
			if not _l7 and _l6 >= 0:
				_l5.append([_l6, x - 1])
				_l6 = -1
		for r in _l5:
			if r[1] - r[0] >= 2:
				g[_l3][r[0]] = _l0[_l3][r[0]].duplicate()
				g[_l3][r[1]] = _l0[_l3][r[1]].duplicate()
				_l4 += 1
	return _l4

static func _hexp(_l0) -> Variant:
	return hx(_l0[0], _l0[1], _l0[2]) if _l0 != null and _l0[3] != 0 else null

static func _at(g: Array, x: int, _l0: int) -> Variant:
	if _l0 < 0 or _l0 > 15 or x < 0 or x > 15:
		return null
	return g[_l0][x]

class HeadModel:
	var g: Array
	var clean: Array
	var skin: String
	var hair
	var D: int
	var cover: Array
	var wrap: Array
	func _init(_l0: Array, _l1: String, _l2, _l3: int, _l4: Array, _l5: Array, _l6: Array) -> void:
		g = _l0; skin = _l1; hair = _l2; D = _l3; cover = _l4; clean = _l5; wrap = _l6
	static func _h(_l0) -> Variant:
		if _l0 == null or _l0[3] == 0:
			return null
		return "#%02x%02x%02x" % [_l0[0], _l0[1], _l0[2]]
	static func _a(_l0: Array, x: int, _l1: int) -> Variant:
		return null if _l1 < 0 or _l1 > 15 or x < 0 or x > 15 else _l0[_l1][x]
	func px(x: int, _l0: int):
		return _h(_a(g, x, _l0))
	func cpx(x: int, _l0: int):
		return _h(_a(clean if not clean.is_empty() else g, x, _l0))
	func is_hair(x: int, _l0: int) -> bool:
		return _l0 >= 0 and _l0 < cover.size() and x >= 0 and x < 16 and bool(cover[_l0][x])
	func is_wrap(x: int, _l0: int) -> bool:
		return _l0 >= 0 and _l0 < wrap.size() and x >= 0 and x < 16 and bool(wrap[_l0][x])
	func cover_colour(x: int):
		for _l0 in 14:
			if is_wrap(x, _l0):
				return cpx(x, _l0)
		for _l0 in 14:
			if is_hair(x, _l0):
				return cpx(x, _l0)
		return hair
	func top(x: int) -> int:
		for _l0 in 12:
			if px(x, _l0) != null:
				return _l0
		return -1
	func back_reach(x: int) -> int:
		var _l0 := -1
		for _l1 in 14:
			if is_wrap(x, _l1):
				_l0 = _l1
		if _l0 < 0:
			return -1
		var _l2 := -1
		for _l1 in 14:
			if _l2 < 0 and is_wrap(x, _l1):
				_l2 = _l1
		return maxi(_l0, 8) if _l2 >= 0 and _l2 <= maxi(4, top(x) + 3) else _l0
	func occupied(x: int, _l0: int) -> bool:
		return _l0 >= 0 and _l0 <= 11 and x >= 2 and x <= 13 and px(x, _l0) != null
	func at(x: int, _l0: int, _l1: int):
		if not occupied(x, _l0) and not (_l0 <= 11 and x >= 3 and x <= 12 and _l0 >= 2):
			return null
		if px(x, _l0) == null:
			if _l0 < top(x):
				return null
			for _l2 in range(1, 7):
				for _l3 in [x + _l2, x - _l2]:
					var _l4 = px(_l3, _l0)
					if _l4 != null:
						return _l4
			return skin
		if _l1 == 0:
			return px(x, _l0)
		if is_hair(x, _l0):
			var _l4 = cpx(x, _l0)
			return _l4 if _l4 != null else px(x, _l0)
		if _l1 >= ceili(D / 2.0) and back_reach(x) >= _l0:
			return cover_colour(x)
		return skin

static func _mask(clean: Array, _l0: Array) -> Array:
	var _l1: Array = []
	for _l2 in 16:
		var row: Array = []
		for x in 16:
			row.append(_l2 <= 13 and not _same(clean[_l2][x], _l0[_l2][x]))
		_l1.append(row)
	return _l1

static func _top_of(_l0: Dictionary):
	var _l1 = null
	var _l2 := -1
	for _l3 in _l0:
		if _l0[_l3] > _l2:
			_l2 = _l0[_l3]
			_l1 = _l3
	return _l1

static func build(_l0: Dictionary, _l1: Dictionary = {}, _l2: Array = []) -> Dictionary:
	var _l3 := spec()
	var _l4: Dictionary = _l3.rig.sources[_l3.rig.source]
	var _l5 := func(part: String, _l6: String) -> String:
		return String(_l4.parts[part]).replace("{S}", _l6)
	var _l7 := {13: "DEF-spine.003", 14: "DEF-spine.003", 15: "DEF-spine.003", 16: "DEF-spine.002", 17: "DEF-spine.002", 18: "DEF-spine.001", 19: "DEF-spine.001", 20: "DEF-hips"}
	var _l8 := func(row: int) -> String:
		return _l7[row] if _l4.parts.torso == "@slices" else String(_l4.parts.torso)
	var _l9 := "seed:" + ("" if _l0.get("seed") == null else str(_l0.seed))
	var g := _grid(_l0)
	var _l10 := 0
	if _l3.get("glasses_restyle", true) != false:
		_l10 = _restyle_glasses(g, _grid(_l0, {"glasses": null}))
	var _l11 := "#" + String(_l0.colors.skinColor)
	var _l12 := rgb(_l11)
	var _l13 := {}
	for _l14 in range(4, 12):
		for x in range(3, 13):
			var _l15 = g[_l14][x]
			if _l15[3] != 0:
				var _l16 := hx(_l15[0], _l15[1], _l15[2])
				var _l17 := rgb(_l16)
				if _l16 != _l11 and sqrt(pow(_l17[0] - _l12[0], 2) + pow(_l17[1] - _l12[1], 2) + pow(_l17[2] - _l12[2], 2)) < 40.0:
					_l13[_l16] = _l13.get(_l16, 0) + 1
	var _l18 = _top_of(_l13)
	var skin: String = _l18 if _l18 != null else _l11
	if skin != _l11:
		var _l19 := rgb(skin)
		for row in g:
			for _l15 in row:
				if _l15[3] != 0 and _l15[0] == _l12[0] and _l15[1] == _l12[1] and _l15[2] == _l12[2]:
					_l15[0] = _l19[0]; _l15[1] = _l19[1]; _l15[2] = _l19[2]
	var px := func(x: int, _l14: int):
		var _l15 = _at(g, x, _l14)
		return _hexp(_l15) if _l15 != null else null
	var _l20 := {}
	for _l14 in range(13, 16):
		for x in range(2, 14):
			var _l16 = px.call(x, _l14)
			if _l16 != null and _l16 != skin:
				_l20[_l16] = _l20.get(_l16, 0) + 1
	var _l21 = _top_of(_l20)
	var _l22: String = _l21 if _l21 != null else skin
	var _l23 := {"glasses": null, "accessories": null}
	var clean := _grid(_l0, _l23)
	var _l24 := _grid(_l0, {"glasses": null, "accessories": null, "hair": null})
	var _l25 := _mask(clean, _l24)
	var cover := _mask(clean, _grid(_l0, {"glasses": null, "accessories": null, "hair": null, "hat": null}))
	var wrap: Array = []
	for r in cover:
		wrap.append(r.duplicate())
	var _l26 := _mask(clean, _grid(_l0, {"glasses": null, "accessories": null, "beard": null}))
	for _l14 in 5:
		for x in 16:
			if _l26[_l14][x]:
				cover[_l14][x] = true
	var _l27 := {}
	for _l14 in 14:
		for x in 16:
			if _l25[_l14][x]:
				var _l16 = _hexp(clean[_l14][x])
				if _l16 != null:
					_l27[_l16] = _l27.get(_l16, 0) + 1
	var hair = _top_of(_l27)
	var _l28: Array = []
	for _l14 in 14:
		for x in 16:
			if wrap[_l14][x] and not _l25[_l14][x]:
				var _l16 = _hexp(clean[_l14][x])
				if _l16 != null and not _l28.has(_l16):
					_l28.append(_l16)
	var _l29 := hash32(_l9)
	var _l30 := {
		"skin": skin, "shirt": _l22, "hair": hair,
		"pants": _l1.get("pants") if _l1.get("pants") != null else _l3.pants_palette[_l29 % _l3.pants_palette.size()],
		"shoe": _l1.get("shoe") if _l1.get("shoe") != null else _l3.shoe_palette[(_l29 >> 8) % _l3.shoe_palette.size()],
		"accent": _l1.get("accent") if _l1.get("accent") != null else _l3.accent_palette[(_l29 >> 4) % _l3.accent_palette.size()],
	}
	_l30.sole = sole_of(_l1.get("sole") if _l1.get("sole") != null else _l30.shoe, _l1.get("sole") == null)
	var _l31 := {}
	var _l32 := func(ix: int, _l33: int, _l34: int, col, _l35: String) -> void:
		_l31["%d,%d,%d" % [ix, _l33, _l34]] = [ix, _l33, _l34, col, _l35]
	var _l36 := func(col: int) -> int: return col - 8
	var _l37 := func(row: int) -> int: return 28 - row
	var _l38: String = _l5.call("head", "")
	var D: int = int(_l3.head.depth_vox)
	var _l39 := -int(floor(D / 2.0))
	var _l40 := HeadModel.new(g, skin, hair, D, cover, clean, wrap)
	for col in range(2, 14):
		var _l41 := -1
		for r in 12:
			if _l40.at(col, r, 0) != null:
				_l41 = r
				break
		for row in 12:
			for _l42 in D:
				var _l16 = _l40.at(col, row, _l42)
				if _l16 == null:
					continue
				var _l43 := col == 2 or col == 13
				var _l44 := _l43 and _l40.is_hair(col, 4) and _l40.is_hair(col, 8)
				if _l44 and not _l40.is_hair(col, row) and row >= 5 and row <= 7:
					var _l45 = _l40.px(col, row)
					_l32.call(_l36.call(col), _l39 + _l42, _l37.call(row), (_l45 if _l45 != null else skin) if _l42 < 3 else _l40.cover_colour(col), _l38)
					continue
				if _l43 and not _l40.is_hair(col, row) and not (_l42 >= 3 and _l42 <= 5):
					continue
				if _l42 == D - 1 and (row == _l41 or row == 11):
					continue
				if _l42 == 0 and row == _l41 and _l41 < 2:
					continue
				if _l42 == D - 1 and (col == 3 or col == 12):
					continue
				if _l43 and not _l40.is_hair(col, row):
					var _l46 = _l40.px(col, row)
					if _l46 != null:
						_l16 = _l46
				_l32.call(_l36.call(col), _l39 + _l42, _l37.call(row), _l16, _l38)
	for col in [7, 8]:
		var _l47 = px.call(col, 8)
		_l32.call(_l36.call(col), _l39 - 1, _l37.call(8), _l47 if _l47 != null else skin, _l38)
	var _l48 := _grid(_l0, {"accessories": null})
	for row in 14:
		for col in [0, 1, 14, 15]:
			if px.call(col, row) == null:
				continue
			var _l49 := not _same(g[row][col], _l48[row][col])
			if _l49:
				for _l42 in range(3, 6):
					_l32.call(_l36.call(col), _l39 + _l42, _l37.call(row), px.call(col, row), _l38)
				continue
			if row < cover.size() and cover[row][col]:
				var _l50 = _l40.cover_colour(col)
				for _l42 in range(1, D - 1):
					_l32.call(_l36.call(col), _l39 + _l42, _l37.call(row), _l50 if _l50 != null else px.call(col, row), _l38)
	for col in range(4, 12):
		if _l40.back_reach(col) >= 12:
			for row in range(12, 15):
				for _l42 in range(D - 3, D):
					_l32.call(_l36.call(col), _l39 + _l42, _l37.call(row), _l40.cover_colour(col), _l38)
	for col in range(2, 14):
		if col == 7 or col == 8 or not wrap[12][col] or px.call(col, 12) == null:
			continue
		var _l50 = _l40.cover_colour(col)
		for _l42 in 3:
			_l32.call(_l36.call(col), _l39 + _l42, _l37.call(12), _l50 if _l50 != null else px.call(col, 12), _l38)
	for col in [7, 8]:
		for _l33 in [-1, 0]:
			_l32.call(_l36.call(col), _l33, _l37.call(12), skin, String(_l5.call("neck", "")))
	var _l51: int = int(_l3.torso.d)
	var _l52 := -int(floor(_l51 / 2.0))
	var _l53 := hash32("tag:" + str(_l29))
	var _l54: bool = _l1.get("idTag") == "qr"
	var _l55: Dictionary = _l3.rig.get("clearance", {})
	for row in range(13, 21):
		var _l56: int = int(_l3.torso.w_waist) if row >= 19 else int(_l3.torso.w)
		var _l57: int = 8 - _l56 / 2
		for col in range(_l57, _l57 + _l56):
			for _l42 in _l51:
				var _l16: String = _l22
				if _l42 == 0 and row <= 15:
					var _l58 = px.call(col, row)
					_l16 = _l58 if _l58 != null else _l22
				var _l59 := col == _l57 or col == _l57 + _l56 - 1
				if _l59 and _l42 == int(floor(_l51 / 2.0)):
					_l16 = _l30.accent
				if _l42 == _l51 - 1 and row == 13 and col >= 6 and col <= 9:
					_l16 = shade(_l22, 0.75)
				if not _l54 and _l42 == _l51 - 1 and row >= 15 and row <= 18 and col >= 6 and col <= 9:
					var _l60 := 9 - col
					var _l61 := row - 15
					_l16 = _l30.accent if (_l53 >> (_l61 * 4 + _l60)) & 1 else shade(_l22, 0.55)
				var _l35: String = _l8.call(row)
				if _l55.get("shoulder_cap", false) and row <= 15 and _l59:
					_l35 = _l5.call("upper", "R") if col == _l57 else _l5.call("upper", "L")
				_l32.call(_l36.call(col), _l52 + _l42, _l37.call(row), _l16, _l35)
	var _l17: Dictionary = _l3.arms
	var _l62: Dictionary = _l17.hand
	var _l63: int = int((_l62.h - _l17.thickness) / 2)
	var _l64: int = int(_l3.torso.w) / 2
	for _l6 in ["L", "R"]:
		var _l65 := 1 if _l6 == "L" else -1
		var _l66: int = 8 + _l64 if _l6 == "L" else 8 - _l64 - 1
		var _l47: int = int(_l17.upper_len + _l17.fore_len + _l62.len)
		for _l67 in _l47:
			var col: int = _l66 + _l65 * _l67
			var part := "upper" if _l67 < _l17.upper_len else ("fore" if _l67 < _l17.upper_len + _l17.fore_len else ("palm" if _l67 == _l17.upper_len + _l17.fore_len else "fingers"))
			var _l68 := part == "palm" or part == "fingers"
			var _l69: int = 13 - _l63 if _l68 else 13
			var _l70: int = 15 + _l63 if _l68 else 15
			var _l71: int = int(_l62.d) if _l68 else int(_l17.d)
			for row in range(_l69, _l70 + 1):
				for _l33 in range(-1, -1 + _l71):
					var _l16: String = _l22 if part == "upper" else skin
					var _l35: String = _l5.call("upper", _l6) if part == "upper" else (_l5.call("fore", _l6) if part == "fore" else (_l5.call("hand", _l6) if part == "palm" else _l5.call("fingers", _l6)))
					_l32.call(_l36.call(col), _l33, _l37.call(row), _l16, _l35)
			if part == "palm":
				for _l72 in range(1, int(_l62.thumb.h) + 1):
					_l32.call(_l36.call(col), -1, _l37.call(13 - _l63 - _l72), skin, String(_l5.call("hand", _l6)))
	var _l73: Dictionary = _l3.legs
	var _l74: Dictionary = _l73.shoe
	var _l75 := -int(floor(_l73.d / 2.0))
	for _l6 in ["L", "R"]:
		var _l57: int = int(8 + _l73.gap / 2) if _l6 == "L" else int(8 - _l73.gap / 2 - _l73.w)
		for row in range(21, 29):
			var _l76 := 28 - row
			var _l77: bool = _l76 < _l74.h
			var _l35: String = _l5.call("thigh", _l6) if row <= 23 else (_l5.call("shin", _l6) if row <= 25 else _l5.call("foot", _l6))
			var _l78: Array = []
			for _l72 in int(_l73.w):
				_l78.append(_l57 + _l72)
			if _l77:
				_l78.append(_l57 + int(_l73.w) if _l6 == "L" else _l57 - 1)
			var _l79: int = _l78.max() if _l6 == "L" else _l78.min()
			for col in _l78:
				var _l80: bool = col == _l79
				var _l81: int = -int(_l74.toe_vox) if _l77 else 0
				for _l42 in range(_l81, int(_l73.d)):
					var _l16: String = _l30.sole if _l76 < _l74.sole_rows else (_l30.shoe if _l77 else _l30.pants)
					if not _l77 and _l80 and _l42 == int(floor(_l73.d / 2.0)):
						_l16 = _l30.accent
					if _l77 and _l76 == 1 and _l80 and _l42 == 0:
						_l16 = _l30.accent
					if _l77 and _l76 == int(_l74.h) - 1 and _l42 == int(_l73.d) - 1 and col == _l57 + 1:
						_l16 = _l30.accent
					_l32.call(_l36.call(col), _l75 + _l42, _l37.call(row), _l16, String(_l5.call("toe", _l6)) if _l77 and _l42 < 0 else _l35)
	var _l82: float = _l37.call(15) + 1.5
	var _l83: float = -1 + _l17.d / 2.0
	var _l84: float = float(_l55.get("shoulder_pivot_x", 6)) + (_l64 - 6)
	var _l85: float = float(_l55.get("hip_pivot_drop", 0))
	var _l86 := {
		"root": {"head": [0, 0, 0], "len": 2}, "body": {"head": [0, 0, _l37.call(20) + 0.5], "len": 1},
		"hips": {"head": [0, 0, _l37.call(20)], "len": 1}, "abdomen": {"head": [0, 0, _l37.call(19)], "len": 2},
		"spine1": {"head": [0, 0, _l37.call(19)], "len": 2}, "spine2": {"head": [0, 0, _l37.call(17)], "len": 2},
		"spine3": {"head": [0, 0, _l37.call(15)], "len": 3}, "torso": {"head": [0, 0, _l37.call(17)], "len": 5},
		"neck": {"head": [0, 0, _l37.call(12)], "len": 1}, "head": {"head": [0, 0, _l37.call(11)], "len": 6},
	}
	for _l6 in ["L", "R"]:
		var _l87 := 1 if _l6 == "L" else -1
		var _l88: float = _l87 * (_l73.gap / 2.0 + _l73.w / 2.0)
		_l86["shoulder" + _l6] = {"head": [_l87 * 1, 0, _l82], "len": 4}
		_l86["upper" + _l6] = {"head": [_l87 * _l84, _l83, _l82], "len": _l17.upper_len - (_l84 - _l64)}
		_l86["fore" + _l6] = {"head": [_l87 * (_l64 + _l17.upper_len), _l83, _l82], "len": _l17.fore_len}
		_l86["hand" + _l6] = {"head": [_l87 * (_l64 + _l17.upper_len + _l17.fore_len), _l83, _l82], "len": 1}
		_l86["hand_whole" + _l6] = {"head": [_l87 * (_l64 + _l17.upper_len + _l17.fore_len), _l83, _l82], "len": _l62.len}
		_l86["fingers" + _l6] = {"head": [_l87 * (_l64 + 1 + _l17.upper_len + _l17.fore_len), _l83, _l82], "len": _l62.len - 1}
		_l86["thumb" + _l6] = {"head": [_l87 * (_l64 + 0.5 + _l17.upper_len + _l17.fore_len), _l83, _l37.call(13 - _l63) + 1], "len": 1}
		_l86["thigh" + _l6] = {"head": [_l88, 0, _l37.call(21) + 1 - _l85], "len": 3 - _l85}
		_l86["shin" + _l6] = {"head": [_l88, 0, _l37.call(24) + 1], "len": 2}
		_l86["foot" + _l6] = {"head": [_l88, 0, _l37.call(26) + 1], "len": 2.5}
		_l86["foot_heel" + _l6] = {"head": [_l88, _l75 + _l73.d - 0.5, 0.5], "len": _l73.d + _l74.toe_vox - 1}
		_l86["toe" + _l6] = {"head": [_l88, _l75, 0.5], "len": _l74.toe_vox}
	var _l89 := {}
	for _l35 in _l4.joints:
		var _l90: String = _l4.joints[_l35][0]
		if String(_l35).contains("{S}"):
			for _l6 in ["L", "R"]:
				_l89[String(_l35).replace("{S}", _l6)] = _l86.get(_l90 + _l6)
		else:
			_l89[_l35] = _l86.get(_l90)
	var _l91: Array = []
	var _l92 = _l3.rig.get("joint_caps")
	if _l92 != null:
		var _l93 := {"skin": _l30.skin, "pants": _l30.pants, "shirt": _l22}
		for _l94 in _l92.caps:
			for _l6 in (["L", "R"] if _l94.get("sided", false) else [""]):
				var _l87 := 1 if _l6 == "L" else (-1 if _l6 == "R" else 0)
				var _l95: float = _l87 * (_l73.gap / 2.0 + _l73.w / 2.0)
				var _l16: Array
				match String(_l94.joint):
					"neck": _l16 = [0, 0, _l37.call(12) + 0.5]
					"hip": _l16 = [_l95, 0, _l37.call(21) + 1]
					"knee": _l16 = [_l95, 0, _l37.call(24) + 1]
					"shoulder": _l16 = [_l87 * _l84, _l83, _l82]
					"elbow": _l16 = [_l87 * (_l64 + _l17.upper_len), _l83, _l82]
					"wrist": _l16 = [_l87 * (_l64 + _l17.upper_len + _l17.fore_len), _l83, _l82]
				var _l96: float = _l92.depth_vox
				var _l97: Array = [_l96, _l94.d, _l94.w] if _l94.axis == "x" else [_l94.w, _l94.d, _l96]
				var _l35: String = _l38 if _l94.child == "head" else String(_l5.call(String(_l94.child), _l6))
				_l91.append({"center": _l16, "size": _l97, "colour": _l93[_l94.colour], "bone": _l35, "name": String(_l94.joint) + _l6})
	var _l98 := citizen_id(_l0.get("seed"))
	if _l54 and not _l2.is_empty():
		var _l99: Dictionary = _l3.id_qr
		var _l100 := _l2.size()
		var _l101: int = _l100 + 2 * int(_l99.quiet)
		var _l102: float = _l99.plate_vox / float(_l101)
		var _l103: float = _l52 + _l51
		var _l104: float = -_l99.plate_vox / 2.0
		var _l105: float = _l37.call(int(_l99.top_row)) + 1 - float(_l99.get("margin_vox", 0))
		var _l106: String = _l8.call(28 - int(floor(_l105 - _l99.plate_vox / 2.0)))
		var _l107: int = int(_l99.quiet)
		var _l108 := func(r: int, _l50: int) -> bool:
			return r >= _l107 and _l50 >= _l107 and r < _l107 + _l100 and _l50 < _l107 + _l100 and String(_l2[r - _l107]).unicode_at(_l50 - _l107) == 49
		for r in _l101:
			var _l109: float = _l105 - (r + 0.5) * _l102
			var _l50 := 0
			while _l50 < _l101:
				var v: bool = _l108.call(r, _l50)
				var _l46 := _l50
				while _l46 + 1 < _l101 and _l108.call(r, _l46 + 1) == v:
					_l46 += 1
				var _l110: float = -(_l104 + _l50 * _l102)
				var _l111: float = -(_l104 + (_l46 + 1) * _l102)
				var _l112: float = float(_l99.get("gap_frac", 0.0)) * _l102
				_l91.append({"center": [(_l110 + _l111) / 2.0, _l103 + _l99.thick_vox / 2.0, _l109], "size": [absf(_l110 - _l111) - _l112, _l99.thick_vox, _l102 - _l112], "colour": _l99.dark if v else _l99.light, "bone": _l106, "name": "idqr"})
				_l50 = _l46 + 1
	var _l113 := false
	for _l16 in 16:
		if _l40.back_reach(_l16) >= 12:
			_l113 = true
	return {"caps": _l91, "voxels": _l31.values(), "joints": _l89, "voxel_m": _l3.voxel_m,
		"meta": {"colours": _l30, "citizenId": _l98, "idTag": "qr" if _l54 else "pixel", "restyledLenses": _l10, "longHair": _l113, "headwear": _l28}}

static func canonical(_l0: Dictionary) -> String:
	var _l1 := func(v) -> String: return "%.3f" % float(v)
	var _l2 := func(a: Array) -> String: return ",".join(a.map(func(v): return _l1.call(v)))
	var _l3: Array = []
	for v in _l0.voxels:
		_l3.append("%d,%d,%d,%s,%s" % [v[0], v[1], v[2], v[3], v[4]])
	_l3.sort()
	var _l4: Array = []
	for _l5 in _l0.caps:
		_l4.append("%s|%s|%s|%s|%s" % [_l5.name, _l2.call(_l5.center), _l2.call(_l5.size), _l5.colour, _l5.bone])
	var _l6: Array = _l0.joints.keys()
	_l6.sort()
	var _l7: Array = []
	for _l8 in _l6:
		_l7.append("%s|%s|%s" % [_l8, _l2.call(_l0.joints[_l8].head), _l1.call(_l0.joints[_l8].len)])
	return "\n".join(["V"] + _l3 + ["C"] + _l4 + ["J"] + _l7)

class_name TygaZenFounderBadge
extends RefCounted

const FILL := Color8(0xFF, 0xD2, 0x3F)
const RIM := Color8(0xB8, 0x86, 0x0B)
const INK := Color8(0x7A, 0x5A, 0x00)
const NAME := "tz-founder-badge"

static var _cache: Dictionary = {}

static func draws(_l0: Variant) -> bool:
	return _l0 is String and (_l0 == "founder" or _l0 == "recruiter")

static func texture(_l0: Variant, _l1 := 64, _l2 := FILL, _l3 := RIM, _l4 := INK) -> Texture2D:
	if not draws(_l0):
		return null
	_l1 = clampi(_l1, 8, 512)
	var _l5 := "%s%d%s%s%s" % [_l0, _l1, _l2.to_html(), _l3.to_html(), _l4.to_html()]
	if _cache.has(_l5) and is_instance_valid(_cache[_l5]):
		return _cache[_l5]
	var _l6 := Image.create_empty(_l1, _l1, false, Image.FORMAT_RGBA8)
	const SS := 4
	for _l7 in _l1:
		for _l8 in _l1:
			var _l9 := 0.0
			var _l10 := 0.0
			var _l11 := 0.0
			var _l12 := 0.0
			for _l13 in SS:
				for _l14 in SS:
					var _l15 := (_l8 + (_l14 + 0.5) / SS) / _l1 * 24.0
					var _l16 := (_l7 + (_l13 + 0.5) / SS) / _l1 * 24.0
					var _l17 := _sample(_l0, _l15, _l16, _l2, _l3, _l4)
					_l9 += _l17.r * _l17.a
					_l10 += _l17.g * _l17.a
					_l11 += _l17.b * _l17.a
					_l12 += _l17.a
			_l6.set_pixel(_l8, _l7, Color(_l9 / _l12, _l10 / _l12, _l11 / _l12, _l12 / (SS * SS)) if _l12 > 0.0 else Color(0, 0, 0, 0))
	var _l18 := ImageTexture.create_from_image(_l6)
	_cache[_l5] = _l18
	return _l18

static func control(_l0: Variant, _l1 := 18.0, _l2 := "", _l3 := FILL, _l4 := RIM, _l5 := INK) -> Control:
	var _l6 := TextureRect.new()
	_l6.name = NAME
	_l6.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l6.custom_minimum_size = Vector2(_l1, _l1)
	_l6.size = Vector2(_l1, _l1)
	_l6.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_l6.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_l6.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_l6.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if not draws(_l0):
		_l6.visible = false
		return _l6
	_l6.texture = texture(_l0, ceili(_l1 * 3.0), _l3, _l4, _l5)
	if not _l2.is_empty():
		_l6.tooltip_text = _l2
	return _l6

static func _sample(_l0: String, _l1: float, _l2: float, _l3: Color, _l4: Color, _l5: Color) -> Color:
	var _l6 := sqrt((_l1 - 12.0) * (_l1 - 12.0) + (_l2 - 12.0) * (_l2 - 12.0))
	if _l6 > 11.75:
		return Color(0, 0, 0, 0)
	if _l0 == "recruiter":
		if _dot(_l1, _l2, 12.0, 5.5) or _dot(_l1, _l2, 6.4, 15.3) or _dot(_l1, _l2, 17.6, 15.3):
			return _l5
		if _in_star(_l1, _l2, 12.0, 12.2, 3.6, 1.55):
			return _l5
	elif _in_star(_l1, _l2, 12.0, 11.6, 6.6, 2.75):
		return _l5
	return _l4 if _l6 > 10.25 else _l3

static func _dot(_l0: float, _l1: float, _l2: float, _l3: float) -> bool:
	return (_l0 - _l2) * (_l0 - _l2) + (_l1 - _l3) * (_l1 - _l3) <= 1.8 * 1.8

static func _in_star(_l0: float, _l1: float, _l2: float, _l3: float, _l4: float, _l5: float) -> bool:
	var _l6 := false
	var _l7 := 9
	for _l8 in 10:
		var _l9 := _vertex(_l8, _l2, _l3, _l4, _l5)
		var _l10 := _vertex(_l7, _l2, _l3, _l4, _l5)
		if (_l9.y > _l1) != (_l10.y > _l1) and _l0 < (_l10.x - _l9.x) * (_l1 - _l9.y) / (_l10.y - _l9.y) + _l9.x:
			_l6 = not _l6
		_l7 = _l8
	return _l6

static func _vertex(_l0: int, _l1: float, _l2: float, _l3: float, _l4: float) -> Vector2:
	var _l5 := _l3 if _l0 % 2 == 0 else _l4
	var _l6 := -PI / 2.0 + _l0 * PI / 5.0
	return Vector2(_l1 + cos(_l6) * _l5, _l2 + sin(_l6) * _l5)

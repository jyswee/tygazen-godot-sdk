class_name TygaZenGlassGrab
extends RefCounted

const BLUR_POINTS := 10.0
const POINTS_PER_TEXEL := 4.0
const TINT_FROM := 0.50
const TINT_STEP := 0.04
const TINT_INK := 7.0

class Shot:
	var image: Image
	var texture: ImageTexture
	var darkest := Color.WHITE
	var lightest := Color.BLACK
	var mean := Color.BLACK
	var for_screen := Vector2i.ZERO

const FLAT_RATIO := 1.03

static var source_override: Callable = Callable()

static func take(_l0: Image, _l1: int, _l2: int, _l3: Color) -> Shot:
	var _l4: Image = _l0
	if source_override.is_valid():
		_l4 = source_override.call()
	if _l4 == null or _l4.is_empty():
		return null
	_l1 = maxi(4, _l1)
	_l2 = maxi(4, _l2)
	var _l5 := _l4.duplicate() as Image
	if _l5.get_format() != Image.FORMAT_RGBA8:
		_l5.convert(Image.FORMAT_RGBA8)
	while _l5.get_width() / 2 >= _l1 * 2 and _l5.get_height() / 2 >= _l2 * 2:
		_l5.resize(_l5.get_width() / 2, _l5.get_height() / 2, Image.INTERPOLATE_BILINEAR)
	var _l6 := maxi(2, _l1 / 2)
	var _l7 := maxi(2, _l2 / 2)
	_l5.resize(_l6, _l7, Image.INTERPOLATE_BILINEAR)
	blur(_l5, BLUR_POINTS / POINTS_PER_TEXEL * float(_l6) / float(_l1))
	_l5.resize(_l1, _l2, Image.INTERPOLATE_BILINEAR)
	var _l8 := Shot.new()
	_l8.for_screen = Vector2i(_l4.get_width(), _l4.get_height())
	var _l9 := 2.0
	var _l10 := -1.0
	var _l11 := Vector3.ZERO
	for _l12 in _l2:
		for _l13 in _l1:
			var c := _l5.get_pixel(_l13, _l12)
			c.a = 1.0
			if _l3.a > 0.0:
				c = Color(c.r + (_l3.r - c.r) * _l3.a, c.g + (_l3.g - c.g) * _l3.a, c.b + (_l3.b - c.b) * _l3.a, 1.0)
			_l5.set_pixel(_l13, _l12, c)
			var _l14 := TygaZenTheme.luminance(c)
			if _l14 < _l9:
				_l9 = _l14
				_l8.darkest = c
			if _l14 > _l10:
				_l10 = _l14
				_l8.lightest = c
			_l11 += Vector3(c.r, c.g, c.b)
	_l11 /= maxf(1.0, _l1 * _l2)
	_l8.mean = Color(_l11.x, _l11.y, _l11.z, 1.0)
	if flat(_l8):
		push_warning("[Tygazen] glass backdrop is one flat colour (nothing of the game in the frame); the card keeps its tint")
		return null
	_l8.image = _l5
	_l8.texture = ImageTexture.create_from_image(_l5)
	return _l8

static func flat(_l0: Shot) -> bool:
	return _l0 == null or TygaZenTheme.contrast(_l0.lightest, _l0.darkest) < FLAT_RATIO

static func on(_l0: TygaZenTheme) -> bool:
	return _l0 != null and _l0.dim_over_game and _l0.glass_grab

static func blur(_l0: Image, _l1: float) -> void:
	if _l1 <= 0.01:
		return
	if _l0.get_format() != Image.FORMAT_RGBA8:
		_l0.convert(Image.FORMAT_RGBA8)
	var _l2 := int(ceil(3.0 * _l1))
	var _l3 := PackedFloat32Array()
	_l3.resize(2 * _l2 + 1)
	var _l4 := 0.0
	for _l5 in range(-_l2, _l2 + 1):
		_l3[_l5 + _l2] = exp(-_l5 * _l5 / (2.0 * _l1 * _l1))
		_l4 += _l3[_l5 + _l2]
	for _l5 in _l3.size():
		_l3[_l5] /= _l4
	var _l6 := _l0.get_width()
	var _l7 := _l0.get_height()
	var _l8 := _l0.get_data()
	var _l9 := _l6 * _l7 * 4
	var _l10 := PackedFloat32Array()
	_l10.resize(_l9)
	for _l11 in _l7:
		var _l12 := _l11 * _l6
		for _l13 in _l6:
			var _l14 := (_l12 + _l13) * 4
			var _l15 := 0.0
			var _l16 := 0.0
			var _l17 := 0.0
			var _l18 := 0.0
			for _l5 in range(-_l2, _l2 + 1):
				var _l19 := (_l12 + clampi(_l13 + _l5, 0, _l6 - 1)) * 4
				var _l20 := _l3[_l5 + _l2]
				_l15 += _l8[_l19] * _l20
				_l16 += _l8[_l19 + 1] * _l20
				_l17 += _l8[_l19 + 2] * _l20
				_l18 += _l8[_l19 + 3] * _l20
			_l10[_l14] = _l15
			_l10[_l14 + 1] = _l16
			_l10[_l14 + 2] = _l17
			_l10[_l14 + 3] = _l18
	var _l21 := PackedByteArray()
	_l21.resize(_l9)
	for _l11 in _l7:
		for _l13 in _l6:
			var _l14 := (_l11 * _l6 + _l13) * 4
			var _l15 := 0.0
			var _l16 := 0.0
			var _l17 := 0.0
			var _l18 := 0.0
			for _l5 in range(-_l2, _l2 + 1):
				var _l19 := (clampi(_l11 + _l5, 0, _l7 - 1) * _l6 + _l13) * 4
				var _l20 := _l3[_l5 + _l2]
				_l15 += _l10[_l19] * _l20
				_l16 += _l10[_l19 + 1] * _l20
				_l17 += _l10[_l19 + 2] * _l20
				_l18 += _l10[_l19 + 3] * _l20
			_l21[_l14] = clampi(roundi(_l15), 0, 255)
			_l21[_l14 + 1] = clampi(roundi(_l16), 0, 255)
			_l21[_l14 + 2] = clampi(roundi(_l17), 0, 255)
			_l21[_l14 + 3] = clampi(roundi(_l18), 0, 255)
	_l0.set_data(_l6, _l7, false, Image.FORMAT_RGBA8, _l21)

static func tint_alpha(_l0: Color, darkest: Color) -> float:
	var _l1 := TINT_FROM
	while _l1 < 1.0:
		var over := darkest.lerp(Color.WHITE, _l1)
		over.a = 1.0
		if TygaZenTheme.contrast(_l0, over) >= TINT_INK:
			return _l1
		_l1 = snappedf(_l1 + TINT_STEP, 0.0001)
	return 1.0

static func over(_l0: Color, _l1: float) -> Color:
	var c := _l0.lerp(Color.WHITE, _l1)
	c.a = 1.0
	return c

const HUD_HIDDEN := 1.05
const HUD_STEP := 0.02
const FIELD_WHITE := 0.6

static func hud_contrast(_l0: float) -> float:
	return TygaZenTheme.contrast(over(Color.WHITE, _l0), over(Color.BLACK, _l0))

static func dark_ink(_l0: TygaZenTheme) -> Color:
	var _l1 := TygaZenTheme.NEAR_BLACK
	var _l2 := TygaZenTheme.luminance(_l1)
	for c in [_l0.ink, _l0.background, _l0.field_ink, _l0.secondary_ink]:
		var _l3 := Color(c.r, c.g, c.b, 1.0)
		var _l4 := TygaZenTheme.luminance(_l3)
		if _l4 < 0.05 and _l4 < _l2:
			_l1 = _l3
			_l2 = _l4
	return _l1

static func light_glass(_l0: TygaZenTheme, _l1: TygaZenTheme, _l2: Shot) -> Dictionary:
	var _l3: Color
	var _l4: Color
	var mean: Color
	if _l2 != null:
		_l3 = _l2.darkest
		_l4 = _l2.lightest
		mean = _l2.mean
	elif not _l0.dim_over_game:
		_l3 = Color(_l0.background.r, _l0.background.g, _l0.background.b, 1.0)
		_l4 = _l3
		mean = _l3
	else:
		_l3 = Color.BLACK
		_l4 = Color.WHITE
		mean = Color(-1, -1, -1, 1)
	var _l5 := dark_ink(_l1)
	var _l6 := tint_alpha(_l5, _l3)
	if _l2 == null and _l0.dim_over_game and _l0.glass_grab:
		while _l6 < 1.0 and hud_contrast(_l6) > HUD_HIDDEN:
			_l6 = minf(1.0, snappedf(_l6 + HUD_STEP, 0.0001))
	var _l7 := over(_l3, _l6)
	var _l8 := over(_l4, _l6)
	if mean.r < 0.0:
		mean = _l7.lerp(_l8, 0.5)
	var _l9 := over(mean, _l6)
	var _l10 := _l0.clone()
	var _l11 := func(c: Color) -> bool: return TygaZenTheme.contrast(c, _l7) >= 4.5 and TygaZenTheme.contrast(c, _l8) >= 4.5
	_l10.ink = _l1.ink if _l11.call(_l1.ink) else _l5
	_l10.heading = TygaZenTheme.readable(_l1.heading, 3.0, [_l7, _l8])
	_l10.muted = _l1.muted if _l11.call(_l1.muted) else TygaZenTheme.readable(_l1.muted, 4.5, [_l7, _l8])
	_l10.field_error = TygaZenTheme.readable(_l1.field_error, 4.5, [_l7, _l8])
	_l10.cell_stroke = TygaZenTheme.readable(_l1.cell_stroke, 3.0, [_l7, _l8])
	var _l12 := _l1.panel_stroke.lerp(Color.WHITE, 0.5)
	_l12.a = 1.0
	_l10.panel_stroke = _l12
	if _l10.text_shadow:
		_l10.text_shadow = TygaZenTheme.luminance(_l10.ink) > 0.5
	if TygaZenTheme.luminance(_l1.field) < 0.5:
		var _l13 := over(_l9, FIELD_WHITE)
		_l10.field = _l13
		_l10.field_ink = TygaZenTheme.readable(_l10.ink, 4.5, [_l13])
		_l10.field_stroke = TygaZenTheme.readable(_l1.field_stroke, 3.0, [_l13])
		_l10.cell_bg = _l13
	return {"theme": _l10, "alpha": _l6, "dark": _l7, "light": _l8, "fill": _l9}

class_name TygaZenMotion
extends RefCounted

class Events:
	extends RefCounted
	signal page_open(screen: String)
	signal page_close(screen: String)
	signal press(screen: String)
	signal success(screen: String, rect: Rect2)

static var events := Events.new()

static var platform_reduced := false
static var still := false
static var clock_override: Callable = Callable()

const OPEN_MS := 180.0
const CLOSE_MS := 140.0
const STEP_MS := 120.0
const PRESS_DOWN_MS := 60.0
const PRESS_UP_MS := 120.0
const BURST_MS := 600.0
const OPEN_FROM := 0.96
const PRESS_TO := 0.96
const PRESS_OVER := 1.02
const BURST_COUNT := 18

static func now_ms() -> float:
	return float(clock_override.call()) if clock_override.is_valid() else Time.get_ticks_usec() / 1000.0

static func reduced(_l0: TygaZenTheme) -> bool:
	return still or (_l0 != null and _l0.reduced_motion) or platform_reduced

static func speed(_l0: TygaZenTheme) -> float:
	return clampf(_l0.motion_speed if _l0 != null else 1.0, 0.5, 2.0)

static func dur(_l0: float, _l1: TygaZenTheme) -> float:
	return 0.0 if still else _l0 / speed(_l1)

static func _p(_l0: float, _l1: float) -> float:
	return 1.0 if _l1 <= 0.0 else _l0 / _l1

static func _k(_l0: TygaZenTheme, _l1: bool) -> float:
	return 0.0 if _l1 else clampf(_l0.motion_scale if _l0 != null else 1.0, 0.0, 1.0)

static func ease_out(_l0: float) -> float:
	_l0 = clampf(_l0, 0.0, 1.0)
	var _l1 := 1.0 - _l0
	return 1.0 - _l1 * _l1 * _l1

static func ease_in(_l0: float) -> float:
	_l0 = clampf(_l0, 0.0, 1.0)
	return _l0 * _l0 * _l0

static func smooth(_l0: float) -> float:
	_l0 = clampf(_l0, 0.0, 1.0)
	return _l0 * _l0 * (3.0 - 2.0 * _l0)

static func open(_l0: float, _l1: TygaZenTheme, _l2: bool) -> Vector2:
	var _l3 := ease_out(_p(_l0, dur(OPEN_MS, _l1)))
	return Vector2(1.0 - (1.0 - OPEN_FROM) * _k(_l1, _l2) * (1.0 - _l3), _l3)

static func close(_l0: float, _l1: TygaZenTheme, _l2: bool) -> Vector2:
	var _l3 := ease_in(_p(_l0, dur(CLOSE_MS, _l1)))
	return Vector2(1.0 - (1.0 - OPEN_FROM) * _k(_l1, _l2) * _l3, 1.0 - _l3)

static func step(_l0: float, _l1: TygaZenTheme) -> float:
	return ease_out(_p(_l0, dur(STEP_MS, _l1)))

static func press_down(_l0: float, _l1: TygaZenTheme, _l2: bool) -> float:
	return 1.0 - (1.0 - PRESS_TO) * _k(_l1, _l2) * ease_out(_p(_l0, dur(PRESS_DOWN_MS, _l1)))

static func press_up(_l0: float, _l1: float, _l2: TygaZenTheme, _l3: bool) -> float:
	var _l4 := _p(_l0, dur(PRESS_UP_MS, _l2))
	if _l4 >= 1.0:
		return 1.0
	var _l5 := 1.0 + (PRESS_OVER - 1.0) * _k(_l2, _l3)
	return lerpf(_l1, _l5, ease_out(_l4 / 0.5)) if _l4 < 0.5 else lerpf(_l5, 1.0, smooth((_l4 - 0.5) / 0.5))

static func particle(_l0: int, _l1: float, _l2: TygaZenTheme) -> Dictionary:
	var _l3 := _l1 * speed(_l2) / 1000.0
	var _l4 := _frac(_l0 * 0.618034)
	var _l5 := _frac(_l0 * 0.381966 + 0.17)
	var _l6 := lerpf(-168.0, -12.0, _l0 / float(BURST_COUNT - 1)) + (_l5 - 0.5) * 14.0
	var _l7 := 380.0 + 220.0 * _l4
	var _l8 := 1500.0
	var _l9 := deg_to_rad(_l6)
	var _l10 := cos(_l9) * _l7
	var _l11 := sin(_l9) * _l7
	var _l12 := _p(_l1, dur(BURST_MS, _l2))
	return {
		"at": Vector2(_l10 * _l3, _l11 * _l3 + 0.5 * _l8 * _l3 * _l3),
		"size": 7.0 + 6.0 * _l5,
		"tone": _l0 % 2,
		"square": _l0 % 3 == 0,
		"falling": _l11 + _l8 * _l3 > 0.0,
		"alpha": 0.0 if _l12 >= 1.0 else (1.0 if _l12 < 0.55 else 1.0 - smooth((_l12 - 0.55) / 0.45)),
	}

static func _frac(x: float) -> float:
	return x - floorf(x)

static func raise_open(_l0: String) -> void:
	events.page_open.emit(_l0)

static func raise_close(_l0: String) -> void:
	events.page_close.emit(_l0)

static func raise_press(_l0: String) -> void:
	events.press.emit(_l0)

static func raise_success(_l0: String, _l1: Rect2) -> void:
	events.success.emit(_l0, _l1)

static func grounds(_l0: TygaZenTheme) -> Array:
	var _l1 := _l0.background
	_l1.a = 1.0
	var _l2 := _l1.lerp(Color(_l0.panel.r, _l0.panel.g, _l0.panel.b, 1.0), clampf(_l0.panel.a, 0.0, 1.0))
	_l2.a = 1.0
	return [_l1, _l2]

static func tone(_l0: Color, _l1: TygaZenTheme) -> Color:
	var _l2 := grounds(_l1)
	var _l3 := func(x: Color) -> float: return minf(TygaZenTheme.contrast(x, _l2[0]), TygaZenTheme.contrast(x, _l2[1]))
	_l0.a = 1.0
	if _l3.call(_l0) >= 3.0:
		return _l0
	var _l4 := _l1.ink
	_l4.a = 1.0
	if _l3.call(_l4) >= 3.0:
		return _l4
	return Color.WHITE if _l3.call(Color.WHITE) >= _l3.call(Color.BLACK) else Color.BLACK

class Springs:
	extends RefCounted
	var _live := {}

	func down(_l0: Control) -> void:
		if _l0 == null:
			return
		_live[_l0] = [TygaZenMotion.now_ms(), -1.0, 1.0, -1.0]

	func up(_l0: Control, _l1: TygaZenTheme, _l2: bool) -> void:
		if _l0 == null or not _live.has(_l0) or _live[_l0][1] >= 0.0:
			return
		var _l3: Array = _live[_l0]
		var _l4 := TygaZenMotion.now_ms()
		_l3[2] = TygaZenMotion.press_down(_l4 - _l3[0], _l1, _l2)
		_l3[1] = _l4

	func tap(_l0: Control, _l1: TygaZenTheme) -> void:
		down(_l0)
		if _l0 != null:
			_live[_l0][3] = TygaZenMotion.dur(TygaZenMotion.PRESS_DOWN_MS, _l1)

	func active() -> bool:
		return not _live.is_empty()

	func apply(_l0: TygaZenTheme, _l1: bool) -> void:
		var _l2 := TygaZenMotion.now_ms()
		var _l3 := []
		for _l4 in _live:
			if not is_instance_valid(_l4) or not _l4.is_inside_tree():
				_l3.append(_l4)
				continue
			var _l5: Array = _live[_l4]
			if _l5[1] < 0.0 and _l5[3] >= 0.0 and _l2 - _l5[0] >= _l5[3]:
				_l5[2] = TygaZenMotion.press_down(_l5[3], _l0, _l1)
				_l5[1] = _l5[0] + _l5[3]
			var _l6: float = TygaZenMotion.press_down(_l2 - _l5[0], _l0, _l1) if _l5[1] < 0.0 \
				else TygaZenMotion.press_up(_l2 - _l5[1], _l5[2], _l0, _l1)
			_l4.pivot_offset = _l4.size * 0.5
			_l4.scale = Vector2(_l6, _l6)
			if _l5[1] >= 0.0 and _l2 - _l5[1] >= TygaZenMotion.dur(TygaZenMotion.PRESS_UP_MS, _l0):
				_l4.scale = Vector2.ONE
				_l3.append(_l4)
		for _l4 in _l3:
			_live.erase(_l4)

	func clear() -> void:
		_live.clear()

class Burst:
	extends RefCounted
	const FRONT_NAME := "tz-burst-front"
	const BACK_NAME := "tz-burst-back"
	var front := _Layer.new()
	var back := _Layer.new()
	var start_ms := 0.0
	var origin := Vector2.ZERO
	var theme: TygaZenTheme
	var tone_a := Color.WHITE
	var tone_b := Color.WHITE
	var over := false

	func _init(_l0: Vector2, _l1: TygaZenTheme, _l2: float) -> void:
		origin = _l0
		theme = _l1
		start_ms = _l2
		tone_a = TygaZenMotion.tone(_l1.accent, _l1)
		tone_b = TygaZenMotion.tone(_l1.heading, _l1)
		front.name = FRONT_NAME
		back.name = BACK_NAME
		for _l3 in [front, back]:
			_l3.burst = self
			_l3.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_l3.set_anchors_preset(Control.PRESET_FULL_RECT)

	func attach(_l0: Control) -> void:
		if _l0 == null or over or not is_instance_valid(front) or not is_instance_valid(back):
			over = true
			return
		for _l1 in [front, back]:
			if _l1.get_parent() != null:
				_l1.get_parent().remove_child(_l1)
		_l0.add_child(back)
		_l0.move_child(back, 0)
		_l0.add_child(front)

	func tick() -> void:
		if over:
			return
		var _l0 := TygaZenMotion.now_ms() - start_ms
		if _l0 >= TygaZenMotion.dur(TygaZenMotion.BURST_MS, theme):
			over = true
			for _l1 in [front, back]:
				if is_instance_valid(_l1):
					_l1.queue_free()
			return
		if not is_instance_valid(front) or not is_instance_valid(back):
			over = true
			return
		front.queue_redraw()
		back.queue_redraw()

	func dots(_l0: bool) -> Array:
		var _l1 := TygaZenMotion.now_ms() - start_ms
		var _l2 := []
		if _l1 < 0.0 or over:
			return _l2
		for _l3 in TygaZenMotion.BURST_COUNT:
			var _l4 := TygaZenMotion.particle(_l3, _l1, theme)
			if _l4["falling"] == _l0:
				_l4["i"] = _l3
				_l4["ms"] = _l1
				_l2.append(_l4)
		return _l2

	class _Layer:
		extends Control
		var burst

		func _draw() -> void:
			if burst == null:
				return
			for _l0 in burst.dots(self == burst.back):
				var _l1: Color = burst.tone_a if _l0["tone"] == 0 else burst.tone_b
				_l1.a = _l0["alpha"]
				var _l2: Vector2 = burst.origin + _l0["at"]
				var _l3: float = _l0["size"]
				if _l0["square"]:
					draw_set_transform(_l2, deg_to_rad(_l0["ms"] * 0.6 + _l0["i"] * 20.0))
					draw_rect(Rect2(Vector2(-_l3, -_l3) * 0.5, Vector2(_l3, _l3)), _l1)
					draw_set_transform(Vector2.ZERO)
				else:
					draw_circle(_l2, _l3 * 0.5, _l1)

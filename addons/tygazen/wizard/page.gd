class_name TygaZenPage
extends RefCounted

const TT := TygaZenTheme.TextTier

const GUTTER := 16.0
const PHONE_SIDE_MAX := 560.0
const TABLET_SHARE := 0.75
const DESKTOP_SHARE := 0.4
const TABLET_MIN := 560.0
const TABLET_MAX := 720.0
const DESKTOP_MIN := 640.0
const DESKTOP_MAX := 960.0
const SCRIM_ALPHA := 0.4

static func tier(_l0: float, _l1: float) -> int:
	if minf(_l0, _l1) < 600.0:
		return TT.PHONE
	return TT.TABLET if _l0 <= 1024.0 else TT.DESKTOP

static func column_width(_l0: float, _l1: float) -> float:
	var _l2 := maxf(0.0, floorf(_l0 - 2.0 * GUTTER))
	var _l3 := tier(_l0, _l1)
	if _l3 == TT.PHONE:
		return minf(_l2, PHONE_SIDE_MAX) if _l0 > _l1 else _l2
	if _l3 == TT.TABLET:
		return minf(_l2, _round(clampf(_l0 * TABLET_SHARE, TABLET_MIN, TABLET_MAX)))
	return minf(_l2, _round(clampf(_l0 * DESKTOP_SHARE, DESKTOP_MIN, DESKTOP_MAX)))

static func _round(_l0: float) -> float:
	return floorf(_l0 + 0.5)

static func default_page(_l0: Color) -> Color:
	var _l1 := TygaZenTheme.contrast(_l0, Color.BLACK) > TygaZenTheme.contrast(_l0, Color.WHITE)
	var _l2 := _l0.lerp(Color.BLACK, 0.08 if _l1 else 0.45)
	return Color(roundf(_l2.r * 255.0) / 255.0, roundf(_l2.g * 255.0) / 255.0, roundf(_l2.b * 255.0) / 255.0, 1.0)

static func page_color(_l0: TygaZenTheme) -> Color:
	if _l0.page.a > 0.0:
		return Color(_l0.page, 1.0)
	var _l1 := Color(TygaZenTheme.DEFAULT_BACKGROUND)
	var _l2 := absf(_l0.background.r - _l1.r) + absf(_l0.background.g - _l1.g) + absf(_l0.background.b - _l1.b) > 0.004
	return Color(_l0.background, 1.0) if _l2 else default_page(_l0.panel)

static func scrim(_l0: TygaZenTheme, _l1: Color) -> Color:
	return _l0.page_scrim if _l0.page_scrim.a > 0.0 else Color(_l1, SCRIM_ALPHA)

static func window_points(_l0: Vector2) -> Vector2:
	return TygaZenDevice.viewport_pt(_l0)

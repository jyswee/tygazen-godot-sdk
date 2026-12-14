class_name TygaZenDevice
extends RefCounted

const TT := TygaZenTheme.TextTier

static var profile: Dictionary = {}

const TABLET_REF := 860.0
const TABLET_MAX_K := 1.2
const PHONE_MAX_SHORT := 600.0

static func _legacy() -> Array:
	return TygaZenWizardScreen.device_override

static func overridden() -> bool:
	return not profile.is_empty() or _legacy().size() == 2

static func os_name() -> String:
	if profile.has("os"):
		return str(profile["os"])
	return OS.get_name()

static func dpi() -> float:
	if profile.has("dpi"):
		return float(profile["dpi"])
	if _legacy().size() == 2:
		return float(_legacy()[0])
	return float(DisplayServer.screen_get_dpi())

static func mobile() -> bool:
	if profile.has("mobile"):
		return bool(profile["mobile"])
	if _legacy().size() == 2:
		return bool(_legacy()[1])
	return OS.has_feature("mobile")

static func px_per_pt() -> float:
	if profile.has("scale"):
		return maxf(0.01, float(profile["scale"]))
	if _legacy().size() == 2:
		return maxf(0.01, float(_legacy()[0]) / 160.0)
	var _l0 := OS.get_name()
	if _l0 == "Android":
		var _l1 := float(DisplayServer.screen_get_dpi())
		return _l1 / 160.0 if _l1 > 0.0 else 1.0
	var _l2 := DisplayServer.screen_get_scale()
	return _l2 if _l2 > 0.0 else 1.0

static func window_px(_l0: Vector2) -> Vector2:
	if profile.has("window"):
		var _l1: Vector2 = Vector2(profile["window"])
		if _l1.x > 0.0 and _l1.y > 0.0:
			return _l1
	if overridden():
		return _l0
	var _l2 := Vector2(DisplayServer.window_get_size())
	return _l2 if _l2.x > 0.0 and _l2.y > 0.0 else _l0

static func px_per_vp(_l0: Vector2) -> float:
	var _l1 := window_px(_l0)
	return minf(_l1.x / maxf(1.0, _l0.x), _l1.y / maxf(1.0, _l0.y))

static func pt_per_vp(_l0: Vector2) -> float:
	return px_per_vp(_l0) / px_per_pt()

static func viewport_pt(_l0: Vector2) -> Vector2:
	return _l0 * pt_per_vp(_l0)

static func device_class(_l0: Vector2) -> int:
	if mobile():
		var _l1 := viewport_pt(_l0)
		return TT.PHONE if minf(_l1.x, _l1.y) < PHONE_MAX_SHORT else TT.TABLET
	return TygaZenTheme.text_tier_for(roundi(_l0.x), roundi(_l0.y), dpi(), false)

static func unit_pt(_l0: Vector2) -> float:
	if device_class(_l0) != TT.TABLET:
		return 1.0
	var _l1 := viewport_pt(_l0)
	return clampf(minf(_l1.x, _l1.y) / TABLET_REF, 1.0, TABLET_MAX_K)

static func panel_scale(_l0: Vector2, _l1: bool = true) -> float:
	var _l2 := maxf(1.0, _l0.x)
	var _l3 := maxf(1.0, _l0.y)
	if mobile():
		var _l4 := unit_pt(_l0) if _l1 else 1.0
		return _l4 / pt_per_vp(_l0)
	var _l5 := _l3 / 800.0 if _l2 > _l3 else sqrt((_l2 / 390.0) * (_l3 / 844.0))
	return _l5

static func log_line(_l0: String, _l1: Vector2, _l2: float, _l3: int) -> String:
	var _l4 := window_px(_l1)
	return "[Tygazen] %s: viewport %dx%d, window %dx%d px, dpi %d, screen scale %.2f, %.3f pt a viewport px, panel scale %.3f (1 unit = %.2f pt), %s, tier %s%s" % [
		_l0, roundi(_l1.x), roundi(_l1.y), roundi(_l4.x), roundi(_l4.y), roundi(dpi()), px_per_pt(), pt_per_vp(_l1), _l2,
		_l2 * pt_per_vp(_l1), ["phone", "tablet", "desktop"][device_class(_l1)], ["phone", "tablet", "desktop"][_l3],
		" (override)" if overridden() else ""]

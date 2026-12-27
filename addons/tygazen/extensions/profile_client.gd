class_name TygaZenProfileClient
extends RefCounted

const MODULE := "profile"
const PREFIX := "/api/v1/players"

const ERRORS: Array[String] = [
	"personaKey_invalid", "guest_unverified", "not_a_member_of_this_title", "not found",
	"unknown_field", "nothing_to_change",
	"display_name_invalid", "display_name_required", "display_name_too_long", "display_name_reserved",
	"country_invalid",
	"handle_invalid", "handle_length", "handle_reserved", "handle_taken",
	"face_invalid", "face_family_not_offered",
	"title_has_no_covers", "cover_unknown",
	"profile_rate_limited", "profile_write_failed", "profile_face_failed", "profile_cover_failed",
]

const GROUPS: Array[String] = ["hair", "eyes", "mouth", "clothing", "glasses", "hat", "beard", "accessories"]
const NULLABLE: Array[String] = ["hair", "glasses", "hat", "beard", "accessories"]
const COLORS: Array[String] = ["skinColor", "hairColor", "eyesColor", "mouthColor", "clothingColor", "glassesColor",
	"hatColor", "accessoriesColor"]
const FIELDS: Array[String] = ["displayName", "country", "handle"]

const NOT_CONFIGURED_DETAIL := "set TygaZenGameCenterConfig.profile_proxy_url to your backend (it forwards with a " \
	+ "profile:write key), or run editor/server tooling with TYGAZEN_GAME_KEY. A key must never ship in a player build."

var client: TygaZenGameCenterClient

func _init(_l0: TygaZenGameCenterClient) -> void:
	client = _l0

func _proxy() -> String:
	return client.config.profile_proxy_url if client != null and client.config != null else ""

static func configured(_l0: TygaZenGameCenterConfig) -> bool:
	return _l0 != null and (not _l0.profile_proxy_url.strip_edges().is_empty()
		or not TygaZenClipsRuntime.tooling_game_key().is_empty())

static func _path(_l0: String, _l1: String) -> String:
	return "/" + _l0.uri_encode() + "/profile" + _l1

func update(_l0: String, _l1: Dictionary) -> TygaZenProfileResult:
	if _l0.is_empty():
		return TygaZenProfileResult.refused("personaKey-required")
	var _l2 := update_body(_l1)
	if _l2.is_empty():
		return TygaZenProfileResult.refused("nothing-to-change", "pass displayName, country and/or handle")
	return await _send(HTTPClient.METHOD_PATCH, _path(_l0, ""), _l2)

static func update_body(_l0: Dictionary) -> Dictionary:
	var _l1 := {}
	for _l2 in FIELDS:
		if _l0.has(_l2):
			_l1[_l2] = _l0[_l2]
	return _l1

func set_handle(_l0: String, _l1: Variant) -> TygaZenProfileResult:
	if _l0.is_empty():
		return TygaZenProfileResult.refused("personaKey-required")
	if not (_l1 is String):
		return TygaZenProfileResult.refused("handle-required", "handle is a String")
	return await _send(HTTPClient.METHOD_PATCH, _path(_l0, ""), {"handle": _l1})

func set_face(_l0: String, _l1: Variant) -> TygaZenProfileResult:
	if _l0.is_empty():
		return TygaZenProfileResult.refused("personaKey-required")
	var _l2: Variant = face_body(_l1)
	if _l2 == null:
		return TygaZenProfileResult.refused("face-required", "pass {pixel: {seed, parts, colors}}, {spine} or {fighter}")
	return await _send(HTTPClient.METHOD_PUT, _path(_l0, "/face"), _l2)

func set_cover(_l0: String, _l1: Variant) -> TygaZenProfileResult:
	if _l0.is_empty():
		return TygaZenProfileResult.refused("personaKey-required")
	if _l1 != null and (not (_l1 is String) or (_l1 as String).is_empty()):
		return TygaZenProfileResult.refused("cover-required", "pass a cover id of this game's catalogue, or null to clear")
	return await _send(HTTPClient.METHOD_PUT, _path(_l0, "/cover"), {"id": _l1})

func cover(_l0: String) -> TygaZenProfileResult:
	if _l0.is_empty():
		return TygaZenProfileResult.refused("personaKey-required")
	return await _send(HTTPClient.METHOD_GET, _path(_l0, ""), null)

static func face_body(_l0: Variant) -> Variant:
	if _l0 is TygaZenPixelConfig:
		return {"pixel": pixel_face(_l0)}
	if not (_l0 is Dictionary):
		return null
	var _l1: Dictionary = _l0
	if _l1.get("spine") is Dictionary:
		return {"spine": _l1["spine"]}
	if _l1.get("fighter") != null and str(_l1["fighter"]) != "":
		return {"fighter": str(_l1["fighter"])}
	if _l1.get("pixel") is Dictionary or _l1.get("pixel") is TygaZenPixelConfig:
		return {"pixel": pixel_face(_l1["pixel"])}
	if _l1.has("seed") or _l1.has("parts") or _l1.has("colors"):
		return {"pixel": pixel_face(_l1)}
	return null

static func pixel_face(_l0: Variant) -> Dictionary:
	var _l1: Dictionary = {}
	if _l0 is TygaZenPixelConfig:
		var _l2 := {}
		for _l3 in _l0.colors:
			_l2[TygaZenPixelConfig.hub_color_key(str(_l3))] = _l0.colors[_l3]
		_l1 = {"seed": _l0.seed, "parts": _l0.parts, "colors": _l2, "patch": _l0.patch}
	elif _l0 is Dictionary:
		_l1 = _l0
	var _l4: Dictionary = _l1["parts"] if _l1.get("parts") is Dictionary else {}
	var _l3: Dictionary = _l1["colors"] if _l1.get("colors") is Dictionary else {}
	var _l5 := {}
	var _l2 := {}
	for _l6 in GROUPS:
		if not _l4.has(_l6):
			continue
		var _l7: Variant = _l4[_l6]
		if _l7 == null or str(_l7) == "" or str(_l7) == "none":
			if _l6 in NULLABLE:
				_l5[_l6] = null
		else:
			_l5[_l6] = _text(_l7)
	for _l8 in COLORS:
		var _l7: Variant = _l3.get(_l8, _l3.get(TygaZenPixelConfig.color_group(_l8)))
		if _l7 == null or str(_l7) == "":
			continue
		_l2[_l8] = str(_l7).trim_prefix("#").to_lower()
	var _l9: Variant = _l1.get("seed")
	var _l10 := {"seed": "" if _l9 == null else _text(_l9), "parts": _l5, "colors": _l2}
	if _l1.get("patch") is Array and not _l1["patch"].is_empty():
		var _l11 := []
		for _l12 in _l1["patch"]:
			if _l12 is Array:
				var _l13 := []
				for _l7 in _l12.slice(0, 3):
					_l13.append(_whole(_l7))
				_l11.append(_l13)
			else:
				_l11.append(_l12)
		_l10["patch"] = _l11
	return _l10

static func _whole(_l0: Variant) -> Variant:
	return int(_l0) if _l0 is float and is_equal_approx(_l0, roundf(_l0)) and absf(_l0) < 9.0e15 else _l0

static func _text(_l0: Variant) -> String:
	return str(_whole(_l0))

func _send(_l0: int, _l1: String, _l2: Variant) -> TygaZenProfileResult:
	if client == null or client.config == null:
		return TygaZenProfileResult.refused("profile-not-configured", "TygaZen.Init was not called")
	if not configured(client.config):
		return TygaZenProfileResult.refused("profile-not-configured", NOT_CONFIGURED_DETAIL)
	var _l3: Dictionary = await TygaZenExtensionTransport.fetch(client, MODULE, _proxy(), PREFIX, _l1,
		JSON.stringify(_l2, "", false) if _l2 is Dictionary else "", _l0)
	var _l4: Variant = _l3.get("headers")
	return result_of(_l3, _l4 if _l4 is PackedStringArray else PackedStringArray())

static func result_of(_l0: Dictionary, _l1: PackedStringArray = PackedStringArray(), _l2 := -1.0) -> TygaZenProfileResult:
	var _l3 := TygaZenProfileResult.new()
	_l3.status = int(_l0.get("status", 0))
	var _l4 := str(_l0.get("error", ""))
	if _l4 == TygaZenGameCenterClient.TRANSPORT or (_l3.status == 0 and not _l0.get("ok", false)):
		_l3.error = _l4 if not _l4.is_empty() else TygaZenGameCenterClient.TRANSPORT
		_l3.detail = str(_l0.get("detail", ""))
		return _l3
	var _l5: Variant = _l0.get("data")
	if not _l0.get("ok", false):
		_l3.error = "http"
		if _l5 is Dictionary and _l5.get("error") is String:
			_l3.code = _l5["error"]
		_l3.detail = _l3.code
		if _l5 is Dictionary and _l5.get("message") is String:
			_l3.message = _l5["message"]
		_l3.retry_after = retry_after_of(header(_l1, "Retry-After"), _l2)
		return _l3
	_l3.ok = true
	if _l5 is Dictionary:
		_l3.data = _l5
		_l3.data.erase("ok")
		_l3.persona_key = str(_l5.get("personaKey", "")) if _l5.get("personaKey") != null else ""
		_l3.schema_version = int(_l5["schemaVersion"]) if _l5.get("schemaVersion") is int or _l5.get("schemaVersion") is float else 0
		_l3.served_at = str(_l5.get("servedAt", "")) if _l5.get("servedAt") != null else ""
		_l3.profile = _l5["profile"] if _l5.get("profile") is Dictionary else {}
		_l3.has_cover = _l3.profile.has("cover")
		_l3.cover = TygaZenCovers.cover(_l3.profile.get("cover"))
	return _l3

static func header(_l0: PackedStringArray, _l1: String) -> String:
	var _l2 := _l1.to_lower()
	for _l3 in _l0:
		var _l4 := _l3.find(":")
		if _l4 > 0 and _l3.substr(0, _l4).strip_edges().to_lower() == _l2:
			return _l3.substr(_l4 + 1).strip_edges()
	return ""

const _MONTHS := ["jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"]

static func retry_after_of(_l0: String, _l1 := -1.0) -> int:
	var _l2 := _l0.strip_edges()
	if _l2.is_empty():
		return -1
	if _l2.is_valid_int() and not _l2.begins_with("-") and not _l2.begins_with("+"):
		return int(_l2)
	var _l3 := http_date(_l2)
	if _l3 < 0.0:
		return -1
	var _l4 := _l1 if _l1 >= 0.0 else Time.get_unix_time_from_system()
	return maxi(0, ceili(_l3 - _l4))

static func http_date(_l0: String) -> float:
	var _l1 := -1
	var _l2 := -1
	var _l3 := -1
	var _l4 := PackedStringArray()
	for _l5 in _l0.replace(",", " ").replace("-", " ").split(" ", false):
		var _l6: String = _l5.strip_edges()
		if _l6.contains(":"):
			_l4 = _l6.split(":")
		elif _l6.is_valid_int():
			if _l1 < 0 and _l6.length() <= 2:
				_l1 = int(_l6)
			elif _l3 < 0:
				_l3 = int(_l6)
		elif _l6.length() == 3 and _MONTHS.has(_l6.to_lower()):
			_l2 = _MONTHS.find(_l6.to_lower()) + 1
	if _l3 >= 0 and _l3 < 100:
		_l3 += 2000 if _l3 < 70 else 1900
	if _l1 < 1 or _l2 < 1 or _l3 < 1970 or _l4.size() != 3:
		return -1.0
	var _l7 := {"year": _l3, "month": _l2, "day": _l1, "hour": int(_l4[0]), "minute": int(_l4[1]), "second": int(_l4[2])}
	return float(Time.get_unix_time_from_datetime_dict(_l7))

const BUSY := "Tygazen is busy right now. Try again in a minute."

static func save_message(_l0: TygaZenProfileResult) -> String:
	if _l0 == null:
		return ""
	if _l0.ok:
		return "Saved to your Tygazen."
	match (_l0.code if not _l0.code.is_empty() else _l0.error):
		"profile_rate_limited":
			return ("Too many changes. Try again in %d min." % maxi(1, ceili(_l0.retry_after / 60.0))) if _l0.has_retry_after() \
				else "Too many changes. Try again later."
		"face_invalid":
			return ("This face could not be saved: " + _l0.message) if not _l0.message.is_empty() else "This face could not be saved."
		"face_family_not_offered":
			return "This kind of face is not offered here."
		"guest_unverified":
			return "Confirm your email to save your face."
		"gamecenter_unavailable":
			return BUSY
		"not_a_member_of_this_title":
			return "Sign in to this game to save your face."
		"not found":
			return "This Tygazen was not found."
		"transport":
			return "Could not reach the game center. Try again."
		"profile-not-configured", "personaKey-required":
			return "Kept on this device."
	return "Your face could not be saved. Try again."

static func save_state(_l0: TygaZenProfileResult) -> String:
	return "saved" if _l0.ok else ("device" if _l0.device else "failed")

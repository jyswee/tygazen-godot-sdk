class_name TygaZenTitleClient
extends RefCounted

const MODULE := "title"

var client: TygaZenGameCenterClient

func _init(_l0: TygaZenGameCenterClient) -> void:
	client = _l0

static func config_query(_l0 := "", version := "") -> String:
	var _l1 := PackedStringArray()
	if not _l0.is_empty():
		_l1.append("platform=" + TygaZenExtensionTransport.esc(_l0))
	if not version.is_empty():
		_l1.append("version=" + TygaZenExtensionTransport.esc(version))
	return "&".join(_l1)

func config(_l0 := "", version := "") -> Dictionary:
	var _l1: String = client.config.title_proxy_url if client != null and client.config != null else ""
	return await TygaZenExtensionTransport.read(client, MODULE, "/api/v1/title/config", _l1, "/config",
		"/api/v1/title/config/public", config_query(_l0, version))

static func _s(_l0: Variant, _l1: String) -> String:
	return str(_l0[_l1]) if _l0 is Dictionary and _l0.get(_l1) != null else ""

static func has_notice(_l0: Variant) -> bool:
	return _l0 is Dictionary and _l0.get("notice") is Dictionary and not _s(_l0["notice"], "message").is_empty()

static func has_update(_l0: Variant) -> bool:
	return _l0 is Dictionary and _l0.get("update") is Dictionary and not _s(_l0["update"], "platform").is_empty()

static func switch_on(_l0: Variant, _l1: String) -> bool:
	return _l0 is Dictionary and _l0.get("switches") is Dictionary and _l0["switches"].get(_l1) == true

static func has_switch(_l0: Variant, _l1: String) -> bool:
	return _l0 is Dictionary and _l0.get("switches") is Dictionary and _l0["switches"].has(_l1)

static func version(_l0: Variant, _l1: String) -> Variant:
	if not (_l0 is Dictionary and _l0.get("versions") is Dictionary):
		return null
	var _l2: Variant = _l0["versions"].get(_l1)
	return _l2 if _l2 is Dictionary else null

static func has_launch_date(_l0: Variant) -> bool:
	return not _s(_l0, "launchedAt").is_empty()

static func launched(_l0: Variant, _l1 := -1.0) -> bool:
	return _at_or_past(_s(_l0, "launchedAt"), _l1)

static func founders_closed(_l0: Variant, _l1 := -1.0) -> bool:
	var _l2 := _s(_l0, "foundersCloseAt")
	return _at_or_past(_l2 if not _l2.is_empty() else _s(_l0, "launchedAt"), _l1)

static func _at_or_past(_l0: String, _l1: float) -> bool:
	var _l2 := iso_unix(_l0)
	if _l2 == null:
		return false
	var _l3 := Time.get_unix_time_from_system() if _l1 < 0 else _l1
	return _l3 >= float(_l2)

static func iso_unix(_l0: String) -> Variant:
	var _l1 := _l0.strip_edges()
	if _l1.length() < 10:
		return null
	var _l2 := 0
	var _l3 := _l1
	if _l3.ends_with("Z") or _l3.ends_with("z"):
		_l3 = _l3.left(_l3.length() - 1)
	elif _l3.length() > 19 and (_l3[_l3.length() - 6] == "+" or _l3[_l3.length() - 6] == "-") and _l3[_l3.length() - 3] == ":":
		var _l4 := 1 if _l3[_l3.length() - 6] == "+" else -1
		_l2 = _l4 * (int(_l3.substr(_l3.length() - 5, 2)) * 3600 + int(_l3.substr(_l3.length() - 2, 2)) * 60)
		_l3 = _l3.left(_l3.length() - 6)
	var _l5 := _l3.find(".")
	if _l5 >= 0:
		_l3 = _l3.left(_l5)
	var _l6 := Time.get_datetime_dict_from_datetime_string(_l3, false)
	if _l6.is_empty() or int(_l6.get("year", 0)) == 0:
		return null
	if not _l3.contains("T") and not _l3.contains(" "):
		_l6["hour"] = 0
		_l6["minute"] = 0
		_l6["second"] = 0
	return Time.get_unix_time_from_datetime_dict(_l6) - _l2

class_name TygaZenFoundersClient
extends RefCounted

const MODULE := "founders"
const PREFIX := "/api/v1/players"
const TIERS := ["founder", "recruiter"]

var client: TygaZenGameCenterClient

func _init(_l0: TygaZenGameCenterClient) -> void:
	client = _l0

func standing(_l0: String) -> Variant:
	if _l0.is_empty():
		return TygaZenGameCenterClient.fail("personaKey-required")
	var _l1: String = client.config.care_proxy_url if client != null and client.config != null else ""
	var _l2: Dictionary = await TygaZenExtensionTransport.fetch(client, MODULE, _l1, PREFIX,
		"/" + _l0.uri_encode() + "/standing")
	if _l2["ok"]:
		var _l3: Variant = _l2["data"]
		if _l3 is Dictionary and _l3.get("standing") is Dictionary:
			return _l3["standing"]
		_l2 = TygaZenGameCenterClient.fail("malformed", "no standing object in the answer", int(_l2["status"]))
		return _l2
	if int(_l2["status"]) == 404 and _l2["data"] is Dictionary:
		return null
	if _l2["error"] == TygaZenGameCenterClient.NOT_LIVE and int(_l2["status"]) == 200:
		return TygaZenGameCenterClient.fail("malformed", _l2["detail"], 200)
	return _l2

func of(_l0: String) -> Variant:
	var _l1: Variant = await standing(_l0)
	if _l1 == null or failed(_l1):
		return _l1
	var _l2: Variant = _l1.get("earlySupporter")
	return _l2 if _l2 is Dictionary else null

func is_founder(_l0: String) -> bool:
	var _l1: Variant = await of(_l0)
	return _l1 is Dictionary and not failed(_l1) and _l1.get("tier") in TIERS

static func failed(_l0: Variant) -> bool:
	return _l0 is Dictionary and _l0.get("ok") == false and _l0.has("error")

const LOOKUP_MAX := 200
const NOT_CONFIGURED := "founders-not-configured"

static func wall_query(_l0: Dictionary = {}) -> Variant:
	var _l1 := PackedStringArray()
	var _l2 := str(_l0.get("order", "")) if _l0.get("order") != null else ""
	if not _l2.is_empty():
		_l1.append("order=" + TygaZenExtensionTransport.esc(_l2))
	var _l3 := int(_l0.get("limit", 0)) if _l0.get("limit") != null else 0
	if _l3 > 0:
		_l1.append("limit=" + str(_l3))
	var _l4 := str(_l0.get("cursor", "")) if _l0.get("cursor") != null else ""
	if not _l4.is_empty():
		_l1.append("cursor=" + TygaZenExtensionTransport.esc(_l4))
	var _l5 := str(_l0.get("test", "")) if _l0.get("test") != null else ""
	if not _l5.is_empty():
		if _l5 != "include" and _l5 != "exclude":
			return null
		_l1.append("test=" + _l5)
	return "&".join(_l1)

func wall(_l0: Dictionary = {}) -> Dictionary:
	var _l1: Variant = wall_query(_l0)
	if _l1 == null:
		return TygaZenGameCenterClient.fail("test-invalid", "test is include or exclude")
	var _l2: String = client.config.founders_proxy_url if client != null and client.config != null else ""
	var _l3: Dictionary = await TygaZenExtensionTransport.read(client, MODULE, "/api/v1/founders", _l2, "",
		"/api/v1/founders/public", _l1)
	if _l3["ok"] and _l3["data"] is Dictionary:
		var _l4: Dictionary = _l3["data"]
		if not (_l4.get("rows") is Array):
			_l4["rows"] = []
		for _l5 in _l4["rows"]:
			if _l5 is Dictionary:
				_l5["test"] = _l5.get("test") == true
		if not (_l4.get("count") is Dictionary):
			_l4["count"] = {"founders": 0, "recruiters": 0, "total": 0, "unlinked": 0, "test": 0}
	return _l3

static func has_more(_l0: Variant) -> bool:
	return _l0 is Dictionary and _l0.get("nextCursor") is String and not _l0["nextCursor"].is_empty()

func lookup(_l0: Array, _l1 := "") -> Dictionary:
	var _l2 := PackedStringArray()
	for _l3 in _l0:
		var _l4 := str(_l3).strip_edges() if _l3 != null else ""
		if not _l4.is_empty() and not _l2.has(_l4):
			_l2.append(_l4)
	if _l2.is_empty():
		return _lookup_fail("persona-keys-required")
	if _l2.size() > LOOKUP_MAX:
		return _lookup_fail("too-many-persona-keys", "at most %d per call" % LOOKUP_MAX)
	if not _l1.is_empty() and _l1 != "include" and _l1 != "exclude":
		return _lookup_fail("test-invalid", "test is include or exclude")
	var _l5 := "personaKeys=" + TygaZenExtensionTransport.esc(",".join(_l2)) + ("" if _l1.is_empty() else "&test=" + _l1)
	var _l6: String = client.config.founders_proxy_url if client != null and client.config != null else ""
	var _l7: Dictionary = await TygaZenExtensionTransport.read(client, MODULE, "/api/v1/founders/lookup", _l6, "/lookup",
		"", _l5, "Founders.Lookup needs TYGAZEN_GAME_KEY tooling or TygaZenGameCenterConfig.founders_proxy_url; " +
		"it has no keyless twin.")
	var _l8 := {"ok": false, "byPersonaKey": {}, "error": "", "status": int(_l7.get("status", 0))}
	if not _l7["ok"]:
		_l8["error"] = _l7["error"]
		_l8["detail"] = _l7.get("detail", "")
		return _l8
	var _l9: Variant = _l7["data"].get("earlySupporter") if _l7["data"] is Dictionary else null
	if not (_l9 is Dictionary):
		_l8["error"] = "malformed"
		_l8["detail"] = "no earlySupporter map in the response"
		return _l8
	for _l3 in _l9:
		_l8["byPersonaKey"][_l3] = _l9[_l3] if _l9[_l3] is Dictionary else null
	_l8["ok"] = true
	return _l8

static func _lookup_fail(_l0: String, _l1 := "") -> Dictionary:
	return {"ok": false, "byPersonaKey": {}, "error": _l0, "detail": _l1, "status": 0}

func set_wall_visible(_l0: String, _l1: bool) -> Dictionary:
	if _l0.is_empty():
		return TygaZenExtensionTransport.refuse("personaKey-required")
	var _l2 := "{\"personaKey\":\"" + _l0.replace("\\", "").replace("\"", "") + "\",\"visible\":" + ("true" if _l1 else "false") + "}"
	var _l3: String = client.config.founders_proxy_url if client != null and client.config != null else ""
	var _l4: Dictionary = await TygaZenExtensionTransport.fetch(client, MODULE, _l3, "/api/v1/founders", "/wall-visibility",
		_l2, HTTPClient.METHOD_PUT)
	if _l4["ok"] and _l4["data"] is Dictionary:
		var _l5: Dictionary = _l4["data"]
		_l5["visible"] = _l5.get("visible") == true
		_l5["changed"] = _l5.get("changed") == true
	return _l4

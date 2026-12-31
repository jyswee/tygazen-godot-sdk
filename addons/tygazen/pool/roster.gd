class_name TygaZenRoster
extends RefCounted

const NOT_CONFIGURED := "roster-not-configured"

var config: TygaZenGameCenterConfig
var _host: Node

func _init(_l0: TygaZenGameCenterConfig, _l1: Node) -> void:
	config = _l0
	_host = _l1

func route() -> Dictionary:
	if config != null and not config.roster_proxy_url.strip_edges().is_empty():
		return {"base": config.roster_proxy_url.strip_edges().trim_suffix("/"), "bearer": ""}
	var _l0 := TygaZenClipsRuntime.tooling_game_key()
	if config != null and not _l0.is_empty():
		return {"base": config.base_url() + "/api/v1/pool/personas", "bearer": _l0}
	return {}

static func _not_configured() -> Dictionary:
	return TygaZenGameCenterClient.fail(NOT_CONFIGURED,
		"set roster_proxy_url to your backend (it holds the pool:read key), or run editor/server tooling with TYGAZEN_GAME_KEY")

static func query_string(_l0: Dictionary) -> String:
	var _l1: PackedStringArray = []
	if int(_l0.get("band", 0)) > 0:
		_l1.append("band=" + str(int(_l0["band"])))
	for _l2 in ["country", "clan"]:
		if not str(_l0.get(_l2, "")).is_empty():
			_l1.append(_l2 + "=" + str(_l0[_l2]).uri_encode())
	if int(_l0.get("limit", 0)) > 0:
		_l1.append("limit=" + str(int(_l0["limit"])))
	if not str(_l0.get("cursor", "")).is_empty():
		_l1.append("cursor=" + str(_l0["cursor"]).uri_encode())
	return "?" + "&".join(_l1) if _l1.size() > 0 else ""

static func _payload(_l0: Variant) -> Dictionary:
	if _l0 is Dictionary and _l0.get("data") is Dictionary:
		return _l0["data"]
	return _l0 if _l0 is Dictionary else {}

static func persona_of(_l0: Dictionary, _l1 := false) -> Dictionary:
	var _l2: Variant = _l0.get("avatar", "")
	if _l2 is Dictionary:
		_l2 = str(_l2.get("url", ""))
	return {
		"personaKey": str(_l0.get("personaKey", "")), "handle": str(_l0.get("handle", "")),
		"displayName": str(_l0.get("displayName", "")), "country": str(_l0.get("country", "")), "clan": str(_l0.get("clan", "")),
		"band": int(_l0.get("band", 0)), "avatar": str(_l2) if _l2 != null else "", "npcId": str(_l0.get("npcId", "")),
		"isSeed": _l0["isSeed"] == true if _l0.get("isSeed") is bool else _l1,
	}

static func envelope_of(_l0: Variant) -> Dictionary:
	var _l1: Dictionary = _l0 if _l0 is Dictionary else {}
	for _l2 in ["envelope", "obligations"]:
		if _l1.get(_l2) is Dictionary:
			_l1 = _l1[_l2]
			break
	var _l3 := {}
	for _l2 in ["bandSemantics", "bandBasis", "dialogueGuard"]:
		_l3[_l2] = str(_l1.get(_l2, ""))
	return _l3

static func page_of(_l0: Dictionary) -> Dictionary:
	var _l1 := _l0.duplicate()
	_l1["personas"] = []
	_l1["envelope"] = {}
	_l1["nextCursor"] = ""
	_l1["source"] = ""
	_l1["pool"] = ""
	_l1["isSeed"] = false
	if not _l0["ok"]:
		return _l1
	var _l2 := _payload(_l0["data"])
	_l1["source"] = str(_l2.get("source", ""))
	_l1["pool"] = str(_l2.get("pool", ""))
	_l1["isSeed"] = _l2.get("isSeed", false) == true
	var _l3 := envelope_of(_l0["data"])
	if _l3.values().all(func(v): return str(v).is_empty()):
		_l3 = envelope_of(_l2)
	_l1["envelope"] = _l3
	var _l4: Variant = null
	for _l5 in ["personas", "items", "rows", "results"]:
		if _l2.get(_l5) is Array:
			_l4 = _l2[_l5]
			break
	if _l4 == null:
		var _l6 := TygaZenGameCenterClient.fail("parse", "no persona rows in the response", int(_l0["status"]))
		_l6["personas"] = []
		_l6["envelope"] = _l3
		_l6["nextCursor"] = ""
		_l6["source"] = _l1["source"]
		_l6["pool"] = _l1["pool"]
		_l6["isSeed"] = _l1["isSeed"]
		return _l6
	var _l7: Array = []
	for v in _l4:
		if v is Dictionary:
			_l7.append(persona_of(v, _l1["isSeed"]))
	_l1["personas"] = _l7
	for _l5 in ["nextCursor", "next_cursor", "cursor"]:
		var _l8 := str(_l2.get(_l5, ""))
		if not _l8.is_empty():
			_l1["nextCursor"] = _l8
			break
	return _l1

func _send(_l0: String, _l1: String) -> Dictionary:
	var _l2 := TygaZenGameCenterClient.new(config, _host)
	var _l3: PackedStringArray = []
	if not _l1.is_empty():
		_l3.append("Authorization: Bearer " + _l1)
	return await _l2.send(HTTPClient.METHOD_GET, _l0, "", _l3)

func list(_l0: Dictionary = {}) -> Dictionary:
	var _l1 := route()
	if _l1.is_empty():
		return page_of(_not_configured())
	return page_of(await _send(_l1["base"] + query_string(_l0), _l1["bearer"]))

func get_persona(_l0: String) -> Dictionary:
	var _l1 := route()
	if _l1.is_empty():
		return _not_configured()
	if _l0.is_empty():
		return TygaZenGameCenterClient.fail("argument", "personaKey is required (never a handle)")
	var _l2: Dictionary = await _send(_l1["base"] + "/" + _l0.uri_encode(), _l1["bearer"])
	if not _l2["ok"]:
		return _l2
	var _l3 := _payload(_l2["data"])
	if _l3.get("persona") is Dictionary:
		_l3 = _l3["persona"]
	var _l4 := persona_of(_l3)
	if str(_l4["personaKey"]).is_empty():
		return TygaZenGameCenterClient.fail("parse", "no persona in the response", int(_l2["status"]))
	_l2["persona"] = _l4
	return _l2

func all(_l0: Dictionary = {}, _l1: int = 1000) -> Dictionary:
	var _l2 := route()
	if _l2.is_empty():
		return page_of(_not_configured())
	var _l3 := _l0.duplicate()
	var _l4: Dictionary = {}
	var _l5: Array = []
	for _l6 in range(_l1):
		var _l7: Dictionary = page_of(await _send(_l2["base"] + query_string(_l3), _l2["bearer"]))
		if not _l7["ok"]:
			_l7["personas"] = _l5
			return _l7
		_l4 = _l7
		_l5.append_array(_l7["personas"])
		var _l8: String = _l7["nextCursor"]
		if _l8.is_empty() or _l8 == str(_l3.get("cursor", "")):
			break
		_l3["cursor"] = _l8
	_l4["personas"] = _l5
	return _l4

const FACE_RE := "^https://prodmedia\\.tyga\\.host/public/[A-Za-z0-9._~/-]+\\.png$"

func pick(_l0: int, _l1 := "", _l2: Array = [], _l3: Dictionary = {}) -> Dictionary:
	var _l4 := _l3 if not _l3.is_empty() else {"limit": 200}
	var _l5 := await list(_l4)
	if not _l5["ok"]:
		_l5["faces"] = []
		return _l5
	_l5["faces"] = daily_pick(_l5["personas"], maxi(1, _l0), config.title_slug, Time.get_datetime_string_from_system(true).substr(0, 10),
		_l1, _l2)
	return _l5

static func daily_pick(_l0: Array, _l1: int, _l2: String, _l3: String, _l4 := "", _l5: Array = []) -> Array:
	var _l6 := RegEx.create_from_string(FACE_RE)
	var _l7 := _l2 + "|" + _l3 + "|"
	var _l8 := []
	var _l9 := {}
	for _l10 in _l0:
		if not _l10 is Dictionary:
			continue
		var _l11 := str(_l10.get("personaKey", ""))
		var _l12 := str(_l10.get("avatar", ""))
		if _l11.is_empty() or _l12.is_empty() or _l6.search(_l12) == null:
			continue
		if _l11 == _l4 or _l5.has(_l11) or _l9.has(_l11):
			continue
		_l9[_l11] = true
		_l8.append([_fnv(_l7 + _l11), _l11, str(_l10.get("handle", "")), _l12])
	_l8.sort_custom(func(a, _l13) -> bool: return a[0] < _l13[0] if a[0] != _l13[0] else a[1] < _l13[1])
	var _l14 := []
	for _l15 in mini(_l1, _l8.size()):
		_l14.append({"personaKey": _l8[_l15][1], "handle": _l8[_l15][2], "face": _l8[_l15][3]})
	return _l14

static func _fnv(_l0: String) -> int:
	var _l1 := 2166136261
	for _l2 in _l0.to_utf8_buffer():
		_l1 = ((_l1 ^ _l2) * 16777619) & 0xFFFFFFFF
	return _l1

static func scaffolding(_l0: String) -> bool:
	return TygaZenRules.scaffolding(_l0)

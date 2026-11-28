class_name TygaZenProgressClient
extends RefCounted

const MODULE := "progress"
const PREFIX := "/api/v1/progress"
const DEFAULT_LIMIT := 50

var client: TygaZenGameCenterClient

func _init(_l0: TygaZenGameCenterClient) -> void:
	client = _l0

func _base() -> String:
	return client.config.progress_proxy_url if client != null and client.config != null else ""

func _run(_l0: String, _l1: String, _l2: Callable = Callable()) -> Dictionary:
	var _l3 := await TygaZenExtensionTransport.fetch(client, MODULE, _base(), PREFIX, _l0 + _l1)
	if _l3["ok"] and not (_l3["data"] is Dictionary):
		return TygaZenGameCenterClient.fail("unparseable", "unparseable response")
	if _l3["ok"] and _l2.is_valid():
		_l2.call(_l3["data"])
	return _l3

static func _add(_l0: PackedStringArray, _l1: String, _l2: Variant) -> void:
	if _l2 == null or str(_l2).is_empty():
		return
	_l0.append(_l1 + "=" + str(_l2).uri_encode())

static func _qs(_l0: PackedStringArray) -> String:
	return "?" + "&".join(_l0) if _l0.size() > 0 else ""

static func board_query(_l0: Dictionary) -> PackedStringArray:
	var _l1: PackedStringArray = []
	_add(_l1, "window", _l0.get("window"))
	_add(_l1, "country", _l0.get("country"))
	_add(_l1, "clan", _l0.get("clan"))
	var _l2 := int(_l0.get("limit", DEFAULT_LIMIT))
	if _l2 > 0:
		_add(_l1, "limit", _l2)
	_add(_l1, "cursor", _l0.get("cursor"))
	return _l1

func boards(_l0: String, _l1: Dictionary = {}) -> Dictionary:
	return await _run("/boards/" + _l0.uri_encode(), _qs(board_query(_l1)), normalise_board)

func board_list() -> Dictionary:
	return await _run("/boards", "", func(d): _list(d, "boards"))

func player(persona_key: String) -> Dictionary:
	return await _run("/players/" + persona_key.uri_encode(), "", func(d):
		_handle(d)
		_list(d, "boards")
		if not (d.get("achievements") is Dictionary):
			d["achievements"] = {"unlocked": 0, "total": 0})

func nations(_l0: String, _l1: Dictionary = {}) -> Dictionary:
	var _l2 := board_query(_l1)
	if int(_l1.get("top", -1)) >= 0:
		_add(_l2, "top", int(_l1["top"]))
	return await _run("/boards/" + _l0.uri_encode() + "/nations", _qs(_l2), normalise_nations)

func nation(_l0: String, _l1: String, _l2: Dictionary = {}) -> Dictionary:
	var _l3 := _l1.strip_edges().to_upper()
	if not is_country_code(_l3):
		return TygaZenGameCenterClient.fail("country-required", "a two-letter code, the one sent on the score")
	var _l4: PackedStringArray = []
	_add(_l4, "personaKey", _l2.get("personaKey"))
	var _l5 := int(_l2.get("limit", DEFAULT_LIMIT))
	if _l5 > 0:
		_add(_l4, "limit", _l5)
	_add(_l4, "cursor", _l2.get("cursor"))
	return await _run("/boards/" + _l0.uri_encode() + "/nations/" + _l3, _qs(_l4), normalise_nation)

static func is_country_code(_l0: String) -> bool:
	return _l0.length() == 2 and _l0.unicode_at(0) >= 65 and _l0.unicode_at(0) <= 90 and _l0.unicode_at(1) >= 65 and _l0.unicode_at(1) <= 90

func catalogue() -> Dictionary:
	return await _run("/achievements", "", normalise_catalogue)

func achievements(persona_key: String) -> Dictionary:
	return await _run("/players/" + persona_key.uri_encode() + "/achievements", "", func(d): _list(d, "awards"))

func clan(clan_id: String) -> Dictionary:
	return await _run("/clans/" + clan_id.uri_encode(), "", normalise_clan)

func clan_top(_l0: Dictionary = {}) -> Dictionary:
	return await _run("/clans/top", _qs(board_query(_l0)), normalise_clan_page)

func clan_browse(_l0: Dictionary = {}) -> Dictionary:
	var _l1: PackedStringArray = []
	_add(_l1, "search", _l0.get("search"))
	_add(_l1, "joinType", _l0.get("joinType"))
	if int(_l0.get("limit", 0)) > 0:
		_add(_l1, "limit", int(_l0["limit"]))
	return await _run("/clans", _qs(_l1), normalise_clan_page)

func clan_mine(persona_key: String) -> Dictionary:
	return await _run("/clans/mine", _qs(_one("personaKey", persona_key)), func(d):
		if d.get("clan") is Dictionary:
			normalise_clan(d["clan"]))

func clan_by_tag(_l0: String) -> Dictionary:
	return await _run("/clans/by-tag/" + _l0.uri_encode(), "", normalise_clan)

func clan_my_requests(persona_key: String) -> Dictionary:
	return await _run("/clans/requests", _qs(_one("personaKey", persona_key)), normalise_requests)

func clan_invites(persona_key: String) -> Dictionary:
	return await _run("/clans/invites", _qs(_one("personaKey", persona_key)), func(d):
		_list(d, "invites")
		for _l0 in d["invites"]:
			if _l0 is Dictionary:
				_l0["crest"] = _crest(_l0.get("crest"))
				_int(_l0, "level"))

func clan_requests(clan_id: String, by_persona_key: String) -> Dictionary:
	return await _run("/clans/" + clan_id.uri_encode() + "/requests", _qs(_one("byPersonaKey", by_persona_key)),
		normalise_requests)

func clan_positions(clan_id: String) -> Dictionary:
	return await _run("/clans/" + clan_id.uri_encode() + "/positions", "", func(d):
		_int(d, "positionCap")
		_list(d, "powers")
		_list(d, "positions")
		for _l0 in d["positions"]:
			if _l0 is Dictionary:
				_list(_l0, "can")
				_list(_l0, "holders"))

func clan_silo(clan_id: String, persona_key: String = "") -> Dictionary:
	return await _run("/clans/" + clan_id.uri_encode() + "/silo", _qs(_one("personaKey", persona_key)), normalise_silo)

func clan_gifts(persona_key: String) -> Dictionary:
	return await _run("/clans/gifts", _qs(_one("personaKey", persona_key)), func(d):
		_int(d, "count")
		_list(d, "gifts"))

static func _one(_l0: String, _l1: String) -> PackedStringArray:
	var _l2: PackedStringArray = []
	_add(_l2, _l0, _l1)
	return _l2

static func in_clan(_l0: Variant) -> bool:
	return _l0 is Dictionary and _l0.get("clan") is Dictionary \
		and _present(_l0["clan"].get("clanId"))

static func can(_l0: Variant, _l1: String) -> bool:
	return _l0 is Dictionary and _l0.get("can") is Array and _l1 in _l0["can"]

static func has_position(_l0: Variant) -> bool:
	return _l0 is Dictionary and _l0.get("position") is Dictionary \
		and _present(_l0["position"].get("positionId"))

static func _present(_l0: Variant) -> bool:
	return _l0 != null and not str(_l0).is_empty()

func clan_create(_l0: String, name: String, _l1: String, _l2: Dictionary = {}) -> Dictionary:
	var _l3 := {"tag": _l0, "name": name, "ownerPersonaKey": _l1}
	_opts(_l3, _l2, ["joinType", "crest", "level", "memberCap"])
	return await _write(HTTPClient.METHOD_POST, "/clans", _l3, ["tag", "name", "ownerPersonaKey"])

func clan_edit(clan_id: String, _l0: Dictionary) -> Dictionary:
	var _l1 := {}
	_opts(_l1, _l0, ["name", "joinType", "crest", "level", "memberCap", "byPersonaKey"])
	return await _write(HTTPClient.METHOD_PATCH, _clan(clan_id), _l1, [], {"clanId": clan_id})

func clan_join(clan_id: String, persona_key: String, _l0: String = "") -> Dictionary:
	var _l1 := {"personaKey": persona_key}
	if not _l0.is_empty():
		_l1["message"] = _l0
	return await _write(HTTPClient.METHOD_POST, _clan(clan_id) + "/join", _l1, ["personaKey"], {"clanId": clan_id})

func clan_seat(clan_id: String, persona_key: String) -> Dictionary:
	return await _write(HTTPClient.METHOD_POST, _clan(clan_id) + "/seat", {"personaKey": persona_key}, ["personaKey"],
		{"clanId": clan_id})

func clan_leave(clan_id: String, persona_key: String) -> Dictionary:
	return await _write(HTTPClient.METHOD_POST, _clan(clan_id) + "/leave", {"personaKey": persona_key}, ["personaKey"],
		{"clanId": clan_id})

func clan_transfer(clan_id: String, _l0: String, by_persona_key: String = "") -> Dictionary:
	var _l1 := {"toPersonaKey": _l0}
	_opts(_l1, {"byPersonaKey": by_persona_key}, ["byPersonaKey"])
	return await _write(HTTPClient.METHOD_POST, _clan(clan_id) + "/transfer", _l1, ["toPersonaKey"], {"clanId": clan_id})

func clan_kick(clan_id: String, persona_key: String, by_persona_key: String) -> Dictionary:
	return await _write(HTTPClient.METHOD_POST, _clan(clan_id) + "/kick",
		{"personaKey": persona_key, "byPersonaKey": by_persona_key}, ["personaKey", "byPersonaKey"], {"clanId": clan_id})

func clan_disband(clan_id: String, by_persona_key: String = "") -> Dictionary:
	return await _write(HTTPClient.METHOD_DELETE, _clan(clan_id) + _qs(_one("byPersonaKey", by_persona_key)), {}, [],
		{"clanId": clan_id})

func clan_request_accept(request_id: String, by_persona_key: String) -> Dictionary:
	return await _write(HTTPClient.METHOD_POST, "/clans/requests/" + request_id.uri_encode() + "/accept",
		{"byPersonaKey": by_persona_key}, ["byPersonaKey"], {"requestId": request_id})

func clan_request_decline(request_id: String, by_persona_key: String) -> Dictionary:
	return await _write(HTTPClient.METHOD_POST, "/clans/requests/" + request_id.uri_encode() + "/decline",
		{"byPersonaKey": by_persona_key}, ["byPersonaKey"], {"requestId": request_id})

func clan_request_cancel(request_id: String, persona_key: String) -> Dictionary:
	return await _write(HTTPClient.METHOD_POST, "/clans/requests/" + request_id.uri_encode() + "/cancel",
		{"personaKey": persona_key}, ["personaKey"], {"requestId": request_id})

func clan_invite(clan_id: String, persona_key: String, by_persona_key: String) -> Dictionary:
	return await _write(HTTPClient.METHOD_POST, _clan(clan_id) + "/invite",
		{"personaKey": persona_key, "byPersonaKey": by_persona_key}, ["personaKey", "byPersonaKey"], {"clanId": clan_id})

func clan_invite_respond(invite_id: String, persona_key: String, accept: bool) -> Dictionary:
	return await _write(HTTPClient.METHOD_POST, "/clans/invites/" + invite_id.uri_encode() + "/respond",
		{"personaKey": persona_key, "accept": accept}, ["personaKey"], {"inviteId": invite_id})

func clan_position_create(clan_id: String, name: String, can_do: Array, by_persona_key: String) -> Dictionary:
	return await _write(HTTPClient.METHOD_POST, _clan(clan_id) + "/positions",
		{"name": name, "can": can_do, "byPersonaKey": by_persona_key}, ["name", "byPersonaKey"], {"clanId": clan_id})

func clan_position_edit(clan_id: String, position_id: String, by_persona_key: String, _l0: Dictionary) -> Dictionary:
	var _l1 := {}
	_opts(_l1, _l0, ["name", "can"])
	_l1["byPersonaKey"] = by_persona_key
	return await _write(HTTPClient.METHOD_PATCH, _clan(clan_id) + "/positions/" + position_id.uri_encode(), _l1,
		["byPersonaKey"], {"clanId": clan_id, "positionId": position_id})

func clan_position_remove(clan_id: String, position_id: String, by_persona_key: String) -> Dictionary:
	if by_persona_key.is_empty():
		return TygaZenExtensionTransport.refuse("byPersonaKey-required")
	return await _write(HTTPClient.METHOD_DELETE, _clan(clan_id) + "/positions/" + position_id.uri_encode()
		+ _qs(_one("byPersonaKey", by_persona_key)), {}, [], {"clanId": clan_id, "positionId": position_id})

func clan_appoint(clan_id: String, persona_key: String, position_id: String, by_persona_key: String) -> Dictionary:
	return await _write(HTTPClient.METHOD_POST, _clan(clan_id) + "/appoint",
		{"personaKey": persona_key, "positionId": null if position_id.is_empty() else position_id,
		"byPersonaKey": by_persona_key}, ["personaKey", "byPersonaKey"], {"clanId": clan_id})

func clan_silo_add(clan_id: String, persona_key: String, _l0: int, _l1: String = "") -> Dictionary:
	var _l2 := {"personaKey": persona_key, "amount": _l0}
	_opts(_l2, {"contributionId": _l1}, ["contributionId"])
	return await _write(HTTPClient.METHOD_POST, _clan(clan_id) + "/silo", _l2, ["personaKey"], {"clanId": clan_id})

func clan_gift_send(clan_id: String, persona_key: String, by_persona_key: String, _l0: String = "") -> Dictionary:
	var _l1 := {"personaKey": persona_key, "byPersonaKey": by_persona_key}
	_opts(_l1, {"type": _l0}, ["type"])
	return await _write(HTTPClient.METHOD_POST, _clan(clan_id) + "/gifts", _l1, ["personaKey", "byPersonaKey"],
		{"clanId": clan_id})

func clan_gift_claim(gift_id: String, persona_key: String) -> Dictionary:
	return await _write(HTTPClient.METHOD_POST, "/clans/gifts/" + gift_id.uri_encode() + "/claim",
		{"personaKey": persona_key}, ["personaKey"], {"giftId": gift_id})

const VOID_REASON_MAX := 200

static func _only_one(_l0: Dictionary, _l1: Array) -> String:
	var _l2 := ""
	for _l3 in _l1:
		var _l4: Variant = _l0.get(_l3)
		if _l4 != null and not (_l4 is String and _l4.is_empty()):
			if not _l2.is_empty():
				return ""
			_l2 = _l3
	return _l2

static func is_void_id(_l0: String) -> bool:
	if _l0.length() != 21 or not _l0.begins_with("void_"):
		return false
	for _l1 in _l0.substr(5):
		if not "0123456789abcdef".contains(_l1):
			return false
	return true

func _fair_play(_l0: String, _l1: Dictionary, _l2: Array, _l3: String, by_persona_key: String) -> Dictionary:
	var _l4 := _only_one(_l1, _l2)
	if _l4.is_empty():
		return TygaZenExtensionTransport.refuse("-or-".join(_l2) + "-required")
	if _l4 == "voidId" and not is_void_id(str(_l1["voidId"])):
		return TygaZenExtensionTransport.refuse("voidId-invalid")
	if _l3.length() > VOID_REASON_MAX:
		return TygaZenExtensionTransport.refuse("reason-too-long")
	var _l5 := {_l4: _l1[_l4]}
	if not _l3.is_empty():
		_l5["reason"] = _l3
	if not by_persona_key.is_empty():
		_l5["byPersonaKey"] = by_persona_key
	var _l6 := await _write(HTTPClient.METHOD_POST, _l0, _l5, [])
	if _l6["ok"] and _l6["data"] is Dictionary:
		_int(_l6["data"], "rows")
		_l6["data"]["alreadyVoided"] = _l6["data"].get("alreadyVoided") == true
	return _l6

func void_score(_l0: Dictionary, _l1 := "", by_persona_key := "") -> Dictionary:
	return await _fair_play("/scores/void", _l0, ["matchId", "personaKey"], _l1, by_persona_key)

func unvoid_score(_l0: Dictionary, _l1 := "", by_persona_key := "") -> Dictionary:
	return await _fair_play("/scores/unvoid", _l0, ["voidId", "matchId", "personaKey"], _l1, by_persona_key)

func voided(persona_key := "", _l0 := DEFAULT_LIMIT) -> Dictionary:
	var _l1: PackedStringArray = []
	_add(_l1, "personaKey", persona_key)
	_add(_l1, "limit", clampi(_l0, 1, 200))
	return await _run("/scores/voided", _qs(_l1), func(d):
		_int(d, "count")
		_list(d, "voided")
		for _l2 in d["voided"]:
			if _l2 is Dictionary:
				_int(_l2, "score")
				_int(_l2, "durationMs"))

static func _clan(clan_id: String) -> String:
	return "/clans/" + clan_id.uri_encode()

static func _opts(_l0: Dictionary, _l1: Dictionary, _l2: Array) -> void:
	for _l3 in _l2:
		var _l4: Variant = _l1.get(_l3)
		if _l4 != null and not (_l4 is String and _l4.is_empty()):
			_l0[_l3] = _l4

func _write(_l0: int, _l1: String, _l2: Dictionary, _l3: Array, _l4: Dictionary = {}) -> Dictionary:
	for _l5 in _l4:
		if str(_l4[_l5]).is_empty():
			return TygaZenExtensionTransport.refuse(_l5 + "-required")
	for _l5 in _l3:
		var _l6: Variant = _l2.get(_l5)
		if _l6 == null or (_l6 is String and _l6.is_empty()):
			return TygaZenExtensionTransport.refuse(_l5 + "-required")
	var _l7 := "" if _l2.is_empty() and _l0 == HTTPClient.METHOD_DELETE else JSON.stringify(_l2)
	var _l8 := await TygaZenExtensionTransport.fetch(client, MODULE, _base(), PREFIX, _l1, _l7, _l0)
	_l8["httpStatus"] = _l8["status"]
	_l8["body"] = client.last_text if _l8["status"] != 0 else ""
	if not _l8["ok"] and _l8["status"] != 0:
		var d: Variant = JSON.parse_string(_l8["body"]) if not str(_l8["body"]).is_empty() else null
		if d is Dictionary and d.get("error") is String and not d["error"].is_empty():
			_l8["error"] = d["error"]
		elif d is Dictionary and d.get("message") is String and not d["message"].is_empty():
			_l8["error"] = d["message"]
	return _l8

static func _list(d: Dictionary, _l0: String) -> void:
	if not (d.get(_l0) is Array):
		d[_l0] = []

static func _int(d: Dictionary, _l0: String, _l1 := 0) -> void:
	var _l2: Variant = d.get(_l0)
	d[_l0] = int(_l2) if _l2 is float or _l2 is int else _l1

static func _handle(_l0: Variant) -> void:
	if _l0 is Dictionary and not (_l0.get("handle") is String and not _l0["handle"].is_empty()):
		_l0["handle"] = null

static func _handles(_l0: Variant) -> void:
	if _l0 is Array:
		for _l1 in _l0:
			_handle(_l1)

static func shown_name(_l0: Variant) -> String:
	if not (_l0 is Dictionary):
		return ""
	if _l0.get("handle") is String and not _l0["handle"].is_empty():
		return _l0["handle"]
	return str(_l0["displayName"]) if _l0.get("displayName") is String else ""

static func normalise_board(d: Dictionary) -> void:
	_list(d, "entries")
	_handles(d["entries"])
	for _l0 in ["count", "total", "seededCount", "schemaVersion"]:
		_int(d, _l0)
	if not (d.get("paging") is Dictionary):
		d["paging"] = {"limit": 0, "nextCursor": null, "hasMore": false}

static func normalise_nations(d: Dictionary) -> void:
	_list(d, "nations")
	for _l0 in ["totalRunners", "countries", "top", "seededCount"]:
		_int(d, _l0)
	for _l1 in d["nations"]:
		if _l1 is Dictionary:
			for _l0 in ["runners", "topScore", "nationalScore", "nationRank"]:
				_int(_l1, _l0)
			_list(_l1, "topContributors")
			_handles(_l1["topContributors"])

static func normalise_nation(d: Dictionary) -> void:
	for _l0 in ["nationalScore", "nationRank", "countries", "runners", "topScore", "seededCount", "count"]:
		_int(d, _l0)
	_list(d, "contributors")
	_handles(d["contributors"])
	if d.get("me") is Dictionary:
		for _l0 in ["rank", "contributed", "toNext"]:
			_int(d["me"], _l0)
		_handle(d["me"])
	if not (d.get("paging") is Dictionary):
		d["paging"] = {"limit": 0, "nextCursor": null, "hasMore": false}

static func normalise_catalogue(d: Dictionary) -> void:
	_list(d, "achievements")
	for _l0 in d["achievements"]:
		if _l0 is Dictionary:
			_int(_l0, "step")
			_int(_l0, "target")
			_int(_l0, "points")
			_l0["hidden"] = _l0.get("hidden") == true
			for _l1 in ["group", "series"]:
				if not (_l0.get(_l1) is String) or _l0[_l1].is_empty():
					_l0[_l1] = null

static func _crest(_l0: Variant) -> Dictionary:
	var _l1: Dictionary = _l0 if _l0 is Dictionary else {}
	_int(_l1, "emblem")
	_int(_l1, "color")
	_int(_l1, "shell", -1)
	_int(_l1, "banner", -1)
	return _l1

static func normalise_clan(d: Dictionary) -> void:
	d["crest"] = _crest(d.get("crest"))
	for _l0 in ["score", "rank", "members", "level", "stars", "memberCap"]:
		_int(d, _l0)
	_list(d, "roster")
	_handles(d["roster"])
	_list(d, "can")
	_list(d, "positions")
	if d.get("silo") is Dictionary:
		normalise_silo(d["silo"])

static func normalise_clan_page(d: Dictionary) -> void:
	for _l0 in ["count", "total", "memberCap"]:
		_int(d, _l0)
	_list(d, "clans")
	for _l1 in d["clans"]:
		if _l1 is Dictionary:
			normalise_clan(_l1)

static func normalise_requests(d: Dictionary) -> void:
	_list(d, "requests")
	for _l0 in d["requests"]:
		if _l0 is Dictionary:
			_int(_l0, "score")
			_int(_l0, "stars")

static func normalise_silo(d: Dictionary) -> void:
	for _l0 in ["total", "tier", "maxPerCall", "mine"]:
		_int(d, _l0)
	_list(d, "tiers")

static func find(_l0: Dictionary, _l1: String) -> Variant:
	if _l1.is_empty():
		return null
	for _l2 in _l0.get("achievements", []):
		if _l2 is Dictionary and _l2.get("key") == _l1:
			return _l2
	return null

static func in_series(_l0: Dictionary, _l1: String) -> Array:
	var _l2: Array = []
	if _l1.is_empty():
		return _l2
	for _l3 in _l0.get("achievements", []):
		if _l3 is Dictionary and _l3.get("series") == _l1:
			_l2.append(_l3)
	_l2.sort_custom(func(x, _l4): return int(x.get("step", 0)) < int(_l4.get("step", 0)))
	return _l2

static func _distinct(_l0: Dictionary, _l1: String) -> Array:
	var _l2: Array = []
	for _l3 in _l0.get("achievements", []):
		if _l3 is Dictionary and _l3.get(_l1) is String and not _l3[_l1].is_empty() and not _l2.has(_l3[_l1]):
			_l2.append(_l3[_l1])
	return _l2

static func groups(_l0: Dictionary) -> Array:
	return _distinct(_l0, "group")

static func series_keys(_l0: Dictionary) -> Array:
	return _distinct(_l0, "series")

static func has_award(_l0: Dictionary, _l1: String) -> bool:
	if _l1.is_empty():
		return false
	for _l2 in _l0.get("awards", []):
		if _l2 is Dictionary and _l2.get("key") == _l1:
			return true
	return false

static func steps_in(_l0: Dictionary, _l1: String, _l2: Dictionary) -> int:
	var _l3 := 0
	for _l4 in _l0.get("awards", []):
		var _l5: Variant = find(_l2, str(_l4.get("key", ""))) if _l4 is Dictionary else null
		if _l5 != null and _l5.get("series") == _l1:
			_l3 += 1
	return _l3

static func reveals(_l0: Dictionary, _l1: Variant) -> bool:
	return _l1 is Dictionary and (not _l1.get("hidden", false) or has_award(_l0, str(_l1.get("key", ""))))

static func me_of(_l0: Dictionary) -> Variant:
	var _l1: Variant = _l0.get("me")
	return _l1 if _l1 is Dictionary and int(_l1.get("rank", 0)) > 0 else null

static func has_next(_l0: Variant) -> bool:
	return _l0 is Dictionary and int(_l0.get("rank", 0)) > 1

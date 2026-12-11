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

static func unity_answer(_l0: Dictionary) -> Array:
	var _l1: Dictionary = _l0["data"] if _l0.get("data") is Dictionary else {}
	_l1["error"] = str(_l0.get("error", "")) if not _l0.get("ok", false) else ""
	if not _l1.has("success"):
		_l1["success"] = bool(_l0.get("ok", false))
	if _l0.has("httpStatus"):
		_l1["httpStatus"] = int(_l0["httpStatus"])
		_l1["body"] = str(_l0.get("body", ""))
	return [bool(_l0.get("ok", false)), _l1]

static func unity_str(_l0: Variant) -> String:
	return "" if _l0 == null else str(_l0)

static func unity_q(_l0: Variant) -> Dictionary:
	return _l0 if _l0 is Dictionary else {}

static func unity_or(_l0: Variant, d: Variant) -> Variant:
	return d if _l0 == null else _l0

static func unity_limit(_l0: int) -> int:
	return DEFAULT_LIMIT if _l0 <= 0 else mini(_l0, 200)

static func unity_pos(_l0: Variant) -> Variant:
	return _l0 if _l0 != null and _l0 > 0 else null

static func _add(_l0: PackedStringArray, _l1: String, _l2: Variant) -> void:
	if _l2 == null or str(_l2).is_empty():
		return
	_l0.append(_l1 + "=" + str(_l2).uri_encode())

static func _qs(_l0: PackedStringArray) -> String:
	return "?" + "&".join(_l0) if _l0.size() > 0 else ""

static func board_query(_l0: Dictionary) -> PackedStringArray:
	var _l1: PackedStringArray = []
	_add(_l1, "window", _l0.get("window"))
	_add(_l1, "period", _l0.get("period"))
	_add(_l1, "country", _l0.get("country"))
	_add(_l1, "clan", _l0.get("clan"))
	_add(_l1, "friendsOf", _l0.get("friendsOf"))
	_add(_l1, "around", _l0.get("around"))
	var _l2 := int(_l0.get("radius", -1)) if _l0.get("radius") != null else -1
	if _l2 >= 0:
		_l1.append("radius=" + str(_l2))
	var _l3 := int(_l0.get("limit", DEFAULT_LIMIT))
	if _l3 > 0:
		_add(_l1, "limit", _l3)
	_add(_l1, "cursor", _l0.get("cursor"))
	return _l1

func boards(_l0: String, _l1: Dictionary = {}) -> Dictionary:
	return await _run("/boards/" + _l0.uri_encode(), _qs(board_query(_l1)), normalise_board)

func player_board(persona_key: String, _l0: String, _l1: Dictionary = {}) -> Dictionary:
	var _l2: PackedStringArray = []
	_add(_l2, "window", _l1.get("window"))
	_add(_l2, "country", _l1.get("country"))
	_add(_l2, "clan", _l1.get("clan"))
	return await _run("/players/" + persona_key.uri_encode() + "/boards/" + _l0.uri_encode(), _qs(_l2),
		normalise_player_board)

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
				_int(_l0, "level")
				_handle_at(_l0, "fromHandle"))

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

const SUSPENSION_SCOPES := ["scores", "clans", "ranked", "all"]

static func is_future_date(_l0: String) -> bool:
	if _l0.is_empty():
		return true
	var _l1 := RegEx.create_from_string(
		"^(\\d{4})-(\\d{2})-(\\d{2})(?:[T ](\\d{2}):(\\d{2})(?::(\\d{2}))?(?:\\.\\d+)?(?:Z|[+-]\\d{2}:?\\d{2})?)?$")
	var _l2 := _l1.search(_l0)
	if _l2 == null:
		return false
	var _l3 := int(_l2.get_string(1))
	var _l4 := int(_l2.get_string(2))
	var d := int(_l2.get_string(3))
	var _l5 := int(_l2.get_string(4))
	var _l6 := int(_l2.get_string(5))
	var _l7 := int(_l2.get_string(6))
	var _l8 := (_l3 % 4 == 0 and _l3 % 100 != 0) or _l3 % 400 == 0
	var _l9 := [31, 29 if _l8 else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	if _l4 < 1 or _l4 > 12 or d < 1 or d > _l9[_l4 - 1] or _l5 > 23 or _l6 > 59 or _l7 > 59:
		return false
	var _l10 := Time.get_unix_time_from_datetime_dict({"year": _l3, "month": _l4, "day": d, "hour": _l5, "minute": _l6, "second": _l7})
	return _l10 > Time.get_unix_time_from_system()

static func _suspension(_l0: Variant) -> void:
	if _l0 is Dictionary and not (_l0.get("until") is String and not _l0["until"].is_empty()):
		_l0["until"] = null

func suspend(persona_key: String, _l0: String, _l1 := "", _l2 := "", by_persona_key := "") -> Dictionary:
	if persona_key.is_empty():
		return TygaZenExtensionTransport.refuse("personaKey-required")
	if not SUSPENSION_SCOPES.has(_l0):
		return TygaZenExtensionTransport.refuse("scope-invalid")
	if _l2.length() > VOID_REASON_MAX:
		return TygaZenExtensionTransport.refuse("reason-too-long")
	var _l3 := {"personaKey": persona_key, "scope": _l0, "until": _l1 if not _l1.is_empty() else null}
	if not _l2.is_empty():
		_l3["reason"] = _l2
	if not by_persona_key.is_empty():
		_l3["byPersonaKey"] = by_persona_key
	var _l4 := await _write(HTTPClient.METHOD_POST, "/suspensions", _l3, [])
	if _l4["ok"] and _l4["data"] is Dictionary:
		_l4["data"]["created"] = _l4["data"].get("created") == true
		_suspension(_l4["data"].get("suspension"))
	return _l4

func lift(persona_key: String, _l0 := "", by_persona_key := "") -> Dictionary:
	if persona_key.is_empty():
		return TygaZenExtensionTransport.refuse("personaKey-required")
	if _l0.length() > VOID_REASON_MAX:
		return TygaZenExtensionTransport.refuse("reason-too-long")
	var _l1 := {}
	if not _l0.is_empty():
		_l1["reason"] = _l0
	if not by_persona_key.is_empty():
		_l1["byPersonaKey"] = by_persona_key
	var _l2 := await _write(HTTPClient.METHOD_DELETE, "/suspensions/" + persona_key.uri_encode(), _l1, [])
	if _l2["ok"] and _l2["data"] is Dictionary:
		_l2["data"]["lifted"] = _l2["data"].get("lifted") == true
	return _l2

func suspensions(persona_key := "", _l0 := false, _l1 := DEFAULT_LIMIT) -> Dictionary:
	var _l2: PackedStringArray = []
	_add(_l2, "personaKey", persona_key)
	if _l0:
		_add(_l2, "active", "true")
	_add(_l2, "limit", clampi(_l1, 1, 200))
	return await _run("/suspensions", _qs(_l2), func(d):
		_int(d, "count")
		_list(d, "suspensions")
		for _l3 in d["suspensions"]:
			_suspension(_l3))

func suspects(_l0: Dictionary = {}) -> Dictionary:
	var _l1: PackedStringArray = []
	for _l2 in ["boardKey", "days", "near", "limit"]:
		_add(_l1, _l2, _l0.get(_l2))
	return await _run("/suspects", _qs(_l1), func(d):
		_int(d, "count")
		_list(d, "suspects")
		for _l3 in d["suspects"]:
			if _l3 is Dictionary:
				_handle(_l3)
				for _l2 in ["runs", "near", "voided"]:
					_int(_l3, _l2)
				if not (_l3.get("suspended") is Dictionary):
					_l3["suspended"] = null
				else:
					_suspension(_l3["suspended"]))

const AUDIT_ACTS := ["void", "unvoid", "suspend", "lift", "versus_settle", "versus_undo"]

func audit(_l0: Dictionary = {}) -> Dictionary:
	var _l1 := str(_l0.get("act", ""))
	if not _l1.is_empty() and not AUDIT_ACTS.has(_l1):
		return TygaZenExtensionTransport.refuse("act-invalid")
	var _l2: PackedStringArray = []
	for _l3 in ["personaKey", "act", "limit", "cursor"]:
		_add(_l2, _l3, _l0.get(_l3))
	return await _run("/audit", _qs(_l2), func(d):
		_int(d, "count")
		_list(d, "entries")
		for _l4 in d["entries"]:
			if _l4 is Dictionary:
				_int(_l4, "rows")
				if not (_l4.get("by") is Dictionary):
					_l4["by"] = {}
		if not (d.get("paging") is Dictionary):
			d["paging"] = {}
		d["paging"]["hasMore"] = d["paging"].get("hasMore") == true
		d["paging"]["nextCursor"] = str(d["paging"].get("nextCursor")) if d["paging"].get("nextCursor") != null else "")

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

const VERSUS_RESULTS := ["win", "loss", "draw"]
const VERSUS_DURATION_MIN := 10000
const VERSUS_DURATION_MAX := 1800000

static func is_match_id(_l0: String) -> bool:
	return RegEx.create_from_string("^[A-Za-z0-9_.:-]{6,80}$").search(_l0) != null

static func _match_refusal(match_id: String) -> String:
	return "" if is_match_id(match_id) else "matchId-invalid"

static func _versus_match(_l0: Variant) -> void:
	if not (_l0 is Dictionary):
		return
	for _l1 in ["graceMs", "durationMs"]:
		if _l0.get(_l1) is float:
			_l0[_l1] = int(_l0[_l1])
	if _l0.has("moves") or _l0.has("sides"):
		_list(_l0, "moves")
		_list(_l0, "sides")
		for _l2 in _l0["moves"]:
			if _l2 is Dictionary:
				for _l1 in ["before", "after", "delta"]:
					_int(_l2, _l1)

static func _versus_row(_l0: Variant) -> void:
	if not (_l0 is Dictionary):
		return
	_handle(_l0)
	for _l1 in ["rank", "globalRank", "rating", "wins", "losses", "draws", "forfeits"]:
		_int(_l0, _l1)
	_strs(_l0, ["country", "clanTag"])

static func _versus_player(_l0: Variant) -> void:
	_versus_row(_l0)
	if _l0 is Dictionary:
		if _l0.get("lastResult") is Dictionary:
			_int(_l0["lastResult"], "delta")
		else:
			_l0["lastResult"] = null

func versus_start(match_id: String, persona_key: String, duration_ms: int) -> Dictionary:
	var _l0 := _match_refusal(match_id)
	if not _l0.is_empty():
		return TygaZenExtensionTransport.refuse(_l0)
	if persona_key.is_empty():
		return TygaZenExtensionTransport.refuse("personaKey-required")
	if duration_ms < VERSUS_DURATION_MIN or duration_ms > VERSUS_DURATION_MAX:
		return TygaZenExtensionTransport.refuse("durationMs-invalid")
	var _l1 := await _write(HTTPClient.METHOD_POST, "/versus/start",
		{"matchId": match_id, "personaKey": persona_key, "durationMs": duration_ms}, [])
	if _l1["ok"] and _l1["data"] is Dictionary:
		_versus_match(_l1["data"])
		var _l2: Variant = _l1["data"].get("rivalStarted")
		_l1["data"]["rivalStarted"] = _l2 is bool and _l2
	return _l1

func versus_result(match_id: String, persona_key: String, _l0: String, _l1 := -1, _l2 := -1,
		duration_ms := -1) -> Dictionary:
	var _l3 := _match_refusal(match_id)
	if not _l3.is_empty():
		return TygaZenExtensionTransport.refuse(_l3)
	if persona_key.is_empty():
		return TygaZenExtensionTransport.refuse("personaKey-required")
	if not VERSUS_RESULTS.has(_l0):
		return TygaZenExtensionTransport.refuse("result-invalid")
	var _l4 := {"matchId": match_id, "personaKey": persona_key, "result": _l0}
	for _l5 in [["myScore", _l1], ["oppScore", _l2], ["durationMs", duration_ms]]:
		if _l5[1] >= 0:
			_l4[_l5[0]] = _l5[1]
	var _l6 := await _write(HTTPClient.METHOD_POST, "/versus/result", _l4, [])
	if _l6["ok"] and _l6["data"] is Dictionary:
		_versus_match(_l6["data"].get("match"))
	return _l6

func versus_settle(match_id: String, _l0: String, _l1 := "", by_persona_key := "") -> Dictionary:
	var _l2 := _match_refusal(match_id)
	if not _l2.is_empty():
		return TygaZenExtensionTransport.refuse(_l2)
	if _l0.is_empty():
		return TygaZenExtensionTransport.refuse("outcome-required")
	if _l1.length() > VOID_REASON_MAX:
		return TygaZenExtensionTransport.refuse("reason-too-long")
	var _l3 := {"matchId": match_id, "outcome": _l0}
	if not _l1.is_empty():
		_l3["reason"] = _l1
	if not by_persona_key.is_empty():
		_l3["byPersonaKey"] = by_persona_key
	var _l4 := await _write(HTTPClient.METHOD_POST, "/versus/settle", _l3, [])
	if _l4["ok"] and _l4["data"] is Dictionary:
		_versus_match(_l4["data"].get("match"))
	return _l4

func versus_undo(match_id: String, _l0 := "", by_persona_key := "") -> Dictionary:
	var _l1 := _match_refusal(match_id)
	if not _l1.is_empty():
		return TygaZenExtensionTransport.refuse(_l1)
	if _l0.length() > VOID_REASON_MAX:
		return TygaZenExtensionTransport.refuse("reason-too-long")
	var _l2 := {}
	if not _l0.is_empty():
		_l2["reason"] = _l0
	if not by_persona_key.is_empty():
		_l2["byPersonaKey"] = by_persona_key
	return await _write(HTTPClient.METHOD_DELETE, "/versus/matches/" + match_id.uri_encode(), _l2, [])

func versus_ladder(_l0 := 0, _l1 := 0, _l2: Variant = null) -> Dictionary:
	if _l2 != null and str(_l2).is_empty():
		return TygaZenExtensionTransport.refuse("friendsOf-required")
	return await _run("/versus/ladder", versus_ladder_query(_l0, _l1, _l2), func(d):
		_int(d, "count")
		_list(d, "entries")
		for _l3 in d["entries"]:
			_versus_row(_l3)
		_friends_of(d))

static func versus_ladder_query(_l0 := 0, _l1 := 0, _l2: Variant = null) -> String:
	var _l3: PackedStringArray = []
	if _l0 > 0:
		_add(_l3, "limit", _l0)
	if _l1 > 0:
		_add(_l3, "offset", _l1)
	_add(_l3, "friendsOf", _l2)
	return _qs(_l3)

static func boards_query(_l0: Dictionary) -> String:
	return _qs(board_query(_l0))

static func _friends_of(d: Dictionary) -> void:
	var _l0: Variant = d.get("friendsOf")
	if not (_l0 is Dictionary):
		d["friendsOf"] = null
		return
	_strs(_l0, ["personaKey"])
	_int(_l0, "friends")
	_l0["truncated"] = _l0.get("truncated") == true

static func has_friends_of(_l0: Variant) -> bool:
	return _l0 is Dictionary and _l0.get("friendsOf") is Dictionary \
		and _l0["friendsOf"].get("personaKey") is String and not _l0["friendsOf"]["personaKey"].is_empty()

func versus_around(persona_key: String, _l0 := 0) -> Dictionary:
	if persona_key.is_empty():
		return TygaZenExtensionTransport.refuse("personaKey-required")
	var _l1: PackedStringArray = []
	_add(_l1, "personaKey", persona_key)
	if _l0 > 0:
		_add(_l1, "radius", _l0)
	return await _run("/versus/ladder/around", _qs(_l1), func(d):
		_int(d, "count")
		_list(d, "entries")
		for _l2 in d["entries"]:
			_versus_row(_l2)
		if d.get("yourRank") is float:
			d["yourRank"] = int(d["yourRank"]))

func versus_player(persona_key: String) -> Dictionary:
	if persona_key.is_empty():
		return TygaZenExtensionTransport.refuse("personaKey-required")
	return await _run("/versus/players/" + persona_key.uri_encode(), "", _versus_player)

func versus_match(match_id: String) -> Dictionary:
	var _l0 := _match_refusal(match_id)
	if not _l0.is_empty():
		return TygaZenExtensionTransport.refuse(_l0)
	return await _run("/versus/matches/" + match_id.uri_encode(), "", func(d):
		_versus_match(d.get("match") if d.get("match") is Dictionary else d))

static func _list(d: Dictionary, _l0: String) -> void:
	if not (d.get(_l0) is Array):
		d[_l0] = []

static func _int(d: Dictionary, _l0: String, _l1 := 0) -> void:
	var _l2: Variant = d.get(_l0)
	d[_l0] = int(_l2) if _l2 is float or _l2 is int else _l1

static func _handle(_l0: Variant) -> void:
	if _l0 is Dictionary and not (_l0.get("handle") is String and not _l0["handle"].is_empty()):
		_l0["handle"] = null

static func _handle_at(_l0: Dictionary, _l1: String) -> void:
	if not (_l0.get(_l1) is String and not _l0[_l1].is_empty()):
		_l0[_l1] = null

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
	for _l0 in d["entries"]:
		if _l0 is Dictionary:
			_int(_l0, "rank")
			_int(_l0, "globalRank")
	_friends_of(d)
	for _l1 in ["count", "total", "seededCount", "schemaVersion"]:
		_int(d, _l1)
	if not (d.get("paging") is Dictionary):
		d["paging"] = {"limit": 0, "nextCursor": null, "hasMore": false}
	_strs(d, ["rank", "resetsAt"])
	d.erase("labelling")

static func _strs(d: Dictionary, _l0: Array) -> void:
	for _l1 in _l0:
		if not d.has(_l1):
			d[_l1] = null
		elif not (d[_l1] is String):
			d[_l1] = "" if d[_l1] == null else str(d[_l1])

static func has_entry(_l0: Variant) -> bool:
	return _l0 is Dictionary and _l0.get("entry") is Dictionary

static func normalise_player_board(d: Dictionary) -> void:
	_handle(d)
	_strs(d, ["personaKey", "boardKey", "window", "resetsAt", "rank"])
	_int(d, "of")
	var _l0: Variant = d.get("entry")
	if _l0 is Dictionary:
		for _l1 in ["rank", "score", "submits", "runs"]:
			if _l0.has(_l1) or _l1 == "rank" or _l1 == "score":
				_int(_l0, _l1)
	else:
		d["entry"] = null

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
			_handle(_l0)

static func normalise_silo(d: Dictionary) -> void:
	for _l0 in ["total", "tier", "maxPerCall", "mine"]:
		_int(d, _l0)
	_list(d, "tiers")

func clan_war(clan_id: String, persona_key := "") -> Dictionary:
	if clan_id.strip_edges().is_empty():
		return TygaZenExtensionTransport.refuse("clanId-required")
	var _l0: PackedStringArray = []
	_add(_l0, "personaKey", persona_key)
	return await _run("/wars/clans/" + clan_id.uri_encode(), _qs(_l0), normalise_war)

func clan_wars(clan_id: String, _l0: Dictionary = {}) -> Dictionary:
	if clan_id.strip_edges().is_empty():
		return TygaZenExtensionTransport.refuse("clanId-required")
	var _l1: PackedStringArray = []
	if int(_l0.get("limit", 0)) > 0:
		_add(_l1, "limit", clampi(int(_l0["limit"]), 1, 20))
	return await _run("/wars/clans/" + clan_id.uri_encode() + "/history", _qs(_l1), func(d):
		_list(d, "history")
		for _l2 in d["history"]:
			if _l2 is Dictionary:
				_war_result(_l2)
				_l2["bracket"] = _war_rows(_l2.get("bracket")) if _l2.get("bracket") is Array else []
				for _l3 in _l2["bracket"]:
					_str_or_null(_l3, "movement"))

func clan_war_skirmish(match_id: String, winner_persona_key: String, loser_persona_key: String) -> Dictionary:
	var _l0 := await _write(HTTPClient.METHOD_POST, "/wars/skirmish",
		{"matchId": match_id, "winnerPersonaKey": winner_persona_key, "loserPersonaKey": loser_persona_key},
		["matchId", "winnerPersonaKey", "loserPersonaKey"])
	if _l0["ok"] and _l0["data"] is Dictionary:
		var d: Dictionary = _l0["data"]
		d["counted"] = d.get("counted") == true
		d["duplicate"] = d.get("duplicate") == true
		_int(d, "points")
		_str_or_null(d, "warId")
		_str_or_null(d, "reason")
		_int_or_null(d, "cap")
	return _l0

static func normalise_war(d: Dictionary) -> void:
	var _l0: Dictionary = d["war"] if d.get("war") is Dictionary else {}
	_str_or_null(_l0, "warId")
	for _l1 in ["state", "startsAt", "endsAt", "nextStartsAt"]:
		if not (_l0.get(_l1) is String):
			_l0[_l1] = ""
	for _l1 in ["season", "week", "timeLeftMs"]:
		_int(_l0, _l1)
	_l0["league"] = _war_league(_l0.get("league"))
	d["war"] = _l0
	d["bracket"] = _war_rows(d.get("bracket")) if d.get("bracket") is Array else null
	if d.get("lastResult") is Dictionary:
		_war_result(d["lastResult"])
	else:
		d["lastResult"] = null
	_int(d, "skirmishPoints")
	_int_or_null(d, "skirmishCap")
	d["onlineKnown"] = d.get("onlineKnown") == true
	if not d["onlineKnown"] and d["bracket"] is Array:
		for _l2 in d["bracket"]:
			if _l2 is Dictionary:
				_l2["online"] = null
	if d.get("mine") is Dictionary:
		var _l3: Dictionary = d["mine"]
		_str_or_null(_l3, "personaKey")
		for _l1 in ["skirmishWins", "skirmishPoints", "skirmishWinsLeft"]:
			_int(_l3, _l1)
		if _l3.get("bestRun") is Dictionary:
			_int(_l3["bestRun"], "score")
			_str_or_null(_l3["bestRun"], "at")
		else:
			_l3["bestRun"] = null
	else:
		d["mine"] = null

static func has_bracket(_l0: Variant) -> bool:
	return _l0 is Dictionary and _l0.get("war") is Dictionary and _l0["war"].get("state") == "open" \
		and _l0.get("bracket") is Array and not _l0["bracket"].is_empty()

static func has_last_result(_l0: Variant) -> bool:
	return _l0 is Dictionary and _l0.get("lastResult") is Dictionary \
		and not unity_str(_l0["lastResult"].get("warId")).is_empty()

static func has_mine(_l0: Variant) -> bool:
	return _l0 is Dictionary and _l0.get("mine") is Dictionary \
		and not unity_str(_l0["mine"].get("personaKey")).is_empty()

static func has_best_run(_l0: Variant) -> bool:
	return _l0 is Dictionary and _l0.get("bestRun") is Dictionary and not unity_str(_l0["bestRun"].get("at")).is_empty()

static func rivals_online(_l0: Variant, _l1: String) -> int:
	if not (_l0 is Dictionary and _l0.get("onlineKnown") == true and has_bracket(_l0)):
		return -1
	var _l2 := 0
	for _l3 in _l0["bracket"]:
		if _l3 is Dictionary and _l3.get("clanId") != _l1 and _l3.get("online") != null:
			_l2 += int(_l3["online"])
	return _l2

static func _int_or_null(d: Dictionary, _l0: String) -> void:
	var _l1: Variant = d.get(_l0)
	d[_l0] = int(_l1) if _l1 is float or _l1 is int else null

static func _war_league(_l0: Variant) -> Dictionary:
	var _l1: Dictionary = _l0 if _l0 is Dictionary else {}
	_int(_l1, "index")
	if not (_l1.get("name") is String):
		_l1["name"] = ""
	return _l1

static func _war_rows(_l0: Array) -> Array:
	for _l1 in _l0:
		if _l1 is Dictionary:
			_l1["crest"] = _crest(_l1.get("crest"))
			for _l2 in ["warScore", "skirmishPoints", "membersPlayed", "rank"]:
				_int(_l1, _l2)
			_int_or_null(_l1, "online")
	return _l0

static func _war_result(_l0: Dictionary) -> void:
	for _l1 in ["season", "week", "rank", "of", "warScore"]:
		_int(_l0, _l1)
	_l0["league"] = _war_league(_l0.get("league"))
	_str_or_null(_l0, "movement")
	if _l0.has("newLeague"):
		_l0["newLeague"] = _war_league(_l0["newLeague"]) if _l0["newLeague"] is Dictionary else null

static func _str_or_null(d: Dictionary, _l0: String) -> void:
	if not (d.get(_l0) is String):
		d[_l0] = null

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

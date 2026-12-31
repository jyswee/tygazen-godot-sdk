class_name TygaZenWishlistClient
extends RefCounted

const PREFIX := "/api/v1/wishlist"
const HANDLE_MAX := 24
const SOURCE_MAX := 32

var client: TygaZenGameCenterClient

func _init(_l0: TygaZenGameCenterClient) -> void:
	client = _l0

static func is_wishlist_id(_l0: String) -> bool:
	if _l0.length() != 10:
		return false
	for _l1 in _l0:
		if not "0123456789abcdef".contains(_l1):
			return false
	return true

static func is_wishlist_handle(_l0: String) -> bool:
	if _l0.is_empty() or _l0.length() > HANDLE_MAX:
		return false
	for _l1 in _l0:
		var _l2 := _l1.unicode_at(0)
		var _l3 := (_l2 >= 65 and _l2 <= 90) or (_l2 >= 97 and _l2 <= 122)
		if not (_l3 or (_l2 >= 48 and _l2 <= 57) or _l1 == " " or _l1 == "-"):
			return false
	return true

func _ready_to_send() -> Dictionary:
	if client == null or client.config == null:
		return TygaZenGameCenterClient.fail("wishlist-not-configured", "TygaZen.Init was not called")
	if client.config.title_slug.is_empty():
		return TygaZenGameCenterClient.fail("title-required", "TygaZenGameCenterConfig.title_slug names the game")
	return {}

func _call(_l0: int, _l1: String, _l2 := "") -> Dictionary:
	var _l3 := _ready_to_send()
	if not _l3.is_empty():
		return _l3
	var _l4 := client.config.base_url() + PREFIX + _l1
	var _l5 := await client.send(_l0, _l4, _l2)
	_l5["httpStatus"] = _l5["status"]
	if not _l5["ok"] and _l5["status"] != 0:
		var _l6: Variant = JSON.parse_string(client.last_text) if client.last_text.strip_edges().begins_with("{") else null
		if _l6 is Dictionary and _l6.get("error") is String and not _l6["error"].is_empty():
			_l5["error"] = _l6["error"]
	elif _l5["ok"] and not (_l5["data"] is Dictionary):
		return TygaZenGameCenterClient.fail("unparseable", "unparseable response", _l5["status"])
	return _l5

func _read(_l0: String, _l1: PackedStringArray = PackedStringArray()) -> Dictionary:
	var _l2 := _ready_to_send()
	if not _l2.is_empty():
		return _l2
	var _l3 := PackedStringArray(["title=" + client.config.title_slug.uri_encode()])
	_l3.append_array(_l1)
	return await _call(HTTPClient.METHOD_GET, _l0 + "?" + "&".join(_l3))

func signup(_l0: String, _l1: Dictionary = {}) -> Dictionary:
	var _l2 := _l0.strip_edges()
	if _l2.is_empty():
		return TygaZenExtensionTransport.refuse("email-required")
	var _l3 := options_refusal(_l1)
	if not _l3.is_empty():
		return TygaZenExtensionTransport.refuse(_l3)
	return await _post(signup_body(_l2, _l1))

func signup_member(_l0: String, _l1: Dictionary = {}) -> Dictionary:
	var _l2 := member_refusal(_l0, _l1)
	if not _l2.is_empty():
		return TygaZenExtensionTransport.refuse(_l2)
	return await _post(member_body(_l0, _l1))

func _post(_l0: String) -> Dictionary:
	var _l1 := await _call(HTTPClient.METHOD_POST, "", _l0)
	if _l1["ok"]:
		_l1["data"]["mailed"] = _l1["data"].get("mailed") == true
	return _l1

static func options_refusal(_l0: Dictionary) -> String:
	var _l1 := str(_l0.get("country", "")).strip_edges().to_upper() if _l0.get("country") != null else ""
	if not _l1.is_empty() and not TygaZenProgressClient.is_country_code(_l1):
		return "country-invalid"
	var _l2 := str(_l0.get("source", "")) if _l0.get("source") != null else ""
	if _l2.length() > SOURCE_MAX:
		return "source-invalid"
	var _l3 := str(_l0.get("ref", "")).strip_edges().to_lower() if _l0.get("ref") != null else ""
	if not _l3.is_empty() and not is_wishlist_id(_l3):
		return "ref-invalid"
	var _l4 := str(_l0.get("handle", "")).strip_edges() if _l0.get("handle") != null else ""
	if not _l4.is_empty() and not is_wishlist_handle(_l4):
		return "handle-invalid"
	return ""

static func is_persona_key(_l0: String) -> bool:
	var _l1 := _l0.strip_edges().to_lower()
	if _l1.length() != 24:
		return false
	for _l2 in _l1:
		if not "0123456789abcdef".contains(_l2):
			return false
	return true

static func member_refusal(_l0: String, _l1: Dictionary = {}) -> String:
	if not is_persona_key(_l0):
		return "persona-key-invalid"
	return options_refusal(_l1)

static func signup_body(_l0: String, _l1: Dictionary = {}) -> String:
	return _body("email", _l0.strip_edges(), _l1)

static func member_body(_l0: String, _l1: Dictionary = {}) -> String:
	return _body("personaKey", _l0.strip_edges().to_lower(), _l1)

static func _body(_l0: String, _l1: String, _l2: Dictionary) -> String:
	var _l3 := {_l0: _l1}
	var _l4 := str(_l2.get("country", "")).strip_edges().to_upper() if _l2.get("country") != null else ""
	if not _l4.is_empty():
		_l3["country"] = _l4
	var _l5 := str(_l2.get("source", "")) if _l2.get("source") != null else ""
	if not _l5.is_empty():
		_l3["source"] = _l5
	var _l6 := str(_l2.get("ref", "")).strip_edges().to_lower() if _l2.get("ref") != null else ""
	if not _l6.is_empty():
		_l3["ref"] = _l6
	var _l7 := str(_l2.get("handle", "")).strip_edges() if _l2.get("handle") != null else ""
	if not _l7.is_empty():
		_l3["handle"] = _l7
	var _l8 := str(_l2.get("planted", "")) if _l2.get("planted") != null else ""
	if not _l8.is_empty():
		_l3["planted"] = _l8
	return JSON.stringify(_l3, "", false)

func count() -> Dictionary:
	var _l0 := _logged(await _read("/count"), _base() + "/count")
	if _l0["ok"]:
		var _l1: Dictionary = _l0["data"]
		for _l2 in ["count", "confirmed", "goal"]:
			_l1[_l2] = int(_l1[_l2]) if _l1.get(_l2) is float or _l1.get(_l2) is int else 0
		if not (_l1.get("milestones") is Array):
			_l1["milestones"] = []
		for _l3 in _l1["milestones"]:
			if _l3 is Dictionary:
				_l3["reached"] = _l3.get("reached") == true
	return _l0

func tree(_l0 := "", _l1 := "", _l2 := "", _l3 := 0) -> Dictionary:
	var _l4: Dictionary
	var _l5 := _l1.strip_edges().to_lower()
	var _l6 := client.config.wishlist_proxy_url.strip_edges() if client != null and client.config != null else ""
	var _l7 := tree_url(client.config if client != null else null, "", _l1)
	if _l6.is_empty() or not is_persona_key(_l5):
		var _l8 := PackedStringArray()
		if not _l0.is_empty():
			_l8.append("node=" + _l0.uri_encode())
		if _l3 > 0:
			_l8.append("limit=" + str(mini(MAX_TREE_LIMIT, _l3)))
		if not _l2.is_empty():
			_l8.append("cursor=" + _l2.uri_encode())
		_l4 = _logged(await _read("/tree", _l8), _l7)
	else:
		var _l9 := _ready_to_send()
		if not _l9.is_empty():
			return _logged(_l9, _l7)
		var _l10 := tree_url(client.config, _l0, _l5, _l2, _l3).trim_prefix(_l6.trim_suffix("/"))
		_l4 = await TygaZenExtensionTransport.fetch(client, "wishlist", _l6, PREFIX, _l10)
		_l4["httpStatus"] = _l4["status"]
		if not _l4["ok"] and _l4["data"] is Dictionary and _l4["data"].get("error") is String and not _l4["data"]["error"].is_empty():
			_l4["error"] = _l4["data"]["error"]
		if _l4["ok"] and not (_l4["data"] is Dictionary):
			_l4 = TygaZenGameCenterClient.fail("unparseable", "unparseable response", _l4["status"])
		_logged(_l4, _l7)
	if _l4["ok"]:
		for _l11 in ["path", "children", "harvesters"]:
			if not (_l4["data"].get(_l11) is Array):
				_l4["data"][_l11] = []
		for _l12 in _l4["data"]["harvesters"]:
			if _l12 is Dictionary:
				_l12["founder"] = _l12.get("founder") == true
				_l12["you"] = _l12.get("you") == true
	return _l4

func me(_l0: String) -> Dictionary:
	var _l1 := _l0.strip_edges().to_lower()
	if not is_wishlist_id(_l1):
		return TygaZenExtensionTransport.refuse("id-invalid")
	var _l2 := _logged(await _read("/me", PackedStringArray(["id=" + _l1])), _base() + "/me")
	if _l2["ok"] and not (_l2["data"].get("branch") is Array):
		_l2["data"]["branch"] = []
	return _l2

static func tree_url(_l0: TygaZenGameCenterConfig, _l1: String, _l2: String, _l3 := "", _l4 := 0) -> String:
	var _l5 := "" if _l1.is_empty() else "?node=" + _l1.uri_encode()
	if _l4 > 0:
		_l5 += ("&" if not _l5.is_empty() else "?") + "limit=" + str(mini(MAX_TREE_LIMIT, _l4))
	if not _l3.is_empty():
		_l5 += ("&" if not _l5.is_empty() else "?") + "cursor=" + _l3.uri_encode()
	var _l6 := _l2.strip_edges().to_lower()
	var _l7 := _l0.wishlist_proxy_url.strip_edges() if _l0 != null else ""
	if _l7.is_empty() or not is_persona_key(_l6):
		return (_l0.base_url() if _l0 != null else "https://tygazen.com") + PREFIX + "/tree" + _l5
	return _l7.trim_suffix("/") + "/tree" + (_l5 + "&" if not _l5.is_empty() else "?") + "viewer=" + _l6

const MAX_TREE_LIMIT := 200

static func next_cursor(_l0: Variant) -> String:
	if not (_l0 is Dictionary) or not (_l0.get("paging") is Dictionary):
		return ""
	var _l1: Dictionary = _l0["paging"]
	var _l2: Variant = _l1.get("nextCursor")
	return str(_l2) if _l1.get("hasMore") == true and _l2 is String and not (_l2 as String).is_empty() else ""

func _base() -> String:
	return (client.config.base_url() if client != null and client.config != null else "https://tygazen.com") + PREFIX

static func failure_line(_l0: String, _l1: String) -> String:
	return "[Tygazen] wishlist: " + _l0 + " " + _l1

static func failure_status(_l0: Dictionary) -> String:
	var _l1 := str(_l0.get("error", ""))
	var _l2 := int(_l0.get("status", 0))
	if _l1 == "unparseable":
		return "unparseable"
	if _l2 > 0:
		return str(_l2) + ("" if _l1.is_empty() or _l1 == "http" else " " + _l1)
	if _l1 == TygaZenGameCenterClient.TRANSPORT:
		return "0"
	var _l3 := RegEx.create_from_string("^[a-z]+(-[a-z]+)*$")
	return _l1 if _l3.search(_l1) != null else "unparseable"

static func _logged(_l0: Dictionary, _l1: String) -> Dictionary:
	if not _l0.get("ok", false):
		var _l2 := _l1
		var _l3 := _l2.find("?")
		push_warning(failure_line(failure_status(_l0), _l2.substr(0, _l3) if _l3 >= 0 else _l2))
	return _l0

class_name TygaZenNewsClient
extends RefCounted

const MODULE := "news"
const PREFIX := "/api/v1/news"

var client: TygaZenGameCenterClient

func _init(_l0: TygaZenGameCenterClient) -> void:
	client = _l0

func _run(_l0: String) -> Dictionary:
	var _l1: String = client.config.news_proxy_url if client != null and client.config != null else ""
	return await TygaZenExtensionTransport.fetch(client, MODULE, _l1, PREFIX, _l0)

static func _qs(_l0: Dictionary, _l1: Array) -> String:
	var _l2: PackedStringArray = []
	for _l3 in _l1:
		var _l4: Variant = _l0.get(_l3)
		if _l3 == "limit":
			if int(_l0.get("limit", 0)) > 0:
				_l2.append("limit=" + str(int(_l0["limit"])))
		elif _l4 != null and not str(_l4).is_empty():
			_l2.append(_l3 + "=" + str(_l4).uri_encode())
	return "?" + "&".join(_l2) if _l2.size() > 0 else ""

const NEWS_KEYS := ["world", "place", "kind", "since", "limit", "cursor"]
const POLL_KEYS := ["state", "scope", "personaKey", "limit", "cursor"]

func recent(_l0: Dictionary = {}) -> Dictionary:
	return await _run("/events" + _qs(_l0, NEWS_KEYS))

func mine(_l0: String, _l1: Dictionary = {}) -> Dictionary:
	return await _run("/personas/" + _l0.uri_encode() + _qs(_l1, NEWS_KEYS))

func digest(_l0: String, _l1 := "") -> Dictionary:
	return await _run("/personas/" + _l0.uri_encode() + "/digest" + ("" if _l1.is_empty() else "?since=" + _l1.uri_encode()))

func polls(_l0: Dictionary = {}) -> Dictionary:
	return await _run("/polls" + _qs(_l0, POLL_KEYS))

func poll(_l0: String) -> Dictionary:
	var _l1 := _l0.strip_edges()
	if _l1.is_empty():
		return TygaZenGameCenterClient.fail("poll-id-required", "pass the id field of a poll")
	return await _run("/polls/" + _l1.uri_encode())

static func count_of(_l0: Variant, _l1: String) -> int:
	if not (_l0 is Dictionary):
		return 0
	if _l0.get("byKind") is Dictionary:
		return int(_l0["byKind"].get(_l1, 0))
	for _l2 in _l0.get("byKindList", []):
		if _l2 is Dictionary and _l2.get("kind") == _l1:
			return int(_l2.get("count", 0))
	return 0

static func is_open(_l0: Variant) -> bool:
	return _l0 is Dictionary and _l0.get("state") == "open"

static func has_author(_l0: Variant) -> bool:
	return _l0 is Dictionary and _l0.get("author") is Dictionary and not str(_l0["author"].get("personaKey", "")).is_empty() \
		and _l0["author"].get("personaKey") != null

static func has_winner(_l0: Variant) -> bool:
	return _l0 is Dictionary and _l0.get("winner") is String and not _l0["winner"].is_empty()

static func has_poll(_l0: Variant) -> bool:
	return _l0 is Dictionary and _l0.get("poll") is Dictionary and _l0["poll"].get("id") is String and not _l0["poll"]["id"].is_empty()

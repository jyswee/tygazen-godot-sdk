class_name TygaZenGraphClient
extends RefCounted

const MODULE := "graph"
const PREFIX := "/api/v1/graph"

var client: TygaZenGameCenterClient

func _init(_l0: TygaZenGameCenterClient) -> void:
	client = _l0

func _base() -> String:
	return client.config.graph_proxy_url if client != null and client.config != null else ""

func _run(_l0: String, _l1: String = "") -> Dictionary:
	return await TygaZenExtensionTransport.fetch(client, MODULE, _base(), PREFIX, _l0, _l1)

func follow(_l0: String, _l1: String) -> Dictionary:
	return await _edge("/follow", _l0, _l1)

func unfollow(_l0: String, _l1: String) -> Dictionary:
	return await _edge("/unfollow", _l0, _l1)

func friends(_l0: String, _l1 := 0, _l2 := "") -> Dictionary:
	return await _list("friends", _l0, _l1, _l2)

func followers(_l0: String, _l1 := 0, _l2 := "") -> Dictionary:
	return await _list("followers", _l0, _l1, _l2)

func following(_l0: String, _l1 := 0, _l2 := "") -> Dictionary:
	return await _list("following", _l0, _l1, _l2)

func relation(_l0: String, _l1: String) -> Dictionary:
	if _l0.is_empty() or _l1.is_empty():
		return TygaZenExtensionTransport.refuse("personaKey-required" if _l0.is_empty() else "b-required")
	return await _run("/friends?a=" + _l0.uri_encode() + "&b=" + _l1.uri_encode())

func changes(_l0 := "") -> Dictionary:
	return await _run("/changes" + ("" if _l0.is_empty() else "?cursor=" + _l0.uri_encode()))

func _edge(_l0: String, _l1: String, _l2: String) -> Dictionary:
	if _l1.is_empty() or _l2.is_empty():
		return TygaZenExtensionTransport.refuse("personaKey-required" if _l1.is_empty() else "targetPersonaKey-required")
	return await _run(_l0, JSON.stringify({"personaKey": _l1, "targetPersonaKey": _l2}))

func _list(_l0: String, _l1: String, _l2: int, _l3: String) -> Dictionary:
	if _l1.is_empty():
		return TygaZenExtensionTransport.refuse("personaKey-required")
	var _l4: PackedStringArray = []
	if _l2 > 0:
		_l4.append("limit=" + str(_l2))
	if not _l3.is_empty():
		_l4.append("cursor=" + _l3.uri_encode())
	return await _run("/players/" + _l1.uri_encode() + "/" + _l0 + ("?" + "&".join(_l4) if _l4.size() > 0 else ""))

static func has_more(_l0: Variant) -> bool:
	return _l0 is Dictionary and _l0.get("nextCursor") is String and not _l0["nextCursor"].is_empty()

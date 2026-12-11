class_name TygaZenSafetyClient
extends RefCounted

const MODULE := "safety"
const PREFIX := "/api/v1/safety"
const REASONS: Array[String] = ["harassment", "hate", "sexual", "spam", "cheating", "impersonation", "other",
	"child_safety", "illegal"]
const NOTE_MAX := 500

var client: TygaZenGameCenterClient

func _init(_l0: TygaZenGameCenterClient) -> void:
	client = _l0

func _base() -> String:
	return client.config.safety_proxy_url if client != null and client.config != null else ""

func report(_l0: String, _l1: TygaZenSafetyTarget, _l2: String, _l3: String = "") -> Dictionary:
	if _l0.is_empty():
		return TygaZenExtensionTransport.refuse("personaKey-required")
	var _l4 := _l1 != null and not _l1.persona_key.is_empty()
	var _l5 := _l1 != null and not _l1.clan_id.is_empty()
	if _l4 == _l5:
		return TygaZenExtensionTransport.refuse("target-required")
	if not REASONS.has(_l2):
		return TygaZenExtensionTransport.refuse("reason-invalid")
	if utf16_length(_l3) > NOTE_MAX:
		return TygaZenExtensionTransport.refuse("note-too-long")
	var _l6 := {"personaKey": _l0,
		"target": {"personaKey": _l1.persona_key} if _l4 else {"clanId": _l1.clan_id},
		"reason": _l2}
	if not _l3.is_empty():
		_l6["note"] = _l3
	return await TygaZenExtensionTransport.fetch(client, MODULE, _base(), PREFIX, "/reports",
		JSON.stringify(_l6, "", false))

func block(_l0: String, _l1: String) -> Dictionary:
	return await _edge(HTTPClient.METHOD_POST, _l0, _l1)

func unblock(_l0: String, _l1: String) -> Dictionary:
	return await _edge(HTTPClient.METHOD_DELETE, _l0, _l1)

func blocked(_l0: String) -> Dictionary:
	if _l0.is_empty():
		return TygaZenExtensionTransport.refuse("personaKey-required")
	return await TygaZenExtensionTransport.fetch(client, MODULE, _base(), PREFIX,
		"/blocks?personaKey=" + TygaZenExtensionTransport.esc(_l0))

func _edge(_l0: int, _l1: String, _l2: String) -> Dictionary:
	if _l1.is_empty() or _l2.is_empty():
		return TygaZenExtensionTransport.refuse("personaKey-required" if _l1.is_empty() else "blockedKey-required")
	return await TygaZenExtensionTransport.fetch(client, MODULE, _base(), PREFIX, "/blocks",
		JSON.stringify({"personaKey": _l1, "blockedKey": _l2}, "", false), _l0)

static func blocked_keys(_l0: Variant) -> PackedStringArray:
	var _l1 := PackedStringArray()
	if _l0 is Dictionary and _l0.get("blocked") is Array:
		for _l2 in _l0["blocked"]:
			_l1.append(str(_l2))
	return _l1

static func utf16_length(_l0: String) -> int:
	return _l0.to_utf16_buffer().size() / 2

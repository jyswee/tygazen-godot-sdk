class_name TygaZenRoomsClient
extends RefCounted

const MODULE := "rooms"
const PREFIX := "/api/v1/players"

var client: TygaZenGameCenterClient

func _init(_l0: TygaZenGameCenterClient) -> void:
	client = _l0

func open(_l0: String) -> Dictionary:
	if _l0.is_empty():
		return TygaZenGameCenterClient.fail("personaKey-required")
	var _l1: String = client.config.rooms_proxy_url if client != null and client.config != null else ""
	return await TygaZenExtensionTransport.fetch(client, MODULE, _l1, PREFIX, "/" + _l0.uri_encode() + "/room")

static func is_pending(_l0: Variant) -> bool:
	return _l0 is Dictionary and _l0.get("ok", false) and _l0.get("data") is Dictionary and _l0["data"].get("pending") == true

static func has_join_url(_l0: Variant) -> bool:
	if not (_l0 is Dictionary) or not _l0.get("ok", false) or not (_l0.get("data") is Dictionary):
		return false
	var _l1: Dictionary = _l0["data"]
	return _l1.get("success") == true and _l1.get("pending") != true and _l1.get("room") is Dictionary \
		and _l1["room"].get("joinUrl") is String and not _l1["room"]["joinUrl"].is_empty()

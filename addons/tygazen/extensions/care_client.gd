class_name TygaZenCareClient
extends RefCounted

const MODULE := "care"
const PREFIX := "/api/v1/players"

var client: TygaZenGameCenterClient

func _init(_l0: TygaZenGameCenterClient) -> void:
	client = _l0

func get_care(_l0: String) -> Dictionary:
	if _l0.is_empty():
		return TygaZenGameCenterClient.fail("personaKey-required")
	var _l1: String = client.config.care_proxy_url if client != null and client.config != null else ""
	return await TygaZenExtensionTransport.fetch(client, MODULE, _l1, PREFIX, "/" + _l0.uri_encode() + "/care")

static func may_wager(_l0: Variant) -> bool:
	if not (_l0 is Dictionary) or not _l0.get("ok", false):
		return false
	var _l1: Variant = _l0.get("data")
	return _l1 is Dictionary and _l1.get("success") == true and _l1.get("care") is Dictionary and _l1["care"].get("mustRefusePlay") == false

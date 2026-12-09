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

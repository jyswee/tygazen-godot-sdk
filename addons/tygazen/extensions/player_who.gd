class_name TygaZenPlayerWho
extends RefCounted

var success := false
var schema_version := 0
var served_at := ""
var via := ""
var persona_key := ""
var handle := ""
var guest := false
var verified := false
var error := ""
var http_status := 0

const UNPARSEABLE := "unparseable response"

func failed() -> bool:
	return not error.is_empty()

func not_found() -> bool:
	return http_status == 404

static func refused(_l0: String, _l1 := "") -> TygaZenPlayerWho:
	var _l2 := TygaZenPlayerWho.new()
	_l2.error = _l0 + (": " + _l1 if not _l1.is_empty() else "")
	return _l2

static func from_envelope(_l0: Dictionary) -> TygaZenPlayerWho:
	var _l1 := TygaZenPlayerWho.new()
	_l1.http_status = int(_l0.get("status", 0))
	var _l2: Variant = _l0.get("data")
	if _l2 is Dictionary:
		_l1.success = _l2.get("success") == true
		_l1.schema_version = int(_l2["schemaVersion"]) if _l2.get("schemaVersion") is int or _l2.get("schemaVersion") is float else 0
		_l1.served_at = _s(_l2, "servedAt")
		_l1.via = _s(_l2, "via")
		_l1.persona_key = _s(_l2, "personaKey")
		_l1.handle = _s(_l2, "handle")
		_l1.guest = _l2.get("guest") == true
		_l1.verified = _l2.get("verified") == true
	var _l3 := str(_l0.get("error", ""))
	if _l3 == TygaZenGameCenterClient.TRANSPORT:
		var _l4 := str(_l0.get("detail", ""))
		_l1.http_status = 0
		_l1.error = "http 0" + (": " + _l4 if not _l4.is_empty() else "")
		return _l1
	if _l0.get("ok") == true or (_l1.http_status >= 200 and _l1.http_status < 300):
		if not (_l2 is Dictionary):
			_l1.error = UNPARSEABLE
		return _l1
	if _l3 == TygaZenGameCenterClient.NOT_LIVE:
		_l3 = "http %d" % _l1.http_status
	elif _l3 == TygaZenGameCenterClient.CANCELLED:
		var _l4 := str(_l0.get("detail", ""))
		_l3 = _l3 + (": " + _l4 if not _l4.is_empty() else "")
	_l1.error = _l3 if not _l3.is_empty() else "http %d" % _l1.http_status
	return _l1

static func _s(_l0: Dictionary, _l1: String) -> String:
	var _l2: Variant = _l0.get(_l1)
	return _l2 if _l2 is String else ""

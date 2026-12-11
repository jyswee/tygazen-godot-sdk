class_name TygaZenSafetyTarget
extends RefCounted

var persona_key := ""
var clan_id := ""

static func Player(_l0: String) -> TygaZenSafetyTarget:
	var _l1 := TygaZenSafetyTarget.new()
	_l1.persona_key = _l0
	return _l1

static func Clan(_l0: String) -> TygaZenSafetyTarget:
	var _l1 := TygaZenSafetyTarget.new()
	_l1.clan_id = _l0
	return _l1

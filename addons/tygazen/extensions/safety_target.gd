class_name TygaZenSafetyTarget
extends RefCounted

var persona_key := ""
var clan_id := ""
var handle := ""
var avatar_url := ""
var tag := ""
var name := ""
var crest_url := ""

static func Player(_l0: String, _l1 := "", _l2 := "") -> TygaZenSafetyTarget:
	var _l3 := TygaZenSafetyTarget.new()
	_l3.persona_key = _l0
	_l3.handle = _l1
	_l3.avatar_url = _l2
	return _l3

static func Clan(_l0: String, _l1 := "", _l2 := "", _l3 := "") -> TygaZenSafetyTarget:
	var _l4 := TygaZenSafetyTarget.new()
	_l4.clan_id = _l0
	_l4.tag = _l1
	_l4.name = _l2
	_l4.crest_url = _l3
	return _l4

func is_clan() -> bool:
	return not clan_id.is_empty()

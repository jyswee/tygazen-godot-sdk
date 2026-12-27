class_name TygaZenProfileResult
extends RefCounted

var ok := false
var status := 0
var error := ""
var code := ""
var detail := ""
var message := ""
var retry_after := -1
var data: Dictionary = {}
var profile: Dictionary = {}
var cover: Variant = null
var has_cover := false
var persona_key := ""
var schema_version := 0
var served_at := ""
var where := ""
var device := false

func has_retry_after() -> bool:
	return retry_after >= 0

static func refused(_l0: String, _l1 := "") -> TygaZenProfileResult:
	var _l2 := TygaZenProfileResult.new()
	_l2.error = _l0
	_l2.detail = _l1
	return _l2

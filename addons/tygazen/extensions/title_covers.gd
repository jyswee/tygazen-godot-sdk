class_name TygaZenCovers
extends RefCounted

const WIDTHS: Array[int] = [768, 1344, 2688]

static func cover(_l0: Variant) -> Variant:
	if not (_l0 is Dictionary):
		return null
	var _l1: Variant = _l0.get("id")
	if not (_l1 is String) or (_l1 as String).is_empty():
		return null
	var _l2 := {}
	if _l0.get("urls") is Dictionary:
		var _l3: Array[int] = []
		var _l4 := {}
		for _l5 in _l0["urls"]:
			var _l6 := str(_l5)
			var _l7: Variant = _l0["urls"][_l5]
			if _l6.is_valid_int() and not _l6.begins_with("-") and not _l6.begins_with("+") and _l7 is String and not (_l7 as String).is_empty():
				_l3.append(int(_l6))
				_l4[int(_l6)] = _l7
		_l3.sort()
		for _l8 in _l3:
			_l2[_l8] = _l4[_l8]
	return {
		"id": _l1,
		"tag": _l0["tag"] if _l0.get("tag") is String else "",
		"titleSlug": _l0["titleSlug"] if _l0.get("titleSlug") is String else "",
		"isDefault": _l0.get("isDefault") == true,
		"urls": _l2,
	}

static func catalogue(_l0: Variant) -> Dictionary:
	var _l1 := {"covers": [], "default": "", "source": ""}
	if not (_l0 is Dictionary):
		return _l1
	if _l0.get("covers") is Array:
		for _l2 in _l0["covers"]:
			var _l3: Variant = cover(_l2)
			if _l3 != null:
				_l1["covers"].append(_l3)
	if _l0.get("default") is String:
		_l1["default"] = _l0["default"]
	if _l0.get("source") is String:
		_l1["source"] = _l0["source"]
	return _l1

static func is_empty(_l0: Variant) -> bool:
	return not (_l0 is Dictionary) or not (_l0.get("covers") is Array) or (_l0["covers"] as Array).is_empty()

static func find(_l0: Variant, _l1: Variant) -> Variant:
	if is_empty(_l0) or not (_l1 is String):
		return null
	for _l2 in _l0["covers"]:
		if _l2["id"] == _l1:
			return _l2
	return null

static func url_for(_l0: Variant, _l1 := 1344.0) -> String:
	if not (_l0 is Dictionary) or not (_l0.get("urls") is Dictionary):
		return ""
	var _l2 := 768 if _l1 < 400.0 else (1344 if _l1 < 900.0 else 2688)
	var _l3: Array = (_l0["urls"] as Dictionary).keys()
	_l3.sort()
	var _l4 := ""
	for _l5 in _l3:
		if int(_l5) >= _l2:
			return str(_l0["urls"][_l5])
		_l4 = str(_l0["urls"][_l5])
	return _l4

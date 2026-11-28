class_name TygaZenRules

const KEY_HEX_CHAR := "(?:4[1-9a-f]|5[0-9a]|6[1-9a-f]|7[0-9a]|3[0-9]|5f|2d)"

static func is_canonical_event_name(_l0: String) -> bool:
	if _l0.is_empty():
		return false
	var _l1 := true
	for _l2 in range(_l0.length()):
		var _l3 := _l0.unicode_at(_l2)
		if _l3 == 95:
			if _l1:
				return false
			_l1 = true
			continue
		if not ((_l3 >= 97 and _l3 <= 122) or (_l3 >= 48 and _l3 <= 57)):
			return false
		_l1 = false
	return not _l1

static func trim_event_name(_l0: String) -> String:
	return _l0.strip_edges()

static func scaffolding(_l0: String) -> bool:
	for _l1 in ["[H-CONTEXT]", "player_dialogue", "ambient_trigger", "compaction-summary"]:
		if _l0.find(_l1) >= 0:
			return true
	var _l2 := _l0.find("Round")
	while _l2 >= 0:
		var _l3 := _l2 + 5
		while _l3 < _l0.length() and (_l0[_l3] == " " or _l0[_l3] == "\t"):
			_l3 += 1
		var _l4 := 0
		while _l3 + _l4 < _l0.length() and _l0[_l3 + _l4] >= "0" and _l0[_l3 + _l4] <= "9":
			_l4 += 1
		if _l4 >= 3:
			return true
		_l2 = _l0.find("Round", _l2 + 1)
	return false

static func has_game_key(_l0: String) -> bool:
	return RegEx.create_from_string("vgk_[A-Za-z0-9_\\-]{20,}").search(_l0) != null

static func find_game_key(_l0: PackedByteArray) -> int:
	var _l1 := _l0.hex_encode()
	var _l2 := RegEx.create_from_string("\\G76676b5f" + KEY_HEX_CHAR + "{20,}")
	var _l3 := RegEx.create_from_string("\\G760067006b005f00(?:" + KEY_HEX_CHAR + "00){20,}")
	for _l4 in [["76676b5f", _l2], ["760067006b005f00", _l3]]:
		var _l5: int = _l1.find(_l4[0])
		while _l5 >= 0:
			if _l5 % 2 == 0 and _l4[1].search(_l1, _l5) != null:
				return _l5 / 2
			_l5 = _l1.find(_l4[0], _l5 + 1)
	return -1

static func find_game_key_in_file(_l0: String) -> int:
	var _l1 := FileAccess.open(_l0, FileAccess.READ)
	if _l1 == null:
		return -1
	var _l2 := 0
	var _l3 := PackedByteArray()
	while true:
		var _l4 := _l1.get_buffer(8 << 20)
		if _l4.is_empty():
			break
		var _l5 := _l3 + _l4
		var _l6 := find_game_key(_l5)
		if _l6 >= 0:
			return _l2 - _l3.size() + _l6
		_l2 += _l4.size()
		_l3 = _l5.slice(maxi(0, _l5.size() - 128))
	return -1

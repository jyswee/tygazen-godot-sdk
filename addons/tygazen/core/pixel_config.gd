class_name TygaZenPixelConfig
extends RefCounted

var seed := ""
var parts: Dictionary = {}

const PART_CHOSEN := "chosen"
const PART_OFF := "off"
const PART_ABSENT := "absent"
var colors: Dictionary = {}
var patch: Array = []
var probabilities: Dictionary = {}
var catalog_version: String = TygaZenPixelArtCatalog.STYLE_VERSION

func part_state(_l0: String) -> String:
	if not parts.has(_l0):
		return PART_ABSENT
	return PART_OFF if parts[_l0] == null else PART_CHOSEN

func set_part_off(_l0: String) -> void:
	parts[_l0] = null

func clear_part(_l0: String) -> void:
	parts.erase(_l0)

static func make(_l0: String) -> TygaZenPixelConfig:
	var _l1 := TygaZenPixelConfig.new()
	_l1.seed = _l0
	return _l1

func clone() -> TygaZenPixelConfig:
	var _l0 := TygaZenPixelConfig.new()
	_l0.seed = seed
	_l0.catalog_version = catalog_version
	_l0.parts = parts.duplicate()
	_l0.colors = colors.duplicate()
	_l0.probabilities = probabilities.duplicate()
	_l0.patch = patch.duplicate(true)
	return _l0

static func _esc(_l0: String) -> String:
	return _l0.replace("\\", "\\\\").replace("\"", "\\\"")

func hub_json() -> String:
	var _l0 := "{\"seed\":\"" + _esc(seed) + "\",\"parts\":{"
	var _l1 := true
	for _l2 in parts:
		if not _l1:
			_l0 += ","
		_l1 = false
		_l0 += "\"" + _esc(str(_l2)) + "\":" + ("null" if parts[_l2] == null else "\"" + _esc(str(parts[_l2])) + "\"")
	_l0 += "},\"colors\":{"
	_l1 = true
	for _l2 in colors:
		if not _l1:
			_l0 += ","
		_l1 = false
		_l0 += "\"" + _esc(hub_color_key(str(_l2))) + "\":\"" + _esc(str(colors[_l2])) + "\""
	_l0 += "}"
	if not patch.is_empty():
		_l0 += ",\"patch\":" + _patch_json()
	return _l0 + "}"

static func hub_color_key(_l0: String) -> String:
	return _l0 if _l0.ends_with("Color") else _l0 + "Color"

static func color_group(key: String) -> String:
	return key.trim_suffix("Color")

func _patch_json() -> String:
	var _l0 := PackedStringArray()
	for _l1 in patch:
		_l0.append("[%d,%d,\"%s\"]" % [int(_l1[0]), int(_l1[1]), _esc(str(_l1[2]))])
	return "[" + ",".join(_l0) + "]"

static func parse_patch(_l0: Variant) -> Array:
	var _l1: Array = []
	if not (_l0 is Array):
		return _l1
	for _l2 in _l0:
		if not (_l2 is Array) or _l2.size() < 3 or not (_l2[0] is float or _l2[0] is int) or not (_l2[1] is float or _l2[1] is int):
			continue
		var _l3 := int(_l2[0])
		var _l4 := int(_l2[1])
		var _l5 := str(_l2[2]).strip_edges().to_lower()
		if _l3 < 0 or _l3 > 15 or _l4 < 0 or _l4 > 15:
			continue
		if _l5 != "clear" and _l5 != "skin":
			var _l6 := _l5.trim_prefix("#")
			if _l6.length() != 6 or not _l6.is_valid_hex_number():
				continue
			_l5 = "#" + _l6
		_l1.append([_l3, _l4, _l5])
	return _l1

func full_json() -> String:
	var _l0 := hub_json()
	_l0 = _l0.substr(0, _l0.length() - 1)
	_l0 += ",\"probabilities\":{"
	var _l1 := true
	for _l2 in probabilities:
		if not _l1:
			_l0 += ","
		_l1 = false
		_l0 += "\"" + str(_l2) + "\":" + str(int(probabilities[_l2]))
	return _l0 + "},\"catalog\":\"" + TygaZenPixelArtCatalog.STYLE_VERSION + "\"}"

static func parse(_l0: String) -> TygaZenPixelConfig:
	var _l1 := TygaZenPixelConfig.new()
	if _l0.is_empty():
		return _l1
	var _l2: Variant = JSON.parse_string(_l0)
	if not (_l2 is Dictionary):
		return _l1
	var _l3: Dictionary = _l2
	if _l3.has("pixel") and _l3["pixel"] is Dictionary:
		_l3 = _l3["pixel"]
	var _l4: Variant = _l3.get("seed")
	_l1.seed = "" if _l4 == null else str(_l4)
	var _l5: Variant = _l3.get("catalog")
	_l1.catalog_version = TygaZenPixelArtCatalog.STYLE_VERSION if _l5 == null else str(_l5)
	if _l3.get("parts") is Dictionary:
		for _l6 in _l3["parts"]:
			_l1.parts[str(_l6)] = null if _l3["parts"][_l6] == null else str(_l3["parts"][_l6])
	if _l3.get("colors") is Dictionary:
		for _l6 in _l3["colors"]:
			if _l3["colors"][_l6] != null:
				_l1.colors[color_group(str(_l6))] = str(_l3["colors"][_l6]).trim_prefix("#")
	_l1.patch = parse_patch(_l3.get("patch"))
	if _l3.get("probabilities") is Dictionary:
		for _l6 in _l3["probabilities"]:
			var _l7: Variant = _l3["probabilities"][_l6]
			if _l7 is float or _l7 is int:
				_l1.probabilities[str(_l6)] = int(_l7)
	return _l1

func key() -> String:
	var _l0 := seed + "|"
	for _l1 in parts:
		_l0 += str(_l1) + "=" + ("null" if parts[_l1] == null else str(parts[_l1])) + ";"
	_l0 += "|"
	for _l1 in colors:
		_l0 += str(_l1) + "=" + str(colors[_l1]) + ";"
	_l0 += "|"
	for _l1 in probabilities:
		_l0 += str(_l1) + "=" + str(probabilities[_l1]) + ";"
	if not patch.is_empty():
		_l0 += "|" + _patch_json()
	return _l0

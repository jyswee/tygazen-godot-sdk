class_name TygaZenPixelConfig
extends RefCounted

var seed := ""
var parts: Dictionary = {}

const PART_CHOSEN := "chosen"
const PART_OFF := "off"
const PART_ABSENT := "absent"
var colors: Dictionary = {}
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
		_l0 += "\"" + _esc(str(_l2)) + "\":\"" + _esc(str(colors[_l2])) + "\""
	return _l0 + "}}"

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
				_l1.colors[str(_l6)] = str(_l3["colors"][_l6]).trim_prefix("#")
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
	return _l0

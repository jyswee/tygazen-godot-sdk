extends RefCounted
const Face := preload("res://addons/tygazen/avatar_editor/face_grid.gd")

var recipe: Dictionary = {}
var opened: Dictionary = {}
var tab := "skin"

func _init(_l0: Dictionary = {}) -> void:
	recipe = _l0.duplicate(true)
	opened = _l0.duplicate(true)

static func tabs() -> Array:
	return Face.data().tabs

static func tab_of(_l0: String) -> Dictionary:
	for _l1 in tabs():
		if _l1.id == _l0:
			return _l1
	return {}

static func palette(_l0: String) -> Array:
	return Face.data().palettes.get(_l0, [])

func tiles(_l0: String = "") -> Array:
	var _l1 := tab_of(_l0 if _l0 != "" else tab)
	var _l2: Array = []
	if _l1.get("shape") != null:
		var _l3: Array = []
		if _l1.get("none") != null:
			_l3.append(null)
		_l3.append_array((Face.data().parts[_l1.shape] as Dictionary).keys())
		for _l4 in _l3:
			var _l5 := recipe.duplicate(true)
			_l5.parts[_l1.shape] = _l4
			_l2.append({"value": _l4, "recipe": _l5})
	else:
		for _l6 in palette(_l1.color):
			var _l5 := recipe.duplicate(true)
			_l5.colors[_l1.color] = _l6
			_l2.append({"value": _l6, "recipe": _l5})
	return _l2

func swatches(_l0: String = "") -> Array:
	var _l1 := tab_of(_l0 if _l0 != "" else tab)
	if _l1.get("shape") == null or recipe.parts.get(_l1.shape) == null:
		return []
	return palette(_l1.color)

func is_on(_l0: String, _l1) -> bool:
	var _l2 := tab_of(_l0)
	if _l2.get("shape") != null:
		return recipe.parts.get(_l2.shape) == _l1
	return recipe.colors.get(_l2.color) == _l1

func choose_part(_l0: String, _l1) -> void:
	var _l2 := tab_of(_l0)
	if _l2.get("shape") != null:
		recipe.parts[_l2.shape] = _l1
	else:
		recipe.colors[_l2.color] = _l1

func choose_color(_l0: String, _l1: String) -> void:
	recipe.colors[tab_of(_l0).color] = _l1

func shuffle(_l0: RandomNumberGenerator) -> void:
	for _l1 in tabs():
		if _l1.get("shape") != null:
			var _l2: Array = (Face.data().parts[_l1.shape] as Dictionary).keys()
			var _l3 := 0.1 if _l1.shape == "hair" else 0.6
			recipe.parts[_l1.shape] = null if _l1.get("none") != null and _l0.randf() < _l3 else _l2[_l0.randi_range(0, _l2.size() - 1)]
	for _l1 in tabs():
		if _l1.get("color") != null:
			var _l4 := palette(_l1.color)
			if not _l4.is_empty():
				recipe.colors[_l1.color] = _l4[_l0.randi_range(0, _l4.size() - 1)]

func cancel() -> void:
	recipe = opened.duplicate(true)

func changed() -> bool:
	return JSON.stringify(recipe, "", true) != JSON.stringify(opened, "", true)

static func tile_image(_l0: Dictionary, _l1, _l2: int) -> Image:
	var _l3 := Face.image(_l0)
	if _l1 != null:
		var _l4 := String(_l1).split(" ")
		_l3 = _l3.get_region(Rect2i(int(_l4[0]), int(_l4[1]), int(_l4[2]), int(_l4[3])))
	var _l5 := maxf(1.0, floor(_l2 / float(maxi(_l3.get_width(), _l3.get_height()))))
	_l3.resize(int(_l3.get_width() * _l5), int(_l3.get_height() * _l5), Image.INTERPOLATE_NEAREST)
	return _l3

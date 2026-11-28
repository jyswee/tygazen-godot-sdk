extends RefCounted
const VERSION := 1

static func save(_l0: String, _l1: Dictionary, _l2: Dictionary) -> bool:
	DirAccess.make_dir_recursive_absolute(_l0.get_base_dir())
	var _l3 := FileAccess.open(_l0, FileAccess.WRITE)
	if _l3 == null:
		return false
	_l3.store_string(JSON.stringify({"v": VERSION, "recipe": _l1, "body": _l2, "at": int(Time.get_unix_time_from_system())}))
	return true

static func load(_l0: String) -> Dictionary:
	if not FileAccess.file_exists(_l0):
		return {}
	var _l1 = JSON.parse_string(FileAccess.get_file_as_string(_l0))
	if not (_l1 is Dictionary) or int(_l1.get("v", 0)) != VERSION or not (_l1.get("recipe") is Dictionary) or not (_l1.recipe.get("parts") is Dictionary):
		return {}
	return {"recipe": _l1.recipe, "body": _l1.get("body") if _l1.get("body") is Dictionary else {}}

static func clear(_l0: String) -> void:
	if FileAccess.file_exists(_l0):
		DirAccess.remove_absolute(_l0)

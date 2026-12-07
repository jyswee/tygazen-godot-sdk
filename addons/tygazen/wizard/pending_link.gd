class_name TygaZenPendingLink
extends RefCounted

const FILE := "user://tygazen/pending.json"
const TTL_SECONDS := 15 * 60

static func save(_l0: bool, _l1: String, _l2: String, _l3: String, _l4: int = -1) -> void:
	if _l2.is_empty():
		return
	var _l5 := _l4 if _l4 >= 0 else int(Time.get_unix_time_from_system())
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://tygazen"))
	var _l6 := FileAccess.open(FILE, FileAccess.WRITE)
	if _l6 != null:
		_l6.store_string(JSON.stringify({"login": _l0, "email": _l1, "poll": _l2, "sentTo": _l3,
			"expiresUnix": _l5 + TTL_SECONDS}))

static func read(_l0: int = -1) -> Variant:
	if not FileAccess.file_exists(FILE):
		return null
	var _l1: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	if not (_l1 is Dictionary) or str(_l1.get("poll", "")).is_empty() or seconds_left_of(_l1, _l0) <= 0:
		clear()
		return null
	return {"login": bool(_l1.get("login", false)), "email": str(_l1.get("email", "")), "poll": str(_l1["poll"]),
		"sentTo": str(_l1.get("sentTo", "")) if _l1.get("sentTo") != null else "", "expiresUnix": int(_l1.get("expiresUnix", 0))}

static func seconds_left_of(_l0: Dictionary, _l1: int = -1) -> int:
	var _l2 := _l1 if _l1 >= 0 else int(Time.get_unix_time_from_system())
	return maxi(0, int(_l0.get("expiresUnix", 0)) - _l2)

static func seconds_left(_l0: int) -> int:
	var _l1: Variant = read()
	return seconds_left_of(_l1) if _l1 != null else _l0

static func clear() -> void:
	if FileAccess.file_exists(FILE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))

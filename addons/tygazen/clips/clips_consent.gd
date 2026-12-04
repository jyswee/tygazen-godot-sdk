class_name TygaZenClipsConsent
extends RefCounted

const FILE := "user://tygazen/clips.cfg"
const SECTION := "prefs"
const KEY := "tygazen.clips.recording"
const KEY_REPORTED := "tygazen.clips.recording.reported"

const UNKNOWN := -1
const NO := 0
const YES := 1

static func name_of(answer: int) -> String:
	return "Yes" if answer == YES else ("No" if answer == NO else "Unknown")

static func answer() -> int:
	var _l0 := int(_load().get_value(SECTION, KEY, UNKNOWN))
	return _l0 if _l0 == YES or _l0 == NO else UNKNOWN

static func set_answer(_l0: bool) -> void:
	var _l1 := _load()
	_l1.set_value(SECTION, KEY, YES if _l0 else NO)
	_save(_l1)

static func reported() -> String:
	return str(_load().get_value(SECTION, KEY_REPORTED, ""))

static func set_reported(_l0: String) -> void:
	var _l1 := _load()
	_l1.set_value(SECTION, KEY_REPORTED, _l0)
	_save(_l1)

static func clear() -> void:
	if FileAccess.file_exists(FILE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))

static func _load() -> ConfigFile:
	var _l0 := ConfigFile.new()
	_l0.load(FILE)
	return _l0

static func _save(_l0: ConfigFile) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://tygazen"))
	_l0.save(FILE)

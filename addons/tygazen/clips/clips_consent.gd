class_name TygaZenClipsConsent
extends RefCounted

const FILE := "user://tygazen/clips.cfg"
const SECTION := "prefs"
const LEGACY_KEY := "tygazen.clips.recording"
const LEGACY_KEY_REPORTED := "tygazen.clips.recording.reported"
const KEY_PREFIX := "tygazen.clips.recording."
const REPORTED_PREFIX := "tygazen.clips.recording.reported."

const UNKNOWN := -1
const NO := 0
const YES := 1

static func name_of(answer: int) -> String:
	return "Yes" if answer == YES else ("No" if answer == NO else "Unknown")

static func answer(_l0: String) -> int:
	if _l0.is_empty():
		return UNKNOWN
	var _l1 := int(_load().get_value(SECTION, KEY_PREFIX + _l0, UNKNOWN))
	return _l1 if _l1 == YES or _l1 == NO else UNKNOWN

static func set_answer(_l0: String, _l1: bool) -> bool:
	if _l0.is_empty():
		return false
	var _l2 := _load()
	_l2.set_value(SECTION, KEY_PREFIX + _l0, YES if _l1 else NO)
	_save(_l2)
	return true

static func reported(_l0: String) -> int:
	if _l0.is_empty():
		return UNKNOWN
	var _l1 := int(_load().get_value(SECTION, REPORTED_PREFIX + _l0, UNKNOWN))
	return _l1 if _l1 == YES or _l1 == NO else UNKNOWN

static func set_reported(_l0: String, _l1: int) -> void:
	if _l0.is_empty():
		return
	var _l2 := _load()
	_l2.set_value(SECTION, REPORTED_PREFIX + _l0, _l1)
	_save(_l2)

static func migrate_legacy() -> bool:
	if not FileAccess.file_exists(FILE):
		return false
	var _l0 := ConfigFile.new()
	if _l0.load(FILE) != OK:
		return false
	var _l1 := false
	for _l2 in [LEGACY_KEY, LEGACY_KEY_REPORTED]:
		if _l0.has_section_key(SECTION, _l2):
			_l0.erase_section_key(SECTION, _l2)
			_l1 = true
	if _l1:
		_save(_l0)
	return _l1

static func clear() -> void:
	if FileAccess.file_exists(FILE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))

static func _load() -> ConfigFile:
	migrate_legacy()
	var _l0 := ConfigFile.new()
	_l0.load(FILE)
	return _l0

static func _save(_l0: ConfigFile) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://tygazen"))
	_l0.save(FILE)

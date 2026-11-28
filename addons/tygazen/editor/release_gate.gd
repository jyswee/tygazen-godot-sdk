@tool
class_name TygaZenReleaseGate
extends EditorExportPlugin

const SKIP_DIRS: Array[String] = [".git", ".godot", ".import", "__pycache__"]
const ZIP_EXTS: Array[String] = ["zip", "apk", "ipa", "aab", "pck"]

var _output := ""
var _project_hits: Array[String] = []

func _get_name() -> String:
	return "TygaZenReleaseGate"

func _export_begin(_l0: PackedStringArray, _l1: bool, _l2: String, _l3: int) -> void:
	_output = _l2
	_project_hits = scan_tree(ProjectSettings.globalize_path("res://"))
	for _l4 in _project_hits:
		push_error("[TygaZen] release gate: game key shape in the project: " + _l4)

func _export_end() -> void:
	var _l0: Array[String] = _project_hits.duplicate()
	for _l1 in artifacts(_output):
		_l0.append_array(scan_artifact(_l1))
	if _l0.is_empty():
		print("[TygaZen] release gate: no game key in the project or the exported artefacts")
		return
	for _l1 in artifacts(_output):
		_remove(_l1)
	var _l2 := "A vgk_ game key is in the build. A key never ships in a client: hold it on your backend and set " \
		+ "clips_proxy_url / roster_proxy_url, or read it from TYGAZEN_GAME_KEY in editor and server tooling. The " \
		+ "exported artefacts were removed. Hits:\n  " + "\n  ".join(_l0)
	push_error("[TygaZen] release gate: " + _l2)
	var _l3 := get_export_platform()
	if _l3 != null:
		_l3.add_message(EditorExportPlatform.EXPORT_MESSAGE_ERROR, "TygaZen release gate", _l2)
	if _cli_export():
		OS.kill(OS.get_process_id())

static func _cli_export() -> bool:
	for _l0 in OS.get_cmdline_args():
		if _l0 in ["--export-release", "--export-debug", "--export-pack", "--export-patch"]:
			return true
	return false

static func artifacts(_l0: String) -> Array[String]:
	var _l1: Array[String] = []
	if _l0.is_empty():
		return _l1
	if DirAccess.dir_exists_absolute(_l0):
		_l1.append_array(_files_under(_l0, false))
	elif FileAccess.file_exists(_l0):
		_l1.append(_l0)
	var _l2 := _l0.get_basename() + ".pck"
	if _l2 != _l0 and FileAccess.file_exists(_l2):
		_l1.append(_l2)
	return _l1

static func _remove(_l0: String) -> void:
	if DirAccess.dir_exists_absolute(_l0):
		for _l1 in _files_under(_l0, false):
			DirAccess.remove_absolute(_l1)
		DirAccess.remove_absolute(_l0)
	elif FileAccess.file_exists(_l0):
		DirAccess.remove_absolute(_l0)

static func _files_under(_l0: String, _l1: bool) -> Array[String]:
	var _l2: Array[String] = []
	var _l3 := DirAccess.open(_l0)
	if _l3 == null:
		return _l2
	_l3.include_hidden = true
	_l3.list_dir_begin()
	var _l4 := _l3.get_next()
	while not _l4.is_empty():
		var _l5 := _l0.path_join(_l4)
		if _l3.current_is_dir():
			if not (_l1 and _l4 in SKIP_DIRS):
				_l2.append_array(_files_under(_l5, _l1))
		else:
			_l2.append(_l5)
		_l4 = _l3.get_next()
	_l3.list_dir_end()
	return _l2

static func scan_tree(_l0: String) -> Array[String]:
	var _l1: Array[String] = []
	for _l2 in _files_under(_l0.trim_suffix("/"), true):
		var _l3 := TygaZenRules.find_game_key_in_file(_l2)
		if _l3 >= 0:
			_l1.append(_l2 + ":" + str(_l3))
	return _l1

static func scan_artifact(_l0: String) -> Array[String]:
	var _l1: Array[String] = []
	var _l2 := _l0.get_extension().to_lower()
	if _l2 in ["zip", "apk", "ipa", "aab"]:
		var _l3 := ZIPReader.new()
		if _l3.open(_l0) == OK:
			for _l4 in _l3.get_files():
				var _l5 := TygaZenRules.find_game_key(_l3.read_file(_l4))
				if _l5 >= 0:
					_l1.append(_l0 + "!" + _l4 + ":" + str(_l5))
			_l3.close()
			return _l1
	var _l5 := TygaZenRules.find_game_key_in_file(_l0)
	if _l5 >= 0:
		_l1.append(_l0 + ":" + str(_l5))
	return _l1

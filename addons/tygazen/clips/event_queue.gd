class_name TygaZenClipEventQueue
extends RefCounted

const FILE := "user://tygazen/clips-queue.jsonl"

var _pending: Array[Dictionary] = []
var _held: Dictionary = {}
var _in_flight: Array[Dictionary] = []
var _verbose := false
var restored_raw: Array[String] = []
var path := FILE

func _init(_l0: bool, _l1: String = FILE) -> void:
	_verbose = _l0
	path = _l1
	_restore()

func count() -> int:
	return _pending.size()

func ready() -> int:
	var _l0 := 0
	for _l1 in _pending:
		if not _held.has(_l1["event_id"]):
			_l0 += 1
	return _l0

func held(_l0: String) -> bool:
	return _held.has(_l0)

static func wire(_l0: String, _l1: String, _l2: String, _l3: String, _l4, _l5, _l6: Dictionary, _l7: String = "") -> Dictionary:
	var _l8 := {"event": _l0, "event_id": _l1, "occurred_at": _l2}
	if not _l3.is_empty():
		_l8["session"] = _l3
	if not _l7.is_empty():
		_l8["source_asset"] = _l7
	if _l4 != null or _l5 != null:
		var _l9 := {}
		if _l4 != null:
			_l9["start"] = float(_l4)
		if _l5 != null:
			_l9["duration"] = float(_l5)
		_l8["window"] = _l9
	if _l6 != null and not _l6.is_empty():
		_l8["meta"] = _l6
	return _l8

func enqueue(_l0: Dictionary, _l1: float = 0.0) -> void:
	_pending.append(_l0)
	if _l1 > 0.0:
		_held[_l0["event_id"]] = _l1
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var _l2 := FileAccess.open(path, FileAccess.READ_WRITE if FileAccess.file_exists(path) else FileAccess.WRITE)
	if _l2 == null:
		if _verbose:
			push_warning("[TygaZen] queue persist failed: " + error_string(FileAccess.get_open_error()))
		return
	_l2.seek_end()
	_l2.store_string(JSON.stringify(_l0) + "\n")

func take_batch(_l0: int) -> Array[Dictionary]:
	var _l1: Array[Dictionary] = []
	var _l2: Array[Dictionary] = []
	for _l3 in _pending:
		if _l1.size() < _l0 and not _held.has(_l3["event_id"]):
			_l1.append(_l3)
		else:
			_l2.append(_l3)
	_pending = _l2
	_in_flight = _l1
	return _l1

func extend_hold(_l0: String, _l1: float) -> bool:
	if not _held.has(_l0):
		return false
	_held[_l0] = maxf(float(_held[_l0]), _l1)
	return true

func release(_l0: String, _l1: String) -> bool:
	if not _held.has(_l0):
		return false
	_held.erase(_l0)
	if _l1.is_empty():
		return true
	for _l2 in _pending:
		if _l2["event_id"] == _l0:
			_l2["source_asset"] = _l1
			_rewrite()
			return true
	return true

func release_overdue(_l0: float) -> int:
	var _l1 := 0
	for _l2 in _held.keys():
		if _l0 >= float(_held[_l2]):
			_held.erase(_l2)
			_l1 += 1
	return _l1

func commit() -> void:
	_in_flight = []
	_rewrite()

func requeue(_l0: Array[Dictionary]) -> void:
	_in_flight = []
	_pending = _l0 + _pending

func clear_restored() -> void:
	restored_raw = []
	_rewrite()

func _rewrite() -> void:
	var _l0 := ProjectSettings.globalize_path(path)
	if _pending.is_empty() and _in_flight.is_empty():
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(_l0)
		return
	DirAccess.make_dir_recursive_absolute(_l0.get_base_dir())
	var _l1 := FileAccess.open(path, FileAccess.WRITE)
	if _l1 == null:
		if _verbose:
			push_warning("[TygaZen] queue rewrite failed: " + error_string(FileAccess.get_open_error()))
		return
	for _l2 in _in_flight + _pending:
		_l1.store_string(JSON.stringify(_l2) + "\n")

func _restore() -> void:
	if not FileAccess.file_exists(path):
		return
	var _l0 := FileAccess.get_file_as_string(path)
	for _l1 in _l0.split("\n", false):
		var _l2 := _l1.strip_edges()
		if not _l2.is_empty():
			restored_raw.append(_l2)
	if _verbose and not restored_raw.is_empty():
		print("[TygaZen] restored %d persisted event(s)" % restored_raw.size())

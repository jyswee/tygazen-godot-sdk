extends RefCounted
const BR := preload("res://addons/tygazen/avatar_editor/body_rig.gd")
const DRACO := "KHR_draco_mesh_compression"

static func sha256_hex(_l0: PackedByteArray) -> String:
	var _l1 := HashingContext.new()
	_l1.start(HashingContext.HASH_SHA256)
	_l1.update(_l0)
	return _l1.finish().hex_encode()

static func glb_json(_l0: PackedByteArray) -> Dictionary:
	if _l0.size() < 20 or _l0.slice(0, 4).get_string_from_ascii() != "glTF":
		return {}
	var _l1 := _l0.decode_u32(12)
	if _l0.decode_u32(16) != 0x4E4F534A or 20 + _l1 > _l0.size():
		return {}
	var _l2 = JSON.parse_string(_l0.slice(20, 20 + _l1).get_string_from_utf8())
	return _l2 if _l2 is Dictionary else {}

static func uses_draco(_l0: PackedByteArray) -> bool:
	var _l1 := glb_json(_l0)
	return (_l1.get("extensionsUsed", []) as Array).has(DRACO) or (_l1.get("extensionsRequired", []) as Array).has(DRACO)

static func load_body(_l0: PackedByteArray, _l1 := "") -> Dictionary:
	if glb_json(_l0).is_empty():
		return {"ok": false, "error": "not a GLB"}
	if _l1 != "" and sha256_hex(_l0) != _l1.to_lower():
		return {"ok": false, "error": "sha256 does not match contentHash"}
	if uses_draco(_l0):
		return {"ok": false, "error": "Draco GLB: the native client needs the canonical no-Draco body"}
	var _l2 := BR.from_bytes(_l0, "member body")
	if _l2.is_empty() or _l2.skeleton == null or _l2.mesh_instance == null:
		return {"ok": false, "error": "no rigged Tygazen in the GLB"}
	return {"ok": true, "rig": _l2}

static func cache_path(_l0: String, _l1: String) -> String:
	return _l0.path_join(_l1.to_lower() + ".glb")

static func cached(_l0: String, _l1: String) -> PackedByteArray:
	var _l2 := cache_path(_l0, _l1)
	if _l1 == "" or not FileAccess.file_exists(_l2):
		return PackedByteArray()
	var _l3 := FileAccess.get_file_as_bytes(_l2)
	return _l3 if sha256_hex(_l3) == _l1.to_lower() else PackedByteArray()

static func fetch(_l0: Node, _l1: Dictionary, _l2: String) -> Dictionary:
	var _l3 := String(_l1.get("contentHash", ""))
	var _l4 := String(_l1.get("url", ""))
	if _l3 == "":
		return {"ok": false, "error": "no contentHash", "from": ""}
	var _l5 := cached(_l2, _l3)
	if not _l5.is_empty():
		var _l6 := load_body(_l5, _l3)
		_l6.from = "cache"
		return _l6
	if not _l4.begins_with("https://"):
		return {"ok": false, "error": "no https url", "from": ""}
	var _l7 := HTTPRequest.new()
	_l0.add_child(_l7)
	if _l7.request(_l4) != OK:
		_l7.queue_free()
		return {"ok": false, "error": "request not sent", "from": "net"}
	var _l8: Array = await _l7.request_completed
	_l7.queue_free()
	if int(_l8[0]) != HTTPRequest.RESULT_SUCCESS or int(_l8[1]) != 200:
		return {"ok": false, "error": "download failed (%d, HTTP %d)" % [int(_l8[0]), int(_l8[1])], "from": "net"}
	_l5 = _l8[3]
	var _l9 := load_body(_l5, _l3)
	if _l9.ok:
		DirAccess.make_dir_recursive_absolute(_l2)
		var _l10 := FileAccess.open(cache_path(_l2, _l3), FileAccess.WRITE)
		if _l10 != null:
			_l10.store_buffer(_l5)
	_l9.from = "net"
	return _l9

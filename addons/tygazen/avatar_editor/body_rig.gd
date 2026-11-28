extends RefCounted
const VB := preload("res://addons/tygazen/avatar_editor/voxel_build.gd")
const VM := preload("res://addons/tygazen/avatar_editor/voxel_mesh.gd")
const RECIPE_PATH := "res://addons/tygazen/avatar_editor/data/rig_recipe.json"

static func rig_path() -> String:
	var _l0: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(RECIPE_PATH))
	return "res://addons/tygazen/avatar_editor/data/rig_%s.glb" % _l0.generatorVersion

static func rig_recipe() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(RECIPE_PATH))

static func load_rig() -> Dictionary:
	return from_bytes(FileAccess.get_file_as_bytes(rig_path()), rig_path())

static func from_bytes(_l0: PackedByteArray, _l1 := "glb") -> Dictionary:
	var _l2 := GLTFDocument.new()
	var _l3 := GLTFState.new()
	var _l4 := _l2.append_from_buffer(_l0, "", _l3)
	if _l4 != OK:
		push_error("tygazen: cannot read %s (%d)" % [_l1, _l4])
		return {}
	var _l5: Node3D = _l2.generate_scene(_l3)
	return {"root": _l5, "skeleton": _l5.find_child("Skeleton3D", true, false),
		"mesh_instance": _first_mesh(_l5),
		"player": _l5.find_child("AnimationPlayer", true, false)}

static func _first_mesh(_l0: Node) -> MeshInstance3D:
	if _l0 is MeshInstance3D:
		return _l0
	for _l1 in _l0.get_children():
		var _l2 := _first_mesh(_l1)
		if _l2 != null:
			return _l2
	return null

static func bind_names(_l0: Dictionary) -> Array:
	var _l1: MeshInstance3D = _l0.mesh_instance
	var _l2: Skeleton3D = _l0.skeleton
	var _l3: Array = []
	for _l4 in _l1.skin.get_bind_count():
		var _l5 := _l1.skin.get_bind_bone(_l4)
		_l3.append(_l2.get_bone_name(_l5) if _l5 >= 0 else String(_l1.skin.get_bind_name(_l4)))
	return _l3

static func dress(_l0: Dictionary, _l1: Dictionary) -> void:
	var _l2: MeshInstance3D = _l0.mesh_instance
	_l2.mesh = VM.build(_l1, bind_names(_l0))

static func play(_l0: Dictionary, _l1 := "Idle") -> void:
	var _l2: AnimationPlayer = _l0.player
	if _l2 != null and _l2.has_animation(_l1):
		_l2.get_animation(_l1).loop_mode = Animation.LOOP_LINEAR
		_l2.play(_l1)

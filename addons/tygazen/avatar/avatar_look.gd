class_name TygaZenAvatarLook
extends RefCounted

const Editor := preload("res://addons/tygazen/avatar_editor/editor_screen.gd")
const LookDraft := preload("res://addons/tygazen/avatar_editor/look_draft.gd")
const _VB := preload("res://addons/tygazen/avatar_editor/voxel_build.gd")
const _BR := preload("res://addons/tygazen/avatar_editor/body_rig.gd")

const LOOK_FILE := "user://tygazen/look.json"

const FACE_2D := "face2d"
const VOXEL := "voxel"
const BODY_KINDS: Array[Dictionary] = [{"id": FACE_2D, "label": "2D"}, {"id": VOXEL, "label": "3D"}]

static func kind_ids() -> Array[String]:
	var _l0: Array[String] = []
	for _l1 in BODY_KINDS:
		_l0.append(String(_l1.id))
	return _l0

static func is_kind(_l0: String) -> bool:
	return kind_ids().has(_l0)

static func body(_l0: Dictionary, _l1: String = VOXEL, _l2: Dictionary = {}) -> Dictionary:
	if _l1 != VOXEL:
		return {}
	var _l3 := _BR.load_rig()
	if _l3.is_empty():
		return {}
	_BR.dress(_l3, _VB.build(_l0, _l2, []))
	return _l3

const SLOTS := {"skin": "skinColor", "hair": "hairColor", "eyes": "eyesColor", "mouth": "mouthColor",
	"clothing": "clothingColor", "glasses": "glassesColor", "hat": "hatColor", "accessories": "accessoriesColor"}

const DEFAULT_BODY := {"idTag": "qr"}

static func recipe_of(_l0: TygaZenPixelConfig) -> Dictionary:
	var r := TygaZenPixelArtRenderer.resolve(_l0)
	var _l1 := {}
	for _l2 in TygaZenPixelArtRenderer.GROUPS:
		var _l3 := r.part(_l2)
		_l1[_l2] = null if _l3.is_empty() else _l3
	var _l4 := {}
	for _l2 in SLOTS:
		_l4[SLOTS[_l2]] = r.color(_l2).trim_prefix("#")
	return {"seed": _l0.seed, "parts": _l1, "colors": _l4}

static func config_of(_l0: Dictionary) -> TygaZenPixelConfig:
	var _l1 = _l0.get("seed")
	var _l2 := TygaZenPixelConfig.make("" if _l1 == null else str(_l1))
	var _l3: Dictionary = _l0.get("parts", {}) if _l0.get("parts") is Dictionary else {}
	for _l4 in TygaZenPixelArtRenderer.GROUPS:
		if not _l3.has(_l4):
			continue
		if _l3[_l4] == null:
			_l2.set_part_off(_l4)
		else:
			_l2.parts[_l4] = str(_l3[_l4])
			if TygaZenPixelArtRenderer.optional(_l4):
				_l2.probabilities[_l4] = 100
	var _l5: Dictionary = _l0.get("colors", {}) if _l0.get("colors") is Dictionary else {}
	for _l4 in SLOTS:
		var _l6 = _l5.get(SLOTS[_l4])
		if _l6 != null and not str(_l6).is_empty():
			_l2.colors[_l4] = str(_l6).trim_prefix("#")
	return _l2

static func load_draft(_l0: String = LOOK_FILE) -> Dictionary:
	var _l1 := LookDraft.load(_l0)
	if _l1.is_empty():
		return {}
	var _l2 = JSON.parse_string(FileAccess.get_file_as_string(_l0))
	var _l3: Dictionary = _l2.get("bodies") if _l2 is Dictionary and _l2.get("bodies") is Dictionary else {VOXEL: _l1.body}
	var _l4 := String(_l2.get("kind", "")) if _l2 is Dictionary else ""
	return {"recipe": _l1.recipe, "kind": _l4 if is_kind(_l4) else FACE_2D, "bodies": _l3,
		"body": _l3.get(VOXEL, {}) if _l3.get(VOXEL) is Dictionary else {}}

static func clear_draft(_l0: String = LOOK_FILE) -> void:
	if FileAccess.file_exists(_l0):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_l0))

static func save_draft(_l0: Dictionary, _l1: Dictionary, _l2: String = FACE_2D, _l3: String = LOOK_FILE) -> bool:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_l3.get_base_dir()))
	var _l4 := FileAccess.open(_l3, FileAccess.WRITE)
	if _l4 == null:
		return false
	var _l5: Dictionary = _l1.get(VOXEL, {}) if _l1.get(VOXEL) is Dictionary else {}
	_l4.store_string(JSON.stringify({"v": LookDraft.VERSION, "recipe": _l0, "body": _l5, "kind": _l2 if is_kind(_l2) else FACE_2D,
		"bodies": _l1, "at": int(Time.get_unix_time_from_system())}))
	return true

static func open_editor(_l0: Node, _l1: TygaZenPixelConfig = null, _l2: Callable = Callable(),
		on_closed: Callable = Callable()) -> Control:
	var _l3 := load_draft()
	var _l4: Dictionary = {}
	var body: Dictionary = DEFAULT_BODY.duplicate()
	var _l5: Dictionary = {}
	var _l6 := FACE_2D
	if not _l3.is_empty():
		_l4 = _l3.recipe
		_l5 = _l3.bodies
		_l6 = _l3.kind
		if not (_l3.body as Dictionary).is_empty():
			body = _l3.body
	elif _l1 != null:
		_l4 = recipe_of(_l1)
	else:
		var _l7 := TygaZenWizardScreen.load_my_face()
		_l4 = recipe_of(TygaZenPixelConfig.parse(_l7) if not _l7.is_empty()
			else TygaZenPixelConfig.make(TygaZenWizardController.new_seed()))
	var _l8: Control = Editor.new()
	_l8.name = "TygaZenAvatarEditor"
	_l8.open(_l4, body)
	_l8.saved.connect(func(r: Dictionary) -> void:
		var _l9 := _l5.duplicate(true)
		_l9[VOXEL] = (_l8.body_picks as Dictionary).duplicate()
		save_draft(r, _l9, _l6)
		var _l10 := config_of(r)
		TygaZenWizardScreen.save_my_face(_l10.full_json())
		if _l2.is_valid():
			_l2.call(_l10, _l9))
	_l8.cancelled.connect(func() -> void:
		if on_closed.is_valid():
			on_closed.call())
	_l0.add_child(_l8)
	return _l8

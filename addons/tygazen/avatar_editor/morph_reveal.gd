extends Node3D
signal finished

const T_YOU := 0.8
const T_DEPTH_END := 3.0
const T_SWAP := 3.15
const T_WAVE := 3.2
const FLIGHT := 0.3
const POP_VOX := 2.5
const SWING_DEG := 35.0

var voxels: Array = []
var vm := 0.05
var front := -4
var z_top := 28
var z_bottom := 0
var t := -1.0
var reduced_motion := false
var face_quad: MeshInstance3D
var cubes: MultiMeshInstance3D
var on_swap: Callable
var on_wave: Callable
var on_turn: Callable

func setup(_l0: Dictionary, _l1: Image) -> void:
	voxels = _l0.voxels
	vm = float(_l0.voxel_m)
	var _l2: Array = voxels.map(func(v): return int(v[2]))
	z_top = _l2.max()
	z_bottom = _l2.min()
	if face_quad == null:
		face_quad = MeshInstance3D.new()
		add_child(face_quad)
		cubes = MultiMeshInstance3D.new()
		add_child(cubes)
	var _l3 := QuadMesh.new()
	_l3.size = Vector2(16 * vm, 16 * vm)
	var _l4 := StandardMaterial3D.new()
	_l4.albedo_texture = ImageTexture.create_from_image(_l1)
	_l4.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_l4.texture_repeat = false
	_l4.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_l4.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	_l3.material = _l4
	face_quad.mesh = _l3
	face_quad.position = _to_world(Vector3(0, front, 21)) + Vector3(0, 0, 0.001)
	var _l5 := MultiMesh.new()
	_l5.transform_format = MultiMesh.TRANSFORM_3D
	_l5.use_colors = true
	var _l6 := BoxMesh.new()
	_l6.size = Vector3(vm, vm, vm)
	var _l7 := StandardMaterial3D.new()
	_l7.vertex_color_use_as_albedo = true
	_l7.vertex_color_is_srgb = true
	_l6.material = _l7
	_l5.mesh = _l6
	_l5.instance_count = voxels.size()
	for _l8 in voxels.size():
		_l5.set_instance_color(_l8, Color(String(voxels[_l8][3])))
	cubes.multimesh = _l5
	_apply(0.0)

func _to_world(v: Vector3) -> Vector3:
	return Vector3(v.x * vm, v.z * vm, -v.y * vm)

func cube_at(_l0: int, _l1: float) -> Dictionary:
	var v: Array = voxels[_l0]
	var _l2 := Vector3(v[0] + 0.5, v[1] + 0.5, v[2] + 0.5)
	var _l3 := Vector3(_l2.x, front + 0.5, _l2.z)
	var _l4 := is_face_cell(v)
	if _l1 < T_YOU or _l1 >= T_SWAP:
		return {"show": false, "at": _l2}
	var _l5 := T_DEPTH_END - T_YOU
	var _l6 := _l5 * FLIGHT
	var _l7 := start_of(_l0)
	if _l1 <= _l7:
		return {"show": _l4, "at": _l3}
	var _l8 := clampf((_l1 - _l7) / _l6, 0.0, 1.0)
	var _l9 := _l8 * _l8 * (3.0 - 2.0 * _l8)
	var _l10 := _l3.lerp(_l2, _l9)
	_l10.y -= sin(PI * _l8) * POP_VOX * (0.0 if _l4 else 1.0)
	if not _l4 and in_face_window(v) and int(v[1]) > front:
		_l10.y = maxf(_l10.y, front + 1.5)
	return {"show": true, "at": _l10}

func is_face_cell(v: Array) -> bool:
	return int(v[1]) == front and in_face_window(v)

static func in_face_window(v: Array) -> bool:
	return int(v[0]) >= -8 and int(v[0]) <= 7 and int(v[2]) >= 13 and int(v[2]) <= 28

const BIRTH_GAP := 0.02
func start_of(_l0: int) -> float:
	var _l1 := T_DEPTH_END - T_YOU
	var _l2 := 0.0 if z_top == z_bottom else float(z_top - int(voxels[_l0][2])) / float(z_top - z_bottom)
	return T_YOU + BIRTH_GAP + _l2 * (_l1 - _l1 * FLIGHT - BIRTH_GAP)

static func phase(_l0: float) -> String:
	return "you" if _l0 < T_YOU else ("cubes" if _l0 < T_SWAP else "body")

static func yaw_at(_l0: float) -> float:
	if _l0 < T_YOU or _l0 >= T_WAVE:
		return 0.0
	if _l0 <= T_DEPTH_END:
		var _l1 := (_l0 - T_YOU) / (T_DEPTH_END - T_YOU)
		return SWING_DEG * (_l1 * _l1 * (3.0 - 2.0 * _l1))
	return SWING_DEG * (1.0 - (_l0 - T_DEPTH_END) / (T_WAVE - T_DEPTH_END))

func play() -> void:
	if reduced_motion:
		_apply(T_WAVE)
		if on_wave.is_valid():
			on_wave.call()
		finished.emit()
		return
	t = 0.0
	_apply(t)
	set_process(true)

static func front_face(_l0: Dictionary, _l1: Image, _l2: int = -4) -> Image:
	var _l3 := _l1.duplicate()
	for v in _l0.voxels:
		if int(v[1]) == _l2:
			var _l4 := int(v[0]) + 8
			var _l5 := 28 - int(v[2])
			if _l4 >= 0 and _l4 < 16 and _l5 >= 0 and _l5 < 16:
				_l3.set_pixel(_l4, _l5, Color(String(v[3])))
	return _l3

func _process(_l0: float) -> void:
	if t < 0.0:
		return
	var _l1 := t
	t += _l0
	_apply(t)
	if _l1 < T_WAVE and t >= T_WAVE:
		if on_wave.is_valid():
			on_wave.call()
		t = -1.0
		set_process(false)
		finished.emit()

func _apply(_l0: float) -> void:
	var _l1 := phase(_l0)
	face_quad.visible = _l1 == "you"
	cubes.visible = _l1 == "cubes"
	if _l1 == "cubes":
		var _l2 := cubes.multimesh
		for _l3 in voxels.size():
			var _l4 := cube_at(_l3, _l0)
			var _l5 := Transform3D(Basis.IDENTITY if _l4.show else Basis.from_scale(Vector3.ZERO), _to_world(_l4.at))
			_l2.set_instance_transform(_l3, _l5)
	if on_swap.is_valid():
		on_swap.call(_l1 == "body")
	if on_turn.is_valid():
		on_turn.call(yaw_at(_l0))

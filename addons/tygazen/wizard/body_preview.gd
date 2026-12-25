class_name TygaZenBodyPreview
extends SubViewportContainer

const _BR := preload("res://addons/tygazen/avatar_editor/body_rig.gd")
const _MR := preload("res://addons/tygazen/avatar_editor/morph_reveal.gd")

const EYE := Vector3(0, 0.95, 4.2)
const AT := Vector3(0, 0.8, 0)
const FOV := 30.0
const FILL := 0.91
const CUBE_FILL := 0.94
const LIFT := 0.04
const WAVE_CLIP := "Wave"
const IDLE_CLIP := "Idle"
const POSE_SAMPLES := 8
const MORPH_SAMPLES := 24
const SPEED := 18.0
const DRAG_DEG_PER_PT := 0.6
const REST_AFTER_DRAG_S := 2.0
const ANGLES := [0.0, 45.0, 90.0, 135.0]

signal reveal_finished

var vp: SubViewport
var turntable: Node3D
var cam: Camera3D
var rig: Dictionary = {}
var morph: _MR
var auto_turn := true
var hold := false
var fit_eye := EYE
var fit_at := AT
var last_fit := Vector2.ZERO
var _fit_for := ""
var _fit_pts: PackedVector3Array = PackedVector3Array()
var _fit_seen := false
var _reveal_body := PackedVector3Array()
var _reveal_cubes := PackedVector3Array()
var _reveal_fit := false
var _fit_aspect := 0.0
var _rest := 0.0
var fit_pending := false

func _init() -> void:
	name = "BodyPreview"
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_PASS
	vp = SubViewport.new()
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_4X
	add_child(vp)
	turntable = Node3D.new()
	turntable.name = "Turntable"
	vp.add_child(turntable)
	rig = _BR.load_rig()
	if not rig.is_empty():
		turntable.add_child(rig.root)
	cam = Camera3D.new()
	cam.fov = FOV
	vp.add_child(cam)
	_aim(EYE, AT)
	var _l0 := DirectionalLight3D.new()
	_l0.rotation_degrees = Vector3(-40, 30, 0)
	vp.add_child(_l0)
	var _l1 := WorldEnvironment.new()
	_l1.environment = Environment.new()
	_l1.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_l1.environment.ambient_light_color = Color(0.75, 0.75, 0.8)
	_l1.environment.ambient_light_energy = 0.9
	vp.add_child(_l1)

func dress(_l0: Dictionary, _l1: String) -> void:
	if rig.is_empty():
		return
	_BR.dress(rig, _l0)
	var _l2: AnimationPlayer = rig.player
	if _l2 != null and not _l2.is_playing():
		_BR.play(rig, "Idle")
	if _l1 != _fit_for:
		_fit_for = _l1
		_reveal_fit = false
		_reveal_body = PackedVector3Array()
		_reveal_cubes = PackedVector3Array()
		fit_pending = true

func aspect() -> float:
	return size.x / size.y if size.x > 1.0 and size.y > 1.0 else 1.0

func posed_points() -> PackedVector3Array:
	var _l0 := PackedVector3Array()
	var _l1: MeshInstance3D = rig.get("mesh_instance")
	var _l2: Skeleton3D = rig.get("skeleton")
	if _l1 == null or _l2 == null or _l1.mesh == null or _l1.skin == null:
		return _l0
	var _l3 := _l1.skin
	var _l4: Array[Transform3D] = []
	for _l5 in _l3.get_bind_count():
		var _l6 := _l3.get_bind_bone(_l5)
		if _l6 < 0:
			_l6 = _l2.find_bone(_l3.get_bind_name(_l5))
		_l4.append(_l2.get_bone_global_pose(_l6) * _l3.get_bind_pose(_l5) if _l6 >= 0 else Transform3D.IDENTITY)
	var _l7 := _relative(turntable, _l2)
	for _l8 in _l1.mesh.get_surface_count():
		var _l9: Array = _l1.mesh.surface_get_arrays(_l8)
		var _l10: PackedVector3Array = _l9[Mesh.ARRAY_VERTEX]
		var _l11 = _l9[Mesh.ARRAY_BONES]
		var _l12 = _l9[Mesh.ARRAY_WEIGHTS]
		if _l11 == null or _l12 == null or _l11.size() < _l10.size() * 4:
			for _l13 in _l10:
				_l0.append(_l7 * (_relative(_l2, _l1) * _l13))
			continue
		var _l14: int = _l11.size() / _l10.size()
		for _l15 in _l10.size():
			var _l16 := Vector3.ZERO
			var _l17 := 0.0
			for _l18 in _l14:
				var _l19: float = _l12[_l15 * _l14 + _l18]
				if _l19 <= 0.0:
					continue
				var _l20: int = _l11[_l15 * _l14 + _l18]
				if _l20 < _l4.size():
					_l16 += (_l4[_l20] * _l10[_l15]) * _l19
					_l17 += _l19
			_l0.append(_l7 * (_l16 / _l17 if _l17 > 0.0 else _l10[_l15]))
	return _l0

static func _relative(_l0: Node3D, _l1: Node3D) -> Transform3D:
	var _l2 := Transform3D.IDENTITY
	var _l3: Node = _l1
	while _l3 != null and _l3 != _l0:
		if _l3 is Node3D:
			_l2 = (_l3 as Node3D).transform * _l2
		_l3 = _l3.get_parent()
	return _l2

func fit(_l0 := PackedVector3Array(), _l1 := false) -> void:
	if _l0.is_empty():
		_l0 = posed_points()
	if _l0.is_empty():
		return
	_fit_pts = _l0
	_fit_seen = _l1
	_fit_aspect = aspect()
	var _l2 := AABB(_l0[0], Vector3.ZERO)
	for _l3 in _l0:
		_l2 = _l2.expand(_l3)
	var _l4 := _l2.get_center()
	var _l5 := _l2.size
	var _l6 := deg_to_rad(FOV)
	var _l7 := 2.0 * atan(tan(_l6 * 0.5) * _fit_aspect)
	var _l8 := (_l5.y / FILL) * 0.5 / tan(_l6 * 0.5)
	var _l9 := (maxf(_l5.x, _l5.z) / FILL) * 0.5 / tan(_l7 * 0.5)
	var _l10 := maxf(_l8, _l9) + _l5.z * 0.5
	fit_at = _l4
	fit_eye = _l4 + Vector3(0, _l5.y * LIFT, _l10)
	var _l11 := _l1 and not _reveal_cubes.is_empty() and not _reveal_body.is_empty()
	for _l12 in 4:
		var _l13 := 0.0
		if _l11:
			var _l14 := projected_box(_reveal_body, fit_eye, fit_at).size
			var _l15 := projected_box(_reveal_cubes, fit_eye, fit_at).size
			_l13 = maxf(maxf(_l14.x, _l14.y), maxf(_l15.y, _l15.x * FILL / CUBE_FILL))
		else:
			var _l16 := measure(_l0, fit_eye, fit_at, _l1)
			_l13 = maxf(_l16.x, _l16.y)
		if _l13 <= 0.0 or absf(_l13 - FILL) < 0.002:
			break
		fit_eye = fit_at + (fit_eye - fit_at) * (_l13 / FILL)
	if _l1:
		for _l12 in 3:
			var _l17 := projected_box(_l0, fit_eye, fit_at)
			var _l18 := Transform3D.IDENTITY.looking_at(fit_at - fit_eye, Vector3.UP)
			var _l19 := (fit_at - fit_eye).length()
			var _l20 := tan(deg_to_rad(FOV) * 0.5) * _l19
			var _l21 := _l17.get_center()
			var _l22 := _l18.basis.y * (_l21.y * 2.0 * _l20) + _l18.basis.x * (_l21.x * 2.0 * _l20 * aspect())
			fit_eye += _l22
			fit_at += _l22
	last_fit = measure(_l0, fit_eye, fit_at, _l1)
	if morph == null or morph.t < 0.0:
		_aim(fit_eye, fit_at)

func measure(_l0: PackedVector3Array, _l1: Vector3, _l2: Vector3, _l3 := false) -> Vector2:
	if _l3:
		return projected_box(_l0, _l1, _l2).size
	var _l4 := Transform3D.IDENTITY.looking_at(_l2 - _l1, Vector3.UP).translated(_l1).affine_inverse()
	var _l5 := tan(deg_to_rad(FOV) * 0.5)
	var _l6 := _l5 * aspect()
	var _l7 := 0.0
	var _l8 := 0.0
	for _l9 in ANGLES:
		var _l10 := Basis(Vector3.UP, deg_to_rad(_l9))
		var _l11 := INF
		var _l12 := -INF
		var _l13 := INF
		var _l14 := -INF
		for _l15 in _l0:
			var _l16 := _l4 * (_l10 * _l15)
			var _l17 := maxf(-_l16.z, 1e-4)
			var _l18 := _l16.x / (_l17 * _l6) * 0.5
			var _l19 := _l16.y / (_l17 * _l5) * 0.5
			_l11 = minf(_l11, _l18)
			_l12 = maxf(_l12, _l18)
			_l13 = minf(_l13, _l19)
			_l14 = maxf(_l14, _l19)
		_l7 = maxf(_l7, _l12 - _l11)
		if _l9 == 0.0:
			_l8 = _l14 - _l13
	return Vector2(_l7, _l8)

func projected_box(_l0: PackedVector3Array, _l1: Vector3, _l2: Vector3) -> Rect2:
	var _l3 := Transform3D.IDENTITY.looking_at(_l2 - _l1, Vector3.UP).translated(_l1).affine_inverse()
	var _l4 := tan(deg_to_rad(FOV) * 0.5)
	var _l5 := _l4 * aspect()
	var _l6 := Vector2(INF, INF)
	var _l7 := Vector2(-INF, -INF)
	for _l8 in _l0:
		var _l9 := _l3 * _l8
		var _l10 := maxf(-_l9.z, 1e-4)
		var _l11 := Vector2(_l9.x / (_l10 * _l5), _l9.y / (_l10 * _l4)) * 0.5
		_l6 = _l6.min(_l11)
		_l7 = _l7.max(_l11)
	return Rect2(_l6, _l7 - _l6)

func clip_points(_l0: String) -> PackedVector3Array:
	var _l1: AnimationPlayer = rig.get("player")
	if _l1 == null or not _l1.has_animation(_l0):
		return posed_points()
	var _l2 := _l1.current_animation
	var _l3 := _l1.current_animation_position if not _l2.is_empty() else 0.0
	var _l4 := _l1.get_queue()
	var _l5 := _l1.get_animation(_l0).length
	var _l6 := PackedVector3Array()
	for _l7 in POSE_SAMPLES + 1:
		_l1.play(_l0, 0.0)
		_l1.seek(_l5 * _l7 / POSE_SAMPLES, true)
		_l6.append_array(posed_points())
	if _l2.is_empty():
		_l1.stop()
	else:
		_l1.play(_l2, 0.0)
		_l1.seek(_l3, true)
		_l1.clear_queue()
		for _l8 in _l4:
			_l1.queue(_l8)
	return _l6

func wave_length() -> float:
	var _l0: AnimationPlayer = rig.get("player")
	return _l0.get_animation(WAVE_CLIP).length if _l0 != null and _l0.has_animation(WAVE_CLIP) else 0.0

func reveal_points() -> PackedVector3Array:
	var _l0 := PackedVector3Array()
	var _l1 := clip_points(IDLE_CLIP)
	if _l1.is_empty():
		return _l0
	for _l2 in 8:
		var _l3 := Basis(Vector3.UP, deg_to_rad(_l2 * 45.0))
		for _l4 in _l1:
			_l0.append(_l3 * _l4)
	var _l5 := clip_points(WAVE_CLIP)
	var _l6 := SPEED * wave_length()
	for _l2 in 5:
		var _l3 := Basis(Vector3.UP, deg_to_rad(_l6 * _l2 / 4.0))
		for _l4 in _l5:
			_l0.append(_l3 * _l4)
	_reveal_body = _thin(_l0)
	var _l7 := PackedVector3Array()
	if morph != null and not morph.voxels.is_empty():
		var _l8 := _relative(turntable, morph)
		var _l9 := morph.vm * 0.5
		var _l10: Array[Vector3] = []
		for _l11 in 8:
			_l10.append(Vector3(-_l9 if (_l11 & 1) == 0 else _l9, -_l9 if (_l11 & 2) == 0 else _l9, -_l9 if (_l11 & 4) == 0 else _l9))
		for _l12 in MORPH_SAMPLES:
			var _l13 := _MR.T_YOU + (_MR.T_SWAP - _MR.T_YOU) * _l12 / (MORPH_SAMPLES - 1.0)
			var _l3 := Basis(Vector3.UP, deg_to_rad(_MR.yaw_at(_l13)))
			for _l14 in morph.voxels.size():
				var _l15: Dictionary = morph.cube_at(_l14, _l13)
				if not _l15.show:
					continue
				var _l16: Vector3 = _l8 * morph._to_world(_l15.at)
				for _l2 in _l10:
					_l7.append(_l3 * (_l16 + _l2))
		if morph.face_quad != null and morph.face_quad.mesh is QuadMesh:
			var _l17 := (morph.face_quad.mesh as QuadMesh).size * 0.5
			var _l18 := _l8 * morph.face_quad.transform
			for _l11 in 4:
				_l7.append(_l18 * Vector3(-_l17.x if (_l11 & 1) == 0 else _l17.x, -_l17.y if (_l11 & 2) == 0 else _l17.y, 0.0))
	_reveal_cubes = _thin(_l7)
	_l0.append_array(_l7)
	return _thin(_l0)

func _thin(_l0: PackedVector3Array) -> PackedVector3Array:
	var _l1 := morph.vm * 0.5 if morph != null else 0.025
	var _l2 := {}
	var _l3 := PackedVector3Array()
	for _l4 in _l0:
		var _l5 := Vector3i((_l4 / _l1).round())
		if not _l2.has(_l5):
			_l2[_l5] = true
			_l3.append(_l4)
	return _l3

func projected_fill() -> Vector2:
	var _l0 := posed_points()
	if _l0.is_empty():
		return Vector2.ZERO
	var _l1 := PackedVector3Array()
	for _l2 in _l0:
		_l1.append(turntable.transform * _l2)
	var _l3 := cam.transform.affine_inverse()
	var _l4 := tan(deg_to_rad(FOV) * 0.5)
	var _l5 := _l4 * aspect()
	var _l6 := Vector2(INF, INF)
	var _l7 := Vector2(-INF, -INF)
	for _l2 in _l1:
		var _l8 := _l3 * _l2
		var _l9 := maxf(-_l8.z, 1e-4)
		var _l10 := Vector2(_l8.x / (_l9 * _l5), _l8.y / (_l9 * _l4)) * 0.5
		_l6 = _l6.min(_l10)
		_l7 = _l7.max(_l10)
	return _l7 - _l6

func _aim(_l0: Vector3, _l1: Vector3) -> void:
	cam.transform = Transform3D.IDENTITY.looking_at(_l1 - _l0, Vector3.UP).translated(_l0)

func reveal(_l0: Dictionary, _l1: Image, _l2: String, _l3 := false) -> bool:
	if rig.is_empty():
		return false
	dress(_l0, _l2)
	var _l4: MeshInstance3D = rig.mesh_instance
	if morph == null:
		morph = _MR.new()
		morph.name = "TygazenMorph"
		_l4.get_parent().add_child(morph)
		morph.on_swap = func(show_body: bool): _l4.visible = show_body
		morph.on_turn = func(yaw: float): turntable.rotation_degrees.y = yaw
		morph.on_wave = _wave
		morph.finished.connect(_on_morph_finished)
	morph.reduced_motion = _l3
	morph.setup(_l0, _MR.front_face(_l0, _l1, morph.front))
	turntable.rotation_degrees.y = 0.0
	fit_reveal()
	hold = true
	morph.play()
	if morph.t >= 0.0:
		frame_camera(0.0)
	return true

func fit_reveal() -> void:
	_reveal_fit = true
	var _l0 := reveal_points()
	if _l0.is_empty():
		fit_pending = true
		return
	fit_pending = false
	fit(_l0, true)

func skip_reveal() -> void:
	if morph == null or morph.t < 0.0:
		return
	morph.t = -1.0
	morph.set_process(false)
	morph._apply(_MR.T_WAVE)
	_wave()
	morph.finished.emit()

func _on_morph_finished() -> void:
	hold = false
	turntable.rotation_degrees.y = 0.0
	frame_camera(_MR.T_WAVE)
	reveal_finished.emit()

func _wave() -> void:
	var _l0: AnimationPlayer = rig.get("player")
	if _l0 == null:
		return
	if _l0.has_animation("Wave"):
		_l0.play("Wave")
		_l0.queue("Idle")
	else:
		_BR.play(rig, "Idle")

func frame_camera(_l0: float) -> void:
	_aim(fit_eye, fit_at)

func _process(_l0: float) -> void:
	if fit_pending and is_inside_tree():
		if _reveal_fit:
			fit_reveal()
		else:
			var _l1 := posed_points()
			if not _l1.is_empty():
				fit_pending = false
				fit(_l1)
	elif not _fit_pts.is_empty() and absf(aspect() - _fit_aspect) > 0.002:
		fit(_fit_pts, _fit_seen)
	if morph != null and morph.t >= 0.0:
		frame_camera(morph.t)
	if hold:
		return
	if _rest > 0.0:
		_rest -= _l0
		return
	if auto_turn:
		turntable.rotation_degrees.y = fposmod(turntable.rotation_degrees.y + SPEED * _l0, 360.0)

func drag(_l0: float) -> void:
	if hold or _l0 == 0.0:
		return
	turntable.rotation_degrees.y -= _l0 * DRAG_DEG_PER_PT
	_rest = REST_AFTER_DRAG_S

func _gui_input(_l0: InputEvent) -> void:
	if _l0 is InputEventScreenDrag:
		drag(_l0.relative.x)
	elif _l0 is InputEventMouseMotion and (_l0.button_mask & MOUSE_BUTTON_MASK_LEFT):
		drag(_l0.relative.x)

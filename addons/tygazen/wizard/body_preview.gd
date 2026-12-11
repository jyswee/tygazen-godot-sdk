class_name TygaZenBodyPreview
extends SubViewportContainer

const _BR := preload("res://addons/tygazen/avatar_editor/body_rig.gd")
const _MR := preload("res://addons/tygazen/avatar_editor/morph_reveal.gd")

const EYE := Vector3(0, 0.95, 4.2)
const AT := Vector3(0, 0.8, 0)
const FOV := 30.0
const FILL := 0.91
const LIFT := 0.04
const FACE_FILL := 0.8
const CAM_PULL_S := 1.2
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

func fit(_l0 := PackedVector3Array()) -> void:
	if _l0.is_empty():
		_l0 = posed_points()
	if _l0.is_empty():
		return
	_fit_pts = _l0
	_fit_aspect = aspect()
	var _l1 := AABB(_l0[0], Vector3.ZERO)
	for _l2 in _l0:
		_l1 = _l1.expand(_l2)
	var _l3 := _l1.get_center()
	var _l4 := _l1.size
	var _l5 := deg_to_rad(FOV)
	var _l6 := 2.0 * atan(tan(_l5 * 0.5) * _fit_aspect)
	var _l7 := (_l4.y / FILL) * 0.5 / tan(_l5 * 0.5)
	var _l8 := (maxf(_l4.x, _l4.z) / FILL) * 0.5 / tan(_l6 * 0.5)
	var _l9 := maxf(_l7, _l8) + _l4.z * 0.5
	fit_at = _l3
	fit_eye = _l3 + Vector3(0, _l4.y * LIFT, _l9)
	for _l10 in 4:
		var _l11 := measure(_l0, fit_eye, fit_at)
		var _l12 := maxf(_l11.x, _l11.y)
		if _l12 <= 0.0 or absf(_l12 - FILL) < 0.002:
			break
		fit_eye = fit_at + (fit_eye - fit_at) * (_l12 / FILL)
	last_fit = measure(_l0, fit_eye, fit_at)
	if morph == null or morph.t < 0.0:
		_aim(fit_eye, fit_at)

func measure(_l0: PackedVector3Array, _l1: Vector3, _l2: Vector3) -> Vector2:
	var _l3 := Transform3D.IDENTITY.looking_at(_l2 - _l1, Vector3.UP).translated(_l1).affine_inverse()
	var _l4 := tan(deg_to_rad(FOV) * 0.5)
	var _l5 := _l4 * aspect()
	var _l6 := 0.0
	var _l7 := 0.0
	for _l8 in ANGLES:
		var _l9 := Basis(Vector3.UP, deg_to_rad(_l8))
		var _l10 := INF
		var _l11 := -INF
		var _l12 := INF
		var _l13 := -INF
		for _l14 in _l0:
			var _l15 := _l3 * (_l9 * _l14)
			var _l16 := maxf(-_l15.z, 1e-4)
			var _l17 := _l15.x / (_l16 * _l5) * 0.5
			var _l18 := _l15.y / (_l16 * _l4) * 0.5
			_l10 = minf(_l10, _l17)
			_l11 = maxf(_l11, _l17)
			_l12 = minf(_l12, _l18)
			_l13 = maxf(_l13, _l18)
		_l6 = maxf(_l6, _l11 - _l10)
		if _l8 == 0.0:
			_l7 = _l13 - _l12
	return Vector2(_l6, _l7)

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
	hold = true
	turntable.rotation_degrees.y = 0.0
	morph.play()
	if morph.t >= 0.0:
		frame_camera(0.0)
	return true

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
	frame_camera(_MR.T_WAVE + CAM_PULL_S)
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
	if morph == null or morph.face_quad == null:
		return
	var _l1 := _in_world(morph.face_quad)
	var _l2 := minf(deg_to_rad(FOV) * 0.5, atan(tan(deg_to_rad(FOV) * 0.5) * aspect()))
	var _l3 := (16.0 * morph.vm) / (2.0 * FACE_FILL * tan(_l2))
	var _l4 := clampf((_l0 - _MR.T_YOU) / CAM_PULL_S, 0.0, 1.0)
	var _l5 := _l4 * _l4 * (3.0 - 2.0 * _l4)
	_aim((_l1 + Vector3(0, 0, _l3)).lerp(fit_eye, _l5), _l1.lerp(fit_at, _l5))

func _in_world(_l0: Node3D) -> Vector3:
	return _relative(turntable, _l0).origin

func _process(_l0: float) -> void:
	if fit_pending and is_inside_tree():
		var _l1 := posed_points()
		if not _l1.is_empty():
			fit_pending = false
			fit(_l1)
	elif not _fit_pts.is_empty() and absf(aspect() - _fit_aspect) > 0.002:
		fit(_fit_pts)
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

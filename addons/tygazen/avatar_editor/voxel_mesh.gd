extends RefCounted
const FACES := [
	[[1, 0, 0], [[1, 0, 0], [1, 1, 0], [1, 1, 1], [1, 0, 1]]], [[-1, 0, 0], [[0, 0, 0], [0, 0, 1], [0, 1, 1], [0, 1, 0]]],
	[[0, 1, 0], [[0, 1, 0], [0, 1, 1], [1, 1, 1], [1, 1, 0]]], [[0, -1, 0], [[0, 0, 0], [1, 0, 0], [1, 0, 1], [0, 0, 1]]],
	[[0, 0, 1], [[0, 0, 1], [1, 0, 1], [1, 1, 1], [0, 1, 1]]], [[0, 0, -1], [[0, 0, 0], [0, 1, 0], [1, 1, 0], [1, 0, 0]]],
]

static func build(_l0: Dictionary, _l1: Array = []) -> ArrayMesh:
	var _l2 := float(_l0.voxel_m)
	var _l3 := PackedVector3Array()
	var _l4 := PackedVector3Array()
	var _l5 := PackedColorArray()
	var _l6 := PackedInt32Array()
	var _l7 := PackedFloat32Array()
	var _l8 := PackedInt32Array()
	var _l9 := not _l1.is_empty()
	var _l10 := func(n: String) -> int: return maxi(0, _l1.find(n))
	var _l11 := func(x: float, _l12: float, _l13: float) -> Vector3: return Vector3(x * _l2, _l13 * _l2, -_l12 * _l2)
	var _l14 := func(cs: Array, _l15: String, _l16: int) -> void:
		var _l17 := _l3.size()
		var _l18 := Color(_l15)
		var n: Vector3 = ((cs[1] as Vector3) - (cs[0] as Vector3)).cross((cs[2] as Vector3) - (cs[0] as Vector3)).normalized()
		for _l19 in cs:
			_l3.append(_l19); _l4.append(n); _l5.append(_l18)
			if _l9:
				_l6.append_array([_l16, 0, 0, 0]); _l7.append_array([1.0, 0.0, 0.0, 0.0])
		_l8.append_array([_l17, _l17 + 2, _l17 + 1, _l17, _l17 + 3, _l17 + 2])
	var _l20 := {}
	for _l21 in _l0.voxels:
		_l20["%d,%d,%d" % [_l21[0], _l21[1], _l21[2]]] = _l21
	for _l21 in _l0.voxels:
		var _l16: int = _l10.call(String(_l21[4])) if _l9 else 0
		for _l22 in FACES:
			var _l23: Array = _l22[0]
			var _l24 = _l20.get("%d,%d,%d" % [_l21[0] + _l23[0], _l21[1] + _l23[1], _l21[2] + _l23[2]])
			if _l24 != null and _l24[4] == _l21[4]:
				continue
			var cs: Array = []
			for _l18 in _l22[1]:
				cs.append(_l11.call(_l21[0] + _l18[0], _l21[1] + _l18[1], _l21[2] + _l18[2]))
			_l14.call(cs, String(_l21[3]), _l16)
	for _l25 in _l0.get("caps", []):
		var _l26: Array = [_l25.size[0] / 2.0, _l25.size[1] / 2.0, _l25.size[2] / 2.0]
		var _l16: int = _l10.call(String(_l25.bone)) if _l9 else 0
		for _l22 in FACES:
			var cs: Array = []
			for _l18 in _l22[1]:
				cs.append(_l11.call(_l25.center[0] + (_l18[0] * 2 - 1) * _l26[0], _l25.center[1] + (_l18[1] * 2 - 1) * _l26[1], _l25.center[2] + (_l18[2] * 2 - 1) * _l26[2]))
			_l14.call(cs, String(_l25.colour), _l16)
	var _l27 := []
	_l27.resize(Mesh.ARRAY_MAX)
	_l27[Mesh.ARRAY_VERTEX] = _l3
	_l27[Mesh.ARRAY_NORMAL] = _l4
	_l27[Mesh.ARRAY_COLOR] = _l5
	_l27[Mesh.ARRAY_INDEX] = _l8
	if _l9:
		_l27[Mesh.ARRAY_BONES] = _l6
		_l27[Mesh.ARRAY_WEIGHTS] = _l7
	var _l28 := ArrayMesh.new()
	_l28.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _l27)
	var _l29 := StandardMaterial3D.new()
	_l29.vertex_color_use_as_albedo = true
	_l29.vertex_color_is_srgb = true
	_l28.surface_set_material(0, _l29)
	return _l28

static func triangles(_l0: ArrayMesh) -> int:
	return _l0.surface_get_array_index_len(0) / 3

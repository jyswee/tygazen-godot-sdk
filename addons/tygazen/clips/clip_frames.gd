class_name TygaZenClipFrames
extends RefCounted

static func size_for(_l0: Vector2i, _l1: int) -> Vector2i:
	var _l2 := minf(1.0, float(_l1) / maxf(1.0, mini(_l0.x, _l0.y)))
	return Vector2i(maxi(16, int(round(_l0.x * _l2)) & ~1), maxi(16, int(round(_l0.y * _l2)) & ~1))

static func rgba(_l0: Image, _l1: Rect2i, _l2: Rect2i, _l3: Vector2i) -> PackedByteArray:
	if _l0 == null or _l0.is_empty() or _l3.x <= 0 or _l3.y <= 0:
		return PackedByteArray()
	var _l4 := _l0
	if _l4.get_format() != Image.FORMAT_RGBA8:
		_l4 = _l4.duplicate()
		_l4.convert(Image.FORMAT_RGBA8)
	_l1 = _l1.intersection(Rect2i(Vector2i.ZERO, _l4.get_size()))
	if _l1.size.x <= 0 or _l1.size.y <= 0 or _l2.size.x <= 0 or _l2.size.y <= 0:
		return PackedByteArray()
	if _l1.position != Vector2i.ZERO or _l1.size != _l4.get_size():
		_l4 = _l4.get_region(_l1)
	if _l4.get_size() != _l2.size:
		if _l4 == _l0:
			_l4 = _l4.duplicate()
		_l4.resize(_l2.size.x, _l2.size.y, Image.INTERPOLATE_BILINEAR)
	if _l2 == Rect2i(Vector2i.ZERO, _l3):
		return _l4.get_data()
	var _l5 := Image.create_empty(_l3.x, _l3.y, false, Image.FORMAT_RGBA8)
	_l5.fill(Color.BLACK)
	_l5.blit_rect(_l4, Rect2i(Vector2i.ZERO, _l2.size), _l2.position)
	return _l5.get_data()

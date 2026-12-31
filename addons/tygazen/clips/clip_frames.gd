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

const NO_ASYNC := "this renderer has no asynchronous read-back (the Compatibility renderer): recording would stall " + \
	"the game, so nothing is recorded (use Forward+ or Mobile)"

static var async_override := -1

static func async_readback() -> bool:
	if async_override >= 0:
		return async_override == 1
	return RenderingServer.get_rendering_device() != null

static func read_async(_l0: Texture2D, _l1: Callable) -> bool:
	var _l2 := RenderingServer.get_rendering_device()
	if _l2 == null or _l0 == null:
		return false
	var _l3 := RenderingServer.texture_get_rd_texture(_l0.get_rid())
	if not _l3.is_valid():
		return false
	var _l4 := _l2.texture_get_format(_l3)
	if _l4 == null or not _l4.format in [RenderingDevice.DATA_FORMAT_R8G8B8A8_UNORM, RenderingDevice.DATA_FORMAT_R8G8B8A8_SRGB]:
		return false
	var _l5 := int(_l4.width)
	var _l6 := int(_l4.height)
	return _l2.texture_get_data_async(_l3, 0, func(data: PackedByteArray) -> void:
		_l1.call(Image.create_from_data(_l5, _l6, false, Image.FORMAT_RGBA8, data) if data.size() >= _l5 * _l6 * 4 else null)) == OK

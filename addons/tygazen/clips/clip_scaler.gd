class_name TygaZenClipScaler
extends RefCounted

var viewport: SubViewport
var _clip: Control
var _rect: TextureRect
var _src := Rect2i()
var _dst := Rect2i()
var _source_size := Vector2i.ZERO

static func needed(_l0: Vector2i, _l1: Rect2i, _l2: Rect2i, _l3: Vector2i) -> bool:
	return not (_l0 == _l3 and _l1 == Rect2i(Vector2i.ZERO, _l3) and _l2 == _l1)

static func can_draw() -> bool:
	return DisplayServer.get_name() != "headless"

func texture(_l0: Node, _l1: Texture2D, _l2: Rect2i, _l3: Rect2i, _l4: Vector2i) -> Texture2D:
	if _l1 == null or _l0 == null or not _l0.is_inside_tree() or not can_draw():
		return null
	if viewport == null:
		viewport = SubViewport.new()
		viewport.name = "TygaZenClipScaler"
		viewport.transparent_bg = false
		viewport.disable_3d = true
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		var _l5 := ColorRect.new()
		_l5.color = Color.BLACK
		_l5.set_anchors_preset(Control.PRESET_FULL_RECT)
		viewport.add_child(_l5)
		_clip = Control.new()
		_clip.clip_contents = true
		viewport.add_child(_clip)
		_rect = TextureRect.new()
		_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_rect.stretch_mode = TextureRect.STRETCH_SCALE
		_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_clip.add_child(_rect)
		_l0.add_child(viewport)
	var _l6 := Vector2i(_l1.get_size())
	if viewport.size != _l4:
		viewport.size = _l4
	if _rect.texture != _l1:
		_rect.texture = _l1
	if _l2 != _src or _l3 != _dst or _l6 != _source_size:
		_src = _l2
		_dst = _l3
		_source_size = _l6
		var _l7 := Vector2(_l3.size) / Vector2(maxi(1, _l2.size.x), maxi(1, _l2.size.y))
		_clip.position = Vector2(_l3.position)
		_clip.size = Vector2(_l3.size)
		_rect.position = -Vector2(_l2.position) * _l7
		_rect.size = Vector2(_l6) * _l7
	return viewport.get_texture()

func release() -> void:
	if viewport != null and is_instance_valid(viewport):
		viewport.queue_free()
	viewport = null
	_clip = null
	_rect = null
	_src = Rect2i()
	_dst = Rect2i()
	_source_size = Vector2i.ZERO

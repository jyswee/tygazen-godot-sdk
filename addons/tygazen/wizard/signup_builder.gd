class_name TygaZenSignupBuilder
extends RefCounted

var _z
var Pixel: TygaZenPixelConfig
var container: Control
var preview: TextureRect
signal changed(config: TygaZenPixelConfig)

func _init(_l0, _l1: Control) -> void:
	_z = _l0
	container = _l1
	Pixel = TygaZenPixelConfig.make(TygaZenWizardController.new_seed())
	preview = TextureRect.new()
	preview.name = "TygaZenFace"
	preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if container != null:
		container.add_child(preview)
	_refresh()

func _refresh() -> void:
	preview.texture = TygaZenPixelArtRenderer.texture(Pixel)
	changed.emit(Pixel)

func Reroll() -> TygaZenPixelConfig:
	Pixel = TygaZenPixelConfig.make(TygaZenWizardController.new_seed())
	_refresh()
	return Pixel

func Placeholder() -> TygaZenPixelConfig:
	Pixel = TygaZenPixelArtRenderer.placeholder_config()
	_refresh()
	return Pixel

func Set(_l0: String, _l1: String = "", _l2: String = "") -> void:
	if _l1.is_empty() and _l2.is_empty():
		Pixel.parts.erase(_l0)
		Pixel.probabilities.erase(_l0)
		Pixel.colors.erase(_l0)
	if not _l1.is_empty():
		Pixel.parts[_l0] = _l1
		if TygaZenPixelArtRenderer.optional(_l0):
			Pixel.probabilities[_l0] = 100
	if not _l2.is_empty():
		Pixel.colors[_l0] = _l2.trim_prefix("#")
	_refresh()

func Off(_l0: String) -> void:
	if not TygaZenPixelArtRenderer.nullable(_l0):
		Set(_l0)
		return
	Pixel.set_part_off(_l0)
	Pixel.probabilities.erase(_l0)
	_refresh()

func Claim(_l0: Dictionary) -> Dictionary:
	var _l1 := _l0.duplicate()
	_l1["pixel"] = Pixel
	var _l2: Dictionary = await _z.Signup.Claim(_l1)
	if _l2["ok"]:
		TygaZenWizardScreen.save_my_face(Pixel.full_json())
	return _l2

func Unmount() -> void:
	if preview != null and preview.get_parent() != null:
		preview.get_parent().remove_child(preview)
		preview.queue_free()

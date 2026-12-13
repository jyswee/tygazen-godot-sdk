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

func SaveFace(_l0: Dictionary = {}) -> TygaZenProfileResult:
	var _l1 := str(_l0.get("persona_key", "")) if _l0.get("persona_key") != null else ""
	if _l1.is_empty() and _z != null:
		var _l2 = _z._session.current()
		_l1 = "" if _l2 == null else str(_l2.persona_key)
	var _l3 := _status_line(_l0.get("save_status", true) != false)
	var _l4: TygaZenGameCenterConfig = _z.Config if _z != null else null
	var _l5: TygaZenProfileResult
	if _l1.is_empty() or _l4 == null or _l4.profile_proxy_url.strip_edges().is_empty():
		TygaZenWizardScreen.save_my_face(Pixel.full_json(), _l1)
		_l5 = TygaZenProfileResult.refused("profile-not-configured" if not _l1.is_empty() else "personaKey-required")
		_l5.device = true
	else:
		if _l3 != null:
			_l3.text = "Saving..."
			_l3.set_meta("state", "saving")
		var _l6 := Pixel.clone()
		_l5 = await TygaZenProfileClient.new(_z.Client).set_face(_l1, {"pixel": _l6})
		if _l5.ok:
			TygaZenWizardScreen.save_my_face(_l6.full_json(), _l1)
			_l5.where = "tygazen"
	if _l3 != null and is_instance_valid(_l3):
		_l3.text = TygaZenProfileClient.save_message(_l5)
		_l3.set_meta("state", TygaZenProfileClient.save_state(_l5))
	var _l7: Variant = _l0.get("on_save")
	if _l7 is Callable and _l7.is_valid():
		_l7.call(_l5)
	return _l5

func _status_line(_l0: bool) -> Label:
	if not _l0 or container == null or not is_instance_valid(container):
		return null
	var _l1 := container.get_node_or_null("TygaZenSave") as Label
	if _l1 == null:
		_l1 = Label.new()
		_l1.name = "TygaZenSave"
		_l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_l1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_l1.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		_l1.grow_vertical = Control.GROW_DIRECTION_BEGIN
		container.add_child(_l1)
	return _l1

func Unmount() -> void:
	if preview != null and preview.get_parent() != null:
		preview.get_parent().remove_child(preview)
		preview.queue_free()
	var _l0 := container.get_node_or_null("TygaZenSave") if container != null and is_instance_valid(container) else null
	if _l0 != null:
		container.remove_child(_l0)
		_l0.queue_free()

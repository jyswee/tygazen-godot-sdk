class_name TygaZenPixelArtRenderer

const GROUPS: Array[String] = ["accessories", "clothing", "eyes", "glasses", "beard", "mouth", "hair", "hat"]
const COLOR_GROUPS: Array[String] = ["accessories", "clothing", "eyes", "glasses", "hair", "hat", "mouth", "skin"]
const SIZE := TygaZenPixelArtSvg.SIZE

class Resolved:
	var accessories := ""
	var clothing := ""
	var eyes := ""
	var glasses := ""
	var beard := ""
	var mouth := ""
	var hair := ""
	var hat := ""
	var accessories_color := ""
	var clothing_color := ""
	var eyes_color := ""
	var glasses_color := ""
	var hair_color := ""
	var hat_color := ""
	var mouth_color := ""
	var skin_color := ""
	var patch: Array = []

	func part(_l0: String) -> String:
		match _l0:
			"accessories": return accessories
			"clothing": return clothing
			"eyes": return eyes
			"glasses": return glasses
			"beard": return beard
			"mouth": return mouth
			"hair": return hair
			"hat": return hat
		return ""

	func color(_l0: String) -> String:
		match _l0:
			"accessories": return accessories_color
			"clothing": return clothing_color
			"eyes": return eyes_color
			"glasses": return glasses_color
			"hair": return hair_color
			"hat": return hat_color
			"mouth": return mouth_color
			"skin": return skin_color
		return ""

	func fields() -> Array[String]:
		return [accessories, clothing, eyes, glasses, beard, mouth, hair, hat, accessories_color, clothing_color,
			eyes_color, glasses_color, hair_color, hat_color, mouth_color, skin_color]

static func resolve(_l0: TygaZenPixelConfig) -> Resolved:
	var _l1 := TygaZenDiceBearPrng.new(_l0.seed)
	var _l2: Dictionary = {}
	for _l3 in GROUPS:
		var _l4 := TygaZenPixelArtCatalog.names(_l3)
		var _l5: Array
		if _l0.parts.has(_l3) and _l0.parts[_l3] != null:
			_l5 = [_l0.parts[_l3]]
		elif _l0.parts.has(_l3) and nullable(_l3):
			_l5 = []
		else:
			_l5 = Array(_l4)
		var _l6: Variant = _l1.pick(_l5)
		_l2[_l3] = _l6 if _l6 != null and _l4.has(_l6) else ""
	var _l7 := Resolved.new()
	_l7.accessories = _l2["accessories"] if _l1.boolean(_prob(_l0, "accessories")) else ""
	_l7.clothing = _l2["clothing"]
	_l7.eyes = _l2["eyes"]
	_l7.glasses = _l2["glasses"] if _l1.boolean(_prob(_l0, "glasses")) else ""
	_l7.beard = _l2["beard"] if _l1.boolean(_prob(_l0, "beard")) else ""
	_l7.mouth = _l2["mouth"]
	_l7.hair = _l2["hair"]
	_l7.hat = _l2["hat"] if _l1.boolean(_prob(_l0, "hat")) else ""
	_l7.accessories_color = _pick_color(_l1, _l0, "accessories")
	_l7.clothing_color = _pick_color(_l1, _l0, "clothing")
	_l7.eyes_color = _pick_color(_l1, _l0, "eyes")
	_l7.glasses_color = _pick_color(_l1, _l0, "glasses")
	_l7.hair_color = _pick_color(_l1, _l0, "hair")
	_l7.hat_color = _pick_color(_l1, _l0, "hat")
	_l7.mouth_color = _pick_color(_l1, _l0, "mouth")
	_l7.skin_color = _pick_color(_l1, _l0, "skin")
	_l7.patch = _l0.patch
	return _l7

static func _prob(_l0: TygaZenPixelConfig, _l1: String) -> int:
	if _l0.parts.has(_l1) and _l0.parts[_l1] == null:
		return 0
	return int(_l0.probabilities[_l1]) if _l0.probabilities.has(_l1) else TygaZenPixelArtCatalog.probability(_l1)

static func _pick_color(_l0: TygaZenDiceBearPrng, _l1: TygaZenPixelConfig, _l2: String) -> String:
	var _l3 := TygaZenPixelArtCatalog.colors(_l2)
	var _l4: Array = [_l1.colors[_l2]] if _l1.colors.has(_l2) and _l1.colors[_l2] != null else Array(_l3)
	var _l5: String = _l0.pick(_l4, "transparent")
	return _l5 if _l5 == "transparent" else "#" + _l5

static func _fill(_l0: String, _l1: Resolved) -> String:
	return _l0.replace("{skin}", _l1.skin_color).replace("{hair}", _l1.hair_color).replace("{eyes}", _l1.eyes_color) \
		.replace("{mouth}", _l1.mouth_color).replace("{clothing}", _l1.clothing_color).replace("{glasses}", _l1.glasses_color) \
		.replace("{hat}", _l1.hat_color).replace("{accessories}", _l1.accessories_color)

static func layers(_l0: Resolved) -> Array[String]:
	var _l1: Array[String] = [_fill(TygaZenPixelArtCatalog.SKIN, _l0)]
	for _l2 in GROUPS:
		var _l3 := _l0.part(_l2)
		if _l3.is_empty():
			continue
		var _l4 := TygaZenPixelArtCatalog.names(_l2).find(_l3)
		if _l4 < 0:
			continue
		_l1.append(_fill(TygaZenPixelArtCatalog.svgs(_l2)[_l4], _l0))
	return _l1

static func render_rgba(_l0: Resolved) -> PackedByteArray:
	var _l1 := TygaZenPixelArtSvg.Canvas.new()
	for _l2 in layers(_l0):
		TygaZenPixelArtSvg.draw(_l1, _l2)
	apply_patch(_l1, _l0)
	return _l1.to_bytes()

static func apply_patch(_l0: TygaZenPixelArtSvg.Canvas, _l1: Resolved) -> void:
	for _l2 in _l1.patch:
		if _l2[2] == "clear":
			_set_px(_l0, _l2[0], _l2[1], 0.0, 0.0, 0.0, 0.0)
	for _l2 in _l1.patch:
		var _l3: String = _l2[2]
		if _l3 == "clear":
			continue
		var _l4: Color
		if _l3 == "skin":
			if not _l1.skin_color.begins_with("#"):
				continue
			var _l5 := Color.html(_l1.skin_color)
			var _l6 := TygaZenPixelArtSvg.Canvas.new()
			_l6.blend(0, 0, _l5.r, _l5.g, _l5.b, 1.0)
			_l6.blend(0, 0, 1.0, 1.0, 1.0, 0.1)
			_l4 = Color(_l6.px[0], _l6.px[1], _l6.px[2], 1.0)
		else:
			_l4 = Color.html(_l3)
		_set_px(_l0, _l2[0], _l2[1], _l4.r, _l4.g, _l4.b, 1.0)

static func _set_px(_l0: TygaZenPixelArtSvg.Canvas, _l1: int, _l2: int, _l3: float, _l4: float, _l5: float, _l6: float) -> void:
	var _l7 := (_l2 * SIZE + _l1) * 4
	_l0.px[_l7] = _l3
	_l0.px[_l7 + 1] = _l4
	_l0.px[_l7 + 2] = _l5
	_l0.px[_l7 + 3] = _l6

static func render_rgba_config(_l0: TygaZenPixelConfig) -> PackedByteArray:
	return render_rgba(resolve(_l0))

static func render_svg(_l0: Resolved) -> String:
	var _l1 := "".join(layers(_l0))
	_l1 += _patch_svg(_l0)
	return "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 16 16\" shape-rendering=\"crispEdges\">" \
		+ _l1 + "</svg>"

static func _patch_svg(_l0: Resolved) -> String:
	var _l1 := ""
	for _l2 in _l0.patch:
		var _l3: String = _l2[2]
		if _l3 == "clear":
			continue
		var _l4 := _l3
		if _l3 == "skin":
			if not _l0.skin_color.begins_with("#"):
				continue
			_l1 += "<rect x=\"%d\" y=\"%d\" width=\"1\" height=\"1\" fill=\"%s\"/>" % [_l2[0], _l2[1], _l0.skin_color]
			_l4 = "#fff\" fill-opacity=\".1"
		_l1 += "<rect x=\"%d\" y=\"%d\" width=\"1\" height=\"1\" fill=\"%s\"/>" % [_l2[0], _l2[1], _l4]
	return _l1

static func render_svg_config(_l0: TygaZenPixelConfig) -> String:
	return render_svg(resolve(_l0))

static func svg_data_uri(_l0: TygaZenPixelConfig) -> String:
	return "data:image/svg+xml;base64," + Marshalls.utf8_to_base64(render_svg_config(_l0))

static func texture(_l0: TygaZenPixelConfig) -> ImageTexture:
	var _l1 := Image.create_from_data(SIZE, SIZE, false, Image.FORMAT_RGBA8, render_rgba_config(_l0))
	return ImageTexture.create_from_image(_l1)

static func placeholder_config() -> TygaZenPixelConfig:
	var _l0 := TygaZenPixelConfig.make("tygazen-nobody")
	_l0.parts["eyes"] = "variant04"
	_l0.parts["mouth"] = "sad05"
	_l0.probabilities["hat"] = 0
	_l0.probabilities["glasses"] = 0
	_l0.probabilities["beard"] = 0
	_l0.probabilities["accessories"] = 0
	_l0.colors["skin"] = "9b9b9b"
	_l0.colors["hair"] = "6d6d6d"
	_l0.colors["clothing"] = "585858"
	_l0.colors["eyes"] = "454545"
	_l0.colors["mouth"] = "454545"
	return _l0

static func thumb_config(_l0: TygaZenPixelConfig, _l1: String, _l2: String) -> TygaZenPixelConfig:
	var _l3 := _l0.clone()
	_l3.parts[_l1] = _l2
	if optional(_l1):
		_l3.probabilities[_l1] = 100
	return _l3

static func optional(_l0: String) -> bool:
	return _l0 == "hat" or _l0 == "glasses" or _l0 == "beard" or _l0 == "accessories"

static func nullable(_l0: String) -> bool:
	return optional(_l0) or _l0 == "hair"

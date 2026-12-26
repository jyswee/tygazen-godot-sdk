class_name TygaZenImageBytes
extends RefCounted

const PNG := "png"
const JPEG := "jpeg"
const WEBP := "webp"
const SVG := "svg"

static func kind(_l0: PackedByteArray) -> String:
	var _l1 := _l0.size()
	if _l1 >= 8 and _l0[0] == 0x89 and _l0[1] == 0x50 and _l0[2] == 0x4E and _l0[3] == 0x47:
		return PNG
	if _l1 >= 3 and _l0[0] == 0xFF and _l0[1] == 0xD8 and _l0[2] == 0xFF:
		return JPEG
	if _l1 >= 12 and _l0.slice(0, 4).get_string_from_ascii() == "RIFF" and _l0.slice(8, 12).get_string_from_ascii() == "WEBP":
		return WEBP
	var _l2 := _l0.slice(0, mini(_l1, 512)).get_string_from_utf8().strip_edges(true, false)
	if _l2.begins_with("<svg") or (_l2.begins_with("<?xml") and _l2.contains("<svg")):
		return SVG
	return ""

static func decode(_l0: PackedByteArray, _l1: float = 4.0) -> Image:
	var _l2 := Image.new()
	var _l3 := ERR_FILE_UNRECOGNIZED
	match kind(_l0):
		PNG:
			_l3 = _l2.load_png_from_buffer(_l0)
		JPEG:
			_l3 = _l2.load_jpg_from_buffer(_l0)
		WEBP:
			_l3 = _l2.load_webp_from_buffer(_l0)
		SVG:
			_l3 = _l2.load_svg_from_buffer(_l0, _l1)
	return _l2 if _l3 == OK and not _l2.is_empty() else null

static func texture(_l0: PackedByteArray, _l1: float = 4.0) -> ImageTexture:
	var _l2 := decode(_l0, _l1)
	return ImageTexture.create_from_image(_l2) if _l2 != null else null

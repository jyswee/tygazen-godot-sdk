class_name TygaZenTheme
extends Resource

@export_group("Backdrop")
@export var dim_over_game := false
@export_range(0.0, 1.0) var dim_alpha := 0.55
@export var background := Color(DEFAULT_BACKGROUND)
@export var glass_grab := true

@export_group("Page")
@export var page := Color(0, 0, 0, 0)
@export var page_image: Texture2D
@export var page_scrim := Color(0, 0, 0, 0)

@export_group("Card")
@export var panel := Color.WHITE
@export var panel_stroke := Color("121212")
@export var panel_stroke_width := 2.0
@export var panel_radius := 0.0
@export var panel_shadow := Color("121212")
@export var shadow_offset := 4.0

@export_group("Text")
@export var ink := Color("121212")
@export var heading := Color("d10d2b")
@export var muted := Color("666666")
@export var upper_headings := false
@export var text_shadow := false
@export var text_shadow_color := Color(0, 0, 0, 0)
@export var text_shadow_offset := Vector2(0, 1)
@export var display: Font
@export var body: Font
@export var heading_font: Font
@export var button_font: Font

@export_group("Bold")
@export var bold_title := true
@export var bold_heading := true
@export var bold_body := false
@export var bold_caption := false
@export var bold_button := true

@export_group("Text floor")
@export var min_text_phone := 14.0
@export var min_text_tablet := 18.0
@export var min_text_desktop := 20.0

@export_group("Buttons")
@export var accent := Color("e30f2e")
@export var accent_ink := Color.WHITE
@export var secondary := Color.WHITE
@export var secondary_ink := Color("121212")
@export_range(0, 4) var cover_columns := 0
@export var cover_button_height := 0.0
@export var disabled_ink := Color(0, 0, 0, 0)
@export var secondary_style: PillStyle = PillStyle.FILLED
@export var button_ink := Color(0, 0, 0, 0)
@export var button_radius := -1.0
@export var button_height := 40.0
@export var gloss := true
@export var focus_ring := Color(0, 0, 0, 0)

@export_group("Fields and cells")
@export var field := Color("f2f2f2")
@export var field_ink := Color("121212")
@export var field_stroke := Color("121212")
@export var cell_bg := Color.WHITE
@export var cell_stroke := Color("8a8a8a")

@export_group("Art slots")
@export var avatar_frame: TygaZenThemeSlot
@export var profile_card: TygaZenThemeSlot
@export var panel_frame: TygaZenThemeSlot

@export_group("Words")
@export var brand := "Tygazen"
@export var welcome_subtitle := ""
@export var home_url := "tygazen.com"
@export var every_game := "every Tygazen game"

var words: Callable = Callable()

@export_group("Sound")
@export var click: AudioStream
@export var refuse: AudioStream
@export_range(0.0, 1.0) var sound_volume := 0.5
@export var sound_bus := &"Master"

@export_group("Field states")
@export var field_error := Color("c62828")
@export var danger := Color("c62828")
@export var danger_ink := Color.WHITE

@export_group("Your row")
@export var you_row := Color(0, 0, 0, 0)
@export var you_row_ink := Color(0, 0, 0, 0)

@export_group("Motion")
@export var reduced_motion := false
@export_range(0.0, 1.0) var motion_scale := 1.0
@export_range(0.5, 2.0) var motion_speed := 1.0
@export_enum("Default", "None", "Game") var burst := 0
const BURST_DEFAULT := 0
const BURST_NONE := 1
const BURST_GAME := 2

@export_group("Sign-up crowd (UI GDD 19)")
@export_range(0.0, 1.0) var crowd_count := 1.0
@export_range(0.0, 1.0) var crowd_dim := 0.25

var board_row: Callable = Callable()

var board_neighbours: Callable = Callable()

enum TextTier { PHONE, TABLET, DESKTOP }
enum PillStyle { FILLED, OUTLINE }
enum TypeRole { TITLE, HEADING, BODY, CAPTION, BUTTON }

const ROLE_SIZES := [
	[22, 17, 14, 14, 16],
	[28, 22, 18, 18, 20],
	[30, 24, 20, 20, 22],
]

static func default_theme() -> TygaZenTheme:
	return TygaZenTheme.new()

const DEFAULT_BACKGROUND := "e30f2e"

func try_opaque_page() -> Variant:
	var _l0 := Color(DEFAULT_BACKGROUND)
	if dim_over_game and absf(background.r - _l0.r) + absf(background.g - _l0.g) + absf(background.b - _l0.b) <= 0.004:
		return null
	return Color(background, 1.0)

func clone() -> TygaZenTheme:
	var _l0: TygaZenTheme = duplicate(false)
	for _l1 in get_property_list():
		if int(_l1["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			_l0.set(_l1["name"], get(_l1["name"]))
	return _l0

func word(_l0: String) -> String:
	if not words.is_valid():
		return _l0
	var _l1: Variant = words.call(_l0)
	return _l0 if _l1 == null or str(_l1).is_empty() else str(_l1)

func min_text(_l0: int) -> float:
	var v := min_text_phone if _l0 == TextTier.PHONE else (min_text_tablet if _l0 == TextTier.TABLET else min_text_desktop)
	return maxf(fleet_floor(_l0), v)

static func fleet_floor(_l0: int) -> float:
	return _default_floor(_l0)

func text_size(_l0: float, _l1: int) -> int:
	return maxi(roundi(_l0), ceili(min_text(_l1)))

static func _default_floor(_l0: int) -> float:
	return 14.0 if _l0 == TextTier.PHONE else (18.0 if _l0 == TextTier.TABLET else 20.0)

func role_size(_l0: int, _l1: int) -> int:
	var _l2 := maxf(1.0, min_text(_l1) / _default_floor(_l1))
	return maxi(roundi(ROLE_SIZES[_l1][_l0] * _l2), ceili(min_text(_l1)))

const ROLE_BOLD_DEFAULT := [true, true, false, false, true]

func role_bold_flag(_l0: int) -> bool:
	match _l0:
		TypeRole.TITLE:
			return bold_title
		TypeRole.HEADING:
			return bold_heading
		TypeRole.BODY:
			return bold_body
		TypeRole.CAPTION:
			return bold_caption
	return bold_button

func role_bold(_l0: int, _l1: bool) -> bool:
	var _l2 := role_bold_flag(_l0)
	return _l1 if _l2 == ROLE_BOLD_DEFAULT[_l0] else _l2

func role_font(_l0: int, _l1: Font) -> Font:
	if _l0 == TypeRole.HEADING and heading_font != null:
		return heading_font
	if _l0 == TypeRole.BUTTON:
		if button_font != null:
			return button_font
		if display != null:
			return display
		var _l2 := default_button_font()
		return _l2 if _l2 != null else _l1
	if _l0 == TypeRole.TITLE and display == null:
		var _l3 := default_title_font()
		if _l3 != null:
			return _l3
	return _l1

func shadow(_l0: Color, _l1: Vector2) -> Array:
	if not text_shadow:
		return []
	if text_shadow_color.a > 0.0:
		return [text_shadow_color, text_shadow_offset]
	return [_l0, _l1]

const DEFAULT_FACE_PATH := "res://addons/tygazen/fonts/Inter-Regular.ttf"
const DEFAULT_BOLD_FACE_PATH := "res://addons/tygazen/fonts/Inter-SemiBold.ttf"
const DEFAULT_BOLD_IS_SEMIBOLD := false
static var _default_faces := {}

static func default_face(_l0 := false) -> Font:
	if not _default_faces.has(_l0):
		var _l1 := DEFAULT_BOLD_FACE_PATH if _l0 else DEFAULT_FACE_PATH
		var _l2: Font = load(_l1) as Font if ResourceLoader.exists(_l1) else null
		_default_faces[_l0] = _l2 if _l2 != null else ThemeDB.fallback_font
	return _default_faces[_l0]

const DEFAULT_BUTTON_FACE_PATH := "res://addons/tygazen/fonts/ChakraPetch-SemiBold.ttf"
const DEFAULT_TITLE_FACE_PATH := "res://addons/tygazen/fonts/LuckiestGuy-Regular.ttf"
const DEFAULT_CALLOUT_FACE_PATH := "res://addons/tygazen/fonts/Bangers-Regular.ttf"
static var _bundled_faces := {}

static func _bundled(_l0: String) -> Font:
	if not _bundled_faces.has(_l0):
		var _l1: Font = null
		if ResourceLoader.exists(_l0):
			_l1 = load(_l0) as Font
		if _l1 == null and FileAccess.file_exists(_l0):
			var _l2 := FontFile.new()
			if _l2.load_dynamic_font(_l0) == OK:
				_l1 = _l2
		_bundled_faces[_l0] = _l1
	return _bundled_faces[_l0]

static func default_button_font() -> Font:
	return _bundled(DEFAULT_BUTTON_FACE_PATH)

static func default_title_font() -> Font:
	return _bundled(DEFAULT_TITLE_FACE_PATH)

const DEFAULT_LINE_EM := 2478.0 / 2048.0

static func match_line(_l0: FontVariation, _l1: int) -> void:
	if _l0 == null or _l1 <= 0:
		return
	_l0.spacing_bottom = 0
	if _l0.base_font != default_face(false) and _l0.base_font != default_face(true):
		return
	_l0.spacing_bottom = ceili(DEFAULT_LINE_EM * _l1 - 0.001) - roundi(_l0.get_height(_l1))

const SDK_FACE_META := "tz_sdk_face"

static func set_face(_l0: FontVariation, _l1: Font, _l2: bool) -> bool:
	while _l1 is FontVariation and _l1.has_meta(SDK_FACE_META):
		_l1 = (_l1 as FontVariation).base_font
	if _l1 != null and (_l1 == default_face(false) or _l1 == default_face(true)):
		_l1 = null
	var _l3 := _l1 == null and _l2 and DEFAULT_BOLD_IS_SEMIBOLD
	_l0.base_font = _l1 if _l1 != null else default_face(_l3)
	_l0.set_meta(SDK_FACE_META, true)
	var _l4 := _l2 and not _l3
	var _l5 := 0.0
	if _l1 is FontVariation:
		var _l6 := _l1 as FontVariation
		_l0.variation_opentype = _l6.variation_opentype.duplicate()
		_l0.variation_face_index = _l6.variation_face_index
		_l0.variation_transform = _l6.variation_transform
		_l0.opentype_features = _l6.opentype_features.duplicate()
		_l5 = _l6.variation_embolden
	_l0.variation_embolden = maxf(_l5, 0.6 if _l4 else 0.0)
	return _l4

static func line_height(_l0: int) -> float:
	return 1.15 if _l0 in [TypeRole.TITLE, TypeRole.HEADING, TypeRole.BUTTON] else 1.3

static var _reference: TygaZenTheme = null

static func reference_look() -> TygaZenTheme:
	if _reference == null:
		_reference = default_theme()
	return _reference

func card_chrome_x() -> float:
	var _l0 := panel_frame
	if TygaZenThemeSlot.is_set(_l0):
		return shadow_offset + float(_l0.border_left + _l0.border_right)
	return shadow_offset + 2.0 * panel_stroke_width

const MEASURE_CHARS := [45, 60, 70]

static func longest_line(_l0: String, _l1: Font, _l2: int, _l3: float) -> int:
	var _l4 := TextParagraph.new()
	_l4.add_string(_l0, _l1, _l2)
	_l4.width = _l3
	_l4.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	var _l5 := 0
	for _l6 in _l4.get_line_count():
		var _l7 := _l4.get_line_range(_l6)
		_l5 = maxi(_l5, _l0.substr(_l7.x, _l7.y - _l7.x).strip_edges().length())
	return _l5

static func measure_width(_l0: String, _l1: Font, _l2: int, _l3: int, _l4: float) -> float:
	if _l3 <= 0 or _l4 < 1.0 or longest_line(_l0, _l1, _l2, _l4) <= _l3:
		return _l4
	var _l5 := 1.0
	var _l6 := floorf(_l4)
	while _l6 - _l5 > 1.0:
		var _l7 := floorf((_l5 + _l6) * 0.5)
		if longest_line(_l0, _l1, _l2, _l7) <= _l3:
			_l5 = _l7
		else:
			_l6 = _l7
	return _l5

static func reference_text_height(_l0: String, _l1: int, _l2: int, _l3: bool, _l4: bool, _l5: float,
		measure := false) -> float:
	if (_l5 >= 0.0 and _l5 < 1.0) or _l0.strip_edges().is_empty():
		return 0.0
	var _l6 := reference_look()
	var _l7 := _l6.role_size(_l1, _l2)
	var _l8: Font = _l6.display if _l4 and _l6.display != null else _l6.body
	var _l9 := _l6.role_font(_l1, _l8)
	var _l10 := FontVariation.new()
	set_face(_l10, _l9, _l6.role_bold(_l1, _l3))
	match_line(_l10, _l7)
	if measure and _l5 >= 1.0:
		_l5 = measure_width(_l6.word(_l0), _l10, _l7, MEASURE_CHARS[_l2], _l5)
	var _l11 := LabelSettings.new()
	_l11.font = _l10
	_l11.font_size = _l7
	_l11.line_spacing = line_height(_l1) * _l7 - _l10.get_height(_l7)
	var _l12 := Label.new()
	_l12.label_settings = _l11
	_l12.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if _l5 >= 0.0 else TextServer.AUTOWRAP_OFF
	_l12.text = _l6.word(_l0)
	_l12.size = Vector2(maxf(1.0, _l5), 0.0)
	var _l13 := _l12.get_minimum_size().y
	_l12.free()
	return _l13

static func hold_reference(_l0: Label, _l1: String, _l2: int, _l3: int, _l4: bool, _l5: bool, _l6 := 0.0) -> void:
	var _l7 := _l0.text
	_l0.resized.connect(func() -> void:
		var _l8 := _l0.autowrap_mode == TextServer.AUTOWRAP_OFF
		if _l8 and (_l0.clip_text or _l0.get_parent() is BaseButton):
			return
		if _l0.has_meta(&"tz_title_look"):
			return
		var _l9 := float(_l0.get_meta(&"tz_ref_y", 0.0))
		if absf(_l0.custom_minimum_size.y - _l9) > 0.5:
			_l0.set_meta(&"tz_ref_base", _l0.custom_minimum_size.y)
		var words := _l1 if _l0.text == _l7 else _l0.text
		var _l10 := float(_l0.get_meta(&"tz_measure_avail", _l0.size.x))
		_l0.set_meta(&"tz_ref_w", -1.0 if _l8 else _l10 + _l6)
		var _l11 := maxf(float(_l0.get_meta(&"tz_ref_base", 0.0)),
			reference_text_height(words, _l2, _l3, _l4, _l5, -1.0 if _l8 else _l10 + _l6, _l0.has_meta(&"tz_measure_avail")))
		_l0.set_meta(&"tz_ref_y", _l11)
		if absf(_l0.custom_minimum_size.y - _l11) > 0.5:
			_l0.custom_minimum_size.y = _l11)

static func luminance(_l0: Color) -> float:
	return 0.2126 * _lin(_l0.r) + 0.7152 * _lin(_l0.g) + 0.0722 * _lin(_l0.b)

static func _lin(v: float) -> float:
	return v / 12.92 if v <= 0.03928 else pow((v + 0.055) / 1.055, 2.4)

static func contrast(_l0: Color, _l1: Color) -> float:
	var _l2 := luminance(_l0)
	var _l3 := luminance(_l1)
	return (maxf(_l2, _l3) + 0.05) / (minf(_l2, _l3) + 0.05)

static func readable(_l0: Color, _l1: float, _l2: Array) -> Color:
	if _l2.is_empty() or _worst(_l0, _l2) >= _l1:
		return _l0
	var _l3 := _l0
	var _l4 := _worst(_l0, _l2)
	var _l5 := 1 << 30
	for _l6 in [Color.WHITE, Color.BLACK]:
		for _l7 in range(1, 21):
			var _l8 := _l0.lerp(_l6, _l7 / 20.0)
			_l8.a = _l0.a
			var _l9 := _worst(_l8, _l2)
			if _l9 >= _l1:
				if _l4 < _l1 or _l7 < _l5:
					_l3 = _l8
					_l4 = _l9
					_l5 = _l7
				break
			if _l4 < _l1 and _l9 > _l4:
				_l3 = _l8
				_l4 = _l9
	return _l3

static func _worst(_l0: Color, _l1: Array) -> float:
	var _l2 := 21.0
	for _l3 in _l1:
		_l2 = minf(_l2, contrast(_l0, _l3))
	return _l2

func opaque_card() -> TygaZenTheme:
	if panel.a >= 0.95:
		return self
	var _l0 := clone()
	_l0.panel = Color(panel, 1.0)
	return _l0

func legible() -> TygaZenTheme:
	var _l0 := clone()
	_l0.ink = readable(ink, 4.5, [panel, field])
	_l0.heading = readable(heading, 4.5, [panel, field])
	_l0.muted = readable(muted, 4.5, [panel, field])
	_l0.field_ink = readable(field_ink, 4.5, [field])
	_l0.accent_ink = readable(accent_ink, 4.5, [accent])
	_l0.secondary_ink = readable(secondary_ink, 4.5, [secondary])
	_l0.danger_ink = readable(danger_ink, 4.5, [danger])
	_l0.field_error = readable(field_error, 4.5, [panel])
	_l0.you_row = you_row_fill()
	_l0.you_row_ink = you_row_text()
	var _l1 := pill_ink(button_ink if button_ink.a > 0.0 else accent_ink, accent)
	_l0.accent_pill_ink = _l1[0]
	_l0.accent_pill_outline = _l1[1]
	var _l2 := pill_ink(button_ink if button_ink.a > 0.0 else secondary_ink, secondary)
	_l0.secondary_pill_ink = _l2[0]
	_l0.secondary_pill_outline = _l2[1]
	_l0._pills_set = true
	return _l0

var accent_pill_ink := Color.WHITE
var accent_pill_outline := Color(0, 0, 0, 0)
var secondary_pill_ink := Color("121212")
var secondary_pill_outline := Color(0, 0, 0, 0)
var _pills_set := false

func pill_label(_l0: bool) -> Array:
	if _pills_set:
		return [accent_pill_ink, accent_pill_outline] if _l0 else [secondary_pill_ink, secondary_pill_outline]
	var _l1 := button_ink if button_ink.a > 0.0 else (accent_ink if _l0 else secondary_ink)
	return pill_ink(_l1, accent if _l0 else secondary)

static func pill_ink(_l0: Color, _l1: Color) -> Array:
	if contrast(_l0, _l1) >= 4.5:
		return [_l0, Color(0, 0, 0, 0)]
	if luminance(_l0) > luminance(_l1):
		var _l2 := color32_even(darken(_l1, 0.30))
		_l2.a = 1.0
		if contrast(_l0, _l2) < 4.5:
			_l2 = NEAR_BLACK
		if contrast(_l0, _l2) >= 4.5:
			return [_l0, _l2]
	return [readable(_l0, 4.5, [_l1]), Color(0, 0, 0, 0)]

const YOU_ROW_SHADE := 0.45
const NEAR_WHITE := Color(0xfa / 255.0, 0xfa / 255.0, 0xfa / 255.0, 1.0)
const NEAR_BLACK := Color(0x12 / 255.0, 0x12 / 255.0, 0x12 / 255.0, 1.0)

func you_row_fill() -> Color:
	if you_row.a > 0.0:
		return you_row
	return Color(accent.r * YOU_ROW_SHADE, accent.g * YOU_ROW_SHADE, accent.b * YOU_ROW_SHADE, accent.a)

func you_row_text() -> Color:
	return ink_on(you_row_ink if you_row_ink.a > 0.0 else accent_ink, you_row_fill(), 4.5)

static func ink_on(_l0: Color, _l1: Color, _l2: float) -> Color:
	if contrast(_l0, _l1) >= _l2:
		return _l0
	return NEAR_WHITE if contrast(NEAR_WHITE, _l1) >= contrast(NEAR_BLACK, _l1) else NEAR_BLACK

static func text_tier_for(_l0: int, _l1: int, _l2: float, _l3: bool) -> int:
	var _l4 := 160.0 / _l2 if _l3 and _l2 > 0.0 else (1.0 if _l3 else 1.0 / TygaZenDevice.px_per_pt())
	return tier_from_points(maxi(1, _l0) * _l4, maxi(1, _l1) * _l4, _l3)

static func tier_from_points(_l0: float, _l1: float, _l2: bool) -> int:
	if minf(_l0, _l1) < 600.0:
		return TextTier.PHONE
	if _l0 <= 1024.0 or _l2:
		return TextTier.TABLET
	return TextTier.DESKTOP

static func color32_even(_l0: Color) -> Color:
	var _l1 := func(v: float) -> float:
		var _l2 := v * 255.0
		var _l3 := floorf(_l2)
		var _l4 := (_l3 if int(_l3) % 2 == 0 else _l3 + 1.0) if absf(_l2 - _l3 - 0.5) < 1e-4 else roundf(_l2)
		return clampf(_l4, 0.0, 255.0) / 255.0
	return Color(_l1.call(_l0.r), _l1.call(_l0.g), _l1.call(_l0.b), _l0.a)

static func darken(_l0: Color, _l1: float) -> Color:
	return Color(_l0.r * (1.0 - _l1), _l0.g * (1.0 - _l1), _l0.b * (1.0 - _l1), _l0.a)

static func lighten(_l0: Color, _l1: float) -> Color:
	return _l0.lerp(Color.WHITE, _l1)

const DEFAULT_SHADOW := 4.0

func layout_shadow() -> float:
	return maxf(shadow_offset, DEFAULT_SHADOW)

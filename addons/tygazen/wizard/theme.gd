class_name TygaZenTheme
extends Resource

@export_group("Backdrop")
@export var dim_over_game := false
@export_range(0.0, 1.0) var dim_alpha := 0.55
@export var background := Color(DEFAULT_BACKGROUND)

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
@export var button_ink := Color(0, 0, 0, 0)
@export var button_radius := 0.0
@export var button_height := 40.0
@export var gloss := false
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
@export var welcome_subtitle := "Join the Tygaria community"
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

var board_row: Callable = Callable()

var board_neighbours: Callable = Callable()

enum TextTier { PHONE, TABLET, DESKTOP }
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
	return maxf(1.0, v)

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
	if _l0 == TypeRole.BUTTON and button_font != null:
		return button_font
	return _l1

func shadow(_l0: Color, _l1: Vector2) -> Array:
	if not text_shadow:
		return []
	if text_shadow_color.a > 0.0:
		return [text_shadow_color, text_shadow_offset]
	return [_l0, _l1]

static func line_height(_l0: int) -> float:
	return 1.15 if _l0 in [TypeRole.TITLE, TypeRole.HEADING, TypeRole.BUTTON] else 1.3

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
	var _l4 := float(mini(maxi(1, _l0), maxi(1, _l1)))
	if _l3 and _l2 > 0.0:
		return TextTier.PHONE if _l4 * 160.0 / _l2 < 600.0 else TextTier.TABLET
	if _l4 < 600.0:
		return TextTier.PHONE
	if _l4 < 800.0 or _l3:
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

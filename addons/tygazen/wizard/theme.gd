class_name TygaZenTheme
extends Resource

@export_group("Backdrop")
@export var dim_over_game := false
@export_range(0.0, 1.0) var dim_alpha := 0.55
@export var background := Color("e30f2e")

@export_group("Card")
@export var panel := Color.WHITE
@export var panel_stroke := Color("121212")
@export var panel_stroke_width := 2.0
@export var panel_radius := 0.0
@export var panel_shadow := Color("121212")
@export var shadow_offset := 4.0

@export_group("Text")
@export var ink := Color("121212")
@export var heading := Color("e30f2e")
@export var muted := Color("8a8a8a")
@export var upper_headings := false
@export var text_shadow := false
@export var display: Font
@export var body: Font

@export_group("Buttons")
@export var accent := Color("e30f2e")
@export var accent_ink := Color.WHITE
@export var secondary := Color.WHITE
@export var secondary_ink := Color("121212")
@export var button_radius := 0.0
@export var button_height := 40.0
@export var gloss := false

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
@export var field_error := Color("ff5a5a")

var board_row: Callable = Callable()

static func default_theme() -> TygaZenTheme:
	return TygaZenTheme.new()

func word(_l0: String) -> String:
	if not words.is_valid():
		return _l0
	var _l1: Variant = words.call(_l0)
	return _l0 if _l1 == null or str(_l1).is_empty() else str(_l1)

static func darken(_l0: Color, _l1: float) -> Color:
	return Color(_l0.r * (1.0 - _l1), _l0.g * (1.0 - _l1), _l0.b * (1.0 - _l1), _l0.a)

static func lighten(_l0: Color, _l1: float) -> Color:
	return _l0.lerp(Color.WHITE, _l1)

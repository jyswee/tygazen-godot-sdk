class_name TygaZenClipsConsentCard
extends CanvasLayer

const TITLE := "GameKlipz"
const BODY := "This game clips your best moments and posts them to GameKlipz under your name. Anyone can watch and " + \
	"share them, and your clips can earn you achievements. Turn it off any time in Settings."
const YES_TEXT := "Clip my moments"
const NO_TEXT := "No thanks"
const YELLOW := Color("#FFD400")

signal answered(yes: bool)

var yes_button: Button
var no_button: Button
var nav: TygaZenNav
var nav_device: Variant = null

static func open(_l0: Node) -> TygaZenClipsConsentCard:
	var _l1 := TygaZenClipsConsentCard.new()
	_l1.name = "TygaZenClipsConsent"
	_l1.layer = TygaZenSdkView.OVER_GAME_LAYER + 1
	_l0.add_child(_l1)
	return _l1

func _ready() -> void:
	var _l0 := ColorRect.new()
	_l0.color = Color(0, 0, 0, 0.6)
	_l0.set_anchors_preset(Control.PRESET_FULL_RECT)
	_l0.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_l0)
	var _l1 := CenterContainer.new()
	_l1.set_anchors_preset(Control.PRESET_FULL_RECT)
	_l0.add_child(_l1)
	var _l2 := PanelContainer.new()
	var _l3 := StyleBoxFlat.new()
	_l3.bg_color = Color.BLACK
	_l3.border_color = YELLOW
	_l3.set_border_width_all(3)
	_l3.set_corner_radius_all(16)
	_l3.set_content_margin_all(28)
	_l2.add_theme_stylebox_override("panel", _l3)
	var _l4 := mini(get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y)
	_l2.custom_minimum_size = Vector2(clampf(_l4 * 0.86, 280.0, 560.0), 0)
	_l1.add_child(_l2)
	var _l5 := VBoxContainer.new()
	_l5.add_theme_constant_override("separation", 18)
	_l2.add_child(_l5)
	var _l6 := Label.new()
	_l6.text = TITLE
	_l6.add_theme_color_override("font_color", YELLOW)
	_l6.add_theme_font_size_override("font_size", 34)
	_l6.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l5.add_child(_l6)
	var _l7 := Label.new()
	_l7.text = BODY
	_l7.add_theme_color_override("font_color", Color.WHITE)
	_l7.add_theme_font_size_override("font_size", 20)
	_l7.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_l7.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l5.add_child(_l7)
	yes_button = _button(YES_TEXT, YELLOW, Color.BLACK, YELLOW)
	_l5.add_child(yes_button)
	no_button = _button(NO_TEXT, Color.BLACK, Color.WHITE, Color.WHITE)
	_l5.add_child(no_button)
	yes_button.pressed.connect(_answer.bind(true))
	no_button.pressed.connect(_answer.bind(false))
	TygaZenNav.mark_primary(yes_button)
	nav = TygaZenNav.attach(self, null, _answer.bind(false), nav_device, {"ring": Color.WHITE})

func _button(_l0: String, _l1: Color, _l2: Color, _l3: Color) -> Button:
	var _l4 := Button.new()
	_l4.text = _l0
	_l4.custom_minimum_size = Vector2(0, 52)
	_l4.add_theme_font_size_override("font_size", 22)
	for _l5 in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		_l4.add_theme_color_override(_l5, _l2)
	var _l6 := StyleBoxFlat.new()
	_l6.bg_color = _l1
	_l6.border_color = _l3
	_l6.set_border_width_all(2)
	_l6.set_corner_radius_all(26)
	for _l5 in ["normal", "hover", "pressed", "focus"]:
		_l4.add_theme_stylebox_override(_l5, _l6)
	return _l4

func _answer(_l0: bool) -> void:
	answered.emit(_l0)
	queue_free()

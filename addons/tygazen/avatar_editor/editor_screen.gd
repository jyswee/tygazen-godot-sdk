extends Control
const Ed := preload("res://addons/tygazen/avatar_editor/face_editor.gd")
const VB := preload("res://addons/tygazen/avatar_editor/voxel_build.gd")
const VM := preload("res://addons/tygazen/avatar_editor/voxel_mesh.gd")
const BR := preload("res://addons/tygazen/avatar_editor/body_rig.gd")
const MR := preload("res://addons/tygazen/avatar_editor/morph_reveal.gd")
const Face := preload("res://addons/tygazen/avatar_editor/face_grid.gd")
const COLS := 4
const TILE := 88
const MIN_TOUCH := 44

@export var panel_style := "GkPanel"
@export var chip_style := "ChipButton"
@export var tab_style := "Tab"
@export var tab_on_style := "TabOn"
@export var go_style := "GoButton"
@export var ground_colour := Color(0.051, 0.039, 0.031, 1)
@export var tile_fill := Color(0, 0, 0, 0.07)
@export var tile_edge := Color(0.24, 0.16, 0.10, 0.55)
@export var tile_on_edge := Color(1.0, 0.784, 0.239)

signal saved(recipe: Dictionary)
signal cancelled

var ed: Ed
var portrait := false
var split: BoxContainer
var preview: SubViewportContainer
var left: Control
var cam3d: Camera3D
const CAM_EYE := Vector3(0, 0.95, 4.2)
const CAM_AT := Vector3(0, 0.8, 0)
const CAM_PULL_S := 1.2
var avatar2d: TextureRect
var body_view: SubViewport
var body: MeshInstance3D
var rig: Dictionary = {}
@export var preview_clip := "Idle"
var reveal: MR
@export var reduced_motion := false
@export var reveal_only := false
var turntable: Node3D
var body_picks := {"idTag": "qr"}
var body_opened := {}
var body_box: VBoxContainer
const BODY_TAB := {"id": "body3d", "label": "Body 3D"}
const BODY_NAMES := {
	"#2f3a56": "Navy", "#3b4a6b": "Denim", "#4a4a52": "Charcoal", "#5a3d2b": "Brown", "#2e4a3a": "Forest", "#6b4a8a": "Plum",
	"#e8463c": "Red", "#2f6fe0": "Blue", "#ffffff": "White", "#1d1d24": "Black", "#f2c230": "Yellow", "#3ec46d": "Green",
	"#ff7ab8": "Pink", "#8a4bd6": "Purple", "#7a4a2a": "Tan",
	"#3fd8ff": "Cyan", "#ff3fa4": "Magenta", "#ffb627": "Amber", "#9b5cff": "Violet"}
const BODY_ROWS := [["pants", "Trousers", "pants_palette"], ["shoe", "Shoes", "shoe_palette"], ["accent", "Trim", "accent_palette"]]
var qr_rows: Array = []
@export var spin_deg_per_s := 18.0
@export var drag_deg_per_pt := 0.6
@export var rest_after_drag_s := 2.0
var drag_hold := 0.0
var face96: TextureRect
var tab_row: HFlowContainer
var tile_scroll: ScrollContainer
var chosen_index := -1
var grid: GridContainer
var swatch_row: HFlowContainer
var shuffle_button: Button
var cancel_button: Button
var save_button: Button
var rng := RandomNumberGenerator.new()
var tile_px := TILE

func open(_l0: Dictionary, body := {}) -> void:
	ed = Ed.new(_l0)
	if not body.is_empty():
		body_picks = body.duplicate()
	body_opened = body_picks.duplicate()
	if is_inside_tree():
		_render_all()

func _ready() -> void:
	build()
	_show_chosen(chosen_index)

func build() -> void:
	if grid != null:
		return
	if ed == null:
		ed = Ed.new({})
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var _l0 := ColorRect.new()
	_l0.color = ground_colour
	_l0.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_l0)
	split = BoxContainer.new()
	split.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	split.add_theme_constant_override("separation", 12)
	add_child(split)
	left = Control.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	avatar2d = TextureRect.new()
	avatar2d.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	avatar2d.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	avatar2d.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	avatar2d.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	avatar2d.offset_left = 24; avatar2d.offset_top = 24; avatar2d.offset_right = -24; avatar2d.offset_bottom = -24
	left.add_child(avatar2d)
	preview = SubViewportContainer.new()
	preview.stretch = true
	preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_view = SubViewport.new()
	body_view.own_world_3d = true
	body_view.transparent_bg = true
	body_view.msaa_3d = Viewport.MSAA_4X
	preview.add_child(body_view)
	preview.gui_input.connect(preview_input)
	turntable = Node3D.new()
	body_view.add_child(turntable)
	rig = BR.load_rig()
	if not rig.is_empty():
		turntable.add_child(rig.root)
		body = rig.mesh_instance
	else:
		body = MeshInstance3D.new()
		turntable.add_child(body)
	var _l1 := Camera3D.new()
	_l1.fov = 30.0
	_l1.transform = Transform3D.IDENTITY.looking_at(Vector3(0, 0.8, 0) - Vector3(0, 0.95, 4.2), Vector3.UP).translated(Vector3(0, 0.95, 4.2))
	body_view.add_child(_l1)
	cam3d = _l1
	var _l2 := DirectionalLight3D.new()
	_l2.rotation_degrees = Vector3(-40, 30, 0)
	body_view.add_child(_l2)
	var _l3 := WorldEnvironment.new()
	_l3.environment = Environment.new()
	_l3.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_l3.environment.ambient_light_color = Color(0.75, 0.75, 0.8)
	_l3.environment.ambient_light_energy = 0.9
	body_view.add_child(_l3)
	preview.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preview.visible = reveal_only
	avatar2d.visible = not reveal_only
	left.add_child(preview)
	split.add_child(left)
	var _l4 := PanelContainer.new()
	_l4.theme_type_variation = panel_style
	_l4.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l4.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_l4.visible = not reveal_only
	split.add_child(_l4)
	var _l5 := VBoxContainer.new()
	_l5.add_theme_constant_override("separation", 10)
	_l4.add_child(_l5)
	var _l6 := HBoxContainer.new()
	_l5.add_child(_l6)
	face96 = TextureRect.new()
	face96.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	face96.custom_minimum_size = Vector2(96, 96)
	face96.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_l6.add_child(face96)
	var _l7 := Control.new()
	_l7.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l6.add_child(_l7)
	shuffle_button = _button("SHUFFLE", chip_style, func(): ed.shuffle(rng); _render_all())
	_l6.add_child(shuffle_button)
	tab_row = HFlowContainer.new()
	_l5.add_child(tab_row)
	var _l8 := ScrollContainer.new()
	_l8.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_l8.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_l5.add_child(_l8)
	tile_scroll = _l8
	var _l9 := VBoxContainer.new()
	_l9.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l8.add_child(_l9)
	grid = GridContainer.new()
	grid.columns = COLS
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	_l9.add_child(grid)
	swatch_row = HFlowContainer.new()
	_l9.add_child(swatch_row)
	body_box = VBoxContainer.new()
	body_box.add_theme_constant_override("separation", 8)
	body_box.visible = false
	_l9.add_child(body_box)
	var _l10 := HBoxContainer.new()
	_l10.alignment = BoxContainer.ALIGNMENT_END
	_l10.add_theme_constant_override("separation", 10)
	_l5.add_child(_l10)
	cancel_button = _button("CANCEL", chip_style, cancel)
	_l10.add_child(cancel_button)
	save_button = _button("SAVE", go_style, save)
	_l10.add_child(save_button)
	rng.randomize()
	resized.connect(_fit)
	_fit()
	_render_all()

func _fit() -> void:
	if split == null:
		return
	var _l0: Vector2 = size if size.x > 0.0 else (get_viewport_rect().size if is_inside_tree() else Vector2(1280, 800))
	portrait = _l0.y > _l0.x
	split.vertical = portrait
	left.size_flags_stretch_ratio = 0.4 if portrait else 0.6
	(split.get_child(1) as Control).size_flags_stretch_ratio = 0.6 if portrait else 0.4
	var _l1 := _l0.x if portrait else _l0.x * 0.4
	var _l2 := clampi(int(floor((_l1 - 46.0 - (COLS - 1) * 6.0) / COLS)), MIN_TOUCH, TILE)
	if _l2 != tile_px:
		tile_px = _l2
		if grid != null and not ed.recipe.is_empty():
			_render_tab()

func select_tab(_l0: String) -> void:
	ed.tab = _l0
	if grid == null:
		return
	_render_tabs()
	_render_tab()

func cancel() -> void:
	ed.cancel()
	body_picks = body_opened.duplicate()
	_render_all()
	cancelled.emit()

func save() -> void:
	play_reveal()
	saved.emit(ed.recipe.duplicate(true))

func play_reveal() -> void:
	if rig.is_empty():
		return
	_setup_reveal()
	reveal.play()
	_frame_camera(0.0)

func reveal_preview(_l0: float) -> void:
	if rig.is_empty():
		return
	_setup_reveal()
	reveal._apply(_l0)
	_frame_camera(_l0)

func _setup_reveal() -> void:
	avatar2d.visible = false
	preview.visible = true
	var _l0 := ed.recipe.duplicate(true)
	if _l0.get("seed") == null:
		_l0.seed = ""
	var _l1 := VB.build(_l0, body_picks, qr_rows)
	if reveal == null:
		reveal = MR.new()
		(rig.mesh_instance as Node).get_parent().add_child(reveal)
		reveal.on_swap = func(show_body: bool): (rig.mesh_instance as MeshInstance3D).visible = show_body
		reveal.on_turn = func(yaw: float): turntable.rotation_degrees.y = yaw
		reveal.on_wave = func():
			var _l2: AnimationPlayer = rig.player
			if _l2.has_animation("Wave"):
				_l2.play("Wave")
				_l2.queue(preview_clip)
	reveal.reduced_motion = reduced_motion
	spin_deg_per_s_saved = spin_deg_per_s
	reveal.setup(_l1, MR.front_face(_l1, Face.image(_l0)))
	reveal.finished.connect(func(): spin_deg_per_s = spin_deg_per_s_saved, CONNECT_ONE_SHOT)
	spin_deg_per_s = 0.0
	turntable.rotation_degrees.y = 0.0

var spin_deg_per_s_saved := 18.0

func _render_all() -> void:
	if grid == null or ed.recipe.is_empty():
		return
	_render_body()
	face96.texture = ImageTexture.create_from_image(Ed.tile_image(ed.recipe, null, 96))
	avatar2d.texture = ImageTexture.create_from_image(Ed.tile_image(ed.recipe, null, 512))
	_render_tabs()
	_render_tab()

func _render_body() -> void:
	var _l0 := ed.recipe.duplicate(true)
	if _l0.get("seed") == null:
		_l0.seed = ""
	var _l1 := VB.build(_l0, body_picks, qr_rows)
	if rig.is_empty():
		body.mesh = VM.build(_l1)
	else:
		BR.dress(rig, _l1)
		if not (rig.player as AnimationPlayer).is_playing():
			BR.play(rig, preview_clip)

func face_eye(_l0: Vector3) -> Vector3:
	var _l1 := maxf(1.0, minf(left.size.x, left.size.y) - 48.0)
	var _l2 := maxf(1.0, preview.size.y)
	var _l3 := (16.0 * reveal.vm) * _l2 / (2.0 * _l1 * tan(deg_to_rad(cam3d.fov / 2.0)))
	return _l0 + Vector3(0, 0, _l3)

func _frame_camera(_l0: float) -> void:
	if cam3d == null or reveal == null or reveal.face_quad == null:
		return
	var _l1: Vector3 = reveal.face_quad.global_position
	var _l2 := clampf((_l0 - MR.T_YOU) / CAM_PULL_S, 0.0, 1.0)
	var _l3 := _l2 * _l2 * (3.0 - 2.0 * _l2)
	var _l4 := face_eye(_l1).lerp(CAM_EYE, _l3)
	var _l5 := _l1.lerp(CAM_AT, _l3)
	cam3d.global_transform = Transform3D.IDENTITY.looking_at(_l5 - _l4, Vector3.UP).translated(_l4)

func _process(_l0: float) -> void:
	if reveal != null and reveal.t >= 0.0:
		_frame_camera(reveal.t)
	if drag_hold > 0.0:
		drag_hold -= _l0
	elif turntable != null:
		turntable.rotate_y(deg_to_rad(spin_deg_per_s) * _l0)

func preview_input(_l0: InputEvent) -> void:
	var _l1 := 0.0
	if _l0 is InputEventScreenDrag:
		_l1 = _l0.relative.x
	elif _l0 is InputEventMouseMotion and (_l0.button_mask & MOUSE_BUTTON_MASK_LEFT):
		_l1 = _l0.relative.x
	if _l1 == 0.0 or turntable == null or (reveal != null and reveal.t >= 0.0):
		return
	turntable.rotate_y(deg_to_rad(_l1 * drag_deg_per_pt))
	drag_hold = rest_after_drag_s
	accept_event()

func _render_tabs() -> void:
	for _l0 in tab_row.get_children():
		tab_row.remove_child(_l0)
		_l0.queue_free()
	for _l1 in Ed.tabs() + [BODY_TAB]:
		var _l2 := _button(String(_l1.label), tab_on_style if _l1.id == ed.tab else tab_style, select_tab.bind(String(_l1.id)))
		_l2.toggle_mode = true
		_l2.button_pressed = _l1.id == ed.tab
		_l2.name = "tab_" + String(_l1.id)
		if _l1.id == ed.tab:
			var _l3 := ColorRect.new()
			_l3.name = "open_bar"
			_l3.color = tile_on_edge
			_l3.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_l3.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
			_l3.offset_top = -4.0
			_l3.offset_bottom = 0.0
			_l2.add_child(_l3)
		tab_row.add_child(_l2)

func _render_tab() -> void:
	for _l0 in grid.get_children():
		grid.remove_child(_l0)
		_l0.queue_free()
	for _l0 in swatch_row.get_children():
		swatch_row.remove_child(_l0)
		_l0.queue_free()
	grid.visible = ed.tab != BODY_TAB.id
	body_box.visible = not grid.visible
	if ed.tab == BODY_TAB.id:
		_render_body_tab()
		return
	var _l1 := Ed.tab_of(ed.tab)
	var _l2 := -1
	for _l3 in ed.tiles():
		var _l4 := Button.new()
		_l4.toggle_mode = true
		_l4.button_pressed = ed.is_on(ed.tab, _l3.value)
		_flat_tile(_l4, _l4.button_pressed)
		_l4.custom_minimum_size = Vector2(tile_px, tile_px)
		_l4.tooltip_text = String(_l1.get("none", "")) if _l3.value == null else String(_l3.value)
		if _l3.value == null and _l1.get("shape") != "hair":
			_l4.text = String(_l1.none)
		else:
			_l4.icon = ImageTexture.create_from_image(Ed.tile_image(_l3.recipe, _l1.get("zoom") if _l1.get("shape") != null else null, tile_px - 8))
			_l4.expand_icon = true
			_l4.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_l4.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_l4.pressed.connect(func(): ed.choose_part(ed.tab, _l3.value); _render_all())
		grid.add_child(_l4)
		if _l4.button_pressed and _l2 < 0: _l2 = _l4.get_index()
	chosen_index = _l2
	if is_inside_tree(): _show_chosen(_l2)
	for _l0 in ed.swatches():
		var _l5 := Button.new()
		_l5.custom_minimum_size = Vector2(MIN_TOUCH, MIN_TOUCH)
		_l5.tooltip_text = "#" + String(_l0)
		_l5.toggle_mode = true
		_l5.button_pressed = ed.recipe.colors.get(_l1.color) == _l0
		var _l6 := StyleBoxFlat.new()
		_l6.bg_color = Color("#" + String(_l0))
		_l6.border_color = Color(1, 1, 1) if _l5.button_pressed else Color(0, 0, 0, 0.5)
		_l6.set_border_width_all(3 if _l5.button_pressed else 1)
		for _l7 in ["normal", "hover", "pressed", "focus"]:
			_l5.add_theme_stylebox_override(_l7, _l6)
		_l5.pressed.connect(func(): ed.choose_color(ed.tab, String(_l0)); _render_all())
		swatch_row.add_child(_l5)

func _render_body_tab() -> void:
	for _l0 in body_box.get_children():
		body_box.remove_child(_l0)
		_l0.queue_free()
	var _l1 := ed.recipe.duplicate(true)
	if _l1.get("seed") == null:
		_l1.seed = ""
	var _l2: Dictionary = VB.build(_l1, body_picks, qr_rows).meta.colours
	var _l3: Dictionary = VB.spec()
	for _l4 in BODY_ROWS:
		var _l5 := Label.new()
		_l5.text = _l4[1]
		_l5.theme_type_variation = "PanelLabel"
		body_box.add_child(_l5)
		var _l6 := HFlowContainer.new()
		_l6.add_theme_constant_override("h_separation", 6)
		_l6.add_theme_constant_override("v_separation", 6)
		body_box.add_child(_l6)
		for _l7 in _l3[_l4[2]]:
			_l6.add_child(body_swatch(String(_l4[0]), String(_l7), String(_l2.get(_l4[0], "")).to_lower() == String(_l7).to_lower()))
	var _l5 := Label.new()
	_l5.text = "Back ID"
	_l5.theme_type_variation = "PanelLabel"
	body_box.add_child(_l5)
	var _l8 := HBoxContainer.new()
	_l8.add_theme_constant_override("separation", 6)
	body_box.add_child(_l8)
	for _l9 in [["qr", "QR code"], ["pixel", "Pixel tag"]]:
		var _l10: bool = String(body_picks.get("idTag", "qr")) == _l9[0]
		var _l11 := _button(String(_l9[1]), tab_on_style if _l10 else tab_style, choose_body.bind("idTag", String(_l9[0])))
		_l11.name = "id_" + String(_l9[0])
		_l8.add_child(_l11)

func body_swatch(_l0: String, _l1: String, _l2: bool) -> Button:
	var _l3 := Button.new()
	_l3.name = "%s_%s" % [_l0, _l1.trim_prefix("#")]
	_l3.text = String(BODY_NAMES.get(_l1.to_lower(), _l1))
	_l3.custom_minimum_size = Vector2(MIN_TOUCH * 1.6, MIN_TOUCH)
	_l3.toggle_mode = true
	_l3.button_pressed = _l2
	var _l4 := Color(_l1)
	var _l5 := Color(0, 0, 0) if _l4.get_luminance() > 0.5 else Color(1, 1, 1)
	for _l6 in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		_l3.add_theme_color_override(_l6, _l5)
	var _l7 := StyleBoxFlat.new()
	_l7.bg_color = _l4
	_l7.border_color = _l5 if _l2 else Color(0, 0, 0, 0.5)
	_l7.set_border_width_all(4 if _l2 else 1)
	_l7.set_corner_radius_all(4)
	_l7.set_content_margin_all(6)
	for _l6 in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		_l3.add_theme_stylebox_override(_l6, _l7)
	_l3.pressed.connect(choose_body.bind(_l0, _l1))
	return _l3

func choose_body(_l0: String, _l1: String) -> void:
	body_picks[_l0] = _l1
	if _l0 == "shoe":
		body_picks.erase("sole")
	_render_body()
	if ed.tab == BODY_TAB.id:
		_render_body_tab()

func _show_chosen(_l0: int) -> void:
	for _l1 in 2:
		if not is_inside_tree():
			return
		await get_tree().process_frame
	if _l0 >= 0 and tile_scroll != null and tile_scroll.is_inside_tree():
		var _l2 := int(_l0 / grid.columns)
		tile_scroll.scroll_vertical = maxi(0, _l2 * (tile_px + 6) - int(tile_scroll.size.y / 2.0) + tile_px / 2)

func _flat_tile(_l0: Button, _l1: bool) -> void:
	var _l2 := StyleBoxFlat.new()
	_l2.bg_color = tile_fill
	_l2.border_color = tile_on_edge if _l1 else tile_edge
	_l2.set_border_width_all(3 if _l1 else 1)
	_l2.set_corner_radius_all(4)
	_l2.set_content_margin_all(3)
	var _l3 := _l2.duplicate()
	_l3.bg_color = Color(tile_fill.r, tile_fill.g, tile_fill.b, tile_fill.a * 2.0)
	for _l4 in ["normal", "pressed", "focus", "disabled"]:
		_l0.add_theme_stylebox_override(_l4, _l2)
	_l0.add_theme_stylebox_override("hover", _l3)
	_l0.add_theme_stylebox_override("hover_pressed", _l3)

func _button(_l0: String, _l1: String, _l2: Callable) -> Button:
	var _l3 := Button.new()
	_l3.text = _l0
	_l3.theme_type_variation = _l1
	_l3.custom_minimum_size = Vector2(MIN_TOUCH, MIN_TOUCH)
	_l3.pressed.connect(_l2)
	return _l3

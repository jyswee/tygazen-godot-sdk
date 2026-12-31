class_name TygaZenCrowd
extends Control

const NAME := "tz-crowd"
const PICK_COUNT := 24
const MIN_FACES := 8
const CACHE_DIR := "user://tygazen/crowd"
const CACHE_FILE := "user://tygazen/crowd.cfg"

const BUNDLED_ROWS := [
	["6a508854a3b0a93e0cdc448d", "circuit736"], ["6a508849a3b0a93e0cdc43bb", "circuit_haus"],
	["6a508869a3b0a93e0cdc461a", "frostlanternline"], ["6a50884fa3b0a93e0cdc4429", "frostotter42"],
	["6a50884aa3b0a93e0cdc43cf", "iron_river"], ["6a50885ea3b0a93e0cdc454a", "lunar_anchor"],
	["6a508860a3b0a93e0cdc456c", "lunardelta16"],
	["6a5087c4a3b0a93e0cdc39fb", "rafaelsantos"], ["6a5087c7a3b0a93e0cdc3a29", "benjaminross"],
	["6a5087c9a3b0a93e0cdc3a57", "tiffanynguyen"], ["6a5087cca3b0a93e0cdc3a85", "inesmoreau"],
	["6a5087cea3b0a93e0cdc3ab3", "leoschultz"], ["6a5087d1a3b0a93e0cdc3ae1", "dariakuznetsova"],
	["6a5087d3a3b0a93e0cdc3b0f", "lachlanscott"], ["6a5087d6a3b0a93e0cdc3b3d", "lunareyes"],
	["6a5087d8a3b0a93e0cdc3b6b", "emmalarsson"], ["6a5087dba3b0a93e0cdc3b99", "natashapetrenko"],
	["", "marcuschen"], ["", "elenavasquez"], ["", "jamesokafor"], ["", "ariakim"], ["", "danieltorres"],
	["", "oliviapark"], ["", "priyasharma"],
]

class Face:
	var persona_key := ""
	var handle := ""
	var image: Image
	var png := PackedByteArray()
	var _crisp: Texture2D
	var _key := ""

	func crisp(_l0 := 0.0, glass := Color.WHITE) -> Texture2D:
		var _l1 := "%.3f|%s" % [_l0, glass.to_html(false)]
		if (_crisp == null or _l1 != _key) and image != null:
			var _l2 := TygaZenCrowdLayout.crisp(image)
			if _l2 != null:
				if _l0 > 0.0:
					for _l3 in _l2.get_height():
						for _l4 in _l2.get_width():
							var _l5 := _l2.get_pixel(_l4, _l3)
							if _l5.a > 0.0:
								_l2.set_pixel(_l4, _l3, Color(lerpf(_l5.r, glass.r, _l0), lerpf(_l5.g, glass.g, _l0), lerpf(_l5.b, glass.b, _l0), _l5.a))
				_crisp = ImageTexture.create_from_image(_l2)
				_key = _l1
		return _crisp

var faces: Array = []
var tiles: Array = []
var laid_for := Vector2(-1, -1)
var _size_at := Vector2(-1, -1)
var crowd_count := 1.0
var crowd_dim := 0.25
var reduced := false
var started_ms := -1.0
var clock: Callable = Callable()
var glass_tint := 0.0
var glass_color := Color.WHITE
var _pop_from := Vector2.ZERO
var _edge := Vector2.ZERO
var _edge_vertical := true

func _init() -> void:
	name = NAME
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_anchors_preset(Control.PRESET_FULL_RECT)
	resized.connect(fit)

func now_ms() -> float:
	return float(clock.call()) if clock.is_valid() else Time.get_ticks_msec()

func use(_l0: float, _l1: float, _l2: bool) -> void:
	var _l3 := not is_equal_approx(_l0, crowd_count)
	crowd_count = _l0
	crowd_dim = _l1
	reduced = _l2
	if _l3:
		laid_for = Vector2(-1, -1)
	fit()
	queue_redraw()

func show_faces(_l0: Array) -> void:
	if _l0.is_empty():
		return
	faces = _l0.duplicate()
	laid_for = Vector2(-1, -1)
	fit()

func glass(_l0: float, _l1: Color) -> void:
	if is_equal_approx(_l0, glass_tint) and _l1.is_equal_approx(glass_color):
		return
	glass_tint = _l0
	glass_color = _l1
	queue_redraw()

func pop_from(_l0: Vector2) -> void:
	if _l0 == _pop_from:
		return
	_pop_from = _l0
	laid_for = Vector2(-1, -1)
	fit()

func edge(_l0: float, _l1: bool) -> void:
	var _l2 := Vector2(_l0, 1.0)
	if _l2 == _edge and _l1 == _edge_vertical:
		return
	_edge = _l2
	_edge_vertical = _l1
	laid_for = Vector2(-1, -1)
	fit()

func fit() -> void:
	var _l0 := Vector2(round(size.x), round(size.y))
	if _l0.x < 1.0 or _l0.y < 1.0 or _l0 == laid_for:
		return
	var _l1 := _l0 != _size_at
	laid_for = _l0
	_size_at = _l0
	tiles = [] if crowd_count <= 0.0 else TygaZenCrowdLayout.layout(_l0.x, _l0.y, faces.size(), crowd_count, true, _edge, _edge_vertical)
	if not tiles.is_empty():
		TygaZenCrowdLayout.order_from(tiles, _pop_from)
	if _l1 or started_ms < 0.0:
		started_ms = now_ms()
	queue_redraw()

func settled() -> bool:
	return reduced or (started_ms >= 0.0 and now_ms() - started_ms >= TygaZenCrowdLayout.pop_settled_ms(tiles))

func shown_at(_l0: float) -> Array:
	var _l1 := []
	for _l2 in tiles.size():
		if reduced or TygaZenCrowdLayout.pop_scale(_l0 - tiles[_l2].born) > 0.0:
			_l1.append(_l2)
	return _l1

func _process(_l0: float) -> void:
	if not settled():
		queue_redraw()

func _draw() -> void:
	if faces.is_empty() or tiles.is_empty() or started_ms < 0.0:
		return
	var _l0 := 1.0 - clampf(crowd_dim, 0.0, 1.0)
	if _l0 <= 0.0:
		return
	var _l1 := now_ms() - started_ms
	var _l2 := Color(_l0, _l0, _l0, 1.0)
	for _l3 in tiles:
		var _l4 := 1.0 if reduced else TygaZenCrowdLayout.pop_scale(_l1 - _l3.born)
		if _l4 <= 0.0:
			continue
		var _l5: Texture2D = faces[_l3.face % faces.size()].crisp(glass_tint, glass_color)
		if _l5 == null:
			continue
		var _l6: float = _l3.size * 0.5 * _l4
		var _l7 := Vector2(_l3.x + _l3.size * 0.5, _l3.y + _l3.size * 0.5)
		draw_texture_rect(_l5, Rect2(_l7 - Vector2(_l6, _l6), Vector2(_l6, _l6) * 2.0), false, _l2)

static var _bundled: Array = []

static func bundled() -> Array:
	if not _bundled.is_empty():
		return _bundled
	for _l0 in BUNDLED_ROWS.size():
		var _l1 := "res://addons/tygazen/crowd/face%d.png" % _l0
		var _l2: Image = null
		if ResourceLoader.exists(_l1):
			var _l3 = load(_l1)
			if _l3 is Texture2D:
				_l2 = _l3.get_image()
		if _l2 == null:
			_l2 = Image.load_from_file(ProjectSettings.globalize_path(_l1))
		if _l2 != null and not _l2.is_empty():
			var f := Face.new()
			f.persona_key = BUNDLED_ROWS[_l0][0]
			f.handle = BUNDLED_ROWS[_l0][1]
			f.image = _l2
			_bundled.append(f)
	return _bundled

static func allowed(f: Face, _l0: String, _l1: String, _l2: Array) -> bool:
	if f == null or f.image == null:
		return false
	if not f.persona_key.is_empty() and (f.persona_key == _l0 or _l2.has(f.persona_key)):
		return false
	if not _l1.is_empty() and f.handle.to_lower() == _l1.to_lower():
		return false
	return true

static func initial(_l0: String, _l1: String, _l2: String, _l3: Array = []) -> Array:
	var _l4 := load_cache(_l0).filter(func(f): return allowed(f, _l1, _l2, _l3))
	if _l4.size() >= MIN_FACES:
		return _l4
	return bundled().filter(func(f): return allowed(f, _l1, _l2, _l3))

static func _pref(_l0: String) -> String:
	return "tygazen.crowd.v1." + (_l0 if not _l0.is_empty() else "_")

static func clear_cache(_l0: String) -> void:
	var _l1 := ConfigFile.new()
	if _l1.load(CACHE_FILE) == OK and _l1.has_section_key("prefs", _pref(_l0)):
		_l1.erase_section_key("prefs", _pref(_l0))
		_l1.save(CACHE_FILE)

static func load_cache(_l0: String) -> Array:
	var _l1 := []
	var _l2 := ConfigFile.new()
	if _l2.load(CACHE_FILE) != OK:
		return _l1
	var _l3 := str(_l2.get_value("prefs", _pref(_l0), ""))
	if _l3.is_empty():
		return _l1
	var _l4 = JSON.parse_string(_l3)
	if not _l4 is Dictionary or not _l4.get("keys") is Array:
		return _l1
	var _l5: Array = _l4.get("handles", []) if _l4.get("handles") is Array else []
	for _l6 in _l4["keys"].size():
		var _l7 := str(_l4["keys"][_l6])
		var _l8 := CACHE_DIR + "/" + _l7 + ".png"
		if not FileAccess.file_exists(_l8):
			continue
		var _l9 := Image.new()
		if _l9.load_png_from_buffer(FileAccess.get_file_as_bytes(_l8)) != OK:
			continue
		var f := Face.new()
		f.persona_key = _l7
		f.handle = str(_l5[_l6]) if _l6 < _l5.size() else ""
		f.image = _l9
		_l1.append(f)
	return _l1

static func save_cache(_l0: String, _l1: Array) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(CACHE_DIR))
	var _l2 := []
	var _l3 := []
	for f in _l1:
		if f.png.is_empty() or f.persona_key.is_empty():
			continue
		var _l4 := FileAccess.open(CACHE_DIR + "/" + f.persona_key + ".png", FileAccess.WRITE)
		if _l4 == null:
			continue
		_l4.store_buffer(f.png)
		_l4.close()
		_l2.append(f.persona_key)
		_l3.append(f.handle)
	if _l2.is_empty():
		return
	var _l5 := ConfigFile.new()
	_l5.load(CACHE_FILE)
	_l5.set_value("prefs", _pref(_l0), JSON.stringify({"day": Time.get_datetime_string_from_system(true).substr(0, 10),
		"keys": _l2, "handles": _l3}))
	_l5.save(CACHE_FILE)

static func fresh(_l0: Node, _l1: TygaZenRoster, _l2: String, _l3: String, _l4: String,
		blocked: Array = []) -> Array:
	if _l1 == null or _l0 == null or not _l0.is_inside_tree():
		return []
	var _l5: Dictionary = await _l1.pick(PICK_COUNT, _l3, blocked)
	if not _l5.get("ok", false) or (_l5.get("faces", []) as Array).is_empty():
		return []
	var _l6 := []
	for _l7 in _l5["faces"]:
		var _l8 := HTTPRequest.new()
		_l0.add_child(_l8)
		if _l8.request(str(_l7["face"])) != OK:
			_l8.queue_free()
			continue
		var _l9: Array = await TygaZenExit.request(_l8)
		_l8.queue_free()
		if _l9[0] != HTTPRequest.RESULT_SUCCESS or _l9[1] != 200:
			continue
		var _l10 := Image.new()
		if _l10.load_png_from_buffer(_l9[3]) != OK:
			continue
		var f := Face.new()
		f.persona_key = str(_l7["personaKey"])
		f.handle = str(_l7["handle"])
		f.image = _l10
		f.png = _l9[3]
		if allowed(f, _l3, _l4, blocked):
			_l6.append(f)
	if _l6.size() < MIN_FACES:
		return []
	save_cache(_l2, _l6)
	return _l6

class_name TygaZenNav
extends Node

enum Intent { UP, DOWN, LEFT, RIGHT, ACTIVATE, BACK, PRIMARY }
enum Move { NEXT, PREV, LEFT, RIGHT, UP, DOWN }

const PRIMARY_META := &"tz_nav_primary"
const FIRST_META := &"tz_nav_first"
const ITEM_META := &"tz_nav_item"
const SKIP_META := &"tz_nav_skip"
const RING_PARENT_META := &"tz_nav_ring_parent"
const ACTIVATE_META := &"tz_nav_activate"
const KIND_META := &"tz_nav_kind"
const MAX_META := &"tz_nav_max"
const OWN_SCROLL_META := &"tz_nav_own_scroll"
const PAD_SLOT_META := &"tz_nav_pad_slot"
const NODE_NAME := "TygaZenNav"
const RING_NAME := "tz-nav-ring"
const PAD_KEYBOARD_NAME := "tz-nav-pad-keyboard"
const PAD_KEYS_NAME := "tz-nav-pad-keys"
const RING_WIDTH := 3.0
const RING_GAP := 2.0
const STICK_DEADZONE := 0.5
const REPEAT_MS := 180.0
const KEYBOARD := "keyboard"
const SOUTH := JOY_BUTTON_A
const EAST := JOY_BUTTON_B
const START := JOY_BUTTON_START
const DEL := "del"
const DONE := "done"
const PAD_NUMERIC := [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], [DEL, "0", DONE]]
const PAD_TEXT := [["a", "b", "c", "d", "e", "f"], ["g", "h", "i", "j", "k", "l"], ["m", "n", "o", "p", "q", "r"],
	["s", "t", "u", "v", "w", "x"], ["y", "z", "@", ".", "_", "-"], ["1", "2", "3", "4", "5", "6"],
	["7", "8", "9", "0", DEL, DONE]]
const PAD_TEXT_WIDE := [["a", "b", "c", "d", "e", "f", "g", "h", "i", "j"], ["k", "l", "m", "n", "o", "p", "q", "r", "s", "t"],
	["u", "v", "w", "x", "y", "z", "@", ".", "_", "-"], ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"], [DEL, DONE]]
const SPACE := "space"
const PAD_CALLSIGN := [["a", "b", "c", "d", "e", "f"], ["g", "h", "i", "j", "k", "l"], ["m", "n", "o", "p", "q", "r"],
	["s", "t", "u", "v", "w", "x"], ["y", "z", "@", ".", "_", "-"], ["1", "2", "3", "4", "5", "6"],
	["7", "8", "9", "0", DEL, DONE], [SPACE]]
const PAD_CALLSIGN_WIDE := [["a", "b", "c", "d", "e", "f", "g", "h", "i", "j"], ["k", "l", "m", "n", "o", "p", "q", "r", "s", "t"],
	["u", "v", "w", "x", "y", "z", "@", ".", "_", "-"], ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"], [DEL, DONE],
	[SPACE]]
const PAD_WIDE_FROM := 500.0
const KEYBOARD_LABEL := "Keyboard"
const DEL_LABEL := "Delete"
const DONE_LABEL := "Done"
const SPACE_LABEL := "Space"
const MIN_HIT := 44.0

signal pad_keyboard_changed(open: bool)

var mode := ""
var ring: Panel
var ring_color_now := Color(0, 0, 0, 0)

var root: Node
var _o: Dictionary = {}
var _primary: Callable = Callable()
var _cancel: Callable = Callable()
var device: Variant = null
var _cur: Variant = null
var _has_cur := false
var _following := false
var _restoring := false
var _activated_frame := -100
var _cur_had_focus := false
var _cur_index := -1
var _memo: Dictionary = {}
var _layers: Array = []
var _step: Variant = null
var _want_first := false
var _want_first_tries := 0
var _want_index := false
var _want_tries := 0
var _prefer: Callable = Callable()
var _pointer_inside := false
var _esc_frame := -1
var _pad_kb: Control = null
var _pad_field: Control = null
var _pad_kind := "text"
var _pad_host: Control = null
var _pad_reveal := 0
var _pad_grown: Array = []
var _pad_undo: Callable = Callable()
var _pad_veiled: Dictionary = {}
var _clock := 0.0

static func attach(_l0: Node, primary: Variant = null, _l1: Callable = Callable(), _l2: Variant = null,
		options: Dictionary = {}) -> TygaZenNav:
	var _l3 := of(_l0)
	if _l3 != null:
		_l3.detach()
	var _l4 := TygaZenNav.new()
	_l4.name = NODE_NAME
	_l4.root = _l0
	_l4._o = options
	_l4.device = _l2
	_l4._cancel = _l1
	if primary is Callable:
		_l4._primary = primary
	elif primary is Control:
		mark_primary(primary)
	_l4.ring_color_now = options["ring"] if options.get("ring") is Color else \
		ring_color(options.get("theme"), options.get("surfaces", []))
	if options.has("step_key") and (options["step_key"] as Callable).is_valid():
		_l4._step = options["step_key"].call()
	_l4._want_first = options.get("autofocus", true)
	_l4.process_mode = Node.PROCESS_MODE_ALWAYS
	_l0.add_child(_l4, false, Node.INTERNAL_MODE_BACK)
	_l4.ring = Panel.new()
	_l4.ring.name = RING_NAME
	_l4.ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l4.ring.visible = false
	var _l5 := StyleBoxFlat.new()
	_l5.draw_center = false
	_l5.border_color = _l4.ring_color_now
	_l5.anti_aliasing = true
	_l4.ring.add_theme_stylebox_override("panel", _l5)
	if _l0 is Control:
		_l4.ring.top_level = true
	_l0.add_child(_l4.ring, false, Node.INTERNAL_MODE_BACK)
	return _l4

static func of(_l0: Node) -> TygaZenNav:
	if _l0 == null:
		return null
	for _l1 in _l0.get_children(true):
		if _l1 is TygaZenNav and not _l1.is_queued_for_deletion():
			return _l1
	return null

func detach() -> void:
	close_pad_keyboard()
	if ring != null and is_instance_valid(ring):
		ring.queue_free()
	ring = null
	if is_inside_tree():
		get_parent().remove_child(self)
	queue_free()

static func mark_primary(_l0: Control) -> Control:
	_l0.set_meta(PRIMARY_META, true)
	return _l0

static func mark_first(_l0: Control) -> Control:
	_l0.set_meta(FIRST_META, true)
	return _l0

static func mark_item(_l0: Control, activate: Callable = Callable()) -> Control:
	_l0.set_meta(ITEM_META, true)
	if activate.is_valid():
		_l0.set_meta(ACTIVATE_META, activate)
	return _l0

static func mark_skip(_l0: Control) -> Control:
	_l0.set_meta(SKIP_META, true)
	return _l0

static func mark_ring_parent(_l0: Control) -> Control:
	_l0.set_meta(RING_PARENT_META, true)
	return _l0

static func mark_pad_column(_l0: Control) -> Control:
	_l0.set_meta(PAD_SLOT_META, true)
	return _l0

static func pad(_l0: int, _l1 := "") -> Dictionary:
	return {"device": _l0, "name": _l1 if _l1 != "" else "pad %d" % _l0, "connected": true,
		"buttons": {}, "x": 0.0, "y": 0.0}

static func allowed(_l0: Dictionary, _l1: Variant) -> bool:
	if _l0.is_empty() or not _l0.get("connected", true):
		return false
	if _l1 == null:
		return true
	if _l1 is String or _l1 is StringName:
		return str(_l1) != KEYBOARD and str(_l0.get("name", "")) == str(_l1)
	if _l1 is int:
		return int(_l0.get("device", -1)) == _l1
	if _l1 is Dictionary:
		return int(_l0.get("device", -1)) == int(_l1.get("device", -2))
	return false

static func _held(_l0: Dictionary, _l1: int) -> bool:
	return bool((_l0.get("buttons", {}) as Dictionary).get(_l1, false))

static func direction(_l0: Dictionary) -> int:
	if _held(_l0, JOY_BUTTON_DPAD_UP):
		return Intent.UP
	if _held(_l0, JOY_BUTTON_DPAD_DOWN):
		return Intent.DOWN
	if _held(_l0, JOY_BUTTON_DPAD_LEFT):
		return Intent.LEFT
	if _held(_l0, JOY_BUTTON_DPAD_RIGHT):
		return Intent.RIGHT
	var _l1 := float(_l0.get("x", 0.0))
	var _l2 := float(_l0.get("y", 0.0))
	if maxf(absf(_l1), absf(_l2)) < STICK_DEADZONE:
		return -1
	if absf(_l1) >= absf(_l2):
		return Intent.RIGHT if _l1 > 0 else Intent.LEFT
	return Intent.DOWN if _l2 > 0 else Intent.UP

static func intents(_l0: Array, _l1: Variant, _l2: float, _l3: Dictionary) -> Array:
	var _l4: Array = []
	var _l5 := {}
	for p: Dictionary in _l0:
		if not allowed(p, _l1):
			continue
		var key := int(p.get("device", -1))
		_l5[key] = true
		if not _l3.has(key):
			_l3[key] = {"buttons": {}, "dir": -1, "next": 0.0}
		var _l6: Dictionary = _l3[key]
		for _l7 in [[SOUTH, Intent.ACTIVATE], [EAST, Intent.BACK], [START, Intent.PRIMARY]]:
			var _l8 := _held(p, _l7[0])
			if _l8 and not bool(_l6["buttons"].get(_l7[0], false)):
				_l4.append(_l7[1])
			_l6["buttons"][_l7[0]] = _l8
		var _l9 := direction(p)
		if _l9 < 0:
			_l6["dir"] = -1
			continue
		if _l9 != int(_l6["dir"]):
			_l6["dir"] = _l9
			_l6["next"] = _l2 + REPEAT_MS
			_l4.append(_l9)
		elif _l2 >= float(_l6["next"]):
			_l6["next"] = float(_l6["next"]) + REPEAT_MS
			if float(_l6["next"]) < _l2:
				_l6["next"] = _l2 + REPEAT_MS
			_l4.append(_l9)
	for _l10 in _l3.keys():
		if not _l5.has(_l10):
			_l3.erase(_l10)
	return _l4

static func read_pads() -> Array:
	var _l0: Array = []
	for _l1 in Input.get_connected_joypads():
		var _l2 := pad(_l1, Input.get_joy_name(_l1))
		var _l3: Dictionary = _l2["buttons"]
		for _l4 in [SOUTH, EAST, START, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]:
			_l3[_l4] = Input.is_joy_button_pressed(_l1, _l4)
		_l2["x"] = Input.get_joy_axis(_l1, JOY_AXIS_LEFT_X)
		_l2["y"] = Input.get_joy_axis(_l1, JOY_AXIS_LEFT_Y)
		_l0.append(_l2)
	return _l0

static func _mid(_l0: Rect2) -> Vector2:
	return _l0.position + _l0.size / 2.0

static func order_by_rows(items: Array) -> Array:
	var _l0: Array = []
	for _l1 in items:
		if _l1 != null and ((_l1["rect"] as Rect2).size.x > 0 or (_l1["rect"] as Rect2).size.y > 0):
			_l0.append(_l1)
	_l0.sort_custom(func(a, _l2) -> bool:
		var _l3: Rect2 = a["rect"]
		var _l4: Rect2 = _l2["rect"]
		return _l3.position.y < _l4.position.y if _l3.position.y != _l4.position.y else _l3.position.x < _l4.position.x)
	var _l5: Array = []
	for _l1 in _l0:
		var _l6: Rect2 = _l1["rect"]
		var _l7 := _mid(_l6).y
		var _l8 := -1
		for _l9 in _l5.size():
			if _l7 >= _l5[_l9][0] and _l7 <= _l5[_l9][1]:
				_l8 = _l9
				break
		if _l8 >= 0:
			_l5[_l8][2].append(_l1)
		else:
			_l5.append([_l6.position.y, _l6.end.y, [_l1]])
	_l5.sort_custom(func(a, _l2) -> bool: return a[0] < _l2[0])
	var _l10: Array = []
	for _l11 in _l5.size():
		var _l12: Array = _l5[_l11][2]
		_l12.sort_custom(func(a, _l2) -> bool: return (a["rect"] as Rect2).position.x < (_l2["rect"] as Rect2).position.x)
		for _l1 in _l12:
			_l1["row"] = _l11
			_l10.append(_l1)
	return _l10

static func move_from(_l0: Array, _l1: int, _l2: int) -> int:
	if _l0.is_empty():
		return -1
	if _l1 < 0 or _l1 >= _l0.size():
		return _l0.size() - 1 if _l2 == Move.PREV or _l2 == Move.UP else 0
	if _l2 == Move.NEXT:
		return (_l1 + 1) % _l0.size()
	if _l2 == Move.PREV:
		return (_l1 - 1 + _l0.size()) % _l0.size()
	var _l3 := int(_l0[_l1]["row"])
	if _l2 == Move.LEFT or _l2 == Move.RIGHT:
		var _l4: Array = []
		for _l5 in _l0.size():
			if int(_l0[_l5]["row"]) == _l3:
				_l4.append(_l5)
		var _l6 := _l4.find(_l1) + (1 if _l2 == Move.RIGHT else -1)
		return _l4[_l6] if _l6 >= 0 and _l6 < _l4.size() else _l1
	var _l7 := int(_l0[_l0.size() - 1]["row"])
	if _l7 == 0:
		return _l1
	var _l8 := (0 if _l3 >= _l7 else _l3 + 1) if _l2 == Move.DOWN else (_l7 if _l3 <= 0 else _l3 - 1)
	var _l9 := _mid(_l0[_l1]["rect"]).x
	var _l10 := -1
	var _l11 := INF
	for _l5 in _l0.size():
		if int(_l0[_l5]["row"]) != _l8:
			continue
		var _l12 := absf(_mid(_l0[_l5]["rect"]).x - _l9)
		if _l12 < _l11:
			_l10 = _l5
			_l11 = _l12
	return _l10 if _l10 >= 0 else _l1

static func ring_color(_l0: TygaZenTheme, _l1: Array = []) -> Color:
	var _l2 := Color("e30f2e")
	if _l0 != null:
		_l2 = _l0.focus_ring if _l0.focus_ring.a > 0.0 else _l0.accent
	_l2.a = 1.0
	var _l3: Array = _l1 if not _l1.is_empty() else ([_l0.panel] if _l0 != null else [])
	return TygaZenTheme.readable(_l2, 3.0, _l3)

static func number(_l0: int) -> int:
	if _l0 >= KEY_1 and _l0 <= KEY_9:
		return _l0 - KEY_0
	if _l0 >= KEY_KP_1 and _l0 <= KEY_KP_9:
		return _l0 - KEY_KP_0
	return 0

static func pad_types(_l0: String, key: String) -> bool:
	if key == SPACE or key == " ":
		return _l0 == "callsign"
	if key.length() != 1:
		return false
	var _l1 := key.unicode_at(0)
	var _l2 := _l1 >= 48 and _l1 <= 57
	if _l0 == "numeric":
		return _l2
	return _l2 or (_l1 >= 97 and _l1 <= 122) or key in ["@", ".", "_", "-"]

static func pad_apply(_l0: String, key: String, _l1 := "text", _l2 := 254) -> String:
	if key == DEL:
		return _l0.substr(0, _l0.length() - 1) if _l0.length() > 0 else _l0
	if key == DONE or not pad_types(_l1, key):
		return _l0
	return _l0 if _l0.length() >= _l2 else _l0 + (" " if key == SPACE else key)

static func pad_rows(_l0: String, _l1: float) -> Array:
	if _l0 == "numeric":
		return PAD_NUMERIC
	if _l0 == "callsign":
		return PAD_CALLSIGN_WIDE if _l1 >= PAD_WIDE_FROM else PAD_CALLSIGN
	return PAD_TEXT_WIDE if _l1 >= PAD_WIDE_FROM else PAD_TEXT

static func focusable(_l0: Variant) -> bool:
	if not (_l0 is Control) or not is_instance_valid(_l0):
		return false
	var _l1 := _l0 as Control
	if not _l1.is_inside_tree() or not _l1.is_visible_in_tree() or _l1.has_meta(SKIP_META):
		return false
	var _l2 := _l1.has_meta(ITEM_META)
	if not _l2:
		if _l1 is BaseButton:
			if (_l1 as BaseButton).disabled or _l1.mouse_filter == Control.MOUSE_FILTER_IGNORE:
				return false
		elif _l1 is LineEdit:
			if not (_l1 as LineEdit).editable or _l1.mouse_filter == Control.MOUSE_FILTER_IGNORE:
				return false
		elif _l1 is TextEdit:
			if not (_l1 as TextEdit).editable:
				return false
		else:
			return false
	return _l1.size.x > 0.0 or _l1.size.y > 0.0

static func is_text(_l0: Variant) -> bool:
	return _l0 is LineEdit or _l0 is TextEdit

func _scope() -> Node:
	if not _layers.is_empty() and _layers[-1].get("scope") != null and is_instance_valid(_layers[-1]["scope"]):
		return _layers[-1]["scope"]
	return root

func _collect(_l0: Node, _l1: Array) -> void:
	for _l2 in _l0.get_children():
		if _l2 == ring or _l2 == self or (_l2 == _pad_kb and _scope() != _pad_kb):
			continue
		if _l2 is CanvasItem and not (_l2 as CanvasItem).visible:
			continue
		if _l2 is CanvasLayer and not (_l2 as CanvasLayer).visible:
			continue
		if _l2.has_meta(SKIP_META):
			continue
		if focusable(_l2):
			_l1.append(_l2)
			if not (_l2 as Control).has_meta(ITEM_META):
				continue
		_collect(_l2, _l1)

func _rect(_l0: Control) -> Rect2:
	var _l1 := _l0.get_global_transform()
	return Rect2(_l1.origin, _l0.size * _l1.get_scale())

func items() -> Array:
	var _l0: Array = []
	_collect(_scope(), _l0)
	var _l1: Array = []
	if _layers.is_empty() and _o.get("items") is Callable and (_o["items"] as Callable).is_valid():
		for _l2 in _o["items"].call():
			_l1.append({"el": null, "key": str(_l2["key"]), "rect": _l2["rect"], "activate": _l2.get("activate", Callable())})
	return _grouped(_l0, null, _l1)

func _grouped(_l0: Array, _l1: ScrollContainer, _l2: Array) -> Array:
	var _l3 := {}
	var _l4: Array = _l2.duplicate()
	var _l5 := Vector2.ZERO
	if _l1 != null:
		_l5 = Vector2(_l1.scroll_horizontal, _l1.scroll_vertical) * _l1.get_global_transform().get_scale()
	for el: Control in _l0:
		var _l6: ScrollContainer = null
		var _l7 := el.get_parent()
		while _l7 != null and _l7 != _l1 and _l7 != root:
			if _l7 is ScrollContainer:
				_l6 = _l7
			_l7 = _l7.get_parent()
		if _l6 == null:
			var _l8 := _rect(el)
			_l8.position += _l5
			_l4.append({"el": el, "key": "", "rect": _l8})
			continue
		if not _l3.has(_l6):
			_l3[_l6] = []
			var _l9 := _rect(_l6)
			_l9.position += _l5
			_l4.append({"el": _l6, "key": "", "rect": _l9, "group": true})
		_l3[_l6].append(el)
	var _l10: Array = []
	var _l11 := 0
	var _l12 := -1
	var current := 0
	for _l13 in order_by_rows(_l4):
		if _l13.get("group", false):
			var _l14 := _grouped(_l3[_l13["el"]], _l13["el"], [])
			var _l15 := {}
			for _l16 in _l14:
				if not _l15.has(_l16["row"]):
					_l15[_l16["row"]] = _l11
					_l11 += 1
				_l16["row"] = _l15[_l16["row"]]
				_l10.append(_l16)
			_l12 = -1
			continue
		if int(_l13["row"]) != _l12:
			current = _l11
			_l11 += 1
			_l12 = int(_l13["row"])
		_l13["row"] = current
		_l10.append(_l13)
	return _l10

func order() -> Array:
	var _l0: Array = []
	for _l1 in items():
		_l0.append(_l1["el"] if _l1["el"] != null else _l1["key"])
	return _l0

func _index_of(_l0: Array, _l1: Variant) -> int:
	if _l1 == null:
		return -1
	for _l2 in _l0.size():
		var _l3: Dictionary = _l0[_l2]
		if (_l1 is String and _l3["el"] == null and _l3["key"] == _l1) or (not (_l1 is String) and _l3["el"] == _l1):
			return _l2
	return -1

func _inside(_l0: Variant) -> bool:
	if _l0 is String:
		return true
	if not (_l0 is Node) or not is_instance_valid(_l0):
		return false
	return root.is_ancestor_of(_l0) or _l0 == root

func _valid(_l0: Variant) -> bool:
	if _l0 is String:
		return _virtual_rect(_l0).has_area()
	if typeof(_l0) != TYPE_OBJECT or not is_instance_valid(_l0):
		return false
	return _l0 is Control and _inside(_l0) and focusable(_l0)

func _virtual_rect(key: String) -> Rect2:
	if _o.get("items") is Callable and (_o["items"] as Callable).is_valid():
		for _l0 in _o["items"].call():
			if str(_l0["key"]) == key:
				return _l0["rect"]
	return Rect2()

func current() -> Variant:
	if _has_cur and not _valid(_cur) and not _following:
		_following = true
		_follow()
		_following = false
	return _cur if _has_cur and _valid(_cur) else null

func _touch() -> bool:
	if _o.get("touch") is Callable:
		return bool(_o["touch"].call())
	return TygaZenSoftKeyboard.touch() or TygaZenDevice.mobile()

func focus(_l0: Variant) -> Variant:
	if _l0 == null:
		return null
	_cur = _l0
	_has_cur = true
	_want_index = false
	var _l1 := items()
	_cur_index = _index_of(_l1, _l0)
	if _l0 is Control:
		var _l2 := _l0 as Control
		var _l3 := _l2.get_viewport().gui_get_focus_owner() if _l2.is_inside_tree() else null
		if is_text(_l2):
			if mode == "key" or (mode == "" and not _touch() and (not _restoring or _cur_had_focus)):
				if _l2.focus_mode != Control.FOCUS_NONE and not _l2.has_focus():
					_l2.grab_focus()
				if _l2 is LineEdit and not (_l2 as LineEdit).is_editing():
					(_l2 as LineEdit).edit()
		elif _l3 != null and _l3 != _l2 and _inside(_l3) and is_text(_l3):
			if not (_restoring and mode == ""):
				_l3.release_focus()
		if mode != "":
			var _l4 := _l2.get_parent()
			while _l4 != null and _l4 != root:
				if _l4 is ScrollContainer:
					_reveal(_l4 as ScrollContainer, _l2)
				_l4 = _l4.get_parent()
	if _o.get("on_focus") is Callable and (_o["on_focus"] as Callable).is_valid():
		_o["on_focus"].call(_l0)
	_place_ring()
	return _l0

static func _reveal(_l0: ScrollContainer, _l1: Control) -> void:
	var _l2 := _l0.get_global_transform().get_scale()
	var pad := RING_GAP + RING_WIDTH + 1.0
	var _l3 := Rect2(_l0.get_global_transform().origin, _l0.size * _l2)
	var _l4 := _l1.get_global_transform()
	var _l5 := Rect2(_l4.origin, _l1.size * _l4.get_scale())
	var _l6 := 0.0
	if _l5.size.y + 2.0 * pad * _l2.y > _l3.size.y or _l5.position.y - pad * _l2.y < _l3.position.y:
		_l6 = _l5.position.y - pad * _l2.y - _l3.position.y
	elif _l5.end.y + pad * _l2.y > _l3.end.y:
		_l6 = _l5.end.y + pad * _l2.y - _l3.end.y
	var _l7 := 0.0
	if _l5.size.x + 2.0 * pad * _l2.x > _l3.size.x or _l5.position.x - pad * _l2.x < _l3.position.x:
		_l7 = _l5.position.x - pad * _l2.x - _l3.position.x
	elif _l5.end.x + pad * _l2.x > _l3.end.x:
		_l7 = _l5.end.x + pad * _l2.x - _l3.end.x
	if absf(_l6) >= 0.5 and _l0.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		_l0.scroll_vertical = maxi(0, _l0.scroll_vertical + roundi(_l6 / _l2.y))
	if absf(_l7) >= 0.5 and _l0.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		_l0.scroll_horizontal = maxi(0, _l0.scroll_horizontal + roundi(_l7 / _l2.x))

func _adopt_focus_owner() -> void:
	if not (root is Node) or not (root as Node).is_inside_tree():
		return
	var _l0 := (root as Node).get_viewport().gui_get_focus_owner()
	if _l0 == null or _l0 == current() or not _inside(_l0) or not focusable(_l0):
		return
	for _l1 in items():
		if _l1["el"] == _l0:
			_cur = _l0
			_has_cur = true
			return

func drop_focus() -> void:
	if _o.get("step_key") is Callable and (_o["step_key"] as Callable).is_valid():
		_step = _o["step_key"].call()
	_want_first = false
	_want_index = false
	_prefer = Callable()
	_cur = null
	_has_cur = false
	_cur_had_focus = false
	if root is Node and (root as Node).is_inside_tree():
		var _l0 := (root as Node).get_viewport().gui_get_focus_owner()
		if _l0 != null and _inside(_l0):
			_l0.release_focus()
	_place_ring()

func activated_within(_l0 := 2) -> bool:
	return Engine.get_process_frames() - _activated_frame <= _l0

func move(_l0: int) -> Variant:
	var _l1 := items()
	if _l1.is_empty():
		return null
	var _l2 := _index_of(_l1, current())
	var _l3 := move_from(_l1, _l2, _l0)
	if _l3 < 0:
		return null
	var _l4: Dictionary = _l1[_l3]
	return focus(_l4["el"] if _l4["el"] != null else _l4["key"])

func focus_first() -> Variant:
	var _l0 := items()
	if _l0.is_empty():
		return null
	var _l1 := not (mode == "" and _touch())
	if _l1:
		for _l2 in _l0:
			if _l2["el"] != null and (_l2["el"] as Control).has_meta(FIRST_META):
				return focus(_l2["el"])
	for _l2 in _l0:
		if _l2["el"] != null and (_l2["el"] as Control).has_meta(PRIMARY_META):
			return focus(_l2["el"])
	for _l2 in _l0:
		if _l1 or not is_text(_l2["el"]):
			return focus(_l2["el"] if _l2["el"] != null else _l2["key"])
	return null

func focus_first_laid_out(_l0: Callable = Callable()) -> void:
	_want_first = true
	_want_first_tries = 0
	_prefer = _l0

func back() -> void:
	if not _layers.is_empty() and (_layers[-1].get("back", Callable()) as Callable).is_valid():
		_layers[-1]["back"].call()
		return
	if _cancel.is_valid():
		_cancel.call()

func primary() -> void:
	if not _layers.is_empty() and (_layers[-1].get("primary", Callable()) as Callable).is_valid():
		_layers[-1]["primary"].call()
		return
	if _primary.is_valid():
		_primary.call()
		return
	var _l0 := find_primary()
	if _l0 != null:
		activate(_l0, "key")

func find_primary() -> Control:
	var _l0: Array = []
	_collect(root, _l0)
	for c: Control in _l0:
		if c.has_meta(PRIMARY_META):
			return c
	return null

func activate(_l0: Variant, _l1: String) -> void:
	if _l0 == null:
		return
	_activated_frame = Engine.get_process_frames()
	var _l2 := items()
	var _l3 := _index_of(_l2, _l0)
	if _l3 >= 0:
		_cur_index = _l3
	if _l0 is String:
		if _l3 >= 0 and (_l2[_l3]["activate"] as Callable).is_valid():
			_l2[_l3]["activate"].call()
		return
	if not (_l0 is Control) or not is_instance_valid(_l0):
		return
	var _l4 := _l0 as Control
	if is_text(_l4):
		if _o.get("on_field") is Callable and (_o["on_field"] as Callable).is_valid():
			_o["on_field"].call(_l4, _l1)
		elif _l1 == "pad":
			open_pad_keyboard(_l4)
		else:
			if _l4.focus_mode != Control.FOCUS_NONE:
				_l4.grab_focus()
			if _l4 is LineEdit:
				(_l4 as LineEdit).edit()
		return
	if _l4.has_meta(ACTIVATE_META) and (_l4.get_meta(ACTIVATE_META) as Callable).is_valid():
		_l4.get_meta(ACTIVATE_META).call()
		return
	if _l4 is BaseButton:
		var _l5 := _l4 as BaseButton
		if _l5.disabled:
			return
		_l5.button_down.emit()
		if _l5.toggle_mode:
			_l5.button_pressed = not _l5.button_pressed
		_l5.pressed.emit()
		if is_instance_valid(_l5):
			_l5.button_up.emit()

func key(_l0: int, _l1 := false, _l2 := false) -> bool:
	var _l3 := _l0 in [KEY_TAB, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]
	var _l4 := _l3 or _l0 in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE]
	if _l2 and not _l3:
		return _l4 and _l0 != KEY_ESCAPE and _owns_keys()
	var _l5 := number(_l0)
	if _l5 > 0 and _layers.is_empty() and _o.get("on_number") is Callable:
		var _l6: Variant = current()
		if is_text(_l6) or (not _modal() and not _focus_inside()):
			return false
		if not bool(_o["on_number"].call(_l5)):
			return false
		set_mode("key")
		return true
	if not _l4:
		if _l0 != KEY_NONE and not _layers.is_empty() and (_layers[-1].get("on_type", Callable()) as Callable).is_valid():
			_layers[-1]["on_type"].call()
		return false
	if not _owns_keys():
		return false
	_adopt_focus_owner()
	var a: Variant = current()
	if a == null and _l0 != KEY_ESCAPE:
		set_mode("key")
		focus_first()
		return true
	var _l7 := is_text(a)
	match _l0:
		KEY_TAB:
			set_mode("key")
			move(Move.PREV if _l1 else Move.NEXT)
		KEY_UP:
			set_mode("key")
			move(Move.UP)
		KEY_DOWN:
			set_mode("key")
			move(Move.DOWN)
		KEY_LEFT, KEY_RIGHT:
			if _l7 and _layers.is_empty():
				return false
			set_mode("key")
			move(Move.LEFT if _l0 == KEY_LEFT else Move.RIGHT)
		KEY_ENTER, KEY_KP_ENTER:
			if a is TextEdit:
				return false
			if _touch() and a is LineEdit and (a as LineEdit).has_focus() \
					and not (a as LineEdit).text_submitted.get_connections().is_empty():
				return false
			set_mode("key")
			if _l7:
				if _o.get("on_enter") is Callable and (_o["on_enter"] as Callable).is_valid():
					_o["on_enter"].call(a)
				else:
					primary()
			else:
				activate(a, "key")
		KEY_SPACE:
			if _l7:
				return false
			set_mode("key")
			activate(a, "key")
		_:
			set_mode("key")
			if not _layers.is_empty() and (_layers[-1].get("escape", Callable()) as Callable).is_valid():
				_layers[-1]["escape"].call()
			else:
				back()
	return true

func _modal() -> bool:
	return bool(_o.get("modal", true))

func _focus_inside() -> bool:
	if _has_cur and _valid(_cur) and _pointer_inside:
		return true
	var _l0 := get_viewport()
	var _l1 := _l0.gui_get_focus_owner() if _l0 != null else null
	return _l1 != null and _inside(_l1)

func _owns_keys() -> bool:
	return _modal() or _focus_inside()

func _live() -> bool:
	if root == null or not is_instance_valid(root) or not root.is_inside_tree():
		return false
	if root is CanvasItem:
		return (root as CanvasItem).is_visible_in_tree()
	if root is CanvasLayer:
		return (root as CanvasLayer).visible
	return true

func _input(_l0: InputEvent) -> void:
	if not _live():
		return
	_bridge_touch(_l0)
	if (_l0 is InputEventMouseButton and _l0.pressed) or (_l0 is InputEventScreenTouch and _l0.pressed):
		set_mode("")
		_pointer_inside = _hit_root(_l0.position)
		return
	if _l0 is InputEventJoypadButton or _l0 is InputEventJoypadMotion:
		if _owns_keys() and allowed({"device": _l0.device, "name": Input.get_joy_name(_l0.device), "connected": true}, device):
			get_viewport().set_input_as_handled()
		return
	if _l0 is InputEventAction:
		if _l0.pressed and (_l0 as InputEventAction).action == &"ui_cancel":
			var _l1 := Engine.get_process_frames()
			if _l1 != _esc_frame:
				_esc_frame = _l1
				key(KEY_ESCAPE, false, false)
			if _owns_keys():
				get_viewport().set_input_as_handled()
		return
	if not (_l0 is InputEventKey) or not _l0.pressed:
		return
	var _l2 := _l0 as InputEventKey
	var _l3 := _l2.keycode if _l2.keycode != KEY_NONE else _l2.physical_keycode
	if _l3 == KEY_NONE or _l2.ctrl_pressed or _l2.meta_pressed or _l2.alt_pressed:
		if _l3 != KEY_NONE and _l2.is_action_pressed("ui_cancel") and not (_l2.ctrl_pressed or _l2.meta_pressed):
			_l3 = KEY_ESCAPE
		else:
			return
	elif _l3 != KEY_ESCAPE and _l2.is_action_pressed("ui_cancel"):
		_l3 = KEY_ESCAPE
	if _l3 == KEY_ESCAPE:
		var _l4 := Engine.get_process_frames()
		if _l4 == _esc_frame:
			get_viewport().set_input_as_handled()
			return
		_esc_frame = _l4
	if key(_l3, _l2.shift_pressed, _l2.echo):
		get_viewport().set_input_as_handled()

static var _bridged: WeakRef = weakref(null)
var _bridging := false

func _bridge_touch(_l0: InputEvent) -> void:
	if Input.emulate_mouse_from_touch or not (_l0 is InputEventScreenTouch or _l0 is InputEventScreenDrag):
		return
	if _l0.get("index") != 0 or _bridged.get_ref() == _l0:
		return
	var _l1: InputEventMouse
	if _l0 is InputEventScreenTouch:
		var _l2 := _l0 as InputEventScreenTouch
		if _l2.pressed:
			if not _hit_root(_l2.position):
				return
			_bridging = true
		elif not _bridging:
			return
		else:
			_bridging = false
		var _l3 := InputEventMouseButton.new()
		_l3.button_index = MOUSE_BUTTON_LEFT
		_l3.pressed = _l2.pressed and not _l2.canceled
		_l3.canceled = _l2.canceled
		_l3.double_click = _l2.double_tap
		_l3.button_mask = MOUSE_BUTTON_MASK_LEFT if _l2.pressed else 0
		_l1 = _l3
	else:
		if not _bridging:
			return
		var _l4 := _l0 as InputEventScreenDrag
		var _l5 := InputEventMouseMotion.new()
		_l5.relative = _l4.relative
		_l5.screen_relative = _l4.screen_relative
		_l5.velocity = _l4.velocity
		_l5.screen_velocity = _l4.screen_velocity
		_l5.button_mask = MOUSE_BUTTON_MASK_LEFT
		_l1 = _l5
	_bridged = weakref(_l0)
	_l1.position = _l0.position
	_l1.global_position = _l0.position
	_l1.device = _l0.device
	var _l6 := get_viewport()
	if _l6 != null:
		_l6.push_input.call_deferred(_l1, true)

func bridging_touch() -> bool:
	return _bridging

func _hit_root(_l0: Vector2) -> bool:
	if root is Control:
		return (root as Control).get_global_rect().has_point(_l0)
	return true

func set_mode(_l0: String) -> void:
	if mode == _l0:
		return
	mode = _l0
	_place_ring()

func poll() -> Array:
	var _l0: Array = _o["pads"].call() if _o.get("pads") is Callable else read_pads()
	var _l1: float = float(_o["now"].call()) if _o.get("now") is Callable else Time.get_ticks_msec()
	var _l2 := intents(_l0, device, _l1, _memo)
	if not _modal() and not _focus_inside():
		return []
	for _l3 in _l2:
		set_mode("pad")
		match _l3:
			Intent.BACK:
				back()
			Intent.PRIMARY:
				primary()
			_:
				var a: Variant = current()
				if a == null:
					focus_first()
				elif _l3 == Intent.ACTIVATE:
					activate(a, "pad")
				else:
					move({Intent.UP: Move.UP, Intent.DOWN: Move.DOWN, Intent.LEFT: Move.LEFT, Intent.RIGHT: Move.RIGHT}[_l3])
	return _l2

func _process(_l0: float) -> void:
	if not _live():
		if ring != null and is_instance_valid(ring):
			ring.visible = false
		return
	poll()
	_follow()
	if _pad_reveal > 0:
		_pad_reveal -= 1
		_reveal_pad()
	if _pad_kb != null:
		_veil_cut()
	_place_ring()

func _follow() -> void:
	if _o.get("step_key") is Callable and (_o["step_key"] as Callable).is_valid():
		var _l0: Variant = _o["step_key"].call()
		if _l0 != _step:
			_step = _l0
			_want_first = true
			_want_first_tries = 0
			_want_index = false
	if _pad_kb != null and (not is_instance_valid(_pad_kb) or not _pad_kb.is_inside_tree() or _pad_field == null
			or not is_instance_valid(_pad_field) or not _pad_field.is_visible_in_tree()):
		close_pad_keyboard()
	var _l1 := _has_cur and not _valid(_cur)
	if not _l1:
		_cur_had_focus = _has_cur and _cur is Control and (_cur as Control).has_focus()
	if _l1 and not _want_first:
		_want_index = true
		_want_tries = 0
	if _l1:
		_cur = null
		_has_cur = false
	if _want_first:
		_want_first_tries += 1
		if _want_first_tries > 60:
			_want_first = false
			return
		if _prefer.is_valid():
			var _l2: Variant = _prefer.call()
			if _l2 is Control and focusable(_l2):
				_want_first = false
				_prefer = Callable()
				focus(_l2)
				return
		if focus_first() != null:
			_want_first = false
			_prefer = Callable()
		return
	if _want_index:
		_want_tries += 1
		var _l3 := items()
		if not _l3.is_empty():
			_want_index = false
			if mode == "":
				_adopt_focus_owner()
				if _has_cur and _valid(_cur):
					return
			var _l4: Dictionary = _l3[clampi(_cur_index, 0, _l3.size() - 1)]
			_restoring = true
			focus(_l4["el"] if _l4["el"] != null else _l4["key"])
			_restoring = false
		elif _want_tries > 60:
			_want_index = false

func _place_ring() -> void:
	if ring == null or not is_instance_valid(ring):
		return
	var a: Variant = current()
	if mode == "" or a == null:
		ring.visible = false
		return
	var _l0 := Rect2()
	var _l1 := 0.0
	var _l2 := 1.0
	if a is String:
		_l0 = _virtual_rect(a)
		_l1 = _l0.size.y / 2.0
	else:
		var _l3 := a as Control
		var _l4 := _l3.get_parent() as Control if _l3.has_meta(RING_PARENT_META) and _l3.get_parent() is Control else _l3
		_l0 = _rect(_l4)
		_l2 = _l4.get_global_transform().get_scale().x
		_l1 = _radius(_l4) * _l2
		if _l4 != _l3:
			_l0 = _l0.grow(2.0 * _l2)
			_l1 = maxf(_l1, 4.0 * _l2)
	if not _l0.has_area():
		ring.visible = false
		return
	var _l5 := (RING_GAP + RING_WIDTH) * _l2
	var _l6 := ring.get_theme_stylebox("panel") as StyleBoxFlat
	_l6.set_border_width_all(maxi(1, roundi(RING_WIDTH * _l2)))
	_l6.set_corner_radius_all(roundi(_l1 + _l5) if _l1 > 0.0 else 0)
	_l6.border_color = ring_color_now
	_ring_on_top()
	var _l7 := Rect2(_l0.position - Vector2(_l5, _l5), _l0.size + Vector2(_l5, _l5) * 2.0)
	if a is Control and (a as Control).has_meta(&"tz_nav_key") and _pad_kb != null and is_instance_valid(_pad_kb) \
			and _pad_kb.is_ancestor_of(a):
		var _l8 := _rect(_pad_kb).grow(-2.0 * _l2)
		var _l9 := _l7.intersection(_l8)
		if _l9.has_area():
			_l7 = _l9
		_l7 = _ring_between_keys(a as Control, _l0, _l7)
	ring.position = _l7.position
	ring.size = _l7.size
	ring.visible = true

func _ring_between_keys(key: Control, _l0: Rect2, _l1: Rect2) -> Rect2:
	var _l2: Array = _pad_kb.find_children("tz-nav-key-*", "Control", true, false)
	var _l3 := _pad_kb.find_child("tz-nav-pad-echo-box", true, false)
	if _l3 != null:
		_l2.append(_l3)
	var _l4 := _l1.position
	var _l5 := _l1.end
	for _l6 in _l2:
		if _l6 == key or not (_l6 as Control).is_visible_in_tree():
			continue
		var _l7 := _rect(_l6 as Control)
		if _l7.position.y < _l0.end.y and _l7.end.y > _l0.position.y:
			if _l7.end.x <= _l0.position.x + 0.5:
				_l4.x = maxf(_l4.x, (_l7.end.x + _l0.position.x) / 2.0)
			elif _l7.position.x >= _l0.end.x - 0.5:
				_l5.x = minf(_l5.x, (_l7.position.x + _l0.end.x) / 2.0)
		if _l7.position.x < _l0.end.x and _l7.end.x > _l0.position.x:
			if _l7.end.y <= _l0.position.y + 0.5:
				_l4.y = maxf(_l4.y, (_l7.end.y + _l0.position.y) / 2.0)
			elif _l7.position.y >= _l0.end.y - 0.5:
				_l5.y = minf(_l5.y, (_l7.position.y + _l0.end.y) / 2.0)
	return Rect2(_l4, _l5 - _l4)

static func _radius(_l0: Control) -> float:
	var _l1: StyleBox = null
	var _l2: Variant = _l0.get("body")
	if _l2 is Control:
		_l1 = (_l2 as Control).get_theme_stylebox("panel")
	elif _l0 is BaseButton or _l0 is LineEdit or _l0 is TextEdit:
		_l1 = _l0.get_theme_stylebox("normal")
	elif _l0 is Panel or _l0 is PanelContainer:
		_l1 = _l0.get_theme_stylebox("panel")
	if _l1 is StyleBoxFlat:
		return float((_l1 as StyleBoxFlat).corner_radius_top_left)
	return 0.0

func push_layer(_l0: Dictionary) -> TygaZenNav:
	_layers.append(_l0)
	return self

func pop_layer() -> TygaZenNav:
	if not _layers.is_empty():
		_layers.pop_back()
	return self

func layer_count() -> int:
	return _layers.size()

func open_pad_keyboard(_l0: Control, _l1 := "") -> Control:
	close_pad_keyboard()
	if _l1 == "":
		_l1 = str(_l0.get_meta(KIND_META)) if _l0.has_meta(KIND_META) else \
			("numeric" if _l0 is LineEdit and (_l0 as LineEdit).virtual_keyboard_type in
				[LineEdit.KEYBOARD_TYPE_NUMBER, LineEdit.KEYBOARD_TYPE_NUMBER_DECIMAL, LineEdit.KEYBOARD_TYPE_PHONE] else "text")
	_pad_field = _l0
	_pad_kind = _l1
	if _l0.has_focus():
		_l0.release_focus()
	var _l2: TygaZenTheme = _o.get("theme") if _o.get("theme") is TygaZenTheme else TygaZenTheme.default_theme()
	var _l3 := get_viewport().get_visible_rect().size
	var _l4 := TygaZenDevice.device_class(_l3)
	var _l5 := TygaZenDevice.viewport_pt(_l3).y < 480.0
	var _l6 := MIN_HIT if _l4 == TygaZenTheme.TextTier.PHONE or _l5 else 52.0
	var _l7 := pad_need(_l1)
	var _l8: Dictionary = {}
	var _l9: Variant = _o.get("pad_aside")
	if _l9 is Callable and (_l9 as Callable).is_valid():
		var _l10: Variant = (_l9 as Callable).call(_l0, _l1)
		if _l10 is Dictionary and (_l10 as Dictionary).get("slot") is Control:
			_l8 = _l10
	var _l11 := [_l8.slot, null] if not _l8.is_empty() else _pad_column(_l0, _l7)
	_pad_undo = _l8.get("undo", Callable())
	var _l12: float
	if not _l8.is_empty():
		_l12 = float(_l8.get("width", _l7))
	elif _l11.is_empty():
		var _l13 := _l0.get_global_transform().get_scale().x
		_l12 = minf(560.0, _l3.x / (_l13 if _l13 > 0.0 else 1.0) - 32.0)
	else:
		_l12 = (_l11[0] as Control).size.x
	var _l14: Variant = _o.get("pad_key_h")
	if _l14 is Callable and (_l14 as Callable).is_valid():
		var _l15 := float((_l14 as Callable).call(_l1, _l12))
		if _l15 >= MIN_HIT:
			_l6 = _l15
	var _l16 := pad_measures(_l1, _l12, _l6, _l5)
	if bool(_l8.get("wide", false)) and _l1 != "numeric" and _l12 >= pad_need_wide() - 0.5:
		_l16 = pad_measures(_l1, PAD_WIDE_FROM, _l6, _l5)
		_l16.width = _l12
	var _l17: Array = _l16.rows
	var _l18: bool = _l16.wide
	var _l19: float = _l16.gap
	var pad: float = _l16.pad
	var _l20: float = _l16.width
	var _l21 := PanelContainer.new()
	_l21.name = PAD_KEYS_NAME
	_l21.tooltip_text = KEYBOARD_LABEL
	_l21.mouse_filter = Control.MOUSE_FILTER_STOP
	_l21.custom_minimum_size.x = _l20
	var _l22 := 10.0 if _l2.panel_radius > 0.0 else 0.0
	var _l23 := 8.0 if _l2.panel_radius > 0.0 else 0.0
	var _l24 := StyleBoxFlat.new()
	_l24.bg_color = Color(_l2.field, 1.0)
	_l24.border_color = _l2.field_stroke
	_l24.set_border_width_all(1)
	_l24.set_corner_radius_all(roundi(_l22))
	_l24.set_content_margin_all(pad)
	_l21.add_theme_stylebox_override("panel", _l24)
	var _l25 := VBoxContainer.new()
	_l25.add_theme_constant_override("separation", roundi(_l19))
	_l25.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_l21.add_child(_l25)
	var _l26 := _l2.role_size(TygaZenTheme.TypeRole.BODY, _l4)
	var _l27 := PanelContainer.new()
	_l27.name = "tz-nav-pad-echo-box"
	_l27.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var _l28 := StyleBoxFlat.new()
	_l28.bg_color = Color(_l2.panel, 1.0)
	_l28.border_color = _l2.field_stroke
	_l28.set_border_width_all(2)
	_l28.set_corner_radius_all(roundi(_l23))
	_l28.content_margin_left = 12.0
	_l28.content_margin_right = 12.0
	_l27.add_theme_stylebox_override("panel", _l28)
	_l27.custom_minimum_size.y = _l16.echo_h
	var _l29 := Label.new()
	_l29.name = "tz-nav-pad-echo"
	_l29.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_l29.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_l29.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_l29.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	_l29.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l29.add_theme_font_size_override("font_size", _l26)
	_l29.add_theme_font_override("font", _l2.body if _l2.body != null else TygaZenTheme.default_face())
	_l29.add_theme_color_override("font_color", _l2.ink)
	_l27.add_child(_l29)
	_l25.add_child(_l27)
	for row: Array in _l17:
		var _l30 := HBoxContainer.new()
		_l30.add_theme_constant_override("separation", roundi(_l19))
		_l30.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for k: String in row:
			var _l31 := Button.new()
			_l31.name = key_name(k)
			_l31.set_meta(&"tz_nav_key", k)
			_l31.focus_mode = Control.FOCUS_NONE
			_l31.custom_minimum_size = Vector2(MIN_HIT, _l6)
			_l31.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var _l32 := k == DEL or k == DONE
			var _l33 := _l2.accent if k == DONE else (_l2.secondary if k == DEL else _l2.panel)
			var _l34 := _l2.accent_ink if k == DONE else (_l2.secondary_ink if k == DEL else _l2.ink)
			var _l35 := StyleBoxFlat.new()
			_l35.bg_color = Color(_l33, 1.0)
			_l35.border_color = _l2.field_stroke
			_l35.set_border_width_all(1)
			_l35.set_corner_radius_all(roundi(_l23))
			for _l36 in ["normal", "hover", "pressed", "focus", "disabled"]:
				_l31.add_theme_stylebox_override(_l36, _l35)
			for _l37 in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
				_l31.add_theme_color_override(_l37, _l34)
			_l31.add_theme_font_size_override("font_size", _l26)
			if _l32:
				_l31.tooltip_text = DEL_LABEL if k == DEL else DONE_LABEL
				var _l38 := k == DEL
				_l31.draw.connect(func() -> void: _draw_key_glyph(_l31, _l38, _l34, 1.0))
			elif k == SPACE:
				_l31.tooltip_text = SPACE_LABEL
				_l31.text = _l2.word(SPACE_LABEL)
				_l31.add_theme_font_override("font", space_key_font(_l2))
				_l31.add_theme_font_size_override("font_size", _l2.role_size(TygaZenTheme.TypeRole.BUTTON, _l4))
			else:
				_l31.add_theme_font_override("font", key_font(_l2))
				_l31.add_theme_font_size_override("font_size", roundi(_l26 * 1.14 / 1.07))
				_l31.text = k
			_l31.pressed.connect(_pad_key.bind(k))
			_l30.add_child(_l31)
		_l25.add_child(_l30)
	if _l11.is_empty():
		var _l39 := _l0.get_global_transform().get_scale().x
		_l39 = _l39 if _l39 > 0.0 else 1.0
		var _l40 := Control.new()
		_l40.name = PAD_KEYBOARD_NAME
		_l40.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if root is Control:
			_l40.top_level = true
		_l40.scale = Vector2(_l39, _l39)
		_l40.size = _l3 / _l39
		_l40.add_child(_l21)
		_add_overlay(_l40)
		_pad_host = _l40
		var _l41 := _l21.get_combined_minimum_size()
		_l21.size = _l41
		var _l42 := _rect(_l0)
		var _l43 := _l3 / _l39
		var _l44 := Vector2(_l42.get_center().x / _l39 - _l41.x / 2.0, _l42.end.y / _l39 + 8.0)
		_l44.x = clampf(_l44.x, 8.0, maxf(8.0, _l43.x - _l41.x - 8.0))
		if _l44.y + _l41.y > _l43.y - 8.0:
			_l44.y = maxf(8.0, _l43.y - _l41.y - 8.0)
		_l21.position = _l44
	else:
		var _l45 := _l11[0] as Control
		var _l46 := _l11[1] as Control
		var _l47 := maxf(0.0, _l20 - _l12)
		if _l45 is TygaZenFlexBox:
			var _l48 := 0.0 if _l46 == null else (4.0 if _l5 else 8.0)
			TygaZenFlexBox.margins(_l21, _l48, 0.0, -ceilf(_l47 / 2.0), -ceilf(_l47 / 2.0))
			TygaZenFlexBox.align(_l21, TygaZenFlexBox.Align.CENTER)
		else:
			_l21.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_l45.add_child(_l21)
		if _l46 != null:
			_l45.move_child(_l21, _l46.get_index() + 1)
		_pad_host = _l21
		if _l46 != null:
			_pad_make_room(_l0, _l21)
	_pad_kb = _l21
	_pad_echo()
	_pad_reveal = 10
	push_layer({"scope": _l21, "back": _pad_key.bind(DEL), "primary": _pad_key.bind(DONE), "escape": close_pad_keyboard,
		"on_type": func() -> void:
			var _l49 := _pad_field
			close_pad_keyboard()
			if _l49 != null and is_instance_valid(_l49) and _l49.focus_mode != Control.FOCUS_NONE:
				_l49.grab_focus()
				if _l49 is LineEdit:
					(_l49 as LineEdit).edit()})
	set_mode("pad")
	var _l50 := _l21.find_child(key_name("1" if _l1 == "numeric" else "a"), true, false)
	focus(_l50)
	pad_keyboard_changed.emit(true)
	return _l21

static func key_font(_l0: TygaZenTheme) -> FontVariation:
	var _l1 := FontVariation.new()
	var _l2: Font = _l0.display if _l0.display != null else _l0.body
	TygaZenTheme.set_face(_l1, _l2, true)
	return _l1

static func space_key_font(_l0: TygaZenTheme) -> FontVariation:
	var _l1 := FontVariation.new()
	var _l2: Font = _l0.role_font(TygaZenTheme.TypeRole.BUTTON, _l0.display if _l0.display != null else _l0.body)
	TygaZenTheme.set_face(_l1, _l2, _l0.role_bold(TygaZenTheme.TypeRole.BUTTON, true))
	return _l1

static func pad_need(_l0: String) -> float:
	if _l0 == "numeric":
		return 3.0 * MIN_HIT + 2.0 * 8.0 + 2.0 * 8.0
	return 6.0 * MIN_HIT + 5.0 * 4.0 + 2.0 * 4.0

static func pad_need_wide() -> float:
	return 10.0 * MIN_HIT + 9.0 * 4.0 + 2.0 * 4.0 + 2.0

static func pad_measures(_l0: String, _l1: float, _l2: float, _l3: bool) -> Dictionary:
	var _l4: Array = pad_rows(_l0, _l1)
	var _l5 := _l0 != "numeric" and _l1 >= PAD_WIDE_FROM
	var _l6 := 8.0 if _l0 == "numeric" else 4.0
	var pad := 4.0 if _l3 or (_l0 != "numeric" and not _l5) else 8.0
	var _l7 := minf(_l1, 328.0) if _l0 == "numeric" else (_l1 if _l5 else minf(_l1, 440.0))
	_l7 = maxf(_l7, pad_need(_l0))
	var _l8 := 36.0 if _l3 else MIN_HIT
	var _l9 := 2.0 + 2.0 * pad + _l8 + _l4.size() * (_l6 + _l2)
	return {"rows": _l4, "wide": _l5, "gap": _l6, "pad": pad, "width": _l7, "echo_h": _l8, "height": _l9}

func _pad_column(_l0: Control, _l1: float) -> Array:
	var a: Node = _l0.get_parent() if _l0.has_meta(RING_PARENT_META) and _l0.get_parent() is Control else _l0
	var _l2: Node = a.get_parent()
	while _l2 != null and _l2 != root and _l2 is Control:
		if _l2.has_meta(PAD_SLOT_META) and _l2.get_child_count() > 0:
			return [_l2, _l2.get_child(_l2.get_child_count() - 1)]
		_l2 = _l2.get_parent()
	while a != null and a != root and a is Control:
		var _l3 := a.get_parent()
		if not (_l3 is Control):
			break
		var _l4 := _l3 is TygaZenFlexBox and not (_l3 as TygaZenFlexBox).row
		if (_l4 and (_l3 as Control).size.x + 16.0 >= _l1) or (_l3 is VBoxContainer and (_l3 as Control).size.x >= _l1):
			return [_l3, a]
		if _l3 == root:
			break
		a = _l3
	return []

func _pad_make_room(_l0: Control, _l1: Control) -> void:
	_pad_grown.clear()
	var _l2 := _l0.get_parent() as Control if _l0.has_meta(RING_PARENT_META) and _l0.get_parent() is Control else _l0
	var _l3 := _l2.size.y + 8.0 + _l1.get_combined_minimum_size().y + 2.0 * (RING_GAP + RING_WIDTH + 1.0)
	var _l4 := _l1.get_parent()
	while _l4 != null and _l4 != root:
		if _l4 is ScrollContainer and (_l4 as ScrollContainer).vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED \
				and not _l4.has_meta(OWN_SCROLL_META) and (_l4 as Control).size.y < _l3:
			var _l5 := _l4 as Control
			while _l5.get_parent() is Control and not (_l5.get_parent() is Container) and _l5.get_parent() != root:
				_l5 = _l5.get_parent() as Control
			if _l5.get_parent() is Container:
				var _l6 := _l5.get_global_transform().get_scale().y
				var _l7 := get_viewport().get_visible_rect().size.y / (_l6 if _l6 > 0.0 else 1.0) - 32.0
				var _l8 := minf(_l3, _l7)
				if _l8 > _l5.custom_minimum_size.y:
					_pad_grown.append([_l5, _l5.custom_minimum_size.y])
					_l5.custom_minimum_size.y = _l8
		_l4 = _l4.get_parent()

func _reveal_pad() -> void:
	if _pad_kb == null or not is_instance_valid(_pad_kb) or not _pad_kb.is_inside_tree() or _pad_host == null \
			or _pad_host != _pad_kb:
		return
	var _l0 := _pad_field
	var _l1 := _rect(_pad_kb)
	var _l2: Control = null
	if _l0 != null and is_instance_valid(_l0) and _l0.is_inside_tree():
		_l2 = _l0.get_parent() as Control if _l0.has_meta(RING_PARENT_META) and _l0.get_parent() is Control else _l0
		_l1 = _rect(_l2)
	var _l3 := _pad_kb.get_parent()
	while _l3 != null and _l3 != root:
		if _l3 is ScrollContainer:
			(_l3 as ScrollContainer).queue_sort()
			_reveal_span(_l3 as ScrollContainer, _l1, _rect(_pad_kb))
		_l3 = _l3.get_parent()
	if _l2 == null:
		return
	var _l4 := _l2.get_parent()
	while _l4 != null and _l4 != root:
		if _l4 is ScrollContainer and not _l4.is_ancestor_of(_pad_kb):
			(_l4 as ScrollContainer).queue_sort()
			_reveal_field(_l4 as ScrollContainer, _l2)
		_l4 = _l4.get_parent()

static func _reveal_span(_l0: ScrollContainer, _l1: Rect2, _l2: Rect2) -> void:
	if _l0.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED:
		return
	var _l3 := _l0.get_global_transform().get_scale()
	var pad := (RING_GAP + RING_WIDTH + 1.0) * _l3.y
	var _l4 := Rect2(_l0.get_global_transform().origin, _l0.size * _l3)
	var _l5 := minf(_l1.position.y, _l2.position.y) - pad
	var _l6 := _l2.end.y + pad
	var _l7 := 0.0
	var _l8 := _l6 - _l4.end.y
	var _l9 := _l2.position.y - pad - _l4.position.y
	if _l2.size.y + 2.0 * pad > _l4.size.y:
		_l7 = _l2.position.y - pad - _l4.position.y
		if absf(_l7) >= 0.5:
			_l0.scroll_vertical = maxi(0, _l0.scroll_vertical + roundi(_l7 / _l3.y))
		return
	elif _l6 - _l5 > _l4.size.y or _l6 > _l4.end.y:
		_l7 = _l6 - _l4.end.y
	elif _l5 < _l4.position.y:
		_l7 = _l5 - _l4.position.y
		_l9 = _l7
	if absf(_l7) < 0.5:
		return
	_l7 = _between_items(_l0, _l7, _l8, _l9)
	_l0.scroll_vertical = maxi(0, _l0.scroll_vertical + roundi(_l7 / _l3.y))

static func _reveal_field(_l0: ScrollContainer, _l1: Control) -> void:
	if _l0.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED:
		return
	var _l2 := _l0.get_global_transform().get_scale()
	var pad := (RING_GAP + RING_WIDTH + 1.0) * _l2.y
	var _l3 := Rect2(_l0.get_global_transform().origin, _l0.size * _l2)
	var _l4 := _l1.get_global_transform()
	var _l5 := Rect2(_l4.origin, _l1.size * _l4.get_scale())
	var _l6 := _l5.end.y + pad - _l3.end.y
	var _l7 := _l5.position.y - pad - _l3.position.y
	var _l8 := _l5.position.y - pad
	var _l9 := false
	var _l10 := -INF
	var _l11 := _l1.get_parent()
	if _l11 is Container and _l1.get_index() > 0:
		var _l12 := _l11.get_child(_l1.get_index() - 1) as Control
		if _l12 is Label and _l12.visible:
			var _l13 := Rect2(_l12.get_global_transform().origin, _l12.size * _l12.get_global_transform().get_scale())
			if _l5.position.y - _l13.end.y <= 16.0 * _l2.y and _l5.end.y - _l13.position.y <= _l3.size.y:
				_l8 = _l13.position.y
				_l9 = true
	if _l11 is Container and _l1.get_index() < _l11.get_child_count() - 1:
		var _l14 := _l11.get_child(_l1.get_index() + 1) as Control
		if _l14 is Label and _l14.visible and not (_l14 as Label).text.strip_edges().is_empty():
			var _l15 := Rect2(_l14.get_global_transform().origin, _l14.size * _l14.get_global_transform().get_scale())
			var _l16 := minf(_l8, _l5.position.y - pad)
			if _l15.position.y - _l5.end.y <= 16.0 * _l2.y and _l15.end.y - _l16 <= _l3.size.y:
				_l6 = maxf(_l6, _l15.end.y - _l3.end.y)
				_l10 = _l15.end.y - _l3.end.y
	if _l5.position.y - pad >= _l3.position.y - 0.5 and _l5.end.y + pad <= _l3.end.y + 0.5 \
			or (_l9 and _l5.position.y >= _l3.position.y - 0.5 and _l5.end.y <= _l3.end.y + 0.5):
		var _l17 := maxf((_l5.end.y - _l3.end.y) if _l9 else _l6, _l10)
		var _l18 := 0.0
		if _l8 < _l3.position.y - 0.5:
			_l18 = maxf(_l8 - _l3.position.y, _l17)
		elif _l17 > 0.5:
			_l18 = _l17
		_l18 = _between_items(_l0, _l18, _l17, minf(_l7, maxf(_l18, _l8 - _l3.position.y)))
		if absf(_l18) >= 0.5:
			_l0.scroll_vertical = maxi(0, _l0.scroll_vertical + roundi(_l18 / _l2.y))
		return
	if _l5.size.y + 2.0 * pad > _l3.size.y:
		var _l19 := _l5.position.y - pad - _l3.position.y
		_l0.scroll_vertical = maxi(0, _l0.scroll_vertical + roundi(_l19 / _l2.y))
		return
	var _l20 := _l8 - _l3.position.y
	var _l21 := maxf((_l5.end.y - _l3.end.y) if _l9 else _l6, _l10)
	_l20 = _between_items(_l0, clampf(_l20, _l21, _l7), _l21, _l7)
	_l0.scroll_vertical = maxi(0, _l0.scroll_vertical + roundi(_l20 / _l2.y))

func _veil_cut() -> void:
	var _l0: Dictionary = {}
	if _pad_kb != null and is_instance_valid(_pad_kb) and _pad_kb.is_inside_tree():
		var _l1: Array = [_pad_kb]
		if _pad_field != null and is_instance_valid(_pad_field) and _pad_field.is_inside_tree():
			_l1.append(_pad_field)
		var _l2: Dictionary = {}
		for _l3 in _l1:
			var _l4 := (_l3 as Node).get_parent()
			while _l4 != null and _l4 != root:
				if _l4 is ScrollContainer and not _l2.has(_l4) and (_l4 as ScrollContainer).get_child_count() > 0 \
						and (_l4 as ScrollContainer).vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
					_l2[_l4] = true
					var _l5 := _l4 as ScrollContainer
					var _l6 := _rect(_l5)
					for a in _l5.get_child(0).find_children("*", "Control", true, false):
						var _l7 := a as Control
						if not _l7.is_visible_in_tree() or not scroll_atom(_l7) or _l7 == _pad_kb or _pad_kb.is_ancestor_of(_l7) \
								or _l7.is_ancestor_of(_pad_kb) or (_pad_field != null and (_l7 == _pad_field or _l7.is_ancestor_of(_pad_field))):
							continue
						var _l8 := _rect(_l7)
						if _l8.size.y > _l6.size.y - 1.0 or _in_button(_l7, _l5):
							continue
						if (_l8.position.y < _l6.position.y - 0.5 and _l8.end.y > _l6.position.y + 0.5) \
								or (_l8.position.y < _l6.end.y - 0.5 and _l8.end.y > _l6.end.y + 0.5):
							_l0[_l7] = true
				_l4 = _l4.get_parent()
	for _l3 in _pad_veiled.keys():
		if not _l0.has(_l3):
			_unveil(_l3)
			_pad_veiled.erase(_l3)
	for _l3 in _l0.keys():
		if not _pad_veiled.has(_l3):
			_pad_veiled[_l3] = [(_l3 as Control).modulate.a, (_l3 as Control).mouse_filter]
			(_l3 as Control).modulate.a = 0.0
			(_l3 as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE

static func _in_button(_l0: Node, _l1: Node) -> bool:
	var _l2 := _l0.get_parent()
	while _l2 != null and _l2 != _l1:
		if _l2 is BaseButton or _l2 is LineEdit:
			return true
		_l2 = _l2.get_parent()
	return false

func set_alpha(_l0: Control, a: float) -> void:
	if _l0 == null or not is_instance_valid(_l0):
		return
	if _pad_veiled.has(_l0):
		_pad_veiled[_l0][0] = a
	else:
		_l0.modulate.a = a

func _unveil(_l0: Variant) -> void:
	if is_instance_valid(_l0) and _pad_veiled.has(_l0):
		(_l0 as Control).modulate.a = _pad_veiled[_l0][0]
		(_l0 as Control).mouse_filter = _pad_veiled[_l0][1]

static func scroll_atom(_l0: Control) -> bool:
	if _l0 is Container and not (_l0 is PanelContainer):
		return false
	if _l0 is Label or _l0 is TextureRect or _l0 is BaseButton or _l0 is LineEdit or _l0 is TextEdit:
		return true
	if _l0 is PanelContainer or _l0 is Panel:
		return _l0.get_child_count() == 0 or _l0.has_theme_stylebox_override("panel")
	return false

static func _between_items(_l0: ScrollContainer, _l1: float, _l2: float, _l3: float) -> float:
	if _l0.get_child_count() == 0 or not (_l0.get_child(0) is Control):
		return _l1
	var _l4 := _l0.get_global_transform().get_scale()
	var _l5 := Rect2(_l0.get_global_transform().origin, _l0.size * _l4)
	var _l6 := _l0.get_child(0) as Control
	var _l7 := -_l0.scroll_vertical * _l4.y
	var _l8 := maxf(_l7, (_l6.get_combined_minimum_size().y - _l0.size.y) * _l4.y - _l0.scroll_vertical * _l4.y)
	_l2 = maxf(_l2, _l7)
	_l3 = minf(_l3, _l8)
	_l1 = clampf(_l1, _l7, _l8)
	if _l3 < _l2 - 0.5:
		return _l1
	var _l9: Array[Rect2] = []
	for _l10 in _l6.find_children("*", "Control", true, false):
		var _l11 := _l10 as Control
		if _l11.is_visible_in_tree() and scroll_atom(_l11) and _l11.size.y * _l4.y < _l5.size.y * 0.5:
			_l9.append(Rect2(_l11.get_global_transform().origin, _l11.size * _l11.get_global_transform().get_scale()))
	var _l12: Array[float] = [clampf(_l1, _l2, _l3)]
	for a in _l9:
		for _l13 in [a.end.y - _l5.position.y, a.position.y - _l5.position.y, a.position.y - _l5.end.y, a.end.y - _l5.end.y]:
			if _l13 >= _l2 - 0.5 and _l13 <= _l3 + 0.5:
				_l12.append(clampf(_l13, _l2, _l3))
	var _l14 := _l1
	var _l15 := INF
	for _l13 in _l12:
		var _l16 := _l5.position.y + _l13
		var _l17 := _l5.end.y + _l13
		var _l18 := 0.0
		for a in _l9:
			if a.position.y < _l16 - 0.5 and a.end.y > _l16 + 0.5:
				_l18 += 1000.0
			if a.position.y < _l17 - 0.5 and a.end.y > _l17 + 0.5:
				_l18 += 10.0
		_l18 += absf(_l13 - _l1) * 0.001
		if _l18 < _l15:
			_l15 = _l18
			_l14 = _l13
	return _l14

func _add_overlay(_l0: Control) -> void:
	root.add_child(_l0, false, Node.INTERNAL_MODE_BACK)
	_ring_on_top()

func _ring_on_top() -> void:
	var _l0 := ring.get_parent()
	if _l0 != null and ring.get_index(true) != _l0.get_child_count(true) - 1:
		_l0.remove_child(ring)
		_l0.add_child(ring, false, Node.INTERNAL_MODE_BACK)

static func key_name(_l0: String) -> String:
	return "tz-nav-key-" + str({"@": "at", ".": "dot", "_": "underscore", "-": "dash"}.get(_l0, _l0))

static func _draw_key_glyph(_l0: Button, _l1: bool, _l2: Color, _l3: float) -> void:
	var _l4 := _l0.size / 2.0
	var _l5 := minf(_l0.size.x, _l0.size.y) * 0.18
	var _l6 := maxf(2.0, 2.0 * _l3)
	if _l1:
		var _l7 := PackedVector2Array([_l4 + Vector2(-2.2 * _l5, 0), _l4 + Vector2(-1.0 * _l5, -_l5), _l4 + Vector2(1.8 * _l5, -_l5),
			_l4 + Vector2(1.8 * _l5, _l5), _l4 + Vector2(-1.0 * _l5, _l5), _l4 + Vector2(-2.2 * _l5, 0)])
		_l0.draw_polyline(_l7, _l2, _l6, true)
		_l0.draw_line(_l4 + Vector2(-0.2 * _l5, -0.5 * _l5), _l4 + Vector2(0.8 * _l5, 0.5 * _l5), _l2, _l6, true)
		_l0.draw_line(_l4 + Vector2(0.8 * _l5, -0.5 * _l5), _l4 + Vector2(-0.2 * _l5, 0.5 * _l5), _l2, _l6, true)
	else:
		_l0.draw_polyline(PackedVector2Array([_l4 + Vector2(-1.3 * _l5, 0), _l4 + Vector2(-0.3 * _l5, _l5), _l4 + Vector2(1.5 * _l5, -_l5)]),
			_l2, _l6 * 1.3, true)

func _pad_echo() -> void:
	if _pad_kb == null or not is_instance_valid(_pad_kb) or _pad_field == null or not is_instance_valid(_pad_field):
		return
	var _l0 := _pad_kb.find_child("tz-nav-pad-echo", true, false) as Label
	var _l1: String = _pad_field.get("text")
	_l0.text = _l1 if _l1 != "" else str(_pad_field.get("placeholder_text") if _pad_field is LineEdit else "")
	_l0.modulate.a = 1.0 if _l1 != "" else 0.6

func _pad_key(_l0: String) -> void:
	var _l1 := _pad_field
	if _l1 == null or not is_instance_valid(_l1):
		close_pad_keyboard()
		return
	if _l0 == DONE:
		close_pad_keyboard()
		primary()
		return
	var _l2: String = _l1.get("text")
	var _l3 := int(_l1.get_meta(MAX_META)) if _l1.has_meta(MAX_META) else \
		(int((_l1 as LineEdit).max_length) if _l1 is LineEdit and (_l1 as LineEdit).max_length > 0 else 254)
	var _l4 := pad_apply(_l2, _l0, _pad_kind, _l3)
	if _l4 == _l2:
		return
	_l1.set("text", _l4)
	if _l1 is LineEdit:
		(_l1 as LineEdit).caret_column = _l4.length()
		(_l1 as LineEdit).text_changed.emit(_l4)
	elif _l1 is TextEdit:
		(_l1 as TextEdit).text_changed.emit()
	_pad_echo()

func close_pad_keyboard() -> void:
	if _pad_kb == null:
		return
	var _l0 := _pad_host
	_pad_kb = null
	_pad_host = null
	_pad_reveal = 0
	for _l1 in _pad_grown:
		if is_instance_valid(_l1[0]):
			(_l1[0] as Control).custom_minimum_size.y = _l1[1]
	_pad_grown.clear()
	if _l0 != null and is_instance_valid(_l0):
		if _l0.get_parent() != null:
			_l0.get_parent().remove_child(_l0)
		_l0.queue_free()
	for _l2 in _pad_veiled.keys():
		_unveil(_l2)
	_pad_veiled.clear()
	var _l3 := _pad_undo
	_pad_undo = Callable()
	if _l3.is_valid():
		_l3.call()
	pop_layer()
	var _l4 := _pad_field
	_pad_field = null
	if _l4 != null and is_instance_valid(_l4) and _l4.is_inside_tree() and focusable(_l4):
		focus(_l4)
	pad_keyboard_changed.emit(false)

func pad_keyboard() -> Control:
	return _pad_kb if _pad_kb != null and is_instance_valid(_pad_kb) else null

func reveal_pad_again() -> void:
	if _pad_kb != null and is_instance_valid(_pad_kb):
		_pad_reveal = maxi(_pad_reveal, 6)

func pad_keyboard_field() -> Control:
	return _pad_field if pad_keyboard() != null and _pad_field != null and is_instance_valid(_pad_field) else null

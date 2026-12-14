class_name TygaZenSoftKeyboard
extends RefCounted

static var backend_override: Object = null

var active: Control = null
var hides := 0
var _submits: Dictionary = {}
var _seen_up := false

class Device:
	extends RefCounted

	func height() -> float:
		if not DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
			return 0.0
		return float(DisplayServer.virtual_keyboard_get_height())

	func hide() -> void:
		if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
			DisplayServer.virtual_keyboard_hide()

	func touch() -> bool:
		return DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD) or DisplayServer.is_touchscreen_available()

static var _device: Device

static func backend() -> Object:
	if backend_override != null:
		return backend_override
	if _device == null:
		_device = Device.new()
	return _device

static func height() -> float:
	return maxf(0.0, float(backend().height()))

static func touch() -> bool:
	return bool(backend().touch())

func up() -> bool:
	return active != null

func field(_l0: Control, _l1: Callable = Callable()) -> Control:
	_submits[_l0] = _l1
	_l0.focus_entered.connect(func() -> void:
		if active != _l0:
			active = _l0
			_seen_up = false)
	_l0.focus_exited.connect(func() -> void: _blurred.call_deferred(_l0))
	if _l0 is LineEdit:
		(_l0 as LineEdit).editing_toggled.connect(func(on: bool) -> void:
			if not on:
				_unedited.call_deferred(_l0))
		(_l0 as LineEdit).text_submitted.connect(func(_t: String) -> void: done(_l0))
	_l0.tree_exiting.connect(func() -> void:
		if active == _l0:
			dismiss()
		_submits.erase(_l0))
	return _l0

func _blurred(_l0: Control) -> void:
	if active == _l0 and (not is_instance_valid(_l0) or not _l0.is_inside_tree() or not _l0.has_focus()):
		dismiss()

func _unedited(_l0: Control) -> void:
	if active == _l0 and is_instance_valid(_l0) and _l0.is_inside_tree() and _l0 is LineEdit and not (_l0 as LineEdit).is_editing():
		dismiss()

func tick() -> void:
	if active == null:
		return
	if not is_instance_valid(active) or not active.is_inside_tree() or not active.is_visible_in_tree():
		dismiss()
		return
	if height() > 0.0:
		_seen_up = true
	elif _seen_up:
		dismiss()

func done(_l0: Control) -> void:
	var _l1: Callable = _submits.get(_l0, Callable())
	if active != null:
		dismiss()
	elif is_instance_valid(_l0) and _l0.is_inside_tree() and _l0.has_focus():
		_l0.release_focus()
	if _l1.is_valid():
		_l1.call_deferred()

func dismiss() -> bool:
	var _l0 := active
	if _l0 == null:
		return false
	active = null
	_seen_up = false
	backend().hide()
	hides += 1
	if is_instance_valid(_l0) and _l0.is_inside_tree():
		if _l0 is LineEdit and (_l0 as LineEdit).is_editing():
			(_l0 as LineEdit).unedit()
		if _l0.has_focus():
			_l0.release_focus()
	return true

func inset_for(_l0: Control) -> float:
	if active == null or _l0 == null or not _l0.is_inside_tree():
		return 0.0
	var _l1 := height()
	if _l1 < 1.0:
		return 0.0
	var _l2 := _l0.get_viewport().get_visible_rect().size
	if backend_override == null:
		var _l3 := DisplayServer.window_get_size()
		if _l3.y > 0:
			_l1 *= _l2.y / float(_l3.y)
	var _l4 := _l0.get_global_transform_with_canvas().get_scale().y
	return _l1 / (_l4 if _l4 > 0.0 else 1.0)

func press(_l0: Vector2) -> bool:
	if active == null:
		return false
	var _l1 := field_at(_l0)
	if _l1 == active:
		return false
	if _l1 != null:
		var _l2 := active
		if is_instance_valid(_l2) and bool(_l2.get("virtual_keyboard_enabled")):
			_l2.set("virtual_keyboard_enabled", false)
			(func() -> void:
				if is_instance_valid(_l2):
					_l2.set("virtual_keyboard_enabled", true)).call_deferred()
		return false
	return dismiss()

func field_at(_l0: Vector2) -> Control:
	for _l1 in _submits.keys():
		if not is_instance_valid(_l1):
			continue
		var _l2 := _l1 as Control
		if _l2 == null or not _l2.is_inside_tree() or not _l2.is_visible_in_tree():
			continue
		var _l3 := _shown(_l2)
		if _l3.has_area() and _l3.has_point(_l0):
			return _l2
	return null

static func _shown(_l0: Control) -> Rect2:
	var _l1 := _l0.get_global_transform_with_canvas()
	var _l2 := Rect2(_l1.origin, _l0.size * _l1.get_scale())
	var _l3 := _l0.get_parent()
	while _l3 != null:
		if _l3 is Control and (_l3 as Control).clip_contents:
			var _l4 := _l3 as Control
			var _l5 := _l4.get_global_transform_with_canvas()
			_l2 = _l2.intersection(Rect2(_l5.origin, _l4.size * _l5.get_scale()))
		_l3 = _l3.get_parent()
	return _l2

class_name TygaZenExit
extends RefCounted

static var exiting := false
static var _hub: _Hub = null

class _Hub:
	extends RefCounted
	signal wake
	var once: Dictionary = {}

	func relay() -> void:
		wake.emit()

class _Once:
	extends RefCounted
	signal done
	var value: Variant = null
	var fired := false

	func fire(v: Variant) -> void:
		if fired:
			return
		fired = true
		value = v
		done.emit()

static func _the_hub() -> _Hub:
	if _hub == null:
		_hub = _Hub.new()
	return _hub

static func frame() -> bool:
	if exiting:
		return true
	var _l0 := Engine.get_main_loop() as SceneTree
	if _l0 == null:
		return true
	var _l1 := _the_hub()
	if not _l0.process_frame.is_connected(_l1.relay):
		_l0.process_frame.connect(_l1.relay, CONNECT_ONE_SHOT)
	await _l1.wake
	return exiting

static func request(_l0: HTTPRequest) -> Array:
	var _l1 := [HTTPRequest.RESULT_CANT_CONNECT, 0, PackedStringArray(), PackedByteArray()]
	if exiting:
		if is_instance_valid(_l0):
			_l0.cancel_request()
		return _l1
	var _l2 := _Once.new()
	var _l3 := _the_hub()
	_l3.once[_l2] = true
	var _l4 := func(a: int, _l5: int, _l6: PackedStringArray, _l7: PackedByteArray) -> void: _l2.fire([a, _l5, _l6, _l7])
	_l0.request_completed.connect(_l4, CONNECT_ONE_SHOT)
	if not _l2.fired:
		await _l2.done
	_l3.once.erase(_l2)
	if not (_l2.value is Array):
		if is_instance_valid(_l0):
			if _l0.request_completed.is_connected(_l4):
				_l0.request_completed.disconnect(_l4)
			_l0.cancel_request()
		return _l1
	return _l2.value

static func until(_l0: Signal, _l1: Variant = null) -> Variant:
	if exiting:
		return _l1
	var _l2 := _Once.new()
	var _l3 := _the_hub()
	_l3.once[_l2] = true
	var _l4 := func() -> void: _l2.fire([null])
	var _l5 := func(v: Variant) -> void: _l2.fire([v])
	var _l6 := 0
	var _l7 := _l0.get_object()
	if _l7 != null:
		for _l8 in _l7.get_signal_list():
			if _l8["name"] == _l0.get_name():
				_l6 = (_l8["args"] as Array).size()
	var _l9: Callable = _l5 if _l6 == 1 else _l4
	_l0.connect(_l9, CONNECT_ONE_SHOT)
	if not _l2.fired:
		await _l2.done
	_l3.once.erase(_l2)
	if not (_l2.value is Array):
		if _l0.is_connected(_l9):
			_l0.disconnect(_l9)
		return _l1
	return _l2.value[0]

static func release() -> void:
	exiting = true
	if _hub == null:
		return
	var _l0 := _hub
	for _l1 in _l0.once.keys():
		(_l1 as _Once).fire(null)
	_l0.once.clear()
	var _l2 := Engine.get_main_loop() as SceneTree
	if _l2 != null and _l2.process_frame.is_connected(_l0.relay):
		_l2.process_frame.disconnect(_l0.relay)
	_l0.wake.emit()

static func resume() -> void:
	exiting = false

static var _in_tree := 0

static func entered() -> void:
	_in_tree += 1
	resume()

static func left() -> void:
	_in_tree = maxi(0, _in_tree - 1)
	if _in_tree == 0:
		release()

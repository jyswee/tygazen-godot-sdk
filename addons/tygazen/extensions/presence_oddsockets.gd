class_name TygaZenOddSocketsPresenceTransport
extends RefCounted

const CONNECT_WAIT_MS := 20000

signal reconnected

var _rt: Object
var _channels := {}

func _init(_l0: Object) -> void:
	_rt = _l0
	if _rt != null and _rt.has_signal("reconnected"):
		_rt.connect("reconnected", _raise_reconnected)

func _raise_reconnected() -> void:
	reconnected.emit()

func detach() -> void:
	if _rt != null and _rt.has_signal("reconnected") and _rt.is_connected("reconnected", _raise_reconnected):
		_rt.disconnect("reconnected", _raise_reconnected)

func is_connected_now() -> bool:
	return _rt != null and is_instance_valid(_rt) and _rt.is_client_connected()

func state_name() -> String:
	if _rt == null or not is_instance_valid(_rt):
		return "destroyed"
	match int(_rt.get("_state")):
		1:
			return "connecting"
		2:
			return "connected"
	return "idle"

func connect_now() -> String:
	if is_connected_now():
		return ""
	var _l0: Variant = await _rt.connect_async()
	var _l1 := Time.get_ticks_msec() + CONNECT_WAIT_MS
	while state_name() == "connecting" and Time.get_ticks_msec() < _l1:
		await (Engine.get_main_loop() as SceneTree).process_frame
	return str(_l0.get("error", "")) if _l0 is Dictionary else ""

func channel(_l0: String) -> Object:
	if not _channels.has(_l0):
		_channels[_l0] = _Channel.new(_rt.get_channel(_l0))
	return _channels[_l0]

static func to_message(d: Variant) -> Variant:
	if not (d is Dictionary):
		return null
	var _l0: Variant = d.get("publisher")
	var _l1: Variant = null
	if _l0 is Dictionary:
		_l1 = _l0.get("userId")
	elif _l0 is String:
		_l1 = _l0
	var _l2: Variant = d.get("message")
	if _l2 is String and _l2.begins_with("{"):
		_l2 = JSON.parse_string(_l2)
	var _l3: Variant = d.get("timestamp")
	return {
		"message": _l2 if _l2 is Dictionary else null,
		"publisherUserId": str(_l1) if _l1 != null else null,
		"timestamp": iso(_l3),
	}

static func iso(_l0: Variant) -> Variant:
	if _l0 is String:
		return _l0 if not _l0.is_empty() else null
	if _l0 is float or _l0 is int:
		var _l1 := int(_l0)
		return Time.get_datetime_string_from_unix_time(_l1 / 1000) + ".%03dZ" % (_l1 % 1000)
	return null

class _Channel:
	extends RefCounted
	var ch: Object
	var _on_msg: Callable
	var _on_change: Callable

	func _init(_l0: Object) -> void:
		ch = _l0

	func _detach() -> void:
		if _on_msg.is_valid() and ch.is_connected("message_received", _on_msg):
			ch.disconnect("message_received", _on_msg)
		if _on_change.is_valid() and ch.is_connected("presence_changed", _on_change):
			ch.disconnect("presence_changed", _on_change)
		_on_msg = Callable()
		_on_change = Callable()

	func subscribe(_l0: bool, _l1: Callable, _l2: Callable) -> String:
		_detach()
		_on_msg = func(d: Dictionary) -> void:
			var _l3: Variant = TygaZenOddSocketsPresenceTransport.to_message(d)
			if _l3 != null:
				_l1.call(_l3)
		_on_change = func(d: Dictionary) -> void:
			var _l4: Variant = d.get("user")
			if not (_l4 is Dictionary):
				return
			_l2.call({"action": str(d.get("action", "")), "userId": str(_l4.get("userId", "")),
				"joinedAt": TygaZenOddSocketsPresenceTransport.iso(_l4.get("joinedAt"))})
		ch.connect("message_received", _on_msg)
		ch.connect("presence_changed", _on_change)
		var _l5: Variant = await ch.subscribe_async({"enable_presence": _l0, "retain_history": true})
		if _l5 is Dictionary and _l5.has("error"):
			_detach()
			return str(_l5["error"])
		return ""

	func unsubscribe() -> String:
		_detach()
		var _l0: Variant = await ch.unsubscribe_async()
		return str(_l0["error"]) if _l0 is Dictionary and _l0.has("error") else ""

	func publish(_l0: Dictionary) -> String:
		var _l1: Variant = await ch.publish_async(_l0)
		return str(_l1["error"]) if _l1 is Dictionary and _l1.has("error") else ""

	func get_presence() -> Array:
		var _l0: Variant = await ch.get_presence_async()
		if not (_l0 is Dictionary) or _l0.has("error"):
			return [str(_l0.get("error", "no answer")) if _l0 is Dictionary else "no answer", null]
		var _l1: Array = []
		for _l2 in _l0.get("occupants", []):
			if _l2 is Dictionary:
				_l1.append({"userId": str(_l2.get("userId", "")), "joinedAt": TygaZenOddSocketsPresenceTransport.iso(_l2.get("joinedAt"))})
		return ["", _l1]

	func get_history(_l0: int) -> Array:
		var _l1: Variant = await ch.get_history_async(_l0)
		if not (_l1 is Dictionary) or _l1.has("error"):
			return [str(_l1.get("error", "no answer")) if _l1 is Dictionary else "no answer", null]
		var _l2: Array = []
		for d in _l1.get("messages", []):
			var _l3: Variant = TygaZenOddSocketsPresenceTransport.to_message(d)
			if _l3 != null:
				_l2.append(_l3)
		return ["", _l2]

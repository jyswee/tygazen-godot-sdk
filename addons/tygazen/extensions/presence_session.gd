class_name TygaZenPresenceSession
extends RefCounted

const KIND := "tz.status"
const DEFAULT_PREFIX := "tz:st:"
const CLOCK_SLACK_MS := 5000
const WATCH_CONCURRENCY := 4
const DEFAULT_TIMEOUT_MS := 30000
const NO_JOIN_STAMP := 9223372036854775807

signal friend_changed(friend: Dictionary)

var me := ""
var stopped := false

var _client: Object
var _prefix := DEFAULT_PREFIX
var _channel_for: Callable
var _history_count := 20
var _reconcile_ms := 0
var _timeout_ms := DEFAULT_TIMEOUT_MS
var _title_game: Variant = null
var _watched := {}
var _order: Array[String] = []
var _mine: Object
var _lobby_ch: Object
var _lobby_name := ""
var _lobby := {"joined": false, "channel": null, "error": "no-lobby-channel", "detail": null}
var _last_own: Variant = null
var _timer: Timer
var _refreshing := false
var _host: Node

static func start(_l0: TygaZenGameCenterConfig, _l1: Dictionary, _l2: Node = null) -> Dictionary:
	var _l3 := str(_l1.get("me", ""))
	if _l3.is_empty():
		return _fail("me-required")
	var _l4: Variant = _l1.get("client")
	if _l4 == null or not (_l4 is Object):
		return _fail("presence-not-configured", "Presence needs options.client: a realtime transport over a client that "
			+ "already holds a player token (TygaZenOddSocketsPresenceTransport). A key must never ship in a player build.")
	var _l5 := TygaZenPresenceSession.new()
	_l5._setup(_l0, _l1, _l4, _l3, _l2)
	var _l6 := str(await _l5._wait(func(): return await _l4.connect_now()))
	if not _l6.is_empty():
		return _fail("transport", _l6)
	if not _l4.is_connected_now():
		return _fail("transport", "client is " + str(_l4.state_name()))
	return await _l5._join(_l1.get("status"))

func _setup(_l0: TygaZenGameCenterConfig, _l1: Dictionary, _l2: Object, _l3: String, _l4: Node) -> void:
	_client = _l2
	me = _l3
	_host = _l4
	var _l5 := str(_l1.get("channelPrefix", ""))
	if _l5.is_empty() and _l0 != null:
		_l5 = _l0.presence_channel_prefix
	_prefix = _l5 if not _l5.is_empty() else DEFAULT_PREFIX
	_channel_for = _l1.get("channelFor", Callable())
	_history_count = int(_l1.get("historyCount", 0)) if int(_l1.get("historyCount", 0)) > 0 else 20
	_reconcile_ms = int(_l1.get("reconcileMs", 0))
	_timeout_ms = timeout_of(_l1)
	_title_game = _l0.title_slug if _l0 != null and not _l0.title_slug.is_empty() else null
	_lobby_name = str(_l1.get("lobbyChannel", "")) if _l1.get("lobbyChannel") != null else ""
	_lobby = {"joined": false, "channel": _lobby_name if not _lobby_name.is_empty() else null,
		"error": null if not _lobby_name.is_empty() else "no-lobby-channel", "detail": null}

static func timeout_of(_l0: Dictionary) -> int:
	return int(_l0.get("timeoutMs", 0)) if int(_l0.get("timeoutMs", 0)) > 0 else DEFAULT_TIMEOUT_MS

func _join(_l0: Variant) -> Dictionary:
	var _l1: Object = _client.channel(_channel_of(me, ""))
	if _l1 == null:
		return _fail("transport", "the client gave no channel")
	var _l2 := str(await _wait(func(): return await _l1.subscribe(true, func(_m): pass, func(_c): pass)))
	if not _l2.is_empty():
		_leave(_l1)
		return _fail("transport", _l2)
	var _l3: Array = await _wait_pair(func(): return await _l1.get_presence())
	if not str(_l3[0]).is_empty():
		_leave(_l1)
		return _fail("transport", str(_l3[0]))
	if _find(_l3[1], me).is_empty():
		_leave(_l1)
		return _fail("identity-mismatch", "the service does not list '" + me + "' on its own channel; 'me' must be the identity the player token carries")
	_mine = _l1
	if _client.has_signal("reconnected"):
		_client.connect("reconnected", _on_reconnected)
	_start_ticker()
	var _l4 := await set_status(_l0 if _l0 is Dictionary else {})
	if not _l4["ok"]:
		await stop()
		return _l4
	await _join_lobby()
	var _l5 := _result(true)
	_l5["session"] = self
	_l5["status"] = _l4["status"]
	return _l5

func _join_lobby() -> void:
	if _lobby_name.is_empty():
		return
	var _l0: Object = _client.channel(_lobby_name)
	if _l0 == null:
		_lobby["error"] = "transport"
		_lobby["detail"] = "the client gave no channel"
		return
	var _l1 := str(await _wait(func(): return await _l0.subscribe(true, func(_m): pass, func(_c): pass)))
	if not _l1.is_empty():
		_leave(_l0)
		_lobby["error"] = "transport"
		_lobby["detail"] = _l1
		return
	if stopped:
		_leave(_l0)
		_lobby["error"] = "stopped"
		return
	_lobby_ch = _l0
	_lobby["joined"] = true
	_lobby["error"] = null
	_lobby["detail"] = null

func watching() -> int:
	return _watched.size()

func lobby() -> Dictionary:
	return _lobby.duplicate()

func set_status(_l0: Dictionary) -> Dictionary:
	if stopped:
		return _fail("stopped")
	var _l1 := shape(_l0.get("status"), _l0.get("gameId"), _l0.get("roomId"), bool(_l0.get("joinable", false)),
		_l0.get("meta"), _title_game)
	var _l2 := str(await _wait(func(): return await _mine.publish(_l1)))
	if not _l2.is_empty():
		return _fail("transport", _l2)
	_last_own = _l1
	var _l3 := _result(true)
	_l3["status"] = {"status": _l1["status"], "gameId": _l1["gameId"], "roomId": _l1["roomId"],
		"joinable": _l1["joinable"], "meta": _l1["meta"]}
	return _l3

func watch(_l0: Variant) -> Dictionary:
	if stopped:
		return _fail("stopped")
	var _l1: Array = []
	if _l0 is String:
		_l1.append({"personaKey": _l0})
	elif _l0 is Array:
		for _l2 in _l0:
			_l1.append(_l2 if _l2 is Dictionary else {"personaKey": str(_l2) if _l2 != null else ""})
	var _l3 := {"next": 0, "active": 0, "failed": []}
	var _l4 := _Gate.new()
	var _l5 := mini(WATCH_CONCURRENCY, _l1.size())
	if _l5 == 0:
		return _watch_answer(_l3)
	_l3["active"] = _l5
	for _l6 in _l5:
		_watch_worker(_l1, _l3, _l4)
	if not _l4.is_open():
		await TygaZenExit.until(_l4.opened)
	return _watch_answer(_l3)

func _watch_answer(_l0: Dictionary) -> Dictionary:
	var _l1 := _result(_l0["failed"].is_empty())
	_l1["watching"] = _watched.size()
	_l1["failed"] = _l0["failed"]
	return _l1

func _watch_worker(_l0: Array, _l1: Dictionary, _l2: _Gate) -> void:
	while _l1["next"] < _l0.size() and not stopped:
		var _l3: Dictionary = _l0[_l1["next"]]
		_l1["next"] += 1
		var _l4 := await _watch_one(_l3)
		if not _l4.is_empty():
			_l1["failed"].append(_l4)
	_l1["active"] -= 1
	if _l1["active"] == 0:
		_l2.open()

func unwatch(_l0: String) -> Dictionary:
	if not _watched.has(_l0):
		var _l1 := _result(true)
		_l1["watching"] = _watched.size()
		return _l1
	var _l2: Dictionary = _watched[_l0]
	_forget(_l0)
	var _l3 := str(await _wait(func(): return await _l2["ch"].unsubscribe()))
	var _l4 := _result(_l3.is_empty())
	if not _l3.is_empty():
		_l4["error"] = "transport"
		_l4["detail"] = _l3
	_l4["watching"] = _watched.size()
	return _l4

func refresh() -> Dictionary:
	if stopped:
		return _fail("stopped")
	var _l0: Array = []
	for _l1 in _order.duplicate():
		var _l2 := await _sync(_l1)
		if not _l2.is_empty():
			_l0.append({"personaKey": _l1, "error": "transport", "detail": _l2})
	var _l3 := _result(_l0.is_empty())
	_l3["watching"] = _watched.size()
	_l3["failed"] = _l0
	return _l3

func stop() -> Dictionary:
	if stopped:
		return _result(true)
	stopped = true
	if _timer != null:
		_timer.queue_free()
		_timer = null
	if _client != null and _client.has_signal("reconnected") and _client.is_connected("reconnected", _on_reconnected):
		_client.disconnect("reconnected", _on_reconnected)
	var _l0: Array = []
	if _mine != null:
		_l0.append(_mine)
	if _lobby_ch != null:
		_l0.append(_lobby_ch)
		_lobby_ch = null
		_lobby["joined"] = false
	for _l1 in _order:
		_l0.append(_watched[_l1]["ch"])
	_watched.clear()
	_order.clear()
	for c in friend_changed.get_connections():
		friend_changed.disconnect(c["callable"])
	for _l2 in _l0:
		await _wait(func(): return await _l2.unsubscribe())
	return _result(true)

func get_friend(_l0: String) -> Variant:
	return _view(_l0)

func list() -> Array:
	var _l0: Array = []
	for _l1 in _order:
		_l0.append(_view(_l1))
	return _l0

func on(_l0: Callable) -> Callable:
	if not _l0.is_valid():
		return func() -> void: pass
	friend_changed.connect(_l0)
	return func() -> void:
		if friend_changed.is_connected(_l0):
			friend_changed.disconnect(_l0)

func _view(_l0: String) -> Variant:
	if not _watched.has(_l0):
		return null
	var _l1: Dictionary = _watched[_l0]
	var _l2: Variant = _l1["last"]
	if not _l1["online"]:
		return _offline(_l0, _l2["at"] if _l2 != null else null)
	var _l3: Variant = _l2 if _l2 != null and int(_l2["at_ms"]) >= int(_l1["joined_at_ms"]) - CLOCK_SLACK_MS else null
	if _l3 == null:
		var _l4 := _offline(_l0, _l2["at"] if _l2 != null else null)
		_l4["online"] = true
		_l4["status"] = "online"
		return _l4
	return {"personaKey": _l0, "online": true, "status": _l3["status"], "gameId": _l3["gameId"],
		"roomId": _l3["roomId"], "joinable": _l3["joinable"], "meta": _l3["meta"], "statusAt": _l3["at"]}

static func _offline(_l0: String, _l1: Variant) -> Dictionary:
	return {"personaKey": _l0, "online": false, "status": "offline", "gameId": null, "roomId": null, "joinable": false,
		"meta": null, "statusAt": _l1}

func _announce(_l0: String) -> void:
	if not _watched.has(_l0):
		return
	var _l1: Dictionary = _view(_l0)
	var _l2 := JSON.stringify([_l1["online"], _l1["status"], _l1["gameId"], _l1["roomId"], _l1["joinable"], _l1["meta"], _l1["statusAt"]])
	if _l2 == _watched[_l0]["shown"]:
		return
	_watched[_l0]["shown"] = _l2
	friend_changed.emit(_l1)

func _take_message(_l0: String, _l1: Variant) -> void:
	if not (_l1 is Dictionary) or not _watched.has(_l0):
		return
	var _l2: Dictionary = _watched[_l0]
	var m: Variant = _l1.get("message")
	if not (m is Dictionary) or m.get("t") != KIND:
		return
	if str(_l1.get("publisherUserId", "")) != _l0:
		return
	var _l3 := ms(str(_l1.get("timestamp", "")))
	if _l2["last"] != null and _l3 < int(_l2["last"]["at_ms"]):
		return
	var _l4 := shape(m.get("status"), m.get("gameId"), m.get("roomId"), m.get("joinable") is bool and m["joinable"], m.get("meta"), null)
	var _l5 := str(_l1.get("timestamp", "")) if _l1.get("timestamp") != null else ""
	_l2["last"] = {"status": _l4["status"], "gameId": _l4["gameId"], "roomId": _l4["roomId"], "joinable": _l4["joinable"],
		"meta": _l4["meta"], "at": _l5 if not _l5.is_empty() else null, "at_ms": _l3}

func _take_roster(_l0: String, _l1: Variant) -> void:
	if not _watched.has(_l0):
		return
	var _l2 := _find(_l1, _l0)
	_watched[_l0]["online"] = not _l2.is_empty()
	_watched[_l0]["joined_at_ms"] = _join_ms(str(_l2.get("joinedAt", ""))) if not _l2.is_empty() else 0

func _take_change(_l0: String, _l1: Variant) -> void:
	if not (_l1 is Dictionary) or not _watched.has(_l0):
		return
	if str(_l1.get("userId", "")) != _l0:
		return
	if _l1.get("action") == "join":
		_watched[_l0]["online"] = true
		_watched[_l0]["joined_at_ms"] = _join_ms(str(_l1.get("joinedAt", "")))
	elif _l1.get("action") == "leave":
		_watched[_l0]["online"] = false
		_watched[_l0]["joined_at_ms"] = 0

func _sync(_l0: String) -> String:
	if not _watched.has(_l0):
		return ""
	var _l1: Object = _watched[_l0]["ch"]
	var _l2: Array = await _wait_pair(func(): return await _l1.get_presence())
	if not str(_l2[0]).is_empty():
		return str(_l2[0])
	_take_roster(_l0, _l2[1])
	var _l3: Array = await _wait_pair(func(): return await _l1.get_history(_history_count))
	if not str(_l3[0]).is_empty():
		return str(_l3[0])
	if _l3[1] is Array:
		for _l4 in _l3[1]:
			_take_message(_l0, _l4)
	_announce(_l0)
	return ""

func _watch_one(_l0: Dictionary) -> Dictionary:
	var _l1 := str(_l0.get("personaKey", "")) if _l0.get("personaKey") != null else ""
	if _l1.is_empty():
		return {"personaKey": null, "error": "personaKey-required", "detail": null}
	if _l1 == me or _watched.has(_l1):
		return {}
	var _l2 := _channel_of(_l1, str(_l0.get("channel", "")) if _l0.get("channel") != null else "")
	var _l3: Object = _client.channel(_l2)
	if _l3 == null:
		return {"personaKey": _l1, "error": "transport", "detail": "the client gave no channel"}
	var _l4 := {"channel": _l2, "ch": _l3, "online": false, "joined_at_ms": 0, "last": null, "shown": ""}
	_watched[_l1] = _l4
	_order.append(_l1)
	var _l5 := func() -> bool: return _watched.has(_l1) and is_same(_watched[_l1], _l4)
	var _l6 := func(m: Variant) -> void:
		if _l5.call():
			_take_message(_l1, m)
			_announce(_l1)
	var _l7 := func(c: Variant) -> void:
		if _l5.call():
			_take_change(_l1, c)
			_announce(_l1)
	var _l8 := str(await _wait(func(): return await _l3.subscribe(false, _l6, _l7)))
	if _l8.is_empty():
		if not _l5.call():
			_leave(_l3)
			return {}
		_l8 = await _sync(_l1)
		if _l8.is_empty():
			return {}
	if _l5.call():
		_forget(_l1)
	_leave(_l3)
	return {"personaKey": _l1, "error": "transport", "detail": _l8}

func _on_reconnected() -> void:
	if stopped:
		return
	if _last_own != null:
		await _wait(func(): return await _mine.publish(_last_own))
	await refresh()

func _start_ticker() -> void:
	if _reconcile_ms <= 0:
		return
	var _l0 := _host if _host != null else (Engine.get_main_loop() as SceneTree).root if Engine.get_main_loop() is SceneTree else null
	if _l0 == null:
		return
	_timer = Timer.new()
	_timer.name = "TygaZenPresence"
	_timer.wait_time = _reconcile_ms / 1000.0
	_timer.timeout.connect(func() -> void:
		if stopped or _refreshing:
			return
		_refreshing = true
		await refresh()
		_refreshing = false)
	_l0.add_child(_timer)
	_timer.start()

func _channel_of(_l0: String, _l1: String) -> String:
	if not _l1.is_empty():
		return _l1
	if _channel_for.is_valid():
		return str(_channel_for.call(_l0))
	return _prefix + _l0

func _forget(_l0: String) -> void:
	_watched.erase(_l0)
	_order.erase(_l0)

func _leave(_l0: Object) -> void:
	_wait(func(): return await _l0.unsubscribe())

static func _find(_l0: Variant, _l1: String) -> Dictionary:
	if _l0 is Array:
		for _l2 in _l0:
			if _l2 is Dictionary and str(_l2.get("userId", "")) == _l1:
				return _l2
	return {}

static func shape(_l0: Variant, _l1: Variant, _l2: Variant, _l3: bool, _l4: Variant, _l5: Variant) -> Dictionary:
	return {
		"t": KIND, "v": 1,
		"status": _l0 if _l0 is String and not _l0.is_empty() else "online",
		"gameId": _l1 if _l1 is String and not _l1.is_empty() else _l5,
		"roomId": _l2 if _l2 is String and not _l2.is_empty() else null,
		"joinable": _l3,
		"meta": _l4 if _l4 is Dictionary else null,
	}

static func ms(_l0: String) -> int:
	if _l0.is_empty():
		return 0
	var _l1 := _l0.strip_edges()
	var _l2 := 0
	var _l3 := _l1.find(".")
	if _l3 >= 0:
		var _l4 := _l3 + 1
		while _l4 < _l1.length() and _l1[_l4].is_valid_int():
			_l4 += 1
		_l2 = int((_l1.substr(_l3 + 1, _l4 - _l3 - 1) + "000").left(3))
		_l1 = _l1.left(_l3) + _l1.substr(_l4)
	var _l5 := 0
	if _l1.ends_with("Z"):
		_l1 = _l1.trim_suffix("Z")
	elif _l1.length() > 19 and (_l1[19] == "+" or _l1[19] == "-"):
		var _l6 := _l1.substr(19)
		var _l7 := -1 if _l6[0] == "+" else 1
		var _l8 := _l6.substr(1).replace(":", "")
		_l5 = _l7 * (int(_l8.left(2)) * 3600 + int(_l8.substr(2, 2)) * 60)
		_l1 = _l1.left(19)
	var _l9 := Time.get_unix_time_from_datetime_string(_l1)
	if _l9 == 0 and not _l1.begins_with("1970-01-01T00:00:00"):
		return 0
	return (int(_l9) + _l5) * 1000 + _l2

static func _join_ms(_l0: String) -> int:
	var m := ms(_l0)
	return m if m > 0 else NO_JOIN_STAMP

static func _fail(_l0: String, _l1: Variant = null) -> Dictionary:
	var _l2 := _result(false)
	_l2["error"] = _l0
	_l2["detail"] = _l1
	return _l2

static func _result(_l0: bool) -> Dictionary:
	return {"ok": _l0, "error": null, "detail": null, "session": null, "status": null, "watching": 0, "failed": []}

func _wait(_l0: Callable) -> Variant:
	var _l1 := _Gate.new()
	_settle(_l0, _l1)
	var _l2 := Engine.get_main_loop() as SceneTree
	if _l2 != null and not _l1.is_open():
		_l2.create_timer(_timeout_ms / 1000.0, true, false, true).timeout.connect(
			func() -> void: _l1.open("the realtime client did not answer in %d ms" % _timeout_ms))
	if not _l1.is_open():
		await TygaZenExit.until(_l1.opened)
		if not _l1.is_open():
			return "quitting"
	return _l1.value

func _wait_pair(_l0: Callable) -> Array:
	var _l1: Variant = await _wait(_l0)
	if _l1 is Array and _l1.size() == 2:
		return _l1
	return [str(_l1) if _l1 is String and not _l1.is_empty() else "no answer", null]

static func _settle(_l0: Callable, _l1: _Gate) -> void:
	var _l2: Variant = await _l0.call()
	_l1.open(_l2)

class _Gate:
	extends RefCounted
	signal opened
	var value: Variant = null
	var _done := false
	func open(_l0: Variant = null) -> void:
		if _done:
			return
		_done = true
		value = _l0
		opened.emit()
	func is_open() -> bool:
		return _done

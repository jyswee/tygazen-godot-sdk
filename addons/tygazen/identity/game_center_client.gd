class_name TygaZenGameCenterClient
extends RefCounted

const NOT_LIVE := "not_live"
const TRANSPORT := "transport"
const TIMEOUT_SECONDS := 15.0

var config: TygaZenGameCenterConfig
var _host: Node
var last_result: Dictionary = {}

func _init(_l0: TygaZenGameCenterConfig, _l1: Node) -> void:
	config = _l0
	_host = _l1

static func fail(_l0: String, _l1: String = "", _l2: int = 0) -> Dictionary:
	return {"ok": false, "status": _l2, "error": _l0, "detail": _l1, "data": null}

func headers(_l0: PackedStringArray = PackedStringArray()) -> PackedStringArray:
	var _l1 := PackedStringArray(["Accept: application/json"])
	if not config.title_slug.is_empty():
		_l1.append("X-TygaZen-Title: " + config.title_slug)
	if not config.public_client_id.is_empty():
		_l1.append("X-TygaZen-Client: " + config.public_client_id)
	_l1.append_array(_l0)
	return _l1

static func envelope(_l0: int, _l1: String) -> Dictionary:
	var _l2 := _l1.strip_edges()
	var _l3: Variant = JSON.parse_string(_l1) if _l2.begins_with("{") or _l2.begins_with("[") else null
	var _l4 := _l0 >= 200 and _l0 < 300 and _l3 != null
	var _l5 := ""
	if not _l4:
		_l5 = NOT_LIVE if ((_l0 == 404 and _l3 == null) or (_l0 == 200 and _l3 == null)) else "http"
	return {"ok": _l4, "status": _l0, "error": _l5, "detail": "" if _l4 else _l1.left(400), "data": _l3}

const _METHOD_NAMES := {HTTPClient.METHOD_POST: "POST", HTTPClient.METHOD_PATCH: "PATCH", HTTPClient.METHOD_PUT: "PUT",
	HTTPClient.METHOD_DELETE: "DELETE"}

var last_text := ""

func send(_l0: HTTPClient.Method, _l1: String, _l2: String = "", _l3: PackedStringArray = PackedStringArray(),
		cancelled: Callable = Callable()) -> Dictionary:
	if _host == null or not _host.is_inside_tree():
		last_result = fail(TRANSPORT, "TygaZen is not in the scene tree")
		return last_result
	var _l4 := HTTPRequest.new()
	_l4.timeout = 0.0
	_host.add_child(_l4)
	var _l5 := headers(_l3)
	if _l0 == HTTPClient.METHOD_POST or _l0 == HTTPClient.METHOD_PATCH or _l0 == HTTPClient.METHOD_PUT:
		_l5.append("Content-Type: application/json")
	var _l6 := _l4.request(_l1, _l5, _l0, _l2)
	if _l6 != OK:
		_l4.queue_free()
		last_result = fail(TRANSPORT, "request not started: " + error_string(_l6))
		return last_result
	var _l7: Array = []
	var _l8 := Time.get_ticks_msec() + int(TIMEOUT_SECONDS * 1000.0)
	var _l9: Array = []
	_l4.request_completed.connect(func(a: int, _l10: int, _l11: PackedStringArray, _l12: PackedByteArray) -> void: _l9.append([a, _l10, _l11, _l12]))
	while _l9.is_empty():
		if (cancelled.is_valid() and bool(cancelled.call())) or not is_instance_valid(_l4) or not _l4.is_inside_tree():
			if is_instance_valid(_l4):
				_l4.cancel_request()
				_l4.queue_free()
			last_result = fail(CANCELLED)
			return last_result
		if Time.get_ticks_msec() >= _l8:
			_l4.cancel_request()
			_l9.append([HTTPRequest.RESULT_TIMEOUT, 0, PackedStringArray(), PackedByteArray()])
			break
		if await TygaZenExit.frame():
			if is_instance_valid(_l4):
				_l4.cancel_request()
			last_result = fail(CANCELLED)
			return last_result
	_l7 = _l9[0]
	if is_instance_valid(_l4):
		_l4.queue_free()
	if cancelled.is_valid() and bool(cancelled.call()):
		last_result = fail(CANCELLED)
		return last_result
	var _l13: int = _l7[0]
	var _l14: int = _l7[1]
	var _l15: PackedByteArray = _l7[3]
	var _l16: PackedStringArray = _l7[2]
	if _l13 != HTTPRequest.RESULT_SUCCESS:
		last_result = fail(TRANSPORT, "HTTPRequest result " + str(_l13), _l14)
		last_result["headers"] = _l16
		return last_result
	last_text = _l15.get_string_from_utf8()
	last_result = envelope(_l14, last_text)
	last_result["headers"] = _l16
	if not last_result["ok"] and config != null and config.clips_verbose_logging:
		push_warning("[Tygazen] %s %s -> %d %s" % [_METHOD_NAMES.get(_l0, "GET"), _l1, _l14, last_result["error"]])
	return last_result

func _http_get(_l0: String) -> Dictionary:
	return await send(HTTPClient.METHOD_GET, config.base_url() + _l0)

func _http_post(_l0: String, _l1: String) -> Dictionary:
	return await send(HTTPClient.METHOD_POST, config.base_url() + _l0, _l1)

static func _esc(_l0: String) -> String:
	return _l0.replace("\\", "\\\\").replace("\"", "\\\"")

func check_handle(_l0: String) -> Dictionary:
	return await _http_get("/auth/join/handle?u=" + _l0.strip_edges().to_lower().uri_encode())

func board() -> Dictionary:
	return await _http_get("/auth/join/board")

func human_check() -> Dictionary:
	return await _http_get("/auth/join/check")

func _extras(_l0: String, _l1: String, _l2: String, _l3 := true) -> String:
	var _l4 := ""
	var _l5 := _l0 if not _l0.is_empty() else config.return_url
	if _l3 and not _l5.is_empty():
		_l4 += ",\"returnUrl\":\"" + _esc(_l5) + "\""
	if not _l1.is_empty():
		_l4 += ",\"check\":{\"token\":\"" + _esc(_l1) + "\",\"answer\":\"" + _esc(_l2) + "\"}"
	return _l4

func claim(_l0: String, _l1: String, _l2: String, _l3: String, _l4: String,
		return_url := "", check_token := "", check_answer := "") -> Dictionary:
	var _l5 := (config == null or config.guest_token.is_empty()) and not TygaZenSession.adopted_guest_token().is_empty()
	if _l5:
		var _l6 := TygaZenSession.adopted_guest_expiry()
		if _l6 >= 0.0 and _l6 - Time.get_unix_time_from_system() < GUEST_REFRESH_BEFORE_SECONDS:
			await _refresh_guest()
	var _l7 := await _post_claim(_l0, _l1, _l2, _l3, _l4, return_url, check_token, check_answer)
	if _l5 and _guest_expired(_l7) and await _refresh_guest():
		_l7 = await _post_claim(_l0, _l1, _l2, _l3, _l4, return_url, check_token, check_answer)
	if _l7.get("ok") == true and _l7.get("data") is Dictionary and (_l7["data"] as Dictionary).get("ok") == true:
		TygaZenSession.drop_guest()
	return _l7

func _post_claim(_l0: String, _l1: String, _l2: String, _l3: String, _l4: String,
		return_url: String, check_token: String, check_answer: String) -> Dictionary:
	var _l5 := "{"
	_l5 += "\"email\":\"" + _esc(_l2) + "\","
	_l5 += "\"date_of_birth\":\"" + _esc(_l3) + "\","
	_l5 += "\"handle\":\"" + _esc(_l0.strip_edges().to_lower()) + "\","
	_l5 += "\"country\":\"" + _esc(_l1) + "\","
	_l5 += "\"pixel\":" + ("null" if _l4.is_empty() else _l4) + ","
	_l5 += "\"spine\":null"
	_l5 += _extras(return_url, check_token, check_answer)
	var _l6 := config.guest_token if config != null and not config.guest_token.is_empty() \
		else TygaZenSession.adopted_guest_token()
	if not _l6.is_empty():
		_l5 += ",\"guest\":\"" + _esc(_l6) + "\""
	_l5 += "}"
	return await _http_post("/auth/join/claim", _l5)

static func _guest_expired(_l0: Dictionary) -> bool:
	var _l1: Variant = _l0.get("data")
	return int(_l0.get("status", 0)) == 400 and _l1 is Dictionary and str((_l1 as Dictionary).get("field", "")) == "guest" \
		and str((_l1 as Dictionary).get("reason", "")) == "expired"

const GUEST_REFRESH_BEFORE_SECONDS := 60.0
const GUEST_REFRESH_TIMEOUT_SECONDS := 15.0
static var guest_refresh_timeout_override := -1.0

func _refresh_guest() -> bool:
	var _l0: Callable = TygaZenSession.guest_refresh
	if not _l0.is_valid() or _host == null or not _host.is_inside_tree():
		return false
	var _l1 := {"done": false, "answer": null}
	var _l2 := func() -> void:
		var a: Variant = await _l0.call()
		_l1["answer"] = a
		_l1["done"] = true
	_l2.call()
	var _l3 := guest_refresh_timeout_override if guest_refresh_timeout_override >= 0.0 else GUEST_REFRESH_TIMEOUT_SECONDS
	var _l4 := Time.get_ticks_msec() + int(_l3 * 1000.0)
	while not _l1["done"] and Time.get_ticks_msec() < _l4:
		if await TygaZenExit.frame():
			return false
	if not _l1["done"]:
		push_warning("[Tygazen] the guest refresh hook did not answer within %s s; the claim goes on with the guest it has"
			% _l3)
		return false
	return TygaZenSession.adopt_guest(_l1["answer"]) == OK

func resend(_l0: String, _l1 := "", _l2 := "", _l3 := "") -> Dictionary:
	var _l4 := "" if _l3.is_empty() else ",\"resendPass\":\"" + _esc(_l3) + "\""
	return await _http_post("/auth/join/resend",
		"{\"email\":\"" + _esc(_l0) + "\"" + _extras("", _l1, _l2, false) + _l4 + "}")

func login(_l0: String, _l1 := "", _l2 := "", _l3 := "", _l4: Variant = null) -> Dictionary:
	var _l5 := "" if _l4 == null else ",\"seat\":{\"host\":\"" + _esc(str(_l4).strip_edges().to_lower()) + "\"}"
	return await _http_post("/auth/join/login",
		"{\"email\":\"" + _esc(_l0) + "\"" + _extras(_l1, _l2, _l3) + _l5 + "}")

static func refusal(_l0: Dictionary) -> Dictionary:
	var _l1: Variant = _l0.get("data")
	var _l2: Dictionary = _l1 if _l1 is Dictionary else {}
	var _l3: Variant = _l2.get("check")
	var _l4: bool = _l3 is Dictionary and not str(_l3.get("token", "")).is_empty()
	return {
		"message": str(_l2.get("message", "")) if _l2.get("message") != null else "",
		"field": str(_l2.get("field", "")) if _l2.get("field") != null else "",
		"reason": str(_l2.get("reason", "")) if _l2.get("reason") != null else "",
		"retryIn": int(_l2.get("retryIn", 0)) if _l2.get("retryIn") != null else 0,
		"check": _l3 if _l4 else null,
		"status": int(_l0.get("status", 0)),
	}

const POLL_REQUIRED := "poll_required"

func claim_status(_l0: String) -> Dictionary:
	var _l1 := _l0.strip_edges().to_lower()
	if not is_poll_token(_l1):
		last_result = fail(POLL_REQUIRED)
		last_result["data"] = {"ok": false, "reason": POLL_REQUIRED}
		return last_result
	var _l2 := await _http_get("/auth/join/status?poll=" + _l1)
	if _l2.get("ok") == true and _l2.get("data") is Dictionary and str((_l2["data"] as Dictionary).get("status", "")) == "claimed":
		TygaZenSession.drop_guest()
	return _l2

const CODE_FORMAT := "code_format"
const CANCELLED := "cancelled"

func sign_in_with_code(_l0: String, _l1: String, _l2: Callable = Callable()) -> Dictionary:
	var _l3 := _l0.strip_edges().to_lower()
	if not is_poll_token(_l3):
		last_result = fail(POLL_REQUIRED)
		last_result["data"] = {"ok": false, "reason": POLL_REQUIRED}
		return last_result
	var _l4 := ""
	for _l5 in _l1:
		if _l5 >= "0" and _l5 <= "9":
			_l4 += _l5
		elif _l5 != " " and _l5 != "-" and _l5 != "\u00a0":
			_l4 = ""
			break
	if _l4.length() != 6:
		last_result = fail(CODE_FORMAT)
		last_result["data"] = {"ok": false, "reason": CODE_FORMAT}
		return last_result
	var _l6 := await send(HTTPClient.METHOD_POST, config.base_url() + "/auth/join/code",
		"{\"poll\":\"" + _l3 + "\",\"code\":\"" + _l4 + "\"}", PackedStringArray(), _l2)
	if _l6.get("ok") == true:
		TygaZenSession.drop_guest()
	return _l6

const RENEW_SECRET_REQUIRED := "renew_secret_required"

func renew(_l0: String) -> Dictionary:
	if not is_poll_token(_l0):
		last_result = fail(RENEW_SECRET_REQUIRED, "", 400)
		return last_result
	return await _http_post("/auth/join/renew", "{\"renewSecret\":\"" + _l0 + "\"}")

func revoke_renew(_l0: String) -> Dictionary:
	if not is_poll_token(_l0):
		last_result = fail(RENEW_SECRET_REQUIRED, "", 400)
		return last_result
	return await _http_post("/auth/join/renew/revoke", "{\"renewSecret\":\"" + _l0 + "\"}")

static func is_poll_token(_l0: String) -> bool:
	if _l0.length() != 64:
		return false
	for _l1 in _l0:
		if not ((_l1 >= "0" and _l1 <= "9") or (_l1 >= "a" and _l1 <= "f")):
			return false
	return true

const AVATAR_NOT_CONFIGURED := "avatar-not-configured"
static var _warned_no_avatar_proxy := false

func face(_l0: String) -> Dictionary:
	var _l1 := (config.avatar_proxy_url if config != null else "").strip_edges().rstrip("/")
	var _l2 := _l0.strip_edges()
	if _l1.is_empty() or _l2.is_empty():
		if _l1.is_empty() and not _warned_no_avatar_proxy:
			_warned_no_avatar_proxy = true
			push_warning("[Tygazen] faces by handle are OFF: set avatar_proxy_url on your GameCenterConfig to your backend's forward of GET /api/v1/players/<handle>/avatar.")
		last_result = fail(AVATAR_NOT_CONFIGURED if _l1.is_empty() else "handle-required", "")
		last_result["face"] = null
		return last_result
	var _l3: Dictionary = await send(HTTPClient.METHOD_GET, _l1 + "/" + _l2.uri_encode())
	var _l4: Variant = parse_face(last_text) if _l3["ok"] else null
	if _l4 != null and str(_l4["handle"]).is_empty():
		_l4["handle"] = _l2
	_l3["face"] = _l4
	_l3["ok"] = _l4 != null and _l4["ok"]
	if not _l3["ok"] and _l3["error"].is_empty():
		_l3["error"] = "no-face"
	return _l3

static func parse_face(_l0: String) -> Variant:
	if not _l0.strip_edges().begins_with("{"):
		return null
	var _l1: Variant = JSON.parse_string(_l0)
	if not (_l1 is Dictionary):
		return null
	var _l2 := {"url": "", "family": "", "configJson": "", "u64": "", "u128": "", "u256": "", "u512": "", "catalogVersion": ""}
	var a: Variant = _l1.get("avatar")
	if a is Dictionary:
		_l2["url"] = _str(a.get("url"))
		_l2["family"] = _str(a.get("family"))
		if a.get("config") is Dictionary:
			_l2["configJson"] = _object_at(_object_at(_l0, "avatar"), "config")
		if a.get("urls") is Dictionary:
			for _l3 in ["64", "128", "256", "512"]:
				_l2["u" + _l3] = _str(a["urls"].get(_l3))
	return {"ok": not _l2["url"].is_empty(), "handle": _str(_l1.get("handle")), "avatar": _l2}

static func _object_at(_l0: String, _l1: String) -> String:
	var _l2 := "\"" + _l1 + "\""
	var _l3 := _l0.find(_l2)
	while _l3 >= 0:
		var _l4 := _l3 + _l2.length()
		while _l4 < _l0.length() and _l0[_l4] in [" ", "\t", "\n", "\r"]:
			_l4 += 1
		if _l4 < _l0.length() and _l0[_l4] == ":":
			_l4 += 1
			while _l4 < _l0.length() and _l0[_l4] in [" ", "\t", "\n", "\r"]:
				_l4 += 1
			if _l4 >= _l0.length() or _l0[_l4] != "{":
				return ""
			var _l5 := 0
			var _l6 := false
			var _l7 := _l4
			while _l7 < _l0.length():
				var _l8 := _l0[_l7]
				if _l6:
					if _l8 == "\\":
						_l7 += 1
					elif _l8 == "\"":
						_l6 = false
				elif _l8 == "\"":
					_l6 = true
				elif _l8 == "{":
					_l5 += 1
				elif _l8 == "}":
					_l5 -= 1
					if _l5 == 0:
						return _l0.substr(_l4, _l7 - _l4 + 1)
				_l7 += 1
			return ""
		_l3 = _l0.find(_l2, _l3 + 1)
	return ""

static func _str(_l0: Variant) -> String:
	return "" if _l0 == null else str(_l0)

func face_by_persona(_l0: String) -> Dictionary:
	return await _http_get("/auth/join/face?personaKey=" + _l0.uri_encode())

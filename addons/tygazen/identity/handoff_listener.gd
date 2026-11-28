class_name TygaZenHandoffListener
extends Node

signal code_received(code: String, query: Dictionary)
signal failed(error: String, query: Dictionary)
signal timed_out
signal stopped

const DEFAULT_PATH := "/signin"
const MAX_REQUEST_BYTES := 16384
const PEER_MSEC := 5000

var path := DEFAULT_PATH
var expected_state := ""
var timeout_seconds := 120.0
var title := ""
var landing_html := ""
var port := 0
var return_to := ""
var code := ""

var _server: TCPServer
var _peers: Array = []
var _deadline_msec := 0
var _done := false

func start(_l0: int = 0) -> Dictionary:
	stop()
	_server = TCPServer.new()
	var _l1 := _server.listen(_l0, "127.0.0.1")
	if _l1 != OK:
		_server = null
		return {"ok": false, "port": 0, "returnTo": "", "error": "listen-failed", "detail": error_string(_l1)}
	port = _server.get_local_port()
	return_to = "http://127.0.0.1:%d%s" % [port, path]
	code = ""
	_done = false
	_deadline_msec = Time.get_ticks_msec() + int(timeout_seconds * 1000.0)
	set_process(true)
	return {"ok": true, "port": port, "returnTo": return_to, "error": ""}

func listening() -> bool:
	return _server != null

func stop() -> void:
	if _server == null:
		return
	for _l0 in _peers:
		_l0["peer"].disconnect_from_host()
	_peers.clear()
	_server.stop()
	_server = null
	set_process(false)
	stopped.emit()

func _exit_tree() -> void:
	stop()

func _process(_l0: float) -> void:
	if _server == null:
		return
	var _l1 := Time.get_ticks_msec()
	while _server.is_connection_available():
		var _l2 := _server.take_connection()
		if _l2 != null:
			_l2.set_no_delay(true)
			_peers.append({"peer": _l2, "buf": PackedByteArray(), "t": _l1, "closing": false})
	for _l3 in _peers.duplicate():
		var _l2: StreamPeerTCP = _l3["peer"]
		if _l3["closing"]:
			_l2.disconnect_from_host()
			_peers.erase(_l3)
			continue
		_l2.poll()
		var _l4 := _l2.get_available_bytes()
		if _l4 > 0:
			var _l5: Array = _l2.get_partial_data(_l4)
			if _l5[0] == OK:
				_l3["buf"].append_array(_l5[1])
		var _l6: PackedByteArray = _l3["buf"]
		var _l7 := _l6.get_string_from_utf8()
		if _l7.find("\r\n\r\n") >= 0 or _l7.find("\n\n") >= 0:
			var _l8 := handle_request(_l7)
			_write(_l2, _l8)
			_l3["closing"] = true
			if not _l8["code"].is_empty():
				if not _done:
					_done = true
					code = _l8["code"]
					code_received.emit(code, _l8["query"])
			elif _l8["error"] in ["state-mismatch"] or (_l8["status"] == 200 and not _l8["error"].is_empty()):
				failed.emit(_l8["error"], _l8["query"])
		elif _l6.size() > MAX_REQUEST_BYTES:
			_write(_l2, {"status": 413, "body": _page("Too large", "That request was not a sign-in redirect."), "code": "", "error": "too-large", "query": {}})
			_l3["closing"] = true
		elif _l1 - int(_l3["t"]) > PEER_MSEC or (_l4 == 0 and _l2.get_status() != StreamPeerTCP.STATUS_CONNECTED):
			_l2.disconnect_from_host()
			_peers.erase(_l3)
	if _done:
		if _peers.is_empty():
			stop()
	elif _l1 >= _deadline_msec:
		timed_out.emit()
		stop()

func handle_request(_l0: String) -> Dictionary:
	var _l1 := parse_http(_l0)
	var _l2 := {"status": 400, "body": "", "code": "", "error": "", "query": _l1["query"]}
	if str(_l1["method"]).is_empty() or str(_l1["path"]).is_empty():
		_l2["error"] = "bad-request"
		_l2["body"] = _page("Bad request", "That was not a sign-in redirect.")
		return _l2
	if _l1["path"] != path:
		_l2["status"] = 404
		_l2["error"] = "not-found"
		_l2["body"] = _page("Not here", "Nothing to see at this address.")
		return _l2
	if not (_l1["method"] in ["GET", "HEAD"]):
		_l2["status"] = 405
		_l2["error"] = "method-not-allowed"
		_l2["body"] = _page("Not allowed", "The sign-in redirect is a GET.")
		return _l2
	var _l3: Dictionary = _l1["query"]
	if not expected_state.is_empty() and str(_l3.get("state", "")) != expected_state:
		_l2["error"] = "state-mismatch"
		_l2["body"] = _page("Not this game", "This sign-in did not start from the game that is running. Go back to the game and start again.")
		return _l2
	var _l4 := str(_l3.get("code", "")).strip_edges()
	if _l4.is_empty():
		var _l5 := str(_l3.get("error", ""))
		if _l5.is_empty():
			_l2["error"] = "no-code"
			_l2["body"] = _page("No code", "The sign-in redirect carried no code. Go back to the game and start again.")
		else:
			_l2["status"] = 200
			_l2["error"] = _l5
			_l2["body"] = _page("Sign-in did not finish", "The sign-in page answered: " + _l5.xml_escape() + ". Go back to the game and try again.")
		return _l2
	_l2["status"] = 200
	_l2["code"] = _l4
	_l2["body"] = landing_html if not landing_html.is_empty() else _page("You're signed in" + ("" if title.is_empty() else " to " + title.xml_escape()), "You can close this tab and go back to the game.")
	return _l2

static func parse_http(_l0: String) -> Dictionary:
	var _l1 := {"method": "", "target": "", "path": "", "query": {}, "headers": {}, "body": ""}
	var _l2 := _l0.find("\r\n\r\n")
	var _l3 := 4
	if _l2 < 0:
		_l2 = _l0.find("\n\n")
		_l3 = 2
	var _l4 := _l0 if _l2 < 0 else _l0.substr(0, _l2)
	_l1["body"] = "" if _l2 < 0 else _l0.substr(_l2 + _l3)
	var _l5 := _l4.replace("\r\n", "\n").split("\n")
	if _l5.is_empty():
		return _l1
	var _l6 := _l5[0].strip_edges().split(" ", false)
	if _l6.size() < 2 or not _l6[0].is_valid_identifier():
		return _l1
	_l1["method"] = _l6[0].to_upper()
	_l1["target"] = _l6[1]
	_l1["path"] = _l6[1].get_slice("?", 0)
	if _l6[1].contains("?"):
		_l1["query"] = parse_query(_l6[1].substr(_l6[1].find("?") + 1))
	for _l7 in range(1, _l5.size()):
		var _l8 := _l5[_l7]
		var _l9 := _l8.find(":")
		if _l9 > 0:
			_l1["headers"][_l8.substr(0, _l9).strip_edges().to_lower()] = _l8.substr(_l9 + 1).strip_edges()
	return _l1

static func parse_query(_l0: String) -> Dictionary:
	var _l1 := {}
	for _l2 in _l0.split("&", false):
		var _l3 := _l2.find("=")
		var _l4 := _l2 if _l3 < 0 else _l2.substr(0, _l3)
		var _l5 := "" if _l3 < 0 else _l2.substr(_l3 + 1)
		_l1[_l4.replace("+", " ").uri_decode()] = _l5.replace("+", " ").uri_decode()
	return _l1

static func _page(_l0: String, _l1: String) -> String:
	return "<!doctype html><html><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width\"><title>" \
		+ _l0 + "</title><style>body{font-family:system-ui,sans-serif;background:#111;color:#eee;display:flex;min-height:100vh;" \
		+ "align-items:center;justify-content:center;margin:0}main{text-align:center;padding:24px}h1{font-size:1.4rem}</style>" \
		+ "</head><body><main><h1>" + _l0 + "</h1><p>" + _l1 + "</p></main></body></html>"

static func _write(_l0: StreamPeerTCP, _l1: Dictionary) -> void:
	var _l2 := {200: "OK", 400: "Bad Request", 404: "Not Found", 405: "Method Not Allowed", 413: "Payload Too Large"}
	var _l3: String = str(_l1["body"])
	var _l4 := _l3.to_utf8_buffer()
	var _l5 := "HTTP/1.1 %d %s\r\nContent-Type: text/html; charset=utf-8\r\nContent-Length: %d\r\nCache-Control: no-store\r\nConnection: close\r\n\r\n" \
		% [int(_l1["status"]), _l2.get(int(_l1["status"]), "OK"), _l4.size()]
	var _l6 := _l5.to_utf8_buffer()
	_l6.append_array(_l4)
	_l0.put_data(_l6)

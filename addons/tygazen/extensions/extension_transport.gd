class_name TygaZenExtensionTransport
extends RefCounted

static func not_configured(_l0: String) -> Dictionary:
	return TygaZenGameCenterClient.fail(_l0 + "-not-configured",
		"set TygaZenGameCenterConfig." + _l0 + "_proxy_url to your backend, or run editor/server tooling with "
		+ "TYGAZEN_GAME_KEY. A key must never ship in a player build.")

static func refuse(_l0: String) -> Dictionary:
	return TygaZenGameCenterClient.fail(_l0)

static func esc(_l0: String) -> String:
	return _l0.uri_encode()

static func fetch(_l0: TygaZenGameCenterClient, _l1: String, _l2: String, _l3: String,
		path: String, body: String = "", method: int = -1, game_key := "") -> Dictionary:
	if _l0 == null or _l0.config == null:
		return TygaZenGameCenterClient.fail(_l1 + "-not-configured", "TygaZen.Init was not called")
	var _l4 := _l0.config
	var _l5 := ""
	var _l6 := PackedStringArray()
	var _l7 := _l2.strip_edges()
	var _l8 := game_key.strip_edges() if TygaZenClipsRuntime.tooling_allowed() else ""
	if not _l8.is_empty():
		_l5 = _l4.base_url() + _l3 + path
		_l6.append("Authorization: Bearer " + _l8)
	elif not _l7.is_empty():
		_l5 = _l7.trim_suffix("/") + path
		var _l9 := str(_l4.player_token.call()) if _l4.player_token.is_valid() else ""
		if not _l9.is_empty():
			_l6.append("Authorization: Bearer " + _l9)
	else:
		var _l10 := TygaZenClipsRuntime.tooling_game_key()
		if _l10.is_empty():
			return not_configured(_l1)
		_l5 = _l4.base_url() + _l3 + path
		_l6.append("Authorization: Bearer " + _l10)
	if method < 0:
		method = HTTPClient.METHOD_POST if not body.is_empty() else HTTPClient.METHOD_GET
	var _l11: Dictionary = await _l0.send(method, _l5, body, _l6)
	if _l11["status"] == 202 and _l11["data"] != null:
		_l11["ok"] = true
		_l11["error"] = ""
	if not _l11["ok"] and _l11["error"] == "http":
		var _l12 := ""
		if _l11["data"] is Dictionary and _l11["data"].get("error") is String:
			_l12 = _l11["data"]["error"]
		_l11["error"] = "http " + str(_l11["status"]) + (": " + _l12 if not _l12.is_empty() else "")
	if _l11["ok"]:
		_l11["data"] = integral(_l11["data"])
	return _l11

static func read(_l0: TygaZenGameCenterClient, _l1: String, _l2: String, _l3: String,
		proxy_suffix: String, public_path: String, query: String, not_configured_detail := "", keyless := false) -> Dictionary:
	if _l0 == null or _l0.config == null:
		return TygaZenGameCenterClient.fail(_l1 + "-not-configured", "TygaZen.Init was not called")
	var _l4 := _l0.config
	var _l5 := ("?" + query) if not query.is_empty() else ""
	var _l6 := ""
	var _l7 := PackedStringArray()
	var _l8 := "" if keyless else _l3.strip_edges()
	var _l9 := "" if keyless else TygaZenClipsRuntime.tooling_game_key()
	if not _l8.is_empty():
		_l6 = _l8.trim_suffix("/") + proxy_suffix + _l5
		var _l10 := str(_l4.player_token.call()) if _l4.player_token.is_valid() else ""
		if not _l10.is_empty():
			_l7.append("Authorization: Bearer " + _l10)
	elif not _l9.is_empty():
		_l6 = _l4.base_url() + _l2 + _l5
		_l7.append("Authorization: Bearer " + _l9)
	elif not public_path.is_empty():
		if _l4.title_slug.is_empty():
			return TygaZenGameCenterClient.fail("title-required",
				"the keyless read names the title by TygaZenGameCenterConfig.title_slug")
		_l6 = _l4.base_url() + public_path + "?title=" + esc(_l4.title_slug) + (("&" + query) if not query.is_empty() else "")
	else:
		if not not_configured_detail.is_empty():
			return TygaZenGameCenterClient.fail(_l1 + "-not-configured", not_configured_detail)
		return not_configured(_l1)
	var _l11: Dictionary = await _l0.send(HTTPClient.METHOD_GET, _l6, "", _l7)
	if not _l11["ok"] and _l11["error"] == "http":
		var _l12 := ""
		if _l11["data"] is Dictionary and _l11["data"].get("error") is String:
			_l12 = _l11["data"]["error"]
		_l11["error"] = "http " + str(_l11["status"]) + (": " + _l12 if not _l12.is_empty() else "")
	if _l11["ok"]:
		_l11["data"] = integral(_l11["data"])
	return _l11

static func integral(_l0: Variant, _l1 := "") -> Variant:
	if _l0 is float and _l1 != "lat" and _l1 != "lng" and is_equal_approx(_l0, roundf(_l0)) and absf(_l0) < 9.0e15:
		return int(_l0)
	if _l0 is Dictionary:
		for _l2 in _l0.keys():
			_l0[_l2] = integral(_l0[_l2], str(_l2))
	elif _l0 is Array:
		for _l3 in _l0.size():
			_l0[_l3] = integral(_l0[_l3], _l1)
	return _l0

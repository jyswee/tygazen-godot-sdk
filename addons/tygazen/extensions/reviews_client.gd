class_name TygaZenReviewsClient
extends RefCounted

const MODULE := "reviews"
const PREFIX := "/api/v1/reviews"
const BODY_MIN := 3
const BODY_MAX := 2000
const TITLE_MAX := 80
const MINE_PAGES := 10

var client: TygaZenGameCenterClient

func _init(_l0: TygaZenGameCenterClient) -> void:
	client = _l0

func _base() -> String:
	return client.config.reviews_proxy_url if client != null and client.config != null else ""

static func list_query(_l0: int, _l1: int, _l2 := "") -> String:
	var _l3 := "page=" + str(maxi(1, _l0)) + "&limit=" + str(maxi(1, mini(100, _l1)))
	var _l4 := _l2.strip_edges().to_lower()
	if not _l4.is_empty():
		_l3 += "&author=" + TygaZenExtensionTransport.esc(_l4)
	return _l3

func list(_l0 := 1, _l1 := 20, _l2 := false, _l3 := "") -> Dictionary:
	var _l4: Dictionary = await TygaZenExtensionTransport.read(client, MODULE, PREFIX, _base(), "", PREFIX + "/public",
		list_query(_l0, _l1, _l3), "", _l2)
	if _l4["ok"]:
		if _l4["data"] is Dictionary:
			_l4["data"] = page_of(_l4["data"])
		else:
			return TygaZenGameCenterClient.fail("malformed", "the answer is not a page", int(_l4["status"]))
	return _l4

func summary(_l0 := false) -> Dictionary:
	var _l1: Dictionary = await list(1, 1, _l0)
	if _l1["ok"]:
		_l1["data"] = _l1["data"]["aggregate"]
	return _l1

func mine(_l0: String) -> Dictionary:
	if _l0.is_empty():
		return TygaZenExtensionTransport.refuse("personaKey-required")
	var _l1 := _l0 if TygaZenWishlistClient.is_persona_key(_l0) else ""
	for _l2 in range(1, MINE_PAGES + 1):
		var _l3: Dictionary = await list(_l2, 100, false, _l1)
		if not _l3["ok"]:
			return _l3
		var _l4: Dictionary = _l3["data"]
		var _l5: Variant = _find(_l4["reviews"], _l0)
		if _l5 == null:
			_l5 = _find(_l4["publisherNotes"], _l0)
		if _l5 != null:
			_l3["data"] = {"review": _l5}
			return _l3
		if not _l4["hasMore"]:
			break
		if filtered(_l4, _l1) and _l2 >= int(_l4.get("totalPages", _l2)):
			break
	return {"ok": true, "status": 200, "error": "", "detail": "", "data": {"review": null}}

static func filtered(_l0: Variant, _l1: String) -> bool:
	if _l1.is_empty() or not (_l0 is Dictionary):
		return false
	var _l2: Variant = _l0.get("author")
	if _l2 is Dictionary:
		_l2 = _l2.get("personaKey")
	return _l2 is String and _l2.to_lower() == _l1.to_lower()

func submit(_l0: String, _l1: int, _l2: String, _l3: String) -> Dictionary:
	var _l4 := submit_refusal(_l0, _l1, _l2, _l3)
	if not _l4.is_empty():
		return TygaZenExtensionTransport.refuse(_l4)
	return await TygaZenExtensionTransport.fetch(client, MODULE, _base(), PREFIX, "",
		submit_body(_l0, _l1, _l2, _l3))

static func submit_refusal(_l0: String, _l1: int, _l2: String, _l3: String) -> String:
	if _l0.is_empty():
		return "personaKey-required"
	if _l1 < 1 or _l1 > 5:
		return "rating-invalid"
	var _l4 := TygaZenSafetyClient.utf16_length(_l3.strip_edges())
	if _l4 < BODY_MIN or _l4 > BODY_MAX:
		return "body-invalid"
	if TygaZenSafetyClient.utf16_length(_l2.strip_edges()) > TITLE_MAX:
		return "title-too-long"
	return ""

static func submit_body(_l0: String, _l1: int, _l2: String, _l3: String) -> String:
	var _l4 := {"personaKey": _l0, "rating": _l1}
	var _l5 := _l2.strip_edges()
	if not _l5.is_empty():
		_l4["title"] = _l5
	_l4["body"] = _l3.strip_edges()
	return JSON.stringify(_l4, "", false)

func remove(_l0: String) -> Dictionary:
	if _l0.is_empty():
		return TygaZenExtensionTransport.refuse("personaKey-required")
	return await TygaZenExtensionTransport.fetch(client, MODULE, _base(), PREFIX, "",
		JSON.stringify({"personaKey": _l0}, "", false), HTTPClient.METHOD_DELETE)

static func page_of(_l0: Dictionary) -> Dictionary:
	for _l1 in ["reviews", "publisherNotes"]:
		if not (_l0.get(_l1) is Array):
			_l0[_l1] = []
		var list: Array = _l0[_l1]
		for _l2 in list.size():
			list[_l2] = review_of(list[_l2])
	var _l3: Variant = _l0.get("aggregate")
	_l0["aggregate"] = aggregate_of(_l3 if _l3 is Dictionary else {})
	for _l1 in ["page", "limit", "totalPages"]:
		_l0[_l1] = int(_l0[_l1]) if _l0.get(_l1) is int or _l0.get(_l1) is float else 0
	_l0["hasMore"] = _l0.get("hasMore") == true
	return _l0

static func review_of(_l0: Variant) -> Dictionary:
	var _l1: Dictionary = _l0 if _l0 is Dictionary else {}
	if not (_l1.get("author") is Dictionary):
		_l1["author"] = {}
	var _l2: Variant = _l1.get("badges")
	var _l3: Dictionary = _l2 if _l2 is Dictionary else {}
	for _l4 in ["founder", "verifiedBuyer", "publisher"]:
		_l3[_l4] = _l3.get(_l4) == true
	_l1["badges"] = _l3
	return _l1

static func aggregate_of(_l0: Dictionary) -> Dictionary:
	for _l1 in ["count", "ratedCount"]:
		_l0[_l1] = int(_l0[_l1]) if _l0.get(_l1) is int or _l0.get(_l1) is float else 0
	for _l1 in ["average", "averageStars"]:
		_l0[_l1] = float(_l0[_l1]) if _l0.get(_l1) is int or _l0.get(_l1) is float else 0.0
	if not (_l0.get("distribution") is Dictionary):
		_l0["distribution"] = {}
	var _l2: Variant = _l0.get("badges")
	var _l3: Dictionary = _l2 if _l2 is Dictionary else {}
	for _l1 in ["founders", "verifiedBuyers"]:
		_l3[_l1] = int(_l3[_l1]) if _l3.get(_l1) is int or _l3.get(_l1) is float else 0
	_l0["badges"] = _l3
	return _l0

static func _find(list: Array, _l0: String) -> Variant:
	for _l1 in list:
		if _l1 is Dictionary and _l1.get("author") is Dictionary and str(_l1["author"].get("personaKey", "")) == _l0:
			return _l1
	return null

class_name TygaZenSeat
extends RefCounted

const SEAT_HOST_UNKNOWN := "seat_host_unknown"
const SEAT_SELF := "seat_self"
const WRONG_CODE := "wrong_code"
const TOO_MANY_TRIES := "too_many_tries"
const CODE_EXPIRED := "code_expired"

var _client: TygaZenGameCenterClient
var is_guest := false
var session_id := ""
var poll := ""
var sent_to := ""
var resend_pass := ""
var callsign := ""
var handle := ""
var persona_key := ""
var avatar_url := ""

func _init(_l0: TygaZenGameCenterClient = null) -> void:
	_client = _l0

func avatar() -> Texture2D:
	if not is_guest:
		return null
	var _l0 := Engine.get_main_loop() as SceneTree
	var _l1: Node = _l0.root.get_node_or_null("TygaZen") if _l0 != null else null
	if _l1 != null:
		return _l1.Avatar.Placeholder()
	return TygaZenPixelArtRenderer.texture(TygaZenPixelArtRenderer.placeholder_config())

static func email_code(_l0: TygaZenGameCenterClient, _l1: String, _l2: String, _l3 := "",
		return_url := "", check_token := "", check_answer := "") -> Dictionary:
	var _l4: Dictionary = await _l0.login(_l1, return_url, check_token, check_answer, _l2)
	var _l5: Dictionary = _l4["data"] if _l4.get("data") is Dictionary else {}
	_l4["seat"] = null
	if _l4.get("ok", false) and _l5.get("ok", true) != false:
		var _l6 := TygaZenSeat.new(_l0)
		_l6.session_id = _l3
		_l6.poll = _s(_l5.get("poll"))
		_l6.sent_to = _s(_l5.get("sentTo"))
		_l6.resend_pass = _s(_l5.get("resendPass"))
		_l4["seat"] = _l6
	return _l4

static func guest(_l0: String, _l1 := "") -> TygaZenSeat:
	var _l2 := TygaZenSeat.new(null)
	_l2.is_guest = true
	_l2.callsign = _l0.strip_edges()
	_l2.session_id = _l1
	return _l2

func redeem(_l0: String) -> Dictionary:
	if _client == null:
		return _refused(TygaZenGameCenterClient.POLL_REQUIRED, "", 0, 0, 0)
	var _l1: Dictionary = await _client.sign_in_with_code(poll, _l0)
	var _l2: Variant = _l1.get("data")
	if _l2 is Dictionary and _l2.get("renewSecret") != null and not str(_l2["renewSecret"]).is_empty():
		var _l3 := str(_l2["renewSecret"])
		_l2.erase("renewSecret")
		_l2.erase("renewExpiresAt")
		await _client.revoke_renew(_l3)
	var _l4 := answered(_l1)
	if _l4["ok"]:
		handle = _s(_l4["handle"])
		persona_key = _s(_l4["persona_key"])
		avatar_url = _s(_l4["avatar_url"])
	return _l4

static func answered(_l0: Dictionary) -> Dictionary:
	var _l1: Variant = _l0.get("data")
	var _l2 := int(_l0.get("status", 0))
	if _l0.get("ok", false) and _l1 is Dictionary and _l1.get("ok", true) != false and str(_l1.get("status", "")) == "claimed" \
			and _l1.get("player") is Dictionary:
		var _l3: Dictionary = _l1["player"]
		return {"ok": true, "handle": _s(_l3.get("handle")), "persona_key": _or_null(_l3.get("personaKey")),
			"avatar_url": _or_null(_l3.get("avatarUrl")), "return_code": _or_null(_l1.get("code")),
			"code_ttl_ms": int(_l1.get("codeTtlMs", 0)) if _l1.get("codeTtlMs") != null else 0, "http_status": _l2,
			"reason": null, "message": null, "tries_left": 0, "retry_in": 0}
	var _l4 := str(_l0.get("error", ""))
	if not (_l1 is Dictionary):
		return _refused(_l4 if not _l4.is_empty() else "failed", "", 0, 0, _l2)
	var _l5 := _s(_l1.get("reason"))
	if _l5.is_empty():
		_l5 = _l4 if not _l4.is_empty() else "failed"
	return _refused(_l5, _s(_l1.get("message")), int(_l1.get("triesLeft", 0)) if _l1.get("triesLeft") != null else 0,
		int(_l1.get("retryIn", 0)) if _l1.get("retryIn") != null else 0, _l2)

static func _refused(_l0: String, _l1: String, _l2: int, _l3: int, _l4: int) -> Dictionary:
	return {"ok": false, "handle": null, "persona_key": null, "avatar_url": null, "return_code": null, "code_ttl_ms": 0,
		"reason": _l0, "message": _l1, "tries_left": _l2, "retry_in": _l3, "http_status": _l4}

static func _s(_l0: Variant) -> String:
	return "" if _l0 == null else str(_l0)

static func _or_null(_l0: Variant) -> Variant:
	return null if _l0 == null or str(_l0).is_empty() else str(_l0)

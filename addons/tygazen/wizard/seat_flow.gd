class_name TygaZenSeatFlow
extends RefCounted

enum Screen { CHOOSE, INVITE, CODE, SEATED, GUEST }

const CALLSIGN_MAX := 12
const CHOOSE_TITLE := "Take your seat"
const CHOOSE_BODY := "Play as your Tygazen to keep your score and badges, or play as a guest just for fun."
const HAVE_TYGAZEN := "I have a Tygazen"
const AS_GUEST := "Play as guest"
const GUEST_NOTE := "Guest games don't count for anyone."
const BACK := "Back"
const INVITE_TITLE := "Who's playing?"
const WHO_LABEL := "Your Tygazen handle or email"
const WHO_HELPER := "We'll email you a code. Nothing is saved on this device."
const SEND_CODE := "Send code"
const SENDING := "Sending..."
const CODE_TITLE := "Check your email"
const CODE_LABEL := "Code"
const SEATED := "You're in. This seat ends when the game ends."
const PLAY := "Play"
const CALLSIGN_LABEL := "Pick a callsign"
const UNKNOWN_HANDLE := "No Tygazen has that handle."
const FAILED := "Something went wrong. Try again."
const SEND_AGAIN := "Send it again"
const OTHER_EMAIL := "Use another email"
const SIGN_IN := "Sign in"
const SIGNING_IN := "Signing in..."

static func seat_number(_l0: int) -> int:
	return _l0 if _l0 > 1 else 2

static func player(_l0: int) -> String:
	return "Player " + str(seat_number(_l0))

static func code_sent_to(_l0: String) -> String:
	return "We sent a code to " + _l0 + ". It works for 5 minutes, on this device only."

static func callsign_default(_l0: int) -> String:
	return "GUEST " + str(seat_number(_l0))

static func seat_self_line(_l0: int) -> String:
	return "That's Player 1's Tygazen. Player " + str(seat_number(_l0)) + " needs their own."

static func just_sent(_l0: int) -> String:
	return "A code just went out. Try again in " + str(_l0) + " s."

static func send_again_in(_l0: int) -> String:
	return "Send it again in " + str(_l0) + " s"

static func invite_line(_l0: Dictionary, _l1: int) -> String:
	var _l2 := TygaZenGameCenterClient.refusal(_l0)
	var _l3: String = _l2["reason"]
	var _l4: String = _l2["message"]
	var _l5: int = _l2["status"]
	if _l3 == TygaZenSeat.SEAT_SELF:
		return seat_self_line(_l1)
	if _l3 == "unknown_handle":
		return UNKNOWN_HANDLE
	if _l5 == 0 and _l3.is_empty():
		return TygaZenWizardController.CODE_OFFLINE_LINE
	if str(_l0.get("error", "")) == TygaZenGameCenterClient.NOT_LIVE and _l3.is_empty():
		return TygaZenWizardController.CODE_NOT_LIVE_LINE
	var _l6 := not _l4.is_empty() and not _status_line(_l4) and _l4 != TygaZenGameCenterClient.NOT_LIVE
	if _l5 == 429 and int(_l2["retryIn"]) > 0 and not _l6:
		return just_sent(int(_l2["retryIn"]))
	return _l4 if _l6 else FAILED

static func _status_line(_l0: String) -> bool:
	return _l0.length() >= 3 and _l0.substr(0, 3).is_valid_int() and (_l0.length() == 3 or _l0[3] == " ")

static func tidy_callsign(_l0: String, _l1: int) -> String:
	var _l2 := RegEx.create_from_string("\\s+")
	var _l3 := _l2.sub(_l0, " ", true).strip_edges()
	if _l3.length() > CALLSIGN_MAX:
		_l3 = _l3.substr(0, CALLSIGN_MAX)
	_l3 = _l3.to_upper()
	return callsign_default(_l1) if _l3.is_empty() else _l3

signal changed
signal finished(result: Dictionary)

var z: Node
var host := ""
var session_id := ""
var return_url := ""
var seat_index := 2
var screen: int = Screen.CHOOSE
var who := ""
var busy := false
var error := ""
var check_token := ""
var check_question := ""
var check_options: Array[String] = []
var check_required := false
var answer := ""
var check_error := ""
var _check_loaded := false
var _check_loading := false
var seat: TygaZenSeat
var code: TygaZenWizardController
var sent_to := ""
var notice := ""
var code_error := ""
var resending := false
var _resend_after_msec := 0
var redeemed: Dictionary = {}
var callsign := ""
var result: Dictionary = {}
var _gen := 0
var _code_gen := 0
var _gone := false

func _init(_l0: Node, _l1: String, _l2: int, _l3 := "", _l4 := "") -> void:
	z = _l0
	host = _l1
	session_id = _l3
	return_url = _l4
	seat_index = seat_number(_l2)
	callsign = callsign_default(seat_index)

func can_send() -> bool:
	return not busy and not who.strip_edges().is_empty() \
		and not (not check_token.is_empty() and check_required and answer.is_empty())

func can_resend() -> bool:
	return Time.get_ticks_msec() >= _resend_after_msec

func resend_wait() -> int:
	return maxi(0, ceili((_resend_after_msec - Time.get_ticks_msec()) / 1000.0))

func hold_resend(_l0: int) -> void:
	_resend_after_msec = Time.get_ticks_msec() + maxi(0, _l0) * 1000

func dead() -> bool:
	return code != null and not code.code_boxes_enabled()

func ticking() -> bool:
	return screen == Screen.CODE and (not can_resend() or (code != null and code.code_wait_seconds() > 0))

func done() -> bool:
	return not result.is_empty()

func _touch() -> void:
	changed.emit()

func _finish(_l0: Dictionary) -> void:
	if done() or _gone:
		return
	result = _l0
	_code_gen += 1
	_touch()
	finished.emit(_l0)

func _go(_l0: int) -> void:
	screen = _l0
	error = ""
	notice = ""
	code_error = ""
	_touch()

func _cancelled() -> Dictionary:
	return {"ok": false, "cancelled": true, "is_guest": false, "seat_index": seat_index, "seat": null, "handle": null,
		"persona_key": null, "avatar_url": null, "return_code": null, "callsign": null}

func _load_check() -> void:
	if _check_loaded or _check_loading or z == null or z.Client == null:
		return
	_check_loading = true
	var _l0 := _gen
	var _l1: Dictionary = await z.Client.human_check()
	_check_loading = false
	_check_loaded = true
	if _gone or done() or _l0 != _gen:
		return
	var _l2: Dictionary = _l1["data"] if _l1.get("ok", false) and _l1.get("data") is Dictionary else {}
	var _l3: Variant = _l2.get("check")
	_set_check(_l3 if _l3 is Dictionary and not str(_l3.get("token", "")).is_empty() else null)
	check_required = bool(_l2.get("required", false))
	_touch()

func _set_check(_l0: Variant) -> void:
	check_token = ""
	check_question = ""
	check_options.clear()
	answer = ""
	if _l0 is Dictionary:
		check_token = str(_l0["token"])
		check_question = str(_l0.get("question", ""))
		for _l1 in _l0.get("options", []):
			check_options.append(str(_l1))

func _seated_for(_l0: TygaZenSeat) -> void:
	_code_gen += 1
	seat = _l0
	sent_to = _l0.sent_to
	code = TygaZenWizardController.new()
	code.claim_poll = _l0.poll
	hold_resend(TygaZenWizardController.RESEND_COOLDOWN_SECONDS)

func _after_send(_l0: Dictionary) -> void:
	answer = ""
	var _l1: Variant = TygaZenGameCenterClient.refusal(_l0)["check"]
	if _l1 != null:
		_set_check(_l1)
		_check_loaded = true
	else:
		_set_check(null)
		_check_loaded = false

func choose_tygazen() -> void:
	if screen != Screen.CHOOSE or done():
		return
	_go(Screen.INVITE)
	_load_check()

func choose_guest() -> void:
	if screen != Screen.CHOOSE or done():
		return
	_go(Screen.GUEST)

func back() -> void:
	if done():
		return
	match screen:
		Screen.CHOOSE:
			_finish(_cancelled())
		Screen.INVITE:
			_gen += 1
			busy = false
			_go(Screen.CHOOSE)
		Screen.CODE:
			_code_gen += 1
			if code != null and code.code_sending():
				code.reset_code()
			_go(Screen.INVITE)
		Screen.GUEST:
			_go(Screen.CHOOSE)

func set_who(_l0: String) -> void:
	who = _l0.substr(0, 254)
	error = ""
	_touch()

func answer_check(_l0: String) -> void:
	if check_token.is_empty() or not check_options.has(_l0):
		return
	answer = _l0
	check_error = ""
	_touch()

func send() -> void:
	if screen != Screen.INVITE or not can_send() or done():
		return
	busy = true
	error = ""
	check_error = ""
	_touch()
	_gen += 1
	var _l0 := _gen
	var _l1 := check_token if not check_token.is_empty() and not answer.is_empty() else ""
	var _l2 := answer if not _l1.is_empty() else ""
	var _l3: Dictionary = await z.Seat.email_code(who.strip_edges(), host, session_id, return_url, _l1, _l2)
	if _gone or done() or _l0 != _gen:
		return
	busy = false
	_after_send(_l3)
	if _l3.get("seat") != null:
		_seated_for(_l3["seat"])
		_go(Screen.CODE)
		return
	if TygaZenGameCenterClient.refusal(_l3)["field"] == "check":
		check_error = invite_line(_l3, seat_index)
	else:
		error = invite_line(_l3, seat_index)
	_touch()
	if not _check_loaded:
		_load_check()

func type_code(_l0: String) -> bool:
	if code == null:
		return false
	var _l1 := code.type_code(_l0)
	if not code_error.is_empty() and not _l0.is_empty():
		code_error = ""
	_touch()
	if _l1 and code.can_submit_code():
		submit_code.call_deferred()
	return _l1

func submit_code() -> void:
	var _l0 := code
	if screen != Screen.CODE or _l0 == null or not _l0.can_submit_code() or _l0.code_sending() or done():
		return
	_l0.code_sent()
	code_error = ""
	_code_gen += 1
	var _l1 := _code_gen
	_touch()
	var _l2: Dictionary = await seat.redeem(_l0.typed_code)
	if _gone or done() or _l1 != _code_gen or code != _l0:
		return
	if _l2["ok"]:
		redeemed = _l2
		_go(Screen.SEATED)
		return
	var _l3 := str(_l2["reason"]) if _l2["reason"] != null else ""
	var _l4 := _l3 == TygaZenGameCenterClient.NOT_LIVE
	if _l3 in [TygaZenGameCenterClient.NOT_LIVE, TygaZenGameCenterClient.TRANSPORT, "http", "failed"]:
		_l3 = ""
	_l0.code_answered(int(_l2["http_status"]), _l3, int(_l2["tries_left"]), int(_l2["retry_in"]), _l4)
	_touch()

func resend() -> void:
	if screen != Screen.CODE or resending or done():
		return
	if not can_resend():
		code_error = just_sent(resend_wait())
		notice = ""
		_touch()
		return
	resending = true
	code_error = ""
	_touch()
	_gen += 1
	var _l0 := _gen
	var _l1: Dictionary = await z.Seat.email_code(who.strip_edges(), host, session_id, return_url)
	if _gone or done() or _l0 != _gen:
		return
	resending = false
	_after_send(_l1)
	if _l1.get("seat") != null:
		_seated_for(_l1["seat"])
		notice = TygaZenWizardController.RESENT_NOTICE
		code_error = ""
		_touch()
		return
	var _l2 := TygaZenGameCenterClient.refusal(_l1)
	if _l2["field"] == "check":
		_go(Screen.INVITE)
		check_error = invite_line(_l1, seat_index)
		_touch()
		return
	if int(_l2["retryIn"]) > 0:
		hold_resend(int(_l2["retryIn"]))
	code_error = invite_line(_l1, seat_index)
	notice = ""
	_touch()

func other_email() -> void:
	if screen != Screen.CODE or done():
		return
	_code_gen += 1
	who = ""
	_go(Screen.INVITE)

func set_callsign(_l0: String) -> void:
	callsign = _l0.substr(0, CALLSIGN_MAX)
	_touch()

func play() -> void:
	if screen == Screen.SEATED and not redeemed.is_empty():
		var _l0 := redeemed
		_finish({"ok": true, "cancelled": false, "is_guest": false, "seat_index": seat_index, "seat": seat,
			"handle": _l0["handle"], "persona_key": _l0["persona_key"], "avatar_url": _l0["avatar_url"],
			"return_code": _l0["return_code"], "callsign": null})
	elif screen == Screen.GUEST:
		var _l1 := tidy_callsign(callsign, seat_index)
		var _l2 := TygaZenSeat.guest(_l1, session_id)
		_finish({"ok": true, "cancelled": false, "is_guest": true, "seat_index": seat_index, "seat": _l2, "handle": null,
			"persona_key": null, "avatar_url": null, "return_code": null, "callsign": _l1})

func primary() -> void:
	match screen:
		Screen.CHOOSE:
			choose_tygazen()
		Screen.INVITE:
			send()
		Screen.CODE:
			if code != null and not code.code_boxes_enabled():
				resend()
			else:
				submit_code()
		_:
			play()

func destroy() -> void:
	_gone = true
	_gen += 1
	_code_gen += 1

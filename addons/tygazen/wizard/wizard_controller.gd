class_name TygaZenWizardController
extends RefCounted

enum Step { WELCOME = 1, ROLL = 2, CUSTOMISE = 3, HANDLE = 4, BOARD = 5, CLAIM = 6, INBOX = 7, DONE = 8, CODE = 9, BODY = 10, REVEAL = 11,
		LOGIN = 12 }

const TABS: Array[String] = ["skin", "hair", "eyes", "mouth", "clothing", "beard", "hat", "glasses", "accessories"]

static func tab_label(_l0: String) -> String:
	match _l0:
		"clothing": return "Clothes"
		"accessories": return "Extras"
		_: return _l0.capitalize()

static func off_label(_l0: String) -> String:
	match _l0:
		"hair": return "Bald"
		"beard": return "No beard"
		"hat": return "No hat"
		"glasses", "accessories": return "None"
		_: return ""
const DEAL_SIZE := 12
const RESEND_COOLDOWN_SECONDS := 30

var step: int = Step.ROLL
var body_steps := true
var body_kind := TygaZenAvatarLook.FACE_2D
var bodies: Dictionary = {TygaZenAvatarLook.VOXEL: {"idTag": "qr"}}
var body_picks: Dictionary:
	get:
		return bodies[TygaZenAvatarLook.VOXEL]
var config: TygaZenPixelConfig = TygaZenPixelConfig.make("")
var deal: Array[TygaZenPixelConfig] = []
var deal_index := 0
var edit_only := false
var resolved: TygaZenPixelArtRenderer.Resolved
var tab := "skin"
var handle := ""
var country := ""
var country_picked := false
var email := ""
var dob_day := ""
var dob_month := ""
var dob_year := ""
var error := ""
var notice := ""
const RESENT_NOTICE := "We sent a new link and code. Earlier ones no longer work. Check spam if you don't see it."
var code := ""
var via_code := false
var claimed_email := ""
var claim_poll := ""
var resend_pass := ""

var check_token := ""
var check_question := ""
var check_options: Array[String] = []
var check_answer := ""
var check_required := false
var check_loaded := false

func set_check(_l0: String, _l1: String, _l2: Array, _l3: bool) -> void:
	check_token = _l0
	check_question = _l1
	check_options.clear()
	for _l4 in _l2:
		check_options.append(str(_l4))
	check_answer = ""
	check_required = _l3
	check_loaded = true
	_touch()

func clear_check() -> void:
	check_token = ""
	check_question = ""
	check_options.clear()
	check_answer = ""
	check_loaded = false

func answer_check(_l0: String) -> void:
	check_answer = _l0
	_touch()

func has_check_answer() -> bool:
	return not check_token.is_empty() and not check_answer.is_empty()

func check_problem() -> String:
	if check_required and not check_token.is_empty() and check_answer.is_empty() \
			and not (step == Step.INBOX and not resend_pass.is_empty()):
		return "Answer the question first"
	return ""
var sent_to := ""
var resend_after_msec := 0

signal changed

var _seed_source: Callable
var _handle_filter: Callable

func _init(_l0: Callable = Callable(), _l1: Callable = Callable()) -> void:
	_seed_source = _l0
	_handle_filter = _l1
	reroll()

static func new_seed() -> String:
	var _l0 := Crypto.new().generate_random_bytes(16)
	return _l0.hex_encode()

func _draw_seed() -> String:
	return str(_seed_source.call()) if _seed_source.is_valid() else new_seed()

static func tab_options(_l0: String) -> Array[String]:
	if _l0 == "skin":
		return []
	return TygaZenPixelArtCatalog.names(_l0)

static func tab_colors(_l0: String) -> Array[String]:
	return TygaZenPixelArtCatalog.colors(_l0)

static func nullable(_l0: String) -> bool:
	return TygaZenPixelArtRenderer.nullable(_l0)

static func optional(_l0: String) -> bool:
	return TygaZenPixelArtRenderer.optional(_l0)

func spawn() -> void:
	step = Step.ROLL
	_touch()

func reroll() -> void:
	deal.clear()
	for _l0 in range(DEAL_SIZE):
		deal.append(TygaZenPixelConfig.make(_draw_seed()))
	deal_index = 0
	config = deal[0]
	_resolve()

func set_seed(_l0: String) -> void:
	deal.clear()
	deal.append(TygaZenPixelConfig.make(_l0))
	for _l1 in range(1, DEAL_SIZE):
		deal.append(TygaZenPixelConfig.make(_l0 + "-" + str(_l1)))
	deal_index = 0
	config = deal[0]
	_resolve()

func pick_deal(_l0: int) -> void:
	if _l0 < 0 or _l0 >= deal.size():
		return
	deal_index = _l0
	config = deal[_l0]
	_resolve()

func this_is_me() -> void:
	step = Step.CUSTOMISE
	tab = "skin"
	_touch()

func start_edit(_l0: TygaZenPixelConfig) -> void:
	edit_only = true
	if _l0 != null:
		config = _l0
	deal.clear()
	deal.append(config)
	deal_index = 0
	step = Step.CUSTOMISE
	tab = "skin"
	_resolve()

func select_tab(_l0: String) -> void:
	tab = _l0
	_touch()

func set_part(_l0: String, _l1: String) -> void:
	if _l1.is_empty():
		config.set_part_off(_l0)
		config.probabilities.erase(_l0)
	else:
		config.parts[_l0] = _l1
		if optional(_l0):
			config.probabilities[_l0] = 100
	_resolve()

func set_color(_l0: String, _l1: String) -> void:
	if _l1.is_empty():
		config.colors.erase(_l0)
	else:
		config.colors[_l0] = _l1.trim_prefix("#")
	_resolve()

func current_part(_l0: String) -> String:
	return resolved.part(_l0)

func current_color(_l0: String) -> String:
	return resolved.color(_l0).trim_prefix("#")

func is_3d() -> bool:
	return body_steps

func set_body_kind(_l0: String) -> void:
	if TygaZenAvatarLook.is_kind(_l0):
		body_kind = _l0
		_touch()

func customise_next() -> void:
	step = Step.BODY if is_3d() else Step.HANDLE
	_touch()

func choose_body(_l0: String, _l1: String) -> void:
	var _l2: Dictionary = bodies[TygaZenAvatarLook.VOXEL]
	_l2[_l0] = _l1
	if _l0 == "shoe":
		_l2.erase("sole")
	_touch()

func body_next() -> void:
	step = Step.HANDLE
	_touch()

func reveal_done() -> void:
	if step == Step.REVEAL:
		step = Step.DONE
		_touch()

func handle_problem() -> String:
	var _l0 := handle.strip_edges()
	if _l0.length() < 3:
		return "At least 3 characters"
	if _l0.length() > 14:
		return "At most 14 characters"
	for _l1 in _l0:
		var _l2 := _l1.unicode_at(0)
		var _l3 := (_l2 >= 48 and _l2 <= 57) or (_l2 >= 65 and _l2 <= 90) or (_l2 >= 97 and _l2 <= 122) or _l1 == "_"
		if not _l3:
			return "Letters, numbers and _ only"
	if _handle_filter.is_valid() and not bool(_handle_filter.call(_l0)):
		return "Pick a friendlier handle"
	return ""

func handle_valid() -> bool:
	return handle_problem().is_empty()

func thats_me() -> void:
	var _l0 := handle_problem()
	if not _l0.is_empty():
		error = _l0
		_touch()
		return
	error = ""
	step = Step.CLAIM
	_touch()

func claim_it() -> void:
	step = Step.CLAIM
	_touch()

func claim_problem(_l0: Dictionary = Time.get_date_dict_from_system(true)) -> String:
	var _l1 := email.strip_edges()
	var _l2 := _l1.find("@")
	if _l1.is_empty() or _l2 < 1 or _l1.rfind(".") < _l2:
		return "Enter a valid email"
	if not dob_day.strip_edges().is_valid_int() or not dob_month.strip_edges().is_valid_int() or not dob_year.strip_edges().is_valid_int():
		return "Enter your date of birth"
	var _l3 := int(dob_day)
	var _l4 := int(dob_month)
	var _l5 := int(dob_year)
	if _l5 < 1 or _l4 < 1 or _l4 > 12 or _l3 < 1 or _l3 > _days_in_month(_l5, _l4):
		return "That date does not exist"
	var _l6: int = _l0["year"] - _l5
	if _l0["month"] < _l4 or (_l0["month"] == _l4 and _l0["day"] < _l3):
		_l6 -= 1
	if _l6 < 18:
		return "You must be 18 or over"
	return check_problem()

func claim_valid() -> bool:
	return claim_problem().is_empty()

var logging_in := false
var login_only := false

func start_login(_l0: bool = false) -> void:
	logging_in = true
	login_only = login_only or _l0
	error = ""
	step = Step.LOGIN
	_touch()

func start_join() -> void:
	logging_in = false
	login_only = false
	error = ""
	step = Step.ROLL
	_touch()

func login_problem() -> String:
	if not is_email_or_handle(email):
		return "Enter your username or your email"
	return check_problem()

static func is_email_or_handle(_l0: String) -> bool:
	_l0 = _l0.strip_edges()
	if _l0.is_empty():
		return false
	var _l1 := _l0.find("@")
	if _l1 > 0:
		return _l0.rfind(".") > _l1 and _l0.find(" ") < 0
	var _l2 := RegEx.create_from_string("^@?[A-Za-z0-9_]{3,20}$")
	return _l2.search(_l0) != null

func login_valid() -> bool:
	return login_problem().is_empty()

func resume_inbox(_l0: bool, _l1: String, _l2: String, _l3: String) -> void:
	logging_in = _l0
	login_only = _l0
	email = _l1
	claimed_email = _l1
	claim_poll = _l2
	sent_to = _l3
	error = ""
	reset_code()
	step = Step.INBOX
	_touch()

static func _days_in_month(_l0: int, _l1: int) -> int:
	if _l1 == 2:
		var _l2 := (_l0 % 4 == 0 and _l0 % 100 != 0) or _l0 % 400 == 0
		return 29 if _l2 else 28
	return 30 if _l1 in [4, 6, 9, 11] else 31

func dob_iso() -> String:
	return "%s-%s-%s" % [dob_year.strip_edges().lpad(4, "0"), dob_month.strip_edges().lpad(2, "0"), dob_day.strip_edges().lpad(2, "0")]

func can_resend() -> bool:
	return Time.get_ticks_msec() >= resend_after_msec

func resend_wait_seconds() -> int:
	return maxi(0, int(ceil((resend_after_msec - Time.get_ticks_msec()) / 1000.0)))

func sent_magic_link() -> void:
	_sent("")

func resent() -> void:
	_sent(RESENT_NOTICE)

func hold_resend(_l0: int) -> void:
	resend_after_msec = Time.get_ticks_msec() + maxi(0, _l0) * 1000

func _sent(_l0: String) -> void:
	error = ""
	notice = _l0
	reset_code()
	resend_after_msec = Time.get_ticks_msec() + RESEND_COOLDOWN_SECONDS * 1000
	step = Step.INBOX
	_touch()

func different_email() -> void:
	resend_pass = ""
	notice = ""
	reset_code()
	step = Step.LOGIN if logging_in else Step.CLAIM
	_touch()

enum CodeState { IDLE, SENDING, WRONG, EXPIRED, TOO_MANY_TRIES, RATE_LIMITED, TWO_FACTOR, AGE_TO_CONFIRM, SUSPENDED,
	TITLE_MISMATCH, OFFLINE, NOT_LIVE }
enum CodeOutcome { CLAIMED, STAY, DEAD, HANDLE_TAKEN }
const CODE_LENGTH := 6
var typed_code := ""
var code_status: int = CodeState.IDLE
var code_tries_left := -1
var code_retry_in := 0
var _code_retry_after_msec := 0

const CODE_HELPER := "6 digits, from the email."
const CODE_WRONG_LINE := "That code is not right. Check the email and try again."
const CODE_EXPIRED_LINE := "That code has run out. Send a new one."
const CODE_TOO_MANY_LINE := "Too many tries for this code. Send a new one."
const CODE_TWO_FACTOR_LINE := "This account uses two-step sign-in. Open the link in the email instead."
const CODE_AGE_LINE := "Confirm your age first. Open the link in the email instead."
const CODE_OFFLINE_LINE := "Could not reach the server. Check the connection and try again."
const CODE_SUSPENDED_LINE := "This account has been suspended. Contact support if you think this is a mistake."
const CODE_TITLE_MISMATCH_LINE := "This code is for a sign-in started in another game. Go back and sign in again here."
const CODE_NOT_LIVE_LINE := "The game center is not answering. Try again in a minute."
const HANDLE_TAKEN_AWAY := "Someone took that handle while you were away. Pick another and claim again."

func code_offered() -> bool:
	return TygaZenGameCenterClient.is_poll_token(claim_poll.strip_edges().to_lower())

static func code_digits(_l0: String) -> String:
	var _l1 := ""
	for _l2 in _l0:
		if _l2 >= "0" and _l2 <= "9":
			_l1 += _l2
			if _l1.length() == CODE_LENGTH:
				break
	return _l1

static func code_edit(_l0: String, _l1: String) -> String:
	if _l1.length() - _l0.length() < 2:
		return _l1
	var _l2 := 0
	while _l2 < _l0.length() and _l0[_l2] == _l1[_l2]:
		_l2 += 1
	var _l3 := 0
	while _l3 < _l0.length() - _l2 and _l0[_l0.length() - 1 - _l3] == _l1[_l1.length() - 1 - _l3]:
		_l3 += 1
	var _l4 := _l1.substr(_l2, _l1.length() - _l2 - _l3)
	return _l4 if code_digits(_l4).length() == CODE_LENGTH else _l1

func type_code(_l0: String) -> bool:
	var _l1 := typed_code
	typed_code = code_digits(_l0)
	if typed_code != _l1 and typed_code.length() > 0 and code_status in [CodeState.WRONG, CodeState.OFFLINE, CodeState.NOT_LIVE]:
		code_status = CodeState.IDLE
	return typed_code.length() == CODE_LENGTH

func code_boxes_enabled() -> bool:
	return code_status != CodeState.TOO_MANY_TRIES and code_status != CodeState.EXPIRED

func code_sending() -> bool:
	return code_status == CodeState.SENDING

func code_wait_seconds() -> int:
	if code_status != CodeState.RATE_LIMITED:
		return 0
	return maxi(0, int(ceil((_code_retry_after_msec - Time.get_ticks_msec()) / 1000.0)))

func can_submit_code() -> bool:
	return code_offered() and typed_code.length() == CODE_LENGTH and code_status != CodeState.SENDING \
		and code_boxes_enabled() and code_wait_seconds() == 0

func code_sent() -> void:
	code_status = CodeState.SENDING

func reset_code() -> void:
	typed_code = ""
	code_status = CodeState.IDLE
	code_tries_left = -1
	code_retry_in = 0
	_code_retry_after_msec = 0

func code_answered(_l0: int, _l1: String, _l2: int, _l3: int, _l4: bool) -> int:
	if _l0 >= 200 and _l0 < 300:
		code_status = CodeState.IDLE
		return CodeOutcome.CLAIMED
	match _l1:
		"wrong_code":
			typed_code = ""
			code_tries_left = _l2
			if _l2 <= 0:
				code_status = CodeState.TOO_MANY_TRIES
				return CodeOutcome.DEAD
			code_status = CodeState.WRONG
			return CodeOutcome.STAY
		"code_format":
			typed_code = ""
			code_tries_left = -1
			code_status = CodeState.WRONG
			return CodeOutcome.STAY
		"too_many_tries":
			typed_code = ""
			code_status = CodeState.TOO_MANY_TRIES
			return CodeOutcome.DEAD
		"code_expired", "poll_required":
			typed_code = ""
			code_status = CodeState.EXPIRED
			return CodeOutcome.DEAD
		"rate_limited":
			code_retry_in = maxi(0, _l3)
			_code_retry_after_msec = Time.get_ticks_msec() + code_retry_in * 1000
			code_status = CodeState.RATE_LIMITED
			return CodeOutcome.STAY
		"two_factor_required":
			code_status = CodeState.TWO_FACTOR
			return CodeOutcome.STAY
		"age_confirmation_required":
			code_status = CodeState.AGE_TO_CONFIRM
			return CodeOutcome.STAY
		"account_suspended":
			code_status = CodeState.SUSPENDED
			return CodeOutcome.STAY
		"title_mismatch":
			code_status = CodeState.TITLE_MISMATCH
			return CodeOutcome.STAY
		"handle_taken":
			code_status = CodeState.IDLE
			typed_code = ""
			return CodeOutcome.HANDLE_TAKEN
	if _l0 == 410:
		typed_code = ""
		code_status = CodeState.EXPIRED
		return CodeOutcome.DEAD
	if _l0 == 409:
		code_status = CodeState.IDLE
		typed_code = ""
		return CodeOutcome.HANDLE_TAKEN
	code_status = CodeState.NOT_LIVE if _l4 else CodeState.OFFLINE
	return CodeOutcome.STAY

static func code_wait_line(_l0: int) -> String:
	if _l0 <= 0:
		return "Too many tries. Wait a few minutes, then try again."
	var _l1 := maxi(1, int(ceil(_l0 / 60.0)))
	return "Too many tries. Wait " + str(_l1) + (" minute" if _l1 == 1 else " minutes") + ", then try again."

func code_line() -> String:
	match code_status:
		CodeState.WRONG:
			return CODE_WRONG_LINE + ((" " + str(code_tries_left) + (" try left." if code_tries_left == 1 else " tries left."))
				if code_tries_left > 0 and code_tries_left <= 2 else "")
		CodeState.EXPIRED:
			return CODE_EXPIRED_LINE
		CodeState.TOO_MANY_TRIES:
			return CODE_TOO_MANY_LINE
		CodeState.RATE_LIMITED:
			return code_wait_line(code_retry_in)
		CodeState.TWO_FACTOR:
			return CODE_TWO_FACTOR_LINE
		CodeState.AGE_TO_CONFIRM:
			return CODE_AGE_LINE
		CodeState.SUSPENDED:
			return CODE_SUSPENDED_LINE
		CodeState.TITLE_MISMATCH:
			return CODE_TITLE_MISMATCH_LINE
		CodeState.OFFLINE:
			return CODE_OFFLINE_LINE
		CodeState.NOT_LIVE:
			return CODE_NOT_LIVE_LINE
	return CODE_HELPER

func code_line_is_error() -> bool:
	return code_status != CodeState.IDLE and code_status != CodeState.SENDING

func handle_taken_while_away(_l0: String) -> void:
	reset_code()
	notice = ""
	resend_pass = ""
	error = HANDLE_TAKEN_AWAY if _l0.is_empty() else _l0
	step = Step.HANDLE
	_touch()

func claimed(_l0 := false) -> void:
	step = Step.REVEAL if is_3d() and not (via_code or _l0) and not logging_in else Step.DONE
	_touch()

func start_code() -> void:
	step = Step.CODE
	via_code = true
	error = ""
	_touch()

func set_code(_l0: String) -> void:
	code = _l0

func code_clean() -> String:
	var _l0 := ""
	for _l1 in code.strip_edges():
		if _l1 != " " and _l1 != "\t" and _l1 != "\n":
			_l0 += _l1
	return _l0

func code_problem() -> String:
	if code_clean().is_empty():
		return "Type the code from the sign-in page."
	return ""

func back() -> void:
	match step:
		Step.CUSTOMISE:
			if not edit_only:
				step = Step.ROLL
		Step.BODY:
			step = Step.CUSTOMISE
		Step.HANDLE:
			step = Step.BODY if is_3d() else Step.CUSTOMISE
		Step.BOARD, Step.CLAIM:
			step = Step.HANDLE
		Step.INBOX:
			step = Step.LOGIN if logging_in else Step.CLAIM
		Step.LOGIN:
			step = Step.ROLL
	if step == Step.ROLL:
		logging_in = false
	error = ""
	_touch()

func fail(_l0: String) -> void:
	error = _l0
	notice = ""
	_touch()

func hub_pixel_json() -> String:
	return config.hub_json()

func pixel_config_json() -> String:
	return config.full_json()

func _resolve() -> void:
	resolved = TygaZenPixelArtRenderer.resolve(config)
	_touch()

func _touch() -> void:
	changed.emit()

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
var email := ""
var dob_day := ""
var dob_month := ""
var dob_year := ""
var error := ""
var notice := ""
const RESENT_NOTICE := "Link sent again. Check your inbox and spam."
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
		return "Enter your email or your handle"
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
	resend_after_msec = Time.get_ticks_msec() + RESEND_COOLDOWN_SECONDS * 1000
	step = Step.INBOX
	_touch()

func different_email() -> void:
	resend_pass = ""
	notice = ""
	step = Step.LOGIN if logging_in else Step.CLAIM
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

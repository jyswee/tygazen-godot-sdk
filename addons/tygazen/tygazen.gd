extends Node

const VERSION := "0.40.2"
const MY_FACE_FILE := TygaZenWizardScreen.MY_FACE_FILE

var Config: TygaZenGameCenterConfig
var Client: TygaZenGameCenterClient
var Style: TygaZenTheme
var ThemeSet := false
var _look := TygaZenTitleLook.new()
var _listener: TygaZenHandoffListener
var Session: SessionApi
var Events: EventsApi
var Signup: SignupApi
var Avatar: AvatarApi
var Clips: ClipsApi
var Roster: RosterApi
var Graph: GraphApi
var Presence: PresenceApi
var Progress: ProgressApi
var News: NewsApi
var Wishlist: WishlistApi
var Care: CareApi
var Founders: FoundersApi
var Players: PlayersApi
var Title: TitleApi
var Account: AccountApi
var Rooms: RoomsApi
var Safety: SafetyApi
var Reviews: ReviewsApi
var Profile: ProfileApi
var Covers: CoversApi
var Capture: CaptureApi
var Speech: SpeechApi
var Seat: SeatApi

signal face_changed(handle: String)
signal signed_in(player)
signal sign_in_code(player, code: String)
signal signed_out(player)

var _session := TygaZenSession.new()
var _clips: TygaZenClipsRuntime
var _roster: TygaZenRoster
var _capture: TygaZenCaptureRecorder
var _speech: TygaZenSpeech
var _player_token: Callable

func _init() -> void:
	Session = SessionApi.new(self)
	Events = EventsApi.new(self)
	Signup = SignupApi.new(self)
	Avatar = AvatarApi.new(self)
	Clips = ClipsApi.new(self)
	Roster = RosterApi.new(self)
	Graph = GraphApi.new(self)
	Presence = PresenceApi.new(self)
	Progress = ProgressApi.new(self)
	News = NewsApi.new(self)
	Wishlist = WishlistApi.new(self)
	Care = CareApi.new(self)
	Founders = FoundersApi.new(self)
	Players = PlayersApi.new(self)
	Title = TitleApi.new(self)
	Account = AccountApi.new(self)
	Rooms = RoomsApi.new(self)
	Safety = SafetyApi.new(self)
	Reviews = ReviewsApi.new(self)
	Profile = ProfileApi.new(self)
	Covers = CoversApi.new(self)
	Capture = CaptureApi.new(self)
	Speech = SpeechApi.new(self)
	Seat = SeatApi.new(self)

func _enter_tree() -> void:
	TygaZenExit.entered()

func _exit_tree() -> void:
	TygaZenExit.left()

func Init(_l0: TygaZenGameCenterConfig, _l1: TygaZenTheme = null, _l2: Callable = Callable()) -> void:
	TygaZenFoundersWall.forget_last_walls()
	if not _session.signed_out.is_connected(_forget_member_on_device):
		_session.signed_out.connect(_forget_member_on_device)
	if not _session.renew_retired.is_connected(_retire_renew):
		_session.renew_retired.connect(_retire_renew)
	if not signed_in.is_connected(_read_blocks_on_sign_in):
		signed_in.connect(_read_blocks_on_sign_in)
	Config = _l0
	Client = TygaZenGameCenterClient.new(_l0, self)
	Style = _l1 if _l1 != null else TygaZenTheme.default_theme()
	ThemeSet = _l1 != null
	_look.forget()
	if _l2.is_valid():
		_player_token = _l2
	if _player_token.is_valid():
		_l0.player_token = _player_token
	_roster = TygaZenRoster.new(_l0, self)
	if _clips == null and TygaZenClipsRuntime.configured(_l0):
		_clips = TygaZenClipsRuntime.new()
		_clips.name = "Clips"
		_clips.member = _clip_member
		add_child(_clips)
		if not _clips.start(_l0, _player_token):
			_clips.queue_free()
			_clips = null

func ScreenTheme() -> TygaZenTheme:
	return _look.resolve(Style if Style != null else TygaZenTheme.default_theme(), ThemeSet)

func TitleThemed() -> bool:
	return not ThemeSet and _look.served() != null and _look.served().has_chrome()

func ServedTheme() -> TygaZenTitleTheme:
	return _look.served()

func RegisterFont(_l0: String, _l1: Font) -> void:
	_look.register(_l0, _l1)

func register_font(_l0: String, _l1: Font) -> void:
	RegisterFont(_l0, _l1)

func _forget_member_on_device(_l0 = null) -> void:
	TygaZenWizardScreen.clear_my_face()
	TygaZenAvatarLook.clear_draft()
	Safety.Forget()

func _retire_renew(_l0: String) -> void:
	if Client != null and is_inside_tree():
		await Client.revoke_renew(_l0)

func _read_blocks_on_sign_in(p = null) -> void:
	if Config != null and not Config.safety_proxy_url.strip_edges().is_empty() and p != null \
			and not str(p.persona_key).is_empty():
		Safety.Refresh()

func SetPlayerToken(_l0: Variant) -> void:
	if _l0 is Callable:
		_player_token = _l0
	elif _l0 == null or str(_l0).is_empty():
		_player_token = Callable()
	else:
		var _l1 := str(_l0)
		_player_token = func() -> String: return _l1
	if Config != null:
		Config.player_token = _player_token

func Initialised() -> bool:
	return Config != null

func _require() -> void:
	if Config == null:
		push_error("[Tygazen] TygaZen.Init(config) has not been called")

class SessionApi:
	var _z
	func _init(_l0) -> void:
		_z = _l0
	func Current() -> TygaZenSession.PlayerRef:
		return _z._session.current()
	func IsGuest() -> bool:
		return _z._session.is_guest()
	func AdoptGuest(_l0: Variant) -> Error:
		return TygaZenSession.adopt_guest(_l0)
	func Guest() -> Variant:
		return TygaZenSession.adopted_guest()
	var GuestRefresh: Callable:
		get:
			return TygaZenSession.guest_refresh
		set(v):
			TygaZenSession.guest_refresh = v
	func SetGuestRefresh(_l0: Callable) -> void:
		TygaZenSession.guest_refresh = _l0
	func NotYou() -> void:
		ForgetLastPlayer()
		SignOut()
	func LastPlayer() -> TygaZenSession.PlayerRef:
		return _z._session.last_player()
	func ForgetLastPlayer() -> void:
		_z._session.forget_last_player()
	func SignIn(_l0) -> TygaZenSession.PlayerRef:
		var p: TygaZenSession.PlayerRef = _l0 if _l0 is TygaZenSession.PlayerRef else TygaZenSession.PlayerRef.from_dict(_l0)
		if p.persona_key.is_empty():
			p.persona_key = p.id
		_z._session.set_player(p)
		_z.Events.Emit("signedIn", p)
		return p
	func SignOut() -> void:
		TygaZenPendingLink.clear()
		var _l0: TygaZenSession.PlayerRef = _z._session.current()
		_z._session.sign_out()
		_z.Avatar._mine = null
		if _l0 != null:
			_z.Events.Emit("signedOut", _l0)
	func CanRenew() -> bool:
		return _z._session.can_renew()
	func AdoptRenew(_l0: Variant) -> bool:
		return _z._session.adopt_renew(_l0)
	var _last_renew_error := ""
	var _renewing := false
	signal _renewed(code: String)
	func LastRenewError() -> String:
		return _last_renew_error
	func Renew(_l0: Callable = Callable()) -> String:
		var _l1 := ""
		if _renewing:
			_l1 = str(await TygaZenExit.until(_renewed, ""))
		else:
			_renewing = true
			_l1 = await _renew_once()
			_renewing = false
			_renewed.emit(_l1)
		if _l0.is_valid():
			_l0.call(_l1)
		return _l1
	func _renew_once() -> String:
		var _l0: String = _z._session.renew_secret()
		if _l0.is_empty():
			_last_renew_error = "no_renew_secret"
			return ""
		if _z.Client == null:
			_last_renew_error = "renew_failed"
			return ""
		var _l1: Dictionary = await _z.Client.renew(_l0)
		var _l2: Dictionary = _l1["data"] if _l1["data"] is Dictionary else {}
		var _l3 := str(_l2.get("code", "")) if _l2.get("code") != null else ""
		var _l4 := str(_l2.get("renewSecret", "")) if _l2.get("renewSecret") != null else ""
		if int(_l1["status"]) == 404:
			_z._session.drop_renew()
			_last_renew_error = "not_found"
			return ""
		if not _l1["ok"] or _l3.is_empty() or not TygaZenGameCenterClient.is_poll_token(_l4):
			var e := str(_l1["error"])
			if e == "http":
				e = "http " + str(_l1["status"])
			_last_renew_error = e if not e.is_empty() else "renew_failed"
			return ""
		_z._session.keep_renew(_l4)
		_last_renew_error = ""
		if _l2.get("player") is Dictionary and not str(_l2["player"].get("personaKey", "")).is_empty():
			var p := TygaZenSession.PlayerRef.from_dict(_l2["player"])
			_z._session.set_player(p)
			_z.Events.Emit("signInCode", p, _l3)
		return _l3
	func ReadHandoffCode(_l0: PackedStringArray = PackedStringArray()) -> String:
		if _l0.is_empty():
			_l0 = OS.get_cmdline_args()
		for _l1 in _l0:
			if _l1.begins_with("--tygazen-code="):
				return _l1.trim_prefix("--tygazen-code=").strip_edges()
			var _l2: String = _z.Config.deep_link_scheme if _z.Config != null else ""
			if _l1.contains("://") and (_l2.is_empty() or _l1.begins_with(_l2 + "://")):
				var _l3 := _l1.get_slice("?", 1)
				for _l4 in _l3.split("&"):
					if _l4.begins_with("code="):
						return _l4.trim_prefix("code=").uri_decode().strip_edges()
		return ""
	func Handoff(_l0: String) -> Dictionary:
		_z._require()
		if _z.Config == null or _z.Config.handoff_url.strip_edges().is_empty():
			return TygaZenGameCenterClient.fail("handoff-not-configured", "Config.handoff_url is empty: the title's server exchanges the code, never the SDK")
		if _l0.strip_edges().is_empty():
			return TygaZenGameCenterClient.fail("handoff-no-code", "no one-time code")
		var _l1 := JSON.stringify({"code": _l0.strip_edges(), "title": _z.Config.title_slug})
		var _l2: Dictionary = await _z.Client.send(HTTPClient.METHOD_POST, _z.Config.handoff_url.strip_edges(), _l1)
		if not _l2["ok"] or not (_l2["data"] is Dictionary):
			return _l2
		var _l3: Dictionary = _l2["data"]
		if _l3.has("data") and _l3["data"] is Dictionary:
			_l3 = _l3["data"]
		var _l4 := str(_l3.get("personaKey", _l3.get("persona_key", "")))
		if _l4.is_empty():
			_l2["ok"] = false
			_l2["error"] = "handoff-no-persona-key"
			_l2["detail"] = "the exchange answered without a personaKey: nothing to key the member on"
			return _l2
		var p := SignIn({"id": _l4, "handle": str(_l3.get("handle", "")), "personaKey": _l4,
				"profileUrl": str(_l3.get("profileUrl", ""))})
		p.email_verified = bool(_l3.get("email_verified", _l3.get("emailVerified", false)))
		if _l3.get("avatar") is Dictionary:
			_z.Avatar.Remember(_l4, _l3["avatar"])
		_l2["data"] = {"player": p, "personaKey": _l4, "handle": p.handle, "email_verified": p.email_verified,
				"avatar": _l3.get("avatar")}
		return _l2
	func ListenForHandoff(_l0: Callable = Callable(), _l1: Dictionary = {}) -> Dictionary:
		_z._require()
		StopListening()
		var _l2 := TygaZenHandoffListener.new()
		_l2.name = "HandoffListener"
		_l2.title = _z.Style.brand if _z.Style != null else ""
		_l2.timeout_seconds = float(_l1.get("timeoutSeconds", 120.0))
		_l2.expected_state = str(_l1.get("state", ""))
		_l2.path = str(_l1.get("path", TygaZenHandoffListener.DEFAULT_PATH))
		_z.add_child(_l2)
		var _l3 := _l2.start(int(_l1.get("port", 0)))
		if not _l3["ok"]:
			_l2.queue_free()
			return _l3
		_z._listener = _l2
		var _l4 := _l2.timeout_seconds
		_l2.code_received.connect(func(c: String, _l5: Dictionary) -> void:
			var _l6: Dictionary = await Handoff(c)
			_z.Events.Emit("handoff", _l6)
			StopListening()
			if _l0.is_valid():
				_l0.call(_l6))
		_l2.failed.connect(func(e: String, _l7: Dictionary) -> void:
			StopListening()
			if _l0.is_valid():
				_l0.call(TygaZenGameCenterClient.fail("handoff-" + e, str(_l7))))
		_l2.timed_out.connect(func() -> void:
			StopListening()
			if _l0.is_valid():
				_l0.call(TygaZenGameCenterClient.fail("handoff-timeout", "no redirect within " + str(_l4) + " s")))
		return _l3
	func Listening() -> bool:
		return _z._listener != null and _z._listener.listening()
	func StopListening() -> void:
		if _z._listener != null:
			_z._listener.stop()
			_z._listener.queue_free()
			_z._listener = null
	func SignInViaHub(_l0: Callable = Callable(), _l1: Dictionary = {}) -> Dictionary:
		var _l2 := ListenForHandoff(_l0, _l1)
		if not _l2["ok"]:
			return _l2
		var _l3: Dictionary = _z.Signup.OpenHub({"returnTo": _l2["returnTo"]})
		if not _l3["ok"]:
			StopListening()
			return _l3
		_l2["detail"] = _l3["detail"]
		return _l2

class EventsApi:
	var _z
	var _handlers: Dictionary = {}
	func _init(_l0) -> void:
		_z = _l0
	func On(_l0: String, _l1: Callable) -> void:
		if not _handlers.has(_l0):
			_handlers[_l0] = []
		_handlers[_l0].append(_l1)
	func Off(_l0: String, _l1: Callable) -> void:
		if _handlers.has(_l0):
			_handlers[_l0].erase(_l1)
	func Emit(_l0: String, _l1 = null, _l2 = null) -> void:
		if _l0 == "faceChanged":
			_z.face_changed.emit(str(_l1))
		elif _l0 == "signedIn":
			_z.signed_in.emit(_l1)
		elif _l0 == "signedOut":
			_z.signed_out.emit(_l1)
		if (_l0 == "signedIn" or _l0 == "signedOut") and _z._clips != null:
			_z._clips.on_session_changed()
		elif _l0 == "signInCode":
			_z.sign_in_code.emit(_l1, str(_l2))
		for h in _handlers.get(_l0, []).duplicate():
			if h.is_valid():
				if _l0 == "signInCode":
					h.call(_l1, str(_l2))
				else:
					h.call(_l1)

class SeatApi:
	const SEAT_HOST_UNKNOWN := TygaZenSeat.SEAT_HOST_UNKNOWN
	const SEAT_SELF := TygaZenSeat.SEAT_SELF
	const WRONG_CODE := TygaZenSeat.WRONG_CODE
	const TOO_MANY_TRIES := TygaZenSeat.TOO_MANY_TRIES
	const CODE_EXPIRED := TygaZenSeat.CODE_EXPIRED
	var _z
	func _init(_l0) -> void:
		_z = _l0
	func email_code(_l0: String, _l1: String, _l2 := "", _l3 := "",
			check_token := "", check_answer := "") -> Dictionary:
		_z._require()
		if _z.Client == null:
			var _l4 := TygaZenGameCenterClient.fail(TygaZenGameCenterClient.TRANSPORT, "TygaZen.Init(config) has not been called")
			_l4["seat"] = null
			return _l4
		return await TygaZenSeat.email_code(_z.Client, _l0, _l1, _l2, _l3,
			check_token, check_answer)
	func guest(_l0: String, _l1 := "") -> TygaZenSeat:
		return TygaZenSeat.guest(_l0, _l1)
	func show(_l0: String, _l1: int = 2, _l2: Variant = null, _l3: TygaZenTheme = null,
			on_done: Callable = Callable(), session_id := "", return_url := "") -> TygaZenSeatScreen:
		if _l0.strip_edges().is_empty():
			push_error("[Tygazen] Seat.show needs host_persona_key: Player 1's personaKey")
			return null
		_z._require()
		return TygaZenSeatScreen.open(_z, _l0, _l1, _l2, _l3, on_done, session_id, return_url)
	func EmailCode(_l0: String, _l1: String, _l2 := "", _l3 := "",
			check_token := "", check_answer := "") -> Dictionary:
		return await email_code(_l0, _l1, _l2, _l3, check_token, check_answer)
	func Guest(_l0: String, _l1 := "") -> TygaZenSeat:
		return guest(_l0, _l1)
	func Show(_l0: String, _l1: int = 2, _l2: Variant = null, _l3: TygaZenTheme = null,
			on_done: Callable = Callable(), session_id := "", return_url := "") -> TygaZenSeatScreen:
		return show(_l0, _l1, _l2, _l3, on_done, session_id, return_url)

class SignupApi:
	const PASTE_CODE_DEPRECATED := "[Tygazen] Signup.PasteCode is deprecated"
	static var paste_code_warned := false
	var _z
	func _init(_l0) -> void:
		_z = _l0
	func Show(_l0: Callable = Callable()) -> TygaZenWizardScreen:
		_z._require()
		var _l1 := TygaZenWizardScreen.open(_z, _z.ScreenTheme(), _z.Client, _z.Config, _z._session, _l0)
		_wire(_l1)
		return _l1
	func Edit(_l0: Callable = Callable()) -> TygaZenWizardScreen:
		_z._require()
		var p = _z._session.current()
		var _l1: TygaZenPixelConfig = _z.Avatar.MineConfig()
		if _l1 == null and p != null and not str(p.handle).is_empty():
			_edit_from_hub(p, _l0)
			return null
		var _l2 := TygaZenWizardScreen.open(_z, _z.ScreenTheme(), _z.Client, _z.Config, _z._session, _l0, _l1)
		_wire(_l2)
		return _l2
	func _edit_from_hub(p, _l0: Callable) -> void:
		var _l1: TygaZenPixelConfig = await _z.Avatar._fetch_my_face(p)
		if _l1 == null:
			push_warning("[Tygazen] Signup.Edit: could not read " + str(p.handle) + "'s face from the game center (" \
				+ str(_z.Client.last_result.get("error", "no answer")) + ").")
			if _l0.is_valid():
				_l0.call(null)
			return
		var _l2 := TygaZenWizardScreen.open(_z, _z.ScreenTheme(), _z.Client, _z.Config, _z._session, _l0, _l1)
		_wire(_l2)
	func PasteCode(_l0: Callable = Callable()) -> TygaZenWizardScreen:
		_z._require()
		if not paste_code_warned:
			paste_code_warned = true
			push_warning(PASTE_CODE_DEPRECATED)
		var _l1 := TygaZenWizardScreen.open(_z, _z.ScreenTheme(), _z.Client, _z.Config, _z._session, _l0)
		_l1.handoff = _z.Session.Handoff
		_l1.ctl.start_code()
		_wire(_l1)
		return _l1
	func ShowLogin(_l0: Callable = Callable()) -> TygaZenWizardScreen:
		_z._require()
		var _l1 := TygaZenWizardScreen.open_login(_z, _z.ScreenTheme(), _z.Client, _z.Config, _z._session, _l0)
		_wire(_l1)
		return _l1
	func Pending() -> bool:
		return TygaZenPendingLink.read() != null
	func SignedInAs() -> Variant:
		var p = _z._session.current()
		return TygaZenWizardScreen.signed_in_as(p.persona_key) if p != null else null
	const ACCOUNT_DELETE_URL := "https://tygazen.com/account/delete"
	func PendingSentTo() -> Variant:
		var _l0: Variant = TygaZenPendingLink.read()
		return _l0["sentTo"] if _l0 != null else null
	func Resume(_l0: Callable = Callable()) -> TygaZenWizardScreen:
		_z._require()
		var _l1: Variant = TygaZenPendingLink.read()
		if _l1 == null:
			return Show(_l0)
		var _l2 := TygaZenWizardScreen.open_resume(_z, _z.ScreenTheme(), _z.Client, _z.Config, _z._session, _l0, _l1)
		_wire(_l2)
		return _l2
	func _wire(_l0: TygaZenWizardScreen) -> void:
		_l0.face_changed.connect(func(h: String) -> void:
			_z.Avatar._mine = null
			_z.Events.Emit("faceChanged", h))
		_l0.signed_in.connect(func(p) -> void: _z.Events.Emit("signedIn", p))
		_l0.sign_in_code.connect(func(p, _l1: String) -> void: _z.Events.Emit("signInCode", p, _l1))
		_l0.prime_my_face = func(p) -> void: _z.Avatar._fetch_my_face(p)
	func Mount(_l0: Control) -> TygaZenSignupBuilder:
		_z._require()
		return TygaZenSignupBuilder.new(_z, _l0)
	const HUB_HONOURS_RETURN_TO := false
	func OpenHub(_l0: Dictionary = {}) -> Dictionary:
		_z._require()
		var _l1 := str(_l0.get("returnTo", ""))
		if not _l1.is_empty() and not HUB_HONOURS_RETURN_TO:
			var _l2 := "OpenHub returnTo refused: the hub does not read return_to yet; " \
				+ "drop the option or wait for the hub release that honours it"
			push_error("[Tygazen] " + _l2)
			return {"ok": false, "error": "return-to-unsupported", "detail": _l2}
		var url: String = _z.Config.base_url() + "/auth/join"
		var _l3: PackedStringArray = []
		if not _z.Config.title_slug.is_empty():
			_l3.append("title=" + _z.Config.title_slug.uri_encode())
		if not _l1.is_empty():
			_l3.append("returnTo=" + _l1.uri_encode())
		if _l3.size() > 0:
			url += "?" + "&".join(_l3)
		OS.shell_open(url)
		return {"ok": true, "error": "", "detail": url}
	func NewConfig() -> TygaZenPixelConfig:
		return TygaZenPixelConfig.make(TygaZenWizardController.new_seed())
	func Claim(_l0: Dictionary) -> Dictionary:
		_z._require()
		var _l1: Variant = _l0.get("pixel")
		var _l2 := ""
		if _l1 is TygaZenPixelConfig:
			_l2 = _l1.hub_json()
		elif _l1 is String:
			_l2 = _l1
		var _l3 := _check_of(_l0)
		return await _z.Client.claim(str(_l0.get("handle", "")), str(_l0.get("country", "")), str(_l0.get("email", "")),
			str(_l0.get("dateOfBirth", _l0.get("date_of_birth", ""))), _l2, str(_l0.get("returnUrl", "")),
			_l3[0], _l3[1])
	func Resend(_l0: String = "", _l1: Dictionary = {}) -> Dictionary:
		_z._require()
		var _l2 := _check_of(_l1)
		if not _l0.is_empty():
			var _l3: Dictionary = await _z.Client.resend(_l0, _l2[0], _l2[1])
			print(TygaZenWizardScreen.resend_log_line(_l3, _resend_is_login(_l0, _l1)))
			return _l3
		var _l4: Variant = TygaZenPendingLink.read()
		if _l4 == null or str(_l4.get("email", "")).is_empty():
			return TygaZenExtensionTransport.refuse("nothing-pending")
		var _l5: Dictionary = await _z.Client.resend(_l4["email"], _l2[0], _l2[1])
		print(TygaZenWizardScreen.resend_log_line(_l5, bool(_l4["login"])))
		if _l5.get("ok", false) and _l5.get("data") is Dictionary and _l5["data"].get("ok", true) != false:
			TygaZenPendingLink.save(_l4["login"], _l4["email"], _l4["poll"], _l4["sentTo"])
		return _l5
	static func _resend_is_login(_l0: String, _l1: Dictionary) -> bool:
		if _l1.has("login"):
			return _l1["login"] == true
		var _l2: Variant = TygaZenPendingLink.read()
		if _l2 is Dictionary and str(_l2.get("email", "")).strip_edges().to_lower() == _l0.strip_edges().to_lower():
			return _l2.get("login") == true
		return false
	func CancelPending() -> void:
		TygaZenPendingLink.clear()
	func HumanCheck() -> Dictionary:
		_z._require()
		return await _z.Client.human_check()
	func Login(_l0: String, _l1: Dictionary = {}) -> Dictionary:
		_z._require()
		var _l2 := _check_of(_l1)
		return await _z.Client.login(_l0, str(_l1.get("returnUrl", "")), _l2[0], _l2[1])
	static func Refusal(_l0: Dictionary) -> Dictionary:
		return TygaZenGameCenterClient.refusal(_l0)
	static func _check_of(_l0: Dictionary) -> Array:
		var c: Variant = _l0.get("check")
		if c is Dictionary and not str(c.get("token", "")).is_empty():
			return [str(c["token"]), str(c.get("answer", ""))]
		return ["", ""]
	func CheckHandle(_l0: String) -> Dictionary:
		_z._require()
		return await _z.Client.check_handle(_l0)
	func Board() -> Dictionary:
		_z._require()
		return await _z.Client.board()
	func Status(_l0: String) -> Dictionary:
		_z._require()
		return await _z.Client.claim_status(_l0)

class AvatarApi:
	var _z
	var _faces: Dictionary = {}
	var _by_handle: Dictionary = {}
	const FACE := "face"
	const FACELESS := "faceless"
	const NOT_FOUND := "not_found"
	const NOT_LIVE := "not_live"
	const ERROR := "error"
	const FACE_NOT_SET := "face-not-set"
	const PERSONA_NOT_FOUND := "persona-not-found"
	const FACE_NOT_CONFIGURED := "face-not-configured"
	var _textures: Dictionary = {}
	var _mine: Texture2D
	var _mine_json := ""
	var _nobody: Texture2D
	func _init(_l0) -> void:
		_z = _l0
	func FromConfig(_l0: TygaZenPixelConfig) -> String:
		return TygaZenPixelArtRenderer.render_svg_config(_l0)
	func DataUri(_l0: TygaZenPixelConfig) -> String:
		return TygaZenPixelArtRenderer.svg_data_uri(_l0)
	func Texture(_l0: TygaZenPixelConfig) -> ImageTexture:
		return TygaZenPixelArtRenderer.texture(_l0)
	func OpenEditor(_l0: TygaZenPixelConfig = null, _l1: Callable = Callable(), _l2: Callable = Callable()) -> Control:
		return TygaZenAvatarLook.open_editor(_z, _l0, _l1, _l2)
	func Look() -> Dictionary:
		return TygaZenAvatarLook.load_draft()
	func BodyKinds() -> Array[Dictionary]:
		return TygaZenAvatarLook.BODY_KINDS
	func Body(_l0: TygaZenPixelConfig, _l1: String = TygaZenAvatarLook.VOXEL, _l2: Dictionary = {}) -> Dictionary:
		return TygaZenAvatarLook.body(TygaZenAvatarLook.recipe_of(_l0), _l1, _l2)
	func Placeholder() -> Texture2D:
		if _nobody == null:
			_nobody = TygaZenPixelArtRenderer.texture(PlaceholderConfig())
		return _nobody
	func PlaceholderConfig() -> TygaZenPixelConfig:
		return TygaZenPixelArtRenderer.placeholder_config()
	func Mine() -> Texture2D:
		var p = _z._session.current()
		if p == null:
			return null
		var _l0 := TygaZenWizardScreen.load_my_face(p.persona_key)
		if _l0.is_empty():
			return null
		if _mine == null or _l0 != _mine_json:
			_mine = TygaZenPixelArtRenderer.texture(TygaZenPixelConfig.parse(_l0))
			_mine_json = _l0
		return _mine
	func MineConfig() -> TygaZenPixelConfig:
		var p = _z._session.current()
		var _l0 := TygaZenWizardScreen.load_my_face(p.persona_key if p != null else "*")
		return null if _l0.is_empty() else TygaZenPixelConfig.parse(_l0)
	func _fetch_my_face(p) -> TygaZenPixelConfig:
		if _z.Client == null or p == null or str(p.handle).is_empty():
			return null
		var _l0: Dictionary = await _z.Client.face(str(p.handle))
		var _l1: Variant = _l0.get("face")
		var _l2 := ""
		if _l0["ok"] and _l1 is Dictionary and _l1.get("avatar") is Dictionary:
			_l2 = str(_l1["avatar"].get("configJson", "")) if _l1["avatar"].get("configJson") != null else ""
		if _l2.is_empty():
			return null
		TygaZenWizardScreen.save_my_face(_l2, p.persona_key)
		_mine = null
		return TygaZenPixelConfig.parse(_l2)
	func ByPersonaKey(_l0: String, _l1: int = 256) -> Dictionary:
		var _l2 := {"state": ERROR, "texture": null, "block": null, "status": 0, "error": ""}
		if _z.Config == null or _z.Config.base_url().is_empty():
			_z._require()
			_l2["error"] = FACE_NOT_CONFIGURED
			return _l2
		if _l0.is_empty():
			_l2["error"] = "no personaKey"
			return _l2
		if not _faces.has(_l0):
			var _l3: Dictionary = await _z.Client.face_by_persona(_l0)
			var c: Dictionary = classify(_l3)
			_l2["status"] = _l3["status"]
			_l2["state"] = c["state"]
			_l2["error"] = c["error"]
			if c["state"] != FACE:
				return _l2
			Remember(_l0, c["block"])
		_l2["block"] = _faces[_l0]
		_l2["texture"] = await _render(_faces[_l0], _l1)
		if _l2["texture"] == null:
			_l2["state"] = ERROR
			_l2["error"] = "face block not renderable"
		else:
			_l2["state"] = FACE
			_l2["error"] = ""
		return _l2
	static func classify(_l0: Dictionary) -> Dictionary:
		var _l1 := {"state": ERROR, "error": "", "block": null}
		var _l2: Variant = _l0.get("data")
		var _l3: Dictionary = _l2 if _l2 is Dictionary else {}
		var _l4: Variant = _l3.get("error")
		var _l5 := "" if _l4 == null else str(_l4)
		if _l5 == PERSONA_NOT_FOUND or _l5 in ["not_found", "unknown_member", "no_such_member"]:
			_l1["state"] = NOT_FOUND
			_l1["error"] = PERSONA_NOT_FOUND
			return _l1
		if _l5 == FACE_NOT_SET:
			_l1["state"] = FACELESS
			_l1["error"] = FACE_NOT_SET
			return _l1
		if str(_l0.get("error", "")) == TygaZenGameCenterClient.NOT_LIVE:
			_l1["state"] = NOT_LIVE
			_l1["error"] = TygaZenGameCenterClient.NOT_LIVE
			return _l1
		if not _l0.get("ok", false):
			if int(_l0.get("status", 0)) == 404 and not _l3.is_empty():
				_l1["state"] = NOT_FOUND
				_l1["error"] = PERSONA_NOT_FOUND
			else:
				_l1["error"] = _l5 if not _l5.is_empty() else str(_l0.get("error", "http"))
			return _l1
		if _l3.has("data") and _l3["data"] is Dictionary:
			_l3 = _l3["data"]
		var _l6: Variant = _l3.get("avatar", null)
		if _l6 == null or (_l6 is Dictionary and _l6.is_empty()):
			_l1["state"] = FACELESS
			_l1["error"] = FACE_NOT_SET
			return _l1
		if not (_l6 is Dictionary):
			_l1["error"] = "avatar block of an unexpected shape"
			return _l1
		_l1["state"] = FACE
		_l1["block"] = _l6
		return _l1
	func Get(_l0: String, _l1: int = 256) -> Texture2D:
		if _l0.is_empty():
			return null
		_z._require()
		if not _by_handle.has(_l0):
			var _l2: Dictionary = await _z.Client.face(_l0)
			if not _l2["ok"] or _l2.get("face") == null:
				return null
			_by_handle[_l0] = face_block(_l2["face"]["avatar"])
		return await _render(_by_handle[_l0], _l1)
	func GetMany(_l0: Array, _l1: int = 256) -> Dictionary:
		var _l2 := {}
		for h in _l0:
			_l2[str(h)] = await Get(str(h), _l1)
		return _l2
	static func face_block(_l0: Dictionary) -> Dictionary:
		var _l1 := {"family": _l0.get("family", ""), "url": _l0.get("url", ""), "configJson": _l0.get("configJson", ""),
			"catalogVersion": _l0.get("catalogVersion", "")}
		var _l2 := {}
		for _l3 in ["64", "128", "256", "512"]:
			if not str(_l0.get("u" + _l3, "")).is_empty():
				_l2[_l3] = _l0["u" + _l3]
		if not _l2.is_empty():
			_l1["urls"] = _l2
		return _l1
	func Remember(_l0: String, _l1: Dictionary) -> void:
		if not _l0.is_empty():
			_faces[_l0] = _l1
	func Remembered(_l0: String, _l1: int = 256) -> Texture2D:
		if not _faces.has(_l0):
			return null
		return await _render(_faces[_l0], _l1)
	static func _can_render_locally(_l0: Dictionary) -> bool:
		var _l1 := str(_l0.get("catalogVersion", ""))
		return str(_l0.get("family", "")) == "pixel" and not str(_l0.get("configJson", _l0.get("config", ""))).is_empty() \
			and (_l1.is_empty() or _l1 == TygaZenPixelArtCatalog.STYLE_VERSION)
	static func _url_for(_l0: Dictionary, _l1: int) -> String:
		var _l2: Variant = _l0.get("urls")
		if _l2 is Dictionary and not str(_l2.get(str(_l1), "")).is_empty():
			return str(_l2[str(_l1)])
		for _l3 in ["u" + str(_l1), "url"]:
			if not str(_l0.get(_l3, "")).is_empty():
				return str(_l0[_l3])
		return ""
	func _render(_l0: Dictionary, _l1: int) -> Texture2D:
		var _l2: String
		if _can_render_locally(_l0):
			var _l3: Variant = _l0.get("configJson", _l0.get("config"))
			var _l4 := TygaZenPixelConfig.parse(_l3 if _l3 is String else JSON.stringify(_l3))
			_l2 = _l4.key() + "@local"
			if not _textures.has(_l2):
				_textures[_l2] = TygaZenPixelArtRenderer.texture(_l4)
			return _textures[_l2]
		var url := _url_for(_l0, _l1)
		if url.is_empty():
			return null
		_l2 = url
		if _textures.has(_l2):
			return _textures[_l2]
		var _l5 := HTTPRequest.new()
		_l5.timeout = 20.0
		_z.add_child(_l5)
		if _l5.request(url) != OK:
			_l5.queue_free()
			return null
		var _l6: Array = await TygaZenExit.request(_l5)
		if is_instance_valid(_l5):
			_l5.queue_free()
		if TygaZenExit.exiting:
			return null
		if _l6[0] != HTTPRequest.RESULT_SUCCESS or _l6[1] != 200:
			push_warning("[Tygazen] face fetch failed " + url + ": " + str(_l6[1]))
			return null
		var _l7 := TygaZenImageBytes.texture(_l6[3])
		if _l7 == null:
			push_warning("[Tygazen] face is not a PNG, JPEG, WebP or SVG picture: " + url)
			return null
		_textures[_l2] = _l7
		return _l7

func _clip_member() -> String:
	if _session == null or _session.is_guest():
		return ""
	var p = _session.current()
	return "" if p == null else str(p.persona_key)

class ClipsApi:
	var _z
	func _init(_l0) -> void:
		_z = _l0
	var Enabled: bool:
		get:
			return _z._clips != null and _z._clips.enabled()
	var Consent: String:
		get:
			return TygaZenClipsConsent.name_of(TygaZenClipsConsent.answer(_z._clip_member()))
	var RecordingAllowed: bool:
		get:
			return TygaZenClipsConsent.answer(_z._clip_member()) == TygaZenClipsConsent.YES
	var Recording: bool:
		get:
			return _z._clips != null and _z._clips.replay != null and _z._clips.replay.available()
	func SetRecording(_l0: bool) -> void:
		if _z._clips != null:
			_z._clips.set_recording(_l0)
		elif not TygaZenClipsConsent.set_answer(_z._clip_member(), _l0):
			push_warning("[Tygazen] Clips.SetRecording: no Tygazen is signed in, so there is nobody to keep the answer " +
				"for. Guests are never recorded; ask again once a member signs in.")
	func AskConsent(_l0: Callable = Callable()) -> void:
		var _l1 := TygaZenClipsConsent.answer(_z._clip_member())
		if _l1 != TygaZenClipsConsent.UNKNOWN:
			if _l0.is_valid():
				_l0.call(_l1 == TygaZenClipsConsent.YES)
			return
		if _z._clip_member().is_empty():
			if _l0.is_valid():
				_l0.call(false)
			return
		var _l2 := TygaZenClipsConsentCard.open(_z)
		_l2.answered.connect(func(yes: bool) -> void:
			SetRecording(yes)
			if _l0.is_valid():
				_l0.call(yes))
	func Track(_l0: String, _l1: Dictionary = {}) -> bool:
		if _z._clips == null:
			push_warning("[Tygazen] clip event '%s' dropped: telemetry is off (no transport in the config)." % _l0)
			return false
		return _z._clips.track(_l0, _l1)
	func ClipMoment(_l0: String, _l1: Variant = null, _l2: Variant = null,
			meta: Dictionary = {}) -> bool:
		if _z._clips == null:
			push_warning("[Tygazen] clip event '%s' dropped: telemetry is off (no transport in the config)." % _l0)
			return false
		if _l2 == null and (_l1 == null or _l1 is Dictionary):
			return _z._clips.standard_moment(_l0, {} if _l1 == null else _l1)
		var _l3 := func(v: Variant) -> bool: return v is float or v is int
		if not _l3.call(_l1) or not _l3.call(_l2):
			push_error("[Tygazen] ClipMoment('%s'): give (name), (name, meta) or (name, start, duration[, meta])"
				% _l0)
			return false
		return _z._clips.clip_moment(_l0, float(_l1), float(_l2), meta)
	func Flush() -> int:
		if _z._clips == null:
			return TygaZenClipsRuntime.Outcome.DELIVERED
		return await _z._clips.flush()
	func Rates() -> Dictionary:
		if _z._clips == null:
			return TygaZenGameCenterClient.fail("tooling-only", "telemetry is off")
		return await _z._clips.rates()
	func Pending() -> int:
		return 0 if _z._clips == null else _z._clips.queue.count()

func _recorder() -> TygaZenCaptureRecorder:
	if _capture == null:
		_capture = TygaZenCaptureRecorder.new()
		_capture.name = "Capture"
		add_child(_capture)
	return _capture

class CaptureApi:
	var _z
	func _init(_l0) -> void:
		_z = _l0
	var Events: TygaZenCaptureRecorder:
		get:
			return _z._recorder()
	var Recording: bool:
		get:
			return _z._capture != null and _z._capture.recording()
	func Available() -> bool:
		return _z._recorder().available()
	func UnavailableReason() -> String:
		return "" if Available() else _z._recorder().backend.unavailable_reason()
	func Start(_l0: Dictionary = {}) -> Dictionary:
		return _z._recorder().start(_l0)
	func Stop() -> Dictionary:
		return await _z._recorder().stop()
	func Cancel() -> void:
		if _z._capture != null:
			_z._capture.cancel()
	func Share(_l0: String) -> Dictionary:
		return await _present(_l0, false)
	func SaveToPhotos(_l0: String) -> Dictionary:
		return await _present(_l0, true)
	func Delete(_l0: String) -> bool:
		return TygaZenCaptureRecorder.delete_clip(_l0)
	func _present(_l0: String, _l1: bool) -> Dictionary:
		var _l2: TygaZenCaptureBackend = _z._recorder().backend
		if not _l2.has_share():
			var _l3 := _l2.unavailable_reason()
			return TygaZenGameCenterClient.fail("unavailable", _l3 if not _l3.is_empty() else
				"this platform's encoder has no share sheet or Photos yet")
		if not FileAccess.file_exists(_l0):
			return TygaZenGameCenterClient.fail("bad_option", "path: no such clip")
		var _l4 := ProjectSettings.globalize_path(_l0)
		var _l5: Dictionary = await (_l2.save_to_photos(_l4) if _l1 else _l2.share(_l4))
		return {"ok": bool(_l5["ok"]), "status": 0, "error": "" if _l5["ok"] else "native:" + str(_l5["action"]),
			"detail": "", "data": {"action": _l5["action"]}}

class SpeechApi:
	var _z
	func _init(_l0) -> void:
		_z = _l0
	func _node() -> TygaZenSpeech:
		if _z._speech == null:
			_z._speech = TygaZenSpeech.new()
			_z._speech.name = "Speech"
			_z.add_child(_z._speech)
		return _z._speech
	func Synthesize(_l0: String, _l1: Dictionary = {}) -> Dictionary:
		return await _node().synthesize(_l0, _l1)
	func Play(_l0: PackedFloat32Array, _l1: int, _l2: String = "Master") -> AudioStreamPlayer:
		return _node().play(_l0, _l1, _l2)

class RosterApi:
	var _z
	func _init(_l0) -> void:
		_z = _l0
	func _roster() -> TygaZenRoster:
		if _z._roster == null:
			_z._roster = TygaZenRoster.new(_z.Config, _z)
		return _z._roster
	func List(_l0: Dictionary = {}) -> Dictionary:
		return await _roster().list(_l0)
	func Get(_l0: String) -> Dictionary:
		return await _roster().get_persona(_l0)
	func All(_l0: Dictionary = {}) -> Dictionary:
		return await _roster().all(_l0)
	func Showcase(_l0: int, _l1: Array = []) -> Dictionary:
		var _l2: String = _z._clip_member()
		return await _roster().pick(clampi(_l0, 1, 12), _l2, _l1)
	func Scaffolding(_l0: String) -> bool:
		return TygaZenRules.scaffolding(_l0)

class GraphApi:
	var _z
	func _init(_l0) -> void:
		_z = _l0
	func _g() -> TygaZenGraphClient:
		return TygaZenGraphClient.new(_z.Client)
	func Follow(_l0: String, _l1: String) -> Dictionary:
		return await _g().follow(_l0, _l1)
	func Unfollow(_l0: String, _l1: String) -> Dictionary:
		return await _g().unfollow(_l0, _l1)
	func Friends(_l0: String, _l1: Dictionary = {}) -> Dictionary:
		return await _g().friends(_l0, int(_l1.get("limit", 0)), str(_l1.get("cursor", "")))
	func Followers(_l0: String, _l1: Dictionary = {}) -> Dictionary:
		return await _g().followers(_l0, int(_l1.get("limit", 0)), str(_l1.get("cursor", "")))
	func Following(_l0: String, _l1: Dictionary = {}) -> Dictionary:
		return await _g().following(_l0, int(_l1.get("limit", 0)), str(_l1.get("cursor", "")))
	func Relation(_l0: String, _l1: String) -> Dictionary:
		return await _g().relation(_l0, _l1)
	func Changes(_l0: String = "") -> Dictionary:
		return await _g().changes(_l0)
	static func HasMore(_l0: Variant) -> bool:
		return TygaZenGraphClient.has_more(_l0)

class SafetyApi:
	var _z
	var _owner := ""
	var _blocked: Array[String] = []
	func _init(_l0) -> void:
		_z = _l0
	func _c() -> TygaZenSafetyClient:
		return TygaZenSafetyClient.new(_z.Client)
	func _me() -> String:
		var p = _z._session.current()
		return "" if p == null else str(p.persona_key)
	func Reasons() -> Array[String]:
		return TygaZenSafetyClient.REASONS.duplicate()
	func Blocked() -> Array[String]:
		return _blocked.duplicate()
	func IsBlocked(_l0: String) -> bool:
		return not _l0.is_empty() and not _owner.is_empty() and _owner == _me() and _blocked.has(_l0)
	func Report(_l0: TygaZenSafetyTarget, _l1: String, _l2: String = "") -> Dictionary:
		return await _c().report(_me(), _l0, _l1, _l2)
	func Block(_l0: String) -> Dictionary:
		var _l1: Dictionary = await _c().block(_me(), _l0)
		if _l1["ok"]:
			_keep(_l1["data"])
		return _l1
	func Unblock(_l0: String) -> Dictionary:
		var _l1: Dictionary = await _c().unblock(_me(), _l0)
		if _l1["ok"]:
			_keep(_l1["data"])
		return _l1
	func Refresh() -> Dictionary:
		var _l0 := _me()
		var _l1: Dictionary = await _c().blocked(_l0)
		if _l1["ok"]:
			_owner = _l0
			_blocked.assign(TygaZenSafetyClient.blocked_keys(_l1["data"]))
		return _l1
	func ShowActions(_l0: TygaZenSafetyTarget, _l1: Callable = Callable(), _l2: TygaZenTheme = null) -> TygaZenSafetySheet:
		return TygaZenSafetySheet.show_actions(_z, _l0, _l1, _l2)
	func BuildActions(_l0: Control, _l1: TygaZenSafetyTarget, _l2: Callable = Callable(), _l3: TygaZenTheme = null) -> TygaZenSafetySheet:
		return TygaZenSafetySheet.build(_l0, _l1, _l2, _l3, _z)
	func ShowBlockedList(_l0: Callable = Callable(), _l1: Dictionary = {}) -> TygaZenBlockedList:
		return TygaZenBlockedList.show_list(_z, _l0, _l1)
	func BuildBlockedList(_l0: Control, _l1: Dictionary = {}) -> TygaZenBlockedList:
		return TygaZenBlockedList.build(_l0, _l1, _z)
	func Forget() -> void:
		_owner = ""
		_blocked.clear()
	func _keep(_l0: Variant) -> void:
		var _l1 := _me()
		if not (_l0 is Dictionary) or str(_l0.get("blockedKey", "")).is_empty() or _l1.is_empty():
			return
		if _owner != _l1:
			_owner = _l1
			_blocked.clear()
		var _l2 := str(_l0["blockedKey"])
		_blocked.erase(_l2)
		if _l0.get("blocked", false):
			_blocked.insert(0, _l2)
	func _keep_for_test(_l0: Dictionary) -> void:
		_keep(_l0)
	func _set_for_test(_l0: String, _l1: Array) -> void:
		_owner = _l0
		_blocked.assign(_l1)

class ReviewsApi:
	var _z
	var _kept: Variant = null
	var _kept_at := -1
	const KEEP_MS := 30000
	func _init(_l0) -> void:
		_z = _l0
	func _c() -> TygaZenReviewsClient:
		return TygaZenReviewsClient.new(_z.Client)
	func _me() -> String:
		var p = _z._session.current()
		return "" if p == null else str(p.persona_key)
	func List(_l0 := 1, _l1 := 20, _l2 := false, _l3 := "") -> Dictionary:
		return await _c().list(_l0, _l1, _l2, _l3)
	func Summary(_l0 := false, _l1 := false) -> Dictionary:
		if not _l1 and _kept != null and _kept_at >= 0 and Time.get_ticks_msec() - _kept_at < KEEP_MS:
			return {"ok": true, "status": 200, "error": "", "detail": "", "data": _kept}
		var _l2: Dictionary = await _c().summary(_l0)
		if _l2["ok"]:
			_kept = _l2["data"]
			_kept_at = Time.get_ticks_msec()
		return _l2
	func Mine() -> Dictionary:
		return await _c().mine(_me())
	func Submit(_l0: int, _l1: String, _l2: String) -> Dictionary:
		var _l3: Dictionary = await _c().submit(_me(), _l0, _l1, _l2)
		if _l3["ok"]:
			Forget()
		return _l3
	func Remove() -> Dictionary:
		var _l0: Dictionary = await _c().remove(_me())
		if _l0["ok"]:
			Forget()
		return _l0
	func Forget() -> void:
		_kept = null
		_kept_at = -1

class ProfileApi:
	var _z
	const ERRORS := TygaZenProfileClient.ERRORS
	func _init(_l0) -> void:
		_z = _l0
	func _c() -> TygaZenProfileClient:
		return TygaZenProfileClient.new(_z.Client)
	func Update(_l0: String, _l1: Dictionary) -> TygaZenProfileResult:
		return await _c().update(_l0, _l1)
	func SetHandle(_l0: String, _l1: Variant) -> TygaZenProfileResult:
		return await _c().set_handle(_l0, _l1)
	func SetFace(_l0: String, _l1: Variant) -> TygaZenProfileResult:
		return await _c().set_face(_l0, _l1)
	func SetCover(_l0: String, _l1: Variant) -> TygaZenProfileResult:
		return await _c().set_cover(_l0, _l1)
	func Cover(_l0: String) -> TygaZenProfileResult:
		return await _c().cover(_l0)
	static func PixelFace(_l0: Variant) -> Dictionary:
		return TygaZenProfileClient.pixel_face(_l0)
	static func SaveMessage(_l0: TygaZenProfileResult) -> String:
		return TygaZenProfileClient.save_message(_l0)

class CoversApi:
	var _z
	func _init(_l0) -> void:
		_z = _l0
	func List() -> Dictionary:
		var _l0: Dictionary = await _z.Title.Config()
		var _l1: bool = _l0.get("ok") == true and _l0.get("data") is Dictionary
		var _l2 := TygaZenCovers.catalogue(_l0["data"].get("covers") if _l1 else null)
		_l2["ok"] = _l1
		_l2["error"] = "" if _l1 else str(_l0.get("error", "transport"))
		return _l2
	static func UrlFor(_l0: Variant, _l1 := 1344.0) -> String:
		return TygaZenCovers.url_for(_l0, _l1)
	func BuildCard(_l0: Control, _l1: Variant, _l2: String, _l3 := "", _l4 := false, _l5: Dictionary = {}) -> TygaZenCoverCard:
		var _l6 := _l5.duplicate()
		_l6.merge({"cover": _l1, "handle": _l2, "line": _l3, "own": _l4}, true)
		return TygaZenCoverCard.build(_l0, _l6, _z)
	const SheetElementName := TygaZenCoverPicker.ROOT_NAME
	func ShowEditor(_l0: Callable = Callable(), _l1: Dictionary = {}) -> TygaZenCoverPicker:
		return TygaZenCoverPicker.show_editor(_z, _l0, _l1)
	func ShowPicker(_l0: Callable = Callable(), _l1: Dictionary = {}) -> TygaZenCoverPicker:
		return TygaZenCoverPicker.show_picker(_z, _l0, _l1)
	func BuildPicker(_l0: Control, _l1: Dictionary = {}) -> TygaZenCoverPicker:
		return TygaZenCoverPicker.build(_l0, _l1, _z)

class PresenceApi:
	var _z
	var _guest: TygaZenGuestPresenceClient
	func _init(_l0) -> void:
		_z = _l0
	func Start(_l0: Dictionary) -> Dictionary:
		return await TygaZenPresenceSession.start(_z.Config, _l0, _z)

	var GuestActive: bool:
		get:
			return _guest != null and _guest.active
	var LastError: String:
		get:
			return _guest.last_error if _guest != null else ""
	var LastGuestJoin: Variant:
		get:
			return _guest.last if _guest != null else null

	func JoinAsGuest(_l0: Variant = null, _l1: Variant = null, _l2: Callable = Callable()) -> void:
		_z._require()
		if _guest == null or _guest.client != _z.Client:
			if _guest != null:
				_guest.stop()
			_guest = TygaZenGuestPresenceClient.new(_z.Client, _z._session.is_guest)
		_guest.run(_l0, _l1, _l2)

	func StopGuest() -> void:
		if _guest != null:
			_guest.stop()

	func GuestClient() -> TygaZenGuestPresenceClient:
		return _guest

class ProgressApi:
	var _z
	func _init(_l0) -> void:
		_z = _l0
	func _p() -> TygaZenProgressClient:
		return TygaZenProgressClient.new(_z.Client)
	func Boards(_l0: String, _l1: Dictionary = {}) -> Dictionary:
		return await _p().boards(_l0, _l1)
	func BoardList() -> Dictionary:
		return await _p().board_list()
	func Player(_l0: String) -> Dictionary:
		return await _p().player(_l0)
	func PlayerBoard(_l0: String, _l1: String, _l2: Dictionary = {}) -> Dictionary:
		return await _p().player_board(_l0, _l1, _l2)
	func HasEntry(_l0: Variant) -> bool:
		return TygaZenProgressClient.has_entry(_l0)
	func Nations(_l0: String, _l1: Dictionary = {}) -> Dictionary:
		return await _p().nations(_l0, _l1)
	func Nation(_l0: String, _l1: String, _l2: Dictionary = {}) -> Dictionary:
		return await _p().nation(_l0, _l1, _l2)
	func Catalogue() -> Dictionary:
		return await _p().catalogue()
	func Achievements(_l0: String) -> Dictionary:
		return await _p().achievements(_l0)
	func Clan(_l0: String) -> Dictionary:
		return await _p().clan(_l0)
	func ClanTop(_l0: Dictionary = {}) -> Dictionary:
		return await _p().clan_top(_l0)
	func ClanBrowse(_l0: Dictionary = {}) -> Dictionary:
		return await _p().clan_browse(_l0)
	func ClanMine(_l0: String) -> Dictionary:
		return await _p().clan_mine(_l0)
	func ClanByTag(_l0: String) -> Dictionary:
		return await _p().clan_by_tag(_l0)
	func ClanMyRequests(_l0: String) -> Dictionary:
		return await _p().clan_my_requests(_l0)
	func ClanInvites(_l0: String) -> Dictionary:
		return await _p().clan_invites(_l0)
	func ClanRequests(_l0: String, _l1: String) -> Dictionary:
		return await _p().clan_requests(_l0, _l1)
	func ClanPositions(_l0: String) -> Dictionary:
		return await _p().clan_positions(_l0)
	func ClanSilo(_l0: String, _l1: String = "") -> Dictionary:
		return await _p().clan_silo(_l0, _l1)
	func ClanGifts(_l0: String) -> Dictionary:
		return await _p().clan_gifts(_l0)
	func ClanCreate(_l0: String, _l1: String, _l2: String, _l3: Dictionary = {}) -> Dictionary:
		return await _p().clan_create(_l0, _l1, _l2, _l3)
	func ClanEdit(_l0: String, _l1: Dictionary) -> Dictionary:
		return await _p().clan_edit(_l0, _l1)
	func ClanJoin(_l0: String, _l1: String, _l2: String = "") -> Dictionary:
		return await _p().clan_join(_l0, _l1, _l2)
	func ClanSeat(_l0: String, _l1: String) -> Dictionary:
		return await _p().clan_seat(_l0, _l1)
	func ClanLeave(_l0: String, _l1: String) -> Dictionary:
		return await _p().clan_leave(_l0, _l1)
	func ClanTransfer(_l0: String, _l1: String, _l2: String = "") -> Dictionary:
		return await _p().clan_transfer(_l0, _l1, _l2)
	func ClanKick(_l0: String, _l1: String, _l2: String) -> Dictionary:
		return await _p().clan_kick(_l0, _l1, _l2)
	func ClanDisband(_l0: String, _l1: String = "") -> Dictionary:
		return await _p().clan_disband(_l0, _l1)
	func ClanRequestAccept(_l0: String, _l1: String) -> Dictionary:
		return await _p().clan_request_accept(_l0, _l1)
	func ClanRequestDecline(_l0: String, _l1: String) -> Dictionary:
		return await _p().clan_request_decline(_l0, _l1)
	func ClanRequestCancel(_l0: String, _l1: String) -> Dictionary:
		return await _p().clan_request_cancel(_l0, _l1)
	func ClanInvite(_l0: String, _l1: String, _l2: String) -> Dictionary:
		return await _p().clan_invite(_l0, _l1, _l2)
	func ClanInviteRespond(_l0: String, _l1: String, _l2: bool) -> Dictionary:
		return await _p().clan_invite_respond(_l0, _l1, _l2)
	func ClanPositionCreate(_l0: String, _l1: String, _l2: Array, _l3: String) -> Dictionary:
		return await _p().clan_position_create(_l0, _l1, _l2, _l3)
	func ClanPositionEdit(_l0: String, _l1: String, _l2: String, _l3: Dictionary) -> Dictionary:
		return await _p().clan_position_edit(_l0, _l1, _l2, _l3)
	func ClanPositionRemove(_l0: String, _l1: String, _l2: String) -> Dictionary:
		return await _p().clan_position_remove(_l0, _l1, _l2)
	func ClanAppoint(_l0: String, _l1: String, _l2: String, _l3: String) -> Dictionary:
		return await _p().clan_appoint(_l0, _l1, _l2, _l3)
	func ClanSiloAdd(_l0: String, _l1: String, _l2: int, _l3: String = "") -> Dictionary:
		return await _p().clan_silo_add(_l0, _l1, _l2, _l3)
	func ClanGiftSend(_l0: String, _l1: String, _l2: String, _l3: String = "") -> Dictionary:
		return await _p().clan_gift_send(_l0, _l1, _l2, _l3)
	func ClanGiftClaim(_l0: String, _l1: String) -> Dictionary:
		return await _p().clan_gift_claim(_l0, _l1)
	func VoidScore(_l0: Dictionary, _l1 := "", _l2 := "") -> Dictionary:
		return await _p().void_score(_l0, _l1, _l2)
	func UnvoidScore(_l0: Dictionary, _l1 := "", _l2 := "") -> Dictionary:
		return await _p().unvoid_score(_l0, _l1, _l2)
	func Voided(_l0 := "", _l1 := 50) -> Dictionary:
		return await _p().voided(_l0, _l1)
	func Suspend(_l0: String, _l1: String, _l2 := "", _l3 := "", _l4 := "") -> Dictionary:
		return await _p().suspend(_l0, _l1, _l2, _l3, _l4)
	func Lift(_l0: String, _l1 := "", _l2 := "") -> Dictionary:
		return await _p().lift(_l0, _l1, _l2)
	func Suspensions(_l0 := "", _l1 := false, _l2 := 50) -> Dictionary:
		return await _p().suspensions(_l0, _l1, _l2)
	func Suspects(_l0: Dictionary = {}) -> Dictionary:
		return await _p().suspects(_l0)
	func Audit(_l0: Dictionary = {}) -> Dictionary:
		return await _p().audit(_l0)
	func VersusStart(_l0: String, _l1: String, _l2: int) -> Dictionary:
		return await _p().versus_start(_l0, _l1, _l2)
	func VersusResult(_l0: String, _l1: String, _l2: String, _l3 := -1, _l4 := -1,
			duration_ms := -1) -> Dictionary:
		return await _p().versus_result(_l0, _l1, _l2, _l3, _l4, duration_ms)
	func VersusSettle(_l0: String, _l1: String, _l2 := "", _l3 := "") -> Dictionary:
		return await _p().versus_settle(_l0, _l1, _l2, _l3)
	func VersusUndo(_l0: String, _l1 := "", _l2 := "") -> Dictionary:
		return await _p().versus_undo(_l0, _l1, _l2)
	func VersusLadder(_l0 := 0, _l1 := 0, _l2: Variant = null) -> Dictionary:
		return await _p().versus_ladder(_l0, _l1, _l2)
	func HasFriendsOf(_l0: Variant) -> bool:
		return TygaZenProgressClient.has_friends_of(_l0)
	func BoardsQuery(_l0: Dictionary) -> String:
		return TygaZenProgressClient.boards_query(_l0)
	func VersusAround(_l0: String, _l1 := 0) -> Dictionary:
		return await _p().versus_around(_l0, _l1)
	func VersusPlayer(_l0: String) -> Dictionary:
		return await _p().versus_player(_l0)
	func VersusMatch(_l0: String) -> Dictionary:
		return await _p().versus_match(_l0)
	func ClanWar(_l0: String, _l1 := "") -> Dictionary:
		return await _p().clan_war(_l0, _l1)
	func ClanWars(_l0: String, _l1: Dictionary = {}) -> Dictionary:
		return await _p().clan_wars(_l0, _l1)
	func ClanWarSkirmish(_l0: String, _l1: String, _l2: String) -> Dictionary:
		return await _p().clan_war_skirmish(_l0, _l1, _l2)
	func HasBracket(_l0: Variant) -> bool:
		return TygaZenProgressClient.has_bracket(_l0)
	func HasLastResult(_l0: Variant) -> bool:
		return TygaZenProgressClient.has_last_result(_l0)
	func HasMine(_l0: Variant) -> bool:
		return TygaZenProgressClient.has_mine(_l0)
	func HasBestRun(_l0: Variant) -> bool:
		return TygaZenProgressClient.has_best_run(_l0)
	func RivalsOnline(_l0: Variant, _l1: String) -> int:
		return TygaZenProgressClient.rivals_online(_l0, _l1)
	static func ShownName(_l0: Variant) -> String:
		return TygaZenProgressClient.shown_name(_l0)
	static func InClan(_l0: Variant) -> bool:
		return TygaZenProgressClient.in_clan(_l0)
	static func Can(_l0: Variant, _l1: String) -> bool:
		return TygaZenProgressClient.can(_l0, _l1)

class WishlistApi:
	var _z
	func _init(_l0) -> void:
		_z = _l0
	func _w() -> TygaZenWishlistClient:
		return TygaZenWishlistClient.new(_z.Client)
	func Signup(_l0: String, _l1: Dictionary = {}) -> Dictionary:
		return await _w().signup(_l0, _l1)
	func Count() -> Dictionary:
		return await _w().count()
	func Tree(_l0 := "", _l1 := "", _l2 := "", _l3 := 0) -> Dictionary:
		return await _w().tree(_l0, _l1, _l2, _l3)
	func Me(_l0: String) -> Dictionary:
		return await _w().me(_l0)
	static func Theme(_l0: Variant) -> TygaZenTitleTheme:
		return TygaZenTitleTheme.from_body(_l0)
	func Show(_l0: Dictionary = {}, _l1: Callable = Callable()) -> TygaZenWishlistTree:
		return TygaZenWishlistTree.show_tree(_z, _l0, _l1)

	func Build(_l0: Control, _l1: Dictionary = {}) -> TygaZenWishlistTree:
		return TygaZenWishlistTree.build(_l0, _l1, _z)

	func SignupMember(_l0: String, _l1: Dictionary = {}) -> Dictionary:
		return await _w().signup_member(_l0, _l1)

class NewsApi:
	var _z
	func _init(_l0) -> void:
		_z = _l0
	func _n() -> TygaZenNewsClient:
		return TygaZenNewsClient.new(_z.Client)
	func Recent(_l0: Dictionary = {}) -> Dictionary:
		return await _n().recent(_l0)
	func Mine(_l0: String, _l1: Dictionary = {}) -> Dictionary:
		return await _n().mine(_l0, _l1)
	func Digest(_l0: String, _l1: String = "") -> Dictionary:
		return await _n().digest(_l0, _l1)
	func Polls(_l0: Dictionary = {}) -> Dictionary:
		return await _n().polls(_l0)
	func Poll(_l0: String) -> Dictionary:
		return await _n().poll(_l0)

class CareApi:
	var _z
	func _init(_l0) -> void:
		_z = _l0
	func Get(_l0: String) -> Dictionary:
		return await TygaZenCareClient.new(_z.Client).get_care(_l0)
	static func MayWager(_l0: Variant) -> bool:
		return TygaZenCareClient.may_wager(_l0)

class FoundersApi:
	var _z
	func _init(_l0) -> void:
		_z = _l0
	func Of(_l0: String) -> Variant:
		return await TygaZenFoundersClient.new(_z.Client).of(_l0)
	func IsFounder(_l0: String) -> bool:
		return await TygaZenFoundersClient.new(_z.Client).is_founder(_l0)
	func Standing(_l0: String) -> Variant:
		return await TygaZenFoundersClient.new(_z.Client).standing(_l0)
	static func Failed(v: Variant) -> bool:
		return TygaZenFoundersClient.failed(v)
	func Wall(_l0: Dictionary = {}) -> Dictionary:
		var _l1: Dictionary = await TygaZenFoundersClient.new(_z.Client).wall(_l0)
		if _l1.get("ok") == true and _l1.get("data") is Dictionary and _l1["data"].get("success") == true:
			_z._look.remember(TygaZenTitleTheme.from_body(_l1["data"]))
		return _l1
	static func Theme(_l0: Variant) -> TygaZenTitleTheme:
		return TygaZenTitleTheme.from_body(_l0)
	static func HasMore(_l0: Variant) -> bool:
		return TygaZenFoundersClient.has_more(_l0)
	func ShowWall(_l0: Dictionary = {}, _l1: Callable = Callable()) -> TygaZenFoundersWall:
		return TygaZenFoundersWall.show_wall(_z, _l0, _l1)
	func BuildWall(_l0: Control, _l1: Dictionary = {}) -> TygaZenFoundersWall:
		return TygaZenFoundersWall.build(_l0, _l1, _z)

	static func Badge(_l0: Variant, _l1 := 18.0) -> Control:
		return TygaZenFounderBadge.control(_l0, _l1)
	static func BadgeTexture(_l0: Variant, _l1 := 64) -> Texture2D:
		return TygaZenFounderBadge.texture(_l0, _l1)
	func Lookup(_l0: Array, _l1 := "") -> Dictionary:
		return await TygaZenFoundersClient.new(_z.Client).lookup(_l0, _l1)
	func SetWallVisible(_l0: bool, _l1 := "") -> Dictionary:
		var _l2 := _l1
		if _l2.is_empty():
			var p = _z._session.current()
			_l2 = "" if p == null else str(p.persona_key)
		return await TygaZenFoundersClient.new(_z.Client).set_wall_visible(_l2, _l0)

class PlayersApi:
	var _z
	func _init(_l0) -> void:
		_z = _l0
	func Verified(_l0: String, _l1: Callable = Callable(), _l2: Variant = null) -> TygaZenPlayerWho:
		var _l3: TygaZenPlayerWho = await TygaZenPlayersClient.new(_z.Client).verified(_l0, _key(_l2))
		return _hand(_l3, _l1)
	func Resolve(_l0: Callable = Callable(), _l1: Variant = null, _l2: Variant = null,
			game_key: Variant = null) -> TygaZenPlayerWho:
		var _l3: TygaZenPlayerWho = await TygaZenPlayersClient.new(_z.Client).resolve(_l1, _l2, _key(game_key))
		return _hand(_l3, _l0)
	static func _key(_l0: Variant) -> String:
		return "" if _l0 == null else str(_l0)
	static func _hand(_l0: TygaZenPlayerWho, _l1: Callable) -> TygaZenPlayerWho:
		if _l1.is_valid():
			_l1.call(not _l0.failed(), _l0)
		return _l0

class AccountApi:
	var _z
	var opener := func(url: String) -> void:
		if DisplayServer.get_name() != "headless":
			OS.shell_open(url)
	func _init(_l0) -> void:
		_z = _l0
	func OpenDelete() -> String:
		_z._require()
		var url: String = _z.Config.base_url() + "/account/delete"
		opener.call(url)
		return url
	func OpenProfile() -> String:
		_z._require()
		var url: String = _z.Config.base_url() + "/account/profile"
		opener.call(url)
		return url

class TitleApi:
	var _z
	func _init(_l0) -> void:
		_z = _l0
	func Config(_l0 := "", _l1 := "") -> Dictionary:
		var _l2: Dictionary = await TygaZenTitleClient.new(_z.Client).config(_l0, _l1)
		if _l2.get("ok") == true and _l2.get("data") is Dictionary:
			_z._look.remember(TygaZenTitleTheme.from_body(_l2["data"]))
		return _l2
	static func Theme(_l0: Variant) -> TygaZenTitleTheme:
		return TygaZenTitleTheme.from_body(_l0)
	static func HasNotice(_l0: Variant) -> bool:
		return TygaZenTitleClient.has_notice(_l0)
	static func HasUpdate(_l0: Variant) -> bool:
		return TygaZenTitleClient.has_update(_l0)
	static func Switch(_l0: Variant, _l1: String) -> bool:
		return TygaZenTitleClient.switch_on(_l0, _l1)
	static func HasSwitch(_l0: Variant, _l1: String) -> bool:
		return TygaZenTitleClient.has_switch(_l0, _l1)
	static func Version(_l0: Variant, _l1: String) -> Variant:
		return TygaZenTitleClient.version(_l0, _l1)
	static func HasLaunchDate(_l0: Variant) -> bool:
		return TygaZenTitleClient.has_launch_date(_l0)
	static func Launched(_l0: Variant, _l1 := -1.0) -> bool:
		return TygaZenTitleClient.launched(_l0, _l1)
	static func FoundersClosed(_l0: Variant, _l1 := -1.0) -> bool:
		return TygaZenTitleClient.founders_closed(_l0, _l1)

class RoomsApi:
	var _z
	func _init(_l0) -> void:
		_z = _l0
	func Open(_l0: String) -> Dictionary:
		return await TygaZenRoomsClient.new(_z.Client).open(_l0)
	static func HasJoinUrl(_l0: Variant) -> bool:
		return TygaZenRoomsClient.has_join_url(_l0)
	static func IsPending(_l0: Variant) -> bool:
		return TygaZenRoomsClient.is_pending(_l0)

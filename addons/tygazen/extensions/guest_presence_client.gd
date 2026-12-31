class_name TygaZenGuestPresenceClient
extends RefCounted

const MODULE := "presence"
const PREFIX := "/api/v1/presence"
const NOT_CONFIGURED := "presence-guest-not-configured"
const DEFAULT_REJOIN_SECONDS := 60
const FILE := "user://tygazen/presence.cfg"
const SECTION := "prefs"
const GUEST_ID_PREF := "tygazen.presence.guestId"
const SKIPPED_SIGNED_IN := "[Tygazen] guest presence skipped: player is signed in"
const _ABC := "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"

var client: TygaZenGameCenterClient
var last_error := ""
var active := false
var last: Variant = null
var joins := 0
var said := PackedStringArray()

var _is_guest: Callable
var _generation := 0

func _init(_l0: TygaZenGameCenterClient, _l1: Callable = Callable()) -> void:
	client = _l0
	_is_guest = _l1

func join(_l0: String, _l1: String = "") -> Dictionary:
	var _l2 := guest_id_refusal(_l0)
	if not _l2.is_empty():
		return _refuse(_l2)
	var _l3: TygaZenGameCenterConfig = client.config if client != null else null
	var _l4 := _l3.presence_proxy_url.strip_edges() if _l3 != null else ""
	if _l3 == null or (_l4.is_empty() and TygaZenClipsRuntime.tooling_game_key().is_empty()):
		return _refuse(NOT_CONFIGURED, "set TygaZenGameCenterConfig.presence_proxy_url (your backend adds a progress or "
			+ "full key and forwards to POST /api/v1/presence/guest), or run editor/server tooling with TYGAZEN_GAME_KEY. "
			+ "A key must never ship in a player build.")
	var _l5: Dictionary = await TygaZenExtensionTransport.fetch(client, MODULE, _l4, PREFIX, "/guest",
		body(_l0, _l1), HTTPClient.METHOD_POST)
	last_error = error_word(_l5)
	return _l5

func run(_l0: Variant = null, _l1: Variant = null, _l2: Callable = Callable()) -> void:
	_generation += 1
	var _l3 := _generation
	if not _guest():
		active = false
		_say(SKIPPED_SIGNED_IN)
		return
	var _l4: String = default_guest_id() if _l0 == null else str(_l0)
	var _l5: String = device_country() if _l1 == null else normal_country(str(_l1))
	active = true
	var _l6 := DEFAULT_REJOIN_SECONDS
	while _l3 == _generation:
		if not _guest():
			_end(_l3)
			_say(SKIPPED_SIGNED_IN)
			return
		var _l7: Dictionary = await join(_l4, _l5)
		if _l3 != _generation:
			return
		last = _l7
		joins += 1
		if _l2.is_valid():
			_l2.call(bool(_l7.get("ok", false)), _l7)
		var _l8 := bool(_l7.get("ok", false))
		if not _l8 and stops_loop(_l7):
			_end(_l3)
			_say("[Tygazen] guest presence stopped: " + str(_l7.get("error", "refused")), true)
			return
		if not _l8:
			_say("[Tygazen] guest presence join failed, trying again in %d s: %s" % [_l6, str(_l7.get("error", "no answer"))], true)
		_l6 = next_beat(_l8, _l7, _l6)
		var _l9 := Time.get_ticks_msec() + _l6 * 1000
		var _l10 := Engine.get_main_loop() as SceneTree
		while _l3 == _generation and Time.get_ticks_msec() < _l9:
			if _l10 == null:
				_end(_l3)
				return
			if await TygaZenExit.frame():
				_end(_l3)
				return

func stop() -> void:
	_generation += 1
	active = false

func _end(_l0: int) -> void:
	if _l0 == _generation:
		_generation += 1
		active = false

func _guest() -> bool:
	return not _is_guest.is_valid() or bool(_is_guest.call())

func _say(_l0: String, _l1 := false) -> void:
	said.append(_l0)
	if _l1:
		push_warning(_l0)
	else:
		print(_l0)

func _refuse(_l0: String, _l1 := "") -> Dictionary:
	last_error = _l0
	return TygaZenGameCenterClient.fail(_l0, _l1)

static func body(_l0: String, _l1: String = "") -> String:
	var _l2 := normal_country(_l1)
	return "{\"guestId\":\"" + _l0.replace("\\", "").replace("\"", "") + "\"" \
		+ ((",\"country\":\"" + _l2 + "\"") if not _l2.is_empty() else "") + "}"

static func guest_id_refusal(_l0: String) -> String:
	if _l0.is_empty():
		return "guestId_required"
	if is_persona_key(_l0):
		return "guestId_is_a_personaKey"
	if _l0.length() < 8 or _l0.length() > 64:
		return "guestId_invalid"
	for _l1 in _l0:
		if not (_ABC.contains(_l1) or _l1 == "_" or _l1 == "-"):
			return "guestId_invalid"
	return ""

static func is_persona_key(_l0: String) -> bool:
	if _l0.length() != 24:
		return false
	for _l1 in _l0:
		if not "0123456789abcdefABCDEF".contains(_l1):
			return false
	return true

static func stops_loop(_l0: Variant) -> bool:
	if not (_l0 is Dictionary) or bool(_l0.get("ok", false)):
		return false
	var _l1 := str(_l0.get("error", ""))
	if _l1.is_empty():
		return false
	return _l1.contains("guestId_") or _l1.begins_with(NOT_CONFIGURED)

static func next_beat(_l0: bool, _l1: Variant, _l2: int) -> int:
	if _l0 and _l1 is Dictionary and _l1.get("data") is Dictionary:
		var _l3 := int(_l1["data"].get("rejoinSeconds", 0))
		if _l3 > 0:
			return _l3
	return _l2 if _l2 > 0 else DEFAULT_REJOIN_SECONDS

static func error_word(_l0: Dictionary) -> String:
	if bool(_l0.get("ok", false)):
		return ""
	var _l1 := str(_l0.get("error", ""))
	if _l1.begins_with("http "):
		var _l2 := _l1.find(": ")
		return _l1 if _l2 < 0 else _l1.substr(0, _l2) + " " + _l1.substr(_l2 + 2)
	return _l1

static func default_guest_id() -> String:
	var _l0 := ConfigFile.new()
	_l0.load(FILE)
	var _l1 := str(_l0.get_value(SECTION, GUEST_ID_PREF, ""))
	if guest_id_refusal(_l1).is_empty():
		return _l1
	var _l2 := new_guest_id()
	_l0.set_value(SECTION, GUEST_ID_PREF, _l2)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://tygazen"))
	_l0.save(FILE)
	return _l2

static func new_guest_id() -> String:
	var _l0 := Crypto.new().generate_random_bytes(20)
	var _l1 := ""
	for _l2 in _l0:
		_l1 += _ABC[_l2 % _ABC.length()]
	return _l1

static func device_country() -> String:
	return country_from(locale_region(OS.get_locale()))

static func locale_region(_l0: String) -> String:
	var _l1 := _l0.get_slice(".", 0).get_slice("@", 0).replace("-", "_")
	var _l2 := _l1.split("_", false)
	for _l3 in range(1, _l2.size()):
		if _l2[_l3].length() == 2:
			return _l2[_l3]
	return ""

static func country_from(_l0: String) -> String:
	var _l1 := normal_country(_l0)
	return "" if _l1 == "IV" else _l1

static func normal_country(_l0: String) -> String:
	var _l1 := _l0.strip_edges().to_upper()
	if _l1.length() != 2:
		return ""
	for _l2 in _l1:
		if _l2 < "A" or _l2 > "Z":
			return ""
	return _l1

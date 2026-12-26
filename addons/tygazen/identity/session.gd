class_name TygaZenSession
extends RefCounted

const FILE := "user://tygazen/session.cfg"
const LAST_FILE := "user://tygazen/last_player.cfg"

class PlayerRef:
	var id := ""
	var handle := ""
	var profile_url := ""
	var persona_key := ""
	var email_verified := false

	static func from_dict(_l0: Dictionary) -> PlayerRef:
		var _l1 := PlayerRef.new()
		_l1.id = str(_l0.get("id", ""))
		_l1.handle = str(_l0.get("handle", ""))
		_l1.profile_url = str(_l0.get("profileUrl", _l0.get("profile_url", "")))
		_l1.persona_key = str(_l0.get("personaKey", _l0.get("persona_key", "")))
		_l1.email_verified = bool(_l0.get("email_verified", _l0.get("emailVerified", false)))
		return _l1

	func to_dict() -> Dictionary:
		return {"id": id, "handle": handle, "profileUrl": profile_url, "personaKey": persona_key,
			"email_verified": email_verified}

	func member_url(_l0: String = "tygazen.com") -> String:
		if not persona_key.is_empty():
			var _l1 := _l0.strip_edges().trim_suffix("/")
			if _l1.is_empty():
				_l1 = "tygazen.com"
			if not _l1.begins_with("http"):
				_l1 = "https://" + _l1
			return _l1 + "/t/" + persona_key
		return profile_url

var _player: PlayerRef = null
var _loaded := false
signal changed(player)

func current() -> PlayerRef:
	if not _loaded:
		_loaded = true
		var _l0 := ConfigFile.new()
		if _l0.load(FILE) == OK and _l0.has_section_key("player", "id"):
			_player = PlayerRef.new()
			_player.id = str(_l0.get_value("player", "id", ""))
			_player.handle = str(_l0.get_value("player", "handle", ""))
			_player.profile_url = str(_l0.get_value("player", "profile_url", ""))
			_player.persona_key = str(_l0.get_value("player", "persona_key", ""))
			_player.email_verified = bool(_l0.get_value("player", "email_verified", false))
	return _player

func is_guest() -> bool:
	var _l0 := current()
	return _l0 == null or (_l0.id.is_empty() and _l0.persona_key.is_empty())

func set_player(_l0: PlayerRef) -> void:
	_loaded = true
	_player = _l0
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://tygazen"))
	if _l0 == null:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))
	else:
		drop_guest()
		if not _l0.persona_key.is_empty():
			var _l1 := ConfigFile.new()
			_l1.set_value("player", "handle", _l0.handle)
			_l1.set_value("player", "persona_key", _l0.persona_key)
			_l1.save(LAST_FILE)
		var _l2 := ConfigFile.new()
		_l2.set_value("player", "id", _l0.id)
		_l2.set_value("player", "handle", _l0.handle)
		_l2.set_value("player", "profile_url", _l0.profile_url)
		_l2.set_value("player", "persona_key", _l0.persona_key)
		_l2.set_value("player", "email_verified", _l0.email_verified)
		_l2.save(FILE)
	changed.emit(_l0)

signal signed_out(player)

signal renew_retired(secret: String)

func sign_out() -> void:
	var _l0 := current()
	var _l1 := renew_secret()
	drop_renew()
	set_player(null)
	if not _l1.is_empty():
		renew_retired.emit(_l1)
	if _l0 != null:
		signed_out.emit(_l0)

const RENEW_SECRET_FILE := "user://tygazen/renew"
const RENEW_FILE := "user://tygazen/renew.cfg"

func renew_secret() -> String:
	var _l0 := FileAccess.get_file_as_string(RENEW_SECRET_FILE).strip_edges() if FileAccess.file_exists(RENEW_SECRET_FILE) else ""
	if TygaZenGameCenterClient.is_poll_token(_l0):
		return _l0
	var _l1 := ConfigFile.new()
	if _l1.load(RENEW_FILE) != OK:
		return ""
	var _l2 := str(_l1.get_value("renew", "secret", ""))
	return _l2 if TygaZenGameCenterClient.is_poll_token(_l2) else ""

func keep_renew(_l0: String) -> void:
	if not TygaZenGameCenterClient.is_poll_token(_l0):
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://tygazen"))
	_write_renew_file(_l0)
	var _l1 := ConfigFile.new()
	_l1.set_value("renew", "secret", _l0)
	_l1.save(RENEW_FILE)

func adopt_renew(_l0: Variant) -> bool:
	if not (_l0 is String) or not TygaZenGameCenterClient.is_poll_token(_l0):
		return false
	var _l1 := renew_secret()
	keep_renew(_l0)
	if not _l1.is_empty() and _l1 != _l0:
		renew_retired.emit(_l1)
	return true

func drop_renew() -> void:
	_remove(RENEW_SECRET_FILE)
	_remove(RENEW_SECRET_FILE + ".tmp")
	_remove(RENEW_FILE)

static func _write_renew_file(_l0: String) -> void:
	var _l1 := RENEW_SECRET_FILE + ".tmp"
	var _l2 := FileAccess.open(_l1, FileAccess.WRITE)
	if _l2 == null:
		push_warning("[Tygazen] the renew secret could not be written to its file (%s); renew.cfg keeps it"
			% error_string(FileAccess.get_open_error()))
		return
	_l2.store_string(_l0)
	_l2.flush()
	_l2.close()
	var _l3 := DirAccess.rename_absolute(ProjectSettings.globalize_path(_l1), ProjectSettings.globalize_path(RENEW_SECRET_FILE))
	if _l3 != OK:
		_remove(_l1)
		push_warning("[Tygazen] the renew secret could not be written to its file (%s); renew.cfg keeps it" % error_string(_l3))

func can_renew() -> bool:
	return not renew_secret().is_empty()

static func _remove(_l0: String) -> void:
	if FileAccess.file_exists(_l0):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_l0))

func last_player() -> PlayerRef:
	var _l0 := ConfigFile.new()
	if _l0.load(LAST_FILE) != OK:
		return null
	var _l1 := PlayerRef.new()
	_l1.handle = str(_l0.get_value("player", "handle", ""))
	_l1.persona_key = str(_l0.get_value("player", "persona_key", ""))
	return _l1 if not _l1.persona_key.is_empty() else null

func forget_last_player() -> void:
	if FileAccess.file_exists(LAST_FILE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(LAST_FILE))

static var _adopted := {}
static var guest_refresh := Callable()

static func adopt_guest(_l0: Variant) -> Error:
	if not _l0 is Dictionary:
		return ERR_INVALID_DATA
	var _l1: Dictionary = _l0
	var _l2: Variant = _l1.get("signupToken")
	if not (_l1.get("guest") is bool and _l1.get("guest") == true) or not _l2 is String or (_l2 as String).is_empty():
		return ERR_INVALID_DATA
	_adopted = {"token": _l2, "personaKey": _str(_l1.get("personaKey")), "handle": _str(_l1.get("handle")),
		"expiresAt": _str(_l1.get("signupTokenExpiresAt"))}
	return OK

static func _str(_l0: Variant) -> String:
	return "" if _l0 == null else str(_l0)

static func adopted_guest() -> Variant:
	if _adopted.is_empty():
		return null
	return {"personaKey": _adopted.personaKey, "handle": _adopted.handle, "expiresAt": _adopted.expiresAt}

static func adopted_guest_token() -> String:
	return "" if _adopted.is_empty() else str(_adopted.token)

static func adopted_guest_expiry() -> float:
	return -1.0 if _adopted.is_empty() else iso_unix(str(_adopted.expiresAt))

static func iso_unix(_l0: String) -> float:
	var _l1 := RegEx.create_from_string(
		"^(\\d{4})-(\\d{2})-(\\d{2})[T ](\\d{2}):(\\d{2}):(\\d{2})(\\.\\d+)?(Z|([+-])(\\d{2}):?(\\d{2}))?$")
	var _l2 := _l1.search(_l0.strip_edges())
	if _l2 == null:
		return -1.0
	var _l3 := float(Time.get_unix_time_from_datetime_dict({"year": int(_l2.get_string(1)), "month": int(_l2.get_string(2)),
		"day": int(_l2.get_string(3)), "hour": int(_l2.get_string(4)), "minute": int(_l2.get_string(5)),
		"second": int(_l2.get_string(6))}))
	if not _l2.get_string(7).is_empty():
		_l3 += float(_l2.get_string(7))
	if not _l2.get_string(9).is_empty():
		var _l4 := int(_l2.get_string(10)) * 3600 + int(_l2.get_string(11)) * 60
		_l3 -= _l4 if _l2.get_string(9) == "+" else -_l4
	return _l3

static func drop_guest() -> void:
	_adopted = {}

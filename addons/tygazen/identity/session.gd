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

func sign_out() -> void:
	var _l0 := current()
	set_player(null)
	if _l0 != null:
		signed_out.emit(_l0)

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

class_name TygaZenClipsRuntime
extends Node

enum Outcome { DELIVERED, RETRY_LATER, REJECTED, NOT_LIVE, NOT_FORWARDED, NOT_AUTHORISED }
enum Transport { NONE, PROXY, TOOLING, DIRECT }

const ENV_KEY := "TYGAZEN_GAME_KEY"
const FOOTAGE_GRACE := 150.0
const FOOTAGE_RETRY := 30.0
const FOOTAGE_WAITING_MAX := 20
const NOT_FORWARDED_WORDS := "[Tygazen] your backend (clips_proxy_url) does not forward the clips routes yet " + \
	"(/api/gc/clips/events, /api/gc/clips/assets/presign, /api/gc/clips/assets): events and footage are KEPT and " + \
	"sent once it does. Said once per run."

var config: TygaZenGameCenterConfig
var transport: int = Transport.NONE
var session := ""
var queue: TygaZenClipEventQueue
var last_response_body := ""
var last_outcome: int = Outcome.DELIVERED
var _player_token: Callable
var _said_not_live := false
var _flushing := false
var _timer: Timer
var replay: TygaZenReplayBuffer
var _said_no_footage := false
var _said_not_forwarded := false
var _said_not_authorised := false
var _said_busy := false
var member: Callable = Callable()
var _reporting := false
var _said_guest_set := false
var _said_meta_key := false
var _said_rejected := {}
var waiting_footage: Array[Dictionary] = []
var _footage_timer: Timer

static func tooling_allowed() -> bool:
	return OS.has_feature("editor") or OS.has_feature("dedicated_server")

static func tooling_game_key() -> String:
	return OS.get_environment(ENV_KEY).strip_edges() if tooling_allowed() else ""

static func transport_for(_l0: TygaZenGameCenterConfig) -> int:
	if _l0 == null:
		return Transport.NONE
	if not _l0.clips_proxy_url.strip_edges().is_empty():
		return Transport.PROXY
	if not tooling_game_key().is_empty():
		return Transport.TOOLING
	if not _l0.public_client_id.strip_edges().is_empty():
		return Transport.DIRECT
	return Transport.NONE

static func configured(_l0: TygaZenGameCenterConfig) -> bool:
	return transport_for(_l0) != Transport.NONE

func start(_l0: TygaZenGameCenterConfig, _l1: Callable = Callable(), _l2: String = TygaZenClipEventQueue.FILE) -> bool:
	if _l0 == null:
		push_error("[Tygazen] Clips: a GameCenterConfig is required.")
		return false
	transport = transport_for(_l0)
	if transport == Transport.NONE:
		push_error("[Tygazen] clip telemetry is OFF: set clips_proxy_url on your GameCenterConfig (your backend holds " +
			"the vgk_ ingest key and forwards to /api/gc/clips/events), or public_client_id once the game center issues " +
			"them. Identity and avatars are unaffected. A key must never go in the build: the release gate fails on one.")
		return false
	config = _l0
	_player_token = _l1
	session = Crypto.new().generate_random_bytes(16).hex_encode()
	_said_not_live = false
	_said_not_forwarded = false
	_said_not_authorised = false
	_said_busy = false
	_said_guest_set = false
	_said_meta_key = false
	_said_rejected = {}
	TygaZenClipsConsent.migrate_legacy()
	queue = TygaZenClipEventQueue.new(config.clips_verbose_logging, _l2)
	_timer = Timer.new()
	_timer.wait_time = maxf(1.0, float(config.clips_flush_interval_seconds))
	_timer.one_shot = false
	_timer.timeout.connect(flush)
	add_child(_timer)
	_timer.start()
	if config.clips_verbose_logging:
		print("[Tygazen] clip telemetry on, transport: " + ["none", "backend proxy", "tooling key", "keyless client id"][transport])
	_replay_restored.call_deferred()
	_said_no_footage = false
	replay = TygaZenReplayBuffer.new()
	replay.name = "ReplayBuffer"
	add_child(replay)
	replay.footage_ready.connect(_on_footage_ready)
	replay.footage_failed.connect(_on_footage_failed)
	apply_recording()
	report_consent.call_deferred()
	return true

func recording_block() -> String:
	if config == null or not config.clips_record:
		return TygaZenReplayBuffer.OFF
	var _l0 := _member_key()
	if _l0.is_empty():
		return "a guest is never recorded: the player is not signed in to TygaZen"
	match TygaZenClipsConsent.answer(_l0):
		TygaZenClipsConsent.UNKNOWN:
			return "the player has not been asked yet (TygaZen.Clips.AskConsent): nothing is recorded until they say yes"
		TygaZenClipsConsent.NO:
			return "the player turned clip recording off"
	return ""

func _member_key() -> String:
	return str(member.call()) if member.is_valid() else ""

func stamp_member(_l0: Dictionary) -> Dictionary:
	var _l1 := _member_key()
	if _l1.is_empty():
		return _l0
	if _l0.has("personaKey") and _l0["personaKey"] != null and str(_l0["personaKey"]) != _l1 and not _said_meta_key:
		_said_meta_key = true
		push_warning(("[Tygazen] clip meta.personaKey '%s' is not the signed-in Tygazen's; the SDK sends the signed-in " +
			"member's personaKey instead (it is set automatically: you do not need to pass it). Said once per run.") %
			str(_l0["personaKey"]))
	var _l2 := _l0.duplicate()
	_l2["personaKey"] = _l1
	return _l2

func apply_recording() -> void:
	if replay == null or config == null:
		return
	var _l0 := recording_block()
	if _l0.is_empty():
		_said_no_footage = false
		_begin_replay.call_deferred()
	else:
		if replay.available():
			replay.end()
		replay._why = _l0
		_said_no_footage = false

func set_recording(_l0: bool) -> void:
	if not TygaZenClipsConsent.set_answer(_member_key(), _l0):
		warn_guest_set()
		return
	apply_recording()
	report_consent()

func warn_guest_set() -> void:
	if _said_guest_set:
		return
	_said_guest_set = true
	push_warning("[Tygazen] Clips.SetRecording: no Tygazen is signed in, so there is nobody to keep the answer for. " +
		"Guests are never recorded; ask again once a member signs in. Said once per run.")

func on_session_changed() -> void:
	apply_recording()
	report_consent()

func report_consent() -> bool:
	var _l0 := _member_key()
	var _l1 := TygaZenClipsConsent.answer(_l0)
	if transport != Transport.PROXY or _l1 == TygaZenClipsConsent.UNKNOWN or _l0.is_empty() or _reporting:
		return false
	if TygaZenClipsConsent.reported(_l0) == _l1:
		return true
	_reporting = true
	var _l2 := await _request(config.clips_proxy_url.strip_edges().trim_suffix("/") + "/api/gc/clips/consent", _headers(),
		HTTPClient.METHOD_POST, JSON.stringify({"granted": _l1 == TygaZenClipsConsent.YES, "personaKey": _l0}))
	_reporting = false
	if _l2["code"] >= 200 and _l2["code"] < 300:
		if TygaZenClipsConsent.answer(_l0) == _l1:
			TygaZenClipsConsent.set_reported(_l0, _l1)
		return true
	if config.clips_verbose_logging:
		push_warning("[Tygazen] the clip consent was not confirmed by your backend (%d): sent again on the next flush" % _l2["code"])
	return false

func _begin_replay() -> void:
	if replay == null or config == null or replay.available() or not recording_block().is_empty():
		return
	if replay.begin(config) and config.clips_verbose_logging:
		print("[Tygazen] clip footage on: %s, %dx%d at %d fps, keeping %d s" % [TygaZenClipEncoders.name(),
			replay.width, replay.height, replay.fps, replay.keep])

static func now() -> float:
	return Time.get_ticks_msec() / 1000.0

func enabled() -> bool:
	return config != null

func track(_l0: String, _l1: Dictionary = {}) -> bool:
	return not _enqueue(_l0, null, null, _l1).is_empty()

const STANDARD_START := -3.0
const STANDARD_DURATION := 5.0

func standard_moment(_l0: String, _l1: Dictionary = {}) -> bool:
	return clip_moment(_l0, STANDARD_START, STANDARD_DURATION, _l1)

func clip_moment(_l0: String, start: float, _l1: float, _l2: Dictionary = {}) -> bool:
	var _l3 := replay != null and replay.available()
	if config != null and not _l3 and not _said_no_footage:
		_said_no_footage = true
		push_warning(("[Tygazen] ClipMoment('%s'): replay capture not available (%s). Events are sent telemetry-only " +
			"(they still count toward base rates).") % [
			_l0, replay.unavailable_reason() if replay != null else TygaZenReplayBuffer.OFF])
	var _l4 := now() + maxf(0.0, start + _l1) + FOOTAGE_GRACE if _l3 else 0.0
	var _l5 := _enqueue(_l0, start, _l1, _l2, _l4)
	if _l5.is_empty():
		return false
	if _l3:
		replay.keep_moment(_l5, TygaZenRules.trim_event_name(_l0), start, _l1, _l2)
	return true

func _enqueue(_l0: String, start, _l1, _l2: Dictionary, _l3: float = 0.0) -> String:
	if config == null:
		push_warning("[Tygazen] clip event '%s' dropped: call TygaZen.Init first." % _l0)
		return ""
	var _l4 := TygaZenRules.trim_event_name(_l0)
	if not TygaZenRules.is_canonical_event_name(_l4):
		push_error("[Tygazen] event name '%s' is not lower_snake_case and was NOT queued. Use a-z, 0-9 and single underscores between words (e.g. 'boss_down')." % _l0)
		return ""
	var _l5 := Crypto.new().generate_random_bytes(16).hex_encode()
	queue.enqueue(TygaZenClipEventQueue.wire(_l4, _l5, Time.get_datetime_string_from_system(true, false) + "Z",
		session, start, _l1, stamp_member(_l2)), _l3)
	return _l5

func _events_url() -> String:
	if transport == Transport.PROXY:
		return config.clips_proxy_url.strip_edges().trim_suffix("/") + "/api/gc/clips/events"
	return config.base_url() + "/api/v1/clips/events"

func _headers() -> PackedStringArray:
	var _l0 := PackedStringArray(["Content-Type: application/json", "Accept: application/json"])
	match transport:
		Transport.PROXY:
			var _l1 := _token()
			if not _l1.is_empty():
				_l0.append("Authorization: Bearer " + _l1)
		Transport.TOOLING:
			_l0.append("Authorization: Bearer " + tooling_game_key())
		Transport.DIRECT:
			_l0.append("X-TygaZen-Client: " + config.public_client_id)
	if not config.title_slug.is_empty():
		_l0.append("X-TygaZen-Title: " + config.title_slug)
	return _l0

func _token() -> String:
	var _l0 := config.player_token if config != null and config.player_token.is_valid() else _player_token
	return str(_l0.call()) if _l0.is_valid() else ""

func _post(_l0: String) -> int:
	if not is_inside_tree():
		return Outcome.RETRY_LATER
	var _l1 := HTTPRequest.new()
	_l1.timeout = 20.0
	add_child(_l1)
	var _l2 := _l1.request(_events_url(), _headers(), HTTPClient.METHOD_POST, _l0)
	if _l2 != OK:
		_l1.queue_free()
		return Outcome.RETRY_LATER
	var _l3: Array = await TygaZenExit.request(_l1)
	if is_instance_valid(_l1):
		_l1.queue_free()
	var _l4: int = _l3[0]
	var _l5: int = _l3[1]
	last_response_body = (_l3[3] as PackedByteArray).get_string_from_utf8()
	if _l4 == HTTPRequest.RESULT_SUCCESS and _l5 >= 200 and _l5 < 300:
		if config.clips_verbose_logging:
			print("[Tygazen] clips flush ok: " + last_response_body)
		return Outcome.DELIVERED
	if _l4 != HTTPRequest.RESULT_SUCCESS or _l5 == 408 or _l5 == 429 or _l5 >= 500:
		if config.clips_verbose_logging:
			push_warning("[Tygazen] clips flush deferred (%d): will retry" % _l5)
		return Outcome.RETRY_LATER
	if transport == Transport.DIRECT and (_l5 == 401 or _l5 == 403 or _l5 == 404):
		return Outcome.NOT_LIVE
	if transport == Transport.PROXY and (_l5 == 404 or _l5 == 405):
		return Outcome.NOT_FORWARDED
	if transport == Transport.PROXY and (_l5 == 401 or _l5 == 403):
		return Outcome.NOT_AUTHORISED
	if config.clips_verbose_logging or not _said_rejected.has(_l5):
		_said_rejected[_l5] = true
		push_error("[Tygazen] clips batch REJECTED (%d): %s" % [_l5, last_response_body])
	return Outcome.REJECTED

func _replay_restored() -> void:
	if queue == null or queue.restored_raw.is_empty():
		return
	var _l0: int = await _post("{\"events\":[" + ",".join(queue.restored_raw) + "]}")
	last_outcome = _l0
	if _l0 == Outcome.NOT_LIVE:
		_say_not_live()
	if _l0 == Outcome.NOT_FORWARDED:
		_say_not_forwarded()
	if _l0 == Outcome.NOT_AUTHORISED:
		_say_not_authorised()
	if not _l0 in [Outcome.RETRY_LATER, Outcome.NOT_FORWARDED, Outcome.NOT_AUTHORISED]:
		queue.clear_restored()

func flush() -> int:
	if config == null or _flushing:
		return Outcome.DELIVERED
	if transport == Transport.PROXY and not _reporting:
		report_consent()
	queue.release_overdue(now())
	if queue.ready() == 0:
		return Outcome.DELIVERED
	_flushing = true
	var _l0 := queue.take_batch(config.clips_max_batch)
	var _l1: int = await _post(JSON.stringify({"events": _l0}))
	last_outcome = _l1
	match _l1:
		Outcome.DELIVERED:
			queue.commit()
		Outcome.RETRY_LATER:
			queue.requeue(_l0)
		Outcome.REJECTED:
			queue.commit()
		Outcome.NOT_LIVE:
			_say_not_live()
			queue.commit()
		Outcome.NOT_FORWARDED:
			_say_not_forwarded()
			queue.requeue(_l0)
		Outcome.NOT_AUTHORISED:
			_say_not_authorised()
			queue.requeue(_l0)
	_flushing = false
	return _l1

func _on_footage_ready(_l0: Dictionary) -> void:
	var _l1: String = _l0["file_path"]
	if config == null:
		TygaZenReplayBuffer._remove(_l1)
		return
	var _l2: Dictionary = await upload_footage(_l1, str(_l0["event_name"]) + ".mp4")
	if _l2.get("keep", false) and _keep_waiting(_l0):
		return
	TygaZenReplayBuffer._remove(_l1)
	var _l3: String = _l2.get("asset_id", "")
	if _l3.is_empty():
		push_warning("[Tygazen] ClipMoment('%s'): footage recorded but not sent (%s). The event goes without it." % [
			_l0["event_name"], _l2.get("error", "")])
	if queue != null and not queue.release(_l0["event_id"], _l3) and not _l3.is_empty():
		push_warning("[Tygazen] ClipMoment('%s'): footage arrived after the event had gone; it is stored but not attached." % _l0["event_name"])

func _keep_waiting(_l0: Dictionary) -> bool:
	var _l1 := waiting_footage.any(func(w: Dictionary) -> bool: return w["event_id"] == _l0["event_id"])
	if not _l1 and waiting_footage.size() >= FOOTAGE_WAITING_MAX:
		push_warning("[Tygazen] ClipMoment('%s'): %d recordings are already waiting for your backend; this one goes without footage." % [
			_l0["event_name"], FOOTAGE_WAITING_MAX])
		return false
	if queue != null:
		queue.extend_hold(_l0["event_id"], now() + FOOTAGE_RETRY + FOOTAGE_GRACE)
	if not _l1:
		waiting_footage.append({"file_path": _l0["file_path"], "event_id": _l0["event_id"],
			"event_name": _l0["event_name"]})
	if _footage_timer == null and is_inside_tree():
		_footage_timer = Timer.new()
		_footage_timer.wait_time = FOOTAGE_RETRY
		_footage_timer.timeout.connect(retry_waiting_footage)
		add_child(_footage_timer)
	if _footage_timer != null and _footage_timer.is_stopped():
		_footage_timer.start()
	return true

func retry_waiting_footage() -> void:
	var _l0 := waiting_footage.duplicate()
	waiting_footage.clear()
	for w in _l0:
		if not FileAccess.file_exists(w["file_path"]):
			if queue != null:
				queue.release(w["event_id"], "")
			continue
		await _on_footage_ready(w)
	if waiting_footage.is_empty() and _footage_timer != null:
		_footage_timer.stop()

func _on_footage_failed(_l0: String, _l1: String) -> void:
	if queue != null:
		queue.release(_l0, "")

func upload_footage(_l0: String, _l1: String) -> Dictionary:
	if transport != Transport.PROXY:
		return {"error": "footage is sent through your backend: set clips_proxy_url"}
	var _l2 := FileAccess.get_file_as_bytes(_l0)
	if _l2.is_empty():
		return {"error": "the recorded file is empty or cannot be read"}
	var _l3 := config.clips_proxy_url.strip_edges().trim_suffix("/") + "/api/gc/clips/assets"
	var _l4 := await _request(_l3 + "/presign", _headers(), HTTPClient.METHOD_POST,
		JSON.stringify({"content_type": "video/mp4", "size_bytes": _l2.size()}))
	var _l5 = _l4["json"]
	if _l4["code"] < 200 or _l4["code"] >= 300 or not (_l5 is Dictionary) or str(_l5.get("upload_url", "")).is_empty() \
			or str(_l5.get("key", "")).is_empty():
		if _kept(_l4["code"]):
			return {"error": "your backend did not take /api/gc/clips/assets/presign yet (%d)" % _l4["code"], "keep": true}
		return {"error": "upload ticket refused (%d)%s" % [_l4["code"], _said(_l5)]}
	var _l6 := int(_l5.get("max_bytes", 0))
	if _l6 > 0 and _l2.size() > _l6:
		return {"error": "the clip is %d bytes, over the %d byte limit" % [_l2.size(), _l6]}
	var _l7 := str(_l5.get("content_type", ""))
	var _l8 := await _request(str(_l5["upload_url"]), PackedStringArray(["Content-Type: " + (_l7 if not _l7.is_empty() else "video/mp4")]),
		HTTPClient.METHOD_PUT, _l2, 90.0)
	if _l8["code"] < 200 or _l8["code"] >= 300:
		if _kept(_l8["code"], true):
			return {"error": "the storage upload did not go through yet (%d)" % _l8["code"], "keep": true}
		return {"error": "upload failed (%d)" % _l8["code"]}
	var _l9 := await _request(_l3, _headers(), HTTPClient.METHOD_POST, JSON.stringify({"key": _l5["key"], "filename": _l1}))
	var _l10 = _l9["json"]
	if _l9["code"] >= 200 and _l9["code"] < 300 and _l10 is Dictionary and _l10.get("asset") is Dictionary \
			and not str(_l10["asset"].get("id", "")).is_empty():
		return {"asset_id": str(_l10["asset"]["id"])}
	if _kept(_l9["code"]):
		return {"error": "your backend did not take /api/gc/clips/assets yet (%d)" % _l9["code"], "keep": true}
	return {"error": "the upload was not registered (%d)%s" % [_l9["code"], _said(_l10)]}

func _kept(_l0: int, _l1: bool = false) -> bool:
	if _l0 == 0 or _l0 == 408 or _l0 == 429 or (_l0 >= 500 and _l0 != 501):
		_say_busy()
		return true
	if _l1:
		return false
	if _l0 == 404 or _l0 == 405 or _l0 == 501:
		_say_not_forwarded()
		return true
	if _l0 == 401 or _l0 == 403:
		_say_not_authorised()
		return true
	return false

static func _said(_l0) -> String:
	var _l1 := str(_l0.get("error", "")) if _l0 is Dictionary else ""
	return "" if _l1.is_empty() else ": " + _l1

func _request(_l0: String, _l1: PackedStringArray, _l2: int, _l3, _l4: float = 20.0) -> Dictionary:
	if not is_inside_tree():
		return {"code": 0, "json": null}
	var _l5 := HTTPRequest.new()
	_l5.timeout = _l4
	add_child(_l5)
	var _l6 := _l5.request_raw(_l0, _l1, _l2, _l3 if _l3 is PackedByteArray else str(_l3).to_utf8_buffer())
	if _l6 != OK:
		_l5.queue_free()
		return {"code": 0, "json": null}
	var _l7: Array = await TygaZenExit.request(_l5)
	if is_instance_valid(_l5):
		_l5.queue_free()
	var _l8: int = _l7[1] if _l7[0] == HTTPRequest.RESULT_SUCCESS else 0
	return {"code": _l8, "json": JSON.parse_string((_l7[3] as PackedByteArray).get_string_from_utf8())}

func _say_not_live() -> void:
	if _said_not_live:
		return
	_said_not_live = true
	push_error("[Tygazen] clip ingest is not live for the keyless client-id transport yet: the game center still " +
		"requires a server-side key, so these events are being discarded, not queued. Set clips_proxy_url to your own " +
		"backend to send them today. This is reported once per run.")

func _say_not_forwarded() -> void:
	if _said_not_forwarded:
		return
	_said_not_forwarded = true
	push_warning(NOT_FORWARDED_WORDS)

func _say_busy() -> void:
	if _said_busy:
		return
	_said_busy = true
	push_warning("[Tygazen] your backend (clips_proxy_url) is busy or unreachable: clip footage is KEPT on the device " +
		"and sent again every 30 s. Said once per run.")

func _say_not_authorised() -> void:
	if _said_not_authorised:
		return
	_said_not_authorised = true
	var _l0 := "" if not _token().is_empty() else " No player token is set: call TygaZen.SetPlayerToken once the player signs in."
	push_warning("[Tygazen] your backend refused the player token (401/403): clips are KEPT and sent once it accepts." +
		_l0 + " Said once per run.")

func rates() -> Dictionary:
	if config == null or transport != Transport.TOOLING:
		return TygaZenGameCenterClient.fail("tooling-only", "rates need TYGAZEN_GAME_KEY in the editor or on a server")
	var _l0 := HTTPRequest.new()
	_l0.timeout = 20.0
	add_child(_l0)
	var _l1 := _l0.request(config.base_url() + "/api/v1/clips/events/rates", _headers(), HTTPClient.METHOD_GET)
	if _l1 != OK:
		_l0.queue_free()
		return TygaZenGameCenterClient.fail(TygaZenGameCenterClient.TRANSPORT, error_string(_l1))
	var _l2: Array = await TygaZenExit.request(_l0)
	if is_instance_valid(_l0):
		_l0.queue_free()
	var _l3 := (_l2[3] as PackedByteArray).get_string_from_utf8()
	var _l4: Variant = JSON.parse_string(_l3)
	var _l5: bool = _l2[0] == HTTPRequest.RESULT_SUCCESS and _l2[1] >= 200 and _l2[1] < 300 and _l4 != null
	return {"ok": _l5, "status": _l2[1], "error": "" if _l5 else "http", "detail": "" if _l5 else _l3.left(400), "data": _l4}

func _notification(_l0: int) -> void:
	if _l0 == NOTIFICATION_APPLICATION_PAUSED and config != null:
		flush()

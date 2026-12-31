class_name TygaZenReplayBuffer
extends Node

signal footage_ready(footage: Dictionary)
signal footage_failed(event_id: String, reason: String)

const DIR := "user://tygazen/footage"
const OFF := "recording is off (clips_record on the GameCenterConfig)"
const PICTURE_TIMEOUT := 10.0

static var active: TygaZenReplayBuffer

var encoder: TygaZenClipEncoder
var width := 0
var height := 0
var fps := 0
var keep := 0
var source: Viewport
var read_frame: Callable = _default_read

func _default_read() -> Image:
	var _l0 := _picture()
	return _l0.get_image() if _l0 != null else null

var _scaler := TygaZenClipScaler.new()

func _picture() -> Texture2D:
	var _l0 := source.get_texture() if source != null else null
	if _l0 == null:
		return null
	var _l1 := Rect2i(Vector2i.ZERO, Vector2i(_l0.get_size()))
	var _l2 := Vector2i(width, height)
	if not TygaZenClipScaler.needed(_l1.size, _l1, Rect2i(Vector2i.ZERO, _l2), _l2):
		return _l0
	var _l3 := _scaler.texture(self, _l0, _l1, Rect2i(Vector2i.ZERO, _l2), _l2)
	return _l3 if _l3 != null else _l0
var _why := OFF
var _next := 0.0
var _audio: AudioEffectCapture
var _pending := 0
var read_mode := ""
var cost_ms := 0.0
var pictures := 0
var last_picture_at := -1.0
var picture_timeout := PICTURE_TIMEOUT
var _audio_bus := -1

func available() -> bool:
	return encoder != null

func unavailable_reason() -> String:
	return _why

func begin(_l0: TygaZenGameCenterConfig, _l1: Viewport = null, _l2: TygaZenClipEncoder = null) -> bool:
	end()
	sweep()
	last_picture_at = -1.0
	if _l0 == null or not _l0.clips_record:
		_why = OFF
		return false
	source = _l1 if _l1 != null else (get_viewport() if is_inside_tree() else null)
	if source == null:
		_why = "no viewport to record (the replay buffer is not in the tree)"
		return false
	var _l3 := _l2 if _l2 != null else TygaZenClipEncoders.create()
	if _l3 == null:
		_why = "no clip encoder for " + OS.get_name() + " yet"
		return false
	var _l4 := _screen_size()
	if _l4.x <= 0 or _l4.y <= 0:
		_why = "the viewport has no picture to read back (a headless run, or the dummy renderer)"
		return false
	if read_frame == _default_read and not TygaZenClipFrames.async_readback():
		_why = TygaZenClipFrames.NO_ASYNC
		return false
	var _l5 := TygaZenClipFrames.size_for(_l4, _l0.clips_record_height)
	var _l6 := _l0.clips_record_fps
	var _l7 := clampi(int(round(_l5.x * _l5.y * _l6 * 0.12)), 800000, 12000000)
	if not _l3.start(_l5.x, _l5.y, _l6, _l0.clips_record_seconds, _l7):
		_why = _l3.error()
		return false
	encoder = _l3
	width = _l5.x
	height = _l5.y
	fps = _l6
	keep = _l0.clips_record_seconds
	_next = 0.0
	_pending = 0
	cost_ms = 0.0
	pictures = 0
	_why = ""
	_listen()
	if not RenderingServer.frame_post_draw.is_connected(pump):
		RenderingServer.frame_post_draw.connect(pump)
	active = self
	return true

func end() -> void:
	if RenderingServer.frame_post_draw.is_connected(pump):
		RenderingServer.frame_post_draw.disconnect(pump)
	_unlisten()
	if encoder != null:
		encoder.stop()
	encoder = null
	_scaler.release()
	if active == self:
		active = null
	_why = OFF

func pump() -> void:
	if encoder == null:
		return
	_drain_audio()
	var _l0 := encoder.now()
	if _l0 < _next or _pending > 2:
		return
	_next = maxf(_next + 1.0 / fps, _l0 - 1.0 / fps)
	var _l1 := Time.get_ticks_usec()
	if read_frame == _default_read and _read_async():
		cost_ms += (Time.get_ticks_usec() - _l1) / 1000.0
		return
	read_mode = "sync"
	_push(read_frame.call(), _l1)

func _push(img: Image, _l0: int) -> void:
	if encoder == null:
		return
	var _l1 := TygaZenClipFrames.rgba(img, Rect2i(Vector2i.ZERO, img.get_size()) if img != null else Rect2i(),
		Rect2i(0, 0, width, height), Vector2i(width, height))
	var _l2 := encoder.now()
	if not _l1.is_empty() and encoder.push_frame(_l1, width * 4, false):
		pictures += 1
		last_picture_at = _l2
	cost_ms += (Time.get_ticks_usec() - _l0) / 1000.0

func _read_async() -> bool:
	var _l0 := encoder
	_pending += 1
	if not TygaZenClipFrames.read_async(_picture(), func(img: Image) -> void:
		_pending -= 1
		if encoder == _l0 and img != null:
			_push(img, Time.get_ticks_usec())):
		_pending -= 1
		return false
	read_mode = "async"
	return true

func keep_moment(_l0: String, _l1: String, _l2: float, _l3: float, _l4: Dictionary = {}) -> void:
	if encoder == null:
		return
	var _l5 := encoder
	var _l6 := _l5.now() + _l2
	var _l7 := clampf(_l3, 1.0, float(keep))
	var end := _l6 + _l7
	var _l8 := Time.get_ticks_msec() / 1000.0 + maxf(0.0, end - _l5.now()) + picture_timeout
	while encoder == _l5 and last_picture_at < end and Time.get_ticks_msec() / 1000.0 < _l8:
		await get_tree().process_frame
	if encoder != _l5:
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	var _l9 := "%s/tygazen-clip-%s.mp4" % [DIR, _l0]
	var _l10 := _l5.save(_l6, _l7, ProjectSettings.globalize_path(_l9))
	var _l11 := -1 if _l10 == 0 else 0
	while _l11 == 0:
		await get_tree().process_frame
		if encoder != _l5:
			_remove(_l9)
			return
		_l11 = _l5.job(_l10)
	if _l11 != 1:
		var _l12 := _l5.error()
		_remove(_l9)
		push_warning("[Tygazen] ClipMoment('%s'): no footage kept (%s). The event is still sent." % [_l1, _l12])
		footage_failed.emit(_l0, _l12)
		return
	var _l13 := {"file_path": _l9, "event_id": _l0, "event_name": _l1, "window_start": _l2,
		"window_duration": _l7, "width": width, "height": height, "meta": _l4}
	if footage_ready.get_connections().is_empty():
		push_warning("[Tygazen] ClipMoment('%s'): footage recorded but nothing is set to send it; file removed." % _l1)
		_remove(_l9)
		return
	footage_ready.emit(_l13)

static func sweep() -> void:
	var _l0 := DirAccess.open(DIR)
	if _l0 == null:
		return
	for _l1 in _l0.get_files():
		if _l1.begins_with("tygazen-clip-") and _l1.ends_with(".mp4"):
			_l0.remove(_l1)

static func _remove(_l0: String) -> void:
	if FileAccess.file_exists(_l0):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_l0))

func _screen_size() -> Vector2i:
	var _l0 := source.get_texture()
	return _l0.get_size() if _l0 != null else Vector2i.ZERO

func _listen() -> void:
	_audio_bus = AudioServer.get_bus_index("Master")
	if _audio_bus < 0:
		return
	_audio = AudioEffectCapture.new()
	_audio.buffer_length = 0.5
	AudioServer.add_bus_effect(_audio_bus, _audio)

func _unlisten() -> void:
	if _audio != null and _audio_bus >= 0 and _audio_bus < AudioServer.bus_count:
		for _l0 in AudioServer.get_bus_effect_count(_audio_bus):
			if AudioServer.get_bus_effect(_audio_bus, _l0) == _audio:
				AudioServer.remove_bus_effect(_audio_bus, _l0)
				break
	_audio = null
	_audio_bus = -1

func _drain_audio() -> void:
	if _audio == null:
		return
	var _l0 := _audio.get_frames_available()
	if _l0 > 0:
		encoder.push_audio(_audio.get_buffer(_l0), int(AudioServer.get_mix_rate()))

func _exit_tree() -> void:
	end()

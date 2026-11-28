class_name TygaZenCaptureRecorder
extends Node

signal progress(seconds: float, fraction: float)
signal finished(result: Dictionary)
signal failed(error: String, detail: String)
signal cancelled

enum State { IDLE, RECORDING, FINISHING }

const DIR := "user://tygazen/captures"
const SIZES_MAX := 3840
const FPS := [24, 30, 60]
const DEFAULTS := {
	"size": Vector2i(1080, 1920), "fit": "cover", "fps": 30, "max_seconds": 30.0, "codec": "h264",
	"audio_bus": "Master", "bitrate": 0,
}

var backend: TygaZenCaptureBackend
var state: int = State.IDLE
var clock: Callable = func() -> float: return Time.get_ticks_usec() / 1000000.0

var _opts: Dictionary
var _source: Viewport
var _src: Rect2i
var _dst: Rect2i
var _path := ""
var _t0 := 0.0
var _next_frame := 0
var _frames := 0
var _dropped := 0
var _last_progress := -1.0
var _audio: AudioEffectCapture
var _audio_bus := -1
var _audio_frames := 0
var _audio_rate := 0

func _init(_l0: TygaZenCaptureBackend = null) -> void:
	backend = _l0 if _l0 != null else default_backend()

static func default_backend() -> TygaZenCaptureBackend:
	return TygaZenCaptureNativeBackend.new() if TygaZenCaptureNativeBackend.present() else TygaZenCaptureBackend.new()

func available() -> bool:
	return backend.available()

func recording() -> bool:
	return state == State.RECORDING

static func layout(_l0: Rect2i, _l1: Vector2i, _l2: String) -> Dictionary:
	var _l3 := float(_l0.size.x)
	var _l4 := float(_l0.size.y)
	if _l2 == "contain":
		var _l5 := minf(_l1.x / _l3, _l1.y / _l4)
		var _l6 := int(round(_l3 * _l5))
		var _l7 := int(round(_l4 * _l5))
		return {"src": _l0, "dst": Rect2i((_l1.x - _l6) / 2, (_l1.y - _l7) / 2, _l6, _l7)}
	var _l8 := maxf(_l1.x / _l3, _l1.y / _l4)
	var _l9 := int(round(_l1.x / _l8))
	var _l10 := int(round(_l1.y / _l8))
	var _l11 := Rect2i(_l0.position.x + (_l0.size.x - _l9) / 2, _l0.position.y + (_l0.size.y - _l10) / 2, _l9, _l10)
	return {"src": _l11, "dst": Rect2i(Vector2i.ZERO, _l1)}

func validate(_l0: Dictionary) -> Dictionary:
	var _l1 := DEFAULTS.duplicate()
	_l1.merge(_l0, true)
	var _l2 = _l1["size"]
	if not (_l2 is Vector2i) or _l2.x <= 0 or _l2.y <= 0 or _l2.x % 2 != 0 or _l2.y % 2 != 0 or maxi(_l2.x, _l2.y) > SIZES_MAX:
		return _fail("bad_option", "size: even width and height, at most %d (e.g. Vector2i(1080, 1920))" % SIZES_MAX)
	if not _l1["fit"] in ["cover", "contain"]:
		return _fail("bad_option", "fit: \"cover\" or \"contain\"")
	if not int(_l1["fps"]) in FPS:
		return _fail("bad_option", "fps: one of 24, 30, 60")
	var _l3 := float(_l1["max_seconds"])
	if _l3 < 1.0 or _l3 > 60.0:
		return _fail("bad_option", "max_seconds: 1 to 60")
	_l1["max_seconds"] = _l3
	if not _l1["codec"] in ["h264", "hevc"]:
		return _fail("bad_option", "codec: \"h264\" or \"hevc\"")
	var _l4 := backend.codecs()
	if not _l4.is_empty() and not _l4.has(_l1["codec"]):
		return _fail("bad_option", "codec: this device encodes " + ", ".join(_l4))
	if _l1.has("preroll"):
		return _fail("bad_option", "preroll: not in this SDK version")
	var _l5 := str(_l1["audio_bus"])
	if not _l5.is_empty() and AudioServer.get_bus_index(_l5) < 0:
		return _fail("bad_option", "audio_bus: no bus named '%s'" % _l5)
	var _l6 = _l1.get("source", null)
	if _l6 == null:
		_l6 = get_viewport() if is_inside_tree() else null
	if not (_l6 is Viewport):
		return _fail("bad_option", "source: a Viewport (the recorder is not in the tree, so there is no default)")
	_l1["source"] = _l6
	var _l7: Vector2i = (_l6 as Viewport).get_texture().get_size() if (_l6 as Viewport).get_texture() != null else Vector2i.ZERO
	var _l8 = _l1.get("region", Rect2i(Vector2i.ZERO, _l7))
	if not (_l8 is Rect2i) or _l8.size.x <= 0 or _l8.size.y <= 0:
		return _fail("bad_option", "region: a non-empty Rect2i in the source's pixels")
	_l1["region"] = _l8
	return {"ok": true, "options": _l1}

func start(_l0: Dictionary = {}) -> Dictionary:
	if state != State.IDLE:
		return _fail("busy", "a capture is already running; Stop or Cancel it first")
	if not backend.available():
		return _fail("unavailable", backend.unavailable_reason())
	var _l1 := validate(_l0)
	if not _l1["ok"]:
		return _l1
	_opts = _l1["options"]
	_source = _opts["source"]
	var _l2 := layout(_opts["region"], _opts["size"], _opts["fit"])
	_src = _l2["src"]
	_dst = _l2["dst"]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	var _l3 := Time.get_datetime_string_from_system(true, false).replace(":", "").replace("-", "")
	_path = "%s/%s-%s.mp4" % [DIR, _l3, Crypto.new().generate_random_bytes(4).hex_encode()]
	var _l4 := str(_opts["audio_bus"])
	_audio_rate = int(AudioServer.get_mix_rate()) if not _l4.is_empty() else 0
	var _l5 := backend.begin(ProjectSettings.globalize_path(_path), {
		"width": _opts["size"].x, "height": _opts["size"].y, "fps": int(_opts["fps"]), "codec": _opts["codec"],
		"max_seconds": _opts["max_seconds"],
		"bitrate": int(_opts["bitrate"]), "audio_rate": _audio_rate, "audio_channels": 2 if _audio_rate > 0 else 0})
	if _l5 != OK:
		_remove_file()
		return _fail("native:begin", _why(_l5))
	if not _l4.is_empty():
		_audio = AudioEffectCapture.new()
		_audio.buffer_length = 0.5
		_audio_bus = AudioServer.get_bus_index(_l4)
		AudioServer.add_bus_effect(_audio_bus, _audio)
	if not backend.failed.is_connected(_on_backend_failed):
		backend.failed.connect(_on_backend_failed)
	_t0 = clock.call()
	_next_frame = 0
	_frames = 0
	_dropped = 0
	_audio_frames = 0
	_last_progress = -1.0
	state = State.RECORDING
	if not RenderingServer.frame_post_draw.is_connected(pump):
		RenderingServer.frame_post_draw.connect(pump)
	return {"ok": true, "status": 0, "error": "", "detail": "", "data": {"path": _path}}

func pump() -> void:
	if state != State.RECORDING:
		return
	var _l0: float = clock.call() - _t0
	var _l1 := int(_opts["fps"])
	var _l2 := int(floor(_l0 * _l1 + 1e-6))
	if _l2 >= _next_frame:
		_dropped += _l2 - _next_frame
		var _l3 := _source.get_texture()
		var _l4: int = backend.push_frame(_l3, _src, _dst, float(_l2) / _l1) if _l3 != null else ERR_UNAVAILABLE
		if _l4 == OK:
			_frames += 1
		elif _l4 == ERR_BUSY:
			_dropped += 1
		_next_frame = _l2 + 1
	_drain_audio()
	var _l5: float = _opts["max_seconds"]
	if _l0 - _last_progress >= 0.25 or _last_progress < 0.0:
		_last_progress = _l0
		progress.emit(minf(_l0, _l5), clampf(_l0 / _l5, 0.0, 1.0))
	if _l0 >= _l5:
		stop()

func _drain_audio() -> void:
	if _audio == null:
		return
	var _l0 := _audio.get_frames_available()
	if _l0 <= 0:
		return
	var _l1 := _audio.get_buffer(_l0)
	backend.push_audio(_l1, float(_audio_frames) / _audio_rate)
	_audio_frames += _l1.size()

func stop() -> Dictionary:
	if state != State.RECORDING:
		return _fail("not_recording", "Start a capture first")
	state = State.FINISHING
	var _l0: float = minf(clock.call() - _t0, float(_opts["max_seconds"]))
	_drain_audio()
	_detach()
	var _l1: int = await backend.finish()
	state = State.IDLE
	if _l1 != OK:
		_remove_file()
		var _l2 := _fail("native:finish", _why(_l1))
		failed.emit(_l2["error"], _l2["detail"])
		return _l2
	var _l3 := {"ok": true, "status": 0, "error": "", "detail": "", "data": {
		"path": _path, "seconds": _l0, "frames": _frames, "dropped": _dropped, "size": _opts["size"],
		"codec": _opts["codec"], "audio": _audio_rate > 0}}
	finished.emit(_l3)
	return _l3

func cancel() -> void:
	if state == State.IDLE:
		return
	_detach()
	backend.cancel()
	_remove_file()
	state = State.IDLE
	cancelled.emit()

func _on_backend_failed(_l0: String, _l1: String) -> void:
	if state == State.IDLE:
		return
	_detach()
	backend.cancel()
	_remove_file()
	state = State.IDLE
	failed.emit(_l0, _l1)

func _detach() -> void:
	if RenderingServer.frame_post_draw.is_connected(pump):
		RenderingServer.frame_post_draw.disconnect(pump)
	if _audio != null and _audio_bus >= 0 and _audio_bus < AudioServer.bus_count:
		for _l0 in AudioServer.get_bus_effect_count(_audio_bus):
			if AudioServer.get_bus_effect(_audio_bus, _l0) == _audio:
				AudioServer.remove_bus_effect(_audio_bus, _l0)
				break
	_audio = null
	_audio_bus = -1

func _remove_file() -> void:
	if not _path.is_empty() and FileAccess.file_exists(_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_path))

static func delete_clip(_l0: String) -> bool:
	if not _l0.begins_with(DIR + "/") or not FileAccess.file_exists(_l0):
		return false
	return DirAccess.remove_absolute(ProjectSettings.globalize_path(_l0)) == OK

func _exit_tree() -> void:
	cancel()

func _why(_l0: int) -> String:
	var _l1 := backend.last_error()
	return _l1 if not _l1.is_empty() else error_string(_l0)

static func _fail(_l0: String, _l1: String) -> Dictionary:
	return {"ok": false, "status": 0, "error": _l0, "detail": _l1, "data": null}

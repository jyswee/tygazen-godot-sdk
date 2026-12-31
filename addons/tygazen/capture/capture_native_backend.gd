class_name TygaZenCaptureNativeBackend
extends TygaZenCaptureBackend

const MARGIN := 2

var _enc: TygaZenClipEncoder
var _shared := false
var _opened := false
var _path := ""
var _t0 := 0.0
var _size := Vector2i.ZERO
var _rate := 0
var _error := ""
var _pending := 0
var _scaler := TygaZenClipScaler.new()
var read_mode := ""
var cost_ms := 0.0
var pictures := 0

static func present() -> bool:
	return not TygaZenClipEncoders.name().is_empty()

func available() -> bool:
	return present() and TygaZenClipFrames.async_readback()

func unavailable_reason() -> String:
	if not present():
		return TygaZenClipEncoder.new().error()
	return "" if TygaZenClipFrames.async_readback() else TygaZenClipFrames.NO_ASYNC

func last_error() -> String:
	return _error

func codecs() -> PackedStringArray:
	return PackedStringArray(["h264"]) if present() else PackedStringArray()

func begin(_l0: String, _l1: Dictionary) -> int:
	_error = ""
	var _l2 := TygaZenReplayBuffer.active
	if _l2 != null and _l2.available():
		if float(_l1.get("max_seconds", 0.0)) > _l2.keep:
			_error = "max_seconds is longer than the running replay buffer keeps (clips_record_seconds %d)" % _l2.keep
			return ERR_PARAMETER_RANGE_ERROR
		_enc = _l2.encoder
		_shared = true
	else:
		if not TygaZenClipFrames.async_readback():
			_error = TygaZenClipFrames.NO_ASYNC
			return ERR_UNAVAILABLE
		_enc = TygaZenClipEncoders.create()
		if _enc == null:
			return ERR_UNAVAILABLE
		_shared = false
		var _l3 := int(_l1.get("width", 0))
		var _l4 := int(_l1.get("height", 0))
		var _l5 := int(_l1.get("fps", 30))
		var _l6 := int(_l1.get("bitrate", 0))
		if _l6 <= 0:
			_l6 = clampi(int(round(_l3 * _l4 * _l5 * 0.12)), 800000, 12000000)
		var _l7 := int(ceil(float(_l1.get("max_seconds", 30.0)))) + MARGIN
		if not _enc.start(_l3, _l4, _l5, _l7, _l6):
			_error = _enc.error()
			_enc = null
			return FAILED
		_size = Vector2i(_l3, _l4)
		_rate = int(_l1.get("audio_rate", 0))
	_opened = true
	_path = _l0
	_t0 = _enc.now()
	return OK

func push_frame(_l0: Texture2D, _l1: Rect2i, _l2: Rect2i, _l3: float) -> int:
	if not _opened:
		return ERR_UNAVAILABLE
	if _shared:
		return OK
	if _pending > 2:
		return ERR_BUSY
	var _l4 := Time.get_ticks_usec()
	if _l0 != null and TygaZenClipScaler.needed(Vector2i(_l0.get_size()), _l1, _l2, _size):
		var _l5 := _scaler.texture((Engine.get_main_loop() as SceneTree).root, _l0, _l1, _l2, _size)
		if _l5 != null:
			_l0 = _l5
			_l1 = Rect2i(Vector2i.ZERO, _size)
			_l2 = _l1
	var _l6 := _enc
	_pending += 1
	if TygaZenClipFrames.read_async(_l0, func(img: Image) -> void:
		_pending -= 1
		if _enc == _l6 and _opened and img != null:
			_push(img, _l1, _l2, Time.get_ticks_usec())):
		read_mode = "async"
		cost_ms += (Time.get_ticks_usec() - _l4) / 1000.0
		return OK
	_pending -= 1
	read_mode = "sync"
	return _push(_l0.get_image() if _l0 != null else null, _l1, _l2, _l4)

func _push(img: Image, _l0: Rect2i, _l1: Rect2i, _l2: int) -> int:
	var _l3 := TygaZenClipFrames.rgba(img, _l0, _l1, _size)
	var _l4 := not _l3.is_empty() and _enc.push_frame(_l3, _size.x * 4, false)
	if _l4:
		pictures += 1
	cost_ms += (Time.get_ticks_usec() - _l2) / 1000.0
	return OK if _l4 else (ERR_UNAVAILABLE if _l3.is_empty() else FAILED)

func push_audio(_l0: PackedVector2Array, _l1: float) -> int:
	if not _opened:
		return ERR_UNAVAILABLE
	if not _shared and _rate > 0:
		_enc.push_audio(_l0, _rate)
	return OK

func finish() -> int:
	if not _opened:
		return ERR_UNAVAILABLE
	var _l0 := _enc
	var _l1 := Engine.get_main_loop() as SceneTree
	var _l2 := _l0.now()
	var _l3 := 0
	while _pending > 0 and _l3 < 10:
		await _l1.process_frame
		_l3 += 1
	var _l4 := _l0.save(_t0, maxf(0.0, _l2 - _t0), _path)
	var _l5 := -1 if _l4 == 0 else 0
	while _l5 == 0:
		await _l1.process_frame
		_l5 = _l0.job(_l4)
	_error = _l0.error() if _l5 != 1 else ""
	_close()
	return OK if _l5 == 1 else FAILED

func cancel() -> void:
	_close()

func has_speech() -> bool:
	return false

const SHARE_ANSWERS := ["ok", "cancelled", "denied", "unavailable"]

func has_share() -> bool:
	return ClassDB.class_exists("TygaZenShareApple")

func share(_l0: String) -> Dictionary:
	return await _share(_l0, false)

func save_to_photos(_l0: String) -> Dictionary:
	return await _share(_l0, true)

func _share(_l0: String, _l1: bool) -> Dictionary:
	if not has_share():
		return {"ok": false, "action": "unavailable"}
	var _l2: Object = ClassDB.instantiate("TygaZenShareApple")
	var _l3: int = _l2.call("save_to_photos" if _l1 else "share", _l0)
	if _l3 == 0:
		return {"ok": false, "action": "unavailable"}
	var _l4 := Engine.get_main_loop() as SceneTree
	var _l5: int = _l2.call("answer", _l3)
	while _l5 < 0:
		await _l4.process_frame
		_l5 = _l2.call("answer", _l3)
	var _l6: String = SHARE_ANSWERS[_l5] if _l5 < SHARE_ANSWERS.size() else "unavailable"
	return {"ok": _l6 == "ok", "action": _l6}

func _close() -> void:
	_pending = 0
	_scaler.release()
	if _enc != null and not _shared:
		_enc.stop()
	_enc = null
	_opened = false
	_shared = false

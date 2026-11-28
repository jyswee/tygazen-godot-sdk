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

static func present() -> bool:
	return not TygaZenClipEncoders.name().is_empty()

func available() -> bool:
	return present()

func unavailable_reason() -> String:
	return "" if present() else TygaZenClipEncoder.new().error()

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
	var _l4 := TygaZenClipFrames.rgba(_l0.get_image() if _l0 != null else null, _l1, _l2, _size)
	if _l4.is_empty():
		return ERR_UNAVAILABLE
	return OK if _enc.push_frame(_l4, _size.x * 4, false) else FAILED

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
	var _l1 := _l0.save(_t0, maxf(0.0, _l0.now() - _t0), _path)
	var _l2 := -1 if _l1 == 0 else 0
	var _l3 := Engine.get_main_loop() as SceneTree
	while _l2 == 0:
		await _l3.process_frame
		_l2 = _l0.job(_l1)
	_error = _l0.error() if _l2 != 1 else ""
	_close()
	return OK if _l2 == 1 else FAILED

func cancel() -> void:
	_close()

func has_speech() -> bool:
	return false

func has_share() -> bool:
	return false

func _close() -> void:
	if _enc != null and not _shared:
		_enc.stop()
	_enc = null
	_opened = false
	_shared = false

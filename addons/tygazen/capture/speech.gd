class_name TygaZenSpeech
extends Node

var backend: TygaZenCaptureBackend

func _init(_l0: TygaZenCaptureBackend = null) -> void:
	backend = _l0 if _l0 != null else TygaZenCaptureRecorder.default_backend()

func synthesize(_l0: String, _l1: Dictionary = {}) -> Dictionary:
	if not backend.has_speech():
		var _l2 := backend.unavailable_reason()
		return {"ok": false, "status": 0, "error": "unavailable", "data": null,
			"detail": _l2 if not _l2.is_empty() else "this platform's encoder has no speech synthesizer yet"}
	var _l3: Dictionary = await backend.synthesize(_l0, _l1)
	var _l4: PackedFloat32Array = _l3.get("pcm", PackedFloat32Array())
	if _l4.is_empty():
		return {"ok": false, "status": 0, "error": "native:speech", "detail": "the synthesizer returned no audio", "data": null}
	var _l5 := int(_l3.get("rate", 0))
	return {"ok": true, "status": 0, "error": "", "detail": "", "data": {
		"pcm": _l4, "rate": _l5, "envelope": TygaZenLoudness.envelope(_l4, _l5)}}

func play(_l0: PackedFloat32Array, _l1: int, _l2: String = "Master") -> AudioStreamPlayer:
	if _l0.is_empty() or _l1 <= 0 or AudioServer.get_bus_index(_l2) < 0:
		return null
	var _l3 := AudioStreamGenerator.new()
	_l3.mix_rate = _l1
	_l3.buffer_length = maxf(0.1, float(_l0.size()) / _l1 + 0.1)
	var _l4 := AudioStreamPlayer.new()
	_l4.stream = _l3
	_l4.bus = _l2
	add_child(_l4)
	_l4.play()
	var _l5 := _l4.get_stream_playback() as AudioStreamGeneratorPlayback
	var _l6 := PackedVector2Array()
	_l6.resize(_l0.size())
	for _l7 in _l0.size():
		_l6[_l7] = Vector2(_l0[_l7], _l0[_l7])
	_l5.push_buffer(_l6)
	get_tree().create_timer(float(_l0.size()) / _l1 + 0.2).timeout.connect(_l4.queue_free)
	return _l4

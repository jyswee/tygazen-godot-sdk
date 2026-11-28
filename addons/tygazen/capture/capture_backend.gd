class_name TygaZenCaptureBackend
extends RefCounted

signal failed(code: String, detail: String)

func available() -> bool:
	return false

func unavailable_reason() -> String:
	return "no capture backend on this platform (no clip encoder: the TygaZen clips GDExtension is not loaded)"

func last_error() -> String:
	return ""

func codecs() -> PackedStringArray:
	return PackedStringArray()

func begin(_l0: String, _l1: Dictionary) -> int:
	return ERR_UNAVAILABLE

func push_frame(_l0: Texture2D, _l1: Rect2i, _l2: Rect2i, _l3: float) -> int:
	return ERR_UNAVAILABLE

func push_audio(_l0: PackedVector2Array, _l1: float) -> int:
	return ERR_UNAVAILABLE

func finish() -> int:
	return ERR_UNAVAILABLE

func cancel() -> void:
	pass

func has_share() -> bool:
	return available()

func share(_l0: String) -> Dictionary:
	return {"ok": false, "action": "unavailable"}

func save_to_photos(_l0: String) -> Dictionary:
	return {"ok": false, "action": "unavailable"}

func has_speech() -> bool:
	return available()

func synthesize(_l0: String, _l1: Dictionary) -> Dictionary:
	return {"pcm": PackedFloat32Array(), "rate": 0}

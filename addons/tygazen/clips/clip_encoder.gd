class_name TygaZenClipEncoder
extends RefCounted

func start(_l0: int, _l1: int, _l2: int, _l3: int, _l4: int) -> bool:
	return false

func stop() -> void:
	pass

func now() -> float:
	return 0.0

func push_frame(_l0: PackedByteArray, _l1: int, _l2: bool) -> bool:
	return false

func push_audio(_l0: PackedVector2Array, _l1: int) -> void:
	pass

func save(_l0: float, _l1: float, _l2: String) -> int:
	return 0

func job(_l0: int) -> int:
	return -1

func error() -> String:
	return "no clip encoder for " + OS.get_name() + " yet"

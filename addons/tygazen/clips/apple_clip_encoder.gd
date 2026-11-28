class_name TygaZenAppleClipEncoder
extends TygaZenClipEncoder

const NATIVE_CLASS := "TygaZenClipEncoderApple"

var _n: Object

static func present() -> bool:
	return ClassDB.class_exists(NATIVE_CLASS) and ClassDB.can_instantiate(NATIVE_CLASS)

func _init() -> void:
	if present():
		_n = ClassDB.instantiate(NATIVE_CLASS)

func start(_l0: int, _l1: int, _l2: int, _l3: int, _l4: int) -> bool:
	return _n != null and bool(_n.call("start", _l0, _l1, _l2, _l3, _l4))

func stop() -> void:
	if _n != null:
		_n.call("stop")

func now() -> float:
	return float(_n.call("now")) if _n != null else 0.0

func push_frame(_l0: PackedByteArray, _l1: int, _l2: bool) -> bool:
	return _n != null and bool(_n.call("push_frame", _l0, _l1, _l2))

func push_audio(_l0: PackedVector2Array, _l1: int) -> void:
	if _n != null:
		_n.call("push_audio", _l0, _l1)

func save(start: float, _l0: float, _l1: String) -> int:
	return int(_n.call("save", start, _l0, _l1)) if _n != null else 0

func job(_l0: int) -> int:
	return int(_n.call("job", _l0)) if _n != null else -1

func error() -> String:
	return str(_n.call("error")) if _n != null else super.error()

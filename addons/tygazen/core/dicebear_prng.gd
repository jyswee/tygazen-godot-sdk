class_name TygaZenDiceBearPrng
extends RefCounted

const MIN := -2147483648.0
const MAX := 2147483647.0
const MAX_SEED_LENGTH := 1024

var seed: String
var _value: int

static func _i32(_l0: int) -> int:
	_l0 &= 0xFFFFFFFF
	return _l0 - 0x100000000 if _l0 >= 0x80000000 else _l0

static func _xorshift(_l0: int) -> int:
	_l0 = _i32(_l0 ^ _i32(_l0 << 13))
	_l0 = _i32(_l0 ^ (_l0 >> 17))
	_l0 = _i32(_l0 ^ _i32(_l0 << 5))
	return _l0

static func _hash_seed(_l0: String) -> int:
	var _l1 := _l0.to_utf16_buffer()
	var _l2 := 0
	var _l3 := 0
	while _l3 + 1 < _l1.size():
		var _l4 := _l1[_l3] | (_l1[_l3 + 1] << 8)
		_l2 = _i32((_l2 << 5) - _l2 + _l4)
		_l2 = _xorshift(_l2)
		_l3 += 2
	return _l2

func _init(_l0: String = "") -> void:
	var _l1 := _l0
	if _l1.length() > MAX_SEED_LENGTH:
		_l1 = _l1.substr(0, MAX_SEED_LENGTH)
	seed = _l1
	var _l2 := _hash_seed(_l1)
	_value = _l2 if _l2 != 0 else 1

func next() -> int:
	_value = _xorshift(_value)
	return _value

func integer(_l0: int, _l1: int) -> int:
	var _l2 := float(next())
	return int(floor(((_l2 - MIN) / (MAX - MIN)) * float(_l1 + 1 - _l0) + float(_l0)))

func boolean(_l0: int = 50) -> bool:
	return integer(1, 100) <= _l0

func pick(_l0: Array, _l1: Variant = null) -> Variant:
	if _l0.is_empty():
		next()
		return _l1
	var _l2 := integer(0, _l0.size() - 1)
	var _l3: Variant = _l0[_l2] if _l2 < _l0.size() else null
	return _l1 if _l3 == null else _l3

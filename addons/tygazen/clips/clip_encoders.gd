class_name TygaZenClipEncoders
extends RefCounted

static var _make: Callable
static var _name := ""

static func register(_l0: String, _l1: Callable) -> void:
	_name = _l0
	_make = _l1

static func unregister() -> void:
	_name = ""
	_make = Callable()

static func name() -> String:
	if _make.is_valid():
		return _name
	return "apple" if TygaZenAppleClipEncoder.present() else ""

static func create() -> TygaZenClipEncoder:
	if _make.is_valid():
		return _make.call()
	if TygaZenAppleClipEncoder.present():
		return TygaZenAppleClipEncoder.new()
	return null

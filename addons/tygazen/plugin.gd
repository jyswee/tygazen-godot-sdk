@tool
extends EditorPlugin

const AUTOLOAD_NAME := "TygaZen"
const AUTOLOAD_PATH := "res://addons/tygazen/tygazen.gd"

var _gate: EditorExportPlugin

func _enable_plugin() -> void:
	add_autoload_singleton(AUTOLOAD_NAME, AUTOLOAD_PATH)

func _disable_plugin() -> void:
	remove_autoload_singleton(AUTOLOAD_NAME)

func _enter_tree() -> void:
	if not ProjectSettings.has_setting("autoload/" + AUTOLOAD_NAME):
		add_autoload_singleton(AUTOLOAD_NAME, AUTOLOAD_PATH)
		ProjectSettings.save()
	_gate = preload("res://addons/tygazen/editor/release_gate.gd").new()
	add_export_plugin(_gate)

func _exit_tree() -> void:
	if _gate != null:
		remove_export_plugin(_gate)
		_gate = null

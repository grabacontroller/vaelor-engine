@tool
extends EditorPlugin

const AUTOLOAD_NAME := "VaelorPerf"
const OVERLAY_PATH := "res://addons/vaelor_debug/perf_overlay.gd"


func _enter_tree() -> void:
	add_autoload_singleton(AUTOLOAD_NAME, OVERLAY_PATH)


func _exit_tree() -> void:
	remove_autoload_singleton(AUTOLOAD_NAME)

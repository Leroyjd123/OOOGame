extends Control

@export var fade_duration: float = 0.4

@onready var _overlay: ColorRect = $FadeOverlay

func _ready() -> void:
	_overlay.modulate.a = 0.0
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE

func fade_out() -> void:
	var tween := create_tween()
	tween.tween_property(_overlay, "modulate:a", 1.0, fade_duration)
	await tween.finished

func fade_in() -> void:
	var tween := create_tween()
	tween.tween_property(_overlay, "modulate:a", 0.0, fade_duration)

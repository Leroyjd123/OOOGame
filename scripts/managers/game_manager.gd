extends Node

const OFFICE_SCENE := preload("res://scenes/office/office_scene.tscn")

var _office_instance: Node = null

func _ready() -> void:
	_load_office()

func _load_office() -> void:
	GameLogger.info("GameManager: loading office scene")
	_office_instance = OFFICE_SCENE.instantiate()
	get_tree().root.add_child.call_deferred(_office_instance)
	_register_office.call_deferred()

func _register_office() -> void:
	GameLogger.info("GameManager: registering office scene")
	MinigameManager.register_office_scene(_office_instance)

func return_to_office() -> void:
	GameLogger.info("GameManager: returning to office")
	MinigameManager.cleanup_minigame()

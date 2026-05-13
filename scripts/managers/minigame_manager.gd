extends Node

signal minigame_started(minigame_name: String)
signal minigame_ended(minigame_name: String, score: int)

const PAPER_TOSS_SCENE := preload("res://scenes/minigames/paper_toss.tscn")

var _active_minigame: Node = null
var _office_scene_ref: Node = null

func register_office_scene(scene: Node) -> void:
	_office_scene_ref = scene
	GameLogger.info("MinigameManager: office scene registered — %s" % scene.name)

func start_paper_toss() -> void:
	if _active_minigame:
		GameLogger.warn("MinigameManager: start_paper_toss called but minigame already active")
		return
	GameLogger.info("MinigameManager: starting paper toss")
	emit_signal("minigame_started", "paper_toss")
	var transition := _get_transition()
	if transition:
		await transition.fade_out()
	if _office_scene_ref:
		_office_scene_ref.hide()
	_active_minigame = PAPER_TOSS_SCENE.instantiate()
	get_tree().root.add_child(_active_minigame)
	_active_minigame.game_over.connect(_on_paper_toss_ended)
	if transition:
		transition.fade_in()

func _on_paper_toss_ended(score: int) -> void:
	GameLogger.info("MinigameManager: paper toss ended, score=%d" % score)
	emit_signal("minigame_ended", "paper_toss", score)
	SaveManager.set_high_score("paper_toss", score)
	GameManager.return_to_office()

func cleanup_minigame() -> void:
	GameLogger.info("MinigameManager: cleaning up minigame")
	var transition := _get_transition()
	if transition:
		await transition.fade_out()
	if _active_minigame:
		_active_minigame.queue_free()
		_active_minigame = null
	if _office_scene_ref:
		_office_scene_ref.show()
	if transition:
		transition.fade_in()

func _get_transition() -> Node:
	return get_tree().root.get_node_or_null("Main/TransitionLayer/Transition")

extends Control

@onready var _score_label: Label = $TopBar/ScoreLabel
@onready var _throws_label: Label = $TopBar/ThrowsLabel
@onready var _high_score_label: Label = $TopBar/HighScoreLabel
@onready var _result_panel: Control = $ResultPanel
@onready var _final_score: Label = $ResultPanel/VBoxContainer/FinalScore
@onready var _result_high_score: Label = $ResultPanel/VBoxContainer/HighScore
@onready var _back_button: Button = $ResultPanel/VBoxContainer/BackButton

func _ready() -> void:
	var hs := SaveManager.get_high_score("paper_toss")
	_high_score_label.text = "Best: %d" % hs
	_result_panel.visible = false
	_back_button.pressed.connect(_on_back_pressed)

func update_display(score: int, throws_left: int) -> void:
	_score_label.text = "Score: %d" % score
	_throws_label.text = "Throws: %d" % throws_left
	var hs := SaveManager.get_high_score("paper_toss")
	_high_score_label.text = "Best: %d" % hs

func show_result(score: int, high_score: int) -> void:
	_result_panel.visible = true
	_final_score.text = "You scored: %d" % score
	if score >= high_score and score > 0:
		_result_high_score.text = "New best: %d!" % high_score
	else:
		_result_high_score.text = "Best: %d" % high_score

func _on_back_pressed() -> void:
	MinigameManager.start_paper_toss()

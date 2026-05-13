extends Area2D

signal interacted

@export var hover_color: Color = Color(0.6, 0.85, 0.65, 1.0)
@export var normal_color: Color = Color(0.45, 0.58, 0.48, 1.0)

@onready var _visual: Polygon2D = $BinBody
@onready var _hint: Label = $HoverIndicator

var _hovered := false

func _ready() -> void:
	input_pickable = true
	_visual.color = normal_color
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	input_event.connect(_on_input_event)
	GameLogger.info("TrashBin ready at %s" % str(global_position))

func _on_mouse_entered() -> void:
	_hovered = true
	_visual.color = hover_color
	_hint.visible = true
	GameLogger.debug("TrashBin hovered")

func _on_mouse_exited() -> void:
	_hovered = false
	_visual.color = normal_color
	_hint.visible = false

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		GameLogger.info("TrashBin clicked — launching paper toss")
		interacted.emit()
		MinigameManager.start_paper_toss()

func _input(event: InputEvent) -> void:
	if _hovered and event is InputEventKey and event.keycode == KEY_E and event.pressed:
		GameLogger.info("TrashBin activated via E key")
		interacted.emit()
		MinigameManager.start_paper_toss()

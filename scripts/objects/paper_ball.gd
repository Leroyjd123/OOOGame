extends RigidBody2D

signal scored()
signal missed()

# Called externally by PaperToss scene when ball enters the bin
func trigger_scored() -> void:
	GameLogger.info("PaperBall: scored")
	scored.emit()

@export var throw_power_scale: float = 4.0
@export var max_throw_speed: float = 1200.0
@export var drag_start_threshold: float = 10.0
@export var floor_y_threshold: float = 700.0
@export var preview_steps: int = 24
@export var preview_dt: float = 0.05

@onready var _trajectory: Line2D = $TrajectoryPreview

var _drag_origin: Vector2 = Vector2.ZERO
var _is_dragging: bool = false
var _has_launched: bool = false
var _gravity: float = 0.0

func _ready() -> void:
	freeze = true
	can_sleep = false
	_trajectory.visible = false
	_gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

func reset_ball() -> void:
	freeze = true
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	_has_launched = false
	_is_dragging = false
	_trajectory.visible = false

func _input(event: InputEvent) -> void:
	if _has_launched:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_drag_origin = get_global_mouse_position()
			_is_dragging = true
			_trajectory.visible = true
		else:
			if _is_dragging:
				_launch(get_global_mouse_position())
			_is_dragging = false
			_trajectory.visible = false
	elif event is InputEventMouseMotion and _is_dragging:
		_update_trajectory(get_global_mouse_position())

func _launch(release_pos: Vector2) -> void:
	var drag := release_pos - _drag_origin
	if drag.length() < drag_start_threshold:
		_trajectory.visible = false
		_is_dragging = false
		return
	_has_launched = true
	freeze = false
	var velocity := (drag * -throw_power_scale).limit_length(max_throw_speed)
	apply_central_impulse(velocity)

func _update_trajectory(current_mouse: Vector2) -> void:
	var drag := current_mouse - _drag_origin
	var launch_vel := (drag * -throw_power_scale).limit_length(max_throw_speed)
	_draw_arc_preview(global_position, launch_vel)

func _draw_arc_preview(start: Vector2, velocity: Vector2) -> void:
	var points := PackedVector2Array()
	var pos := start
	var vel := velocity
	var grav := Vector2(0.0, _gravity)
	for i in preview_steps:
		points.append(pos - global_position)
		vel += grav * preview_dt
		pos += vel * preview_dt
	_trajectory.points = points

func _physics_process(_delta: float) -> void:
	if _has_launched and global_position.y > floor_y_threshold:
		missed.emit()
		_has_launched = false
		set_physics_process(false)

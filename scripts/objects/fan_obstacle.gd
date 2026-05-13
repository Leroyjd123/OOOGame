extends Node2D

@export var fan_speed: float = 8.0
@export var wind_strength: float = 200.0
@export var wind_direction: Vector2 = Vector2(1.0, 0.0)
@export var is_active: bool = true

@onready var _blades: Node2D = $Blades
@onready var _wind_area: Area2D = $WindArea

func _ready() -> void:
	_setup_wind_area()
	_wind_area.monitoring = is_active
	_wind_area.monitorable = is_active

func _setup_wind_area() -> void:
	_wind_area.gravity_space_override = Area2D.SPACE_OVERRIDE_COMBINE
	_wind_area.gravity_direction = wind_direction.normalized()
	_wind_area.gravity = wind_strength

func set_active(active: bool) -> void:
	is_active = active
	_wind_area.monitoring = active
	_wind_area.monitorable = active

func _process(delta: float) -> void:
	if is_active:
		_blades.rotation += fan_speed * delta

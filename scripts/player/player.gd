class_name Player
extends CharacterBody3D
## Moves the figure from the move_* input actions (keyboard and virtual joystick alike).

@export var stats: PlayerStats

@onready var backpack: Backpack = $Visual/Backpack
@onready var harvester: Harvester = $Harvester
@onready var _visual: PlayerVisual = $Visual


func _ready() -> void:
	# Upgrades change these values, the file in data/ must stay untouched.
	stats = stats.duplicate()
	backpack.setup(stats)
	harvester.setup(stats, backpack)
	harvester.swing_started.connect(_visual.play_swing)
	harvester.blocked.connect(_visual.show_full)


# Everything that moves runs in _process, so it stays smooth at any display refresh rate.
func _process(delta: float) -> void:
	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var wanted: Vector3 = Vector3(input.x, 0.0, input.y) * stats.move_speed
	var rate: float = stats.deceleration if input.is_zero_approx() else stats.acceleration
	velocity = velocity.move_toward(wanted, rate * delta)
	move_and_slide()
	global_position.y = 0.0

	var facing: Vector3 = wanted
	if facing.is_zero_approx() and harvester.target:
		facing = harvester.target.global_position - global_position
	if Vector2(facing.x, facing.z).length() > 0.01:
		var angle: float = atan2(facing.x, facing.z)
		_visual.rotation.y = lerp_angle(_visual.rotation.y, angle, 1.0 - exp(-stats.turn_speed * delta))
	_visual.animate(velocity.length() / stats.move_speed, delta)

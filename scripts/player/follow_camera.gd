class_name FollowCamera
extends Camera3D
## Follows the target softly from above and looks slightly ahead in walking direction.

@export var target: CharacterBody3D
@export var offset: Vector3 = Vector3(0.0, 13.0, 10.5)
@export var follow_speed: float = 6.0
@export var look_ahead: float = 0.18

var _focus: Vector3


func _ready() -> void:
	_focus = target.global_position
	look_at_from_position(_focus + offset, _focus + Vector3.UP * 1.2)


func _process(delta: float) -> void:
	var wanted: Vector3 = target.global_position + target.velocity * look_ahead
	_focus = _focus.lerp(wanted, 1.0 - exp(-follow_speed * delta))
	global_position = _focus + offset

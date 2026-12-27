extends Node3D
## Temporary scene for milestone 0: proves rendering, touch and translations work.

@onready var _ball: MeshInstance3D = $Ball

var _tween: Tween


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_jump()


func _jump() -> void:
	if _tween:
		_tween.kill()
	_ball.position.y = 0.5
	_tween = create_tween()
	_tween.tween_property(_ball, "position:y", 2.5, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	_tween.tween_property(_ball, "position:y", 0.5, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BOUNCE)

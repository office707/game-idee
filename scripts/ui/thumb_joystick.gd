class_name ThumbJoystick
extends Control
## Appears where the thumb touches down and feeds the move_* input actions.

## Controls in this group keep their touches for themselves.
const UI_GROUP: StringName = &"touch_ui"

@export var radius: float = 105.0
@export var dead_zone: float = 0.12

var _finger: int = -1
var _center: Vector2
var _knob: Vector2


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event
		if touch.pressed and _finger == -1 and not _is_on_ui(touch.position):
			_finger = touch.index
			_center = touch.position
			_knob = touch.position
			queue_redraw()
		elif not touch.pressed and touch.index == _finger:
			_release()
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event
		if drag.index == _finger:
			_move_to(drag.position)


func _is_on_ui(point: Vector2) -> bool:
	for node: Node in get_tree().get_nodes_in_group(UI_GROUP):
		var control: Control = node as Control
		if control.is_visible_in_tree() and control.get_global_rect().has_point(point):
			return true
	return false


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_release()


func _move_to(point: Vector2) -> void:
	_knob = point
	# The base trails behind the thumb, so changing direction never needs a long way back.
	var pull: Vector2 = _knob - _center
	if pull.length() > radius:
		_center = _knob - pull.limit_length(radius)
	var value: Vector2 = (_knob - _center) / radius
	if value.length() < dead_zone:
		value = Vector2.ZERO
	_send(value)
	queue_redraw()


func _release() -> void:
	if _finger == -1:
		return
	_finger = -1
	_send(Vector2.ZERO)
	queue_redraw()


func _send(value: Vector2) -> void:
	_set_action("move_left", -value.x)
	_set_action("move_right", value.x)
	_set_action("move_up", -value.y)
	_set_action("move_down", value.y)


func _set_action(action: StringName, strength: float) -> void:
	if strength > 0.0:
		Input.action_press(action, minf(strength, 1.0))
	else:
		Input.action_release(action)


func _draw() -> void:
	if _finger == -1:
		return
	draw_circle(_center, radius, Color(1.0, 1.0, 1.0, 0.18))
	draw_arc(_center, radius, 0.0, TAU, 48, Color(1.0, 1.0, 1.0, 0.55), 5.0, true)
	draw_circle(_knob, radius * 0.42, Color(1.0, 1.0, 1.0, 0.8))

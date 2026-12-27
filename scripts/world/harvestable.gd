class_name Harvestable
extends Node3D
## Can be hit, falls over, drops its resource and grows back. Used for trees.

## A tool hit it. The last hit makes it fall.
signal struck(felled: bool)
signal harvested(type: ResourceType, amount: int, at: Vector3)

const GROUP: StringName = &"harvestable"
const WOBBLE_STIFFNESS: float = 260.0
const WOBBLE_DAMPING: float = 7.0
const WOBBLE_KICK: float = 3.2

enum State { READY, FALLING, GONE, GROWING }

@export var data: HarvestableData
## One of these is shown, depending on where the object stands.
@export var looks: Array[Mesh] = []

@onready var _top: Node3D = $Top
@onready var _model: MeshInstance3D = $Top/Model
@onready var _chips: CPUParticles3D = $Chips
@onready var _dust: CPUParticles3D = $Dust

var _state: State = State.READY
var _hits_left: int
## Direction and angle the top leans to, in radians.
var _lean: Vector2 = Vector2.ZERO
var _lean_velocity: Vector2 = Vector2.ZERO
var _fall_direction: Vector2


func _ready() -> void:
	add_to_group(GROUP)
	_hits_left = data.hits
	if not looks.is_empty():
		_model.mesh = looks[absi(hash(position)) % looks.size()]
	set_process(false)


func can_harvest() -> bool:
	return _state == State.READY


func hit(from: Vector3) -> void:
	if not can_harvest():
		return
	var away: Vector2 = Vector2(global_position.x - from.x, global_position.z - from.z).normalized()
	if away.is_zero_approx():
		away = Vector2.RIGHT
	_chips.restart()
	_hits_left -= 1
	struck.emit(_hits_left <= 0)
	if _hits_left <= 0:
		_fall(away)
		return
	_lean_velocity += away * WOBBLE_KICK
	set_process(true)


func _process(delta: float) -> void:
	var step: float = minf(delta, 1.0 / 30.0)
	_lean_velocity += (-_lean * WOBBLE_STIFFNESS - _lean_velocity * WOBBLE_DAMPING) * step
	_set_lean(_lean + _lean_velocity * step)
	if _lean.length() < 0.002 and _lean_velocity.length() < 0.02:
		_set_lean(Vector2.ZERO)
		set_process(false)


func _set_lean(lean: Vector2) -> void:
	_lean = lean
	var angle: float = lean.length()
	var turn: Basis = Basis.IDENTITY
	if angle > 0.0001:
		turn = Basis(Vector3(lean.y, 0.0, -lean.x) / angle, angle)
	# Lean is given in world directions, the tree itself may be rotated.
	var yaw: Basis = Basis(Vector3.UP, rotation.y)
	_top.basis = yaw.inverse() * turn * yaw


func _fall(direction: Vector2) -> void:
	_state = State.FALLING
	set_process(false)
	_fall_direction = direction
	var tween: Tween = create_tween()
	tween.tween_method(_lean_falling, _lean.dot(direction), 1.5, data.fall_seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(_puff)
	tween.tween_method(_lean_falling, 1.5, 1.38, 0.08).set_ease(Tween.EASE_OUT)
	tween.tween_method(_lean_falling, 1.38, 1.5, 0.08).set_ease(Tween.EASE_IN)
	tween.tween_property(_top, "scale", Vector3.ONE * 0.05, 0.1)
	tween.tween_callback(_drop)
	tween.tween_interval(data.regrow_seconds)
	tween.tween_callback(_start_growing)
	tween.tween_method(_grow, 0.05, 1.0, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_finish_growing)


func _lean_falling(angle: float) -> void:
	_set_lean(_fall_direction * angle)


func _puff() -> void:
	_dust.global_position = _along_trunk(1.3)
	_dust.restart()


func _drop() -> void:
	_state = State.GONE
	_top.hide()
	harvested.emit(data.resource, data.amount, _along_trunk(0.6))


func _along_trunk(distance: float) -> Vector3:
	return global_position + Vector3(_fall_direction.x, 0.0, _fall_direction.y) * distance + Vector3.UP * 0.3


func _start_growing() -> void:
	_state = State.GROWING
	_set_lean(Vector2.ZERO)
	_top.show()


func _grow(amount: float) -> void:
	_top.scale = Vector3.ONE * amount


func _finish_growing() -> void:
	_top.scale = Vector3.ONE
	_lean_velocity = Vector2.ZERO
	_hits_left = data.hits
	_state = State.READY

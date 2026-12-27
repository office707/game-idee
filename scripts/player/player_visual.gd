class_name PlayerVisual
extends Node3D
## Walk, swing and "backpack full" animation of the placeholder figure. Front is +Z.

const STEP_RATE: float = 13.0

@onready var _body: Node3D = $Body
@onready var _foot_l: Node3D = $FootL
@onready var _foot_r: Node3D = $FootR
@onready var _hand_l: Node3D = $HandL
@onready var _arm_r: Node3D = $ArmR
@onready var _full_label: Label3D = $FullLabel

var _phase: float = 0.0
var _idle: float = 0.0
var _swing_tween: Tween
var _label_tween: Tween


func _ready() -> void:
	_full_label.visible = false


func animate(walk: float, delta: float) -> void:
	_phase += STEP_RATE * walk * delta
	_idle += delta
	var swing: float = sin(_phase)
	_foot_l.position = Vector3(-0.17, 0.1 + maxf(0.0, cos(_phase)) * 0.2 * walk, swing * 0.28 * walk)
	_foot_r.position = Vector3(0.17, 0.1 + maxf(0.0, -cos(_phase)) * 0.2 * walk, -swing * 0.28 * walk)
	_hand_l.position.z = 0.08 - swing * 0.22 * walk
	var breathe: float = sin(_idle * 2.6) * 0.015 * (1.0 - walk)
	_body.position.y = absf(swing) * 0.09 * walk
	_body.scale = Vector3(1.0 - breathe, 1.0 + breathe, 1.0 - breathe)
	_body.rotation = Vector3(0.12 * walk, 0.0, swing * 0.06 * walk)


## The axe reaches its lowest point after Harvester.IMPACT_AT of the duration.
func play_swing(duration: float) -> void:
	if _swing_tween:
		_swing_tween.kill()
	var impact: float = duration * Harvester.IMPACT_AT
	_swing_tween = create_tween()
	_swing_tween.tween_property(_arm_r, "rotation:x", -2.3, impact * 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_swing_tween.tween_property(_arm_r, "rotation:x", 0.35, impact * 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_swing_tween.tween_property(_arm_r, "rotation:x", 0.0, duration - impact).set_trans(Tween.TRANS_SINE)


func show_full() -> void:
	if _label_tween:
		_label_tween.kill()
	_full_label.visible = true
	_full_label.scale = Vector3.ONE * 0.3
	_label_tween = create_tween()
	_label_tween.tween_property(_full_label, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_label_tween.tween_interval(0.9)
	_label_tween.tween_property(_full_label, "scale", Vector3.ONE * 0.01, 0.15)
	_label_tween.tween_callback(_full_label.hide)

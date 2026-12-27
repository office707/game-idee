class_name TestDropPad
extends Node3D
## Milestone 1 only: empties the stack so testing can go on. The merchant replaces it in milestone 2.

const RADIUS: float = 1.5
const GAP: float = 0.07

@onready var _crate: Node3D = $Crate

var _backpack: Backpack
var _items: ItemFlow
var _wait: float = 0.0
var _tween: Tween


func setup(backpack: Backpack, items: ItemFlow) -> void:
	_backpack = backpack
	_items = items


func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	var offset: Vector3 = _backpack.global_position - global_position
	if Vector2(offset.x, offset.z).length() > RADIUS:
		return
	var item: Backpack.StackItem = _backpack.take_top()
	if item == null:
		return
	_wait = GAP
	var goal: Vector3 = _crate.global_position + Vector3.UP * 0.5
	_items.fly(item.node, item.position, func() -> Vector3: return goal, 1.2, 0.35, _arrive.bind(item))


func _arrive(item: Backpack.StackItem) -> void:
	_items.release(item.type, item.node)
	if _tween:
		_tween.kill()
	_crate.scale = Vector3(1.15, 0.85, 1.15)
	_tween = create_tween()
	_tween.tween_property(_crate, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

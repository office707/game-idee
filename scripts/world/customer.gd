class_name Customer
extends Villager
## Walks to the stall, shows an order, takes the goods and leaves.

signal served(customer: Customer)
signal gone(customer: Customer)

const TURN_SPEED: float = 10.0

var wanted: ResourceType
var amount: int = 0

@onready var _bubble: Node3D = $Bubble
@onready var _count: Label3D = $Bubble/Count
@onready var _icon: Sprite3D = $Bubble/Icon
@onready var _heart: Node3D = $Bubble/Heart

var _speed: float = 2.6
var _route: Array[Vector3] = []
var _reserved: int = 0
var _carried: Array[Node3D] = []
var _leaving: bool = false
var _bubble_tween: Tween


func _ready() -> void:
	super()
	_bubble.hide()


func order(type: ResourceType, pieces: int, speed: float) -> void:
	wanted = type
	amount = pieces
	_speed = speed


func walk(route: Array[Vector3]) -> void:
	_route = route
	if not _route.is_empty():
		play(CLIP_WALK, _speed / 1.7)


## Moves the end of the current walk, e.g. when the line moves up.
func change_goal(goal: Vector3) -> void:
	_route[-1] = goal


func is_waiting() -> bool:
	return _route.is_empty() and not _leaving


func still_needed() -> int:
	return amount - _reserved


func reserve() -> void:
	_reserved += 1


## Where the next piece goes, in world space.
func hands() -> Vector3:
	return to_global(_carry_position(_carried.size()))


func receive(node: Node3D) -> void:
	_carried.append(node)
	_count.text = str(amount - _carried.size())
	_pop_bubble()
	if _carried.size() >= amount:
		_leaving = true
		_icon.hide()
		_count.hide()
		_heart.show()
		cheer()
		served.emit(self)


func carried() -> Array[Node3D]:
	return _carried


func show_order() -> void:
	if _bubble.visible:
		return
	_icon.texture = wanted.icon
	_count.text = str(amount)
	_heart.hide()
	_bubble.show()
	_pop_bubble()


func _process(delta: float) -> void:
	var facing: Vector3 = Vector3(0.0, 0.0, -1.0)
	if not _route.is_empty():
		var way: Vector3 = _route[0] - position
		var step: float = _speed * delta
		facing = way
		if way.length() <= step:
			position = _route[0]
			_route.remove_at(0)
			if _route.is_empty():
				_arrive()
		else:
			position += way.normalized() * step
	if facing.length() > 0.01:
		rotation.y = lerp_angle(rotation.y, atan2(facing.x, facing.z), 1.0 - exp(-TURN_SPEED * delta))
	for i: int in _carried.size():
		_carried[i].global_transform = Transform3D(global_basis.orthonormalized(), to_global(_carry_position(i)))


func _arrive() -> void:
	if _leaving:
		gone.emit(self)
	else:
		play(CLIP_IDLE)


func _carry_position(index: int) -> Vector3:
	return Vector3(0.0, 0.75 + index * wanted.stack_height, 0.55)


func _pop_bubble() -> void:
	if _bubble_tween:
		_bubble_tween.kill()
	_bubble.scale = Vector3.ONE * 0.6
	_bubble_tween = create_tween()
	_bubble_tween.tween_property(_bubble, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

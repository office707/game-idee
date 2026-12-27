class_name CustomerQueue
extends Node3D
## Sends customers to the stall and lets them wait in line. This node marks the first place.

## A customer got everything and pays.
signal paid(amount: int, from: Vector3)

const LEAVE_DELAY: float = 0.7

@export var data: CustomerData
@export var customer_scene: PackedScene
@export var looks: Array[PackedScene] = []
@export var places: int = 3
## Distance from one place to the next.
@export var spacing: Vector3 = Vector3(-1.15, 0.0, 0.35)

var _way_in: Array[Vector3] = []
var _way_out: Array[Vector3] = []
var _items: ItemFlow
var _wares: Array[ResourceType] = []
var _pace: float = 1.0
var _line: Array[Customer] = []
var _wait: float
var _next_look: int = 0


func setup(items: ItemFlow, way_in: Array[Vector3], way_out: Array[Vector3]) -> void:
	_items = items
	_wares = data.wares.duplicate()
	_way_in = way_in
	_way_out = way_out
	_wait = data.first_after


func add_ware(type: ResourceType) -> void:
	if type not in _wares:
		_wares.append(type)


## 2.0 means twice as many customers.
func speed_up(factor: float) -> void:
	_pace *= factor


## The first in line, if they still need something.
func current_buyer() -> Customer:
	if _line.is_empty():
		return null
	var first: Customer = _line[0]
	if first.is_waiting() and first.still_needed() > 0:
		return first
	return null


func waiting() -> int:
	return _line.size()


func _process(delta: float) -> void:
	_wait -= delta
	if _wait <= 0.0 and _line.size() < places:
		_wait = data.seconds_between / _pace
		_send_customer()
	if not _line.is_empty() and _line[0].is_waiting():
		_line[0].show_order()


func _send_customer() -> void:
	var customer: Customer = customer_scene.instantiate() as Customer
	customer.model = looks[_next_look % looks.size()]
	_next_look += 1
	customer.order(_wares[randi() % _wares.size()], randi_range(data.smallest_order, data.largest_order), data.walk_speed)
	customer.position = _way_in[0] - position
	add_child(customer)
	customer.served.connect(_on_served)
	customer.gone.connect(_on_gone)
	var route: Array[Vector3] = _local(_way_in.slice(1))
	route.append(spacing * _line.size())
	customer.walk(route)
	_line.append(customer)


func _on_served(customer: Customer) -> void:
	paid.emit(customer.amount * customer.wanted.price, customer.global_position + Vector3.UP * 1.2)
	await get_tree().create_timer(LEAVE_DELAY).timeout
	_line.erase(customer)
	customer.walk(_local(_way_out))
	for i: int in _line.size():
		if _line[i].is_waiting():
			_line[i].walk([spacing * i] as Array[Vector3])
		else:
			_line[i].change_goal(spacing * i)


func _on_gone(customer: Customer) -> void:
	for node: Node3D in customer.carried():
		_items.release(customer.wanted, node)
	customer.queue_free()


func _local(points: Array[Vector3]) -> Array[Vector3]:
	var result: Array[Vector3] = []
	for point: Vector3 in points:
		result.append(point - position)
	return result

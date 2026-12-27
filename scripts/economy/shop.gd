class_name Shop
extends Node3D
## Sells the stack piece by piece while the player stands on the field.
## Waiting customers are served first, the merchant buys the rest.

## number counts the pieces sold in one go.
signal sold(number: int)

const GAP_START: float = 0.16
const GAP_END: float = 0.05
const FLIGHT_SECONDS: float = 0.32

@export var radius: float = 1.45

@onready var _counter: Node3D = $Counter

var _backpack: Backpack
var _items: ItemFlow
var _coins: CoinFlow
var _customers: CustomerQueue
var _wait: float = 0.0
var _streak: int = 0


func setup(backpack: Backpack, items: ItemFlow, coins: CoinFlow, customers: CustomerQueue) -> void:
	_backpack = backpack
	_items = items
	_coins = coins
	_customers = customers


func _process(delta: float) -> void:
	var offset: Vector3 = _backpack.global_position - global_position
	if Vector2(offset.x, offset.z).length() > radius:
		_streak = 0
		return
	_wait -= delta
	if _wait > 0.0:
		return
	var item: Backpack.StackItem = _backpack.take_top()
	if item == null:
		_streak = 0
		return
	_wait = maxf(GAP_END, GAP_START - _streak * 0.012)
	_streak += 1
	var customer: Customer = _customers.find_buyer(item.type)
	if customer:
		customer.reserve()
		_items.fly(item.node, item.position, customer.hands, 1.2, FLIGHT_SECONDS, customer.receive.bind(item.node))
	else:
		var spot: Vector3 = _counter.global_position
		_items.fly(item.node, item.position, func() -> Vector3: return spot, 1.2, FLIGHT_SECONDS, _buy.bind(item))
	sold.emit(_streak)


func _buy(item: Backpack.StackItem) -> void:
	_items.release(item.type, item.node)
	_coins.pay_out(item.type.price, _counter.global_position)

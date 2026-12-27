class_name Shop
extends Node3D
## The player puts goods on the counter. Somebody has to stand at the counter to serve:
## first the player, later a hired seller.

## number counts the pieces put down in one go.
signal stocked(number: int)
signal handed_over

const GAP_START: float = 0.16
const GAP_END: float = 0.05
const SERVE_GAP: float = 0.28
const FLIGHT_SECONDS: float = 0.32
const PER_LAYER: int = 2

@export var half_size: float = 1.45
## Pieces of one kind that fit on the counter.
@export var stock_limit: int = 16

@onready var _counter: Node3D = $Counter

## Somebody is hired and serves all the time.
var staffed: bool = false


class Shelf:
	var nodes: Array[Node3D] = []
	var arriving: int = 0


var _backpack: Backpack
var _items: ItemFlow
var _customers: CustomerQueue
var _shelves: Dictionary[ResourceType, Shelf] = {}
var _put_wait: float = 0.0
var _serve_wait: float = 0.0
var _streak: int = 0


func setup(backpack: Backpack, items: ItemFlow, customers: CustomerQueue, wares: Array[ResourceType]) -> void:
	_backpack = backpack
	_items = items
	_customers = customers
	for type: ResourceType in wares:
		_shelves[type] = Shelf.new()


func stock(type: ResourceType) -> int:
	return _shelves[type].nodes.size()


## Fills the counter from a saved game.
func restore(type: ResourceType) -> void:
	var shelf: Shelf = _shelves[type]
	if shelf.nodes.size() < stock_limit:
		shelf.arriving += 1
		_put_down(type, _items.spawn(type))


func _process(delta: float) -> void:
	_put_wait -= delta
	_serve_wait -= delta
	var offset: Vector3 = _backpack.global_position - global_position
	var player_here: bool = absf(offset.x) < half_size and absf(offset.z) < half_size
	if not player_here:
		_streak = 0
	elif _put_wait <= 0.0:
		_take_from_player()
	if _serve_wait <= 0.0 and (player_here or staffed):
		_serve()


func _take_from_player() -> void:
	var item: Backpack.StackItem = _backpack.take_top(_has_room)
	if item == null:
		_streak = 0
		return
	_put_wait = maxf(GAP_END, GAP_START - _streak * 0.012)
	_streak += 1
	var shelf: Shelf = _shelves[item.type]
	var spot: Vector3 = _spot(item.type, shelf.nodes.size() + shelf.arriving)
	shelf.arriving += 1
	_items.fly(item.node, item.position, func() -> Vector3: return spot, 1.2, FLIGHT_SECONDS, _put_down.bind(item.type, item.node))
	stocked.emit(_streak)


func _has_room(type: ResourceType) -> bool:
	return _shelves[type].nodes.size() + _shelves[type].arriving < stock_limit


func _put_down(type: ResourceType, node: Node3D) -> void:
	var shelf: Shelf = _shelves[type]
	shelf.arriving -= 1
	node.rotation = Vector3.ZERO
	node.global_position = _spot(type, shelf.nodes.size())
	shelf.nodes.append(node)


func _serve() -> void:
	var customer: Customer = _customers.current_buyer()
	if customer == null or _shelves[customer.wanted].nodes.is_empty():
		return
	_serve_wait = SERVE_GAP
	var node: Node3D = _shelves[customer.wanted].nodes.pop_back()
	customer.reserve()
	_items.fly(node, node.global_position, customer.hands, 1.0, FLIGHT_SECONDS, customer.receive.bind(node))
	handed_over.emit()


func _spot(type: ResourceType, index: int) -> Vector3:
	var column: float = _shelves.keys().find(type)
	var layer: int = index / PER_LAYER
	return _counter.global_position + Vector3(column * 1.15, 0.17 + layer * type.stack_height, (index % PER_LAYER) * 0.35)

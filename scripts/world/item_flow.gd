class_name ItemFlow
extends Node3D
## Owns all item nodes: drops them on the ground, lets them fly and reuses them afterwards.

## A collected item is on its way to the stack.
signal picked_up

const DROP_SECONDS: float = 0.4
const PICKUP_SECONDS: float = 0.34
## Pause between two pickups, so items arrive one after another.
const PICKUP_GAP: float = 0.07


class Flight:
	var node: Node3D
	var from: Vector3
	var target: Callable
	var done: Callable
	var arc: float
	var seconds: float
	var time: float = 0.0


class GroundItem:
	var type: ResourceType
	var node: Node3D


var _collector: Node3D
var _backpack: Backpack
var _range: float = 0.0
var _pickup_wait: float = 0.0
var _flights: Array[Flight] = []
var _ground: Array[GroundItem] = []
var _pool: Dictionary[ResourceType, Array] = {}


func setup(collector: Node3D, backpack: Backpack, pickup_range: float) -> void:
	_collector = collector
	_backpack = backpack
	_range = pickup_range


func drop(type: ResourceType, amount: int, at: Vector3) -> void:
	var start_angle: float = randf() * TAU
	for i: int in amount:
		var angle: float = start_angle + TAU * i / amount
		var spot: Vector3 = at + Vector3(cos(angle), 0.0, sin(angle)) * randf_range(0.5, 0.9)
		spot.y = 0.15
		var item: GroundItem = GroundItem.new()
		item.type = type
		item.node = _acquire(type)
		item.node.rotation = Vector3(0.0, randf() * TAU, 0.0)
		fly(item.node, at, func() -> Vector3: return spot, 1.3, DROP_SECONDS + i * 0.05, _ground.append.bind(item))


## Moves a node in an arc to a possibly moving target, then calls done.
func fly(node: Node3D, from: Vector3, target: Callable, arc: float, seconds: float, done: Callable, delay: float = 0.0) -> void:
	var flight: Flight = Flight.new()
	flight.node = node
	flight.from = from
	flight.target = target
	flight.arc = arc
	flight.seconds = seconds
	flight.done = done
	flight.time = -delay
	node.visible = delay <= 0.0
	node.global_position = from
	_flights.append(flight)


## Takes an item node from the pool.
func spawn(type: ResourceType) -> Node3D:
	return _acquire(type)


func release(type: ResourceType, node: Node3D) -> void:
	node.hide()
	_pool[type].append(node)


func ground_count() -> int:
	return _ground.size()


func _acquire(type: ResourceType) -> Node3D:
	if not _pool.has(type):
		_pool[type] = []
	var node: Node3D
	if _pool[type].is_empty():
		node = type.item_scene.instantiate() as Node3D
		add_child(node)
	else:
		node = _pool[type].pop_back()
		node.show()
	node.scale = Vector3.ONE
	return node


func _process(delta: float) -> void:
	_advance_flights(delta)
	_pickup_wait -= delta
	if _pickup_wait <= 0.0:
		_pick_up_nearest()


func _advance_flights(delta: float) -> void:
	for i: int in range(_flights.size() - 1, -1, -1):
		var flight: Flight = _flights[i]
		flight.time += delta
		if flight.time < 0.0:
			continue
		flight.node.show()
		var t: float = minf(flight.time / flight.seconds, 1.0)
		var goal: Vector3 = flight.target.call()
		flight.node.global_position = flight.from.lerp(goal, t) + Vector3.UP * flight.arc * 4.0 * t * (1.0 - t)
		if t >= 1.0:
			_flights.remove_at(i)
			flight.done.call()


func _pick_up_nearest() -> void:
	if _ground.is_empty() or not _backpack.has_space():
		return
	var here: Vector2 = Vector2(_collector.global_position.x, _collector.global_position.z)
	var best: int = -1
	var best_distance: float = _range
	for i: int in _ground.size():
		var spot: Vector3 = _ground[i].node.global_position
		var distance: float = here.distance_to(Vector2(spot.x, spot.z))
		if distance <= best_distance:
			best = i
			best_distance = distance
	if best == -1 or not _backpack.reserve():
		return
	_pickup_wait = PICKUP_GAP
	var item: GroundItem = _ground[best]
	_ground.remove_at(best)
	picked_up.emit()
	fly(item.node, item.node.global_position, _backpack.top_position, 1.6, PICKUP_SECONDS,
		_backpack.receive.bind(item.type, item.node))

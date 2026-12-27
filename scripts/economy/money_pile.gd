class_name MoneyPile
extends Node3D
## Customers put their coins here. They fly to the player when they come close.

const COLUMNS: int = 4
const ROWS: int = 2
const COIN_GAP: Vector3 = Vector3(0.44, 0.1, 0.44)
const VISIBLE_COINS: int = 64
const FLIGHT_SECONDS: float = 0.4
const DROP_GAP: float = 0.05
const TAKE_GAP: float = 0.035

@export var radius: float = 1.35

## Everything that belongs to the player but was not picked up yet.
var amount: int = 0

var _items: ItemFlow
var _coins: CoinFlow
var _player: Node3D
## Coins that have landed.
var _nodes: Array[Node3D] = []
var _flying: int = 0
var _wait: float = 0.0


func setup(items: ItemFlow, coins: CoinFlow, player: Node3D) -> void:
	_items = items
	_coins = coins
	_player = player


func add(coins: int, from: Vector3) -> void:
	amount += coins
	for i: int in coins:
		if _nodes.size() + _flying >= VISIBLE_COINS:
			return
		var node: Node3D = _items.spawn(_coins.coin)
		node.rotation = Vector3(PI / 2.0, 0.0, 0.0)
		var spot: Vector3 = _spot(_nodes.size() + _flying)
		_flying += 1
		_items.fly(node, from, func() -> Vector3: return spot, 1.2, FLIGHT_SECONDS, _land.bind(node), i * DROP_GAP)


func _land(node: Node3D) -> void:
	_flying -= 1
	_nodes.append(node)


func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0 or _nodes.is_empty():
		return
	var offset: Vector3 = _player.global_position - global_position
	if Vector2(offset.x, offset.z).length() > radius:
		return
	_wait = TAKE_GAP
	# Coins that did not fit on the pile are shared among the visible ones.
	var value: int = ceili(float(amount - _flying) / _nodes.size())
	amount -= value
	_coins.bring_home(_nodes.pop_back(), value)


func _spot(index: int) -> Vector3:
	var layer: int = index / (COLUMNS * ROWS)
	var x: float = (index % COLUMNS) - (COLUMNS - 1) / 2.0
	var z: float = ((index / COLUMNS) % ROWS) - (ROWS - 1) / 2.0
	return global_position + Vector3(x * COIN_GAP.x, 0.1 + layer * COIN_GAP.y, z * COIN_GAP.z)

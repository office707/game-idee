class_name CoinFlow
extends Node
## Lets coins jump out somewhere and fly to the player, or from the player to a building site.

signal coin_arrived

const JUMP_SECONDS: float = 0.32
const HOME_SECONDS: float = 0.3
const GAP: float = 0.05

@export var coin: ResourceType

## Coins still in the air. They already belong to the player.
var pending: int = 0

var _items: ItemFlow
var _wallet: Wallet
var _player: Node3D


func setup(items: ItemFlow, wallet: Wallet, player: Node3D) -> void:
	_items = items
	_wallet = wallet
	_player = player


func pay_out(amount: int, from: Vector3) -> void:
	pending += amount
	for i: int in amount:
		var node: Node3D = _spin(_items.spawn(coin))
		var angle: float = randf() * TAU
		var spot: Vector3 = from + Vector3(cos(angle), 0.0, sin(angle)) * randf_range(0.4, 0.9)
		_items.fly(node, from, func() -> Vector3: return spot, 1.0, JUMP_SECONDS, _fly_home.bind(node, spot), i * GAP)


## Only the visible part, the caller has already taken the money.
func pay_in(target: Vector3) -> void:
	var node: Node3D = _spin(_items.spawn(coin))
	_items.fly(node, _chest(), func() -> Vector3: return target, 0.9, 0.28, _items.release.bind(coin, node))


func _fly_home(node: Node3D, from: Vector3) -> void:
	_items.fly(node, from, _chest, 0.5, HOME_SECONDS, _arrive.bind(node))


func _arrive(node: Node3D) -> void:
	_items.release(coin, node)
	pending -= 1
	_wallet.coins += 1
	coin_arrived.emit()


func _chest() -> Vector3:
	return _player.global_position + Vector3.UP * 0.9


func _spin(node: Node3D) -> Node3D:
	node.rotation = Vector3(-0.6, randf_range(-0.7, 0.7), 0.0)
	return node

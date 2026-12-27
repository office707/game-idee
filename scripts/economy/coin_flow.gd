class_name CoinFlow
extends Node
## Lets coins fly from the money pile to the player, or from the player to a building site.

signal coin_arrived

const HOME_SECONDS: float = 0.3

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


## Sends a coin node to the player. It can stand for several coins.
func bring_home(node: Node3D, value: int) -> void:
	pending += value
	_items.fly(node, node.global_position, _chest, 1.0, HOME_SECONDS, _arrive.bind(node, value))


## Only the visible part, the caller has already taken the money.
func pay_in(target: Vector3) -> void:
	var node: Node3D = _spin(_items.spawn(coin))
	_items.fly(node, _chest(), func() -> Vector3: return target, 0.9, 0.28, _items.release.bind(coin, node))


func _arrive(node: Node3D, value: int) -> void:
	_items.release(coin, node)
	pending -= value
	_wallet.coins += value
	coin_arrived.emit()


func _chest() -> Vector3:
	return _player.global_position + Vector3.UP * 0.9


func _spin(node: Node3D) -> Node3D:
	node.rotation = Vector3(-0.6, randf_range(-0.7, 0.7), 0.0)
	return node

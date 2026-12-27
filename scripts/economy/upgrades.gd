class_name Upgrades
extends Node
## Knows the bought levels and applies them to the player's stats.

signal changed
signal bought(upgrade: UpgradeData)

@export var available: Array[UpgradeData] = []

var levels: Dictionary[StringName, int] = {}

var _stats: PlayerStats
var _wallet: Wallet


func setup(stats: PlayerStats, wallet: Wallet) -> void:
	_stats = stats
	_wallet = wallet


func level(upgrade: UpgradeData) -> int:
	return levels.get(upgrade.id, 0)


func is_maxed(upgrade: UpgradeData) -> bool:
	return level(upgrade) >= upgrade.costs.size()


func current_value(upgrade: UpgradeData) -> float:
	return float(_stats.get(upgrade.stat))


func buy(upgrade: UpgradeData) -> bool:
	if is_maxed(upgrade) or not _wallet.try_spend(upgrade.costs[level(upgrade)]):
		return false
	levels[upgrade.id] = level(upgrade) + 1
	_apply(upgrade)
	bought.emit(upgrade)
	changed.emit()
	return true


func restore(saved: Dictionary) -> void:
	for upgrade: UpgradeData in available:
		levels[upgrade.id] = clampi(int(saved.get(String(upgrade.id), 0)), 0, upgrade.costs.size())
		_apply(upgrade)
	changed.emit()


func _apply(upgrade: UpgradeData) -> void:
	if level(upgrade) > 0:
		_stats.set(upgrade.stat, upgrade.values[level(upgrade) - 1])

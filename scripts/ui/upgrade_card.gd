class_name UpgradeCard
extends Button
## One big button for one upgrade.

const STAR_ON: String = "●"
const STAR_OFF: String = "○"

@onready var _icon: TextureRect = $Icon
@onready var _name: Label = $Name
@onready var _change: Label = $Change
@onready var _levels: Label = $Levels
@onready var _cost: Label = $Cost
@onready var _coin: Control = $Coin

var _upgrade: UpgradeData


func setup(upgrade: UpgradeData) -> void:
	_upgrade = upgrade
	_icon.texture = upgrade.icon
	_name.text = upgrade.name_key


func refresh(upgrades: Upgrades, coins: int) -> void:
	var level: int = upgrades.level(_upgrade)
	var steps: int = _upgrade.costs.size()
	var maxed: bool = upgrades.is_maxed(_upgrade)
	_levels.text = STAR_ON.repeat(level) + STAR_OFF.repeat(steps - level)
	_coin.visible = not maxed
	if maxed:
		_change.text = _number(upgrades.current_value(_upgrade))
		_cost.text = "UPGRADE_MAX"
	else:
		_change.text = "%s → %s" % [_number(upgrades.current_value(_upgrade)), _number(_upgrade.values[level])]
		_cost.text = str(_upgrade.costs[level])
	modulate = Color.WHITE if maxed or coins >= _upgrade.costs[level] else Color(1.0, 1.0, 1.0, 0.6)


func _number(value: float) -> String:
	return String.num(value, 1).trim_suffix(".0").replace(".", ",")

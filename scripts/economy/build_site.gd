class_name BuildSite
extends Node3D
## Fills with coins while the player stands on it, then the building pops up.
## Afterwards the field is where the building is used.

signal paid(price_left: int)
signal built(data: BuildingData)
## The player entered or left the field of the finished building.
signal visited(data: BuildingData, inside: bool)

const START_DELAY: float = 0.25
const SLOWEST: float = 12.0
const FASTEST: float = 45.0

@export var data: BuildingData
@export var half_size: float = 1.35

@onready var _place: Node3D = $Place
@onready var _fill: Node3D = $Fill
@onready var _price: Label3D = $Price
@onready var _coin_icon: Node3D = $CoinIcon
@onready var _name: Label3D = $Name

var paid_coins: int = 0
var is_built: bool = false

var _player: Node3D
var _wallet: Wallet
var _coins: CoinFlow
var _time_inside: float = 0.0
var _debt: float = 0.0
var _inside: bool = false


func setup(player: Node3D, wallet: Wallet, coins: CoinFlow) -> void:
	_player = player
	_wallet = wallet
	_coins = coins
	_name.text = data.name_key
	_show_progress()


func restore(paid_before: int, was_built: bool) -> void:
	paid_coins = paid_before
	if was_built:
		_raise(false)
	else:
		_show_progress()


func _process(delta: float) -> void:
	var offset: Vector3 = _player.global_position - global_position
	var inside: bool = absf(offset.x) < half_size and absf(offset.z) < half_size
	if is_built:
		if inside != _inside:
			_inside = inside
			visited.emit(data, inside)
		return
	if not inside:
		_time_inside = 0.0
		_debt = 0.0
		return
	_time_inside += delta
	if _time_inside < START_DELAY or _wallet.coins <= 0:
		return
	_debt += minf(SLOWEST + _time_inside * 14.0, FASTEST) * delta
	while _debt >= 1.0 and not is_built and _wallet.try_spend(1):
		_debt -= 1.0
		paid_coins += 1
		_coins.pay_in(global_position + Vector3.UP * 0.2)
		paid.emit(data.cost - paid_coins)
		_show_progress()
		if paid_coins >= data.cost:
			_raise(true)
	_debt = minf(_debt, 1.0)


func _show_progress() -> void:
	var share: float = clampf(float(paid_coins) / data.cost, 0.0, 1.0)
	_fill.visible = share > 0.0
	_fill.scale.z = maxf(share, 0.001)
	_price.text = str(data.cost - paid_coins)


func _raise(animated: bool) -> void:
	is_built = true
	_inside = false
	_fill.hide()
	_price.hide()
	_coin_icon.hide()
	var building: Node3D = data.scene.instantiate() as Node3D
	_place.add_child(building)
	if animated:
		building.scale = Vector3(0.05, 0.05, 0.05)
		var tween: Tween = create_tween()
		tween.tween_property(building, "scale", Vector3.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		built.emit(data)

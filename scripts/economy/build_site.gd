class_name BuildSite
extends Node3D
## Fills with coins while the player stands on it, then the building pops up.
## The field then disappears, unless the building is used from there.

signal paid(price_left: int)
## The building stands, either just now or loaded from a saved game.
signal raised(site: BuildSite, building: Node3D, just_now: bool)
## The player entered or left the field of the finished building.
signal visited(data: BuildingData, inside: bool)

const START_DELAY: float = 0.25
const SLOWEST: float = 12.0
const FASTEST: float = 45.0

@export var data: BuildingData
@export var half_size: float = 1.35
## Where the building goes, seen from the field.
@export var place: Vector3 = Vector3(0.0, 0.0, -2.45)
## No trees or bushes this close to the building.
@export var keep_free: float = 1.9

@onready var _place: Node3D = $Place
@onready var _field: Node3D = $Field
@onready var _arrow: Node3D = $Arrow
@onready var _fill: Node3D = $Field/Fill
@onready var _price: Label3D = $Field/Price
@onready var _coin_icon: Node3D = $Field/CoinIcon
@onready var _name: Label3D = $Field/Name

var paid_coins: int = 0
var is_built: bool = false
var is_open: bool = false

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
	_place.position = place
	_field.hide()
	_arrow.hide()
	_show_progress()


## Shows the field, so that coins can be put in.
func open(animated: bool) -> void:
	if is_open:
		return
	is_open = true
	_field.visible = not is_built or data.opens_upgrades
	if animated:
		_field.scale = Vector3.ONE * 0.05
		var tween: Tween = create_tween()
		tween.tween_property(_field, "scale", Vector3.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func restore(paid_before: int, was_built: bool) -> void:
	paid_coins = paid_before
	if was_built:
		_raise(false)
	else:
		_show_progress()


func _process(delta: float) -> void:
	if not is_open:
		return
	_arrow.visible = not is_built and _wallet.coins >= data.cost - paid_coins
	_arrow.position.y = 2.1 + sin(Time.get_ticks_msec() * 0.006) * 0.25
	var offset: Vector3 = _player.global_position - global_position
	var inside: bool = absf(offset.x) < half_size and absf(offset.z) < half_size
	if is_built:
		if data.opens_upgrades and inside != _inside:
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
	_arrow.hide()
	_field.visible = data.opens_upgrades
	var building: Node3D = data.scene.instantiate() as Node3D
	_place.add_child(building)
	if animated:
		building.scale = Vector3(0.05, 0.05, 0.05)
		var tween: Tween = create_tween()
		tween.tween_property(building, "scale", Vector3.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	raised.emit(self, building, animated)

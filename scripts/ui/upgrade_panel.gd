class_name UpgradePanel
extends PanelContainer
## Slides in while the player stands at the smithy. Walking away closes it.

signal refused

@export var card_scene: PackedScene

@onready var _cards: HBoxContainer = $Box/Cards

var _upgrades: Upgrades
var _wallet: Wallet
var _tween: Tween


func setup(upgrades: Upgrades, wallet: Wallet) -> void:
	_upgrades = upgrades
	_wallet = wallet
	for upgrade: UpgradeData in upgrades.available:
		var card: UpgradeCard = card_scene.instantiate() as UpgradeCard
		_cards.add_child(card)
		card.setup(upgrade)
		card.pressed.connect(_buy.bind(upgrade))
	upgrades.changed.connect(_refresh)
	wallet.changed.connect(func(_coins: int) -> void: _refresh())
	_refresh()
	hide()


func set_open(open: bool) -> void:
	if _tween:
		_tween.kill()
	pivot_offset = Vector2(size.x / 2.0, size.y)
	_tween = create_tween()
	if open:
		_refresh()
		show()
		scale = Vector2.ONE * 0.5
		_tween.tween_property(self, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		_tween.tween_property(self, "scale", Vector2.ONE * 0.3, 0.12)
		_tween.tween_callback(hide)


func _buy(upgrade: UpgradeData) -> void:
	if not _upgrades.buy(upgrade):
		refused.emit()


func _refresh() -> void:
	for card: UpgradeCard in _cards.get_children():
		card.refresh(_upgrades, _wallet.coins)

class_name Hud
extends Control
## Coins, stack and the settings button.

signal settings_pressed

const NORMAL: Color = Color(0.3, 0.72, 0.36)
const FULL: Color = Color(0.95, 0.42, 0.25)

@onready var _stack_panel: Control = $Stack
@onready var _stack_count: Label = $Stack/Count
@onready var _bar: ProgressBar = $Stack/Bar
@onready var _coin_panel: Control = $Coins
@onready var _coin_count: Label = $Coins/Count

var _tweens: Dictionary[Control, Tween] = {}
var _fill: StyleBoxFlat


func _ready() -> void:
	_fill = _bar.get_theme_stylebox("fill").duplicate() as StyleBoxFlat
	_bar.add_theme_stylebox_override("fill", _fill)
	($Settings as Button).pressed.connect(settings_pressed.emit)


func show_stack(count: int, capacity: int) -> void:
	_stack_count.text = "%d / %d" % [count, capacity]
	_bar.max_value = capacity
	_bar.value = count
	_fill.bg_color = FULL if count >= capacity else NORMAL
	_pop(_stack_panel)


func show_coins(coins: int) -> void:
	_coin_count.text = str(coins)
	_pop(_coin_panel)


func _pop(panel: Control) -> void:
	panel.pivot_offset = panel.size / 2.0
	if _tweens.has(panel):
		_tweens[panel].kill()
	panel.scale = Vector2.ONE * 1.1
	_tweens[panel] = create_tween()
	_tweens[panel].tween_property(panel, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

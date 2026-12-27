class_name Hud
extends Control
## Shows how full the backpack is.

const NORMAL: Color = Color(0.3, 0.72, 0.36)
const FULL: Color = Color(0.95, 0.42, 0.25)

@onready var _panel: Control = $Panel
@onready var _count: Label = $Panel/Count
@onready var _bar: ProgressBar = $Panel/Bar

var _tween: Tween
var _fill: StyleBoxFlat


func _ready() -> void:
	_fill = _bar.get_theme_stylebox("fill").duplicate() as StyleBoxFlat
	_bar.add_theme_stylebox_override("fill", _fill)


func show_stack(count: int, capacity: int) -> void:
	_count.text = "%d / %d" % [count, capacity]
	_bar.max_value = capacity
	_bar.value = count
	_fill.bg_color = FULL if count >= capacity else NORMAL
	_panel.pivot_offset = _panel.size / 2.0
	if _tween:
		_tween.kill()
	_panel.scale = Vector2.ONE * 1.12
	_tween = create_tween()
	_tween.tween_property(_panel, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

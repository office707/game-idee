class_name SettingsPanel
extends Control
## Sound, vibration and starting over.

signal changed(sound: bool, vibration: bool)
signal restart_confirmed

@onready var _sound: Button = $Panel/Box/Sound
@onready var _vibration: Button = $Panel/Box/Vibration
@onready var _restart: Button = $Panel/Box/Restart

var _asked: bool = false


func _ready() -> void:
	hide()
	_sound.toggled.connect(_emit_changed)
	_vibration.toggled.connect(_emit_changed)
	_restart.pressed.connect(_on_restart)
	($Panel/Box/Close as Button).pressed.connect(hide)


func open(sound: bool, vibration: bool) -> void:
	_sound.set_pressed_no_signal(sound)
	_vibration.set_pressed_no_signal(vibration)
	_show_state()
	_asked = false
	_restart.text = "SETTINGS_RESTART"
	show()


func _emit_changed(_on: bool) -> void:
	_show_state()
	changed.emit(_sound.button_pressed, _vibration.button_pressed)


## The first press only asks, the second one really starts over.
func _on_restart() -> void:
	if _asked:
		restart_confirmed.emit()
	_asked = true
	_restart.text = "SETTINGS_RESTART_SURE"


func _show_state() -> void:
	_sound.text = "SETTINGS_SOUND_ON" if _sound.button_pressed else "SETTINGS_SOUND_OFF"
	_vibration.text = "SETTINGS_VIBRATION_ON" if _vibration.button_pressed else "SETTINGS_VIBRATION_OFF"

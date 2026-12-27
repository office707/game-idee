class_name Feedback
extends Node
## Plays sounds and vibration. Other systems only emit signals, World connects them to this.

const VOICES: int = 10

@export var sounds: Dictionary[StringName, AudioStream] = {}

var sound_on: bool = true
var vibration_on: bool = true

var _players: Array[AudioStreamPlayer] = []
var _next: int = 0


func _ready() -> void:
	for i: int in VOICES:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)


func _exit_tree() -> void:
	for player: AudioStreamPlayer in _players:
		player.stop()


func play(sound: StringName, pitch: float = 1.0) -> void:
	if not sound_on:
		return
	var player: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % VOICES
	player.stream = sounds[sound]
	player.pitch_scale = pitch
	player.play()


func vibrate(milliseconds: int) -> void:
	if vibration_on:
		Input.vibrate_handheld(milliseconds)

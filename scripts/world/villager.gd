class_name Villager
extends Node3D
## An animated person. The animations are shared with the player's model.

const CLIP_IDLE: StringName = &"Idle"
const CLIP_WALK: StringName = &"Walking_A"
const CLIP_CHEER: StringName = &"Cheer"
const MODEL_SCALE: float = 0.85

static var _library: AnimationLibrary

@export var model: PackedScene
@export var animation_source: PackedScene

var _animations: AnimationPlayer


func _ready() -> void:
	var body: Node3D = model.instantiate() as Node3D
	body.scale = Vector3.ONE * MODEL_SCALE
	add_child(body)
	_animations = AnimationPlayer.new()
	body.add_child(_animations)
	_animations.add_animation_library(&"", _shared_library())
	_animations.playback_default_blend_time = 0.2
	play(CLIP_IDLE)
	_animations.seek(randf())


func play(clip: StringName, speed: float = 1.0) -> void:
	_animations.play(clip, -1.0, speed)


func cheer() -> void:
	play(CLIP_CHEER, 1.4)
	_animations.queue(CLIP_IDLE)


func _shared_library() -> AnimationLibrary:
	if _library == null:
		var source: Node = animation_source.instantiate()
		var player: AnimationPlayer = source.find_child("AnimationPlayer")
		_library = player.get_animation_library(&"")
		for clip: StringName in [CLIP_IDLE, CLIP_WALK]:
			_library.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
		source.free()
	return _library

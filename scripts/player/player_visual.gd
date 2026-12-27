class_name PlayerVisual
extends Node3D
## Drives the animations of the figure. Front is +Z.

const CLIP_IDLE: StringName = &"Idle"
const CLIP_WALK: StringName = &"Walking_A"
const CLIP_RUN: StringName = &"Running_A"
const CLIP_SWING: StringName = &"1H_Melee_Attack_Chop"
const TOOL_BONE: String = "handslot.r"
## Bones that swing the tool, so the legs can keep running meanwhile.
const UPPER_BODY: Array[String] = [
	"spine", "chest", "head",
	"upperarm.l", "lowerarm.l", "wrist.l", "hand.l", "handslot.l",
	"upperarm.r", "lowerarm.r", "wrist.r", "hand.r", "handslot.r",
]
const RUN_SPEED_SCALE: float = 1.25

@export var tool_scene: PackedScene
@export var hat: Mesh
@export var hat_material: Material
@export var hat_offset: Vector3 = Vector3(0.0, 0.84, -0.2)
@export var hat_scale: float = 0.72
## Tilted back, so the face stays visible from above.
@export var hat_tilt_degrees: float = -24.0

@onready var _model: Node3D = $Model
@onready var _full_label: Label3D = $FullLabel

var _tree: AnimationTree
var _swing_length: float
var _label_tween: Tween


func _ready() -> void:
	_full_label.visible = false
	var skeleton: Skeleton3D = _model.find_child("Skeleton3D")
	var hand: BoneAttachment3D = BoneAttachment3D.new()
	hand.bone_name = TOOL_BONE
	skeleton.add_child(hand)
	hand.add_child(tool_scene.instantiate())
	var head: BoneAttachment3D = BoneAttachment3D.new()
	head.bone_name = "head"
	skeleton.add_child(head)
	var hat_node: MeshInstance3D = MeshInstance3D.new()
	hat_node.mesh = hat
	hat_node.material_override = hat_material
	hat_node.position = hat_offset
	hat_node.scale = Vector3.ONE * hat_scale
	hat_node.rotation_degrees.x = hat_tilt_degrees
	head.add_child(hat_node)
	_build_animation_tree(_model.find_child("AnimationPlayer"), skeleton)


func animate(walk: float, _delta: float) -> void:
	_tree.set(&"parameters/move/blend_position", walk)
	_tree.set(&"parameters/move_speed/scale", lerpf(1.0, RUN_SPEED_SCALE, walk))


## The tool hits after Harvester.IMPACT_AT of the duration, matching the swing clip.
func play_swing(duration: float) -> void:
	_tree.set(&"parameters/swing_speed/scale", _swing_length / duration)
	_tree.set(&"parameters/swing/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)


func show_full() -> void:
	if _label_tween:
		_label_tween.kill()
	_full_label.visible = true
	_full_label.scale = Vector3.ONE * 0.3
	_label_tween = create_tween()
	_label_tween.tween_property(_full_label, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_label_tween.tween_interval(0.9)
	_label_tween.tween_property(_full_label, "scale", Vector3.ONE * 0.01, 0.15)
	_label_tween.tween_callback(_full_label.hide)


func _build_animation_tree(player: AnimationPlayer, skeleton: Skeleton3D) -> void:
	for clip: StringName in [CLIP_IDLE, CLIP_WALK, CLIP_RUN]:
		player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	_swing_length = player.get_animation(CLIP_SWING).length

	var move: AnimationNodeBlendSpace1D = AnimationNodeBlendSpace1D.new()
	move.min_space = 0.0
	move.max_space = 1.0
	move.sync = true
	move.add_blend_point(_clip(CLIP_IDLE), 0.0, -1, CLIP_IDLE)
	move.add_blend_point(_clip(CLIP_WALK), 0.45, -1, CLIP_WALK)
	move.add_blend_point(_clip(CLIP_RUN), 1.0, -1, CLIP_RUN)

	var swing: AnimationNodeOneShot = AnimationNodeOneShot.new()
	swing.fadein_time = 0.05
	swing.fadeout_time = 0.12
	swing.filter_enabled = true
	var skeleton_path: NodePath = player.get_node(player.root_node).get_path_to(skeleton)
	for bone: String in UPPER_BODY:
		swing.set_filter_path(NodePath("%s:%s" % [skeleton_path, bone]), true)

	var blend: AnimationNodeBlendTree = AnimationNodeBlendTree.new()
	blend.add_node(&"move", move)
	blend.add_node(&"move_speed", AnimationNodeTimeScale.new())
	blend.add_node(&"swing_clip", _clip(CLIP_SWING))
	blend.add_node(&"swing_speed", AnimationNodeTimeScale.new())
	blend.add_node(&"swing", swing)
	blend.connect_node(&"move_speed", 0, &"move")
	blend.connect_node(&"swing_speed", 0, &"swing_clip")
	blend.connect_node(&"swing", 0, &"move_speed")
	blend.connect_node(&"swing", 1, &"swing_speed")
	blend.connect_node(&"output", 0, &"swing")

	_tree = AnimationTree.new()
	_tree.tree_root = blend
	add_child(_tree)
	_tree.anim_player = _tree.get_path_to(player)
	_tree.active = true


func _clip(clip: StringName) -> AnimationNodeAnimation:
	var node: AnimationNodeAnimation = AnimationNodeAnimation.new()
	node.animation = clip
	return node

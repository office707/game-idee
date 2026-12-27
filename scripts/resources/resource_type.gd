class_name ResourceType
extends Resource
## Something the player can collect and stack, e.g. wood.

@export var id: StringName
@export var name_key: String
## Shown on the ground, in flight and on the stack. Its long side points along X.
## Shown in the customers' speech bubbles.
@export var icon: Texture2D
@export var item_scene: PackedScene
@export var stack_height: float = 0.3
## Coins a customer pays for one piece.
@export var price: int = 1

extends Node3D
## Small test island for milestone 1. Places the trees and connects the systems.

@export var tree_scene: PackedScene
@export var tree_count: int = 24
@export var island_radius: float = 13.0
@export var tree_spacing: float = 2.9
@export var layout_seed: int = 7

@onready var _player: Player = $Player
@onready var _items: ItemFlow = $Items
@onready var _pad: TestDropPad = $DropPad
@onready var _hud: Hud = $UI/Hud


func _ready() -> void:
	_items.setup(_player, _player.backpack, _player.stats.pickup_range)
	_pad.setup(_player.backpack, _items)
	_player.backpack.changed.connect(_hud.show_stack)
	_hud.show_stack(_player.backpack.count(), _player.backpack.capacity())
	_build_border()
	_place_trees()


func _place_trees() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = layout_seed
	var spots: Array[Vector3] = []
	for attempt: int in 2000:
		if spots.size() >= tree_count:
			break
		var angle: float = rng.randf() * TAU
		var spot: Vector3 = Vector3(cos(angle), 0.0, sin(angle)) * sqrt(rng.randf()) * (island_radius - 1.8)
		if spot.length() < 2.6 or spot.distance_to(_pad.position) < 3.6:
			continue
		if spots.any(func(other: Vector3) -> bool: return other.distance_to(spot) < tree_spacing):
			continue
		spots.append(spot)
		var tree: Harvestable = tree_scene.instantiate() as Harvestable
		tree.position = spot
		tree.rotation.y = rng.randf() * TAU
		tree.scale = Vector3.ONE * rng.randf_range(0.9, 1.15)
		add_child(tree)
		tree.harvested.connect(_items.drop)


## Invisible walls keep the player on the island.
func _build_border() -> void:
	var body: StaticBody3D = StaticBody3D.new()
	const SIDES: int = 28
	var width: float = TAU * (island_radius + 0.5) / SIDES * 1.1
	for i: int in SIDES:
		var angle: float = TAU * i / SIDES
		var box: BoxShape3D = BoxShape3D.new()
		box.size = Vector3(width, 3.0, 1.0)
		var shape: CollisionShape3D = CollisionShape3D.new()
		shape.shape = box
		shape.position = Vector3(sin(angle), 0.0, cos(angle)) * (island_radius + 0.3) + Vector3.UP
		shape.rotation.y = angle
		body.add_child(shape)
	add_child(body)

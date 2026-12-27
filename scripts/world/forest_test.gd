extends Node3D
## Small test island for milestone 1. Places the trees and connects the systems.

@export var tree_scene: PackedScene
@export var tree_count: int = 24
@export var island_radius: float = 13.0
@export var tree_spacing: float = 2.9
@export var layout_seed: int = 7
## Middle line of the cobbled path, as x and z.
@export var path: PackedVector2Array

@onready var _player: Player = $Player
@onready var _items: ItemFlow = $Items
@onready var _pad: TestDropPad = $DropPad
@onready var _ground: MeshInstance3D = $Ground
@onready var _decor: GardenDecor = $Decor
@onready var _hud: Hud = $UI/Hud


func _ready() -> void:
	_items.setup(_player, _player.backpack, _player.stats.pickup_range)
	_pad.setup(_player.backpack, _items)
	_player.backpack.changed.connect(_hud.show_stack)
	_hud.show_stack(_player.backpack.count(), _player.backpack.capacity())
	_build_border()
	var material: ShaderMaterial = _ground.material_override
	material.set_shader_parameter(&"path", path)
	material.set_shader_parameter(&"path_points", path.size())
	var blocked: Array[Vector3] = _place_trees()
	blocked.append(Vector3(_pad.position.x, _pad.position.z - 1.0, 2.6))
	_decor.build(island_radius, blocked, _path_distance, layout_seed)


## Returns the taken places as x, z and radius.
func _place_trees() -> Array[Vector3]:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = layout_seed
	var spots: Array[Vector3] = []
	for attempt: int in 2000:
		if spots.size() >= tree_count:
			break
		var angle: float = rng.randf() * TAU
		var spot: Vector3 = Vector3(cos(angle), 0.0, sin(angle)) * sqrt(rng.randf()) * (island_radius - 1.8)
		if spot.distance_to(_player.position) < 2.4 or spot.distance_to(_pad.position) < 4.2 or _path_distance(spot) < 1.7:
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
	var taken: Array[Vector3] = []
	for spot: Vector3 in spots:
		taken.append(Vector3(spot.x, spot.z, 0.75))
	return taken


func _path_distance(at: Vector3) -> float:
	var spot: Vector2 = Vector2(at.x, at.z)
	var best: float = INF
	for i: int in path.size() - 1:
		best = minf(best, spot.distance_to(Geometry2D.get_closest_point_to_segment(spot, path[i], path[i + 1])))
	return best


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

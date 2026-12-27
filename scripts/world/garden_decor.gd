class_name GardenDecor
extends Node3D
## Fills the island with hedges, bushes, flowers and grass around the given obstacles.
## Many equal plants are drawn at once through MultiMesh.

@export var plant_material: Material
@export var grass_material: Material
@export var hedge: Mesh
@export var grass: Mesh
@export var flowers: Array[Mesh] = []
## Bushes and rocks the player cannot walk through.
@export var solids: Array[Mesh] = []
@export var hedge_radius: float = 12.95
@export var solid_count: int = 22
@export var flower_patches: int = 26
@export var grass_count: int = 260

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _radius: float
## x, z and the radius to keep free.
var _blocked: Array[Vector3] = []
var _path_distance: Callable


func build(radius: float, blocked: Array[Vector3], path_distance: Callable, layout_seed: int) -> void:
	_radius = radius
	_blocked = blocked.duplicate()
	_path_distance = path_distance
	_rng.seed = layout_seed
	_build_hedge()
	_build_solids()
	_build_flowers()
	_build_grass()


func _build_hedge() -> void:
	var spots: Array[Transform3D] = []
	const STEP: float = 1.62
	var angle: float = deg_to_rad(188.0)
	while angle < deg_to_rad(352.0):
		var at: Vector3 = Vector3(cos(angle), 0.0, sin(angle)) * hedge_radius
		spots.append(Transform3D(Basis(Vector3.UP, PI / 2.0 - angle), at))
		angle += STEP / hedge_radius
	_scatter(hedge, plant_material, spots, true)


func _build_solids() -> void:
	var body: StaticBody3D = StaticBody3D.new()
	add_child(body)
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = 0.5
	shape.height = 1.5
	var groups: Array = []
	for mesh: Mesh in solids:
		groups.append([] as Array[Transform3D])
	for i: int in solid_count:
		var at: Vector3 = _free_spot(1.0, 1.55)
		if at == Vector3.INF:
			break
		_blocked.append(Vector3(at.x, at.z, 1.3))
		groups[i % solids.size()].append(_random_transform(at, 0.85, 1.15))
		var collision: CollisionShape3D = CollisionShape3D.new()
		collision.shape = shape
		collision.position = at + Vector3.UP * 0.75
		body.add_child(collision)
	for i: int in solids.size():
		_scatter(solids[i], plant_material, groups[i], true)


func _build_flowers() -> void:
	var groups: Array = []
	for mesh: Mesh in flowers:
		groups.append([] as Array[Transform3D])
	for patch: int in flower_patches:
		var center: Vector3 = _free_spot(0.3, 1.15)
		if center == Vector3.INF:
			continue
		for i: int in _rng.randi_range(2, 4):
			var angle: float = i * 2.1 + _rng.randf()
			var at: Vector3 = center + Vector3(cos(angle), 0.0, sin(angle)) * 0.36
			groups[patch % flowers.size()].append(_random_transform(at, 0.8, 1.2))
	for i: int in flowers.size():
		_scatter(flowers[i], grass_material, groups[i], false)


func _build_grass() -> void:
	var spots: Array[Transform3D] = []
	for i: int in grass_count:
		var at: Vector3 = _free_spot(0.0, 1.0)
		if at != Vector3.INF:
			spots.append(_random_transform(at, 0.8, 1.5))
	_scatter(grass, grass_material, spots, false)


func _free_spot(space: float, path_space: float) -> Vector3:
	for attempt: int in 60:
		var angle: float = _rng.randf() * TAU
		var at: Vector3 = Vector3(cos(angle), 0.0, sin(angle)) * sqrt(_rng.randf()) * (_radius - 0.8)
		if _path_distance.call(at) < path_space:
			continue
		if _blocked.any(func(b: Vector3) -> bool: return Vector2(at.x - b.x, at.z - b.y).length() < b.z + space):
			continue
		return at
	return Vector3.INF


func _random_transform(at: Vector3, smallest: float, largest: float) -> Transform3D:
	var size: float = _rng.randf_range(smallest, largest)
	return Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * size), at)


func _scatter(mesh: Mesh, material: Material, spots: Array[Transform3D], shadow: bool) -> void:
	if spots.is_empty():
		return
	var multi: MultiMesh = MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = spots.size()
	for i: int in spots.size():
		multi.set_instance_transform(i, spots[i])
	var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
	node.multimesh = multi
	node.material_override = material
	if not shadow:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

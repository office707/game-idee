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
## Tall trees in the back, behind the hedge.
@export var backdrop: Mesh
@export var fence: Mesh
@export var lamp: Mesh
## Stand along the path between the lamps.
@export var barrels: Array[Mesh] = []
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
	_build_backdrop()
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


func _build_backdrop() -> void:
	var trees: Array[Transform3D] = []
	for degrees: int in range(196, 350, 8):
		var angle: float = deg_to_rad(degrees)
		var at: Vector3 = Vector3(cos(angle), 0.0, sin(angle)) * 13.75
		trees.append(_random_transform(at, 0.85, 1.15))
	_scatter(backdrop, plant_material, trees, true)
	var fences: Array[Transform3D] = []
	for degrees: float in [24.0, 31.0, 38.0, 45.0, 52.0, 59.0, 66.0, 73.0, 80.0, 87.0, 94.0, 101.0, 108.0, 115.0, 122.0, 129.0, 136.0, 143.0]:
		var angle: float = deg_to_rad(degrees)
		fences.append(Transform3D(Basis(Vector3.UP, PI / 2.0 - angle), Vector3(cos(angle), 0.0, sin(angle)) * 13.1))
	_scatter(fence, plant_material, fences, true)


## Places lamps and flower barrels along the edge of the path and blocks these spots.
func line_path(path: PackedVector2Array, skip: Array[Vector3]) -> Array[Vector3]:
	var taken: Array[Vector3] = []
	var lamps: Array[Transform3D] = []
	var groups: Array = []
	for mesh: Mesh in barrels:
		groups.append([] as Array[Transform3D])
	var index: int = 0
	for i: int in path.size() - 1:
		var along: Vector2 = path[i + 1] - path[i]
		var side: Vector2 = along.normalized().orthogonal() * 1.2
		for t: float in [0.3, 0.75]:
			var spot: Vector2 = path[i] + along * t + (side if index % 2 == 0 else -side)
			index += 1
			if spot.length() > 12.2 or skip.any(func(b: Vector3) -> bool: return spot.distance_to(Vector2(b.x, b.y)) < b.z + 0.3):
				continue
			taken.append(Vector3(spot.x, spot.y, 0.5))
			var at: Transform3D = Transform3D(Basis.IDENTITY, Vector3(spot.x, 0.0, spot.y))
			if index % 2 == 0:
				lamps.append(at)
			else:
				groups[index % barrels.size()].append(at)
	_scatter(lamp, plant_material, lamps, true)
	for i: int in barrels.size():
		_scatter(barrels[i], plant_material, groups[i], true)
	return taken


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

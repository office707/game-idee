class_name Backpack
extends Node3D
## The stack on the player's back. Each item hangs on a spring above the one below it.
## Item nodes live in world space (see ItemFlow), this class only positions them.

signal changed(count: int, capacity: int)

const MAX_STEP: float = 1.0 / 60.0
const POP_SECONDS: float = 0.22


class StackItem:
	var type: ResourceType
	var node: Node3D
	var position: Vector3
	var velocity: Vector3
	var yaw: float
	var pop: float = 0.0


var _stats: PlayerStats
var _items: Array[StackItem] = []
var _reserved: int = 0
var _last_anchor: Vector3


func setup(stats: PlayerStats) -> void:
	_stats = stats
	_last_anchor = global_position
	changed.emit(count(), _stats.capacity)


func count() -> int:
	return _items.size()


func capacity() -> int:
	return _stats.capacity


## Items already flying towards the stack count as taken space.
func has_space() -> bool:
	return _items.size() + _reserved < _stats.capacity


func reserve() -> bool:
	if not has_space():
		return false
	_reserved += 1
	return true


func top_position() -> Vector3:
	if _items.is_empty():
		return global_position
	var top: StackItem = _items.back()
	return top.position + Vector3.UP * top.type.stack_height


## Completes a reservation once the item has arrived.
func receive(type: ResourceType, node: Node3D) -> void:
	_reserved -= 1
	var item: StackItem = StackItem.new()
	item.type = type
	item.node = node
	item.position = top_position()
	item.yaw = randf_range(-0.12, 0.12)
	if not _items.is_empty():
		item.velocity = _items.back().velocity
	_items.append(item)
	changed.emit(count(), _stats.capacity)


## Fills the stack at once, e.g. from a saved game.
func restore(type: ResourceType, node: Node3D) -> void:
	_reserved += 1
	receive(type, node)


## Tells listeners about a changed capacity.
func refresh() -> void:
	changed.emit(count(), _stats.capacity)


func contents() -> Array[ResourceType]:
	var types: Array[ResourceType] = []
	for item: StackItem in _items:
		types.append(item.type)
	return types


## Removes and returns the topmost item that passes the check, or null.
func take_top(accepts: Callable) -> StackItem:
	var index: int = _items.size() - 1
	while index >= 0 and not accepts.call(_items[index].type):
		index -= 1
	if index < 0:
		return null
	var item: StackItem = _items.pop_at(index)
	item.node.scale = Vector3.ONE
	changed.emit(count(), _stats.capacity)
	return item


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	var anchor: Vector3 = global_position
	var anchor_velocity: Vector3 = (anchor - _last_anchor) / delta
	var steps: int = clampi(ceili(delta / MAX_STEP), 1, 6)
	var step: float = minf(delta / steps, MAX_STEP)
	for i: int in steps:
		_simulate(_last_anchor.lerp(anchor, float(i + 1) / steps), anchor_velocity, step)
	_last_anchor = anchor
	_place_nodes(anchor, delta)


func _simulate(anchor: Vector3, anchor_velocity: Vector3, step: float) -> void:
	var below: Vector3 = anchor
	var below_velocity: Vector3 = anchor_velocity
	var height: float = anchor.y
	for item: StackItem in _items:
		var offset: Vector3 = below - item.position
		offset.y = 0.0
		var force: Vector3 = offset * _stats.stack_stiffness
		force += (below_velocity - item.velocity) * _stats.stack_damping
		force -= item.velocity * _stats.stack_drag
		item.velocity += force * step
		item.velocity.y = 0.0
		item.position += item.velocity * step
		var lag: Vector3 = item.position - below
		lag.y = 0.0
		lag = lag.limit_length(_stats.stack_max_offset)
		item.position = Vector3(below.x + lag.x, height, below.z + lag.z)
		below = item.position
		below_velocity = item.velocity
		height += item.type.stack_height


func _place_nodes(anchor: Vector3, delta: float) -> void:
	var yaw: float = global_rotation.y
	var below: Vector3 = anchor + Vector3.DOWN * 0.3
	for item: StackItem in _items:
		var up: Vector3 = (item.position - below).normalized()
		var tilt: Basis = Basis(Quaternion(Vector3.UP, up))
		item.pop = minf(item.pop + delta / POP_SECONDS, 1.0)
		var bump: float = sin(item.pop * PI) * 0.45
		var item_scale: Vector3 = Vector3(1.0 + bump, 1.0 + bump * 0.6, 1.0 + bump)
		item.node.global_transform = Transform3D(
			tilt * Basis(Vector3.UP, yaw + item.yaw) * Basis.from_scale(item_scale), item.position)
		below = item.position

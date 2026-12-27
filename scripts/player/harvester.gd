class_name Harvester
extends Node3D
## Automatically harvests the nearest harvestable in range while there is room in the backpack.

signal swing_started(duration: float)
## In range of something, but the backpack is full.
signal blocked

## Share of the swing after which the tool hits.
const IMPACT_AT: float = 0.58
const BLOCKED_REPEAT: float = 2.5

var target: Harvestable

var _stats: PlayerStats
var _backpack: Backpack
var _swing_time: float = 0.0
var _swinging: bool = false
var _has_hit: bool = false
var _blocked_wait: float = 0.0


func setup(stats: PlayerStats, backpack: Backpack) -> void:
	_stats = stats
	_backpack = backpack


func _process(delta: float) -> void:
	_blocked_wait = maxf(0.0, _blocked_wait - delta)
	if _swinging:
		_advance_swing(delta)
		return
	target = _find_target()
	if target == null:
		return
	if not _backpack.has_space():
		target = null
		if _blocked_wait <= 0.0:
			_blocked_wait = BLOCKED_REPEAT
			blocked.emit()
		return
	_swinging = true
	_has_hit = false
	_swing_time = 0.0
	swing_started.emit(_stats.swing_seconds)


func _advance_swing(delta: float) -> void:
	_swing_time += delta
	if not _has_hit and _swing_time >= _stats.swing_seconds * IMPACT_AT:
		_has_hit = true
		if target.can_harvest() and _distance_to(target) <= _stats.harvest_range:
			target.hit(global_position)
	if _swing_time >= _stats.swing_seconds:
		_swinging = false


func _find_target() -> Harvestable:
	var best: Harvestable = null
	var best_distance: float = _stats.harvest_range
	for node: Node in get_tree().get_nodes_in_group(Harvestable.GROUP):
		var candidate: Harvestable = node as Harvestable
		var distance: float = _distance_to(candidate)
		if distance <= best_distance and candidate.can_harvest():
			best = candidate
			best_distance = distance
	return best


func _distance_to(other: Node3D) -> float:
	return global_position.distance_to(other.global_position)

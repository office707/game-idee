class_name HarvestableData
extends Resource
## Balancing values for something that can be harvested, e.g. a tree.

@export var resource: ResourceType
@export var hits: int = 3
@export var amount: int = 3
## Time from the last hit until it lies on the ground.
@export var fall_seconds: float = 0.5
@export var regrow_seconds: float = 12.0

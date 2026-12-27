class_name HarvestableData
extends Resource
## Balancing values for something that can be harvested, e.g. a tree.

@export var resource: ResourceType
@export var hits: int = 3
@export var amount: int = 3
@export var regrow_seconds: float = 12.0

class_name CustomerData
extends Resource
## Balancing values for the customers at the stall.

@export var wanted: ResourceType
@export var smallest_order: int = 2
@export var largest_order: int = 5
## Coins per piece, more than the merchant pays.
@export var price: int = 2
@export var first_after: float = 3.0
@export var seconds_between: float = 14.0
@export var walk_speed: float = 2.6

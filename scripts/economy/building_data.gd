class_name BuildingData
extends Resource
## Something that can be built or somebody who can be hired with coins.

@export var id: StringName
@export var name_key: String
@export var cost: int = 60
@export var scene: PackedScene
## The field only appears once this building stands. Empty means from the start.
@export var requires: StringName

@export_group("Effects")
## The field stays and opens the upgrades.
@export var opens_upgrades: bool = false
## Somebody serves the customers from now on.
@export var staffs_shop: bool = false
## 2.0 means twice as many customers.
@export var customer_factor: float = 1.0
## Customers also ask for this from now on.
@export var new_ware: ResourceType

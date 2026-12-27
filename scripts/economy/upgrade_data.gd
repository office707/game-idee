class_name UpgradeData
extends Resource
## Raises one value of PlayerStats step by step.

@export var id: StringName
@export var name_key: String
@export var icon: Texture2D
## Name of the property in PlayerStats.
@export var stat: StringName
## New value and price for each level.
@export var values: Array[float] = []
@export var costs: Array[int] = []

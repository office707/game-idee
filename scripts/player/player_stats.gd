class_name PlayerStats
extends Resource
## Balancing values for the player.

@export_group("Movement")
@export var move_speed: float = 5.2
@export var acceleration: float = 32.0
@export var deceleration: float = 40.0
@export var turn_speed: float = 14.0

@export_group("Collecting")
@export var capacity: int = 10
@export var harvest_range: float = 1.7
@export var pickup_range: float = 3.0
@export var swing_seconds: float = 0.42

@export_group("Stack feel")
## Higher means each item snaps back faster to the one below.
@export var stack_stiffness: float = 420.0
## Lower means longer wobbling.
@export var stack_damping: float = 15.0
## How much the stack trails behind while walking.
@export var stack_drag: float = 2.6
## Largest sideways offset between two neighbouring items.
@export var stack_max_offset: float = 0.13

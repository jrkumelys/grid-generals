class_name UnitData
extends Resource

enum Faction { PLAYER, ENEMY }

@export var unit_name: String = "UnitName"
@export var initiative: int = 10 # Used later for deterministic turn order
@export var max_hp: int = 5
@export var attack_damage: int = 2
# Placeholder for later: @export var behavior: MovementBehavior

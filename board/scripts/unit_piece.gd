class_name UnitPiece
extends Node2D

@onready var visual: Panel = $Visual
@onready var name_label: Label = $NameLabel

var data: UnitData
var faction: UnitData.Faction
var grid_pos: Vector2i

func setup(unit_data: UnitData, unit_faction: UnitData.Faction) -> void:
	data = unit_data
	faction = unit_faction
	if is_node_ready():
		_refresh_visuals()

func _ready() -> void:
	if data != null:
		_refresh_visuals()

func _refresh_visuals() -> void:
	name_label.text = data.unit_name
	visual.modulate = Color.DODGER_BLUE if faction == UnitData.Faction.PLAYER else Color.CRIMSON

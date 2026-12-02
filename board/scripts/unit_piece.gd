class_name UnitPiece
extends Node2D

signal died(piece: UnitPiece)

@onready var visual: Panel = $Visual
@onready var name_label: Label = $NameLabel
@onready var hp_label: Label = $HPLabel
@onready var drag_handle: Control = $UnitDragHandle

var data: UnitData
var faction: UnitData.Faction
var grid_pos: Vector2i
var current_hp: int
var is_draggable: bool = false

func setup(unit_data: UnitData, unit_faction: UnitData.Faction) -> void:
	data = unit_data
	faction = unit_faction
	current_hp = data.max_hp
	if is_node_ready():
		_refresh_visuals()

func _ready() -> void:
	if data != null:
		_refresh_visuals()

func set_draggable(enabled: bool) -> void:
	is_draggable = enabled and (faction == UnitData.Faction.PLAYER)
	if is_instance_valid(drag_handle):
		drag_handle.mouse_filter = Control.MOUSE_FILTER_STOP if is_draggable else Control.MOUSE_FILTER_IGNORE

func can_drag() -> bool:
	return is_draggable and faction == UnitData.Faction.PLAYER

func take_damage(amount: int) -> void:
	if amount <= 0:
		return
	current_hp = maxi(0, current_hp - amount)
	_refresh_visuals()
	if current_hp == 0:
		died.emit(self)

func _refresh_visuals() -> void:
	name_label.text = data.unit_name
	hp_label.text = "HP: %d/%d" % [current_hp, data.max_hp]
	visual.modulate = Color.DODGER_BLUE if faction == UnitData.Faction.PLAYER else Color.CRIMSON
